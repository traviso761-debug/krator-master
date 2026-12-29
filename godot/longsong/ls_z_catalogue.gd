extends RefCounted
## THE CATALOGUE (PLAN.md section 5: its own arrival in the wheel's south-west). Name, book, last night's dream.
##   A HILL OF DRAWERS, AND ONE CAN CLIMB IT: eight terraces nine tenths of a metre high, each riser seven rows of drawers, stairs up its four quarters, and at the top a
##   round desk, a lamp that is seen from every aisle, a bell and the Archivist. From the south a slot leads into it: in the middle of the hill there is a room.
##   The roof is eight waves of thin brick (each springs at one height from walls that lean to meet it, and is higher at its north edge than at its south one), and between two
##   waves stands a crescent of glass that looks north. There is no tie and no beam. What comes in lies on the terraces as lines, and goes round the hill with the day.
##   West of it the Long Reading Hall: a boat, upside down, with one round window at its end. East the Keepers' Door, and behind that a stair cut nine metres down.
## Every drawer is counted where it is drawn (`count`): the number in NOTES.md is this one.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")

# the hall: x -16 to 16, z -16.4 to 17
const X := 16.0
const ZN := -16.4
const ZS := 17.0
const LOW := 3.6                       # so high its walls are straight ...
const SPRING := 8.4                    # ... and here the waves spring
const WAVE := 4.175                    # from ridge to ridge: eight of them
const SILL := 8.6                      # the north window's
const THICK := 0.16                    # the shells
# a drawer, and the hill
const CW := 0.15
const CH := 0.12
const R0 := 13.0                       # its lowest riser; each of the seven others stands WALK farther in
const WALK := 1.25
const RISE := 0.9
const TOP := 7.2                       # the platform; the desk stands on a dais of two steps
const DAIS := 7.5
const STAIR := 0.8                     # half a stair
const SLOT := 0.55                     # half the way in
const HEART := 2.3                     # the room in the middle
const EYE := 0.70                      # the wheel of glass over it
const PRESS_D := 0.42                  # how deep the banks on the walls are
const PRESS_H := 3.04
# the reading hall: x -44 to -17.6, its boat stands on z -16.5 and 16.5
const RX0 := -44.0
const RX1 := -17.6
const BOAT := 16.5
const KEEL := 11.8
const SUN_Y := 5.8                     # the round window
const SUN_R := 4.0
# the steps to the Stacks: from the keep's corner, 9 m down
const STEP_A := Vector2(28.4, -7.8)
const STEP_B := Vector2(39.05, -23.7)


# ------------------------------------------------------------------ what is said about it
const NOTES := [
	{"kind": "look", "id": "count", "name": "A brass plate", "say": "Read the plate", "sub": "By the way into the hill", "p": Vector3(1.55, 0.9, 13.5), "reach": 2.4, "toward": Vector3(1.62, 0.55, 12.93), "box": [1.42, 0.42, 12.80, 1.80, 0.66, 12.99],
		"title": "How many", "text": "Forty thousand, less twelve. They have been counted twice.\n\nWhat the second count came to is in one of them."},
	{"kind": "look", "id": "half", "name": "A card, half out", "say": "Look at the card", "sub": "Somebody means to be back", "p": Vector3(12.6, 1.2, -6.4), "reach": 2.4, "toward": Vector3(11.62, 0.80, -5.92), "first": 0.4, "box": [11.55, 0.70, -6.05, 11.95, 0.90, -5.75],
		"title": "Left like this", "text": "A drawer left open, a card stood up in it, a stool, and tea with a skin on.\n\nThe card says *see under*, and the ink stops."},
	{"kind": "look", "id": "slips", "name": "A bundle of slips", "say": "Look at the slips", "sub": "One cord round all of them", "p": Vector3(0.0, 1.3, -1.5), "reach": 1.7, "toward": Vector3(0.0, 1.10, -2.12), "box": [-0.12, 1.05, -2.26, 0.16, 1.22, -2.0],
		"title": "One night's fees", "text": "Two hundred and eleven slips, all of one night, eight years ago. Two hundred and eleven people, and the third line is the same on every one.\n\nThey were not put under a subject. They were put down here."},
	{"kind": "look", "id": "self", "name": "The bell on the desk", "say": "Ask for oneself", "sub": "There is a drawer for that too", "p": Vector3(2.55, 8.85, -1.15), "reach": 2.1, "toward": Vector3(2.01, 8.64, -0.90), "first": 0.5, "box": [1.93, 8.56, -0.98, 2.09, 8.72, -0.82],
		"title": "There is a card", "text": "It was filed some time ago: the ink is brown. The height is right, and the way the boots are worn.\n\nUnder *arrived* is today. It has been crossed out, and under it is today again."},
	{"kind": "look", "id": "roof", "name": "The roof", "say": "Look at the roof", "sub": "Eight waves", "p": Vector3(-2.0, 9.0, 2.0), "reach": 2.2, "toward": Vector3(-6.0, 13.0, 4.4), "view": 16.0,
		"title": "One brick thick", "text": "Eight waves of brick, thirty-two metres from wall to wall, and as thick as a hand is broad.\n\nWhen the last props came out the mason sat down under it to eat. It is in the drawer under *Lunch*."},
	{"kind": "look", "id": "order", "name": "The south wall", "say": "Look at the south wall", "sub": "Thirty across, five down", "p": Vector3(2.4, 2.9, 11.9), "reach": 2.6, "toward": Vector3(2.4, 6.2, 17.0), "wide": 3.0, "view": 24.0,
		"title": "The order things are kept in", "text": "Down the wall a letter keeps its shape. Across it, what stands over or under the letter stays the same.\n\nWhoever has the wall by heart can find anything in here. It takes a week. The song helps."},
	{"kind": "look", "id": "evenings", "name": "Lines on the east wall", "say": "Look at the lines", "sub": "The wheel's light comes this far", "p": Vector3(-20.6, 1.5, 6.6), "reach": 2.6, "toward": Vector3(-17.6, 3.2, 6.9), "wide": 3.0, "view": 14.0,
		"title": "For the other evenings", "text": "On two evenings of the year the light of the wheel goes out through the gate and stands on the hill.\n\nThe lines are for the other evenings. One reads off the day, and goes to supper."},
	{"kind": "look", "id": "hook", "name": "A hook", "say": "Look at the hooks", "sub": "Twelve", "p": Vector3(23.5, 1.5, -6.6), "reach": 2.2, "toward": Vector3(23.52, 1.95, -7.36), "box": [23.42, 1.96, -7.40, 23.62, 2.14, -7.27],
		"title": "The ninth", "text": "Twelve hooks, and eleven lamps. The twelfth went down with somebody who had one page left.\n\nThe hook is dusted with the others."},
	{"kind": "read", "id": "howto", "name": "How to ask", "say": "Read how to ask", "sub": "Three signs, and three lines on a slip", "p": Vector3(14.9, 1.4, -4.95), "reach": 2.2, "toward": Vector3(15.53, 1.4, -4.95), "box": [15.50, 1.09, -5.06, 15.60, 1.71, -4.84], "book": "cat.howto",
		"title": "How to ask", "text": "A slip has three lines: name, book, last night's dream. The first is so that one can be found. The second is so that the book can. The third is the fee."},
	{"kind": "read", "id": "dreams", "name": "The ledger of dreams", "say": "Read the ledger of dreams", "sub": "It is open where it was last added to", "p": Vector3(15.1, 1.4, -5.62), "reach": 2.2, "toward": Vector3(15.45, 1.13, -5.62), "box": [15.24, 1.09, -5.88, 15.64, 1.15, -5.36], "book": "cat.dreams",
		"title": "The ledger of dreams", "text": "Received this week, by subject. Stairs, forty. Teeth, thirty-one. The sea, by people who have not seen it, nineteen. Late for something, twenty-six. Nothing, or so they say, twelve: these pay again tomorrow."},
]

## the first twenty-four that anybody pulls out ...
const CARDS := [
	["Rain, that hangs", "It does not fall. Eleven words for it between here and the coast.\n\nNine of them are also used of relatives."],
	["Bridge, at the Two Fords", "Carried away four times. Described six times.\n\nThe two descriptions left over agree with each other, and with nothing else."],
	["Weather, on the day of the great battle", "Eighteen accounts. In all of them it is the enemy who had the sun behind him."],
	["Glove, right", "None has ever been handed in.\n\n*See* Glove, left: four drawers."],
	["Cousin, the reeve's", "Saw it with his own eyes, the reeve says. The cousin has been asked. He had it from the reeve."],
	["Nobody", "Saw it, did it, heard it, was told. One hundred and twelve cards.\n\nAmong the best attested persons in the house."],
	["Salt", "What a brick of it cost, every spring, in nineteen markets.\n\nFor one spring there is no price. Somebody has drawn a knife."],
	["Bell, heard at sea", "By six people in one boat, forty days from land.\n\nThey agree about the note."],
	["Echo", "Under the third arch of the old aqueduct: four syllables, and some evenings a fifth.\n\nThe fifth is filed under *Voices*."],
	["Goat", "Ate the only statement of the only witness, at Dongkar, on a market day.\n\nThe goat has been described in full."],
	["Word for the time just before sleep", "Two valleys have one. The valley between them says there is no such time."],
	["Road, that was moved", "The map is right. So was the map before it."],
	["Dog, a white", "One ear torn. Thirty-one cards, and by all accounts the same dog.\n\nThe first card and the last are two hundred years apart."],
	["Ferryman", "Was asked for the year, and gave the height of the water.\n\nFrom the height of the water we have the year."],
	["Laughter", "At the signing of the peace the minutes have *general laughter*. They do not have what was said.\n\nThree people have retired on this card."],
	["Tarsḍē, the second", "A ship came home from round the world a day behind the harbour. The log is in order. So is the harbour's.\n\nBoth are kept."],
	["Stair, at Ribo", "Whoever climbs it in the dark counts one step more than there is. Whoever comes down counts right."],
	["Tooth, of a saint", "Kept in eleven places. By their wear, four of them are a sheep's.\n\nThe saint kept sheep."],
	["Recipe, for ink that lasts", "The ink has gone. The recipe can be read by the scratches."],
	["Snow, red", "Twice in living memory. Three times, if one asks at Chumig, where they were washing."],
	["Kettle", "Lent to the house for one night, by a caravan.\n\nThe entry is open."],
	["Night, a short one", "So say all seven who were there. It was midwinter."],
	["Card, lost", "This is the card for the card that was lost. It has been asked for oftener than that one was."],
	["Whoever wrote these", "Eleven thousand of them, and not one *ṭ* has its dot. The last hundred are in another hand, which leaves it out as well."],
]
## ... and what the next ones say
const SEE := [
	["Loans, doubtful", "*See* Kettle."], ["Everything", "*See* Snow, ordinary."], ["Snow, ordinary", "*See* Everything."], ["Left", "*See* Right."], ["Right", "*See* Left. *See also* Law."],
	["River, name of", "It means *river*, in the speech of whoever was there before. So does the name it had before that."],
	["Blossom, date of the first", "One for every year. This year's is in pencil."],
	["Prior, the", "The Prior has asked for a card to be taken out. This is the card that says so."],
	["Mule", "Forty drawers. *See also* Mule, opinions of the."],
	["Fire, of an archive", "Not of this one. *See* Archives, other. Most of those cards are short."],
	["Tea, salt in", "For it, two drawers. Against it, one card, from the coast."],
	["Song, for hauling", "Four verses. There is a fifth, for when the rope goes."],
	["Sea, colour of the", "According to nineteen sailors, two poets, and a hundred and forty dyers."],
	["Tower, leaning", "In the older drawings it leans the other way. The older drawings have been asked for."],
	["Names, changed", "By marriage, by river, and by decree. The last are in red."],
	["Lunch", "*See* Roof."], ["Door, kept shut", "*See* Wind, from the glacier."], ["Wind, from the glacier", "*See* Door, kept shut."],
	["Voices", "Four hundred cards. One of them is five syllables long, and nobody has written underneath it what it means."],
	["Knife, drawing of a", "*See* Salt."], ["Uncle, somebody's", "*See* Weather. *See* Debts. *See* Weather."],
	["Hat, found", "On a pass, on a stone, dry, in the rain."], ["Neighbours", "*See* Rain, that hangs."],
	["Ending, how it", "The card is here. The rest of the sentence has been asked for."],
]

## [ware, x, y, z, yaw, what is said of it, how many]
const LIES := [
	["pen", 12.42, 1.0545, -14.36, 40.0, "On a string once", 1],
	["card", 22.67, 0.76, -3.89, 20.0, "Nothing on it yet", 2],
	["ink", 23.55, 0.76, -3.75, 0.0, "Pine, from upstairs", 1],
	["slip", 15.42, 1.09, -6.28, 82.0, "Three lines, none of them filled in", 3],
	["glasslet", -37.09, 0.76, 4.30, 30.0, "Somebody will be looking for them, without them", 1],
	["quire", -29.88, 0.76, -7.10, 80.0, "Notes, as far as the word *however*", 1],
	["bowl", -26.29, 0.76, 8.50, 0.0, "Tea is allowed. Soup was tried", 1],
]

const HOLDS := [
	{"is": "press", "id": "cat.lamps", "p": Vector3(27.35, 0.0, -1.22), "yaw": 180.0, "w": 1.2, "d": 0.44, "h": 1.7, "name": "The keepers' cupboard", "sub": "By the way down", "says": "Glasses for the lamps, string, slips by the ream. A jar of peppermints, for after.",
		"in": [{"name": "Behind the doors", "sub": "What one takes down", "with": [["lamp", 2], ["slip", 3], ["pen", 1], ["ink", 1]]}]},
	{"is": "coffer", "id": "cat.found", "p": Vector3(-18.0, 0.0, 9.6), "yaw": -90.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "What was left in books", "sub": "To mark a place", "says": "A feather, a bill, a tram ticket, a fish bone, most of a letter. In every case the page has been noted.",
		"in": [{"name": "In the coffer", "sub": "Each in its envelope", "with": [["leaf", 2], ["card", 1], ["scarf", 1], ["bookling", 1]]}]},
]

const HINTS := {
	"Open the drawer": {"kind": "use", "id": "drawer", "name": "A drawer"},
	"Close the drawer": {"kind": "use", "id": "drawer.open", "name": "The drawer"},
	"Turn the tray": {"kind": "use", "id": "tray", "name": "A sorting tray", "sub": "Eight ways, three terraces"},
	"Push the ladder": {"kind": "use", "id": "ladder", "name": "A ladder on wheels", "sub": "It goes as far as the wall does"},
}

static var banks: Array = []           # every bank of drawers: where it stands and how many it has. A hand finds its drawer in this (_hands)
static var count := 0
static var rows_used := 0


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	m.call("add", "m.cat_draw", {"mat": _fronts(m, 0.0), "gi": Color(0.27, 0.16, 0.09)})
	m.call("add", "m.cat_old", {"mat": _fronts(m, 1.0), "gi": Color(0.13, 0.075, 0.04)})
	m.call("add", "m.cat_a", {"mat": _fronts(m, 0.0), "gi": Color(0.27, 0.16, 0.09), "cast": false})
	m.call("add", "m.cat_b", {"mat": _fronts(m, 0.0), "gi": Color(0.27, 0.16, 0.09), "cast": false})
	LsMats.variant(m, "m.brick", "m.brick.shell", {"tint": "f6cfa8", "gain": 0.96, "sat": 1.0, "macro_k": 0.30, "nscale": 0.7})
	LsMats.variant(m, "m.brick", "m.brick.wall", {"tint": "efc7a2", "gain": 0.78, "sat": 1.0, "macro_k": 0.45})
	m.call("add", "m.hull", {"lib": "wood.painted", "tile": 1.9, "tint": "f0dcbc", "gain": 0.86, "sat": 1.0, "nscale": 0.9, "macro_k": 0.42, "rough_add": 0.10})
	LsMats.variant(m, "m.maho", "m.read", {"tint": "ecd2ba", "gain": 1.9, "sat": 0.36, "rough_mul": 0.9, "rough_add": 0.16})      # (every table here has been leaned on)
	LsMats.variant(m, "m.maho", "m.desk", {"tint": "ecd2ba", "gain": 1.9, "sat": 0.36, "rough_mul": 0.9, "rough_add": 0.28, "spec": 0.3})
	LsMats.variant(m, "m.tuff", "m.tuff.gate", {"tint": "f0dcc0", "gain": 0.92})
	LsMats.variant(m, "m.plank", "f.waxed", {"tint": "e8c8a4", "gain": 1.05, "rough_mul": 0.60, "rough_add": 0.04, "nscale": 0.45})


static func _fronts(m: RefCounted, age: float) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_catalogue_drawers.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "wood.mahogany", "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", "wood.mahogany", "normal"))
	s.set_shader_parameter("rgh", m.call("tex", "wood.mahogany", "roughness"))
	s.set_shader_parameter("age", age)
	return s


# ------------------------------------------------------------------ who is here, and what is kept
static func places() -> Array:
	var read: Array = []
	for x: float in _tables_x():
		for e: float in [-1.0, 1.0]:
			for j in 5:
				var z := e * 6.4 + 1.4 * (j - 2)
				read.append([x - 0.92, 0.0, z, 90.0])
				read.append([x + 0.92, 0.0, z, 270.0])
	var sort: Array = []
	for q: Array in [[315.0, 5], [225.0, 5], [135.0, 4]]:
		var c := S.pol(18.6, q[0])
		for j: int in q[1]:
			var a: float = float(q[0]) + 36.0 + 72.0 * j
			var p := c + S.pol(1.62, a)
			sort.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), fmod(a + 180.0, 360.0)])
	return [
		{"id": "cat.read", "room": "cat.reading", "name": "The long desks", "acts": ["READ_IN"], "pose": "sit", "h": 0.47, "at": read},
		{"id": "cat.sort", "room": "cat.hall", "name": "The sorting tables", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.45, "at": sort},
		{"id": "cat.keeps", "room": "cat.keep", "name": "Behind the grille", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [[18.55, 0.0, -6.15, 270.0]]},
		{"id": "cat.top", "room": "cat.hall", "name": "The Archivist's desk", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [[0.86, DAIS, -0.86, 45.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "cat.tea", "room": "cat.reading", "kind": "tea vat", "good": "butter_tea", "kg": 300.0, "m3": 0.40, "p": [-18.55, 0.0, 4.4], "n": 1},
		{"id": "cat.meal", "room": "cat.reading", "kind": "meal ark", "good": "tsampa", "kg": 380.0, "m3": 0.58, "p": [-18.3, 0.0, 6.7], "n": 2},
	]


static func _tables_x() -> Array:
	var out: Array = []
	for i in 6:
		out.append(-41.0 + 3.6 * i)
	return out


# ------------------------------------------------------------------ the whole
static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	banks = []
	count = 0
	rows_used = 0
	z.set_meta("start", [Vector3(18.6, 0.1, -12.6), 135.0])
	_way(k, m, z)
	_floor(k, m, z)
	_walls(k, m, z)
	_waves(k, m, z)
	_hill(k, m, z)
	_top(k, m, z)
	_heart(k, m, z)
	_keepers(k, m, z)
	_reading(k, m, z)
	_keep(k, m, z)
	_steps(k, m, z)
	_clerks(k, m, z)
	_light(k, m, z)
	_hands(k, m, z)
	print("catalogue: %d drawers in %d banks" % [count, banks.size()])


# ------------------------------------------------------------------ drawers
## a bank on something round, about the hill's middle: from the azimuth a0 to a1, its foot at y. `out` 1: seen from outside, -1: from inside. Whole columns only; what is
## over is a stile at either end
static func bank_arc(k: Kit, key: String, r: float, y: float, rows: int, a0: float, a1: float, out := 1.0) -> void:
	var cols := int(floor(deg_to_rad(a1 - a0) * r / CW + 1e-4))
	var mg := (a1 - a0) * 0.5 - rad_to_deg(cols * CW * 0.5 / r)
	if mg > 0.01:
		drum(k, "m.read", r + 0.004 * out, y, y + rows * CH, a0, a0 + mg, out)
		drum(k, "m.read", r + 0.004 * out, y, y + rows * CH, a1 - mg, a1, out)
	var per := 5 if r > 6.0 else (3 if r > 3.0 else 2)
	var left := a1 - mg if out > 0.0 else a0 + mg
	var c := 0
	while c < cols:
		var e := mini(cols, c + per)
		var a := left - out * rad_to_deg(c * CW / r)
		var b := left - out * rad_to_deg(e * CW / r)
		var na := S.pol(out, a)
		var nb := S.pol(out, b)
		var v0 := -rows_used * CH
		var v1 := v0 - rows * CH
		M.q4(k, key, [S.pol(r, a, y), S.pol(r, b, y), S.pol(r, b, y + rows * CH), S.pol(r, a, y + rows * CH)], [na, nb, nb, na], [V(c * CW, v0), V(e * CW, v0), V(e * CW, v1), V(c * CW, v1)])
		c = e
	_note({"round": true, "r": r, "y": y, "rows": rows, "cols": cols, "left": deg_to_rad(left), "out": out, "key": key})


## a bank on something flat: p its foot at the reader's left, `right` and `n` its two ways; w broad
static func bank_flat(k: Kit, key: String, p: Vector3, right: Vector3, n: Vector3, w: float, rows: int) -> void:
	var cols := int(floor(w / CW + 1e-4))
	var mg := (w - cols * CW) * 0.5
	var h := rows * CH
	var up := Vector3(0, h, 0)
	if mg > 0.002:
		for q: float in [0.0, w - mg]:
			k.quad("m.read", p + right * q + n * 0.004, p + right * (q + mg) + n * 0.004, p + right * (q + mg) + n * 0.004 + up, p + right * q + n * 0.004 + up, n)
	var a := p + right * mg
	var b := p + right * (w - mg)
	var v0 := -rows_used * CH
	M.q4(k, key, [a, b, b + up, a + up], [n, n, n, n], [V(0, v0), V(cols * CW, v0), V(cols * CW, v0 - h), V(0, v0 - h)])
	_note({"round": false, "p": k.xf * a, "right": (k.xf.basis * right).normalized(), "n": (k.xf.basis * n).normalized(), "y": (k.xf * a).y, "rows": rows, "cols": cols, "key": key})


static func _note(b: Dictionary) -> void:
	b["first"] = count
	b["v"] = rows_used
	banks.append(b)
	count += int(b["rows"]) * int(b["cols"])
	rows_used += 35 * ceili(float(b["rows"]) / 35.0)      # (a cabinet is seven rows: the next bank begins with a whole one)


## where the drawer in a column and a row of a bank is: the middle of its front, right, up and out of it
static func front_of(b: Dictionary, col: int, row: int) -> Transform3D:
	var y: float = float(b["y"]) + (row + 0.5) * CH
	if bool(b["round"]):
		var o: float = b["out"]
		var az: float = float(b["left"]) - o * (col + 0.5) * CW / float(b["r"])
		var n := Vector3(sin(az), 0, -cos(az)) * o
		return Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), Vector3(sin(az) * float(b["r"]), y, -cos(az) * float(b["r"])))
	var r: Vector3 = b["right"]
	var p: Vector3 = (b["p"] as Vector3) + r * (col + 0.5) * CW
	return Transform3D(Basis(r, Vector3.UP, b["n"]), Vector3(p.x, y, p.z))


## which drawer one looks at from o along d: [bank, column, row, how far], or nothing
static func aim(o: Vector3, d: Vector3, far: float) -> Array:
	var best: Array = []
	var near := far
	for i in banks.size():
		var b: Dictionary = banks[i]
		var t := -1.0
		var col := 0.0
		if bool(b["round"]):
			var r: float = b["r"]
			var qa := d.x * d.x + d.z * d.z
			var qb := o.x * d.x + o.z * d.z
			var qc := o.x * o.x + o.z * o.z - r * r
			var h := qb * qb - qa * qc
			if qa < 1e-6 or h < 0.0 or (qc < 0.0) == (float(b["out"]) > 0.0):
				continue
			t = (-qb - float(b["out"]) * sqrt(h)) / qa
			if t < 0.0 or t > near:
				continue
			var p := o + d * t
			var turn := wrapf(float(b["left"]) - atan2(p.x, -p.z), -0.001, TAU - 0.001) if float(b["out"]) > 0.0 else wrapf(atan2(p.x, -p.z) - float(b["left"]), -0.001, TAU - 0.001)
			col = turn * r / CW
		else:
			var n: Vector3 = b["n"]
			var f := d.dot(n)
			if f > -0.05:
				continue
			t = ((b["p"] as Vector3) - o).dot(n) / f
			if t < 0.0 or t > near:
				continue
			col = (o + d * t - (b["p"] as Vector3)).dot(b["right"]) / CW
		var row := (o.y + d.y * t - float(b["y"])) / CH
		if col < 0.0 or col >= float(b["cols"]) or row < 0.0 or row >= float(b["rows"]):
			continue
		near = t
		best = [i, int(col), int(row), t]
	return best


# ------------------------------------------------------------------ round things
## a piece of an upright cylinder about the hill's middle, seen from outside (out 1) or from inside (-1)
static func drum(k: Kit, key: String, r: float, y0: float, y1: float, a0: float, a1: float, out := 1.0, step := 5.0) -> void:
	var n := maxi(1, ceili((a1 - a0) / step))
	for j in n:
		var a := lerpf(a0, a1, float(j) / n)
		var b := lerpf(a0, a1, float(j + 1) / n)
		var na := S.pol(out, a)
		var nb := S.pol(out, b)
		var u0 := -out * deg_to_rad(a) * r
		var u1 := -out * deg_to_rad(b) * r
		M.q4(k, key, [S.pol(r, a, y0), S.pol(r, b, y0), S.pol(r, b, y1), S.pol(r, a, y1)], [na, nb, nb, na], [V(u0, -y0), V(u1, -y0), V(u1, -y1), V(u0, -y1)])


## a level ring, its boards laid the way one walks
static func deck(k: Kit, key: String, r0: float, r1: float, a0: float, a1: float, y: float, up := true, step := 5.0) -> void:
	var n := maxi(1, ceili((a1 - a0) / step))
	var rm := (r0 + r1) * 0.5
	var nn := Vector3.UP if up else Vector3.DOWN
	for j in n:
		var a := lerpf(a0, a1, float(j) / n)
		var b := lerpf(a0, a1, float(j + 1) / n)
		var u0 := deg_to_rad(a) * rm
		var u1 := deg_to_rad(b) * rm
		M.q4(k, key, [S.pol(r1, a, y), S.pol(r1, b, y), S.pol(r0, b, y), S.pol(r0, a, y)], [nn, nn, nn, nn], [V(u0, -r1), V(u1, -r1), V(u1, -r0), V(u0, -r0)])


## the same as something to stand on: from y0 to y1, solid
static func block(k: Kit, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, step := 10.0) -> void:
	var n := maxi(1, ceili((a1 - a0) / step))
	for j in n:
		var pts := PackedVector3Array()
		for a: float in [lerpf(a0, a1, float(j) / n), lerpf(a0, a1, float(j + 1) / n) + (0.05 if j < n - 1 or a1 - a0 > 359.9 else 0.0)]:      # (a hair over the next one, or one falls through the joint)
			for r: float in [r0, r1]:
				pts.append(S.pol(r, a, y0))
				pts.append(S.pol(r, a, y1))
		k.sol_hull(pts)


static func half(w: float, r: float) -> float:      # (what angle half a breadth takes, that far out)
	return rad_to_deg(asin(clampf(w / r, -1.0, 1.0)))


# ------------------------------------------------------------------ THE WAY IN: low, brown, one lamp. What has come up and is waiting for whoever asked stands along it
const WAY_O := Vector3(28.6, 0.0, -22.6)
const WAY_W := 1.6
const WAY_END := 17.2                  # the plane of the hall's wall: the way meets it at half a right angle
static func _way_xf() -> Transform3D:      # (local -z goes in; the origin is the joint with the Round)
	var s := sqrt(0.5)
	return Transform3D(Basis(Vector3(-s, 0, -s), Vector3.UP, Vector3(s, 0, -s)), WAY_O)


static func _way_t(x: float) -> float:      # how far in the wall stands, at x across
	return (WAY_O.x - WAY_END) / sqrt(0.5) - x


static func _way(k: Kit, m: RefCounted, z: Variant) -> void:
	k.push(_way_xf())
	var w := WAY_W
	var foot := PackedVector2Array([V(-w, 0), V(w, 0), V(w, -_way_t(w)), V(-w, -_way_t(-w))])
	k.flat("f.honey", foot, 0.0)
	k.sol_floor(PackedVector2Array([V(-w - 0.5, 0), V(w + 0.5, 0), V(w + 0.5, -_way_t(w) - 2.0), V(-w - 0.5, -_way_t(-w) - 2.0)]), 0.0, 0.5)
	# the end toward the wheel: a wall with an arch in it
	var joint := M.Flat.new(V(-w, -0.7), V(w, -0.7), V(0, -5))
	var op := {"s": w, "w": 3.0, "h": 4.2, "rise": 2.3}
	M.wall(k, "m.wall", joint, 0.7, 0.0, 4.7, [op], {"revkey": "m.lime", "sillkey": "m.hone"})
	# the joint with the Round: its wall is a ring and this one is straight, and at the jambs there are six centimetres between them. A rib of stone
	# goes round over the joint, and a threshold under it
	for q: Array in [[-0.034, 0.10, 0.072], [-0.056, -0.03, 0.040]]:
		M.band(k, "m.hone", joint, op, q[0], q[1], 0.70 - float(q[2]), 0.68 + float(q[2]))
		M.band(k, "m.hone", M.Flat.new(V(-w, q[2]), V(w, q[2]), V(0, 5)), op, q[0], q[1], 0.0, 0.02)
	k.bx("m.hone", -1.47, 0.0, -0.075, 1.47, 0.015, 0.075, 0.006, "b")
	# its sides, and its barrel, which ends on the slant
	var spring := 2.45
	var rise := 2.05
	for e: float in [-1.0, 1.0]:
		M.wall(k, "m.lime", M.Flat.new(V(e * w, 0), V(e * w, -_way_t(e * w)), V(0, -6)), 0.6, 0.0, spring, [])
		P.mould(k, "m.hone", M.Flat.new(V(e * w, -0.7), V(e * w, -_way_t(e * w)), V(0, -6)), 0.0, P.skirting(0.28, 0.05))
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
		M.q4(k, "m.brick", [Vector3(a * w, ya, 0), Vector3(a * w, ya, -ta), Vector3(b * w, yb, -tb), Vector3(b * w, yb, 0)], [na, na, nb, nb], [V(0, -acc), V(ta, -acc), V(tb, -acc - l), V(0, -acc - l)])
		acc += l
	for t: float in [2.4, 5.3, 8.2, 11.1]:
		M.rib(k, "m.lime", Vector3(0, spring, -t), Vector3.RIGHT, 2.86, rise - 0.17, 0.34, 0.20, {"feet": spring, "line": "m.terra"})
	# on the right hand what has come up, wrapped, each with its slip; on the left one waits, or hangs one's coat
	var seed_ := 3
	for t: float in [3.85, 6.75, 9.65]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(w - 0.02, 0, -t)))
		P.pecha_rack(k, 2.36, 2.05, {"d": 0.34, "cell": [0.46, 0.30], "seed": seed_, "gaps": 0.34, "key": "m.read"})
		k.pop()
		seed_ += 1
	for t: float in [3.85, 9.65]:
		k.put(P.bench(k, 2.2, "m.read", 0.36), k.at(Vector3(-w + 0.24, 0, -t), PI * 0.5))
		k.sol_box(-w, 0.0, -t - 1.1, -w + 0.44, 0.46, -t + 1.1)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-w, 0, -6.75)))
	k.bx("m.read", -1.05, 1.72, 0.0, 1.05, 1.83, 0.030, 0.006, "n")
	for j in 7:
		var x := -0.90 + 0.30 * j
		k.put(_peg(k), k.at(Vector3(x, 1.775, 0.030)))
		if j in [1, 2, 5]:
			k.put(_coat(k, ["c.maro", "c.grey", "c.saff"][j % 3]), k.at(Vector3(x, 1.76, 0.075), 0.05 * j))
	k.pop()
	k.put(P.lantern(k, 0.55, 0.20, 0.52), k.at(Vector3(0, spring + rise - 0.03, -6.75)))
	k.pop()
	z.omni(_way_xf() * Vector3(0, 2.75, -6.75), Color(1.0, 0.68, 0.38), 1.5, 9.0, {"att": 1.25, "fog": 0.7})
	# the hall's wall, and the door in it: one comes up to it on the slant
	var end := M.Flat.new(V(WAY_END, -13.46), V(WAY_END, -8.94), V(20, -13))
	var d := {"s": 2.86, "w": 2.4, "h": 3.4, "rise": 1.9}
	M.wall(k, "m.lime", end, WAY_END - 16.6, 0.0, 4.7, [d], {"revkey": "m.lime", "sillkey": "m.hone"})
	_gate(k, end, d, 0.62)
	k.flat("f.honey", R(16.6, -11.8, WAY_END, -9.4), 0.0)
	P.door(z, "cat.hall.door", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(16.6, 0, -10.6)), 2.4, 3.4, {"rise": 1.9, "back": 0.04, "name": "the Catalogue's door"})
	z.probe(_way_xf() * Vector3(0, 2.2, -8.0), Vector3(12.5, 4.8, 12.5), {"far": 18.0, "blend": 0.4, "box": false})


## a gate's bands, as they are all over the house: a white edge, a black field, a line of terracotta
static func _gate(k: Kit, run: M.Run, op: Dictionary, s := 1.0) -> void:
	M.band(k, "m.mold", run, op, 0.0, 0.10 * s, -0.10 * s, 0.0)
	M.band(k, "m.black", run, op, 0.10 * s, 0.44 * s, -0.030, 0.0)
	M.band(k, "m.terra", run, op, 0.44 * s, 0.53 * s, -0.075 * s, 0.0)


static func _peg(k: Kit) -> String:
	if not k.has_part("cat_peg"):
		var p := k.part("cat_peg", 18.0)
		p.tube("m.brassl", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.01, 0.06), Vector3(0, 0.03, 0.075)]), 0.007, 6, true)
		p.ball("m.brassl", Vector3(0, 0.034, 0.077), 0.012, 7)
	return "cat_peg"


## somebody's coat on a peg: a fold of heavy cloth, longer behind than in front
static func _coat(k: Kit, key: String) -> String:
	var nm := "cat_coat_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		var rows: Array = []
		for j in 11:
			var t := j / 10.0
			var row := PackedVector3Array()
			for c in 13:
				var a := PI * (c / 12.0)
				var w := lerpf(0.035, 0.19, pow(t, 0.55)) * (1.0 + 0.10 * sin(c * 1.9 + j * 0.3) * t)
				row.append(Vector3(-cos(a) * w, -0.02 - 1.02 * t - (0.05 * sin(a) if j == 10 else 0.0), sin(a) * w * (0.55 + 0.12 * sin(c * 2.3) * t) - 0.06))
			rows.append(row)
		P.cloth(p, key, rows)
	return nm


# ------------------------------------------------------------------ THE HALL
static func _floor(k: Kit, m: RefCounted, _z: Variant) -> void:
	# where people walk: round the hill, and from the ring to every door (in the world's own metres: the zone lies at -46, 132)
	var w := PackedVector4Array()
	for j in 25:
		var p := S.pol(14.85, 15.0 * j)
		w.append(Vector4(p.x - 46.0, p.z + 132.0, 1.0 if j == 24 else 0.0, 0.62))
	for q: Array in [[Vector2(15.6, -10.6), Vector2(12.0, -9.0)], [Vector2(-16.6, 0.0), Vector2(-14.6, 0.0)], [Vector2(0.0, 13.0), Vector2(0.0, 14.9)], [Vector2(15.2, -5.4), Vector2(13.6, -5.8)]]:
		for j in 2:
			w.append(Vector4((q[j] as Vector2).x - 46.0, (q[j] as Vector2).y + 132.0, float(j), 0.55))
	var n := w.size()
	w.resize(36)
	LsMats.variant(m, "f.shell", "f.catalogue", {"rough_mul": 0.75, "rough_add": 0.14, "worn": w, "worn_n": n, "worn_k": 0.75, "worn_to": Vector2(0.88, -0.16), "worn_rag": 0.6, "slab": Vector2(1.5, 1.0), "org": Vector2(-46.0, 132.0)})
	k.flat("f.catalogue", R(-X, ZN, X, ZS), 0.0)
	k.sol_floor(R(-X - 1.8, ZN - 0.8, X + 0.6, ZS + 0.8), 0.0, 0.6)
	# a line of brass round its foot: the hill has not moved
	deck(k, "m.brass", R0 + 0.10, R0 + 0.13, -180.0, 180.0, 0.003)


static func _walls(k: Kit, m: RefCounted, z: Variant) -> void:
	# the banks along the walls, each from the reader's left to right
	var f := PRESS_D
	_press(k, V(-X + f, ZN + f), V(X - f, ZN + f))
	_press(k, V(X - f, ZS - f), V(-X + f, ZS - f))
	_press(k, V(X - f, ZN + f), V(X - f, -12.2))
	_press(k, V(X - f, -9.0), V(X - f, -7.6))
	_press(k, V(X - f, -2.9), V(X - f, ZS - f))
	_press(k, V(-X + f, ZS - f), V(-X + f, 2.8))
	_press(k, V(-X + f, -2.8), V(-X + f, ZN + f))
	# over them ochre, and the sixteen signs: under which one begins to look
	var hall := Vector2.ZERO
	var run := {"n": M.Flat.new(V(-X, ZN), V(X, ZN), hall), "s": M.Flat.new(V(X, ZS), V(-X, ZS), hall), "e": M.Flat.new(V(X, ZN), V(X, ZS), hall), "w": M.Flat.new(V(-X, ZS), V(-X, ZN), hall)}
	var gaps := {"e": [Vector2(-12.2 - ZN, -9.0 - ZN)], "w": [Vector2(ZS - 2.8, ZS + 2.8)]}
	for q: String in run:
		P.strip(k, "m.saff", run[q], PRESS_H - 0.1, LOW, 0.002, gaps.get(q, []))
		P.mould(k, "m.terra", run[q], LOW - 0.06, P.rail(0.12, 0.06), gaps.get(q, []))
	var i := 0
	for q: Array in [["n", [4.2, 12.0, 20.0, 27.8]], ["e", [2.1, 15.8, 22.6, 29.4]], ["s", [4.2, 12.0, 20.0, 27.8]], ["w", [3.9, 10.7, 22.7, 29.5]]]:
		for s: float in q[1]:
			var r: M.Run = run[q[0]]
			k.push(Transform3D(Basis(Vector3.UP.cross(r.n(s)), Vector3.UP, r.n(s)).scaled(Vector3.ONE * 0.44), r.p(s, 3.30, -0.004)))
			k.put(P.sigil(k, i, "m.terra", true), k.at(Vector3.ZERO))
			k.pop()
			i += 1
	# the north and the south wall are flat; the other two begin straight and end in a wave, so that the roof has somewhere to stand at every point
	M.wall(k, "m.brick.wall", M.Flat.new(V(-X - 0.4, ZN), V(X + 0.4, ZN), hall), 0.5, LOW, SILL, [], {"solid": false})
	M.tympanum(k, "m.brick.wall", V(0, ZS), V(1, 0), V(0, -1), 32.6, SPRING, crown(1.0) - SPRING, LOW, [], {"solid": false})
	for j in 10:
		k.bx("m.brick.wall", -13.05 + 2.9 * j - 0.26, LOW + 0.05, ZN - 0.02, -13.05 + 2.9 * j + 0.26, SILL - 0.13, ZN + 0.16, 0.02, "nt")
	var sc := ShaderMaterial.new()
	sc.shader = load("res://longsong/shaders/ls_catalogue_script.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		sc.set_shader_parameter(q[0], m.call("tex", "ceramic.terracotta", q[1]))
	m.call("add", "m.cat_script", {"mat": sc, "gi": Color(0.27, 0.12, 0.07)})
	var F := Vector3.FORWARD
	M.q4(k, "m.cat_script", [Vector3(14.4, 3.92, ZS - 0.045), Vector3(-14.4, 3.92, ZS - 0.045), Vector3(-14.4, 8.42, ZS - 0.045), Vector3(14.4, 8.42, ZS - 0.045)], [F, F, F, F], [V(0, 0), V(28.8, 0), V(28.8, -4.5), V(0, -4.5)])
	for y: float in [3.80, 8.42]:
		k.bx("m.terra", -14.52, y, ZS - 0.11, 14.52, y + 0.12, ZS + 0.02, 0.02, "s")
	for x: float in [-14.52, 14.40]:
		k.bx("m.terra", x, 3.90, ZS - 0.11, x + 0.12, 8.44, ZS + 0.02, 0.02, "stb")
	for e: float in [-1.0, 1.0]:
		var cut := 2.78 if e < 0.0 else 0.0
		_leaning(k, e, ZN, ZS if cut == 0.0 else -cut, LOW, SPRING)
		if cut > 0.0:
			_leaning(k, e, cut, ZS, LOW, SPRING)
			_leaning(k, e, -cut, cut, 6.9, SPRING)
		# the line it ends in: a course of stone, and it swims
		var nz := 128
		for j in nz:
			var a := lerpf(ZN, ZS, float(j) / nz)
			var b := lerpf(ZN, ZS, float(j + 1) / nz)
			var xa := wave(a, SPRING) - 0.07
			var xb := wave(b, SPRING) - 0.07
			var na := Vector3(-e, 0, wave_z(a)).normalized()
			var nb := Vector3(-e, 0, wave_z(b)).normalized()
			M.q4(k, "m.hone", [Vector3(e * xa, SPRING - 0.02, a), Vector3(e * xb, SPRING - 0.02, b), Vector3(e * xb, SPRING + 0.13, b), Vector3(e * xa, SPRING + 0.13, a)], [na, nb, nb, na], [V(a * e, 0), V(b * e, 0), V(b * e, -0.15), V(a * e, -0.15)])
			k.quad("m.hone", Vector3(e * xa, SPRING - 0.02, a), Vector3(e * xb, SPRING - 0.02, b), Vector3(e * (xb + 0.12), SPRING - 0.02, b), Vector3(e * (xa + 0.12), SPRING - 0.02, a), Vector3.DOWN)
			k.quad("m.hone", Vector3(e * xa, SPRING + 0.13, a), Vector3(e * xb, SPRING + 0.13, b), Vector3(e * (xb + 0.2), SPRING + 0.13, b), Vector3(e * (xa + 0.2), SPRING + 0.13, a), Vector3.UP)
	# where one comes in: a block of plaster that stands before the banks, and breaks their line
	var way := M.Flat.new(V(X - 0.5, -12.2), V(X - 0.5, -9.0), hall)
	var dw := {"s": 1.6, "w": 2.4, "h": 3.4, "rise": 1.9}
	M.wall(k, "m.tuff.gate", way, 1.1, 0.0, 4.3, [dw], {"revkey": "m.lime", "sillkey": "m.hone", "cap": "m.hone"})
	_gate(k, way, dw, 0.62)
	# ... and the way to the readers, twice as high as it has to be
	var to := M.Flat.new(V(-X + 0.5, -2.8), V(-X + 0.5, 2.8), hall)
	var dr := {"s": 2.8, "w": 4.0, "h": 6.0, "rise": 3.5}
	M.wall(k, "m.tuff.gate", to, 1.3, 0.0, 7.0, [dr], {"revkey": "m.lime", "sillkey": "m.hone", "cap": "m.hone"})
	_gate(k, to, dr, 0.95)
	for q: Array in [[X - 0.5, X, -12.2, -9.0, 4.3], [-X + 0.5, -X, -2.8, 2.8, 7.0]]:
		for s in 2:
			var zz: float = q[2 + s]
			k.quad("m.tuff.gate", Vector3(q[0], 0, zz), Vector3(q[1], 0, zz), Vector3(q[1], q[4], zz), Vector3(q[0], q[4], zz), Vector3(0, 0, -1.0 + 2.0 * s))
	for q: Array in [[way, 4.3], [to, 7.0]]:
		P.mould(k, "m.terra", q[0], float(q[1]) - 0.20, P.cornice(0.20, 0.16))
	for zz: float in [-2.25, 2.25]:
		k.push(Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)).scaled(Vector3.ONE * 0.62), Vector3(-X + 0.496, 6.22, zz)))
		k.put(P.sigil(k, 11 if zz < 0.0 else 9, "m.terra", true), k.at(Vector3.ZERO))
		k.pop()
	for zz: float in [-11.75, -9.45]:
		k.put(P.jar(k, 0.17, 0.40), k.at(Vector3(X - 0.27, 4.30, zz), zz))


## a wall's bank of drawers from a to b (its front's foot, from the reader's left to right)
static func _press(k: Kit, a: Vector2, b: Vector2) -> void:
	var L := a.distance_to(b)
	var e := (b - a) / L
	var r := Vector3(e.x, 0, e.y)
	k.push(Transform3D(Basis(r, Vector3.UP, r.cross(Vector3.UP)), Vector3(a.x, 0, a.y)))
	var n := maxi(1, roundi(L / 2.25))
	var bw := L / n
	k.bx("m.beamd", 0.0, 0.0, -0.3, L, 0.13, -0.035, 0.0, "nbew")
	for i in n:
		bank_flat(k, "m.cat_draw", Vector3(bw * i + 0.065, 0.13, 0), Vector3.RIGHT, Vector3.BACK, bw - 0.13, 23)
	for i in n + 1:
		var x0 := maxf(0.0, bw * i - 0.065)
		var x1 := minf(L, bw * i + 0.065)
		k.bx("m.read", x0, 0.02, -0.04, x1, 2.90, 0.032, 0.007, "nb")
		if i > 0 and i < n:
			k.put(_plate(k), k.at(Vector3(bw * i, 1.60, 0.032)))
			k.put(_bracket(k), k.at(Vector3(bw * i, 2.80, 0.032)))
	k.bx("m.read", 0.0, 2.89, -PRESS_D, L, 2.94, 0.055, 0.006, "newb")
	k.quad("m.read", Vector3(0, 2.89, 0), Vector3(L, 2.89, 0), Vector3(L, 2.89, 0.055), Vector3(0, 2.89, 0.055), Vector3.DOWN)
	k.bx("m.read", 0.0, 2.94, -PRESS_D, L, PRESS_H, 0.10, 0.012, "newb")
	k.quad("m.read", Vector3(0, 2.94, 0.05), Vector3(L, 2.94, 0.05), Vector3(L, 2.94, 0.10), Vector3(0, 2.94, 0.10), Vector3.DOWN)
	k.bx("m.brass", 0.0, 2.985, 0.099, L, 2.997, 0.104, 0.0, "nbew")
	k.tube("m.brassl", PackedVector3Array([Vector3(0.06, 2.80, 0.115), Vector3(L - 0.06, 2.80, 0.115)]), 0.014, 7, true)
	k.sol_box(0.0, 0.0, -PRESS_D, L, PRESS_H, 0.02)
	k.pop()


## the brass a bank's sign is held in (part)
static func _plate(k: Kit) -> String:
	if not k.has_part("cat_plate"):
		var p := k.part("cat_plate", 22.0)
		p.bx("m.brassl", -0.042, -0.055, 0.0, 0.042, 0.055, 0.006, 0.002, "n")
		p.bx("m.parch", -0.034, -0.045, 0.006, 0.034, 0.045, 0.0068, 0.0, "n")
		p.bx("m.beam", -0.018, 0.004, 0.0068, 0.018, 0.012, 0.0074, 0.0, "n")
		p.bx("m.beam", -0.024, -0.012, 0.0068, 0.012, -0.005, 0.0074, 0.0, "n")
		p.lathe_z("m.terra", Vector3(0, 0.030, 0.0064), 0.008, 0.001, 10)
	return "cat_plate"


static func _bracket(k: Kit) -> String:
	if not k.has_part("cat_bracket"):
		var p := k.part("cat_bracket", 22.0)
		p.bx("m.brassl", -0.012, -0.05, 0.0, 0.012, 0.02, 0.008, 0.0, "n")
		p.bx("m.brassl", -0.008, -0.012, 0.0, 0.008, 0.004, 0.086, 0.0, "n")
	return "cat_bracket"


# ------------------------------------------------------------------ THE ROOF
## how far from the middle line a wave springs, at t between its ridge (0) and its end (1)
static func lean(t: float) -> float:
	return 16.3 - 0.9 * (0.5 - 0.5 * cos(TAU * t))


static func crown(t: float) -> float:
	return 13.0 + 0.8 * cos(PI * t)


## the walls under it: how far out they stand, at z and y
static func wave(zz: float, y: float) -> float:
	return lerpf(X, lean(fposmod((zz - ZN) / WAVE, 1.0)), clampf((y - LOW) / (SPRING - LOW), 0.0, 1.0))


static func wave_z(zz: float) -> float:
	return (wave(zz + 0.01, SPRING) - wave(zz - 0.01, SPRING)) / 0.02


static func _leaning(k: Kit, e: float, z0: float, z1: float, y0: float, y1: float) -> void:
	var nz := maxi(2, ceili((z1 - z0) / 0.32))
	var ny := maxi(1, ceili((y1 - y0) / 1.2))
	for j in nz:
		var a := lerpf(z0, z1, float(j) / nz)
		var b := lerpf(z0, z1, float(j + 1) / nz)
		for i in ny:
			var pt: Array = []
			var nn: Array = []
			var uv: Array = []
			for q: Array in [[a, i], [b, i], [b, i + 1], [a, i + 1]]:
				var zz: float = q[0]
				var y := lerpf(y0, y1, float(q[1]) / ny)
				var x := wave(zz, y)
				var wy := (lean(fposmod((zz - ZN) / WAVE, 1.0)) - X) / (SPRING - LOW)
				var wz := wave_z(zz) * clampf((y - LOW) / (SPRING - LOW), 0.0, 1.0)
				pt.append(Vector3(e * x, y, zz))
				nn.append(Vector3(-e, wy, wz).normalized())
				uv.append(V(e * zz, -y))
			M.q4(k, "m.brick.wall", pt, nn, uv)


static func shell(i: float, s: float, t: float, up := 0.0) -> Vector3:
	return Vector3(lean(t) * s, SPRING + (crown(t) - SPRING) * (1.0 - s * s) + up, ZN + WAVE * (i + t))


static func shell_n(s: float, t: float) -> Vector3:
	var d := 0.004
	var a := shell(0.0, s + d, t) - shell(0.0, s - d, t)
	var b := shell(0.0, s, t + d) - shell(0.0, s, t - d)
	var n := a.cross(b).normalized()
	return n if n.y < 0.0 else -n


static func _waves(k: Kit, _m: RefCounted, _z: Variant) -> void:
	var ns := 48
	var nt := 8
	var N: Array = []      # (all eight are one shape: its normals once)
	for j in nt + 1:
		var row: Array = []
		for c in ns + 1:
			row.append(shell_n(-1.0 + 2.0 * c / ns, float(j) / nt))
		N.append(row)
	for i in 8:
		for j in nt:
			for c in ns:
				var pt: Array = []
				var nn: Array = []
				var uv: Array = []
				for q: Array in [[c, j], [c + 1, j], [c + 1, j + 1], [c, j + 1]]:
					var s: float = -1.0 + 2.0 * float(q[0]) / ns
					var t: float = float(q[1]) / nt
					pt.append(shell(i, s, t))
					nn.append(N[q[1]][q[0]])
					uv.append(V(s * 18.2, WAVE * (i + t)))
				M.q4(k, "m.brick.shell", pt, nn, uv)
		for j in 3:      # its back, which nobody sees: the sun does
			for c in 16:
				var pt: Array = []
				var nn: Array = []
				for q: Array in [[c, j], [c + 1, j], [c + 1, j + 1], [c, j + 1]]:
					pt.append(shell(i, -1.0 + 2.0 * float(q[0]) / 16.0, float(q[1]) / 3.0, THICK))
					nn.append(-shell_n(-1.0 + 2.0 * float(q[0]) / 16.0, float(q[1]) / 3.0))
				M.q4(k, "m.wall", pt, nn, [V(0, 0), V(2, 0), V(2, 2), V(0, 2)])
		for c in ns:      # and its edge: one brick thick, thirty-two metres wide
			var s0 := -1.0 + 2.0 * c / ns
			var s1 := -1.0 + 2.0 * (c + 1) / ns
			k.quad("m.brick.wall", shell(i, s0, 1.0), shell(i, s1, 1.0), shell(i, s1, 1.0, THICK), shell(i, s0, 1.0, THICK), Vector3.BACK)
			k.quad("m.wall", shell(i, s0, 0.0), shell(i, s1, 0.0), shell(i, s1, 0.0, THICK), shell(i, s0, 0.0, THICK), Vector3.FORWARD)
	if not k.has_part("cat_mull"):
		var p := k.part("cat_mull", 0.0)
		p.bx("m.beam", -0.020, 0.0, 0.0, 0.020, 1.0, 0.06, 0.0, "ntb")
		k.shadeless("cat_mull")
	for i in range(1, 8):
		var zz := ZN + WAVE * i
		var lo := func(x: float) -> float: return SPRING + (crown(1.0) - SPRING) * (1.0 - x * x / (16.3 * 16.3)) + THICK
		var hi := func(x: float) -> float: return SPRING + (crown(0.0) - SPRING) * (1.0 - x * x / (16.3 * 16.3))
		_crescent(k, zz + 0.015, 15.45, lo, hi)
		for j in 31:
			var x := -15.0 + j
			var y0: float = lo.call(x)
			var y1: float = hi.call(x)
			if y1 - y0 > 0.12:
				k.put("cat_mull", Transform3D(Basis.IDENTITY.scaled(Vector3(1, y1 - y0, 1)), Vector3(x, y0, zz + 0.012)))
	# the north window: all the end of the first wave, over a sill of stone. Ten piers of brick stand in it, on edge
	var hi0 := func(x: float) -> float: return SPRING + (crown(0.0) - SPRING) * (1.0 - x * x / (16.3 * 16.3))
	_crescent(k, ZN - 0.44, 15.98, func(_x: float) -> float: return SILL, hi0)
	k.bx("m.hone", -16.3, SILL - 0.14, ZN - 0.46, 16.3, SILL, ZN + 0.10, 0.02, "new")
	for c in ns:      # the wave goes on over it, as far as the glass
		var s0 := -1.0 + 2.0 * c / ns
		var s1 := -1.0 + 2.0 * (c + 1) / ns
		var a := shell(0.0, s0, 0.0)
		var b := shell(0.0, s1, 0.0)
		var back := Vector3(0, 0, -0.46)
		M.q4(k, "m.brick.shell", [a, b, b + back, a + back], [N[0][c], N[0][c + 1], N[0][c + 1], N[0][c]], [V(s0 * 18.2, 0), V(s1 * 18.2, 0), V(s1 * 18.2, 0.46), V(s0 * 18.2, 0.46)])
	for j in 10:
		var x := -13.05 + 2.9 * j
		k.bx("m.brick.wall", x - 0.12, SILL, ZN - 0.43, x + 0.12, float(hi0.call(x)) + 0.12, ZN - 0.02, 0.0, "ntb")
	for j in 32:
		var x := -13.05 - 1.9333 + 0.96667 * j
		if (j + 1) % 3 != 0 and float(hi0.call(x)) > SILL + 0.2 and absf(x) < 15.9:
			k.put("cat_mull", Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, float(hi0.call(x)) - SILL, 1)), Vector3(x, SILL, ZN - 0.43)))
	for y: float in [SILL + 1.72, SILL + 3.44]:
		var hx := 16.3 * sqrt(maxf(0.0, 1.0 - (y - SPRING) / (crown(0.0) - SPRING)))
		k.bx("m.beam", -hx, y - 0.025, ZN - 0.43, hx, y + 0.025, ZN - 0.36, 0.0, "new")


## glass between two curves over x (its foot, its head), in the plane z: and the wood it stands in
static func _crescent(k: Kit, zz: float, hw: float, lo: Callable, hi: Callable) -> void:
	var n := 44
	var B := Vector3.BACK
	for j in n:
		var a := lerpf(-hw, hw, float(j) / n)
		var b := lerpf(-hw, hw, float(j + 1) / n)
		var a0: float = lo.call(a)
		var b0: float = lo.call(b)
		var a1 := maxf(a0, hi.call(a))
		var b1 := maxf(b0, hi.call(b))
		M.q4(k, "p.sky", [Vector3(a, a0, zz), Vector3(b, b0, zz), Vector3(b, b1, zz), Vector3(a, a1, zz)], [B, B, B, B], [V(a, -a0), V(b, -b0), V(b, -b1), V(a, -a1)])
		for q: Array in [[a0, b0, 0.055, 1.0], [a1, b1, -0.055, -1.0]]:
			var ya: float = q[0]
			var yb: float = q[1]
			var h: float = q[2]
			M.q4(k, "m.beam", [Vector3(a, minf(ya, ya + h), zz + 0.05), Vector3(b, minf(yb, yb + h), zz + 0.05), Vector3(b, maxf(yb, yb + h), zz + 0.05), Vector3(a, maxf(ya, ya + h), zz + 0.05)], [B, B, B, B], [V(a, 0), V(b, 0), V(b, -0.055), V(a, -0.055)])
			k.quad("m.beam", Vector3(a, ya + h, zz + 0.05), Vector3(b, yb + h, zz + 0.05), Vector3(b, yb + h, zz), Vector3(a, ya + h, zz), Vector3(0, q[3], 0))
			if h > 0.0:      # (the lower one hangs over the brick's edge: whoever stands under it sees that from below)
				k.quad("m.beam", Vector3(a, ya, zz + 0.05), Vector3(b, yb, zz + 0.05), Vector3(b, yb, zz - 0.02), Vector3(a, ya, zz - 0.02), Vector3.DOWN)


# ------------------------------------------------------------------ THE HILL
const STAIRS := [45.0, 135.0, 225.0, 315.0]
const POST := 0.20                     # beside every stair each riser ends in a post, and on the post is a lamp

static func _hill(k: Kit, m: RefCounted, z: Variant) -> void:
	m.call("add", "g.cat_step", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.56, 0.24), "energy": 2.4, "tile": 0.7, "rim": 0.6, "flick": 1.0, "lit": 1.0})
	(z.host as Node).call("with_day", "g.cat_step", "energy", 0.05, 2.4)
	for j in 8:
		var r := R0 - WALK * j
		var y := RISE * j
		var q := half(STAIR, r)
		var p := half(STAIR + POST, r)
		var h := half(SLOT + 0.06, r)
		var bays: Array = []
		for s in 4:
			var a: float = 45.0 + 90.0 * s
			if s == 1 and j < 3:
				bays.append([a + p, 180.0 - h])
				bays.append([180.0 + h, a + 90.0 - p])
			else:
				bays.append([a + p, a + 90.0 - p])
		for b: Array in bays:
			drum(k, "m.beamd", r - 0.020, y, y + 0.03, b[0], b[1])
			bank_arc(k, "m.cat_draw", r, y + 0.03, 7, b[0], b[1])
		for a: float in STAIRS:
			for e: float in [-1.0, 1.0]:
				drum(k, "m.read", r + 0.030, y, y + 0.87, minf(a + e * q, a + e * p), maxf(a + e * q, a + e * p))
				k.quad("m.read", S.pol(r - 0.02, a + e * p, y), S.pol(r + 0.03, a + e * p, y), S.pol(r + 0.03, a + e * p, y + 0.87), S.pol(r - 0.02, a + e * p, y + 0.87), S.pol(1.0, a + 90.0) * e)
				k.put(_step_lamp(k), S.turn(a + e * half(STAIR + POST * 0.5, r)) * Transform3D(Basis.IDENTITY, Vector3(0, y + 0.60, -r - 0.030)))
		# the walk over it: waxed boards, a line of brass along the edge
		var open := j < 2
		var c := half(SLOT + 0.10, r - WALK) if open else 0.0
		var a0 := -180.0 + c
		var a1 := 180.0 - c
		var yy := y + RISE
		var inner := r - WALK if j < 7 else 3.28
		deck(k, "f.waxed", inner - 0.01, r + 0.034, a0, a1, yy)
		drum(k, "m.brass", r + 0.034, yy - 0.012, yy, a0, a1)
		drum(k, "m.read", r + 0.032, yy - 0.032, yy - 0.012, a0, a1)
		deck(k, "m.beamd", r - 0.02, r + 0.032, a0, a1, yy - 0.032, false)
		if j == 2:      # (over the way in there is only a lid)
			block(k, inner - 0.05, r, -180.0 + h, 180.0 - h, y, yy)
			block(k, inner - 0.05, r, 180.0 - h, 180.0 + h, yy - 0.28, yy)
		else:
			block(k, inner - 0.05 if j < 7 else HEART + 0.05, r, a0 if open else -180.0, a1 if open else 180.0, y, yy)
	_stairs(k)
	_slot(k, z)


static func _step_lamp(k: Kit) -> String:      # (on what faces outward: the frame looks along -z)
	if not k.has_part("cat_steplamp"):
		var p := k.part("cat_steplamp", 0.0)
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		p.bx("m.brassl", -0.030, -0.09, 0.0, 0.030, 0.06, 0.006, 0.002, "n")
		p.tube("m.brassl", PackedVector3Array([Vector3(0, -0.05, 0.004), Vector3(0, -0.055, 0.045), Vector3(0, -0.02, 0.060)]), 0.006, 6)
		p.push(p.at(Vector3(0, -0.02, 0.060)))
		p.lathe("m.brassl", PackedVector2Array([V(0.0, -0.006), V(0.030, 0.0), V(0.034, 0.008), V(0.030, 0.012)]), 12)
		p.lathe("g.cat_step", PackedVector2Array([V(0.026, 0.010), V(0.031, 0.05), V(0.024, 0.095), V(0.0, 0.105)]), 12)
		p.pop()
		p.pop()
		k.shadeless("cat_steplamp")
	return "cat_steplamp"


## A STAIR, one of four (part): forty steps of eighteen centimetres straight up the side. Every fifth lies level with a walk, and the first one of each five goes round
## its own corner, so that whoever walks round the hill steps up one, over, and down again
static func _stairs(k: Kit) -> void:
	var p := k.part("cat_stair", 0.0)
	for j in 8:
		var o := R0 + WALK - WALK * j
		var y := RISE * j
		for i in range(1, 5):
			var r0 := o - 0.25 * i
			var top := y + 0.18 * i
			p.bx("m.read", -STAIR, y, -r0, STAIR, top - 0.04, -r0 + 0.26, 0.0, "bst")
			p.bx("f.waxed", -STAIR - 0.018, top - 0.04, -r0 - 0.024, STAIR + 0.018, top, -r0 + 0.25, 0.006, "s")
			p.bx("m.brass", -STAIR + 0.10, top - 0.026, -r0 - 0.0262, STAIR - 0.10, top - 0.014, -r0 - 0.022, 0.0, "stb")
		p.bx("m.read", -STAIR - 0.04, y + 0.70, -(o - WALK) - 0.002, STAIR + 0.04, y + RISE - 0.03, -(o - WALK) + 0.05, 0.0, "ewstb")
		p.bx("m.brass", -STAIR + 0.10, y + RISE - 0.026, -(o - WALK) - 0.0362, STAIR - 0.10, y + RISE - 0.014, -(o - WALK) - 0.032, 0.0, "stb")
		for e: float in [-1.0, 1.0]:
			var x0 := minf(e * STAIR, e * (STAIR + 0.30))
			var x1 := maxf(e * STAIR, e * (STAIR + 0.30))
			p.bx("m.read", x0, y, -o + 0.25, x1, y + 0.14, -o + 1.02, 0.0, "bt")
			p.bx("f.waxed", x0 - 0.018, y + 0.14, -o + 0.226, x1 + 0.018, y + 0.18, -o + 1.04, 0.006, "")
	for a: float in STAIRS:
		k.push(S.turn(a))
		k.put("cat_stair", Transform3D.IDENTITY)
		var ramp := PackedVector3Array()
		for x: float in [-STAIR, STAIR]:
			for q: Vector2 in [V(14.125, 0.0), V(4.125, TOP), V(4.125, 0.0)]:
				ramp.append(Vector3(x, q.y, -q.x))
		k.sol_hull(ramp)
		for j in 8:      # (and a slope at either side of it, for whoever goes round: as high as the first two steps)
			var o := R0 + WALK - WALK * j
			var y := RISE * j
			for e: float in [-1.0, 1.0]:
				var x := e * STAIR
				var far := e * (STAIR + 0.55)
				k.sol_hull(PackedVector3Array([Vector3(x, y - 0.01, -o + 0.125), Vector3(x, y + 0.36, -o + 0.625), Vector3(x, y - 0.01, -o + 0.80), Vector3(x, y + 0.36, -o + 0.80), Vector3(far, y - 0.01, -o + 0.125), Vector3(far, y - 0.01, -o + 0.80)]))
		k.pop()


## THE WAY IN, from the south: two walks are cut, the third is its roof
static func _slot(k: Kit, z: Variant) -> void:
	var r1 := R0 - WALK
	var r2 := R0 - 2.0 * WALK
	for e: float in [-1.0, 1.0]:
		var n := Vector3(-e, 0, 0)
		var right := Vector3.UP.cross(n)
		var x := e * SLOT
		for q: Array in [[r1, R0 - 0.012, 0.03, 7, RISE], [r2, r1, 0.04, 14, 2.0 * RISE]]:
			var a: float = q[0]
			var b: float = q[1]
			var left := Vector3(x, q[2], b if right.z < 0.0 else a)
			k.quad("m.beamd", Vector3(x + e * 0.004, 0, a), Vector3(x + e * 0.004, 0, b), Vector3(x + e * 0.004, q[4], b), Vector3(x + e * 0.004, q[4], a), n)
			bank_flat(k, "m.cat_draw", left, right, n, b - a, q[3])
			k.bx("m.read", minf(x - e * 0.012, x + e * 0.17), float(q[4]) - 0.045, a - 0.02, maxf(x - e * 0.012, x + e * 0.17), float(q[4]) + 0.006, b + (0.045 if b > 12.5 else 0.0), 0.006)
			k.sol_box(minf(x, x + e * 0.3), 0.0, a, maxf(x, x + e * 0.3), q[4], b)
		for q: Array in [[R0, 0.0, RISE], [r1, 0.0, 2.0 * RISE], [r2, 0.0, 3.0 * RISE]]:
			k.bx("m.read", minf(x - e * 0.012, x + e * 0.12), q[1], float(q[0]) - 0.09, maxf(x - e * 0.012, x + e * 0.12), float(q[2]) - 0.032, float(q[0]) + 0.024, 0.006, "b")
		# inside, as far as the room in the middle
		var end := sqrt(HEART * HEART - SLOT * SLOT)
		k.quad("m.beamd", Vector3(x + e * 0.004, 0, end), Vector3(x + e * 0.004, 0, r2), Vector3(x + e * 0.004, 2.42, r2), Vector3(x + e * 0.004, 2.42, end), n)
		bank_flat(k, "m.cat_old", Vector3(x, 0.12, r2 if right.z < 0.0 else end), right, n, r2 - end, 18)
		k.bx("m.read", minf(x - e * 0.02, x), 2.29, end, maxf(x - e * 0.02, x), 2.40, r2, 0.0, "tns")
		k.bx("m.read", minf(x - e * 0.012, x), 0.0, end, maxf(x - e * 0.012, x), 0.10, r2, 0.0, "bns")
		k.sol_box(minf(x, x + e * 0.3), 0.0, end - 0.05, maxf(x, x + e * 0.3), 2.42, r2)
		# the rail where the second walk is cut
		var xr := e * (SLOT + 0.09)
		for zz: float in [r2 + 0.06, r1 - 0.05]:
			k.tube("m.brass", PackedVector3Array([Vector3(xr, 2.0 * RISE, zz), Vector3(xr, 2.0 * RISE + 0.98, zz)]), 0.014, 8)
			k.ball("m.brass", Vector3(xr, 2.0 * RISE + 1.0, zz), 0.024, 10)
		for y: float in [0.94, 0.50]:
			k.tube("m.brass" if y > 0.9 else "m.brassl", PackedVector3Array([Vector3(xr, 2.0 * RISE + y, r2 + 0.06), Vector3(xr, 2.0 * RISE + y, r1 - 0.05)]), 0.016 if y > 0.9 else 0.006, 8)
		k.sol_box(xr - 0.02, 2.0 * RISE, r2, xr + 0.02, 2.0 * RISE + 1.0, r1)
	# its lid: beams, boards, and over the mouth a board with the glass on it
	k.quad("m.plank", Vector3(-SLOT, 2.40, 2.0), Vector3(SLOT, 2.40, 2.0), Vector3(SLOT, 2.40, r2), Vector3(-SLOT, 2.40, r2), Vector3.DOWN)
	for j in 6:
		k.bx("m.beam", -SLOT, 2.31, 3.2 + 1.35 * j, SLOT, 2.41, 3.32 + 1.35 * j, 0.008, "ewt")
	k.bx("m.carv", -SLOT - 0.08, 2.36, r2 - 0.03, SLOT + 0.08, 2.68, r2 + 0.028, 0.008, "nt")
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.24), Vector3(0, 2.52, r2 + 0.028)))
	k.put(P.sigil(k, 6, "m.giltm", false), k.at(Vector3.ZERO))
	k.pop()
	# ... and the rail over it, on the third walk
	for x: float in [-SLOT - 0.09, 0.0, SLOT + 0.09]:
		k.tube("m.brass", PackedVector3Array([Vector3(x, 3.0 * RISE, r2 - 0.05), Vector3(x, 3.0 * RISE + 0.98, r2 - 0.05)]), 0.014, 8)
		k.ball("m.brass", Vector3(x, 3.0 * RISE + 1.0, r2 - 0.05), 0.024, 10)
	for y: float in [0.94, 0.50]:
		k.tube("m.brass" if y > 0.9 else "m.brassl", PackedVector3Array([Vector3(-SLOT - 0.09, 3.0 * RISE + y, r2 - 0.05), Vector3(SLOT + 0.09, 3.0 * RISE + y, r2 - 0.05)]), 0.016 if y > 0.9 else 0.006, 8)
	k.sol_box(-SLOT - 0.10, 3.0 * RISE, r2 - 0.07, SLOT + 0.10, 3.0 * RISE + 1.0, r2 - 0.03)
	# how many there are: a plate, screwed on over six of them
	k.push(S.turn(172.9, 0.54))
	k.bx("m.brass", -0.17, -0.10, -R0 - 0.012, 0.17, 0.10, -R0 + 0.01, 0.003, "s")
	for q: Array in [[0.030, 0.052, 6, 5], [-0.038, 0.030, 9, 3], [-0.074, 0.018, 13, 8]]:      # [its foot, how high, letters, seed]
		var h: float = q[1]
		var w := h * 0.62
		for j: int in q[2]:
			var x: float = (j - (int(q[2]) - 1) * 0.5) * h * 0.78
			var a := (j * 7 + int(q[3])) % 5
			for b: Array in [[-0.5, 0.88, 0.5, 1.0], [-0.06 + 0.4 * (a % 3 - 1), 0.0, 0.06 + 0.4 * (a % 3 - 1), 0.9], [-0.46, 0.16 * a + 0.05, 0.40, 0.16 * a + 0.16]]:
				k.bx("m.black", x + float(b[0]) * w, float(q[0]) + float(b[1]) * h, -R0 - 0.0128, x + float(b[2]) * w, float(q[0]) + float(b[3]) * h, -R0 - 0.011, 0.0, "s")
	for x: float in [-0.155, 0.155]:
		for y: float in [-0.085, 0.085]:
			k.ball("m.brassl", Vector3(x, y, -R0 - 0.012), 0.005, 8, 0.6)
	k.pop()
	# and somebody who means to be back
	var st := S.pol(13.62, 59.6)
	k.put(P.stool(k), k.at(st, 0.5))
	k.sol_cyl(st, 0.19, 0.45)
	k.put(_bowl(k), k.at(st + Vector3(0.03, 0.452, -0.02), 0.9))
	k.push(k.at(st + Vector3(0.03, 0.452, -0.02)))
	k.lathe("m.parch", PackedVector2Array([V(0.0, 0.0395), V(0.030, 0.0385), V(0.0445, 0.040)]), 16)
	k.pop()


static func _bowl(k: Kit) -> String:
	if not k.has_part("cat_bowl"):
		Wares.draw("bowl", k.part("cat_bowl", 24.0))
	return "cat_bowl"


# ------------------------------------------------------------------ THE TOP
const LAMP_Y := 9.30                   # the foot of its lamp
static func _top(k: Kit, m: RefCounted, z: Variant) -> void:
	# two steps to the dais
	for q: Array in [[3.30, TOP, TOP + 0.15, 3.0], [3.0, TOP + 0.15, DAIS, 0.86]]:
		drum(k, "m.read", float(q[0]) - 0.02, q[1], float(q[2]) - 0.03, -180.0, 180.0)
		drum(k, "m.brass", q[0], float(q[2]) - 0.012, q[2], -180.0, 180.0)
		drum(k, "m.read", float(q[0]) - 0.002, float(q[2]) - 0.03, float(q[2]) - 0.012, -180.0, 180.0)
		deck(k, "f.waxed", q[3], q[0], -180.0, 180.0, q[2], true, 7.5)
	k.sol_cyl(Vector3(0, TOP - 0.25, 0), 3.28, 0.40)
	k.sol_cyl(Vector3(0, TOP, 0), 2.98, DAIS - TOP)
	# the eye: a wheel laid flat, glazed, and what stands on its hub
	k.lathe("m.brass", PackedVector2Array([V(0.69, DAIS - 0.10), V(0.69, DAIS + 0.035), V(0.69, DAIS + 0.035), V(0.73, DAIS + 0.055), V(0.84, DAIS + 0.055), V(0.88, DAIS + 0.03), V(0.88, DAIS)]), 48)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, DAIS - 0.02, 0)))
	P.wheel(k, 0.74, {"key": "m.brass", "d": 0.05, "rim": 0.09, "both": true, "glass": false, "lobes": false, "hubr": 0.20})
	k.pop()
	k.flat("glass", S.ring(0.70, 0.0, 348.75, 31), DAIS + 0.012)
	k.lathe("m.brass", PackedVector2Array([V(0.0, DAIS + 0.02), V(0.115, DAIS + 0.02), V(0.115, DAIS + 0.05), V(0.05, DAIS + 0.09), V(0.030, DAIS + 0.16), V(0.022, DAIS + 0.50), V(0.034, DAIS + 0.56), V(0.022, DAIS + 0.62), V(0.018, LAMP_Y - 0.10), V(0.05, LAMP_Y - 0.06), V(0.0, LAMP_Y - 0.04)]), 16)
	var prof := PackedVector2Array()
	var h := 1.30
	for j in 21:
		var q := 2.0 * j / 20.0 - 1.0
		prof.append(V(0.50 * (0.36 + 0.64 * q * q), LAMP_Y + h * j / 20.0))
	LsMats.variant(m, "p.oil", "p.cat_top", {"energy": 1.25, "ribs": 0.065})
	k.lathe("p.cat_top", prof, 40)
	for y: float in [LAMP_Y, LAMP_Y + h]:
		k.lathe("m.brassl", PackedVector2Array([V(0.47, y - 0.02), V(0.52, y - 0.02), V(0.53, y), V(0.52, y + 0.02), V(0.47, y + 0.02)]), 40)
	k.lathe("m.brassl", PackedVector2Array([V(0.175, LAMP_Y + h * 0.5 - 0.02), V(0.20, LAMP_Y + h * 0.5), V(0.175, LAMP_Y + h * 0.5 + 0.02)]), 32)
	for j in 8:
		var a := 45.0 * j
		k.tube("m.brassl", PackedVector3Array([S.pol(0.51, a, LAMP_Y), S.pol(0.51, a, LAMP_Y + h)]), 0.006, 5)
		k.tube("m.brassl", PackedVector3Array([S.pol(0.02, a, LAMP_Y - 0.02), S.pol(0.50, a, LAMP_Y)]), 0.006, 5)
	# the desk: a ring, with a gap where the Archivist goes in and out
	var g0 := 225.0 + 16.0
	var g1 := 225.0 + 344.0
	bank_arc(k, "m.cat_draw", 2.24, DAIS + 0.05, 8, g0, g1)
	drum(k, "m.beamd", 2.22, DAIS, DAIS + 0.05, g0, g1)
	for q: Array in [[2.00, 2.42, DAIS + 1.02, DAIS + 1.075], [1.54, 2.04, DAIS + 0.71, DAIS + 0.76]]:
		deck(k, "m.desk", q[0], q[1], g0, g1, q[3], true, 7.5)
		deck(k, "m.desk", q[0], q[1], g0, g1, q[2], false, 7.5)
		drum(k, "m.desk", q[1], q[2], q[3], g0, g1, 1.0)
		drum(k, "m.desk", q[0], q[2], q[3], g0, g1, -1.0)
	drum(k, "m.brass", 2.424, DAIS + 1.04, DAIS + 1.055, g0, g1)
	drum(k, "m.beamd", 2.02, DAIS, DAIS + 0.71, g0, g1, -1.0)
	drum(k, "m.read", 2.02, DAIS + 0.76, DAIS + 1.02, g0, g1, -1.0)
	for a: float in [g0, g1]:
		var t := S.pol(1.0, a + 90.0) * (-1.0 if a == g0 else 1.0)
		k.face("m.read", PackedVector3Array([S.pol(1.54, a, DAIS), S.pol(2.26, a, DAIS), S.pol(2.26, a, DAIS + 1.02), S.pol(2.02, a, DAIS + 1.02), S.pol(2.02, a, DAIS + 0.76), S.pol(1.54, a, DAIS + 0.76)]), t)
		for q: Array in [[2.00, 2.42, DAIS + 1.02, DAIS + 1.075]]:
			k.quad("m.read", S.pol(q[0], a, q[2]), S.pol(q[1], a, q[2]), S.pol(q[1], a, q[3]), S.pol(q[0], a, q[3]), t)
	block(k, 1.54, 2.42, g0, g1, DAIS, DAIS + 1.075, 15.0)
	var at: Array = places()[3]["at"]
	P.seats(k, P.chair(k, "m.read", "c.saff"), at, 0.2, 0.47)
	# what is on it
	var c := DAIS + 1.075
	k.push(Transform3D(Basis(Vector3.UP, 0.0), S.pol(2.20, 66.0, c)))
	P.bell(k, 0.055, 0.085, "m.brass2")
	k.pop()
	var b := k.part("cat_cards", 22.0)      # (a box with a day's cards in it, on edge)
	b.bx("m.read", -0.20, 0.0, -0.075, 0.20, 0.012, 0.075, 0.002)
	for x: float in [-0.195, 0.195]:
		b.bx("m.read", x - 0.006, 0.0, -0.075, x + 0.006, 0.09, 0.075, 0.002)
	for zz: float in [-0.072, 0.072]:
		b.bx("m.read", -0.20, 0.0, zz - 0.005, 0.20, 0.06, zz + 0.005, 0.002)
	for j in 30:
		b.push(Transform3D(Basis(Vector3.BACK, 0.10 - 0.18 * float(j % 7) / 7.0), Vector3(-0.17 + 0.0113 * j, 0.012, 0)))
		b.bx("m.parch", -0.0012, 0.0, -0.062, 0.0012, 0.088 + 0.010 * float((j * 5) % 3), 0.062, 0.0)
		b.pop()
	for q: Array in [[20.0, 1.80, DAIS + 0.76, 0.35], [72.0, 1.78, DAIS + 0.76, -1.1], [118.0, 2.20, c, -2.0], [330.0, 2.20, c, 0.5]]:
		k.put("cat_cards", Transform3D(Basis(Vector3.UP, q[3]), S.pol(q[1], q[0], q[2])))
	k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, P.face(45.0)), S.pol(1.80, 45.0, DAIS + 0.76)))
	k.put(P.desk_lamp(k), Transform3D(Basis.IDENTITY, S.pol(1.86, 28.0, DAIS + 0.76)))


# ------------------------------------------------------------------ THE ROOM IN THE MIDDLE
static func _heart(k: Kit, _m: RefCounted, _z: Variant) -> void:
	var o := half(SLOT + 0.05, HEART)
	k.flat("m.white", S.ring(HEART + 0.02, 0.0, 352.5, 47), 0.006)
	deck(k, "m.brass", 2.06, 2.10, -180.0, 180.0, 0.009)
	M.wall(k, "m.beamd", M.Bow.new(Vector2.ZERO, HEART + 0.02, -180.0 + o, 180.0 - o, true), 0.25, 0.0, 6.0, [])
	M.wall(k, "m.beamd", M.Bow.new(Vector2.ZERO, HEART + 0.02, 180.0 - o, 180.0 + o, true), 0.25, 2.40, 6.0, [], {"foot": "m.read"})
	bank_arc(k, "m.cat_old", HEART, 0.12, 19, -180.0 + o, 180.0 - o, -1.0)
	bank_arc(k, "m.cat_old", HEART, 2.46, 30, -180.0, 180.0, -1.0)
	drum(k, "m.read", HEART - 0.012, 0.0, 0.12, -180.0 + o, 180.0 - o, -1.0)
	drum(k, "m.read", HEART - 0.03, 2.40, 2.46, -180.0, 180.0, -1.0)
	k.lathe("m.brass", PackedVector2Array([V(HEART - 0.034, 2.42), V(HEART - 0.042, 2.43), V(HEART - 0.034, 2.44)]), 48, 0.0, TAU, true)
	drum(k, "m.read", HEART - 0.05, 6.06, 6.20, -180.0, 180.0, -1.0)
	deck(k, "m.read", HEART - 0.05, HEART + 0.02, -180.0, 180.0, 6.06, false)
	k.lathe("m.brass2", PackedVector2Array([V(HEART - 0.10, 5.82), V(HEART - 0.118, 5.835), V(HEART - 0.10, 5.85), V(HEART - 0.085, 5.835), V(HEART - 0.10, 5.82)]), 48, 0.0, TAU, true)
	# over it the boards lean in to the glass
	k.lathe("m.plank", PackedVector2Array([V(HEART - 0.02, 6.18), V(1.60, 6.68), V(0.72, DAIS - 0.08)]), 48, 0.0, TAU, true)
	for j in 16:
		var a := 22.5 * j + 11.25
		k.tube("m.beam", PackedVector3Array([S.pol(HEART - 0.03, a, 6.16), S.pol(1.585, a, 6.66), S.pol(0.72, a, DAIS - 0.10)]), 0.040, 6)
	# whoever sits here sits on this
	k.put(P.stool(k, "m.read"), k.at(Vector3(-1.25, 0.006, -0.75)))
	k.sol_cyl(Vector3(-1.25, 0, -0.75), 0.18, 0.46)
	# one night's fees, and they are all the same: two hundred and eleven slips on a cord, over a peg of their own
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0, -HEART + 0.03)))
	k.bx("m.read", -0.21, 1.02, 0.0, 0.21, 1.06, 0.30, 0.006, "n")
	k.bx("m.read", -0.21, 0.98, 0.0, 0.21, 1.02, 0.03, 0.0, "nt")
	for e: float in [-1.0, 1.0]:
		k.bx("m.read", e * 0.17 - 0.012, 0.80, 0.0, e * 0.17 + 0.012, 1.02, 0.18, 0.004, "nt")
	k.pop()
	var sl := k.part("cat_slips", 0.0)
	for j in 74:      # (as a fan that has been squared by hand: three to a sheet)
		var a := 0.10 * sin(j * 2.1) + 0.05 * sin(j * 0.37)
		sl.push(Transform3D(Basis(Vector3.UP, a), Vector3(0.004 * sin(j * 1.3), 0.0018 * j, 0.004 * cos(j * 1.7))))
		sl.bx("m.parch" if j % 5 else "c.white", -0.062, 0.0, -0.092, 0.062, 0.0015, 0.092, 0.0)
		sl.pop()
	sl.tube("c.maro", PackedVector3Array([Vector3(0, -0.002, -0.075), Vector3(0, 0.137, -0.075), Vector3(0.05, 0.145, -0.03), Vector3(0.09, 0.02, 0.10), Vector3(0.11, 0.004, 0.15)]), 0.004, 5)
	k.put("cat_slips", k.at(Vector3(0, 1.061, -HEART + 0.17)))


# ------------------------------------------------------------------ THE KEEPERS' DOOR: from the hall a front of wood in the line of the banks: a hatch with a grille, and a low door
const HATCH := -6.2
static func _keepers(k: Kit, m: RefCounted, z: Variant) -> void:
	var f := X - PRESS_D
	var toward := Vector2.ZERO
	var run := M.Flat.new(V(f, -7.6), V(f, -2.9), toward)
	var hatch := {"s": HATCH + 7.6, "w": 1.7, "y": 1.06, "h": 1.34, "head": "flat", "shut": true}
	var door := {"s": 3.6, "w": 1.1, "h": 2.3, "head": "flat"}
	M.wall(k, "m.read", run, 0.52, 0.0, PRESS_H, [hatch, door], {"revkey": "m.read", "sillkey": "m.read", "cap": "m.read", "back": true})
	M.wall(k, "m.limes", M.Flat.new(V(17.6, -7.4), V(17.6, -1.0), V(23, -4)), 1.52, 0.0, 3.4, [{"s": HATCH + 7.4, "w": 2.2, "h": 2.45, "head": "flat"}, {"s": 3.4, "w": 1.1, "h": 2.3, "head": "flat"}], {"revkey": "m.read", "sillkey": "f.waxed"})
	k.quad("m.read", Vector3(16.081, 0, HATCH - 1.1), Vector3(16.081, 0, HATCH + 1.1), Vector3(16.081, 1.06, HATCH + 1.1), Vector3(16.081, 1.06, HATCH - 1.1), Vector3.RIGHT)
	for e: float in [-1.0, 1.0]:
		k.quad("m.read", Vector3(16.081, 1.06, HATCH + e * 0.85), Vector3(16.081, 1.06, HATCH + e * 1.1), Vector3(16.081, 2.45, HATCH + e * 1.1), Vector3(16.081, 2.45, HATCH + e * 0.85), Vector3.RIGHT)
	# its frame: everything here is joiner's work
	var frame := Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(f, 0, -7.6))
	k.push(frame)
	for x: float in [0.0, 2.65, 4.7]:
		k.bx("m.read", maxf(0.0, x - 0.11), 0.02, 0.0, minf(4.7, x + 0.11), 2.89, 0.045, 0.010, "nb")
	k.bx("m.read", 0.0, 2.80, 0.0, 4.7, 2.94, 0.07, 0.008, "newb")
	k.bx("m.read", 0.0, 2.94, 0.0, 4.7, PRESS_H, 0.12, 0.012, "new")
	k.bx("m.brass", 0.0, 2.985, 0.119, 4.7, 2.997, 0.124, 0.0, "nbew")
	k.bx("m.carv", 0.11, 2.44, 0.0, 2.54, 2.80, 0.028, 0.0, "nbt")
	k.bx("m.carv", 2.76, 2.36, 0.0, 4.59, 2.80, 0.028, 0.0, "nbt")
	for x: float in [0.55 - 0.09, 2.25 + 0.0]:
		k.bx("m.read", x, 1.06, 0.0, x + 0.09, 2.44, 0.035, 0.006, "n")
	k.bx("m.read", 0.46, 2.40, 0.0, 2.34, 2.49, 0.040, 0.006, "n")
	k.bx("m.kund", 0.20, 0.16, 0.0, 2.45, 0.90, 0.012, 0.0, "n")      # (under the hatch the one painted panel of the hall: whoever waits looks at it)
	for q: Array in [[0.14, 0.10, 2.51, 0.16], [0.14, 0.90, 2.51, 0.96]]:
		k.bx("m.read", q[0], q[1], 0.0, q[2], q[3], 0.030, 0.006, "n")
	k.push(k.at(Vector3(2.65, 1.98, 0.045)))
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.19), Vector3.ZERO))
	k.put(P.sigil(k, 15, "m.giltm", false), k.at(Vector3.ZERO))
	k.pop()
	k.pop()
	# the board everything goes over, and the bars it goes under
	k.bx("m.read", 0.30, 1.03, -0.50, 2.50, 1.09, 0.34, 0.012)
	k.bx("m.brass", 0.32, 1.052, 0.339, 2.48, 1.068, 0.344, 0.0, "nbt")
	k.sol_box(0.30, 0.0, 0.0, 2.50, 1.09, 0.32)
	for x: float in [0.44, 1.40, 2.36]:
		k.push(k.at(Vector3(x, 0.0, 0.0)))
		k.bx("m.read", -0.045, 0.72, 0.03, 0.045, 1.03, 0.10, 0.008, "nt")
		k.bx("m.read", -0.045, 0.90, 0.10, 0.045, 1.03, 0.24, 0.008, "nt")
		k.pop()
	for j in 16:
		var x := 0.60 + 0.10667 * j
		k.tube("m.brass", PackedVector3Array([Vector3(x, 1.44, -0.30), Vector3(x, 2.40, -0.30)]), 0.0085, 7)
	for y: float in [1.44, 1.92]:
		k.bx("m.brass", 0.55, y - 0.012, -0.312, 2.25, y + 0.012, -0.288, 0.003, "ew")
	k.sol_box(0.55, 1.44, -0.32, 2.25, 2.4, -0.28)
	k.pop()
	P.door(z, "cat.keepers", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(16.8, 0, -4.0)), 1.1, 2.3, {"one": true, "back": 0.0, "key": "m.read", "ring": 3, "name": "the Keepers' Door",
		"no": ["One does not go down", "The book comes up. It is slower, and one meets it rested."], "knock": "Knock at the Keepers' Door"})
	# on the board: the ledger, the box the slips come from, a bell, and what is asked for by three people at once
	var y := 1.09
	k.put(P.open_book(k), k.at(Vector3(f - 0.13, y, -5.62), -PI * 0.5))
	k.push(k.at(Vector3(f - 0.10, y, -6.05), 0.2))
	k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.036, 0.02), V(0.030, 0.055), V(0.020, 0.062), V(0.020, 0.062), V(0.016, 0.05), V(0.0, 0.05)]), 14)
	k.pop()
	k.push(k.at(Vector3(f - 0.14, y, -6.66)))
	P.bell(k, 0.05, 0.075, "m.brass2")
	k.pop()
	for j in 3:
		k.put(P.pecha(k, 0.20, 0.09, ["c.saff", "c.maro", "c.grey"][j], 0.46), k.at(Vector3(16.32 - 0.02 * j, y + 0.052 + 0.098 * j, -6.95 + 0.08 * j), PI * 0.5 + 0.12 * j))
	# how to ask: four signs, for those who do not read this script yet
	k.push(frame * Transform3D(Basis.IDENTITY, Vector3(2.65, 1.40, 0.046)))
	k.bx("m.read", -0.095, -0.30, 0.0, 0.095, 0.30, 0.016, 0.004, "n")
	k.bx("m.parch", -0.078, -0.28, 0.016, 0.078, 0.28, 0.0175, 0.0, "n")
	for j in 3:
		k.push(k.at(Vector3(0, 0.19 - 0.185 * j, 0.0175)))
		k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.115), Vector3.ZERO))
		k.put(P.sigil(k, [3, 2, 11][j], "m.black", false), k.at(Vector3.ZERO))
		k.pop()
		k.pop()
	k.pop()


# ------------------------------------------------------------------ THE LONG READING HALL
static func boat(zz: float) -> float:
	return KEEL * (1.0 - zz * zz / (BOAT * BOAT))


static func _reading(k: Kit, m: RefCounted, z: Variant) -> void:
	LsMats.variant(m, "f.woodl", "f.readers", {"gain": 0.74, "calm": 0.35, "rough_mul": 0.62, "rough_add": 0.05})
	k.flat("f.readers", R(RX0, -3.0, RX1, 3.0), 0.0)
	for e: float in [-1.0, 1.0]:
		k.flat("m.hone", R(RX0, minf(e * 3.0, e * 3.36), RX1, maxf(e * 3.0, e * 3.36)), 0.0)
		k.flat("f.readers", R(RX0, minf(e * 3.36, e * BOAT), RX1, maxf(e * 3.36, e * BOAT)), 0.0)
	k.sol_floor(R(RX0 - 0.6, -BOAT, RX1 + 1.0, BOAT), 0.0, 0.6)
	# the hull: nine frames, twelve stringers, and boards that were limed once a year for as long as somebody was light enough for the ladder
	var girth := 0.0
	for j in 60:
		var a := -1.0 + 2.0 * j / 60.0
		var b := -1.0 + 2.0 * (j + 1) / 60.0
		var pa := V(a * BOAT, boat(a * BOAT))
		var pb := V(b * BOAT, boat(b * BOAT))
		var na := -Vector3(0, 1.0, 2.0 * KEEL * a / BOAT).normalized()
		var nb := -Vector3(0, 1.0, 2.0 * KEEL * b / BOAT).normalized()
		var g1 := girth + pa.distance_to(pb)
		for i in 8:
			var x0 := RX0 + 3.3 * i
			var x1 := x0 + 3.3
			M.q4(k, "m.hull", [Vector3(x0, pa.y, pa.x), Vector3(x1, pa.y, pa.x), Vector3(x1, pb.y, pb.x), Vector3(x0, pb.y, pb.x)], [na, na, nb, nb], [V(girth, x0), V(girth, x1), V(g1, x1), V(g1, x0)])
		girth = g1
	for i in 9:
		var x := RX0 + 3.3 * i
		M.rib(k, "m.beam", Vector3(clampf(x, RX0 + 0.12, RX1 - 0.12), 0, 0), Vector3(0, 0, 1), 32.0, KEEL - 0.36, 0.26, 0.44, {"n": 52, "solid": false})
		for e: float in [-1.0, 1.0]:      # (its feet stand out between the books)
			for q: Array in [[0.0, 1.2, 15.98, 15.10], [1.2, 2.4, 15.10, 14.18]]:
				var foot := PackedVector3Array()
				for w: float in [-0.13, 0.13]:
					var xx := clampf(x, RX0 + 0.12, RX1 - 0.12) + w
					foot.append_array([Vector3(xx, q[0], e * float(q[2])), Vector3(xx, q[1], e * float(q[3])), Vector3(xx, q[0], e * 16.3), Vector3(xx, q[1], e * 16.3)])
				k.sol_hull(foot)
	for zz: float in [-14.9, -13.1, -11.0, -8.5, -5.6, -2.0, 2.0, 5.6, 8.5, 11.0, 13.1, 14.9]:
		var sl := atan2(-2.0 * KEEL * zz / (BOAT * BOAT), 1.0)
		k.push(Transform3D(Basis(Vector3.RIGHT, -sl), Vector3(0, boat(zz), zz)))
		k.bx("m.beam", RX0, -0.17, -0.055, RX1, 0.03, 0.055, 0.0, "tew")
		k.pop()
	# (its sides, for whoever would walk into them; and its back, for the sun)
	for e: float in [-1.0, 1.0]:
		k.sol_hull(PackedVector3Array([Vector3(RX0, 0, e * 15.9), Vector3(RX1, 0, e * 15.9), Vector3(RX0, 2.4, e * 14.7), Vector3(RX1, 2.4, e * 14.7), Vector3(RX0, 2.4, e * 17.0), Vector3(RX1, 2.4, e * 17.0), Vector3(RX0, 0, e * 17.0), Vector3(RX1, 0, e * 17.0)]))
	for j in 18:
		var a := -1.0 + 2.0 * j / 18.0
		var b := -1.0 + 2.0 * (j + 1) / 18.0
		var za := a * (BOAT + 0.35)
		var zb := b * (BOAT + 0.35)
		var ya := (KEEL + 0.35) * (1.0 - a * a)
		var yb := (KEEL + 0.35) * (1.0 - b * b)
		k.quad("m.wall", Vector3(RX0 - 1.3, ya, za), Vector3(RX1 + 0.9, ya, za), Vector3(RX1 + 0.9, yb, zb), Vector3(RX0 - 1.3, yb, zb), Vector3(0, zb - za, -(yb - ya)).normalized())
	# its east end, with the way to the hill in it
	var ops := [{"s": BOAT, "w": 4.0, "h": 6.0, "rise": 3.5}]
	M.tympanum(k, "m.limeg", V(RX1, 0), V(0, 1), V(-30, 0), 2.0 * BOAT, 0.0, KEEL, 0.0, ops, {"t": 0.8, "revkey": "m.lime", "sillkey": "m.hone"})
	_gate(k, M.Flat.new(V(RX1, -BOAT), V(RX1, BOAT), V(-30, 0)), ops[0], 0.95)
	_evenings(k)
	_west(k, m, z)
	# books, as high as the hull lets them stand
	for i in 8:
		for e: float in [-1.0, 1.0]:
			k.push(k.at(Vector3(RX0 + 3.3 * (i + 0.5), 0, e * 15.56), 0.0 if e < 0.0 else PI))
			P.bookcase(k, 2.86, 1.26, {"d": 0.34, "seed": i * 2 + int(e > 0.0), "books": "m.books" if (i + int(e > 0.0)) % 3 else "m.booksb"})
			k.pop()
	# the twelve desks
	var at: Array = places()[0]["at"]
	var tab := P.table(k, 7.0, 1.04, {"key": "m.read"})
	var RN := RandomNumberGenerator.new()
	RN.seed = 811
	for x: float in _tables_x():
		for e: float in [-1.0, 1.0]:
			k.put(tab, k.at(Vector3(x, 0, e * 6.4), PI * 0.5))
			k.sol_box(x - 0.52, 0.0, e * 6.4 - 3.5, x + 0.52, 0.78, e * 6.4 + 3.5)
			k.bx("m.read", x - 0.07, 0.76, e * 6.4 - 3.3, x + 0.07, 0.815, e * 6.4 + 3.3, 0.008, "b")
			for j in 4:
				k.put(P.desk_lamp(k), k.at(Vector3(x, 0.815, e * 6.4 + 1.4 * (j - 1.5)), j * 1.1))
	P.seats(k, P.chair(k, "m.read", "c.maro"), at, 0.26, 1.04)
	for q: Array in at:      # what lies before those who will be back
		var h := RN.randf()
		var s := 1.0 if float(q[3]) < 180.0 else -1.0
		var xf := k.at(Vector3(float(q[0]) + s * 0.60, 0.76, float(q[2]) + RN.randf_range(-0.05, 0.05)), P.face(q[3]) + RN.randf_range(-0.06, 0.06))
		if h < 0.24:
			k.put(P.open_leaves(k), xf)
		elif h < 0.44:
			k.put(P.open_book(k), xf)
		elif h < 0.56:
			for i in RN.randi_range(1, 3):
				k.put(P.pecha(k, 0.18, 0.09, P.WRAPS[RN.randi() % 8], 0.46), k.at(Vector3(float(q[0]) + s * 0.62 - 0.23, 0.76 + 0.05 + 0.10 * i, float(q[2]) + 0.30), PI * 0.5 + RN.randf_range(-0.1, 0.1) + PI))
	# by the door: tea, and meal to stir into it
	var v: Array = stores()[0]["p"]
	k.push(k.at(Vector3(v[0], 0, v[2])))
	k.lathe("m.hone", PackedVector2Array([V(0.0, 0.0), V(0.50, 0.0), V(0.50, 0.26), V(0.50, 0.26), V(0.46, 0.30), V(0.0, 0.30)]), 28)
	k.lathe("m.mantra", PackedVector2Array([V(0.40, 0.30), V(0.43, 0.42), V(0.43, 0.92), V(0.43, 0.92), V(0.445, 0.95), V(0.40, 1.00), V(0.22, 1.10), V(0.10, 1.13), V(0.10, 1.13), V(0.10, 1.19), V(0.05, 1.23), V(0.0, 1.24)]), 36)
	for y: float in [0.44, 0.90]:
		k.lathe("m.brassl", PackedVector2Array([V(0.43, y - 0.015), V(0.442, y), V(0.43, y + 0.015)]), 32)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(-0.42, 0.52, 0), Vector3(-0.56, 0.52, 0), Vector3(-0.56, 0.45, 0)]), 0.03, 4), 0.014, 8, true)
	k.sol_cyl(Vector3.ZERO, 0.5, 1.2)
	k.pop()
	var w: Array = stores()[1]["p"]
	for j in 2:
		k.put(P.chest(k, 1.15, 0.58, 0.62, "m.timb"), k.at(Vector3(-17.92, 0, float(w[2]) - 0.65 + 1.3 * j), -PI * 0.5))
		k.sol_box(-18.22, 0.0, float(w[2]) - 1.24 + 1.3 * j, -17.6, 0.62, float(w[2]) - 0.06 + 1.3 * j)
	k.push(k.at(Vector3(-17.62, 1.12, 5.35), -PI * 0.5))
	k.bx("m.read", -0.9, 0.0, 0.0, 0.9, 0.035, 0.26, 0.006, "n")
	_bowl(k)
	for j in 11:
		for i in ([3, 2, 4, 1, 3, 3, 2, 4, 2, 1, 3][j]):
			k.put("cat_bowl", k.at(Vector3(-0.78 + 0.156 * j, 0.035 + 0.020 * i, 0.13), j * 1.7 + i))
	k.pop()
	# on the other side what one goes in: felt, and glasses for those whose arms have become too short
	k.push(k.at(Vector3(-17.62, 0, -5.4), -PI * 0.5))
	for y: float in [0.10, 0.44]:
		k.bx("m.read", -1.2, y, 0.0, 1.2, y + 0.03, 0.40, 0.005, "n")
	for x: float in [-1.2, 1.17]:
		k.bx("m.read", x, 0.0, 0.0, x + 0.03, 0.78, 0.40, 0.005, "n")
	k.bx("m.read", -1.24, 0.78, 0.0, 1.24, 0.82, 0.43, 0.008, "n")
	for r in 2:
		for j in 9:
			if (j * 7 + r * 3) % 5:
				for e: float in [-1.0, 1.0]:
					k.put(P.overshoe(k), k.at(Vector3(-1.02 + 0.255 * j + e * 0.055, 0.13 + 0.34 * r, 0.21), 0.05 * e))
	k.pop()
	k.sol_box(-18.05, 0.0, -6.65, -17.6, 0.82, -4.15)
	# at the far end, before the window: three hours of quiet, standing
	k.push(k.at(Vector3(-41.0, 0, 0)))
	k.lathe("m.hone", PackedVector2Array([V(0.0, 0.0), V(0.46, 0.0), V(0.46, 0.10), V(0.46, 0.10), V(0.34, 0.16), V(0.30, 0.24), V(0.28, 0.60), V(0.34, 0.70), V(0.40, 0.74), V(0.40, 0.80), V(0.40, 0.80), V(0.0, 0.80)]), 32)
	k.sol_cyl(Vector3.ZERO, 0.46, 1.6)
	k.pop()


## THE WEST END: a wall a metre and more thick, and in it one window, round, eight metres across
## THE EAST WALL IS A CALENDAR: the way the middle of the wheel's light takes over it in the day's last hour, a brass line for every fourth evening, and a level one where the day ends
static func _evenings(k: Kit) -> void:
	var phi := deg_to_rad(-62.0)
	var far := RX1 - RX0
	var x := RX1 - 0.004
	var clear := func(p: Vector3) -> bool: return absf(p.z) > 2.62 and p.y > 0.34 and p.y < boat(p.z) - 0.55
	for j in range(-7, 8):
		var dec := asin(sin(deg_to_rad(23.0)) * sin(deg_to_rad(180.25 + 360.0 / 365.0 * 4.0 * j)))
		var last := acos(clampf(-tan(phi) * tan(dec), -1.0, 1.0))
		var run := PackedVector3Array()
		for i in 49:
			var h := lerpf(last - 0.62, last, i / 48.0)
			var d := Vector3(-cos(dec) * sin(h), sin(phi) * sin(dec) + cos(phi) * cos(dec) * cos(h), -(cos(phi) * sin(dec) - sin(phi) * cos(dec) * cos(h)))
			var p := Vector3(x, SUN_Y, 0) - Vector3(0, d.y, d.z) * (far / -d.x)
			if clear.call(p):
				run.append(p)
		if run.size() > 1:
			k.tube("m.brass", run, 0.013 if j == 0 else 0.008, 5, true)
			var e := run[run.size() - 1]
			if absf(e.y - SUN_Y) < 0.02:
				k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(RX1, e.y, e.z)))
				k.lathe_z("m.brass", Vector3(0, 0, 0), 0.055 if j % 2 == 0 else 0.032, 0.014, 16, false)
				k.pop()
	for e: float in [-1.0, 1.0]:
		k.tube("m.brass", PackedVector3Array([Vector3(x, SUN_Y, e * 2.62), Vector3(x, SUN_Y, e * 11.0)]), 0.008, 5, true)


static func _west(k: Kit, m: RefCounted, z: Variant) -> void:
	var rf := SUN_R + 0.34
	for face in 2:
		var x := RX0 if face == 0 else RX0 - 1.3
		var n := Vector3.RIGHT if face == 0 else Vector3.LEFT
		var r := rf if face == 0 else SUN_R
		var cuts: Array = []
		for j in 11:
			cuts.append(lerpf(-BOAT, -r, j / 10.0))
			cuts.append(lerpf(r, BOAT, j / 10.0))
		for j in range(1, 48):
			cuts.append(-cos(PI * j / 48.0) * r)
		cuts.sort()
		var top := func(q: float) -> float: return boat(q) + (0.0 if face == 0 else 0.35)
		for j in cuts.size() - 1:
			var a: float = cuts[j]
			var b: float = cuts[j + 1]
			if b - a < 1e-4:
				continue
			var ha := sqrt(maxf(0.0, r * r - a * a))
			var hb := sqrt(maxf(0.0, r * r - b * b))
			var bits: Array = [[0.0, 0.0, top.call(a), top.call(b)]] if absf((a + b) * 0.5) > r else [[0.0, 0.0, SUN_Y - ha, SUN_Y - hb], [SUN_Y + ha, SUN_Y + hb, top.call(a), top.call(b)]]
			for q: Array in bits:
				M.q4(k, "m.limeg" if face == 0 else "m.wall", [Vector3(x, q[0], a), Vector3(x, q[1], b), Vector3(x, q[3], b), Vector3(x, q[2], a)], [n, n, n, n], [V(-a, -float(q[0])), V(-b, -float(q[1])), V(-b, -float(q[3])), V(-a, -float(q[2]))])
	k.sol_box(RX0 - 1.3, 0.0, -BOAT, RX0, 3.0, BOAT)
	# its reveal, and the bands round it (turned shapes: their axis goes west)
	k.push(Transform3D(Basis(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1)), Vector3(RX0, SUN_Y, 0)))
	k.lathe("m.lime", PackedVector2Array([V(rf, 0.0), V(SUN_R, 0.62), V(SUN_R, 0.62), V(SUN_R, 1.3)]), 96, 0.0, TAU, true)
	k.lathe("m.mold", PackedVector2Array([V(rf - 0.02, 0.0), V(rf - 0.02, -0.10), V(rf - 0.02, -0.10), V(rf + 0.12, -0.10), V(rf + 0.12, -0.10), V(rf + 0.12, 0.0)]), 96)
	k.lathe("m.black", PackedVector2Array([V(rf + 0.12, -0.030), V(rf + 0.52, -0.030)]), 96)
	k.lathe("m.terra", PackedVector2Array([V(rf + 0.52, 0.0), V(rf + 0.52, -0.075), V(rf + 0.52, -0.075), V(rf + 0.62, -0.075), V(rf + 0.62, -0.075), V(rf + 0.62, 0.0)]), 96)
	k.pop()
	# the wheel
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(RX0 - 0.80, SUN_Y, 0)))
	P.wheel(k, SUN_R + 0.02, {"key": "m.beam", "d": 0.24, "rim": 0.36, "both": true, "glasskey": "m.gilt", "hubr": 0.19, "lobes": false})
	k.pop()
	# and the valley behind it
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_catalogue_west.gdshader")
	m.call("add", "p.cat_west", {"mat": s, "cast": false, "lit": 1.0, "gi": Color(0.5, 0.52, 0.55)})
	var xg := RX0 - 1.12
	var n := 64
	var bf: Variant = k.buf("p.cat_west")
	var base: int = bf.v.size()
	for j in n + 1:
		var a := TAU * (j - 1) / n
		var q := Vector2.ZERO if j == 0 else V(cos(a), sin(a)) * (SUN_R + 0.01)
		bf.v.append(k.xf * Vector3(xg, SUN_Y + q.y, q.x))
		bf.n.append(Vector3.RIGHT)
		bf.t.append_array(PackedFloat32Array([0.0, 0.0, -1.0, 1.0]))
		bf.u.append(V(-q.x, -q.y))
	for j in n:
		bf.i.append_array(PackedInt32Array([base, base + 1 + j, base + 1 + (j + 1) % n]))
	var host: Node = z.host
	var was := {"t": 0.0}
	var show := func(dt: float) -> void:
		was["t"] = float(was["t"]) - dt
		if float(was["t"]) > 0.0:
			return
		was["t"] = 0.3
		s.set_shader_parameter("sun_dir", host.get("sun_dir"))
		s.set_shader_parameter("sun_col", host.get("sun_col"))
		s.set_shader_parameter("sun_k", host.get("sun_k"))
		s.set_shader_parameter("day", host.get("day_now"))
	show.call(1.0)
	z.tick(show)
	# a seat under it, of stone, with the best light in the house after three
	k.sb("m.hone", RX0, 0.0, -3.2, RX0 + 0.52, 0.44, 3.2, 0.02, "wb")
	for j in 5:
		k.put(P.cushion(k, ["c.maro", "c.saff", "c.maro", "c.grey", "c.maro"][j]), k.at(Vector3(RX0 + 0.27, 0.44, -2.5 + 1.25 * j), PI * 0.5 + 0.03 * (j - 2)) * Transform3D(Basis.from_scale(Vector3(0.9, 1.0, 0.68)), Vector3.ZERO))
	for e: float in [-1.0, 1.0]:      # an atlas either side of it: too large for anybody's desk
		k.push(k.at(Vector3(-42.7, 0, e * 6.2), PI * 0.5 - e * 0.35))
		k.bx("m.read", -0.62, 0.0, -0.30, 0.62, 0.08, 0.30, 0.012)
		k.bx("m.read", -0.50, 0.08, -0.05, 0.50, 0.92, 0.05, 0.010, "tb")
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.98, 0)))
		k.bx("m.read", -0.74, -0.03, -0.42, 0.74, 0.0, 0.42, 0.008)
		k.bx("m.read", -0.74, 0.0, 0.40, 0.74, 0.045, 0.43, 0.006, "b")
		k.push(Transform3D(Basis.from_scale(Vector3(3.0, 2.0, 2.45)), Vector3(0, 0, 0.0)))
		k.put(P.open_book(k), k.at(Vector3.ZERO))
		k.pop()
		k.pop()
		k.sol_box(-0.7, 0.0, -0.4, 0.7, 1.2, 0.4)
		k.pop()


# ------------------------------------------------------------------ BEHIND IT: the lift the books come up in, the lamps one goes down with, and the way down
static func _keep(k: Kit, m: RefCounted, z: Variant) -> void:
	var x0 := 17.6
	var x1 := 29.0
	var z0 := -7.4
	var z1 := -1.0
	k.flat("f.waxed", PackedVector2Array([V(x0, z0), V(26.688, z0), V(x1, -6.539), V(x1, z1), V(x0, z1)]), 0.0)
	k.flat("f.waxed", R(16.08, HATCH - 1.1, x0, HATCH + 1.1), 0.0)
	k.sol_floor(PackedVector2Array([V(16.0, z0 - 0.4), V(26.68, z0 - 0.4), V(26.93, -7.73), V(29.03, -6.33), V(29.5, -6.0), V(29.5, z1 + 0.5), V(16.0, z1 + 0.5)]), 0.0, 0.5)
	var c := V(23, -4)
	M.wall(k, "m.limes", M.Flat.new(V(x0, z0), V(26.69, z0), c), 0.5, 0.0, 3.4, [])
	M.wall(k, "m.limes", M.Flat.new(V(x1, -6.54), V(x1, z1), c), 0.5, 0.0, 3.4, [])
	M.wall(k, "m.limes", M.Flat.new(V(x0, z1), V(x1, z1), c), 0.5, 0.0, 3.4, [])
	var slant := M.Flat.new(V(26.688, -7.40), V(29.0, -6.539), c)      # (across the corner: what is over the mouth of the steps)
	var mouth := {"s": slant.L * 0.5, "w": slant.L - 0.05, "h": 2.80, "rise": 1.25}
	M.wall(k, "m.limes", slant, 0.24, 0.0, 3.4, [mouth], {"revkey": "m.chis", "sillkey": "m.chis", "back": true})
	M.band(k, "m.chis", slant, mouth, 0.0, 0.17, -0.035, 0.0, false, 0.0)
	k.quad("m.plank", Vector3(x0, 3.4, z0 - 0.0), Vector3(x1, 3.4, z0 - 0.0), Vector3(x1, 3.4, z1), Vector3(x0, 3.4, z1), Vector3.DOWN)
	k.bx("m.beam", x0, 3.02, -4.36, x1, 3.26, -4.10, 0.015, "ewt")
	for j in 9:
		var x := x0 + 0.62 + 1.27 * j
		k.bx("m.beam", x - 0.08, 3.22, z0, x + 0.08, 3.41, z1, 0.010, "nst")
	for q: Array in [[V(x0, z0), V(26.69, z0)], [V(x1, -6.54), V(x1, z1)], [V(x1, z1), V(x0, z1)]]:
		P.mould(k, "m.read", M.Flat.new(q[0], q[1], c), 0.0, P.skirting(0.20, 0.03))
	# the lift: a cupboard that has no floor
	k.push(k.at(Vector3(x1, 0, -3.1), -PI * 0.5))
	k.bx("m.read", -0.62, 0.0, 0.0, 0.62, 0.80, 0.78, 0.010, "nb")
	k.bx("m.read", -0.62, 1.86, 0.0, 0.62, 3.22, 0.78, 0.010, "nt")
	for e: float in [-1.0, 1.0]:
		k.bx("m.read", minf(e * 0.62, e * 0.54), 0.80, 0.0, maxf(e * 0.62, e * 0.54), 1.86, 0.78, 0.006, "ntb")
	k.quad("m.black", Vector3(-0.54, 0.80, 0.02), Vector3(0.54, 0.80, 0.02), Vector3(0.54, 1.86, 0.02), Vector3(-0.54, 1.86, 0.02), Vector3.BACK)
	k.bx("m.read", -0.50, 0.96, 0.06, 0.50, 0.99, 0.70, 0.005)
	for e: float in [-1.0, 1.0]:
		k.tube("m.rope", PackedVector3Array([Vector3(e * 0.44, 0.82, 0.40), Vector3(e * 0.44, 1.86, 0.40)]), 0.012, 6)
	for j in 4:
		k.put(P.pecha(k, 0.20, 0.09, P.WRAPS[(j * 3) % 8], 0.52), k.at(Vector3(-0.22 + 0.44 * (j % 2), 1.04 + 0.098 * (j / 2), 0.66), 0.08 * j - 0.1))
	k.push(k.at(Vector3(0.38, 2.30, 0.79)))
	P.wheel(k, 0.20, {"key": "m.brass", "d": 0.04, "glass": false, "lobes": true})
	k.pop()
	k.sol_box(-0.62, 0.0, 0.0, 0.62, 3.2, 0.78)
	k.pop()
	# what has come up and is waiting, by the day it was asked for: seven racks' worth of days in three racks
	for j in 3:
		k.push(k.at(Vector3(19.55 + 2.62 * j, 0, z1), PI))
		P.pecha_rack(k, 2.5, 2.30, {"d": 0.42, "cell": [0.50, 0.30], "seed": 40 + j, "gaps": 0.22, "key": "m.read"})
		k.pop()
	# the lamps: twelve hooks, and one of them is empty
	k.bx("m.read", 19.0, 1.98, z0, 25.4, 2.12, z0 + 0.035, 0.006, "n")
	for j in 12:
		var x := 19.3 + 0.528 * j
		k.put(_peg(k), k.at(Vector3(x, 2.05, z0 + 0.035)))
		if j != 8:
			k.put(hand_lamp(k), k.at(Vector3(x, 1.60, z0 + 0.105), j * 0.9))
	k.put(P.bench(k, 2.4, "m.read", 0.36), k.at(Vector3(20.6, 0, z0 + 0.24)))
	k.sol_box(19.4, 0.0, z0, 21.8, 0.46, z0 + 0.44)
	# a table where slips are put in the order one will meet the books in
	k.put(P.table(k, 2.2, 0.85, {"key": "m.read"}), k.at(Vector3(23.2, 0, -4.0)))
	k.sol_box(22.1, 0.0, -4.43, 24.3, 0.76, -3.57)
	k.put(P.stool(k, "m.read"), k.at(Vector3(23.0, 0, -4.85)))
	k.sol_cyl(Vector3(23.0, 0, -4.85), 0.17, 0.45)
	k.put(P.desk_lamp(k), k.at(Vector3(22.45, 0.76, -4.05)))
	k.put("cat_cards", k.at(Vector3(23.95, 0.76, -4.05), 0.15))
	k.put(P.open_leaves(k), k.at(Vector3(23.15, 0.76, -4.10), PI))
	P.seats(k, P.chair(k, "m.read", "c.saff"), places()[2]["at"], 0.26, 1.04)
	k.put(P.lantern(k, 0.32, 0.17, 0.44), k.at(Vector3(21.6, 3.02, -4.23)))
	k.put(P.lantern(k, 0.32, 0.17, 0.44), k.at(Vector3(26.4, 3.02, -4.23)))


## a lamp for among the books (part): no flame. A cage of brass, a glass as green as a pond, and a ring to carry it by, which is its middle top: it hangs from y 0.45
static func hand_lamp(k: Kit) -> String:
	if not k.has_part("cat_handlamp"):
		var p := k.part("cat_handlamp", 40.0)
		p.lathe("m.brassl", PackedVector2Array([V(0.0, 0.0), V(0.070, 0.0), V(0.075, 0.012), V(0.060, 0.030), V(0.0, 0.032)]), 18)
		p.lathe("g.green", PackedVector2Array([V(0.045, 0.032), V(0.062, 0.07), V(0.066, 0.13), V(0.058, 0.19), V(0.036, 0.225)]), 18)
		p.lathe("m.brassl", PackedVector2Array([V(0.066, 0.222), V(0.070, 0.232), V(0.040, 0.262), V(0.016, 0.275), V(0.012, 0.29), V(0.0, 0.29)]), 18)
		for j in 4:
			var a := TAU * j / 4.0
			p.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.070, 0.012, sin(a) * 0.070), Vector3(cos(a) * 0.076, 0.13, sin(a) * 0.076), Vector3(cos(a) * 0.068, 0.23, sin(a) * 0.068)]), 0.0045, 5)
		var ring := PackedVector3Array()
		for j in 17:
			var a := TAU * j / 16.0
			ring.append(Vector3(sin(a) * 0.075, 0.365 - cos(a) * 0.082, 0))
		p.tube("m.brassl", ring, 0.005, 5)
	return "cat_handlamp"


# ------------------------------------------------------------------ THE STEPS: fifty-two of them, through rock, nine metres down to the Stacks
const FLIGHTS := [[-0.70, 17], [5.95, 17], [12.45, 18]]      # [how far in it begins, its steps]
const GO := 0.30
const FALL := 9.0 / 52.0

static func _steps_xf() -> Transform3D:
	var d := (STEP_B - STEP_A).normalized()
	return Transform3D(Basis(Vector3(-d.y, 0, d.x), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3(STEP_A.x, 0, STEP_A.y))


## how deep one is, t metres along it (the line of the treads' edges)
static func depth(t: float) -> float:
	var y := 0.0
	for f: Array in FLIGHTS:
		var n: int = f[1]
		y -= FALL * clampf((t - float(f[0])) / GO, 0.0, n)
	return y


static func _steps(k: Kit, m: RefCounted, z: Variant) -> void:
	var xf := _steps_xf()
	k.push(xf)
	var hw := 1.2
	# the rock: a passage as wide as two people with books, and nobody ever made it straight
	var rows: Array = []
	var ts: Array = []
	var t := -0.02
	while t < 19.75:
		ts.append(t)
		t += 0.42
	for i in ts.size():
		var tt: float = ts[i]
		var g := depth(tt) if i > 0 else 0.0
		var row := PackedVector3Array()
		var prof: Array = [V(-hw, -0.6), V(-hw, 0.35), V(-hw, 0.95), V(-hw, 1.55)]
		for j in range(1, 14):
			var q := -1.0 + 2.0 * j / 14.0
			prof.append(V(q * hw, 1.55 + 1.25 * (1.0 - q * q)))
		prof.append_array([V(hw, 1.55), V(hw, 0.95), V(hw, 0.35), V(hw, -0.6)])
		for j in prof.size():
			var v: Vector2 = prof[j]
			var r := 0.055 * sin(tt * 2.3 + j * 1.7) + 0.045 * sin(tt * 5.1 - j * 2.9) + 0.05 * sin(tt * 0.9 + j * 0.8)
			if i == 0:
				r = 0.0
			var out := V(signf(v.x) if j < 4 or j > prof.size() - 5 else v.x / hw * 0.6, 0.0 if j < 4 or j > prof.size() - 5 else 0.8)
			v += out * (0.06 + r)
			var side := (-1.0 if v.x < 0.0 else 1.0)
			var at := tt
			if tt < 0.3 and i == 0:      # (its mouth is cut by the keep's own two walls, on the slant)
				at = -1.285 if side < 0.0 else -0.7135
				at = lerpf(-1.285, -0.7135, clampf((v.x + hw) / (2.0 * hw), 0.0, 1.0))
			row.append(Vector3(v.x, g + v.y, -at))
		rows.append(row)
	k.sheet("m.rock", rows, false, -1.0)
	# what one treads on
	k.flat("m.chis", PackedVector2Array([V(-hw - 0.1, 1.28), V(hw + 0.1, 0.72), V(hw + 0.1, 0.69), V(-hw - 0.1, 0.69)]), 0.002)
	k.sol_floor(PackedVector2Array([V(-hw - 0.5, 1.5), V(hw + 0.5, 0.95), V(hw + 0.5, 0.69), V(-hw - 0.5, 0.69)]), 0.0, 0.4)
	for f: Array in FLIGHTS:
		var n: int = f[1]
		var a: float = f[0]
		var b := a + n * GO
		k.push(k.at(Vector3(0, depth(b), -b), PI))
		k.stair("m.chis", 0.0, 0.0, 0.0, 2.0 * hw + 0.24, FALL, GO, n, {"nose": "m.brassd", "to_edge": false})
		k.pop()
		var to := (5.95 if a < 0.0 else 12.45) + 0.05 if n == 17 else 20.0      # (as far as the next flight's first tread)
		k.flat("m.chis", PackedVector2Array([V(-hw - 0.1, -b + 0.02), V(hw + 0.1, -b + 0.02), V(hw + 0.1, -to), V(-hw - 0.1, -to)]), depth(b))
		k.sol_floor(PackedVector2Array([V(-hw - 0.5, -b + 0.05), V(hw + 0.5, -b + 0.05), V(hw + 0.5, -to), V(-hw - 0.5, -to)]), depth(b), 0.4)
	for e: float in [-1.0, 1.0]:      # its sides, solid
		var from := -1.28 if e < 0.0 else -0.71
		for i in 21:
			var a := maxf(from, -1.42 + 1.02 * i)
			var b := -0.40 + 1.02 * i
			k.sol_hull(PackedVector3Array([Vector3(e * hw, depth(a) - 0.5, -a), Vector3(e * hw, depth(b) - 0.5, -b), Vector3(e * hw, depth(a) + 2.6, -a), Vector3(e * hw, depth(b) + 2.6, -b),
				Vector3(e * (hw + 0.4), depth(a) - 0.5, -a), Vector3(e * (hw + 0.4), depth(b) - 0.5, -b), Vector3(e * (hw + 0.4), depth(a) + 2.6, -a), Vector3(e * (hw + 0.4), depth(b) + 2.6, -b)]))
	# a rope for the right hand going down, through rings
	var rope := PackedVector3Array()
	var knots := 13
	for j in knots:
		var a := -0.42 + 1.52 * j
		var p := Vector3(hw - 0.035, depth(a) + 0.95, -a)
		rope.append(p)
		if j < knots - 1:
			var mid := a + 0.76
			rope.append(Vector3(hw - 0.05, (depth(a) + depth(a + 1.52)) * 0.5 + 0.95 - 0.085, -mid))
		k.push(k.at(Vector3(hw + 0.02, depth(a) + 0.95, -a), -PI * 0.5))
		k.lathe_z("m.iron", Vector3(0, 0.02, -0.02), 0.045, 0.02, 12)
		var ring := PackedVector3Array()
		for i in 13:
			var q := TAU * i / 12.0
			ring.append(Vector3(sin(q) * 0.034, cos(q) * 0.034, 0.052))
		k.tube("m.iron", ring, 0.007, 5)
		k.pop()
	k.tube("m.rope", Kit.bend(rope, 0.25, 4), 0.017, 7, true)
	# a niche on each landing with a light in it, and one before the first step
	for t2: float in [-0.46, 5.15, 11.75, 18.5]:
		var y := depth(t2)
		k.push(k.at(Vector3(-hw - 0.02, y + 1.12, -t2), PI * 0.5))
		k.bx("m.chis", -0.20, -0.05, -0.02, 0.20, 0.0, 0.10, 0.008, "n")
		P.light_butter(k, Vector3(0, 0.0, 0.035), 0.0, 1.3)
		k.pop()
		z.omni(xf * Vector3(-hw + 0.30, y + 1.42, -t2), Color(1.0, 0.62, 0.30), 0.75, 5.5, {"att": 1.2, "fog": 0.8})
	k.pop()
	# the end: a wall that stands square to the Stacks, and a door in it which is theirs
	var end := M.Flat.new(V(38.012, -24.309), V(40.267, -23.362), STEP_A)
	var op := {"s": 1.283, "w": 1.6, "h": 2.4, "rise": 1.35, "y": -9.0}
	# (it has a back, and reaches two and a half centimetres over the joint: the Stacks' own wall is a ring, and its jambs end that much sooner than its crown.
	# Two millimetres lower than theirs, or the two sills would fight for the same place)
	M.wall(k, "m.fort", M.Flat.new(V(37.65, -24.461), V(40.63, -23.210), STEP_A), 0.555, -9.0, -5.6, [{"s": 1.283 + 0.393, "w": 1.6, "h": 2.4, "rise": 1.35, "y": -9.002}], {"revkey": "m.chis", "sillkey": "m.chis", "back": true})
	M.band(k, "m.mold", end, op, 0.0, 0.08, -0.04, 0.0, false, -9.0)
	for e: float in [-1.0, 1.0]:      # (the arch's haunches are solid too)
		var g := PackedVector3Array()
		for q: Vector2 in [V(0.81, 1.05), V(0.81, 2.42), V(0.42, 2.42)]:
			for d: float in [0.0, 0.55]:
				g.append(end.p(1.283 + e * q.x, -9.0 + q.y, d))
		k.sol_hull(g)
	k.sol_floor(PackedVector2Array([V(37.6, -24.2), V(40.7, -23.1), V(41.0, -24.0), V(38.0, -25.3)]), -9.0, 0.4)


# ------------------------------------------------------------------ THE SORTING TABLES
static func _clerks(k: Kit, _m: RefCounted, z: Variant) -> void:
	P.seats(k, P.stool(k, "m.read"), places()[1]["at"])
	if not k.has_part("cat_round"):
		var p := k.part("cat_round", 0.0)
		p.lathe("m.read", PackedVector2Array([V(0.0, 0.0), V(0.42, 0.0), V(0.42, 0.07), V(0.42, 0.07), V(0.16, 0.13), V(0.10, 0.30), V(0.10, 0.42), V(0.18, 0.62), V(0.40, 0.70), V(0.40, 0.70), V(1.10, 0.70), V(1.13, 0.715), V(1.13, 0.745), V(1.10, 0.76), V(1.10, 0.76), V(0.0, 0.76)]), 48)
		p.lathe("m.brass", PackedVector2Array([V(1.131, 0.725), V(1.137, 0.73), V(1.131, 0.735)]), 48)
	var i := 0
	for az: float in [315.0, 225.0, 135.0]:
		var c := S.pol(18.6, az)
		k.put("cat_round", k.at(c))
		k.sol_cyl(c, 1.13, 0.76)
		# in its middle a small hill, that turns: eight ways, three terraces of trays
		var q := Kit.new()
		for r in 3:
			var ro := 0.60 - 0.18 * r
			var y0 := 0.11 * r
			q.lathe("m.read", PackedVector2Array([V(ro - 0.18, y0 + 0.02), V(ro, y0 + 0.02), V(ro, y0 + 0.02), V(ro, y0 + 0.055), V(ro, y0 + 0.055), V(ro - 0.012, y0 + 0.055), V(ro - 0.012, y0 + 0.055), V(ro - 0.012, y0 + 0.025), V(ro - 0.18, y0 + 0.025)]), 40)
			q.lathe("m.read", PackedVector2Array([V(ro - 0.18, y0), V(ro - 0.18, y0 + 0.12)]), 40)
			var n: int = [16, 12, 8][r]
			for j in n:
				var a := TAU * (j + 0.5 * r) / n
				q.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * (ro - 0.10), y0 + 0.024, sin(a) * (ro - 0.10))))
				q.bx("m.read", -0.085, 0.0, -0.004 - ro * PI / n, 0.085, 0.045, 0.004 - ro * PI / n, 0.0, "b")
				var h := 0.006 + 0.004 * float((j * 5 + r * 3 + i) % 9)
				if (j * 7 + r + i) % 6:
					q.bx("m.parch", -0.062, 0.0, -0.038, 0.062, h, 0.038, 0.0, "b")
				q.pop()
		q.lathe("m.read", PackedVector2Array([V(0.06, 0.32), V(0.06, 0.34), V(0.06, 0.34), V(0.0, 0.345)]), 20)
		q.lathe("m.brass", PackedVector2Array([V(0.012, 0.34), V(0.012, 0.40), V(0.028, 0.42), V(0.030, 0.44), V(0.018, 0.465), V(0.0, 0.47)]), 16)
		var tray: Node3D = z.mover("Tray%d" % i, q, Transform3D(Basis(Vector3.UP, 0.3 * i), c + Vector3(0, 0.76, 0)))
		var st := {"to": 0.3 * i, "now": 0.3 * i}
		if i == 0:
			z.use(c + Vector3(0, 0.95, 0), "Turn the tray", func(_c: Dictionary) -> bool:
				st["to"] = float(st["to"]) + TAU / 8.0
				(z.host as Node).call("sound", "wood", z.transform * c, 0.35)
				return true, {"id": "tray", "name": "A sorting tray", "sub": "Eight ways, three terraces", "reach": 2.6, "shapes": [tray]})
			z.tick(func(dt: float) -> void:
				if absf(float(st["to"]) - float(st["now"])) > 0.0005:
					st["now"] = lerpf(st["now"], st["to"], 1.0 - exp(-dt * 3.2))
					tray.basis = Basis(Vector3.UP, st["now"]))
		k.put(P.desk_lamp(k), k.at(c + S.pol(0.86, az + 72.0, 0.76)))
		for j in 5:
			var a := az + 36.0 + 72.0 * j
			var at := c + S.pol(0.86, a + 14.0, 0.76)
			if (j + i) % 3:
				k.put("cat_cards", Transform3D(Basis(Vector3.UP, P.face(a)), at))
		i += 1
	# by the entrance one writes one's slip standing: name, book, last night's dream
	k.push(k.at(Vector3(12.6, 0, -14.6), PI + 0.55))
	for e: float in [-1.0, 1.0]:
		k.bx("m.read", e * 0.56 - 0.03, 0.0, -0.20, e * 0.56 + 0.03, 1.06, -0.12, 0.006, "tb")
		k.bx("m.read", e * 0.56 - 0.03, 0.0, 0.14, e * 0.56 + 0.03, 0.96, 0.22, 0.006, "tb")
	k.bx("m.read", -0.56, 0.22, -0.03, 0.56, 0.26, 0.05, 0.004)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 1.03, 0)))
	k.bx("m.read", -0.68, -0.03, -0.27, 0.68, 0.0, 0.28, 0.008)
	k.bx("m.read", -0.68, 0.0, 0.255, 0.68, 0.022, 0.28, 0.004, "b")
	k.pop()
	k.bx("m.read", -0.68, 1.075, -0.40, 0.68, 1.105, -0.24, 0.006)
	k.sol_box(-0.68, 0.0, -0.30, 0.68, 1.05, 0.28)
	k.pop()


# ------------------------------------------------------------------ THE LIGHT
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	var sky := Color(0.76, 0.86, 1.0)
	var mid := (ZN + ZS) * 0.5
	# the sky, by the great north window and by every other crease
	z.lit(z.area(Vector3(0, 10.6, ZN + 0.12), Vector3(0, -0.22, 1), 24.0, 3.6, sky, 0.46, 34.0, {"spec": 0.5, "fog": 0.8}), "day", 0.02)
	for i in [1, 3, 5, 7]:
		z.lit(z.area(Vector3(0, 12.95, ZN + WAVE * i + 0.12), Vector3(0, -0.75, 1), 17.0, 1.2, sky, 0.48, 26.0, {"spec": 0.35, "fog": 0.6}), "day", 0.02)
	# the sun by all of them
	var sun: SpotLight3D = z.sun("Sun", Vector3(0, 11.2, 0.3), 19.6, 11.5, {"az": Vector2(-74, 74), "reach": 60.0, "soft": 0.10})
	_beams(z, "Creases", 0, Vector3(-X, 0.05, ZN), Vector3(X, 13.9, ZS), sun)
	# ... and by nothing else: the walls let none of it by
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(0, 4.2, ZN - 0.45)), Vector3(34.0, 8.5, 0.3)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(X + 1.0, 4.2, mid)), Vector3(0.3, 8.4, ZS - ZN + 2.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(-X - 1.0, 7.6, mid)), Vector3(0.3, 1.8, ZS - ZN + 2.0)])
	for e: float in [-1.0, 1.0]:
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(-X - 0.95, 4.2, e * 9.5)), Vector3(0.3, 8.4, 14.8)])
	# the lamp at the top: it is why one finds one's way back
	z.lit(z.omni(Vector3(0, LAMP_Y + 0.65, 0), Color(1.0, 0.68, 0.38), 3.6, 22.0, {"att": 1.15, "fog": 0.7, "spec": 0.35}), "night", 0.22)
	z.lit(z.spot(Vector3(0, LAMP_Y - 0.15, 0), Vector3(0, 0, 0), Color(1.0, 0.70, 0.40), 5.0, 11.0, 24.0, {"shadow": true, "att": 0.6, "fog": 0.9, "edge": 0.5}), "night", 0.45)
	z.omni(Vector3(0, 3.6, 0), Color(1.0, 0.68, 0.40), 0.55, 5.5, {"att": 1.1, "fog": 0.3, "spec": 0.0})
	z.omni(Vector3(0, 1.75, 6.4), Color(1.0, 0.62, 0.32), 0.35, 4.5, {"att": 1.2, "fog": 0.2, "spec": 0.0})
	# two to a stair, for the sixteen that hang along it
	for a: float in STAIRS:
		for q: Vector2 in [V(12.3, 2.3), V(7.3, 5.9)]:
			z.lit(z.omni(S.pol(q.x, a, q.y), Color(1.0, 0.62, 0.30), 1.0, 5.4, {"att": 1.2, "fog": 0.5, "spec": 0.2, "gi": 0}), "night", 0.10)
	# along the banks: what one reads a label by
	for q: Array in [[-7.6, ZN + 1.15, 0.0], [7.6, ZN + 1.15, 0.0], [-7.6, ZS - 1.15, 0.0], [7.6, ZS - 1.15, 0.0], [X - 1.15, 7.0, 0.0], [-X + 1.15, 9.5, 0.0], [-X + 1.15, -9.5, 0.0]]:
		k.put(P.lantern(k, 0.42, 0.13, 0.34), k.at(Vector3(q[0], PRESS_H + 0.26, q[1])))
		_arm(k, Vector3(q[0], PRESS_H + 0.26, q[1]))
		z.lit(z.omni(Vector3(q[0], 2.35, q[1]), Color(1.0, 0.68, 0.38), 1.25, 7.5, {"att": 1.3, "fog": 0.5, "spec": 0.3}), "night", 0.12)
	# the readers: a window, and forty-eight green shades
	z.lit(z.area(Vector3(RX0 + 0.10, SUN_Y, 0), Vector3(1, -0.16, 0), 6.6, 6.6, Color(0.92, 0.92, 0.95), 0.85, 30.0, {"spec": 0.5, "fog": 0.8}), "day", 0.015)
	var west: SpotLight3D = z.sun("West", Vector3(RX0, SUN_Y, 0), 5.2, 12.0, {"az": Vector2(-104, -10), "reach": 40.0, "soft": 0.12})
	_beams(z, "Afternoon", 1, Vector3(RX0, 0.05, -14.0), Vector3(RX1, 10.5, 14.0), west)
	for x: float in _tables_x():
		for e: float in [-1.0, 1.0]:
			z.lit(z.omni(Vector3(x, 1.62, e * 6.4), Color(1.0, 0.78, 0.46), 1.35, 6.2, {"att": 1.25, "fog": 0.25, "spec": 0.25}), "night", 0.16)
	z.omni(Vector3(-20.6, 2.9, 5.2), Color(1.0, 0.68, 0.38), 0.7, 5.0, {"att": 1.2, "spec": 0.2, "gi": 0})
	# behind the grille it is always evening
	z.omni(Vector3(21.6, 2.35, -4.23), Color(1.0, 0.68, 0.38), 1.4, 7.0, {"att": 1.2, "fog": 0.5})
	z.omni(Vector3(26.4, 2.35, -4.23), Color(1.0, 0.68, 0.38), 1.1, 6.5, {"att": 1.2, "fog": 0.5})
	z.omni(Vector3(22.2, 1.7, ZN + 9.35), Color(0.55, 1.0, 0.70), 0.35, 3.2, {"att": 1.3, "spec": 0.0, "gi": 0})
	z.bounce(Vector3(0, 7.0, mid), Vector3(35.0, 15.2, 35.6), {"energy": 0.92, "prop": 0.55, "without": ["m.brass", "m.brassl", "m.giltm", "m.brass2"]})
	z.bounce(Vector3(-30.8, 5.9, 0), Vector3(27.4, 12.8, 34.0), {"energy": 0.82, "prop": 0.52, "more": true, "without": ["m.brass", "m.brassl", "m.giltm", "m.brass2"]})
	z.probe(Vector3(0, 7.2, mid), Vector3(32.4, 14.4, 33.6), {"off": Vector3(0, 3.2, 0), "far": 60.0})
	z.probe(Vector3(-30.8, 5.9, 0), Vector3(26.6, 12.2, 33.2), {"off": Vector3(0, -2.6, 0), "far": 50.0})
	z.probe(Vector3(23.3, 1.7, -4.2), Vector3(11.4, 3.4, 6.6), {"far": 16.0})
	z.dust(Vector3(0, 7.5, 2.0), Vector3(28, 11, 28), 420, Color(1.0, 0.95, 0.84), 0.011)
	z.dust(Vector3(-31, 4.0, 0), Vector3(24, 7, 18), 220, Color(1.0, 0.93, 0.80), 0.011)
	z.set_meta("airs", [
		{"box": AABB(Vector3(RX0 - 1, -1, -17), Vector3(26.0, 14, 34)), "fog": 2.8, "exp": 1.06},
		{"box": AABB(Vector3(-2.4, -1, -2.4), Vector3(4.8, 7.0, 4.8)), "fog": 3.4, "exp": 1.35},
		{"box": AABB(Vector3(-0.6, -1, 2.3), Vector3(1.2, 3.5, 8.6)), "fog": 1.4, "exp": 1.3},
		{"box": AABB(Vector3(17.0, -10, -26), Vector3(24, 13.6, 25.2)), "fog": 1.6, "exp": 1.25}])


## the arm a lantern hangs from, out from the top of a bank
static func _arm(k: Kit, p: Vector3) -> void:
	var out := Vector3(0, 0, signf(p.z) * 1.15) if absf(p.z) > 14.0 else Vector3(signf(p.x) * 1.15, 0, 0)
	k.tube("m.brassl", Kit.bend(PackedVector3Array([p + out * 0.62 + Vector3(0, -0.18, 0), p + out * 0.55 + Vector3(0, 0.06, 0), p + Vector3(0, 0.02, 0)]), 0.12, 5), 0.012, 7, true)


## what a sun draws in the air (shaders/ls_catalogue_beams.gdshader): 0 by the creases, 1 by the round window
static func _beams(z: Variant, nm: String, kind: int, lo: Vector3, hi: Vector3, sun: SpotLight3D) -> void:
	var b := BoxMesh.new()
	b.size = hi - lo
	var st := SurfaceTool.new()
	st.append_from(b, 0, Transform3D(Basis.IDENTITY, (lo + hi) * 0.5))
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_catalogue_beams.gdshader")
	s.set_shader_parameter("kind", kind)
	s.set_shader_parameter("lo", lo)
	s.set_shader_parameter("hi", hi)
	if kind == 0:
		var pane := PackedVector4Array([Vector4(ZN, SILL, 0.0, 0.0)])
		var head := PackedVector2Array([V(crown(0.0), crown(0.0) - SPRING)])
		for i in range(1, 9):
			pane.append(Vector4(ZN + WAVE * mini(i, 7), crown(1.0) + THICK, crown(1.0) - SPRING, 0.0))
			head.append(V(crown(0.0), crown(0.0) - SPRING))
		s.set_shader_parameter("pane", pane)
		s.set_shader_parameter("head", head)
		s.set_shader_parameter("count", 8)
		s.set_shader_parameter("crest", Vector3(WAVE, crown(0.0) + THICK, crown(0.0) - SPRING))
		s.set_shader_parameter("k", 0.0011)
	else:
		s.set_shader_parameter("round_w", Vector4(RX0, SUN_Y, 0.0, SUN_R - 0.36))
		s.set_shader_parameter("k", 0.0024)
	s.set_shader_parameter("sun", sun.position)
	s.set_shader_parameter("col", Vector3.ONE)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = st.commit()
	mi.material_override = s
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	(z as Node3D).add_child(mi)
	z._beam(mi, sun, Transform3D(), 0.22)


# ------------------------------------------------------------------ WHAT A HAND FINDS
const PULL := 0.24
## a drawer that has come out by `out`, seen from in front (its own frame: the middle of its closed front, +z toward whoever pulls). uv: the corner of its cell in the banks'
## own measure, or zero for one that wears whatever front it is given (its material's `shift`)
static func _drawer(k: Kit, key: String, uv: Vector2, out: float, seed_: int, half_out := false) -> void:
	var w := 0.069
	var h := 0.054
	var o := V(uv.x + CW * 0.5, uv.y + CH * 0.5)
	var z1 := out + 0.0012
	M.q4(k, key, [Vector3(-w, -h, z1), Vector3(w, -h, z1), Vector3(w, h, z1), Vector3(-w, h, z1)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(o.x - w, -(o.y - h)), V(o.x + w, -(o.y - h)), V(o.x + w, -(o.y + h)), V(o.x - w, -(o.y + h))])
	k.bx("m.read", -w, -h, z1 - 0.013, w, h, z1, 0.0, "s")
	k.ball("m.brassl", Vector3(0, -0.025, z1 + 0.011), 0.0088, 9)
	k.tube("m.brassl", PackedVector3Array([Vector3(0, -0.025, z1), Vector3(0, -0.025, z1 + 0.008)]), 0.004, 6)
	var z0 := z1 - 0.32
	k.bx("m.timb", -0.064, -0.050, z0, 0.064, -0.045, z1 - 0.012, 0.0, "s")
	for e: float in [-1.0, 1.0]:
		k.bx("m.timb", minf(e * 0.064, e * 0.059), -0.050, z0, maxf(e * 0.064, e * 0.059), 0.026, z1 - 0.012, 0.0, "s")
	var n := 0
	var zz := z1 - 0.030
	while zz > z1 - 0.27:
		var tilt := -0.16 + 0.05 * sin(n * 2.7 + seed_)
		var up := 0.0
		if half_out and n == 5:
			up = 0.052
			tilt = 0.10
		k.push(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0.0015 * sin(n * 1.9 + seed_), -0.045 + up, zz)))
		k.bx("m.parch" if (n * 5 + seed_) % 7 else "c.white", -0.056, 0.0, -0.0009, 0.056, 0.072 + 0.003 * sin(n * 4.1 + seed_), 0.0009, 0.0, "b")
		if (n + seed_) % 6 == 0:
			k.bx("m.terra", -0.050 + 0.018 * float((n + seed_) % 5), 0.070, -0.0010, -0.030 + 0.018 * float((n + seed_) % 5), 0.079, 0.0010, 0.0, "b")
		k.pop()
		zz -= 0.0105
		n += 1


## the hole it came out of
static func _gap(k: Kit) -> void:
	k.quad("m.black", Vector3(-0.0685, -0.0535, 0.0008), Vector3(0.0685, -0.0535, 0.0008), Vector3(0.0685, 0.0535, 0.0008), Vector3(-0.0685, 0.0535, 0.0008), Vector3.BACK)


## [from where somebody stood, what they looked at, how far they left it open, is a card half out of it]
const LEFT := [
	[Vector3(13.9, 1.5, -7.0), Vector3(11.6, 0.78, -5.9), 0.22, true], [Vector3(13.9, 1.5, -6.0), Vector3(12.0, 0.42, -5.0), 0.10, false],
	[Vector3(-4.0, 1.5, -13.5), Vector3(-4.3, 1.45, -16.0), 0.19, false], [Vector3(-9.2, 1.5, -13.5), Vector3(-9.3, 1.05, -16.0), 0.06, false], [Vector3(6.4, 1.5, -13.6), Vector3(6.9, 1.7, -16.0), 0.20, false],
	[Vector3(-13.6, 1.5, 9.0), Vector3(-15.6, 1.3, 9.5), 0.21, false], [Vector3(-13.6, 1.5, 9.0), Vector3(-15.6, 1.18, 8.2), 0.12, false], [Vector3(13.4, 1.5, 3.0), Vector3(15.6, 1.55, 3.1), 0.17, false],
	[Vector3(5.6, 1.5, 14.3), Vector3(5.2, 1.4, 16.6), 0.22, false], [Vector3(-6.0, 1.5, 14.3), Vector3(-6.4, 1.1, 16.6), 0.05, false],
	[Vector3(-13.0, 2.0, -7.0), Vector3(-10.4, 1.35, -4.9), 0.20, false], [Vector3(9.2, 4.2, 9.2), Vector3(6.3, 4.1, 7.9), 0.16, false], [Vector3(-2.4, 5.4, -11.0), Vector3(-1.9, 4.1, -8.0), 0.22, false],
	[Vector3(-12.0, 3.4, 4.0), Vector3(-9.2, 3.2, 4.1), 0.07, false], [Vector3(3.4, 8.9, 2.4), Vector3(1.9, 8.1, 1.1), 0.18, false], [Vector3(0.0, 1.6, 7.2), Vector3(0.55, 1.35, 7.4), 0.20, false],
]

static func _hands(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var shift := PackedStringArray()
	for j in LEFT.size():
		var q: Array = LEFT[j]
		var hit := aim(q[0], ((q[1] as Vector3) - (q[0] as Vector3)).normalized(), 9.0)
		if hit.is_empty():
			shift.append(str(j))
			continue
		var b: Dictionary = banks[hit[0]]
		k.push(front_of(b, hit[1], hit[2]))
		_gap(k)
		_drawer(k, b["key"], V(int(hit[1]) * CW, (int(b["v"]) + int(hit[2])) * CH), q[2], j, q[3])
		k.pop()
	if not shift.is_empty():
		print("catalogue: no drawer where one was left open: ", ", ".join(shift))
	_ladders(k, z)
	# two drawers that can be any of them: one is where one looks, the other has perhaps been pulled out
	var two: Array = []
	for j in 2:
		var s := _fronts(m, 0.0)
		m.call("add", "m.cat_a" if j == 0 else "m.cat_b", {"mat": s, "gi": Color(0.27, 0.16, 0.09), "cast": false})
		var q := Kit.new()
		_drawer(q, "m.cat_a" if j == 0 else "m.cat_b", Vector2.ZERO, 0.0, 3 + j)
		var h := Kit.new()
		_gap(h)
		var hole: Node3D = z.mover("Gap%d" % j, h)
		hole.visible = false
		two.append({"n": z.mover("Drawer%d" % j, q), "gap": hole, "mat": s, "id": -1, "at": Transform3D(), "now": 0.0, "to": 0.0})
	var st := {"open": -1, "hover": 0, "nth": 0, "t": 0.0}
	var u: Dictionary = z.use(Vector3.ZERO, "Open the drawer", Callable(), {"id": "drawer", "name": "A drawer", "reach": 2.5, "wide": 1.0, "shapes": [two[0]["n"]]})
	var c: Dictionary = z.use(Vector3.ZERO, "Close the drawer", Callable(), {"id": "drawer.open", "name": "The drawer", "sub": "Or let it: they are hung so that they go back", "reach": 2.5, "wide": 1.0, "off": true, "shapes": [two[1]["n"]]})
	var label := func(n: int) -> String:
		var a := n * 22500 / maxi(count, 1)
		var b := (n + 1) * 22500 / maxi(count, 1)
		return "%s, and nothing else" % _syl(a).capitalize() if a >= b - 1 else "%s to %s" % [_syl(a).capitalize(), _syl(b - 1)]
	var forget := func(id: String) -> void:      # (the hand has seen this one somewhere else)
		var touch: Variant = host.get("touch")
		if touch is Node:
			((touch as Node).get("_boxes") as Dictionary).erase(id)
			var hl: Variant = (touch as Node).get("hl")
			if hl is Node:
				(hl as Node).call("forget", id)
	var lay := func(j: int, bank: int, col: int, row: int) -> void:
		var d: Dictionary = two[j]
		var b: Dictionary = banks[bank]
		d["id"] = int(b["first"]) + row * int(b["cols"]) + col
		d["at"] = front_of(b, col, row)
		d["now"] = 0.0
		d["to"] = 0.0
		(d["gap"] as Node3D).visible = false
		(d["gap"] as Node3D).transform = d["at"]
		(d["n"] as Node3D).transform = d["at"]
		(d["mat"] as ShaderMaterial).set_shader_parameter("shift", V(col * CW, (int(b["v"]) + row) * CH))
		(d["mat"] as ShaderMaterial).set_shader_parameter("age", 1.0 if b["key"] == "m.cat_old" else 0.0)
		forget.call("catalogue/drawer.%d" % j)
		u["p"] = (d["at"] as Transform3D) * Vector3(0, 0, 0.10)
		u["hl"] = "catalogue/drawer.%d" % j
		u["shapes"] = [d["n"]]
		u["sub"] = label.call(d["id"])
	u["act"] = func(_c: Variant = null) -> bool:
		var j: int = st["hover"]
		if int(st["open"]) >= 0:
			two[st["open"]]["to"] = 0.0
		var d: Dictionary = two[j]
		d["to"] = 1.0
		(d["gap"] as Node3D).visible = true
		st["open"] = j
		st["hover"] = 1 - j
		c["p"] = u["p"]
		c["hl"] = u["hl"]
		c["shapes"] = [d["n"]]
		c["off"] = false
		u["off"] = true
		var at: Vector3 = z.transform * (d["at"] as Transform3D).origin
		host.call("sound", "wood", at, 0.45)
		host.call("sound", "paper", at, 0.35)
		var n: int = st["nth"]
		st["nth"] = n + 1
		var card: Array = CARDS[n] if n < CARDS.size() else SEE[(n - CARDS.size()) % SEE.size()]
		var touch: Variant = host.get("touch")
		if touch is Node:
			(touch as Node).call("tell", {"kind": "look", "name": "A card", "title": card[0], "text": card[1]})
		return true
	c["act"] = func(_c: Variant = null) -> bool:
		if int(st["open"]) >= 0:
			two[st["open"]]["to"] = 0.0
			host.call("sound", "wood", z.transform * (two[st["open"]]["at"] as Transform3D).origin, 0.5)
		st["open"] = -1
		c["off"] = true
		return true
	var first := aim(Vector3(13.6, 1.5, -5.0), Vector3(-0.86, -0.32, 0.36).normalized(), 9.0)
	if not first.is_empty():
		lay.call(0, first[0], first[1], first[2])
	z.tick(func(dt: float) -> void:
		for d: Dictionary in two:
			if absf(float(d["to"]) - float(d["now"])) > 0.0004:
				d["now"] = move_toward(lerpf(d["now"], d["to"], 1.0 - exp(-dt * 7.0)), d["to"], dt * 0.04)
				(d["n"] as Node3D).transform = (d["at"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 0, PULL * float(d["now"])))
				if float(d["now"]) <= 0.001:
					(d["gap"] as Node3D).visible = false
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) > 0.0:
			return
		st["t"] = 0.07
		var cam: Node3D = host.get("cam")
		if cam == null:
			return
		var eye: Vector3 = z.transform.affine_inverse() * cam.global_position
		if int(st["open"]) >= 0 and eye.distance_to((two[st["open"]]["at"] as Transform3D).origin) > 3.2:
			(c["act"] as Callable).call()
		var hit := aim(eye, -cam.global_basis.z, 2.6)
		if hit.is_empty():
			return
		var b: Dictionary = banks[hit[0]]
		var id: int = int(b["first"]) + int(hit[2]) * int(b["cols"]) + int(hit[1])
		var mine: bool = int(st["open"]) >= 0 and int(two[st["open"]]["id"]) == id
		c["off"] = not mine
		u["off"] = mine
		var j: int = st["hover"]
		if mine or int(two[j]["id"]) == id or float(two[j]["now"]) > 0.001:
			return
		lay.call(j, hit[0], hit[1], hit[2]))


## what is written on the fronts, for whoever cannot read it: the n-th of the hundred and fifty times a hundred and fifty beginnings there are in this script
static func _syl(n: int) -> String:
	var c := ["k", "kh", "g", "ng", "ch", "chh", "j", "ny", "t", "th", "d", "n", "p", "ph", "b", "m", "ts", "tsh", "dz", "w", "zh", "z", "y", "r", "l", "sh", "s", "h", "lh", ""]
	var v := ["a", "i", "u", "e", "o"]
	var a := clampi(n / 150, 0, 149)
	var b := clampi(n % 150, 0, 149)
	return "%s%s·%s%s" % [c[a / 5], v[a % 5], c[b / 5], v[b % 5]]


## seven ladders on wheels, one to a wall's length, and one that goes where it is pushed
static func _ladders(k: Kit, z: Variant) -> void:
	var p := k.part("cat_ladder", 0.0)
	_ladder(p)
	var f := PRESS_D
	for q: Array in [[Vector3(-11.4, 0, ZN + f), 0.0], [Vector3(2.6, 0, ZN + f), 0.0], [Vector3(-9.6, 0, ZS - f), PI], [Vector3(9.2, 0, ZS - f), PI], [Vector3(X - f, 0, 11.8), -PI * 0.5], [Vector3(-X + f, 0, 13.0), PI * 0.5]]:
		k.push(k.at(q[0], q[1]))
		k.put("cat_ladder", Transform3D.IDENTITY)
		_ladder_solid(k)
		k.pop()
	var one := Kit.new()
	_ladder(one)
	var at := Vector3(-X + f, 0, -12.6)
	var mv: Node3D = z.mover("Ladder", one, Transform3D(Basis(Vector3.UP, PI * 0.5), at))
	var st := {"now": -12.6, "to": -12.6}
	var u: Dictionary = z.use(at + Vector3(0.5, 1.3, 0), "Push the ladder", Callable(), {"id": "ladder", "reach": 2.2, "shapes": [mv]})
	u["act"] = func(_c: Variant = null) -> bool:      # (away from whoever pushes; and at the end of its rail back again)
		var me: float = (z.transform.affine_inverse() * (z.host.call("eye_feet") as Vector3)).z
		var way := 1.0 if me <= float(st["to"]) else -1.0
		var to: float = float(st["to"]) + 2.2 * way
		if to < -15.0 or to > -4.2:
			to = float(st["to"]) - 2.2 * way
		st["to"] = to
		z.host.call("sound", "wheel", z.transform * mv.position, 0.5)
		return true
	z.tick(func(dt: float) -> void:
		if absf(float(st["to"]) - float(st["now"])) > 0.001:
			st["now"] = lerpf(st["now"], st["to"], 1.0 - exp(-dt * 2.2))
			mv.position.z = st["now"]
			u["p"] = mv.position + Vector3(0.5, 1.3, 0))


## (its own frame: the bank's front is z 0, it leans on the brass rail at 2.80, and stands two thirds of a metre out)
static func _ladder(k: Kit) -> void:
	var foot := Vector3(0, 0.07, 0.86)
	var top := Vector3(0, 2.95, 0.125)
	for e: float in [-0.23, 0.23]:
		var a := foot + Vector3(e, 0, 0)
		var b := top + Vector3(e * 0.86, 0, 0)
		var up := (b - a).normalized()
		k.push(Transform3D(Basis(up.cross(Vector3.BACK).normalized() * -1.0, up, (up.cross(Vector3.BACK).normalized() * -1.0).cross(up)), a))
		k.bx("m.read", -0.016, 0.0, -0.034, 0.016, a.distance_to(b), 0.034, 0.004, "")
		k.pop()
		k.tube("m.brass", PackedVector3Array([b + Vector3(0, -0.13, 0.0), b + Vector3(0, -0.06, -0.055), b + Vector3(0, -0.13, -0.06)]), 0.009, 6, true)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), a + Vector3(0, -0.012, 0.0)))
		k.lathe_z("m.brass", Vector3(0, 0, -0.012), 0.058, 0.024, 16, true)
		k.pop()
	for j in 9:
		var t := (j + 0.9) / 10.2
		var q := foot.lerp(top, t)
		var hw := lerpf(0.23, 0.198, t)
		k.bx("m.read", -hw, q.y - 0.012, q.z - 0.055, hw, q.y + 0.012, q.z + 0.055, 0.004, "ew")


static func _ladder_solid(k: Kit) -> void:
	k.sol_hull(PackedVector3Array([Vector3(-0.26, 0, 0.93), Vector3(0.26, 0, 0.93), Vector3(-0.26, 0, 0.72), Vector3(0.26, 0, 0.72), Vector3(-0.22, 2.9, 0.18), Vector3(0.22, 2.9, 0.18), Vector3(-0.22, 2.9, 0.02), Vector3(0.22, 2.9, 0.02)]))
