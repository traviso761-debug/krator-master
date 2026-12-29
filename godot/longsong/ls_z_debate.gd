extends RefCounted
## THE COURT OF OPEN AND SHUT, west of the Hall of Forty (longsong/ZONES.md, `debate`): x east, y up from the court's stones, z south; its origin is the middle of the line.
##
##   THE SECTION. A door that lifts while another comes down (they hang on one wheel); a low walk in white shade, twelve feet deep; then forty feet of sky. Over the walk, on its
##   vaults, the gallery of those who have not decided, under a roof that slopes to the court.
##   THE IMAGE. Two rings let into the stone, one of them not closed, seen from the head of the stair over an apricot in flower.
##   ONE LINE FOR EVERY ARCH: the same parabola (LINE_K), its crown always as high (CROWN). A bay that is wider only comes down lower: the middle ones as far as the floor.
##   WHAT EIGHT HUNDRED YEARS HAVE DONE is a sum (`dip`, and the same in shaders/ls_debate_floor.gdshader), and after the washing it stands full of sky.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const Wares := preload("res://longsong/ls_wares.gd")

const X := 12.4                        # the court, half of it: from the middle to the face of its arches
const Z := 8.4
const PT := 0.8                        # how thick its piers are
const DEEP := 2.8                      # ... and how wide the walk behind them
const T := PT + DEEP                   # from the court's face to the wall
const GY := 5.4                        # the gallery
const TOP := 10.0
const LINE_K := 0.26235
const CROWN := 4.5
const BLIND := 4.4                     # the crown of the arches that are only drawn on the wall
const V0 := 3.2                        # the walk's own vault: where it springs, and its crown
const V1 := 4.9
const CO := Vector2(6.4, 0.0)          # OPEN: the ring next to the door
const CS := Vector2(-6.4, 0.0)         # SHUT
const R := 3.6
const TREE := Vector3(-9.3, 0.0, 5.6)
const DOOR := 8.0                      # z of the way in
const WHEEL := Vector3(17.9, 7.35, 8.0)
const WR := 0.835
const LIFT := 3.5
const LOBH := 8.6
const SXW := -17.05                    # the stair in the west wall: its two sides ...
const SXE := -16.0
const SZ0 := 10.45                     # ... its foot, and one step
const RISE := 0.16875
const RUN := 0.28
const HEAD := 1.77                     # where it is up
const FOOT := 11.1                     # z of the door at its foot, and of the one at its head
const OUT := 0.47
const BOX := 0.20                      # the wall before it stands forward by a hand: below from the corner to BOX1 (x in the west side's own frame), above from BOX0
const BOX0 := -6.6
const BOX1 := 0.34
const HORNS := [[-10.2, -12.0], [-6.7, -6.0], [0.0, 0.0], [6.7, 6.0], [10.2, 12.0]]      # x of a mouth, and of the panel in the wall outside that it opens to

# by the clock's own weekdays, Manḍē first: the question; what one hears in OPEN; and in SHUT
const ASKED := [
	["May one know what one may not say?", "*One does. That is what a face is for.*\n\nIt sounds well from here. One finds that one is looking at the floor.",
		"*Then it is said already, only badly.*\n\nSomebody across the line has begun to laugh, and has turned it into a cough."],
	["Does a slowed second weigh as much as another?", "*Lift it.*\n\nOne does, a little. One's shoulders had expected less.",
		"*A second has no weight. It is we who get heavy.*\n\nThe stone is hollow here, exactly where one is standing."],
	["Does the register run one way?", "*Nothing that was written yesterday has ever been altered by what was written today.*\n\nOne has said it without drawing breath.",
		"*Read yesterday's again.*\n\nIt was another question, surely, when one came in."],
	["Nobody speaks", "Somebody claps, once, and that was the question.\n\nThe sun is on this side. It is no argument, and it is very hard to answer.",
		"Somebody claps, once, and that was the question.\n\nIt is colder over here. One begins to see how the count stands."],
	["Do the lost dynasties wish to be found?", "*They left things lying about.*\n\nSo does everybody who means to come back.",
		"*So do I.*\n\nOne feels in one's sleeve. Something is missing, and one would rather it were not mentioned."],
	["Is it right to lock a library?", "*It is right to have a door.*\n\nBehind one the two of them are going up and down on their wheel. It is not clear for which side.",
		"*Whoever has the key ought to be made to say so every day, aloud, in front of the door.*\n\nFar off somebody is saying it."],
	["Has a thing happened, if everybody has forgotten it?", "*It has. Somebody still limps.*\n\nAcross the line they would like to know on which leg.",
		"*Then ask them why, and listen to what they say.*\n\nOne does. They say it is the weather."],
]
const COUNT := [[13, 12], [12, 12], [8, 12], [64, 3], [12, 12], [9, 16], [17, 8]]      # what lies in the bowls under each, white and black

const NOTES := [
	{"kind": "read", "id": "questions", "name": "Seven shutters", "say": "Read the questions", "sub": "One is up. The others may be lifted", "book": "deb.questions", "p": Vector3(0.0, 1.45, 11.0), "reach": 2.3, "toward": Vector3(0.0, 1.65, 12.06),
		"box": [-2.52, 1.06, 11.90, 2.52, 2.36, 12.13]},
	{"kind": "look", "id": "worn", "name": "Where the stone has gone", "say": "Look at the ring", "sub": "It is not level", "p": Vector3(9.35, 0.6, -1.9), "reach": 2.6, "toward": Vector3(8.75, 0.0, -2.28), "plate": [2.8, 0.0, -3.6, 10.0, 3.6],
		"title": "Two ways to wear out a stone", "text": "OPEN's ring is hollow along its rim, two fingers deep. Whoever holds with it walks while they talk.\n\nSHUT's is hollow in the middle. They stand still over there, and have stood still for as long."},
	{"kind": "look", "id": "line", "name": "The line", "say": "Look at the line", "sub": "One has to lift one's foot", "p": Vector3(1.3, 0.6, 2.6), "reach": 2.3, "toward": Vector3(0.0, 0.0, 2.6), "plate": [-0.14, 0.0, -7.6, 0.14, 7.6],
		"title": "It was laid level", "text": "The stone to either side of it has been walked away, and by now the line is a step.\n\nThe mason was asked to put it right. The mason asked which side would be paying."},
	{"kind": "look", "id": "tree", "name": "An apricot", "say": "Look at the tree", "sub": "It leans", "p": Vector3(-7.3, 1.3, 5.3), "reach": 2.6, "toward": Vector3(-9.2, 1.5, 5.5), "box": [-9.90, -0.10, 5.00, -8.70, 2.30, 6.20],
		"title": "It leans toward SHUT", "text": "OPEN says that it is listening. SHUT says that it has fallen asleep.\n\nThe kerb is polished on two sides, by people who have sat down to think of what they ought to have said."},
	{"kind": "look", "id": "judge", "name": "A chair that faces the wall", "say": "Look at the chair", "sub": "It is the only one down here", "p": Vector3(13.9, 1.3, -10.1), "reach": 2.4, "toward": Vector3(14.75, 0.9, -10.95), "box": [14.2, 0.0, -11.5, 15.3, 1.9, -10.4],
		"title": "The judge's", "text": "In the year 412 somebody asked the judge who had won, and the judge said who.\n\nThe chair has looked into the corner since. Both sides thank each other without it."},
	{"kind": "look", "id": "weigh", "name": "One wheel", "say": "Look up", "sub": "Two doors hang on it", "p": Vector3(17.9, 1.6, 8.9), "reach": 2.4, "toward": Vector3(17.9, 6.9, 8.0), "box": [17.05, 6.5, 7.8, 18.75, 8.2, 8.2],
		"title": "Each is the other's weight", "text": "They were made of one tree and weighed against each other for a month. A finger will lift either.\n\nIt was to keep the wind out of the Hall. Nobody had meant to say anything by it."},
	{"kind": "look", "id": "bench", "name": "A bench", "say": "Put a hand on the bench", "sub": "It is the smoothest wood in the house", "p": Vector3(-14.3, 6.3, 3.4), "reach": 2.2, "toward": Vector3(-13.08, 5.85, 3.4), "box": [-13.28, 5.4, 1.50, -12.88, 5.87, 7.8],
		"title": "Nobody has ever waxed it", "text": "It has only been sat on, by people who could see both sides.\n\nThere are two hollows to every place: the one where they sat, and the one they moved over to."},
	{"kind": "look", "id": "sleeve", "name": "Somebody's work", "say": "Look at it", "sub": "It is nearly a sleeve", "p": Vector3(2.4, 6.3, 10.4), "reach": 2.1, "toward": Vector3(2.4, 5.9, 9.1), "box": [2.0, 5.85, 8.95, 2.8, 6.02, 9.3],
		"title": "Grey wool, on two needles", "text": "It has been undone at the wrist and begun again, a little wider. And again, a little narrower.\n\nThe ball has rolled as far as it could without having to come down on one side."},
	{"kind": "look", "id": "hats", "name": "Hats, on a shelf", "say": "Look at the hats", "sub": "One of them stands apart", "p": Vector3(9.3, 6.5, 10.7), "reach": 2.4, "toward": Vector3(9.55, 7.52, 11.85), "box": [9.34, 7.44, 11.68, 9.76, 7.72, 11.99],
		"title": "Until one knows", "text": "A hat leans to the one side or to the other, and people look. So whoever goes up leaves it here, and fetches it when they know.\n\nThe one at the end has been brushed every spring for nineteen years."},
	{"kind": "look", "id": "chain", "name": "A chain of cups", "say": "Look at the chain", "sub": "It comes down from the corner of the roof", "p": Vector3(10.7, 1.3, 6.5), "reach": 2.3, "toward": Vector3(11.66, 1.2, 7.66), "box": [11.25, 0.02, 7.25, 12.07, 3.0, 8.07],
		"title": "For the rain", "text": "All four roofs lean in, and what falls on them comes down here, from cup to cup, into four bowls of one size.\n\nOPEN's two are always full first. SHUT has asked to see the roof."},
]
const HOLDS := [
	{"is": "basket", "id": "deb.left", "p": Vector3(15.35, 5.4, -10.9), "yaw": -90.0, "w": 0.50, "d": 0.36, "h": 0.30, "name": "What has been left up here", "sub": "Nobody would say whose it was", "says": "It was held up, and both sides were asked. Both sides thought that it might very well be the other's.",
		"in": [{"name": "In the basket", "sub": "One may be mistaken", "with": [["beads", 1], ["pen", 1], ["scarf", 1], ["card", 1]]}]},
]
const LIES := [["apricots", -7.35, 0.60, 11.28, 25.0, "Last summer's, from the tree outside", 1]]
const HINTS := {
	"Clap": {"kind": "use", "id": "clap", "name": "A place to clap", "sub": "It comes back"},
	"Lift the eighth shutter": {"kind": "use", "id": "eighth", "name": "An eighth shutter", "sub": "There are seven outside", "box": [17.55, 1.24, 6.0, 18.25, 2.10, 6.12]},
	"Put in a pebble": {"kind": "use", "id": "pebble", "name": "Two bowls to each question", "sub": "White, and black", "box": [-2.52, 0.93, 11.82, 2.52, 1.05, 12.14]},
	"Put an eye to it": {"kind": "use", "id": "horn", "name": "A hole in the north wall", "sub": "It grows, on its way out", "box": [-0.36, 1.03, -12.22, 0.36, 2.0, -12.08]},
	"Have a bowl of tea": {"kind": "use", "id": "tea", "name": "The vat", "sub": "For whoever has had to speak", "box": [-10.5, 0.0, 10.75, -9.5, 1.2, 11.75]},
	"Lean on the rail": {"kind": "use", "id": "rail", "name": "The head of the stair", "sub": "One can see both", "box": [-12.33, 5.38, -0.13, -12.07, 6.72, 0.13]},
	"Sit with them for an hour": {"kind": "use", "id": "sit", "name": "A place on the bench", "sub": "It is warm"},
}


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


## the four sides, each in a frame of its own: x to the right as one sees it from the court, z 0 the face of its arches, going back
static func sides() -> Array:
	return [
		{"id": "n", "xf": Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0, -Z)), "hi": X, "ho": X + T, "arch": [[-8.45, 6.7], [0.0, 8.2], [8.45, 6.7]], "pier": [-4.6, 4.6], "long": true},
		{"id": "s", "xf": Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, Z)), "hi": X, "ho": X + T, "arch": [[-8.45, 6.7], [0.0, 8.2], [8.45, 6.7]], "pier": [-4.6, 4.6], "long": true},
		{"id": "e", "xf": Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X, 0, 0)), "hi": Z, "ho": Z + T, "arch": [[-4.1, 7.2], [4.1, 7.2]], "pier": [0.0], "long": false},
		{"id": "w", "xf": Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-X, 0, 0)), "hi": Z, "ho": Z + T, "arch": [[-4.1, 7.2], [4.1, 7.2]], "pier": [0.0], "long": false}]


static func arch(s: float, w: float, h: float, o := {}) -> Dictionary:
	var d := {"s": s, "w": w, "h": h, "rise": minf(LINE_K * w * w * 0.25, h - 0.02), "n": 30}
	d.merge(o, true)
	return d


# ------------------------------------------------------------------ stuffs
static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	Flora.materials(m)
	if (m.get("added") as Dictionary).has("deb.floor"):
		for q: String in ["deb.floor", "deb.oil", "deb.smooth", "deb.ochre", "deb.cupd", "deb.old", "deb.knit", "deb.red", "deb.rose", "deb.gold", "deb.heap"]:
			LsMats.again(m, q)
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_debate_floor.gdshader")
	for q: Array in [["alb", "stone.chiselled", "albedo"], ["nrm", "stone.chiselled", "normal"], ["rgh", "stone.chiselled", "roughness"], ["alb_p", "stone.travertine", "albedo"], ["alb_d", "stone.basalt.polished", "albedo"]]:
		s.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	for q: Array in [["mean_f", "stone.chiselled"], ["mean_p", "stone.travertine"], ["mean_d", "stone.basalt.polished"]]:
		var a: Color = m.call("avg", q[1])
		s.set_shader_parameter(q[0], Vector3(maxf(a.r, 0.02), maxf(a.g, 0.02), maxf(a.b, 0.02)))
	s.set_shader_parameter("court", V(X, Z))
	m.call("add", "deb.floor", {"mat": s, "gi": Color(0.36, 0.335, 0.295), "cast": false})
	LsMats.variant(m, "p.oil", "deb.oil", {})
	LsMats.variant(m, "m.timb", "deb.smooth", {"tint": "dd9f62", "gain": 1.2, "nscale": 0.10, "rough_mul": 0.30, "rough_add": 0.05})
	LsMats.variant(m, "m.limes", "deb.ochre", {"tint": "efd4a4", "gain": 1.22, "calm": 0.30, "nscale": 0.35, "macro_k": 0.34})
	LsMats.variant(m, "m.black", "deb.cupd", {"cast": false})
	LsMats.variant(m, "c.saff", "deb.old", {"tint": "d8b474", "gain": 2.5})
	LsMats.variant(m, "c.wool", "deb.knit", {"tint": "8d8a86", "gain": 2.4, "tile": 0.30, "nscale": 1.1})
	LsMats.variant(m, "c.maro", "deb.red", {"tint": "6e2521", "gain": 2.4})      # (cloth that lies in the sun: as it came, and as it goes)
	LsMats.variant(m, "c.maro", "deb.rose", {"tint": "8c4b40", "gain": 2.3})
	LsMats.variant(m, "c.saff", "deb.gold", {"tint": "dda352", "gain": 2.6})
	LsMats.variant(m, "c.white", "deb.heap", {"tint": "e8d8d0", "gain": 2.1, "tile": 0.22, "nscale": 1.2})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(14.7, 0.1, 7.9), 68.0])
	(m.call("mat", "deb.floor") as ShaderMaterial).set_shader_parameter("org", z.transform.origin)
	_floors(k, z)
	for s: Dictionary in sides():
		k.push(s["xf"])
		_side(k, z, s)
		k.pop()
	_corners(k)
	_lobby(k, m, z)
	_stair(k, z)
	_horns(k)
	_roof(k)
	_court(k, z)
	_walk(k, m, z)
	_upstairs(k)
	_light(k, m, z)
	_do(k, z)


# ------------------------------------------------------------------ what is underfoot
## how much of the stone is gone at a place, in metres: shaders/ls_debate_floor.gdshader has the same sum
static func dip(x: float, zz: float) -> float:
	var a := V(x, zz) - CO
	var q := (a.length() - 3.27) / 0.25
	var d := 0.034 * exp(-q * q) * (0.80 + 0.20 * cos(atan2(a.y, -a.x) * 2.0 + 0.7))
	var s := (V(x, zz) - CS).length_squared()
	d += 0.036 * exp(-s / 0.62) + 0.010 * exp(-s / 3.6)
	var l := absf(x) - 0.12
	if l > 0.0:
		var u := (l - 0.20) / 0.36
		d += 0.034 * exp(-u * u) * exp(-zz * zz / 13.0) * (0.86 + 0.14 * sin(zz * 1.9 + signf(x)))
	var e := absf(maxf(absf(x) - X + 0.7, absf(zz) - Z + 0.7))
	return d + 0.026 * smoothstep(0.14, 0.05, e)


static func _floors(k: Kit, z: Variant) -> void:
	var xs := PackedFloat32Array()
	var n := 118
	for j in n + 1:
		xs.append(lerpf(-X, X, float(j) / n))
	for e: float in [-0.135, -0.119, 0.119, 0.135]:
		xs.append(e)
	xs.sort()
	var rows: Array = []
	for j in 81:
		var zz := lerpf(-Z, Z, j / 80.0)
		var row := PackedVector3Array()
		for x: float in xs:
			row.append(Vector3(x, -dip(x, zz), zz))
		rows.append(row)
	k.sheet("deb.floor", rows, false, -1.0)
	k.sol_floor(PackedVector2Array([V(-X - T, -Z - T), V(X + T, -Z - T), V(X + T, Z + T), V(-X - T, Z + T)]), 0.0, 0.6)
	# the walk: square clay tiles, a border of stone along the wall
	for s: Dictionary in sides():
		k.push(s["xf"])
		var ho: float = s["ho"]
		var hi: float = float(s["hi"]) + PT
		var a := -PT
		var b := -T
		var e0 := ho if bool(s["long"]) else hi
		_flat(k, "f.honey", -e0, e0, b, a, 0.0)
		k.pop()


## a level piece in a side's own frame, its picture laid along the side
static func _flat(k: Kit, key: String, x0: float, x1: float, z0: float, z1: float, y: float, up := true) -> void:
	var n := Vector3.UP if up else Vector3.DOWN
	M.q4(k, key, [Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0)], [n, n, n, n], [V(x0, z1), V(x1, z1), V(x1, z0), V(x0, z0)])


# ------------------------------------------------------------------ one side of it
## an arch that springs from the floor closes in from there on, and the wall it stands in gives a body only to what is over its head: here is one for its two feet
static func _haunches(k: Kit, c: float, w: float) -> void:
	var r: float = arch(0.0, w, CROWN)["rise"]
	var ys := CROWN - r
	for j in 3:
		var a := lerpf(ys, 2.75, j / 3.0)
		var b := lerpf(ys, 2.75, (j + 1) / 3.0)
		var xa := w * 0.5 * sqrt(1.0 - (a - ys) / r)
		var xb := w * 0.5 * sqrt(1.0 - (b - ys) / r)
		for g: float in [-1.0, 1.0]:
			var pts := PackedVector3Array()
			for zz: float in [0.0, -PT]:
				for q: Vector2 in [V(xa, a), V(xb, b), V(w * 0.5 + 0.02, a), V(w * 0.5 + 0.02, b)]:
					pts.append(Vector3(c + g * q.x, q.y, zz))
			k.sol_hull(pts)


static func _side(k: Kit, z: Variant, s: Dictionary) -> void:
	var hi: float = s["hi"]
	var ho: float = s["ho"]
	var id: String = s["id"]
	var arches: Array = s["arch"]
	var run := M.Flat.new(V(-hi, 0), V(hi, 0), V(0, 5))
	# the arches
	var ops: Array = []
	for q: Array in arches:
		ops.append(arch(float(q[0]) + hi, q[1], CROWN))
	M.wall(k, "m.wall", run, PT, 0.0, GY, ops, {"back": true, "revkey": "m.lime", "sillkey": "m.hone"})
	for op: Dictionary in ops:
		M.band(k, "m.terra", run, op, 0.13, 0.185, -0.024, 0.0, false, 0.22)
	for q: Array in arches:
		_haunches(k, q[0], q[1])
	# what they stand on
	var edges: Array = [-hi]
	for q: Array in arches:
		edges.append(float(q[0]) - float(q[1]) * 0.5)
		edges.append(float(q[0]) + float(q[1]) * 0.5)
	edges.append(hi)
	for j in range(0, edges.size(), 2):
		var a: float = edges[j]
		var b: float = edges[j + 1]
		k.bx("m.hone", a - (0.055 if j > 0 else -0.05), 0.0, -PT - 0.055, b + (0.055 if j + 2 < edges.size() else -0.05), 0.22, 0.055, 0.02, "b" + ("w" if j == 0 else "") + ("e" if j + 2 >= edges.size() else ""))
	_vault(k, s)
	# ribs, and what they come down on
	for p: float in s["pier"]:
		M.rib(k, "m.lime", Vector3(p, V0, -PT - DEEP * 0.5), Vector3.BACK, DEEP - 0.22, V1 - V0 - 0.13, 0.50, 0.15, {"line": "m.terra", "solid": false})
		for e: float in [-PT, -T]:
			var d := 0.19 if e == -T else -0.19
			k.push(k.at(Vector3(p, 0, e), 0.0 if d > 0.0 else PI))
			k.face("m.hone", PackedVector3Array([Vector3(-0.29, V0, 0.21), Vector3(0.29, V0, 0.21), Vector3(0.29, V0 - 0.10, 0.21), Vector3(-0.29, V0 - 0.10, 0.21)]), Vector3.BACK)
			k.face("m.hone", PackedVector3Array([Vector3(-0.29, V0, 0.0), Vector3(0.29, V0, 0.0), Vector3(0.29, V0, 0.21), Vector3(-0.29, V0, 0.21)]), Vector3.UP)
			k.face("m.hone", PackedVector3Array([Vector3(-0.29, V0 - 0.10, 0.21), Vector3(0.29, V0 - 0.10, 0.21), Vector3(0.17, V0 - 0.42, 0.0), Vector3(-0.17, V0 - 0.42, 0.0)]), Vector3(0, -0.6, 0.8))
			for g: float in [-1.0, 1.0]:
				k.face("m.hone", PackedVector3Array([Vector3(g * 0.29, V0, 0.0), Vector3(g * 0.29, V0, 0.21), Vector3(g * 0.29, V0 - 0.10, 0.21), Vector3(g * 0.29, V0 - 0.10, 0.0)]), Vector3(g, 0, 0))
				k.face("m.hone", PackedVector3Array([Vector3(g * 0.29, V0 - 0.10, 0.0), Vector3(g * 0.29, V0 - 0.10, 0.21), Vector3(g * 0.17, V0 - 0.42, 0.0)]), Vector3(g, -0.3, 0))
			k.pop()
	_wall_low(k, s)
	_gallery(k, z, s)


## the vault over the walk: two barrels of the same line, the long one a little higher, each cut where the other is. L: how high the long one is at the depth d from the piers
static func _l(d: float) -> float:
	return V1 - (V1 - V0) * pow((d - DEEP * 0.5) / (DEEP * 0.5), 2.0)


static func _ln(d: float) -> float:      # ... how it slopes there
	return -2.0 * (V1 - V0) * (d - DEEP * 0.5) / pow(DEEP * 0.5, 2.0)


static func _at(y: float) -> float:      # ... and at what depth, on the piers' side, it is so high
	return DEEP * 0.5 * (1.0 - sqrt(clampf((V1 - y) / (V1 - V0), 0.0, 1.0)))


static func _vault(k: Kit, s: Dictionary) -> void:
	var half: float = float(s["hi"]) + PT      # (beyond it are the corners)
	var bays: Array = []
	for q: Array in s["arch"]:
		bays.append([float(q[0]), CROWN + 0.12, LINE_K])
	var wall_: Array = bays.duplicate()
	if s["id"] == "e":
		wall_.append([DOOR, 3.72, 0.62])
	_web(k, half, bays, false)
	_web(k, half, wall_, true)
	# the long barrel's crown, which nothing cuts
	var d0 := _at(CROWN + 0.12)
	for j in 6:
		var a := lerpf(d0, DEEP - d0, j / 6.0)
		var b := lerpf(d0, DEEP - d0, (j + 1) / 6.0)
		_long(k, a, b, -half, -half, half, half)


static func _long(k: Kit, a: float, b: float, sa0: float, sb0: float, sa1: float, sb1: float) -> void:
	var na := Vector3(0, -1, -_ln(a)).normalized()
	var nb := Vector3(0, -1, -_ln(b)).normalized()
	M.q4(k, "m.lime", [Vector3(sa0, _l(a), -PT - a), Vector3(sa1, _l(a), -PT - a), Vector3(sb1, _l(b), -PT - b), Vector3(sb0, _l(b), -PT - b)], [na, na, nb, nb],
		[V(sa0, a * 1.4), V(sa1, a * 1.4), V(sb1, b * 1.4), V(sb0, b * 1.4)])


## one side of it, from its springing to where the crown runs through: `far`: the wall's side
static func _web(k: Kit, half: float, cuts: Array, far: bool) -> void:
	var ds: Array = [0.0]
	for c: Array in cuts:
		var q0 := sqrt((float(c[1]) - V0) / float(c[2]))
		for j in 11:
			var q := q0 * (1.0 - j / 10.0)
			ds.append(_at(float(c[1]) - float(c[2]) * q * q))
	ds.sort()
	var d: Array = []
	for x: float in ds:
		if d.is_empty() or x - float(d[-1]) > 1e-4:
			d.append(x)
	var cs := cuts.duplicate()
	cs.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var wide := func(c: Array, y: float) -> float: return sqrt(maxf(0.0, (float(c[1]) - y) / float(c[2])))
	for j in d.size() - 1:
		var a: float = d[j]
		var b: float = d[j + 1]
		var A := DEEP - a if far else a
		var B := DEEP - b if far else b
		var pa := -half
		var pb := -half
		for c: Array in cs:
			var c0: float = c[0]
			var qa: float = wide.call(c, _l(a))
			var qb: float = wide.call(c, _l(b))
			if qa < 1e-4 and qb < 1e-4:
				continue
			_long(k, A, B, pa, pb, c0 - qa, c0 - qb)
			pa = c0 + qa
			pb = c0 + qb
			# ... and the lesser barrel between the wall and that line
			var foot := DEEP if far else 0.0
			for g: float in [-1.0, 1.0]:
				var ka := 2.0 * float(c[2]) * qa * g
				var kb := 2.0 * float(c[2]) * qb * g
				var na := Vector3(-ka, -1, 0).normalized()
				var nb := Vector3(-kb, -1, 0).normalized()
				var u0 := qa * 1.25 * g
				var u1 := qb * 1.25 * g
				M.q4(k, "m.lime", [Vector3(c0 + g * qa, _l(a), -PT - foot), Vector3(c0 + g * qb, _l(b), -PT - foot), Vector3(c0 + g * qb, _l(b), -PT - B), Vector3(c0 + g * qa, _l(a), -PT - A)], [na, nb, nb, na],
					[V(foot, u0), V(foot, u1), V(B, u1), V(A, u0)])
		_long(k, A, B, pa, pb, half, half)


## where two walks meet: both barrels run on to the wall, and cross
static func _corners(k: Kit) -> void:
	for ex: float in [-1.0, 1.0]:
		for ez: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3(ex, 0, 0), Vector3.UP, Vector3(0, 0, ez)), Vector3(ex * (X + PT), 0, ez * (Z + PT))))
			var c := DEEP * 0.5
			var n := 9
			for turn in 2:
				for j in 2 * n:
					var a := DEEP * j / (2.0 * n)
					var b := DEEP * (j + 1) / (2.0 * n)
					var ra := c - absf(a - c)
					var rb := c - absf(b - c)
					for e in 2:
						var pt: Array = []
						var nn: Array = []
						var uv: Array = []
						for q: Array in [[a, 0.0 if e == 0 else DEEP - ra], [b, 0.0 if e == 0 else DEEP - rb], [b, rb if e == 0 else DEEP], [a, ra if e == 0 else DEEP]]:
							var u: float = q[0]
							var v: float = q[1]
							pt.append(Vector3(v, _l(u), u) if turn == 0 else Vector3(u, _l(u), v))
							nn.append((Vector3(0, -1, _ln(u)) if turn == 0 else Vector3(_ln(u), -1, 0)).normalized())
							uv.append(V(v, u * 1.4))
						M.q4(k, "m.lime", pt, nn, uv)
			# the pier in the corner, on its two sides toward the walk
			k.quad("m.wall", Vector3(-PT, 0, 0), Vector3(0, 0, 0), Vector3(0, GY, 0), Vector3(-PT, GY, 0), Vector3.BACK)
			k.quad("m.wall", Vector3(0, 0, -PT), Vector3(0, 0, 0), Vector3(0, GY, 0), Vector3(0, GY, -PT), Vector3.RIGHT)
			k.bx("m.hone", -PT - 0.7, 0.0, -PT - 0.7, 0.055, 0.22, 0.055, 0.02, "bwn")
			k.pop()
			k.sol_box(minf(ex * X, ex * (X + PT)), 0.0, minf(ez * Z, ez * (Z + PT)), maxf(ex * X, ex * (X + PT)), GY, maxf(ez * Z, ez * (Z + PT)))      # (a box in a frame that is mirrored has no size)


## the wall behind the walk: in every bay the same arch again, as deep as a hand
static func _wall_low(k: Kit, s: Dictionary) -> void:
	var ho: float = s["ho"]
	var id: String = s["id"]
	var x0 := 0.30 if id == "w" else -ho      # (south of that the stair goes up behind it)
	var run := M.Flat.new(V(x0, -T), V(ho, -T), V(0, 5))
	var t := 0.4
	var ops: Array = []
	var bays: Array = []
	for q: Array in s["arch"]:
		if (id == "e" and float(q[0]) > 0.0) or (id == "w" and float(q[0]) < 0.0):
			continue      # (there the wall has doors)
		bays.append(q)
	for q: Array in bays:
		ops.append(arch(float(q[0]) - x0, minf(float(q[1]), 8.1), BLIND, {"deep": 0.14, "nosill": true, "shut": true}))
	var blind := ops.duplicate()
	if id == "e":
		t = 1.0
		ops.append({"s": DOOR + ho, "w": 2.6, "h": 3.3, "rise": 1.75, "n": 24})
	elif id == "w":
		var f := -T + BOX
		var before := M.Flat.new(V(-ho, f), V(BOX1, f), V(0, 5))
		var doors: Array = [{"s": ho - FOOT, "w": 1.20, "h": 2.45, "rise": 1.15, "n": 16}]
		for q: Vector3 in slits():
			doors.append({"s": ho - q.z, "w": 0.34, "h": 0.74, "y": q.y, "rise": 0.42, "shut": true, "n": 10})
		M.wall(k, "m.wall", before, BOX, 0.0, V1, doors, {"revkey": "m.lime", "sillkey": "m.hone"})
		k.quad("m.wall", Vector3(BOX1, 0, f), Vector3(BOX1, 0, -T), Vector3(BOX1, V1, -T), Vector3(BOX1, V1, f), Vector3.RIGHT)
		P.mould(k, "m.hone", before, 0.0, P.skirting(0.24, 0.05), [V(ho - FOOT - 0.60, ho - FOOT + 0.60)])
		k.bx("m.hone", BOX1 - 0.02, 0.0, -T, BOX1 + 0.05, 0.24, f + 0.05, 0.010, "nbw")
	M.wall(k, "m.wall", run, t, 0.0, V1, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	for j in bays.size():
		var c: float = bays[j][0]
		var hw := minf(float(bays[j][1]), 8.1) * 0.5
		var part_ := M.Flat.new(V(c - hw - 0.02, -T - 0.14), V(c + hw + 0.02, -T - 0.14), V(0, 5))
		var mouths: Array = []
		if id == "n":
			for q: Array in HORNS:
				if absf(float(q[0]) - c) < hw:
					mouths.append(mouth(float(q[0]) - c + hw + 0.02))
		M.wall(k, "m.lime", part_, 0.3, 0.0, V1, mouths, {"revkey": "m.lime", "sillkey": "m.hone", "solid": false})
		k.quad("m.hone", Vector3(c - hw, 0.001, -T - 0.16), Vector3(c + hw, 0.001, -T - 0.16), Vector3(c + hw, 0.001, -T + 0.01), Vector3(c - hw, 0.001, -T + 0.01), Vector3.UP)
		M.band(k, "m.terra", run, blind[j], 0.10, 0.145, -0.016, 0.0, false, 0.24)
		P.mould(k, "m.hone", part_, 0.0, P.skirting(0.24, 0.05), [], 0.10, part_.L - 0.10)
	var gaps: Array = []
	for op: Dictionary in ops:
		if float(op.get("y", 0.0)) < 0.01:
			gaps.append(V(float(op["s"]) - float(op["w"]) * 0.5, float(op["s"]) + float(op["w"]) * 0.5))
	P.mould(k, "m.hone", run, 0.0, P.skirting(0.24, 0.05), gaps)


static func mouth(s: float) -> Dictionary:
	return {"s": s, "w": 0.58, "h": 0.84, "y": 1.10, "rise": 0.62, "deep": 0.002, "n": 20}


## the little windows one passes on the stair, each beside the step it lights
static func slits() -> Array:
	return [Vector3(SXE, 2.18, 6.75), Vector3(SXE, 2.94, 5.5), Vector3(SXE, 3.70, 4.25)]


# ------------------------------------------------------------------ the gallery of those who have not decided
static func _gallery(k: Kit, _z: Variant, s: Dictionary) -> void:
	var hi: float = s["hi"]
	var ho: float = s["ho"]
	var long_: bool = s["long"]
	var id: String = s["id"]
	# its floor: boards along the walk, mitred in the corners
	M.q4(k, "f.wood", [Vector3(-hi, GY, 0), Vector3(hi, GY, 0), Vector3(ho, GY, -T), Vector3(-ho, GY, -T)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(-hi, 0), V(hi, 0), V(ho, T), V(-ho, T)])
	var l := hi if long_ else hi - 0.40
	k.sol_box(-ho if long_ else -hi, GY - 0.45, -T, ho if long_ else hi, GY, 0.0)
	k.sol_box(-l, GY - 0.24, 0.0, l, GY, 0.40)
	# its edge over the court: the ends of the joists, a slab of stone on them
	if not k.has_part("deb_joist"):
		var q := k.part("deb_joist", 60.0)
		q.bx("m.beam", -0.055, -0.075, 0.0, 0.055, 0.075, 0.30, 0.008, "n")
	var n := roundi(2.0 * hi / 0.44)
	for j in n:
		k.put("deb_joist", k.at(Vector3(-hi + 2.0 * hi * (j + 0.5) / n, GY - 0.215, 0.0)))
	P.strip(k, "m.redd", M.Flat.new(V(-hi, 0), V(hi, 0), V(0, 5)), GY - 0.42, GY - 0.31, 0.02)
	k.bx("m.hone", -l, GY - 0.14, -0.05, l, GY + 0.002, 0.40, 0.018, "n" + ("" if long_ else "ew"))
	# the rail: hourglasses side by side
	var zr := 0.20
	var hr := hi - zr
	var posts: Array = [-hr]
	posts.append_array(s["pier"])
	posts.append(hr)
	if not k.has_part("deb_bal"):
		var q := k.part("deb_bal", 46.0)
		var pr := PackedVector2Array()
		for j in 11:
			var u := -1.0 + 0.2 * j
			pr.append(V(0.020 + 0.050 * pow(absf(u), 1.7), 0.10 + 0.74 * (0.5 + 0.5 * u)))
		q.lathe("m.beam", pr, 9)
		q.lathe("m.beam", PackedVector2Array([V(0.020, 0.455), V(0.036, 0.47), V(0.020, 0.485)]), 9)
	if not k.has_part("deb_newel"):
		var q := k.part("deb_newel", 0.0)
		q.bx("m.beam", -0.085, 0.0, -0.085, 0.085, 1.06, 0.085, 0.016, "b")
		q.bx("m.beam", -0.11, 1.06, -0.11, 0.11, 1.10, 0.11, 0.012)
		q.lathe("m.beam", PackedVector2Array([V(0.075, 1.10), V(0.045, 1.14), V(0.016, 1.19), V(0.045, 1.24), V(0.075, 1.28), V(0.075, 1.28), V(0.0, 1.30)]), 12)
	for j in posts.size():
		if long_ or (j > 0 and j < posts.size() - 1):
			k.put("deb_newel", k.at(Vector3(posts[j], GY, zr)))
	for j in posts.size() - 1:
		var a: float = float(posts[j]) + 0.085
		var b: float = float(posts[j + 1]) - 0.085
		k.bx("m.beam", a, GY + 0.05, zr - 0.05, b, GY + 0.11, zr + 0.05, 0.010, "ew")
		k.bx("deb.smooth", a, GY + 0.92, zr - 0.095, b, GY + 0.985, zr + 0.095, 0.022, "ew")
		var c := maxi(2, roundi((b - a) / 0.31))
		for i in c:
			k.put("deb_bal", k.at(Vector3(lerpf(a, b, (i + 0.5) / c), GY, zr)))
	k.sol_box(-hi, GY, zr - 0.09, hi, GY + 1.06, zr + 0.09)
	# the wall behind it: ochre lime, and red as high as a back leans
	var run := M.Flat.new(V(-ho, -T), V(ho, -T), V(0, 5))
	var parts: Array = [[run, 0.35, TOP, [], []]]
	if id == "w":      # (it stands forward where the stair comes up)
		var f := -T + BOX
		var o := -OUT - BOX0
		parts = [[M.Flat.new(V(BOX1, -T), V(ho, -T), V(0, 5)), 0.35, TOP, [], []],
			[M.Flat.new(V(BOX1, -T), V(BOX1, f), V(9, -T)), 0.10, 9.3, [], []],
			[M.Flat.new(V(BOX0, f), V(BOX1, f), V(0, 5)), BOX, 9.3, [{"s": o, "w": 1.24, "h": 2.45, "y": GY, "rise": 1.2, "n": 16}], [V(o - 0.62, o + 0.62)]],
			[M.Flat.new(V(BOX0, f), V(BOX0, -T), V(-19, -T)), 0.10, 9.3, [], []],
			[M.Flat.new(V(-ho, -T), V(BOX0, -T), V(-9, 5)), 0.35, TOP, [], []]]
		M.wall(k, "deb.ochre", M.Flat.new(V(BOX0, -T), V(BOX1, -T), V(0, 5)), 0.35, 9.2, TOP)
	for q: Array in parts:
		M.wall(k, "deb.ochre", q[0], q[1], GY, q[2], q[3], {"revkey": "m.lime", "sillkey": "m.hone", "solid": true})
		P.strip(k, "m.redd", q[0], GY, GY + 0.92, 0.010, q[4])
		P.strip(k, "m.black", q[0], GY + 0.92, GY + 0.955, 0.012, q[4])
		P.mould(k, "m.beam", q[0], GY, P.skirting(0.16, 0.035), q[4])
	# ... and what of it stands over the roof
	P.strip(k, "m.wall", run, 9.33, 9.42, 0.03)
	P.strip(k, "m.redd", run, 9.42, 9.86, 0.05)
	k.bx("m.hone", -ho, 9.86, -T, ho, TOP, -T + 0.16, 0.02, "new")
	var hb_ := ho + 0.34
	k.quad("m.hone", Vector3(-hb_, TOP, -T - 0.34), Vector3(hb_, TOP, -T - 0.34), Vector3(ho, TOP, -T), Vector3(-ho, TOP, -T), Vector3.UP)
	k.quad("m.wall", Vector3(-hb_, 8.6, -T - 0.34), Vector3(hb_, 8.6, -T - 0.34), Vector3(hb_, TOP, -T - 0.34), Vector3(-hb_, TOP, -T - 0.34), Vector3.FORWARD)      # (its back: the sun looks at that, and at nothing else)
	# posts, brackets, the beam
	if not k.has_part("deb_post"):
		var q := k.part("deb_post", 0.0)
		q.prism("m.hone", Kit.cruci(0.19, 0.19, 1, 0.03), 0.0, 0.14)
		q.bx("m.beam", -0.115, 0.14, -0.115, 0.115, 2.21, 0.115, 0.024, "tb")
		q.bx("m.terra", -0.125, 1.98, -0.125, 0.125, 2.03, 0.125, 0.010)
	if not k.has_part("deb_brack"):
		var q := k.part("deb_brack", 0.0)      # (what spreads the load on a post in this valley: a bow turned over)
		var o := PackedVector2Array([V(-0.86, 0.22), V(-0.86, 0.13), V(-0.70, 0.11), V(-0.60, 0.05), V(-0.44, 0.05), V(-0.34, 0.0), V(0.34, 0.0), V(0.44, 0.05), V(0.60, 0.05), V(0.70, 0.11), V(0.86, 0.13), V(0.86, 0.22)])
		P.slab(q, "m.beam", o, -0.105, 0.105)
		P.relief_ring(q, "m.terra", V(0, 0.10), 0.0, 0.055, 0.105, 0.115, 0.004, 14)
		q.push(q.at(Vector3.ZERO, PI))
		P.relief_ring(q, "m.terra", V(0, 0.10), 0.0, 0.055, 0.105, 0.115, 0.004, 14)
		q.pop()
	var zp := -0.30
	var at: Array = (s["pier"] as Array).duplicate()
	if long_:
		at.append_array([-hi - 0.30, hi + 0.30])
	for p: float in at:
		k.put("deb_post", k.at(Vector3(p, GY, zp)))
		k.put("deb_brack", k.at(Vector3(p, GY + 2.21, zp)))
		if absf(p) > hi:
			k.put("deb_brack", k.at(Vector3(p, GY + 2.21, zp), PI * 0.5))
		k.sol_box(p - 0.12, GY, zp - 0.12, p + 0.12, GY + 2.4, zp + 0.12)
	var hb := hi + 0.30 + (0.42 if long_ else 0.0)
	k.bx("m.beam", -hb, GY + 2.43, zp - 0.13, hb, GY + 2.71, zp + 0.13, 0.014, "" if long_ else "ew")
	# the bench: one plank after the other, all the way round
	_bench(k, s)


## where the bench runs on a side: nobody sits where the stair comes up, nor in the corners
static func benches(s: Dictionary) -> Array:
	var hi: float = s["hi"]
	if s["id"] == "w":
		return [V(-hi + 0.62, -OUT - 1.03), V(-OUT + 1.03, hi - 0.62)]
	return [V(-hi + 0.62, hi - 0.62)]


static func _bench(k: Kit, s: Dictionary) -> void:
	for b: Vector2 in benches(s):
		var n := maxi(1, roundi((b.y - b.x) / 2.9))
		for j in n:
			var x0 := lerpf(b.x, b.y, float(j) / n) + 0.004
			var x1 := lerpf(b.x, b.y, float(j + 1) / n) - 0.004
			k.bx("deb.smooth", x0, GY + 0.405, -0.86, x1, GY + 0.455, -0.50, 0.016)
		for j in n + 1:
			var x := clampf(lerpf(b.x, b.y, float(j) / n), b.x + 0.16, b.y - 0.16)
			k.bx("m.beam", x - 0.045, GY, -0.83, x + 0.045, GY + 0.405, -0.53, 0.010, "tb")
		k.bx("m.beam", b.x + 0.1, GY + 0.16, -0.70, b.y - 0.1, GY + 0.22, -0.66, 0.0, "ew")
		k.sol_box(b.x, GY, -0.86, b.y, GY + 0.455, -0.50)


# ------------------------------------------------------------------ the roof over it
static func ry(zl: float) -> float:      # the rafters' underside, zl: toward the court
	return 7.80 + (0.70 - zl) * 0.314


static func _roof(k: Kit) -> void:
	if not k.has_part("deb_raft"):
		var q := k.part("deb_raft", 0.0)
		P.slope(q, "m.beam", Vector3(0, ry(0.70) + 0.07, 0.70), Vector3(0, ry(-T) + 0.07, -T), 0.10, 0.14)
	if not k.has_part("deb_eave"):
		var q := k.part("deb_eave", 60.0)
		q.lathe_z("m.tile", Vector3.ZERO, 0.068, 0.02, 10, true)
		q.bx("m.tile", -0.06, -0.02, -0.55, 0.06, 0.062, 0.0, 0.02, "nb")
	for s: Dictionary in sides():
		k.push(s["xf"])
		var hi: float = s["hi"]
		var ho: float = s["ho"]
		var he := hi - 0.70
		var n := roundi(2.0 * he / 0.60)
		for j in n + 1:
			var x := lerpf(-he + 0.12, he - 0.12, float(j) / n)
			k.put("deb_raft", k.at(Vector3(x, 0, 0)))
		for g: float in [-1.0, 1.0]:
			for j in 6:
				var x := he + 0.42 + 0.60 * j
				var z0 := 0.70 - (x - he)
				if z0 > -T + 0.3:
					P.slope(k, "m.beam", Vector3(g * x, ry(z0) + 0.07, z0), Vector3(g * x, ry(-T) + 0.07, -T), 0.10, 0.14)
		var sl := Vector3(0, 1, 0.314).normalized()
		var y0 := ry(0.70)
		var y1 := ry(-T)
		M.q4(k, "m.plank", [Vector3(-he, y0 + 0.14, 0.70), Vector3(he, y0 + 0.14, 0.70), Vector3(ho, y1 + 0.14, -T), Vector3(-ho, y1 + 0.14, -T)], [-sl, -sl, -sl, -sl], [V(-he, 0), V(he, 0), V(ho, 4.5), V(-ho, 4.5)])
		M.q4(k, "m.tile", [Vector3(-he - 0.12, y0 + 0.21, 0.82), Vector3(he + 0.12, y0 + 0.21, 0.82), Vector3(ho, y1 + 0.26, -T), Vector3(-ho, y1 + 0.26, -T)], [sl, sl, sl, sl], [V(-he, 0), V(he, 0), V(ho, -4.5), V(-ho, -4.5)])
		k.bx("m.beam", -he - 0.05, y0 - 0.02, 0.70, he + 0.05, y0 + 0.222, 0.745, 0.0, "t")
		var u0 := y0 + 0.1944      # (and what one sees of the tiles from below, between that board and their edge)
		var u1 := u0 + 0.080 * 0.3138
		M.q4(k, "m.tile", [Vector3(-he + 0.12, u0, 0.824), Vector3(he - 0.12, u0, 0.824), Vector3(he - 0.04, u1, 0.744), Vector3(-he + 0.04, u1, 0.744)], [-sl, -sl, -sl, -sl], [V(-he, 0), V(he, 0), V(he, 0.08), V(-he, 0.08)])
		var c := roundi(2.0 * he / 0.25)
		for j in c:
			k.put("deb_eave", Transform3D(Basis(Vector3.RIGHT, 0.304), Vector3(-he + 2.0 * he * (j + 0.5) / c, y0 + 0.215, 0.83)))
		k.pop()
	for ex: float in [-1.0, 1.0]:      # where two slopes meet: what falls on both comes down here, by a chain
		for ez: float in [-1.0, 1.0]:
			var a := Vector3(ex * (X - 0.74), ry(0.70) + 0.02, ez * (Z - 0.74))
			var b := Vector3(ex * (X + T), ry(-T) + 0.02, ez * (Z + T))
			P.slope(k, "m.beam", a, b, 0.17, 0.24)


# ------------------------------------------------------------------ two doors on one wheel
static func _lobby(k: Kit, m: RefCounted, z: Variant) -> void:
	var x0 := 17.0
	var x1 := 18.8
	k.quad("m.hone", Vector3(X + T, 0.002, 6), Vector3(19.1, 0.002, 6), Vector3(19.1, 0.002, 10), Vector3(X + T, 0.002, 10), Vector3.UP)
	k.sol_floor(PackedVector2Array([V(X + T - 0.1, 6), V(19.4, 6), V(19.4, 10), V(X + T - 0.1, 10)]), 0.0, 0.6)
	var op := {"s": 2.0, "w": 2.6, "h": 3.3, "rise": 1.75, "n": 24}
	M.wall(k, "m.wall", M.Flat.new(V(x1, 6), V(x1, 10), V(17.9, 8)), 0.3, 0.0, LOBH, [op], {"revkey": "m.lime", "sillkey": "m.hone"})
	M.wall(k, "m.wall", M.Flat.new(V(x0, 6), V(x0, 10), V(17.9, 8)), 0.2, 0.0, LOBH, [op.merged({"deep": 0.002, "nosill": true})], {"revkey": "m.lime"})
	M.wall(k, "m.wall", M.Flat.new(V(x0, 6), V(x1, 6), V(17.9, 8)), 0.3, 0.0, LOBH)
	M.wall(k, "m.wall", M.Flat.new(V(x0, 10), V(x1, 10), V(17.9, 8)), 0.3, 0.0, LOBH)
	for r: Array in [[V(x0, 6), V(x1, 6)], [V(x0, 10), V(x1, 10)]]:
		var run := M.Flat.new(r[0], r[1], V(17.9, 8))
		P.strip(k, "m.redd", run, 0.0, 1.12, 0.010)
		P.strip(k, "m.black", run, 1.12, 1.155, 0.012)
		P.mould(k, "m.hone", run, 0.0, P.skirting(0.24, 0.05))
	# the light over it
	var L := [17.32, 18.48, 6.5, 9.5]
	for q: Array in [[x0, 6.0, x1, L[2]], [x0, L[3], x1, 10.0], [x0, L[2], L[0], L[3]], [L[1], L[2], x1, L[3]]]:
		k.quad("m.lime", Vector3(q[0], LOBH, q[1]), Vector3(q[2], LOBH, q[1]), Vector3(q[2], LOBH, q[3]), Vector3(q[0], LOBH, q[3]), Vector3.DOWN)
	for q: Array in [[V(L[0], L[2]), V(L[1], L[2])], [V(L[0], L[3]), V(L[1], L[3])], [V(L[0], L[2]), V(L[0], L[3])], [V(L[1], L[2]), V(L[1], L[3])]]:
		M.wall(k, "m.lime", M.Flat.new(q[0], q[1], V(17.9, 8)), 0.1, LOBH, LOBH + 0.7, [], {"solid": false})
	k.panel("p.sky", Vector3(L[0], LOBH + 0.68, L[2]), Vector3(L[1], LOBH + 0.68, L[2]), Vector3(L[1], LOBH + 0.68, L[3]), Vector3(L[0], LOBH + 0.68, L[3]), Vector3.DOWN)
	# what the doors run in: a post to either side of each, as high as they go
	for x: float in [x0, x1]:
		var g := 1.0 if x == x0 else -1.0
		for e: float in [-1.0, 1.0]:
			var zc := DOOR + e * 1.53
			k.bx("m.beam", minf(x, x + g * 0.15), 0.0, zc - 0.08, maxf(x, x + g * 0.15), 7.12, zc + 0.08, 0.012, "b" + ("w" if g > 0.0 else "e"))
			k.bx("m.brassl", minf(x + g * 0.15, x + g * 0.156), 0.9, zc - 0.02, maxf(x + g * 0.15, x + g * 0.156), 1.5, zc + 0.02, 0.0, "")
		k.bx("m.beam", minf(x, x + g * 0.17), 7.12, DOOR - 1.66, maxf(x, x + g * 0.17), 7.26, DOOR - 0.42, 0.012, "")
		k.bx("m.beam", minf(x, x + g * 0.17), 7.12, DOOR + 0.42, maxf(x, x + g * 0.17), 7.26, DOOR + 1.66, 0.012, "")
	# the axle, from wall to wall
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(WHEEL.x, WHEEL.y, 6.0)))
	k.lathe("m.iron", PackedVector2Array([V(0.045, 0.0), V(0.045, 4.0)]), 12)
	k.pop()
	for e: float in [6.0, 10.0]:
		var g := 1.0 if e < 8.0 else -1.0
		k.bx("m.beam", WHEEL.x - 0.17, WHEEL.y - 0.34, minf(e, e + g * 0.26), WHEEL.x + 0.17, WHEEL.y + 0.12, maxf(e, e + g * 0.26), 0.02, "n" if g > 0.0 else "s")
		k.push(k.at(Vector3(WHEEL.x, WHEEL.y, e + g * 0.26), 0.0 if g > 0.0 else PI))
		k.lathe_z("m.brass", Vector3.ZERO, 0.10, 0.05, 20)
		k.pop()
	# the wheel
	var w := Kit.new()
	P.wheel(w, 0.80, {"key": "m.beam", "spoke": "m.beam", "hub": "m.brass", "both": true, "d": 0.085, "rim": 0.12, "glasskey": "m.lack"})
	w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	w.lathe("m.brassl", PackedVector2Array([V(0.795, -0.055), V(0.835, -0.055), V(0.835, -0.030), V(0.806, -0.018), V(0.806, 0.018), V(0.835, 0.030), V(0.835, 0.055), V(0.795, 0.055)]), 56)
	w.pop()
	w.push(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0.0, 0.0, 0.0)))      # (a rag somebody has tied to one spoke, to see which way it has gone)
	w.tube("c.saff", PackedVector3Array([Vector3(-0.045, 0.50, 0.0), Vector3(0.0, 0.50, 0.050), Vector3(0.045, 0.50, 0.0), Vector3(0.0, 0.50, -0.050), Vector3(-0.045, 0.50, 0.0)]), 0.013, 6)
	w.pop()
	var wheel: Node3D = z.mover("Wheel", w, k.at(WHEEL))
	var over := PackedVector3Array()
	for j in 25:
		var a := PI * j / 24.0
		over.append(WHEEL + Vector3(cos(a) * WR, sin(a) * WR, 0.0))
	k.tube("m.rope", over, 0.021, 8)
	# the doors: ten boards each, and each the other's weight
	var leaves: Array = []
	for j in 2:
		var q := Kit.new()
		var key := "m.lacr" if j == 0 else "m.plank"
		for i in 10:
			q.bx(key, -1.45 + 0.29 * i, 0.03, -0.028, -1.45 + 0.29 * (i + 1), 3.42, 0.028, 0.006)
		for y: float in [0.62, 1.96, 3.18]:
			q.bx(key, -1.43, y - 0.075, 0.028, 1.43, y + 0.075, 0.060, 0.010, "n")
			for i in 5:
				q.lathe_z("m.brass", Vector3(-1.16 + 0.58 * i, y, 0.060), 0.026, 0.014, 10)
		q.bx("m.brass", -1.45, 0.0, -0.036, 1.45, 0.085, 0.036, 0.010)
		for g: float in [-1.0, 1.0]:      # its mark, on both its faces: a ring, and a ring that is not closed
			q.push(q.at(Vector3(0, 1.30, 0.029 * g), 0.0 if g > 0.0 else PI))
			_ring(q, "m.brassl", 0.30, 0.40, 0.012, 0.42 if j == 1 else 0.0)
			q.pop()
		q.tube("m.iron", PackedVector3Array([Vector3(0, 3.40, 0), Vector3(0, 3.52, 0)]), 0.022, 8, true)
		q.ball("m.rope", Vector3(0, 3.56, 0), 0.045, 9, 1.2)
		q.sol_box(-1.45, 0.0, -0.04, 1.45, 3.42, 0.04)
		var xf := Transform3D(Basis(Vector3.UP, PI * 0.5 if j == 1 else -PI * 0.5), Vector3(WHEEL.x + (WR if j == 0 else -WR), 0.0, DOOR))
		leaves.append([z.mover("Lift%s" % ["Hall", "Court"][j], q, xf, true), xf])
	var ropes: Array = []
	for j in 2:
		var q := Kit.new()
		q.pid = 0
		q.tube("m.rope", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.3, 0), Vector3(0, 2.6, 0), Vector3(0, 3.80, 0)]), 0.021, 8)
		ropes.append(z.mover("Rope%d" % j, q, k.at(Vector3(WHEEL.x + (WR if j == 0 else -WR), 3.55, DOOR))))
	_lifts(z, wheel, leaves, ropes)


## a ring on what faces +z; gap: half of what is missing of it, as an angle, at its top: what is open is open to the sky
static func _ring(q: Kit, key: String, r0: float, r1: float, d: float, gap: float) -> void:
	var n := 44
	for j in n:
		var a := PI * 0.5 + lerpf(gap, TAU - gap, float(j) / n)
		var b := PI * 0.5 + lerpf(gap, TAU - gap, float(j + 1) / n)
		var ca := V(cos(a), sin(a))
		var cb := V(cos(b), sin(b))
		q.quad(key, Vector3(ca.x * r0, ca.y * r0, d), Vector3(cb.x * r0, cb.y * r0, d), Vector3(cb.x * r1, cb.y * r1, d), Vector3(ca.x * r1, ca.y * r1, d), Vector3.BACK)
		q.quad(key, Vector3(ca.x * r1, ca.y * r1, 0), Vector3(cb.x * r1, cb.y * r1, 0), Vector3(cb.x * r1, cb.y * r1, d), Vector3(ca.x * r1, ca.y * r1, d), Vector3(ca.x, ca.y, 0))
		q.quad(key, Vector3(ca.x * r0, ca.y * r0, 0), Vector3(cb.x * r0, cb.y * r0, 0), Vector3(cb.x * r0, cb.y * r0, d), Vector3(ca.x * r0, ca.y * r0, d), Vector3(-ca.x, -ca.y, 0))
	if gap > 0.0:
		for g: float in [1.0, -1.0]:
			var c := V(cos(PI * 0.5 + gap * g), sin(PI * 0.5 + gap * g))
			q.quad(key, Vector3(c.x * r0, c.y * r0, 0), Vector3(c.x * r1, c.y * r1, 0), Vector3(c.x * r1, c.y * r1, d), Vector3(c.x * r0, c.y * r0, d), Vector3(g, 0, 0))


## d["at"]: -1: the Hall's is up; 1: the court's is
static func _lifts(z: Variant, wheel: Node3D, leaves: Array, ropes: Array) -> void:
	var host: Node = z.host
	var d := {"at": 1.0, "to": 1.0, "look": 0.0, "hall": false, "court": false, "held": 0.0, "was": 1.0}
	z.set_meta("lifts", d)
	var home: Transform3D = wheel.transform
	var place := func(at: float) -> void:
		var up := [clampf(-at, 0.0, 1.0), clampf(at, 0.0, 1.0)]      # (halfway neither is up: that is what they are for)
		var u := 0.5 + 0.5 * at
		var y := [LIFT * (1.0 - u), LIFT * u]
		for j in 2:
			var xf: Transform3D = leaves[j][1]
			(leaves[j][0] as Node3D).transform = Transform3D(xf.basis, xf.origin + Vector3(0, y[j], 0))
			for c: Node in (leaves[j][0] as Node).get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = float(y[j]) > 0.08
			var l := WHEEL.y - 3.55 - float(y[j])
			var r := ropes[j] as Node3D
			r.transform = Transform3D(Basis.from_scale(Vector3(1, maxf(l, 0.05) / 3.80, 1)), Vector3(WHEEL.x + (WR if j == 0 else -WR), 3.55 + float(y[j]), DOOR))
		wheel.transform = Transform3D(home.basis * Basis(Vector3.BACK, (0.5 - u) * LIFT / WR), home.origin)
		d["up"] = up
	place.call(1.0)
	var hall := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(18.9, 0, DOOR))
	var court := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(16.6, 0, DOOR))
	z.tick(func(dt: float) -> void:
		d["look"] = float(d["look"]) - dt
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		if float(d["look"]) <= 0.0:
			d["look"] = 0.12
			var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
			var by := absf(p.z - DOOR) < 2.2 and p.y > -0.6 and p.y < 2.4
			# who wants what: whoever is on the far side of a door that is down
			var h := by and p.x > 17.9 and p.x < 21.6
			var c := by and p.x > 13.2 and p.x <= 17.9
			var fh: bool = host.call("someone_near", (z as Node3D).transform * hall, 1.6, 1.7)
			var fc: bool = host.call("someone_near", (z as Node3D).transform * court, 1.6, 1.7)
			if float(d["held"]) <= 0.0 and absf(float(d["at"]) - float(d["to"])) < 0.001:
				var want := float(d["to"])
				if h != c:
					want = -1.0 if h else 1.0
				elif fh != fc:
					want = -1.0 if fh else 1.0
				elif fh and fc:
					want = -want
				if want != float(d["to"]):
					d["to"] = want
					d["held"] = 1.6
					host.call("sound", "wheel", (z as Node3D).transform * WHEEL, 0.55)
					host.call("sound", "rope", (z as Node3D).transform * WHEEL, 0.4)
		var at: float = d["at"]
		if at == float(d["to"]):
			return
		# they start as heavy things do, and are let down gently
		var go := 0.35 + 1.5 * sin(PI * clampf(0.5 + 0.5 * at * -signf(float(d["to"])), 0.04, 0.96))
		at = move_toward(at, d["to"], dt * go)
		d["at"] = at
		place.call(at)
		if at == float(d["to"]):
			host.call("sound", "wood", (z as Node3D).transform * Vector3(18.7 if at > 0.0 else 17.1, 0.1, DOOR), 0.6))


# ------------------------------------------------------------------ the stair in the west wall
static func tread(zz: float) -> float:      # how high one is on it
	return clampf((SZ0 - zz) / RUN * RISE + RISE, 0.0, GY) if zz < SZ0 else 0.0


static func _stair(k: Kit, _z: Variant) -> void:
	var z0 := -0.20      # its two ends
	var z1 := 11.8
	k.quad("m.hone", Vector3(SXW, 0.002, SZ0), Vector3(SXE, 0.002, SZ0), Vector3(SXE, 0.002, z1), Vector3(SXW, 0.002, z1), Vector3.UP)
	k.sol_floor(PackedVector2Array([V(SXW, HEAD), V(SXE + 0.1, HEAD), V(SXE + 0.1, z1), V(SXW, z1)]), 0.0, 0.6)
	k.stair("m.chis", (SXW + SXE) * 0.5, 0.0, SZ0, SXE - SXW, RISE, RUN, 32, {"to_edge": true})
	k.quad("m.hone", Vector3(SXW, GY, z0), Vector3(SXE, GY, z0), Vector3(SXE, GY, HEAD), Vector3(SXW, GY, HEAD), Vector3.UP)
	k.quad("m.chis", Vector3(SXW, GY - RISE, HEAD), Vector3(SXE, GY - RISE, HEAD), Vector3(SXE, GY, HEAD), Vector3(SXW, GY, HEAD), Vector3.BACK)
	k.sol_box(SXW, GY - 0.5, z0, SXE, GY, HEAD)
	# its walls
	M.wall(k, "m.lime", M.Flat.new(V(SXW, z1), V(SXW, z0), V(0, 5)), 0.3, 0.0, 8.5)
	var zm := 6.5      # (south of this the gallery's own wall stands on the line of it, over the vault: there it goes no higher than that)
	var low: Array = [{"s": z1 - FOOT, "w": 1.20, "h": 2.45, "rise": 1.15, "deep": 0.002, "nosill": true, "n": 16}]
	var high: Array = [{"s": zm - OUT, "w": 1.24, "h": 2.45, "y": GY, "rise": 1.2, "deep": 0.002, "nosill": true, "n": 16}]
	for q: Vector3 in slits():
		var op := {"s": (z1 if q.z > zm else zm) - q.z, "w": 0.34, "h": 0.74, "y": q.y, "rise": 0.42, "deep": 0.002, "nosill": true, "shut": true, "n": 10}
		(low if q.z > zm else high).append(op)
	M.wall(k, "m.lime", M.Flat.new(V(SXE, z1), V(SXE, zm), V(-20, 5)), BOX, 0.0, 5.35, low, {"revkey": "m.lime"})
	M.wall(k, "m.lime", M.Flat.new(V(SXE, zm), V(SXE, z0), V(-20, 5)), BOX, 0.0, 8.6, high, {"revkey": "m.lime"})
	M.wall(k, "m.wall", M.Flat.new(V(SXW, z1), V(SXE, z1), V(-17, 5)), 0.2, 0.0, 3.4)
	M.wall(k, "m.wall", M.Flat.new(V(SXW, z0), V(SXE, z0), V(-17, 5)), 0.12, GY - 0.3, 8.7)
	# its vault goes up with it
	var rows: Array = []
	for q: Array in [[z1 + 0.05, 0.40], [10.85, 0.40], [10.15, 0.40]]:      # (level, over the head of the door; then with the treads)
		rows.append(_bow(q[0], q[1]))
	for j in 9:
		var zz := lerpf(9.55, 2.45, j / 8.0)
		rows.append(_bow(zz, tread(zz)))
	rows.append(_bow(1.75, GY - 0.04))
	rows.append(_bow(1.15, GY + 0.40))
	rows.append(_bow(z0 - 0.05, GY + 0.40))
	k.sheet("m.lime", rows, false, -1.0)
	# a rope to hold on to
	var pts := PackedVector3Array()
	for j in 9:
		var zz := lerpf(10.25, 1.65, j / 8.0)
		pts.append(Vector3(SXW + 0.075, tread(zz) + 0.86, zz))
		if j < 8:
			pts.append(Vector3(SXW + 0.080, tread(zz - 0.5375) + 0.80, zz - 0.5375))
		k.push(k.at(Vector3(SXW, tread(zz) + 0.90, zz), PI * 0.5))
		k.lathe_z("m.brass", Vector3.ZERO, 0.034, 0.012, 12)
		k.tube("m.brass", PackedVector3Array([Vector3(0, 0, 0.01), Vector3(0, 0.0, 0.10), Vector3(0, -0.075, 0.105), Vector3(0, -0.075, 0.045)]), 0.007, 6)
		k.pop()
	k.tube("m.rope", pts, 0.019, 8, true)


static func _bow(zz: float, y: float) -> PackedVector3Array:
	var r := PackedVector3Array()
	for c in 13:
		var q := -1.0 + c / 6.0
		r.append(Vector3(lerpf(SXW - 0.01, SXE + 0.01, c / 12.0), y + 2.06 + 0.66 * (1.0 - q * q), zz))
	return r


# ------------------------------------------------------------------ what the wall hears with
static func _horns(k: Kit) -> void:
	k.push((sides()[0] as Dictionary)["xf"])
	for q: Array in HORNS:
		var a := M.Flat.new(V(float(q[0]) - 1.0, -T - 0.14), V(float(q[0]) + 1.0, -T - 0.14), V(q[0], 5))
		var b := M.Flat.new(V(float(q[1]) - 2.0, -8.62), V(float(q[1]) + 2.0, -8.62), V(q[1], 5))
		var oa := mouth(1.0)
		var ob := {"s": 2.0, "w": 2.86, "h": 4.42, "y": 1.68, "rise": 2.68, "n": 20}
		var ring := func(run: M.Run, op: Dictionary) -> PackedVector3Array:
			var pts := PackedVector3Array()
			var l := M.line(op, op["s"], 0.0)
			for e: Array in l:
				pts.append(run.p((e[0] as Vector2).x, (e[0] as Vector2).y, 0.0))
			var p0 := pts[0]
			var p1 := pts[pts.size() - 1]
			for j in range(1, 7):
				pts.append(p1.lerp(p0, j / 6.0))
			return pts
		var ra: PackedVector3Array = ring.call(a, oa)
		var rb: PackedVector3Array = ring.call(b, ob)
		var rows: Array = []
		for j in 15:
			var t := j / 14.0
			var f := (pow(6.0, t) - 1.0) / 5.0
			var row := PackedVector3Array()
			for i in ra.size():
				var p := ra[i].lerp(rb[i], f)
				p.z = lerpf(ra[i].z, rb[i].z, t)
				row.append(p)
			rows.append(row)
		k.sheet("m.lime", rows, false, -1.0)
		M.band(k, "m.brassl", a, oa, 0.0, 0.055, -0.030, 0.0, true)
		M.pane(k, "x.glassw", b, ob, 0.0, false, 2.3)
		k.bx("m.hone", float(q[0]) - 0.34, 0.0, -T - 0.14, float(q[0]) + 0.34, 0.11, -T + 0.30, 0.018, "nb")      # (for whoever is not tall)
		k.sol_box(float(q[0]) - 0.34, 0.0, -T - 0.14, float(q[0]) + 0.34, 0.11, -T + 0.30)
	k.pop()


# ------------------------------------------------------------------ what stands in the court
static var _pp: Array = []

## The pairs of those who argue: [where the one sits (x, z), which way they look (azimuth), where the other stands, which way, whose side it is on: 0 OPEN's, 1 SHUT's].
## They lie round the two rings as what a stone has done to water does: whoever comes late sits farther out; and here and there one is not where it ought to be
static func pairs() -> Array:
	if not _pp.is_empty():
		return _pp
	var fr := func(x: float) -> float: return x - floorf(x)
	for side in 2:
		var c := CO if side == 0 else CS
		var mine: Array = []
		for i in 4:
			var r: float = [4.58, 5.74, 6.90, 8.06][i]
			var d := (1.0 if side == 0 else -1.0) * (1.0 if i % 2 == 0 else -1.0)
			var a := (0.35 if side == 0 else 2.0) + 1.3 * i
			var end := a + TAU - 1.3 / r
			while a < end:
				var rr := r + 0.07 * sin(a * 7.3 + i)
				var p := c + V(cos(a * d), sin(a * d)) * rr
				var q := c + V(cos((a + 1.2 / r) * d), sin((a + 1.2 / r) * d)) * rr
				var ok := signf(p.x) == signf(c.x) and signf(q.x) == signf(c.x) and _free(p, 0.52) and _free(q, 0.36)
				for o: Array in mine:
					ok = ok and p.distance_to(o[0]) > 0.98 and p.distance_to(o[2]) > 0.98 and q.distance_to(o[0]) > 0.90 and q.distance_to(o[2]) > 0.90
				if ok:
					var u := (q - p).normalized()
					var az := rad_to_deg(atan2(u.x, -u.y))
					mine.append([p, fposmod(az, 360.0), q, fposmod(az + 180.0, 360.0), side, float(fr.call(sin(a * 57.31 + side) * 4375.85)) + (0.0 if i == 0 else 0.35)])
					a += (2.40 + 0.16 * float(fr.call(sin(a * 91.7) * 43.1))) / r
				else:
					a += 0.02
		mine.sort_custom(func(x: Array, y: Array) -> bool: return float(x[5]) < float(y[5]))      # (some have been fetched away again: twenty-four are left to each)
		_pp.append_array(mine.slice(0, 24))
	return _pp


## a cushion on which people have sat for years: sewn round the edge, drawn in between its corners, a hollow in it. v: one of two
static func _cushion(k: Kit, key: String, v := 0) -> String:
	var nm := "deb_cush%d_%s" % [v, key.replace(".", "_")]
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


static func _free(p: Vector2, r: float) -> bool:
	if absf(p.x) > X - 0.95 - r or absf(p.y) > Z - 0.75 - r * 0.8:
		return false
	if p.distance_to(CO) < R + r or p.distance_to(CS) < R + r or absf(p.x) < 0.45 + r:
		return false
	if p.distance_to(V(TREE.x, TREE.z)) < 1.55 + r:
		return false
	for w: Array in [[V(12.4, 4.4), V(9.6, 1.6)], [V(-12.4, 2.8), V(-9.8, 0.8)], [V(0.0, 8.4), V(0.0, 3.0)]]:      # (the ways in)
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, w[0], w[1])) < 0.45 + r:
			return false
	return true


static func _court(k: Kit, z: Variant) -> void:
	# the apricot, in its kerb: rubbed down where people sit who have just thought of it
	var rows: Array = []
	var pr := [[1.36, 0.0], [1.36, 0.27], [1.365, 0.275], [1.415, 0.29], [1.42, 0.38], [1.40, 0.40], [1.08, 0.40], [1.06, 0.385], [1.06, 0.24]]
	for q: Array in pr:
		var row := PackedVector3Array()
		for j in 49:
			var a := TAU * j / 48.0
			var w := exp(-pow(wrapf(a + 0.95, -PI, PI) / 0.52, 2.0)) + 0.7 * exp(-pow(wrapf(a - 0.35, -PI, PI) / 0.40, 2.0))
			var y: float = q[1]
			row.append(Vector3(cos(a) * (float(q[0]) - (0.018 * w if y > 0.28 and float(q[0]) > 1.2 else 0.0)), y - (0.034 * w if y > 0.28 else 0.0), sin(a) * float(q[0])))
		rows.append(row)
	k.push(k.at(TREE))
	k.sheet("m.hone", rows, true, -1.0)
	k.flat("m.moss", P._disc(1.08, 32), 0.285)
	k.sol_cyl(Vector3.ZERO, 1.42, 0.40)
	k.sol_cyl(Vector3.ZERO, 0.26, 2.2)
	k.pop()
	var d := Vector3(0.49, 0, -0.87)
	k.put(Flora.apricot(k, 0), Transform3D(Basis(Vector3.UP.cross(d).normalized(), 0.17) * Basis(Vector3.UP, 0.6), TREE + Vector3(0, 0.20, 0)))
	for q: Array in [[0.3, -0.6, 0], [1.6, -1.6, 1], [-0.6, 1.1, 2]]:
		k.put(Flora.petals(k, int(q[2]), 2.7, 150), k.at(TREE + Vector3(q[0], -0.012, q[1]), 0.9 * float(q[2])))
	k.put(Flora.petals(k, 3, 0.95, 120), k.at(TREE + Vector3(0, 0.285, 0)))
	_fall(z)
	# cushions: saffron round the one ring, red round the other. (Whoever changes sides takes their own along)
	var i := 0
	for q: Array in pairs():
		var c: Vector2 = q[0]
		var own := int(q[4]) == 0
		if i in [6, 19, 33, 40, 45]:
			own = not own
		k.put(_cushion(k, (["c.saff", "deb.gold", "c.saff"] if own else ["deb.red", "deb.rose", "deb.red"])[(i * 5 / 3) % 3], i % 2), k.at(Vector3(c.x, -dip(c.x, c.y) + 0.001, c.y), P.face(float(q[1]) + 7.0 * sin(i * 2.7))))
		i += 1
	# (and two that have been set face to face over the line)
	for e: float in [-1.0, 1.0]:
		k.put(_cushion(k, "deb.gold" if e > 0.0 else "deb.rose"), k.at(Vector3(0.62 * e, -0.026, -5.65), P.face(90.0 * -e)))
	# four chains for the rain, from the corners of the roof
	if not k.has_part("deb_chain"):
		var q := k.part("deb_chain", 0.0)
		q.tube("m.brz2", PackedVector3Array([Vector3(0, 0.10, 0), Vector3(0, -7.36, 0)]), 0.007, 5)
		for j in 33:
			q.push(q.at(Vector3(0, -0.12 - 0.22 * j, 0)))
			q.lathe("m.brz2", PackedVector2Array([V(0.012, -0.075), V(0.030, -0.050), V(0.046, 0.0), V(0.052, 0.012), V(0.044, 0.004), V(0.026, -0.046)]), 9)
			q.pop()
	for ex: float in [-1.0, 1.0]:
		for ez: float in [-1.0, 1.0]:
			var c := Vector3(ex * (X - 0.74), 0.0, ez * (Z - 0.74))
			k.put("deb_chain", k.at(c + Vector3(0, 7.74, 0)))
			k.push(k.at(c))
			k.lathe("m.chis", PackedVector2Array([V(0.26, 0.0), V(0.28, 0.05), V(0.38, 0.26), V(0.40, 0.33), V(0.40, 0.33), V(0.33, 0.34), V(0.33, 0.34), V(0.30, 0.24), V(0.0, 0.20)]), 26)
			k.flat("water", P._disc(0.318, 26), 0.30)
			k.pop()
			k.sol_cyl(c, 0.40, 0.34)
	# what has come down is swept together, and carried over the line, so that it may lie on both sides
	k.put(_heap(k), k.at(Vector3(1.35, -0.012, 6.35)))
	k.put(Flora.petals(k, 4, 0.8, 90), k.at(Vector3(1.35, -0.014, 6.35)))
	_broom(k, Vector3(2.05, 0.097, 6.6), 110.0, -93.3)


## petals, swept together: a heap of things that weigh nothing. It has no edge, and one breath will have it apart
static func _heap(k: Kit) -> String:
	if k.has_part("deb_heap"):
		return "deb_heap"
	var q := k.part("deb_heap", 40.0)
	k.shadeless("deb_heap")
	var high := func(x: float, zz: float) -> float:
		var a := atan2(zz, x)
		var r := V(x, zz).length() / (1.0 + 0.13 * sin(a * 3.0 + 0.7) + 0.08 * sin(a * 5.0 + 2.0))
		return 0.088 * exp(-pow(r / 0.205, 2.0)) * (1.0 + 0.15 * sin(x * 31.0 + 1.0) * sin(zz * 27.0))
	var rows: Array = []
	for j in 9:
		var row := PackedVector3Array()
		var ring := 0.002 + 0.40 * (1.0 - j / 8.0)
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			row.append(Vector3(cos(a) * ring, float(high.call(cos(a) * ring, sin(a) * ring)) - 0.003, sin(a) * ring))
		rows.append(row)
	q.sheet("deb.heap", rows, true, -1.0)
	var g := RandomNumberGenerator.new()
	g.seed = 4127
	for j in 640:
		var a := g.randf_range(0.0, TAU)
		var r := 0.44 * pow(g.randf(), 0.62)
		var c := Vector3(cos(a) * r, 0.0, sin(a) * r)
		c.y = float(high.call(c.x, c.z)) + g.randf_range(0.001, 0.007)
		var b := Basis(Vector3(cos(a * 7.0), 0.0, sin(a * 7.0)), g.randf_range(-0.7, 0.7)) * Basis(Vector3.UP, g.randf_range(0.0, TAU))
		var u := b * Vector3(0.0115, 0.0, 0.0)
		var v := b * Vector3(0.0, 0.0, 0.0092)
		q.quad("t.petal", c - u, c - v, c + u, c + v, b.y)
	return "deb_heap"


## a broom, lying, its head at p; az: which way its stick goes; tilt: 0 upright, -90 flat on the floor
static func _broom(k: Kit, p: Vector3, az: float, tilt: float) -> void:
	if not k.has_part("deb_broom"):
		var q := k.part("deb_broom", 40.0)
		q.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-0.030, 0.765, 0.0)))      # (the house's own, of birch twigs; as a ware it lies along x)
		Wares.draw("broom", q)
		q.pop()
	k.put("deb_broom", Transform3D(Basis(Vector3.UP, P.face(az)) * Basis(Vector3.RIGHT, deg_to_rad(-tilt)), p))


## what is on its way down: one mesh, many times, and its shader knows the way (shaders/ls_debate_petals.gdshader)
static func _fall(z: Variant) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_debate_petals.gdshader")
	var q := PlaneMesh.new()
	q.size = V(0.028, 0.034)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 210
	var g := RandomNumberGenerator.new()
	g.seed = 77
	for j in mm.instance_count:
		mm.set_instance_transform(j, Transform3D.IDENTITY)
		mm.set_instance_custom_data(j, Color(g.randf(), g.randf(), g.randf(), 1.0 if j % 3 == 0 else 0.0))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Petals"
	mi.multimesh = mm
	mi.material_override = s
	mi.position = TREE
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(Vector3(-4.5, 0, -5.0), Vector3(12.0, 6.0, 9.0))
	(z as Node3D).add_child(mi)
	z.set_meta("petals", s)


# ------------------------------------------------------------------ what stands along the walk
static func _walk(k: Kit, m: RefCounted, z: Variant) -> void:
	var S: Array = sides()
	# whoever comes in stands before a pier. On it: the one ring, and the other
	k.push(k.at(Vector3(X + PT, 0, 8.45), PI * 0.5))
	k.push(k.at(Vector3(0, 2.28, 0)))
	_ring(k, "m.terra", 0.24, 0.40, 0.035, 0.42)
	k.pop()
	k.push(k.at(Vector3(0, 1.30, 0)))
	_ring(k, "m.black", 0.24, 0.40, 0.035, 0.0)
	k.pop()
	k.pop()
	# benches of stone in three of the bays, for whoever only wants to listen
	for b: Array in watch():
		var s: Dictionary = S[int(b[0])]
		k.push(s["xf"])
		var x0: float = b[1]
		var x1: float = b[2]
		k.sb("m.hone", x0, 0.34, -T - 0.14, x1, 0.42, -T + 0.32, 0.022, "n")
		var n := maxi(2, roundi((x1 - x0) / 1.7))
		for j in n + 1:
			var x := lerpf(x0 + 0.22, x1 - 0.22, float(j) / n)
			k.sb("m.chis", x - 0.14, 0.0, -T - 0.14, x + 0.14, 0.34, -T + 0.24, 0.015, "nbt")
		k.pop()
	_board(k, m, z, S[1])
	_tea(k, z)
	# the judge's chair, as it stands
	k.push(k.at(Vector3(14.78, 0, -10.95), P.face(45.0)))
	k.bx("m.lacr", -0.52, 0.0, -0.40, 0.52, 0.16, 0.62, 0.02, "b")
	k.bx("m.lacr", -0.40, 0.16, -0.34, 0.40, 0.56, 0.30, 0.02, "b")
	k.bx("m.gilt", -0.41, 0.44, -0.35, 0.41, 0.48, 0.31, 0.0, "tb")
	k.bx("c.maro", -0.36, 0.56, -0.28, 0.36, 0.63, 0.29, 0.028, "b")
	for g: float in [-1.0, 1.0]:
		k.bx("m.lacr", minf(g * 0.37, g * 0.45), 0.16, -0.36, maxf(g * 0.37, g * 0.45), 1.72, -0.28, 0.012, "b")
		k.bx("m.lacr", minf(g * 0.37, g * 0.44), 0.56, 0.22, maxf(g * 0.37, g * 0.44), 0.84, 0.29, 0.010, "b")
		k.bx("m.lacr", minf(g * 0.355, g * 0.455), 0.84, -0.30, maxf(g * 0.355, g * 0.455), 0.885, 0.33, 0.012)
		k.ball("m.gilt", Vector3(g * 0.41, 1.77, -0.32), 0.05, 12)
	k.bx("m.lacr", -0.37, 0.56, -0.345, 0.37, 1.60, -0.295, 0.0, "ew")
	k.bx("m.lacr", -0.45, 1.56, -0.37, 0.45, 1.66, -0.27, 0.015)
	k.push(k.at(Vector3(0, 1.16, -0.294)))
	_ring(k, "m.gilt", 0.15, 0.20, 0.012, 0.0)
	k.pop()
	k.push(k.at(Vector3(0, 1.16, -0.346), PI))
	_ring(k, "m.gilt", 0.15, 0.20, 0.012, 0.0)
	k.pop()
	k.sol_box(-0.52, 0.0, -0.40, 0.52, 1.6, 0.62)
	k.pop()
	# in the other corner what the court is washed with, at five
	var y := 0.0
	for q: Array in [[-15.45, -11.35, 0.0], [-14.75, -11.5, 0.6]]:
		k.push(k.at(Vector3(q[0], y, q[1]), q[2]))
		k.lathe("m.pale", PackedVector2Array([V(0.0, 0.0), V(0.155, 0.0), V(0.155, 0.0), V(0.185, 0.36), V(0.185, 0.36), V(0.165, 0.36), V(0.165, 0.36), V(0.140, 0.05), V(0.0, 0.05)]), 18)
		for h: float in [0.07, 0.27]:
			k.lathe("m.iron", PackedVector2Array([V(0.158 + h * 0.083, h), V(0.163 + h * 0.083, h + 0.004), V(0.163 + h * 0.083, h + 0.026), V(0.158 + h * 0.083, h + 0.03)]), 18)
		k.flat("water", P._disc(0.165, 18), 0.22)
		k.tube("m.rope", PackedVector3Array([Vector3(-0.175, 0.33, 0), Vector3(-0.13, 0.52, 0), Vector3(0, 0.60, 0), Vector3(0.13, 0.52, 0), Vector3(0.175, 0.33, 0)]), 0.010, 6)
		k.pop()
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.19, 0.4)
	for q: Array in [[-15.72, -10.55, 268.0, -10.5], [-15.70, -10.20, 272.0, -11.2], [-15.71, -9.80, 265.0, -10.8]]:
		_broom(k, Vector3(float(q[0]) + 0.02, 0.019, q[1]), q[2], q[3])
	k.sol_box(-15.99, 0.0, -10.75, -15.46, 1.25, -9.60)
	# ... and the cushions there are too many of
	for j in 17:
		var c := j / 6
		k.put(_cushion(k, ["deb.red", "deb.rose", "deb.red", "deb.gold", "deb.red"][(j * 3) % 5], 1), k.at(Vector3(-15.62, 0.0005 + 0.0975 * (j % 6), -7.05 + 0.80 * c + 0.03 * sin(j * 5.0)), PI * 0.5 + 0.10 * sin(j * 3.1)))
	k.sol_box(-15.99, 0.0, -7.45, -15.24, 0.6, -5.05)


## the stone benches of the walk: [which side, from, to], in that side's own frame
static func watch() -> Array:
	return [[1, -11.2, -5.7], [2, -7.1, -1.1], [3, 0.95, 4.4]]


## seven questions under seven shutters; that of the day stands open (S wall, the middle bay)
static func _board(k: Kit, m: RefCounted, z: Variant, s: Dictionary) -> void:
	var f: Transform3D = s["xf"]
	k.push(f)
	var zb := -T - 0.14
	var y0 := 1.12
	var y1 := 2.30
	k.bx("m.beam", -2.50, y0 - 0.06, zb, 2.50, y0, zb + 0.13, 0.008, "n")
	k.bx("m.beam", -2.56, y1, zb, 2.56, y1 + 0.09, zb + 0.17, 0.012, "n")
	k.quad("deb.cupd", Vector3(-2.44, y0, zb + 0.02), Vector3(2.44, y0, zb + 0.02), Vector3(2.44, y1, zb + 0.02), Vector3(-2.44, y1, zb + 0.02), Vector3.BACK)
	for j in 8:
		var x := -2.45 + 0.70 * j
		k.bx("m.beam", x - 0.045, y0, zb, x + 0.045, y1, zb + 0.11, 0.006, "ntb")
	k.sol_box(-2.5, y0 - 0.2, zb, 2.5, y1, zb + 0.13)
	# a shelf under it, and two bowls to each
	k.bx("m.beam", -2.56, 0.90, zb, 2.56, 0.945, zb + 0.30, 0.010, "n")
	for x: float in [-2.2, -0.74, 0.74, 2.2]:
		k.bx("m.beam", x - 0.03, 0.66, zb, x + 0.03, 0.90, zb + 0.22, 0.008, "nt")
	k.sol_box(-2.56, 0.6, zb, 2.56, 0.945, zb + 0.30)
	for c in 2:
		var nm := "deb_dish%d" % c
		if not k.has_part(nm):
			var q := k.part(nm, 40.0)
			q.lathe("m.white" if c == 0 else "m.bas", PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.060, 0.010), V(0.108, 0.052), V(0.115, 0.070), V(0.115, 0.070), V(0.104, 0.068), V(0.085, 0.038), V(0.0, 0.018)]), 20)
		nm = "deb_peb%d" % c
		if not k.has_part(nm):
			var q := k.part(nm, 16.0)
			k.shadeless(nm)
			q.ball("m.white" if c == 0 else "m.bas", Vector3.ZERO, 0.0135, 7, 0.72)
	var g := RandomNumberGenerator.new()
	g.seed = 60
	var day := [6, 0, 1, 2, 3, 4, 5]      # (the first of them is Sanḍē's)
	var lids: Array = []
	lids.resize(7)
	var bowls: Array = []
	bowls.resize(7)
	for i in 7:
		var wd: int = day[i]
		var x := -2.10 + 0.70 * i
		P.tablet(k, m, Vector3(x, (y0 + y1) * 0.5, zb + 0.022), 0.46, ["Open", "Shut", "Even"][int(COUNT[wd][0] < COUNT[wd][1]) if COUNT[wd][0] != COUNT[wd][1] else 2], str(ASKED[wd][0]))
		var at: Array = []
		for c in 2:
			var b := Vector3(x + (0.145 if c == 1 else -0.145), 0.945, zb + 0.16)
			at.append(f * b)
			k.put("deb_dish%d" % c, k.at(b))
			var n: int = COUNT[wd][c]
			for j in n:
				var lay := 0
				var left := j
				var cap := 12
				while left >= cap:
					left -= cap
					cap = maxi(3, cap - 1)
					lay += 1
				var rr := (0.078 - 0.0045 * lay) * sqrt((left + 0.5) / cap)
				var a := left * 2.39996 + lay * 1.1
				k.put("deb_peb%d" % c, k.at(b + Vector3(cos(a) * rr, 0.034 + 0.0165 * lay + rr * rr * 2.6 * (1.0 if lay < 2 else 0.0), sin(a) * rr), g.randf_range(0, TAU)))
		bowls[wd] = at
		# the shutter: hung by its head
		var q := Kit.new()
		q.bx("m.redd", -0.295, -1.14, -0.018, 0.295, -0.02, 0.0, 0.006)
		for h: float in [-0.12, -1.04]:
			q.bx("m.beam", -0.295, h - 0.035, 0.0, 0.295, h + 0.035, 0.018, 0.006, "n")
		q.push(q.at(Vector3(0, -0.58, 0.001)))
		_ring(q, "m.brassl", 0.135, 0.185, 0.010, 0.42 if i % 2 == 0 else 0.0)
		q.pop()
		q.tube("m.iron", PackedVector3Array([Vector3(-0.29, -0.012, -0.004), Vector3(0.29, -0.012, -0.004)]), 0.007, 6)
		q.lathe_z("m.brass", Vector3(0, -1.04, 0.018), 0.020, 0.024, 10)
		var xf := f * Transform3D(Basis.IDENTITY, Vector3(x, y1, zb + 0.13))
		lids[wd] = [z.mover("Shutter%d" % wd, q, xf), xf]
	# what holds up the one that is up
	var st := Kit.new()
	st.tube("m.iron", PackedVector3Array([Vector3(0.24, -1.02, 0.0), Vector3(0.24, -0.30, 0.66)]), 0.008, 6, true)
	var stay: Node3D = z.mover("Stay", st, f * Transform3D(Basis.IDENTITY, Vector3(0, y1, zb + 0.12)))
	k.pop()
	z.set_meta("bowls", bowls)
	var now := {"wd": -1}
	z.set_meta("week", func(wd: int, _h: float) -> void:
		if wd == int(now["wd"]):
			return
		now["wd"] = wd
		for j in 7:
			var xf: Transform3D = lids[j][1]
			(lids[j][0] as Node3D).transform = xf * Transform3D(Basis(Vector3.RIGHT, -1.96 if j == wd else 0.0), Vector3.ZERO)
		var at: Transform3D = lids[wd][1]
		stay.transform = Transform3D(at.basis, at.origin))


static func _tea(k: Kit, _z: Variant) -> void:
	# a vat on its hearth, and what one drinks out of
	k.push(k.at(Vector3(-10.0, 0, 11.24)))
	k.prism("m.hone", P._disc(0.62, 20), 0.0, 0.16, {"smooth": true})
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.bx("m.chis", cos(a) * 0.40 - 0.09, 0.16, sin(a) * 0.40 - 0.09, cos(a) * 0.40 + 0.09, 0.36, sin(a) * 0.40 + 0.09, 0.02, "b")
	k.lathe("m.verd", PackedVector2Array([V(0.0, 0.34), V(0.22, 0.345), V(0.38, 0.40), V(0.475, 0.55), V(0.49, 0.72), V(0.455, 0.88), V(0.43, 0.93), V(0.43, 0.93), V(0.47, 0.94), V(0.47, 0.965), V(0.43, 0.97)]), 32)
	k.lathe("m.brass", PackedVector2Array([V(0.462, 0.955), V(0.40, 1.00), V(0.22, 1.05), V(0.05, 1.065), V(0.03, 1.09), V(0.055, 1.12), V(0.0, 1.145)]), 28)
	k.lathe("m.brass", PackedVector2Array([V(0.486, 0.66), V(0.503, 0.675), V(0.503, 0.705), V(0.486, 0.72)]), 32)
	k.lathe("m.bas", PackedVector2Array([V(0.30, 0.16), V(0.20, 0.20), V(0.0, 0.215)]), 14)
	for j in 5:
		k.ball("g.valve", Vector3(cos(j * 2.4) * 0.05 * j, 0.20, sin(j * 2.4) * 0.05 * j), 0.036, 6, 0.6)
	k.sol_cyl(Vector3.ZERO, 0.62, 1.0)
	k.pop()
	k.put(P.table(k, 1.25, 0.52, {"h": 0.60}), k.at(Vector3(-7.75, 0, 11.42)))
	k.sol_box(-8.38, 0.0, 11.15, -7.12, 0.60, 11.7)
	if not k.has_part("deb_bowl"):
		var q := k.part("deb_bowl", 24.0)
		q.lathe("m.maho", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.032, 0.012), V(0.058, 0.040), V(0.066, 0.064), V(0.066, 0.064), V(0.061, 0.063), V(0.046, 0.030), V(0.0, 0.015)]), 14)
	for j in 21:
		k.put("deb_bowl", k.at(Vector3(-8.18 + 0.155 * (j / 7), 0.603 + 0.020 * (j % 7), 11.40 + 0.02 * sin(j * 1.7)), j * 1.3))
	# the meal, in its ark
	k.put(P.chest(k, 1.05, 0.56, 0.66, "m.timb"), k.at(Vector3(-5.95, 0, 11.60), PI))
	k.sol_box(-6.5, 0.0, 11.3, -5.4, 0.66, 11.9)


# ------------------------------------------------------------------ and upstairs
const HATS := {"n": [[-10.6, -1.5, [-10.2, -9.86, -9.48, -8.1, -6.35, -5.98, -5.60, -5.27, -3.4, -2.1]], [1.5, 10.6, [2.0, 2.41, 4.6, 7.30, 7.66, 8.02, 9.9]]],
	"s": [[-10.6, -1.5, [-7.7, -7.36, -6.98, -6.62, -4.1, -2.3, -1.95]], [1.5, 10.6, [2.2, 3.9, 4.28, 4.66, 8.4]]],
	"e": [[-6.8, -1.3, [-6.4, -5.2, -4.85, -4.47, -1.8]]], "w": [[1.3, 6.4, [1.9, 2.26, 5.1]]]}


## a hat with a crest, such as people argue in: it stands on its brim, the crest runs from the front (+z) to the back
static func _hat(k: Kit, key: String) -> String:
	var nm := "deb_hat_" + key.replace(".", "_")
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 60.0)
	q.push(Transform3D(Basis.from_scale(Vector3(0.86, 1.0, 1.10)), Vector3.ZERO))
	q.lathe(key, PackedVector2Array([V(0.092, 0.0), V(0.103, 0.006), V(0.104, 0.030), V(0.097, 0.075), V(0.074, 0.118), V(0.036, 0.142), V(0.0, 0.148)]), 16)
	q.pop()
	q.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO))      # (local x is now the front)
	var out := PackedVector2Array([V(0.128, 0.052), V(0.152, 0.118), V(0.142, 0.182), V(0.100, 0.232), V(0.040, 0.250), V(-0.030, 0.232), V(-0.090, 0.180), V(-0.128, 0.110), V(-0.146, 0.036), V(-0.112, 0.030), V(-0.086, 0.090), V(-0.040, 0.130), V(0.020, 0.142), V(0.072, 0.118), V(0.100, 0.062)])
	P.relief(q, key, out, 0.0, 0.034, 0.016)
	q.push(q.at(Vector3.ZERO, PI))
	var back := PackedVector2Array()
	for j in range(out.size() - 1, -1, -1):
		back.append(V(-out[j].x, out[j].y))
	P.relief(q, key, back, 0.0, 0.034, 0.016)
	q.pop()
	q.pop()
	return nm


static func _upstairs(k: Kit) -> void:
	# what is on two needles, on the bench over the line, a little to one side: a sleeve, nearly
	k.push(k.at(Vector3(2.40, GY + 0.457, 9.08), PI))
	var rows: Array = []
	for j in 21:      # (ribbed, two and two)
		var v := j / 20.0
		var row := PackedVector3Array()
		for i in 45:
			var u := -1.0 + i / 22.0
			var hw := 0.062 + 0.022 * v + 0.004 * sin(v * 23.0)
			var lie := 0.010 + 0.012 * u * u + 0.004 * sin(v * 11.0 + u * 2.0) + 0.006 * sin(v * 5.0) * v
			row.append(Vector3(0.10 - 0.40 * v, lie + 0.0012 * cos(PI * 11.0 * u) + 0.0005 * sin(v * 190.0), u * hw + 0.010 * sin(v * 4.0)))
		rows.append(row)
	k.sheet("deb.knit", rows, false, -1.0)      # (its stuff has two sides of its own)
	for e: float in [-1.0, 1.0]:
		k.tube("m.pale", PackedVector3Array([Vector3(0.102 + 0.006 * e, 0.018, 0.075 * e), Vector3(0.118, 0.022 + 0.006 * e, -0.15 * e)]), [0.0042, 0.0032], 6, true)
	k.ball("deb.knit", Vector3(-0.40, 0.043, 0.05), 0.0415, 14)
	for j in 7:      # (the ball, wound)
		var ax := Vector3(sin(j * 2.4), cos(j * 1.7), sin(j * 0.9 + 1.0)).normalized()
		var e1 := ax.cross(Vector3(0.3, 0.2, 0.9)).normalized()
		var e2 := ax.cross(e1)
		var loop := PackedVector3Array()
		for i in 17:
			var a_ := TAU * i / 16.0
			loop.append(Vector3(-0.40, 0.043, 0.05) + (e1 * cos(a_) + e2 * sin(a_)) * 0.0405 + ax * 0.012 * sin(j * 3.1))
		k.tube("deb.knit", loop, 0.0028, 4)
	k.tube("deb.knit", PackedVector3Array([Vector3(0.10, 0.014, 0.04), Vector3(0.02, 0.005, 0.12), Vector3(-0.14, 0.004, 0.13), Vector3(-0.30, 0.004, 0.11), Vector3(-0.39, 0.012, 0.09)]), 0.0024, 5)
	k.pop()
	# hats, on a shelf over everybody's head: a hat leans to one side or the other
	for s: Dictionary in sides():
		k.push(s["xf"])
		var id: String = s["id"]
		for q: Array in HATS[id]:
			var x0: float = q[0]
			var x1: float = q[1]
			k.bx("m.beam", x0, GY + 2.00, -T, x1, GY + 2.045, -T + 0.30, 0.010, "n")
			var n := maxi(1, roundi((x1 - x0) / 1.45))
			for j in n + 1:
				var x := clampf(lerpf(x0, x1, float(j) / n), x0 + 0.10, x1 - 0.10)
				k.taper("m.beam", PackedVector2Array([V(x - 0.03, -T), V(x + 0.03, -T), V(x + 0.03, -T + 0.05), V(x - 0.03, -T + 0.05)]), GY + 1.76, PackedVector2Array([V(x - 0.03, -T), V(x + 0.03, -T), V(x + 0.03, -T + 0.25), V(x - 0.03, -T + 0.25)]), GY + 2.00)
			for j in (q[2] as Array).size():
				var x: float = (q[2] as Array)[j]
				k.put(_hat(k, "c.saff"), k.at(Vector3(x, GY + 2.046, -T + 0.155), 0.22 * sin(x * 7.7) + (PI if j % 5 == 3 else 0.0)))
		k.pop()
	# ... and the one at the end that is brushed every spring
	k.put(_hat(k, "deb.old"), k.at(Vector3(9.55, GY + 2.046, 11.845), PI + 0.10))
	# bowls that were set down beside whoever had them
	for q: Vector3 in [Vector3(-13.02, GY + 0.456, 5.3), Vector3(13.10, GY + 0.456, -2.6), Vector3(-6.2, GY + 0.456, -9.12)]:
		k.put("deb_bowl", k.at(q))


# ------------------------------------------------------------------ light
const LAMPS := [[-8.45, -10.6], [8.45, -10.6], [14.6, -4.1], [0.0, 10.6], [-14.6, 4.1]]      # every second arch
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var amber := Color(1.0, 0.70, 0.40)
	z.bounce(Vector3(0.0, 4.9, 0.0), Vector3(38.0, 11.0, 25.4), {"interior": false, "energy": 1.15, "prop": 0.66, "without": ["m.beam", "m.rope", "m.brass"]})
	z.probe(Vector3(0, 5.0, 0), Vector3(2.0 * (X + T), 10.4, 2.0 * (Z + T)), {"interior": false, "off": Vector3(0, -2.6, 0), "far": 90.0})
	z.probe(Vector3(17.9, 4.3, 8.0), Vector3(2.0, 8.8, 4.2), {"off": Vector3(0, -2.5, 0), "far": 14.0})
	# the lobby: what comes down past the wheel, and a lamp by the shutter
	z.lit(z.area(Vector3(17.9, LOBH - 0.03, 8.0), Vector3(0, -1, 0.01), 1.1, 2.9, Color(0.76, 0.86, 1.0), 5.5, 10.0, {"shadow": true, "fog": 0.6, "spec": 0.4}), "day", 0.02)
	k.put(P.sconce(k), k.at(Vector3(18.42, 1.78, 6.0)))
	z.lit(z.omni(Vector3(18.42, 1.95, 6.30), amber, 0.9, 5.0, {"fog": 0.4}), "dusk", 0.25)
	# lanterns in the walk
	for j in LAMPS.size():
		var c := Vector3(LAMPS[j][0], V1 - 0.01, LAMPS[j][1])
		k.put(P.lantern(k, 1.45, 0.25, 0.62, "deb.oil"), k.at(c))
		z.lit(z.omni(c + Vector3(0, -1.75, 0), amber, 2.1, 10.5, {"att": 1.25, "fog": 0.5, "shadow": true, "cube": true, "far": 60.0}), "night", 0.0)
	# the stair is dark at any hour
	for q: Array in [[Vector3(SXW, 1.72, FOOT + 0.2), 0.75], [Vector3(SXW, GY + 1.72, 0.12), 0.75]]:
		k.put(P.sconce(k), k.at(q[0], PI * 0.5))
		z.lit(z.omni((q[0] as Vector3) + Vector3(0.36, 0.16, 0), amber, q[1], 5.2, {"fog": 0.3, "shadow": true, "cube": true}), "night", 0.45)
	# upstairs: a lamp on the wall behind whoever sits, on each side
	for q: Array in [[0.0, -Z - T, 0.0], [0.0, Z + T, PI], [X + T, 0.0, -PI * 0.5], [-X - T + BOX, 2.4, PI * 0.5]]:
		var p := Vector3(q[0], GY + 1.75, q[1])
		k.put(P.sconce(k), k.at(p, q[2]))
		var into := Basis(Vector3.UP, q[2]) * Vector3(0, 0.18, 0.40)
		z.lit(z.omni(p + into, amber, 1.25, 8.0, {"att": 1.3, "fog": 0.4}), "night", 0.0)
	z.set_meta("airs", [{"box": AABB(Vector3(-17.8, -1.0, -12.4), Vector3(34.7, 40.0, 24.8)), "fog": 0.55}, {"box": AABB(Vector3(16.9, 0.0, 6.0), Vector3(2.3, 9.4, 4.0)), "fog": 1.6}])
	if host.has_method("with_day"):
		host.call("with_day", "p.sky", "up", 1.0, 0.02)
		host.call("with_day", "deb.oil", "energy", 0.0, 1.05)


# ------------------------------------------------------------------ what there is to do
static func _do(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var at := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	var wd := func() -> int: return posmod(int(floorf(float(host.get("sim_day")))), 7)
	var fl: ShaderMaterial = (z.mats as RefCounted).call("mat", "deb.floor")
	var pet: ShaderMaterial = z.get_meta("petals")
	var st := {"t": 0.0, "side": 0, "in": 0.0, "later": [], "drip": 3.0, "talk": 1.0, "g": 0, "wet": -1.0}
	# the washing: at five; and it has dried by three
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		pet.set_shader_parameter("now", t)
		var h: float = host.get("sim_hour")
		var wet := smoothstep(4.9, 5.2, h) * (1.0 - smoothstep(11.6, 15.0, h))
		if absf(wet - float(st["wet"])) > 0.004:
			st["wet"] = wet
			fl.set_shader_parameter("wet", wet)
		for q: Array in (st["later"] as Array).duplicate():
			if t >= float(q[0]):
				(st["later"] as Array).erase(q)
				(q[1] as Callable).call()
		# what is still in the cups of the chains
		if wet > 0.25 and t > float(st["drip"]):
			st["g"] = int(st["g"]) + 1
			st["drip"] = t + 2.4 + 5.0 * absf(sin(float(st["g"]) * 12.9898))
			var i := int(st["g"]) * 5 % 4
			host.call("sound", "drop", at.call(Vector3((X - 0.74) * (1.0 if i % 2 == 0 else -1.0), 0.3, (Z - 0.74) * (1.0 if i < 2 else -1.0))), 0.35)
		# when they argue one hears it: never two at once, never for long
		var on := (h > 14.45 and h < 17.0) if int(wd.call()) == 1 else (h > 14.55 and h < 15.75)
		if on and host.get("sim") != null and int(wd.call()) != 3 and t > float(st["talk"]):
			st["g"] = int(st["g"]) + 1
			st["talk"] = t + 0.35 + 2.2 * pow(absf(sin(float(st["g"]) * 78.233)), 2.0)
			var q: Array = pairs()[int(st["g"]) * 7 % pairs().size()]
			host.call("sound", "clack", at.call(Vector3((q[2] as Vector2).x, 1.3, (q[2] as Vector2).y)), 0.30)
		# whoever stands in a ring is asked
		if not bool(host.get("walk_mode")):
			return
		var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var side := 0
		if absf(p.y) < 0.6:
			if V(p.x, p.z).distance_to(CO) < R - 0.25:
				side = 1
			elif V(p.x, p.z).distance_to(CS) < R - 0.25:
				side = 2
			elif absf(p.x) < 0.30 and absf(p.z) < 7.0:
				side = 3
		if side != int(st["side"]):
			st["side"] = side
			st["in"] = 0.0
			return
		if side == 0 or float(st["in"]) < 0.0:
			return
		var was: float = st["in"]
		st["in"] = was + dt
		# ten seconds of it. (Somebody over there has seen that one has taken a side, and claps: once from where they sit, and once standing)
		if side != 3 and int(wd.call()) != 3:
			for c: Vector2 in [V(1.2, 0.30), V(5.4, 0.48)]:
				if was < c.x and float(st["in"]) >= c.x:
					host.call("sound", "clack", at.call(Vector3((CS if side == 1 else CO).x * (1.2 if c.x < 2.0 else 0.7), 1.0, 1.6 if c.x < 2.0 else -0.8)), c.y)
		if float(st["in"]) < (6.0 if side == 3 else 10.0):
			return
		st["in"] = -1.0
		if side == 3:
			host.call("toast", "On the line", "It is as broad as a hand. One may stand here for as long as one can.\n\nThere is a bench for it upstairs.", 7.0)
			return
		var a: Array = ASKED[int(wd.call())]
		host.call("sound", "clack", at.call(Vector3((CS if side == 1 else CO).x, 1.3, 0.0)), 0.7)
		host.call("toast", a[0], a[side], 9.0)
		host.call("set_flag", "deb_side", side)
		host.call("set_flag", "deb_in%d" % side)
		if bool(host.call("has", "deb_in1")) and bool(host.call("has", "deb_in2")) and not bool(host.call("has", "answered")):
			(st["later"] as Array).append([t + 9.5, func() -> void:
				host.call("deed", "answered", "Both sides of it", "One has stood in the one and in the other, and has walked across to do it. Nothing more is asked of anybody.\n\nSomebody is thanking somebody, over by the tree.")])
	)
	# a clap
	for e: float in [1.0, -1.0]:
		var c := Vector3(6.4 * e, 1.2, 0.0)
		z.use(c, "Clap", func(_c: Dictionary) -> bool:
			var t: float = st["t"]
			host.call("sound", "clack", at.call(c), 0.9)
			(st["later"] as Array).append([t + 0.25, func() -> void: host.call("sound", "clack", at.call(Vector3(-15.0 * e, 3.0, 0.0)), 0.5)])
			pet.set_shader_parameter("clap", t + 0.3)
			if int(wd.call()) == 3:
				host.call("toast", "One clap", "On Tarsḍē that is the whole of the question. Over in the other ring somebody has thought about it, and is walking.", 7.0)
			elif not bool(host.call("has", "deb_clap")):
				host.call("set_flag", "deb_clap")
				host.call("toast", "It claps back", "A quarter of a second late. One does the sum: eighty-five metres, there and back.\n\nThe court is thirty-two metres long.", 8.0)
			else:
				host.call("toast", "It claps back", "A quarter of a second late, as before. If one has not made one's point, one hears it twice.", 6.0)
			return true, {"sub": "The court will answer", "reach": 2.0, "view": 12.0, "toward": Vector3(-6.4 * e, 1.0, 0.0)})
	# the eighth
	var q := Kit.new()
	q.bx("m.redd", -0.30, -0.82, -0.018, 0.30, -0.02, 0.0, 0.006)
	for h: float in [-0.12, -0.72]:
		q.bx("m.beam", -0.30, h - 0.035, 0.0, 0.30, h + 0.035, 0.018, 0.006, "n")
	q.lathe_z("m.brass", Vector3(0, -0.72, 0.018), 0.020, 0.024, 10)
	var xf := Transform3D(Basis.IDENTITY, Vector3(17.62, 2.10, 6.105))
	k.push(k.at(Vector3(17.62, 0, 6.0)))
	k.bx("m.beam", -0.37, 2.10, 0.0, 0.37, 2.18, 0.13, 0.010, "n")
	k.bx("m.beam", -0.36, 1.20, 0.0, 0.36, 1.26, 0.10, 0.008, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("m.beam", minf(e * 0.31, e * 0.36), 1.26, 0.0, maxf(e * 0.31, e * 0.36), 2.10, 0.09, 0.006, "ntb")
	k.quad("m.brass", Vector3(-0.31, 1.26, 0.03), Vector3(0.31, 1.26, 0.03), Vector3(0.31, 2.10, 0.03), Vector3(-0.31, 2.10, 0.03), Vector3.BACK)
	k.pop()
	var lid: Node3D = z.mover("Eighth", q, xf)
	var up := {"to": 0.0, "at": 0.0}
	z.tick(func(dt: float) -> void:
		if float(up["at"]) == float(up["to"]):
			return
		up["at"] = move_toward(float(up["at"]), float(up["to"]), dt * 1.6)
		lid.transform = xf * Transform3D(Basis(Vector3.RIGHT, -1.9 * smoothstep(0.0, 1.0, float(up["at"]))), Vector3.ZERO))
	z.use(Vector3(17.62, 1.65, 6.9), "Lift the eighth shutter", func(_c: Dictionary) -> bool:
		up["to"] = 1.0 - float(up["to"])
		host.call("sound", "wood", at.call(Vector3(17.62, 1.6, 6.1)), 0.5)
		if float(up["to"]) > 0.5:
			host.call("toast", "The eighth question", "There is nothing under it but a plate of brass, rubbed bright, and somebody in it who has just come through one door and not yet through the other.\n\n*When one of them opens the other shuts.*", 9.0)
		return true, {"sub": "There are seven outside", "reach": 2.0, "toward": Vector3(17.62, 1.68, 6.05)})
	# a pebble
	var own := [Kit.new(), Kit.new()]
	var peb: Array = []
	for c in 2:
		(own[c] as Kit).ball("m.white" if c == 0 else "m.bas", Vector3.ZERO, 0.0145, 9, 0.75)
		peb.append(z.mover("Pebble%d" % c, own[c], Transform3D(Basis.IDENTITY, Vector3(0, -4, 0))))
	var bowls: Array = z.get_meta("bowls")
	z.use(Vector3(0.0, 1.2, 10.9), "Put in a pebble", func(_c: Dictionary) -> bool:
		var side: int = int(host.call("flag", "deb_side", 0))
		if side == 0:
			host.call("toast", "A dish of pebbles", "White, and black. One takes one of each, and stands there with them.\n\nPerhaps one ought to go and stand somewhere else first.", 7.0)
			return true
		var d: int = wd.call()
		(peb[side - 1] as Node3D).position = (bowls[d][side - 1] as Vector3) + Vector3(0.012, 0.066 + (0.062 if int(COUNT[d][side - 1]) > 40 else 0.0), -0.02)
		host.call("sound", "tick", at.call(bowls[d][side - 1]), 0.6)
		if d == 0 and side == 1:
			host.call("toast", "Ahead by two", "It was the porter, and now it is somebody else as well. The porter will hear of it before the door has come down.", 7.0)
		elif d == 3:
			host.call("toast", "It makes a small noise", "Two people have looked round. It is the loudest thing that anybody has said today.", 7.0)
		else:
			host.call("toast", "It makes a small noise", "One's own is quite easy to see. It is the only one that is not worn.", 7.0)
		return true, {"sub": "White, or black", "reach": 2.1, "toward": Vector3(0.0, 0.98, 12.0)})
	# the vat
	z.use(Vector3(-10.0, 1.2, 10.3), "Have a bowl of tea", func(_c: Dictionary) -> bool:
		host.call("sound", "bowl", at.call(Vector3(-10.0, 1.0, 11.2)), 0.7)
		var h: float = host.get("sim_hour")
		if h > 13.0 and h < 17.5:
			host.call("toast", "With butter in it, and salt", "Whoever has lost pours. The bowl was handed over with both hands, by somebody who is still thinking.", 7.0)
		else:
			host.call("toast", "From yesterday", "It is lukewarm. It has a skin on it, and the skin has a petal on it.", 6.0)
		return true, {"sub": "For whoever has had to speak", "reach": 2.0, "toward": Vector3(-10.0, 0.95, 11.2)})
	# the ear in the wall, and the rail
	z.lean(Vector3(0.0, 1.6, -11.0), Vector3(0.0, 1.56, -11.98), Vector3(0.0, 1.30, -30.0), "Put an eye to it", "It is wider at the other end", "From inside a wall",
		"There are five, and each grows on its way out, like a horn. What is clapped in here is heard on the road.\n\nWhat is said on the road is heard in here. It is mostly about the stairs.", {"toward": Vector3(0.0, 1.5, -12.1), "reach": 2.0})
	z.lean(Vector3(-13.0, GY + 1.55, 0.0), Vector3(-12.30, GY + 1.62, 0.0), Vector3(1.5, 0.0, 0.3), "Lean on the rail", "Both, and what is between them", "One can see both",
		"From here SHUT is nearer, and OPEN has the better light. It looks as if somebody had arranged it.\n\nOn the other side of the gallery it is the other way about.", {"toward": Vector3(-12.2, GY + 1.0, 0.0), "reach": 2.0})
	z.use(Vector3(-4.6, GY + 1.2, 10.2), "Sit with them for an hour", func(_c: Dictionary) -> bool:
		var h: float = host.get("sim_hour")
		var t := ["An hour", "Nobody came. The shade went over the line, and nobody clapped.\n\nOne has moved over, once, to where it is smoother."]
		if h > 13.6 and h < 16.2 and int(wd.call()) != 3:
			t = ["An hour", "OPEN had it, and then SHUT had it, and then somebody said a thing that both of them wrote down.\n\nOne has moved over twice. So has everybody else."]
		elif h > 20.5 or h < 5.0:
			t = ["An hour", "The giant stands where it stands. In the evening it is bright on the side of SHUT, and before day on the side of OPEN.\n\nSomebody up here has kept count of it for years. It comes out even."]
		host.call("pass_time", 1.0, t[0], t[1])
		return true, {"sub": "There is always room", "reach": 2.0, "toward": Vector3(-4.6, GY + 0.45, 9.08)})


# ------------------------------------------------------------------ who comes here, and what is kept
static func places() -> Array:
	var sit: Array = []
	var clap: Array = []
	for q: Array in pairs():
		var a: Vector2 = q[0]
		var b: Vector2 = q[2]
		sit.append([snappedf(a.x, 0.001), 0.0, snappedf(a.y, 0.001), snappedf(q[1], 0.1)])
		clap.append([snappedf(b.x, 0.001), 0.0, snappedf(b.y, 0.001), snappedf(q[3], 0.1)])
	var S := sides()
	var az := {"n": 180.0, "s": 0.0, "e": 270.0, "w": 90.0}
	var bench: Array = []
	for b: Array in watch():
		var s: Dictionary = S[int(b[0])]
		var n := int((float(b[2]) - float(b[1])) / 0.74)
		for j in n:
			var p: Vector3 = (s["xf"] as Transform3D) * Vector3(lerpf(b[1], b[2], (j + 0.5) / n), 0.0, -T + 0.10)
			bench.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), az[s["id"]]])
	var by: Array = []      # (whoever has only stopped: between the piers, on the walk's side of the arches)
	for q: Array in [["n", [-10.9, -9.6, -7.4, -3.2, -1.3, 1.5, 3.0, 7.3, 9.4, 10.7]], ["s", [-10.9, -9.8, -7.0, -2.9, 1.2, 2.6, 7.4, 9.7]], ["e", [-5.9, -4.3, -2.6, -1.4, 1.2, 2.2]], ["w", [-5.6, -3.0, 2.8, 4.0, 5.4]]]:
		for s: Dictionary in S:
			if s["id"] == q[0]:
				for x: float in q[1]:
					var p: Vector3 = (s["xf"] as Transform3D) * Vector3(x, 0.0, -PT - 0.42 - 0.18 * absf(sin(x * 3.0)))
					by.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), fposmod(float(az[q[0]]) + 14.0 * sin(x * 2.0), 360.0)])
	var up: Array = []
	for s: Dictionary in S:
		for b: Vector2 in benches(s):
			var n := int((b.y - b.x) / 0.80)
			for j in n:
				var p: Vector3 = (s["xf"] as Transform3D) * Vector3(lerpf(b.x, b.y, (j + 0.5) / n), GY, -0.68)
				up.append([snappedf(p.x, 0.001), GY, snappedf(p.z, 0.001), az[s["id"]]])
	return [
		{"id": "deb.sit", "room": "deb.court", "name": "On a cushion, for a side", "acts": ["DEBATE"], "work": "", "pose": "cushion", "h": 0.085, "at": sit},
		{"id": "deb.clap", "room": "deb.court", "name": "Standing, against it", "acts": ["DEBATE"], "work": "", "pose": "stand", "h": 0.0, "at": clap},
		{"id": "deb.rings", "room": "deb.court", "name": "In one of the rings", "acts": ["DEBATE"], "work": "", "pose": "stand", "h": 0.0, "at": [[CO.x, 0.0, CO.y, 270.0], [CS.x, 0.0, CS.y, 90.0]]},
		{"id": "deb.bench", "room": "deb.court", "name": "The stone benches", "acts": ["WATCH", "REST", "TALK"], "work": "", "pose": "sit", "h": 0.42, "at": bench},
		{"id": "deb.arches", "room": "deb.court", "name": "Under an arch", "acts": ["WATCH", "TALK"], "work": "", "pose": "stand", "h": 0.0, "at": by},
		{"id": "deb.undecided", "room": "deb.gallery", "name": "The bench of the undecided", "acts": ["WATCH", "REST"], "work": "", "pose": "sit", "h": 0.455, "at": up},
		{"id": "deb.wash", "room": "deb.court", "name": "The court, with brooms", "acts": ["WORK"], "work": "clean", "pose": "stand", "h": 0.0, "at": [[2.6, 0.0, 6.9, 250.0], [-3.2, 0.0, 6.7, 100.0], [10.9, 0.0, -5.2, 200.0], [-11.0, 0.0, -4.4, 40.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "deb.vat", "room": "deb.court", "kind": "vat", "good": "butter_tea", "kg": 240.0, "m3": 0.245, "p": [-10.0, 0.0, 11.24], "n": 1},
		{"id": "deb.ark", "room": "deb.court", "kind": "ark", "good": "tsampa", "kg": 140.0, "m3": 0.24, "p": [-5.95, 0.0, 11.60], "n": 1},
	]
