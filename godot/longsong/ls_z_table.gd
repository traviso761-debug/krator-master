extends RefCounted
## THE REFECTORY (PLAN.md, section 5; ZONES.md, `table`): the great room of the people, as large as the Hall of Forty and its opposite. That one is carried by what was
## taken away; this one is carried by nothing one can see leave the floor: nine ribs of brick get up out of the foot of the walls and meet fourteen metres up.
##   THE SECTION IS ONE LINE, drawn four times: the ribs, the webs behind them, the lunettes that let the windows in, and the windows. All of them are the heap that sand makes.
##   THE WAY IN IS THREE ROOMS AND THREE HEIGHTS: a low brick passage, an eight-sided cone with water under it, a deep door, and then the noise.
##   THE PULPIT is the second thing one sees: a prow of white lime that comes out between two ribs over the heads, gilt under its hood, always lit. The stair to it climbs behind
##   a parapet along the south wall and goes through a rib on its way.
##   TWO LINES OF STONE in the floor, a hand wide, hollow with use: the trucks run on them, from the kitchen's door to the middle of the room.
## Axes: x east, z south, y up from the floor; the hall's middle is the origin. The sun stands in the north.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")

const X := 18.0
const Z := 12.0
const T := 0.8
const BAY := 4.5
const WH := 14.6                       # the webs: their crown, and half their span
const WZ := 12.0
const RH := 13.75                      # the ribs' own line, inside it
const RZ := 10.9
const RW := 0.62
const XL := 1.94                       # half of what is clear between two ribs
const L0 := 1.0                        # a lunette: where it springs, and how high it goes from there
const L1 := 9.9
const WIN := {"w": 2.9, "y": 1.30, "h": 8.95, "rise": 5.35, "shut": true}

# the stair behind the parapet, and the prow it leads to
const PX := -2.25
const PY := 4.6
const SX0 := -10.16
const SN := 26
const RISE := PY / 26.0
const RUN := 0.27
const SX1 := SX0 + RUN * 26.0
const SZ := 11.0                       # the parapet's face; the steps lie behind it, up to the wall
const SZ0 := 11.10
const PA := 1.26                       # the prow: half its breadth where it leaves the parapet, and how far it comes out
const PB := 2.80

const LAV := Vector2(-26.0, 0.0)       # the washing place
const LR := 5.7
const LD := 5.266                      # (from its middle to a flat)

const SIGN := [5, 6, 8, 4, 7, 11, 14, 9]      # the eight houses, and the eight tables (ls_parts.gd SIGNS): wheel, hourglass, barley, water, mountain, star, seed, sun
const LINE := -1.45                    # the two lines of stone lie to the north of the middle, so that the door sees the cloth
static var TRUCKS := [["tab_vat", -12.0, LINE, 0.0], ["tab_ark", -9.6, LINE, 0.0], ["tab_ark", -6.2, LINE, PI], ["tab_vat", -3.4, LINE, PI], ["tab_ark", -0.4, LINE, 0.0], ["tab_vat", 3.3, LINE, 0.0], ["tab_ark", 5.6, LINE, 0.0],
	["tab_vat", 11.05, -3.32, 0.785], ["tab_ark", 2.2, 1.9, 2.95], ["tab_ark", 15.2, -6.0, 0.0]]      # [what, x, z, which way]; one is off its line; and the last leaves room at the hatch: its bar ends a metre and a half before the door
static var TABLES := [[-10.6, -4.1], [4.2, -4.1], [-10.6, -8.1], [4.2, -8.1], [-10.6, 4.1], [4.2, 4.1], [-10.6, 8.1], [4.2, 8.1]]      # (the first is at one's left hand as one comes in)

const NOTES := [
	{"kind": "look", "id": "bowl", "name": "A bowl with gold in it", "say": "Look at the third bowl", "sub": "At the first table, on the left", "p": Vector3(-14.95, 1.0, -3.30), "reach": 2.3, "toward": Vector3(-14.95, 0.8, -3.83), "like": "tab_mended", "seek": Vector3(-14.95, 0.76, -3.83), "r": 0.2,
		"title": "Mended", "text": "It was in four pieces once, and the joins have been drawn in gold.\n\nIt is laid out every day with the other three hundred and nineteen. Nobody keeps it for guests."},
	{"kind": "look", "id": "cloth", "name": "The cloth in the arch", "say": "Look at the cloth", "sub": "It begins at the top", "p": Vector3(11.4, 1.6, 0.0), "reach": 4.6, "wide": 0.6, "view": 40.0, "toward": Vector3(18.2, 5.4, 0.0),
		"title": "The thirty-third", "text": "A patch for each of them, when they have eaten here for the last time, cut from the robe they had on. The oldest are at the crown of the arch, and pale.\n\nWhen it comes down to the table it is folded away. Another is begun."},
	{"kind": "read", "id": "reading", "name": "The reading", "say": "Read the page", "sub": "A thread lies across it", "p": Vector3(-2.25, 5.4, 9.75), "reach": 1.7, "toward": Vector3(-2.25, 5.2, 9.1), "like": "obook", "seek": Vector3(-2.25, 5.18, 9.11), "r": 0.4, "book": "tab.reading",
		"title": "What Is Read at Table", "text": "… and in the third week of the thaw the ferryman at Tsomo mended the boat, as had been promised since the autumn. It took four nails of the ferryman's own, and two of a brother's.\n\nThe brother asked for them back on Firaiḍē. What was said then is given here as three people heard it, who do not agree. All three heard the word \"ungrate\n\n(A saffron thread is laid across the page after the seventh letter. That is where yesterday's bell found it.)"},
	{"kind": "look", "id": "soap", "name": "Eight dishes", "say": "Look at the soap", "sub": "One to a table", "p": Vector3(-28.6, 1.3, -2.6), "reach": 2.2, "toward": Vector3(-29.55, 0.6, -3.55), "box": [-30.6, 0.50, -4.7, -28.6, 0.68, -2.6],
		"title": "Eight pieces of soap", "text": "Eight pieces, put out on Manḍē, all of one size.\n\nSeven have worn down to a sliver, or near it. The novices' is the third from the left."},
	{"kind": "look", "id": "tags", "name": "Tags of wood", "say": "Look at the tags", "sub": "Three boards, for three sittings", "p": Vector3(2.25, 1.8, 10.9), "reach": 2.9, "toward": Vector3(2.25, 2.0, 12.2), "box": [0.97, 1.10, 12.14, 3.53, 2.95, 12.27],
		"title": "Nine hundred and eighty-eight", "text": "Everybody in the house who eats here has a tag, and the kitchen counts the pale ones.\n\nWhoever is away has turned theirs red side out. Those who will not be back are taken down after the last sitting, and never before it."},
	{"kind": "look", "id": "again", "name": "Seven slates", "say": "Look at the slates", "sub": "What there was, and how it was", "p": Vector3(-15.75, 1.7, 10.7), "reach": 2.8, "toward": Vector3(-15.75, 1.8, 12.1), "box": [-16.9, 1.36, 11.88, -14.6, 2.80, 12.26],
		"title": "How it was", "text": "Seven dishes for seven days, and under each two cups. A grain of barley in the left one says *again*. In the right one it says *thank you*.\n\nThe right one is always fuller. The cooks know what that means."},
	{"kind": "look", "id": "gold", "name": "A bowl in five pieces", "say": "Look at the pieces", "sub": "Set out as they will go together", "p": Vector3(6.75, 0.8, 10.6), "reach": 2.2, "toward": Vector3(6.65, 0.42, 11.34), "box": [6.42, 0.40, 11.16, 6.86, 0.50, 11.52],
		"title": "In five", "text": "Lacquer, gold, a brush with eleven hairs. It takes a month, and most of that is waiting.\n\nTurning a new one takes a morning. This has been pointed out."},
	{"kind": "look", "id": "left", "name": "What guests leave", "say": "Look along the shelves", "sub": "Under their bowls, mostly", "p": Vector3(15.6, 1.7, 10.9), "reach": 2.6, "toward": Vector3(15.75, 1.8, 12.1), "box": [14.6, 1.36, 11.88, 16.9, 2.55, 12.24],
		"title": "Left under a bowl", "text": "A cog, a lens, the flag of somewhere that has since changed its flag. Guests leave these behind when they get up, and are gone before anybody can run after them.\n\nNone of it was declared at the gate."},
	{"kind": "look", "id": "feet", "name": "The rail under the table", "say": "Look under the table", "sub": "Where feet go", "p": Vector3(4.49, 0.7, 2.95), "reach": 2.1, "toward": Vector3(4.49, 0.2, 3.83), "box": [4.10, 0.08, 3.74, 10.10, 0.21, 3.92],
		"title": "Two hollows", "text": "Two hollows to every place, all the way along the rail, from everybody's heels.\n\nAt the tenth place there is one. It has been the same person for forty years."},
	{"kind": "look", "id": "abbot", "name": "A flat cushion", "say": "Look at the cushion", "sub": "Nobody else has one", "p": Vector3(-12.63, 0.9, -9.45), "reach": 2.0, "toward": Vector3(-12.63, 0.47, -8.83), "like": "tab_pad", "seek": Vector3(-12.63, 0.46, -8.83), "r": 0.3,
		"title": "Wherever a bowl is left", "text": "Brown felt, and thin. Yesterday it was at the table by the stair, and on Manḍē at the first.\n\nIts owner sits wherever a bowl is left over, and asks how the food is. The novices on either side find out afterwards who it was."},
	{"kind": "look", "id": "rim0", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(-6.25, 1.0, -3.25), "reach": 1.7, "toward": Vector3(-6.25, 0.80, -3.83), "box": [-6.38, 0.74, -3.96, -6.12, 0.90, -3.70],
		"title": "A wheel", "text": "Under the rim, burnt in, a wheel. This table is served first. It has been, ever since there was a second one."},
	{"kind": "look", "id": "rim1", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(8.55, 1.0, -3.25), "reach": 1.7, "toward": Vector3(8.55, 0.80, -3.83), "box": [8.42, 0.74, -3.96, 8.68, 0.90, -3.70],
		"title": "An hourglass", "text": "Under the rim, an hourglass. They are always the last to sit down, and have not once been late."},
	{"kind": "look", "id": "rim2", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(-6.25, 1.0, -7.25), "reach": 1.7, "toward": Vector3(-6.25, 0.80, -7.83), "box": [-6.38, 0.74, -7.96, -6.12, 0.90, -7.70],
		"title": "An ear of barley", "text": "Under the rim, an ear of barley. The novices' table. It is the only one that has crumbs."},
	{"kind": "look", "id": "rim3", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(8.55, 1.0, -7.25), "reach": 1.7, "toward": Vector3(8.55, 0.80, -7.83), "box": [8.42, 0.74, -7.96, 8.68, 0.90, -7.70],
		"title": "Water", "text": "Under the rim, three waves. Nobody at this table asks for the salt. It arrives."},
	{"kind": "look", "id": "rim4", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(-6.25, 1.0, 3.25), "reach": 1.7, "toward": Vector3(-6.25, 0.80, 3.83), "box": [-6.38, 0.74, 3.70, -6.12, 0.90, 3.96],
		"title": "A mountain", "text": "Under the rim, a mountain. The elders sit here with the windows before them and the reader's stair behind, which they need not climb."},
	{"kind": "look", "id": "rim5", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(8.55, 1.0, 3.25), "reach": 1.7, "toward": Vector3(8.55, 0.80, 3.83), "box": [8.42, 0.74, 3.70, 8.68, 0.90, 3.96],
		"title": "A star", "text": "Under the rim, a star. Those who have had the night watch sit here, and eat with their eyes shut."},
	{"kind": "look", "id": "rim6", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(-6.25, 1.0, 7.25), "reach": 1.7, "toward": Vector3(-6.25, 0.80, 7.83), "box": [-6.38, 0.74, 7.70, -6.12, 0.90, 7.96],
		"title": "A seed", "text": "Under the rim, a seed. Somebody at this table hums. It has been looked into."},
	{"kind": "look", "id": "rim7", "name": "A bowl", "say": "Look under a bowl", "sub": "Every table has its own sign", "p": Vector3(8.55, 1.0, 7.25), "reach": 1.7, "toward": Vector3(8.55, 0.80, 7.83), "box": [8.42, 0.74, 7.70, 8.68, 0.90, 7.96],
		"title": "The sun", "text": "Under the rim, a sun. The table farthest from the windows was given it, to make up."},
]

const HOLDS := [
	{"is": "basket", "id": "tab.basin", "p": Vector3(-30.86, 0.50, 0.62), "yaw": 90.0, "w": 0.50, "d": 0.36, "h": 0.30, "name": "What the basin gave back", "sub": "It is emptied on Sanḍē", "says": "Rings, mostly, and beads. One takes them off to wash, and thinks of something else.",
		"in": [{"name": "In the basket", "sub": "One should look for one's own", "with": [["beads", 2], ["soap", 1], ["key", 1]]}]},
]
const LIES := [
	["apricots", 14.93, 0.91, -3.22, 20.0, "For whoever has come farthest", 1],
	["butter", 14.68, 0.91, 3.24, -30.0, "Salted, as it is above the tree line", 1],
]

const HINTS := {
	"Take the open bowl": {"kind": "use", "id": "eat", "name": "A bowl that is not turned over", "sub": "One always stands open", "like": "tab_open", "seek": Vector3(-16.11, 0.76, 3.83), "r": 0.25},
	"Ring the bell": {"kind": "use", "id": "bell", "name": "The Table's bell", "sub": "It is quite small", "box": [-10.5, 1.0, 10.68, -10.26, 1.76, 11.1]},
	"Strike the cloud": {"kind": "use", "id": "cloud", "name": "A cloud of bronze", "sub": "It hangs in the north, and says when", "box": [-26.55, 1.25, -5.60, -25.45, 2.0, -5.35]},
	"Wash one's hands": {"kind": "use", "id": "wash", "name": "Eight mouths", "sub": "From the spring under the north wall", "box": [-27.51, 0.0, -1.51, -24.49, 1.62, 1.51]},
	"Put a grain in a cup": {"kind": "use", "id": "grain", "name": "Two cups", "sub": "Under today's slate", "box": [-16.9, 1.36, 11.88, -14.6, 1.52, 12.2]},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_table_tile.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", "brick.buff", q[1]))
	var a: Color = m.call("avg", "brick.buff")
	s.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
	s.set_shader_parameter("smoke", 0.42)
	m.call("add", "m.tv", {"mat": s, "gi": Color(0.52, 0.33, 0.17)})      # (the vault: thin tile, laid herringbone)
	var s2 := s.duplicate() as ShaderMaterial
	s2.set_shader_parameter("b", 0.105)
	s2.set_shader_parameter("jw", 0.009)
	s2.set_shader_parameter("smoke", 0.25)
	m.call("add", "m.tvs", {"mat": s2, "gi": Color(0.52, 0.33, 0.17)})      # (... and smaller, in the small rooms before it)
	LsMats.variant(m, "m.brickr", "m.brickr.rib", {"tint": "f0c48c", "gain": 1.12, "sat": 0.66, "tile": 1.7})
	LsMats.variant(m, "m.lime", "m.lime.old", {"tint": "f2e4cc", "gain": 0.88})
	var wt := ShaderMaterial.new()      # (a basin is quieter than a pond)
	wt.shader = load("res://sanctum/shaders/sn_water.gdshader")
	wt.set_shader_parameter("ripple", 0.010)
	wt.set_shader_parameter("scale", 1.7)
	wt.set_shader_parameter("rough", 0.05)
	m.call("add", "water.b", {"mat": wt, "gi": Color(0.02, 0.03, 0.04), "cast": false})
	LsMats.variant(m, "f.flag", "f.flag.wet", {"tint": "ffe0b8", "gain": 2.9, "rough_mul": 0.62})
	LsMats.variant(m, "m.brick", "m.brick.web", {"tile": 1.05, "tint": "f6e2c8", "gain": 0.86, "nscale": 0.6})
	LsMats.variant(m, "m.brick", "m.brick.pale", {"tile": 0.95, "tint": "f6d6a8", "gain": 0.92, "nscale": 0.7})
	LsMats.variant(m, "m.hone", "m.hone.warm", {"tint": "f0dcb8", "gain": 0.98})
	LsMats.variant(m, "m.timb", "m.timb.wax", {"tint": "e2a874", "gain": 1.05, "rough_mul": 0.58, "rough_add": 0.04, "nscale": 0.35})
	LsMats.variant(m, "m.brass", "m.brass.cop", {"tint": "f0a070", "gain": 0.95, "rough_add": 0.06})
	LsMats.variant(m, "f.wood", "f.table", {"tint": "ffdcae", "gain": 1.75})
	var st := ShaderMaterial.new()
	st.shader = load("res://longsong/shaders/ls_table_steam.gdshader")
	m.call("add", "m.steam", {"mat": st, "cast": false, "gi": Color(0, 0, 0)})
	for q: Array in [["m.soup", -1.0], ["m.soup.cold", 1.0]]:
		var sm := ShaderMaterial.new()
		sm.shader = load("res://longsong/shaders/ls_table_bowl.gdshader")
		sm.set_shader_parameter("kind", q[1])
		m.call("add", q[0], {"mat": sm, "gi": Color(0.42, 0.27, 0.13)})
	for q: Array in [["c.pat0", "e0cba6", 2.4], ["c.pat1", "dca066", 2.4], ["c.pat2", "dc7c30", 2.5], ["c.pat3", "ee7c14", 3.0], ["c.pat4", "d85c14", 2.8], ["c.pat5", "a03c1a", 2.5], ["c.pat6", "741a16", 2.8], ["c.pat7", "f2982c", 3.0]]:
		LsMats.variant(m, "c.saff", q[0], {"tint": q[1], "gain": q[2]})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(-34.3, 0.1, 8.3), -45.0])
	_floor(k)
	_walls(k)
	_ribs(k)
	_webs(k)
	apart(k, z, WAY, func() -> void:
		_way(k)
		_lavabo(k, z))
	_stair(k)
	_pulpit(k, z)
	_tables(k, z)
	_guest_bowls(k)
	_guests(k, m, z)
	_patches(k)
	_trucks(k)
	_presses(k)
	_south(k)
	_traces(k)
	_leaves(z)
	_desk(k, z)
	_wheels(k, z)
	_light(k, m, z)
	_do(k, z)


## A ROOM'S OWN MESHES. A zone has one mesh for every stuff, and a mesh is lit by two bounce volumes at most, the neighbours' counted in: a stuff that is drawn in three rooms is
## dark in one of them. What `how` draws has its stuffs under names of its own (`m.lime` is `m.lime.way`); what shines or is seen through keeps the name the day knows it by
const WAY := ".way"
static func apart(k: Kit, z: Variant, tail: String, how: Callable) -> void:
	var all: Dictionary = k.bufs
	k.bufs = {}
	how.call()
	var mine: Dictionary = k.bufs
	k.bufs = all
	for key: String in mine:
		var b: Kit.Buf = mine[key]
		var to := key
		if key.left(2) in ["m.", "f.", "c.", "h."]:
			to = key + tail
			z.mats.call("add", to, z.mats.call("spec", key))
		if not all.has(to):
			all[to] = b
			continue
		var a: Kit.Buf = all[to]
		var o := a.v.size()
		a.v.append_array(b.v)
		a.n.append_array(b.n)
		a.t.append_array(b.t)
		a.u.append_array(b.u)
		for j in b.i:
			a.i.append(o + j)


## the stuffs a volume's bake is to leave out, in the rooms that have names of their own as well
static func tails(keys: Array, with: Array) -> Array:
	var out := keys.duplicate()
	for t: String in with:
		for q: String in keys:
			out.append(q + t)
	return out


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


# ------------------------------------------------------------------ the lines
static func web(z: float) -> float:
	return WH * (1.0 - z * z / (WZ * WZ))


## a lunette's crown over u, from the middle of its bay; and how far in from the middle of the room it is cut there
static func lune(u: float) -> float:
	return L0 + L1 * (1.0 - u * u / (XL * XL))


static func groin(u: float) -> float:
	return WZ * sqrt(maxf(0.0, 1.0 - lune(u) / WH))


static func bay(b: int) -> float:
	return -15.75 + BAY * b


## how long a parabola of (h, r) is from its crown to z
static func arc(z: float, h: float, r: float) -> float:
	var a := 2.0 * h / (r * r)
	return 0.5 * z * sqrt(1.0 + a * a * z * z) + asinh(a * z) / (2.0 * a)


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit) -> void:
	var xs: Array = [-X, X]
	var zs: Array = [-Z, Z]
	for t: Array in TABLES:
		for q: float in [-6.2, 6.2]:
			if not xs.has(float(t[0]) + q):
				xs.append(float(t[0]) + q)
		for q: float in [-1.12, 1.12]:
			if not zs.has(float(t[1]) + q):
				zs.append(float(t[1]) + q)
	xs.sort()
	zs.sort()
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var c := Vector2((float(xs[i]) + float(xs[i + 1])) * 0.5, (float(zs[j]) + float(zs[j + 1])) * 0.5)
			var on := false
			for t: Array in TABLES:
				on = on or absf(c.x - float(t[0])) < 6.2 and absf(c.y - float(t[1])) < 1.12
			if on:
				k.flat("f.table", R(float(xs[i]) + 0.06, float(zs[j]) + 0.06, float(xs[i + 1]) - 0.06, float(zs[j + 1]) - 0.06), 0.0)
				k.band("m.hone", R(xs[i], zs[j], xs[i + 1], zs[j + 1]), R(float(xs[i]) + 0.06, float(zs[j]) + 0.06, float(xs[i + 1]) - 0.06, float(zs[j + 1]) - 0.06), 0.0)
			else:
				k.flat("f.honey", R(xs[i], zs[j], xs[i + 1], zs[j + 1]), 0.0)
	k.sol_floor(R(-X - 1.3, -Z - T, X + 0.5, Z + T), 0.0, 0.6)
	# the two lines the trucks run on
	var way := track()
	for e: float in [-0.31, 0.31]:
		_ribbon(k, "m.hone", way, e - 0.085, e + 0.085, 0.003)


static func track() -> PackedVector2Array:
	var p := PackedVector2Array()
	var a := [Vector3(-14.4, 0, LINE), Vector3(9.1, 0, LINE), Vector3(13.65, 0, -6.0), Vector3(18.5, 0, -6.0)]
	for q: Vector3 in Kit.bend(PackedVector3Array(a), 2.4, 12):
		p.append(Vector2(q.x, q.z))
	return p


static func _ribbon(k: Kit, key: String, way: PackedVector2Array, a: float, b: float, y: float) -> void:
	var acc := 0.0
	var side := func(j: int) -> Vector2:
		var d := (way[mini(j + 1, way.size() - 1)] - way[maxi(j - 1, 0)]).normalized()
		return Vector2(-d.y, d.x)
	for j in way.size() - 1:
		var n0: Vector2 = side.call(j)
		var n1: Vector2 = side.call(j + 1)
		var p0 := way[j] + n0 * a
		var p1 := way[j + 1] + n1 * a
		var p2 := way[j + 1] + n1 * b
		var p3 := way[j] + n0 * b
		var l := way[j].distance_to(way[j + 1])
		var up := Vector3.UP
		M.q4(k, key, [Vector3(p0.x, y, p0.y), Vector3(p1.x, y, p1.y), Vector3(p2.x, y, p2.y), Vector3(p3.x, y, p3.y)], [up, up, up, up], [Vector2(acc, a), Vector2(acc + l, a), Vector2(acc + l, b), Vector2(acc, b)])
		acc += l


# ------------------------------------------------------------------ the walls
static func _walls(k: Kit) -> void:
	var mid := Vector2.ZERO
	# north: eight windows, each as high as its lunette lets it be
	var n := M.Flat.new(Vector2(-X, -Z), Vector2(X, -Z), mid)
	var ops: Array = []
	for b in 8:
		ops.append(WIN.merged({"s": X + bay(b), "fill": "p.sky", "fill_d": 0.62, "net": "x.quarry", "net_d": 0.60, "frame": ["m.beam", 0.10, 0.16, 0.36]}))
	M.wall(k, "m.lime", n, T, 0.0, 11.4, ops, {"revkey": "m.lime", "sillkey": "m.hone", "back": true})
	for op: Dictionary in ops:
		M.band(k, "m.mold", n, op, 0.0, 0.13, -0.05, 0.0, true)
	# south: the same eight, blind
	var s := M.Flat.new(Vector2(-X, Z), Vector2(X, Z), mid)
	ops = []
	for b in 8:
		var o := WIN.merged({"s": X + bay(b), "fill": "m.saff", "fill_d": 0.26, "deep": 0.26})
		if b == 1 or b == 2 or b == 3:
			var y: float = [2.7, 5.4, 7.9][b - 1]
			o["h"] = 10.25 - y
			o["y"] = y
			o["rise"] = minf(5.35, 10.25 - y)
			o["w"] = 2.9 if b == 1 else 2.0 * 1.45 * sqrt(minf(1.0, (10.25 - y) / 5.35))
		ops.append(o)
	M.wall(k, "m.lime", s, T, 0.0, 11.4, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	for op: Dictionary in ops:
		M.band(k, "m.mold", s, op, 0.0, 0.13, -0.05, 0.0, true)
	for b in 8:
		k.put(_ear(k), k.at(Vector3(bay(b), 0, Z + 0.255), PI))
	# west and east: brick, and let into it a field of lime under the same line
	for e: float in [-1.0, 1.0]:
		var w := M.Flat.new(Vector2(e * X, -Z), Vector2(e * X, Z), mid)
		var field := {"s": Z, "w": 9.6, "h": 12.3, "rise": 12.3, "nosill": true, "deep": 0.24, "n": 40}
		ops = [field]
		if e > 0.0:
			ops.append({"s": Z - 6.0, "w": 1.4, "h": 2.5, "rise": 1.35, "deep": 0.5, "nosill": true})
			ops.append({"s": Z + 6.0, "w": 1.4, "h": 2.5, "rise": 1.35, "deep": 0.42, "fill": "m.lime", "fill_d": 0.42, "shut": true})
		M.wall(k, "m.brick.web", w, 0.5, 0.0, 15.0, ops, {"revkey": "m.lime", "sillkey": "m.hone", "back": true})
		var high := {"s": Z, "w": 9.6 * sqrt(1.0 - 0.555 / 12.3), "y": 0.555, "h": 11.745, "rise": 11.745, "n": 40}      # (the same line, but its bricks begin on a stone: at the floor the outer order would run on into the door beside it)
		M.band(k, "m.brickr.rib", w, high, 0.0, 0.34, -0.10, 0.0)
		M.band(k, "m.brickr.rib", w, high, 0.34, 0.62, -0.05, 0.0)
		for q: float in [-1.0, 1.0]:
			_foot(k, e, q)
		for j in 3:      # (and again, and again, as a heap of sand shows where it stood before)
			var r := 7.9 + 0.95 * j
			var h := 13.02 + 0.20 * j
			M.band(k, "m.brickr.rib", w, {"s": Z, "w": 2.0 * r, "h": h, "rise": h, "n": 44}, 0.0, 0.13, -0.055, 0.0)
		for j in range(1, ops.size()):
			M.band(k, "m.mold", w, ops[j], 0.0, 0.10, -0.06, 0.0)
		var i := M.Flat.new(Vector2(e * (X + 0.24), -4.8), Vector2(e * (X + 0.24), 4.8), mid)
		if e < 0.0:
			var door := {"s": 4.8, "w": 3.6, "h": 5.2, "rise": 2.6, "deep": 1.125, "nosill": true}      # (the leaves have to stand open in it)
			var eye := {"s": 4.8, "w": 3.7, "y": 6.5, "h": 4.4, "rise": 3.4, "shut": true, "fill": "p.sky", "fill_d": 0.46, "net": "x.quarry", "net_d": 0.44, "frame": ["m.beam", 0.12, 0.16, 0.26]}
			M.wall(k, "m.lime.old", i, 0.56, 0.0, 12.4, [door, eye], {"revkey": "m.lime", "sillkey": "m.hone", "back": true})
			_gate(k, i, door)
			M.band(k, "m.mold", i, eye, 0.0, 0.14, -0.06, 0.0, true)
			var back := M.Flat.new(Vector2(-19.36, -1.9), Vector2(-19.36, 1.9), mid)
			M.wall(k, "m.lime", back, 0.02, 0.0, 5.3, [{"s": 1.9, "w": 2.8, "h": 4.0, "rise": 2.2, "deep": 0.02, "nosill": true}], {"solid": false})
			M.band(k, "m.mold", back, {"s": 1.9, "w": 2.8, "h": 4.0, "rise": 2.2}, 0.0, 0.09, -0.04, 0.0)
			_sleeve(k, "m.lime", -19.362, -18.79, 3.6, 5.2, 2.6)
			_sleeve(k, "m.lime", -20.25, -19.355, 2.8, 4.0, 2.2)
			for q: float in [-1.0, 1.0]:
				k.sol_box(-X, 0.0, q * 5.0 - 0.45, -X + 0.10, 2.2, q * 5.0 + 0.45)
				k.sol_box(-19.36, 0.0, minf(q * 1.8, q * 2.6), -18.3, 5.2, maxf(q * 1.8, q * 2.6))
				k.sol_box(-20.75, 0.0, minf(q * 1.4, q * 2.6), -19.36, 5.2, maxf(q * 1.4, q * 2.6))
		else:
			M.wall(k, "m.lime", i, 0.26, 0.0, 12.4, [])
			for q: float in [-1.0, 1.0]:
				k.sol_box(X - 0.10, 0.0, minf(q * 4.55, q * 5.3), X, 2.2, maxf(q * 4.55, q * 5.3))
	k.flat("m.hone.warm", R(-19.38, -1.8, -X, 1.8), 0.0)
	for q: float in [-1.0, 1.0]:      # (the wall's field lies back by a hand)
		k.flat("m.hone.warm", R(-X - 0.26, minf(q * 1.8, q * 4.82), -X, maxf(q * 1.8, q * 4.82)), 0.0)
	k.flat("m.hone.warm", R(X, -4.45, X + 0.26, 4.45), 0.151)
	for q: float in [-1.0, 1.0]:      # (the guests' step runs into the field, and ends in it)
		k.flat("m.hone.warm", R(X, minf(q * 4.45, q * 4.82), X + 0.26, maxf(q * 4.45, q * 4.82)), 0.0)
		k.quad("m.hone.warm", Vector3(X, 0, q * 4.45), Vector3(X + 0.26, 0, q * 4.45), Vector3(X + 0.26, 0.151, q * 4.45), Vector3(X, 0.151, q * 4.45), Vector3(0, 0, q))
	k.flat("m.hone", R(X, -6.7, 18.5, -5.3), 0.0)


## the stone on which an end wall's brick arch stands; to one side it is cut on the arch's line, to the other it is the jamb of the small door
static func _foot(k: Kit, e: float, q: float) -> void:
	var prof := [Vector2(0.16, 0.0), Vector2(0.16, 0.60), Vector2(0.148, 0.632), Vector2(0.115, 0.655), Vector2(0.0, 0.715)]      # (out of the wall, up)
	var at := func(p: Vector2, out: bool) -> Vector3: return Vector3(e * (X - p.x), p.y, q * (5.303 if out else 4.788 * sqrt(1.0 - p.y / 12.3)))
	for j in prof.size() - 1:
		var a: Vector2 = prof[j]
		var b: Vector2 = prof[j + 1]
		k.quad("m.hone.warm", at.call(a, false), at.call(a, true), at.call(b, true), at.call(b, false), Vector3(-e * (b.y - a.y), a.x - b.x, 0).normalized())
		for out: bool in [false, true]:
			k.quad("m.hone.warm", at.call(Vector2(0, a.y), out), at.call(a, out), at.call(b, out), at.call(Vector2(0, b.y), out), Vector3(0, 0.0 if out else -0.19, q if out else -q).normalized())
	k.sol_box(minf(e * X, e * (X - 0.16)), 0.0, minf(q * 4.75, q * 5.3), maxf(e * X, e * (X - 0.16)), 0.70, maxf(q * 4.75, q * 5.3))


## the inside of an arched passage along x: a wall's own reveal goes no deeper than the wall
static func _sleeve(k: Kit, key: String, x0: float, x1: float, w: float, h: float, rise: float) -> void:
	var l := M.line({"w": w, "h": h, "rise": rise, "n": 22}, 0.0, 0.0, 0.0)
	var acc := 0.0
	for j in l.size() - 1:
		var a: Vector2 = l[j][0]
		var b: Vector2 = l[j + 1][0]
		var ea: Vector2 = l[j][1]
		var eb: Vector2 = l[j + 1][1]
		if is_equal_approx(a.x, b.x):
			ea = Vector2(signf(a.x), 0)
			eb = ea
		var d := a.distance_to(b)
		M.q4(k, key, [Vector3(x0, a.y, a.x), Vector3(x0, b.y, b.x), Vector3(x1, b.y, b.x), Vector3(x1, a.y, a.x)], [Vector3(0, -ea.y, -ea.x), Vector3(0, -eb.y, -eb.x), Vector3(0, -eb.y, -eb.x), Vector3(0, -ea.y, -ea.x)],
			[Vector2(0, -acc), Vector2(0, -acc - d), Vector2(x1 - x0, -acc - d), Vector2(x1 - x0, -acc)])
		acc += d


## the leaves between the washing place and the hall: whoever comes, and from whichever side, they open into the hall, where there is height for them
static func _leaves(z: Variant) -> void:
	var d := P.door(z, "TableDoor", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-19.37, 0, 0)), 2.8, 4.0, {"rise": 2.2, "key": "m.lacr", "t": 0.06, "near": 2.6, "name": "the Refectory's door"})
	z.tick(func(_dt: float) -> void: d["side"] = 1.0)


static func _gate(k: Kit, run: M.Run, op: Dictionary, s := 1.0) -> void:
	M.band(k, "m.mold", run, op, 0.0, 0.10 * s, -0.10, 0.0)
	M.band(k, "m.black", run, op, 0.10 * s, 0.44 * s, -0.030, 0.0)
	M.band(k, "m.terra", run, op, 0.44 * s, 0.53 * s, -0.075, 0.0)


# ------------------------------------------------------------------ the ribs
static func _ribs(k: Kit) -> void:
	var roll := PackedVector2Array([Vector2(-0.165, 0.0), Vector2(-0.165, 0.055), Vector2(-0.085, 0.135), Vector2(0.085, 0.135), Vector2(0.165, 0.055), Vector2(0.165, 0.0)])      # (the pale order: three bricks wide)
	var whole := PackedVector2Array([Vector2(-0.31, -1.05), Vector2(-0.31, -0.06), Vector2(-0.25, 0.0), Vector2(0.25, 0.0), Vector2(0.31, -0.06), Vector2(0.31, -1.05)])
	var p := k.part("tab_rib", 0.0)
	_bend(p, "m.brickr.rib", 0.0, whole, RH, RZ)
	_bend(p, "m.brick.pale", 0.0, roll, RH, RZ)
	for i in 9:
		var x := -X + BAY * i
		var x0 := x - RW * 0.5
		var x1 := x + RW * 0.5
		var zm := SZ0 if i == 2 else 99.0
		if i == 0:
			x0 = x
			_bend(k, "m.brickr.rib", x, whole.slice(2), RH, RZ)
		elif i == 8:
			x1 = x
			_bend(k, "m.brickr.rib", x, whole.slice(0, 4), RH, RZ)
		elif i == 2:
			_bend(k, "m.brickr.rib", x, whole, RH, RZ, {"zmax": zm})
			_bend(k, "m.brick.pale", x, roll, RH, RZ)
		else:
			k.put("tab_rib", k.at(Vector3(x, 0, 0)))
		for e: float in [-1.0, 1.0]:
			for j in 3:      # (what one can walk into)
				var y0 := 1.05 * j
				var a := RZ * sqrt(1.0 - y0 / RH)
				var b := RZ * sqrt(1.0 - (y0 + 1.05) / RH)
				var s0 := minf(a + 1.0, zm if e > 0.0 else 99.0)
				var s1 := minf(b + 1.0, zm if e > 0.0 else 99.0)
				k.sol_hull(PackedVector3Array([Vector3(x0, y0, e * a), Vector3(x1, y0, e * a), Vector3(x0, y0, e * s0), Vector3(x1, y0, e * s0), Vector3(x0, y0 + 1.05, e * b), Vector3(x1, y0 + 1.05, e * b), Vector3(x0, y0 + 1.05, e * s1), Vector3(x1, y0 + 1.05, e * s1)]))
			# its foot: a stone that shoulders have polished
			var back := minf(Z, zm) if e > 0.0 else Z
			var a := x0 - (0.15 if i > 0 else 0.0)
			var b := x1 + (0.15 if i < 8 else 0.0)
			var f := 0.11
			var lo := PackedVector2Array([Vector2(a, e * back), Vector2(b, e * back), Vector2(b, e * (10.45 + f)), Vector2(b - f, e * 10.45), Vector2(a + f, e * 10.45), Vector2(a, e * (10.45 + f))])
			var hi := PackedVector2Array([Vector2(a + 0.03, e * back), Vector2(b - 0.03, e * back), Vector2(b - 0.03, e * (10.12 + f)), Vector2(b - f, e * 10.12), Vector2(a + f, e * 10.12), Vector2(a + 0.03, e * (10.12 + f))])
			k.taper("m.hone.warm", lo, 0.0, hi, 0.94, {"top": true})
			var pts := PackedVector3Array()
			for q: Vector2 in lo:
				pts.append(Vector3(q.x, 0.0, q.y))
			for q: Vector2 in hi:
				pts.append(Vector3(q.x, 0.94, q.y))
			k.sol_hull(pts)


# ------------------------------------------------------------------ the webs
static func _webs(k: Kit) -> void:
	var N := 16
	var K := 34
	for b in 8:
		var c := bay(b)
		var cut := XL * sqrt(1.0 - (WH * (1.0 - SZ0 * SZ0 / (WZ * WZ)) - L0) / L1)      # (where a groin goes through the plane of the stair's parapet)
		var at: Array = []
		for i in N + 1:
			at.append(XL * 1.012 * (-1.0 + 2.0 * i / N))
		if b in [1, 2, 3]:
			at.append_array([-cut, cut])
			at.sort()
		for i in at.size() - 1:      # the great line, from one groin over the crown to the other
			var u0: float = at[i]
			var u1: float = at[i + 1]
			var g0 := groin(minf(absf(u0), XL))
			var g1 := groin(minf(absf(u1), XL))
			var over := b in [1, 2, 3]      # (behind these is the stair: nothing hangs down into it, and whoever climbs it sees the web from its other side)
			var s0 := minf(g0, SZ0) if over and lune(minf(absf(u0), XL)) < head(c + u0) else g0
			var s1 := minf(g1, SZ0) if over and lune(minf(absf(u1), XL)) < head(c + u1) else g1
			for j in K:
				var t0 := -1.0 + 2.0 * j / K
				var t1 := -1.0 + 2.0 * (j + 1) / K
				var z: Array = [(s0 if t0 > 0.0 else g0) * t0, (s1 if t0 > 0.0 else g1) * t0, (s1 if t1 > 0.0 else g1) * t1, (s0 if t1 > 0.0 else g0) * t1]
				var u: Array = [u0, u1, u1, u0]
				var p: Array = []
				var n: Array = []
				var uv: Array = []
				for q in 4:
					p.append(Vector3(c + float(u[q]), web(z[q]), z[q]))
					n.append(Vector3(0, -1, -2.0 * WH * float(z[q]) / (WZ * WZ)))
					uv.append(Vector2(float(u[q]), arc(z[q], WH, WZ)))
				M.q4(k, "m.tv", p, n, uv)
				if over and float(z[0]) > 8.6:
					for q in 4:
						n[q] = -(n[q] as Vector3)
						var back := (p[q] as Vector3) + (n[q] as Vector3).normalized() * 0.05
						p[q] = Vector3(back.x, back.y, minf(back.z, SZ0 - 0.014))
					M.q4(k, "m.brick.web", p, n, uv)
		for e: float in [-1.0, 1.0]:      # the lunettes
			for i in N:
				var u0 := XL * (-1.0 + 2.0 * i / N)
				var u1 := XL * (-1.0 + 2.0 * (i + 1) / N)
				var south := e > 0.0 and (b == 1 or b == 2 or b == 3)
				if south:      # (as far out as the vault meets the parapet's plane, and no farther)
					var ua := clampf(u0, -cut, cut)
					var ub := clampf(u1, -cut, cut)
					if ub - ua > 0.001:
						_lune(k, c, e, ua, ub, groin(ua), groin(ub), SZ0)
				else:
					_lune(k, c, e, u0, u1, groin(u0), groin(u1), Z)
				if south:      # (what lies over the stair is cut where the stair goes through)
					var a := u0
					var d := u1
					var ha := lune(a) - head(c + a)
					var hd := lune(d) - head(c + d)
					if ha < 0.0 and hd < 0.0:
						continue
					if ha < 0.0:
						a = lerpf(a, d, ha / (ha - hd))
					elif hd < 0.0:
						d = lerpf(a, d, ha / (ha - hd))
					_lune(k, c, e, a, d, SZ0, SZ0, Z)
			var line := PackedVector3Array()
			for i in 2 * N + 1:
				var q := XL * (-1.0 + 1.0 * i / N)
				if e > 0.0 and b in [1, 2, 3] and groin(q) > SZ0 - 0.06:
					continue
				line.append(Vector3(c + q, lune(q) - 0.02, e * (groin(q) - 0.01)))
			k.tube("m.brickr.rib", line, 0.055, 6)


static func _lune(k: Kit, c: float, e: float, u0: float, u1: float, g0: float, g1: float, to: float) -> void:
	var m := 4 if to - minf(g0, g1) > 2.0 else 1
	for j in m:
		var za := lerpf(g0, to, float(j) / m)
		var zb := lerpf(g1, to, float(j) / m)
		var zc := lerpf(g1, to, float(j + 1) / m)
		var zd := lerpf(g0, to, float(j + 1) / m)
		var n0 := Vector3(-2.0 * L1 * u0 / (XL * XL), -1, 0)
		var n1 := Vector3(-2.0 * L1 * u1 / (XL * XL), -1, 0)
		var v0 := arc(u0, L1, XL)
		var v1 := arc(u1, L1, XL)
		M.q4(k, "m.tv", [Vector3(c + u0, lune(u0), e * za), Vector3(c + u1, lune(u1), e * zb), Vector3(c + u1, lune(u1), e * zc), Vector3(c + u0, lune(u0), e * zd)], [n0, n1, n1, n0],
			[Vector2(e * za, v0), Vector2(e * zb, v1), Vector2(e * zc, v1), Vector2(e * zd, v0)])


# ------------------------------------------------------------------ the stair to the pulpit
## the line its steps lie on; what is over whoever climbs it; the parapet's head
static func pitch(x: float) -> float:
	return clampf((x - SX0) / RUN * RISE, 0.0, PY)


static func head(x: float) -> float:
	return pitch(x) + 2.30 if x > SX0 - 1.4 else -99.0


static func par(x: float) -> float:
	return pitch(x) + 0.98 if x < SX1 + 0.02 else PY + 0.92


## how high the bay is open at x, at the parapet (0: inside a rib)
static func open_to(x: float) -> float:
	for b in [1, 2, 3]:
		var u := x - bay(b)
		if absf(u) < XL:
			return lune(u)
	return 0.0


static func _stair(k: Kit) -> void:
	for j in SN:
		var x := SX0 + RUN * j
		var y := RISE * (j + 1)
		k.bx("m.hone", x - 0.015, y - 0.045, SZ0, x + RUN + (0.0 if j < SN - 1 else 0.0), y, Z, 0.008, "bns")
		k.quad("m.limes", Vector3(x, y - RISE, SZ0), Vector3(x, y - RISE, Z), Vector3(x, y - 0.045, Z), Vector3(x, y - 0.045, SZ0), Vector3.LEFT)
	k.sol_hull(PackedVector3Array([Vector3(SX0 - RUN * 0.5, 0, SZ), Vector3(SX0 - RUN * 0.5, 0, Z), Vector3(SX1 - RUN, PY, SZ), Vector3(SX1 - RUN, PY, Z), Vector3(SX1, PY - 0.5, SZ), Vector3(SX1, PY - 0.5, Z), Vector3(SX0 + 0.1, -0.2, SZ), Vector3(SX0 + 0.1, -0.2, Z)]))
	# the landing
	var end := -0.62
	k.bx("m.hone", SX1 - 0.02, PY - 0.06, SZ, end, PY, Z, 0.0, "bns")
	k.sol_box(SX1 - RUN, PY - 0.5, SZ, end, PY, Z)
	# the parapet, outside and in
	var xs: Array = [SX0 - 0.12, SX1, PX - PA, PX + PA]
	for q: float in [-9.0, -4.5]:
		for e: float in [-1.0, 1.0]:
			xs.append(q + e * 0.31)
	for j in 60:
		xs.append(SX0 + 0.16 * j)
	for j in 11:
		xs.append(-1.02 + 0.04 * j)
	xs = xs.filter(func(q: float) -> bool: return q <= -0.31 and q >= SX0 - 0.121)
	xs.append(-0.31)
	xs.sort()
	for j in xs.size() - 1:
		var a: float = xs[j]
		var b: float = xs[j + 1]
		if b - a < 0.003:
			continue
		var c := (a + b) * 0.5
		var in_prow := absf(c - PX) < PA
		var y0 := PY if in_prow else par(a)
		var y1 := PY if in_prow else par(b)
		var A := func(x: float, y: float, zz: float) -> Vector3: return Vector3(x, y, zz)
		var buried := absf(c + 9.0) < 0.31 or absf(c + 4.5) < 0.31
		if not buried:
			k.face("m.lime", PackedVector3Array([A.call(a, 0, SZ), A.call(b, 0, SZ), A.call(b, y1, SZ), A.call(a, y0, SZ)]), Vector3.FORWARD)
		if not in_prow and c > SX0:
			k.face("m.lime", PackedVector3Array([A.call(a, maxf(0.0, pitch(a) - 0.2), SZ0), A.call(b, maxf(0.0, pitch(b) - 0.2), SZ0), A.call(b, y1, SZ0), A.call(a, y0, SZ0)]), Vector3.BACK)
		# through the ribs: what stands between the steps and the room
		var h0 := head(a)
		var h1 := head(b)
		var f0 := maxf(par(a), open_to(a))
		var f1 := maxf(par(b), open_to(b))
		if (c < SX1 or c > -1.02 and c < end) and (f0 < h0 or f1 < h1):      # (at the far end of the landing too, or the reader looks out over the vault)
			k.face("m.lime", PackedVector3Array([A.call(a, minf(f0, h0), SZ0), A.call(b, minf(f1, h1), SZ0), A.call(b, h1, SZ0), A.call(a, h0, SZ0)]), Vector3.BACK)
			k.face("m.lime", PackedVector3Array([A.call(a, minf(f0, h0), SZ0 - 0.012), A.call(b, minf(f1, h1), SZ0 - 0.012), A.call(b, h1, SZ0 - 0.012), A.call(a, h0, SZ0 - 0.012)]), Vector3.FORWARD)
			k.face("m.lime", PackedVector3Array([A.call(a, h0, SZ0), A.call(b, h1, SZ0), A.call(b, h1, Z), A.call(a, h0, Z)]), Vector3(0.5 if c < SX1 else 0.0, -1, 0).normalized())
	for e: float in [-1.0, 1.0]:      # (where it stops at the prow one sees how thick it is)
		k.quad("m.lime", Vector3(PX + e * PA, PY, SZ), Vector3(PX + e * PA, PY, SZ0), Vector3(PX + e * PA, PY + 0.93, SZ0), Vector3(PX + e * PA, PY + 0.93, SZ), Vector3(-e, 0, 0))
	# solid
	for q: Array in [[SX0 - 0.12, -9.0], [-9.0, -4.5], [-4.5, SX1]]:
		var pts := PackedVector3Array()
		for x: float in q:
			for zz: float in [SZ, SZ0]:
				pts.append(Vector3(x, maxf(0.0, pitch(x) - 0.6), zz))
				pts.append(Vector3(x, par(x) + 0.35, zz))
		k.sol_hull(pts)
	k.sol_box(SX0, 0.0, SZ, -0.31, 0.1, SZ0)
	k.sol_box(PX + PA, PY, SZ, -0.31, PY + 1.1, SZ0)
	k.sol_box(end, PY, SZ, end + 0.2, PY + 1.6, Z)
	k.sol_box(-9.0, 0.0, SZ, -0.31, 1.6, SZ0)
	k.sol_box(-4.5, 0.0, SZ, -0.31, 4.0, SZ0)
	# its coping, and the newel at its foot
	for q: Array in [[SX0 - 0.10, -9.0 - 0.31], [-9.0 + 0.31, -4.5 - 0.31], [-4.5 + 0.31, SX1]]:
		P.slope(k, "m.timb", Vector3(q[0], par(q[0]) + 0.03, SZ + 0.05), Vector3(q[1], par(q[1]) + 0.03, SZ + 0.05), 0.17, 0.06, true)
	k.bx("m.timb", SX1, PY + 0.92, SZ - 0.035, PX - PA + 0.01, PY + 0.98, SZ0 + 0.035, 0.008)
	k.bx("m.timb", PX + PA - 0.01, PY + 0.92, SZ - 0.035, -0.5, PY + 0.98, SZ0 + 0.035, 0.008)
	k.bx("m.hone", SX0 - 0.34, 0.0, SZ - 0.15, SX0 - 0.10, 1.22, SZ0, 0.03)
	k.sol_box(SX0 - 0.34, 0.0, SZ - 0.15, SX0 - 0.10, 1.22, SZ0)
	# the end of the landing
	k.bx("m.lime", end, PY, SZ0, end + 0.1, PY + 3.4, Z, 0.0, "enstb")


# ------------------------------------------------------------------ the pulpit
## the prow's line at s of its whole size: u from -1 to 1 along it
static func prow(u: float, s: float, y: float, d := 0.0) -> Vector3:
	return Vector3(PX + (PA * s - d) * u, y, SZ - (PB * s * s - d) * (1.0 - u * u))


static func _hull(k: Kit, key: String, lv: Array, inside := false) -> void:
	var rows: Array = []
	for q: Array in lv:      # [y, s, d]
		var row := PackedVector3Array()
		for j in 25:
			row.append(prow(-1.0 + j / 12.0, q[1], q[0], q[2] if q.size() > 2 else 0.0))
		rows.append(row)
	k.sheet(key, rows, false, 1.0 if inside else -1.0, false, true)


static func _pulpit(k: Kit, _z: Variant) -> void:
	var lv: Array = []
	for j in 19:      # it opens out of the wall as a lily does
		var t := j / 18.0
		lv.append([lerpf(2.30, PY - 0.10, t), 0.10 + 0.88 * (0.62 * pow(t, 2.3) + 0.38 * t)])
	_hull(k, "m.lime", lv)
	k.push(k.at(prow(0.0, 0.10, 2.30) + Vector3(0, 0, 0.02)))
	k.lathe("m.mold", PackedVector2Array([Vector2(0.0, -0.20), Vector2(0.05, -0.18), Vector2(0.085, -0.10), Vector2(0.05, -0.03), Vector2(0.12, 0.02), Vector2(0.13, 0.05), Vector2(0.0, 0.07)]), 16)
	k.pop()
	_hull(k, "m.lime", [[PY - 0.02, 1.0], [PY + 0.86, 1.03]])
	_hull(k, "m.timb", [[PY, 1.0, 0.09], [PY + 0.86, 1.03, 0.09]], true)
	# its floor, its lip, its rail
	var fl := PackedVector2Array()
	for j in 25:
		var p := prow(-1.0 + j / 12.0, 1.0, 0.0, 0.05)
		fl.append(Vector2(p.x, p.z))
	k.flat("f.wood", fl, PY + 0.001)
	k.sol_floor(fl, PY, 0.3)
	for j in 24:
		var a := prow(-1.0 + j / 12.0, 1.0, PY)
		var b := prow(-1.0 + (j + 1) / 12.0, 1.0, PY)
		k.sol_hull(PackedVector3Array([a, b, a + Vector3(0, 1.1, 0), b + Vector3(0, 1.1, 0), a + Vector3(0, 0, 0.10), b + Vector3(0, 0, 0.10), a + Vector3(0, 1.1, 0.10), b + Vector3(0, 1.1, 0.10)]))
	var rail := PackedVector3Array()
	var lip := PackedVector3Array()
	for j in 25:
		rail.append(prow(-1.0 + j / 12.0, 1.03, PY + 0.89, 0.045))
		lip.append(prow(-1.0 + j / 12.0, 1.0, PY - 0.06, -0.01))
	k.tube("m.timb", rail, 0.055, 8)
	k.tube("m.mold", lip, 0.065, 8)
	# the hood, gilt inside
	var hd: Array = []
	for j in 11:
		var t := j / 10.0
		hd.append([PY + 2.35 + 1.55 * t, maxf(0.02, 1.08 * sqrt(1.0 - t))])
	_hull(k, "m.lime", hd)
	var hi: Array = []
	for j in 11:
		var t := j / 10.0
		hi.append([PY + 2.35 + 1.45 * t, maxf(0.05, 1.08 * sqrt(1.0 - t)), 0.05])
	_hull(k, "m.giltm", hi, true)
	var brim := PackedVector3Array()
	for j in 25:
		brim.append(prow(-1.0 + j / 12.0, 1.08, PY + 2.35, 0.025))
	k.tube("m.mold", brim, 0.045, 8)
	for u: float in [-0.80, -0.42, 0.42, 0.80]:
		k.tube("m.brassl", PackedVector3Array([prow(u, 1.03, PY + 0.9, 0.05), prow(u, 1.08, PY + 2.36, 0.06)]), 0.019, 7)


# ------------------------------------------------------------------ the way in
static func _way(k: Kit) -> void:
	var a := Vector2(-34.1, 8.1)
	var b := Vector2(-30.2, 4.2)
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * 1.6
	var mid := (a + b) * 0.5
	k.flat("f.brick", PackedVector2Array([a - d * 0.72 + n, b + d * 0.70 + n, b + d * 0.70 - n, a - d * 0.72 - n]), 0.0)
	k.sol_floor(PackedVector2Array([a - d * 1.1 + n * 1.3, b + d * 0.8 + n * 1.3, b + d * 0.8 - n * 1.3, a - d * 1.1 - n * 1.3]), 0.0, 0.5)
	for e: float in [-1.0, 1.0]:
		var w := M.Flat.new(a + n * e, b + n * e, mid)
		M.wall(k, "m.brick.web", w, 0.4, 0.0, 1.9, [])
		P.mould(k, "m.hone.warm", w, 0.0, P.skirting(0.30, 0.06))
		P.mould(k, "m.hone.warm", w, 1.84, P.rail(0.10, 0.06))
	M.vault(k, "m.tvs", a, b, 3.2, 1.9, 2.7)
	var o0 := {"s": 1.6, "w": 3.0, "h": 4.2, "rise": 2.3, "nosill": true}
	var o1 := {"s": 1.6, "w": 2.8, "h": 4.0, "rise": 2.2, "nosill": true, "deep": 0.35}
	M.wall(k, "m.brick.web", M.Flat.new(a + n, a - n, mid), 0.71, 0.0, 4.7, [o0], {"revkey": "m.lime"})
	# (the Round's wall is a ring and its jambs are splayed, this one is straight: a rib of stone goes round over the joint, and a sill under it)
	M.band(k, "m.hone.warm", M.Flat.new(a + n, a - n, mid), o0, -0.06, 0.12, 0.63, 0.81)
	M.band(k, "m.hone.warm", M.Flat.new(a - d * 0.81 + n, a - d * 0.81 - n, a - d * 3.0), o0, -0.06, 0.12, 0.0, 0.03)
	M.wall(k, "m.brick.web", M.Flat.new(b + n, b - n, mid), 0.35, 0.0, 4.7, [o1], {"revkey": "m.lime"})
	# what one takes off, on either hand
	var peg := k.part("tab_peg", 26.0)
	peg.tube("m.timb.wax", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0.012, 0.09), Vector3(0, 0.030, 0.115)]), 0.011, 6, true)
	k.push(k.at(Vector3(a.x, 0, a.y), -PI * 0.25))      # (from here one walks to -z, and its x is at the right hand)
	k.bx("m.hone.warm", -1.46, 0.0, 0.63, 1.46, 0.016, 0.81, 0.006, "b")
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(e * 1.6, 0, -2.76), -e * PI * 0.5))      # (its back to the wall)
		k.bx("m.timb.wax", -2.05, 1.60, 0.0, 2.05, 1.70, 0.030, 0.006, "n")
		for y: float in [0.10, 0.34]:
			k.bx("m.timb.wax", -1.55, y, 0.0, 1.55, y + 0.030, 0.30, 0.006, "n")
		for x: float in [-1.52, 0.0, 1.52]:
			k.bx("m.timb", x - 0.02, 0.0, 0.0, x + 0.02, 0.40, 0.29, 0.004, "n")
		k.sol_box(-1.55, 0.0, 0.0, 1.55, 0.40, 0.30)
		for j in 14:
			var x := -1.95 + 0.30 * j
			var h := absi(hash([j, e, "peg"]))
			k.put("tab_peg", k.at(Vector3(x, 1.65, 0.028)))
			if h % 10 < 6:
				k.put(_robe(k, ["c.maro", "c.maro", "c.saff", "c.wool", "c.maro"][h / 10 % 5], h / 50 % 3), k.at(Vector3(x, 1.655, 0.055), 0.05 * (h % 5 - 2)))
		for j in 20:
			var h := absi(hash([j, e, "shoe"]))
			if h % 7 == 0:
				continue
			var y := 0.13 if j % 2 == 0 else 0.37
			k.put(_sandal(k), k.at(Vector3(-1.42 + 0.30 * (j / 2) + 0.01 * (h % 5), y, 0.155 + 0.004 * (h % 7)), 0.05 * (h % 7 - 3)))
		k.pop()
	k.put(P.lantern(k, 0.62, 0.20, 0.46), k.at(Vector3(0, 4.56, -2.76)))
	k.pop()


# ------------------------------------------------------------------ the washing place
static func corner(j: int, r := LR) -> Vector2:
	var a := deg_to_rad(22.5 + 45.0 * j)
	return LAV + Vector2(sin(a), -cos(a)) * r


static func cone(r: float) -> float:
	return 3.1 + 5.9 * (1.0 - pow(r / LD, 1.35))


## the web over a door. The cone begins lower than the door is high, so the door's own arch goes on into it until the two have met, and the line where they meet is of stone
static func _pierced(k: Kit, j: int) -> void:
	var a := deg_to_rad(45.0 * (j + 1))
	var out := Vector3(sin(a), 0, -cos(a))
	var al := Vector3(cos(a), 0, sin(a))
	var c := Vector3(LAV.x, 0, LAV.y)
	var op := {"w": 2.8, "h": 4.0, "rise": 2.2}
	var slope := func(r: float) -> float: return (cone(r + 0.01) - cone(r - 0.01)) / 0.02
	var from := func(u: float) -> float:      # how far out the web begins at u along the wall
		var y := M.top(op, 0.0, u)
		return LD if absf(u) >= 1.4 or y <= 3.1 else LD * pow(1.0 - (y - 3.1) / 5.9, 1.0 / 1.35)
	var ls: Array = [0.0]
	for i in 60:      # (its length down the slope, for the tiles)
		var r := lerpf(LD, 0.72, (i + 0.5) / 60.0)
		ls.append(float(ls[i]) + (LD - 0.72) / 60.0 * sqrt(1.0 + pow(slope.call(r), 2.0)))
	var v := func(r: float) -> float:
		var q := clampf((LD - r) / (LD - 0.72), 0.0, 1.0) * 60.0
		return lerpf(ls[int(q)], ls[mini(int(q) + 1, 60)], q - int(q))
	var P3 := func(r: float, u: float) -> Vector3: return c + out * r + al * u + Vector3(0, cone(r), 0)
	var N := func(r: float) -> Vector3: return (out * float(slope.call(r)) + Vector3.DOWN).normalized()
	var put := func(r0: float, u0: float, r1: float, u1: float, r2: float, u2: float, r3: float, u3: float) -> void:
		M.q4(k, "m.tvs", [P3.call(r0, u0), P3.call(r1, u1), P3.call(r2, u2), P3.call(r3, u3)], [N.call(r0), N.call(r1), N.call(r2), N.call(r3)],
			[Vector2(u0, -v.call(r0)), Vector2(u1, -v.call(r1)), Vector2(u2, -v.call(r2)), Vector2(u3, -v.call(r3))])
	const RT := 4.5
	var th := tan(PI / 8.0)
	for i in 18:
		var u0 := -1.4 + 2.8 * i / 18.0
		var u1 := u0 + 2.8 / 18.0
		for q in 5:
			put.call(lerpf(from.call(u0), RT, q / 5.0), u0, lerpf(from.call(u1), RT, q / 5.0), u1, lerpf(from.call(u1), RT, (q + 1) / 5.0), u1, lerpf(from.call(u0), RT, (q + 1) / 5.0), u0)
	for e: float in [-1.0, 1.0]:
		for q in 5:
			var r0 := lerpf(LD, RT, q / 5.0)
			var r1 := lerpf(LD, RT, (q + 1) / 5.0)
			put.call(r0, e * 1.4, r0, e * r0 * th, r1, e * r1 * th, r1, e * 1.4)
	for q in 12:
		var r0 := lerpf(RT, 0.72, q / 12.0)
		var r1 := lerpf(RT, 0.72, (q + 1) / 12.0)
		for e: float in [-1.0, 1.0]:
			put.call(r0, 0.0, r0, e * r0 * th, r1, e * r1 * th, r1, 0.0)
	var l := M.line(op, 0.0, 0.0, 0.0)
	var edge := PackedVector3Array()
	for i in l.size() - 1:
		var p: Vector2 = l[i][0]
		var q: Vector2 = l[i + 1][0]
		if is_equal_approx(p.x, q.x) or maxf(p.y, q.y) <= 3.1:
			continue
		var np := -(al * (l[i][1] as Vector2).x + Vector3(0, (l[i][1] as Vector2).y, 0))
		var nq := -(al * (l[i + 1][1] as Vector2).x + Vector3(0, (l[i + 1][1] as Vector2).y, 0))
		var rp: float = from.call(p.x)
		var rq: float = from.call(q.x)
		M.q4(k, "m.lime", [c + out * (LD + 0.02) + al * p.x + Vector3(0, p.y, 0), c + out * (LD + 0.02) + al * q.x + Vector3(0, q.y, 0), c + out * rq + al * q.x + Vector3(0, q.y, 0), c + out * rp + al * p.x + Vector3(0, p.y, 0)], [np, nq, nq, np],
			[Vector2(0, p.x), Vector2(0, q.x), Vector2(LD - rq, q.x), Vector2(LD - rp, p.x)])
	for i in 41:
		var u := -1.0 + i / 20.0
		var x := u * 1.4 * sqrt((4.0 - 3.1) / 2.2)
		edge.append(c + out * (float(from.call(x)) - 0.01) + al * x + Vector3(0, M.top(op, 0.0, x) - 0.015, 0))
	k.tube("m.hone.warm", edge, 0.052, 8)
	for i: int in [0, edge.size() - 1]:      # (a roll does not stop in the air: it ends in a bud)
		k.ball("m.hone.warm", edge[i], 0.080, 12)


static func _lavabo(k: Kit, z: Variant) -> void:
	var fl := PackedVector2Array()
	for j in 8:
		fl.append(corner(j))
	k.flat("f.flag.wet", fl, 0.0)
	k.flat("f.flag.wet", R(-20.74, -1.4, -19.36, 1.4), 0.0)
	var big := PackedVector2Array()
	for j in 8:
		big.append(corner(j, LR + 0.7))
	k.sol_floor(big, 0.0, 0.6)
	k.sol_floor(R(-21.0, -1.6, -19.0, 1.6), 0.0, 0.6)
	k.push(k.at(Vector3(LAV.x, 0, LAV.y)))      # (what is spilled runs off in a ring of small stones)
	k.band("m.trenc", P._disc(2.94, 56), P._disc(1.50, 56), 0.004)
	k.band("m.hone.warm", P._disc(3.06, 56), P._disc(2.94, 56), 0.006)
	k.pop()
	for j in 8:
		var a := corner(j)
		var b := corner((j + 1) % 8)
		var run := M.Flat.new(a, b, LAV)
		var ops: Array = []
		if j == 1:      # the hall's door, in the east
			ops = [{"s": run.L * 0.5, "w": 2.8, "h": 4.0, "rise": 2.2, "deep": 1.37, "nosill": true}]
		elif j == 4:      # from the Round
			ops = [{"s": run.L * 0.5, "w": 2.8, "h": 4.0, "rise": 2.2, "deep": 0.35, "nosill": true}]
		else:
			ops = [{"s": run.L * 0.5, "w": 2.4, "y": 0.50, "h": 2.4, "rise": 1.42, "deep": 0.46, "fill": "m.saff", "fill_d": 0.46, "shut": true}]      # (its head stays under the cone, which begins at 3.1)
		M.wall(k, "m.lime", run, 0.5, 0.0, 4.2, ops, {"revkey": "m.lime", "sillkey": "m.hone.warm"})
		if j == 1 or j == 4:
			_gate(k, run, ops[0], 0.8)
		else:
			M.band(k, "m.mold", run, ops[0], 0.0, 0.09, -0.04, 0.0, true)
		# its web of the cone, and the rib on its left
		var rows: Array = []
		var rib := PackedVector3Array()
		for i in 15:
			var r := lerpf(LD, 0.72, i / 14.0)
			var y := cone(r)
			var pa := corner(j, r / cos(PI / 8.0))
			var pb := corner((j + 1) % 8, r / cos(PI / 8.0))
			rows.append(PackedVector3Array([Vector3(pa.x, y, pa.y), Vector3(pa.x, y, pa.y).lerp(Vector3(pb.x, y, pb.y), 0.5), Vector3(pb.x, y, pb.y)]))
			rib.append(Vector3(pa.x, y - 0.10, pa.y))
		if j == 1 or j == 4:
			_pierced(k, j)
		else:
			k.sheet("m.tvs", rows, false, 1.0, false, true)
		k.tube("m.brickr.rib", rib, 0.15, 10)
		k.tube("m.hone.warm", _down(rib, LAV, 0.12), 0.055, 8)
		var c := corner(j, LR - 0.12)
		k.push(k.at(Vector3(c.x, 0, c.y), P.face(180.0 + 22.5 + 45.0 * j)))
		k.bx("m.hone.warm", -0.30, 0.0, -0.30, 0.30, 0.90, 0.16, 0.04, "nb")
		k.bx("m.brickr.rib", -0.22, 0.90, -0.30, 0.22, 3.3, 0.10, 0.03, "nb")
		k.bx("m.hone.warm", -0.28, 3.2, -0.30, 0.28, 3.36, 0.16, 0.03, "n")
		k.push(k.at(Vector3(0, 0, 0.10)))      # (and the rib's own roll comes down on to one)
		k.lathe("m.hone.warm", PackedVector2Array([Vector2(0.0, 2.82), Vector2(0.030, 2.83), Vector2(0.052, 2.89), Vector2(0.085, 2.97), Vector2(0.105, 3.05), Vector2(0.105, 3.10), Vector2(0.085, 3.125), Vector2(0.0, 3.13)]), 16)
		k.pop()
		k.sol_box(-0.30, 0.0, -0.30, 0.30, 3.0, 0.16)
		k.put(_roller(k), k.at(Vector3(0, 1.62, 0.10)))
		k.put(P.sigil(k, SIGN[j], "m.brass" + WAY, false), k.at(Vector3(0, 2.02, 0.10)) * Transform3D(Basis.from_scale(Vector3(0.27, 0.27, 0.5)), Vector3.ZERO))
		k.pop()
	k.push(k.at(Vector3(LAV.x, 0, LAV.y)))
	k.lathe("m.hone.warm", PackedVector2Array([Vector2(0.95, cone(0.72) - 0.05), Vector2(0.70, cone(0.72) - 0.12), Vector2(0.64, cone(0.72) - 0.02), Vector2(0.64, cone(0.72) + 0.5)]), 24, 0.0, TAU, true)
	k.flat("p.sky", P._disc(0.66, 24), cone(0.72) + 0.42, false)
	# the stem, and its eight mouths
	k.lathe("m.hone.warm", PackedVector2Array([Vector2(0.17, 0.42), Vector2(0.15, 0.80), Vector2(0.21, 0.86), Vector2(0.21, 0.90), Vector2(0.12, 0.97), Vector2(0.12, 1.02), Vector2(0.27, 1.10), Vector2(0.30, 1.18), Vector2(0.27, 1.26), Vector2(0.13, 1.33), Vector2(0.10, 1.42), Vector2(0.13, 1.47), Vector2(0.09, 1.56), Vector2(0.0, 1.62)]), 32)
	for j in 8:
		k.push(k.at(Vector3.ZERO, TAU * (j + 0.5) / 8.0))
		k.tube("m.brass", PackedVector3Array([Vector3(0, 1.18, 0.26), Vector3(0, 1.185, 0.38), Vector3(0, 1.170, 0.44)]), PackedFloat32Array([0.030, 0.020, 0.024]), 9, true)
		k.lathe_z("m.brass", Vector3(0, 1.18, 0.285), 0.052, 0.02, 14)
		var fall := PackedVector3Array()
		for i in 7:
			var t := i / 6.0
			fall.append(Vector3(0, 1.166 - 0.37 * t * t, 0.445 + 0.140 * t))
		k.tube("glass", fall, PackedFloat32Array([0.010, 0.009, 0.008, 0.0075, 0.007, 0.007, 0.007]), 6)
		k.pop()
	k.pop()
	# the basin: a drum of blue and white, seven wheels round it
	k.push(k.at(Vector3(LAV.x, 0, LAV.y)))
	k.lathe("m.hone.warm", PackedVector2Array([Vector2(1.68, 0.0), Vector2(1.68, 0.07), Vector2(1.68, 0.07), Vector2(1.5597, 0.07)]), 64)
	k.lathe("m.mosa", PackedVector2Array([Vector2(1.5597, 0.07), Vector2(1.5597, 0.80)]), 64)
	k.lathe("m.hone.warm", PackedVector2Array([Vector2(1.5597, 0.80), Vector2(1.61, 0.81), Vector2(1.63, 0.84), Vector2(1.61, 0.875), Vector2(1.58, 0.885), Vector2(1.40, 0.885), Vector2(1.375, 0.87), Vector2(1.36, 0.84), Vector2(1.355, 0.74)]), 64)
	k.flat("water.b", P._disc(1.36, 44), 0.80)
	k.pop()
	k.sol_cyl(Vector3(LAV.x, 0, LAV.y), 1.63, 0.88)
	_splash(z, Vector3(LAV.x, 1.166, LAV.y))
	# what stands in the niches
	k.push(flat(7))
	_cloud(k)
	k.pop()
	k.push(flat(0))
	for y: float in [0.50, 1.10, 1.66]:
		var hw := 1.2 * sqrt(minf(1.0, (2.90 - y - 0.40) / 1.42)) if y > 1.2 else 1.17
		if y > 0.6:
			k.bx("m.timb.wax", -hw, y, -0.45, hw, y + 0.035, -0.04, 0.005, "n")
		for j in int(hw * 2.0 / 0.36):
			var x := -hw + 0.20 + 0.36 * j
			var h := absi(hash([j, y, "towel"]))
			for q in 2 + h % 4:
				k.bx(["c.white", "c.wool", "c.white", "c.white"][(h / 7 + q) % 4], x - 0.145 + 0.004 * ((h + q * 3) % 5), y + 0.036 + 0.052 * q, -0.36, x + 0.145, y + 0.036 + 0.052 * q + 0.048, -0.10 + 0.006 * ((h + q) % 4), 0.016)
	k.pop()
	k.push(flat(2))
	for q: Array in [[-0.78, -0.22, 0.20, 0.46], [-0.22, -0.25, 0.17, 0.36], [0.26, -0.20, 0.20, 0.50], [0.80, -0.24, 0.17, 0.34]]:
		k.put(P.jar(k, q[2], q[3], "m.pot", absf(float(q[0])) < 0.7), k.at(Vector3(q[0], 0.50, q[1])))
	k.put(_ware(k, "bowl"), k.at(Vector3(0.02, 0.50, -0.09)))
	k.bx("m.timb.wax", -0.86, 1.50, -0.46, 0.86, 1.56, -0.42, 0.005, "n")
	for j in 7:
		k.put(_ladle(k), k.at(Vector3(-0.72 + 0.24 * j, 1.52, -0.40)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3.ZERO))
	k.pop()
	k.push(flat(3))      # for the elders: a kettle that is kept warm
	P.brazier(k, Vector3(0, 0.50, -0.02), 0.26, 0.30, true)
	k.put("tab_kettle", k.at(Vector3(0, 0.84, -0.02), 0.5) * Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3.ZERO))
	k.put(P.stool(k), k.at(Vector3(-0.86, 0.0, 0.42), 0.3))
	k.put(P.stool(k), k.at(Vector3(0.92, 0.0, 0.40), -0.2))
	for q: Array in [[-0.86, 0.42], [0.92, 0.40]]:
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.18, 0.46)
	for q: Array in [[-0.70, -0.25], [0.72, -0.24], [0.88, -0.10]]:
		k.put(_ware(k, "bowl"), k.at(Vector3(q[0], 0.50, q[1]), 0.4))
	k.pop()
	k.push(flat(6))      # eight pieces of soap, one for each table; the slate of whose turn it is with the mop
	k.bx("m.hone.warm", -1.05, 0.50, -0.44, 1.05, 0.56, -0.10, 0.010, "b")
	for j in 8:
		var h := absi(hash([j, "soap"]))
		var x := -0.875 + 0.25 * j
		k.push(k.at(Vector3(x, 0.56, -0.25), 0.1 * (h % 7 - 3)))
		k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.062, 0.0), Vector2(0.088, 0.018), Vector2(0.092, 0.026), Vector2(0.092, 0.026), Vector2(0.084, 0.026), Vector2(0.058, 0.012), Vector2(0.0, 0.010)]), 16)
		var l := 0.072 if j == 2 else 0.036 + 0.004 * (h / 7 % 6)
		k.bx(["m.days", "m.days", "m.parch", "m.days"][h % 4], -l, 0.012, -0.028, l, 0.050 if j == 2 else 0.036, 0.028, 0.012, "b")
		k.pop()
	k.push(k.at(Vector3(0, 1.86, -0.455)))
	for j in 5:      # (water, five lines of it, in white)
		var pts := PackedVector2Array()
		for i in 25:
			var u := -0.92 + 1.84 * i / 24.0
			pts.append(Vector2(u * (1.0 - 0.10 * absf(j - 1.6)), 0.17 * j - 0.30 + 0.045 * sin(u * 8.6 + j * 0.9)))
		P.relief_line(k, "m.lime", pts, 0.045, 0.0, 0.020)
	k.pop()
	k.pop()
	k.push(flat(5))      # what is worn: sent down to be washed; the mop
	k.put(P.basket(k, 0.32, 0.46), k.at(Vector3(0.18, 0.50, -0.10)))
	k.put(P.basket(k, 0.32, 0.46), k.at(Vector3(-0.95, 0.0, 0.40), 0.8))
	k.sol_cyl(Vector3(-0.95, 0, 0.40), 0.32, 0.55)
	for j in 7:
		var h := absi(hash([j, "used"]))
		k.ball(["c.white", "c.wool"][j % 2], Vector3(0.18 - 1.13 * (j % 2) + 0.06 * (h % 5 - 2), 0.93 - 0.50 * (j % 2) + 0.02 * (h % 3), -0.10 + 0.50 * (j % 2) + 0.05 * (h / 5 % 5 - 2)), 0.13, 9, 0.55)
	k.put(_ware(k, "broom"), k.at(Vector3(0.93, 0.50, -0.30), 0.3) * Transform3D(Basis(Vector3.BACK, 0.10), Vector3.ZERO))
	k.pop()


# ------------------------------------------------------------------ the light
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	var sky := Color(0.88, 0.93, 1.0)
	var amber := Color(1.0, 0.72, 0.43)
	var north: Array = []      # the sky, which sinks with the sun: in the last hour before it sets there is little else in here than the one beam from the west
	for b in 8:
		north.append(z.area(Vector3(bay(b), 5.6, -Z + 0.06), Vector3(0, -0.15, 1), 2.6, 8.2, sky, 0.58, 30.0, {"spec": 0.5, "fog": 0.8}))
	north.append(z.area(Vector3(-X - 0.1, 8.5, 0), Vector3(1, -0.2, 0), 3.0, 3.8, sky, 0.40, 22.0, {"spec": 0.4, "fog": 0.6}))
	var full: Array = north.map(func(l: Light3D) -> float: return l.light_energy)
	var was := {"k": -1.0}
	var sink := func(_dt: float) -> void:
		var q: float = lerpf(0.02, 1.0, float(host.get("day_now"))) * lerpf(0.26, 1.0, smoothstep(2.0, 17.0, float(host.get("sun_alt"))))
		if absf(q - float(was["k"])) < 0.012:      # (in steps: whatever changes here is bounced anew)
			return
		was["k"] = q
		for j in north.size():
			(north[j] as Light3D).light_energy = float(full[j]) * q
	sink.call(0.0)
	z.tick(sink)
	# the sun of noon by the north; and for an hour before it sets, in the weeks round the equinox, by the window over the door: down the room and up the cloth
	var sun: SpotLight3D = z.sun("Sun", Vector3(0, 5.8, -Z - 0.4), 18.5, 11.5, {"az": Vector2(-84, 84), "reach": 60.0, "soft": 0.12})
	var late: SpotLight3D = z.sun("Evening", Vector3(-X - 0.9, 8.6, 0), 3.0, 14.0, {"az": Vector2(-126, -38), "reach": 420.0, "soft": 0.10})      # (a lamp fades toward its reach, and the cloth is thirty-six metres off)
	z.shafts("Late", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-X, 0, 0)), [[0.0, 3.7, 6.5, 4.4, 3.4, 0.0]], late, Vector3(-X, 0.02, -Z), Vector3(X, WH - 0.4, Z), {"k": 0.0080, "thick": 0.6, "grey": 0.12, "net": 0.80})
	var wins: Array = []
	for b in 8:
		wins.append([X - bay(b), 2.7, 1.40, 8.75, 5.25, 0.0])
	z.shafts("Beams", Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK).rotated(Vector3.UP, PI), Vector3(X, 0, -Z)), wins, sun, Vector3(-X, 0.02, -Z), Vector3(X, WH - 0.4, Z), {"k": 0.0017, "thick": T, "grey": 0.12, "net": 0.80})
	for q: Array in [[Vector3(0, 13.4, -6.5), Vector3(38, 0.3, 13.6), 0.288], [Vector3(0, 15.3, 7.0), Vector3(38, 0.3, 14.4), 0.0]]:      # (the vault is seen from below only: this is what the sun sees of it)
		z.cast_only.append([Transform3D(Basis(Vector3.RIGHT, -float(q[2])), q[0]), q[1]])
	z.dust(Vector3(0, 4.6, -2.0), Vector3(34, 8.6, 19), 380, Color(1.0, 0.94, 0.82), 0.010)
	z.omni(Vector3(bay(5) + 0.62, 0.86, Z - 0.56), amber, 0.7, 2.8, {"att": 1.2, "shadow": false, "gi": 0})      # (the bench where bowls are mended)
	# whoever reads: always lit
	z.omni(Vector3(PX, PY + 2.45, SZ - 1.45), amber, 1.9, 5.2, {"att": 1.1, "fog": 0.5})
	# the washing place: a hole in its roof, and a lantern
	var hole: Light3D = z.lit(z.area(Vector3(LAV.x, cone(0.72) + 0.30, LAV.y), Vector3(0, -1, 0.02), 1.15, 1.15, sky, 3.2, 13.0, {"spec": 0.0, "fog": 1.0, "shadow": true, "blur": 1.6}), "day", 0.03)
	z.fall("Hole", Vector3(LAV.x, 0, LAV.y), Vector2(0.72, 1.30), Vector2(cone(0.72), 0.66), hole, {"e": 1.0, "k": 0.034, "edge": 0.85})
	k.put(P.lantern(k, 2.7, 0.24, 0.56), k.at(Vector3(LAV.x, cone(0.72) - 0.1, LAV.y)))
	z.lit(z.omni(Vector3(LAV.x, cone(0.72) - 3.5, LAV.y), amber, 2.6, 9.0, {"att": 1.2, "fog": 0.6}), "night", 0.22)
	z.omni(Vector3(LAV.x, 1.05, LAV.y + LD - 0.55), Color(1.0, 0.55, 0.26), 0.8, 3.4, {"att": 1.3, "gi": 0})
	# the way in
	z.omni(Vector3(-32.15, 3.35, 6.15), amber, 1.5, 6.5, {"att": 1.2, "fog": 0.5})
	z.spot(Vector3(-36.6, 2.9, 10.9), Vector3(-34.2, 1.6, 8.2), Color(1.0, 0.90, 0.74), 1.1, 5.0, 40.0, {"att": 0.8, "edge": 0.8, "spec": 0.3, "fog": 0.0, "shadow": true, "nogi": true, "name": "FromRound"})      # (what falls into its arch from the Round: a zone is lit by its own lamps only)
	var no: Array = tails(["m.brass", "m.brassl", "m.brass.cop", "x.quarry", "g.oil"], [WAY])
	z.bounce(Vector3(-0.205, 7.4, 0), Vector3(38.33, 15.6, 25.4), {"energy": 0.74, "prop": 0.58, "without": no})      # (a volume ends where a door's leaf hangs, and the next begins there: each side of it is lit by its own room)
	z.bounce(Vector3(-27.435, 4.6, 1.8), Vector3(16.13, 9.8, 17.0), {"energy": 1.1, "prop": 0.6, "more": true, "without": no})
	z.probe(Vector3(0, 7.4, 0), Vector3(36, 15, 24), {"off": Vector3(0, -4.6, 0), "far": 50.0})
	z.probe(Vector3(LAV.x, 4.4, LAV.y), Vector3(10.6, 9.0, 10.6), {"off": Vector3(0, -2.2, 0)})
	z.probe(Vector3(-32.4, 2.3, 6.4), Vector3(5.6, 4.8, 5.6), {})
	# at the foot of every rib a dish of butter, lit when the windows go
	var fire := Kit.new()
	for i in range(1, 8):
		for e: float in [-1.0, 1.0]:
			var p := Vector3(-X + BAY * i, 0.94, e * 10.235)
			k.put(P.butter(k), Transform3D(Basis.from_scale(Vector3.ONE * 1.7), p))
			fire.put(P.flame(fire, 0.034, 0.105), Transform3D(Basis.IDENTITY, p + Vector3(0, 0.136, 0)))
			if i % 2 == 1:
				z.lit(z.omni(p + Vector3(0, 0.34, -e * 0.10), Color(1.0, 0.62, 0.30), 0.75, 4.6, {"att": 1.3, "shadow": false, "gi": 0}), "night", 0.0)
	var fires: Node3D = z.mover("Fires", fire)
	z.tick(func(_dt: float) -> void: fires.visible = float(host.get("day_now")) < 0.35)


# ------------------------------------------------------------------ the tables
const GAP := 0.58                      # what one person has of a table
## the middle of a seat: which table, which of twenty (from the west), which side (1: with one's back to the south)
static func seat(t: int, i: int, e: float) -> Vector3:
	return Vector3(float(TABLES[t][0]) + GAP * (i - 9.5), 0.0, float(TABLES[t][1]) + e * 0.73)


static func _bowl_down(p: Kit, key: String) -> void:      # (turned over on its cloth: eight centimetres across the foot's side, fifteen at the rim)
	p.lathe(key, PackedVector2Array([Vector2(0.076, 0.010), Vector2(0.074, 0.030), Vector2(0.060, 0.052), Vector2(0.037, 0.064), Vector2(0.037, 0.064), Vector2(0.035, 0.074), Vector2(0.031, 0.074), Vector2(0.029, 0.067), Vector2(0.0, 0.066)]), 16)


static func _bowl_up(p: Kit, key: String) -> void:
	p.lathe(key, PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.037, 0.010), Vector2(0.060, 0.022), Vector2(0.074, 0.046), Vector2(0.076, 0.066), Vector2(0.076, 0.066), Vector2(0.071, 0.066), Vector2(0.066, 0.046)]), 16)


static func _spoon(p: Kit, key: String, at: Transform3D) -> void:
	p.push(at)
	p.tube(key, PackedVector3Array([Vector3(0, 0.006, 0.085), Vector3(0, 0.007, 0.0), Vector3(0, 0.010, -0.030)]), PackedFloat32Array([0.0045, 0.0035, 0.004]), 5, true)
	p.ball(key, Vector3(0, 0.009, -0.052), 0.024, 8, 0.32)
	p.pop()


static func _tables(k: Kit, z: Variant) -> void:
	# the table: three planks from one tree, five trestles, and two rails that eight hundred years of feet have hollowed (drawn by halves)
	var t := k.part("tab_long", 0.0)
	for j in 3:
		t.bx("m.timb.wax", 0.0, 0.685, -0.45 + 0.30 * j + 0.002, 5.62, 0.76, -0.45 + 0.30 * (j + 1) - 0.002, 0.012, "w")
	t.bx("m.timb.wax", 5.624, 0.680, -0.455, 5.80, 0.763, 0.455, 0.014)
	for e: float in [-1.0, 1.0]:
		t.bx("m.timb", 0.0, 0.60, e * 0.33 - 0.03, 5.1, 0.685, e * 0.33 + 0.03, 0.006, "tw")
		t.bx("m.timb.wax", 0.0, 0.115, e * 0.27 - 0.035, 5.2, 0.175, e * 0.27 + 0.035, 0.018, "w")
	for x: float in [1.02, 3.06, 5.1]:
		t.bx("m.timb", x - 0.055, 0.0, -0.40, x + 0.055, 0.085, 0.40, 0.012)
		t.bx("m.timb", x - 0.05, 0.60, -0.40, x + 0.05, 0.685, 0.40, 0.008, "t")
		P.slab_leg(t, "m.timb.wax", x, 0.9, 0.62)
	var bn := P.bench(k, 3.8, "m.timb.wax", 0.32)
	# what stands down the middle of it
	var kt := k.part("tab_kettle", 34.0)
	kt.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.085, 0.0), Vector2(0.115, 0.03), Vector2(0.125, 0.08), Vector2(0.10, 0.145), Vector2(0.055, 0.175), Vector2(0.050, 0.19), Vector2(0.058, 0.196), Vector2(0.050, 0.205), Vector2(0.018, 0.222), Vector2(0.014, 0.24), Vector2(0.0, 0.246)]), 18)
	kt.tube("m.brass.cop", Kit.bend(PackedVector3Array([Vector3(0.10, 0.07, 0), Vector3(0.165, 0.09, 0), Vector3(0.20, 0.185, 0), Vector3(0.225, 0.19, 0)]), 0.03, 4), PackedFloat32Array([0.022, 0.019, 0.018, 0.017, 0.016, 0.015, 0.014, 0.013, 0.012, 0.011, 0.011, 0.012]).slice(0, Kit.bend(PackedVector3Array([Vector3(0.10, 0.07, 0), Vector3(0.165, 0.09, 0), Vector3(0.20, 0.185, 0), Vector3(0.225, 0.19, 0)]), 0.03, 4).size()), 8)
	kt.tube("m.brass.cop", Kit.bend(PackedVector3Array([Vector3(-0.08, 0.15, 0), Vector3(-0.08, 0.30, 0), Vector3(0.08, 0.30, 0), Vector3(0.08, 0.15, 0)]), 0.06, 5), 0.008, 6)
	var ck := k.part("tab_crock", 30.0)
	ck.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.050, 0.0), Vector2(0.072, 0.03), Vector2(0.074, 0.06), Vector2(0.060, 0.085), Vector2(0.066, 0.092), Vector2(0.040, 0.105), Vector2(0.014, 0.112), Vector2(0.014, 0.125), Vector2(0.0, 0.128)]), 14)
	var sa := k.part("tab_salt", 24.0)
	sa.lathe("m.lack", PackedVector2Array([Vector2(0.030, 0.0), Vector2(0.034, 0.018), Vector2(0.052, 0.034), Vector2(0.052, 0.034), Vector2(0.047, 0.034), Vector2(0.040, 0.026)]), 14)
	sa.lathe("m.white", PackedVector2Array([Vector2(0.046, 0.030), Vector2(0.020, 0.040), Vector2(0.0, 0.043)]), 12)
	for n in 8:
		var cx: float = TABLES[n][0]
		var cz: float = TABLES[n][1]
		k.put("tab_long", k.at(Vector3(cx, 0, cz)))
		k.put("tab_long", k.at(Vector3(cx, 0, cz), PI))
		k.sol_box(cx - 5.8, 0.0, cz - 0.45, cx + 5.8, 0.76, cz + 0.45)
		for e: float in [-1.0, 1.0]:
			for j in 3:
				var h := absi(hash([n, j, e, "bench"]))
				k.put(bn, k.at(Vector3(cx + 3.88 * (j - 1), 0, cz + e * (0.73 + 0.012 * (h % 5 - 2))), 0.004 * (h % 7 - 3)))
			k.sol_box(cx - 5.78, 0.0, cz + e * 0.73 - 0.16, cx + 5.78, 0.455, cz + e * 0.73 + 0.16)
		for j in 9:
			var x := cx - 4.64 + 1.16 * j
			var h := absi(hash([n, j, "mid"]))
			var q := Vector3(x + 0.02 * (h % 9 - 4), 0.76, cz + 0.012 * (h % 7 - 3))
			k.put(["tab_kettle", "tab_crock", "tab_salt"][[0, 1, 2, 1, 0, 1, 2, 1, 0][j]], k.at(q, (h % 63) * 0.1))
		k.put(_mark(k, SIGN[n]), k.at(Vector3(cx - 5.36, 0.76, cz), PI * 0.5))
		for e: float in [-1.0, 1.0]:
			k.put(P.sigil(k, SIGN[n], "m.lime", false), k.at(Vector3(cx - 5.36 + e * 0.0105, 1.06, cz), e * PI * 0.5) * Transform3D(Basis.from_scale(Vector3(0.150, 0.150, 0.12)), Vector3.ZERO))
	# the third from the left, at the first table
	var mb := k.part("tab_mended", 30.0)
	_bowl_down(mb, "m.pale")
	_vein(mb, 0, -1.0)
	k.put("tab_mended", k.at(Vector3(seat(0, 2, 1.0).x, 0.76, float(TABLES[0][1]) + 0.27)))
	# the bowls, two ways up
	var down := Kit.new()
	var bd := down.part("bowl_down", 0.0)
	_bowl_down(bd, "m.pale")
	var cl := down.part("bowl_cloth", 26.0)
	cl.bx("c.wool", -0.10, 0.0, -0.085, 0.10, 0.010, 0.085, 0.003, "b")
	_spoon(cl, "m.pale", cl.at(Vector3(0.135, 0, 0.0), 0.06))
	var up := Kit.new()
	var bu := up.part("bowl_up", 0.0)
	_bowl_up(bu, "m.pale")
	bu.flat("m.soup", P._disc(0.069, 14), 0.050)
	var cu := up.part("bowl_cloth", 26.0)
	cu.bx("c.wool", -0.10, 0.0, -0.085, 0.10, 0.010, 0.085, 0.003, "b")
	for n in 8:
		for i in 20:
			for e: float in [-1.0, 1.0]:
				var p := seat(n, i, e)
				var h := absi(hash([n, i, e, "bowl"]))
				var q := Vector3(p.x + 0.004 * (h % 9 - 4), 0.76, float(TABLES[n][1]) + e * (0.27 + 0.003 * (h % 5 - 2)))
				var f := k.at(q, (0.0 if e > 0.0 else PI) + 0.02 * (h % 9 - 4))
				down.put("bowl_cloth", f)
				up.put("bowl_cloth", f)
				if n == 0 and i == 2 and e > 0.0 or n == 4 and i == 0 and e < 0.0:      # (the mended one; and the one that always stands open)
					continue
				if h % 9 == 0:
					up.put(_steam(up, 0.30, 0.62), Transform3D(Basis.IDENTITY, q + Vector3(0, 0.05, 0)))
				down.put("bowl_down", f)
				up.put("bowl_up", f * Transform3D(Basis.IDENTITY, Vector3(0, 0.010, 0)))
	for q: Array in TRUCKS:
		if str(q[0]) == "tab_vat":
			for e: float in [-0.16, 0.16]:
				up.put(_steam(up, 0.62, 1.35), Transform3D(Basis.IDENTITY, Vector3(float(q[1]) + e, 1.30, float(q[2]) + e)))
	var a: Node3D = z.mover("BowlsDown", down)
	var b: Node3D = z.mover("BowlsUp", up)
	var host: Node = z.host
	var show := func() -> void:
		var meal := sitting(float(host.get("sim_hour")))
		a.visible = not meal
		b.visible = meal
	show.call()
	z.tick(func(_dt: float) -> void: show.call())


static func sitting(h: float) -> bool:
	return h > 11.3 and h < 14.3


# ------------------------------------------------------------------ the guests, across the end
static func _guests(k: Kit, _m: RefCounted, _z: Variant) -> void:
	k.bx("m.hone.warm", 12.70, 0.0, -4.45, X, 0.15, 4.45, 0.02, "eb")
	k.flat("f.table", R(12.95, -4.2, X, 4.2), 0.152)
	var st := PackedVector3Array()      # (a step of a hand is more than a foot takes by itself: what one walks on is a slope to it)
	for e: float in [-1.0, 1.0]:
		st.append_array(PackedVector3Array([Vector3(12.70, 0.15, e * 4.45), Vector3(X, 0.15, e * 4.45), Vector3(12.40, 0.0, e * 4.75), Vector3(X, 0.0, e * 4.75)]))
	k.sol_hull(st)
	k.push(k.at(Vector3(14.75, 0.15, 0), PI * 0.5))      # (its own x runs north)
	for e: float in [-1.0, 1.0]:
		k.bx("m.maho", -3.55, 0.70, minf(0.0, e * 0.48) + 0.001, 3.55, 0.76, maxf(0.0, e * 0.48) - 0.001, 0.012)
		k.bx("m.lacr", -3.2, 0.60, e * 0.34 - 0.025, 3.2, 0.70, e * 0.34 + 0.025, 0.006, "t")
	for x: float in [-3.0, 0.0, 3.0]:
		k.bx("m.maho", x - 0.055, 0.0, -0.42, x + 0.055, 0.085, 0.42, 0.012)
		P.slab_leg(k, "m.maho", x, 0.95, 0.62)
	k.sol_box(-3.55, 0.0, -0.48, 3.55, 0.76, 0.48)
	for e: float in [-1.0, 1.0]:
		for j in 2:
			k.put(P.bench(k, 3.4, "m.maho", 0.34), k.at(Vector3(-1.74 + 3.48 * j, 0, e * 0.76)))
		k.sol_box(-3.46, 0.0, e * 0.76 - 0.17, 3.46, 0.455, e * 0.76 + 0.17)
		for i in 12:      # (no two alike: whoever eats here is from somewhere else)
			var h := absi(hash([i, e, "guest"]))
			var p := Vector3(0.58 * (i - 5.5), 0.76, e * 0.29)
			k.put("bowl_guest_%d" % (h % 5), k.at(p, h % 6))
			k.put(P.cushion(k, ["c.maro", "c.wool", "c.felt", "c.pat5"][h / 5 % 4]), k.at(Vector3(p.x, 0.455, e * 0.76), 0.06 * (h % 5 - 2)) * Transform3D(Basis.from_scale(Vector3(0.66, 0.42, 0.60)), Vector3.ZERO))
	for q: Array in [["tab_kettle", -2.35, 0.03], ["tab_crock", -0.9, -0.02], ["tab_salt", 0.35, 0.03], ["tab_kettle", 1.75, -0.03], ["tab_crock", 2.75, 0.02]]:
		k.put(q[0], k.at(Vector3(q[1], 0.76, q[2]), float(q[1])))
	k.pop()
	# the niche that answers the kitchen's door: last year's last sheaf
	k.push(k.at(Vector3(X + 0.21, 0, 6.0), -PI * 0.5))
	k.put(P.jar(k, 0.26, 0.62, "m.pot", false), k.at(Vector3(0, 0, 0.02)))
	for j in 46:
		var h := absi(hash([j, "sheaf"]))
		var a := TAU * j / 46.0 * 7.0
		var s := 0.05 + 0.10 * float(h % 97) / 97.0
		var l := 1.20 + 0.34 * float(h / 97 % 89) / 89.0
		var top := Vector3(cos(a) * s * 3.4, l, sin(a) * s * 1.5 + 0.06)
		k.tube("m.reed", PackedVector3Array([Vector3(cos(a) * s * 0.7, 0.45, sin(a) * s * 0.7 + 0.02), Vector3(cos(a) * s * 1.7, 0.45 + (l - 0.45) * 0.6, sin(a) * s + 0.03), top]), 0.0035, 3)
		k.push(k.at(top) * Transform3D(Basis(Vector3(sin(a), 0, -cos(a)), 0.4), Vector3.ZERO))
		k.ball("m.reed", Vector3(0, 0.05, 0), 0.016, 5, 3.6)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ what is wheeled
static func _truck(p: Kit) -> void:      # (its bed at 0.34; the wheels stand 0.62 apart, on the two lines)
	p.bx("m.timb", -0.62, 0.26, -0.37, 0.62, 0.34, 0.37, 0.012)
	for x: float in [-0.42, 0.42]:
		p.tube("m.iron", PackedVector3Array([Vector3(x, 0.14, -0.36), Vector3(x, 0.14, 0.36)]), 0.018, 6)
		p.bx("m.timb", x - 0.05, 0.12, -0.25, x + 0.05, 0.27, -0.19, 0.006)
		p.bx("m.timb", x - 0.05, 0.12, 0.19, x + 0.05, 0.27, 0.25, 0.006)
		for e: float in [-1.0, 1.0]:
			p.push(p.at(Vector3(x, 0.14, e * 0.31 - 0.035)))
			p.lathe_z("m.timb", Vector3.ZERO, 0.130, 0.07, 18, true)
			p.lathe_z("m.iron2", Vector3(0, 0, 0.004), 0.140, 0.062, 18, true)
			p.lathe_z("m.iron", Vector3(0, 0, -0.012), 0.035, 0.094, 10, true)
			p.pop()
	p.tube("m.timb", PackedVector3Array([Vector3(0.60, 0.30, 0.0), Vector3(0.98, 0.36, 0.0), Vector3(1.32, 0.92, 0.0)]), 0.024, 7, true)
	p.tube("m.timb", PackedVector3Array([Vector3(1.32, 0.92, -0.22), Vector3(1.32, 0.92, 0.22)]), 0.020, 7, true)
	p.sol_box(-0.62, 0.0, -0.37, 0.62, 0.34, 0.37)
	p.sol_box(0.62, 0.0, -0.04, 1.34, 0.94, 0.04)
	p.sol_box(1.29, 0.0, -0.24, 1.35, 0.95, 0.24)


static func _trucks(k: Kit) -> void:
	var v := k.part("tab_vat", 0.0)
	_truck(v)
	v.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, 0.35), Vector2(0.24, 0.35), Vector2(0.36, 0.42), Vector2(0.43, 0.60), Vector2(0.445, 0.82), Vector2(0.42, 1.02), Vector2(0.36, 1.13), Vector2(0.36, 1.13), Vector2(0.395, 1.15), Vector2(0.395, 1.175), Vector2(0.355, 1.18)]), 32)
	v.lathe("m.brass", PackedVector2Array([Vector2(0.36, 1.17), Vector2(0.33, 1.21), Vector2(0.20, 1.27), Vector2(0.07, 1.295), Vector2(0.03, 1.31), Vector2(0.045, 1.345), Vector2(0.0, 1.365)]), 28)
	for y: float in [0.60, 0.98]:
		v.lathe("m.brass", PackedVector2Array([Vector2(0.430, y - 0.02), Vector2(0.450, y - 0.012), Vector2(0.450, y + 0.012), Vector2(0.430, y + 0.02)]), 32)
	for e: float in [-1.0, 1.0]:
		v.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(e * 0.43, 0.90, -0.09), Vector3(e * 0.53, 0.86, -0.09), Vector3(e * 0.53, 0.86, 0.09), Vector3(e * 0.43, 0.90, 0.09)]), 0.04, 4), 0.013, 7)
	v.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, 0.50, 0.38), Vector3(0, 0.50, 0.54), Vector3(0, 0.42, 0.54)]), 0.03, 4), 0.018, 8, true)
	v.tube("m.brass", PackedVector3Array([Vector3(-0.045, 0.55, 0.48), Vector3(0.045, 0.55, 0.48)]), 0.008, 6, true)
	v.tube("m.brass", PackedVector3Array([Vector3(0, 0.50, 0.48), Vector3(0, 0.55, 0.48)]), 0.008, 6)
	v.sol_cyl(Vector3.ZERO, 0.52, 1.3)
	var a := k.part("tab_ark", 0.0)
	_truck(a)
	a.bx("m.timb.wax", -0.48, 0.35, -0.31, 0.48, 0.84, 0.31, 0.012)
	a.bx("m.timb.wax", -0.51, 0.84, -0.34, 0.51, 0.90, 0.34, 0.016)
	for x: float in [-0.30, 0.30]:
		a.bx("m.brass", x - 0.025, 0.34, -0.318, x + 0.025, 0.906, 0.318, 0.003, "b")
	a.push(a.at(Vector3(0, 0.62, 0.315)))
	P.wheel(a, 0.085, {"key": "m.brass", "d": 0.022, "glass": false, "lobes": false})
	a.pop()
	a.lathe("m.pale", PackedVector2Array([Vector2(0.0, 0.901), Vector2(0.09, 0.901), Vector2(0.125, 0.95), Vector2(0.13, 0.975), Vector2(0.122, 0.975), Vector2(0.09, 0.93), Vector2(0.0, 0.915)]), 18)
	a.sol_box(-0.62, 0.0, -0.37, 0.62, 0.95, 0.37)
	for q: Array in TRUCKS:
		k.put(q[0], k.at(Vector3(q[1], 0.003, q[2]), q[3]))


# ------------------------------------------------------------------ the presses under the windows, one for each table
static func _presses(k: Kit) -> void:
	var p := k.part("tab_press", 0.0)
	p.bx("m.timb", -1.77, 0.06, -Z, 1.77, 0.94, -11.50, 0.0, "nb")
	p.bx("m.hone.warm", -1.79, 0.94, -Z, 1.79, 1.01, -11.42, 0.014, "nb")
	p.bx("m.beamd", -1.77, 0.0, -Z, 1.77, 0.07, -11.55, 0.0, "nbt")
	for j in 4:
		var x := -1.77 + 0.885 * j
		p.bx("m.timb.wax", x + 0.03, 0.10, -11.51, x + 0.855, 0.90, -11.475, 0.010, "n")
		p.bx("m.carv", x + 0.12, 0.20, -11.48, x + 0.765, 0.80, -11.468, 0.008, "n")
		p.lathe_z("m.brass", Vector3(x + (0.80 if j % 2 == 0 else 0.085), 0.52, -11.476), 0.022, 0.03, 10)
	for b in 8:
		k.put("tab_press", k.at(Vector3(bay(b), 0, 0)))
		k.put(P.sigil(k, SIGN[b], "m.brass", false), k.at(Vector3(bay(b), 0.52, -11.476)) * Transform3D(Basis.from_scale(Vector3(0.30, 0.30, 0.5)), Vector3.ZERO))
		k.sol_box(bay(b) - 1.79, 0.0, -Z, bay(b) + 1.79, 1.0, -11.42)


## a bar bent along the parabola (h, r), from the floor over the crown to the floor. prof: points (across, how far into the room from the line); it is seen from outside
static func _bend(k: Kit, key: String, x: float, prof: PackedVector2Array, h: float, r: float, o := {}) -> void:
	var N: int = o.get("n", 60)
	var zm: float = o.get("zmax", 99.0)
	var m := prof.size()
	var na: Array[Vector2] = []
	var nb: Array[Vector2] = []
	var us := PackedFloat32Array([0.0])
	for j in m - 1:
		var t := (prof[j + 1] - prof[j]).normalized()
		na.append(Vector2(-t.y, t.x))
		nb.append(Vector2(-t.y, t.x))
		us.append(us[j] + prof[j].distance_to(prof[j + 1]))
	if o.get("smooth", false):
		for j in m - 2:
			var q := nb[j] + na[j + 1]
			if q.length() > 1.7:
				nb[j] = q.normalized()
				na[j + 1] = q.normalized()
	var P0: Array = []
	var N0: Array = []
	var V0 := PackedFloat32Array()
	for i in N + 1:
		var u := -1.0 + 2.0 * i / N
		var zz := r * lerpf(u, sin(u * PI * 0.5), 0.5)
		var n := Vector3(0, -1.0, -2.0 * h * zz / (r * r)).normalized()
		var row := PackedVector3Array()
		for q: Vector2 in prof:
			var p := Vector3(x + q.x, h * (1.0 - zz * zz / (r * r)), zz) + n * q.y
			row.append(Vector3(p.x, p.y, minf(p.z, zm)))
		P0.append(row)
		N0.append(n)
		V0.append(arc(zz, h, r))
	for i in N:
		var a: PackedVector3Array = P0[i]
		var b: PackedVector3Array = P0[i + 1]
		var n0: Vector3 = N0[i]
		var n1: Vector3 = N0[i + 1]
		for j in m - 1:
			var q0 := na[j]
			var q1 := nb[j]
			M.q4(k, key, [a[j], a[j + 1], b[j + 1], b[j]],
				[Vector3(q0.x, 0, 0) + n0 * q0.y, Vector3(q1.x, 0, 0) + n0 * q1.y, Vector3(q1.x, 0, 0) + n1 * q1.y, Vector3(q0.x, 0, 0) + n1 * q0.y],
				[Vector2(us[j], V0[i]), Vector2(us[j + 1], V0[i]), Vector2(us[j + 1], V0[i + 1]), Vector2(us[j], V0[i + 1])])


## THE CLOTH: begun at the crown of the arch, a patch for each of them when they have eaten here for the last time, cut from the robe they had on. So its line is the
## arch's, its top is old and pale and its foot is new; and at the foot some columns are a patch longer than others
static func _patches(k: Kit) -> int:
	var p := k.part("tab_patches", 0.0)
	var H := 11.50
	var W := 4.28
	var n := 19
	var cw := 2.0 * W / n
	var line := func(x: float) -> float: return H * (1.0 - x * x / (W * W))
	var bulge := func(x: float, y: float) -> float:
		var d := clampf((H - y) / H, 0.0, 1.0)
		return 0.115 + 0.050 * d * sin(x * 2.3 + 0.7 + y * 0.12) + 0.022 * d * sin(x * 6.1 + y * 0.35) + 0.018 * d * sin(y * 1.9 + x * 0.6)
	var at := func(x: float, y: float, off := 0.0) -> Vector3: return Vector3(x, y, float(bulge.call(x, y)) + off)
	var nrm := func(x: float, y: float) -> Vector3:
		var e := 0.03
		return Vector3(-(float(bulge.call(x + e, y)) - float(bulge.call(x - e, y))) / (2.0 * e), -(float(bulge.call(x, y + e)) - float(bulge.call(x, y - e))) / (2.0 * e), 1.0).normalized()
	var piece := func(key: String, x0: float, x1: float, y0: float, y1: float, off: float, uo: Vector2) -> void:      # (between two heights, cut where the arch cuts it)
		for i in 2:
			var a := lerpf(x0, x1, i * 0.5)
			var b := lerpf(x0, x1, (i + 1) * 0.5)
			var ta := minf(y1, line.call(a))
			var tb := minf(y1, line.call(b))
			if ta <= y0 and tb <= y0:
				continue
			var cut := W * sqrt(maxf(0.0, 1.0 - y0 / H))      # (where the arch crosses this height)
			if ta <= y0:
				a = maxf(a, -cut)
				ta = y0
			if tb <= y0:
				b = minf(b, cut)
				tb = y0
			M.q4(p, key, [at.call(a, y0, off), at.call(b, y0, off), at.call(b, tb, off), at.call(a, ta, off)], [nrm.call(a, y0), nrm.call(b, y0), nrm.call(b, tb), nrm.call(a, ta)],
				[Vector2(a, y0) + uo, Vector2(b, y0) + uo, Vector2(b, tb) + uo, Vector2(a, ta) + uo])
	var count := 0
	for c in n:
		var x0 := -W + cw * c
		var x1 := x0 + cw
		var top := maxf(line.call(x0), line.call(x1)) if c != n / 2 else H
		var foot := 2.02 + (0.0 if c < 11 else 0.34) + 0.02 * (absi(hash([c, "foot"])) % 5)
		var y := top
		var g := 0
		while y > foot + 0.05:      # (two long and a short, as a robe is made; every column begins elsewhere)
			var h: float = [0.60, 0.60, 0.33][(g + c * 2) % 3]
			var lo := maxf(foot, y - h)
			if lo - foot < 0.16:
				lo = foot
			var age := clampf((top + 0.6 - y) / (H - 2.0) + (H - top) / H * 0.75, 0.0, 1.0)      # (0: the first of them)
			var r := float(absi(hash([c, g, "patch"])) % 1000) / 1000.0
			var q := 0
			if age < 0.32:
				q = [0, 1, 1, 0, 2, 5][int(r * 5.99)]
			elif age < 0.66:
				q = [1, 2, 2, 7, 5, 4][int(r * 5.99)]
			else:
				q = [3, 7, 4, 3, 2, 6][int(r * 5.99)]
			var j := 0.004 * (r - 0.5)
			piece.call("c.maro", x0 - 0.004, x1 + 0.004, lo - 0.004, y + 0.004, -0.006, Vector2.ZERO)
			piece.call("c.pat%d" % q, x0 + 0.005 + j, x1 - 0.005 + j, lo + 0.005, y - 0.005, 0.0, Vector2(r * 3.0, r * 5.0))
			count += 1
			y = lo
			g += 1
	# hung from pegs along the arch
	var hem := PackedVector3Array()
	for j in 49:
		var u := -1.0 + 2.0 * j / 48.0
		var y := lerpf(H, 2.02 if u < 0.0 else 2.38, pow(absf(u), 1.5))
		hem.append(at.call(signf(u) * W * sqrt(maxf(0.0, 1.0 - y / H)), y, 0.004))
	p.tube("c.maro", hem, 0.022, 6)
	for j in 24:
		var x := W * sin(-PI * 0.5 + PI * (j + 0.5) / 24.0)
		var y: float = line.call(x)
		if y < 2.3:
			continue
		p.tube("m.timb", PackedVector3Array([Vector3(x, y + 0.05, -0.02), Vector3(x, y + 0.075, 0.13)]), 0.016, 6, true)
		p.tube("m.rope", PackedVector3Array([Vector3(x, y - 0.01, float(bulge.call(x, y)) + 0.01), Vector3(x, y + 0.085, 0.075)]), 0.007, 4)
	k.put("tab_patches", k.at(Vector3(X + 0.24, 0, 0), -PI * 0.5))
	return count


static func _wheels(k: Kit, z: Variant) -> void:
	for i in 6:
		for e: float in [-1.0, 1.0]:
			var x: float = [-14.0, -10.6, -7.2, 0.8, 4.2, 7.6][i]
			var y := web(4.1)
			k.put(P.lamp_wheel(k, 0.86, 10, y - 3.40), k.at(Vector3(x, y, e * 4.1), 0.3 * i))
			z.lit(z.omni(Vector3(x, 3.16, e * 4.1), Color(1.0, 0.70, 0.40), 3.7 if i % 3 == 1 else 1.0, 11.0 if i % 3 == 1 else 9.0, {"att": 1.2, "fog": 0.6, "shadow": i % 3 == 1, "gi": 1.2 if i % 3 == (0 if e > 0.0 else 2) else 0.0}), "night", 0.05)      # (the middle one of three throws the shadows, so it has most of what the three give)
	for e: float in [-1.0, 1.0]:
		var y := web(1.8)
		k.put(P.lamp_wheel(k, 0.62, 8, y - 3.40), k.at(Vector3(14.75, y, e * 1.8), 0.2))
		z.lit(z.omni(Vector3(14.75, 3.14, e * 1.8), Color(1.0, 0.70, 0.40), 2.7 if e > 0.0 else 0.8, 8.0, {"att": 1.2, "fog": 0.6, "shadow": e > 0.0, "gi": 0.0 if e > 0.0 else 1.2}), "night", 0.05)


static func _ware(k: Kit, nm: String) -> String:
	var id := "w_" + nm
	if not k.has_part(id):
		Wares.draw(nm, k.part(id, 30.0))
	return id


## a pair of sandals, side by side: straw, a strap of rope
static func _sandal(k: Kit) -> String:
	if k.has_part("tab_sandal"):
		return "tab_sandal"
	var p := k.part("tab_sandal", 22.0)
	for e: float in [-1.0, 1.0]:
		var o := PackedVector2Array()
		for j in 14:
			var a := TAU * j / 14.0
			o.append(Vector2(e * 0.058 + cos(a) * (0.043 + 0.006 * sin(a)), -sin(a) * 0.125))
		p.prism("m.reed", o, 0.0, 0.016, {"top": true})
		p.tube("m.rope", PackedVector3Array([Vector3(e * 0.058 - 0.040, 0.014, 0.0), Vector3(e * 0.058 - 0.018, 0.042, -0.040), Vector3(e * 0.058, 0.018, -0.085)]), 0.006, 5)
		p.tube("m.rope", PackedVector3Array([Vector3(e * 0.058 + 0.040, 0.014, 0.0), Vector3(e * 0.058 + 0.018, 0.042, -0.040), Vector3(e * 0.058, 0.018, -0.085)]), 0.006, 5)
	return "tab_sandal"


## a robe on its peg: gathered at the neck, its folds opening as it falls (0..2: three ways of having been hung up)
static func _robe(k: Kit, key: String, way := 0) -> String:
	var nm := "tab_robe_%s_%d" % [key, way]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var l: float = [1.18, 1.06, 1.24][way]
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var w := lerpf(0.035, 0.215, smoothstep(0.0, 0.34, t)) + 0.030 * t
		var dp := lerpf(0.020, 0.070, smoothstep(0.0, 0.4, t)) + 0.018 * t
		var row := PackedVector3Array()
		for c in 25:
			var a := PI * c / 24.0      # (from one edge round the front to the other: its back is to the wall)
			var f := 1.0 + 0.26 * t * sin(c * 1.75 + way * 1.3) + 0.10 * t * sin(c * 0.7 + way)
			row.append(Vector3(-cos(a) * w * (1.0 + 0.10 * t * sin(c * 1.1)), 0.03 - l * t + 0.012 * t * sin(c * 0.9 + way), sin(a) * dp * f))
		rows.append(row)
	p.sheet(key, rows, false, 1.0, true)
	p.tube(key, PackedVector3Array([Vector3(-0.030, 0.020, 0.004), Vector3(-0.014, 0.048, 0.0), Vector3(0.014, 0.048, 0.0), Vector3(0.030, 0.020, 0.004)]), 0.006, 5)
	return nm


static func flat(j: int) -> Transform3D:      # (the middle of a flat, looking in; 0 is in the north-east, 7 in the north)
	var az := deg_to_rad(45.0 * (j + 1))
	return Transform3D(Basis(Vector3.UP, P.face(45.0 * (j + 1) + 180.0)), Vector3(LAV.x + sin(az) * LD, 0, LAV.y - cos(az) * LD))


static func _down(pts: PackedVector3Array, c: Vector2, by: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in pts.size():
		var d := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized()
		var n := d.cross(Vector3.UP).cross(d).normalized()
		out.append(pts[j] - n * by)
	return out


## a towel that has no end, on its roller (part: the wall at z 0, the roller's middle its origin)
static func _roller(k: Kit) -> String:
	if k.has_part("tab_roller"):
		return "tab_roller"
	var p := k.part("tab_roller", 0.0)
	p.bx("m.timb.wax", -0.20, -0.07, 0.0, 0.20, 0.07, 0.022, 0.006, "n")
	for e: float in [-1.0, 1.0]:
		p.bx("m.timb.wax", e * 0.19 - 0.011, -0.030, 0.02, e * 0.19 + 0.011, 0.045, 0.125, 0.004, "n")
	p.tube("m.timb", PackedVector3Array([Vector3(-0.20, 0, 0.085), Vector3(0.20, 0, 0.085)]), 0.022, 9, true)
	var rows: Array = []
	for j in 21:
		var t := j / 20.0
		var y := 0.0
		var zz := 0.0
		if t < 0.40:
			y = -0.86 * (0.40 - t) / 0.40
			zz = 0.085 - 0.026 - 0.010 * sin(t * 18.0)
		elif t < 0.60:
			var a := PI * (t - 0.40) / 0.20
			y = 0.026 * sin(a)
			zz = 0.085 - 0.026 * cos(a)
		else:
			y = -0.90 * (t - 0.60) / 0.40
			zz = 0.085 + 0.028 + 0.014 * sin((t - 0.6) * 15.0)
		var row := PackedVector3Array()
		for c in 9:
			row.append(Vector3(-0.155 + 0.03875 * c, y - 0.004 * sin(c * 1.9), zz + 0.004 * sin(c * 2.3 + t * 9.0)))
		rows.append(row)
	p.sheet("c.white", rows, false, 1.0, true)
	p.bx("c.maro", -0.156, -0.80, 0.118, 0.156, -0.77, 0.124, 0.0)
	return "tab_roller"


## a ladle on its hook (part: the hook's peg is the origin, it hangs down before the wall)
static func _ladle(k: Kit) -> String:
	if k.has_part("tab_ladle"):
		return "tab_ladle"
	var p := k.part("tab_ladle", 40.0)
	p.tube("m.iron", PackedVector3Array([Vector3(0, 0, -0.01), Vector3(0, 0, 0.030), Vector3(0, 0.02, 0.034)]), 0.006, 5, true)
	p.tube("m.timb.wax", PackedVector3Array([Vector3(0, 0.02, 0.028), Vector3(0, -0.50, 0.030), Vector3(0, -0.88, 0.036)]), PackedFloat32Array([0.013, 0.012, 0.010]), 7, true)
	p.tube("m.brass.cop", PackedVector3Array([Vector3(0, -0.72, 0.045), Vector3(0, -0.90, 0.050)]), 0.007, 5)
	p.push(p.at(Vector3(0, -0.98, 0.085)) * Transform3D(Basis(Vector3.RIGHT, 0.9), Vector3.ZERO))
	p.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, -0.075), Vector2(0.050, -0.062), Vector2(0.082, -0.030), Vector2(0.095, 0.010), Vector2(0.095, 0.010), Vector2(0.089, 0.010), Vector2(0.076, -0.026), Vector2(0.046, -0.054), Vector2(0.0, -0.066)]), 16)
	p.pop()
	return "tab_ladle"


## THE CLOUD: a plate of bronze in a cloud's outline, hung in the north niche, and what it is struck with
static func _cloud(k: Kit) -> void:
	var o := PackedVector2Array()
	var c := [Vector3(-0.36, 0.02, 0.15), Vector3(-0.17, 0.17, 0.17), Vector3(0.10, 0.22, 0.19), Vector3(0.33, 0.06, 0.17), Vector3(0.36, -0.13, 0.12), Vector3(0.13, -0.20, 0.14), Vector3(-0.14, -0.19, 0.14), Vector3(-0.36, -0.14, 0.12)]
	for i in 96:      # (its outline: the farthest of eight rings, seen from the middle)
		var a := TAU * i / 96.0
		var d := Vector2(cos(a), sin(a))
		var far := 0.0
		for q: Vector3 in c:
			var m := Vector2(q.x, q.y)
			var t := m.dot(d)
			var h := q.z * q.z - (m.length_squared() - t * t)
			if h > 0.0:
				far = maxf(far, t + sqrt(h))
		o.append(d * maxf(far, 0.12))
	k.push(k.at(Vector3(0, 1.62, -0.17)))
	P.slab(k, "m.brz2", o, -0.011, 0.011)
	k.lathe_z("m.brass2", Vector3(0, -0.02, 0.010), 0.085, 0.012, 24)
	for e: float in [-1.0, 1.0]:
		k.tube("m.iron", PackedVector3Array([Vector3(e * 0.24, 0.24, 0.0), Vector3(e * 0.24, 0.74, 0.0)]), 0.008, 6)
	k.bx("m.timb", -1.0, 0.74, -0.05, 1.0, 0.84, 0.05, 0.01)
	k.tube("m.rope", PackedVector3Array([Vector3(0.70, 0.74, 0.02), Vector3(0.70, 0.10, 0.03)]), 0.006, 5)
	k.tube("m.timb.wax", PackedVector3Array([Vector3(0.70, 0.12, 0.03), Vector3(0.71, -0.30, 0.04)]), PackedFloat32Array([0.011, 0.014]), 7, true)
	k.lathe_z("m.timb", Vector3(0.71, -0.31, 0.04), 0.034, 0.13, 14)
	k.pop()


## the eight threads of water: what is let fall from them (sn_drops.gdshader)
static func _splash(z: Variant, at: Vector3) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mm.mesh = q
	mm.instance_count = 200
	for j in 200:
		var h := absi(hash([j, "drop"]))
		mm.set_instance_transform(j, Transform3D.IDENTITY)
		mm.set_instance_custom_data(j, Color(float(h % 997) / 997.0, (j % 8 + 0.5) / 8.0 + 0.004 * float(h / 997 % 5 - 2), 0.6 + 0.4 * float(h / 31 % 11) / 10.0, 0.8 + 0.3 * float(h / 77 % 11) / 10.0))
	mm.custom_aabb = AABB(Vector3(-1.4, -0.8, -1.4), Vector3(2.8, 1.2, 2.8))
	var s := ShaderMaterial.new()
	s.shader = load("res://sanctum/shaders/sn_drops.gdshader")
	for p: Array in [["up", 0.0], ["across", 0.52], ["r0", 0.445], ["land", -0.366], ["turn", 0.0], ["size", 0.0055]]:
		s.set_shader_parameter(p[0], p[1])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Drops"
	mi.multimesh = mm
	mi.material_override = s
	mi.position = at
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta("moves", true)
	(z as Node3D).add_child(mi)


## the west end of a bay's wall, looking out of it into the room: x to the west, z towards the north
static func _south(k: Kit) -> void:
	for q: Array in [[0, "again"], [4, "tags"], [5, "gold"], [6, "dresser"], [7, "left"]]:
		k.push(k.at(Vector3(bay(q[0]), 0, Z), PI))
		match str(q[1]):
			"again":
				_again(k)
			"tags":
				_tags(k)
			"gold":
				_gold(k)
			"dresser":
				_dresser(k)
			"left":
				_left(k)
		k.pop()
	# the ladles, along the parapet, falling as the stair falls
	var a := Vector3(-8.45, 0, SZ)
	var b := Vector3(-5.05, 0, SZ)
	a.y = pitch(a.x) + 0.62
	b.y = pitch(b.x) + 0.62
	P.slope(k, "m.timb.wax", a + Vector3(0, 0, -0.018), b + Vector3(0, 0, -0.018), 0.036, 0.09, true)
	for j in 8:
		var p := a.lerp(b, (j + 0.5) / 8.0)
		k.put(_ladle(k), k.at(p + Vector3(0, 0, -0.036), PI) * Transform3D(Basis.from_scale(Vector3.ONE * (0.82 + 0.045 * j)), Vector3.ZERO))


## how it was: seven slates for seven days, and under each two cups. A grain in the left one says: again
static func _again(k: Kit) -> void:
	k.bx("m.timb.wax", -1.16, 1.36, -0.24, 1.16, 1.42, 0.12, 0.008, "")
	k.bx("m.timb.wax", -1.16, 2.72, -0.26, 1.16, 2.80, -0.18, 0.008, "")
	for j in 7:
		var x := 0.96 - 0.32 * j
		k.push(k.at(Vector3(x, 1.42, -0.17)) * Transform3D(Basis(Vector3.RIGHT, -0.06), Vector3.ZERO))
		k.bx("m.timb", -0.14, 0.02, -0.02, 0.14, 0.62, 0.0, 0.006)
		k.bx("m.black", -0.12, 0.04, -0.002, 0.12, 0.60, 0.006, 0.002, "n")
		for l in 5:      # (what there was to eat: chalk)
			var h := absi(hash([j, l, "dish"]))
			var w := 0.03 + 0.012 * (h % 5)
			for s in 2 + h % 2:
				var u := -0.09 + s * 0.068
				k.quad("c.white", Vector3(u, 0.53 - 0.095 * l, 0.0075), Vector3(u + w, 0.53 - 0.095 * l + 0.004 * (h / 9 % 3 - 1), 0.0075), Vector3(u + w, 0.537 - 0.095 * l + 0.004 * (h / 9 % 3 - 1), 0.0075), Vector3(u, 0.537 - 0.095 * l, 0.0075), Vector3.BACK)
		k.pop()
		for e: float in [-1.0, 1.0]:
			k.push(k.at(Vector3(x + e * 0.07, 1.42, 0.02)))
			k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.045, 0.03), Vector2(0.050, 0.07), Vector2(0.050, 0.07), Vector2(0.044, 0.07), Vector2(0.040, 0.045), Vector2(0.0, 0.04)]), 12)
			k.lathe("m.pale", PackedVector2Array([Vector2(0.041, 0.046), Vector2(0.02, 0.054 if e > 0.0 else 0.060), Vector2(0.0, 0.056 if e > 0.0 else 0.064)]), 10)
			k.pop()
	k.put(P.jar(k, 0.17, 0.40, "m.pot", false), k.at(Vector3(-0.62, 0.0, 0.20)))
	k.put(P.bench(k, 1.5, "m.timb", 0.30), k.at(Vector3(0.45, 0, 0.42)))
	k.sol_box(-0.32, 0.0, 0.26, 1.20, 0.45, 0.58)


## nine hundred and eighty-eight tags of wood on three boards, a board for each sitting. Whoever is away has turned theirs round
static func _tags(k: Kit) -> void:
	var tag := k.part("tab_tag", 16.0)
	tag.bx("m.pale", -0.0135, -0.047, 0.0, 0.0135, 0.0, 0.005, 0.0, "n")
	tag.quad("m.lack", Vector3(-0.0085, -0.040, 0.0054), Vector3(0.0085, -0.040, 0.0054), Vector3(0.0085, -0.012, 0.0054), Vector3(-0.0085, -0.012, 0.0054), Vector3.BACK)
	var back := k.part("tab_tag_away", 16.0)
	back.bx("c.pat5", -0.0135, -0.047, 0.0, 0.0135, 0.0, 0.005, 0.0, "n")
	var left := 988
	for b in 3:
		var x := 0.86 - 0.86 * b
		var hw := 0.40
		k.bx("m.timb.wax", x - hw, 1.16, -0.25, x + hw, 2.86, -0.20, 0.008)
		k.bx("m.timb", x - hw, 2.86, -0.26, x + hw, 2.95, -0.15, 0.008)
		k.bx("m.timb", x - hw, 1.10, -0.26, x + hw, 1.16, -0.15, 0.008)
		k.put(P.sigil(k, [5, 9, 11][b], "m.brass", false), k.at(Vector3(x, 2.905, -0.148)) * Transform3D(Basis.from_scale(Vector3(0.10, 0.10, 0.2)), Vector3.ZERO))
		for r in 22:
			var y := 2.80 - 0.074 * r
			k.bx("m.timb", x - hw + 0.03, y + 0.002, -0.20, x + hw - 0.03, y + 0.008, -0.192, 0.0, "nb")
			for c in 15:
				var i := (329 if b > 0 else 330) - (r * 15 + c)
				if i <= 0:
					continue
				var h := absi(hash([b, r, c, "tag"]))
				k.put("tab_tag_away" if h % 31 == 0 else "tab_tag", k.at(Vector3(x + 0.343 - 0.049 * c, y, -0.194)) * Transform3D(Basis(Vector3.BACK, 0.02 * (h % 7 - 3)), Vector3.ZERO))
				left -= 1
	if left != 0:
		push_error("ls_z_table: %d of the house have no tag" % left)
	k.put(P.stool(k), k.at(Vector3(1.05, 0, 0.62), 0.4))
	k.sol_cyl(Vector3(1.05, 0, 0.62), 0.18, 0.46)


## where bowls are mended: lacquer, gold, and patience
static func _gold(k: Kit) -> void:
	k.put(P.low_table(k, 1.7, 0.62, 0.40, "m.timb.wax"), k.at(Vector3(0, 0, 0.62)))
	k.sol_box(-0.85, 0.0, 0.31, 0.85, 0.40, 0.93)
	k.put(P.cushion(k, "c.maro"), k.at(Vector3(0.02, 0.0, 1.22)))
	k.put(P.desk_lamp(k), k.at(Vector3(-0.66, 0.40, 0.52), 0.4))
	# a bowl in five pieces, set out as it will go together
	for j in 5:
		var a := TAU * j / 5.0 + 0.3
		k.push(k.at(Vector3(0.10 + 0.115 * cos(a), 0.402, 0.66 + 0.10 * sin(a)), -a) * Transform3D(Basis(Vector3.BACK, 0.5), Vector3.ZERO))
		k.lathe("m.pale", PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.060, 0.022), Vector2(0.074, 0.046), Vector2(0.076, 0.066), Vector2(0.076, 0.066), Vector2(0.071, 0.066), Vector2(0.066, 0.046), Vector2(0.054, 0.026), Vector2(0.034, 0.008)]), 5, -0.52, 0.52)
		k.pop()
	for q: Array in [["m.gilt2", 0.48, 0.56, 0.030], ["m.lack", 0.58, 0.62, 0.034], ["m.lacr", 0.46, 0.70, 0.026]]:
		k.push(k.at(Vector3(q[1], 0.40, q[2])))
		k.lathe("m.white", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.028, 0.0), Vector2(0.044, 0.018), Vector2(0.044, 0.018), Vector2(0.040, 0.018)]), 14)
		k.lathe(q[0], PackedVector2Array([Vector2(0.040, 0.016), Vector2(0.018, 0.022), Vector2(0.0, 0.024)]), 12)
		k.pop()
	for j in 3:
		k.tube("m.pale", PackedVector3Array([Vector3(0.30 + 0.026 * j, 0.408, 0.74), Vector3(0.31 + 0.022 * j, 0.408, 0.55)]), 0.0045, 5, true)
	# those that are finished stand a week under the arch
	k.bx("m.timb.wax", -1.10, 1.34, -0.24, 1.10, 1.38, 0.06, 0.006, "")
	for j in 9:
		k.push(k.at(Vector3(-0.92 + 0.23 * j, 1.38, -0.10), j * 0.8))
		_bowl_up(k, "m.pale")
		_vein(k, j, 1.0)
		k.pop()


## the gold that holds it: a line from the rim down, that forks. up: 1 (standing), -1 (turned over)
static func _vein(k: Kit, seed_: int, up: float) -> void:
	var prof := [Vector2(0.0770, 0.0665), Vector2(0.0762, 0.047), Vector2(0.0625, 0.0225), Vector2(0.0385, 0.010)]
	if up < 0.0:
		prof = [Vector2(0.0775, 0.010), Vector2(0.0755, 0.030), Vector2(0.0618, 0.0525), Vector2(0.0385, 0.0645)]
	for q: Array in [[0.0, 0.25, 0, 3], [2.3, -0.5, 0, 2], [3.7, 0.45, 0, 3], [0.55, -0.55, 1, 3]]:
		var pts := PackedVector3Array()
		for i in range(q[2], int(q[3]) + 1):
			var a := float(q[0]) + float(q[1]) * i / 3.0 + 0.10 * sin(i * 2.7 + seed_)
			var p: Vector2 = prof[i]
			pts.append(Vector3(cos(a) * p.x, p.y, sin(a) * p.x))
		k.tube("m.gilt2", pts, 0.0016, 4, true)


## the dresser: what is not on the tables
static func _dresser(k: Kit) -> void:
	k.bx("m.timb", -1.46, 0.0, -0.02, 1.46, 0.86, 0.46, 0.010, "nb")
	k.bx("m.timb.wax", -1.50, 0.86, -0.02, 1.50, 0.91, 0.50, 0.010, "n")
	for j in 4:
		var x := -1.44 + 0.72 * j
		k.bx("m.timb.wax", x + 0.02, 0.10, 0.455, x + 0.70, 0.80, 0.475, 0.008, "n")
		k.lathe_z("m.brass", Vector3(x + (0.62 if j % 2 == 0 else 0.10), 0.50, 0.475), 0.018, 0.026, 10)
	k.sol_box(-1.50, 0.0, -0.02, 1.50, 0.91, 0.50)
	for y: float in [1.42, 1.86, 2.30]:
		k.bx("m.timb.wax", -1.38, y, -0.25, 1.38, y + 0.035, 0.10, 0.006, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("m.timb.wax", e * 1.38 - 0.02, 0.91, -0.25, e * 1.38 + 0.02, 2.72, 0.10, 0.006, "n")
	k.bx("m.timb", -1.44, 2.70, -0.25, 1.44, 2.80, 0.15, 0.010, "n")
	var st := k.part("tab_stack", 34.0)
	var prof := PackedVector2Array([Vector2(0.035, 0.0), Vector2(0.038, 0.010)])
	for j in 6:
		prof.append_array(PackedVector2Array([Vector2(0.064, 0.024 + 0.032 * j), Vector2(0.076, 0.050 + 0.032 * j), Vector2(0.076, 0.050 + 0.032 * j)]))
	prof.append_array(PackedVector2Array([Vector2(0.070, 0.210), Vector2(0.066, 0.190), Vector2(0.0, 0.170)]))
	st.lathe("m.pale", prof, 14)
	for s in 3:
		for j in 11:
			var h := absi(hash([s, j, "stack"]))
			if h % 9 == 0:
				continue
			k.put("tab_stack", k.at(Vector3(-1.22 + 0.244 * j, [0.91, 1.455, 1.895][s], -0.12 + 0.01 * (h % 4)), h % 6))
	for j in 5:      # the great dishes, on edge
		k.push(k.at(Vector3(-1.05 + 0.52 * j, 2.335, -0.13)) * Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3.ZERO))
		k.lathe_z(["m.brass.cop", "m.pot", "m.pale", "m.lacr", "m.pot"][j], Vector3(0, 0.17, 0.0), 0.17, 0.018, 26, true)
		k.lathe_z("m.lack" if j % 2 == 0 else "m.timb", Vector3(0, 0.17, 0.012), 0.12, 0.006, 24)
		k.pop()
	for q: Array in [[-1.10, 0.22], [-0.66, 0.18]]:      # spoons, by the hundred
		k.put(P.basket(k, 0.15, 0.20), k.at(Vector3(q[0], 0.91, 0.28)))
		for j in 16:
			var h := absi(hash([q[0], j, "spoon"]))
			var a := TAU * j / 16.0
			k.push(k.at(Vector3(float(q[0]) + 0.075 * cos(a), 1.12, 0.28 + 0.075 * sin(a)), h % 6) * Transform3D(Basis(Vector3(sin(a), 0, -cos(a)), 0.25 + 0.03 * (h % 4)), Vector3.ZERO))
			k.tube("m.pale", PackedVector3Array([Vector3(0, -0.12, 0), Vector3(0, 0.05, 0)]), 0.004, 4)
			k.ball("m.pale", Vector3(0, 0.072, 0), 0.022, 6, 1.4)
			k.pop()
	k.put(P.jar(k, 0.20, 0.42), k.at(Vector3(1.10, 0.91, 0.20)))
	k.put(_ware(k, "salt"), k.at(Vector3(0.62, 0.91, 0.28), 0.5))


## what guests have left under their bowls. Nobody has asked them to
static func _left(k: Kit) -> void:
	k.bx("m.timb.wax", -1.16, 1.36, -0.24, 1.16, 1.41, 0.12, 0.008, "")
	k.bx("m.timb.wax", -1.04, 1.86, -0.24, 1.04, 1.90, 0.06, 0.006, "")
	k.bx("m.timb.wax", -0.92, 2.34, -0.24, 0.92, 2.38, 0.02, 0.006, "")
	var w := ["gear", "bead", "lens", "key", "flag", "chip", "vial", "seal", "watch", "beads", "leaf", "block", "glasslet", "valve", "card", "stave", "code", "handwheel"]
	var i := 0
	for s in 3:
		for j in [8, 7, 6][s]:
			var x: float = [-0.98, -0.84, -0.72][s] + 0.28 * j
			var nm: String = w[(i * 5 + 2) % w.size()]
			if nm == "bead":
				nm = "beads"
			k.put(_ware(k, nm), k.at(Vector3(x, [1.41, 1.90, 2.38][s], -0.10 + 0.02 * (i % 3)), 0.5 * (i % 5) - 1.0))
			i += 1
	k.put(P.bench(k, 1.5, "m.timb", 0.30), k.at(Vector3(-0.2, 0, 0.30)))
	k.sol_box(-0.97, 0.0, 0.14, 0.57, 0.45, 0.46)
	k.put(P.stand_lamp(k), k.at(Vector3(1.28, 0, 0.36)))
	k.sol_cyl(Vector3(1.28, 0, 0.36), 0.18, 1.25)


static func _desk(k: Kit, z: Variant) -> void:
	k.put(P.cushion(k, "c.maro", true), k.at(Vector3(PX, PY, SZ - 1.02)))
	k.push(k.at(Vector3(PX, PY, SZ - 1.86)))      # (a slope that looks at whoever kneels to the south of it)
	k.bx("m.timb.wax", -0.30, 0.0, -0.16, 0.30, 0.50, 0.10, 0.012, "b")
	k.face("m.timb.wax", PackedVector3Array([Vector3(-0.34, 0.50, 0.16), Vector3(0.34, 0.50, 0.16), Vector3(0.34, 0.66, -0.24), Vector3(-0.34, 0.66, -0.24)]), Vector3(0, 0.93, 0.37))
	k.face("m.timb.wax", PackedVector3Array([Vector3(-0.34, 0.47, 0.16), Vector3(0.34, 0.47, 0.16), Vector3(0.34, 0.50, 0.16), Vector3(-0.34, 0.50, 0.16)]), Vector3.BACK)
	k.face("m.timb.wax", PackedVector3Array([Vector3(-0.34, 0.47, 0.16), Vector3(0.34, 0.47, 0.16), Vector3(0.34, 0.63, -0.24), Vector3(-0.34, 0.63, -0.24)]), Vector3(0, -0.93, -0.37))
	k.face("m.timb.wax", PackedVector3Array([Vector3(-0.34, 0.63, -0.24), Vector3(0.34, 0.63, -0.24), Vector3(0.34, 0.66, -0.24), Vector3(-0.34, 0.66, -0.24)]), Vector3.FORWARD)
	k.put(P.open_book(k), k.at(Vector3(0, 0.585, -0.03)) * Transform3D(Basis(Vector3.RIGHT, 0.38), Vector3.ZERO))
	k.sol_box(-0.34, 0.0, -0.24, 0.34, 0.60, 0.16)
	k.pop()
	k.put(P.lantern(k, 0.34, 0.13, 0.30), k.at(Vector3(PX, PY + 3.30, SZ - 1.30)))
	# and the bell at the foot of the stair, on an arm of iron
	k.push(k.at(Vector3(SX0 - 0.22, 0, SZ - 0.02)))
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, 1.16, 0), Vector3(0, 1.72, 0), Vector3(0, 1.72, -0.24)]), 0.12, 6), 0.013, 7, true)
	k.push(k.at(Vector3(0, 1.70, -0.24)))
	P.bell(k, 0.085, 0.13, "m.brass2")
	k.tube("m.rope", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0.004, -0.32, 0)]), 0.005, 5, true)
	k.ball("c.saff", Vector3(0.004, -0.34, 0), 0.020, 7)
	k.pop()
	k.pop()


static func places() -> Array:
	var eat: Array = []
	for t in 8:
		for e: float in [1.0, -1.0]:
			for i in 20:
				var p := seat(t, i, e)
				eat.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), 0.0 if e > 0.0 else 180.0])
	var wash: Array = []
	for j in 8:
		var a := deg_to_rad(45.0 * j)
		wash.append([snappedf(LAV.x + sin(a) * 2.05, 0.001), 0.0, snappedf(LAV.y - cos(a) * 2.05, 0.001), fposmod(45.0 * j + 180.0, 360.0)])
	return [
		{"id": "tab.eat", "room": "tab.hall", "name": "A place at the Table", "acts": ["EAT"], "work": "", "pose": "sit", "h": 0.45, "at": eat},
		{"id": "tab.guests", "room": "tab.hall", "name": "The guests' table", "acts": ["EAT"], "work": "", "pose": "sit", "h": 0.45, "at": guests()},
		{"id": "tab.carry", "room": "tab.hall", "name": "Beside a truck", "acts": ["WORK"], "work": "carry", "pose": "stand", "h": 0.0,
			"at": [[-12.0, 0.0, LINE + 1.05, 0.0], [-9.6, 0.0, LINE + 0.95, 0.0], [-6.2, 0.0, LINE + 0.95, 0.0], [-3.4, 0.0, LINE + 1.05, 0.0], [-0.4, 0.0, LINE + 0.95, 0.0], [3.3, 0.0, LINE + 1.05, 0.0], [5.6, 0.0, LINE + 0.95, 0.0], [2.2, 0.0, 0.95, 180.0]]},
		{"id": "tab.read", "room": "tab.hall", "name": "The reader", "acts": ["READ_IN"], "work": "", "pose": "cushion", "h": 0.12, "at": [[PX, PY, SZ - 1.02, 0.0]]},
		{"id": "tab.mend", "room": "tab.hall", "name": "Where bowls are mended", "acts": ["WORK"], "work": "mend", "pose": "cushion", "h": 0.12, "at": [[6.73, 0.0, 10.78, 180.0]]},
		{"id": "tab.wash", "room": "tab.lavabo", "name": "At the basin", "acts": ["WASH"], "work": "", "pose": "stand", "h": 0.0, "at": wash},
	]


static func guests() -> Array:
	var at: Array = []
	for e: float in [-1.0, 1.0]:
		for i in 12:
			at.append([snappedf(14.75 + e * 0.76, 0.001), 0.15, snappedf(0.58 * (i - 5.5), 0.001), 90.0 if e < 0.0 else 270.0])
	return at


static func stores() -> Array:
	var out: Array = []
	var n := {"vat": 0, "ark": 0}
	for q: Array in TRUCKS:
		var what := "vat" if str(q[0]) == "tab_vat" else "ark"
		n[what] += 1
		var id := "tab.%s%d" % [what, n[what]]
		if what == "vat":
			out.append({"id": id, "room": "tab.hall", "kind": "vat", "good": "butter_tea", "kg": 300.0, "m3": 0.40, "p": [q[1], 0.0, q[2]], "n": 1})
		else:
			out.append({"id": id, "room": "tab.hall", "kind": "ark", "good": "tsampa", "kg": 190.0, "m3": 0.29, "p": [q[1], 0.0, q[2]], "n": 1})
	return out


static func _do(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var at := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	# the bowl that stands open: the first place on the right, for whoever comes
	var here := seat(4, 0, -1.0)
	var ob := k.part("tab_open", 30.0)
	_bowl_up(ob, "m.pale")
	ob.flat("m.soup.cold", P._disc(0.069, 14), 0.050)
	k.put("tab_open", k.at(Vector3(here.x, 0.770, 3.83)))
	z.use(Vector3(here.x, 1.1, 2.85), "Take the open bowl", func(_c: Dictionary) -> bool:
		var h: float = host.get("sim_hour")
		var still := posmod(int(floorf(float(host.get("sim_day")))), 7) == 3
		var t := ["A bowl had been left", "Cold barley, cold tea, and a room with three hundred and nineteen bowls turned over in it.\n\nIt was still the best thing since the pass."]
		if still:
			t = ["Cold, and nobody spoke", "On Tarsḍē nothing is cooked and nothing is said. Somebody pushed the salt across before one had looked for it."]
		elif sitting(h):
			t = ["Somebody moved up", "Tea first, then barley, then whatever the day is. Nobody asked who one was.\n\nThe reader had got as far as a boat."]
		host.call("sound", "bowl", at.call(Vector3(here.x, 0.8, 3.83)), 0.8)
		host.call("pass_time", 0.4, t[0], t[1], func() -> void: host.call("set_flag", "ate"))
		return true, {"sub": "One always stands open", "reach": 2.0, "toward": Vector3(here.x, 0.8, 3.83)})
	z.use(Vector3(SX0 - 0.7, 1.5, 10.2), "Ring the bell", func(_c: Dictionary) -> bool:
		var bell := Vector3(SX0 - 0.22, 1.66, SZ - 0.20)
		host.call("sound", "bell", at.call(bell), 0.7)
		if sitting(float(host.get("sim_hour"))) and not host.call("in_the_dark"):
			host.call("toast", "Three hundred and twenty spoons", "They stop where they are. One is halfway. Upstairs the reader has stopped in the middle of a word.\n\nNobody looks round. They are listening for the end of it.", 8.0)
		else:
			host.call("toast", "A small sound", "It goes down the room, and comes back from the far end with the size of the room in it.\n\nSomebody in the kitchen has put something down, and is waiting.", 7.0)
		return true, {"sub": "It is quite small", "reach": 2.0, "toward": Vector3(SX0 - 0.22, 1.6, SZ - 0.2)})
	z.use(Vector3(-26.0, 1.5, -4.3), "Strike the cloud", func(_c: Dictionary) -> bool:
		host.call("sound", "gong", at.call(Vector3(-26.0, 1.6, -5.4)), 0.9)
		var h: float = host.get("sim_hour")
		if h > 11.2 and h < 13.6:
			host.call("toast", "Three times", "Once for the kitchen, once for the hall, once for whoever is still arguing upstairs.\n\nOne had only struck it once. Doors are opening all the same.", 7.0)
		else:
			host.call("toast", "It is not time", "All over the house people have looked up, and then at the light in a window. They are too polite to come and see who it was.", 7.0)
		return true, {"sub": "When it sounds, there is food", "reach": 2.1, "toward": Vector3(-26.0, 1.6, -5.4)})
	z.use(Vector3(-24.2, 1.3, 1.5), "Wash one's hands", func(_c: Dictionary) -> bool:
		host.call("sound", "water", at.call(Vector3(-26.0, 1.0, 0.0)), 0.8)
		var h: float = host.get("sim_hour")
		if h < 15.0:
			host.call("toast", "The morning", "It is colder than it looks. One washes one's hands of the morning, and it goes down the middle with everybody else's.", 6.0)
		else:
			host.call("toast", "The afternoon", "The same water, they say, and that it does not mind which half of the day it is given.", 6.0)
		return true, {"sub": "Before one eats", "reach": 2.2, "toward": Vector3(-26.0, 1.0, 0.0)})
	z.use(Vector3(-15.3, 1.3, 10.6), "Put a grain in a cup", func(_c: Dictionary) -> bool:
		host.call("sound", "tick", at.call(Vector3(-15.4, 1.45, 12.0)), 0.5)
		var i := posmod(int(host.call("flag", "tab_grain")) if host.call("has", "tab_grain") else 0, 2)
		host.call("set_flag", "tab_grain", i + 1)
		if i == 0:
			host.call("toast", "In the left cup", "*Again.* It makes a very small noise. Somebody at the hatch has heard it, and is pretending to wipe something.", 6.0)
		else:
			host.call("toast", "In the right cup", "*Thank you.* It falls among a great many others.", 6.0)
		return true, {"sub": "Left: again. Right: thank you", "reach": 1.9, "toward": Vector3(-15.5, 1.45, 12.0)})


## a card with steam on it (part), its foot at y 0
static func _steam(k: Kit, w: float, h: float, key := "m.steam") -> String:
	var nm := "tab_steam_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0)]
	if not k.has_part(nm):
		var p := k.part(nm, 40.0)
		k.shadeless(nm)
		p.pid = 0
		p.panel(key, Vector3(-w * 0.5, 0, 0), Vector3(w * 0.5, 0, 0), Vector3(w * 0.5, h, 0), Vector3(-w * 0.5, h, 0), Vector3.BACK, Vector2(0, 1))
	return nm


## AN EAR OF BARLEY as high as the arch it stands in, white in the ochre: one to every blind bay of the south wall (part: the wall's face is z 0, the floor y 0)
static func _ear(k: Kit) -> String:
	if k.has_part("tab_ear"):
		return "tab_ear"
	var p := k.part("tab_ear", 0.0)
	var lens := func(c: Vector2, l: float, w: float, a: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		var d := Vector2(sin(a), cos(a))
		var n := Vector2(d.y, -d.x)
		for j in 8:
			var t := j / 8.0
			o.append(c + d * l * (t - 0.5) + n * w * 0.5 * pow(sin(PI * pow(t, 0.8)), 0.8))
		for j in 8:
			var t := 1.0 - j / 8.0
			o.append(c + d * l * (t - 0.5) - n * w * 0.5 * pow(sin(PI * pow(t, 0.8)), 0.8))
		return o
	var stem := PackedVector2Array()
	for j in 9:
		stem.append(Vector2(0.03 * sin(j * 0.8), 3.0 + 0.36 * j))
	P.relief_line(p, "m.lime", stem, 0.075, 0.0, 0.026)
	for e: float in [-1.0, 1.0]:      # two leaves, and one more
		for q: Array in [[3.35, 1.02, 1.55], [4.25, 0.80, 1.35]]:
			if e < 0.0 and float(q[0]) > 4.0:
				continue
			var a := PackedVector2Array()
			var b := PackedVector2Array()
			for j in 12:
				var t := j / 11.0
				var c := Vector2(e * float(q[1]) * (1.0 - pow(1.0 - t, 1.8)), float(q[0]) + float(q[2]) * (t * 1.35 - 0.62 * t * t * t * 1.35))
				var w := 0.075 * sin(PI * pow(t, 0.7) * 0.98 + 0.03)
				a.append(c + Vector2(0, w))
				b.append(c - Vector2(0, w))
			b.reverse()
			a.append_array(b)
			P.relief(p, "m.lime", a, 0.0, 0.026, 0.008)
	for j in 11:
		var y := 5.72 + 0.265 * j
		var s := 1.0 - 0.030 * j
		for e: float in [-1.0, 1.0]:
			var c := Vector2(e * 0.150 * s, y + (0.13 if e > 0.0 else 0.0))
			P.relief(p, "m.lime", lens.call(c, 0.40 * s, 0.170 * s, e * 0.34), 0.0, 0.040, 0.014)
			var top := c + Vector2(e * 0.072, 0.195) * s
			var hi := minf(9.72, top.y + 1.55)
			var lim := 1.45 * sqrt(maxf(0.0, (10.25 - hi) / 5.35)) - 0.16
			var x1 := minf(absf(top.x) + 0.62 - 0.022 * j, lim)
			var awn := PackedVector2Array()
			for i in 7:
				var t := i / 6.0
				awn.append(Vector2(e * lerpf(absf(top.x), x1, pow(t, 1.35)), lerpf(top.y, hi, t)))
			P.relief_line(p, "m.lime", awn, 0.018, 0.0, 0.016)
	P.relief(p, "m.lime", lens.call(Vector2(0, 8.72), 0.34, 0.13, 0.0), 0.0, 0.040, 0.014)
	return "tab_ear"


## which table this is: a turned post, a disc of clay, the same sign on both its faces
static func _mark(k: Kit, which: int) -> String:
	var nm := "tab_mark_%d" % which
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	p.lathe("m.timb.wax", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.055, 0.0), Vector2(0.055, 0.012), Vector2(0.016, 0.028), Vector2(0.012, 0.12), Vector2(0.019, 0.135), Vector2(0.012, 0.15), Vector2(0.011, 0.215), Vector2(0.0, 0.22)]), 12)
	p.lathe_z("m.terra", Vector3(0, 0.30, 0), 0.092, 0.020, 28, true)
	return nm


static func _guest_bowls(k: Kit) -> void:
	var sorts := [["m.lack", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.036, 0.0), Vector2(0.036, 0.016), Vector2(0.066, 0.034), Vector2(0.078, 0.074), Vector2(0.078, 0.074), Vector2(0.073, 0.074), Vector2(0.060, 0.038), Vector2(0.0, 0.028)])],
		["m.lacr", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.044, 0.0), Vector2(0.044, 0.010), Vector2(0.080, 0.028), Vector2(0.090, 0.052), Vector2(0.090, 0.052), Vector2(0.085, 0.052), Vector2(0.072, 0.032), Vector2(0.0, 0.020)])],
		["m.brass.cop", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.050, 0.004), Vector2(0.074, 0.030), Vector2(0.078, 0.066), Vector2(0.084, 0.070), Vector2(0.084, 0.070), Vector2(0.074, 0.068), Vector2(0.068, 0.034), Vector2(0.0, 0.012)])],
		["m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.040, 0.0), Vector2(0.066, 0.026), Vector2(0.070, 0.060), Vector2(0.064, 0.082), Vector2(0.064, 0.082), Vector2(0.057, 0.082), Vector2(0.060, 0.036), Vector2(0.0, 0.014)])],
		["m.white", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.032, 0.0), Vector2(0.034, 0.012), Vector2(0.072, 0.040), Vector2(0.082, 0.062), Vector2(0.082, 0.062), Vector2(0.078, 0.062), Vector2(0.066, 0.044), Vector2(0.0, 0.020)])]]
	for j in 5:
		var p := k.part("bowl_guest_%d" % j, 40.0)
		p.lathe(sorts[j][0], sorts[j][1], 20)


static func _traces(k: Kit) -> void:
	k.put(_ware(k, "scarf"), k.at(Vector3(-7.1, 0.455, -3.36), 0.3))
	k.put(_ware(k, "broom"), k.at(Vector3(-13.12, 0.0, 9.92), 0.6) * Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3.ZERO))
	k.put(_ware(k, "bookling"), k.at(Vector3(3.4, 0.455, -7.36), 0.7))
	k.put(P.open_book(k), k.at(Vector3(7.72, 0.455, -4.84), 1.3) * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3.ZERO))
	var pad := k.part("tab_pad", 40.0)      # (whoever it belongs to is not the kind to say so)
	pad.lathe("c.pat5", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.17, 0.0), Vector2(0.185, 0.012), Vector2(0.17, 0.026), Vector2(0.0, 0.030)]), 22)
	k.put("tab_pad", k.at(Vector3(seat(2, 6, -1.0).x, 0.455, seat(2, 6, -1.0).z)))
	for q: Array in [[-1.98, 0.0, 6.96, 0.6], [10.63, 0.0, -3.0, 2.2]]:      # (two spoons that were not missed)
		_spoon(k, "m.pale", k.at(Vector3(q[0], q[1], q[2]), q[3]))
	# crumbs, at one table only
	var c := k.part("tab_crumb", 14.0)
	c.ball("m.reed", Vector3(0, 0.003, 0), 0.005, 5, 0.7)
	for j in 150:
		var h := absi(hash([j, "crumb"]))
		var u := float(h % 1009) / 1009.0
		var v := float(h / 1009 % 997) / 997.0
		var i := (h / 7) % 20
		var p := seat(2, i, -1.0 if h % 2 == 0 else 1.0)
		k.put("tab_crumb", k.at(Vector3(p.x + 0.4 * (u - 0.5), 0.76, lerpf(p.z, TABLES[2][1], 0.50 + 0.35 * v))))
