extends RefCounted
## THE CHRONICLE (longsong/PLAN.md; origin 0, 49, 134). Four rooms about one question: what is a thing worth, once it has been written down.
##   the Chronicle Hall   a year is one sheet on one table, twenty-two metres long. North is its first day, south its last: written, wet, a brass rule, white, one line, white.
##                        The years that are finished lie in clay in eight piers, a hundred to a pier, and the piers carry the galleries; from the piers one curve goes up over
##                        the table and down again. At the south end stands the reel the paper comes from. It was made to hold eight hundred years, and there are three on it.
##                        The room is lit by what the sheet gives back of twelve lamps: over what is written the ceiling is dusk, over what is not yet it is light.
##   the Chroniclers      the only daylight: one window to the north, a partition that runs into the room from its middle, a desk on either side of it, two clocks, a minute apart.
##   the Treasury         a strong room under one heavy barrel; one lamp in a mirror throws the shadows of two balances on a white wall, where they are read
##   the Council          nine metres up: eleven seats in the dark along the back of a pale shell that opens on the whole roof of the Assembly
## Axes: the zone's own (x east, y up, z south).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const F := preload("res://longsong/ls_face.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const Land := preload("res://longsong/ls_land.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const OX := 0.0
const OZ := 134.0                       # (a floor's figure and its wear are drawn in the world's metres)
# the hall
const HX := 12.0
const HN := -15.6
const HS := 16.0
const HH := 8.2                         # the crown of the curve: y = HH (1 - (x / HX)^2)
const TX := 0.80                        # half the table
const TY := 0.80
const TN := -10.6                       # the year's first day lies here ...
const TS := 11.3                        # ... and its last here
const DAY := 0.06
const FIRST := 260.0                    # the day the game begins is the year's 261st
const AHEAD := 279.0                    # nineteen days on: the line that is there already
const PIERS := [-7.2, -2.0, 3.2, 8.4]
const RIBS := [-12.4, -7.2, -2.0, 3.2, 8.4, 13.6]
const PX := 9.3                         # the piers' face
const GX := 9.05                        # the galleries' edge
const GY := 3.30
const EAVE := 6.20                      # the boarded curve ends here, and the galleries' flat ceiling begins
const GCEIL := 6.30
const STX := 3.95                       # where the two flights leave the floor
const PEN := -1.32                      # whoever has the pen sits here, on wheels
const AXLE := Vector3(0.0, 1.62, 13.05)
const RR := 1.45

const NOTES := [
	{"kind": "read", "id": "today", "name": "Today", "say": "Read today", "sub": "The end of it is wet", "book": "chr.today", "p": Vector3(0.62, 0.95, 4.72), "reach": 2.0, "toward": Vector3(0.10, 0.82, 4.80), "wide": 0.7, "plate": [-0.52, 0.81, 4.35, 0.52, 5.03],
		"title": "Today", "text": "The columns run from the day's first bell to a moment ago. The last three signs are still shining."},
	{"kind": "look", "id": "rule", "name": "A brass rule", "say": "Look at the rule", "sub": "It lies across the paper, on wheels", "p": Vector3(0.80, 0.95, 5.25), "reach": 1.9, "toward": Vector3(0.45, 0.83, 5.08), "like": "Rule", "seek": Vector3(0.0, 0.85, 5.08), "r": 0.6,
		"title": "Today ends here", "text": "Two hands of brass, lying where today stops. In the evening it is moved on, by three fingers.\n\nSome people come to watch. It takes about as long as shutting a drawer."},
	{"kind": "look", "id": "soup", "name": "A pot on a stove", "say": "Lift the lid", "sub": "The spoon is standing in it", "p": Vector3(11.05, 1.05, 5.15), "reach": 2.2, "toward": Vector3(11.30, 0.92, 5.15), "first": 0.25, "box": [10.92, 0.60, 4.76, 11.70, 1.06, 5.54],
		"title": "Soup", "text": "Barley, and a little salt. It was put on eight days ago, on the evening when somebody first read that line.\n\nWhoever is here at night eats it, and in the morning it is made again. There are seven bowls out. Yesterday there were five."},
	{"kind": "look", "id": "reel", "name": "The reel", "say": "Look at the wheels", "sub": "There are rings on the wood", "p": Vector3(1.25, 1.55, 12.10), "reach": 2.8, "toward": Vector3(0.62, 1.75, 12.75), "wide": 0.9, "box": [-0.70, 0.16, 11.58, 0.70, 3.08, 14.52],
		"title": "What is left", "text": "Each ring is where the paper came to when another hundred years were over. The first is at the rim.\n\nWhat is still on it one could carry away under an arm."},
	{"kind": "look", "id": "four", "name": "Four open tubes", "say": "Look through them", "sub": "There is a light at the other end", "p": Vector3(-9.92, 1.95, 7.45), "reach": 2.6, "toward": Vector3(-9.92, 2.56, 7.90), "box": [-10.42, 2.43, 7.86, -9.40, 2.70, 7.92],
		"title": "Eight hundred", "text": "Eight piers, and a hundred tubes to a pier. Seven hundred and ninety-six have been closed. These have not.\n\nThe masons left no footing for a ninth pier. By the time somebody noticed there was nobody to ask."},
	{"kind": "look", "id": "stool", "name": "A stool on wheels", "say": "Look at the stool", "sub": "It has worn itself two grooves", "p": Vector3(-1.62, 0.85, 5.02), "reach": 1.9, "toward": Vector3(-1.34, 0.55, 5.02), "like": "Stool", "seek": Vector3(-1.32, 0.0, 5.02), "r": 0.4, "box": [-1.56, 0.42, 4.78, -1.08, 0.80, 5.26],
		"title": "There and back", "text": "It goes along the table by three fingers a day, with somebody on it.\n\nOn the last night of the year it is pushed back to the other end, at a run, with somebody on it. This is the one thing that happens here and is not written down."},
	{"kind": "look", "id": "benches", "name": "The floor behind a bench", "say": "Look at the floor", "sub": "The bench has stood there too", "p": Vector3(3.42, 0.80, 2.25), "reach": 2.2, "toward": Vector3(3.42, 0.02, 1.40), "wide": 0.8, "box": [3.10, 0.0, 1.14, 3.74, 0.03, 1.66],
		"title": "After the pen", "text": "People sit here in the evening and watch the rule being moved. Every month the benches are carried on after it.\n\nBehind them the floor is full of pale marks, as far back as the first day. In front of them it is smooth."},
	{"kind": "look", "id": "clocks", "name": "Two clocks", "say": "Look at the clocks", "sub": "One of them is ahead", "p": Vector3(-21.45, 1.75, -10.9), "reach": 3.4, "toward": Vector3(-21.45, 3.05, -12.2), "wide": 1.2, "box": [-22.55, 2.66, -12.30, -20.35, 3.58, -12.10],
		"title": "A minute", "text": "One hangs on either side of the partition. Whoever sits there sees their own.\n\nTwelve people sit where they can see both. It has not been brought up."},
	{"kind": "look", "id": "holes", "name": "The last hole", "say": "Look into the last hole", "sub": "It is the fullest", "p": Vector3(-27.10, 1.10, -2.55), "reach": 2.0, "toward": Vector3(-27.25, 0.90, -2.30), "box": [-27.36, 0.76, -2.38, -27.14, 1.00, -2.28],
		"title": "Three hundred and sixty-six", "text": "Two people write down every day, and may not compare. What only one of them has seen goes into the hole for that day.\n\nThis hole is over. It is for what both have crossed out."},
	{"kind": "look", "id": "thread", "name": "A red thread", "say": "Follow the thread", "sub": "It goes up and down over pins", "p": Vector3(-14.35, 1.80, -4.45), "reach": 2.6, "toward": Vector3(-13.6, 1.85, -4.45), "wide": 1.6, "box": [-13.58, 1.20, -6.95, -13.50, 2.52, -2.30],
		"title": "How much there was", "text": "A pin for each day, as high as the day took lines. Somebody hangs the thread one pin further every evening.\n\nPeople look for their own birthday on it. Further on there is a knot already."},
	{"kind": "look", "id": "leaves", "name": "Leaves on a cord", "say": "Look at the leaves", "sub": "They are not quite dry", "p": Vector3(-28.45, 1.80, -9.6), "reach": 2.4, "toward": Vector3(-29.2, 2.0, -9.6), "wide": 2.6, "box": [-29.36, 1.36, -15.0, -29.10, 2.56, -7.0],
		"title": "Since the morning", "text": "Ink takes four hours in this room. In the rains it takes nine.\n\nSome hang with their face to the wall. Two people saw it, and do not agree yet."},
	{"kind": "read", "id": "gifts", "name": "A list of gifts", "say": "Read the list", "sub": "What went out, and what came in", "book": "chr.gifts", "p": Vector3(20.75, 1.20, 6.0), "reach": 1.9, "toward": Vector3(21.05, 1.0, 6.0), "box": [20.88, 0.97, 5.76, 21.22, 1.04, 6.24],
		"title": "The Gifts", "text": "Four times a year. On the left what goes out, on the right what comes in. The two sums are ringed in different inks."},
	{"kind": "look", "id": "needles", "name": "The shadow of a needle", "say": "Look at the shadows", "sub": "They stand beside the line", "p": Vector3(21.45, 1.65, 13.2), "reach": 3.4, "toward": Vector3(18.2, 4.6, 16.0), "wide": 4.2, "box": [16.4, 5.35, 15.96, 19.9, 6.3, 16.0],
		"title": "Out by a little", "text": "The lamp makes both needles as long as a person, and a little is easier to see when it is large. Neither stands on its line.\n\nEach clerk was sure that it was the other's. They were asked to change places. Now each is sure of the opposite."},
	{"kind": "look", "id": "salt", "name": "Four plates of salt", "say": "Look at the salt", "sub": "There is a lamp behind it", "p": Vector3(27.45, 1.15, 3.95), "reach": 2.4, "toward": Vector3(28.75, 0.85, 3.95), "wide": 1.0, "box": [28.55, 0.16, 3.0, 28.95, 1.28, 4.78],
		"title": "A stone in it", "text": "Salt is paid for by weight, so somebody has put a lamp behind it. In the third plate there is a stone as large as a fist.\n\nThis plate has been given away nine times. Every time it has come back, as a gift."},
	{"kind": "look", "id": "cloth", "name": "Something under a cloth", "say": "Look at the floor round it", "sub": "It has been put to face the wall", "p": Vector3(26.7, 1.1, 12.1), "reach": 2.2, "toward": Vector3(27.5, 0.5, 12.1), "box": [27.0, 0.0, 11.5, 28.2, 1.66, 12.7],
		"title": "Four marks", "text": "It is as high as a shoulder, and has been tied twice round.\n\nIt was put to face the wall in spring. There are four marks on the floor, and each of them is half a turn. The paint on the wall is fresh."},
	{"kind": "read", "id": "minutes", "name": "The minutes", "say": "Read the minutes", "sub": "The last page is about supper", "book": "chr.minutes", "spot": "minutes", "reach": 2.0,
		"title": "The minutes", "text": "Ten names at the end, one under the other. Under the ten there is a mark like a bowl."},
	{"kind": "look", "id": "oil", "name": "A lamp on the floor", "say": "Look at the lamp", "sub": "It is in everybody's way", "p": Vector3(0.3, 9.7, -4.4), "reach": 2.6, "toward": Vector3(0.3, 9.1, -4.4), "box": [0.20, 9.0, -4.50, 0.40, 9.18, -4.30],
		"title": "Laid over", "text": "It was put here at the last Count, to show how little oil there is. It was to go out while they were talking.\n\nThat was eleven weeks ago. It has not been filled, and nobody likes to be the one who puts it out."},
	{"kind": "look", "id": "leaf", "name": "Nails in the floor", "say": "Look at the nails", "sub": "Some of them are bright", "p": Vector3(3.55, 9.9, -8.75), "reach": 2.4, "toward": Vector3(2.79, 9.0, -8.80), "wide": 1.0, "box": [2.70, 9.0, -9.42, 2.87, 9.02, -8.02],
		"title": "Two leaves", "text": "A plate with a hole hangs before the window. Where its spot goes out when the Dark begins there is a nail, and another where it comes back.\n\nThree hundred and eight of them make two leaves, one for spring and one for autumn."},
	{"kind": "look", "id": "bowl", "name": "A bowl", "say": "Look into the bowl", "sub": "It is clean", "p": Vector3(-0.4, 10.15, 9.2), "reach": 2.0, "toward": Vector3(-0.4, 10.0, 9.87), "box": [-0.50, 9.95, 9.77, -0.30, 10.04, 9.97],
		"title": "A bowl", "text": "Wood, and dark where thumbs go. It is washed after every meeting, with the ten cups.\n\nNobody has said that it was used."},
]
const HOLDS := [
	{"is": "coffer", "id": "chr.crossed", "p": Vector3(6.4, 3.3, 15.70), "yaw": 180.0, "w": 1.2, "d": 0.5, "h": 0.5, "of": "ch.table", "trim": "ch.brassd", "name": "A chest on the gallery", "sub": "Spare paper, by the look of it", "says": "The ends of years. What was cut off with the shears was too short to be of use, and too white to be thrown away.",
		"in": [{"name": "In the chest", "sub": "Nothing is written on any of it", "with": [["slip", 4], ["quire", 1], ["pen", 1]]}]},
	{"is": "casket", "id": "chr.wedge", "p": Vector3(-14.95, 0.76, -13.08), "yaw": 90.0, "w": 0.36, "d": 0.27, "h": 0.15, "of": "ck.dark", "trim": "m.brass", "name": "A box beside the trays", "sub": "For what was found between the pages", "says": "People use what they have at hand to keep their place, and then hand the book in.",
		"in": [{"name": "In the box", "sub": "Each has kept somebody's place", "with": [["leaf", 1], ["beads", 1], ["key", 1]]}]},
]
const LIES := [
	["ink", 11.52, 0.76, 1.58, 0.0, "Ground this morning", 2],
	["pen", -11.45, 4.06, 0.30, 30.0, "It wants cutting", 1],
	["seal", 21.86, 0.98, 6.42, 10.0, "For the outside of things", 1],
	["salt", 26.33, 0.62, 2.97, 20.0, "It was in the pan, to see", 1],
]
const HINTS := {
	"Read further on": {"kind": "use", "id": "ahead", "name": "A line in the white part", "sub": "Something is written there already"},
	"Give it a push": {"kind": "use", "id": "push", "name": "A stool on wheels", "sub": "It runs in two grooves"},
	"Sit down": {"kind": "use", "id": "eleven", "name": "The eleventh seat", "sub": "Its pencil is sharpened with the others, every time"},
	"Rest a finger on the pan": {"kind": "use", "id": "pan", "name": "A pan of the balance", "sub": "Everybody has wanted to"},
	"Rub the nail": {"kind": "use", "id": "nail", "name": "Today's nail", "sub": "The ones before it are brighter"},
	"Look for the keyhole": {"kind": "use", "id": "birds", "name": "Two brass birds", "sub": "There were two hundred"},
	"Try the key": {"kind": "use", "id": "key", "name": "Two brass birds", "sub": "It is about the right size"},
}
const LINES := {"rule": ["Rule"], "pan": ["Pan00"], "stool": ["Stool"], "push": ["Stool"], "birds": ["Bird0", "Bird1"], "key": ["Bird0", "Bird1"]}


## the notes that lie on an arc
static func placed(row: Dictionary) -> Dictionary:
	if row.get("spot", "") == "minutes":
		var c := pol(HC, 5.35, 60.0, Y2 + 1.05)
		return {"p": pol(HC, 4.75, 60.0, Y2 + 1.30), "toward": c, "box": [c.x - 0.30, c.y - 0.10, c.z - 0.30, c.x + 0.30, c.y + 0.14, c.z + 0.30]}
	return {}


static func places() -> Array:
	var stools: Array = []
	var chairs: Array = []
	var all := seat_rows()
	for j in all.size():
		(chairs if j % 4 == 1 else stools).append(all[j])
	var ten: Array = []
	for j in 10:
		var p := pol(HC, SR - 0.02, seat_az(j), Y2)
		ten.append([p.x, p.y, p.z, fposmod(seat_az(j) + 180.0, 360.0)])
	return [
		{"id": "chr.pen", "room": "chr.hall", "name": "The pen", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.505, "at": [[PEN, 0.0, 5.02, 90.0]]},
		{"id": "chr.old", "room": "chr.hall", "name": "A year that has been taken out", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.485, "at": [[10.52, 0.0, -4.35, 90.0]]},
		{"id": "chr.ink", "room": "chr.hall", "name": "The ink, and the index", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.455, "at": [[10.62, 0.0, 0.25, 90.0], [-10.92, GY, -0.05, 270.0]]},
		{"id": "chr.read", "room": "chr.hall", "name": "Beside the paper", "acts": ["WATCH"], "pose": "stand", "h": 0.0, "at": [[1.45, 0.0, -2.60, 262.0], [1.30, 0.0, -7.05, 276.0], [9.50, GY, -1.10, 262.0]]},
		{"id": "chr.evening", "room": "chr.hall", "name": "The benches that go with the pen", "acts": ["WATCH"], "pose": "sit", "h": 0.435, "at": [[3.40, 0.0, 3.55, 272.0], [3.47, 0.0, 4.72, 264.0], [3.66, 0.0, 7.05, 259.0], [-3.50, 0.0, 5.35, 95.0], [-3.61, 0.0, 6.42, 97.0]]},
		{"id": "chr.clerk", "room": "chr.clerks", "name": "The Chroniclers' desks", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.455, "at": stools},
		{"id": "chr.clerkc", "room": "chr.clerks", "name": "The Chroniclers' desks, the better chairs", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.485, "at": chairs},
		{"id": "chr.weigh", "room": "chr.treasury", "name": "The two balances", "acts": ["WORK"], "work": "weigh", "pose": "stand", "h": 0.0, "at": [[TC - 2.75, 0.0, BZ - 1.25, 172.0], [TC + 2.65, 0.0, BZ - 1.20, 187.0]]},
		{"id": "chr.guard", "room": "chr.treasury", "name": "The Treasury's door", "acts": ["GUARD"], "pose": "stand", "h": 0.0, "at": [[15.55, 0.0, -1.42, 140.0], [18.45, 0.0, -1.38, 196.0]]},
		{"id": "chr.eleven", "room": "chr.council", "name": "Ten of the eleven seats", "acts": ["AUDIENCE"], "pose": "sit", "h": 0.50, "at": ten},
		{"id": "chr.hear", "room": "chr.council", "name": "Where one may listen", "acts": ["AUDIENCE"], "pose": "sit", "h": 0.455, "at": hear_rows().slice(0, 13)},
	]


static func stores() -> Array:
	return [
		{"id": "chr.years", "room": "chr.hall", "kind": "the piers of clay", "good": "chronicles", "kg": 60.0, "m3": 0.30, "p": [9.6, 0.0, -7.2], "n": 1},
		{"id": "chr.gold", "room": "chr.treasury", "kind": "thin boxes behind a gate", "good": "gold", "kg": 6.0, "m3": 0.056, "p": [28.6, 1.72, 7.5], "n": 12},
		{"id": "chr.silk", "room": "chr.treasury", "kind": "bolts on shelves", "good": "silk", "kg": 120.0, "m3": 1.10, "p": [14.3, 0.16, 7.5], "n": 52},
		{"id": "chr.saffron", "room": "chr.treasury", "kind": "tins", "good": "saffron", "kg": 4.0, "m3": 0.013, "p": [14.4, 1.72, 12.1], "n": 4},
		{"id": "chr.tea", "room": "chr.treasury", "kind": "cakes sewn into hide", "good": "tea_bricks", "kg": 300.0, "m3": 0.99, "p": [28.6, 0.16, 2.9], "n": 36},
		{"id": "chr.salt", "room": "chr.treasury", "kind": "plates, some of them on edge", "good": "salt", "kg": 400.0, "m3": 0.49, "p": [28.6, 0.16, 3.8], "n": 10},
		{"id": "chr.sutras", "room": "chr.treasury", "kind": "wrapped, on a shelf", "good": "sutras", "kg": 120.0, "m3": 0.39, "p": [14.3, 0.98, 2.9], "n": 26},
		{"id": "chr.paper", "room": "chr.treasury", "kind": "corded bales", "good": "bark_paper", "kg": 400.0, "m3": 2.56, "p": [14.3, 0.16, 12.1], "n": 15},
		{"id": "chr.lenses", "room": "chr.treasury", "kind": "caskets", "good": "lenses", "kg": 20.0, "m3": 0.22, "p": [14.3, 1.72, 2.9], "n": 9},
	]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func rnd(a: float, b := 0.0) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


## the great curve
static func up(x: float) -> float:
	return HH * (1.0 - x * x / (HX * HX))


## a box by its two corners, whichever way round
static func bx(k: Kit, key: String, a: Vector3, b: Vector3, ch := 0.0, skip := "") -> void:
	k.bx(key, minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z), ch, skip)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("ch.wall"):
		return
	var s := func(file: String, lib: String, o: Dictionary) -> ShaderMaterial:
		var f := ShaderMaterial.new()
		f.shader = load("res://longsong/shaders/" + file)
		if lib != "":
			for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
				var t: Texture2D = m.call("tex", lib, q[1])
				if t != null:
					f.set_shader_parameter(q[0], t)
			var a: Color = m.call("avg", lib)
			f.set_shader_parameter("mean_c", Vector3(a.r, a.g, a.b))
		for q: String in o:
			f.set_shader_parameter(q, o[q])
		return f
	# the hall
	LsMats.variant(m, "m.red", "ch.wall", {"tile": 3.4, "tint": "e2d0c4", "gain": 0.95, "sat": 0.36, "gi": Color(0.32, 0.19, 0.15)})
	LsMats.variant(m, "m.lime", "ch.reveal", {"tint": "f0dcc4", "gain": 0.92, "nscale": 0.4, "gi": Color(0.60, 0.52, 0.42)})
	LsMats.variant(m, "m.hone", "ch.sill", {"tint": "d8cabc", "gain": 1.0, "sat": 0.6})
	LsMats.variant(m, "m.lime", "ch.white", {"tint": "f6eee0", "gain": 1.04, "nscale": 0.25, "gi": Color(0.68, 0.63, 0.55)})
	LsMats.variant(m, "m.beamd", "ch.beam", {"gain": 0.92, "rough_mul": 0.8, "gi": Color(0.10, 0.07, 0.05)})
	LsMats.variant(m, "m.beam", "ch.rib", {"tint": "e2b898", "gain": 0.86, "rough_mul": 0.8, "gi": Color(0.18, 0.11, 0.07)})
	LsMats.variant(m, "m.plank", "ch.ceil", {"tint": "e4b890", "gain": 1.16, "gi": Color(0.20, 0.13, 0.09)})
	LsMats.variant(m, "m.plank", "ch.ceil2", {"tint": "c8a084", "gain": 0.70, "gi": Color(0.13, 0.09, 0.06)})
	LsMats.variant(m, "m.lime", "ch.leaf", {"tint": "f0d6a4", "gain": 1.02, "nscale": 0.2, "gi": Color(0.62, 0.50, 0.33)})
	LsMats.variant(m, "m.hone", "ch.hone", {"tint": "c8b6aa", "gain": 0.80, "sat": 0.6})
	LsMats.variant(m, "m.plank", "ch.board", {"tint": "c8a488", "gain": 0.84, "gi": Color(0.14, 0.09, 0.06)})
	LsMats.variant(m, "m.timb", "ch.tread", {"tint": "f0d2b0", "gain": 0.95, "gi": Color(0.30, 0.22, 0.15)})
	LsMats.variant(m, "m.timb", "ch.mark", {"tint": "caa284", "gain": 0.98, "rough_mul": 1.2, "nscale": 0.4, "cast": false})
	LsMats.variant(m, "m.timb", "ch.marko", {"tint": "c49c7e", "gain": 0.80, "rough_mul": 0.9, "nscale": 0.4, "cast": false})
	LsMats.variant(m, "m.pale", "ch.groove", {"tint": "d8b48c", "gain": 0.42})
	LsMats.variant(m, "c.grey", "ch.felt", {"tint": "c9b7a2", "gain": 1.5, "tile": 0.8, "gi": Color(0.20, 0.16, 0.13)})
	LsMats.variant(m, "c.maro", "ch.seam", {"gain": 0.8, "sat": 0.7})
	LsMats.variant(m, "c.maro", "ch.thread", {"tint": "ff6a50", "gain": 1.7, "nscale": 0.2, "cast": false})
	LsMats.variant(m, "m.lime", "ch.sheetb", {"tint": "f0e6d0", "gain": 0.96, "nscale": 0.15, "cast": false})
	LsMats.variant(m, "m.maho", "ch.table", {"tint": "e4bd98", "gain": 1.45, "sat": 0.58, "gi": Color(0.14, 0.085, 0.06)})
	LsMats.variant(m, "m.giltm", "ch.gilt", {"gain": 0.8})
	LsMats.variant(m, "m.brassd", "ch.brassd", {})
	LsMats.variant(m, "m.brassl", "ch.line", {"gain": 1.0, "rough_mul": 1.15, "cast": false})
	LsMats.variant(m, "m.verd", "ch.shade", {"tint": "7c9484", "gain": 0.36, "metal": 0.2, "rough_mul": 0.6})
	LsMats.variant(m, "m.maho", "ch.tea", {"tint": "f0a070", "gain": 1.6, "rough_mul": 0.12, "nscale": 0.0})
	LsMats.variant(m, "m.iron2", "ch.steel", {"tint": "dfe4ea", "gain": 1.9, "rough_mul": 0.6})
	LsMats.variant(m, "m.lacr", "ch.doorr", {"gain": 1.30, "rough_mul": 0.74})
	LsMats.variant(m, "m.parch", "ch.tag", {"tint": "ecdfc4", "gain": 0.9})
	var way := PackedVector4Array()
	for line: Array in [
			[[0.0, -15.6, 0.95], [0.9, -12.6, 0.80], [1.75, -9.6, 0.52], [1.75, 6.6, 0.48], [2.0, 11.4, 0.42]],
			[[12.0, -9.6, 0.80], [6.0, -10.6, 0.62], [1.9, -10.6, 0.60]],
			[[-12.0, -9.0, 0.85], [-6.0, -10.4, 0.62], [-1.8, -11.4, 0.60], [0.6, -12.0, 0.6]],
			[[-2.15, -10.4, 0.42], [-2.15, 6.2, 0.42], [-3.4, 9.8, 0.40]]]:
		for j in line.size():
			way.append(Vector4(float(line[j][0]) + OX, float(line[j][1]) + OZ, 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var ways := way.size()
	way.resize(36)
	LsMats.variant(m, "f.flag", "ch.floor", {"lib": "wood.timber", "lib2": "wood.timber", "grain": 1.0, "slab": Vector2(0.27, 3.3), "tile": 1.7, "tint": "c89a7c", "gain": 0.74, "sat": 0.8, "joint": 0.005, "joint_metal": 0.0, "joint_col": Vector3(0.010, 0.007, 0.006),
		"rough_mul": 0.42, "rough_add": 0.06, "vary": 0.26, "worn": way, "worn_n": ways, "worn_k": 0.8, "worn_to": Vector2(1.5, -0.05), "worn_rag": 0.35, "gi": Color(0.14, 0.09, 0.06)})
	for q: Array in [["ch.scroll", false], ["ch.sheet", true]]:
		m.call("add", q[0], {"mat": s.call("ls_chronicle_scroll.gdshader", "", {"alb": m.call("tex", "paper.parchment", "albedo"), "signs": m.call("signs"), "digits": m.call("digits"), "day": DAY, "ahead": AHEAD, "today": FIRST + 0.7, "bare": q[1]}), "gi": Color(0.74, 0.69, 0.58), "cast": bool(q[1])})
	var ap := Vector3(OX, 49.0, OZ)
	m.call("add", "ch.tube", {"mat": s.call("ls_chronicle_clay.gdshader", "ceramic.terracotta", {"at": ap, "first_z": PIERS[0]}), "gi": Color(0.16, 0.09, 0.06), "cast": false})
	LsMats.variant(m, "ch.tag", "ch.tagt", {"cast": false})      # (eight hundred tubes: the pier behind them throws the shadow)
	LsMats.variant(m, "ch.beam", "ch.beamt", {"cast": false})
	LsMats.variant(m, "ch.board", "ch.knob", {"cast": false})
	m.call("add", "ch.pier", {"mat": s.call("ls_chronicle_clay.gdshader", "ceramic.terracotta", {"at": ap, "first_z": PIERS[0], "body": true, "dark": 0.62}), "gi": Color(0.10, 0.06, 0.04)})
	m.call("add", "ch.cheek", {"mat": s.call("ls_chronicle_cheek.gdshader", "wood.beam", {"R": RR}), "gi": Color(0.16, 0.10, 0.06)})
	# what stands before the north windows
	Flora.materials(m)
	LsMats.variant(m, "m.brick", "nv.brick", {"tint": "e0b89c", "gain": 0.74, "sat": 0.90, "macro_k": 0.8})
	LsMats.variant(m, "m.terra", "nv.terra", {"tint": "d6a68a", "gain": 0.62, "sat": 0.62, "macro_k": 0.8})
	LsMats.variant(m, "m.black", "nv.black", {"cast": false})
	LsMats.variant(m, "m.lime", "nv.lime", {"tint": "efe7d8", "gain": 0.98, "nscale": 0.5, "macro_k": 0.9})
	LsMats.variant(m, "m.gran", "nv.gran", {"gain": 0.9})
	LsMats.variant(m, "m.beamd", "nv.beam", {"gain": 1.1})
	LsMats.variant(m, "m.beam", "nv.wood", {"tint": "e8cdb0", "gain": 1.05})
	LsMats.variant(m, "m.iron", "nv.iron", {})
	LsMats.variant(m, "m.giltm", "nv.gilt", {"gain": 0.9})
	LsMats.variant(m, "m.lime", "nv.snow", {"tint": "dbe2ea", "gain": 1.0, "sat": 0.12, "nscale": 1.3, "tile": 0.9, "macro_k": 0.7})
	LsMats.variant(m, "m.flag", "nv.earth", {"tint": "c8b8a6", "gain": 0.80, "sat": 0.6})
	LsMats.variant(m, "p.pane", "nv.pane", {"energy": 0.07, "skin": Vector3(0.10, 0.085, 0.065), "glow": Vector3(1.0, 0.58, 0.24)})
	LsMats.variant(m, "p.pane", "nv.lantern", {"energy": 0.0, "skin": Vector3(0.055, 0.065, 0.075), "glow": Vector3(1.0, 0.72, 0.42), "lattice": 0.0})
	m.call("add", "nv.cone", {"mat": s.call("ls_chronicle_scales.gdshader", "", {"mid": Vector3(OX, 0.0, OZ - 42.0), "snow": 0.34}), "gi": Color(0.20, 0.09, 0.06)})
	m.call("add", "nv.steam", {"mat": s.call("ls_chronicle_steam.gdshader", "", {}), "gi": Color(0, 0, 0), "cast": false})
	for j in 3:
		m.call("add", "nv.far%d" % j, {"mat": s.call("ls_chronicle_far.gdshader", "", {"band": j * 0.5, "mid": Vector3(OX, 62.0, OZ - 16.0)}), "gi": Color(0, 0, 0), "cast": false})
	# the clerks
	LsMats.variant(m, "m.lime", "ck.lime", {"tint": "f2ead8", "gain": 1.0, "gi": Color(0.64, 0.60, 0.52)})
	LsMats.variant(m, "m.timb", "ck.wood", {"tint": "e8cca8", "gain": 1.0})
	LsMats.variant(m, "m.beam", "ck.dark", {"tint": "dcbc9c", "gain": 0.85})
	LsMats.variant(m, "m.hone", "ck.hone", {})
	for q: Array in [["ck.covg", "a49c8c"], ["ck.covb", "6e5848"], ["ck.covu", "cbb898"]]:      # (what a day-book is bound in: unbleached, grey, and brown where it has been handled)
		LsMats.variant(m, "c.felt", q[0], {"tint": q[1], "gain": 1.5, "tile": 0.5})
	LsMats.variant(m, "c.maro", "ck.tie0", {"sat": 0.8, "gain": 1.3})
	LsMats.variant(m, "c.dark", "ck.tie1", {"gain": 1.2})
	LsMats.variant(m, "f.honey", "ck.floor", {"gain": 1.15, "sat": 0.6})
	# the treasury
	LsMats.variant(m, "m.fort", "ct.stone", {"tint": "c8beb4", "gain": 1.05, "sat": 0.4, "rough_mul": 0.9, "nscale": 0.7, "gi": Color(0.15, 0.13, 0.115)})
	LsMats.variant(m, "m.lime", "ct.lime", {"tint": "f4ead6", "gain": 1.0, "nscale": 0.2, "gi": Color(0.60, 0.54, 0.44)})
	LsMats.variant(m, "f.gran", "ct.floor", {"tint": "b8aca0", "gain": 0.62, "sat": 0.3, "slab": Vector2(1.2, 1.2), "org": Vector2(21.45, OZ), "rough_mul": 0.6, "gi": Color(0.14, 0.12, 0.11)})
	LsMats.variant(m, "m.hone", "ct.hone", {"gain": 0.6})
	LsMats.variant(m, "m.beamd", "ct.wood", {"gain": 1.0})
	LsMats.variant(m, "c.dark", "ct.ink", {"gain": 1.4, "cast": false})
	LsMats.variant(m, "m.redd", "ct.red", {"cast": false})
	LsMats.variant(m, "c.white", "ct.sack", {"tint": "c8b494", "gain": 0.72, "tile": 0.6})
	LsMats.variant(m, "c.wool", "ct.hide", {"tint": "a8805e", "gain": 0.62, "tile": 0.9})
	LsMats.variant(m, "m.brzd", "ct.bronze", {"gain": 1.2})
	LsMats.variant(m, "c.grey", "ct.cloth", {"tint": "9aa0a8", "gain": 1.05})
	LsMats.variant(m, "m.chis", "ct.scar", {"gain": 1.6, "cast": false})
	m.call("add", "ct.mirror", {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "tint": "ffe2b8", "gain": 1.25, "sat": 0.8, "calm": 0.8, "rough_mul": 0.25, "rough_add": 0.04, "nscale": 0.04, "macro_k": 0.1, "gi": Color(0.4, 0.3, 0.14)})
	m.call("add", "ct.limelight", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.90, 0.74), "energy": 9.0, "tile": 0.3, "rim": 0.9})
	m.call("add", "ch.green", {"s": "sn_glow", "lib": "stone.nephrite", "glow": Vector3(0.07, 0.62, 0.22), "energy": 0.62, "tile": 0.4, "rim": 0.40, "lit": 1.0})      # (the twelve shades down the table: glass, and lit)
	m.call("add", "ch.clock", {"mat": s.call("ls_chronicle_clock.gdshader", "", {}), "gi": Color(0.6, 0.55, 0.45), "cast": false})
	m.call("add", "ct.salt", {"mat": s.call("ls_chronicle_salt.gdshader", "", {"lamp": ap + SALTLAMP, "stone": ap + Vector3(28.78, 0.80, 4.13)}), "gi": Color(0.42, 0.20, 0.11)})
	# the council
	LsMats.variant(m, "m.giltm", "co.gilt", {})
	m.call("add", "co.nail", {"mat": s.call("ls_chronicle_nail.gdshader", "", {}), "gi": Color(0.30, 0.20, 0.10), "cast": false})
	LsMats.variant(m, "m.plank", "co.board", {"tint": "c8a488", "gain": 0.66, "gi": Color(0.12, 0.08, 0.055)})
	LsMats.variant(m, "m.plank", "co.ceil", {"tint": "c8a084", "gain": 0.62, "gi": Color(0.11, 0.08, 0.055)})
	LsMats.variant(m, "c.maro", "co.sat", {"gain": 0.72, "sat": 0.7})
	LsMats.variant(m, "c.maro", "co.kept", {"gain": 1.25})
	LsMats.variant(m, "m.redd", "co.pencil", {"gain": 1.3})
	LsMats.variant(m, "m.lime", "co.shell", {"tint": "f4ecdc", "gain": 1.05, "nscale": 0.2, "gi": Color(0.68, 0.64, 0.56)})
	LsMats.variant(m, "m.beam", "co.rib", {"tint": "dcb490", "gain": 0.75, "gi": Color(0.15, 0.10, 0.07)})
	LsMats.variant(m, "m.red", "co.wall", {"tile": 3.4, "tint": "dcc6ba", "gain": 0.75, "sat": 0.4, "gi": Color(0.24, 0.14, 0.11)})
	LsMats.variant(m, "m.beamd", "co.dark", {"gain": 0.9})
	LsMats.variant(m, "m.hone", "co.hone", {})
	LsMats.variant(m, "f.shell", "co.floor", {"tint": "ecdcc0", "gain": 0.62, "sat": 0.6, "slab": Vector2(1.5, 1.5), "org": Vector2(OX, OZ - 2.6), "rough_mul": 0.62, "rough_add": 0.10, "gi": Color(0.50, 0.45, 0.36)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0.0, 0.1, -14.4), 180.0])
	(z.get("spec") as Dictionary)["bounces"] = 22      # (four rooms, each with a volume of its own)
	_shell(k)
	_roof(k)
	_piers(k)
	_gallery(k)
	_flights(k)
	_table(k, m, z)
	_months(k)
	_reel(k)
	_light(k, z)
	_north(k, z)
	_clerks(k, m, z)
	_treasury(k, m, z)
	_council(k, m, z)
	_dress_hall(k, m, z)
	_dress_clerks(k, z)
	_dress_treasury(k, z)
	_dress_council(k, z)
	_leaves(k, m, z)
	_things(k, z)
	z.set_meta("airs", [{"box": AABB(Vector3(-13.0, -0.5, -16.6), Vector3(25.8, 9.2, 33.4)), "fog": 1.1, "exp": 1.10, "sky": true}, {"box": AABB(Vector3(-30.2, -0.5, -16.6), Vector3(17.0, 6.0, 15.0)), "fog": 1.0, "exp": 1.0, "sky": true},
		{"box": AABB(Vector3(12.8, -0.5, -2.8), Vector3(17.5, 9.2, 19.6)), "fog": 2.2, "exp": 1.15}, {"box": AABB(Vector3(-13.0, 8.6, -16.6), Vector3(26.0, 9.4, 27.4)), "fog": 0.7, "exp": 1.0, "sky": true}])


# ------------------------------------------------------------------ THE HALL
## (its north wall: a door and eleven windows, and all their heads lie on one curve)
static func _north_ops() -> Array:
	var tr := ["ch.rib", 0.08, 0.04, true]
	var ops: Array = [{"s": HX, "w": 2.0, "h": 3.0, "rise": 1.8, "y": 0.0, "trim": ["ch.hone", 0.22, 0.06]},
		{"s": HX, "w": 1.15, "y": 3.95, "h": 3.35, "rise": 1.7, "shut": true, "net": "x.quarry", "net_d": 0.62, "trim": tr, "frame": ["ch.beam", 0.06, 0.10, 0.62]}]
	for x: float in [2.55, 4.20, 5.85, 7.50, 9.15]:
		var hd := 7.75 * (1.0 - pow(x / 11.2, 2.0))
		for e: float in [-1.0, 1.0]:
			ops.append({"s": HX + e * x, "w": 1.12, "y": 1.10, "h": hd - 1.10, "rise": minf(1.7, (hd - 1.10) * 0.72), "shut": true, "net": "x.quarry", "net_d": 0.62, "trim": tr, "frame": ["ch.beam", 0.06, 0.10, 0.62]})
	return ops


# ------------------------------------------------------------------ WHAT THE NORTH WINDOWS LOOK AT
const AC := Vector2(0, -42.0)           # the Assembly's middle ...
const AR := 24.67                       # ... its drum
const YARD := -0.62                     # the two small yards between it and this house
const WALLZ := -21.0                    # ... and their north wall
const WALLT := 4.35


## The Assembly stands so near that from a sill one could touch it. What is really there has no light in here but a thin ambient; so a skin of it is drawn again, two fingers
## before it, in this zone's own layer, and beside it what there is room for: two yards, a wall, a tree, and over the wall the valley. The lamps that stand for the sky out there
## shine on it and on nothing else (Kit.STANDS), and it is the shade of the roof itself that wanders over the Council's floor.
static func _north(k: Kit, z: Variant) -> void:
	(z.get("spec") as Dictionary)["out"] = false
	var q := k.part(k.stands("far_drum"), 0.0)
	# the drum: brick, half columns, and four windows with a light behind them
	var run := F.Drum.new(AC, AR, 137.0, 223.0, YARD - 0.6, 0.0, 3.75)
	var ops: Array = []
	for az: float in [150.0, 165.0, 195.0, 210.0]:
		ops.append({"s": run.at(az), "w": 2.3, "y": 1.0, "h": 3.5, "rise": 2.5, "deep": 0.22, "fill": "nv.pane", "fill_d": 0.22, "net": "x.glass", "net_d": 0.15, "net_y": 1.2, "frame": ["nv.beam", 0.085, 0.10, 0.15], "shut": true})
	M.wall(q, "nv.brick", run, 0.24, YARD - 0.6, 8.1, ops, {"solid": false, "revkey": "nv.terra", "sillkey": "nv.gran"})
	for op: Dictionary in ops:
		M.band(q, "nv.terra", run, op, 0.0, 0.16, -0.10, 0.0, true, 0.0)
		M.band(q, "nv.black", run, op, 0.16, 0.44, -0.03, 0.0, true, 0.0)
	for j in 6:
		q.push(run.on(run.at(142.5 + 15.0 * j), 0.0))
		q.bx("nv.brick", -0.38, YARD - 0.6, -0.05, 0.38, 6.80, 0.26, 0.0, "bn")
		q.bx("nv.gran", -0.50, YARD - 0.6, -0.05, 0.50, YARD + 0.55, 0.36, 0.03, "bn")
		q.bx("nv.terra", -0.48, 5.30, -0.05, 0.48, 5.70, 0.36, 0.02, "n")
		q.pop()
	P.strip(q, "m.glyphs", run, 5.75, 6.55, 0.05)
	P.mould(q, "nv.terra", run, 5.50, P.cornice(0.2, 0.14))
	P.mould(q, "nv.terra", run, 6.95, P.cornice(0.9, 0.62))
	q.push(Transform3D(Basis.IDENTITY, Vector3(AC.x, 0, AC.y)))
	q.lathe("nv.beam", PackedVector2Array([V(24.5, 8.00), V(26.12, 7.84), V(26.12, 7.84), V(26.12, 8.04)]), 30, PI * 0.5 - 0.80, PI * 0.5 + 0.80)
	for j in 45:      # (the rafters' ends, under the eaves)
		var a := deg_to_rad(180.0 + 2.0 * (j - 22))
		q.push(Transform3D(Basis(Vector3.UP, PI - a), Vector3(sin(a) * 25.3, 7.80, -cos(a) * 25.3)))
		q.bx("nv.beam", -0.055, -0.07, -0.66, 0.055, 0.07, 0.72, 0.012, "")
		q.pop()
	q.pop()
	# on the sill across from the third window: a board, and grain on it. It is not the Assembly that puts it there
	q.push(run.on(run.at(195.0), 1.02))
	q.bx("nv.beam", -0.30, 0.0, 0.02, 0.24, 0.022, 0.30, 0.004, "")
	q.lathe_at("nv.terra", V(-0.08, 0.16), PackedVector2Array([V(0.0, 0.022), V(0.080, 0.022), V(0.098, 0.052), V(0.09, 0.052), V(0.07, 0.026), V(0.0, 0.026)]), 16)
	q.pop()
	_cone_of_it(k)
	_yards(k)
	_far_ridges(k)
	k.put("far_drum", Transform3D.IDENTITY)
	k.put("far_roof", Transform3D.IDENTITY)
	k.put("far_yard", Transform3D.IDENTITY)
	k.put("far_ridge", Transform3D.IDENTITY)
	# a pear, before the clerks' window. It has flowered since the week in which nobody had time to look
	k.put(k.stands(Flora.pear(k, 1)), Transform3D(Basis(Vector3.UP, 2.1).scaled(Vector3(0.92, 0.98, 0.92)), Vector3(-20.05, YARD, -18.45)))
	k.put(Flora.petals(k, 5, 2.0, 170), k.at(Vector3(-20.2, YARD + 0.004, -18.45)))
	k.put(Flora.petals(k, 6, 1.5, 60), k.at(Vector3(-22.3, YARD + 0.004, -18.0)))
	# its lamps
	var cool := Color(0.76, 0.86, 1.0)
	for o: Array in [[Vector3(0, 34.0, -15.5), Vector3(0, -0.22, -1), 52.0, 30.0, 0.32, 62.0], [Vector3(-19.5, 9.5, -17.4), Vector3(0.10, -1, -0.50), 15.0, 3.6, 0.50, 17.0],
			[Vector3(19.5, 9.5, -17.4), Vector3(-0.10, -1, -0.50), 15.0, 3.6, 0.50, 17.0], [Vector3(-9.8, 7.6, -17.0), Vector3(0.25, -1, -0.55), 5.6, 0.8, 0.55, 12.0],
			[Vector3(9.8, 7.6, -17.0), Vector3(-0.25, -1, -0.55), 5.6, 0.8, 0.55, 12.0]]:      # (each looks away from the rooms: people are lit by whatever reaches them)
		var l: Light3D = z.area(o[0], o[1], o[2], o[3], cool, o[4], o[5], {"att": 0.8, "gi": 0.0, "fog": 0.0, "spec": 0.35, "nogi": true, "stands": "the sky out there"})
		l.light_cull_mask = Kit.STANDS
		z.lit(l, "day", 0.02)
	var sun: SpotLight3D = z.sun("RoofSun", Vector3(0, 14.0, -30.0), 31.0, 3.0, {"az": Vector2(-200, 200), "reach": 70.0, "soft": 0.10, "bounce": 0.0})
	sun.light_cull_mask = Kit.STANDS
	sun.shadow_caster_mask = Kit.STANDS
	# after dark: a wick in the yard wall, straight across from the clerks' middle bar
	z.lit(z.omni(Vector3(CX - 1.6, 1.62, WALLZ + 0.34), Color(1.0, 0.66, 0.34), 1.2, 5.0, {"att": 1.2, "fog": 0.0, "nogi": true, "spec": 0.3}), "night", 0.0)
	var host: Node = z.host
	host.call("with_day", "nv.pane", "energy", 0.07, 0.85)
	host.call("with_day", "nv.lantern", "energy", 0.0, 1.6)
	host.call("with_day", "nv.steam", "up", 1.0, 0.0)
	var mats: Array = []
	for j in 3:
		mats.append((z.get("mats") as RefCounted).call("mat", "nv.far%d" % j))
		host.call("with_day", "nv.far%d" % j, "up", 1.0, 0.0)
	var steam := (z.get("mats") as RefCounted).call("mat", "nv.steam") as ShaderMaterial
	var st := {"t": 0.0, "own": false}
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) > 0.0:
			return
		st["t"] = 1.0
		if not bool(st["own"]):      # (the rooms' own suns must not shine on it a second time: it leaves their layer, and only its lamps know it)
			st["own"] = true
			for g: Node in (z as Node3D).get_children():
				if g is GeometryInstance3D and ((g.name as String).begins_with("P_far_") or (g.name as String).begins_with("P_tr_pear")):
					(g as GeometryInstance3D).layers = Kit.STANDS
		var h := float(host.get("sim_hour"))
		steam.set_shader_parameter("cold", 0.34 + 0.46 * exp(-pow((h - 7.4) / 1.9, 2.0)))
		var sky: Variant = host.get("sky")
		if sky == null or not (sky.get("look_now") is Dictionary) or not (sky.get("look_now") as Dictionary).has("fogC"):
			return
		var c: Array = Array((sky.get("look_now") as Dictionary)["fogC"])
		var col := Color(c[0], c[1], c[2]).srgb_to_linear()
		for f: ShaderMaterial in mats:
			f.set_shader_parameter("air", Vector3(col.r, col.g, col.b))
			f.set_shader_parameter("sun", host.get("sun_dir")))


static func roof_y(r: float) -> float:
	return 8.02 + (26.1 - r) * 0.2533 if r > 24.6 else 8.40 + (24.6 - r) * 0.92


static func _cone_of_it(k: Kit) -> void:
	var q := k.part(k.stands("far_roof"), 0.0)
	q.push(Transform3D(Basis.IDENTITY, Vector3(AC.x, 0.0, AC.y)))
	# three rows of scales to a course (ls_chronicle_scales.gdshader counts them the same way)
	var out := PackedVector2Array()
	var back := PackedVector2Array()
	for j in 51:
		var ra := 26.1 - 0.4416 * j
		var rb := maxf(ra - 0.4416, 3.75)
		var a := V(ra, roof_y(ra))
		var b := V(rb, roof_y(rb))
		var n := V(b.y - a.y, a.x - b.x).normalized()
		out.append_array([a + n * 0.075, a + n * 0.075, b + n * 0.030, b + n * 0.030])
		if j % 5 == 0:
			back.append(a - n * 0.16)
	back.append(V(3.6, roof_y(3.75) - 0.2))
	q.lathe("nv.cone", out, 104, PI * 0.5 - 1.95, PI * 0.5 + 1.95)
	q.lathe("nv.beam", back, 40, PI * 0.5 - 1.95, PI * 0.5 + 1.95, true)      # (its inside: what the sun throws the roof's shade with)
	var line := PackedVector3Array()
	for r: float in [26.12, 24.6, 17.6, 10.6, 3.75]:
		line.append(Vector3(0, roof_y(r) + 0.06, r + 0.04))
	for j in range(-7, 8):
		q.push(Transform3D(Basis(Vector3.UP, TAU * j / 24.0), Vector3.ZERO))
		q.tube("nv.terra", line, 0.135, 8, true)
		q.pop()
	# dormers, in two rings: air for the timbers. Warm air comes out at them
	for ring: Array in [[11.6, 0.5], [17.4, 0.0]]:
		var r := 24.6 - (float(ring[0]) - 8.40) / 0.92
		for j in range(-4, 5):
			var a := TAU * (j + float(ring[1])) / 12.0
			if absf(a) > 1.9:
				continue
			q.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * r, ring[0], cos(a) * r)))
			_dormer(q)
			if absf(a) < 1.45:
				q.panel("nv.steam", Vector3(-0.9, 0.35, 0.36), Vector3(1.9, 0.35, 0.36), Vector3(1.9, 4.0, 0.2), Vector3(-0.9, 4.0, 0.2), Vector3.BACK)
			q.pop()
	# the lantern: posts, and glass between them; a cap of its own, and on that what every roof here ends in
	var y := roof_y(3.75)
	q.lathe("nv.terra", PackedVector2Array([V(3.98, y - 0.35), V(4.05, y + 0.12), V(3.75, y + 0.30), V(3.75, y + 0.30), V(2.6, y + 0.34)]), 40)
	q.lathe("nv.lantern", PackedVector2Array([V(2.72, y + 0.3), V(2.72, 29.80)]), 32)
	for j in 16:
		var a := TAU * j / 16.0
		q.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * 3.12, y + 0.3, cos(a) * 3.12)))
		q.bx("nv.beam", -0.09, 0.0, -0.09, 0.09, 2.2, 0.09, 0.0, "tb")
		q.pop()
	var cap := PackedVector2Array([V(2.7, 29.72), V(4.28, 29.62), V(4.28, 29.62)])
	for j in 9:
		var a := V(lerpf(4.28, 0.30, j / 9.0), lerpf(29.80, 33.65, j / 9.0))
		var b := V(lerpf(4.28, 0.30, (j + 1) / 9.0), lerpf(29.80, 33.65, (j + 1) / 9.0))
		cap.append_array([a, a, b + V(-0.02, 0.0), b + V(-0.02, 0.0)])
	q.lathe("nv.terra", cap, 40)
	q.lathe("nv.gilt", PackedVector2Array([V(0.62, 33.4), V(0.55, 33.75), V(0.22, 34.0), V(0.13, 34.5), V(0.42, 35.2), V(0.50, 35.7), V(0.30, 36.4), V(0.09, 37.0), V(0.03, 38.1), V(0.0, 38.2)]), 20)
	q.pop()


static func _dormer(q: Kit) -> void:
	var n := 12
	var f := PackedVector3Array()
	var b := PackedVector3Array()
	var g := PackedVector3Array()
	var h := PackedVector3Array()
	for i in n + 1:
		var u := -1.0 + 2.0 * i / n
		var y := 1.05 * (1.0 - u * u)
		f.append(Vector3(u * 0.52, y, 0.34))
		g.append(Vector3(u * 0.40, y * 0.82, 0.34))
		h.append(Vector3(u * 0.40, y * 0.82, 0.12))
		b.append(Vector3(u * 0.52, y, -1.08 * y - 0.1))
	q.sheet("nv.terra", [f, b], false, 1.0, true)
	q.sheet("nv.terra", [g, f], false, 1.0, true)
	q.sheet("nv.terra", [h, g], false, 1.0, true)
	q.face("nv.black", h, Vector3.BACK)
	for y: float in [0.16, 0.34, 0.52, 0.69]:
		var w := 0.40 * sqrt(maxf(1.0 - y / 0.861, 0.0))
		q.push(Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(0, y, 0.22)))
		q.bx("nv.beam", -w, -0.010, -0.07, w, 0.010, 0.07, 0.0, "ew")
		q.pop()
	q.bx("nv.terra", -0.58, -0.10, -0.2, 0.58, 0.02, 0.46, 0.01, "")


## the yards: swept earth, a white wall, and in the corner that has not seen the sun since autumn the last of the snow
static func _yards(k: Kit) -> void:
	var q := k.part(k.stands("far_yard"), 0.0)
	for e: float in [-1.0, 1.0]:
		var xa := e * 30.4
		var xb := e * 12.3
		var run := M.Flat.new(V(minf(xa, xb), WALLZ), V(maxf(xa, xb), WALLZ), V(e * 20.0, 0.0))
		var niche := {"s": run.L * 0.5, "w": 0.34, "h": 0.46, "y": 1.30, "rise": 0.24, "deep": 0.18, "fill": "nv.black", "fill_d": 0.18}
		if e < 0.0:
			niche["s"] = CX - 1.6 - minf(xa, xb)
		M.wall(q, "nv.lime", run, 0.36, YARD - 0.4, WALLT, [niche], {"solid": false, "revkey": "nv.lime", "sillkey": "nv.gran", "cap": "nv.gran", "back": false})
		P.mould(q, "nv.terra", run, YARD, P.skirting(0.55, 0.05))
		q.bx("nv.gran", minf(xa, xb), WALLT, WALLZ - 0.46, maxf(xa, xb), WALLT + 0.10, WALLZ + 0.10, 0.03, "ew")
		for j in 60:      # (tiles on the coping, laid like fish)
			var x := lerpf(xa, xb, (j + 0.5) / 60.0)
			q.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(x, WALLT + 0.20, WALLZ - 0.02)))
			q.bx("nv.terra", -0.146, -0.012, -0.20, 0.146, 0.012, 0.22, 0.008, "")
			q.pop()
		q.tube("nv.terra", PackedVector3Array([Vector3(xa, WALLT + 0.31, WALLZ - 0.20), Vector3(xb, WALLT + 0.31, WALLZ - 0.20)]), 0.075, 8)
		var w2 := M.Flat.new(V(xa, WALLZ), V(xa, HN - 1.0), V(e * 20.0, -18.0))
		M.wall(q, "nv.lime", w2, 0.3, YARD - 0.4, WALLT, [], {"solid": false})
		# the ground
		var rows: Array = []
		for i in 7:
			var row := PackedVector3Array()
			for j in 25:
				var x := lerpf(e * 6.0, xa, j / 24.0)
				var zz := lerpf(HN - 0.98, WALLZ, i / 6.0)
				row.append(Vector3(x, YARD + 0.03 * sin(x * 1.3 + i) * sin(i * 1.7) - 0.02, zz))
			rows.append(row)
		q.sheet("nv.earth", rows, false, 1.0 if (rows[0][1] - rows[0][0]).cross(rows[1][0] - rows[0][0]).y > 0.0 else -1.0)
		# old snow
		var sn: Array = []
		for i in 9:
			var row := PackedVector3Array()
			for j in 25:
				var u := j / 24.0
				var v := i / 8.0
				var x := lerpf(xa, xa - e * (6.5 if e > 0.0 else 4.2), u)
				var d := 0.10 + (1.25 + 0.5 * sin(u * 7.0) + 0.35 * sin(u * 17.0)) * (1.0 - pow(u, 3.0)) * v
				var y := YARD - 0.03 + (0.50 + 0.12 * sin(u * 9.0 + 1.0) + 0.05 * sin(u * 31.0)) * (1.0 - u * u) * pow(1.0 - v, 1.4) * (0.65 + 0.35 * rnd(j * 3.0, i))
				row.append(Vector3(x, y, WALLZ + d))
			sn.append(row)
		q.sheet("nv.snow", sn, false, 1.0 if (sn[1][3] - sn[0][3]).cross(sn[1][4] - sn[1][3]).y > 0.0 else -1.0, true)
	# what stands about in them: a butt for the rain, a broom, a ladder that is wanted in autumn; on the other side the clerks' wood
	q.push(q.at(Vector3(-25.6, YARD, WALLZ + 0.62)))
	q.lathe("nv.beam", PackedVector2Array([V(0.0, 0.0), V(0.30, 0.0), V(0.37, 0.42), V(0.34, 0.86), V(0.34, 0.86), V(0.31, 0.86), V(0.31, 0.74), V(0.0, 0.74)]), 20)
	for y: float in [0.14, 0.44, 0.74]:
		q.lathe("nv.iron", PackedVector2Array([V(0.322 + 0.05 * sin(y * 3.4), y - 0.02), V(0.345 + 0.05 * sin(y * 3.4), y - 0.018), V(0.345 + 0.05 * sin(y * 3.4), y + 0.018), V(0.322 + 0.05 * sin(y * 3.4), y + 0.02)]), 20)
	q.pop()
	for s: float in [-0.24, 0.24]:
		q.tube("nv.beam", PackedVector3Array([Vector3(-23.9 + s, YARD, WALLZ + 0.95), Vector3(-23.9 + s * 0.8, YARD + 4.1, WALLZ + 0.10)]), 0.032, 7, true)
	for j in 11:
		var t := (j + 0.7) / 11.6
		q.tube("nv.beam", PackedVector3Array([Vector3(-24.14 + 0.05 * t, YARD + 4.1 * t, WALLZ + 0.95 - 0.85 * t), Vector3(-23.66 - 0.05 * t, YARD + 4.1 * t, WALLZ + 0.95 - 0.85 * t)]), 0.018, 6)
	for i in 7:
		for j in 13 - i % 2:
			q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(15.8 + 0.17 * j + 0.085 * (i % 2), YARD + 0.09 + 0.148 * i, WALLZ + 0.10)))
			q.lathe("nv.wood", PackedVector2Array([V(0.0, 0.0), V(0.07 + 0.012 * rnd(i, j), 0.0), V(0.075, 0.46 + 0.06 * rnd(j, i)), V(0.0, 0.46 + 0.06 * rnd(j, i))]), 8)
			q.pop()
	# the lamp's own niche: a saucer, and what drips from it
	q.lathe_at("nv.terra", V(CX - 1.6, WALLZ - 0.02), PackedVector2Array([V(0.0, 1.302), V(0.05, 1.302), V(0.085, 1.345), V(0.078, 1.348), V(0.045, 1.318), V(0.0, 1.318)]), 16)
	q.lathe_at("g.oil", V(CX - 1.6, WALLZ - 0.02), PackedVector2Array([V(0.0, 1.335), V(0.010, 1.350), V(0.007, 1.375), V(0.0, 1.400)]), 8)


## where the valley's ridges stand, as one sees them from the Council's window: asked of the land itself, in three rows, near to far
static func _far_ridges(k: Kit) -> void:
	var q := k.part("far_ridge", 0.0)
	if not Land.load_data():
		q.bx("nv.far0", -1.0, 12.0, -170.0, 1.0, 12.1, -169.9)
		return
	var eye := Vector3(OX, 49.0 + 13.0, OZ - 16.0)
	var bands := [[160.0, 900.0, 22.0], [900.0, 3200.0, 55.0], [3200.0, 15000.0, 200.0]]
	for b in 3:
		var top := PackedVector3Array()
		var low := PackedVector3Array()
		var far := 150.0 + 25.0 * b
		for j in 181:
			var a := deg_to_rad(-90.0 + j)
			var d: float = bands[b][0]
			var el := -0.30
			while d < float(bands[b][1]):
				el = maxf(el, (Land.valley(eye.x + sin(a) * d, eye.z - cos(a) * d) - eye.y) / d)
				d += float(bands[b][2]) * (1.0 + d / 6000.0)
			top.append(Vector3(sin(a) * far, 13.0 + far * el, -16.0 - cos(a) * far))
			low.append(Vector3(sin(a) * far, 13.0 + far * (-0.75 if b == 0 else -0.35), -16.0 - cos(a) * far))
		q.sheet("nv.far%d" % b, [top, low], false, 1.0, true)
	k.shadeless("far_ridge")


static func _shell(k: Kit) -> void:
	var c := V(0, 0)
	# the floor: boards that run with the year. Along the side the pen sits on, two of them have been worn into slots
	var gx: Array = [PEN - 0.185, PEN - 0.135, PEN + 0.135, PEN + 0.185]
	var gz := TN + (AHEAD + 1.0) * DAY + 0.45      # (they go a little way past the line)
	k.flat("ch.floor", R(-HX, HN, HX, TN - 0.5), 0.0)
	k.flat("ch.floor", R(-HX, gz, HX, HS), 0.0)
	k.flat("ch.floor", R(-HX, TN - 0.5, gx[0], gz), 0.0)
	k.flat("ch.floor", R(gx[1], TN - 0.5, gx[2], gz), 0.0)
	k.flat("ch.floor", R(gx[3], TN - 0.5, HX, gz), 0.0)
	for j in 2:
		var a: float = gx[j * 2]
		var b: float = gx[j * 2 + 1]
		k.flat("ch.groove", R(a, TN - 0.5, b, gz), -0.013)
		for x: float in [a, b]:
			k.quad("ch.groove", Vector3(x, -0.013, TN - 0.5), Vector3(x, -0.013, gz), Vector3(x, 0.0, gz), Vector3(x, 0.0, TN - 0.5), Vector3(1.0 if x == a else -1.0, 0, 0))
		for zz: float in [TN - 0.5, gz]:
			k.quad("ch.groove", Vector3(a, -0.013, zz), Vector3(b, -0.013, zz), Vector3(b, 0.0, zz), Vector3(a, 0.0, zz), Vector3(0, 0, 1.0 if zz < 0.0 else -1.0))
	k.sol_floor(R(-HX - 0.80, HN - 1.0, HX + 0.8, HS + 0.8), 0.0, 0.6)
	k.sol_floor(R(-HX - 1.6, -10.4, -HX - 0.7, -7.6), 0.0, 0.6)
	# its four walls
	var n := M.Flat.new(V(-HX, HN), V(HX, HN), c)
	M.wall(k, "ch.wall", n, 1.0, 0.0, HH, _north_ops(), {"revkey": "ch.reveal", "sillkey": "ch.sill", "back": true})
	var s := M.Flat.new(V(HX, HS), V(-HX, HS), c)
	M.wall(k, "ch.white", s, 0.8, 0.0, HH, [])
	var w1 := M.Flat.new(V(-HX, HN), V(-HX, -2.0), c)
	M.wall(k, "ch.wall", w1, 1.5, 0.0, GCEIL, [{"s": 6.6, "w": 2.0, "h": 2.8, "rise": 1.6, "y": 0.0, "trim": ["ch.hone", 0.18, 0.05]}], {"revkey": "ck.lime", "sillkey": "ch.hone", "back": true, "backkey": "ck.lime"})
	var w2 := M.Flat.new(V(-HX, -2.0), V(-HX, HS), c)
	M.wall(k, "ch.wall", w2, 0.8, 0.0, GCEIL, [{"s": 7.0, "w": 0.95, "h": 2.1, "rise": 0.7, "y": 0.0, "trim": ["ch.hone", 0.12, 0.04]}], {"revkey": "ch.wall", "sillkey": "ch.hone"})
	var e1 := M.Flat.new(V(HX, HN), V(HX, HS), c)
	M.wall(k, "ch.wall", e1, 0.8, 0.0, GCEIL, [{"s": 6.0, "w": 1.8, "h": 2.8, "rise": 1.6, "y": 0.0, "trim": ["ch.hone", 0.18, 0.05]}], {"revkey": "ch.wall", "sillkey": "ch.hone"})
	P.mould(k, "ch.beam", n, 0.0, P.skirting(0.34, 0.06), [V(HX - 1.22, HX + 1.22)])
	P.mould(k, "ch.hone", s, 0.0, P.skirting(0.34, 0.06))
	P.mould(k, "ch.beam", w1, 0.0, P.skirting(0.34, 0.06), [V(5.42, 7.78)])
	P.mould(k, "ch.beam", w2, 0.0, P.skirting(0.34, 0.06), [V(6.40, 7.60)])
	P.mould(k, "ch.beam", e1, 0.0, P.skirting(0.34, 0.06), [V(4.92, 7.08)])


## one curve from the foot of one long wall to the foot of the other: whole at the two ends of the hall; between them the piers stand in its place as far up as it is steep
static func _roof(k: Kit) -> void:
	var f := 0.5 - EAVE / (2.0 * HX)
	var g := 0.5 - 1.55 / (2.0 * HX)
	M.vault(k, "ch.ceil", V(0, HN), V(0, HS), 2.0 * HX, 0.0, HH, {"from": f, "to": g, "n": 12, "m": 6})
	M.vault(k, "ch.leaf", V(0, HN), V(0, HS), 2.0 * HX, 0.0, HH, {"from": g, "to": 1.0 - g, "n": 8, "m": 6})
	M.vault(k, "ch.ceil", V(0, HN), V(0, HS), 2.0 * HX, 0.0, HH, {"from": 1.0 - g, "to": 1.0 - f, "n": 12, "m": 6})
	for z: float in RIBS:
		var ends := z < -10.0 or z > 12.0
		M.rib(k, "ch.rib", Vector3(0, 0, z), Vector3.RIGHT, 2.0 * HX - 0.8, HH - 0.30, 0.38, 0.32, {"line": "ch.gilt", "n": 44, "solid": ends, "top": true})
	# between two of them, two lighter ones; and along the hall, battens
	for j in RIBS.size() - 1:
		for q in 2:
			_bow(k, "ch.beam", lerpf(RIBS[j], RIBS[j + 1], (q + 1) / 3.0), 0.12, 0.13)
	for z: float in [HN + 0.09, HS - 0.09]:
		_bow(k, "ch.beam", z, 0.18, 0.16)
	for e: float in [-1.0, 1.0]:
		for x: float in [1.55, 3.10, 4.65]:
			k.push(Transform3D(Basis(Vector3.BACK, atan2(-2.0 * HH * e * x / (HX * HX), 1.0)), Vector3(e * x, up(x), 0)))
			var h := 0.15 if x < 2.0 else 0.08
			k.bx("ch.rib" if x < 2.0 else "ch.beam", -0.07 if x < 2.0 else -0.045, -h, HN, 0.07 if x < 2.0 else 0.045, 0.02, HS, 0.008, "tns")
			if x < 2.0:
				k.bx("ch.gilt", -0.010, -h - 0.006, HN, 0.010, -h + 0.004, HS, 0.0, "tns")
			k.pop()
		# what the curve ends on, and the galleries' own ceiling behind it
		bx(k, "ch.beam", Vector3(e * (EAVE - 0.04), 5.92, HN), Vector3(e * (EAVE + 0.32), GCEIL, HS), 0.012, "ns")
		k.flat("ch.ceil2", R(minf(e * (EAVE + 0.3), e * HX), HN, maxf(e * (EAVE + 0.3), e * HX), HS), GCEIL, false)
		var z := HN + 0.45
		while z < HS:
			if not RIBS.any(func(q: float) -> bool: return absf(q - z) < 0.30):
				bx(k, "ch.beam", Vector3(e * (EAVE + 0.30), GCEIL - 0.17, z - 0.055), Vector3(e * HX, GCEIL, z + 0.055), 0.006, "tew")
			z += 0.8667
		for q: float in RIBS:
			bx(k, "ch.rib", Vector3(e * (EAVE + 0.10), GCEIL - 0.38, q - 0.17), Vector3(e * HX, GCEIL, q + 0.17), 0.012, "tew")
			bx(k, "ch.rib", Vector3(e * (HX - 0.44), GCEIL - 0.68, q - 0.13), Vector3(e * HX, GCEIL - 0.37, q + 0.13), 0.03, "t")
		bx(k, "ch.beam", Vector3(e * (HX - 0.10), GCEIL - 0.30, HN), Vector3(e * HX, GCEIL - 0.12, HS), 0.01, "nst")


## a light rib under the boards, from eave to eave
static func _bow(k: Kit, key: String, z: float, b: float, d: float) -> void:
	var n := 22
	for j in n:
		var x0 := lerpf(-EAVE, EAVE, float(j) / n)
		var x1 := lerpf(-EAVE, EAVE, float(j + 1) / n)
		var n0 := Vector3(-2.0 * HH * x0 / (HX * HX), -1.0, 0).normalized()
		var n1 := Vector3(-2.0 * HH * x1 / (HX * HX), -1.0, 0).normalized()
		var a := Vector3(x0, up(x0), z) + n0 * d
		var c := Vector3(x1, up(x1), z) + n1 * d
		var h := Vector3(0, 0, b * 0.5)
		M.q4(k, key, [a - h, c - h, c + h, a + h], [n0, n1, n1, n0], [V(x0, 0), V(x1, 0), V(x1, -b), V(x0, -b)])
		for e: float in [-1.0, 1.0]:
			M.q4(k, key, [a + h * e, c + h * e, Vector3(x1, up(x1), z) + h * e, Vector3(x0, up(x0), z) + h * e], [Vector3(0, 0, e), Vector3(0, 0, e), Vector3(0, 0, e), Vector3(0, 0, e)], [V(x0, 0), V(x1, 0), V(x1, -d), V(x0, -d)])


## where a year lies: pier 0..7, row 0..9 from the floor, place 0..9 from the nave
static func tube_at(c: int, row: int, i: int) -> Vector3:
	var e := 1.0 if c % 2 == 0 else -1.0
	return Vector3(e * (PX + 0.118 + (row % 2) * 0.125 + i * 0.25), 0.5 + 0.118 + row * 0.2165, PIERS[c / 2])


## EIGHT PIERS, a hundred years in each: clay tubes, ten rows of ten. Four are open, and light goes through them
static func _piers(k: Kit) -> void:
	var nm := "ch_tube"
	var p := k.part(nm, 0.0)
	for e: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * e), Vector3(0, 0, e * 0.50)))      # (y points out of the end)
		p.lathe("ch.tube", PackedVector2Array([V(0.1175, -0.02), V(0.1175, 0.035), V(0.1175, 0.035), V(0.099, 0.035), V(0.099, 0.035), V(0.099, -0.045)]), 14)
		p.lathe("ch.pier", PackedVector2Array([V(0.099, -0.045), V(0.0, -0.045)]), 10)
		p.pop()
	# (what is in the end of it is seen from near only: a ring, a knob to draw it out by, a label)
	var d := k.part("ch_tubek", 17.0)
	for e: float in [-1.0, 1.0]:
		d.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * e), Vector3(0, 0, e * 0.50)))
		d.lathe("ch.tagt", PackedVector2Array([V(0.082, -0.030), V(0.030, -0.030)]), 12)
		d.lathe("ch.beamt", PackedVector2Array([V(0.099, -0.044), V(0.082, -0.044), V(0.082, -0.030)]), 12)
		d.lathe("ch.knob", PackedVector2Array([V(0.030, -0.030), V(0.026, 0.012), V(0.033, 0.026), V(0.020, 0.040), V(0.0, 0.040)]), 8)
		d.pop()
	d.quad("ch.tagt", Vector3(-0.016, -0.075, 0.545), Vector3(0.016, -0.075, 0.545), Vector3(0.012, -0.004, 0.538), Vector3(-0.012, -0.004, 0.538), Vector3.BACK)
	for c in 8:
		var e := 1.0 if c % 2 == 0 else -1.0
		var z: float = PIERS[c / 2]
		bx(k, "ch.hone", Vector3(e * (PX - 0.10), 0, z - 0.62), Vector3(e * HX, 0.43, z + 0.62), 0.025, "b")
		bx(k, "ch.beam", Vector3(e * (PX - 0.04), 0.43, z - 0.56), Vector3(e * HX, 0.50, z + 0.56), 0.01, "b")
		var lid := 2.72 if c < 7 else 0.5 + 0.118 + 9.0 * 0.2165 - 0.112
		bx(k, "ch.pier", Vector3(e * (PX + 0.13), 0.50, z - 0.50), Vector3(e * HX, lid, z + 0.50), 0.0, "tb")
		if c == 7:
			bx(k, "ch.pier", Vector3(e * (PX + 0.243 + 4.0 * 0.25), lid, z - 0.50), Vector3(e * HX, 2.72, z + 0.50), 0.0, "tb")
		k.sol_box(minf(e * PX, e * HX), 0.0, z - 0.56, maxf(e * PX, e * HX), GY, z + 0.56)
		for row in 10:
			for i in 10:
				var q := tube_at(c, row, i)
				if c == 7 and row == 9 and i < 4:
					_open(k, q, lid)
					continue
				var how := k.at(q, (PI if (row * 7 + i * 3 + c) % 2 == 0 else 0.0))
				k.put(nm, how)
				k.put("ch_tubek", how)
			# (toward the nave one sees them from the side, laid like logs)
			var a := tube_at(c, row, 0)
			if c == 7 and row == 9:
				continue
			var rows: Array = []
			for zz: float in [z - 0.50, z + 0.50]:
				var line := PackedVector3Array()
				for j in 9:
					var t := PI * (j / 8.0) - PI * 0.5
					line.append(Vector3(a.x - e * cos(t) * 0.1175, a.y + sin(t) * 0.1175, zz))
				rows.append(line)
			_skin(k, "ch.pier", rows, Vector3(-e, 0, 0))
		# its lid, and which hundred it is: so many of eight lamps are lit, in brass
		bx(k, "ch.beam", Vector3(e * (PX - 0.10), 2.72, z - 0.60), Vector3(e * HX, 3.05, z + 0.60), 0.015, "")
		k.push(k.at(Vector3(e * (PX - 0.10), 2.885, z), -PI * 0.5 * e))
		for j in 8:
			var x := (j - 3.5) * 0.125
			k.lathe_z("m.brass" if j <= c else "ch.pier", Vector3(x, 0, -0.004), 0.034, 0.026 if j <= c else 0.012, 14)
		k.pop()


static func _skin(k: Kit, key: String, rows: Array, out: Vector3) -> void:
	var a: PackedVector3Array = rows[0]
	var b: PackedVector3Array = rows[1]
	var c := a.size() / 2
	k.sheet(key, rows, false, 1.0 if (a[c + 1] - a[c - 1]).cross(b[c] - a[c]).dot(out) > 0.0 else -1.0)


## a tube with nothing in it: the clay about it, and the hole through
static func _open(k: Kit, q: Vector3, y0: float) -> void:
	var n := 20
	for e: float in [-1.0, 1.0]:
		for j in n:
			var a := TAU * j / n
			var b := TAU * (j + 1) / n
			var f := func(t: float) -> Vector3:      # (the square it stands in)
				var d := V(cos(t), sin(t))
				var s := minf(0.125 / maxf(absf(d.x), 1e-4), (0.153 if d.y > 0.0 else 0.112) / maxf(absf(d.y), 1e-4))
				return Vector3(q.x + d.x * s, q.y + d.y * s, q.z + e * 0.50)
			var A := Vector3(q.x + cos(a) * 0.099, q.y + sin(a) * 0.099, q.z + e * 0.50)
			var B := Vector3(q.x + cos(b) * 0.099, q.y + sin(b) * 0.099, q.z + e * 0.50)
			k.quad("ch.pier", A, B, f.call(b), f.call(a), Vector3(0, 0, e))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * e), Vector3(q.x, q.y, q.z + e * 0.50)))
		k.lathe("ch.board", PackedVector2Array([V(0.1175, -0.01), V(0.1175, 0.035), V(0.1175, 0.035), V(0.099, 0.035), V(0.099, 0.035), V(0.099, -0.50)]), 20)
		k.pop()
	k.quad("ch.pier", Vector3(q.x + 0.125, y0, q.z - 0.5), Vector3(q.x + 0.125, y0, q.z + 0.5), Vector3(q.x + 0.125, 2.72, q.z + 0.5), Vector3(q.x + 0.125, 2.72, q.z - 0.5), Vector3.RIGHT)


# ------------------------------------------------------------------ the galleries, and how one gets up to them
static func _rail(k: Kit, a: Vector3, b: Vector3, o := {}) -> void:
	var L := a.distance_to(b)
	var n := maxi(1, roundi(L / float(o.get("post", 1.30))))
	k.tube("ch.rib", PackedVector3Array([a + Vector3(0, 1.02, 0), b + Vector3(0, 1.02, 0)]), 0.030, 8, true)
	for y: float in [0.14, 0.42, 0.70]:
		k.tube("ch.brassd", PackedVector3Array([a + Vector3(0, y, 0), b + Vector3(0, y, 0)]), 0.0065, 5)
	for j in n + 1:
		var q := a.lerp(b, float(j) / n)
		k.tube("ch.rib", PackedVector3Array([q, q + Vector3(0, 1.02, 0)]), 0.021, 7)
	var d := (b - a)
	var s := Vector3(-d.z, 0, d.x).normalized() * 0.05
	var pts := PackedVector3Array()
	for q: Vector3 in [a, b]:
		for w: Vector3 in [s, -s]:
			pts.append(q + w + Vector3(0, -0.10, 0))
			pts.append(q + w + Vector3(0, 1.38, 0))
	k.sol_hull(pts)


static func _gallery(k: Kit) -> void:
	var z0: float = PIERS[0] - 0.56
	for e: float in [-1.0, 1.0]:
		bx(k, "ch.board", Vector3(e * GX, GY - 0.05, z0), Vector3(e * HX, GY, HS), 0.0, "bns")
		k.flat("ch.ceil2", R(minf(e * GX, e * HX), z0, maxf(e * GX, e * HX), HS), GY - 0.05, false)
		bx(k, "ch.rib", Vector3(e * GX, GY - 0.34, z0), Vector3(e * (GX + 0.16), GY - 0.02, HS), 0.012, "s")
		bx(k, "ch.gilt", Vector3(e * (GX - 0.004), GY - 0.10, z0), Vector3(e * (GX + 0.01), GY - 0.075, HS), 0.0, "ns")
		bx(k, "ch.rib", Vector3(e * GX, GY - 0.25, z0 - 0.01), Vector3(e * HX, GY + 0.012, z0 + 0.06), 0.01, "")
		k.sol_box(minf(e * GX, e * HX), GY - 0.3, z0, maxf(e * GX, e * HX), GY, HS)
		var z := z0 + 0.36
		while z < HS - 0.2:
			if not PIERS.any(func(q: float) -> bool: return absf(q - z) < 0.62):
				bx(k, "ch.beam", Vector3(e * (GX + 0.16), GY - 0.17, z - 0.045), Vector3(e * HX, GY - 0.05, z + 0.045), 0.005, "tew")
			z += 0.62
		_rail(k, Vector3(e * (GX + 0.06), GY, z0 + 0.04), Vector3(e * (GX + 0.06), GY, 10.16))
		_rail(k, Vector3(e * (GX + 0.06), GY, 11.54), Vector3(e * (GX + 0.06), GY, 14.62))
		_rail(k, Vector3(e * (GX + 0.08), GY, z0 + 0.04), Vector3(e * (HX - 0.03), GY, z0 + 0.04))
		_rail(k, Vector3(e * (GX + 0.06), GY, 14.62), Vector3(e * 2.40, GY, 14.62))
		_rail(k, Vector3(e * 2.40, GY, 14.62), Vector3(e * 1.55, GY, 13.96), {"post": 1.1})
	_rail(k, Vector3(-1.55, GY, 13.96), Vector3(1.55, GY, 13.96), {"post": 1.55})
	# across the south end, on brackets; and out over the reel as far as one may
	var pl := PackedVector2Array([V(-GX, 14.56), V(-2.42, 14.56), V(-1.58, 13.90), V(1.58, 13.90), V(2.42, 14.56), V(GX, 14.56), V(GX, HS), V(-GX, HS)])
	k.prism("ch.board", pl, GY - 0.05, GY, {"bot": true, "botkey": "ch.ceil2"})
	k.prism("ch.rib", Kit.inset(pl, 0.0), GY - 0.22, GY - 0.05, {"top": false, "bot": true, "botkey": "ch.ceil2"})
	k.sol_floor(pl, GY, 0.25)
	for x: float in [-7.7, -5.6, -3.4, -1.15, 1.15, 3.4, 5.6, 7.7]:
		var out := 1.92 if absf(x) < 1.5 else 1.30
		var q := PackedVector2Array([V(0, 0), V(0, -1.15)])
		for j in 9:
			var t := j / 8.0
			q.append(V(out * t, -1.05 + 0.93 * (1.0 - pow(1.0 - t, 2.0))))
		q.append(V(out, 0))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, GY - 0.22, HS)))      # (its x goes out from the wall, to the north)
		P.slab(k, "ch.rib", q, -0.07, 0.07)
		k.pop()


## two flights that leave the floor on either side of the reel and rise away from each other
static func _flights(k: Kit) -> void:
	var rise := GY / 18.0
	for e: float in [-1.0, 1.0]:
		for j in 17:
			var x := STX + 0.30 * j
			var y := rise * (j + 1)
			bx(k, "ch.tread", Vector3(e * (x - 0.028), y - 0.05, 10.24), Vector3(e * (x + 0.30), y, 11.46), 0.010)
			bx(k, "ch.beam", Vector3(e * x, y - rise, 10.26), Vector3(e * (x + 0.02), y - 0.05, 11.44), 0.0, "tb")
		bx(k, "ch.beam", Vector3(e * (GX - 0.002), GY - rise, 10.26), Vector3(e * (GX + 0.02), GY - 0.05, 11.44), 0.0, "tb")
		var a := Vector3(e * (STX + 0.12), -0.02, 10.85)
		var b := Vector3(e * (GX + 0.02), -0.02 + (GX + 0.02 - STX - 0.12) * rise / 0.30, 10.85)
		P.slope(k, "ch.ceil2", a, b, 1.22, 0.05)
		for s: float in [-1.0, 1.0]:
			var off := Vector3(0, 0, s * 0.645)
			P.slope(k, "ch.rib", Vector3(e * (STX - 0.10), 0.02, 10.85) + off, Vector3(e * GX, GY - 0.10, 10.85) + off, 0.07, 0.40)
			var h0 := Vector3(e * (STX - 0.02), rise * 0.9, 10.85) + off
			var h1 := Vector3(e * (GX + 0.04), GY, 10.85) + off
			k.tube("ch.rib", PackedVector3Array([h0 + Vector3(0, 0.96, 0), h1 + Vector3(0, 1.02, 0)]), 0.028, 8, true)
			for y: float in [0.42, 0.70]:
				k.tube("ch.brassd", PackedVector3Array([h0 + Vector3(0, y - 0.05, 0), h1 + Vector3(0, y, 0)]), 0.0065, 5)
			for j in 5:
				var q := h0.lerp(h1, j / 4.0)
				k.tube("ch.rib", PackedVector3Array([q + Vector3(0, -0.12, 0), q + Vector3(0, 0.98 + 0.01 * j, 0)]), 0.021, 7)
			bx(k, "ch.rib", h0 + Vector3(-0.055, -rise * 0.9, -0.055), h0 + Vector3(0.055, 1.02, 0.055), 0.012, "b")
			k.ball("m.brass", h0 + Vector3(0, 1.07, 0), 0.052, 14)
			var pts := PackedVector3Array()
			for q: Vector3 in [h0, h1]:
				for w: float in [-0.04, 0.04]:
					pts.append(q + Vector3(0, -0.35, w))
					pts.append(q + Vector3(0, 1.38, w))
			k.sol_hull(pts)
		var r := PackedVector3Array()
		for zz: float in [10.18, 11.52]:
			for q: Vector2 in [V(STX - 0.30, 0.0), V(GX, GY), V(GX, GY - 0.40), V(STX - 0.30, -0.3)]:
				r.append(Vector3(e * q.x, q.y, zz))
		k.sol_hull(r)


# ------------------------------------------------------------------ the year
static func _table(k: Kit, m: RefCounted, z: Variant) -> void:
	var z0 := TN - 0.45
	bx(k, "ch.table", Vector3(-TX, TY - 0.075, z0), Vector3(TX, TY, TS), 0.012)
	bx(k, "ch.beam", Vector3(-TX + 0.12, TY - 0.20, z0 + 0.12), Vector3(-TX + 0.17, TY - 0.07, TS - 0.12), 0.0, "t")
	bx(k, "ch.beam", Vector3(TX - 0.17, TY - 0.20, z0 + 0.12), Vector3(TX - 0.12, TY - 0.07, TS - 0.12), 0.0, "t")
	k.sol_box(-TX, 0.0, z0, TX, TY, TS)
	# (thirteen feet, each an hourglass; a year has twelve spaces between them)
	for j in 13:
		var zz := lerpf(TN - 0.05, TS - 0.30, j / 12.0)
		var leg := PackedVector2Array()
		for i in 13:
			var t := -1.0 + i / 6.0
			leg.append(V(0.62 * (0.34 + 0.66 * t * t), 0.09 + (TY - 0.29) * (0.5 + 0.5 * t)))
		for i in 13:
			var t := 1.0 - i / 6.0
			leg.append(V(-0.62 * (0.34 + 0.66 * t * t), 0.09 + (TY - 0.29) * (0.5 + 0.5 * t)))
		k.push(k.at(Vector3(0, 0, zz)))
		P.slab(k, "ch.table", leg, -0.05, 0.05)
		k.bx("ch.table", -0.70, 0.0, -0.075, 0.70, 0.095, 0.075, 0.014, "b")
		k.bx("ch.table", -0.64, TY - 0.20, -0.06, 0.64, TY - 0.07, 0.06, 0.008, "t")
		k.pop()
	bx(k, "ch.table", Vector3(-0.05, 0.20, TN), Vector3(0.05, 0.31, TS - 0.3), 0.012, "ns")
	# the sheet: UV in metres, across from the pen's side, along from the first day
	var y := TY + 0.0035
	var cut: Array = [TN - 0.06]
	for j in 11:
		cut.append(TN + 2.0 * j)
	cut.append(TS)
	for j in cut.size() - 1:
		var a: float = cut[j]
		var b: float = cut[j + 1]
		M.q4(k, "ch.scroll", [Vector3(-0.525, y, a), Vector3(0.525, y, a), Vector3(0.525, y, b), Vector3(-0.525, y, b)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(0.0, a - TN), V(1.05, a - TN), V(1.05, b - TN), V(0.0, b - TN)])
	# along both edges a scale let into the wood: a stroke a day, a longer one a week, and the four quarters
	for e: float in [-1.0, 1.0]:
		for d in 366:
			var zz := TN + DAY * d
			var l := 0.150 if d % 91 == 0 else 0.075 if d % 7 == 0 else 0.032
			var w := 0.0035 if d % 91 == 0 else 0.0022 if d % 7 == 0 else 0.0014
			k.quad("m.brassl", Vector3(e * (TX - 0.035), TY + 0.0012, zz - w), Vector3(e * (TX - 0.035 - l), TY + 0.0012, zz - w), Vector3(e * (TX - 0.035 - l), TY + 0.0012, zz + w), Vector3(e * (TX - 0.035), TY + 0.0012, zz + w), Vector3.UP)
	# the first end of it is held down by a bar; and under the table's end waits what the year will be wound on
	k.bx("ch.brassd", -0.58, y, TN - 0.10, 0.58, y + 0.018, TN - 0.055, 0.005)
	for e: float in [-1.0, 1.0]:
		k.ball("m.brass", Vector3(e * 0.60, y + 0.012, TN - 0.078), 0.022, 10)
		bx(k, "ch.table", Vector3(e * 0.60, 0.50, z0 - 0.26), Vector3(e * 0.66, TY - 0.03, z0 + 0.10), 0.01)
	k.tube("ch.board", PackedVector3Array([Vector3(-0.60, 0.60, z0 - 0.17), Vector3(0.60, 0.60, z0 - 0.17)]), 0.030, 12)
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * e), Vector3(e * 0.66, 0.60, z0 - 0.17)))
		k.lathe("ch.board", PackedVector2Array([V(0.030, 0.0), V(0.026, 0.042), V(0.033, 0.056), V(0.020, 0.070), V(0.0, 0.070)]), 10)
		k.pop()
	# felt, on the side one reads from
	k.bx("ch.felt", 1.16, 0.0, TN - 0.3, 2.14, 0.012, TS - 0.2, 0.004, "b")
	for x: float in [1.225, 2.075]:      # (bound in red, and sewn where it was too short: four pieces)
		k.bx("ch.seam", x - 0.022, 0.0, TN - 0.3, x + 0.022, 0.0155, TS - 0.2, 0.002, "b")
	for zz: float in [TN - 0.24, TN + 5.2, TN + 11.0, TN + 16.9, TS - 0.26]:
		k.bx("ch.seam", 1.16, 0.0, zz - 0.016, 2.14, 0.0160, zz + 0.016, 0.002, "b")
	_rule(k, m, z)


## THE MONTHS. Where one of them begins on the sheet, a thread of brass goes from the table to the clay on both sides, let into the boards; at its end stands the month's sign
static func _months(k: Kit) -> void:
	for j in 13:
		var zz := TN + 365.0 * DAY * j / 12.0
		for q: Array in [[-8.42, -1.60], [-1.03, -0.86], [0.86, 1.13], [2.17, 8.42]]:
			k.bx("ch.line", q[0], -0.004, zz - 0.0085, q[1], 0.0022, zz + 0.0085, 0.0, "b")
		for e: float in [-1.0, 1.0]:
			var c := V(e * 8.70, zz)
			k.lathe_at("ch.line", c, PackedVector2Array([V(0.288, 0.0022), V(0.272, 0.0022)]), 48)
			if j < 12:
				k.put(P.sigil(k, (j * 5 + 3) % 16, "ch.line", false), Transform3D(Basis(Vector3.UP, -PI * 0.5 * e) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(c.x, 0.0006, c.y)).scaled_local(Vector3(0.44, 0.44, 0.05)))


## THE BRASS RULE. It lies across the sheet, on its own small wheels, at the end of today; and it goes on by a day's breadth when the day is over
static func _rule(_k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var q := Kit.new()
	q.bx("m.brass", -0.70, 0.010, -0.018, 0.70, 0.024, 0.018, 0.004)
	q.bx("m.brass", -0.70, 0.020, -0.004, 0.70, 0.040, 0.004, 0.002)
	for e: float in [-1.0, 1.0]:
		q.bx("m.brass", minf(e * 0.62, e * 0.72), 0.004, -0.055, maxf(e * 0.62, e * 0.72), 0.026, 0.055, 0.005)
		for s: float in [-1.0, 1.0]:
			q.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(e * 0.745, 0.020, s * 0.038)))
			q.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.008), V(0.020, -0.008), V(0.020, 0.008), V(0.0, 0.008)]), 14)
			q.pop()
		q.lathe_at("m.brass", V(e * 0.66, 0.0), PackedVector2Array([V(0.009, 0.024), V(0.007, 0.040), V(0.017, 0.052), V(0.018, 0.060), V(0.010, 0.072), V(0.0, 0.074)]), 12)
	var at := func() -> float:
		var d := fposmod(FIRST + floorf(float(host.get("sim_day"))), 365.0)
		var h := float(host.get("sim_hour"))
		return TN + (d + 1.0 + smoothstep(18.9, 19.0, h)) * DAY + 0.022
	var n: Node3D = z.mover("Rule", q, Transform3D(Basis.IDENTITY, Vector3(0, TY + 0.0035, at.call())))
	var mt := m.call("mat", "ch.scroll") as ShaderMaterial
	var st := {"t": 0.0}
	var put := func() -> void:
		mt.set_shader_parameter("today", fposmod(FIRST + floorf(float(host.get("sim_day"))), 365.0) + float(host.get("sim_hour")) / 24.0)
	put.call()
	z.tick(func(dt: float) -> void:
		var to: float = at.call()
		if absf(n.position.z - to) > 0.0005:
			n.position.z = move_toward(n.position.z, to, dt * (0.03 if absf(n.position.z - to) < 0.2 else 40.0))
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) <= 0.0:
			st["t"] = 4.0
			put.call())


## THE REEL: two wheels, and between them what is left of the paper
static func _reel(k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5 * e), AXLE + Vector3(e * 0.560, 0, 0)))
		k.lathe("ch.cheek", PackedVector2Array([V(RR, 0.0), V(0.09, 0.0)]), 96)
		k.lathe("ch.brassd", PackedVector2Array([V(RR + 0.012, -0.03), V(RR + 0.012, 0.006), V(RR + 0.012, 0.006), V(RR - 0.030, 0.006)]), 96)
		k.pop()
		k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * e), AXLE + Vector3(e * 0.585, 0, 0)))
		k.lathe("ch.board", PackedVector2Array([V(RR, 0.0), V(0.05, 0.0)]), 64)
		k.pop()
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), AXLE + Vector3(e * 0.560, 0, 0)))
		P.wheel(k, RR, {"key": "ch.rib", "spoke": "ch.rib", "hub": "ch.brassd", "d": 0.11, "rim": 0.17, "glass": false, "lobes": false, "hubr": 0.15})
		k.pop()
		# what carries it: a board cut as everything here is that carries
		var leg := PackedVector2Array()
		for i in 11:
			var t := i / 10.0
			leg.append(V(lerpf(0.70, 0.16, pow(minf(t / 0.62, 1.0), 0.65)) + (0.0 if t < 0.62 else 0.10 * pow((t - 0.62) / 0.38, 1.5)), 0.10 + 1.72 * t))
		leg.append(V(0.10, 1.93))
		leg.append(V(-0.10, 1.93))
		for i in 11:
			var t := 1.0 - i / 10.0
			leg.append(V(-lerpf(0.70, 0.16, pow(minf(t / 0.62, 1.0), 0.65)) - (0.0 if t < 0.62 else 0.10 * pow((t - 0.62) / 0.38, 1.5)), 0.10 + 1.72 * t))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(e * 0.86, 0, AXLE.z)))
		P.slab(k, "ch.rib", leg, -0.055, 0.055)
		k.bx("ch.rib", -0.84, 0.0, -0.10, 0.84, 0.12, 0.10, 0.02, "b")
		k.pop()
		k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * e), AXLE + Vector3(e * 0.915, 0, 0)))
		k.lathe("m.brass", PackedVector2Array([V(0.105, 0.0), V(0.105, 0.012), V(0.085, 0.022), V(0.060, 0.026), V(0.055, 0.060), V(0.040, 0.070), V(0.0, 0.072)]), 24)
		k.pop()
	k.tube("ch.brassd", PackedVector3Array([AXLE + Vector3(-0.92, 0, 0), AXLE + Vector3(0.92, 0, 0)]), 0.045, 14)
	k.tube("ch.sheet", PackedVector3Array([AXLE + Vector3(-0.525, 0, 0), AXLE + Vector3(0.525, 0, 0)]), 0.130, 32, true)
	k.sol_box(-0.98, 0.0, AXLE.z - RR - 0.05, 0.98, 3.10, AXLE.z + RR + 0.05)
	# and the sheet, down to the table
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		rows.append(PackedVector3Array([Vector3(-0.525, 0, 0), Vector3(-0.18, 0, 0), Vector3(0.18, 0, 0), Vector3(0.525, 0, 0)]))
		var y := lerpf(TY + 0.0035, AXLE.y - 0.1213, t) - 0.11 * t * (1.0 - t)
		for i in 4:
			rows[j][i] = Vector3((rows[j] as PackedVector3Array)[i].x, y, lerpf(TS, AXLE.z + 0.0466, t))
	k.sheet("ch.sheet", rows, false, 1.0, true)


# ------------------------------------------------------------------ light
static func _light(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.72, 0.43)
	# twelve lamps, one to a month: on the far edge, turned down, so that one sees what they light and not them
	var nm := "ch_lamp"
	var p := k.part(nm, 0.0)
	p.lathe("ch.brassd", PackedVector2Array([V(0.0, 0.0), V(0.052, 0.0), V(0.054, 0.010), V(0.020, 0.022), V(0.012, 0.05)]), 16)
	p.tube("ch.brassd", Kit.bend(PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0.07, 0.34, 0), Vector3(-0.02, 0.70, 0), Vector3(-0.27, 0.635, 0)]), 0.18, 6), 0.0085, 8)
	p.push(Transform3D(Basis(Vector3.BACK, -0.42), Vector3(-0.27, 0.62, 0)))
	p.lathe("ch.green", PackedVector2Array([V(0.158, -0.130), V(0.150, -0.085), V(0.105, -0.030), V(0.042, 0.0)]), 28)
	p.lathe("ch.brassd", PackedVector2Array([V(0.156, -0.134), V(0.163, -0.130), V(0.157, -0.122)]), 28)
	p.lathe("ch.brassd", PackedVector2Array([V(0.046, -0.002), V(0.030, 0.020), V(0.010, 0.028), V(0.0, 0.030)]), 16)
	p.lathe("ch.leaf", PackedVector2Array([V(0.156, -0.130), V(0.147, -0.086), V(0.102, -0.033), V(0.0, -0.010)]), 20, 0.0, TAU, true)
	p.lathe("g.oil", PackedVector2Array([V(0.0, -0.092), V(0.030, -0.080), V(0.034, -0.055), V(0.022, -0.030), V(0.0, -0.026)]), 12)
	p.pop()
	for j in 12:
		var zz := TN + 21.9 * (j + 0.5) / 12.0
		k.put(nm, k.at(Vector3(TX - 0.055, TY, zz)))
		z.spot(Vector3(0.50, 1.36, zz), Vector3(-0.06, TY, zz), amber, 0.95, 2.4, 68.0, {"att": 0.7, "edge": 0.9, "gi": 0.0, "fog": 0.0, "spec": 0.25})
	# what the sheet gives back: little where it is written on, more where it is not
	for q: Array in [[-10.6, 5.0, 0.46], [5.0, 11.3, 1.15]]:
		var a: float = q[0]
		var b: float = q[1]
		z.area(Vector3(0, TY + 0.06, (a + b) * 0.5), Vector3.UP, 1.0, b - a, Color(1.0, 0.80, 0.55), q[2], 11.0, {"att": 1.1, "fog": 0.3, "spec": 0.1, "shadow": true, "blur": 3.0, "stands": "the sheet"})
	# and by day, what comes in between this house and the next: little, and as far as the first months. It has come off a red roof, and is hardly blue any more
	for e: float in [-1.0, 1.0]:
		z.lit(z.area(Vector3(e * 6.3, 3.4, HN + 0.12), Vector3(0, -0.10, 1), 7.6, 4.2, Color(0.93, 0.92, 0.93), 0.62, 19.0, {"att": 1.0, "fog": 0.5, "spec": 0.10, "shadow": true, "blur": 3.0, "name": "HallDay%d" % int(e + 1.0)}), "day", 0.02)
	z.lit(z.area(Vector3(0, 5.6, HN + 0.12), Vector3(0, -0.35, 1), 1.3, 3.0, Color(0.93, 0.92, 0.93), 1.1, 8.4, {"att": 1.0, "fog": 0.6, "spec": 0.10}), "day", 0.02)
	# (what stands in the wall itself is lit from outside: the glass has two sides)
	z.lit(z.area(Vector3(0, 4.3, HN - 1.04), Vector3(0, 0, 1), 21.4, 6.8, Color(0.93, 0.93, 0.95), 1.5, 2.1, {"att": 0.5, "fog": 0.0, "spec": 0.0, "name": "HallSills"}), "day", 0.02)
	# at the other end nothing is written, and there it is light: two bowls of oil on the landing throw it at the white wall
	for e: float in [-1.0, 1.0]:
		var at := Vector3(e * 4.55, GY, 14.90)
		k.push(k.at(at))
		k.lathe("ch.brassd", PackedVector2Array([V(0.0, 0.0), V(0.15, 0.0), V(0.155, 0.018), V(0.045, 0.045), V(0.022, 0.12), V(0.022, 0.62), V(0.05, 0.68), V(0.20, 0.74), V(0.275, 0.83), V(0.285, 0.85), V(0.262, 0.85), V(0.19, 0.765), V(0.0, 0.74)]), 32)
		k.lathe("g.wax", PackedVector2Array([V(0.240, 0.825), V(0.0, 0.825)]), 24)
		k.sol_cyl(Vector3.ZERO, 0.24, 0.9)
		k.pop()
		for j in 3:
			k.put(P.flame(k, 0.030, 0.085), k.at(at + Vector3(0.13 * cos(TAU * j / 3.0 + 0.4), 0.82, 0.13 * sin(TAU * j / 3.0 + 0.4)), 1.1 * j))
		z.spot(at + Vector3(0, 0.98, 0.0), Vector3(e * 2.6, 7.4, HS), amber, 4.6, 8.5, 64.0, {"att": 0.75, "edge": 0.9, "fog": 0.6, "spec": 0.1, "name": "White%d" % int(e + 1.0)})
		z.omni(at + Vector3(0, 0.98, -0.1), amber, 0.7, 4.0, {"att": 1.3, "fog": 0.4, "gi": 0.4})
	z.area(Vector3(0, 4.3, HS - 0.25), Vector3(0, -0.14, -1), 16.0, 5.0, Color(1.0, 0.85, 0.63), 0.34, 18.0, {"att": 1.0, "gi": 0.0, "fog": 0.2, "spec": 0.06, "stands": "the white wall"})
	# and one over the reel, small: how much there is left on it
	z.spot(Vector3(0, GY - 0.32, 14.05), Vector3(0, 1.6, 12.9), amber, 1.5, 3.4, 58.0, {"att": 1.0, "edge": 0.9, "fog": 0.3, "gi": 0.4})
	z.spot(Vector3(0, 3.9, 11.2), Vector3(0, 1.5, 12.9), amber, 2.2, 4.6, 40.0, {"att": 0.9, "edge": 0.9, "fog": 0.3, "gi": 0.4})
	z.probe(Vector3(0, 3.6, 0.2), Vector3(24.2, 8.2, 31.8), {"off": Vector3(3.5, -1.2, -6.0), "far": 40.0})
	z.bounce(Vector3(0, 4.1, 0.2), Vector3(25.2, 8.8, 33.4), {"energy": 1.25, "prop": 0.6, "without": ["m.brass", "m.brassl", "ch.brassd", "ch.gilt"]})
	z.dust(Vector3(0.3, 2.4, 2.0), Vector3(3.0, 3.0, 20.0), 160, Color(1.0, 0.86, 0.62), 0.007)


static func pol(c: Vector2, r: float, az: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(az)
	return Vector3(c.x + sin(a) * r, y, c.y - cos(a) * r)


# ------------------------------------------------------------------ THE CHRONICLERS
const CX := -21.45                      # the room's middle, and the partition
const CN := -15.6
const CS := -2.0
const CSP := 2.85                       # its one flat vault springs here ...
const CRI := 2.15                       # ... and rises so much, over sixteen metres
const CC := Vector2(-21.45, -12.2)      # the partition's end: the two clocks. The desks are set out round it
const STEP2 := 0.32                     # the second row sits so much higher


## [r, azimuth] of every desk that can see both clocks
static func desks() -> Array:
	var o: Array = []
	for az: float in [126.0, 153.0, 180.0, 207.0, 234.0]:
		o.append([5.30, az, 0.0])
	for az: float in [135.0, 150.0, 165.0, 180.0, 195.0, 210.0, 225.0]:
		o.append([8.35, az, STEP2])
	return o


static func _clerks(k: Kit, m: RefCounted, z: Variant) -> void:
	var mid := V(CX, -8.0)
	var x0 := CX - 7.95
	var x1 := CX + 7.95
	k.flat("ck.floor", R(x0, CN, x1, CS), 0.0)
	k.sol_floor(R(x0 - 0.8, CN - 1.0, x1, CS + 0.8), 0.0, 0.6)
	k.flat("ch.hone", R(x1, -10.0, -HX, -8.0), 0.0)
	# the walls: the east one's back is the hall's own (`_shell`)
	var w := M.Flat.new(V(x0, CN), V(x0, CS), mid)
	M.wall(k, "ck.lime", w, 0.8, 0.0, CSP + 0.05, [])
	var win := {"s": 7.95, "w": 5.6, "y": 0.95, "h": 3.62, "rise": 2.0, "shut": true, "trim": ["ck.dark", 0.10, 0.05, true], "frame": ["ck.dark", 0.09, 0.14, 0.60]}
	M.tympanum(k, "ck.lime", V(CX, CN), V(1, 0), mid, 15.9, CSP, CRI, 0.0, [win], {"t": 1.0, "revkey": "ck.lime", "sillkey": "ck.hone", "back": true})
	M.tympanum(k, "ck.lime", V(CX, CS), V(-1, 0), mid, 15.9, CSP, CRI, 0.0, [], {"t": 0.8, "back": true})
	M.vault(k, "ck.lime", V(CX, CN), V(CX, CS), 15.9, CSP, CRI, {"n": 40})
	for zz: float in [-12.2, -8.8, -5.4]:
		M.rib(k, "ck.dark", Vector3(CX, CSP, zz), Vector3.RIGHT, 15.5, CRI - 0.24, 0.26, 0.22, {"solid": false, "n": 40})
		for e: float in [-1.0, 1.0]:
			bx(k, "ck.dark", Vector3(CX + e * 7.95, CSP - 0.34, zz - 0.11), Vector3(CX + e * 7.62, CSP + 0.10, zz + 0.11), 0.03)
	for e: float in [-1.0, 1.0]:
		bx(k, "ck.dark", Vector3(CX + e * 7.95, CSP - 0.06, CN), Vector3(CX + e * 7.88, CSP + 0.08, CS), 0.008, "ns")
	# (the window's bars: one in the middle, that the partition stands against, and lighter ones)
	for j in range(-3, 4):
		var x := CX + j * 0.70
		var top := 0.95 + 3.62 - 2.0 * pow(j * 0.70 / 2.8, 2.0)
		var b := 0.07 if j == 0 else 0.028
		k.bx("ck.dark", x - b, 0.95, CN - 0.65, x + b, top, CN - 0.55, 0.006, "tb")
	for y: float in [1.95, 2.95]:
		k.bx("ck.dark", CX - 2.8, y - 0.022, CN - 0.63, CX + 2.8, y + 0.022, CN - 0.57, 0.005, "ew")
	# the step up to the second row
	var line := PackedVector2Array()
	for q: Array in [[7.36, 0.16], [7.70, STEP2]]:
		var rr: float = q[0]
		var h: float = q[1]
		var zz := -7.20 + (rr - 7.70) * 0.9 + 0.31 * (1.0 if h > 0.2 else 0.0)
		var a := rad_to_deg(acos((zz - CC.y) / rr))
		var pl := PackedVector2Array([V(x1, zz)])
		for j in 21:
			var p := pol(CC, rr, 180.0 - a + 2.0 * a * j / 20.0)
			pl.append(V(p.x, p.z))
		pl.append_array(PackedVector2Array([V(x0, zz), V(x0, CS), V(x1, CS)]))
		k.prism("ck.floor", pl, h - 0.16, h, {"bot": false})
		if h > 0.2:
			k.sol_floor(pl, h, 0.30)
		var edge := pl.slice(0, pl.size() - 2)
		for j in edge.size() - 1:      # (its nosing, in wood)
			var p0 := edge[j]
			var p1 := edge[j + 1]
			var n := V(-(p1.y - p0.y), p1.x - p0.x).normalized() * 0.05
			if (n + p0 - CC).length() < (p0 - CC).length() and j > 0 and j < edge.size() - 2:
				n = -n
			if j == 0 or j == edge.size() - 2:
				n = V(0, 0.05)
			k.quad("ck.dark", Vector3(p0.x, h + 0.0015, p0.y), Vector3(p1.x, h + 0.0015, p1.y), Vector3(p1.x + n.x, h + 0.0015, p1.y + n.y), Vector3(p0.x + n.x, h + 0.0015, p0.y + n.y), Vector3.UP)
		line = edge
	# (for feet the two steps are a slope, from a stride before the first edge to the second)
	var foot := func(rr: float, zz: float, t: float) -> Vector2:
		var a := rad_to_deg(acos((zz - CC.y) / rr))
		var p := pol(CC, rr, 180.0 - a + 2.0 * a * t)
		return V(p.x, p.z)
	var lo: Array = [V(x1, -8.122)]
	var hi: Array = [V(x1, -6.89)]
	for j in 13:
		lo.append(foot.call(7.02, -8.122, j / 12.0))
		hi.append(foot.call(7.70, -6.89, j / 12.0))
	lo.append(V(x0, -8.122))
	hi.append(V(x0, -6.89))
	for j in lo.size() - 1:
		var pp := PackedVector3Array()
		for q: Array in [[lo[j], 0.0], [lo[j + 1], 0.0], [hi[j], STEP2], [hi[j + 1], STEP2]]:
			var v: Vector2 = q[0]
			pp.append(Vector3(v.x, q[1], v.y))
			pp.append(Vector3(v.x, -0.2, v.y))
		k.sol_hull(pp)
	_partition(k, m, z)
	_clerk_light(k, z)


## THE PARTITION. It stands against the window's middle bar and runs four strides into the room; whoever sits on one side cannot see what is written on the other.
## At its end hang two clocks. There is a minute between them
static func _partition(k: Kit, m: RefCounted, z: Variant) -> void:
	var L := CC.y - CN
	var pl := PackedVector2Array([V(0.0, 0.0), V(L, 0.0)])
	for j in 13:
		var t := 1.0 - j / 12.0
		pl.append(V(L * t, 2.30 + 1.50 * pow(1.0 - t, 2.0)))
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(CX, 0, CN)))      # (its x runs into the room)
	P.slab(k, "ck.wood", pl, -0.035, 0.035)
	k.bx("ck.dark", 0.0, 0.0, -0.055, L, 0.16, 0.055, 0.008, "b")
	k.bx("ck.dark", L - 0.10, 0.0, -0.075, L + 0.06, 3.42, 0.075, 0.012, "b")
	for x: float in [0.95, 2.05]:
		var h := 2.30 + 1.50 * pow(1.0 - x / L, 2.0)
		k.bx("ck.dark", x - 0.04, 0.0, -0.050, x + 0.04, h, 0.050, 0.006, "b")
	k.pop()
	for j in 12:      # (its upper edge is capped)
		var t0 := j / 12.0
		var t1 := (j + 1) / 12.0
		P.slope(k, "ck.dark", Vector3(CX, 2.31 + 1.50 * pow(1.0 - t0, 2.0), CN + L * t0), Vector3(CX, 2.31 + 1.50 * pow(1.0 - t1, 2.0), CN + L * t1), 0.12, 0.05, false)
	k.sol_box(CX - 0.06, 0.0, CN, CX + 0.06, 3.4, CC.y + 0.06)
	# the clocks: on one arm, back to back with nothing
	k.tube("ch.brassd", PackedVector3Array([Vector3(CX - 0.62, 3.12, CC.y), Vector3(CX + 0.62, 3.12, CC.y)]), 0.022, 8)
	k.ball("m.brass", Vector3(CX, 3.46, CC.y), 0.075, 14)
	var first := -1
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(CX + e * 0.62, 3.12, CC.y)))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.lathe("m.brass", PackedVector2Array([V(0.40, -0.075), V(0.43, -0.090), V(0.455, -0.070), V(0.445, 0.0), V(0.455, 0.070), V(0.43, 0.090), V(0.40, 0.075)]), 40)
		k.lathe("ch.brassd", PackedVector2Array([V(0.42, 0.070), V(0.0, 0.070)]), 40)
		k.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.070), V(0.42, -0.070)]), 40)
		k.pop()
		for f: float in [1.0, -1.0]:
			if first < 0:
				first = k.pid
			k.panel("ch.clock", Vector3(-0.41 * f, -0.41, 0.078 * f), Vector3(0.41 * f, -0.41, 0.078 * f), Vector3(0.41 * f, 0.41, 0.078 * f), Vector3(-0.41 * f, 0.41, 0.078 * f), Vector3(0, 0, f))
		k.pop()
	var host: Node = z.host
	var mt := m.call("mat", "ch.clock") as ShaderMaterial
	var off := PackedFloat32Array([0.0, 0.0, 1.0 / 60.0, 1.0 / 60.0])
	off.resize(32)
	mt.set_shader_parameter("off", off)
	mt.set_shader_parameter("base", float(first))
	var st := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) <= 0.0:
			st["t"] = 0.5
			mt.set_shader_parameter("hour", float(host.get("sim_hour"))))
	# the same desk on either side of it, under the light
	for e: float in [-1.0, 1.0]:
		k.put(P.table(k, 2.0, 0.78, {"key": "ck.wood"}), k.at(Vector3(CX + e * 1.35, 0, CN + 0.62)))
		k.sol_box(CX + e * 1.35 - 1.0, 0.0, CN + 0.23, CX + e * 1.35 + 1.0, 0.76, CN + 1.01)


static func _clerk_light(k: Kit, z: Variant) -> void:
	var cool := Color(0.85, 0.91, 1.0)
	for e: float in [-1.0, 1.0]:
		z.lit(z.area(Vector3(CX + e * 1.40, 2.55, CN + 0.10), Vector3(0, -0.10, 1), 2.5, 3.1, cool, 1.25, 16.0, {"att": 1.1, "fog": 0.4, "spec": 0.12, "shadow": true, "blur": 3.0, "name": "ClerkDay%d" % int(e + 1.0)}), "day", 0.02)
	var sun: SpotLight3D = z.sun("ClerkSun", Vector3(CX, 2.6, CN), 3.5, 10.0, {"az": Vector2(-88.0, -10.0), "reach": 18.0, "soft": 0.10, "bounce": 1.0})
	sun.shadow_caster_mask |= Kit.STANDS      # (a wall out there, and a pear in flower)
	z.shafts("ClerkBeam", Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK).rotated(Vector3.UP, PI), Vector3(CX, 0, CN)), [[0.0, 5.4, 0.95, 3.5, 1.9, 0.0]], sun, Vector3(CX - 7.9, 0, CN), Vector3(CX + 7.9, 4.9, CS), {"k": 0.0013, "thick": 1.0, "grey": 0.18, "glass": 0.62})
	z.lit(z.area(Vector3(CX, 2.75, CN - 1.04), Vector3(0, 0, 1), 5.7, 3.7, cool, 1.7, 2.1, {"att": 0.5, "fog": 0.0, "spec": 0.0, "name": "ClerkSill"}), "day", 0.02)
	z.bounce(Vector3(CX, 2.6, -8.8), Vector3(16.4, 5.6, 14.2), {"energy": 1.1, "prop": 0.6, "more": true, "without": ["m.brass", "m.brassl", "ch.brassd", "ch.gilt"]})
	z.probe(Vector3(CX, 2.5, -8.8), Vector3(16.0, 5.1, 13.7), {"far": 40.0})


# ------------------------------------------------------------------ THE TREASURY
const TC := 21.45
const TZ0 := -2.0
const TZ1 := 16.0
const TSP := 1.90
const TRI := 6.30
const BZ := 9.0                         # the two balances
const BX_ := 2.02                       # each so far from the middle
const LAMP := Vector3(21.45, 2.45, -1.30)


static func _treasury(k: Kit, m: RefCounted, z: Variant) -> void:
	var mid := V(TC, 7.0)
	var x0 := TC - 7.95
	var x1 := TC + 7.95
	k.flat("ct.floor", R(x0, TZ0, x1, TZ1), 0.0)
	k.sol_floor(R(x0, TZ0 - 0.8, x1 + 0.9, TZ1 + 0.9), 0.0, 0.6)
	M.wall(k, "ct.stone", M.Flat.new(V(x0, TZ0), V(x0, TZ1), mid), 0.7, 0.0, TSP + 0.05, [])
	M.wall(k, "ct.stone", M.Flat.new(V(x1, TZ0), V(x1, TZ1), mid), 0.9, 0.0, TSP + 0.05, [])
	M.tympanum(k, "ct.stone", V(TC, TZ0), V(1, 0), mid, 15.9, TSP, TRI, 0.0, [{"s": 17.0 - x0, "w": 1.6, "h": 2.6, "rise": 1.5, "y": 0.0, "trim": ["ct.hone", 0.18, 0.05]}], {"t": 0.8, "revkey": "ct.stone", "sillkey": "ct.hone"})
	M.tympanum(k, "ct.lime", V(TC, TZ1), V(-1, 0), mid, 15.9, TSP, TRI, 0.0, [], {"t": 0.9})
	M.vault(k, "ct.stone", V(TC, TZ0), V(TC, TZ1), 15.9, TSP, TRI, {"n": 40})
	for zz: float in [0.6, 5.2, 9.8, 14.4]:
		M.rib(k, "ct.hone", Vector3(TC, TSP, zz), Vector3.RIGHT, 14.7, TRI - 0.50, 0.80, 0.50, {"feet": TSP, "n": 40})
	_balances(k, m, z)
	_treasury_light(k, z)


## TWO BALANCES in one frame, back to back but for a partition: what goes out, and what comes in
static func _balances(k: Kit, _m: RefCounted, z: Variant) -> void:
	var nm := k.stands("ct_frame")
	var p := k.part(nm, 0.0)
	for x: float in [-4.20, 0.0, 4.20]:
		p.bx("ct.wood", x - 0.11, 0.0, -0.11, x + 0.11, 4.42, 0.11, 0.015, "b")
		p.bx("ct.wood", x - 0.17, 0.0, -0.62, x + 0.17, 0.16, 0.62, 0.02, "b")
		for s: float in [-1.0, 1.0]:
			P.slope(p, "ct.wood", Vector3(x, 0.12, s * 0.55), Vector3(x, 1.25, s * 0.08), 0.10, 0.12)
	p.bx("ct.wood", -4.50, 4.42, -0.14, 4.50, 4.72, 0.14, 0.02)
	p.sol_box(-4.32, 0.0, -0.4, -4.08, 4.4, 0.4)
	p.sol_box(4.08, 0.0, -0.4, 4.32, 4.4, 0.4)
	for e: float in [-1.0, 1.0]:      # (what each hangs from)
		p.tube("m.brass", PackedVector3Array([Vector3(e * BX_, 4.44, 0), Vector3(e * BX_, 3.72, 0)]), 0.024, 8)
	k.put(nm, k.at(Vector3(TC, 0, BZ)))
	# the partition between the two clerks
	var q := k.part(k.stands("ct_part"), 0.0)
	q.bx("ct.wood", -0.03, 0.0, -2.4, 0.03, 2.35, 2.4, 0.006, "b")
	q.bx("ct.hone", -0.05, 0.0, -2.42, 0.05, 0.14, 2.42, 0.01, "b")
	q.bx("ct.hone", -0.05, 2.33, -2.42, 0.05, 2.40, 2.42, 0.01)
	q.sol_box(-0.05, 0.0, -2.42, 0.05, 2.40, 2.42)
	k.put("ct_part", k.at(Vector3(TC, 0, BZ)))
	for e: float in [-1.0, 1.0]:
		_balance(z, e, 0.052 * e)


## one balance: a beam on its knife, a needle standing up from the middle of it, two pans. It never quite comes to rest
static func _balance(z: Variant, e: float, lean: float) -> void:
	var at := Vector3(TC + e * BX_, 3.66, BZ)
	var b := Kit.new()
	var arm := PackedVector2Array([V(-1.38, 0.0), V(-0.9, 0.050), V(-0.3, 0.105), V(0.0, 0.120), V(0.3, 0.105), V(0.9, 0.050), V(1.38, 0.0), V(1.38, -0.022), V(0.9, 0.012), V(0.3, 0.030), V(0.0, 0.030), V(-0.3, 0.030), V(-0.9, 0.012), V(-1.38, -0.022)])
	arm.reverse()
	P.slab(b, "m.brass", arm, -0.022, 0.022)
	b.lathe_z("m.brass", Vector3(0, 0.05, -0.05), 0.075, 0.10, 20, true)
	P.slab(b, "m.brass", PackedVector2Array([V(-0.022, 0.08), V(0.022, 0.08), V(0.004, 0.86), V(-0.004, 0.86)]), -0.007, 0.007)
	var n: Node3D = z.mover("Beam%d" % (0 if e < 0.0 else 1), b, Transform3D(Basis(Vector3.BACK, lean), at))
	var pans: Array = []
	for s: float in [-1.0, 1.0]:
		var c := Kit.new()
		var r := 0.48
		c.lathe("m.brass", PackedVector2Array([V(0.0, -2.42), V(r * 0.55, -2.41), V(r * 0.90, -2.37), V(r, -2.30), V(r + 0.012, -2.30), V(r + 0.012, -2.30), V(r * 0.92, -2.355), V(r * 0.5, -2.395), V(0.0, -2.402)]), 36)
		for j in 3:
			var a := TAU * j / 3.0 + 0.5
			c.tube("m.brass", PackedVector3Array([Vector3(cos(a) * r, -2.30, sin(a) * r), Vector3(cos(a) * 0.02, -0.16, sin(a) * 0.02)]), 0.0065, 5)
		c.lathe("m.brass", PackedVector2Array([V(0.0, -0.18), V(0.030, -0.17), V(0.034, -0.14), V(0.010, -0.11), V(0.010, 0.0), V(0.0, 0.01)]), 10)
		_load(c, e, s)
		pans.append(z.mover("Pan%d%d" % [0 if e < 0.0 else 1, 0 if s < 0.0 else 1], c, Transform3D(Basis.IDENTITY, at + Vector3(s * 1.36, 0, 0))))
	for q: Node3D in [n] + pans:
		for g: Node in q.get_children():
			if g is GeometryInstance3D:
				(g as GeometryInstance3D).layers |= Kit.STANDS
	var st := {"t": e * 2.0, "a": 0.0, "v": 0.0, "n": 0}
	var host: Node = z.host
	z.use(at + Vector3(e * 1.36, -2.20, -0.45), "Rest a finger on the pan", func(_c: Dictionary) -> bool:
		st["v"] = float(st["v"]) + 0.42 * (1.0 if int(st["n"]) % 2 == 0 else -1.0)
		host.call("sound", "chain", z.transform * at, 0.5)
		host.call("toast", "The other side", ["The needle goes over the whole of its arc, and thinks about it, and comes back.\n\nBehind the partition somebody has stopped writing.", "It goes over the other way.\n\nBehind the partition somebody says a number aloud, and somebody writes it down."][int(st["n"]) % 2], 7.0)
		st["n"] = int(st["n"]) + 1
		return true, {"id": "pan" if e < 0.0 else "pan2", "name": "A pan of the balance", "sub": "Everybody has wanted to", "reach": 2.2, "toward": at + Vector3(e * 1.36, -2.32, 0.0)})
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var h := minf(dt, 0.05)
		st["v"] = float(st["v"]) + (-2.6 * float(st["a"]) - 0.42 * float(st["v"])) * h
		st["a"] = clampf(float(st["a"]) + float(st["v"]) * h, -0.24, 0.24)
		var a := lean + 0.0045 * sin(float(st["t"]) * 0.62) + float(st["a"])
		n.transform.basis = Basis(Vector3.BACK, a)
		for j in 2:
			var s := -1.0 if j == 0 else 1.0
			(pans[j] as Node3D).position = at + Vector3(s * 1.36 * cos(a), s * 1.36 * sin(a) - 0.01, 0))


## what lies in a pan
static func _load(c: Kit, e: float, s: float) -> void:
	var y := -2.395
	if s * e > 0.0:      # (the outer pan: goods. The inner: weights)
		if e < 0.0:      # out: paper, in bales, corded
			for j in 3:
				c.bx("m.parch", -0.26 + 0.01 * j, y + 0.02 + 0.135 * j, -0.19, 0.25 + 0.01 * j, y + 0.145 + 0.135 * j, 0.20, 0.010)
				c.bx("m.rope", -0.02 + 0.01 * j, y + 0.015 + 0.135 * j, -0.196, 0.0 + 0.01 * j, y + 0.150 + 0.135 * j, 0.206, 0.003)
		else:            # in: tea, in cakes, in a cloth
			for j in 5:
				c.bx("c.wool", -0.21 + 0.02 * sin(j * 2.0), y + 0.02 + 0.075 * j, -0.17, 0.21 + 0.02 * sin(j * 2.0), y + 0.092 + 0.075 * j, 0.17, 0.014)
	else:
		var i := 0
		for q: Array in [[-0.15, -0.05, 0.110], [0.13, -0.13, 0.090], [0.10, 0.15, 0.075], [-0.12, 0.19, 0.055]]:
			var r: float = q[2]
			c.push(c.at(Vector3(q[0], y + 0.018, q[1])))
			c.lathe("m.brass" if i % 2 == 0 else "ch.brassd", PackedVector2Array([V(0.0, 0.0), V(r, 0.0), V(r, r * 1.7), V(r * 0.8, r * 1.9), V(r * 0.28, r * 1.95), V(r * 0.22, r * 2.3), V(r * 0.42, r * 2.6), V(0.0, r * 2.75)]), 18)
			c.pop()
			i += 1


static func _treasury_light(k: Kit, z: Variant) -> void:
	# one flame, that plays on a stub of lime until it is white; and behind it the only bow in the house that is put to use: a mirror
	var lime := Color(1.0, 0.87, 0.70)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), LAMP + Vector3(0, 0, -0.10)))      # (y looks into the room)
	var pr := PackedVector2Array()
	for j in 13:
		var r := 0.60 * (1.0 - j / 12.0)
		pr.append(V(r, -0.30 + r * r * 0.92))
	k.lathe("ct.mirror", pr, 48)
	k.lathe("ch.brassd", PackedVector2Array([V(0.58, 0.005), V(0.64, 0.005), V(0.65, 0.03), V(0.62, 0.05), V(0.595, 0.03)]), 48)
	var bk := PackedVector2Array()
	for j in 13:
		var r := 0.62 * j / 12.0
		bk.append(V(r, -0.33 + r * r * 0.92))
	k.lathe("ct.wood", bk, 32)
	k.pop()
	k.bx("ch.brassd", TC - 0.03, 0.0, LAMP.z - 0.03, TC + 0.03, LAMP.y - 0.28, LAMP.z + 0.03, 0.006)
	k.lathe_at("ch.brassd", V(TC, LAMP.z), PackedVector2Array([V(0.0, 0.0), V(0.30, 0.0), V(0.30, 0.03), V(0.10, 0.07), V(0.05, 0.16)]), 24)
	k.push(k.at(LAMP + Vector3(0, -0.16, 0.10)))
	k.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.08), V(0.05, -0.05), V(0.06, 0.0), V(0.045, 0.03), V(0.0, 0.03)]), 16)
	k.put(P.flame(k, 0.034, 0.11), k.at(Vector3(0, 0.03, 0)))
	k.lathe("ct.limelight", PackedVector2Array([V(0.0, 0.118), V(0.019, 0.118), V(0.021, 0.124), V(0.021, 0.168), V(0.016, 0.176), V(0.0, 0.178)]), 14)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0.17, 0), Vector3(0, 0.24, 0), Vector3(0, 0.26, -0.05), Vector3(0, 0.05, -0.085)]), 0.004, 5)
	k.pop()
	k.tube("ch.brassd", PackedVector3Array([Vector3(TC, LAMP.y - 0.30, LAMP.z), LAMP + Vector3(0, -0.22, 0.10)]), 0.012, 6)
	z.spot(LAMP + Vector3(0, -0.04, 0.12), Vector3(TC, 3.05, TZ1), lime, 9.5, 26.0, 37.0, {"att": 0.55, "edge": 0.35, "shadow": true, "size": 0.0, "casts": Kit.STANDS, "bias": 0.03, "nbias": 1.0, "fog": 0.5, "name": "MirrorLamp"})
	z.omni(LAMP + Vector3(0, 0.05, 0.35), lime, 0.9, 6.0, {"att": 1.3, "fog": 0.5})
	# the white wall gives it back
	z.area(Vector3(TC, 3.4, TZ1 - 0.15), Vector3(0, 0, -1), 10.0, 5.2, Color(1.0, 0.90, 0.75), 0.46, 17.0, {"att": 1.1, "gi": 0.0, "fog": 0.2, "stands": "the white wall"})
	z.bounce(Vector3(TC, 4.1, 7.0), Vector3(16.6, 8.8, 18.6), {"energy": 1.1, "prop": 0.58, "more": true, "without": ["m.brass", "m.brassl", "ch.brassd", "ch.gilt"]})
	z.probe(Vector3(TC, 4.0, 7.0), Vector3(16.0, 8.2, 18.0), {"off": Vector3(0, -1.5, -3.0), "far": 40.0})


# ------------------------------------------------------------------ THE COUNCIL OF ELEVEN
const Y2 := 9.0
const HC := Vector2(0.0, -4.6)          # the middle of the horseshoe
const SR := 6.50                        # the seats
const RSP := 7.30                       # the shell's foot, behind them
const YSP := 2.90
const HWN := -15.0                      # it ends here, at the window
const QS := 10.0                        # the room's south wall


static func seat_az(j: float) -> float:      # (0: beside the door. 10: opposite, and empty)
	return 70.0 + 22.0 * j


static func win_x(j: float) -> float:
	return lerpf(10.20, -10.20, j / 10.0)


static func win_h(x: float) -> float:
	return 4.55 + 3.05 * (1.0 - pow(x / 10.6, 2.0))


## a point of the shell: j along the horseshoe (0..10), t from its foot (0) to the window (1)
static func shell(j: float, t: float) -> Vector3:
	var a := pol(HC, RSP, seat_az(j))
	var x := win_x(j)
	var h := win_h(x)
	return Vector3(lerpf(a.x, x, t), Y2 + YSP + (h - YSP) * (1.0 - pow(1.0 - t, 2.0)), lerpf(a.z, HWN, t))


static func _council(k: Kit, m: RefCounted, z: Variant) -> void:
	var c := V(0, -2.0)
	k.push(k.at(Vector3(0, Y2, 0)))
	# the floor: a pale round where nobody stands, and dark boards about it
	var ring := PackedVector2Array()
	for j in 96:
		var p := pol(HC, 7.05, 360.0 * j / 96.0)
		ring.append(V(p.x, p.z))
	k.flat("co.floor", ring, 0.0)
	var hw := PackedVector2Array([V(-HX, HN), V(HX, HN), V(HX, QS), V(-HX, QS)])
	for j in 96:
		var p0 := ring[j]
		var p1 := ring[(j + 1) % 96]
		var out := func(p: Vector2) -> Vector2:      # (from the ring straight out to the room's own edge)
			var d := (p - HC).normalized()
			var tx := ((HX if d.x > 0.0 else -HX) - HC.x) / d.x if absf(d.x) > 1e-5 else 1e9
			var ty := ((QS if d.y > 0.0 else HN) - HC.y) / d.y if absf(d.y) > 1e-5 else 1e9
			return HC + d * minf(tx, ty)
		var o0: Vector2 = out.call(p0)
		var o1: Vector2 = out.call(p1)
		var f := PackedVector3Array([Vector3(p0.x, 0, p0.y), Vector3(o0.x, 0, o0.y)])
		for q: Vector2 in hw:      # (a corner between the two)
			if absf(wrapf((q - HC).angle() - (p0 - HC).angle(), -PI, PI)) < TAU / 96.0 and absf(wrapf((q - HC).angle() - (p1 - HC).angle(), -PI, PI)) < TAU / 96.0:
				f.append(Vector3(q.x, 0, q.y))
		f.append(Vector3(o1.x, 0, o1.y))
		f.append(Vector3(p1.x, 0, p1.y))
		k.face("co.board", f, Vector3.UP)
	k.lathe_at("m.brassl", HC, PackedVector2Array([V(7.075, 0.004), V(7.035, 0.004)]), 96)
	k.sol_floor(R(-HX - 0.8, HN - 1.0, HX + 0.8, QS + 0.8), 0.0, 0.5)
	# its walls: the north one is a window from side to side
	var n := M.Flat.new(V(-HX, HN), V(HX, HN), c)
	M.wall(k, "co.shell", n, 1.0, 0.0, 8.2, [{"s": HX, "w": 21.2, "y": 0.42, "h": 7.18, "rise": 3.05, "n": 40, "shut": true, "frame": ["co.rib", 0.10, 0.16, 0.45]}], {"revkey": "co.shell", "sillkey": "co.hone", "back": true})
	k.sol_box(-10.7, 0.0, HN - 0.9, 10.7, 2.2, HN - 0.4)
	var s := M.Flat.new(V(HX, QS), V(-HX, QS), c)
	M.wall(k, "co.wall", s, 0.8, 0.0, 3.4, [])
	var e := M.Flat.new(V(HX, HN), V(HX, QS), c)
	M.wall(k, "co.wall", e, 0.8, 0.0, 8.2, [{"s": 6.0, "w": 1.8, "h": 2.8, "rise": 1.6, "y": 0.0, "trim": ["co.hone", 0.18, 0.05]}], {"revkey": "co.wall", "sillkey": "co.hone"})
	var w := M.Flat.new(V(-HX, QS), V(-HX, HN), c)
	M.wall(k, "co.wall", w, 0.8, 0.0, 8.2, [{"s": 5.0, "w": 0.95, "h": 2.1, "rise": 0.7, "y": 0.0, "trim": ["co.hone", 0.12, 0.04]}], {"revkey": "co.wall", "sillkey": "co.hone"})
	for q: Array in [[s, []], [e, [V(4.92, 7.08)]], [w, [V(4.40, 5.60)]]]:
		P.mould(k, "co.dark", q[0], 0.0, P.skirting(0.34, 0.06), q[1])
	k.pop()
	# the shell: from behind eleven seats to the head of the window
	var rows: Array = []
	for i in 61:
		var row := PackedVector3Array()
		for q in 21:
			row.append(shell(i / 6.0, q / 20.0))
		rows.append(row)
	var a0: PackedVector3Array = rows[30]
	var a1: PackedVector3Array = rows[31]
	k.sheet("co.shell", rows, false, 1.0 if (a0[11] - a0[9]).cross(a1[10] - a0[10]).y < 0.0 else -1.0)
	for j in 11:
		_shell_rib(k, float(j))
	_shell_sides(k)
	_council_light(k, z)


## a rib of it, and what it stands on: it goes down behind its seat as a post, and at the window it bends and is a bar of the glass
static func _shell_rib(k: Kit, j: float) -> void:
	var d := 0.17
	var b := 0.075
	var pts: Array = []
	for i in 25:
		pts.append(shell(j, i / 24.0))
	var side := Vector3((pts[24] as Vector3).z - (pts[0] as Vector3).z, 0, (pts[0] as Vector3).x - (pts[24] as Vector3).x).normalized()
	var ac := 0.0
	for i in 24:
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var l := p0.distance_to(p1)
		var t := (p1 - p0).normalized()
		var dn := t.cross(side).normalized()
		if dn.y > 0.0:
			dn = -dn
		var A := p0 + dn * d
		var B := p1 + dn * d
		k.quad("co.rib", A - side * b, B - side * b, B + side * b, A + side * b, dn)
		k.quad("co.gilt", A - side * 0.008 + dn * 0.002, B - side * 0.008 + dn * 0.002, B + side * 0.008 + dn * 0.002, A + side * 0.008 + dn * 0.002, dn)
		for e: float in [-1.0, 1.0]:
			k.quad("co.rib", A + side * b * e, B + side * b * e, p1 + side * b * e, p0 + side * b * e, side * e)
		ac += l
	var h := win_h(win_x(j))
	var x := win_x(j)
	bx(k, "co.rib", Vector3(x - 0.075, Y2 + 0.42, HN - 0.53), Vector3(x + 0.075, Y2 + h, HN - 0.36), 0.012, "tb")
	bx(k, "co.rib", Vector3(x - 0.075, Y2 + h - 0.24, HN - 0.45), Vector3(x + 0.075, Y2 + h, HWN + 0.02), 0.012, "")
	var az := seat_az(j)
	k.push(k.at(pol(HC, RSP, az, Y2), P.face(az)))
	k.bx("co.rib", -0.075, 0.0, -0.10, 0.075, YSP + 0.06, 0.10, 0.012, "tb")
	k.sol_box(-0.075, 0.0, -0.10, 0.075, YSP, 0.10)
	k.pop()


## what is on either side of the shell and behind it: low, with a ceiling of boards
static func _shell_sides(k: Kit) -> void:
	var y := Y2 + YSP + 0.10
	k.push(k.at(Vector3(HC.x, 0, HC.y)))
	k.lathe("co.rib", PackedVector2Array([V(RSP - 0.13, y - 0.02), V(RSP - 0.13, y - 0.30), V(RSP - 0.13, y - 0.30), V(RSP + 0.13, y - 0.30), V(RSP + 0.13, y - 0.30), V(RSP + 0.13, y)]), 72, deg_to_rad(-20.0), deg_to_rad(200.0))
	k.pop()
	# the ceiling behind the seats, in strips from the ring to the walls; and over the two ends, as far as the window
	var edge := func(az: float) -> Vector2:
		var d := V(sin(deg_to_rad(az)), -cos(deg_to_rad(az)))
		var tx := HX / maxf(absf(d.x), 1e-5)
		var tz := (QS - HC.y) / d.y if d.y > 1e-5 else (HN - HC.y) / d.y if d.y < -1e-5 else 1e9
		return HC + d * minf(tx, tz)
	var corners: Array = [V(HX, QS), V(-HX, QS)]
	for j in 44:
		var a0 := 70.0 + 5.0 * j
		var a1 := a0 + 5.0
		var p0 := pol(HC, RSP, a0)
		var p1 := pol(HC, RSP, a1)
		var o0: Vector2 = edge.call(a0)
		var o1: Vector2 = edge.call(a1)
		var f := PackedVector3Array([Vector3(p0.x, y, p0.z), Vector3(o0.x, y, o0.y)])
		for q: Vector2 in corners:
			var az := fposmod(rad_to_deg(atan2(q.x - HC.x, -(q.y - HC.y))), 360.0)
			if az > a0 and az < a1:
				f.append(Vector3(q.x, y, q.y))
		f.append(Vector3(o1.x, y, o1.y))
		f.append(Vector3(p1.x, y, p1.z))
		k.face("co.ceil", f, Vector3.DOWN)
		if j % 2 == 1:
			var g := pol(HC, RSP + 0.1, a0)
			var o2: Vector2 = edge.call(a0)
			P.slope(k, "co.dark", Vector3(g.x, y - 0.07, g.z), Vector3(o2.x, y - 0.07, o2.y), 0.10, 0.14, false)
	for e: float in [0.0, 10.0]:
		var o: Vector2 = edge.call(seat_az(e))
		var x := HX if e < 5.0 else -HX
		var n := 20
		for i in n:
			var a := shell(e, float(i) / n)
			var b := shell(e, float(i + 1) / n)
			# the ceiling of the way in ...
			var za := lerpf(o.y, HWN, float(i) / n)
			var zb := lerpf(o.y, HWN, float(i + 1) / n)
			k.face("co.ceil", PackedVector3Array([Vector3(a.x, y, a.z), Vector3(x, y, za), Vector3(x, y, zb), Vector3(b.x, y, b.z)]), Vector3.DOWN)
			# ... and the shell's own cheek over it
			k.quad("co.shell", Vector3(a.x, minf(y, a.y), a.z), Vector3(b.x, minf(y, b.y), b.z), b, a, Vector3(-signf(x), 0, 0.3))
	for e: float in [-1.0, 1.0]:      # (between the end of it and the glass)
		k.flat("co.ceil", R(minf(e * 10.2, e * HX), HN, maxf(e * 10.2, e * HX), HWN), y, false)
		k.quad("co.shell", Vector3(e * 10.2, y, HN), Vector3(e * 10.2, y, HWN), Vector3(e * 10.2, Y2 + win_h(10.2), HWN), Vector3(e * 10.2, Y2 + win_h(10.2), HN), Vector3(-e, 0, 0))
	var rows: Array = [PackedVector3Array(), PackedVector3Array()]
	for i in 41:
		var x := lerpf(10.2, -10.2, i / 40.0)
		(rows[0] as PackedVector3Array).append(Vector3(x, Y2 + win_h(x), HWN))
		(rows[1] as PackedVector3Array).append(Vector3(x, Y2 + win_h(x), HN))
	var r0 := PackedVector3Array()
	var r1 := PackedVector3Array()
	for i in 41:
		var x := lerpf(10.2, -10.2, i / 40.0)
		r0.append(Vector3(x, Y2 + win_h(x), HWN))
		r1.append(Vector3(x, Y2 + win_h(x), HN))
	k.sheet("co.shell", [r0, r1], false, 1.0 if (r0[21] - r0[19]).cross(r1[20] - r0[20]).y < 0.0 else -1.0)


static func _council_light(k: Kit, z: Variant) -> void:
	var cool := Color(0.80, 0.88, 1.0)
	# (one lamp as wide as the window. With a shadow: without one it shone through this floor and lay on the hall's, nine metres down)
	z.lit(z.area(Vector3(0, Y2 + 3.6, HN + 0.2), Vector3(0, -0.12, 1), 19.0, 5.6, cool, 0.42, 25.0, {"att": 1.0, "fog": 0.35, "spec": 0.12, "shadow": true, "blur": 3.0, "name": "CouncilDay"}), "day", 0.02)
	z.lit(z.area(Vector3(0, Y2 + 3.9, HN - 1.04), Vector3(0, 0, 1), 21.0, 7.0, cool, 1.0, 2.6, {"att": 0.5, "fog": 0.0, "spec": 0.0, "name": "CouncilSill"}), "day", 0.02)
	# after dark the pale floor gives back what eleven small lamps give it, and the shell is seen by that
	z.lit(z.area(Vector3(HC.x, Y2 + 0.06, HC.y), Vector3.UP, 11.0, 11.0, Color(1.0, 0.76, 0.50), 0.13, 9.0, {"att": 0.8, "fog": 0.3, "spec": 0.0, "nogi": true, "stands": "the pale floor"}), "night", 0.10)
	var sun: SpotLight3D = z.sun("CouncilSun", Vector3(0, Y2 + 3.8, HN), 11.2, 10.0, {"az": Vector2(-78.0, 78.0), "reach": 27.0, "soft": 0.12, "bounce": 1.0})
	z.shafts("CouncilBeam", Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK).rotated(Vector3.UP, PI), Vector3(0, 0, HN)), [[0.0, 21.0, Y2 + 0.45, 7.1, 3.0, 0.0]], sun, Vector3(-HX, Y2, HN), Vector3(HX, Y2 + 8.0, QS), {"k": 0.0010, "thick": 1.0, "grey": 0.18, "glass": 0.62})
	sun.shadow_caster_mask |= Kit.STANDS      # (the roof outside stands in its way for as long as it is lower than the roof)
	sun.light_specular = 0.15      # (the ring in the floor threw it into one's eyes)
	# by day the pale floor gives it on, out under the foot of the shell, to the beams over whoever only listens
	z.lit(z.area(Vector3(HC.x, Y2 + 0.05, HC.y), Vector3.UP, 11.0, 11.0, Color(0.88, 0.92, 1.0), 0.15, 15.0, {"att": 0.8, "fog": 0.2, "spec": 0.0, "nogi": true, "stands": "the pale floor"}), "day", 0.0)
	z.bounce(Vector3(0, Y2 + 4.0, -2.8), Vector3(25.0, 8.8, 26.4), {"energy": 1.05, "prop": 0.6, "more": true, "without": ["m.brass", "m.brassl", "ch.brassd", "ch.gilt", "co.gilt"]})
	z.probe(Vector3(0, Y2 + 3.9, -2.8), Vector3(24.2, 8.0, 25.8), {"off": Vector3(0, -1.6, -3.0), "far": 80.0})


# ------------------------------------------------------------------ what stands in the hall
## the seat of whoever has the pen (part): on four wheels, that run in the floor
static func _truck(k: Kit) -> String:
	if k.has_part("ch_truck"):
		return "ch_truck"
	var p := k.part("ch_truck", 0.0)      # (it looks at the table: +z of its own)
	for e: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(s * 0.23, 0.047, e * 0.16)))
			p.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.016), V(0.055, -0.016), V(0.058, -0.010), V(0.058, 0.010), V(0.055, 0.016), V(0.0, 0.016)]), 20)
			p.pop()
			p.bx("ch.brassd", s * 0.23 - 0.012, 0.047, e * 0.16 - 0.028, s * 0.23 + 0.012, 0.095, e * 0.16 + 0.028, 0.003)
	p.bx("ch.table", -0.31, 0.092, -0.215, 0.31, 0.122, 0.215, 0.010)
	p.lathe("ch.table", PackedVector2Array([V(0.0, 0.12), V(0.075, 0.12), V(0.060, 0.15), V(0.030, 0.24), V(0.030, 0.33), V(0.065, 0.42), V(0.21, 0.435), V(0.215, 0.455), V(0.20, 0.468), V(0.0, 0.468)]), 24)
	p.lathe("c.maro", PackedVector2Array([V(0.0, 0.468), V(0.19, 0.468), V(0.20, 0.485), V(0.185, 0.505), V(0.0, 0.510)]), 24)
	var arc := PackedVector3Array()
	for j in 13:
		var a := PI + PI * j / 12.0
		arc.append(Vector3(cos(a) * 0.215, 0.74 + 0.05 * sin(PI * j / 12.0), sin(a) * 0.215))
	p.tube("ch.table", arc, 0.019, 8, true)
	for j in 5:
		var q := arc[1 + int(j * 2.5)]
		p.tube("ch.table", PackedVector3Array([Vector3(q.x * 0.92, 0.45, q.z * 0.92), q]), 0.010, 6)
	return "ch_truck"


## a brush (part): it hangs from its loop at the origin
static func _brush(k: Kit, s: int) -> String:
	var nm := "ch_brush%d" % s
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 18.0)
	var l := 0.16 + 0.035 * s
	var r := 0.0045 + 0.0022 * s
	p.tube("m.rope", PackedVector3Array([Vector3(0, 0, 0), Vector3(0.004, -0.02, 0), Vector3(0, -0.035, 0)]), 0.0015, 4)
	p.lathe("ck.wood", PackedVector2Array([V(0.0, -0.035), V(r, -0.037), V(r, -0.035 - l), V(0.0, -0.036 - l)]), 8, 0.0, TAU, true)
	p.lathe("m.brassl", PackedVector2Array([V(r * 1.5, -0.075 - l), V(r * 1.5, -0.033 - l), V(r, -0.030 - l)]), 8)
	p.lathe("c.dark", PackedVector2Array([V(0.0, -0.085 - l - r * 8.0), V(r * 0.9, -0.085 - l - r * 4.0), V(r * 1.75, -0.085 - l), V(r * 1.4, -0.070 - l)]), 8)
	return nm


static func _dress_hall(k: Kit, m: RefCounted, z: Variant) -> void:
	P.door(z, "chr.north", Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -16.6)), 2.0, 3.0, {"rise": 1.8, "ring": 4, "back": 0.16, "key": "ch.doorr", "name": "The Chronicle's door", "no": ["The Chronicle", "Whoever is in there is writing down that somebody has knocked."], "knock": "Knock"})
	P.door(z, "chr.red", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(12.8, 0, -9.6)), 1.8, 2.8, {"rise": 1.6, "back": 0.14, "key": "ch.doorr"})
	# seats under the windows, broken by the door
	for e: float in [-1.0, 1.0]:
		bx(k, "ch.beam", Vector3(e * 1.70, 0.40, HN), Vector3(e * 10.2, 0.45, HN + 0.46), 0.010, "n")
		bx(k, "ch.board", Vector3(e * 1.76, 0.0, HN), Vector3(e * 10.14, 0.40, HN + 0.40), 0.0, "nbt")
		for j in 10:
			var x := 1.76 + 8.38 * j / 9.0
			bx(k, "ch.beam", Vector3(e * x - 0.028, 0.0, HN + 0.39), Vector3(e * x + 0.028, 0.40, HN + 0.418), 0.005, "nbt")
		k.sol_box(minf(e * 1.7, e * 10.2), 0.0, HN, maxf(e * 1.7, e * 10.2), 0.45, HN + 0.44)
	for q: Array in [[-2.55, "c.maro"], [-3.35, "c.wool"], [-5.85, "c.maro"], [4.2, "c.maro"], [7.45, "c.grey"], [8.35, "c.maro"]]:
		k.put(P.cushion(k, q[1]), k.at(Vector3(q[0], 0.45, HN + 0.24), 0.06 * sin(float(q[0]))).scaled_local(Vector3(0.94, 0.8, 0.62)))
	_pen(k, z)
	_benches(k)
	_alcoves(k, m, z)
	_upstairs(k, z)
	# a ladder on two wheels, for the tubes one cannot reach; and the cart one of them is moved on, by four people, once a year
	k.push(Transform3D(Basis(Vector3.UP, 0.22) * Basis(Vector3.RIGHT, -0.20), Vector3(8.62, 0.0, -1.72)))
	for e: float in [-1.0, 1.0]:
		k.bx("ch.rib", e * 0.25 - 0.022, 0.0, -0.035, e * 0.25 + 0.022, 3.02, 0.035, 0.008)
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(e * 0.29, 0.06, -0.02)))
		k.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.014), V(0.065, -0.014), V(0.065, 0.014), V(0.0, 0.014)]), 16)
		k.pop()
	for j in 9:
		k.bx("ch.tread", -0.24, 0.30 + 0.30 * j, -0.045, 0.24, 0.325 + 0.30 * j, 0.045, 0.005)
	k.pop()
	k.sol_box(8.34, 0.0, -1.95, 8.92, 2.2, -1.45)
	_cart(k, Vector3(5.6, 0, 14.0), 1.20)
	var cs := _case(k)
	k.put(cs, k.at(Vector3(-10.0, 0, 13.4), PI * 0.5))
	k.sol_box(-10.34, 0.0, 12.5, -9.66, 0.9, 14.3)


const BENCHES := [[3.42, 4.05, 0.06, 2.5], [3.66, 7.05, -0.20, 1.9], [-3.55, 5.85, 0.10, 2.5]]      # x, z, how far out of line, how long


## a bench (part) along x: a plank that turns up a little toward its ends, on two feet as the table's are
static func _settle(k: Kit, l: float) -> String:
	var nm := "ch_settle%d" % roundi(l * 10.0)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var h := l * 0.5
	var top := PackedVector2Array()
	for j in 15:
		var t := -1.0 + j / 7.0
		top.append(V(h * t, 0.425 + 0.035 * t * t))
	for j in 15:
		var t := 1.0 - j / 7.0
		top.append(V(h * t, 0.380 + 0.035 * t * t))
	P.slab(p, "ch.table", top, -0.15, 0.15)
	for e: float in [-1.0, 1.0]:
		var edge := PackedVector3Array()
		for j in 15:
			var t := -1.0 + j / 7.0
			edge.append(Vector3(h * t, 0.4025 + 0.035 * t * t, e * 0.15))
		p.tube("ch.table", edge, 0.0225, 8, true)
		P.slab_leg(p, "ch.table", e * h * 0.68, 0.40, 0.402)
		p.bx("ch.table", e * h * 0.68 - 0.045, 0.0, -0.19, e * h * 0.68 + 0.045, 0.08, 0.19, 0.012, "b")
	p.bx("ch.beam", -h * 0.68, 0.15, -0.022, h * 0.68, 0.215, 0.022, 0.008, "ew")
	return nm


## THE BENCHES of whoever comes in the evening to see the rule moved. They go on after the pen, a month at a time; where they stood the wax has gone
static func _benches(k: Kit) -> void:
	for i in BENCHES.size():
		var q: Array = BENCHES[i]
		var l: float = q[3]
		k.push(k.at(Vector3(q[0], 0, q[1]), PI * 0.5 + float(q[2])))
		k.put(_settle(k, l), Transform3D.IDENTITY)
		k.sol_box(-l * 0.5, 0.0, -0.17, l * 0.5, 0.45, 0.17)
		if i == 0:      # (two cushions, one on the other: somebody is always first)
			for g in 2:
				k.put(P.cushion(k, "c.maro" if g == 0 else "c.wool"), k.at(Vector3(-0.98, 0.445 + 0.052 * g, 0.01 * g), 0.12 * g).scaled_local(Vector3(0.56, 0.62, 0.44)))
		if i == 1:      # (a bowl that has not gone back to the soup)
			k.push(k.at(Vector3(0.62, 0.436, 0.02)))
			k.lathe("m.timb", PackedVector2Array([V(0.0, 0.0), V(0.036, 0.0), V(0.040, 0.010), V(0.070, 0.040), V(0.078, 0.066), V(0.074, 0.066), V(0.066, 0.042), V(0.0, 0.014)]), 18)
			k.tube("m.pale", PackedVector3Array([Vector3(0.02, 0.022, 0.03), Vector3(-0.05, 0.074, -0.05), Vector3(-0.09, 0.098, -0.10)]), PackedFloat32Array([0.009, 0.0035, 0.004]), 6, true)
			k.pop()
		if i == 2:
			k.put(P.cushion(k, "c.grey"), k.at(Vector3(0.99, 0.447, 0.0), -0.08).scaled_local(Vector3(0.56, 0.62, 0.44)))
		k.pop()
		for j in range(1, 9):
			for e: float in [-1.0, 1.0]:
				var a := PI * 0.5 + float(q[2]) + 0.10 * (rnd(j, i + 3.0) - 0.5)
				var f := Transform3D(Basis(Vector3.UP, a), Vector3(float(q[0]) + 0.16 * (rnd(j * 3.0, i) - 0.5), 0.0011 + 0.00012 * j, float(q[1]) - 1.825 * j + 0.10 * (rnd(j, i) - 0.5)))
				if f.origin.z < TN - 0.4:
					continue
				k.push(f)
				var c := e * l * 0.34
				k.quad("ch.mark" if j < 3 else "ch.marko", Vector3(c - 0.052, 0, 0.19), Vector3(c + 0.052, 0, 0.19), Vector3(c + 0.052, 0, -0.19), Vector3(c - 0.052, 0, -0.19), Vector3.UP)
				k.pop()


## the cart a year is moved on, and a tube on it: one of the four
static func _cart(k: Kit, p: Vector3, yaw: float) -> void:
	k.push(k.at(p, yaw))
	for e: float in [-1.0, 1.0]:
		k.bx("ch.rib", -0.72, 0.30, e * 0.24 - 0.035, 0.72, 0.37, e * 0.24 + 0.035, 0.008)
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(s * 0.50, 0.19, e * 0.31)))
			k.lathe("ch.rib", PackedVector2Array([V(0.0, -0.022), V(0.165, -0.022), V(0.165, 0.022), V(0.0, 0.022)]), 24)
			k.lathe("ch.brassd", PackedVector2Array([V(0.165, -0.026), V(0.188, -0.026), V(0.188, 0.026), V(0.165, 0.026)]), 24)
			k.pop()
	for x: float in [-0.5, 0.0, 0.5]:
		k.bx("ch.rib", x - 0.05, 0.36, -0.30, x + 0.05, 0.42, 0.30, 0.008)
	for x: float in [-0.42, 0.42]:      # (two cradles)
		k.push(k.at(Vector3(x, 0.42, 0), PI * 0.5))
		var c := PackedVector2Array([V(-0.20, 0.0), V(0.20, 0.0), V(0.20, 0.10)])
		for j in 9:
			var a := -0.62 - (PI - 1.24) * j / 8.0
			c.append(V(cos(a) * 0.125, 0.19 + sin(a) * 0.125))
		c.append(V(-0.20, 0.10))
		P.slab(k, "ch.table", c, -0.03, 0.03)
		k.pop()
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0.61, 0)))
	k.lathe("ch.board", PackedVector2Array([V(0.099, -0.52), V(0.1175, -0.52), V(0.1175, -0.52), V(0.1175, 0.52), V(0.1175, 0.52), V(0.099, 0.52)]), 28)
	k.lathe("ch.beam", PackedVector2Array([V(0.099, -0.52), V(0.099, 0.52)]), 28, 0.0, TAU, true)
	k.pop()
	for x: float in [-0.42, 0.42]:
		k.tube("m.rope", PackedVector3Array([Vector3(x + 0.05, 0.46, 0.17), Vector3(x + 0.05, 0.66, 0.115), Vector3(x + 0.05, 0.735, 0.0), Vector3(x + 0.05, 0.66, -0.115), Vector3(x + 0.05, 0.46, -0.17)]), 0.008, 5)
	k.tube("ch.rib", PackedVector3Array([Vector3(0.72, 0.335, -0.2), Vector3(1.10, 0.72, -0.2)]), 0.018, 7)
	k.tube("ch.rib", PackedVector3Array([Vector3(0.72, 0.335, 0.2), Vector3(1.10, 0.72, 0.2)]), 0.018, 7)
	k.tube("ch.rib", PackedVector3Array([Vector3(1.09, 0.71, -0.28), Vector3(1.09, 0.71, 0.28)]), 0.020, 8, true)
	k.sol_box(-0.75, 0.0, -0.35, 1.13, 0.75, 0.35)
	k.pop()


## the stool runs: a push sends it on along its grooves, as far as next month. There it stops, and comes back to today, because the floor has given way a little there
static func _stool(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var home := Vector3(PEN, 0, 5.02)
	var q := Kit.new()
	q.put(_truck(q), Transform3D.IDENTITY)
	q.sol_cyl(Vector3.ZERO, 0.24, 0.80)
	var seat: Node3D = z.mover("Stool", q, k.at(home, P.face(90.0)), true)
	var go := {"how": 0, "s": 0.0, "v": 0.0, "t": 0.0}
	var in_way := func(way: float) -> bool:      # (whoever stands in the grooves is not run into)
		var w: Node3D = host.get("walker")
		if w == null:
			return false
		var p: Vector3 = (z.transform as Transform3D).affine_inverse() * w.global_position
		var ahead := (p.z - (home.z + float(go["s"]))) * way
		return absf(p.y) < 1.8 and absf(p.x - home.x) < 0.62 and ahead > 0.0 and ahead < 0.80
	z.use(Vector3(PEN, 0.85, 4.45), "Give it a push", func(_c: Dictionary) -> bool:
		go["how"] = 1
		go["v"] = 1.55
		host.call("sound", "wood", z.transform * home, 0.35)
		return true, {"id": "push", "name": "A stool on wheels", "sub": "It runs in two grooves", "reach": 1.9, "toward": home + Vector3(0, 0.08, 0), "box": [PEN - 0.30, 0.0, 4.78, PEN + 0.30, 0.13, 5.26],
			"when": func() -> bool: return int(go["how"]) == 0 and not bool(host.call("someone_near", z.transform * Transform3D(Basis.IDENTITY, home), 0.6, 0.6))})
	z.tick(func(dt: float) -> void:
		match int(go["how"]):
			1:      # (out)
				go["v"] = float(go["v"]) - 0.58 * dt
				if float(go["v"]) <= 0.0 or bool(in_way.call(1.0)):
					go["how"] = 2
					go["v"] = 0.0
					go["t"] = 0.9
			2:      # (it thinks)
				go["t"] = float(go["t"]) - dt
				if float(go["t"]) < 0.0 and not bool(in_way.call(-1.0)):
					go["how"] = 3
			3:      # (and back)
				go["v"] = maxf(float(go["v"]) - 0.16 * dt, -0.55)
				if bool(in_way.call(-1.0)):
					go["how"] = 2
					go["v"] = 0.0
					go["t"] = 0.4
			_:
				return
		go["s"] = float(go["s"]) + float(go["v"]) * dt
		if int(go["how"]) == 3 and float(go["s"]) <= 0.0:
			go["how"] = 0
			go["s"] = 0.0
			host.call("sound", "wood", z.transform * home, 0.22)
			host.call("toast", "It comes back", "It has been as far as next month. The floor has given way a little here, toward today.", 6.0)
		seat.position = home + Vector3(0, 0, float(go["s"])))


## what stands and lies where today is
static func _pen(k: Kit, z: Variant) -> void:
	_stool(k, z)
	var y := TY
	# an ink stone, wet; water; a rest with three brushes; what the brush is wiped on; tea
	k.bx("m.bas", -0.735, y, 4.44, -0.565, y + 0.028, 4.66, 0.008)
	k.quad("c.dark", Vector3(-0.715, y + 0.0285, 4.50), Vector3(-0.585, y + 0.0285, 4.50), Vector3(-0.585, y + 0.0285, 4.64), Vector3(-0.715, y + 0.0285, 4.64), Vector3.UP)
	k.push(k.at(Vector3(-0.67, y, 4.28)))
	k.lathe("m.neph", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.040, 0.022), V(0.032, 0.042), V(0.012, 0.048), V(0.012, 0.056), V(0.0, 0.056)]), 16)
	k.pop()
	for j in 5:
		k.bx("ch.table", -0.73 + 0.035 * j - 0.006, y, 4.03, -0.73 + 0.035 * j + 0.006, y + 0.034, 4.07, 0.003, "b")
	k.bx("ch.table", -0.745, y, 4.025, -0.575, y + 0.010, 4.075, 0.003, "b")
	for j in 3:
		k.push(Transform3D(Basis(Vector3.UP, 0.05 * (j - 1)) * Basis(Vector3.RIGHT, -PI * 0.5 - 0.10), Vector3(-0.712 + 0.035 * j, y + 0.040, 4.16)))
		k.put(_brush(k, j), Transform3D.IDENTITY)
		k.pop()
	k.bx("c.white", -0.745, y, 5.34, -0.575, y + 0.016, 5.50, 0.006, "b")
	k.quad("c.dark", Vector3(-0.70, y + 0.0165, 5.37), Vector3(-0.66, y + 0.0165, 5.37), Vector3(-0.64, y + 0.0165, 5.43), Vector3(-0.69, y + 0.0165, 5.44), Vector3.UP)
	k.push(k.at(Vector3(-0.68, y, 5.72)))
	k.lathe("m.white", PackedVector2Array([V(0.0, 0.0), V(0.024, 0.0), V(0.026, 0.008), V(0.044, 0.040), V(0.047, 0.056), V(0.044, 0.056), V(0.040, 0.040), V(0.0, 0.012)]), 18)
	k.lathe("ch.tea", PackedVector2Array([V(0.0425, 0.046), V(0.0, 0.046)]), 14)
	k.pop()
	# the sheet is held flat by stones, two and two
	for zz: float in [4.10, 5.62, 6.52]:
		for e: float in [-1.0, 1.0]:
			k.push(k.at(Vector3(e * 0.485, y + 0.004, zz), 0.05 * e))
			k.bx("m.neph", -0.024, 0.0, -0.075, 0.024, 0.024, 0.075, 0.008)
			k.pop()
	# a lamp of its own, brighter than the twelve, that goes with the pen
	k.push(k.at(Vector3(-0.68, y, 4.80), 0.3))
	k.lathe("ch.brassd", PackedVector2Array([V(0.0, 0.0), V(0.046, 0.0), V(0.047, 0.010), V(0.012, 0.022), V(0.008, 0.05), V(0.008, 0.30), V(0.0, 0.30)]), 16)
	k.lathe("ch.shade", PackedVector2Array([V(0.095, 0.27), V(0.075, 0.325), V(0.030, 0.352), V(0.0, 0.355)]), 20)
	k.lathe("ch.leaf", PackedVector2Array([V(0.093, 0.27), V(0.073, 0.323), V(0.0, 0.346)]), 20, 0.0, TAU, true)
	k.lathe("g.oil", PackedVector2Array([V(0.0, 0.272), V(0.020, 0.280), V(0.022, 0.300), V(0.0, 0.318)]), 10)
	k.pop()
	z.omni(Vector3(-0.64, y + 0.23, 4.82), Color(1.0, 0.73, 0.44), 1.5, 1.9, {"att": 1.3, "fog": 0.2, "gi": 0.3})


## a glass case on a stand: what the year is cut with (part). Along x
static func _case(k: Kit) -> String:
	if k.has_part("ch_case"):
		return "ch_case"
	var p := k.part("ch_case", 0.0)
	p.bx("ch.table", -0.90, 0.68, -0.30, 0.90, 0.74, 0.30, 0.010)
	for e: float in [-1.0, 1.0]:
		P.slab_leg(p, "ch.table", e * 0.62, 0.56, 0.68)
		p.bx("ch.table", e * 0.62 - 0.05, 0.0, -0.28, e * 0.62 + 0.05, 0.08, 0.28, 0.012, "b")
	p.bx("c.maro", -0.84, 0.735, -0.24, 0.84, 0.752, 0.24, 0.006, "b")
	for a: Array in [[-0.88, -0.28, 0.88, -0.27], [-0.88, 0.27, 0.88, 0.28], [-0.88, -0.27, -0.87, 0.27], [0.87, -0.27, 0.88, 0.27]]:
		p.bx("m.brass", a[0], 0.74, a[1], a[2], 0.755, a[3], 0.0, "b")
		p.bx("m.brass", a[0], 0.945, a[1], a[2], 0.960, a[3], 0.0)
	for x: float in [-0.875, 0.875]:
		for zz: float in [-0.275, 0.275]:
			p.bx("m.brass", x - 0.006, 0.75, zz - 0.006, x + 0.006, 0.95, zz + 0.006, 0.0, "tb")
	p.quad("p.pane", Vector3(-0.87, 0.755, 0.275), Vector3(0.87, 0.755, 0.275), Vector3(0.87, 0.945, 0.275), Vector3(-0.87, 0.945, 0.275), Vector3.BACK)
	p.quad("p.pane", Vector3(-0.87, 0.958, 0.27), Vector3(0.87, 0.958, 0.27), Vector3(0.87, 0.958, -0.27), Vector3(-0.87, 0.958, -0.27), Vector3.UP)
	# the shears: two long blades, one bow
	for e: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.075 * e) , Vector3(0.10, 0.758, 0.0)))
		p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
		P.slab(p, "m.iron2" if e < 0.0 else "ch.steel", PackedVector2Array([V(-0.02, -0.022), V(0.60, -0.004), V(0.66, 0.0), V(0.02, 0.030), V(-0.10, 0.018), V(-0.10, -0.012)]), 0.004 * (1.0 + e), 0.004 * (1.0 + e) + 0.006)
		p.pop()
		p.tube("ch.steel", Kit.bend(PackedVector3Array([Vector3(-0.09, 0.008, 0.0), Vector3(-0.34, 0.008, 0.075 * e), Vector3(-0.60, 0.008, 0.03 * e), Vector3(-0.66, 0.008, 0.0)]), 0.10, 5), 0.009, 7)
		p.pop()
	p.lathe_at("m.brass", V(0.10, 0.0), PackedVector2Array([V(0.016, 0.755), V(0.016, 0.782), V(0.0, 0.786)]), 12)
	return "ch_case"


## BETWEEN THE PIERS, three on a side: each is somebody's, and none is like the next
static func _alcoves(k: Kit, m: RefCounted, z: Variant) -> void:
	var amber := Color(1.0, 0.70, 0.40)
	# --- east, north: a year has been taken out, and is being read
	var t := P.table(k, 2.5, 0.86, {"key": "ch.table"})
	k.put(t, k.at(Vector3(11.36, 0, -4.6), PI * 0.5))
	k.sol_box(10.93, 0.0, -5.85, 11.79, 0.76, -3.35)
	P.seats(k, P.chair(k, "ch.table", "c.maro"), [[10.52, 0.0, -4.35, 90.0]], 0.22, 0.9)
	for e: float in [-1.0, 1.0]:      # (two spindles in two forks, and the sheet between them)
		var zz := -4.6 + e * 0.92
		for x: float in [11.09, 11.67]:
			k.bx("ch.board", x - 0.018, 0.76, zz - 0.05, x + 0.018, 0.90, zz + 0.05, 0.008, "b")
		k.tube("ch.board", PackedVector3Array([Vector3(11.04, 0.865, zz), Vector3(11.72, 0.865, zz)]), 0.014, 10, true)
		k.tube("ch.sheet", PackedVector3Array([Vector3(11.13, 0.865, zz), Vector3(11.63, 0.865, zz)]), 0.055 if e < 0.0 else 0.038, 20, true)
		for x: float in [11.04, 11.72]:
			k.ball("ch.board", Vector3(x, 0.865, zz), 0.024, 10)
	for j in 4:
		var a := -5.42 + 0.42 * j
		k.panel("page.f", Vector3(11.13, 0.7655, a), Vector3(11.13, 0.7655, a + 0.42), Vector3(11.63, 0.7655, a + 0.42), Vector3(11.63, 0.7655, a), Vector3.UP)
	k.put(P.desk_lamp(k), k.at(Vector3(11.70, 0.76, -4.28), 0.0))
	z.spot(Vector3(11.68, 1.08, -4.30), Vector3(11.3, 0.76, -4.55), amber, 2.4, 2.4, 64.0, {"att": 1.2, "edge": 0.8, "fog": 0.0, "gi": 0.3})
	z.omni(Vector3(11.5, 1.35, -4.35), amber, 1.1, 4.2, {"att": 1.35, "fog": 0.4})
	# (the tube it came out of, on two blocks, and its knob beside it)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(9.98, 0.215, -6.0)))
	k.lathe("ch.board", PackedVector2Array([V(0.099, -0.50), V(0.1175, -0.50), V(0.1175, -0.50), V(0.1175, 0.50), V(0.1175, 0.50), V(0.099, 0.50)]), 24)
	k.lathe("ch.beam", PackedVector2Array([V(0.099, -0.50), V(0.099, 0.50)]), 24, 0.0, TAU, true)
	k.pop()
	for e: float in [-1.0, 1.0]:
		k.bx("ch.table", 9.82, 0.0, -6.0 + e * 0.32 - 0.04, 10.14, 0.105, -6.0 + e * 0.32 + 0.04, 0.012, "b")
	k.sol_box(9.84, 0.0, -6.52, 10.12, 0.34, -5.48)
	# (on the wall over it: glasses, by what they make of a hand's breadth)
	k.bx("ch.table", 11.93, 1.62, -5.9, 11.985, 1.70, -3.3, 0.008)
	for j in 6:
		var r := 0.050 + 0.018 * j
		var zz := -5.62 + 0.42 * j
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(11.955, 1.56 - r * 0.2, zz)))
		var ring := PackedVector3Array()
		for q in 25:
			ring.append(Vector3(cos(TAU * q / 24.0) * r, sin(TAU * q / 24.0) * r - r - 0.17, 0.02))
		k.tube("m.brass", ring, 0.007, 6)
		k.tube("ch.board", PackedVector3Array([Vector3(0, 0.0, 0.02), Vector3(0, -0.165, 0.02)]), 0.011, 7, true)
		k.lathe_z("p.pane", Vector3(0, -r - 0.17, 0.016), r, 0.006, 20)
		k.pop()
	# --- west, north: seven rules, each worn out by a hundred years
	for j in 7:
		var y := 2.42 - 0.235 * j
		var l := 0.70
		k.bx("ch.table", -11.99, y - 0.05, -4.6 - 0.86, -11.93, y + 0.05, -4.6 - 0.80, 0.008)
		k.bx("ch.table", -11.99, y - 0.05, -4.6 + 0.80, -11.93, y + 0.05, -4.6 + 0.86, 0.008)
		k.bx("m.brass" if j > 4 else "ch.brassd", -11.935 - 0.0, y - 0.019, -4.6 - l, -11.915, y + 0.019, -4.6 + l, 0.004)
		for e: float in [-1.0, 1.0]:
			k.bx("m.brass" if j > 4 else "ch.brassd", -11.935, y - 0.055, -4.6 + e * 0.67 - 0.05, -11.912, y + 0.055, -4.6 + e * 0.67 + 0.05, 0.006)
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-11.92, y + s * 0.036, -4.6 + e * 0.745)))
				k.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.008), V(0.020 - (0.006 if e > 0.0 else 0.0), -0.008), V(0.020 - (0.006 if e > 0.0 else 0.0), 0.008), V(0.0, 0.008)]), 12)
				k.pop()
	k.put(P.bench(k, 2.2, "ch.table"), k.at(Vector3(-11.70, 0, -4.6), PI * 0.5))
	k.sol_box(-11.88, 0.0, -5.7, -11.52, 0.45, -3.5)
	k.push(k.at(Vector3(-11.99, 2.78, -4.6), PI * 0.5))
	k.put(P.sconce(k), k.at(Vector3.ZERO))
	k.pop()
	z.omni(Vector3(-11.70, 2.62, -4.6), amber, 1.35, 4.2, {"att": 1.3, "fog": 0.5, "shadow": true, "size": 0.03})
	# --- east, middle: ink
	k.put(P.table(k, 2.3, 0.74, {"key": "ch.table"}), k.at(Vector3(11.44, 0, 0.6), PI * 0.5))
	k.sol_box(11.07, 0.0, -0.55, 11.81, 0.76, 1.75)
	P.seats(k, P.stool(k, "ch.table"), [[10.62, 0.0, 0.25, 90.0]], 0.17, 0.45)
	for q: Array in [[11.35, 0.10, 0.11], [11.42, 0.62, 0.085], [11.40, 1.05, 0.075]]:
		k.push(k.at(Vector3(q[0], 0.76, q[1]), 0.1))
		var r: float = q[2]
		k.bx("m.bas", -r * 0.8, 0.0, -r * 1.25, r * 0.8, 0.032, r * 1.25, 0.010, "b")
		k.lathe("c.dark", PackedVector2Array([V(r * 0.62, 0.0325), V(0.0, 0.0325)]), 16)
		k.pop()
	k.push(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(11.37, 0.80, 0.12)))      # (the stick, standing in it as it was left)
	k.bx("c.dark", -0.014, 0.0, -0.008, 0.014, 0.10, 0.008, 0.002)
	k.quad("m.gilt", Vector3(-0.007, 0.05, 0.0085), Vector3(0.007, 0.05, 0.0085), Vector3(0.007, 0.09, 0.0085), Vector3(-0.007, 0.09, 0.0085), Vector3.BACK)
	k.pop()
	for j in 9:
		k.bx("c.dark", 11.62, 0.762 + 0.018 * (j / 3), -0.42 + 0.034 * (j % 3), 11.72, 0.776 + 0.018 * (j / 3), -0.42 + 0.034 * (j % 3) + 0.028, 0.002)
	k.bx("ch.table", 11.925, 2.03, -0.95, 11.985, 2.10, 2.15, 0.008)
	k.tube("ch.brassd", PackedVector3Array([Vector3(11.86, 2.02, -0.92), Vector3(11.86, 2.02, 2.12)]), 0.008, 6, true)
	for e: float in [-0.92, 0.6, 2.12]:
		k.tube("ch.brassd", PackedVector3Array([Vector3(11.95, 2.06, e), Vector3(11.86, 2.02, e)]), 0.006, 5)
	for j in 30:
		k.put(_brush(k, clampi(int((29 - j) / 4.0), 0, 7)), Transform3D(Basis(Vector3.UP, rnd(j) * 3.0) * Basis(Vector3.RIGHT, 0.03 * sin(j * 1.7)), Vector3(11.86, 2.012, -0.84 + 0.0995 * j)))
	k.put(P.jar(k, 0.26, 0.66, "m.pot", true), k.at(Vector3(11.55, 0, 2.15)))
	k.sol_cyl(Vector3(11.55, 0, 2.15), 0.26, 0.66)
	k.put(P.lantern(k, 0.42, 0.15, 0.36), k.at(Vector3(10.65, 3.05, 0.95)))
	z.omni(Vector3(10.65, 2.42, 0.95), amber, 1.7, 4.4, {"att": 1.3, "fog": 0.5})
	# --- west, middle: two chairs. In the evening the day is read aloud, to somebody who was out
	P.seats(k, P.chair(k, "ch.table", "c.maro"), [[-10.55, 0.0, -0.32, 172.0]], 0.22, 0.9)
	P.seats(k, P.chair(k, "ch.table", "c.wool"), [[-10.75, 0.0, 1.48, 12.0]], 0.22, 0.9)
	k.put(P.low_table(k, 0.62, 0.50, 0.50, "ch.table"), k.at(Vector3(-11.45, 0, 0.62), 0.05))
	k.sol_box(-11.76, 0.0, 0.36, -11.14, 0.5, 0.88)
	k.push(k.at(Vector3(-11.45, 0.50, 0.70)))
	P.bell(k, 0.045, 0.075, "m.brass")
	k.pop()
	k.put(P.open_leaves(k), k.at(Vector3(-11.42, 0.50, 0.46), 0.2).scaled_local(Vector3(0.62, 1.0, 0.62)))
	k.put(P.stand_lamp(k, 1.35, 0.17), k.at(Vector3(-11.55, 0, 2.02)))
	k.sol_cyl(Vector3(-11.55, 0, 2.02), 0.22, 1.35)
	z.omni(Vector3(-11.30, 1.45, 1.85), amber, 1.8, 3.0, {"att": 1.2, "fog": 0.5})
	P.rug(k, Vector3(-10.75, 0.0, 0.60), 1.9, 2.6, 0.03, "m.rug")
	P.hanging(k, m, "h.felt", 2.6, 1.9, {"p": Vector3(-11.93, 2.75, 0.6), "yaw": PI * 0.5})
	# --- east, south: beside the line that is there already, a pot has been kept warm
	_soup(k, z)
	# --- west, south: the house's own door; whoever comes that way has been outside
	k.put(P.bench(k, 1.7, "ch.table"), k.at(Vector3(-11.74, 0, 6.86), PI * 0.5))
	k.sol_box(-11.91, 0.0, 6.0, -11.57, 0.45, 7.72)
	for j in 7:
		for e: float in [-1.0, 1.0]:
			if j == 4 and e > 0.0:
				continue
			k.put(P.overshoe(k), k.at(Vector3(-11.72 + 0.02 * sin(j * 2.2), 0.0, 6.12 + 0.235 * j + e * 0.055), PI * 0.5 + 0.06 * sin(j * 4.0 + e)))
	k.bx("ch.table", -11.985, 1.58, 6.02, -11.93, 1.68, 7.70, 0.008)
	for j in 6:
		k.tube("ch.brassd", PackedVector3Array([Vector3(-11.94, 1.63, 6.18 + 0.27 * j), Vector3(-11.86, 1.63, 6.18 + 0.27 * j), Vector3(-11.85, 1.67, 6.18 + 0.27 * j)]), 0.007, 5)
	for q: Array in [[6.18, "c.wool", 0.95], [6.72, "c.maro", 1.10], [7.26, "c.grey", 1.0]]:
		_cloak(k, Vector3(-11.85, 1.64, q[0]), PI * 0.5, q[1], q[2])
	k.push(k.at(Vector3(-11.99, 2.35, 6.0), PI * 0.5))
	k.put(P.sconce(k), k.at(Vector3.ZERO))
	k.pop()
	z.omni(Vector3(-11.68, 2.2, 6.0), amber, 1.2, 4.0, {"att": 1.3, "fog": 0.5})
	# behind the four that are open, a lamp
	k.push(k.at(tube_at(7, 9, 1) + Vector3(-0.125, 0.0, 1.02)))
	for x: float in [-0.60, 0.60]:
		k.tube("ch.brassd", PackedVector3Array([Vector3(x, 0.48, 0), Vector3(x, 0.17, 0)]), 0.007, 5)
	k.bx("ch.brassd", -0.64, 0.150, -0.075, 0.64, 0.172, 0.075, 0.004)
	k.bx("ch.brassd", -0.64, -0.172, -0.075, 0.64, -0.150, 0.075, 0.004)
	k.bx("p.oil", -0.62, -0.150, -0.060, 0.62, 0.150, 0.060, 0.0, "tb")
	k.pop()
	z.omni(tube_at(7, 9, 1) + Vector3(-0.125, -0.32, 1.05), amber, 1.5, 4.6, {"att": 1.3, "fog": 0.5})
	z.omni(Vector3(9.95, 2.55, 9.55), amber, 1.1, 4.4, {"att": 1.3, "fog": 0.5})
	k.put(P.lantern(k, 0.36, 0.13, 0.32), k.at(Vector3(9.95, 3.05, 9.55)))


## a cloak on a peg: it hangs from its loop at p, and its folds grow toward its hem
static func _cloak(k: Kit, p: Vector3, yaw: float, key: String, l: float) -> void:
	var nm := "ch_cloak_%s_%d" % [key, roundi(l * 100.0)]
	if not k.has_part(nm):
		var q := k.part(nm, 40.0)
		var rows: Array = []
		for r in 8:
			var t := r / 7.0
			var row := PackedVector3Array()
			var w := lerpf(0.05, 0.27, pow(t, 0.55))
			for c in 25:
				var a := PI * c / 24.0
				var f := 1.0 + 0.16 * t * sin(c * 1.9 + l * 7.0)
				row.append(Vector3(-cos(a) * w * f, -l * t + 0.02 * sin(c * 0.9) * t, 0.012 + sin(a) * lerpf(0.035, 0.10, t) * f))
			rows.append(row)
		q.sheet(key, rows, false, -1.0, true, true)
	k.put(nm, k.at(p, yaw))


## SOUP. A small stove, a pot, and bowls for as many as may be coming
static func _soup(k: Kit, z: Variant) -> void:
	var c := Vector3(11.30, 0, 5.15)
	k.push(k.at(c))
	k.lathe("m.iron", PackedVector2Array([V(0.0, 0.10), V(0.30, 0.10), V(0.32, 0.14), V(0.33, 0.58), V(0.35, 0.62), V(0.35, 0.65), V(0.0, 0.65)]), 28)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.26, 0.12, sin(a) * 0.26), Vector3(cos(a) * 0.31, 0.0, sin(a) * 0.31)]), 0.022, 6)
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0.22, 0.62, 0.0), Vector3(0.22, 1.75, 0.0), Vector3(0.75, 1.75, 0.0)]), 0.12, 5), 0.055, 12)
	k.push(k.at(Vector3(-0.31, 0.34, 0.0), -PI * 0.5))      # (its small door stands open a finger)
	k.bx("g.valve", -0.085, -0.065, -0.012, 0.085, 0.065, 0.012, 0.0)
	k.bx("m.iron", -0.105, -0.085, -0.02, -0.080, 0.085, 0.035, 0.004)
	k.bx("m.iron", 0.080, -0.085, -0.02, 0.105, 0.085, 0.035, 0.004)
	k.bx("m.iron", -0.105, 0.060, -0.02, 0.105, 0.085, 0.035, 0.004)
	k.bx("m.iron", -0.105, -0.085, -0.02, 0.105, -0.060, 0.035, 0.004)
	for j in 4:
		k.bx("m.iron", -0.060 + 0.036 * j, -0.065, 0.012, -0.048 + 0.036 * j, 0.065, 0.024, 0.0)
	k.pop()
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.65), V(0.17, 0.65), V(0.235, 0.70), V(0.25, 0.80), V(0.225, 0.90), V(0.205, 0.925), V(0.22, 0.94), V(0.22, 0.94), V(0.20, 0.935), V(0.19, 0.90)]), 28)
	k.push(Transform3D(Basis(Vector3.BACK, 0.10), Vector3(0.02, 0.945, 0.03)))      # (a lid, not quite on: a spoon is under it)
	k.lathe("m.timb", PackedVector2Array([V(0.0, 0.0), V(0.215, 0.0), V(0.225, 0.012), V(0.215, 0.026), V(0.04, 0.034), V(0.03, 0.06), V(0.0, 0.064)]), 24)
	k.pop()
	k.tube("m.timb", PackedVector3Array([Vector3(-0.10, 0.90, 0.05), Vector3(-0.30, 0.985, 0.16), Vector3(-0.38, 1.01, 0.20)]), 0.010, 6, true)
	k.pop()
	k.sol_cyl(c, 0.36, 0.95)
	z.omni(c + Vector3(-0.62, 0.36, 0.0), Color(1.0, 0.46, 0.16), 1.5, 2.6, {"att": 1.3, "fog": 0.4, "name": "SoupFire"})
	var st := {"t": 0.0}
	var fire: OmniLight3D = z.get_node_or_null("SoupFire")
	if fire != null:
		var e0 := fire.light_energy
		z.tick(func(dt: float) -> void:
			st["t"] = float(st["t"]) + dt
			var t: float = st["t"]
			fire.light_energy = e0 * (0.86 + 0.10 * sin(t * 7.1) + 0.07 * sin(t * 12.7 + 1.0)))
	# the shelf with the bowls; a bench for whoever keeps an eye on it
	k.bx("ch.rib", 11.66, 0.90, 5.95, 11.99, 0.94, 7.55, 0.008)
	for zz: float in [6.05, 7.45]:
		k.bx("ch.table", 11.70, 0.62, zz - 0.02, 11.99, 0.90, zz + 0.02, 0.006, "t")
	k.sol_box(11.66, 0.6, 5.95, 12.0, 0.94, 7.55)
	for j in 7:
		k.push(k.at(Vector3(11.82 + 0.015 * sin(j * 3.0), 0.94, 6.09 + 0.205 * j)))
		k.lathe("m.timb" if j != 3 else "m.pot", PackedVector2Array([V(0.0, 0.0), V(0.036, 0.0), V(0.040, 0.010), V(0.070, 0.040), V(0.078, 0.066), V(0.074, 0.066), V(0.066, 0.042), V(0.0, 0.014)]), 18)
		k.pop()
	k.put(P.bench(k, 1.3, "ch.table"), k.at(Vector3(10.25, 0, 7.30), 0.0))
	k.sol_box(9.6, 0.0, 7.13, 10.9, 0.45, 7.47)
	z.omni(Vector3(11.45, 2.30, 6.4), Color(1.0, 0.70, 0.40), 1.0, 3.8, {"att": 1.3, "fog": 0.5})
	k.push(k.at(Vector3(11.99, 2.28, 6.4), -PI * 0.5))
	k.put(P.sconce(k), k.at(Vector3.ZERO))
	k.pop()


## the galleries: what the years say about one another
static func _upstairs(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.70, 0.40)
	k.push(k.at(Vector3(0, GY, 0)))
	for q: Array in [[-4.6, 4.5, 1], [0.6, 4.5, 2], [5.8, 4.5, 3], [11.0, 4.5, 5]]:      # (the east side: an index to every year, bound)
		k.push(k.at(Vector3(HX, 0, q[0]), -PI * 0.5))
		P.bookcase(k, q[1], 2.24, {"key": "ch.table", "d": 0.36, "seed": q[2], "books": "m.booksb" if int(q[2]) % 2 == 0 else "m.books"})
		k.pop()
	for q: Array in [[-4.6, 4.4, 1], [5.8, 4.4, 3]]:                                      # (the west side: what was handed in, as it came)
		k.push(k.at(Vector3(-HX, 0, q[0]), PI * 0.5))
		P.pecha_rack(k, q[1], 2.10, {"key": "ch.table", "d": 0.46, "seed": q[2], "gaps": 0.10, "base": 0.22})
		k.pop()
	k.put(P.table(k, 2.6, 0.62, {"key": "ch.table"}), k.at(Vector3(-11.62, 0, 0.6), PI * 0.5))
	k.sol_box(-11.94, 0.0, -0.7, -11.30, 0.76, 1.9)
	P.seats(k, P.stool(k, "ch.table"), [[-10.92, 0.0, -0.05, 270.0], [-10.88, 0.0, 1.28, 262.0]], 0.17, 0.45)
	k.put(P.desk_lamp(k), k.at(Vector3(-11.74, 0.76, 0.62), 0.0))
	k.put(P.open_book(k), k.at(Vector3(-11.56, 0.76, -0.10), P.face(270.0)))
	k.put(P.open_leaves(k), k.at(Vector3(-11.55, 0.76, 1.26), P.face(268.0)))
	k.push(k.at(Vector3(-HX, 0, 11.0), PI * 0.5))
	P.bookcase(k, 4.3, 2.24, {"key": "ch.table", "d": 0.36, "seed": 7, "books": "m.booksb"})
	k.pop()
	# over the reel: a bench against the white wall, and nothing on the wall
	k.put(P.bench(k, 2.6, "ch.table"), k.at(Vector3(0, 0, 15.78)))
	k.sol_box(-1.3, 0.0, 15.61, 1.3, 0.45, 15.95)
	k.pop()
	for q: Array in [[HX, -2.0, -PI * 0.5], [HX, 8.4, -PI * 0.5], [-HX, -2.0, PI * 0.5], [-HX, 8.4, PI * 0.5], [HX, 13.95, -PI * 0.5], [-HX, 13.95, PI * 0.5]]:
		k.put(P.sconce(k), k.at(Vector3(float(q[0]) - 0.02 * signf(q[0]), GY + 1.80, q[1]), q[2]))
		z.omni(Vector3(float(q[0]) - 0.42 * signf(q[0]), GY + 1.95, q[1]), amber, 1.0, 5.2, {"att": 1.25, "fog": 0.5})
	z.omni(Vector3(-11.5, GY + 1.25, 0.6), amber, 0.9, 3.6, {"att": 1.3, "fog": 0.4})


# ------------------------------------------------------------------ what stands at the Chroniclers'
## papers on a desk, in one of five ways. The desk's own frame: +z is toward whoever sits at it
static func _papers(k: Kit, how: int, y: float) -> void:
	match how % 5:
		0:
			k.put(P.open_book(k), k.at(Vector3(0.02, y, 0.06), 0.05))
			k.put(P.desk_lamp(k), k.at(Vector3(-0.46, y, -0.10)))
			_inks(k, Vector3(0.40, y, 0.02), 0.2)
		1:
			for j in 7:
				k.bx("m.parch", -0.38 + 0.004 * sin(j * 2.0), y + 0.012 * j, -0.16 + 0.006 * sin(j * 5.0), -0.16 + 0.004 * sin(j * 2.0), y + 0.012 * (j + 1) - 0.001, 0.12 + 0.006 * sin(j * 5.0), 0.0)
			k.panel("page.c", Vector3(-0.05, y + 0.002, 0.21), Vector3(0.23, y + 0.002, 0.20), Vector3(0.245, y + 0.002, -0.14), Vector3(-0.035, y + 0.002, -0.13), Vector3.UP)
			_inks(k, Vector3(0.42, y, -0.04), -0.3)
			k.push(k.at(Vector3(0.44, y, -0.22)))
			k.lathe("m.white", PackedVector2Array([V(0.0, 0.0), V(0.028, 0.0), V(0.036, 0.05), V(0.034, 0.085), V(0.031, 0.085), V(0.032, 0.05), V(0.0, 0.01)]), 16)
			k.pop()
		2:
			k.put(P.open_leaves(k), k.at(Vector3(0.0, y, 0.05), -0.04))
			k.put(P.desk_lamp(k), k.at(Vector3(0.47, y, -0.14)))
			_inks(k, Vector3(-0.46, y, 0.06), 0.1)
		3:
			k.bx("ck.dark", -0.56, y, -0.30, -0.18, y + 0.20, -0.06, 0.008, "b")
			for j in 6:
				k.bx("ck.wood", -0.545 + 0.060 * j, y + 0.015, -0.062, -0.49 + 0.060 * j, y + 0.185, -0.052, 0.003)
				k.ball("m.brass", Vector3(-0.517 + 0.060 * j, y + 0.10, -0.046), 0.007, 6)
			k.panel("page.d", Vector3(-0.10, y + 0.002, 0.22), Vector3(0.16, y + 0.002, 0.23), Vector3(0.15, y + 0.002, -0.10), Vector3(-0.11, y + 0.002, -0.11), Vector3.UP)
			k.panel("page.n", Vector3(0.22, y + 0.002, 0.16), Vector3(0.42, y + 0.002, 0.13), Vector3(0.39, y + 0.002, -0.13), Vector3(0.19, y + 0.002, -0.10), Vector3.UP)
			_inks(k, Vector3(0.50, y, 0.05), 0.4)
		_:
			k.put(P.desk_lamp(k), k.at(Vector3(-0.48, y, -0.12)))
			for j in 3:
				k.panel("page.n", Vector3(-0.28 + 0.19 * j, y + 0.002 + 0.0006 * j, 0.20 - 0.02 * j), Vector3(-0.11 + 0.19 * j, y + 0.002 + 0.0006 * j, 0.19 + 0.01 * j), Vector3(-0.10 + 0.19 * j, y + 0.002 + 0.0006 * j, -0.05 + 0.01 * j), Vector3(-0.27 + 0.19 * j, y + 0.002 + 0.0006 * j, -0.04 - 0.02 * j), Vector3.UP)
			k.bx("ck.dark", 0.36, y, -0.24, 0.56, y + 0.05, 0.04, 0.006, "b")
			for j in 9:
				k.quad("m.parch", Vector3(0.375, y + 0.052, -0.225 + 0.028 * j), Vector3(0.545, y + 0.052, -0.225 + 0.028 * j), Vector3(0.545, y + 0.080, -0.235 + 0.028 * j), Vector3(0.375, y + 0.080, -0.235 + 0.028 * j), Vector3(0, 0.3, 1).normalized())
			_inks(k, Vector3(0.30, y, -0.22), 0.0)


static func _inks(k: Kit, p: Vector3, yaw: float) -> void:
	var nm := "ck_ink"
	if not k.has_part(nm):
		var q := k.part(nm, 30.0)
		q.lathe("m.neph", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.034, 0.008), V(0.032, 0.030), V(0.018, 0.038), V(0.018, 0.046), V(0.013, 0.046), V(0.013, 0.034), V(0.0, 0.034)]), 14)
		q.tube("ck.dark", PackedVector3Array([Vector3(0.0, 0.02, 0.0), Vector3(0.05, 0.20, -0.03)]), PackedFloat32Array([0.0035, 0.0055]), 6, true)
	k.put(nm, k.at(p, yaw))


static func _dress_clerks(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.72, 0.43)
	# twelve desks that can see both clocks. The chairs were never bought together
	var j := 0
	for q: Array in desks():
		var p := pol(CC, float(q[0]) + (0.10 * sin(j * 2.3)), float(q[1]) + 0.8 * sin(j * 1.7), q[2])
		var yaw := P.face(float(q[1]) + 0.8 * sin(j * 1.7))      # (+z of it is toward whoever sits there: outward)
		k.put(P.table(k, 1.25, 0.66, {"key": "ck.wood"}), k.at(p, yaw))
		k.push(k.at(p, yaw))
		k.sol_box(-0.625, 0.0, -0.33, 0.625, 0.76, 0.33)
		k.push(k.at(Vector3.ZERO, 0.0))
		_papers(k, j * 2 + int(j / 5), 0.76)
		k.pop()
		k.pop()
		j += 1
	for i in seat_rows().size():
		var q: Array = seat_rows()[i]
		P.seats(k, P.chair(k, "ck.dark", "c.maro") if i % 4 == 1 else P.stool(k, "ck.dark"), [q], 0.22 if i % 4 == 1 else 0.17, 0.9 if i % 4 == 1 else 0.45)
	# on both sides of the partition the same book, open at the same day
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(CX + e * 1.35, 0.76, CN + 0.62)))
		k.put(P.open_book(k), k.at(Vector3(-0.05 * e, 0.0, 0.08), 0.04 * e).scaled_local(Vector3(1.35, 1.0, 1.35)))
		_inks(k, Vector3(0.52 * e, 0.0, 0.0), 0.5 * e)
		k.put(P.desk_lamp(k), k.at(Vector3(-0.80 * e, 0.0, -0.10)))
		k.push(k.at(Vector3(0.76 * e, 0.0, -0.16)))
		P.bell(k, 0.032, 0.055, "m.brass")
		k.pop()
		k.pop()
		z.lit(z.spot(Vector3(CX + e * 2.12, 1.10, CN + 0.54), Vector3(CX + e * 1.45, 0.76, CN + 0.70), amber, 2.2, 2.0, 60.0, {"att": 1.2, "edge": 0.8, "gi": 0.0, "fog": 0.0}), "dusk", 0.15)
	# what they have both written: a press for the one, and one for the other. Over each of them a lamp on a bent arm
	for e: float in [-1.0, 1.0]:
		var at := Vector3(CX + e * 5.35, 0.0, CN)
		k.push(k.at(at))
		_press(k, e)
		k.pop()
		_arm(k, at + Vector3(0, 3.06, 0), 0.0)
		z.spot(at + Vector3(0, 2.96, 0.80), at + Vector3(0, 1.05, 0.12), amber, 2.1, 4.2, 56.0, {"att": 0.8, "edge": 0.8, "fog": 0.3, "gi": 0.7, "spec": 0.15, "name": "Press%d" % int(e + 1.0)})
	# (on one side somebody is not tall enough, and has left a book out for whoever comes next)
	k.put(P.stool(k, "ck.dark"), k.at(Vector3(CX - 5.95, 0, CN + 0.72), 0.5))
	k.bx("ck.covb", CX - 6.06, 0.452, CN + 0.62, CX - 5.80, 0.500, CN + 0.82, 0.004)
	k.sol_cyl(Vector3(CX - 5.95, 0, CN + 0.72), 0.18, 0.50)
	# along the south wall, a hole for every day; and one over
	_holes(k)
	_drying(k)
	_thread(k)
	# the window does not reach so far: two lamps over the thread, and three over the holes
	for zz: float in [-6.05, -3.35]:
		_arm(k, Vector3(CX + 7.95, 2.60, zz), -PI * 0.5)
		z.spot(Vector3(CX + 7.18, 2.52, zz), Vector3(CX + 7.90, STEP2 + 1.35, zz + (0.25 if zz < -4.6 else -0.10)), amber, 2.6, 3.0, 62.0, {"att": 0.9, "edge": 0.9, "fog": 0.2, "gi": 0.0, "spec": 0.1})
	for x: float in [-4.3, 0.1, 4.4]:
		_arm(k, Vector3(CX + x, STEP2 + 2.32, CS), PI)
		z.spot(Vector3(CX + x, STEP2 + 2.24, CS - 0.82), Vector3(CX + x, STEP2 + 0.95, CS - 0.28), amber, 3.0, 3.2, 66.0, {"att": 0.9, "edge": 0.9, "fog": 0.2, "gi": 0.6 if x > 0.0 and x < 1.0 else 0.0, "spec": 0.1})
	# a stove, and what is on it. A pail, a scuttle of dung cakes, scarves on a line
	var st := Vector3(CX - 7.32, STEP2, -3.92)
	k.push(k.at(st))
	k.lathe("m.iron", PackedVector2Array([V(0.0, 0.10), V(0.26, 0.10), V(0.28, 0.14), V(0.28, 0.80), V(0.31, 0.84), V(0.31, 0.87), V(0.0, 0.87)]), 28)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		k.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.22, 0.12, sin(a) * 0.22), Vector3(cos(a) * 0.27, 0.0, sin(a) * 0.27)]), 0.020, 6)
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(-0.12, 0.85, 0.0), Vector3(-0.12, 2.35, 0.0), Vector3(-0.75, 2.35, 0.0)]), 0.12, 5), 0.055, 12)
	k.push(k.at(Vector3(0.10, 0.87, 0.04), 0.7))
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.0), V(0.12, 0.0), V(0.135, 0.03), V(0.125, 0.11), V(0.07, 0.15), V(0.05, 0.155), V(0.05, 0.165), V(0.012, 0.172), V(0.014, 0.19), V(0.0, 0.195)]), 24)
	k.tube("m.brz2", Kit.bend(PackedVector3Array([Vector3(0.12, 0.06, 0), Vector3(0.19, 0.09, 0), Vector3(0.21, 0.15, 0)]), 0.03, 3), PackedFloat32Array([0.022, 0.019, 0.017, 0.015, 0.013, 0.012]), 8)
	k.tube("m.brz2", Kit.bend(PackedVector3Array([Vector3(-0.10, 0.13, 0), Vector3(-0.07, 0.28, 0), Vector3(0.07, 0.28, 0), Vector3(0.09, 0.13, 0)]), 0.05, 4), 0.008, 6)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.32, 1.0)
	k.put(P.basket(k, 0.24, 0.34), k.at(Vector3(-0.22, 0, 0.92)))
	k.sol_cyl(Vector3(-0.22, 0, 0.92), 0.25, 0.34)
	k.pop()
	k.tube("m.rope", PackedVector3Array([Vector3(CX - 7.9, STEP2 + 1.95, -4.55), Vector3(CX - 7.2, STEP2 + 1.88, -3.5), Vector3(CX - 6.4, STEP2 + 1.93, -2.42)]), 0.006, 5)
	# by the way in: where slips are handed over. A long tray, a spike, and a bench to wait on
	k.put(P.table(k, 1.9, 0.62, {"key": "ck.wood"}), k.at(Vector3(-14.95, 0, -12.35), PI * 0.5))
	k.sol_box(-15.26, 0.0, -13.3, -14.64, 0.76, -11.4)
	for i in 3:
		k.bx("ck.dark", -15.16, 0.76, -12.86 + 0.34 * i, -14.82, 0.80, -12.58 + 0.34 * i, 0.006, "b")
		for q in 4 + 3 * i:
			k.bx("m.parch", -15.12 + 0.01 * sin(q * 3.0 + i), 0.80 + 0.003 * q, -12.83 + 0.34 * i + 0.008 * sin(q * 5.0), -14.86 + 0.01 * sin(q * 3.0 + i), 0.8025 + 0.003 * q, -12.61 + 0.34 * i + 0.008 * sin(q * 5.0))
	k.tube("m.brass", PackedVector3Array([Vector3(-14.95, 0.76, -11.62), Vector3(-14.95, 1.02, -11.62)]), PackedFloat32Array([0.004, 0.0015]), 6)
	k.lathe_at("m.brass", V(-14.95, -11.62), PackedVector2Array([V(0.045, 0.76), V(0.045, 0.770), V(0.0, 0.775)]), 16)
	for i in 14:
		k.push(Transform3D(Basis(Vector3.UP, rnd(i, 3.0) * 6.0) * Basis(Vector3.RIGHT, 0.10 * (rnd(i, 5.0) - 0.5)), Vector3(-14.95, 0.785 + 0.010 * i, -11.62)))
		k.bx("m.parch", -0.065, 0.0, -0.035, 0.065, 0.0012, 0.035)
		k.pop()
	k.put(P.bench(k, 1.9, "ck.dark"), k.at(Vector3(-13.78, 0, -13.2), PI * 0.5))
	k.sol_box(-13.96, 0.0, -14.2, -13.6, 0.45, -12.2)
	k.put(P.bench(k, 2.2, "ck.dark"), k.at(Vector3(CX - 7.70, 0, -11.2), PI * 0.5))
	k.sol_box(CX - 7.9, 0.0, -12.35, CX - 7.5, 0.45, -10.05)
	# lamps: small, one between two; and they are only wanted when the window is not enough
	for q: Array in [[5.3, 139.0, 0.0], [5.3, 193.0, 0.0], [5.3, 221.0, 0.0], [8.1, 142.0, STEP2], [8.1, 173.0, STEP2], [8.1, 203.0, STEP2], [8.1, 222.0, STEP2]]:
		z.lit(z.omni(pol(CC, q[0], q[1], float(q[2]) + 1.35), amber, 1.5, 4.6, {"att": 1.3, "fog": 0.5}), "office", 0.15 if float(q[2]) < 0.1 else 0.5)
	z.omni(st + Vector3(0.5, 0.7, -0.4), Color(1.0, 0.55, 0.25), 0.6, 2.6, {"att": 1.3, "fog": 0.3})


## a lamp on a bent arm, over something on a wall: its boss at p, and it comes out along +z of its frame
static func _arm(k: Kit, p: Vector3, yaw: float) -> void:
	var nm := "ck_arm"
	if not k.has_part(nm):
		var q := k.part(nm, 60.0)
		q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		q.lathe("m.brassl", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.040, 0.010), V(0.020, 0.018), V(0.0, 0.020)]), 16)
		q.pop()
		q.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0.02, 0.16), Vector3(0, 0.10, 0.50), Vector3(0, -0.03, 0.72)]), 0.10, 5), 0.009, 8)
		q.push(Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(0, -0.04, 0.72)))
		q.lathe("ch.green", PackedVector2Array([V(0.150, -0.120), V(0.140, -0.075), V(0.105, -0.035), V(0.045, -0.015), V(0.012, 0.0)]), 24)
		q.lathe("ch.leaf", PackedVector2Array([V(0.148, -0.120), V(0.138, -0.076), V(0.103, -0.037), V(0.044, -0.017), V(0.0, -0.004)]), 24, 0.0, TAU, true)
		q.lathe("m.brassl", PackedVector2Array([V(0.148, -0.124), V(0.156, -0.120), V(0.150, -0.113)]), 24)
		q.lathe("g.oil", PackedVector2Array([V(0.0, -0.092), V(0.028, -0.080), V(0.032, -0.056), V(0.020, -0.032), V(0.0, -0.028)]), 12)
		q.pop()
	k.put(nm, k.at(p, yaw))


## THE TWO BOOKS THAT ARE NEVER COMPARED. On either side of the window a press for one of them: the same boards, the same volumes in the same order, tied with red here and with black there.
## Its foot at the origin, its back to the wall, its face to +z
const PRW := 1.02                       # half as wide as it is inside
static func press_y(x: float) -> float:
	return 1.55 + 1.35 * (1.0 - (x / PRW) * (x / PRW))


static func _press(k: Kit, e: float) -> void:
	var ring := PackedVector2Array([V(-PRW - 0.11, 0.0)])
	var inner := PackedVector2Array([V(PRW, 0.0)])
	for j in 25:
		var x := -PRW + 2.0 * PRW * j / 24.0
		var g := V(-2.70 * x / (PRW * PRW), 1.0).normalized()      # (which way the head looks, there)
		var o := V(-g.x, g.y) if g.y > 0.0 else V(0, 1)
		ring.append(V(x, press_y(x)) + o * 0.11 if absf(x) < PRW - 0.001 else V(signf(x) * (PRW + 0.11), 1.60))
	for j in 25:
		var x := PRW - 2.0 * PRW * j / 24.0
		inner.append(V(x, press_y(x)))
	ring.append(V(PRW + 0.11, 0.0))
	inner.append(V(-PRW, 0.0))
	ring.append_array(inner)
	P.slab(k, "ck.dark", ring, 0.0, 0.34)
	var back := PackedVector2Array([V(-PRW, 0.0)])
	for j in 25:
		var x := -PRW + 2.0 * PRW * j / 24.0
		back.append(V(x, press_y(x)))
	back.append(V(PRW, 0.0))
	P.slab(k, "ck.wood", back, 0.0, 0.012)
	k.bx("ck.dark", -PRW, 0.0, 0.0, PRW, 0.20, 0.31, 0.004, "n")
	var y := 0.20
	for i in 7:
		var room := PRW - 0.004
		var lid := y + 0.355
		if y > 1.55:
			room = PRW * sqrt(maxf(0.0, 1.0 - (y - 1.55) / 1.35)) - 0.004
		k.bx("ck.dark", -room, y, 0.01, room, y + 0.022, 0.305, 0.002, "ew")
		var x := -room + 0.02
		var q := 0
		while x < room - 0.05:
			var r := _h3(q, i, 7)
			var th := 0.036 + 0.026 * r
			var hh := 0.262 + 0.034 * _h3(q, i, 11)
			if y + 0.022 + hh > press_y(maxf(absf(x), absf(x + th))) - 0.01 or x + th > room - 0.01:
				if x > 0.0:
					break
				x += 0.03
				continue
			if i == 3 and q == 17:      # (one is out)
				x += th + 0.012
				q += 1
				continue
			var fr := 0.262 + 0.010 * _h3(q, i, 5)
			var cov: String = ["ck.covg", "ck.covg", "ck.covb", "ck.covu"][int(_h3(q, i, 3) * 3.99)]
			k.bx(cov, x, y + 0.022, 0.06, x + th, y + 0.022 + hh, fr, 0.004, "nb")
			k.bx("ck.tie0" if e < 0.0 else "ck.tie1", x - 0.0008, y + 0.022 + hh * 0.66, 0.10, x + th + 0.0008, y + 0.022 + hh * 0.66 + 0.012, fr + 0.0016, 0.0, "nbtew")
			k.bx("m.parch", x + 0.006, y + 0.022 + hh * 0.30, fr - 0.002, x + th - 0.006, y + 0.022 + hh * 0.52, fr + 0.0012, 0.0, "nbtew")
			x += th + 0.0015
			q += 1
		y = lid
		if y > 2.55:
			break
	k.sol_box(-PRW - 0.11, 0.0, 0.0, PRW + 0.11, 2.6, 0.34)


## a leaf hung by its head (its frame: it hangs from the origin, its face to +z), a little curled at the foot. `blank`: with its face to the wall
static func _hung(k: Kit, key: String, w: float, h: float, curl: float) -> void:
	k.pid += 1
	var u0 := float(k.pid)
	for i in 4:
		var t0 := i / 4.0
		var t1 := (i + 1) / 4.0
		var a := Vector3(0, -h * t0, curl * t0 * t0)
		var b := Vector3(0, -h * t1, curl * t1 * t1)
		var n0 := Vector3(0, 2.0 * curl * t0 / h, 1.0).normalized()
		var n1 := Vector3(0, 2.0 * curl * t1 / h, 1.0).normalized()
		var x := Vector3(w * 0.5, 0, 0)
		M.q4(k, key, [b - x, b + x, a + x, a - x], [n1, n1, n0, n0], [V(u0 + 0.0005, t1), V(u0 + 0.9995, t1), V(u0 + 0.9995, t0), V(u0 + 0.0005, t0)])
		M.q4(k, "m.parch", [b + x - n1 * 0.0012, b - x - n1 * 0.0012, a - x - n0 * 0.0012, a + x - n0 * 0.0012], [-n1, -n1, -n0, -n0], [V(0, h * t1), V(w, h * t1), V(w, h * t0), V(0, h * t0)])


## INK IS SLOW. Along the west wall, on two cords, hangs what was written since the morning, until it does not come off on a sleeve. Four of them hang with their face to the wall
static func _drying(k: Kit) -> void:
	var x := CX - 7.95
	k.sol_box(x, 1.30, -15.2, x + 0.28, 2.6, -6.8)      # (one goes along them, not through)
	for q: Array in [[2.50, -15.1, -6.9, 0.335, 0.30, 0.42, 1.0], [1.72, -15.1, -8.4, 0.300, 0.24, 0.33, 5.0]]:
		var y: float = q[0]
		var a: float = q[1]
		var b: float = q[2]
		var hooks := 4
		for i in hooks + 1:
			var zz := lerpf(a, b, float(i) / hooks)
			k.tube("m.iron", PackedVector3Array([Vector3(x, y + 0.02, zz), Vector3(x + 0.15, y, zz), Vector3(x + 0.155, y + 0.03, zz)]), 0.004, 5)
		var sag := func(zz: float) -> float:
			var u := (zz - a) / (b - a) * hooks
			var f := u - floorf(u)
			return y - 0.055 * 4.0 * f * (1.0 - f)
		var cord := PackedVector3Array()
		for i in 41:
			var zz := lerpf(a, b, i / 40.0)
			cord.append(Vector3(x + 0.15, sag.call(zz), zz))
		k.tube("m.rope", cord, 0.0036, 5)
		var n := int((b - a) / float(q[3]))
		for i in n:
			var r := rnd(i + float(q[6]), 3.7)
			if r < 0.13:      # (somebody has been to fetch it, and the pegs have stayed)
				var zg := a + (i + 0.5) * float(q[3])
				k.bx("ck.wood", x + 0.144, float(sag.call(zg)) - 0.035, zg - 0.007, x + 0.156, float(sag.call(zg)) + 0.030, zg + 0.007, 0.0)
				continue
			var zz := a + (i + 0.5) * float(q[3]) + 0.03 * (rnd(i, 1.3) - 0.5)
			var w := float(q[4]) * (0.90 + 0.12 * rnd(i, 8.0))
			var h := float(q[5]) * (0.86 + 0.24 * rnd(i, 6.0))
			var back: bool = r > 0.91
			var at := Vector3(x + 0.155, sag.call(zz), zz)
			k.push(Transform3D(Basis(Vector3.UP, (PI * 0.5 if not back else -PI * 0.5) + 0.16 * (rnd(i, 2.0) - 0.5)) * Basis(Vector3.BACK, 0.05 * (rnd(i, 9.0) - 0.5)), at))
			_hung(k, ["page.c", "page.d", "page.f", "page.h", "page.c"][int(rnd(i, 4.4) * 4.99)], w, h, (0.035 + 0.05 * rnd(i, 5.0)) * (1.0 if not back else 0.5))
			for e: float in [-0.34, 0.34]:
				k.bx("ck.wood", w * e - 0.007, -0.038, -0.006, w * e + 0.007, 0.028, 0.008, 0.0)
			k.pop()


## how full a day's column is, 0..1: the sheet's own numbers (`ls_chronicle_scroll`: h3, full)
static func _h3(a: int, b: int, c: int) -> float:
	var n: int = ((a * 1597334673) & 0xffffffff) ^ ((b * 3812015801) & 0xffffffff) ^ ((c * 2798796415) & 0xffffffff)
	n = (n * 1597334673) & 0xffffffff
	n = n ^ (n >> 15)
	n = (n * 2246822519) & 0xffffffff
	n = n ^ (n >> 13)
	return float(n) / 4294967295.0


static func full(d: int) -> float:
	var a := _h3(d, 3, 11)
	var b := _h3(d / 5, 7, 5)
	var c := _h3(d, 9, 2)
	return 1.0 if c > 0.94 else 0.09 if c < 0.05 else lerpf(0.22, 0.86, a * a * 0.6 + b * 0.4)


## A RED THREAD. On the east wall a board with a row of pins for every day: a thread goes from day to day, and hangs as high as that day took lines. It ends today;
## and further on there is a knot on one pin
static func _thread(k: Kit) -> void:
	var s := 0.0121
	var w := 365.0 * s
	var h := 0.94
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(CX + 7.95, STEP2 + 1.02, -4.62)))      # (its x runs to the south, and it looks west)
	k.bx("ck.dark", -w * 0.5 - 0.13, -0.14, 0.0, w * 0.5 + 0.13, h + 0.20, 0.035, 0.010, "n")
	k.bx("ch.sheetb", -w * 0.5 - 0.06, -0.07, 0.034, w * 0.5 + 0.06, h + 0.13, 0.040, 0.0, "n")
	for i in 5:      # (its lines: a quarter, a half ...)
		k.bx("ck.dark", -w * 0.5, h * i / 4.0 - 0.0008, 0.0405, w * 0.5, h * i / 4.0 + 0.0008, 0.0412, 0.0, "n")
	for j in 13:
		var x := -w * 0.5 + w * j / 12.0
		k.bx("ck.dark", x - 0.0012, 0.0, 0.0405, x + 0.0012, h, 0.0412, 0.0, "n")
		if j < 12:
			k.put(P.sigil(k, (j * 5 + 3) % 16, "ch.line", false), Transform3D(Basis.IDENTITY, Vector3(x + w / 24.0, h + 0.068, 0.041)).scaled_local(Vector3(0.080, 0.080, 0.05)))
	var line := PackedVector3Array()
	for d in 365:
		var x := -w * 0.5 + (d + 0.5) * s
		var y := h * full(d) if d <= int(FIRST) else 0.0
		k.quad("ch.line", Vector3(x - 0.0016, y - 0.0016, 0.060), Vector3(x + 0.0016, y - 0.0016, 0.060), Vector3(x + 0.0016, y + 0.0016, 0.060), Vector3(x - 0.0016, y + 0.0016, 0.060), Vector3.BACK)
		if d <= int(FIRST):
			line.append(Vector3(x, y, 0.0555 + 0.0015 * (d % 2)))
	k.tube("ch.thread", line, 0.0021, 4)
	var last := line[line.size() - 1]      # (and what is left of it hangs on its spool from the last pin)
	k.tube("ch.thread", PackedVector3Array([last, last + Vector3(0.004, -0.10, 0.006), last + Vector3(0.0, -0.19, 0.004)]), 0.0021, 4)
	k.push(k.at(last + Vector3(0, -0.245, 0.018)))
	k.lathe("ck.wood", PackedVector2Array([V(0.0, 0.0), V(0.020, 0.0), V(0.020, 0.008), V(0.010, 0.012), V(0.010, 0.050), V(0.020, 0.054), V(0.020, 0.062), V(0.0, 0.062)]), 14)
	k.lathe("ch.thread", PackedVector2Array([V(0.011, 0.012), V(0.016, 0.018), V(0.016, 0.044), V(0.011, 0.050)]), 14)
	k.pop()
	var xa := -w * 0.5 + (AHEAD + 0.5) * s
	k.ball("ch.thread", Vector3(xa, h * 0.12, 0.058), 0.0062, 8)
	k.tube("ch.thread", PackedVector3Array([Vector3(xa, h * 0.12, 0.058), Vector3(xa + 0.007, h * 0.12 - 0.030, 0.050), Vector3(xa + 0.004, h * 0.12 - 0.052, 0.046)]), 0.0018, 4)
	k.pop()


## [x, y, z, azimuth] of the fourteen: twelve at their desks, and one on either side of the partition
static func seat_rows() -> Array:
	var o: Array = []
	var j := 0
	for q: Array in desks():
		var a := float(q[1]) + 0.8 * sin(j * 1.7)
		var p := pol(CC, float(q[0]) + 0.10 * sin(j * 2.3) + 0.60, a + 0.6 * sin(j * 3.1), q[2])
		o.append([p.x, p.y, p.z, fposmod(a + 180.0 + 4.0 * sin(j * 4.7), 360.0)])
		j += 1
	o.append([CX - 1.32, 0.0, CN + 1.32, 0.0])
	o.append([CX + 1.38, 0.0, CN + 1.32, 0.0])
	return o


## three hundred and sixty-six holes for slips
static func _holes(k: Kit) -> void:
	var nx := 61
	var ny := 6
	var c := 0.205
	var h := 0.232
	var w := nx * c
	k.push(k.at(Vector3(CX + 0.35, STEP2, CS), PI))      # (it looks to the north: its x runs westward)
	k.bx("ck.dark", -w * 0.5 - 0.05, 0.0, 0.0, w * 0.5 + 0.05, 0.44, 0.34, 0.008, "nb")
	k.bx("ck.dark", -w * 0.5 - 0.08, 0.44 + ny * h, 0.0, w * 0.5 + 0.08, 0.50 + ny * h, 0.36, 0.010, "n")
	k.quad("ck.dark", Vector3(-w * 0.5, 0.44, 0.012), Vector3(w * 0.5, 0.44, 0.012), Vector3(w * 0.5, 0.44 + ny * h, 0.012), Vector3(-w * 0.5, 0.44 + ny * h, 0.012), Vector3.BACK)
	for i in nx + 1:
		var x := -w * 0.5 + c * i
		k.bx("ck.wood", x - (0.022 if i % 10 == 0 else 0.007), 0.44, 0.0, x + (0.022 if i % 10 == 0 else 0.007), 0.44 + ny * h, 0.31, 0.002, "nbt")
	for i in ny + 1:
		k.bx("ck.wood", -w * 0.5, 0.44 + h * i - 0.007, 0.0, w * 0.5, 0.44 + h * i + 0.007, 0.305, 0.002, "n")
	for i in nx:
		for q in ny:
			var last := i == nx - 1 and q == 0
			var n := 11 if last else int(rnd(i, q) * 5.0)
			var x := -w * 0.5 + c * (i + 0.5)
			var y := 0.44 + h * q + 0.008
			for s in n:
				var t := rnd(i * 7 + s, q * 3 + 1.0)
				var d := 0.27 + 0.05 * t if last else 0.20 + 0.09 * t
				k.bx("m.parch", x - 0.070 + 0.02 * t, y + 0.0165 * s, 0.05, x + 0.050 + 0.02 * t, y + 0.0165 * s + (0.013 if t > 0.5 else 0.007), d, 0.0, "nb")
	k.sol_box(-w * 0.5 - 0.05, 0.0, 0.0, w * 0.5 + 0.05, 0.5 + ny * h, 0.36)
	k.pop()


# ------------------------------------------------------------------ what stands in the Treasury
static func _bale(k: Kit, w: float, h: float, d: float, key: String) -> String:
	var nm := "ct_bale_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(h * 100.0), roundi(d * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	# (cloth sewn round something that was pressed: no edge of it is sharp, and it is fuller in the middle than at the seams)
	var e := 0.36
	var at := func(f: float, t: float) -> Vector3:
		var cf := pow(maxf(cos(f), 0.0), e)
		var q := Vector3(signf(cos(t)) * pow(absf(cos(t)), e) * cf * w * 0.5, signf(sin(f)) * pow(absf(sin(f)), e) * h * 0.5, signf(sin(t)) * pow(absf(sin(t)), e) * cf * d * 0.5)
		q *= 1.0 + 0.012 * sin(q.x * 31.0 + q.y * 17.0) * sin(q.z * 27.0 + 1.0)
		return q + Vector3(0, h * 0.5, 0)
	var rows: Array = []
	for i in 11:
		var row := PackedVector3Array()
		for j in 25:
			row.append(at.call(-PI * 0.5 + PI * i / 10.0, TAU * j / 24.0))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	for x: float in [-w * 0.27, w * 0.27]:
		var loop := PackedVector3Array()
		for j in 25:
			var t := TAU * j / 24.0
			loop.append(Vector3(x, h * 0.5 + signf(sin(t)) * pow(absf(sin(t)), e) * (h * 0.5 + 0.003), signf(cos(t)) * pow(absf(cos(t)), e) * (d * 0.5 + 0.003)))
		p.tube("m.rope", loop, 0.008, 5)
	var belt := PackedVector3Array()
	for j in 25:
		var t := TAU * j / 24.0
		belt.append(Vector3(signf(cos(t)) * pow(absf(cos(t)), e) * (w * 0.5 + 0.004), h * 0.52, signf(sin(t)) * pow(absf(sin(t)), e) * (d * 0.5 + 0.004)))
	p.tube("m.rope", belt, 0.008, 5)
	return nm


## a bolt of silk, its end toward one (part): its middle at the origin
static func _bolt(k: Kit, key: String, r: float) -> String:
	var nm := "ct_bolt_%s_%d" % [key, roundi(r * 1000.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 50.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe(key, PackedVector2Array([V(r, -0.78), V(r, 0.0), V(r * 0.97, 0.012), V(r * 0.80, 0.004), V(r * 0.62, 0.010), V(r * 0.44, 0.003), V(0.022, 0.008)]), 20)
	p.lathe("ct.wood", PackedVector2Array([V(0.024, -0.02), V(0.024, 0.045), V(0.018, 0.050), V(0.0, 0.050)]), 10)
	p.pop()
	return nm


## a casket (part) with a cord round it and a seal
static func _casket(k: Kit, w: float, h: float, d: float, key: String) -> String:
	var nm := "ct_cask_%d_%d_%s" % [roundi(w * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 50.0)
	p.bx(key, -w * 0.5, 0.02, -d * 0.5, w * 0.5, h * 0.70, d * 0.5, 0.010)
	p.bx(key, -w * 0.5 - 0.008, h * 0.70, -d * 0.5 - 0.008, w * 0.5 + 0.008, h, d * 0.5 + 0.008, 0.018)
	for x: float in [-w * 0.5 + 0.02, w * 0.5 - 0.02]:
		p.bx("m.brass", x - 0.014, 0.0, -d * 0.5 - 0.010, x + 0.014, h * 0.70, d * 0.5 + 0.010, 0.002)
	p.bx("c.saff", -0.008, h * 0.05, d * 0.5 + 0.009, 0.008, h + 0.002, d * 0.5 + 0.013, 0.0)
	p.bx("c.saff", -0.008, h - 0.001, -d * 0.5, 0.008, h + 0.004, d * 0.5 + 0.013, 0.0)
	p.lathe_z("m.redd", Vector3(0, h * 0.46, d * 0.5 + 0.012), 0.024, 0.008, 12)
	return nm


## the bays of the vault: [the middle of it (z), which side, what is in it]
const BAYS := [2.9, 7.5, 12.1]
const SALTLAMP := Vector3(29.10, 0.74, 3.87)


static func _dress_treasury(k: Kit, z: Variant) -> void:
	P.door(z, "chr.tred", Transform3D(Basis(Vector3.UP, PI), Vector3(17.0, 0, -2.8)), 1.6, 2.6, {"rise": 1.5, "back": 0.14, "key": "ch.doorr", "strap": "ch.steel"})
	for e: float in [-1.0, 1.0]:
		for j in 3:
			if e > 0.0 and j == 2:
				continue
			_bay(k, e, j)
			_bay_light(k, z, e, j)
	_cloth(k, z)
	# the two who weigh stand each at their own balance, and have a desk: the partition is between them
	for e: float in [-1.0, 1.0]:
		k.put(P.table(k, 1.3, 0.56, {"key": "ct.wood", "h": 0.98}), k.at(Vector3(TC + e * 0.40, 0, BZ - 3.05), PI * 0.5))
		k.sol_box(TC + e * 0.40 - 0.28, 0.0, BZ - 3.7, TC + e * 0.40 + 0.28, 0.98, BZ - 2.4)
		k.put(P.open_book(k), k.at(Vector3(TC + e * 0.40, 0.98, BZ - 3.0), PI * 0.5 * e))
		_inks(k, Vector3(TC + e * 0.46, 0.98, BZ - 2.62), 0.4)
	# the painted arcs on the white wall, on which the needles' shadows are read
	for e: float in [-1.0, 1.0]:
		var g := (TZ1 - LAMP.z - 0.12) / (BZ - LAMP.z - 0.12)
		var c := Vector3(TC + e * BX_ * g, LAMP.y - 0.04 + (3.71 - LAMP.y + 0.04) * g, TZ1 - 0.004)
		var r := 0.80 * g
		for i in 41:
			var a := deg_to_rad(-20.0 + i)
			var l := 0.20 if i == 20 else 0.12 if i % 5 == 0 else 0.055
			var u := Vector3(sin(a), cos(a), 0)
			var s := Vector3(cos(a), -sin(a), 0) * (0.007 if i == 20 else 0.004)
			k.quad("ct.ink" if i != 20 else "ct.red", c + u * r - s, c + u * r + s, c + u * (r + l) + s, c + u * (r + l) - s, Vector3.FORWARD)
		var pts := PackedVector3Array()
		for i in 31:
			var a := deg_to_rad(-20.6 + 41.2 * i / 30.0)
			pts.append(c + Vector3(sin(a), cos(a), 0) * (r - 0.012))
		for i in 30:
			var d := (pts[i + 1] - pts[i]).cross(Vector3.BACK).normalized() * 0.006
			k.quad("ct.ink", pts[i] - d, pts[i + 1] - d, pts[i + 1] + d, pts[i] + d, Vector3.FORWARD)
	# on the floor: a cart half unloaded; the calendar in its case, tried and put back
	k.push(k.at(Vector3(TC - 4.9, 0, 3.0), 0.24))
	k.bx("ct.wood", -0.55, 0.24, -0.85, 0.55, 0.29, 0.85, 0.008)
	for e: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(e * 0.47, 0.12, s * 0.58)))
			k.lathe("ch.brassd", PackedVector2Array([V(0.0, -0.025), V(0.12, -0.025), V(0.12, 0.025), V(0.0, 0.025)]), 20)
			k.pop()
	k.put(_bale(k, 0.86, 0.36, 0.62, "ct.sack"), k.at(Vector3(0.0, 0.29, -0.42)))
	k.put(_bale(k, 0.86, 0.36, 0.62, "ct.sack"), k.at(Vector3(0.02, 0.29, 0.30), 0.05))
	k.put(_bale(k, 0.86, 0.36, 0.62, "ct.sack"), k.at(Vector3(-0.03, 0.65, -0.20), -0.06))
	k.tube("ct.wood", PackedVector3Array([Vector3(-0.42, 0.28, -0.85), Vector3(-0.42, 1.0, -1.10), Vector3(0.42, 1.0, -1.10), Vector3(0.42, 0.28, -0.85)]), 0.020, 7)
	k.sol_box(-0.58, 0.0, -1.1, 0.58, 1.0, 0.88)
	k.pop()
	k.put(P.low_table(k, 0.9, 0.6, 0.62, "ct.wood"), k.at(Vector3(TC + 4.55, 0, 2.7), -0.25))
	k.sol_box(TC + 4.05, 0.0, 2.32, TC + 5.05, 0.62, 3.08)
	k.push(k.at(Vector3(TC + 4.55, 0.62, 2.7), -0.25))
	k.bx("ch.doorr", -0.30, 0.0, -0.21, 0.30, 0.05, 0.21, 0.010, "b")
	k.bx("c.maro", -0.27, 0.046, -0.18, 0.27, 0.056, 0.18, 0.004, "b")
	for i in 91:      # (ninety-one days: a stone for each)
		var a := i * 2.39996
		var r := 0.158 * sqrt((i + 0.5) / 91.0)
		k.ball("m.neph" if i % 7 != 0 else "m.brass", Vector3(cos(a) * r * 1.4, 0.060, sin(a) * r), 0.0068, 6)
	k.push(Transform3D(Basis(Vector3.RIGHT, -1.9), Vector3(0, 0.05, -0.215)))
	k.bx("ch.doorr", -0.30, 0.0, -0.42, 0.30, 0.022, 0.0, 0.008)
	k.pop()
	k.pop()


## a bay behind its gate
static func _bay(k: Kit, e: float, j: int) -> void:
	var z0: float = BAYS[j] - 1.86
	var z1: float = BAYS[j] + 1.86
	var g := 6.55                       # the gate stands here, from the middle of the room
	var sh := [[0.16, 1.28], [0.98, 1.28], [1.72, 1.12], [2.36, 0.86]]
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * e), Vector3(TC + e * 7.95, 0, BAYS[j])))      # (z comes out of the wall, x runs along it)
	var salt := j == 0 and e > 0.0
	for q: Array in sh:
		if salt and float(q[0]) > 1.8:
			continue
		k.bx("ct.wood", -1.84, float(q[0]) - 0.05, 0.02, 0.05 if salt and float(q[0]) > 0.5 and float(q[0]) < 1.5 else 1.84, float(q[0]), q[1], 0.006)
	for x: float in ([-1.82, -0.62, 0.015, 1.82] if salt else [-1.82, -0.62, 0.62, 1.82]):
		for d: float in [1.20, 0.62]:
			var top := TSP + TRI * (1.0 - pow((7.95 - d) / 7.95, 2.0))
			k.bx("ct.wood", x - 0.035, 0.0, d - 0.035, x + 0.035, minf(2.36, top - 0.12), d + 0.035, 0.006, "b")
	var y := 0.16
	match [int(e), j]:
		[-1, 0]:      # books, and among them the one that was asked for
			for i in 13:
				for q in 2:
					k.put(P.pecha(k, 0.19, 0.13, ["c.saff", "c.maro", "c.brok"][(i + q) % 3], 0.60), k.at(Vector3(-1.62 + 0.27 * i, 0.98 + 0.075 + 0.145 * q, 1.06 + 0.02 * sin(i * 3.0 + q))))
			for i in 9:
				k.put(_casket(k, 0.30, 0.24, 0.34, "ch.doorr" if i % 3 != 1 else "ct.wood"), k.at(Vector3(-1.52 + 0.38 * i, 1.72, 0.82 + 0.02 * sin(i * 2.0)), 0.05 * sin(i * 5.0)))
			for i in 5:
				k.put(P.chest(k, 0.62, 0.55, 0.50, "ct.wood"), k.at(Vector3(-1.50 + 0.74 * i, y, 0.82)))
		[-1, 1]:      # silk
			for q: Array in [[0.16, 0.098, 9, 3], [0.98, 0.080, 11, 3], [1.72, 0.072, 12, 2]]:
				var r: float = q[1]
				for row in int(q[3]):
					for i in int(q[2]) - row:
						k.put(_bolt(k, ["c.maro", "c.saff", "c.white", "c.brok", "c.maro", "c.kesa"][(i * 5 + row * 2 + int(float(q[0]) * 10.0)) % 6], r), k.at(Vector3(-1.60 + r + (i + row * 0.5) * (3.2 / float(q[2])), float(q[0]) + r + row * r * 1.74, 1.10 + 0.02 * sin(i * 2.0 + row))))
		[-1, 2]:      # paper, corded; and on the top shelf four small tins that weigh a kilogram each
			for q: Array in [[0.16, 2], [0.98, 1]]:
				for row in int(q[1]):
					for i in 5:
						k.put(_bale(k, 0.62, 0.32, 0.86, "ct.sack"), k.at(Vector3(-1.42 + 0.71 * i, float(q[0]) + 0.325 * row, 0.74), 0.03 * sin(i * 4.0 + row)))
			for i in 4:
				k.push(k.at(Vector3(-0.35 + 0.24 * i, 1.72, 0.86)))
				k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.075, 0.0), V(0.078, 0.01), V(0.078, 0.145), V(0.082, 0.150), V(0.082, 0.175), V(0.0, 0.180)]), 20)
				k.lathe("c.saff", PackedVector2Array([V(0.0790, 0.03), V(0.0790, 0.10)]), 20)
				k.pop()
			for i in 6:
				k.put(_casket(k, 0.24, 0.20, 0.30, "ct.wood"), k.at(Vector3((-1.55 + 0.30 * i) if i < 3 else (0.80 + 0.30 * (i - 3)), 1.72, 0.80)))
		[1, 0]:       # tea in cakes, sewn into hide; salt, in slabs
			for row in 4:
				for i in 6:
					k.put(_bale(k, 0.27, 0.17, 0.60, "ct.hide"), k.at(Vector3(-1.62 + 0.29 * i, 0.16 + 0.175 * row, 0.80), 0.02 * sin(i * 3.0 + row)))
			_salt(k)
			for i in 12:
				k.put(_bale(k, 0.27, 0.17, 0.60, "ct.hide"), k.at(Vector3(-1.62 + 0.29 * (i % 6), 0.98 + 0.175 * int(i / 6.0), 0.80), 0.02 * sin(i * 7.0)))
			for i in 8:
				k.put(P.jar(k, 0.13, 0.34, "m.white", true), k.at(Vector3(-1.55 + 0.44 * i, 1.155 if i > 90 else 1.72, 0.70)))
		_:            # what he sends that is not weighed twice: gold leaf in thin boxes; our silk, embroidered; a title, in a tube
			for i in 6:
				k.put(_casket(k, 0.20, 0.09, 0.26, "ch.doorr"), k.at(Vector3(-1.45 + 0.25 * i, 1.72, 0.80)))
				k.put(_casket(k, 0.20, 0.09, 0.26, "ch.doorr"), k.at(Vector3(-1.45 + 0.25 * i, 1.815, 0.80), 0.03 * sin(i * 3.0)))
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.95, 1.80, 0.86)))
			k.lathe("m.gilt", PackedVector2Array([V(0.0, -0.36), V(0.040, -0.36), V(0.046, -0.345), V(0.046, -0.30), V(0.038, -0.29), V(0.038, 0.29), V(0.046, 0.30), V(0.046, 0.345), V(0.040, 0.36), V(0.0, 0.36)]), 20)
			k.pop()
			k.bx("ct.wood", 0.55, 1.72, 0.78, 0.63, 1.765, 0.94, 0.008, "b")
			k.bx("ct.wood", 1.27, 1.72, 0.78, 1.35, 1.765, 0.94, 0.008, "b")
			for q: Array in [[0.16, 0.098, 9, 2], [0.98, 0.080, 10, 1]]:
				var r: float = q[1]
				for row in int(q[3]):
					for i in int(q[2]) - row:
						k.put(_bolt(k, "c.brok" if i % 2 == 0 else "c.kesa", r), k.at(Vector3(-1.60 + r + (i + row * 0.5) * (3.2 / float(q[2])), float(q[0]) + r + row * r * 1.74, 1.10 + 0.02 * sin(i * 2.0 + row))))
	k.pop()
	# the gate: bars between two rails, up to the vault. One leaf of one of them stands open
	var x := TC + e * g
	var top := TSP + TRI * (1.0 - pow(g / 7.95, 2.0)) - 0.10
	var nm := k.stands("ct_leaf")
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)      # (hinged at x 0, running to +x)
		var W := 1.84
		for yy: float in [0.05, 1.10, 2.30, top - 0.06]:
			p.bx("ct.bronze", 0.0, yy, -0.016, W, yy + 0.05, 0.016, 0.004)
		for i in 17:
			var xx := 0.02 + (W - 0.04) * i / 16.0
			p.bx("ct.bronze", xx - (0.018 if i % 16 == 0 else 0.0085), 0.05, -(0.018 if i % 16 == 0 else 0.0085), xx + (0.018 if i % 16 == 0 else 0.0085), top, 0.018 if i % 16 == 0 else 0.0085, 0.0, "b")
		for i in 8:
			var a := TAU * i / 8.0
			p.tube("ct.bronze", PackedVector3Array([Vector3(W * 0.5, 1.72, 0.0), Vector3(W * 0.5 + cos(a) * 0.40, 1.72 + sin(a) * 0.40, 0.0)]), 0.012, 6)
		var ring := PackedVector3Array()
		for i in 33:
			ring.append(Vector3(W * 0.5 + cos(TAU * i / 32.0) * 0.40, 1.72 + sin(TAU * i / 32.0) * 0.40, 0.0))
		p.tube("ct.bronze", ring, 0.018, 7)
	for s: float in [-1.0, 1.0]:
		var open := 1.15 if e < 0.0 and j == 1 and s > 0.0 else 0.0
		var way := PI * 0.5 if s < 0.0 else -PI * 0.5      # (from either end of the bay toward its middle: along +z, along -z)
		k.put(nm, Transform3D(Basis(Vector3.UP, -way + open * e * s), Vector3(x, 0.0, z0 if s < 0.0 else z1)))
		if open == 0.0:
			k.sol_box(x - 0.04, 0.0, z0 if s < 0.0 else BAYS[j], x + 0.04, 2.6, BAYS[j] if s < 0.0 else z1)
	for zz: float in [z0, z1]:
		k.bx("ct.bronze", x - 0.035, 0.0, zz - 0.035, x + 0.035, top + 0.05, zz + 0.035, 0.006, "b")
		k.sol_box(minf(x, TC + e * 7.95), 0.0, zz - 0.04, maxf(x, TC + e * 7.95), 2.6, zz + 0.04)


## ten plates of salt, a man's load each: six lie, and four have been stood on their edges before a lamp
static func _salt(k: Kit) -> void:
	for i in 6:
		k.push(k.at(Vector3(0.88 + 0.03 * sin(i * 4.0), 0.205 + 0.050 * i, 1.00 + 0.015 * sin(i * 3.0)), 0.03 * sin(i * 5.0)))
		k.bx("ct.salt", -0.55, 0.0, -0.20, 0.55, 0.040, 0.20, 0.009)
		k.pop()
		for x: float in [0.52, 1.24]:
			k.bx("ct.wood", x - 0.02, 0.160 if i == 0 else 0.195 + 0.050 * i, 0.82, x + 0.02, 0.206 + 0.050 * i, 1.18, 0.0)
	for i in 4:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.127) * Basis(Vector3.BACK, 0.012 * sin(i * 5.0)), Vector3(0.31 + 0.445 * i, 0.165, 0.735)))
		var u := 0.03 + 0.07 * rnd(i, 3.0)
		P.slab(k, "ct.salt", PackedVector2Array([V(-0.212, 0.012), V(-0.200, 0.0), V(0.206, 0.0), V(0.212, 0.02), V(0.210, 1.10 - u * 1.6), V(0.150 - u, 1.10 - u * 0.5), V(0.02, 1.095), V(-0.18, 1.10), V(-0.210, 1.075)]), -0.020, 0.020)
		k.pop()
	k.lathe_at("ch.brassd", V(0.97, 0.30), PackedVector2Array([V(0.0, 0.16), V(0.085, 0.16), V(0.085, 0.175), V(0.02, 0.20), V(0.014, 0.60), V(0.055, 0.64), V(0.060, 0.665), V(0.0, 0.655)]), 16)
	k.put(P.flame(k), k.at(Vector3(0.97, 0.66, 0.30)))


## behind every gate a lamp hangs: what is in there shines, and the bars lie on the floor
static func _bay_light(k: Kit, z: Variant, e: float, j: int) -> void:
	var warm := Color(1.0, 0.70, 0.40)
	var salt := j == 0 and e > 0.0
	var at := Vector3(TC + e * 6.99, 0.0, BAYS[j] - (0.92 if salt else 0.0))
	var top := TSP + TRI * (1.0 - pow(6.99 / 7.95, 2.0))
	k.put(P.lantern(k, 0.42, 0.085, 0.20, "p.oil"), k.at(at + Vector3(0, top, 0)))
	z.omni(at + Vector3(-e * 0.10, top - 0.52, 0), warm, 1.15, 3.1, {"att": 1.15, "fog": 0.3, "gi": 0.8, "name": "Bay%d%d" % [int(e + 1.0), j]})
	z.spot(at + Vector3(0, top - 0.72, 0), Vector3(TC + e * 3.2, 0.0, BAYS[j]), warm, 1.9, 6.4, 64.0, {"att": 0.9, "edge": 0.7, "shadow": true, "size": 0.0, "casts": Kit.STANDS, "bias": 0.03, "nbias": 1.0, "fog": 0.5, "gi": 0.6, "spec": 0.2, "name": "Bars%d%d" % [int(e + 1.0), j]})
	if salt:
		z.omni(SALTLAMP, Color(1.0, 0.62, 0.32), 1.2, 1.5, {"att": 1.2, "fog": 0.0, "gi": 0.6, "name": "SaltLamp"})
		z.omni(Vector3(28.45, 0.75, 3.87), Color(1.0, 0.42, 0.18), 0.55, 2.6, {"att": 1.2, "fog": 0.6, "gi": 0.6, "stands": "the salt"})


## ONE THING UNDER A CLOTH. It has been put to face the wall, and the wall has been painted since
static func _cloth(k: Kit, z: Variant) -> void:
	var c := Vector3(TC + 6.15, 0, 12.1)
	# fresh paint, not quite to the corners; the pot, and the brush across it
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(TC + 7.95, 0, 12.1)))
	var pl := PackedVector2Array([V(-1.28, 0.02), V(1.22, 0.02), V(1.26, 0.6), V(1.19, 1.2), V(1.24, 1.83), V(0.4, 1.86), V(-0.6, 1.81), V(-1.22, 1.85), V(-1.30, 1.1)])
	var f := PackedVector3Array()
	for q: Vector2 in pl:
		f.append(Vector3(q.x, q.y, 0.004))
	k.face("ct.lime", f, Vector3.BACK)
	k.pop()
	k.push(k.at(Vector3(TC + 7.45, 0, 13.55)))
	k.lathe("m.timb", PackedVector2Array([V(0.0, 0.0), V(0.12, 0.0), V(0.14, 0.24), V(0.14, 0.24), V(0.128, 0.24), V(0.12, 0.20), V(0.0, 0.20)]), 20)
	k.lathe("ct.lime", PackedVector2Array([V(0.122, 0.205), V(0.0, 0.205)]), 16)
	k.tube("m.timb", PackedVector3Array([Vector3(-0.26, 0.25, 0.03), Vector3(0.10, 0.25, -0.02)]), 0.011, 7, true)
	k.bx("ct.lime", 0.10, 0.225, -0.06, 0.19, 0.275, 0.02, 0.01)
	k.pop()
	# itself
	k.bx("ct.wood", c.x - 0.48, 0.0, c.z - 0.48, c.x + 0.48, 0.16, c.z + 0.48, 0.015, "b")
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var row := PackedVector3Array()
		for i in 49:
			var a := TAU * (i % 48) / 48.0
			# (shoulders, a neck, something above: and then only cloth, that falls)
			var w := lerpf(0.0, 0.17, smoothstep(0.0, 0.10, t)) + 0.06 * exp(-pow((t - 0.16) / 0.05, 2.0)) - 0.035 * exp(-pow((t - 0.28) / 0.05, 2.0)) + 0.20 * smoothstep(0.26, 0.46, t) + 0.14 * smoothstep(0.55, 1.0, t)
			var fold := 1.0 + (0.02 + 0.13 * smoothstep(0.30, 1.0, t)) * sin(a * 11.0 + 1.2 * sin(a * 2.0)) * (0.7 + 0.3 * sin(a * 3.0))
			var y := 1.62 - 1.45 * t + 0.03 * sin(a * 2.0 + 0.7) * (1.0 - t)
			row.append(Vector3(c.x + cos(a) * w * fold * 1.05, maxf(0.012, y), c.z + sin(a) * w * fold * 1.18))
		rows.append(row)
	k.sheet("ct.cloth", rows, true, -1.0, true)
	k.tube("c.saff", _loop(c, 0.265, 1.17), 0.011, 6)
	k.tube("c.saff", _loop(c, 0.44, 0.62), 0.011, 6)
	k.sol_cyl(c, 0.5, 1.6)
	# the marks it has made on the floor: four quarter rounds, no two alike
	for i in 4:
		var pts := PackedVector3Array()
		var a0 := 0.4 + 0.24 * i
		var rr := 0.72 + 0.045 * i
		for q in 15:
			var a := a0 + (PI * 0.82 + 0.1 * i) * q / 14.0
			pts.append(Vector3(c.x + cos(a + PI * 0.5) * rr, 0.0035, c.z + sin(a + PI * 0.5) * rr))
		for q in 14:
			var d := (pts[q + 1] - pts[q]).cross(Vector3.UP).normalized() * (0.004 + 0.0045 * rnd(q, i))
			k.quad("ct.scar", pts[q] - d, pts[q + 1] - d, pts[q + 1] + d, pts[q] + d, Vector3.UP)
	z.omni(Vector3(TC + 6.75, 2.35, 13.25), Color(1.0, 0.72, 0.43), 1.0, 3.8, {"att": 1.3, "fog": 0.4})
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(TC + 7.93, 1.55, 14.05)))
	k.put(P.sconce(k), k.at(Vector3.ZERO))
	k.pop()


static func _loop(c: Vector3, r: float, y: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for j in 33:
		var a := TAU * j / 32.0
		o.append(Vector3(c.x + cos(a) * r * 1.05, y - 0.02 * sin(a * 3.0), c.z + sin(a) * r * 1.18))
	return o


# ------------------------------------------------------------------ what stands where the Council sits
## a seat of the eleven (part): high at its back, one broad arm to write on. It looks along its +z
static func _stall(k: Kit, kept: bool) -> String:
	var nm := "co_stall%d" % int(kept)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.bx("co.dark", -0.40, 0.0, -0.36, 0.40, 0.10, 0.34, 0.012, "b")
	p.bx("co.dark", -0.37, 0.10, -0.34, 0.37, 0.41, 0.28, 0.010, "tb")
	p.bx("co.dark", -0.385, 0.405, -0.35, 0.385, 0.445, 0.315, 0.012)
	var bk := PackedVector2Array([V(-0.37, 0.44), V(0.37, 0.44)])
	for j in 17:
		var x := 0.37 - 0.74 * j / 16.0
		bk.append(V(x, 0.98 + 0.50 * (1.0 - pow(x / 0.37, 2.0))))
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.0, -0.265)))
	P.slab(p, "co.dark", bk, -0.05, 0.0)
	var pts := PackedVector3Array()
	for j in 17:
		var x := 0.30 - 0.60 * j / 16.0
		pts.append(Vector3(x, 0.96 + 0.42 * (1.0 - pow(x / 0.30, 2.0)), 0.004))
	p.tube("co.gilt", pts, 0.0055, 6)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.bx("co.dark", minf(s * 0.40, s * 0.33), 0.44, -0.30, maxf(s * 0.40, s * 0.33), 0.67, -0.23, 0.010, "tb")
		p.bx("co.dark", minf(s * 0.40, s * 0.33), 0.44, 0.20, maxf(s * 0.40, s * 0.33), 0.67, 0.27, 0.010, "tb")
	p.bx("co.dark", -0.44, 0.665, -0.33, -0.31, 0.700, 0.31, 0.012)
	p.bx("co.dark", 0.31, 0.665, -0.33, 0.62, 0.700, 0.33, 0.012)
	if kept:      # (nobody has ever sat on it. It is as high as it was, and the nap stands up)
		p.bx("co.kept", -0.31, 0.445, -0.25, 0.31, 0.555, 0.29, 0.040)
	else:
		var rows: Array = []
		for r in 9:
			var row := PackedVector3Array()
			for c in 9:
				var u := -1.0 + c / 4.0
				var v := -1.0 + r / 4.0
				var d := exp(-(u * u * 1.7 + pow(v + 0.12, 2.0) * 1.9))
				row.append(Vector3(u * 0.31, 0.447 + 0.062 * (1.0 - pow(maxf(absf(u), absf(v)), 6.0)) - 0.034 * d, 0.02 + v * 0.27))
			rows.append(row)
		p.sheet("co.sat", rows, false, 1.0, true)
	# its blotter
	p.bx("m.parch", 0.345, 0.70, -0.12, 0.555, 0.704, 0.20, 0.0, "b")
	return nm


## a pencil on the arm of a seat: l long
static func _pencil(k: Kit, l: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.46, 0.711, 0.02)))
	k.lathe("co.pencil", PackedVector2Array([V(0.0, -l * 0.5), V(0.0045, -l * 0.5), V(0.0045, l * 0.5), V(0.0045, l * 0.5), V(0.0014, l * 0.5 + 0.018), V(0.0, l * 0.5 + 0.022)]), 7)
	k.pop()


static func _dress_council(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.70, 0.40)
	P.door(z, "chr.cred", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(12.8, Y2, -9.6)), 1.8, 2.8, {"rise": 1.6, "back": 0.14, "key": "ch.doorr"})
	k.push(k.at(Vector3(0, Y2, 0)))
	for j in 11:
		var az := seat_az(j)
		k.push(k.at(pol(HC, SR, az), P.face(az + 180.0)))
		k.put(_stall(k, j == 10), k.at(Vector3.ZERO))
		_pencil(k, 0.030 if j == 10 else 0.085 + 0.055 * rnd(j, 4.0))
		k.sol_box(-0.42, 0.0, -0.40, 0.60, 0.7, 0.32)
		k.sol_box(-0.38, 0.0, -0.45, 0.38, 1.4, -0.26)
		k.pop()
	# over each seat, from the ring, a small lamp: it lights the hands
	var nm := "co_lamp"
	var p := k.part(nm, 0.0)
	p.tube("ch.brassd", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.62, 0)]), 0.0045, 5)
	p.lathe("ch.shade", PackedVector2Array([V(0.105, -0.76), V(0.090, -0.715), V(0.050, -0.650), V(0.016, -0.625), V(0.0, -0.62)]), 20)
	p.lathe("co.shell", PackedVector2Array([V(0.103, -0.76), V(0.088, -0.717), V(0.048, -0.654), V(0.0, -0.64)]), 20, 0.0, TAU, true)
	p.lathe("g.oil", PackedVector2Array([V(0.0, -0.765), V(0.024, -0.755), V(0.028, -0.730), V(0.014, -0.70), V(0.0, -0.695)]), 10)
	for j in 11:
		var q := shell(j, 0.13)
		k.put(nm, k.at(Vector3(q.x, q.y - Y2 - 0.16, q.z)))
		z.spot(Vector3(q.x, q.y - 0.92, q.z), pol(HC, SR - 0.35, seat_az(j), Y2 + 0.5), amber, 2.6, 4.2, 52.0, {"att": 1.1, "edge": 0.8, "gi": 0.4, "fog": 0.6})
	# in the middle of the floor: what is being talked about
	k.push(k.at(Vector3(HC.x + 0.3, 0, HC.y + 0.2)))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.057, 0.008), V(0.022, 0.020), V(0.018, 0.045), V(0.052, 0.062), V(0.066, 0.085), V(0.062, 0.088), V(0.048, 0.068), V(0.0, 0.060)]), 24)
	k.lathe("g.wax", PackedVector2Array([V(0.056, 0.078), V(0.0, 0.078)]), 18)
	k.put(P.flame(k, 0.022, 0.060), k.at(Vector3(0, 0.082, 0)))
	k.pop()
	z.omni(Vector3(HC.x + 0.3, Y2 + 0.24, HC.y + 0.2), amber, 1.4, 5.0, {"att": 1.35, "fog": 0.4, "shadow": true, "size": 0.02})
	# the minutes, on a stand beside whoever writes them
	k.push(k.at(pol(HC, 5.35, 60.0), P.face(60.0) + PI))
	k.lathe("co.dark", PackedVector2Array([V(0.0, 0.0), V(0.22, 0.0), V(0.225, 0.03), V(0.06, 0.07), V(0.035, 0.16), V(0.035, 0.90), V(0.06, 0.98), V(0.0, 1.0)]), 24)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 1.04, 0)))
	k.bx("co.dark", -0.34, -0.025, -0.24, 0.34, 0.0, 0.24, 0.008)
	k.bx("co.dark", -0.34, 0.0, 0.225, 0.34, 0.03, 0.24, 0.004)
	k.put(P.open_book(k), k.at(Vector3(0, 0.0, 0.03)).scaled_local(Vector3(1.4, 1.0, 1.4)))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.30, 1.1)
	k.pop()
	# behind them, where one may listen. Benches, not in a row; along the south wall what was said in seven hundred and ninety-six years
	for q: Array in hear_benches():
		k.put(P.bench(k, q[3], "co.dark", 0.36), k.at(Vector3(q[0], 0, q[1]), deg_to_rad(q[2])))
		k.push(k.at(Vector3(q[0], 0, q[1]), deg_to_rad(q[2])))
		k.sol_box(-float(q[3]) * 0.5, 0.0, -0.18, float(q[3]) * 0.5, 0.45, 0.18)
		k.pop()
	for q: Array in [[-7.6, 7.6, 4], [7.2, 8.4, 9]]:
		k.push(k.at(Vector3(q[0], 0, QS), PI))
		P.bookcase(k, q[1], 2.58, {"key": "co.dark", "d": 0.36, "seed": q[2], "books": "m.booksb"})
		k.pop()
	# between the two cases, on the room's own line, a niche with a bowl in it
	k.push(k.at(Vector3(-0.4, 0, QS), PI))
	k.bx("co.dark", -3.15, 0.0, 0.0, 2.95, 0.40, 0.30, 0.012, "nb")
	k.bx("co.dark", -3.15, 0.40, 0.0, 2.95, 0.45, 0.42, 0.012, "n")
	k.sol_box(-3.15, 0.0, 0.0, 2.95, 0.45, 0.42)
	var arch := PackedVector2Array()
	for j in 25:
		var t := -1.0 + j / 12.0
		arch.append(V(0.46 * t, 0.95 + 0.85 * (1.0 - t * t)))
	P.slab(k, "co.shell", arch, 0.004, 0.02)
	var rim := PackedVector3Array()
	for q: Vector2 in arch:
		rim.append(Vector3(q.x, q.y, 0.03))
	k.tube("co.dark", rim, 0.022, 8)
	k.bx("co.dark", -0.52, 0.90, 0.0, 0.52, 0.95, 0.26, 0.010, "n")
	k.push(k.at(Vector3(0, 0.95, 0.13)))
	k.lathe("m.timb", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.048, 0.012), V(0.082, 0.045), V(0.092, 0.076), V(0.087, 0.076), V(0.076, 0.048), V(0.0, 0.018)]), 22)
	k.pop()
	k.pop()
	z.omni(Vector3(-0.4, Y2 + 1.75, QS - 0.55), amber, 1.1, 3.4, {"att": 1.3, "fog": 0.4})
	for q: Array in [[-9.4, 5.4], [8.8, 5.0], [10.3, -3.4], [-10.4, -2.6]]:
		k.put(P.lantern(k, 0.30, 0.15, 0.36), k.at(Vector3(q[0], YSP + 0.02, q[1])))
		z.omni(Vector3(q[0], Y2 + YSP - 0.62, q[1]), amber, 1.35, 6.0, {"att": 1.3, "fog": 0.5})
	k.pop()


# ------------------------------------------------------------------ the two leaves in the Council's floor
const PLATE := Vector3(3.06, 3.0, -14.5)      # a plate with a hole in it hangs here, so high over the floor
const NAIL := 0.021                           # half a nail's head

## WHERE THE LIGHT GOES OUT. On seventy-seven mornings in spring and on as many in autumn the giant stands before the sun. The spot of light that comes through the plate goes over the floor
## as the sun goes over the sky; where it was when it went out there is a nail, and where it was when it came back there is another. The rows are asked of the sky itself (krator/sky_model.gd).
## For spring and for autumn: [the first day, where it went out (day by day), where it came back]
static func dark_days(sky: Object, site: Dictionary) -> Array:
	var s: Dictionary = sky.get("S")
	var g: Dictionary = s["giant"]
	var phi := deg_to_rad(float(site["latitude"]))
	var hg := -deg_to_rad(float(site["subGiantLon"]))
	var g0 := (sky.call("world_hd", hg, deg_to_rad(float(g["decDeg"])), phi) as Vector3).normalized()
	var pole := (sky.call("world_hd", 0.0, PI * 0.5, phi) as Vector3).normalized()
	var nd := (pole - g0 * pole.dot(g0)).normalized()
	var ew := nd.cross(g0).normalized()
	var lim := deg_to_rad((float(g["diaDeg"]) - float(s["sunDiaDeg"])) * 0.5)
	var start := float(s["startDay"])
	var sun := func(day: float, h: float) -> Vector3:
		var rd: Vector2 = sky.call("_sun_ra_dec", start + day + h / 24.0)
		return (sky.call("world_hd", deg_to_rad(15.0 * (h - 12.0)), rd.y, phi) as Vector3).normalized()
	var clear := func(day: float, h: float) -> bool:      # (is there anything of it beside the giant?)
		var lb: Dictionary = sky.call("libration", day + h / 24.0)
		var gd := (g0 + nd * tan(float(lb["dN"])) + ew * float(lb["dE"])).normalized()
		return (sun.call(day, h) as Vector3).angle_to(gd) > lim
	var mid := 12.0 + rad_to_deg(hg) / 15.0      # (the hour at which it stands behind the giant's middle)
	var rows: Array = []
	for span: Array in [[-50, 44], [134, 227]]:
		var went := PackedVector2Array()
		var came := PackedVector2Array()
		var first := 0
		for d in range(int(span[0]), int(span[1])):
			var day := float(d)
			if bool(clear.call(day, mid)):
				continue
			if went.is_empty():
				first = d
			for e: float in [-1.0, 1.0]:
				var h0 := mid + 2.4 * e
				var h1 := mid
				for i in 13:
					var h := (h0 + h1) * 0.5
					if bool(clear.call(day, h)):
						h0 = h
					else:
						h1 = h
				var v: Vector3 = sun.call(day, h1)
				var p := V(PLATE.x - v.x * PLATE.y / v.y, PLATE.z - v.z * PLATE.y / v.y)
				if e < 0.0:
					went.append(p)
				else:
					came.append(p)
		rows.append([first, went, came])
	return rows


static func _leaves(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	# the plate: as wide as two hands, with a hole one can put a thumb through, on a thread from the shell. It looks to where the sun is at that hour
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(-19.0)) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(PLATE.x, Y2 + PLATE.y, PLATE.z)))
	k.lathe("m.brass", PackedVector2Array([V(0.032, -0.003), V(0.036, -0.004), V(0.168, -0.004), V(0.174, 0.0), V(0.168, 0.004), V(0.036, 0.004), V(0.032, 0.003), V(0.032, -0.003)]), 40)
	k.pop()
	k.tube("ch.brassd", PackedVector3Array([Vector3(PLATE.x, Y2 + PLATE.y + 0.172, PLATE.z), Vector3(PLATE.x, Y2 + 7.36, PLATE.z)]), 0.0032, 5)
	var sky: Object = host.get("model")
	if sky == null:
		return
	var rows := dark_days(sky, host.get("site"))
	var base := k.pid
	var y := Y2 + 0.003
	for r: Array in rows:
		for j: int in [1, 2]:
			for p: Vector2 in (r[j] as PackedVector2Array):
				k.panel("co.nail", Vector3(p.x - NAIL, y, p.y + NAIL), Vector3(p.x + NAIL, y, p.y + NAIL), Vector3(p.x + NAIL, y, p.y - NAIL), Vector3(p.x - NAIL, y, p.y - NAIL), Vector3.UP)
	var went: PackedVector2Array = rows[0][1]
	var other: PackedVector2Array = rows[1][1]
	var first: int = rows[0][0]
	var mt := m.call("mat", "co.nail") as ShaderMaterial
	if mt == null or went.is_empty():
		return
	mt.set_shader_parameter("base", float(base))
	mt.set_shader_parameter("first", Vector2(first, int(rows[1][0])))
	mt.set_shader_parameter("count", Vector2(went.size(), other.size()))
	# each is rubbed up on its day. The one of today waits until somebody comes by for whom that is not beneath them; by next morning somebody has
	var st := {"rub": -9999, "t": 0.0}
	var today := func() -> int: return int(floorf(float(host.get("sim_day"))))
	z.use(Vector3(-0.35, Y2 + 0.9, -9.25), "Rub the nail", func(_c: Dictionary) -> bool:
		var d: int = today.call()
		if float(host.get("sim_hour")) < 9.84:
			host.call("toast", "Not yet", "The light has not been here today. It goes out on this nail at ten to ten.")
		elif int(st["rub"]) == d:
			host.call("toast", "Today's nail", "It has been done. Whoever comes by first does it, every day, and nobody has ever been asked to.")
		else:
			var q := went[clampi(d - first, 0, went.size() - 1)]
			var n := Vector3(q.x, Y2, q.y)
			if bool(host.call("lean", z.transform * (n + Vector3(0.42, 0.86, -0.50)), z.transform * (n + Vector3(-0.14, 0.0, 0.26)))):
				st["rub"] = d
				st["t"] = 0.0
				host.call("sound", "cloth", z.transform * n, 0.5)
				host.call("deed", "nail", "Today's nail", "Twelve strokes with a sleeve, and it is as bright as yesterday's.\n\nThe light went out beside it, by the width of a thread. It has done so nine days running. The minutes put it down to the floor.")
		return true, {"id": "nail", "name": "Today's nail", "sub": "The ones before it are brighter", "reach": 2.2, "toward": Vector3(-0.85, Y2, -9.10), "box": [-1.02, Y2, -9.60, -0.48, Y2 + 0.02, -8.84]})
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) <= 0.0:
			st["t"] = 0.5
			var d: int = today.call()
			mt.set_shader_parameter("done", Vector2(d if int(st["rub"]) == d else d - 1, d if float(host.get("sim_hour")) > 11.9 else d - 1)))


## [x, z, yaw in degrees, length] of the listeners' benches: round behind the seats, some nearer, one drawn up
static func hear_benches() -> Array:
	var o: Array = []
	for q: Array in [[8.55, 103.0, 2.2], [8.80, 131.0, 2.6], [8.60, 161.0, 2.2], [9.35, 188.0, 2.6], [8.65, 214.0, 2.2], [9.0, 246.0, 2.4]]:
		var p := pol(HC, q[0], q[1])
		o.append([p.x, p.z, 180.0 - float(q[1]) + (5.0 if float(q[1]) > 185.0 and float(q[1]) < 190.0 else 0.0), q[2]])
	return o


static func hear_rows() -> Array:
	var o: Array = []
	var n := 0
	for q: Array in hear_benches():
		for s: float in ([-0.55, 0.45] if n % 3 != 1 else [-0.75, 0.10, 0.85]):
			var a := deg_to_rad(q[2])
			o.append([float(q[0]) + cos(a) * s, Y2, float(q[1]) - sin(a) * s, fposmod(180.0 - float(q[2]) + 180.0, 360.0)])
		n += 1
	return o


# ------------------------------------------------------------------ what one can do
static func _things(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	# read ahead
	var zl := TN + (AHEAD + 0.5) * DAY
	z.use(Vector3(0.62, 0.95, zl), "Read further on", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(0.52, 1.46, zl - 0.04), z.transform * Vector3(-0.02, 0.80, zl))):
			host.call("sound", "paper", z.transform * Vector3(0.3, 0.8, zl), 0.4)
			host.call("deed", "ahead", "Further on", "*They did come, after all. We had kept the soup.*\n\nIt is in the same hand as the rest, and quite dry.")
		return true, {"id": "ahead", "name": "A line in the white part", "sub": "Something is written there already", "reach": 1.9, "toward": Vector3(0.10, 0.82, zl), "plate": [-0.10, 0.81, zl - 0.04, 0.52, zl + 0.04]})
	# the eleventh seat
	var az := seat_az(10.0)
	var at := pol(HC, SR, az, Y2)
	var eye := pol(HC, SR - 0.10, az, Y2 + 1.20)
	z.use(at + Vector3(0, 0.7, 0), "Sit down", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * eye, z.transform * Vector3(2.2, Y2 + 2.0, -11.0))):
			host.call("sound", "wood", z.transform * at, 0.4)
			host.call("deed", "eleven", "The eleventh seat", "It is an ordinary seat. One sees ten others from it, and a great deal of roof.\n\nAfter a while one notices that one has moved over a little, to make room.")
		return true, {"id": "eleven", "name": "The eleventh seat", "sub": "Its pencil is sharpened with the others, every time", "reach": 2.2, "toward": at + Vector3(0, 0.5, 0), "like": "co_stall1", "seek": at, "r": 1.3})
	# two birds without a key. A sheet of brass each, folded
	var b0 := Vector3(19.55, 0, -1.52)
	k.put(P.chest(k, 0.95, 0.46, 0.62, "ct.wood"), k.at(b0))
	k.sol_box(b0.x - 0.48, 0.0, b0.z - 0.24, b0.x + 0.48, 0.62, b0.z + 0.24)
	var birds: Array = []
	for j in 2:
		var q := Kit.new()
		_bird(q)
		birds.append(z.mover("Bird%d" % j, q, Transform3D(Basis(Vector3.UP, 0.5 if j == 0 else -0.75), b0 + Vector3(-0.17 + 0.36 * j, 0.62, 0.03 * j))))
	var st := {"t": -1.0, "n": 0}
	var has := func() -> bool: return bool(host.call("carries", "key"))
	z.use(b0 + Vector3(0, 0.8, 0.1), "Look for the keyhole", func(_c: Dictionary) -> bool:
		host.call("toast", "A hundred and ninety-eight", "It is under the wing. For the other hundred and ninety-eight the key has been found.\n\nThese two have been put by the door, in case somebody comes in with it.", 9.0)
		return true, {"id": "birds", "name": "Two brass birds", "sub": "There were two hundred", "reach": 2.0, "toward": b0 + Vector3(0, 0.7, 0), "when": func() -> bool: return not bool(has.call()) and float(st["t"]) < 0.0, "box": [b0.x - 0.34, 0.62, b0.z - 0.16, b0.x + 0.36, 0.86, b0.z + 0.18]})
	z.use(b0 + Vector3(0, 0.8, 0.1), "Try the key", func(_c: Dictionary) -> bool:
		host.call("hand_over", "key")
		st["t"] = 0.0
		st["n"] = 0
		host.call("deed", "bird", "It turns", "It is the key to something else, and it turns.\n\nOne of them sings. After four notes it stops, and the other one, which has no key in it, goes on from there.")
		return true, {"id": "key", "name": "Two brass birds", "sub": "It is about the right size", "reach": 2.0, "toward": b0 + Vector3(0, 0.7, 0), "when": func() -> bool: return bool(has.call()) and float(st["t"]) < 0.0, "box": [b0.x - 0.34, 0.62, b0.z - 0.16, b0.x + 0.36, 0.86, b0.z + 0.18]})
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var i: int = st["n"]
		var due := [0.9, 1.25, 1.6, 2.3, 3.4, 3.75, 4.3, 5.4]
		if i < due.size() and t > float(due[i]):
			host.call("sound", "chime", z.transform * (b0 + Vector3(-0.17 if i < 4 else 0.19, 0.75, 0)), 0.5 + 0.05 * (i % 3))
			st["n"] = i + 1
		for j in 2:
			var from := 0.8 if j == 0 else 3.3
			var on := smoothstep(from, from + 0.3, t) * (1.0 - smoothstep(from + 1.8, from + 2.6, t))
			(birds[j] as Node3D).rotation.x = -0.16 * on * absf(sin((t - from) * 9.0))
		if t > 7.0:
			st["t"] = -1.0)


## a bird folded out of a sheet: it stands with its beak along +z
static func _bird(k: Kit) -> void:
	var nose := Vector3(0, 0.150, 0.125)
	var neck := Vector3(0, 0.155, 0.070)
	var breast := Vector3(0, 0.045, 0.055)
	var back := Vector3(0, 0.105, 0.0)
	var tail := Vector3(0, 0.165, -0.130)
	var keel := Vector3(0, 0.028, -0.030)
	for e: float in [-1.0, 1.0]:
		var s := Vector3(e * 0.030, 0.070, 0.0)
		var wing := Vector3(e * 0.125, 0.170, -0.065)
		for t: Array in [[neck, breast, s], [nose, neck, breast], [neck, s, back], [breast, keel, s], [keel, tail, s], [s, tail, back], [s, wing, back], [s, tail * 0.45 + s * 0.55, wing]]:
			var a: Vector3 = t[0]
			var b: Vector3 = t[1]
			var c: Vector3 = t[2]
			var n := (b - a).cross(c - a).normalized()
			if n.dot(Vector3(e, 0.4, 0.0)) < 0.0:
				n = -n
			k.face("m.brass", PackedVector3Array([a, b, c]), n)
			k.face("m.brass", PackedVector3Array([a, b, c]), -n)
	for e: float in [-1.0, 1.0]:
		k.tube("m.brass", PackedVector3Array([Vector3(e * 0.012, 0.045, 0.0), Vector3(e * 0.022, 0.004, 0.012), Vector3(e * 0.026, 0.004, 0.036)]), 0.0028, 5)
	k.bx("m.brass", -0.035, 0.0, -0.030, 0.035, 0.005, 0.045, 0.001)
