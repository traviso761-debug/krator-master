extends RefCounted
## THE READING ROOM (PLAN.md section 5; ZONES.md, `readers`): what the house is willing to be asked about. A grey quiet room under the Garden of Days, lit by nine moons.
##   THE CEILING IS RAKED. It is one shell of thin tile under limewash, pierced nine times for nine discs of glass in the garden's floor; its courses go round every moon as the rake
##   goes round it overhead, and between the moons they meet in a ridge. It springs from the bookcases and comes down to the floor four times, on stems no thicker than a thigh
##   (`shell`: one height for every place; ls_readers_shell draws the courses from that and nothing else).
##   BOOKS ON TWO LEVELS, under the sixteen signs of the Catalogue. The stairs to the gallery are in the thickness of the west wall: one finds them on the way to the Answers.
##   THE ANSWERS: a passage, and then a slit two metres wide, eight high and fourteen long: eight hundred places for eight hundred years, a shelf to a quarter of a century.
##   At its end lies this month's register, and over it hangs the third pen (`_third`), which writes what the porter writes at the great door.
##   LIGHT: by day the moons, and one lamp; by night thirty-six lamps. The one is on the table that is kept for whoever comes in next.
##   THE FLOOR is worn pale along every way that people go (`ways`), and no way goes to that table.
## Axes: x east, z south, y up from the floor; the origin is under the middle moon.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const X := 16.0
const Z := 12.0
const EAVE := 5.45                     # where the shell leaves the walls
const MX := [-10.0, 0.0, 10.0]
const MZ := [-6.6, 0.0, 6.6]
const RG := 1.25                       # a moon, and how high it is
const YG := 8.75
const CUP := 0.25                      # its funnel: y = YG - CUP (r2 - RG2)
const STEMS := [Vector2(-5.0, -3.3), Vector2(5.0, -3.3), Vector2(-5.0, 3.3), Vector2(5.0, 3.3)]
const RJ := 1.7                        # so far from its middle a stem is drawn by itself
const S0 := 0.19                       # how thick it is at the floor (half), and how fast it opens: s = S0 + SA y2, a parabola on its side
const SA := 0.062
const KEPT := Vector2(10.0, -6.6)      # the table that is kept
const GY := 3.30                       # the gallery
const GX := 14.4                       # its edge
const GZ := 10.4
const BR := 2.4                        # the three corners where it opens into the room
const CD := 0.36                       # a case, below
const CU := 0.30                       # and on the gallery
const DOOR := {"s": 28.0, "w": 2.4, "h": 3.2, "rise": 1.7}
const HAL := {"s": 1.6, "w": 2.6, "h": 3.3, "rise": 1.75}
# the Answers
const AX := -18.5                      # where the first year stands
const PITCH := 0.50
const ROW := 0.43
const FOOT := 0.12


const NOTES := [
	{"kind": "read", "id": "rule", "name": "The Rule", "say": "Read the Rule", "sub": "This copy is on a chain", "p": Vector3(14.35, 1.12, -8.6), "reach": 2.0, "toward": Vector3(14.45, 1.02, -8.6), "box": [14.15, 0.88, -8.95, 14.95, 1.24, -8.25], "book": "rea.rule"},
	{"kind": "read", "id": "almanac", "name": "The season's almanac", "say": "Read the almanac", "sub": "It hangs on a cord", "p": Vector3(14.3, 1.32, -14.1), "reach": 2.0, "toward": Vector3(14.3, 1.30, -14.0), "box": [14.17, 1.12, -14.05, 14.43, 1.60, -13.98], "book": "rea.almanac"},
	{"kind": "read", "id": "coming", "name": "A worn copy", "say": "Read while one waits", "sub": "How the Order came to the valley. Everybody has", "p": Vector3(17.3, 0.60, -14.3), "reach": 2.1, "toward": Vector3(17.3, 0.48, -14.25), "box": [17.15, 0.45, -14.45, 17.45, 0.50, -14.05], "book": "rea.coming"},
	{"kind": "read", "id": "deed", "name": "A deed, under glass", "say": "Read the deed", "sub": "Nine names, and nine seals", "p": Vector3(13.35, 1.05, 9.25), "reach": 2.0, "toward": Vector3(13.35, 0.92, 9.45), "box": [12.52, 0.80, 9.0, 14.18, 1.02, 9.9], "book": "rea.deed"},
	{"kind": "read", "id": "abbots", "name": "Nine thin books", "say": "Read the Lives of the Abbots", "sub": "The last is the thinnest", "p": Vector3(0.0, 1.0, 0.0), "reach": 2.3, "toward": Vector3(0.0, 0.88, 0.0), "box": [-0.27, 0.76, -0.24, 0.27, 1.03, 0.24], "book": "rea.abbots"},
	{"kind": "read", "id": "cataclysm", "name": "Seven books on a wheel", "say": "Read the seven answers", "sub": "They were asked one question", "p": Vector3(-13.45, 1.45, 9.62), "reach": 2.0, "toward": Vector3(-13.45, 1.52, 9.70), "box": [-13.74, 1.24, 9.38, -12.76, 1.84, 10.04], "book": "rea.cataclysm"},
	{"kind": "read", "id": "peoples", "name": "A large book on a rest", "say": "Read about the peoples of the crater", "sub": "A short account", "p": Vector3(-10.0, 1.0, 6.6), "reach": 2.3, "toward": Vector3(-10.0, 0.88, 6.6), "box": [-10.3, 0.76, 6.3, -9.7, 1.02, 6.9], "book": "rea.peoples"},
	{"kind": "read", "id": "invasion", "name": "A book on the gallery", "say": "Read the Year of the Lizardmen", "sub": "It opens at the same place each time", "p": Vector3(13.54, 4.25, 9.54), "reach": 2.0, "toward": Vector3(13.54, 4.08, 9.54), "box": [13.28, 4.05, 9.30, 13.80, 4.12, 9.78], "book": "rea.invasion"},
	{"kind": "read", "id": "copied", "name": "A book with no title", "say": "Read who copied whom", "sub": "The margins are fuller than the page", "p": Vector3(-13.54, 4.25, -9.54), "reach": 2.0, "toward": Vector3(-13.54, 4.08, -9.54), "box": [-13.80, 4.05, -9.78, -13.28, 4.12, -9.30], "book": "rea.wheel"},
	{"kind": "read", "id": "refused", "name": "A list on a chain", "say": "Read what is not lent, and why", "sub": "The books are behind it", "p": Vector3(-13.75, 1.15, -11.45), "reach": 2.0, "toward": Vector3(-13.75, 1.04, -11.58), "box": [-13.89, 0.86, -11.62, -13.60, 1.22, -11.50], "book": "rea.refused"},
	{"kind": "read", "id": "slips", "name": "A board of slips", "say": "Read the slips", "sub": "What was asked for, and was not to be had", "p": Vector3(15.88, 1.5, -14.3), "reach": 2.4, "toward": Vector3(15.88, 1.5, -14.0), "box": [15.22, 1.07, -14.05, 16.54, 1.93, -13.98],
		"title": "Refused this week", "text": "A true account. (Of what was not said.)\n\nWhatever the reader at the sixth table has. (They have it.)\n\nAll of Froissart. (Nobody has all of Froissart.)\n\nSomething that ends well. (Histories do not end. Lent instead: the almanac.)\n\nMy own file. (There is a slip for that. This is not it.)\n\nThe deed, to hold. (To look at.)\n\nNothing. It was cold out. (Not refused. Put up here in error.)"},
	{"kind": "look", "id": "chairs", "name": "A board of pegs", "say": "Look at the board", "sub": "A peg for every chair", "p": Vector3(9.62, 1.5, -14.3), "reach": 2.4, "toward": Vector3(9.62, 1.52, -14.0), "box": [9.02, 1.02, -14.05, 10.22, 2.02, -13.98],
		"title": "The board of chairs", "text": "Nine tables, as they stand, and eight pegs round each. The one by the door has none.\n\nWhen the board is bare the room is full."},
	{"kind": "look", "id": "moon", "name": "A moon", "say": "Look up", "sub": "Somebody has been over it", "p": Vector3(2.35, 1.6, 0.35), "reach": 2.0, "wide": 0.8, "view": 30.0, "toward": Vector3(0.6, 8.7, 0.1),
		"title": "The garden's floor", "text": "Whoever rakes up there comes over it now and then. One sees the soles, and a hem, and after them the rake.\n\nThe sand at the edge is theirs. It is swept off, and comes back."},
	{"kind": "look", "id": "ways", "name": "The floor, from above", "say": "Look down", "sub": "Where people go", "p": Vector3(-14.40, 4.32, 6.80), "reach": 1.9, "wide": 0.8, "view": 34.0, "toward": Vector3(-5.2, 0.0, -2.4),
		"title": "Where people go", "text": "Nearly eight hundred years of soft soles: from the door to the desk, between the tables to the west wall, to the wheel, to the glass case.\n\nRound the table by the door the boards are as dark as when they were laid. Everybody goes past it."},
	{"kind": "look", "id": "years", "name": "The first year", "say": "Look at the lowest shelf", "sub": "Twelve books, brown", "p": Vector3(-18.95, 0.8, 0.8), "reach": 2.2, "toward": Vector3(-18.75, 0.36, 1.0), "box": [-19.0, 0.12, 0.98, -18.5, 0.55, 1.34],
		"title": "Eight hundred places", "text": "Twenty-five to a shelf. All of them were made in the first year, when there was one to fill.\n\nThree are empty. They are over the door."},
	{"kind": "read", "id": "reader", "name": "A slip in the reader's desk", "say": "Read the slip", "sub": "Whoever sits here has added it up", "p": Vector3(-25.86, 0.92, 0.42), "reach": 2.0, "toward": Vector3(-25.98, 0.78, 0.64), "box": [-26.22, 0.70, 0.37, -25.78, 0.80, 0.95],
		"title": "The reader's sum", "text": "A page a day, from the first. A page was a week in those years, and one gained on them.\n\nThirty-four years and a quarter: two hundred and forty years and seven months.\n\nIn the fourth century a page is a day, and one will only keep up. In this one the porter fills two.\n\nThis has been pointed out."},
	{"kind": "look", "id": "pen", "name": "A brass arm", "say": "Look at the arm", "sub": "It comes out of the wall", "p": Vector3(-30.45, 1.5, -0.42), "reach": 1.9, "toward": Vector3(-31.62, 1.78, -0.30), "box": [-32.31, 1.62, -0.48, -32.22, 1.78, -0.32],
		"title": "The third pen", "text": "It hangs over the next number. Now and then it goes aside, dips, and comes back: at the great door the porter has done the same.\n\nThe well is the only ink that is let in here. Whoever reads beside it is five hundred and fifty-six years behind."},
	{"kind": "read", "id": "answers", "name": "This month's register", "say": "Read the last page", "sub": "What they said they had come to remember", "p": Vector3(-30.72, 1.15, 0.0), "reach": 2.2, "toward": Vector3(-30.95, 1.05, 0.0), "box": [-31.4, 0.90, -0.34, -30.7, 1.25, 0.34], "till": "signed",
		"title": "What have you come to remember?", "text": "As the porter wrote it down.\n\nWhat it was called before.\nNothing. I am only carrying this.\nMy mother's soup.\nWhether I shut the gate.\nA name. It began with an R.\nThe third verse.\nHow she laughed.\nNothing. (Said twice.)\nI would sooner not say.\nThe way down."},
	{"kind": "read", "id": "own", "name": "This month's register", "say": "Find one's own line", "sub": "It has been written here as well", "p": Vector3(-30.72, 1.15, 0.0), "reach": 2.2, "toward": Vector3(-30.95, 1.05, 0.0), "box": [-31.4, 0.90, -0.34, -30.7, 1.25, 0.34], "after": "signed",
		"title": "One's own line", "text": "It is in the porter's hand, and it is what one said, less a word one thought better of while saying it.\n\nThere is a small ring beside it, in pencil. No other line on the page has one."},
]


const HOLDS := [
	{"is": "press", "id": "rea.brought", "p": Vector3(6.0, 0.0, -19.62), "yaw": 90.0, "w": 1.48, "d": 0.42, "h": 1.86, "name": "Books that people have brought", "sub": "None of them may go in", "says": "Each has a ticket with a name on it. Some of the tickets are older than the porter.",
		"in": [{"name": "Behind the bars", "sub": "Whoever has the ticket may have the book", "with": [["bookling", 3], ["quire", 1], ["lens", 1]]}]},
]
const LIES := [["slip", 13.12, 1.0205, -4.30, 80.0, "For whatever one would like to be asked", 3]]

const HINTS := {
	"Turn the wheel": {"kind": "use", "id": "bookwheel", "name": "A wheel of books", "sub": "One sits, and they come round"},
	"Sit down where it is kept": {"kind": "use", "id": "kept", "name": "The table by the door", "sub": "It is kept for whoever comes in next"},
}


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the way to an azimuth, on the flat
static func D(az: float) -> Vector2:
	var a := deg_to_rad(az)
	return Vector2(sin(a), -cos(a))


static func places() -> Array:
	var read: Array = []
	for mx: float in MX:
		for mz: float in MZ:
			if Vector2(mx, mz) != KEPT:
				for j in 8:
					read.append(_seat(Vector2(mx, mz), j))
	return [
		{"id": "read", "room": "rea.hall", "name": "a chair at a table", "acts": ["READ_IN"], "pose": "sit", "h": 0.485, "at": read},
		{"id": "up", "room": "rea.hall", "name": "a desk on the gallery", "acts": ["STUDY"], "pose": "sit", "h": 0.485, "at": _up_there()},
		{"id": "issue", "room": "rea.hall", "name": "the issue desk", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.45, "at": _clerks()},
		{"id": "cart", "room": "rea.hall", "name": "a cart of books", "acts": ["WORK"], "work": "clerk", "pose": "stand", "h": 0.0, "at": [[-4.2, 0.0, -10.55, 340.0], [5.62, 0.0, 10.60, 160.0]]},
		{"id": "cloaks", "room": "rea.cloaks", "name": "the counter", "acts": ["WORK"], "work": "clerk", "pose": "stand", "h": 0.0, "at": [[CLERK.x, 0.0, CLERK.z, 90.0]]},
		{"id": "reader", "room": "rea.answers", "name": "the reader of the registers", "acts": ["KEEP"], "pose": "sit", "h": 0.45, "at": [[READER.x, 0.0, READER.z, 90.0]]},
	]


## the stuff its books are of (the House of Forms has them too)
static func books(m: RefCounted) -> void:
	LsMats.variant(m, "m.books", "m.rea.books", {"sat": 0.50, "tint": Vector3(1.12, 1.07, 1.0)})
	var row: Dictionary = (m.get("added") as Dictionary)["m.rea.books"]
	(row["mat"] as ShaderMaterial).shader = load("res://longsong/shaders/ls_readers_books.gdshader")
	row["gi"] = Color(0.082, 0.074, 0.066)      # (a wall of them gives back a quiet brown)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	# (what the wood gives back is a little greyer than the wood: thirty-six amber lamps are warm enough. The red stains on the ceiling were something else: see `fine`)
	m.call("add", "m.rea.oak", {"gi": Color(0.074, 0.069, 0.064), "lib": "wood.plank.smoked", "tile": 1.7, "tint": "e4d2be", "gain": 0.95, "sat": 0.66, "nscale": 0.45, "macro_k": 0.35, "rough_mul": 0.75})
	m.call("add", "f.rea", {"gi": Color(0.092, 0.086, 0.080), "lib": "wood.plank.smoked", "tile": 1.9, "tint": "ecd9c2", "gain": 1.05, "sat": 0.85, "nscale": 0.30, "macro_k": 0.35, "rough_mul": 0.50, "rough_add": 0.03})
	m.call("add", "c.rea.felt", {"both": true, "lib": "cloth.felt.boiled", "tile": 1.1, "tint": "9c9a92", "gain": 0.92, "sat": 0.2, "nscale": 0.5, "rough_add": 0.15, "spec": 0.10, "macro_k": 0.3})
	m.call("add", "c.rea.line", {"lib": "cloth.felt.boiled", "tile": 1.1, "tint": "b39c80", "gain": 0.92, "sat": 0.2, "nscale": 0.5, "rough_add": 0.15, "spec": 0.10, "macro_k": 0.3})      # (under the deed: grey, seen through that glass)
	m.call("add", "c.rea.rug", {"both": true, "lib": "cloth.felt.boiled", "tile": 1.4, "tint": "85827a", "gain": 0.95, "sat": 0.15, "nscale": 0.6, "rough_add": 0.15, "spec": 0.08, "macro_k": 0.4})
	LsMats.variant(m, "c.grey", "c.rea.seat", {"tint": "908a7e", "sat": 0.35, "gain": 1.75})
	LsMats.variant(m, "c.dark", "c.rea.dun", {"tint": "66564a"})      # (a dark cloak that still shows its folds under one lantern)
	books(m)
	for q: Array in [["c.rea.calf", "a07050", 1.0, 0.070], ["c.rea.madd", "ad4e42", 1.0, 0.055], ["c.rea.vell", "dcc8a4", 1.70, 0.30], ["c.rea.bott", "5a6a58", 1.0, 0.036], ["c.rea.blk", "5c5148", 1.0, 0.030]]:
		m.call("add", q[0], {"gi": Color(q[3], q[3] * 0.91, q[3] * 0.81), "lib": "leather.polished", "tile": 0.55, "tint": q[1], "gain": q[2], "nscale": 0.45, "rough_add": 0.14, "spec": 0.30, "macro_k": 0.35})
	LsMats.variant(m, "m.maho", "m.rea.wal", {"sat": 0.32, "tint": "d8c6b2", "gain": 1.55, "gi": Color(0.042, 0.038, 0.035)})
	# where people go: from the door to the desk, between the tables to the Answers, to the deed and to the wheel. Nobody goes to the table by the door
	walked(m, "f.rea", "f.rea.way", ways([
			[[12.0, -12.4, 0.85], [12.5, -10.2, 0.75], [13.4, -7.4, 0.60], [12.6, -4.9, 0.60], [12.3, -2.6, 0.72], [12.3, -1.2, 0.60]],
			[[12.0, -10.9, 0.70], [8.6, -9.7, 0.70], [5.6, -8.2, 0.65], [5.4, -5.6, 0.60], [3.9, -3.5, 0.65], [0.0, -3.3, 0.60], [-4.0, -3.2, 0.60], [-5.2, -2.4, 0.60], [-7.4, -3.1, 0.60], [-10.0, -3.3, 0.60], [-13.2, -2.2, 0.70], [-15.2, -0.3, 0.80], [-16.6, 0.0, 0.85]],
			[[3.9, -3.5, 0.55], [4.0, 0.0, 0.50], [3.9, 3.3, 0.55], [5.4, 5.6, 0.50], [6.2, 9.3, 0.55], [12.2, 9.3, 0.70]],
			[[-5.2, -2.4, 0.50], [-5.9, 0.0, 0.45], [-6.0, 3.2, 0.50], [-5.4, 6.4, 0.45], [-6.2, 9.4, 0.50], [-12.2, 9.4, 0.65]],
			[[3.9, 3.3, 0.45], [0.0, 3.3, 0.45], [-6.0, 3.2, 0.45]]], 1.0, Vector2(2.0, 0.05)))
	walked(m, "f.honey", "f.rea.clay", ways([
			[[19.2, -19.0, 0.90], [16.8, -17.9, 0.80], [13.2, -16.0, 0.75], [12.0, -13.6, 0.85]],
			[[13.6, -16.3, 0.55], [10.6, -16.9, 0.60], [9.2, -16.9, 0.55]]], 0.9, Vector2(1.6, 0.03)), {"sat": 0.62, "gain": 1.05})
	LsMats.variant(m, "m.black", "m.rea.ink", {"tint": "5c3216"})
	# sealing wax: as it ran, as the stamp pressed it, and the ninth
	for q: Array in [["m.rea.wax", "f8d0ba", 0.88, 1.10], ["m.rea.waxf", "f8d0ba", 0.88, 0.48], ["m.rea.waxd", "c09468", 0.30, 0.95]]:
		LsMats.variant(m, "m.lacr", q[0], {"tint": q[1], "sat": q[2], "gain": q[3], "tile": 0.9, "nscale": 0.08, "rough_mul": 0.8, "rough_add": 0.12})
	LsMats.variant(m, "g.green", "g.green.rea", {"energy": 0.42, "glow": Vector3(0.10, 0.74, 0.26)})
	LsMats.variant(m, "g.wax", "g.wax.rea", {"energy": 1.8})
	# the bindings of the registers: a hundred years to each, from the first to these
	for q: Array in [["c.reg0", "5a4634"], ["c.reg1", "665240"], ["c.reg2", "73604c"], ["c.reg3", "80705c"], ["c.reg4", "8c7f6c"], ["c.reg5", "978d7c"], ["c.reg6", "a29b8c"], ["c.reg7", "aca79b"]]:
		m.call("add", q[0], {"lib": "cloth.canvas", "tile": 0.5, "tint": q[1], "gain": 1.25, "sat": 0.35, "nscale": 0.5, "rough_add": 0.15, "spec": 0.15, "macro_k": 0.45})
	# the page the third pen writes, and the one before it: the book at the great door again (ls_z_asking.gd), sign for sign and half as large
	for q: Array in [["x.rea.page", 3.0], ["x.rea.page0", 8.0]]:
		var now: bool = q[0] == "x.rea.page"
		var pg := ShaderMaterial.new()
		pg.shader = load("res://longsong/shaders/ls_asking_page.gdshader")
		pg.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
		pg.set_shader_parameter("signs", m.call("signs"))
		pg.set_shader_parameter("digits", m.call("digits"))
		pg.set_shader_parameter("size", PG)
		pg.set_shader_parameter("edge", Vector4(0.055, 0.075, 0.040, 0.055) * PK)
		pg.set_shader_parameter("pitch", 0.043 * PK)
		pg.set_shader_parameter("high", 0.0285 * PK)
		pg.set_shader_parameter("seed", q[1])
		pg.set_shader_parameter("tint", m.call("lin", "efe6d2"))
		pg.set_shader_parameter("first", 31.0 if now else 17.0)
		pg.set_shader_parameter("upto", 10.0 if now else 14.0)
		pg.set_shader_parameter("nums", 11.0 if now else 14.0)
		var ln := PackedInt32Array(SAID if now else [6, 11, 9, 7, 4, 10, 8, 8, 5, 11, 3, 9, 7, 6])
		ln.resize(14)
		pg.set_shader_parameter("lens", ln)
		m.call("add", q[0], {"mat": pg, "gi": Color(0.62, 0.56, 0.44), "cast": false})
	# the deed: one sheet more than a metre wide, in a large hand (the printed form that had been laid there was drawn out to five times its breadth)
	m.call("add", "x.rea.deed", {"s": "sn_page", "lib": "paper.parchment", "tint": "eadfc6", "size": Vector2(1.16, 0.46), "edge": Vector4(0.17, 0.045, 0.07, 0.10), "pitch": 0.029, "high": 0.0205, "written": 1.0, "cast": false})
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_readers_shell.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"]]:
		s.set_shader_parameter(q[0], m.call("tex", "plaster.white_stucco_02", q[1]))
	var a: Color = m.call("avg", "plaster.white_stucco_02")
	s.set_shader_parameter("mean_l", a.get_luminance())
	m.call("add", "m.rea.shell", {"mat": s, "gi": Color(0.70, 0.695, 0.675)})
	var g := ShaderMaterial.new()
	g.shader = load("res://longsong/shaders/ls_readers_moon.gdshader")
	g.set_shader_parameter("alb", m.call("tex", "glass.frosted", "albedo"))
	g.set_shader_parameter("energy", 1.25)
	m.call("add", "p.rea.moon", {"mat": g, "cast": false, "lit": 1.0, "gi": Color(0.4, 0.42, 0.44)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(17.6, 0.1, -19.0), 90.0])
	for key: String in ["m.rea.shell", "p.rea.moon"]:
		(m.call("mat", key) as ShaderMaterial).set_shader_parameter("org", z.transform.origin)
	_floors(k)
	_shell(k)
	_walls(k)
	_cases(k)
	_gallery(k)
	_stairs(k, z)
	_answers(k, z)
	_cloaks(k, z)
	_tables(k, z)
	_corners(k, z)
	_desk(k, z)
	_carts(k)
	_slips(k, z)
	_register(k, z)
	_doors(k, z)
	_acts(z)
	_light(k, m, z)


# ------------------------------------------------------------------ the shell
static func smax(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return maxf(a, b) + h * h * k * 0.25


## how high the ceiling is over a place
static func shell(x: float, z: float) -> float:
	var y := 6.44 + 0.30 * cos(TAU * x / 10.0) + 0.10 * cos(TAU * z / 6.6)
	# it leaves the walls as a parabola lying on its back
	var u := clampf(1.0 - (X - absf(x)) / 1.75, 0.0, 1.0)
	var w := clampf(1.0 - (Z - absf(z)) / 1.75, 0.0, 1.0)
	y -= (y - EAVE) * (1.0 - (1.0 - u * u) * (1.0 - w * w))
	var cx := clampf(roundf(x / 10.0), -1.0, 1.0) * 10.0
	var cz := clampf(roundf(z / 6.6), -1.0, 1.0) * 6.6
	var r2 := (x - cx) * (x - cx) + (z - cz) * (z - cz)
	y = smax(y, YG - CUP * (r2 - RG * RG), 0.50)
	var s := Vector2(absf(x) - 5.0, absf(z) - 3.3).length()
	return -smax(-y, -sqrt(maxf(0.0, (s - S0) / SA)), 0.85)


static func _down(x: float, z: float) -> Vector3:
	var e := 0.012
	return Vector3((shell(x + e, z) - shell(x - e, z)) / (2.0 * e), -1.0, (shell(x, z + e) - shell(x, z - e)) / (2.0 * e)).normalized()


## one piece to each moon, as far as where the next one's begins; its points lie on rays from the moon, and those on the line between two are the same from either side
static func _shell(k: Kit) -> void:
	var round_ := [[], [], [], []]      # what each stem's own piece has to meet
	for ix in 3:
		for iz in 3:
			var c := Vector2(MX[ix], MZ[iz])
			var lo := Vector2(-X if ix == 0 else c.x - 5.0, -Z if iz == 0 else c.y - 3.3)
			var hi := Vector2(X if ix == 2 else c.x + 5.0, Z if iz == 2 else c.y + 3.3)
			var az: Array = []
			for j in 96:
				az.append(TAU * j / 96.0)
			var marks: Array = [lo, hi, Vector2(lo.x, hi.y), Vector2(hi.x, lo.y)]
			for s: Vector2 in STEMS:
				for e: float in [-RJ, RJ]:
					marks.append(s + Vector2(e, 0.0))
					marks.append(s + Vector2(0.0, e))
			for q: Vector2 in marks:
				if q.x > lo.x - 1e-3 and q.x < hi.x + 1e-3 and q.y > lo.y - 1e-3 and q.y < hi.y + 1e-3:
					az.append(fposmod((q - c).angle(), TAU))
			az.sort()
			var rays: Array = []
			for a: float in az:
				if rays.is_empty() or a - float(rays[rays.size() - 1]) > 2e-3:
					rays.append(a)
			var n := 18
			var pts: Array = []
			var nrm: Array = []
			for a: float in rays:
				var d := Vector2(cos(a), sin(a))
				var t := INF
				if absf(d.x) > 1e-7:
					t = minf(t, ((hi.x if d.x > 0.0 else lo.x) - c.x) / d.x)
				if absf(d.y) > 1e-7:
					t = minf(t, ((hi.y if d.y > 0.0 else lo.y) - c.y) / d.y)
				for i in 4:
					var q: Vector2 = (STEMS[i] as Vector2) - c
					var b := q.dot(d)
					var disc := b * b - (q.length_squared() - RJ * RJ)
					if b > 0.0 and disc > 0.0 and b - sqrt(disc) < t + 1e-3:
						t = b - sqrt(disc)
						round_[i].append((c + d * t).snapped(Vector2(1e-4, 1e-4)))
				var row := PackedVector3Array()
				var rn := PackedVector3Array()
				for j in n + 1:
					var p := c + d * lerpf(RG, t, pow(float(j) / n, 1.12))
					if j == n:
						p = p.snapped(Vector2(1e-4, 1e-4))
					row.append(Vector3(p.x, shell(p.x, p.y), p.y))
					rn.append(_down(p.x, p.y))
				pts.append(row)
				nrm.append(rn)
			for i in pts.size():
				var i1 := (i + 1) % pts.size()
				for j in n:
					_q(k, [pts[i][j], pts[i1][j], pts[i1][j + 1], pts[i][j + 1]], [nrm[i][j], nrm[i1][j], nrm[i1][j + 1], nrm[i][j + 1]])
			# the moon, and what holds it
			k.face("p.rea.moon", P.circle(RG + 0.03, YG - 0.012, 64, c), Vector3.DOWN)
			k.lathe_at("m.brzd", c, PackedVector2Array([V(RG - 0.035, YG - 0.075), V(RG + 0.05, YG - 0.075), V(RG + 0.05, YG + 0.02), V(RG - 0.035, YG + 0.02), V(RG - 0.035, YG - 0.075)]), 64)
	for i in 4:
		_stem(k, STEMS[i], round_[i])


static func _q(k: Kit, p: Array, n: Array) -> void:
	var u: Array = []
	for v: Vector3 in p:
		u.append(Vector2(v.x, v.z))
	M.q4(k, "m.rea.shell", p, n, u)


## a stem: from the floor to where the shell takes it up
static func _stem(k: Kit, c: Vector2, ring: Array) -> void:
	var by: Array = []
	for p: Vector2 in ring:
		by.append([fposmod((p - c).angle(), TAU), p])
	by.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var rays: Array = []
	for q: Array in by:
		if rays.is_empty() or float(q[0]) - float(rays[rays.size() - 1][0]) > 1.5e-3:
			rays.append(q)
	var top := sqrt((RJ - S0) / SA)
	var ys := [0.0, 0.25, 0.55, 0.9, 1.3, 1.7, 2.1, 2.5, 2.9, 3.3, 3.7, 4.1, 4.5, top]
	var pts: Array = []
	var nrm: Array = []
	for q: Array in rays:
		var d := Vector2(cos(q[0]), sin(q[0]))
		var row := PackedVector3Array()
		var rn := PackedVector3Array()
		for y: float in ys:
			var s := S0 + SA * y * y
			var p := c + d * s
			if y == top:
				p = q[1]
			row.append(Vector3(p.x, y, p.y) if y < top else Vector3(p.x, shell(p.x, p.y), p.y))
			rn.append(Vector3(d.x, -2.0 * SA * y, d.y).normalized() if y < top else _down(p.x, p.y))
		pts.append(row)
		nrm.append(rn)
	for i in pts.size():
		var i1 := (i + 1) % pts.size()
		for j in ys.size() - 1:
			_q(k, [pts[i][j], pts[i1][j], pts[i1][j + 1], pts[i][j + 1]], [nrm[i][j], nrm[i1][j], nrm[i1][j + 1], nrm[i][j + 1]])
	k.lathe_at("m.hone", c, PackedVector2Array([V(0.40, 0.0), V(0.40, 0.055), V(0.40, 0.055), V(0.375, 0.075), V(0.27, 0.095), V(0.19, 0.10)]), 40)
	k.lathe_at("m.brassd", c, PackedVector2Array([V(0.185, 0.098), V(0.232, 0.098), V(0.232, 0.125), V(0.185, 0.130)]), 40)
	k.sol_cyl(Vector3(c.x, 0, c.y), 0.38, 2.6)


# ------------------------------------------------------------------ floors and walls
## The ways people have always gone over a floor, for `worn` in sn_floor and in ls_readers_floor: lines of [x, z, half its width], in the zone's own metres. Thirty-six points in all.
## (Its own, not the world's: a floor's UVs are written before the zone is put where it stands. With the zone's place added, as in some rooms, the ways lie outside the house, and nobody sees them)
static func ways(lines: Array, k := 0.7, to := Vector2(1.4, -0.08)) -> Dictionary:
	var w := PackedVector4Array()
	for line: Array in lines:
		for j in line.size():
			w.append(Vector4(line[j][0], line[j][1], 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var n := w.size()
	if n > 36:
		push_error("ls_z_readers: %d points to the ways over a floor, and 36 is all it can have" % n)
	w.resize(36)
	return {"worn": w, "worn_n": mini(n, 36), "worn_k": k, "worn_to": to}


## a floor of boards or of clay tiles with those ways on it: the house's floor `from`, by another name
static func walked(m: RefCounted, from: String, name: String, way: Dictionary, o := {}) -> void:
	var row: Dictionary = ((m.get("added") as Dictionary)[from] as Dictionary).merged(o, true)
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_readers_floor.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", row["lib"], q[1]))
	var a: Color = m.call("avg", row["lib"])
	s.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
	s.set_shader_parameter("tint", (m.call("lin", row.get("tint", "ffffff")) as Vector3) * float(row.get("gain", 1.0)))
	for q: String in ["tile", "sat", "rough_mul", "rough_add", "nscale", "macro_k", "spec"]:
		if row.has(q):
			s.set_shader_parameter(q, row[q])
	for q: String in way:
		s.set_shader_parameter(q, way[q])
	row["mat"] = s
	m.call("add", name, row)


## The foot of a wall, along the line the wall was built on (ops: its own openings): a course of stone, or a board. It stops at whatever comes down to the floor, short by the trim that stands round it, or
## goes round the corner (a trim below nothing). A board's grain has to lie: ls_parts.gd's mould stands the picture up, which is right for stone and wrong for a plank, so a board is drawn here
static func foot(k: Kit, key: String, run: M.Run, ops := [], trim := 0.0, h := 0.14, d := 0.026) -> void:
	var gaps: Array = []
	for op: Dictionary in ops:
		if float(op.get("y", 0.0)) < h:
			var e := float(op["w"]) * 0.5 + float(op.get("foot", trim))
			gaps.append(Vector2(float(op["s"]) - e, float(op["s"]) + e))
	var prof := P.skirting(h, d)
	if key == "m.hone":
		P.mould(k, key, run, 0.0, prof, gaps)
		return
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	gaps.append(Vector2(run.L, run.L + 1.0))
	var from := 0.0
	for g: Vector2 in gaps:
		var x0 := from
		var x1 := minf(g.x, run.L)
		from = maxf(from, g.y)
		if x1 - x0 < 0.01:
			continue
		var acc := 0.20      # (inside one plank of the picture)
		for q in prof.size() - 1:
			var a := prof[q]
			var b := prof[q + 1]
			var l := a.distance_to(b)
			var up := Vector2(b.y - a.y, a.x - b.x).normalized()
			var n := run.n(x0) * up.x + Vector3(0, up.y, 0)
			M.q4(k, key, [run.p(x0, a.y, -a.x), run.p(x0, b.y, -b.x), run.p(x1, b.y, -b.x), run.p(x1, a.y, -a.x)], [n, n, n, n], [Vector2(acc, x0), Vector2(acc + l, x0), Vector2(acc + l, x1), Vector2(acc, x1)])
			acc += l
		for x: float in [x0, x1]:
			var f := PackedVector3Array([run.p(x, 0.0, 0.0)])
			for p: Vector2 in prof:
				f.append(run.p(x, p.y, -p.x))
			k.face(key, f, run.t(x) * (-1.0 if x == x0 else 1.0))


## and of a niche that comes down to the floor: its cheeks and its back (of a way through, only its cheeks: shut false)
static func foot_in(k: Kit, key: String, run: M.Run, op: Dictionary, deep: float, shut := true, h := 0.14, d := 0.026) -> void:
	var e := float(op["w"]) * 0.5
	var at: Array = []
	for q: Array in [[-e, 0.0], [-e, deep], [e, deep], [e, 0.0], [0.0, deep * 0.5]]:
		var v := run.p(float(op["s"]) + float(q[0]), 0.0, float(q[1]))
		at.append(Vector2(v.x, v.z))
	for j in 3:
		if shut or j != 1:
			foot(k, key, M.Flat.new(at[j], at[j + 1], at[4]), [], 0.0, h, d)


static func _floors(k: Kit) -> void:
	k.flat("f.rea.way", R(-GX + 0.03, -GZ + 0.03, GX - 0.03, GZ - 0.03), 0.0)
	k.band("m.brassd", R(-GX - 0.03, -GZ - 0.03, GX + 0.03, GZ + 0.03), R(-GX + 0.03, -GZ + 0.03, GX - 0.03, GZ - 0.03), 0.0)
	k.band("m.hone", R(-X, -Z, X, Z), R(-GX - 0.03, -GZ - 0.03, GX + 0.03, GZ + 0.03), 0.0)
	k.sol_floor(R(-X - 0.6, -Z - 2.0, X + 0.6, Z + 0.6), 0.0, 0.5)
	for mx: float in MX:
		for mz: float in MZ:
			k.lathe_at("c.rea.rug", Vector2(mx, mz), PackedVector2Array([V(2.30, 0.0), V(2.295, 0.010), V(2.27, 0.013), V(2.27, 0.013), V(0.0, 0.013)]), 56)


static func _walls(k: Kit) -> void:
	var mid := Vector2.ZERO
	M.wall(k, "m.limeg", M.Flat.new(Vector2(-X, -Z), Vector2(X, -Z), mid), 1.0, 0.0, EAVE + 0.05, [DOOR], {"revkey": "m.limeg", "sillkey": "m.hone"})
	M.wall(k, "m.limeg", M.Flat.new(Vector2(-X, Z), Vector2(X, Z), mid), 0.6, 0.0, EAVE + 0.05)
	M.wall(k, "m.limeg", M.Flat.new(Vector2(X, -Z), Vector2(X, Z), mid), 0.6, 0.0, EAVE + 0.05)
	foot(k, "m.rea.oak", M.Flat.new(Vector2(-X, -Z), Vector2(X, -Z), mid), [DOOR])
	foot(k, "m.rea.oak", M.Flat.new(Vector2(-X, Z), Vector2(X, Z), mid))
	foot(k, "m.rea.oak", M.Flat.new(Vector2(X, -Z), Vector2(X, Z), mid))
	var way := {"s": Z, "w": 2.0, "h": 3.0, "rise": 0.9}
	var ops := [way, {"s": Z - 6.8, "w": 1.10, "y": GY, "h": 2.12, "rise": 0.36}, {"s": Z + 6.8, "w": 1.10, "y": GY, "h": 2.12, "rise": 0.36}]
	M.wall(k, "m.limeg", M.Flat.new(Vector2(-X, -Z), Vector2(-X, Z), mid), 0.55, 0.0, EAVE + 0.05, ops, {"revkey": "m.limeg", "sillkey": "m.hone", "back": true})
	foot(k, "m.rea.oak", M.Flat.new(Vector2(-X, -Z), Vector2(-X, Z), mid), ops)


# ------------------------------------------------------------------ the books
## a case (part), its foot at the origin against the wall, facing +z. low: cupboards under a ledge and five shelves; else four shelves
static func _case(k: Kit, w: float, low: bool, sd: int) -> String:
	var nm := "rcase_%d_%d_%d" % [roundi(w * 1000.0), int(low), sd]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = sd * 977 + int(low) * 31 + roundi(w * 1000.0)
	var h := 3.0 if low else 2.08
	var d := CD if low else CU
	var hw := w * 0.5
	var key := "m.rea.oak"
	p.quad("m.beamd", Vector3(-hw, 0, 0.012), Vector3(hw, 0, 0.012), Vector3(hw, h, 0.012), Vector3(-hw, h, 0.012), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		p.bx(key, minf(s * hw, s * (hw - 0.042)), 0.0, 0.0, maxf(s * hw, s * (hw - 0.042)), h - 0.16, d, 0.006, "nb")
	var y0 := 0.08
	var n := 4
	var ds := d - 0.012
	if low:
		y0 = 0.86
		n = 5
		p.bx(key, -hw + 0.042, 0.0, 0.0, hw - 0.042, 0.085, d - 0.045, 0.0, "nbew")
		p.quad(key, Vector3(-hw + 0.042, 0.085, d - 0.030), Vector3(hw - 0.042, 0.085, d - 0.030), Vector3(hw - 0.042, 0.815, d - 0.030), Vector3(-hw + 0.042, 0.815, d - 0.030), Vector3.BACK)
		var m := maxi(2, roundi(w / 0.52))
		var cw := (w - 0.084) / m
		for j in m:      # little doors, each a frame round a sunk panel
			var x0 := -hw + 0.042 + cw * j + 0.006
			var x1 := x0 + cw - 0.012
			for q: Array in [[x0, 0.095, x1, 0.165], [x0, 0.735, x1, 0.805], [x0, 0.165, x0 + 0.062, 0.735], [x1 - 0.062, 0.165, x1, 0.735]]:
				p.bx(key, q[0], q[1], d - 0.030, q[2], q[3], d - 0.008, 0.004, "n")
			var kx := x1 - 0.031 if j % 2 == 0 else x0 + 0.031
			p.lathe_z("m.brassd", Vector3(kx, 0.47, d - 0.008), 0.015, 0.020, 9)
		p.bx(key, -hw, 0.815, 0.0, hw, 0.858, d + 0.075, 0.008, "newb")
		p.quad(key, Vector3(-hw, 0.815, d), Vector3(hw, 0.815, d), Vector3(hw, 0.815, d + 0.067), Vector3(-hw, 0.815, d + 0.067), Vector3.DOWN)
	else:
		p.bx(key, -hw + 0.042, 0.0, 0.0, hw - 0.042, y0 - 0.014, d - 0.02, 0.0, "nbew")
	var top := h - 0.16
	var ch := (top - y0) / n
	for j in n:
		var y := y0 + ch * j
		p.bx(key, -hw + 0.042, y - 0.014, 0.0, hw - 0.042, y + 0.012, ds, 0.003, "new")
		_shelf(p, g, -hw + 0.046, hw - 0.046, y + 0.012, ch - 0.030, d)
	# the head: a frieze, and a moulding that throws a line of shadow
	p.bx(key, -hw, top, 0.0, hw, h - 0.05, d + 0.006, 0.0, "newt")
	p.bx(key, -hw, h - 0.055, 0.0, hw, h, d + 0.050, 0.010, "new")
	p.quad("m.brassd", Vector3(-hw, top + 0.030, d + 0.0075), Vector3(hw, top + 0.030, d + 0.0075), Vector3(hw, top + 0.038, d + 0.0075), Vector3(-hw, top + 0.038, d + 0.0075), Vector3.BACK)
	p.sol_box(-hw, 0.0, 0.0, hw, h, d + (0.06 if low else 0.0))
	return nm


## what a book is bound in here: calf, madder, vellum, bottle green, black
const BOUND := ["c.rea.calf", "c.rea.madd", "c.rea.vell", "c.rea.bott", "c.rea.blk"]

## The books are one picture (core/materials/patterns/order/book-spines, 1.6 m square), cut into what stands in it: [left, right, head, foot, what its boards are of (BOARDS)].
## These are fit for a work in several volumes ...
const FINE := [[0.2996, 0.3858, 0.0116, 0.359, "k"], [1.2142, 1.2933, 0.0124, 0.359, "m"], [1.4320, 1.5413, 0.0107, 0.359, "m"], [0.6773, 0.7618, 0.0213, 0.359, "k"], [0.4738, 0.5058, 0.0187, 0.359, "m"],
	[0.5067, 0.5858, 0.0124, 0.359, "t"], [1.1164, 1.2133, 0.0213, 0.359, "v"], [1.5449, 1.6738, 0.0267, 0.359, "k"], [0.0578, 0.1840, 0.4204, 0.7627, "b"], [0.2427, 0.3404, 0.4053, 0.7627, "m"],
	[0.9547, 1.0444, 0.4071, 0.7627, "k"], [1.0471, 1.1467, 0.4196, 0.7627, "m"], [1.1484, 1.2409, 0.4107, 0.7627, "b"], [1.5369, 1.5804, 0.4142, 0.7627, "g"], [1.5840, 1.6533, 0.4142, 0.7627, "k"],
	[0.3716, 0.4649, 0.8249, 1.1796, "b"], [0.4667, 0.5520, 0.8267, 1.1796, "k"], [0.6933, 0.8356, 0.8196, 1.1796, "k"], [1.3236, 1.4267, 0.8053, 1.1796, "m"], [0.1004, 0.1964, 1.2231, 1.584, "k"],
	[0.1982, 0.2853, 1.2284, 1.584, "v"], [0.2862, 0.3582, 1.2231, 1.584, "g"], [0.6818, 0.7627, 1.2249, 1.584, "m"], [0.7636, 0.8498, 1.2444, 1.584, "b"], [0.9618, 1.0293, 1.2284, 1.584, "m"],
	[1.0302, 1.1111, 1.2338, 1.584, "b"], [1.1120, 1.1947, 1.2356, 1.584, "k"]]
## ... these there is one of, with a tag on it, or a cord, or no back at all ...
const ODD := [[0.3884, 0.4720, 0.0107, 0.359, "b"], [0.5867, 0.6764, 0.0178, 0.359, "g"], [0.7627, 0.8400, 0.0196, 0.359, "t"], [1.2942, 1.3422, 0.0220, 0.359, "t"], [1.3440, 1.4311, 0.0196, 0.359, "g"],
	[0.1876, 0.2409, 0.4142, 0.7627, "t"], [0.3422, 0.4827, 0.4071, 0.7627, "k"], [0.4844, 0.5671, 0.4213, 0.7627, "k"], [0.8942, 0.9529, 0.4107, 0.7627, "t"], [1.2418, 1.3218, 0.4338, 0.7627, "t"],
	[0.0596, 0.1609, 0.8089, 1.1796, "t"], [0.5529, 0.6124, 0.8124, 1.1796, "g"], [0.6133, 0.6924, 0.8231, 1.1796, "t"], [0.8364, 0.9653, 0.8213, 1.1796, "g"], [0.9662, 1.0782, 0.8071, 1.1796, "m"],
	[1.0791, 1.1813, 0.8089, 1.1796, "t"], [1.1822, 1.2409, 0.8380, 1.1796, "t"], [1.2418, 1.3227, 0.8356, 1.1796, "k"], [1.4276, 1.5164, 0.8196, 1.1796, "g"], [0.0, 0.0987, 1.2249, 1.584, "b"],
	[0.8516, 0.9609, 1.2480, 1.584, "t"], [1.1956, 1.2942, 1.2213, 1.584, "t"]]
## ... these are tied up in a heap ...
const HEAPS := [[0.0764, 0.2951, 0.0231, 0.359, "t"], [0.8409, 1.1156, 0.0213, 0.359, "k"], [0.5680, 0.8924, 0.4196, 0.7627, "m"], [1.3227, 1.5360, 0.4267, 0.7627, "t"], [1.5173, 1.6587, 0.8267, 1.1796, "t"],
	[0.1627, 0.3707, 0.8320, 1.1796, "m"], [0.3591, 0.6800, 1.2320, 1.584, "b"], [1.2951, 1.6000, 1.2302, 1.584, "m"]]
## ... and these lie by themselves
const LYING := [[0.576, 0.878, 0.422, 0.483, "m"], [0.580, 0.885, 0.489, 0.556, "t"], [0.575, 0.886, 0.560, 0.606, "g"], [0.571, 0.886, 0.612, 0.658, "t"], [0.578, 0.878, 0.662, 0.689, "m"],
	[0.363, 0.676, 1.234, 1.278, "b"], [0.368, 0.673, 1.284, 1.342, "t"], [0.365, 0.675, 1.366, 1.443, "k"], [0.365, 0.675, 1.450, 1.498, "t"]]
## plain places in it, for the boards of a book: black, tan, madder, green, brown, vellum; and the edges of leaves, whose lines run from a book's back to its front
const BOARDS := {"k": [0.487, 0.563, 0.600, 0.691], "t": [0.509, 0.583, 0.150, 0.239], "m": [0.687, 0.757, 1.450, 1.534], "g": [1.434, 1.510, 1.040, 1.131], "b": [1.156, 1.235, 0.520, 0.615], "v": [1.122, 1.207, 0.200, 0.302]}
const LEAVES := [0.7665, 0.8355, 0.024, 0.353]


## a piece of the picture on a face: its corners, left foot first and once round
static func _cut(p: Kit, t: Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	M.q4(p, "m.rea.books", [a, b, c, d], [n, n, n, n], [Vector2(t[0], t[3]), Vector2(t[1], t[3]), Vector2(t[1], t[2]), Vector2(t[0], t[2])])


## the board of a book, on its left or its right (s); and the edges of its leaves above
static func _board(p: Kit, t: Array, s: float, x: float, y: float, h: float, z0: float, z: float) -> void:
	_cut(p, BOARDS[t[4]], Vector3(x, y, z0 if s < 0.0 else z), Vector3(x, y, z if s < 0.0 else z0), Vector3(x, y + h, z if s < 0.0 else z0), Vector3(x, y + h, z0 if s < 0.0 else z), Vector3(s, 0, 0))


static func _head(p: Kit, x0: float, x1: float, y: float, z0: float, z: float) -> void:
	_cut(p, LEAVES, Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y, z0), Vector3(x0, y, z0), Vector3.UP)


## a book that stands by itself (t: of FINE), its back rounded; behind: one can get there too
static func _tome(p: Kit, t: Array, x0: float, x1: float, y: float, h: float, z0: float, z: float, behind := false) -> void:
	var w := x1 - x0
	var b := minf(w * 0.20, 0.009)
	var at: Array = []
	var nn: Array = []
	for j in 4:
		var e := j / 1.5 - 1.0
		at.append(Vector3(x0 + w * j / 3.0, y, z - b * e * e))
		nn.append(Vector3(4.0 * b * e / w, 0, 1).normalized())
	var up := Vector3(0, h, 0)
	for j in 3:
		var u0 := lerpf(t[0], t[1], j / 3.0)
		var u1 := lerpf(t[0], t[1], (j + 1) / 3.0)
		M.q4(p, "m.rea.books", [at[j], at[j + 1], at[j + 1] + up, at[j] + up], [nn[j], nn[j + 1], nn[j + 1], nn[j]], [Vector2(u0, t[3]), Vector2(u1, t[3]), Vector2(u1, t[2]), Vector2(u0, t[2])])
	_board(p, t, -1.0, x0, y, h, z0, z - b)
	_board(p, t, 1.0, x1, y, h, z0, z - b)
	_head(p, x0, x1, y + h - 0.004, z0, z - b * 0.4)
	if behind:
		_cut(p, LEAVES, Vector3(x1, y, z0 + 0.004), Vector3(x0, y, z0 + 0.004), Vector3(x0, y + h, z0 + 0.004), Vector3(x1, y + h, z0 + 0.004), Vector3.FORWARD)


## and one that lies (of LYING), t thick
static func _lies(p: Kit, q: Array, x0: float, x1: float, y: float, t: float, z0: float, z1: float) -> void:
	_cut(p, q, Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y + t, z1), Vector3(x0, y + t, z1), Vector3.BACK)
	_cut(p, BOARDS[q[4]], Vector3(x0, y + t, z1), Vector3(x1, y + t, z1), Vector3(x1, y + t, z0), Vector3(x0, y + t, z0), Vector3.UP)
	_board(p, q, -1.0, x0, y, t, z0, z1)
	_board(p, q, 1.0, x1, y, t, z0, z1)


## a stretch of books side by side, each with its own height and depth. Where two meet, a board shows if its book is the taller, or stands further out, or both. Gives where it ends
static func _row(p: Kit, g: RandomNumberGenerator, x: float, x1: float, y: float, h: float, d: float, n: int) -> float:
	var was := 0.0      # (how high the one before stands: nothing)
	var last: Array = []
	for i in n:
		var t: Array = []
		var s := 0.0
		for tries in 5:
			var c := g.randf()
			var of: Array = HEAPS if c < 0.10 else (ODD if c < 0.42 else FINE)
			t = of[g.randi() % of.size()]
			s = minf(g.randf_range(0.80, 0.95), (h - 0.012) / (float(t[3]) - float(t[2])))
			if x + (float(t[1]) - float(t[0])) * s <= x1:
				break
			t = []
		if t.is_empty():
			break
		var w := (float(t[1]) - float(t[0])) * s
		var bh := (float(t[3]) - float(t[2])) * s
		var z := d - g.randf_range(0.036, 0.058)
		_cut(p, t, Vector3(x, y, z), Vector3(x + w, y, z), Vector3(x + w, y + bh, z), Vector3(x, y + bh, z), Vector3.BACK)
		if t in HEAPS:
			_cut(p, BOARDS[t[4]], Vector3(x, y + bh - 0.002, z), Vector3(x + w, y + bh - 0.002, z), Vector3(x + w, y + bh - 0.002, 0.03), Vector3(x, y + bh - 0.002, 0.03), Vector3.UP)
		else:
			_head(p, x, x + w, y + bh - 0.004, 0.03, z)
		if last.is_empty() or bh > was or z > float(last[1]):
			_board(p, t, -1.0, x, y, bh, 0.03, z)
		if not last.is_empty() and (was > bh or float(last[1]) > z):
			_board(p, last[0], 1.0, x, y, was, 0.03, last[1])
		was = bh
		last = [t, z]
		x += w      # (they touch: through a gap of a millimetre there is a line of light)
	if not last.is_empty():
		_board(p, last[0], 1.0, x, y, was, 0.03, last[1])
	return x


static func _shelf(p: Kit, g: RandomNumberGenerator, x0: float, x1: float, y: float, h: float, d: float) -> void:
	var x := x0 + 0.002
	while x < x1 - 0.045:
		var c := g.randf()
		var left := x1 - x
		if c < 0.08 and left > 0.19 and x > x0 + 0.1:      # a gap, and one that leans into it
			p.push(Transform3D(Basis(Vector3.BACK, 0.30), Vector3(x + 0.085, y, 0)))
			_tome(p, FINE[g.randi() % FINE.size()], -0.021, 0.021, 0.0, g.randf_range(0.24, 0.30), 0.06, d - 0.055)
			p.pop()
			x += 0.17
		elif c < 0.19 and left > 0.28:      # some lying down
			var yy := y
			for q in g.randi_range(2, 4):
				var t := g.randf_range(0.024, 0.050)
				var o := g.randf_range(-0.014, 0.014)
				_lies(p, LYING[g.randi() % LYING.size()], x + 0.018 + o, x + 0.252 + o, yy, t, 0.05, d - 0.045 + o)
				yy += t
			x += 0.27
		elif c < 0.30 and left > 0.32:      # one work in several volumes, and as often as not one of them is out
			var vols := g.randi_range(4, 6)
			var out := g.randi() % (vols * 2)
			var vh := minf(g.randf_range(0.25, 0.32), h - 0.02)
			var t: Array = FINE[g.randi() % FINE.size()]
			for q in vols:
				if q != out:
					_tome(p, t, x + 0.004 + 0.302 * q / vols, x + 0.004 + 0.302 * (q + 1) / vols, y, vh, 0.03, d - 0.045)
			x += 0.31
		else:
			var to := _row(p, g, x, x1, y, h, d, g.randi_range(3, 8))
			if to == x:
				break
			x = to


## where the cases stand: [middle along the wall, how wide], for each wall: n, s (along x), e, w (along z)
static func _rows(low: bool) -> Dictionary:
	var out := {"n": [], "s": [], "e": [], "w": []}
	var fill := func(a: float, b: float, n: int, to: String) -> void:
		for j in n:
			out[to].append([a + (b - a) * (j + 0.5) / n, (b - a) / n])
	fill.call(-X, X, 16, "s")
	if low:
		fill.call(-X, 10.55, 13, "n")
		fill.call(13.45, X, 1, "n")
	else:
		fill.call(-X, X, 16, "n")
	var ez := Z - CD if low else Z - CU
	fill.call(-ez, ez, 12, "e")
	if low:
		fill.call(-ez, -1.25, 5, "w")
		fill.call(1.25, ez, 5, "w")
	else:
		fill.call(-ez, -7.42, 2, "w")
		fill.call(-6.18, 6.18, 6, "w")
		fill.call(7.42, ez, 2, "w")
	return out


static func _on(wall: String, s: float, y := 0.0) -> Transform3D:
	match wall:
		"n": return Transform3D(Basis.IDENTITY, Vector3(s, y, -Z))
		"s": return Transform3D(Basis(Vector3.UP, PI), Vector3(s, y, Z))
		"e": return Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X, y, s))
	return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-X, y, s))


static func _cases(k: Kit) -> void:
	var i := 0
	for low: bool in [true, false]:
		var rows := _rows(low)
		for wall: String in rows:
			for q: Array in rows[wall]:
				i += 1
				k.put(_case(k, q[1], low, (i * 7) % 3), _on(wall, q[0], 0.0 if low else GY))
	_signs(k)


## Between the lower cases and the gallery a board closes the wall, and on it, gilt, stand the sixteen signs under which one begins to look in the Catalogue (ls_parts.gd, `SIGNS`), once round from the door the way the
## house turns: three or four presses to a sign, and as many brass nails beside it as the press is on in its row
static func _signs(k: Kit) -> void:
	var rows := _rows(true)
	var order: Array = []
	for q: Array in [["n", true], ["w", false], ["s", false], ["e", true]]:
		var row: Array = (rows[q[0]] as Array).duplicate()
		row.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] > b[0]) if q[1] else (a[0] < b[0]))
		for c: Array in row:
			order.append([q[0], c[0], c[1]])
	order.append(order.pop_front())      # (the one press on the near side of the door is the last)
	var which := 0
	var nth := 0
	for c: Array in order:
		if nth == (4 if which % 4 == 2 else 3):
			which += 1
			nth = 0
		var hw := float(c[2]) * 0.5
		var d := CD - 0.030
		k.push(_on(c[0], c[1]))
		M.q4(k, "m.rea.oak", [Vector3(-hw, 2.995, d), Vector3(-hw, GY - 0.10, d), Vector3(hw, GY - 0.10, d), Vector3(hw, 2.995, d)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(0.20, -hw), V(0.405, -hw), V(0.405, hw), V(0.20, hw)])
		k.put(P.sigil(k, which, "m.giltm", false), Transform3D(Basis.from_scale(Vector3(0.215, 0.215, 0.30)), Vector3(0.0, 3.098, d)))
		for j in nth + 1:
			k.lathe_z("m.brassd", Vector3(0.130 + 0.034 * j, 3.098, d), 0.0075, 0.010, 8)
		k.pop()
		nth += 1


# ------------------------------------------------------------------ the gallery
## its edge, once round (x, z): straight, and out into the room in three of the corners. (Not in the fourth: that is where one comes in)
static func edge(inset := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in [[Vector2(1, -1), false], [Vector2(1, 1), true], [Vector2(-1, 1), true], [Vector2(-1, -1), true]]:
		var s: Vector2 = q[0]
		var c := Vector2(GX * s.x, GZ * s.y)
		if not q[1]:
			out.append(c - s * inset)
			continue
		# (once round goes from the north-east corner southward: so into this one along z when the corner is at the east or south ...)
		var pts: Array = []
		for j in 13:
			var a := PI * 0.5 * j / 12.0
			pts.append(c - Vector2(s.x * sin(a), s.y * cos(a)) * (BR - inset * -1.0))
		if s.x * s.y < 0.0:
			pts.reverse()
		for p: Vector2 in pts:
			out.append(p)
	return out


static func _gallery(k: Kit) -> void:
	var th := 0.10
	for q: Array in [[-X, -Z, X, -GZ], [-X, GZ, X, Z], [-X, -GZ, -GX, GZ], [GX, -GZ, X, GZ]]:
		k.flat("f.rea", R(q[0], q[1], q[2], q[3]), GY)
		k.flat("m.rea.oak", R(q[0], q[1], q[2], q[3]), GY - th, false)
		k.sol_box(q[0], GY - 0.16, q[1], q[2], GY, q[3])
	for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		var c := Vector2(GX * s.x, GZ * s.y)
		var poly := PackedVector2Array([c])
		for j in 17:
			var a := PI * 0.5 * j / 16.0
			poly.append(c - Vector2(s.x * sin(a), s.y * cos(a)) * BR)
		k.flat("f.rea", poly, GY)
		k.flat("m.rea.oak", poly, GY - th, false)
		var hull := PackedVector3Array()
		for p: Vector2 in poly:
			hull.append(Vector3(p.x, GY - 0.16, p.y))
			hull.append(Vector3(p.x, GY, p.y))
		k.sol_hull(hull)
	var e := edge()
	k.sweep("m.rea.oak", e, PackedVector2Array([V(-0.02, -0.17), V(0.05, -0.17), V(0.05, -0.17), V(0.065, -0.13), V(0.065, 0.02), V(0.065, 0.02), V(-0.05, 0.02)]), GY, {"closed": true})
	k.sweep("m.rea.oak", e, PackedVector2Array([V(-0.05, -0.10), V(-0.05, -0.17), V(-0.02, -0.17)]), GY, {"closed": true, "flip": false})
	k.sweep("m.rea.oak", e, PackedVector2Array([V(-0.035, 0.985), V(0.045, 0.985), V(0.055, 1.0), V(0.055, 1.02), V(0.035, 1.04), V(-0.025, 1.04), V(-0.045, 1.02), V(-0.045, 1.0), V(-0.035, 0.985)]), GY, {"closed": true})
	k.sweep("m.rea.oak", e, PackedVector2Array([V(-0.012, 0.10), V(0.022, 0.10), V(0.022, 0.13), V(-0.012, 0.13), V(-0.012, 0.10)]), GY, {"closed": true})
	# its bars: thin, and close
	if not k.has_part("rea_bar"):
		var b := k.part("rea_bar", 0.0)
		b.bx("m.rea.oak", -0.011, 0.0, -0.011, 0.011, 0.90, 0.011, 0.0, "tb")
		var c := k.part("rea_post", 0.0)
		c.bx("m.rea.oak", -0.030, 0.0, -0.030, 0.030, 0.985, 0.030, 0.006, "tb")
	for j in e.size():
		var a := e[j]
		var b := e[(j + 1) % e.size()]
		var l := a.distance_to(b)
		var d := (b - a) / l
		var n := maxi(1, roundi(l / 0.115))
		var yaw := atan2(-d.y, d.x)
		for i in n:
			var p := a + d * l * (i + 0.5) / n
			var post := l > 1.0 and (i % 16 == 0 or i == n - 1)
			k.put("rea_post" if post else "rea_bar", k.at(Vector3(p.x, GY + (0.02 if post else 0.115), p.y), yaw))
		var m := (a + b) * 0.5
		k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, yaw), Vector3(m.x, GY + 0.53, m.y)), "size": Vector3(l + 0.05, 1.06, 0.09)})
	# what carries it: brackets off the cases, and under each of the corners two posts that open as the stems do
	if not k.has_part("rea_brk"):
		var b := k.part("rea_brk", 0.0)
		b.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO))
		var poly := PackedVector2Array([V(CD - 0.01, GY - 0.10), V(CD - 0.01, 2.12)])
		for j in 11:
			var t := j / 10.0
			poly.append(V(CD + 0.02 + 1.20 * t, 2.16 + (GY - 0.17 - 2.16) * (1.0 - (1.0 - t) * (1.0 - t))))
		poly.append(V(CD + 1.22, GY - 0.10))
		P.slab(b, "m.rea.oak", poly, -0.030, 0.030)
		b.pop()
	var rows := _rows(true)
	for wall: String in rows:
		var at: Array = []
		for q: Array in rows[wall]:
			for s: float in [-0.5, 0.5]:
				var x := float(q[0]) + float(q[1]) * s
				if not at.any(func(v: float) -> bool: return absf(v - x) < 0.1):
					at.append(x)
		for x: float in at:
			var lim := X if wall in ["n", "s"] else Z
			if absf(x) > lim - 1.3:
				continue
			k.put("rea_brk", _on(wall, x))
	for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		for a: float in [14.0, 76.0]:
			var c := Vector2(GX * s.x, GZ * s.y) - Vector2(s.x * sin(deg_to_rad(a)), s.y * cos(deg_to_rad(a))) * (BR - 0.12)
			var prof := PackedVector2Array([V(0.095, 0.0), V(0.095, 0.06), V(0.075, 0.075)])
			for j in 12:
				var t := j / 11.0
				prof.append(V(0.050 + 0.30 * pow(maxf(0.0, t - 0.25) / 0.75, 2.0), 0.08 + (GY - 0.18) * t))
			k.lathe_at("m.rea.oak", c, prof, 18)
			k.sol_cyl(Vector3(c.x, 0, c.y), 0.10, 2.8)


# ------------------------------------------------------------------ the stairs in the wall
const SX0 := -17.70
const SX1 := -16.55
const RISE := GY / 19.0
const RUN := 0.26
const SZ := 1.30                       # where the first riser stands


static func _stairs(k: Kit, z: Variant) -> void:
	# the passage between them
	k.flat("m.hone", R(-18.0, -1.0, -16.55, 1.0), 0.0)
	k.sol_floor(R(-18.4, -1.6, -16.4, 1.6), 0.0, 0.5)
	M.vault(k, "m.limeg", Vector2(-16.55, 0), Vector2(-17.70, 0), 2.0, 2.1, 0.9)
	for sg: float in [-1.0, 1.0]:
		var x0 := SX0 if sg < 0.0 else -SX1
		var x1 := SX1 if sg < 0.0 else -SX0
		if sg > 0.0:
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		var hall := x1 if sg < 0.0 else x0      # which of its sides is the hall's
		var far := x0 if sg < 0.0 else x1
		var xc := (x0 + x1) * 0.5
		var end := -7.45
		var up := -SZ - RUN * 19.0
		k.flat("m.hone", R(x0, -SZ - 0.1, x1, -1.0), 0.0)
		k.stair("m.rea.oak", xc, 0.0, -SZ, x1 - x0, RISE, RUN, 19)
		k.flat("f.rea", R(x0, end, x1, up), GY)
		k.sol_box(x0, GY - 0.3, end, x1, GY, up + 0.05)
		var o := {"solid": true}
		M.wall(k, "m.limeg", M.Flat.new(Vector2(far, end), Vector2(far, -1.0), Vector2(xc, -4.0)), 0.28, 0.0, 6.2, [], o)
		M.wall(k, "m.limeg", M.Flat.new(Vector2(x0, end), Vector2(x1, end), Vector2(xc, -4.0)), 0.28, 0.0, 6.2, [], o)
		k.quad("m.limeg", Vector3(hall, EAVE, end), Vector3(hall, EAVE, -1.0), Vector3(hall, 6.2, -1.0), Vector3(hall, 6.2, end), Vector3(signf(xc - hall), 0, 0))
		# its ceiling goes up with it: the same narrow barrel, level at the foot and at the head
		var line := [[-1.0, 2.2], [-SZ, 2.2], [up, GY + 2.12], [end, GY + 2.12]]
		var run := func(zz: float) -> float:
			for j in 3:
				if zz >= float(line[j + 1][0]) - 1e-6:
					return lerpf(line[j][1], line[j + 1][1], (zz - float(line[j][0])) / (float(line[j + 1][0]) - float(line[j][0])))
			return line[3][1]
		var zs := [-1.0, -SZ, -2.5, -3.7, -4.9, up, end]
		var n := 10
		for j in zs.size() - 1:
			for i in n:
				var pt := func(q: float, zz: float) -> Vector3: return Vector3(lerpf(x0, x1, (q + 1.0) * 0.5), float(run.call(zz)) + 0.42 * (1.0 - q * q), zz)
				var q0 := -1.0 + 2.0 * i / n
				var q1 := -1.0 + 2.0 * (i + 1) / n
				var nn := func(q: float) -> Vector3: return Vector3(-2.0 * 0.42 * q / ((x1 - x0) * 0.5), -1.0, 0.0).normalized()
				var a: Vector3 = pt.call(q0, zs[j])
				var b: Vector3 = pt.call(q0, zs[j + 1])
				var c: Vector3 = pt.call(q1, zs[j + 1])
				var d: Vector3 = pt.call(q1, zs[j])
				M.q4(k, "m.limeg", [a, b, c, d], [nn.call(q0), nn.call(q0), nn.call(q1), nn.call(q1)], [Vector2(-a.z, q0 * 0.7), Vector2(-b.z, q0 * 0.7), Vector2(-b.z, q1 * 0.7), Vector2(-a.z, q1 * 0.7)])
		k.quad("m.limeg", Vector3(x0, 2.1, -1.0), Vector3(x1, 2.1, -1.0), Vector3(x1, 2.7, -1.0), Vector3(x0, 2.7, -1.0), Vector3.FORWARD)
		# a rail, on the wall side of the hall
		var rx := hall + 0.055 * signf(xc - hall)
		k.tube("m.brassd", PackedVector3Array([Vector3(rx, 0.98, -SZ + 0.15), Vector3(rx, 0.98 + RISE, -SZ - 0.1), Vector3(rx, GY + 0.98, up), Vector3(rx, GY + 0.98, up - 0.15)]), 0.016, 8, true)
		for j in 5:
			var zz := lerpf(-SZ - 0.2, up + 0.2, j / 4.0)
			k.tube("m.brassd", PackedVector3Array([Vector3(hall, 0.93 + RISE + (-SZ - zz) / RUN * RISE, zz), Vector3(rx, 0.97 + RISE + (-SZ - zz) / RUN * RISE, zz)]), 0.008, 5)
		k.put(P.sconce(k, "g.oil"), k.at(Vector3(far, GY + 1.45, -5.7), PI * 0.5 * signf(xc - far)))
		if sg > 0.0:
			k.pop()


# ------------------------------------------------------------------ the Answers
static func _answers(k: Kit, z: Variant) -> void:
	var x1 := AX - PITCH * 25.0
	var h := FOOT + ROW * 16.0
	k.flat("m.hone", R(-32.0, -1.08, -18.0, 1.08), 0.0)      # (it goes in under the cases' toes)
	k.bx("c.rea.rug", -31.0, 0.0, -0.46, -18.2, 0.012, 0.46, 0.004, "b")
	k.sol_floor(R(-32.4, -1.5, -18.0, 1.5), 0.0, 0.5)
	# its two ends
	M.wall(k, "m.limeg", M.Flat.new(Vector2(-18.0, -1.4), Vector2(-18.0, 1.4), Vector2(-25, 0)), 0.30, 0.0, 8.3, [{"s": 1.4, "w": 2.0, "h": 3.0, "rise": 0.9}], {"revkey": "m.limeg", "sillkey": "m.hone"})
	M.wall(k, "m.limeg", M.Flat.new(Vector2(-32.0, -1.4), Vector2(-32.0, 1.4), Vector2(-25, 0)), 0.5, 0.0, 8.3, [{"s": 1.4, "w": 1.5, "h": 6.6, "y": 0.0, "rise": 4.6, "deep": 0.30, "shut": true, "fill": "m.limeg", "fill_d": 0.30, "nosill": 1}], {"revkey": "m.limeg"})
	k.flat("m.hone", R(-32.3, -0.75, -32.0, 0.75), 0.0)
	M.vault(k, "m.limeg", Vector2(-18.0, 0), Vector2(-32.0, 0), 2.0, h + 0.10, 1.0)
	for s: float in [-1.0, 1.0]:
		# (six millimetres before the plaster at either end: in one plane with it, the last board and the wall shimmer through one another)
		k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(x1, 0, -0.994)) if s < 0.0 else Transform3D(Basis(Vector3.UP, PI), Vector3(AX, 0, 0.994)))
		_wall_of_years(k, s < 0.0)
		k.pop()
	# what is left of its length, either end: plain lime, as thick as the cases are
	for q: Array in [[-18.5, -18.0], [-32.0, x1]]:
		for s: float in [-1.0, 1.0]:
			k.quad("m.limeg", Vector3(q[0], 0, s), Vector3(q[1], 0, s), Vector3(q[1], h + 0.10, s), Vector3(q[0], h + 0.10, s), Vector3(0, 0, -s))
			foot(k, "m.rea.oak", M.Flat.new(Vector2(q[0], s), Vector2(q[1], s), Vector2(float(q[0]), 0.0)))
			k.sol_box(q[0], 0.0, minf(s, s * 1.4), q[1], h, maxf(s, s * 1.4))


## one side: four hundred places, twenty-five to a shelf. Its face at z 0, going back; the first year at the left
static func _wall_of_years(k: Kit, second: bool) -> void:
	var key := "m.rea.oak"
	var L := PITCH * 25.0
	var h := FOOT + ROW * 16.0
	k.quad("m.beamd", Vector3(0, 0, -0.36), Vector3(L, 0, -0.36), Vector3(L, h, -0.36), Vector3(0, h, -0.36), Vector3.BACK)
	k.bx(key, 0.0, 0.0, -0.36, L, FOOT, -0.02, 0.0, "nbew")
	for j in 26:
		var x := PITCH * j
		k.bx(key, x - 0.016, FOOT, -0.36, x + 0.016, h, 0.0, 0.0, "nbt")
	for r in 17:
		var y := FOOT + ROW * r
		k.bx(key, 0.0, y - 0.013, -0.36, L, y + 0.013, -0.006, 0.0, "new")
	k.bx(key, -0.02, h, -0.36, L + 0.02, h + 0.10, 0.03, 0.012, "nt")
	k.sol_box(0.0, 0.0, -0.40, L, h, 0.0)
	for r in 16:
		for c in 25:
			var year := (400 if second else 0) + 25 * r + c + 1
			if year > 797:
				continue
			k.put(_year(k, (year - 1) / 100, 3 if year == 797 else 12, year == 241), k.at(Vector3(PITCH * (c + 0.5), FOOT + ROW * r + 0.013, 0.0)))


## the house's paper lantern, with its caps closed underneath (seen from straight below there was a slit)
static func _lant(k: Kit, drop: float, r: float, h: float) -> String:
	var nm := P.lantern(k, drop, r, h, "p.oil")
	var p := k.part(nm, 0.0)
	if not p.has_meta("shut"):
		p.set_meta("shut", true)
		p.lathe("m.brassl", PackedVector2Array([V(r * 0.96, -drop - 0.018), V(r * 1.021, -drop - 0.018)]), 20)
		p.lathe("m.brassl", PackedVector2Array([V(r * 1.021, -drop - h + 0.018), V(r * 0.96, -drop - h + 0.018)]), 20)
	return nm


## a year (part): twelve registers, all alike
static func _year(k: Kit, century: int, n: int, one_out: bool) -> String:
	var nm := "ryear_%d_%d_%d" % [century, n, int(one_out)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var key: String = ["c.reg0", "c.reg1", "c.reg2", "c.reg3", "c.reg4", "c.reg5", "c.reg6", "c.reg7"][century]
	var w := 0.0375
	for q: Array in ([[0, 7], [8, 12]] if one_out else [[0, n]]):      # (what one sees between two of them: nothing)
		p.quad("m.black", Vector3(-0.227 + (w + 0.0005) * float(q[0]), 0, -0.0490), Vector3(-0.231 + (w + 0.0005) * float(q[1]), 0, -0.0490), Vector3(-0.231 + (w + 0.0005) * float(q[1]), 0.349, -0.0490), Vector3(-0.227 + (w + 0.0005) * float(q[0]), 0.349, -0.0490), Vector3.BACK)
	for j in n:
		if one_out and j == 7:
			continue
		var x := -0.228 + (w + 0.0005) * j
		var x1 := x + w - 0.0015
		var zf := -0.030 - 0.004 * float((j * 5 + century) % 3)
		var h := 0.350
		var b := 0.009      # (a back is round: two bevels and a flat)
		p.quad(key, Vector3(x + b, 0, zf), Vector3(x1 - b, 0, zf), Vector3(x1 - b, h, zf), Vector3(x + b, h, zf), Vector3.BACK)
		p.quad(key, Vector3(x, 0, zf - b), Vector3(x + b, 0, zf), Vector3(x + b, h, zf), Vector3(x, h, zf - b), Vector3(-1, 0, 1))
		p.quad(key, Vector3(x1, 0, zf - b), Vector3(x1 - b, 0, zf), Vector3(x1 - b, h, zf), Vector3(x1, h, zf - b), Vector3(1, 0, 1))
		p.quad(key, Vector3(x, h, -0.30), Vector3(x1, h, -0.30), Vector3(x1, h, zf - b * 0.5), Vector3(x, h, zf - b * 0.5), Vector3.UP)
		if j == 0 or j == n - 1 or one_out and j in [6, 8]:
			for e: float in [x, x1]:
				p.quad(key, Vector3(e, 0, -0.30), Vector3(e, 0, zf - b), Vector3(e, h, zf - b), Vector3(e, h, -0.30), Vector3(-1.0 if e == x else 1.0, 0, 0))
		p.quad("m.parch", Vector3(x + b, 0.238, zf + 0.0008), Vector3(x1 - b, 0.238, zf + 0.0008), Vector3(x1 - b, 0.286, zf + 0.0008), Vector3(x + b, 0.286, zf + 0.0008), Vector3.BACK)
	return nm


# ------------------------------------------------------------------ Cloaks and slips
const C0 := Vector2(6.0, -20.6)
const C1 := Vector2(18.8, -14.0)
const BAYS := [6.0, 9.9, 14.1, 18.8]
const CS := 2.3                        # where its vaults spring
const CH := 1.9


static func _cloaks(k: Kit, z: Variant) -> void:
	var mid := (C0 + C1) * 0.5
	k.flat("f.rea.clay", R(C0.x, C0.y, C1.x, C1.y), 0.0)
	k.sol_floor(R(C0.x - 0.6, C0.y - 0.6, C1.x + 0.3, C1.y + 0.1), 0.0, 0.5)
	M.wall(k, "m.lime", M.Flat.new(Vector2(C0.x, C0.y), Vector2(C1.x, C0.y), mid), 0.5, 0.0, CS + CH)
	M.wall(k, "m.lime", M.Flat.new(Vector2(C0.x, C0.y), Vector2(C0.x, C1.y), mid), 0.5, 0.0, CS + CH)
	M.wall(k, "m.lime", M.Flat.new(Vector2(C1.x, C0.y), Vector2(C1.x, C1.y), mid), 0.30, 0.0, CS + CH, [HAL], {"sillkey": "m.hone"})
	var south := {"s": 12.0 - C0.x, "w": 2.4, "h": 3.2, "rise": 1.7}
	M.wall(k, "m.lime", M.Flat.new(Vector2(C0.x, C1.y), Vector2(C1.x, C1.y), mid), 1.0, 0.0, CS + CH, [south], {"sillkey": "m.hone"})
	for q: Array in [[Vector2(C0.x, C0.y), Vector2(C1.x, C0.y), []], [Vector2(C0.x, C0.y), Vector2(C0.x, C1.y), []], [Vector2(C1.x, C0.y), Vector2(C1.x, C1.y), [HAL]], [Vector2(C0.x, C1.y), Vector2(C1.x, C1.y), [south]]]:
		foot(k, "m.hone", M.Flat.new(q[0], q[1], mid), q[2], 0.15)
	for j in 3:
		_groin(k, "m.brick", BAYS[j], BAYS[j + 1], C0.y, C1.y, CS, CH)
	for j in [1, 2]:
		M.rib(k, "m.brick", Vector3(BAYS[j], CS, mid.y), Vector3(0, 0, 1), C1.y - C0.y - 0.02, CH - 0.10, 0.34, 0.14, {"solid": false})
		for s: float in [C0.y, C1.y]:
			var e := 1.0 if s < mid.y else -1.0
			k.bx("m.hone", BAYS[j] - 0.21, CS - 0.16, minf(s, s + e * 0.20), BAYS[j] + 0.21, CS, maxf(s, s + e * 0.20), 0.02)


## a bay of two barrels that cross: its ceiling is whichever is the higher. (Spans both ways from the same springing to the same crown: the lines where they meet go to the corners)
static func _groin(k: Kit, key: String, x0: float, x1: float, z0: float, z1: float, s: float, h: float) -> void:
	var c := Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5)
	var n := 16
	for along in 2:      # 0: the parts toward the walls north and south (their line spans x); 1: east and west
		var hw := (x1 - x0) * 0.5 if along == 0 else (z1 - z0) * 0.5
		var hd := (z1 - z0) * 0.5 if along == 0 else (x1 - x0) * 0.5
		var A := Vector3(1, 0, 0) if along == 0 else Vector3(0, 0, 1)
		var B := Vector3(0, 0, 1) if along == 0 else Vector3(1, 0, 0)
		for sd: float in [-1.0, 1.0]:
			var acc := 0.0
			for j in n:
				var q0 := -1.0 + 2.0 * j / n
				var q1 := -1.0 + 2.0 * (j + 1) / n
				var y0 := s + h * (1.0 - q0 * q0)
				var y1 := s + h * (1.0 - q1 * q1)
				var n0 := (A * (-2.0 * h * q0 / hw) - Vector3.UP).normalized()
				var n1 := (A * (-2.0 * h * q1 / hw) - Vector3.UP).normalized()
				var l := Vector2(hw * (q1 - q0), y1 - y0).length()
				var pt := func(q: float, y: float, f: float) -> Vector3: return c + A * hw * q + B * sd * hd * f + Vector3(0, y, 0)
				var u := func(f: float) -> float: return sd * hd * f
				M.q4(k, key, [pt.call(q0, y0, absf(q0)), pt.call(q0, y0, 1.0), pt.call(q1, y1, 1.0), pt.call(q1, y1, absf(q1))], [n0, n0, n1, n1],
					[Vector2(u.call(absf(q0)), -acc), Vector2(u.call(1.0), -acc), Vector2(u.call(1.0), -acc - l), Vector2(u.call(absf(q1)), -acc - l)])
				acc += l


# ------------------------------------------------------------------ what one reads at
## the chairs at a table: every eighth of a turn, and none at a lamp
static func _seat(c: Vector2, j: int, r := 1.66) -> Array:
	var az := 22.5 + 45.0 * j
	var p := c + D(az) * r
	return [p.x, 0.0, p.y, fposmod(az + 180.0, 360.0)]


static func _round(k: Kit) -> String:
	if k.has_part("rea_tab"):
		return "rea_tab"
	var p := k.part("rea_tab", 0.0)
	p.lathe("m.rea.wal", PackedVector2Array([V(0.0, 0.708), V(1.285, 0.712), V(1.30, 0.724), V(1.30, 0.752), V(1.288, 0.764), V(1.17, 0.764), V(1.165, 0.758)]), 56)
	p.lathe("c.rea.felt", PackedVector2Array([V(1.166, 0.758), V(0.0, 0.758)]), 56)
	p.lathe("m.brassd", PackedVector2Array([V(1.178, 0.7638), V(1.178, 0.7655), V(1.170, 0.7655), V(1.170, 0.7638)]), 56)
	var prof := PackedVector2Array([V(0.52, 0.0), V(0.52, 0.045), V(0.52, 0.045), V(0.50, 0.060)])
	for j in 15:
		var t := j / 14.0
		prof.append(V(0.135 + 0.33 * pow(absf(t - 0.46) / 0.54, 2.0), 0.062 + 0.646 * t))
	p.lathe("m.rea.wal", prof, 32)
	return "rea_tab"


## a lamp of theirs: as the house's (P.desk_lamp), with a light that keeps the hours
static func _lamp(k: Kit) -> String:
	if k.has_part("rea_lamp"):
		return "rea_lamp"
	var p := k.part("rea_lamp", 0.0)
	p.lathe("m.brassl", PackedVector2Array([V(0, 0), V(0.085, 0), V(0.088, 0.010), V(0.060, 0.022), V(0.016, 0.030), V(0.010, 0.060), V(0.016, 0.10), V(0.010, 0.14), V(0.010, 0.30), V(0.022, 0.31), V(0.022, 0.33), V(0.0, 0.335)]), 18)
	p.lathe("g.green.rea", PackedVector2Array([V(0.150, 0.300), V(0.140, 0.345), V(0.105, 0.385), V(0.045, 0.405), V(0.020, 0.41)]), 24)
	p.lathe("m.brassl", PackedVector2Array([V(0.148, 0.296), V(0.156, 0.300), V(0.150, 0.307)]), 24)
	p.lathe("m.brassl", PackedVector2Array([V(0.024, 0.405), V(0.020, 0.425), V(0.008, 0.440), V(0, 0.442)]), 12)
	p.lathe("g.wax.rea", PackedVector2Array([V(0.0, 0.335), V(0.018, 0.340), V(0.018, 0.372), V(0.0, 0.378)]), 10)
	return "rea_lamp"


const LEAN := 0.52


## a rest for a book (part); whoever reads is at its +z
static func _rest(k: Kit) -> String:
	if k.has_part("rea_rest"):
		return "rea_rest"
	var p := k.part("rea_rest", 45.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3(0, 0.012, 0.15)))
	p.bx("m.rea.wal", -0.235, 0.0, -0.33, 0.235, 0.014, 0.0, 0.003)
	p.bx("m.rea.wal", -0.235, 0.014, -0.016, 0.235, 0.036, 0.0, 0.003)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.bx("m.rea.wal", s * 0.17 - 0.010, 0.0, -0.13, s * 0.17 + 0.010, 0.150, -0.11, 0.002, "b")
	p.bx("m.rea.wal", -0.20, 0.0, -0.14, 0.20, 0.012, 0.14, 0.003, "b")
	return "rea_rest"


## books that lie on one another (part)
static func _pile(k: Kit, sd: int) -> String:
	var nm := "rea_pile%d" % sd
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var y := 0.0
	var g := RandomNumberGenerator.new()
	g.seed = sd * 31 + 5
	for j in 2 + sd % 3:
		var w := g.randf_range(0.115, 0.15)
		var h := g.randf_range(0.155, 0.19)
		var t := g.randf_range(0.024, 0.050)
		var key: String = BOUND[g.randi() % 5]
		p.push(k.at(Vector3(g.randf_range(-0.015, 0.015), y, g.randf_range(-0.015, 0.015)), g.randf_range(-0.22, 0.22)))
		p.bx(key, -w, 0.0, -h, w, 0.005, h, 0.0)
		p.bx(key, -w, t - 0.005, -h, w, t, h, 0.002)
		p.bx(key, -w - 0.002, 0.0, -h, -w + 0.006, t, h, 0.0)
		p.bx("m.parch", -w + 0.006, 0.005, -h + 0.006, w - 0.006, t - 0.005, h - 0.006, 0.0, "tb")
		p.pop()
		y += t
	return nm


## a sheet somebody writes on, and the pencil (part)
static func _notes(k: Kit) -> String:
	if k.has_part("rea_note"):
		return "rea_note"
	var p := k.part("rea_note", 30.0)
	p.bx("m.parch", -0.10, 0.0, -0.14, 0.10, 0.004, 0.14, 0.0, "b")
	p.panel("page.f", Vector3(-0.10, 0.0046, 0.14), Vector3(0.10, 0.0046, 0.14), Vector3(0.10, 0.0046, -0.14), Vector3(-0.10, 0.0046, -0.14), Vector3.UP)
	p.tube("m.lacr", PackedVector3Array([Vector3(0.13, 0.005, 0.10), Vector3(0.155, 0.005, -0.06)]), 0.0042, 6, true)
	return "rea_note"


static func _tables(k: Kit, _z: Variant) -> void:
	var tab := _round(k)
	var chair := P.chair(k, "m.rea.wal", "c.rea.seat")
	k.stands(tab)
	k.stands(chair)
	var g := RandomNumberGenerator.new()
	g.seed = 41
	for ix in 3:
		for iz in 3:
			var c := Vector2(MX[ix], MZ[iz])
			var C := Vector3(c.x, 0, c.y)
			var kept := c == KEPT
			k.put(tab, k.at(C, g.randf() * TAU))
			k.sol_cyl(C, 1.27, 0.76)
			for j in 4:
				var q := D(90.0 * j) * 0.56
				k.put(P.desk_lamp(k) if kept and j == 0 else _lamp(k), k.at(C + Vector3(q.x, 0.758, q.y)))
			for j in 8:
				var s := _seat(c, j, 1.66)
				var yaw := P.face(s[3])
				var out := g.randf_range(-0.10, 0.10)
				if kept:
					out = 0.0
				if kept and j == 7:      # (it is drawn out, and a little to one side, as one leaves it for somebody)
					var o := c + D(22.5 + 45.0 * j) * 1.98
					k.put(chair, k.at(Vector3(o.x, 0, o.y), yaw + 0.42))
					k.sol_cyl(Vector3(o.x, 0, o.y), 0.24, 0.9)
				else:
					k.put(chair, k.at(Vector3(s[0], 0, s[2]), yaw + out * 0.9))
					k.sol_cyl(Vector3(s[0], 0, s[2]), 0.22, 0.9)
				# what lies there. A reader has it at an arm's length: +z of all of it is toward the chair
				var at := c + D(22.5 + 45.0 * j) * 0.92
				var by := yaw + PI
				var p := Vector3(at.x, 0.7585, at.y)
				if kept:
					if j == 7:
						k.put(_rest(k), k.at(p, by))
						k.tube("m.lacr", PackedVector3Array([p + Basis(Vector3.UP, by) * Vector3(0.30, 0.005, 0.12), p + Basis(Vector3.UP, by) * Vector3(0.31, 0.005, -0.06)]), 0.0042, 6, true)
					continue
				var kind := g.randf()
				if kind < 0.30:
					k.put(P.open_book(k), k.at(p, by + g.randf_range(-0.2, 0.2)))
				elif kind < 0.62:
					k.put(_rest(k), k.at(p, by))
					k.put(P.open_book(k), k.at(p, by) * Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3(0, 0.026, 0.15)) * k.at(Vector3(0, 0, -0.17)))
				elif kind < 0.80:
					k.put(_pile(k, g.randi() % 4), k.at(p, by + g.randf_range(-0.5, 0.5)))
				if kind > 0.45:
					var e := p + Basis(Vector3.UP, by) * Vector3(0.36, 0, 0.06)
					if Vector2(e.x - c.x, e.z - c.y).length() < 1.08:
						k.put(_notes(k), k.at(e, by - 0.25))


# ------------------------------------------------------------------ the corners
## a slope on an hourglass of wood, for one book (part): its slope faces +z, whoever reads stands there
static func _lectern(k: Kit, w := 0.62, h := 1.06) -> String:
	var nm := "rea_lect_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var prof := PackedVector2Array([V(0.26, 0.0), V(0.26, 0.05), V(0.26, 0.05), V(0.245, 0.062)])
	for j in 13:
		var t := j / 12.0
		prof.append(V(0.050 + 0.15 * pow(absf(t - 0.5) / 0.5, 2.0), 0.064 + (h - 0.16) * t))
	p.lathe("m.rea.wal", prof, 26)
	p.push(Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3(0, h - 0.14, 0.17)))
	p.bx("m.rea.wal", -w * 0.5, 0.0, -0.46, w * 0.5, 0.026, 0.0, 0.006)
	p.bx("m.rea.wal", -w * 0.5, 0.026, -0.024, w * 0.5, 0.060, 0.0, 0.005, "b")
	p.pop()
	p.sol_cyl(Vector3.ZERO, 0.27, h)
	return nm


## what lies on such a slope: `at` is the lectern's own frame
static func _on_slope(at: Transform3D, h := 1.06, up := 0.0) -> Transform3D:
	return at * Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3(0, h - 0.14, 0.17)) * Transform3D(Basis.IDENTITY, Vector3(0, 0.026, -0.235 + up))


## a chain that hangs from a to b
static func _chain(k: Kit, a: Vector3, b: Vector3, sag: float) -> void:
	var pts := PackedVector3Array()
	for j in 13:
		var t := j / 12.0
		pts.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	k.tube("m.iron", pts, 0.0065, 5)


const WHEEL := Vector3(-13.25, 0.98, 10.15)


static func _corners(k: Kit, z: Variant) -> void:
	# by the door: the Rule, on a chain
	var rule := k.at(Vector3(14.55, 0, -8.6), P.face(270.0))
	k.put(_lectern(k), rule)
	k.put(P.open_book(k), _on_slope(rule) * Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, 1.4, 1.2)), Vector3.ZERO))
	_chain(k, rule * Vector3(0.27, 0.86, 0.10), rule * Vector3(0.10, 0.10, 0.20), 0.10)
	# south-east: the deed, under glass
	_deed(k, Vector3(13.35, 0, 9.45))
	# south-west: seven answers
	_book_wheel(k, z)
	# north-west: what is not lent
	_grille(k, -15.55, -11.95, -Z + CD + 0.012)
	# what is in the middle of three of the tables, and on the desks upstairs
	_lives(k)
	k.put(_rest(k), k.at(Vector3(-10.0, 0.7585, 6.6), 0.35))
	k.put(P.open_book(k), k.at(Vector3(-10.0, 0.7585, 6.6), 0.35) * Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3(0, 0.026, 0.15)) * Transform3D(Basis.IDENTITY.scaled(Vector3(1.25, 1.5, 1.25)), Vector3(0, 0, -0.19)))
	k.put(P.open_book(k), k.at(Vector3(13.54, GY + 0.760, 9.54), 0.6))
	k.put(P.open_book(k), k.at(Vector3(-13.54, GY + 0.760, -9.54), 2.2))
	k.put(_pile(k, 2), k.at(Vector3(-13.30, GY + 0.760, -9.86), 0.4))
	k.put(_pile(k, 1), k.at(Vector3(-13.62, GY + 0.760, 9.70), 1.4))
	# the three desks up there
	for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		var c := Vector3(GX * s.x - s.x * 0.86, GY, GZ * s.y - s.y * 0.86)
		k.put(_small(k), k.at(c))
		k.sol_cyl(c, 0.52, 0.76)
	for q: Array in _up_there():
		k.put(P.chair(k, "m.rea.wal", "c.rea.seat"), k.at(Vector3(q[0], q[1], q[2]), P.face(q[3])))
		k.sol_cyl(Vector3(q[0], q[1], q[2]), 0.21, 0.9)


## bars before two of the cases, a lock, and the list of what is behind them, on a chain
static func _grille(k: Kit, x0: float, x1: float, z: float) -> void:
	var n := 4
	for j in n:
		var a := lerpf(x0, x1, float(j) / n) + 0.006
		var b := lerpf(x0, x1, float(j + 1) / n) - 0.006
		for y: float in [0.90, 1.86, 2.80]:
			k.bx("m.iron", a, y, z, b, y + 0.022, z + 0.014, 0.0)
		for x: float in [a, b - 0.022]:
			k.bx("m.iron", x, 0.90, z, x + 0.022, 2.822, z + 0.016, 0.0, "tb")
		for i in 6:
			var x := lerpf(a, b, (i + 1.0) / 7.0)
			k.tube("m.iron", PackedVector3Array([Vector3(x, 0.90, z + 0.007), Vector3(x, 2.80, z + 0.007)]), 0.0062, 6)
		if j % 2 == 0:
			k.bx("m.brassd", b - 0.045, 1.80, z + 0.012, b + 0.057, 1.93, z + 0.040, 0.004)
	var c := Vector3((x0 + x1) * 0.5, 0.858, z + 0.030)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), c))
	k.bx("c.dark", -0.13, 0.0, 0.0, 0.13, 0.36, 0.034, 0.003)
	k.bx("m.parch", -0.122, 0.006, 0.006, 0.133, 0.354, 0.028, 0.0, "wn")
	k.pop()
	_chain(k, c + Vector3(-0.10, 0.34, -0.03), c + Vector3(-0.42, 0.98, 0.0), 0.10)


## nine thin books between two ends of brass, in the middle of the middle table
static func _lives(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0.7585, 0), -0.5))
	for s: float in [-1.0, 1.0]:
		k.bx("m.brassd", s * 0.192 - 0.005, 0.0, -0.08, s * 0.192 + 0.005, 0.17, 0.08, 0.002)
		k.bx("m.brassd", minf(s * 0.192, s * 0.26), 0.0, -0.08, maxf(s * 0.192, s * 0.26), 0.004, 0.08, 0.0)
	var x := -0.180
	for j in 9:
		var t: float = [0.050, 0.044, 0.040, 0.046, 0.038, 0.042, 0.036, 0.040, 0.014][j]
		k.bx("c.maro" if j < 8 else "c.white", x, 0.0, -0.095, x + t - 0.0015, 0.262, 0.095, 0.004, "b")
		k.quad("m.parch", Vector3(x + 0.004, 0.175, 0.0956), Vector3(x + t - 0.0055, 0.175, 0.0956), Vector3(x + t - 0.0055, 0.215, 0.0956), Vector3(x + 0.004, 0.215, 0.0956), Vector3.BACK)
		k.quad("m.parch", Vector3(x + 0.004, 0.175, -0.0956), Vector3(x + t - 0.0055, 0.175, -0.0956), Vector3(x + t - 0.0055, 0.215, -0.0956), Vector3(x + 0.004, 0.215, -0.0956), Vector3.FORWARD)
		x += t
	k.pop()


static func _small(k: Kit) -> String:
	if k.has_part("rea_small"):
		return "rea_small"
	var p := k.part("rea_small", 0.0)
	p.lathe("m.rea.wal", PackedVector2Array([V(0.0, 0.715), V(0.54, 0.720), V(0.55, 0.732), V(0.55, 0.750), V(0.54, 0.760), V(0.0, 0.760)]), 36)
	var prof := PackedVector2Array([V(0.27, 0.0), V(0.27, 0.035), V(0.27, 0.035), V(0.255, 0.045)])
	for j in 11:
		var t := j / 10.0
		prof.append(V(0.050 + 0.17 * pow(absf(t - 0.5) / 0.5, 2.0), 0.046 + 0.672 * t))
	p.lathe("m.rea.wal", prof, 24)
	return "rea_small"


## the seats at them: three, three and two
static func _up_there() -> Array:
	var out: Array = []
	for q: Array in [[Vector2(1, 1), 3], [Vector2(-1, 1), 3], [Vector2(-1, -1), 2]]:
		var s: Vector2 = q[0]
		var c := Vector2((GX - 0.86) * s.x, (GZ - 0.86) * s.y)
		var inward := rad_to_deg(atan2(-s.x, s.y))      # (the azimuth from the desk to the middle of the room)
		for j in int(q[1]):
			var az := inward + (float(j) - (float(q[1]) - 1.0) * 0.5) * 58.0
			var p := c + D(az) * 0.88
			out.append([p.x, GY, p.y, fposmod(az + 180.0, 360.0)])
	return out


## strokes of a pen on a sheet that lies flat: lists of (across, down), turned by `a` about o
static func _pen(k: Kit, key: String, o: Vector3, s: float, a: float, lines: Array, rad: float) -> void:
	for l: Array in lines:
		var p := PackedVector3Array()
		for q: Array in l:
			p.append(o + Vector3(float(q[0]) * cos(a) - float(q[1]) * sin(a), 0.0, float(q[0]) * sin(a) + float(q[1]) * cos(a)) * s)
		k.tube(key, p, rad, 4)


## a stroke as a nib leaves it on a sheet that lies flat: thin on the way up, thick on the way down
static func _stroke(k: Kit, key: String, p: PackedVector3Array, nib: float) -> void:
	var n := p.size()
	var side := PackedVector3Array()
	for j in n:
		var d := (p[mini(j + 1, n - 1)] - p[maxi(j - 1, 0)]).normalized()
		side.append(Vector3(-d.z, 0, d.x) * nib * (0.62 + 0.75 * maxf(0.0, d.z)))
	for j in n - 1:
		M.q4(k, key, [p[j] - side[j], p[j + 1] - side[j + 1], p[j + 1] + side[j + 1], p[j] + side[j]], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [Vector2(p[j].x, 0), Vector2(p[j + 1].x, 0), Vector2(p[j + 1].x, 0.001), Vector2(p[j].x, 0.001)])


## somebody's running hand on a sheet that lies flat, from o to the right, w long. high: how tall a small letter is; first: how much taller the first; words: with spaces between.
## Nobody can read it. The same number is the same hand
static func running(k: Kit, key: String, o: Vector3, w: float, high: float, nib: float, sd: int, first := 1.0, words := true) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 77 + sd * 13
	var lean := g.randf_range(0.10, 0.55)
	var wide := g.randf_range(0.62, 0.86)
	var x := 0.0
	while x < w - high:
		var l := minf(w - x, high * g.randf_range(2.4, 6.5)) if words else w
		var loops := maxi(2, roundi(l / (high * wide)))
		var p := PackedVector3Array()
		for i in loops:
			var tall := first if i == 0 and x == 0.0 else g.randf_range(0.75, 1.15)
			var q := g.randf()
			if i > 0 and q < 0.17:
				tall = g.randf_range(1.8, 2.3)
			elif i > 0 and q > 0.90:
				tall = -g.randf_range(1.0, 1.4)
			for j in 7:
				var a := TAU * j / 7.0
				var up := (1.0 - cos(a)) * 0.5 * high * tall
				p.append(o + Vector3(x + l * (i + j / 7.0) / loops + sin(a) * high * 0.27 * absf(tall) + lean * up, 0.0, -up))
		_stroke(k, key, p, nib)
		x += l + high * g.randf_range(0.8, 1.3)


## a name as one signs it, and what one draws under it
static func _hand(k: Kit, o: Vector3, sd: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 5 + sd * 7
	var w := g.randf_range(0.044, 0.062)
	running(k, "m.black", o, w, g.randf_range(0.0052, 0.0066), 0.00042, sd, g.randf_range(2.0, 2.9), false)
	var p := PackedVector3Array()
	var up := g.randf_range(-0.0016, 0.0028)
	for j in 13:
		var t := j / 12.0
		p.append(o + Vector3(w * lerpf(1.06, g.randf_range(-0.05, 0.02) if j == 12 else 0.0, t), 0.0, 0.0050 - up * sin(t * PI) - 0.0012 * t))
	_stroke(k, "m.black", p, 0.00036)


## a thumb: ridges round a middle that is nearer the tip, broken here and there, and none beyond the edge of the ball
static func _thumb(k: Kit, o: Vector3, turn: float) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for r in 15:
		var rad := 0.0007 + 0.00118 * r
		var n := 14 + r * 3
		var off := g.randf() * TAU
		var p := PackedVector3Array()
		for j in n + 1:
			var a := off + TAU * j / n
			var q := Vector2(cos(a) * rad * 0.80, sin(a) * rad * 1.06 - 0.0030)
			q.x += 0.0007 * sin(q.y * 420.0)
			var out := pow(q.x / 0.0122, 2.0) + pow(q.y / 0.0170, 2.0) > 1.0
			if not out and g.randf() > 0.05:
				var e := q.rotated(turn)
				p.append(o + Vector3(e.x, 0.0, e.y))
			else:
				if p.size() > 1:
					_stroke(k, "m.redd", p, 0.00044)
				p.clear()
		if p.size() > 1:
			_stroke(k, "m.redd", p, 0.00044)


# Samyu, in his own letters (lore/tongues-of-krator.html, Xanadui: sa; and y hung under m, with its u)
const L_SA := [[[10, 22], [10, 46], [11.1, 53], [14.5, 58], [20.1, 61], [28, 62], [35.9, 61], [41.5, 58], [44.9, 53], [46, 46], [46, 22]], [[46, 40], [18, 40]]]
const L_MYU := [[[8, 22], [13, 32.5], [18.1, 40], [23.3, 44.5], [28.5, 46], [33.8, 44.5], [39.1, 40], [44.5, 32.5], [50, 22]], [[28, 48], [28, 62]], [[12, 62], [44, 62]],
	[[17.4, 64.1], [18.1, 69.4], [20.1, 73.2], [23.6, 75.4], [28.4, 76.2], [33.2, 75.4], [36.7, 73.2], [38.7, 69.4], [39.4, 64.1]], [[28.4, 64.1], [28.4, 86.1]], [[28, 92], [28, 104], [38, 104]]]
# what stands in the margin: sand running, and a line with an end to it, and one without
const HOW_LONG := [[[0, 0], [14, 0], [0, 22], [14, 22], [0, 0]], [[4.5, 18.5], [9.5, 18.5]], [[24, 11], [52, 11]], [[24, 5], [24, 17]], [[52, 5], [52, 17]], [[62, 11], [71, 11]], [[75, 11], [82, 11]], [[86, 11], [91, 11]], [[95, 11], [98, 11]]]


## what each of the first eight carried out of the old house (`dee.fire`), in the order of their names on the deed: a broom, a sieve, a lens, a bell-rope, sandals, a balance, a plumb
## line, a lamp. The ninth had taken his mallet, and went back for the chisels. Lists of (across, down)
static func _tool(i: int) -> Array:
	var ring := func(x: float, y: float, r: float, n: int) -> Array:
		return range(n + 1).map(func(j: int) -> Array: return [x + r * sin(TAU * j / n), y - r * cos(TAU * j / n)])
	var out: Array = []
	match i:
		0:
			return [[[0, -9], [0, 1]], [[-2.4, 1], [2.4, 1]], [[-1.7, 1.2], [-5, 8.4]], [[-0.6, 1.2], [-1.8, 9.2]], [[0.6, 1.2], [1.8, 9.2]], [[1.7, 1.2], [5, 8.4]]]
		1:
			out.append(ring.call(0.0, 0.0, 7.8, 24))
			for q: Array in [[-3.2, 7.0], [0.0, 7.7], [3.2, 7.0]]:
				out.append([[q[0], -q[1]], [q[0], q[1]]])
				out.append([[-q[1], q[0]], [q[1], q[0]]])
		2:
			for e: float in [-1.0, 1.0]:
				out.append([[0, -8], [2.0 * e, -5.6], [3.2 * e, 0], [2.0 * e, 5.6], [0, 8]])
				out.append([[-9.6, 4.0 * e], [0, 4.0 * e], [9.6, 0]])
		3:
			out = [[[0, -9.6], [1.4, -6.8], [-1.4, -3.8], [1.4, -0.8], [0, 2]], ring.call(0.0, 3.7, 1.7, 10), [[-0.9, 5.3], [-2.8, 9.4]], [[0, 5.4], [0, 9.8]], [[0.9, 5.3], [2.8, 9.4]]]
		4:
			for e: float in [-4.2, 4.2]:
				out.append([[e, -8], [e + 2.6, -6.2], [e + 3.0, -3], [e + 2.0, 0.5], [e + 2.3, 4], [e + 1.6, 7], [e, 8], [e - 1.6, 7], [e - 2.3, 4], [e - 2.0, 0.5], [e - 3.0, -3], [e - 2.6, -6.2], [e, -8]])
				out.append([[e - 2.2, -0.4], [e, -4.8], [e + 2.2, -0.4]])
		5:
			out = [[[0, -8.4], [0, 7.6]], [[-3.6, 7.6], [3.6, 7.6]], [[-7, -5], [7, -5]]]
			for e: float in [-7.0, 7.0]:
				out.append([[e, -5], [e - 2.3, 1.8], [e - 1.3, 3.2], [e, 3.7], [e + 1.3, 3.2], [e + 2.3, 1.8], [e, -5]])
		6:
			return [[[-4.6, -9], [4.6, -9]], [[0, -9], [0, 1.4]], [[-3.2, 1.4], [3.2, 1.4], [0, 9.4], [-3.2, 1.4]]]
		7:
			return [[[-7.2, 1.6], [-4.8, 5.6], [0, 7.2], [4.8, 5.6], [7.2, 1.6], [-7.2, 1.6]], [[0, -0.6], [-2.4, -3.8], [0, -9.2], [2.4, -3.8], [0, -0.6]]]
	return out


## one of the nine seals: the lip that ran out from under the stamp, what the stamp pressed flat, and what it left standing there. The ninth is of another wax, and nothing is in it
static func _wax(k: Kit, c: Vector2, y: float, i: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 900 + i
	var a := g.randf() * TAU
	var b := g.randf() * TAU
	var key := "m.rea.wax" if i < 8 else "m.rea.waxd"
	var rows: Array = []
	for q: Array in [[0.0350, 0.0000, 1.0], [0.0374, 0.0030, 1.0], [0.0364, 0.0070, 1.0], [0.0332, 0.0096, 0.8], [0.0294, 0.0094, 0.35], [0.0273, 0.0080, 0.0], [0.0262, 0.0056, 0.0]]:
		var row := PackedVector3Array()
		for j in 37:
			var t := TAU * (j % 36) / 36.0
			var r: float = q[0] * (1.0 + float(q[2]) * (0.055 * sin(2.0 * t + a) + 0.035 * sin(3.0 * t + b) + 0.018 * sin(7.0 * t + a + b)))
			row.append(Vector3(c.x + r * cos(t), y + float(q[1]), c.y + r * sin(t)))
		rows.append(row)
	k.sheet(key, rows, true, -1.0)
	k.lathe_at("m.rea.waxf" if i < 8 else key, c, PackedVector2Array([V(0.0264, y + 0.0058), V(0.0, y + 0.0058)]), 36)
	_pen(k, key, Vector3(c.x, y + 0.0060, c.y), 0.00222, g.randf_range(-0.24, 0.24), _tool(i), 0.0013)


## The deed of the valley, under glass. Whoever reads it comes from the middle of the room, and so its foot is to the north. What is written there (`rea.deed`) can be found on it:
## nine names and nine seals, of which the ninth was put there for somebody who had gone back for his chisels, by the hand that wrote the fourth; a thumb, and beside it a name in
## large letters that lean on one another; and in the margin, with a line to one word, what nobody has answered
static func _deed(k: Kit, c: Vector3) -> void:
	k.push(k.at(c, PI))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("m.rea.wal", minf(sx * 0.80, sx * 0.735), 0.0, minf(sz * 0.42, sz * 0.355), maxf(sx * 0.80, sx * 0.735), 0.90, maxf(sz * 0.42, sz * 0.355), 0.006, "b")
	k.bx("m.rea.wal", -0.82, 0.80, -0.44, 0.82, 0.88, 0.44, 0.006)
	k.bx("c.rea.line", -0.76, 0.88, -0.38, 0.76, 0.886, 0.38, 0.0, "b")
	for q: Array in [[-0.82, -0.44, 0.82, -0.40], [-0.82, 0.40, 0.82, 0.44], [-0.82, -0.40, -0.78, 0.40], [0.78, -0.40, 0.82, 0.40]]:
		k.bx("m.rea.wal", q[0], 0.88, q[1], q[2], 1.00, q[3], 0.004, "b")
	k.bx("m.brassd", -0.83, 1.000, -0.45, 0.83, 1.010, -0.395, 0.002)
	k.bx("m.brassd", -0.83, 1.000, 0.395, 0.83, 1.010, 0.45, 0.002)
	k.bx("m.brassd", -0.83, 1.000, -0.395, -0.775, 1.010, 0.395, 0.002)
	k.bx("m.brassd", 0.775, 1.000, -0.395, 0.83, 1.010, 0.395, 0.002)
	k.quad("glass", Vector3(-0.775, 1.004, -0.395), Vector3(0.775, 1.004, -0.395), Vector3(0.775, 1.004, 0.395), Vector3(-0.775, 1.004, 0.395), Vector3.UP)
	# one sheet, and nine tongues of it with a seal on each
	k.bx("m.parch", -0.58, 0.886, -0.30, 0.58, 0.889, 0.16, 0.0, "b")
	k.panel("x.rea.deed", Vector3(-0.58, 0.8896, 0.16), Vector3(0.58, 0.8896, 0.16), Vector3(0.58, 0.8896, -0.30), Vector3(-0.58, 0.8896, -0.30), Vector3.UP)
	const Y := 0.8898
	for j in 9:
		var x := -0.50 + 0.125 * j
		k.bx("m.parch", x - 0.010, 0.886, 0.16, x + 0.010, 0.8885, 0.27, 0.0, "b")
		_wax(k, Vector2(x, 0.285), 0.886, j)
		_hand(k, Vector3(x - 0.028, Y, 0.1385), j if j != 8 else 3)
	_thumb(k, Vector3(0.288, Y, 0.086), 0.34)
	_pen(k, "m.rea.ink", Vector3(0.321, Y, 0.0520), 0.00064, 0.13, L_SA, 0.0011)      # (in another ink: he had learned it in the meantime)
	_pen(k, "m.rea.ink", Vector3(0.355, Y, 0.0520), 0.00064, -0.17, L_MYU, 0.0011)
	# the word, a line under it, and what somebody wrote at the other end of the line
	_pen(k, "m.black", Vector3(-0.553, Y, -0.112), 0.00104, -0.07, HOW_LONG, 0.0005)
	k.tube("m.black", PackedVector3Array([Vector3(-0.446, Y, -0.107), Vector3(-0.420, Y, -0.1075), Vector3(-0.30, Y, -0.1115), Vector3(-0.055, Y, -0.1110), Vector3(0.085, Y, -0.1118)]), 0.0005, 4)
	k.sol_box(-0.83, 0.0, -0.45, 0.83, 1.0, 0.45)
	k.pop()
	# (what throws its shadow, inside it: the case is one piece with the room, and the beam that falls on it is not to draw the whole room)
	var p := k.part("rea_deed_in", 0.0)
	p.bx("m.rea.wal", -0.80, 0.81, -0.42, 0.80, 0.87, 0.42, 0.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.bx("m.rea.wal", minf(sx * 0.790, sx * 0.745), 0.01, minf(sz * 0.410, sz * 0.365), maxf(sx * 0.790, sx * 0.745), 0.81, maxf(sz * 0.410, sz * 0.365), 0.0, "t")
	k.put(k.stands("rea_deed_in"), k.at(c, PI))


## eight rests on a wheel that keeps them all level, so that one need not get up: seven books lie open on it, and the eighth rest is empty
static func _book_wheel(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var c := WHEEL
	# its two cheeks
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(c.x + s * 0.50, 0, c.z)))
		for e: float in [-1.0, 1.0]:
			k.tube("m.rea.wal", PackedVector3Array([Vector3(0, 0.05, e * 0.52), Vector3(0, c.y, 0.0)]), 0.034, 8)
		k.bx("m.rea.wal", -0.045, 0.0, -0.66, 0.045, 0.065, 0.66, 0.012)
		k.lathe_z("m.brassd", Vector3(0, 0, 0), 0.001, 0.001, 6)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, c.y, 0)))
		k.lathe_z("m.rea.wal", Vector3(0, 0, -0.045), 0.085, 0.09, 18, true)
		k.pop()
		k.pop()
	k.bx("m.rea.wal", c.x - 0.50, 0.018, c.z - 0.05, c.x + 0.50, 0.062, c.z + 0.05, 0.008)
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	for s: float in [-1.0, 1.0]:
		q.push(k.at(Vector3(0, 0, s * 0.395)))
		P.wheel(q, 0.80, {"key": "m.rea.wal", "d": 0.05, "both": true, "glass": false, "lobes": false, "rim": 0.075, "hubr": 0.17})
		q.pop()
	q.lathe_z("m.brassd", Vector3(0, 0, -0.46), 0.022, 0.92, 12, true)
	q.pop()
	var hub := Transform3D(Basis.IDENTITY, c)
	var wheel: Node3D = z.mover("BookWheel", q, hub, false)
	var cradle: Array = []
	for j in 8:
		var b := Kit.new()
		b.tube("m.brassd", PackedVector3Array([Vector3(-0.40, 0, 0), Vector3(0.40, 0, 0)]), 0.011, 8)
		b.push(Transform3D(Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, PI), Vector3(0, -0.02, 0.0)))      # (whoever reads is north of it)
		b.bx("m.rea.wal", -0.32, 0.0, -0.20, 0.32, 0.014, 0.17, 0.004)
		b.bx("m.rea.wal", -0.32, 0.014, 0.146, 0.32, 0.042, 0.17, 0.004, "b")
		if j != 5:
			b.push(k.at(Vector3(0, 0.014, -0.012)))
			for s: float in [-1.0, 1.0]:
				b.bx("m.parch", minf(0.0, s * 0.205), 0.0, -0.145, maxf(0.0, s * 0.205), 0.020 + 0.004 * float(j % 3), 0.145, 0.004, "b")
				b.panel("page.h", Vector3(minf(s * 0.018, s * 0.195), 0.0212 + 0.004 * float(j % 3), 0.13), Vector3(maxf(s * 0.018, s * 0.195), 0.0212 + 0.004 * float(j % 3), 0.13),
					Vector3(maxf(s * 0.018, s * 0.195), 0.0212 + 0.004 * float(j % 3), -0.13), Vector3(minf(s * 0.018, s * 0.195), 0.0212 + 0.004 * float(j % 3), -0.13), Vector3.UP)
			b.bx(BOUND[j % 5], -0.215, -0.004, -0.15, 0.215, 0.003, 0.15, 0.0)
			b.pop()
		b.pop()
		cradle.append(z.mover("BookRest%d" % j, b, hub, false))
	# (they stand in the beam from the moon, and so do its cheeks: see `_deed`)
	for n: Node3D in cradle + [wheel]:
		for g: Node in n.get_children():
			if g is GeometryInstance3D:
				(g as GeometryInstance3D).layers |= Kit.STANDS
	var p := k.part("rea_wheel_in", 0.0)
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			p.tube("m.rea.wal", PackedVector3Array([Vector3(s * 0.50, 0.06, e * 0.515), Vector3(s * 0.50, c.y - 0.01, 0.0)]), 0.024, 6)
		p.bx("m.rea.wal", s * 0.50 - 0.036, 0.008, -0.65, s * 0.50 + 0.036, 0.056, 0.65, 0.0)
	k.put(k.stands("rea_wheel_in"), k.at(Vector3(c.x, 0, c.z)))
	var st := {"a": 0.0, "to": 0.0, "n": 0}
	var set_ := func(a: float) -> void:
		wheel.transform = hub * Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO)
		for j in 8:
			var e := a + TAU * j / 8.0
			(cradle[j] as Node3D).transform = Transform3D(Basis.IDENTITY, c + Vector3(0, cos(e), sin(e)) * 0.66)
	set_.call(0.0)
	z.tick(func(dt: float) -> void:
		if absf(float(st["to"]) - float(st["a"])) < 1e-4:
			return
		st["a"] = move_toward(float(st["a"]), float(st["to"]), dt * 0.62)
		set_.call(st["a"]))
	z.use(c + Vector3(0.52, -0.12, -0.55), "Turn the wheel", func(_c: Dictionary) -> bool:
		if float(st["to"]) - float(st["a"]) > 0.4:
			return false
		st["to"] = float(st["to"]) + TAU / 8.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "wheel", z.transform * c, 0.5)
		if (7 - int(st["n"]) % 8 + 8) % 8 == 5:
			host.call("toast", "The eighth rest", "There is nothing on it. It has been dusted.", 6.0)
		return true, {"sub": "The next one comes down to be read", "reach": 2.0, "toward": c + Vector3(0.45, -0.20, -0.60), "id": "bookwheel", "name": "A wheel of books", "box": [c.x - 0.5, 0.1, c.z - 0.85, c.x + 0.5, 1.8, c.z + 0.85]})
	k.sol_box(c.x - 0.56, 0.0, c.z - 0.80, c.x + 0.56, 1.72, c.z + 0.80)
	k.put(k.stands(P.stool(k, "m.rea.wal")), k.at(Vector3(c.x, 0, c.z - 1.30)))
	k.sol_cyl(Vector3(c.x, 0, c.z - 1.30), 0.17, 0.45)


# ------------------------------------------------------------------ where one asks
const DESK := Vector2(13.35, -2.6)      # the middle of the counter


## a counter: l long over z, its front to -x. Panels, a ledge to lean on, a top with a line of brass
static func _counter(k: Kit, c: Vector2, l: float, d := 0.66, h := 1.02) -> void:
	var x0 := c.x - d * 0.5
	var x1 := c.x + d * 0.5
	var z0 := c.y - l * 0.5
	var z1 := c.y + l * 0.5
	k.bx("m.rea.oak", x0 + 0.07, 0.0, z0 + 0.06, x1 - 0.02, 0.10, z1 - 0.06, 0.0, "tb")
	k.bx("m.rea.oak", x0 + 0.035, 0.10, z0 + 0.03, x1, h - 0.05, z1 - 0.03, 0.0, "tb")
	k.bx("m.rea.wal", x0 - 0.04, h - 0.05, z0 - 0.04, x1 + 0.04, h, z1 + 0.04, 0.010)
	k.quad("m.brassd", Vector3(x0 + 0.06, h + 0.0012, z0 + 0.06), Vector3(x0 + 0.075, h + 0.0012, z0 + 0.06), Vector3(x0 + 0.075, h + 0.0012, z1 - 0.06), Vector3(x0 + 0.06, h + 0.0012, z1 - 0.06), Vector3.UP)
	var n := maxi(2, roundi(l / 0.62))
	for j in n + 1:
		var zz := lerpf(z0 + 0.03, z1 - 0.03, float(j) / n)
		k.bx("m.rea.oak", x0 + 0.012, 0.10, maxf(z0 + 0.03, zz - 0.035), x0 + 0.040, h - 0.05, minf(z1 - 0.03, zz + 0.035), 0.004, "tbe")
	for y: Array in [[0.10, 0.20], [h - 0.14, h - 0.05]]:
		k.bx("m.rea.oak", x0 + 0.014, y[0], z0 + 0.03, x0 + 0.040, y[1], z1 - 0.03, 0.004, "bens")
	k.sol_box(x0 - 0.03, 0.0, z0 - 0.03, x1 + 0.03, h, z1 + 0.03)


## a shallow tray (part)
static func _tray(k: Kit) -> String:
	if k.has_part("rea_tray"):
		return "rea_tray"
	var p := k.part("rea_tray", 40.0)
	p.bx("m.rea.wal", -0.17, 0.0, -0.12, 0.17, 0.008, 0.12, 0.0, "b")
	for q: Array in [[-0.17, -0.12, 0.17, -0.108], [-0.17, 0.108, 0.17, 0.12], [-0.17, -0.108, -0.158, 0.108], [0.158, -0.108, 0.17, 0.108]]:
		p.bx("m.rea.wal", q[0], 0.0, q[1], q[2], 0.035, q[3], 0.002, "b")
	return "rea_tray"


static func _desk(k: Kit, _z: Variant) -> void:
	_counter(k, DESK, 4.2)
	var y := 1.02
	for j in 3:
		k.put(_tray(k), k.at(Vector3(DESK.x - 0.05, y, DESK.y - 0.45 + 0.42 * j), PI * 0.5))
	var slip := "rea_slip"
	if not k.has_part(slip):
		var p := k.part(slip, 25.0)
		p.bx("m.parch", -0.055, 0.0, -0.085, 0.055, 0.0016, 0.085, 0.0, "b")
	var g := RandomNumberGenerator.new()
	g.seed = 9
	for j in 3:
		for i in [9, 5, 1][j]:
			k.put(slip, k.at(Vector3(DESK.x - 0.05 + g.randf_range(-0.03, 0.03), y + 0.009 + 0.0017 * i, DESK.y - 0.45 + 0.42 * j + g.randf_range(-0.05, 0.05)), PI * 0.5 + g.randf_range(-0.4, 0.4)))
	k.put(_pile(k, 1), k.at(Vector3(DESK.x + 0.02, y, DESK.y - 1.45), 1.7))
	k.put(_pile(k, 2), k.at(Vector3(DESK.x - 0.06, y, DESK.y - 1.10), 1.4))
	k.put(_pile(k, 0), k.at(Vector3(DESK.x + 0.03, y, DESK.y + 1.60), 1.2))
	k.put(P.open_book(k), k.at(Vector3(DESK.x + 0.10, y, DESK.y + 1.05), PI * 0.5))
	for q: Array in _clerks():
		if float(q[1]) < 0.1 and float(q[0]) > 0.0 and float(q[2]) > -10.0:
			k.put(P.stool(k, "m.rea.wal"), k.at(Vector3(q[0], 0, q[2]), P.face(q[3])))
			k.sol_cyl(Vector3(q[0], 0, q[2]), 0.17, 0.45)


static func _clerks() -> Array:
	return [[DESK.x + 0.85, 0.0, DESK.y + 1.05, 270.0], [DESK.x + 0.85, 0.0, DESK.y - 0.55, 270.0]]


## what goes back to its place: a cart (part), 0.9 along x
static func _cart(k: Kit) -> String:
	if k.has_part("rea_cart"):
		return "rea_cart"
	var p := k.part("rea_cart", 0.0)
	for y: float in [0.16, 0.56]:
		p.bx("m.rea.wal", -0.44, y, -0.19, 0.44, y + 0.022, 0.19, 0.004)
		for s: float in [-1.0, 1.0]:
			p.bx("m.rea.wal", -0.44, y + 0.05, s * 0.185 - 0.007, 0.44, y + 0.085, s * 0.185 + 0.007, 0.003)
	for s: float in [-1.0, 1.0]:
		p.bx("m.rea.wal", s * 0.45 - 0.014, 0.10, -0.20, s * 0.45 + 0.014, 0.90, 0.20, 0.005)
		p.bx("m.rea.wal", s * 0.45 - 0.022, 0.895, -0.21, s * 0.45 + 0.022, 0.925, 0.21, 0.008)
		for e: float in [-1.0, 1.0]:
			p.push(k.at(Vector3(s * 0.38, 0.055, e * 0.17)))
			p.lathe_z("m.brassd", Vector3(0, 0, -0.012), 0.055, 0.024, 16, true)
			p.pop()
	var g := RandomNumberGenerator.new()
	g.seed = 77
	for y: float in [0.182, 0.582]:
		var x := -0.42
		while x < 0.34:
			var t := g.randf_range(0.022, 0.048)
			var h := g.randf_range(0.20, 0.29)
			_tome(p, FINE[g.randi() % FINE.size()], x, x + t - 0.002, y, h, -0.13, 0.12 + g.randf_range(-0.02, 0.02), true)
			x += t
			if g.randf() < 0.10:
				x += 0.08
	p.sol_box(-0.47, 0.0, -0.21, 0.47, 0.92, 0.21)
	return "rea_cart"


## a ladder that leans on a case (part): its foot at z d, its head at the case's face (z 0), h high
static func _ladder(k: Kit, h: float, d: float) -> String:
	var nm := "rea_ladder_%d" % roundi(h * 100.0)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for s: float in [-1.0, 1.0]:
		p.tube("m.rea.wal", PackedVector3Array([Vector3(s * 0.21, 0.0, d), Vector3(s * 0.19, h, 0.03)]), 0.021, 8, true)
		p.tube("m.brassd", PackedVector3Array([Vector3(s * 0.19, h - 0.22, 0.03 + d * 0.2 / h), Vector3(s * 0.19, h - 0.20, -0.035), Vector3(s * 0.19, h - 0.26, -0.035)]), 0.008, 6, true)
	var n := int(h / 0.285)
	for j in n:
		var t := (j + 0.8) / (n + 0.4)
		var x := lerpf(0.21, 0.19, t)
		p.tube("m.rea.wal", PackedVector3Array([Vector3(-x, h * t, lerpf(d, 0.03, t)), Vector3(x, h * t, lerpf(d, 0.03, t))]), 0.0145, 7)
	p.sol_hull(PackedVector3Array([Vector3(-0.23, 0, 0), Vector3(0.23, 0, 0), Vector3(-0.23, 0, d + 0.03), Vector3(0.23, 0, d + 0.03), Vector3(-0.21, h, 0), Vector3(0.21, h, 0), Vector3(-0.21, h, 0.06), Vector3(0.21, h, 0.06)]))
	return nm


static func _carts(k: Kit) -> void:
	k.put(_cart(k), k.at(Vector3(-4.95, 0, -10.75), 0.05))
	k.put(_cart(k), k.at(Vector3(6.4, 0, 10.80), PI - 0.08))
	k.put(_ladder(k, 2.78, 0.62), k.at(Vector3(-3.4, 0, -Z + CD + 0.02)))
	k.put(_ladder(k, 2.78, 0.62), k.at(Vector3(5.05, 0, Z - CD - 0.02), PI))
	k.put(_ladder(k, 2.78, 0.62), k.at(Vector3(X - CD - 0.02, 0, 3.4), -PI * 0.5))


# ------------------------------------------------------------------ what is left at the door
## a cloak on its peg (part): hung by the hood, its back to the wall
static func _cloak(k: Kit, key: String, sd: int) -> String:
	var nm := "rea_cloak_%s%d" % [key.replace(".", ""), sd]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var L: float = [1.16, 1.02, 1.24][sd % 3]
	var rows: Array = []
	for q: Array in [[0.02, 0.030, 0.030], [-0.02, 0.060, 0.050], [-0.10, 0.095, 0.085], [-0.20, 0.118, 0.105], [-0.30, 0.150, 0.095], [-0.45, 0.172, 0.105], [-0.65, 0.190, 0.115], [-0.85, 0.205, 0.120], [-1.0, 0.212, 0.122]]:
		var y: float = q[0] if q[0] > -0.4 else float(q[0]) * L
		var row := PackedVector3Array()
		var t := clampf(-y / L, 0.0, 1.0)
		for j in 34:
			var a := TAU * j / 34.0
			var f := 1.0 + 0.24 * t * sin(a * 6.0 + sd * 1.9 + 0.7 * sin(a * 2.0 + sd)) + 0.06 * t * sin(a * 11.0 + sd)
			var zz := 0.075 + sin(a) * float(q[2]) * f
			row.append(Vector3(cos(a) * float(q[1]) * f + 0.012 * sin(y * 5.0 + sd), y + (0.012 * sin(a * 3.0 + sd) if t > 0.95 else 0.0), maxf(0.012, zz)))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, true, true)
	return nm


## a boot (part): its heel at the origin, its toe along +z
static func _boot(k: Kit) -> String:
	if k.has_part("rea_boot"):
		return "rea_boot"
	var p := k.part("rea_boot", 30.0)
	var rows: Array = []
	for q: Array in [[0.0, 0.028, 0.075], [0.02, 0.044, 0.10], [0.09, 0.046, 0.095], [0.16, 0.050, 0.070], [0.23, 0.048, 0.055], [0.275, 0.030, 0.035], [0.29, 0.008, 0.02]]:
		var row := PackedVector3Array()
		for j in 10:
			var a := TAU * j / 10.0
			row.append(Vector3(cos(a) * float(q[1]), maxf(0.0, float(q[2]) * (0.5 + 0.5 * sin(a))), q[0]))
		rows.append(row)
	p.sheet("c.dark", rows, true, -1.0, true, true)
	p.lathe_at("c.dark", Vector2(0, 0.055), PackedVector2Array([V(0.046, 0.05), V(0.050, 0.14), V(0.057, 0.25), V(0.057, 0.25), V(0.050, 0.25), V(0.042, 0.10)]), 14)
	p.lathe_at("c.wool", Vector2(0, 0.055), PackedVector2Array([V(0.059, 0.225), V(0.062, 0.24), V(0.059, 0.258)]), 14)
	return "rea_boot"


const CLERK := Vector3(7.25, 0.0, -16.6)


static func _slips(k: Kit, z: Variant) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 5
	# the north wall: pegs, and what hangs there; a bench, and what stands under it
	for q: Array in [[10.25, 13.75, 9], [14.45, 16.95, 6]]:
		var a: float = q[0]
		var b: float = q[1]
		var n: int = q[2]
		k.bx("m.rea.oak", a, 1.70, C0.y, b, 1.86, C0.y + 0.030, 0.008, "n")
		k.bx("m.rea.oak", a - 0.02, 1.86, C0.y, b + 0.02, 1.885, C0.y + 0.062, 0.006, "n")
		for j in n:
			var x := lerpf(a, b, (j + 0.5) / n)
			k.tube("m.brassd", PackedVector3Array([Vector3(x, 1.775, C0.y + 0.03), Vector3(x, 1.785, C0.y + 0.105), Vector3(x, 1.815, C0.y + 0.118)]), 0.010, 7, true)
			var c := (j * 7 + n) % 11
			if c in [3, 8]:
				continue
			k.put(_cloak(k, ["c.maro", "c.grey", "c.wool", "c.maro", "c.rea.dun"][c % 5], c % 3), k.at(Vector3(x, 1.785, C0.y + 0.022), g.randf_range(-0.06, 0.06)))
		var l := (b - a) * 0.5 - 0.06
		for s: float in [-0.5, 0.5]:
			var m := (a + b) * 0.5 + s * (l + 0.06)
			k.put(P.bench(k, l, "m.rea.oak", 0.34), k.at(Vector3(m, 0, C0.y + 0.52)))
			k.sol_box(m - l * 0.5, 0.0, C0.y + 0.34, m + l * 0.5, 0.455, C0.y + 0.70)
		for j in n:
			if j % 4 == 2:
				continue
			var x := lerpf(a, b, (j + 0.5) / n)
			for s: float in [-1.0, 1.0]:
				k.put(_boot(k), k.at(Vector3(x + s * 0.062, 0.0, C0.y + 0.30 + g.randf_range(0.0, 0.05)), g.randf_range(-0.16, 0.16)))
	# the counter, and its three trays
	k.push(k.at(Vector3(8.40, 0, -17.0), PI))
	_counter(k, Vector2.ZERO, 3.0)
	k.pop()
	for j in 3:
		k.put(_tray(k), k.at(Vector3(8.52, 1.02, -17.75 + 0.44 * j), PI * 0.5))
	for j in 4:      # ink
		var c := Vector2(8.45 + 0.075 * (j % 2), -17.84 + 0.10 * (j / 2) + 0.03 * (j % 2))
		k.push(k.at(Vector3(0, 1.028, 0)))
		k.lathe_at("m.pot", c, PackedVector2Array([V(0.026, 0.0), V(0.029, 0.012), V(0.027, 0.034), V(0.012, 0.044), V(0.012, 0.056), V(0.015, 0.060), V(0.0, 0.062)]), 14)
		k.pop()
	for j in 5:
		var e := Vector3(8.56 + 0.018 * j, 1.034, -17.76 + 0.012 * j)
		k.tube("m.reed", PackedVector3Array([e + Vector3(-0.02, 0, 0.09), e + Vector3(0.025, 0.002, -0.08)]), 0.0042, 5, true)
	for j in 3:      # flame: two little lamps, and a steel
		k.push(k.at(Vector3(0, 1.028, 0)))
		if j < 2:
			k.lathe_at("m.brassd", Vector2(8.48 + 0.10 * j, -17.33 + 0.05 * j), PackedVector2Array([V(0.030, 0.0), V(0.036, 0.016), V(0.026, 0.032), V(0.010, 0.036), V(0.007, 0.050), V(0.0, 0.050)]), 14)
		else:
			k.tube("m.iron", PackedVector3Array([Vector3(8.44, 0.008, -17.24), Vector3(8.50, 0.008, -17.215), Vector3(8.56, 0.008, -17.235)]), 0.0055, 6, true)
		k.pop()
	k.put(P.desk_lamp(k), k.at(Vector3(8.26, 1.02, -15.95)))
	k.put(P.open_book(k), k.at(Vector3(8.22, 1.02, -16.50), -PI * 0.5))
	k.put(_pile(k, 3), k.at(Vector3(8.34, 1.02, -18.22), 0.3))
	# the plan of the room, with a peg for every chair
	_tallies(k, Vector3(9.62, 1.52, C1.y))
	# felt for the feet
	var rk := k.at(Vector3(14.30, 0, C1.y), PI)
	k.push(rk)
	for y: float in [0.10, 0.36, 0.62, 0.88]:
		k.bx("m.rea.oak", -0.60, y, 0.0, 0.60, y + 0.020, 0.33, 0.004, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("m.rea.oak", s * 0.61 - 0.016, 0.0, 0.0, s * 0.61 + 0.016, 0.93, 0.345, 0.006, "n")
	k.sol_box(-0.63, 0.0, 0.0, 0.63, 0.92, 0.35)
	for r in 3:
		for c in 4:
			if (r * 4 + c) % 5 == 3:
				continue
			for s: float in [-1.0, 1.0]:
				k.put(P.overshoe(k, "c.grey"), k.at(Vector3(-0.45 + 0.30 * c + s * 0.064, [0.12, 0.38, 0.64][r], 0.0 + 0.005 * r)))
	k.pop()
	# what was asked for, and was not to be had
	k.push(k.at(Vector3(15.88, 1.50, C1.y), PI))
	k.bx("m.rea.oak", -0.66, -0.43, 0.0, 0.66, 0.43, 0.022, 0.0, "n")
	k.quad("c.rea.felt", Vector3(-0.61, -0.38, 0.0225), Vector3(0.61, -0.38, 0.0225), Vector3(0.61, 0.38, 0.0225), Vector3(-0.61, 0.38, 0.0225), Vector3.BACK)
	for q: Array in [[-0.66, -0.43, 0.66, -0.38], [-0.66, 0.38, 0.66, 0.43], [-0.66, -0.38, -0.61, 0.38], [0.61, -0.38, 0.66, 0.38]]:
		k.bx("m.rea.oak", q[0], q[1], 0.0, q[2], q[3], 0.040, 0.006, "n")
	for j in 7:
		var c := Vector3(-0.44 + 0.295 * (j % 4) + (0.14 if j > 3 else 0.0), 0.19 - 0.36 * float(j / 4), 0.024)
		k.push(Transform3D(Basis(Vector3.BACK, g.randf_range(-0.07, 0.07)), c))
		k.bx("m.parch", -0.062, -0.105, 0.0, 0.062, 0.105, 0.0018, 0.0, "n")
		k.panel("page.h", Vector3(-0.058, -0.10, 0.0022), Vector3(0.058, -0.10, 0.0022), Vector3(0.058, 0.10, 0.0022), Vector3(-0.058, 0.10, 0.0022), Vector3.BACK)
		k.lathe_z("m.brassd", Vector3(0, 0.086, 0.002), 0.006, 0.006, 8)
		k.pop()
	k.pop()
	# to wait on
	k.put(P.bench(k, 1.70, "m.rea.oak", 0.38), k.at(Vector3(17.72, 0, C1.y - 0.26)))
	k.sol_box(16.87, 0.0, C1.y - 0.45, 18.57, 0.455, C1.y - 0.05)
	k.push(k.at(Vector3(17.30, 0.457, C1.y - 0.25), 0.35))
	k.bx("c.rea.bott", -0.11, 0.0, -0.15, 0.11, 0.030, 0.15, 0.004, "b")
	k.bx("m.parch", -0.104, 0.004, -0.144, 0.113, 0.026, 0.144, 0.0, "wtb")
	k.quad("m.parch", Vector3(-0.05, 0.0306, 0.02), Vector3(0.05, 0.0306, 0.02), Vector3(0.05, 0.0306, -0.06), Vector3(-0.05, 0.0306, -0.06), Vector3.UP)
	k.pop()
	# the season's almanac, on a cord
	k.push(k.at(Vector3(14.30, 1.56, C1.y), PI))
	k.tube("m.brassd", PackedVector3Array([Vector3(0, 0.0, 0.0), Vector3(0, 0.004, 0.035), Vector3(0, 0.022, 0.042)]), 0.005, 6, true)
	k.tube("m.rope", PackedVector3Array([Vector3(-0.09, -0.10, 0.012), Vector3(0.0, 0.010, 0.030), Vector3(0.09, -0.10, 0.012)]), 0.0028, 5)
	k.bx("c.maro", -0.115, -0.42, 0.004, 0.115, -0.10, 0.030, 0.004, "n")
	k.bx("m.parch", -0.108, -0.424, 0.009, 0.108, -0.10, 0.025, 0.0, "nt")
	k.quad("m.parch", Vector3(-0.06, -0.24, 0.0306), Vector3(0.06, -0.24, 0.0306), Vector3(0.06, -0.15, 0.0306), Vector3(-0.06, -0.15, 0.0306), Vector3.BACK)
	k.pop()
	# staves
	k.put(P.jar(k, 0.17, 0.52, "m.pot", false), k.at(Vector3(18.46, 0, -16.55)))
	k.sol_cyl(Vector3(18.46, 0, -16.55), 0.18, 1.2)
	for j in 5:
		var a := 0.5 + j * 1.25
		var f := Vector3(18.46 - 0.05 * cos(a), 0.05, -16.55 - 0.05 * sin(a))
		k.tube("m.timb", PackedVector3Array([f, Vector3(18.46 + 0.10 * cos(a), 0.52, -16.55 + 0.10 * sin(a)), Vector3(18.46 + minf(0.22 * cos(a), 0.20), 1.28 + 0.10 * (j % 3), -16.55 + 0.22 * sin(a))]), 0.0125, 7, true)
	# what people have brought with them
	_locker(k)


static func _locker(k: Kit) -> void:
	k.push(k.at(Vector3(C0.x, 0, -19.62), PI * 0.5))
	var w := 0.74
	k.bx("m.rea.oak", -w, 0.0, 0.0, w, 0.09, 0.40, 0.004, "n")
	k.bx("m.rea.oak", -w, 1.80, 0.0, w, 1.86, 0.43, 0.010, "n")
	k.quad("m.beamd", Vector3(-w, 0.09, 0.012), Vector3(w, 0.09, 0.012), Vector3(w, 1.80, 0.012), Vector3(-w, 1.80, 0.012), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.bx("m.rea.oak", minf(s * w, s * (w - 0.045)), 0.09, 0.0, maxf(s * w, s * (w - 0.045)), 1.80, 0.40, 0.004, "tbn")
	var g := RandomNumberGenerator.new()
	g.seed = 19
	for y: float in [0.09, 0.66, 1.23]:
		if y > 0.1:
			k.bx("m.rea.oak", -w + 0.045, y - 0.022, 0.0, w - 0.045, y, 0.36, 0.002, "nwe")
		var x := -w + 0.09
		while x < w - 0.25:
			var h := g.randf_range(0.16, 0.36)
			var t := g.randf_range(0.03, 0.09)
			var lie := g.randf() < 0.35
			var bw := h if lie else t
			var bh := t if lie else h
			k.bx(["c.rea.madd", "c.wool", "c.rea.bott", "c.rea.blk", "c.rea.calf", "c.white"][g.randi() % 6], x, y, 0.06, x + bw, y + bh, 0.28, 0.005, "b")
			k.tube("m.thread", PackedVector3Array([Vector3(x + bw * 0.5, y + bh, 0.28), Vector3(x + bw * 0.5, y + bh * 0.72, 0.286)]), 0.0016, 4)
			k.quad("m.parch", Vector3(x + bw * 0.5 - 0.014, y + bh * 0.72 - 0.045, 0.287), Vector3(x + bw * 0.5 + 0.014, y + bh * 0.72 - 0.045, 0.287), Vector3(x + bw * 0.5 + 0.014, y + bh * 0.72, 0.287), Vector3(x + bw * 0.5 - 0.014, y + bh * 0.72, 0.287), Vector3.BACK)
			x += bw + g.randf_range(0.02, 0.10)
	for q: Array in [[-w + 0.045, 0.0], [0.0, w - 0.045]]:      # two gates of iron
		for e: Array in [[q[0], 0.11, q[1], 0.125], [q[0], 1.765, q[1], 1.78], [q[0], 0.93, q[1], 0.945]]:
			k.bx("m.iron", e[0], e[1], 0.375, e[2], e[3], 0.390, 0.0)
		for j in 8:
			var x: float = lerpf(float(q[0]) + 0.008, float(q[1]) - 0.008, j / 7.0)
			k.tube("m.iron", PackedVector3Array([Vector3(x, 0.11, 0.382), Vector3(x, 1.78, 0.382)]), 0.0065, 6)
	k.bx("m.brassd", -0.035, 0.88, 0.388, 0.035, 0.99, 0.412, 0.004)
	k.sol_box(-w, 0.0, 0.0, w, 1.86, 0.40)
	k.pop()


## the board by the counter: nine tables as they stand, and eight pegs round each but one
static func _tallies(k: Kit, p: Vector3) -> void:
	k.push(k.at(p, PI))
	k.bx("m.rea.oak", -0.60, -0.50, 0.0, 0.60, 0.50, 0.024, 0.006, "n")
	for q: Array in [[-0.60, -0.50, 0.60, -0.455], [-0.60, 0.455, 0.60, 0.50], [-0.60, -0.455, -0.555, 0.455], [0.555, -0.455, 0.60, 0.455]]:
		k.bx("m.rea.wal", q[0], q[1], 0.0, q[2], q[3], 0.042, 0.008, "n")
	var g := RandomNumberGenerator.new()
	g.seed = 64
	for mx: float in MX:
		for mz: float in MZ:
			var c := Vector2(-mx * 0.0355, mz * 0.0435)      # (one looks at it going south: the room is before one, and its east is to the left)
			var kept := Vector2(mx, mz) == KEPT
			k.push(k.at(Vector3(c.x, c.y, 0.024)))
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			k.lathe("m.alab", PackedVector2Array([V(0.066, 0.0), V(0.066, 0.006), V(0.060, 0.010), V(0.0, 0.010)]), 28)
			k.pop()
			if not kept:
				for j in 8:
					var a := deg_to_rad(22.5 + 45.0 * j)
					var e := Vector3(-sin(a) * 0.112, -cos(a) * 0.112 + 0.012, 0.0)
					k.tube("m.brassd", PackedVector3Array([e, e + Vector3(0, 0.002, 0.026)]), 0.0028, 5, true)
					if g.randf() > 0.42:
						k.lathe_z("m.brass", e + Vector3(0, -0.019, 0.013), 0.0225, 0.004, 14)
			k.pop()
	k.pop()


# ------------------------------------------------------------------ this year's
const LECT := Vector3(-31.05, 0.0, 0.0)
const READER := Vector3(-26.62, 0.0, 0.66)
# the register that is being written, and the third pen
const PG := Vector2(0.27, 0.357)       # one page of it: about half of those at the great door, and so is everything on it
const PK := 0.27 / 0.56
const SAID := [8, 10, 5, 8, 9, 5, 5, 7, 8, 4]      # how many signs each of today's ten answers took (ls_z_asking.gd, SAID)
const LATER := {"unsaid": 3, "signed": 7, "night_line": 6}      # and what may have come after them, by the house's flags
const ARM3 := 0.74                     # either half of the pen's arm
const SH3 := Vector3(0.40, 1.70, -1.248)      # its shoulder, on the wall behind; the well (both in the lectern's frame)
const WELL := Vector3(0.410, 1.040, 0.030)


static func _register(k: Kit, z: Variant) -> void:
	var at := k.at(LECT, PI * 0.5)
	k.put(_lectern(k, 0.66, 1.08), at)
	_this_month(k, _on_slope(at, 1.08))
	_third(k, z, at, _on_slope(at, 1.08))
	# the ladder goes along a rail; it stands where it was wanted last
	for s: float in [-1.0, 1.0]:
		var y := FOOT + ROW * 13.0
		k.tube("m.brassd", PackedVector3Array([Vector3(AX - 0.05, y, s * 0.955), Vector3(AX - PITCH * 25.0 + 0.05, y, s * 0.955)]), 0.014, 8, true)
		for j in 7:
			var x := AX - PITCH * (0.0 + 25.0 * j / 6.0) * 0.99 - 0.06
			k.tube("m.brassd", PackedVector3Array([Vector3(x, y, s * 1.0), Vector3(x, y, s * 0.955)]), 0.009, 6)
	k.put(_ladder(k, 5.92, 0.52), k.at(Vector3(-27.60, 0, 0.955), PI))
	# whoever reads them: a slope the breadth of one register, a stool, a lamp
	var d := k.at(Vector3(READER.x + 0.62, 0, READER.z), -PI * 0.5)
	k.push(d)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("m.rea.wal", sx * 0.25 - 0.017, 0.0, sz * 0.17 - 0.017, sx * 0.25 + 0.017, 0.70, sz * 0.17 + 0.017, 0.004, "b")
	k.bx("m.rea.wal", -0.29, 0.69, -0.22, 0.29, 0.725, 0.22, 0.006)
	k.put(P.open_book(k), k.at(Vector3(-0.045, 0.726, 0.05)) * Transform3D(Basis.IDENTITY.scaled(Vector3(0.92, 0.9, 0.92)), Vector3.ZERO))
	k.put(P.desk_lamp(k), k.at(Vector3(0.20, 0.725, -0.13)))
	k.sol_box(-0.29, 0.0, -0.22, 0.29, 0.73, 0.22)
	k.pop()
	k.put(P.stool(k, "m.rea.wal"), k.at(READER, PI * 0.5))
	k.sol_cyl(READER, 0.17, 0.45)


## how high a page of it lies, so far from the back (e: which side. The month is four days old: most of the leaves are still on the right)
static func _page_h(u: float, e := 1.0) -> float:
	return 0.0097 + (0.0275 if e > 0.0 else 0.0115) * (1.0 - exp(-maxf(u, 0.0) / 0.014)) * (1.0 - 0.45 * pow(clampf(u / PG.x, 0.0, 1.0), 1.4))


## where a sign stands on the page that is being written: line, column, how far over the paper
static func _on_page(bk: Transform3D, line: float, col: float, up := 0.0) -> Vector3:
	var u := PK * (0.055 + (col + 0.5) * 0.0285 * 1.07)
	return bk * Vector3(0.006 + u, _page_h(u) + up, -PG.y * 0.5 + PK * (0.075 + (line + 0.62) * 0.043))


static func _this_month(k: Kit, bk: Transform3D) -> void:
	k.push(bk)
	for e: float in [-1.0, 1.0]:
		var wide := PG.x + 0.014
		k.bx("c.reg7", minf(e * 0.004, e * wide), 0.0, -PG.y * 0.5 - 0.009, maxf(e * 0.004, e * wide), 0.006, PG.y * 0.5 + 0.009, 0.002, "b")
		var hd := PackedVector3Array()
		var ft := PackedVector3Array()
		var hd0 := PackedVector3Array()
		var ft0 := PackedVector3Array()
		var n := 32
		for j in n + 1:      # (even steps: `strip` gives every one of them the same share of the line)
			var u := PG.x * float(j) / n
			var x := e * (0.006 + u)
			hd.append(Vector3(x, _page_h(u, e), -PG.y * 0.5))
			ft.append(Vector3(x, _page_h(u, e), PG.y * 0.5))
			hd0.append(Vector3(x, 0.006, -PG.y * 0.5))
			ft0.append(Vector3(x, 0.006, PG.y * 0.5))
		k.sheet("m.parch", [hd0, hd], false, e)
		k.sheet("m.parch", [ft, ft0], false, e)
		k.sheet("m.parch", [PackedVector3Array([hd[n], ft[n]]), PackedVector3Array([hd0[n], ft0[n]])], false, e)
		if e > 0.0:      # (a line runs from the back outward on this side, and towards it on the other)
			hd.reverse()
			ft.reverse()
		k.strip("x.rea.page" if e > 0.0 else "x.rea.page0", hd, ft)
	k.bx("c.reg7", -0.0075, 0.0, -PG.y * 0.5 - 0.0098, 0.0075, 0.0095, PG.y * 0.5 + 0.0098, 0.002, "b")      # (the back)
	k.pop()


## The third pen. The porter at the great door writes on a slate, and two pens on long arms do what that hand does: one in the Register there, one here. It hangs over the next
## number; now and then it goes and dips, as a hand does that has nothing to write; and at night, when nobody sits at the desk, it writes all the same. That is the line which the
## pen at the great door writes at night (its flag is `night_line`). Whoever sees it written here first (`third_line`) will not find it there yet: this pen has been known to finish first
static func _third(k: Kit, z: Variant, at: Transform3D, bk: Transform3D) -> void:
	var host: Node = z.host
	var page := (z.mats as RefCounted).call("mat", "x.rea.page") as ShaderMaterial
	k.push(at)
	k.lathe_z("m.brass", SH3, 0.062, 0.018, 28)
	k.lathe_z("m.brassd", SH3, 0.025, 0.052, 18)
	# the well: a black pot in a ring, on an arm of the lectern's
	k.tube("m.brassd", PackedVector3Array([Vector3(0.315, 0.990, 0.02), Vector3(0.345, 0.982, 0.024), Vector3(WELL.x - 0.026, WELL.y - 0.028, WELL.z)]), 0.0055, 8, true)
	k.push(Transform3D(Basis.IDENTITY, WELL))
	k.lathe("m.brass", PackedVector2Array([V(0.0275, -0.034), V(0.0315, -0.031), V(0.0315, -0.025), V(0.0275, -0.022)]), 24)
	k.lathe("m.lack", PackedVector2Array([V(0.0, -0.050), V(0.019, -0.050), V(0.026, -0.042), V(0.0275, -0.030), V(0.025, -0.014), V(0.017, -0.004), V(0.018, 0.0), V(0.0155, 0.0015), V(0.0135, 0.0), V(0.0135, -0.010), V(0.0, -0.010)]), 24)
	k.pop()
	k.pop()
	var nodes: Array = []
	for nm: String in ["ArmA", "ArmB"]:
		var q := Kit.new()
		for e: float in [-1.0, 1.0]:
			q.tube("m.brassl", PackedVector3Array([Vector3(0, e * 0.012, 0), Vector3(0, e * 0.012, -ARM3)]), 0.0038, 7)
		q.tube("m.brass2", PackedVector3Array([Vector3(0, 0.012, -0.10), Vector3(0, -0.012, -0.28), Vector3(0, 0.012, -0.46), Vector3(0, -0.012, -0.64)]), 0.0017, 5)
		for e: float in [0.0, -ARM3]:
			q.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0, e)))
			q.lathe("m.brass", PackedVector2Array([V(0.0, -0.012), V(0.019, -0.012), V(0.021, -0.009), V(0.021, 0.009), V(0.019, 0.012), V(0.0, 0.012)]), 16)
			q.pop()
		nodes.append(z.mover(nm, q, Transform3D.IDENTITY))
	var pn := Kit.new()
	pn.lathe("m.iron2", PackedVector2Array([V(0.0002, 0.0), V(0.0022, 0.014), V(0.0033, 0.028)]), 8)
	pn.lathe("m.brass", PackedVector2Array([V(0.0033, 0.027), V(0.0062, 0.036), V(0.0062, 0.062), V(0.0048, 0.068)]), 10)
	pn.lathe("m.lack", PackedVector2Array([V(0.0046, 0.066), V(0.0057, 0.10), V(0.0042, 0.180), V(0.0, 0.186)]), 10)
	pn.lathe("m.brass2", PackedVector2Array([V(0.0, 0.136), V(0.0130, 0.138), V(0.0130, 0.156), V(0.0, 0.158)]), 12)
	nodes.append(z.mover("Pen", pn, Transform3D.IDENTITY))
	# a ring in pencil beside one's own line
	var rg := Kit.new()
	var pts := PackedVector3Array()
	for j in 25:
		pts.append(Vector3(cos(TAU * j / 24.0) * 0.0062 * (1.0 + 0.05 * sin(j * 1.3)), 0.0, sin(TAU * j / 24.0) * 0.0050))
	rg.tube("m.iron2", pts, 0.00035, 4)
	var ring: Node3D = z.mover("Ring", rg, bk)
	var st := {"t": -1.0, "n": 0, "line": 0, "lens": PackedInt32Array(), "tip": Vector3.ZERO, "wait": 6.0, "dip": -1.0, "dry": 9.0, "nib": 0.0, "stood": 0.0, "look": 0.0}
	var tell := func(upto: float, nums: float) -> void:
		var l: PackedInt32Array = (st["lens"] as PackedInt32Array).duplicate()
		l.resize(14)
		page.set_shader_parameter("lens", l)
		page.set_shader_parameter("upto", upto)
		page.set_shader_parameter("nums", nums)
	# (what has been said since is in both books)
	var read := func() -> void:
		var l := PackedInt32Array(SAID)
		ring.visible = false
		for f: String in LATER:
			if bool(host.call("has", f)) or f == "night_line" and bool(host.call("has", "third_line")):
				if f == "signed":
					ring.visible = true
					ring.transform = bk.translated_local(bk.affine_inverse() * _on_page(bk, l.size(), 3.0 + float(LATER[f]) + 0.6, 0.0006))
				l.append(LATER[f])
		if l == st["lens"]:
			return
		st["lens"] = l
		st["line"] = l.size()
		tell.call(float(l.size()), float(l.size()) + 1.0)
	read.call()
	var up := bk.basis.y.normalized()
	var lean := (at.basis * Vector3(0.30, 0.90, 0.30)).normalized()
	var sh := at * (SH3 + Vector3(0, 0, 0.046))
	var well := at * WELL
	var set_ := func(tip: Vector3) -> void:
		var x := lean.cross(at.basis.z).normalized()
		(nodes[2] as Node3D).transform = Transform3D(Basis(x, lean, x.cross(lean)), tip)
		var w := tip + lean * 0.147
		var ab := w - sh
		var d := minf(ab.length(), ARM3 * 1.98)
		var h := sqrt(maxf(ARM3 * ARM3 - d * d * 0.25, 0.0))
		var dir := ab.normalized()
		var side := (Vector3.UP - dir * dir.y).normalized()
		var el := sh + dir * d * 0.5 + side * h
		(nodes[0] as Node3D).transform = Transform3D(Basis.looking_at(el - sh, dir.cross(side)), sh)
		(nodes[1] as Node3D).transform = Transform3D(Basis.looking_at(w - el, dir.cross(side)), el)
	st["tip"] = _on_page(bk, float(st["line"]), 1.2, 0.016)
	set_.call(st["tip"])
	z.tick(func(dt: float) -> void:
		var eye: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		if eye.distance_to(LECT) > 15.0:
			return
		var ln := float(st["line"])
		var rest := _on_page(bk, ln, 1.2, 0.016)
		var tip := rest
		if float(st["t"]) >= 0.0:      # it writes
			var t := float(st["t"]) + dt
			st["t"] = t
			var n := float(st["n"])
			if t < 0.6:
				tip = _on_page(bk, ln, lerpf(1.2, 3.0, t / 0.6), 0.016 * (1.0 - smoothstep(0.35, 0.6, t)))
			elif t < 0.6 + n * 0.48:
				var c := (t - 0.6) / 0.48
				tip = _on_page(bk, ln + 0.10 * sin(c * TAU * 2.0), 3.0 + c + 0.16 * sin(c * TAU * 3.0), 0.002 * maxf(0.0, sin(c * TAU) - 0.6))
				tell.call(ln + c / n * 0.999, ln + 1.0)
				page.set_shader_parameter("wet", 1.0)
				st["nib"] = float(st["nib"]) - dt
				if float(st["nib"]) <= 0.0:
					st["nib"] = 0.62
					host.call("sound", "paper", (z as Node3D).transform * tip, 0.30)
			elif t < 3.2 + n * 0.48:
				var c := t - 0.6 - n * 0.48
				tip = _on_page(bk, ln, 3.0 + n, 0.020 * smoothstep(0.0, 0.3, c)).lerp(_on_page(bk, ln + 1.0, 0.4, 0.020), smoothstep(0.9, 1.7, c))
				tell.call(ln + 1.0, ln + (2.0 if c > 2.2 else 1.0))
			else:
				st["t"] = -1.0
				st["dry"] = 0.0
				st["wait"] = 9.0
				st["lens"] = PackedInt32Array()
				read.call()
				return
		else:
			st["look"] = float(st["look"]) - dt
			if float(st["look"]) <= 0.0:
				st["look"] = 0.5
				read.call()
			if float(st["dry"]) < 9.0:
				st["dry"] = float(st["dry"]) + dt
				page.set_shader_parameter("wet", clampf(1.0 - float(st["dry"]) / 9.0, 0.0, 1.0))
			if float(st["dip"]) >= 0.0:      # it dips
				var c := float(st["dip"]) + dt
				st["dip"] = c if c < 5.0 else -1.0
				var over := well + Vector3(0, 0.045, 0)
				tip = rest.lerp(over, smoothstep(0.2, 1.3, c) - smoothstep(3.3, 4.6, c)) + Vector3(0, 0.05, 0) * (smoothstep(0.0, 0.5, c) - smoothstep(4.4, 5.0, c))
				tip.y -= 0.107 * (smoothstep(1.4, 1.75, c) - smoothstep(2.15, 2.5, c))
				if c > 2.6 and c < 3.2:      # (twice against the rim, as one does)
					tip += Vector3(0.012, -0.088 * maxf(0.0, sin((c - 2.6) / 0.6 * TAU * 2.0)), 0)
			else:
				st["wait"] = float(st["wait"]) - dt
				if float(st["wait"]) <= 0.0:
					st["dip"] = 0.0
					st["wait"] = 14.0 + 9.0 * absf(sin(float(Time.get_ticks_msec()) * 0.00037))
				if absf(float(st["wait"]) - 5.0) < 0.5:      # (whoever holds the other end has leant on the desk)
					tip += up * -0.006 * sin((float(st["wait"]) - 4.5) * PI)
			var late: bool = float(host.get("day_now")) < 0.05 and not bool(host.call("in_the_dark"))
			var here: bool = eye.x < -29.4 and bool(host.get("walk_mode"))
			st["stood"] = float(st["stood"]) + dt if late and here and float(st["dip"]) < 0.0 and not bool(host.call("has", "night_line")) and not bool(host.call("has", "third_line")) else 0.0
			if float(st["stood"]) > 6.0 and int(st["line"]) < 13:
				st["stood"] = 0.0
				st["n"] = int(LATER["night_line"])
				st["t"] = 0.0
				var more: PackedInt32Array = (st["lens"] as PackedInt32Array).duplicate()
				more.append(int(LATER["night_line"]))
				st["lens"] = more
				host.call("set_flag", "third_line")
		if (st["tip"] as Vector3).distance_to(tip) < 0.0003:
			return
		st["tip"] = (st["tip"] as Vector3).lerp(tip, 1.0 - exp(-dt * 16.0))
		set_.call(st["tip"]))


# ------------------------------------------------------------------ the two doors
## whether somebody is at a door, or about to be (what P.door asks)
static func _near(z: Variant, xf: Transform3D, w: float, st: Dictionary, dt: float) -> bool:
	var host: Node = z.host
	var lp: Vector3 = (z.transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
	st["look"] = float(st["look"]) - dt
	if float(st["look"]) <= 0.0:
		st["look"] = 0.22
		st["folk"] = host.call("someone_near", z.transform * xf, w * 0.5 + 0.5, 2.0)
	return bool(st["folk"]) or absf(lp.x) < w * 0.5 + 0.7 and absf(lp.z) < 2.1 and lp.y > -1.0 and lp.y < 2.6


## two leaves under a curved head: they open one way only, into the room at +z, where there is space for a head like that
static func _gate(z: Variant, name: String, xf: Transform3D, w: float, h: float, rise: float, key: String, strap: String) -> void:
	var leaves: Array = []
	var hinge: Array = []
	for s in 2:
		var q := Kit.new()
		var lw := w * 0.5 - 0.006
		if s == 1:
			q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		P.leaf(q, lw, h, {"full": w, "rise": rise, "t": 0.06, "key": key, "strap": strap})
		if s == 1:
			q.pop()
		q.sol_box(0.0 if s == 0 else -lw, 0.0, -0.06, lw if s == 0 else 0.0, h, 0.06)
		hinge.append(xf * Transform3D(Basis.IDENTITY, Vector3((s - 0.5) * w, 0, 0)))
		leaves.append(z.mover("%s%s" % [name, "LR"[s]], q, hinge[s], true))
	var st := {"look": 0.0, "folk": false, "held": 0.0, "open": 0.0}
	z.tick(func(dt: float) -> void:
		if _near(z, xf, w, st, dt):
			st["held"] = 1.1
		st["held"] = maxf(0.0, float(st["held"]) - dt)
		var was: float = st["open"]
		var now := move_toward(was, 1.0 if float(st["held"]) > 0.0 else 0.0, dt * 1.1)
		if now == was:
			return
		if was == 0.0:
			(z.host as Node).call("sound", "door", z.transform * xf.origin, 0.6)
		st["open"] = now
		var e := now * now * (3.0 - 2.0 * now)
		for s in 2:
			(leaves[s] as Node3D).transform = (hinge[s] as Transform3D) * Transform3D(Basis(Vector3.UP, -(1.0 - 2.0 * s) * 1.5 * e), Vector3.ZERO)
			for c: Node in (leaves[s] as Node).get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = e > 0.02)


## a curtain of felt in two halves, which draws itself back from whoever comes: nothing in this house makes less noise. It hangs before the opening, on the side of +z
static func _felt(z: Variant, name: String, xf: Transform3D, w: float, h: float) -> void:
	var halves: Array = []
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		var l := w * 0.5 + 0.17
		var rows: Array = []
		for y: float in [h, h - 0.12, h - 0.7, h * 0.5, 0.5, 0.012]:
			var row := PackedVector3Array()
			var loose := lerpf(1.0, 0.62, y / h)
			for j in 61:
				var u := j / 60.0
				var f := (0.044 * sin(u * TAU * 6.5 + s) + 0.018 * sin(u * TAU * 11.0 + 2.0 * s + y * 0.7) + 0.012 * sin(u * 17.0 + y * 2.1)) * loose
				row.append(Vector3(-s * l * u, y, f))
			rows.append(row)
		q.sheet("c.rea.felt", rows, false, 1.0, true)
		halves.append(z.mover("%s%s" % [name, "LR"[int(s > 0.0)]], q, xf * Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.5 + 0.12), 0, 0.10)), false))
	var st := {"look": 0.0, "folk": false, "held": 0.0, "open": -1.0}
	z.tick(func(dt: float) -> void:
		if _near(z, xf, w, st, dt):
			st["held"] = 1.4
		st["held"] = maxf(0.0, float(st["held"]) - dt)
		var was: float = st["open"]
		var now := move_toward(maxf(was, 0.0), 1.0 if float(st["held"]) > 0.0 else 0.0, dt * 0.95)
		if now == was:
			return
		if was == 0.0:
			(z.host as Node).call("sound", "cloth", z.transform * xf.origin, 0.4)
		st["open"] = now
		var e := now * now * (3.0 - 2.0 * now)
		for i in 2:
			var s := -1.0 if i == 0 else 1.0
			(halves[i] as Node3D).transform = xf * Transform3D(Basis.from_scale(Vector3(lerpf(1.0, 0.20, e), 1.0, lerpf(1.0, 1.25, e))), Vector3(s * (w * 0.5 + 0.12), 0, 0.10)))


static func _doors(k: Kit, z: Variant) -> void:
	# from the Hall of Forty: oak, into Cloaks
	var mid := (C0 + C1) * 0.5
	var e := M.Flat.new(Vector2(C1.x, C0.y), Vector2(C1.x, C1.y), mid)
	M.band(k, "m.rea.oak", e, HAL, 0.0, 0.15, -0.045, 0.0)
	_gate(z, "rea.door", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(C1.x, 0, -19.0)), 2.6, 3.3, 1.75, "m.rea.oak", "m.brassd")
	# and from Cloaks into the room
	M.band(k, "m.rea.oak", M.Flat.new(Vector2(C0.x, C1.y), Vector2(C1.x, C1.y), mid), {"s": 12.0 - C0.x, "w": 2.4, "h": 3.2, "rise": 1.7}, 0.0, 0.15, -0.045, 0.0)
	_felt(z, "rea.felt", Transform3D(Basis.IDENTITY, Vector3(12.0, 0, -Z)), 2.4, 3.07)
	k.tube("m.brassd", PackedVector3Array([Vector3(10.62, 3.09, -Z + 0.10), Vector3(13.38, 3.09, -Z + 0.10)]), 0.016, 10, true)
	for j in 14:
		var x := 10.72 + 2.56 * j / 13.0
		k.push(k.at(Vector3(x, 3.09, -Z + 0.10), PI * 0.5))
		k.lathe_z("m.brassd", Vector3(0, -0.006, -0.003), 0.026, 0.006, 12, true)
		k.pop()


# ------------------------------------------------------------------ what one does
static func _acts(z: Variant) -> void:
	var host: Node = z.host
	z.use(Vector3(9.0, 1.05, -7.6), "Sit down where it is kept", func() -> void:
		host.call("sound", "wood", z.transform * Vector3(9.0, 0.5, -8.2), 0.4)
		host.call("pass_time", 0.5, "Half an hour", "The pencil is a little shorter.\n\nWhen one gets up a clerk comes across, sharpens it, turns the lamp up again and puts the chair back as it was: drawn out, and a little to one side."),
		{"sub": "The lamp is lit, and the chair is drawn out", "reach": 2.0, "toward": Vector3(9.35, 0.82, -7.35), "id": "kept", "name": "The ninth table", "box": [8.6, 0.0, -8.0, 11.4, 1.25, -5.2]})
	z.use(Vector3(8.95, 1.15, -17.32), "Turn out one's pockets", func() -> void:
		host.call("sound", "wood", z.transform * Vector3(8.5, 1.0, -17.3), 0.5)
		host.call("toast", "Three trays", "Ink goes into the first, flame into the second. The clerk waits a little over the third, which is for opinions, and then slides it back.", 8.0),
		{"sub": "Ink, flame, and one other thing", "reach": 1.9, "toward": Vector3(8.5, 1.03, -17.3), "id": "trays", "name": "Three trays", "box": [8.38, 1.0, -17.95, 8.68, 1.10, -16.68]})


# ------------------------------------------------------------------ light
const AMBER := Color(1.0, 0.70, 0.40)
const LAMP := Color(1.0, 0.80, 0.50)      # under green glass
const TALLOW := Color(1.0, 0.76, 0.48)    # in oiled paper


## THE NIGHT'S STEPS. The engine keeps the light that a `z.bounce` hands round in eight bits; `range` is how bright the last of the 256 steps is, 2.0 as the house has it. That is right by day. By night a
## whole ceiling lies in the first two or three, red is rounded to one step and green to none, and white lime has dark red stains whatever the boards are made of. So the range goes down with the light.
## dim: where in the zone (from x, from z, how wide, how deep) it is night all day
static func fine(z: Variant, night: float, day := 2.0, dim := Rect2()) -> void:
	var host: Node = z.host
	var st := {"r": -1.0}
	z.tick(func(_dt: float) -> void:
		var d := float(host.get("day_now"))
		if dim.has_area():
			var e: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
			if dim.has_point(Vector2(e.x, e.z)):
				d = 0.0
		var r := night if d < 0.06 else (lerpf(night, day, 0.35) if d < 0.35 else day)
		var v := (z as Node3D).get("gi") as VoxelGI
		if r != float(st["r"]) and v != null and v.data != null:
			st["r"] = r
			v.data.dynamic_range = r)


## WHAT HANGS CLOSE OVER A LAMP STAYS OUT OF THE BAKE. A cell of its grid is a hand long and always solid. Of a lamp that throws shadows the engine asks, for every cell, whether its light comes
## there, from a point a cell and a half behind the lamp: right under its own lantern a lamp lights no cell at all, and the room gives none of its light back. A stuff that is laid once goes into
## `without`; whatever is put up as a part is named here, as its name begins. dull: only that half of it which throws a shadow (the wood of an umbrella, and not its paper)
static func thin(z: Variant, parts: Array, dull := []) -> void:
	(z as Node).child_entered_tree.connect(func(n: Node) -> void:
		if n is MultiMeshInstance3D and (parts.any(func(q: String) -> bool: return String(n.name).begins_with("P_" + q)) or dull.any(func(q: String) -> bool: return String(n.name).begins_with("P_" + q) and not String(n.name).contains("_lit"))):
			(n as MultiMeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED)


static func _light(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.rea.moon", "up", 1.0, 0.012)
	host.call("with_day", "g.green.rea", "energy", 0.012, 0.42)
	host.call("with_day", "g.wax.rea", "energy", 0.02, 1.8)
	var pools: Array = []
	for mx: float in MX:
		for mz: float in MZ:
			var kept := Vector2(mx, mz) == KEPT
			# (sixteen lamps of a zone may have their light go round its walls: here every other moon, for the nine, and as many tables)
			var odd := (absi(MX.find(mx) - 1) + absi(MZ.find(mz) - 1)) % 2 == 0
			z.lit(z.area(Vector3(mx, YG - 0.10, mz), Vector3.DOWN, 2.1, 2.1, Color(0.97, 0.97, 0.98), 2.15, 11.0, {"att": 1.1, "fog": 0.6, "spec": 0.05, "gi": 1.8 if odd else 0.0}), "day", 0.012)
			# what stands under it has a shadow of its own, and goes a little darker when somebody goes over
			pools.append([z.spot(Vector3(mx, YG - 0.2, mz), Vector3(mx, 0, mz), Color(1.0, 0.975, 0.93), 22.0, 10.5, 21.0, {"att": 0.6, "edge": 1.4, "shadow": true, "nogi": true, "fog": 0.0, "casts": Kit.STANDS, "size": 0.5, "blur": 2.6, "spec": 0.1}), Vector2(mx, mz)])
			for j in 4:
				var q := D(90.0 * j) * 0.56
				var l: Light3D = z.spot(Vector3(mx + q.x, 1.10, mz + q.y), Vector3(mx + q.x, 0.7, mz + q.y), LAMP, 1.5, 0.95, 66.0, {"att": 0.7, "edge": 0.8, "gi": 0.0, "fog": 0.0, "spec": 0.15})
				if not (kept and j == 0):
					z.lit(l, "night", 0.0)
			var o: Light3D = z.omni(Vector3(mx, 1.52, mz), LAMP, 1.35, 6.0, {"att": 1.25, "fog": 0.9, "spec": 0.1, "gi": 3.8 if odd else 0.0})
			z.lit(o, "night", 0.16 if kept else 0.0)
	# (past the gallery's edge the moon next to it still sees the deed on the one side and the wheel on the other)
	for q: Array in [[Vector2(10.0, 6.6), Vector3(13.45, 0.5, 9.55)], [Vector2(-10.0, 6.6), Vector3(-13.25, 0.7, 9.95)]]:
		var at: Vector2 = q[0]
		pools.append([z.spot(Vector3(at.x, YG - 0.2, at.y), q[1], Color(1.0, 0.975, 0.93), 13.0, 12.0, 11.5, {"att": 0.6, "edge": 1.1, "shadow": true, "nogi": true, "fog": 0.0, "casts": Kit.STANDS, "soft": 0.07, "spec": 0.1}), at])
	_raker(m, z, pools)
	for q: Array in [[Vector3(-1.4, 2.0, -GZ + 0.5), Vector3.FORWARD, 27.0], [Vector3(0, 2.0, GZ - 0.5), Vector3.BACK, 27.0], [Vector3(GX - 0.5, 2.0, 0), Vector3.RIGHT, 19.0], [Vector3(-GX + 0.5, 2.0, 0), Vector3.LEFT, 19.0]]:
		z.lit(z.area(q[0], q[1], q[2], 1.6, Color(0.98, 0.97, 0.96), 0.42, 4.2, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true}), "day", 0.0)
		# (and by night the tables give a little back: under the gallery the spines can just be made out)
		z.lit(z.area(q[0], q[1], q[2], 1.6, LAMP, 0.12, 4.2, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "BackPress"}), "night", 0.0)
	for c: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
		z.lit(z.omni(Vector3(11.7 * c.x, 2.3, 7.7 * c.y), Color(0.98, 0.97, 0.96), 0.12 if c.y > 0.0 else 0.55, 4.6, {"att": 0.9, "fog": 0.0, "spec": 0.05, "nogi": true}), "day", 0.0)
	# the stairs in the wall
	for s: float in [-1.0, 1.0]:
		z.omni(Vector3(-17.0, GY + 1.75, s * 5.7), AMBER, 0.9, 4.2, {"att": 1.3, "fog": 0.3, "shadow": true, "gi": 0.0})
	# the Answers
	for q: Array in [[-20.4, 5.05, 1.5], [-25.4, 3.75, 1.5], [LECT.x + 0.28, 2.55, 2.1]]:      # (three lanterns, each lower than the last)
		var top := FOOT + ROW * 16.0 + 1.05
		k.put(_lant(k, top - float(q[1]) - 0.25, 0.14, 0.32), k.at(Vector3(q[0], top, 0)))
		z.omni(Vector3(q[0], float(q[1]) - 0.22, 0), TALLOW, q[2], 6.4, {"att": 1.15, "fog": 0.7, "shadow": true, "gi": 0.7})
	# (the box round the house is too coarse for a slit two metres wide: what its pale walls give back under the last lantern is a lamp without a shadow, or the lectern's own shadow is a hole)
	z.omni(Vector3(LECT.x + 0.28, 2.33, 0), TALLOW, 0.18, 5.0, {"att": 1.0, "fog": 0.0, "spec": 0.0, "shadow": false, "gi": 0.0})
	# (and by day the white room looks in at the arch, as far as the first years)
	z.lit(z.area(Vector3(-18.04, 1.5, 0), Vector3.LEFT, 1.9, 2.8, Color(0.98, 0.97, 0.96), 0.55, 7.0, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true}), "day", 0.0)
	z.omni(Vector3(READER.x + 0.62, 1.02, READER.z - 0.20), LAMP, 0.85, 3.4, {"att": 1.2, "fog": 0.5, "shadow": false, "gi": 0.0})
	# Cloaks
	for x: float in [7.95, 12.0, 16.45]:
		var zz := -16.1 if x == 12.0 else -17.3      # (the middle one is nearer the door: there is a curtain to be seen in it)
		k.put(_lant(k, 1.45 - (0.12 if x == 12.0 else 0.0), 0.14, 0.32), k.at(Vector3(x, CS + CH - 0.02, zz)))
		z.omni(Vector3(x, 2.30, zz), TALLOW, 1.6, 6.2, {"att": 1.15, "fog": 0.5, "shadow": true, "cube": true, "gi": 0.7})
	# one box round it all (as the House of Forms has it): a face goes through all three rooms, and takes light from two boxes at the most
	z.bounce(Vector3(-6.6, 4.5, -4.2), Vector3(52.4, 9.8, 33.8), {"energy": 1.35, "prop": 0.62, "sub": VoxelGI.SUBDIV_256, "without": ["p.oil", "m.brassl"]})
	thin(z, ["lant_"])
	fine(z, 0.35)
	z.probe(Vector3(0, 3.4, 0), Vector3(32.0, 8.0, 24.0), {"far": 40.0, "off": Vector3(0, -1.0, 2.2)})
	z.probe(Vector3(12.4, 1.9, -17.3), Vector3(12.8, 4.6, 6.6), {"far": 14.0})
	z.probe(Vector3(-25.0, 3.6, 0), Vector3(14.0, 8.0, 2.0), {"far": 16.0})


## whoever is raking overhead: they go over the moons, by day, one after another, and one sees the soles
static func _raker(m: RefCounted, z: Variant, pools: Array) -> void:
	var host: Node = z.host
	var mat := m.call("mat", "p.rea.moon") as ShaderMaterial
	var ways := [[Vector2(-3.6, -6.2), Vector2(13.6, -6.9)], [Vector2(13.0, -0.3), Vector2(-13.0, 0.35)], [Vector2(-13.2, 6.4), Vector2(13.2, 6.9)], [Vector2(12.6, 8.6), Vector2(-12.8, -8.2)], [Vector2(-10.2, -9.4), Vector2(-9.7, 9.4)], [Vector2(0.3, 9.4), Vector2(-0.2, -9.4)]]
	var st := {"w": 0, "s": 0.0, "rest": 0.0, "far": 0.0}
	z.tick(func(dt: float) -> void:
		var day: float = host.get("day_now")
		var a: Vector2 = ways[st["w"]][0]
		var b: Vector2 = ways[st["w"]][1]
		var at := Vector2(99, 99)
		if float(st["rest"]) > 0.0:
			st["rest"] = float(st["rest"]) - dt
		elif day > 0.3:
			st["s"] = float(st["s"]) + 0.44 * minf(dt, 0.1)
			var l := a.distance_to(b)
			var d := (b - a) / l
			at = a + d * float(st["s"])
			mat.set_shader_parameter("who", Vector4(at.x, at.y, atan2(d.x, d.y), float(st["s"])))
			if float(st["s"]) > l:
				st["s"] = 0.0
				st["w"] = (int(st["w"]) + 1) % ways.size()
				st["rest"] = 14.0
				mat.set_shader_parameter("who", Vector4(99, 99, 0, 0))
		for q: Array in pools:
			var over := 1.0 - smoothstep(0.35, 1.5, at.distance_to(q[1]))
			var e := day * (1.0 - 0.42 * over)
			var l: Light3D = q[0]
			l.visible = e > 0.01
			l.light_energy = float(l.get_meta("e")) * e)
