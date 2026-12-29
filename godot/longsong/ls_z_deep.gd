extends RefCounted
## THE ORDER'S OWN, AND THE STRANGE (longsong/ZONES.md, part D, `deep`): the last two floors of books round the shaft of the sand. Upstairs is what other people said.
##   dee.three  (y 0)    THE ORDER'S OWN. Nine horns of masonry open out from the shaft, a hundred years to a horn, each built and shelved the way its own time did it: one goes
##                       sunwise through eight hundred years of being afraid of losing books. On the end wall of every one lies a round light, which is the sand's; under it hangs
##                       one lamp. On the ninth there is no light, and in it are nine rows of empty shelves, and on one of them thirty-one leaves, a hand's breadth apart.
##   dee.four   (y -9)   THE STRANGE. The same ring with nothing left in it: no shelf, no bay, no wall but the hill, which comes down to the floor in one line. The shaft stands on
##                       short feet, and between them, at the height of one's knees, the sand goes by as snow does; that is the light. Books hang in cages, a cage to a book, a
##                       hand over the floor; the slabs are numbered; there are eleven lamps, and no two are alike.
## The hundreds, by azimuth: the first is in the east (80), and they go sunwise: 120, 160, 200, 240, 280, 320, 0 (the eighth, before the north door). Between that and the first
## lies the ninth (40). A wall between two bays has a passage in it, but for the one between the ninth and the first, which has been walled up.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Cat := preload("res://longsong/ls_z_catalogue.gd")

const DOWN := -9.0
const HUB := 5.3                       # the shaft's own wall, as these rooms see it
const PR := 8.4                        # where the walls between the bays begin
const R := 16.0
const FT := 0.35                       # half of such a wall
const WALL := 3.3                      # ... and where the horns spring from it
const PASS := 13.4                     # how far out one goes through it
const EYE_Y := 3.55
const EYE_R := 0.55
const WARM := Color(1.0, 0.70, 0.40)
const PALE := Color(0.94, 0.97, 0.94)
## the lamp of each hundred: how far out it hangs, how far beside the middle, how high its light is, how strong
const LAMPS := {1: [11.2, 7.0, 1.95, 1.5], 2: [13.2, 0.0, 2.25, 1.6], 3: [8.75, 0.0, 2.25, 1.6], 4: [12.3, 0.0, 2.25, 2.0], 5: [12.9, 0.0, 2.25, 1.5], 6: [10.8, 0.0, 1.95, 1.0], 7: [12.2, 0.0, 2.15, 1.7], 8: [12.0, 0.0, 2.15, 0.9]}

# ------------------------------------------------------------------ what is said about it
## Where a row stands is told in the axes of what it stands at ("f": frame()), and placed() turns it into the house's: lp where one stands, lt what one looks at, lb what lights up
const NOTES := [
	# the Order's own words, where they were last put down
	{"kind": "read", "id": "fire", "name": "A list, open", "say": "Read about the day of the fire", "sub": "The day the old house burned", "f": ["at", 80.0, 9.9, 0.0], "lp": Vector3(1.25, 1.10, 0.55), "lt": Vector3(1.35, 0.40, 0.0), "lb": [1.05, 0.35, -0.22, 1.65, 0.45, 0.22], "reach": 2.0, "book": "dee.fire",
		"title": "The day the old house burned", "text": "Eleven people saw it, and every one of them is down with what they said. Where they differ both are given. Where all of them agree there is a line in the margin."},
	{"kind": "read", "id": "outpost", "name": "A daybook on a sill", "say": "Read about the outpost", "sub": "Who was here before the grant", "f": ["back", 117.82, 0.58, 1.54], "lp": Vector3(0.17, 0.06, 0.75), "lt": Vector3(0.17, 0.05, 0.0), "lb": [0.04, 0.0, -0.22, 0.30, 0.07, 0.10], "reach": 2.0, "book": "dee.outpost",
		"title": "The hut", "text": "The last daybook of a hut. Snow, it says, and that it is still there. Fine, and that it is still there.\n\nIt goes on like that for eleven years. The hand changes twice."},
	{"kind": "read", "id": "road", "name": "A book on a chain", "say": "Read about going and coming back", "sub": "How one goes, and how one comes back", "f": ["at", 160.0, 9.75, 0.0], "lp": Vector3(-1.80, 1.50, 0.85), "lt": Vector3(-1.80, 1.20, 0.27), "lb": [-2.06, 1.04, 0.08, -1.54, 1.34, 0.42], "reach": 2.0, "book": "dee.road",
		"title": "How one goes, and how one comes back", "text": "Two books bound back to back. From the front one reads of going, and from the other end of coming home. The second is the thinner, and is worn through at the corners."},
	{"kind": "read", "id": "abbots", "name": "The Lives, on a chain", "say": "Read the Lives", "sub": "Read once, on the night before", "f": ["back", 200.0, 0.10, 0.0], "lp": Vector3(0.0, 1.45, 1.35), "lt": Vector3(0.02, 0.98, 0.66), "lb": [-0.24, 0.90, 0.46, 0.28, 1.05, 0.86], "reach": 2.0, "book": "dee.abbots",
		"title": "The Lives, unprinted", "text": "The printed Lives are for the young. These are read once each, on the night before.\n\nAt the end of every Life is a stroke in pencil. After the last there is one, and a clean place beside it."},
	{"kind": "read", "id": "voth", "name": "A roll, half drawn out", "say": "Read about Voth", "sub": "On silk", "f": ["back", 240.0, 0.54, 1.50], "lp": Vector3(0.0, 0.10, 0.95), "lt": Vector3(0.0, 0.10, 0.18), "lb": [-0.11, 0.0, -0.05, 0.11, 0.20, 0.24], "reach": 2.0, "book": "dee.voth",
		"title": "The seventeenth house", "text": "A house in the Street of the Lampmakers, and what somebody said there at a dinner. It is on silk, because silk can be swallowed.\n\nThe names are not in it. There is a line that says so."},
	{"kind": "read", "id": "invasion", "name": "A copy, open", "say": "Read about the invasion", "sub": "What the printed account leaves out", "f": ["at", 280.0, 10.8, 0.0], "lp": Vector3(0.45, 1.25, 0.75), "lt": Vector3(0.45, 0.80, 0.12), "lb": [0.22, 0.75, -0.06, 0.68, 0.84, 0.30], "reach": 2.0, "book": "dee.invasion",
		"title": "What the printed account leaves out", "text": "The printed account has the Order arriving on the ninth day. This is about the other eight.\n\nOne page is on newer paper than the rest. It has been copied out at least twice."},
	{"kind": "read", "id": "seat", "name": "An account, open", "say": "Read about the seat", "sub": "The price of a seat", "f": ["at", 320.0, 10.4, 0.0], "lp": Vector3(0.0, 1.25, 0.72), "lt": Vector3(0.0, 0.80, 0.08), "lb": [-0.23, 0.76, -0.10, 0.23, 0.85, 0.26], "reach": 2.0, "book": "dee.seat",
		"title": "The price of a seat", "text": "What the seat brings in is on the first line: the salt, the ink, and more than half of the lamp oil. What it costs takes up the rest of the leaf, and the three after it. There are no figures."},
	{"kind": "read", "id": "lefthand", "name": "A tray of letters", "say": "Read the letters", "sub": "From somebody who left", "f": ["at", 0.0, 11.7, 0.0], "lp": Vector3(-2.30, 1.25, 0.75), "lt": Vector3(-2.30, 0.80, 0.08), "lb": [-2.53, 0.76, -0.10, -2.07, 0.85, 0.26], "reach": 2.0, "book": "dee.lefthand",
		"title": "Eleven letters", "text": "A novice went down with a cart to have three hundred and six books bound. The mules came back.\n\nThere is about one letter a year. She is well. She has asked in every one of them whether hers arrive."},
	{"kind": "read", "id": "dig", "name": "A folder, with a rope on it", "say": "Read about the old house", "sub": "The summer party, to the Council", "f": ["at", 0.0, 11.7, 0.0], "lp": Vector3(-1.80, 1.25, 0.75), "lt": Vector3(-1.80, 0.79, 0.02), "lb": [-1.97, 0.76, -0.20, -1.60, 0.90, 0.22], "reach": 2.0, "book": "dee.dig",
		"title": "The old house, from above", "text": "What was brought up this season, from under forty metres of stone. Four rolls as hard as horn. A bell. A row of pegs, with the names still over them.\n\nThe last leaf is about a door. The bar is on the other side of it."},
	{"kind": "read", "id": "leaves", "name": "Thirty-one leaves", "say": "Read the leaves", "sub": "They lie a hand's breadth apart", "f": ["at", 40.0, 15.25, 0.0], "lp": Vector3(0.0, 1.50, 1.05), "lt": Vector3(0.0, 1.09, 0.0), "lb": [-1.30, 0.90, -0.30, 1.30, 1.30, 0.26], "wide": 1.5, "reach": 2.2, "book": "dee.leaves",
		"title": "Thirty-one leaves", "text": "What was carried out was thirty-one leaves, and a sleeve. They lie as they came out of the sack.\n\nSomebody has laid a straw across the twelfth. There is dust on the straw."},
	# ... and what is there besides
	{"kind": "look", "id": "cords", "name": "Four cords on a peg", "say": "Look at the cords", "sub": "By the head of the bed", "f": ["side", 1, -1.0, 9.98, 0.0], "lp": Vector3(0.55, 1.50, 1.45), "lt": Vector3(0.86, 0.80, 0.07), "lb": [0.74, 0.68, 0.0, 0.98, 0.92, 0.14], "reach": 2.2,
		"title": "By the bed", "text": "Four cords on one peg, and each goes to the wedge under a row of chests. The rails are greased.\n\nWhoever sleeps here can reach the peg lying down."},
	{"kind": "look", "id": "brooms", "name": "A broom on a hook", "say": "Look at the brooms", "sub": "Across from the first bay", "f": ["at", 80.0, 5.3, 0.0], "lp": Vector3(0.0, 1.50, -1.30), "lt": Vector3(0.0, 1.25, -0.06), "lb": [-0.24, 0.30, -0.16, 0.24, 1.86, 0.02], "reach": 2.2,
		"title": "To every hundred years its broom", "text": "Across from each bay hangs what it was swept with. The first has been used down to the string. The eighth has hardly been in use.\n\nThere is a ninth hook."},
	{"kind": "look", "id": "wax", "name": "A keyhole", "say": "Look at the lock", "sub": "The fourth case", "f": ["back", 326.72, 0.10, 0.0], "lp": Vector3(0.03, 1.60, 1.30), "lt": Vector3(0.031, 1.66, 0.42), "lb": [-0.03, 1.57, 0.38, 0.10, 1.75, 0.46], "reach": 2.0,
		"title": "Wax", "text": "The keyhole has been stopped with red wax, and a thumb pressed into it. The other four cases have keys.\n\nThe wax is new every spring."},
	{"kind": "look", "id": "eighth", "name": "A boss of brass", "say": "Look at the brass", "sub": "It lies beside the ring", "f": ["at", 0.0, 7.62, 0.0], "lp": Vector3(0.55, 1.50, 0.85), "lt": Vector3(0.50, 0.03, 0.02), "lb": [0.30, -0.01, -0.20, 0.70, 0.07, 0.22], "reach": 2.2,
		"title": "The eighth", "text": "Before every bay is a ring of eight holes, and for every hundred years there is a boss in one of them. In this ring there are seven.\n\nThe eighth lies on a cloth beside it. It has been polished."},
	{"kind": "look", "id": "walled", "name": "A way through, walled up", "say": "Look at the wall", "sub": "It was the way to the ninth bay", "f": ["side", 1, -1.0, 13.4, 0.0], "lp": Vector3(0.0, 1.60, 1.50), "lt": Vector3(0.0, 1.35, 0.0), "lb": [-0.66, 0.0, -0.14, 0.66, 2.62, 0.06], "reach": 2.4,
		"title": "Walled up", "text": "One can walk from every hundred years to the next but here. It was walled up from the other side.\n\nThere is not a better joint in the room."},
	# the Strange: a cage to a book
	{"kind": "read", "id": "great", "name": "The largest cage", "say": "Read about the very large ones", "sub": "How they are kept", "f": ["low", 151.875, 11.40, 0.0], "lp": Vector3(0.0, 1.60, 1.15), "lt": Vector3(0.0, 1.69, 0.10), "lb": [-0.24, 1.60, -0.26, 0.24, 1.82, 0.26], "reach": 2.2, "book": "dee.great",
		"title": "On the very large ones", "text": "Those that are too large for the wheel. One stands round them, in turns, with a notebook.\n\nA page of steps has been laid in. There are four entries on it. Between the third and the fourth the hand has changed twice."},
	{"kind": "read", "id": "wheel", "name": "A cage that does not hang straight", "say": "Read about the wheel", "sub": "On the Procrastinator", "f": ["low", 95.625, 11.40, 0.0], "lp": Vector3(-0.32, 1.50, 1.10), "lt": Vector3(-0.32, 1.13, 0.05), "lb": [-0.48, 1.05, -0.18, -0.15, 1.25, 0.20], "reach": 2.2, "book": "dee.wheel",
		"title": "On the Procrastinator", "text": "What it is called, what it does, what it costs, who made it, and whether it can be stopped. Under each heading somebody disagrees.\n\nIn the margin are eight strokes. Seven of them have been ticked."},
	{"kind": "read", "id": "vault", "name": "A book in a cage", "say": "Read about the Vault", "sub": "The Vault at Yuni", "f": ["low", 232.5, 8.83, 0.0], "lp": Vector3(0.0, 1.50, 1.05), "lt": Vector3(0.0, 1.13, 0.0), "lb": [-0.16, 1.06, -0.20, 0.16, 1.22, 0.20], "reach": 2.2, "book": "dee.vault",
		"title": "The Vault at Yuni", "text": "The measurements of a door, taken with a very long tape. It is ninety-two metres high.\n\nUnder the drawing, in pencil: *the hinges*."},
	{"kind": "read", "id": "pile", "name": "A box of lead", "say": "Read about the Pile", "sub": "The Pile", "f": ["low", 298.125, 11.40, 0.0], "lp": Vector3(0.0, 1.50, 1.10), "lt": Vector3(0.0, 1.14, 0.0), "lb": [-0.15, 1.05, -0.18, 0.15, 1.23, 0.18], "reach": 2.2, "book": "dee.pile",
		"title": "The Pile", "text": "The box is thicker than the book. Inside the lid is a list of who has opened it, and on which day, and behind each name how they were in the spring."},
	{"kind": "read", "id": "erased", "name": "The one book that is out", "say": "Read the book", "sub": "The cage beside it is open", "f": ["low", 207.5, 8.05, 0.0], "lp": Vector3(0.0, 1.15, 0.50), "lt": Vector3(0.0, 0.66, -0.08), "lb": [-0.23, 0.62, -0.26, 0.23, 0.71, 0.10], "reach": 2.0, "book": "dee.erased",
		"title": "A book", "text": "There is nothing in it. On the slip inside the cover four people have put down what they thought of it, over nearly six hundred years.\n\nThere is room on the slip for one more."},
	{"kind": "look", "id": "slabs", "name": "A number in the floor", "say": "Look at the number", "sub": "Seven rings of eight, and five", "f": ["low", 230.625, 10.42, 0.0], "lp": Vector3(0.0, 1.50, 0.95), "lt": Vector3(0.0, 0.02, 0.0), "lb": [-0.30, -0.02, -0.13, 0.30, 0.03, 0.13], "low": true, "reach": 2.4,
		"title": "So that they can be put back", "text": "A hundred and twelve slabs, and every one has its number cut in it. The last is a hundred and eleven.\n\nSixty-one is there twice. The two are a good way apart, and both of them fit."},
	{"kind": "look", "id": "tags", "name": "Pegs, and tags of lead", "say": "Look at the tags", "sub": "A peg to a slab", "f": ["low", 74.0, 5.3, 0.0], "lp": Vector3(0.0, 1.75, -1.05), "lt": Vector3(0.0, 2.10, -0.04), "lb": [-0.80, 1.74, -0.10, 0.80, 2.56, -0.01], "wide": 1.0, "reach": 2.2,
		"title": "The tags", "text": "There is a peg for every slab, and where a cage hangs over the slab a tag hangs on the peg. There are twenty-three cages.\n\nThere are twenty-four tags."},
	{"kind": "look", "id": "chalk", "name": "Rings of chalk", "say": "Look at the chalk", "sub": "Under a cage", "f": ["low", 95.625, 11.40, 0.0], "lp": Vector3(0.55, 1.50, 0.95), "lt": Vector3(0.10, 0.02, 0.20), "lb": [-0.80, -0.02, -0.46, 0.48, 0.05, 0.46], "reach": 2.4,
		"title": "Nine rings", "text": "Once a year somebody draws round the cage where it hangs. There are nine rings, and no two of them lie on one another.\n\nThey go north."},
	{"kind": "look", "id": "cloth", "name": "A cage with a cloth over it", "say": "Look at the cloth", "sub": "Tied at the waist", "f": ["low", 82.5, 8.83, 0.0], "lp": Vector3(0.0, 1.55, 1.30), "lt": Vector3(0.0, 1.30, 0.22), "lb": [-0.46, 0.32, -0.46, 0.46, 2.32, 0.46], "reach": 2.4,
		"title": "Under a cloth", "text": "It is changed when it has faded. Cloth fades where there is light.\n\nIt fades from the inside."},
	{"kind": "look", "id": "two", "name": "A cage with two books in it", "say": "Look into the cage", "sub": "A large one and a small one", "f": ["low", 241.875, 11.40, 0.0], "lp": Vector3(0.0, 1.55, 1.10), "lt": Vector3(0.0, 1.14, 0.0), "lb": [-0.16, 1.05, -0.20, 0.16, 1.24, 0.20], "reach": 2.2,
		"title": "Two", "text": "A cage to a book, and in this one there are two. One of them was carried down.\n\nThe lock is in order. Every year it is looked into whether the small one has grown."},
	{"kind": "look", "id": "storm", "name": "A lamp that is out", "say": "Look at the lamp", "sub": "One of eleven", "f": ["low", 334.0, 9.85, 0.0], "lp": Vector3(0.0, 1.30, 0.85), "lt": Vector3(0.0, 0.18, 0.0), "lb": [-0.11, 0.0, -0.11, 0.11, 0.40, 0.11], "reach": 2.2,
		"title": "It goes out", "text": "It is filled, and its wick has been trimmed. It is lighted every evening like the ten others.\n\nNobody has moved it. It would only be another one then."},
]

## what lies about, and goes along with whoever wants it
const LIES := [
	["card", -2.050, 0.765, -11.430, 0.4, "Somebody has begun to write a title on it", 1],
	["slip", -10.751, 0.760, -1.916, 1.1, "It asks for the tenth page", 1],
	["pen", -6.173, 0.763, -8.135, 0.7, "The point is worn on the left", 1],
	["ink", -7.196, 0.763, -7.721, 0.2, "A stick with the year of the eleventh watch on it", 1],
	["slip", -4.085, -8.380, 7.219, 2.3, "It says *the same again, please*", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "dee.last", "p": Vector3(10.621, 0.0, -5.404), "yaw": 30.0, "w": 0.9, "d": 0.46, "h": 0.50, "name": "The thirteenth chest", "sub": "It is not on a rail", "says": "What was carried out last, on the way to the twelve. Nobody has ever said that it was books.",
		"in": [{"name": "In the chest", "sub": "It was packed in a hurry", "with": [["bowl", 1], ["scarf", 1], ["lamp", 1], ["beads", 1]]}]},
	{"is": "press", "id": "dee.returned", "p": Vector3(3.071, 0.0, -10.163), "yaw": -110.0, "w": 1.1, "d": 0.42, "h": 1.7, "name": "Come back", "sub": "What was in the books when they came back", "says": "Each lies in a fold of paper with the name of the book on it. The heaviest is a horseshoe.",
		"in": [{"name": "On the shelves", "sub": "By the name of the book", "with": [["slip", 2], ["gear", 1], ["incense", 2], ["pebble", 1]]}]},
]

const HINTS := {
	"Draw the lamp along": {"kind": "use", "id": "lamp", "name": "A lamp on a rail", "sub": "It shows a few of them at a time"},
	"Turn the wheel": {"kind": "use", "id": "wheel", "name": "A wheel with eight spokes", "sub": "It moves a ton with one hand"},
	"Put the two right": {"kind": "use", "id": "right", "name": "A picture, on the backs of books", "sub": "Two of them stand in each other's places"},
	"Sit under the blanket": {"kind": "use", "id": "sit", "name": "A stool, and a blanket", "sub": "Somebody has left it for whoever comes next"},
	"Take a cloak": {"kind": "use", "id": "cloak", "name": "Cloaks by the door", "sub": "It is colder than it was upstairs"},
	"Hang up the cloak": {"kind": "use", "id": "cloak.back", "name": "An empty peg", "sub": "It is quite dry"},
}

const LINES := {}


## what a row of NOTES stands at
static func frame(f: Array) -> Transform3D:
	match str(f[0]):
		"back": return back(f[1], f[2], f[3])
		"side": return side(f[1], f[2], f[3], f[4])
		"low": return S.turn(f[1], DOWN + float(f[3])) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -float(f[2])))
	return S.turn(f[1], f[3]) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -float(f[2])))


static func placed(q: Dictionary) -> Dictionary:
	if not q.has("f"):
		return {}
	var f := frame(q["f"])
	var a: Array = q["lb"]
	var b: AABB = (f * AABB(Vector3(a[0], a[1], a[2]), Vector3(a[3] - a[0], a[4] - a[1], a[5] - a[2]))).abs()
	if q.get("low", false):      # (cut in the floor: its place, and no more)
		return {"p": f * (q["lp"] as Vector3), "toward": f * (q["lt"] as Vector3), "plate": [b.position.x, b.end.y - 0.02, b.position.z, b.end.x, b.end.z]}
	return {"p": f * (q["lp"] as Vector3), "toward": f * (q["lt"] as Vector3), "box": [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]}


## what each hundred built with: its wall and its horn, its floor, what its ribs and door heads are of
const STUFF := {
	1: ["m.dee_1", "f.dee_1", "m.dee_1"],
	2: ["m.dee_2", "f.dee_2", "m.dee_2"],
	3: ["m.dee_3", "f.dee_3", "m.dee_3"],
	4: ["m.dee_4", "f.dee_4", "m.dee_4"],
	5: ["m.dee_5", "f.dee_5", "m.dee_5"],
	6: ["m.dee_6", "f.dee_6", "m.dee_rib"],
	7: ["m.dee_7", "f.dee_7", "m.dee_maho"],
	8: ["m.dee_8", "f.dee_8", "m.dee_rib"],
	9: ["m.dee_9", "f.dee_9", "m.dee_9"],
}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.lime", "m.dee_hub", {"tint": Vector3(1.10, 1.02, 0.88), "macro_k": 0.45})
	LsMats.variant(m, "m.gran", "m.dee_rib", {"tint": Vector3(0.92, 0.90, 0.86), "macro_k": 0.4})
	LsMats.variant(m, "m.drill", "m.dee_1", {"tint": Vector3(0.84, 0.80, 0.74), "sat": 0.6, "macro_k": 0.7, "nscale": 0.5, "tile": 3.0})
	LsMats.variant(m, "m.dry", "m.dee_2", {"tint": Vector3(1.05, 0.98, 0.86), "macro_k": 0.5})
	LsMats.variant(m, "m.tuff", "m.dee_3", {"tint": Vector3(1.10, 0.96, 0.78), "macro_k": 0.45})
	LsMats.variant(m, "m.sand", "m.dee_4", {"tint": Vector3(0.92, 0.84, 0.70), "macro_k": 0.4})
	LsMats.variant(m, "m.brick", "m.dee_5", {"tint": Vector3(0.80, 0.66, 0.54), "sat": 0.55, "macro_k": 0.4})
	LsMats.variant(m, "m.lime", "m.dee_6", {"tint": Vector3(1.02, 0.86, 0.62), "macro_k": 0.5})
	LsMats.variant(m, "m.lime", "m.dee_7", {"tint": Vector3(0.98, 0.94, 0.84), "macro_k": 0.4})
	LsMats.variant(m, "m.white", "m.dee_8", {"tint": Vector3(0.98, 0.98, 0.96), "macro_k": 0.25})
	LsMats.variant(m, "m.lime", "m.dee_9", {"tint": Vector3(1.18, 1.12, 1.00), "macro_k": 0.35})
	LsMats.variant(m, "m.hone", "f.dee_hub", {"tint": Vector3(0.62, 0.57, 0.50)})
	LsMats.variant(m, "m.chisd", "f.dee_1", {"tint": Vector3(0.62, 0.55, 0.47)})
	LsMats.variant(m, "m.flag", "f.dee_2", {"tint": Vector3(1.10, 1.04, 0.94)})
	LsMats.variant(m, "m.tuff", "f.dee_3", {"tint": Vector3(0.70, 0.60, 0.48), "rough_mul": 0.8})
	LsMats.variant(m, "m.hone", "f.dee_4", {"tint": Vector3(0.72, 0.64, 0.52)})
	LsMats.variant(m, "f.brick", "f.dee_5", {"tint": Vector3(0.92, 0.90, 0.84), "sat": 0.40})
	LsMats.variant(m, "f.wood", "f.dee_6", {"tint": Vector3(1.20, 1.04, 0.82), "sat": 0.75})
	LsMats.variant(m, "f.wood", "f.dee_7", {"tint": Vector3(1.05, 0.86, 0.66), "sat": 0.7})
	LsMats.variant(m, "m.shell", "f.dee_8", {"tint": Vector3(0.58, 0.60, 0.60)})
	LsMats.variant(m, "f.woodl", "f.dee_9", {"tint": Vector3(0.62, 0.58, 0.52), "sat": 0.45})
	LsMats.variant(m, "m.drill", "m.dee_hill", {"tint": Vector3(0.70, 0.72, 0.76), "macro_k": 0.6, "tile": 3.4, "nscale": 0.42})
	LsMats.variant(m, "m.chis", "m.dee_drum", {"tint": Vector3(0.74, 0.76, 0.80), "macro_k": 0.5})
	LsMats.variant(m, "m.timb", "m.dee_oak", {"tint": Vector3(0.98, 0.84, 0.66), "sat": 0.62, "nscale": 0.4})
	LsMats.variant(m, "m.timb", "m.dee_oakd", {"tint": Vector3(0.60, 0.48, 0.36), "sat": 0.6, "nscale": 0.3, "rough_mul": 0.7, "rough_add": 0.2})
	LsMats.variant(m, "m.timb", "m.dee_maho", {"tint": Vector3(0.50, 0.32, 0.22), "sat": 0.75, "nscale": 0.25, "rough_mul": 0.45, "rough_add": 0.12})
	LsMats.variant(m, "m.pale", "m.dee_bare", {"tint": Vector3(1.10, 1.02, 0.90), "sat": 0.6})
	LsMats.variant(m, "f.woodl", "f.dee_worn", {"tint": Vector3(0.86, 0.80, 0.70), "sat": 0.45, "rough_mul": 0.35})
	LsMats.variant(m, "m.brzd", "m.dee_copper", {"tint": Vector3(0.62, 0.36, 0.24), "metal": 0.8})
	m.call("add", "m.dee_steel", {"lib": "metal.enamel.scoured", "tile": 1.9, "tint": "aab8ae", "gain": 0.62, "sat": 0.5, "nscale": 0.5, "rough_mul": 0.75, "rough_add": 0.08, "macro_k": 0.2})
	LsMats.variant(m, "m.lead", "m.dee_steeld", {"tint": Vector3(0.20, 0.21, 0.22), "metal": 0.4})
	LsMats.variant(m, "c.wool", "c.dee_moss", {"tint": Vector3(0.62, 0.66, 0.44)})
	LsMats.variant(m, "m.iron", "m.dee_iron", {"tint": Vector3(0.62, 0.60, 0.58), "rough_mul": 0.8})
	LsMats.variant(m, "m.lead", "m.dee_lead", {"tint": Vector3(0.42, 0.45, 0.50), "metal": 0.3})
	LsMats.variant(m, "m.lead", "m.dee_tin", {"tint": Vector3(0.60, 0.61, 0.60), "metal": 0.6, "rough_mul": 0.7})
	LsMats.variant(m, "m.lead", "m.dee_glass", {"tint": Vector3(0.10, 0.11, 0.11), "metal": 0.0, "rough_mul": 0.15})
	LsMats.variant(m, "c.white", "c.dee_chalk", {"tint": Vector3(1.0, 0.99, 0.95), "cast": false})
	LsMats.variant(m, "c.white", "c.dee_shroud", {"tint": Vector3(0.80, 0.78, 0.72)})
	LsMats.variant(m, "c.wool", "c.dee_rug", {"tint": Vector3(0.62, 0.22, 0.14)})
	LsMats.variant(m, "m.pot", "m.dee_clay", {"tint": Vector3(0.62, 0.55, 0.46), "sat": 0.5})
	LsMats.variant(m, "c.wool", "c.dee_mat", {"tint": Vector3(0.50, 0.47, 0.38)})
	LsMats.variant(m, "c.wool", "c.dee_rope", {"tint": Vector3(0.62, 0.56, 0.42), "tile": 0.16, "nscale": 1.6})
	LsMats.variant(m, "c.wool", "c.dee_bed", {"tint": Vector3(0.115, 0.125, 0.135)})
	LsMats.variant(m, "c.felt", "m.dee_green", {"tint": Vector3(0.10, 0.24, 0.17)})
	LsMats.variant(m, "c.wool", "m.dee_linen", {"tint": Vector3(0.42, 0.43, 0.43)})
	LsMats.variant(m, "m.lack", "m.dee_wax", {"tint": Vector3(2.4, 0.16, 0.10), "rough_mul": 0.9})
	m.call("add", "m.dee_calf", {"lib": "leather.polished", "tile": 0.5, "tint": "b07040", "gain": 1.0, "nscale": 0.6, "macro_k": 0.3, "both": true})
	m.call("add", "m.dee_calfd", {"lib": "leather.polished", "tile": 0.5, "tint": "5a3a2a", "gain": 0.9, "nscale": 0.6, "macro_k": 0.3, "both": true})
	m.call("add", "m.dee_calfr", {"lib": "leather.polished", "tile": 0.5, "tint": "8a2e22", "gain": 0.9, "nscale": 0.6, "macro_k": 0.3, "both": true})
	m.call("add", "m.dee_vell", {"lib": "paper.parchment", "tile": 0.6, "tint": "d8c49c", "gain": 0.9, "nscale": 0.4, "macro_k": 0.4, "both": true})
	for q: Array in [["m.dee_pic", 0, 0.36, Color(0.24, 0.19, 0.14)], ["m.dee_edges", 1, 0.46, Color(0.26, 0.20, 0.13)], ["m.dee_sets", 2, 0.38, Color(0.12, 0.06, 0.035)], ["m.dee_years", 3, 0.37, Color(0.17, 0.17, 0.17)], ["m.dee_boxes", 3, 0.37, Color(0.17, 0.17, 0.17)]]:
		_own(m, q[0], "ls_deep_spines", {"pic": ["../patterns/order/mural-cataclysm", "albedo"], "nrm": ["cloth.wool.fulled", "normal"], "kind": q[1], "cell": q[2], "room": float(q[2]) - 0.035, "size": V(PIC_W, PIC_H), "full": 97.0 if q[0] == "m.dee_years" else 1e6}, {"gi": q[3]})
	_own(m, "p.dee_moon", "ls_deep_moon", {"hw": EYE_R}, {"cast": false, "lit": 1.0, "gi": Color(0.30, 0.34, 0.31)})
	_own(m, "sh.dee_shade", "ls_deep_shade", {"hw": 1.55}, {"cast": false, "gi": Color(0, 0, 0)})
	_own(m, "p.dee_snow", "ls_deep_snow", {"high": GLASS}, {"cast": false, "lit": 1.0, "gi": Color(0.10, 0.11, 0.11)})
	_own(m, "m.dee_chain", "ls_deep_chain", {"alb": ["metal.iron", "albedo"]}, {"gi": Color(0.05, 0.045, 0.04), "cast": false})
	_own(m, "m.dee_leaf", "ls_deep_leaf", {"alb": ["paper.parchment", "albedo"]}, {"gi": Color(0.40, 0.32, 0.20), "cast": false})
	_own(m, "f.dee_slab", "ls_deep_slabs", {"alb": ["stone.chiselled", "albedo"], "nrm": ["stone.chiselled", "normal"], "rgh": ["stone.chiselled", "roughness"], "tint": Vector3(0.56, 0.565, 0.58), "tile": 1.7}, {"gi": Color(0.12, 0.122, 0.128)})


static func _own(m: RefCounted, key: String, shader: String, set_: Dictionary, o: Dictionary) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/%s.gdshader" % shader)
	for q: String in set_:
		s.set_shader_parameter(q, m.call("tex", set_[q][0], set_[q][1]) if set_[q] is Array else set_[q])
	m.call("add", key, {"mat": s}.merged(o))


static func places() -> Array:
	return [
		{"id": "dee.study1", "room": "dee.three", "name": "On the cushion in the first hundred", "acts": ["STUDY"], "pose": "cushion", "h": 0.10, "at": [_seat(80.0, 1.15, 9.28, 0.0, 80.0)]},
		{"id": "dee.stand", "room": "dee.three", "name": "At the chained books", "acts": ["STUDY"], "pose": "stand", "at": [_seat(160.0, -1.80, 8.98, 0.0, 160.0), _seat(160.0, 1.95, 10.80, 0.0, 160.0), _seat(200.0, 0.0, 14.62, 0.0, 200.0)]},
		{"id": "dee.rolls", "room": "dee.three", "name": "At the rolls", "acts": ["STUDY"], "pose": "cushion", "h": 0.10, "at": [_seat(240.0, -0.42, 9.98, 0.0, 240.0), _seat(240.0, 0.46, 9.96, 0.0, 240.0)]},
		{"id": "dee.study2", "room": "dee.three", "name": "At the tables", "acts": ["STUDY"], "pose": "sit", "h": 0.47, "at": [_seat(280.0, 0.45, 9.94, 0.0, 280.0), _seat(280.0, -0.52, 9.87, 0.0, 280.0), _seat(320.0, 0.05, 9.52, 0.0, 320.0), _seat(0.0, -2.30, 10.84, 0.0, 0.0)]},
		{"id": "dee.keep1", "room": "dee.three", "name": "By the north door", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [_seat(340.0, 0.0, 6.42, 0.0, 160.0)]},
		{"id": "dee.reader", "room": "dee.four", "name": "The stool with the blanket", "acts": ["STUDY"], "pose": "sit", "h": 0.47, "at": [_seat(207.5, 0.02, 7.43, DOWN, 207.5)]},
		{"id": "dee.cages", "room": "dee.four", "name": "At the cages", "acts": ["STUDY"], "pose": "stand", "at": [_seat(37.5, 0.0, 8.02, DOWN, 37.5), _seat(118.125, 0.0, 10.55, DOWN, 118.1), _seat(275.625, 0.0, 10.55, DOWN, 275.6)]},
		{"id": "dee.keep2", "room": "dee.four", "name": "The chair before the sand", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [_seat(280.5, 0.0, 6.62, DOWN, 100.5)]},
	]


## a place in front of something: x beside its middle, r out from the shaft, whom it faces
static func _seat(az: float, x: float, r: float, y: float, to: float) -> Array:
	var p := S.turn(az, y) * Vector3(x, 0, -r)
	return [snappedf(p.x, 0.001), y, snappedf(p.z, 0.001), fposmod(to, 360.0)]


static func stores() -> Array:
	var p := side(2, -1.0, 10.5) * Vector3(-0.25, 0.0, 0.27)
	return [
		{"id": "dee.oil", "room": "dee.three", "kind": "jar", "good": "lamp_oil", "kg": 80.0, "m3": 0.10, "p": [snappedf(p.x, 0.01), 0.0, snappedf(p.z, 0.01)], "n": 5},
	]


# ------------------------------------------------------------------ where things are
## the middle of a hundred's bay, in degrees
static func baz(c: int) -> float:
	return fposmod(40.0 + 40.0 * (c % 9), 360.0)


## a frame on one of a bay's two side walls (e 1: the sunwise one), d metres out along it from the shaft's middle: +z into the bay
static func side(c: int, e: float, d: float, y := 0.0) -> Transform3D:
	var a := deg_to_rad(baz(c) + 20.0 * e)
	var u := Vector3(sin(a), 0, -cos(a))
	var n := Vector3(cos(a), 0, sin(a)) * -e
	return Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), u * d + n * FT + Vector3(0, y, 0))


## ... on its end wall, at an azimuth: +z into the room, +x sunwise
static func back(az: float, out := 0.0, y := 0.0) -> Transform3D:
	return S.turn(az, y) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R + out))


## the shell: how high it hangs r out from the shaft and f degrees beside a bay's middle
static func valley(r: float) -> float:
	return WALL + 1.0 - pow((r - 6.85) / 1.55, 2.0) if r < PR else WALL


static func crown(r: float) -> float:
	return 4.7 + 0.304 * (r - HUB)


static func shell(r: float, f: float) -> float:
	var e := 20.0 if r < PR else 20.0 - rad_to_deg(asin(FT / r))
	return valley(r) + (crown(r) - valley(r)) * (1.0 - pow(f / e, 2.0))


## how high the hill hangs over the floor below, r out
static func hill(r: float) -> float:
	return 6.9 * (1.0 - pow(clampf((r - HUB) / 10.7, 0.0, 1.0), 2.0))


# ------------------------------------------------------------------ the whole
static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0.0, 0.1, -6.0), -24.0])
	# THE ORDER'S OWN
	_hub(k)
	_floor(k)
	_horns(k)
	_walls(k)
	_first(k, z)
	_second(k)
	_third(k)
	_fourth(k)
	_fifth(k)
	_sixth(k, z)
	_seventh(k)
	_eighth(k, z)
	_ninth(k, z)
	for c in range(1, 9):
		var a := baz(c)
		var q: Array = LAMPS[c]
		_let_down(k, z, a + float(q[1]), q[0], q[2], shell(q[0], q[1]), "Lamp%d" % c, q[3], 8.5 if c != 3 else 7.8)
	_brooms(k)
	_watch(k, z)
	_deeds(k, m, z)
	# THE STRANGE, nine metres further down
	k.push(k.at(Vector3(0, DOWN, 0)))
	_drum(k)
	_pegs(k)
	_ground(k)
	_cages(k)
	_eleven(k, z)
	_reader(k, z)
	k.pop()
	_light(k, m, z)


## a ring of one stuff between two radii and two heights, the four sides of it (i its inner, o its outer, b, t)
static func _hoop(k: Kit, key: String, r0: float, r1: float, y0: float, y1: float, a0 := 0.0, a1 := 360.0, skip := "") -> void:
	var f := deg_to_rad(a0 - 90.0)
	var t := deg_to_rad(a1 - 90.0)
	var n := maxi(3, ceili((a1 - a0) / 3.75))
	for q: Array in [["i", V(r0, y1), V(r0, y0)], ["b", V(r0, y0), V(r1, y0)], ["o", V(r1, y0), V(r1, y1)], ["t", V(r1, y1), V(r0, y1)]]:
		if not skip.contains(q[0]):
			k.lathe(key, PackedVector2Array([q[1], q[2]]), n, f, t)


# ------------------------------------------------------------------ the shaft's wall, and its eyes
static func _hub(k: Kit) -> void:
	var run := M.Bow.new(V(0, 0), HUB, -20.0, 340.0, false, 2.5)
	var ops: Array = []
	for a: float in [0.0, 180.0]:
		ops.append({"az": a, "w": 1.5, "h": 2.5, "rise": 1.375, "deep": 0.5, "trim": ["m.dee_rib", 0.17, 0.05]})
	var o := {"revkey": "m.dee_rib", "sillkey": "m.dee_rib", "back": true, "backkey": "m.black"}
	M.wall(k, "m.dee_hub", run, 0.5, 0.0, EYE_Y - 0.67, ops, o)
	M.wall(k, "m.dee_hub", run, 0.5, EYE_Y + 0.67, 4.80, [], o)
	for j in 9:
		_eye(k, 40.0 * j, j == 1)
	# (the eyes' own squares are bent more finely than the courses above and below them, and what does not quite meet lets the pane shine through: behind every seam lies a strip)
	for y: float in [EYE_Y - 0.67, EYE_Y + 0.67]:
		_hoop(k, "m.dee_hub", HUB - 0.02, HUB - 0.004, y - 0.03, y + 0.03, 0.0, 360.0, "ibt")
	for j in 18:
		var s := 40.0 * (j >> 1) + rad_to_deg(0.67 / HUB) * (1.0 if j % 2 == 1 else -1.0)
		_hoop(k, "m.dee_hub", HUB - 0.02, HUB - 0.004, EYE_Y - 0.69, EYE_Y + 0.69, s - 0.35, s + 0.35, "ibt")
	var gaps: Array = []
	for a: float in [0.0, 180.0]:
		gaps.append(V(run.at(a) - 0.93, run.at(a) + 0.93))
	P.mould(k, "m.dee_rib", run, 0.0, P.skirting(0.34, 0.07), gaps)
	_hoop(k, "m.black", 4.60, 5.02, 4.78, 8.60, 0.0, 360.0, "o")      # (and none of the shaft's light goes over the vault)


## a round window in the shaft's wall over the middle of a bay. blind: it has been closed with a stone, and has never been anything else
static func _eye(k: Kit, az: float, blind: bool) -> void:
	var q := 0.67
	var dq := rad_to_deg(q / HUB)
	var o := {"back": true, "backkey": "m.black"}
	for e: float in [-1.0, 1.0]:
		M.wall(k, "m.dee_hub", M.Bow.new(V(0, 0), HUB, minf(az + e * 20.0, az + e * dq), maxf(az + e * 20.0, az + e * dq), false, 2.5), 0.5, EYE_Y - q, EYE_Y + q, [], o)
	var run := M.Bow.new(V(0, 0), HUB, az - 20.0, az + 20.0, false, 2.5)
	var c := run.L * 0.5
	var n := 40
	var P0 := func(t: float, g: float, d: float) -> Vector3: return run.p(c + cos(t) * g, EYE_Y + sin(t) * g, d)
	for j in n:
		var t0 := TAU * j / n
		var t1 := TAU * (j + 1) / n
		var s0 := q / maxf(absf(cos(t0)), absf(sin(t0)))
		var s1 := q / maxf(absf(cos(t1)), absf(sin(t1)))
		var n0 := run.n(c + cos(t0) * EYE_R)
		var n1 := run.n(c + cos(t1) * EYE_R)
		var e0 := run.t(c + cos(t0) * EYE_R) * cos(t0) + Vector3(0, sin(t0), 0)
		var e1 := run.t(c + cos(t1) * EYE_R) * cos(t1) + Vector3(0, sin(t1), 0)
		for f: Array in [[0.0, 1.0, "m.dee_hub"], [0.5, -1.0, "m.black"]]:
			var g := float(f[1])
			M.q4(k, f[2], [P0.call(t0, EYE_R, f[0]), P0.call(t1, EYE_R, f[0]), P0.call(t1, s1, f[0]), P0.call(t0, s0, f[0])], [n0 * g, n1 * g, n1 * g, n0 * g],
				[V(cos(t0) * EYE_R, -sin(t0) * EYE_R), V(cos(t1) * EYE_R, -sin(t1) * EYE_R), V(cos(t1) * s1, -sin(t1) * s1), V(cos(t0) * s0, -sin(t0) * s0)])
		# its bore, and the ring round it
		M.q4(k, "m.dee_rib", [P0.call(t0, EYE_R, -0.05), P0.call(t1, EYE_R, -0.05), P0.call(t1, EYE_R, 0.5), P0.call(t0, EYE_R, 0.5)], [-e0, -e1, -e1, -e0], [V(t0 * EYE_R, 0.0), V(t1 * EYE_R, 0.0), V(t1 * EYE_R, 0.55), V(t0 * EYE_R, 0.55)])
		var g1 := EYE_R + 0.13
		M.q4(k, "m.dee_rib", [P0.call(t0, EYE_R, -0.05), P0.call(t1, EYE_R, -0.05), P0.call(t1, g1, -0.05), P0.call(t0, g1, -0.05)], [n0, n1, n1, n0], [V(t0 * EYE_R, 0.0), V(t1 * EYE_R, 0.0), V(t1 * EYE_R, 0.13), V(t0 * EYE_R, 0.13)])
		M.q4(k, "m.dee_rib", [P0.call(t0, g1, -0.05), P0.call(t1, g1, -0.05), P0.call(t1, g1, 0.0), P0.call(t0, g1, 0.0)], [e0, e1, e1, e0], [V(t0 * g1, 0.0), V(t1 * g1, 0.0), V(t1 * g1, 0.05), V(t0 * g1, 0.05)])
		var d := 0.14 if blind else 0.30
		M.q4(k, "m.dee_9" if blind else "p.dee_moon", [P0.call(t0, 0.001, d), P0.call(t1, 0.001, d), P0.call(t1, EYE_R + 0.01, d), P0.call(t0, EYE_R + 0.01, d)], [n0, n1, n1, n0],
			[V(cos(t0) * 0.001, -sin(t0) * 0.001), V(cos(t1) * 0.001, -sin(t1) * 0.001), V(cos(t1) * EYE_R, -sin(t1) * EYE_R), V(cos(t0) * EYE_R, -sin(t0) * EYE_R)])
		if blind:      # (and what it is stopped with has a back, or the light would not know of it)
			M.q4(k, "m.black", [P0.call(t0, 0.001, 0.2), P0.call(t1, 0.001, 0.2), P0.call(t1, EYE_R + 0.03, 0.2), P0.call(t0, EYE_R + 0.03, 0.2)], [-n0, -n1, -n1, -n0], [V(0, 0), V(0, 0), V(0, 0), V(0, 0)])


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit) -> void:
	for j in 36:
		k.flat("f.dee_hub", S.sector(4.7, 8.2, 10.0 * j, 10.0 * j + 10.0, 3), 0.0)
	for c in range(1, 10):
		var a := baz(c)
		var key: String = STUFF[c][1]
		for j in 4:
			k.flat(key, S.sector(8.2, R + 0.05, a - 20.0 + 10.0 * j, a - 10.0 + 10.0 * j, 3), 0.0)
		k.flat("m.brass", S.sector(8.185, 8.215, a - 17.4, a + 17.4, 10), 0.003)
		_count(k, c)
	Cat.block(k, 4.6, 17.3, 0.0, 360.0, -0.5, 0.0, 11.25)


## which hundred it is: a ring of eight holes in the floor before it, and as many brass bosses beaten into them. The eighth of the eighth ring lies beside it on a cloth: there are
## three years to go. The ninth ring has the holes
static func _count(k: Kit, c: int) -> void:
	k.push(S.turn(baz(c)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -7.62)))
	var g := 0.26
	k.band("m.brass", _ring(g + 0.006, 40), _ring(g - 0.006, 40), 0.003)
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(sin(a) * g, 0, -cos(a) * g)
		if c < 9 and i < mini(c, 7) :
			k.push(k.at(p))
			k.lathe("m.brass", PackedVector2Array([V(0.036, 0.0), V(0.034, 0.005), V(0.024, 0.011), V(0.010, 0.014), V(0.0, 0.0145)]), 14)
			k.pop()
		else:
			k.push(k.at(p))
			k.flat("m.black", _ring(0.034, 14), 0.0035)
			k.pop()
	k.pop()


static func _ring(r: float, n: int, c := Vector2.ZERO) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n:
		p.append(c + V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return p


# ------------------------------------------------------------------ nine horns
static func _horns(k: Kit) -> void:
	for c in range(1, 10):
		var a := baz(c)
		var key: String = STUFF[c][0]
		var rows: Array = []
		for j in 8:
			var r := lerpf(HUB - 0.02, PR, j / 7.0)
			var row := PackedVector3Array()
			for i in 21:
				var f := -20.0 + 2.0 * i
				row.append(S.pol(r, a + f, shell(minf(r, PR - 0.001), f)))
			rows.append(row)
		k.sheet("m.dee_hub", rows, false, -1.0, false, true)
		rows = []
		for j in 13:
			var r := lerpf(PR + 0.40, R + 0.05, j / 12.0)
			var e := 20.0 - rad_to_deg(asin(FT / r))
			var row := PackedVector3Array()
			for i in 25:
				var f := lerpf(-e, e, i / 24.0)
				row.append(S.pol(r, a + f, shell(r, f)))
			rows.append(row)
		k.sheet(key, rows, false, -1.0, false, true)
		_gate(k, STUFF[c][2], a)
		# the rib from the shaft to the wall that parts this hundred from the next, and what it stands on
		M.rib(k, "m.dee_rib", S.pol(6.85, a + 20.0, 3.05), S.pol(1.0, a + 20.0), 3.1, 1.0, 0.34, 0.42, {"solid": false})
		k.push(S.turn(a + 20.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -HUB)))
		k.taper("m.dee_rib", PackedVector2Array([V(-0.07, 0.02), V(0.07, 0.02), V(0.07, -0.05), V(-0.07, -0.05)]), 2.70, PackedVector2Array([V(-0.17, 0.02), V(0.17, 0.02), V(0.17, -0.34), V(-0.17, -0.34)]), 3.05, {"bot": true})
		k.bx("m.dee_rib", -0.19, 3.05, -0.38, 0.19, 3.13, 0.02, 0.012)
		k.pop()
		_prow(k, a + 20.0)


## the arch one goes in under: it follows the horn's own line a hand lower
static func _gate(k: Kit, key: String, a: float) -> void:
	var r0 := PR
	var r1 := PR + 0.44
	var e := 20.0 - rad_to_deg(asin(FT / r0))
	var n := 28
	var y := func(f: float) -> float: return WALL - 0.24 + (crown(r0) - WALL) * (1.0 - pow(f / e, 2.0))
	var acc := 0.0
	for j in n:
		var f0 := lerpf(-e, e, float(j) / n)
		var f1 := lerpf(-e, e, float(j + 1) / n)
		var p0 := S.pol(r0, a + f0, y.call(f0))
		var p1 := S.pol(r0, a + f1, y.call(f1))
		var l := p0.distance_to(p1)
		var nn := (S.pol(r1, a + f0, y.call(f0)) - p0).cross(p1 - p0).normalized()
		if nn.y > 0.0:
			nn = -nn
		M.q4(k, key, [p0, p1, S.pol(r1, a + f1, y.call(f1)), S.pol(r1, a + f0, y.call(f0))], [nn, nn, nn, nn], [V(acc, 0), V(acc + l, 0), V(acc + l, 0.44), V(acc, 0.44)])
		for q: Array in [[r0, -1.0], [r1, 1.0]]:
			var s := float(q[1])
			var u0 := S.pol(1.0, a + f0) * s
			var u1 := S.pol(1.0, a + f1) * s
			var t0: float = shell(PR - 0.001, f0) + 0.02
			var t1: float = shell(PR - 0.001, f1) + 0.02
			M.q4(k, key, [S.pol(q[0], a + f0, y.call(f0)), S.pol(q[0], a + f1, y.call(f1)), S.pol(q[0], a + f1, t1), S.pol(q[0], a + f0, t0)], [u0, u1, u1, u0],
				[V(acc, 0), V(acc + l, 0), V(acc + l, -(t1 - float(y.call(f1)))), V(acc, -(t0 - float(y.call(f0))))])
		acc += l


## the end of a wall between two hundreds: it is round, and carries three arches
static func _prow(k: Kit, a: float) -> void:
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -PR)))
	var w := FT
	k.lathe("m.dee_rib", PackedVector2Array([V(w + 0.09, 0.0), V(w + 0.09, 0.30), V(w + 0.05, 0.36), V(w, 0.40), V(w, 0.40), V(w, 2.80), V(w, 2.80), V(w + 0.03, 2.84), V(w + 0.03, 2.90), V(w + 0.11, 3.02), V(w + 0.11, 3.10), V(0.0, 3.10)]), 20, 0.0, PI)
	k.lathe("m.dee_rib", PackedVector2Array([V(w, 3.10), V(w, 3.60)]), 20, 0.0, PI)
	for e: float in [-1.0, 1.0]:      # (and goes a little way along either side, or its mouldings would end in the air)
		k.bx("m.dee_rib", minf(e * w, e * (w + 0.09)), 0.0, -0.44, maxf(e * w, e * (w + 0.09)), 0.30, 0.0, 0.0, "sb")
		k.bx("m.dee_rib", minf(e * w, e * (w + 0.11)), 2.96, -0.44, maxf(e * w, e * (w + 0.11)), 3.10, 0.0, 0.0, "s")
		for f: Array in [[[0.0, 0.30], [0.09, 0.30], [0.05, 0.36], [0.0, 0.40]], [[0.0, 2.80], [0.03, 2.84], [0.03, 2.90], [0.11, 3.02], [0.0, 3.02]]]:      # (their ends, where they are bevelled)
			var pts := PackedVector3Array()
			for q: Array in f:
				pts.append(Vector3(e * (w + float(q[0])), float(q[1]), -0.002))
			k.face("m.dee_rib", pts, Vector3.FORWARD)
	k.sol_cyl(Vector3.ZERO, w + 0.06, 3.1)
	k.pop()


## the walls between the hundreds, each side of them laid by the people who lived on it, and the end wall
static func _walls(k: Kit) -> void:
	for c in range(1, 10):
		var a := baz(c)
		var key: String = STUFF[c][0]
		for e: float in [-1.0, 1.0]:
			var p0 := side(c, e, PR).origin
			var p1 := side(c, e, R + 0.1).origin
			var mid := S.pol(12.0, a)
			var run := M.Flat.new(V(p0.x, p0.z), V(p1.x, p1.z), V(mid.x, mid.z))
			var shut := c == 9 and e > 0.0 or c == 1 and e < 0.0
			var op := {"s": PASS - PR, "w": 1.3, "h": 2.6, "rise": 1.15}
			if shut:
				op.merge({"shut": true, "fill": "m.dee_2", "fill_d": 0.12})
			else:
				op["trim"] = [STUFF[c][2], 0.12, 0.04]
			M.wall(k, key, run, FT, 0.0, WALL + 0.03, [op], {"sillkey": "m.dee_rib", "revkey": "m.dee_rib"})
		M.wall(k, key, M.Bow.new(V(0, 0), R, a - 18.75, a + 18.75, true, 2.5), 0.4, 0.0, 8.1, [])


# ------------------------------------------------------------------ small things
## a board whose grain runs the way the board does (along x or z)
static func _board(p: Kit, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, skip := "") -> void:
	var a := [Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)]
	var alongx := x1 - x0 > z1 - z0
	var off := fposmod(y0 * 3.7 + x0 * 1.3 + z0 * 2.1, 5.0)
	for f: Array in [["n", [1, 0, 4, 5], Vector3(0, 0, -1)], ["s", [3, 2, 6, 7], Vector3(0, 0, 1)], ["w", [0, 3, 7, 4], Vector3(-1, 0, 0)], ["e", [2, 1, 5, 6], Vector3(1, 0, 0)], ["t", [7, 6, 5, 4], Vector3(0, 1, 0)], ["b", [0, 1, 2, 3], Vector3(0, -1, 0)]]:
		if skip.contains(f[0]):
			continue
		var c: Array = []
		var uv: Array = []
		var n: Vector3 = f[2]
		for i: int in f[1]:
			var q: Vector3 = a[i]
			c.append(q)
			var l := q.x if alongx else q.z
			var across := q.y if absf(n.y) < 0.5 else (q.z if alongx else q.x)
			uv.append(V(across + off, l + off))
		M.q4(p, key, c, [n, n, n, n], uv)


## a chain along points: two ribbons crossed (shaders/ls_deep_chain.gdshader). How bright hands have made it (0..1) at its beginning and at its end
static func _chain(k: Kit, pts: PackedVector3Array, b0 := 0.0, b1 := 0.0, w := 0.022, key := "m.dee_chain") -> void:
	var acc := 0.0
	var m := pts.size()
	var was := Vector3.ZERO
	for j in m - 1:
		var d := pts[j + 1] - pts[j]
		var l := d.length()
		d /= l
		var s := d.cross(Vector3.UP) if absf(d.y) < 0.97 else Vector3.RIGHT
		if s.dot(was) < 0.0:
			s = -s
		s = (s - d * d.dot(s)).normalized()
		was = s
		var o := s.cross(d).normalized()
		var lv := 4.0 * clampf(roundf(8.0 * lerpf(b0, b1, (j + 0.5) / (m - 1))), 0.0, 8.0)
		for q in 2:
			var x := (s if q == 0 else o) * w * 0.5
			var n := o if q == 0 else s
			var u := lv + 2.0 * q
			M.q4(k, key, [pts[j] - x, pts[j] + x, pts[j + 1] + x, pts[j + 1] - x], [n, n, n, n], [V(u, acc), V(u + 1.0, acc), V(u + 1.0, acc + l), V(u, acc + l)])
		acc += l


## a line that hangs through between two points
static func _sag(a: Vector3, b: Vector3, drop: float, n := 8) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		p.append(a.lerp(b, t) - Vector3(0, drop * 4.0 * t * (1.0 - t), 0))
	return p


## the one lamp all nine have (part), hung from the origin: a dish of beaten copper, white inside
static func _lamp(k: Kit) -> String:
	if k.has_part("dee_lamp"):
		return "dee_lamp"
	var p := k.part("dee_lamp", 0.0)
	var out := PackedVector2Array()
	var in_ := PackedVector2Array()
	for j in 11:
		var r := lerpf(0.235, 0.018, j / 10.0)
		out.append(V(r, -0.105 - 0.165 * pow(r / 0.235, 2.0)))
		in_.append(V(maxf(r - 0.002, 0.0), -0.113 - 0.165 * pow(r / 0.235, 2.0)))
	p.lathe("m.dee_copper", out, 30)
	p.lathe("m.mold", in_, 30, 0.0, TAU, true)
	var rim := PackedVector3Array()
	for j in 31:
		rim.append(Vector3(cos(TAU * j / 30.0) * 0.235, -0.273, sin(TAU * j / 30.0) * 0.235))
	p.tube("m.brass", rim, 0.0055, 6)
	p.lathe("m.brass", PackedVector2Array([V(0.0, -0.135), V(0.020, -0.130), V(0.024, -0.112), V(0.030, -0.104), V(0.012, -0.086), V(0.009, -0.03), V(0.013, -0.02), V(0.0, -0.012)]), 14)
	var eye := PackedVector3Array()      # (what the chain goes through)
	for j in 13:
		eye.append(Vector3(cos(TAU * j / 12.0) * 0.014, -0.002 + sin(TAU * j / 12.0) * 0.014, 0.0))
	p.tube("m.brass", eye, 0.0032, 6)
	p.lathe("g.oil", PackedVector2Array([V(0.0, -0.262), V(0.016, -0.258), V(0.032, -0.236), V(0.036, -0.210), V(0.028, -0.180), V(0.014, -0.150), V(0.010, -0.132)]), 14)
	return "dee_lamp"


## ... let down from the shell to `y` (where its light is), r out from the shaft and f beside a bay's middle
static func _let_down(k: Kit, z: Variant, az: float, r: float, y: float, top: float, nm: String, e := 1.5, far := 8.5) -> void:
	var p := S.pol(r, az)
	k.put(_lamp(k), Transform3D(Basis.IDENTITY, p + Vector3(0, y + 0.22, 0)))
	_chain(k, PackedVector3Array([p + Vector3(0, y + 0.222, 0), p + Vector3(0, (y + top) * 0.5, 0), p + Vector3(0, top + 0.05, 0)]), 0.3, 0.0, 0.020)
	z.omni(p + Vector3(0, y - 0.02, 0), WARM, e, far, {"att": 1.15, "name": nm})


## a bound book, shut (part): it lies on its back, its foot at the origin, y up along it, z out of it. w broad, h high, t thick; j: which of the bindings; chained: how far up and
## out from its head the rod is
static func _codex(k: Kit, w: float, h: float, t: float, key: String, clasps := true) -> String:
	var nm := "dee_cod_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(h * 100.0), roundi(t * 1000.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	for q: float in [0.0, t - 0.008]:
		p.bx(key, -w * 0.5, 0.0, q, w * 0.5, h, q + 0.008, 0.002)
	p.bx("m.parch", -w * 0.5 + 0.004, 0.008, 0.008, w * 0.5 - 0.010, h - 0.008, t - 0.008, 0.0, "tw" if false else "")
	var sp := PackedVector2Array()
	for j in 7:      # (its back, round)
		var a := PI * j / 6.0
		sp.append(V(-w * 0.5 + 0.003 - sin(a) * 0.012, t * 0.5 - cos(a) * t * 0.5))
	for j in 6:
		var n0 := Vector3(-sin(PI * j / 6.0), 0, -cos(PI * j / 6.0))
		var n1 := Vector3(-sin(PI * (j + 1) / 6.0), 0, -cos(PI * (j + 1) / 6.0))
		M.q4(p, key, [Vector3(sp[j].x, 0, sp[j].y), Vector3(sp[j + 1].x, 0, sp[j + 1].y), Vector3(sp[j + 1].x, h, sp[j + 1].y), Vector3(sp[j].x, h, sp[j].y)], [n0, n1, n1, n0], [V(j * 0.01, 0), V(j * 0.01 + 0.01, 0), V(j * 0.01 + 0.01, -h), V(j * 0.01, -h)])
	for e: Array in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:      # five bosses, so that it does not lie on its leather
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(e[0] * (w * 0.5 - 0.030), h * 0.5 + e[1] * (h * 0.5 - 0.034), t)))
		p.lathe("m.brass", PackedVector2Array([V(0.011, 0.0), V(0.008, 0.004), V(0.0, 0.0055)]), 8)
		p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, h * 0.52, t)))
	p.lathe("m.brass", PackedVector2Array([V(0.030, 0.0), V(0.028, 0.002), V(0.018, 0.002), V(0.014, 0.005), V(0.0, 0.007)]), 14)
	p.pop()
	if clasps:
		for y: float in [0.24, 0.76]:
			p.bx("m.brass", w * 0.5 - 0.030, h * y - 0.008, t - 0.001, w * 0.5 + 0.004, h * y + 0.008, t + 0.003, 0.0)
			p.bx("m.brass", w * 0.5 + 0.001, h * y - 0.008, 0.0, w * 0.5 + 0.004, h * y + 0.008, t, 0.0)
	return nm


const CALF := ["m.dee_calf", "m.dee_calfd", "m.dee_calfr", "m.dee_vell"]


# ------------------------------------------------------------------ THE FIRST HUNDRED: chests on a slip
## They had seen a library burn. Twelve chests, three deep on four slips of greased timber, each held by one wedge; the cords of the four wedges go to a peg by a bed. Two rails go
## from the foot of the slips through the floor to the shaft, round it, and to the door
const SLIP := 0.4636                   # how steep: one in two
const SLIP_R := 13.95

static func _first(k: Kit, z: Variant) -> void:
	var a := baz(1)
	k.lathe("m.dee_1", PackedVector2Array([V(SLIP_R - 0.02, 0.0), V(R + 0.03, 1.035)]), 12, deg_to_rad(a - 18.9 - 90.0), deg_to_rad(a + 18.9 - 90.0), true)
	Cat.block(k, SLIP_R, R, a - 18.9, a + 18.9, 0.0, 1.25, 9.5)
	var feet_: Array = []
	for i in 4:
		var f := a + (i - 1.5) * 8.1
		k.push(S.turn(f) * Transform3D(Basis(Vector3.RIGHT, SLIP), Vector3(0, 0, -SLIP_R)))
		for e: float in [-0.44, 0.44]:
			_board(k, "m.beam", e - 0.065, 0.0, -2.28, e + 0.065, 0.10, 0.03)
		for j in 3:
			k.put(_coffer(k), k.at(Vector3(0, 0.10, -0.40 - 0.70 * j)))
			var sg := P.sigil(k, (i * 3 + j) % 12, "m.brassl", false)
			k.put(sg, Transform3D(Basis.IDENTITY.scaled(Vector3(0.17, 0.17, 0.10)), Vector3(0, 0.36, -0.40 - 0.70 * j + 0.302)))
		k.bx("m.timb", -0.10, 0.085, -0.10, 0.10, 0.20, 0.05, 0.02)      # the wedge
		feet_.append(k.xf * Vector3(0, 0.15, 0.05))
		k.pop()
		for e: float in [-0.44, 0.44]:      # (the slips meet two rails let into the floor)
			k.push(S.turn(f))
			_board(k, "m.beam", e - 0.05, -0.05, -SLIP_R - 0.02, e + 0.05, 0.006, -12.62, "b")
			k.pop()
	# the rails: across, in, round the shaft, and to the door
	for r: float in [12.55, 11.67]:
		_rail_round(k, r, a - 17.0, a + 17.0)
	k.push(S.turn(a))
	for e: float in [-0.44, 0.44]:
		_board(k, "m.beam", e - 0.05, -0.05, -11.62, e + 0.05, 0.006, -7.10, "b")
	k.pop()
	for r: float in [6.10, 6.98]:
		_rail_round(k, r, 5.2, a + 3.2)
	for q: Array in [[6.54, a], [12.11, a], [6.54, 0.0]]:      # where it has to turn there is a plate of iron that turns
		k.push(S.turn(q[1]) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -float(q[0]))))
		k.flat("m.iron", _ring(0.66, 40), 0.009)
		k.band("m.brassd", _ring(0.69, 40), _ring(0.655, 40), 0.011)
		k.band("m.brassd", _ring(0.075, 20), _ring(0.055, 20), 0.0105)
		for e: float in [-0.44, 0.44]:
			k.flat("m.beam", PackedVector2Array([V(e - 0.05, -0.50), V(e + 0.05, -0.50), V(e + 0.05, 0.50), V(e - 0.05, 0.50)]), 0.0125)
		k.pop()
	# the bed, made up, and the peg
	k.push(side(1, -1.0, 9.98))
	k.bx("m.dee_1", -1.08, 0.0, 0.0, 1.08, 0.16, 0.92, 0.02, "nb")
	k.bx("c.wool", -1.02, 0.16, 0.04, 1.02, 0.25, 0.88, 0.03, "b")
	k.bx("c.dee_moss", -0.98, 0.245, 0.03, 0.42, 0.285, 0.895, 0.015, "b")
	k.bx("c.wool", 0.30, 0.250, 0.035, 0.46, 0.300, 0.890, 0.015, "b")
	k.bx("c.white", 0.56, 0.24, 0.16, 0.94, 0.335, 0.74, 0.04, "b")
	k.sol_box(-1.08, 0.0, 0.0, 1.08, 0.30, 0.92)
	k.tube("m.timb", PackedVector3Array([Vector3(0.86, 0.80, -0.02), Vector3(0.86, 0.82, 0.13)]), PackedFloat32Array([0.022, 0.030]), 8, true)
	var peg := k.xf * Vector3(0.86, 0.80, 0.09)
	for i in 4:
		var y := 0.80 - 0.024 * i
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.86, 0.81, 0.02 + 0.024 * i)))
		k.lathe("m.rope", PackedVector2Array([V(0.024, 0.0), V(0.036, 0.006), V(0.036, 0.018), V(0.024, 0.024)]), 10)
		k.pop()
	k.pop()
	var inv := k.xf.affine_inverse()
	peg = inv * peg
	for i in 4:
		var w: Vector3 = inv * (feet_[i] as Vector3)
		var g0 := S.pol(13.86, a - 18.0 + 0.45 * i, 0.012)
		var way := PackedVector3Array([peg, Vector3(peg.x, 0.03, peg.z).lerp(g0, 0.05), g0])
		way.append_array(PackedVector3Array([S.pol(13.80 - 0.03 * i, lerpf(a - 18.0, a + (i - 1.5) * 8.1, 0.5), 0.012), S.pol(13.80 - 0.03 * i, a + (i - 1.5) * 8.1, 0.012), w]))
		k.tube("m.rope", Kit.bend(way, 0.10, 3), 0.0075, 5)
	# where somebody has been reading
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -9.9)))
	k.put(P.low_table(k, 1.0, 0.52, 0.36, "m.timb"), k.at(Vector3(1.35, 0, 0), 0.35))
	k.sol_box(0.85, 0.0, -0.36, 1.85, 0.36, 0.36)
	k.put(P.cushion(k, "c.wool", false), k.at(Vector3(1.15, 0, 0.62), 0.35))
	k.put(P.open_book(k), k.at(Vector3(1.35, 0.362, 0.0), 0.35))
	k.pop()
	# against fire: eight buckets, and there is no water in them
	k.push(side(1, 1.0, 10.55))
	_board(k, "m.beam", -1.62, 1.30, 0.0, 1.62, 1.42, 0.05)
	for i in 8:
		var x := -1.40 + 0.40 * i
		k.tube("m.timb", PackedVector3Array([Vector3(x, 1.36, 0.03), Vector3(x, 1.385, 0.17)]), PackedFloat32Array([0.016, 0.021]), 7, true)
		k.put(_bucket(k), k.at(Vector3(x, 1.385, 0.125), 0.5 + 1.3 * i))
		k.sol_box(x - 0.13, 0.88, 0.0, x + 0.13, 1.40, 0.255)
	k.pop()


## a bucket of leather with sand in it (part), hung from the origin by its rope
static func _bucket(k: Kit) -> String:
	if not k.has_part("dee_bucket"):
		var p := k.part("dee_bucket", 40.0)
		p.lathe("m.dee_calfd", PackedVector2Array([V(0.0, -0.50), V(0.092, -0.50), V(0.098, -0.485), V(0.128, -0.22), V(0.134, -0.205), V(0.124, -0.205), V(0.112, -0.27)]), 16)
		p.lathe("m.days", PackedVector2Array([V(0.115, -0.262), V(0.06, -0.240), V(0.0, -0.232)]), 14)
		p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(0, -0.21, 0.126), Vector3(0, -0.01, 0.0), Vector3(0, -0.21, -0.126)]), 0.03, 4), 0.007, 5)
	return "dee_bucket"



static func _rail_round(k: Kit, r: float, a0: float, a1: float) -> void:
	var n := maxi(2, ceili((a1 - a0) / 5.0))
	for j in n:
		k.flat("m.beam", S.sector(r - 0.05, r + 0.05, lerpf(a0, a1, float(j) / n), lerpf(a0, a1, float(j + 1) / n), 2), 0.006)


## a chest that is meant to be dragged (part): 1.36 by 0.6, bound with iron, a rope to pull it by
static func _coffer(k: Kit) -> String:
	if k.has_part("dee_coffer"):
		return "dee_coffer"
	var p := k.part("dee_coffer", 0.0)
	var w := 0.68
	var d := 0.30
	for j in 3:
		_board(p, "m.dee_oak", -w, 0.02 + 0.155 * j, d - 0.045, w, 0.172 + 0.155 * j, d, "n")
		_board(p, "m.dee_oak", -w, 0.02 + 0.155 * j, -d, -w + 0.045, 0.172 + 0.155 * j, d - 0.045, "e")
		_board(p, "m.dee_oak", w - 0.045, 0.02 + 0.155 * j, -d, w, 0.172 + 0.155 * j, d - 0.045, "w")
	for j in 3:
		_board(p, "m.dee_oak", -w - 0.03, 0.490, -d - 0.02 + 0.213 * j, w + 0.03, 0.545, -d - 0.02 + 0.213 * j + 0.210)
	for x: float in [-0.46, 0.0, 0.46]:
		p.bx("m.iron", x - 0.025, 0.0, d, x + 0.025, 0.55, d + 0.007, 0.0, "nb")
		p.bx("m.iron", x - 0.025, 0.545, -d, x + 0.025, 0.552, d + 0.04, 0.0, "b")
	for e: float in [-1.0, 1.0]:
		p.bx("m.iron", minf(e * w, e * (w + 0.006)), 0.0, d - 0.06, maxf(e * w, e * (w + 0.006)), 0.49, d + 0.006, 0.0, "")
		p.bx("m.iron", minf(e * w, e * (w - 0.05)), 0.0, d, maxf(e * w, e * (w - 0.05)), 0.49, d + 0.007, 0.0, "n")
	p.tube("m.rope", _sag(Vector3(-0.27, 0.20, d + 0.012), Vector3(0.27, 0.20, d + 0.012), 0.115, 8), 0.013, 7, true)
	return "dee_coffer"


# ------------------------------------------------------------------ THE SECOND: cupboards in the wall
## Whatever is in the wall need not be dragged anywhere. Twenty-four holes in three rows, laid dry, and a pair of shutters to each
static func _second(k: Kit) -> void:
	var a := baz(2)
	var r := 15.42
	var run := M.Bow.new(V(0, 0), r, a - 18.72, a + 18.72, true, 2.5)
	var ops: Array = []
	for j in 3:
		for i in 8:
			ops.append({"az": a + (i - 3.5) * 4.36, "y": 0.52 + 1.02 * j, "w": 0.76, "h": 0.70, "head": "flat", "shut": true, "fill": "m.beamd", "fill_d": 0.45, "deep": 0.45})
	M.wall(k, "m.dee_2", run, 0.5, 0.0, 3.62, ops, {"cap": "m.dee_2"})
	if not k.has_part("dee_lintel"):
		var p := k.part("dee_lintel", 0.0)
		p.bx("m.dee_2", -0.52, 0.70, -0.06, 0.52, 0.82, 0.050, 0.018, "n")
		p.bx("m.dee_2", -0.48, -0.09, -0.06, 0.48, 0.0, 0.075, 0.016, "n")
		var q := k.part("dee_shut", 0.0)
		_board(q, "m.dee_oak", 0.004, 0.01, -0.014, 0.185, 0.69, 0.014)
		_board(q, "m.dee_oak", 0.189, 0.01, -0.014, 0.374, 0.69, 0.014)
		for y: float in [0.12, 0.56]:
			q.bx("m.iron", 0.0, y - 0.020, 0.014, 0.33, y + 0.020, 0.021, 0.003, "n")
			q.bx("m.iron", 0.0, y - 0.020, -0.021, 0.33, y + 0.020, -0.014, 0.003, "s")
		q.lathe_z("m.brassd", Vector3(0.335, 0.34, 0.014), 0.017, 0.022, 10)
	var RN := RandomNumberGenerator.new()
	RN.seed = 212
	for j in 3:
		for i in 8:
			var xf := back(a + (i - 3.5) * 4.36, R - r, 0.52 + 1.02 * j)
			k.put("dee_lintel", xf)
			var way := [0.0, 0.0]      # (how far open)
			if [1, 4, 5, 10, 11, 14, 17, 20].has(j * 8 + i):
				way = [RN.randf_range(1.5, 2.5), RN.randf_range(1.4, 2.6)]
			elif RN.randf() < 0.25:
				way = [RN.randf_range(0.03, 0.16), 0.0]
			k.put("dee_shut", xf * Transform3D(Basis(Vector3.UP, -float(way[0])), Vector3(-0.378, 0, 0.022)))
			k.put("dee_shut", xf * Transform3D(Basis(Vector3.UP, PI + float(way[1])), Vector3(0.378, 0, 0.022)))
			for e: float in [-1.0, 1.0]:
				var w: float = way[0 if e < 0.0 else 1]
				if w > 0.5 and j < 2:
					k.push(xf * Transform3D(Basis(Vector3.UP, -w if e < 0.0 else PI + w), Vector3(e * 0.378, 0, 0.022)))
					k.sol_box(0.0, 0.0, -0.03, 0.374, 0.70, 0.03)
					k.pop()
			if float(way[0]) > 0.5:
				k.push(xf)
				for q in (2 if j == 1 and i == 3 else RN.randi_range(5, 8)):
					var ro := q / 4
					var h := 0.12
					k.put(P.pecha(k, 0.15, 0.10, P.WRAPS[RN.randi() % P.WRAPS.size()], 0.34), k.at(Vector3(-0.27 + 0.18 * (q % 4), 0.055 + h * ro, -0.07 - RN.randf_range(0.0, 0.05)), RN.randf_range(-0.06, 0.06)))
				k.pop()
	k.put(_codex(k, 0.22, 0.30, 0.055, "m.dee_vell"), back(a - 2.18, R - r, 1.54) * Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.17, 0.006, 0.075)))
	# what was carried in jars, and a bench of the same slabs as everything
	k.push(side(2, -1.0, 10.5))
	for i in 5:
		var x := -1.15 + 0.60 * i
		k.put(P.jar(k, 0.21, 0.74, "m.dee_clay", i != 3), k.at(Vector3(x, 0, 0.27 + 0.03 * sin(i * 2.0)), i * 1.1))
		k.sol_cyl(k.at(Vector3(x, 0, 0.27)).origin, 0.22, 0.75)
	k.pop()
	k.push(side(2, 1.0, 10.6))
	k.bx("m.dee_2", -1.25, 0.0, 0.0, 1.25, 0.36, 0.44, 0.02, "nb")
	k.bx("m.dee_rib", -1.30, 0.36, 0.0, 1.30, 0.43, 0.48, 0.015, "n")
	k.bx("c.dee_mat", -1.05, 0.43, 0.04, 0.35, 0.455, 0.45, 0.008, "b")
	k.sol_box(-1.30, 0.0, 0.0, 1.30, 0.45, 0.48)
	k.pop()
	# up to the third row by a tree with steps cut in it
	k.push(back(a + 6.6, 0.0) * Transform3D(Basis(Vector3.RIGHT, -0.20), Vector3(0, 0, 1.30)))
	k.tube("m.timb", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(0.02, 1.7, 0.02), Vector3(0, 3.35, 0)]), PackedFloat32Array([0.115, 0.105, 0.085]), 12, true)
	for j in 9:
		k.bx("m.pale", -0.135, 0.28 + 0.33 * j, 0.03, 0.135, 0.325 + 0.33 * j, 0.165, 0.012)
	k.pop()
	var ft := back(a + 6.6, 1.24)
	k.push(ft)
	k.sol_box(-0.14, 0.0, -0.5, 0.14, 2.2, 0.16)
	k.pop()


# ------------------------------------------------------------------ THE THIRD: desks to stand at, and a book to a chain
static func _lectern(k: Kit) -> String:
	if k.has_part("dee_lectern"):
		return "dee_lectern"
	var p := k.part("dee_lectern", 0.0)
	var l := 1.02
	var end := PackedVector2Array([V(0.37, 0.0), V(0.37, 0.10), V(0.13, 0.17), V(0.11, 0.30), V(0.11, 0.74), V(0.36, 0.96), V(0.385, 1.03), V(0.04, 1.47), V(-0.04, 1.47), V(-0.385, 1.03), V(-0.36, 0.96), V(-0.11, 0.74), V(-0.11, 0.30), V(-0.13, 0.17), V(-0.37, 0.10), V(-0.37, 0.0)])
	for e: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(e * (l - 0.03), 0, 0)))
		P.slab(p, "m.dee_oak", end, -0.03, 0.03)
		p.pop()
	for e: float in [-1.0, 1.0]:
		p.push(slope_xf(e))
		_board(p, "m.dee_oak", -l + 0.06, 0.0, -0.028, l - 0.06, 0.275, 0.0)
		_board(p, "m.dee_oak", -l + 0.06, 0.279, -0.028, l - 0.06, 0.555, 0.0)
		p.bx("m.dee_oak", -l + 0.02, -0.028, -0.03, l - 0.02, 0.0, 0.032, 0.006)
		p.pop()
	_board(p, "m.dee_oak", -l + 0.05, 0.60, -0.12, l - 0.05, 0.63, 0.12)
	_board(p, "m.dee_oak", -l + 0.05, 0.16, -0.05, l - 0.05, 0.26, 0.05)
	for x: float in [-0.94, 0.0, 0.94]:
		p.bx("m.iron", x - 0.010, 1.46, -0.010, x + 0.010, 1.60, 0.010, 0.0, "b")
	p.tube("m.brass", PackedVector3Array([Vector3(-l, 1.575, 0), Vector3(l, 1.575, 0)]), 0.0085, 8, true)
	for e: float in [-1.0, 1.0]:
		p.ball("m.brass", Vector3(e * (l + 0.008), 1.575, 0), 0.017, 8)
	p.sol_box(-l, 0.0, -0.37, l, 1.10, 0.37)
	p.sol_box(-l, 1.10, -0.18, l, 1.5, 0.18)
	return "dee_lectern"


## the frame of a lectern's leaf (e 1: the one that faces +z): its foot's middle, x along it, y up it, z out of it
static func slope_xf(e: float) -> Transform3D:
	var up := Vector3(0, 0.44, -0.345 * e).normalized()
	var n := Vector3(0, 0.345, 0.44 * e).normalized()
	return Transform3D(Basis(Vector3(e, 0, 0), up, n), Vector3(0, 1.045, 0.385 * e))


static func _third(k: Kit) -> void:
	var a := baz(3)
	var RN := RandomNumberGenerator.new()
	RN.seed = 340
	var rows: Array = []
	for q: Array in [[9.75, 1.80], [11.55, 1.95]]:
		for e: float in [-1.0, 1.0]:
			rows.append([S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(e * float(q[1]), 0, -float(q[0]))), 2])
	for i in 4:
		rows.append([back(a + (i - 1.5) * 8.3, 0.52), 1])
	for j in rows.size():
		var xf: Transform3D = rows[j][0]
		k.put(_lectern(k), xf)
		for e: float in ([1.0, -1.0] if int(rows[j][1]) == 2 else [1.0]):
			var n := 3
			for i in n:
				if RN.randf() < 0.10 and j != 0:
					continue
				var x := (i - 1) * 0.62 + RN.randf_range(-0.05, 0.05)
				if j == 0 and i == 1:
					x = 0.0
				var leaf := xf * slope_xf(e) * Transform3D(Basis(Vector3.BACK, RN.randf_range(-0.05, 0.05)), Vector3(x, 0.006, 0.0))
				var mine := j == 0 and e > 0.0 and i == 1
				var open := RN.randf() < 0.20 or mine
				if open:
					k.put(P.open_book(k), leaf * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.16, 0.0)))
				else:
					k.put(_codex(k, 0.25, [0.34, 0.37, 0.31][RN.randi() % 3], [0.062, 0.078, 0.054][RN.randi() % 3], CALF[RN.randi() % 4]), leaf)
				k.push(leaf)
				_chain(k, _loop(Vector3(0.06, 0.335 if not open else 0.31, 0.035), Vector3(0.16 + RN.randf_range(-0.05, 0.05), 0.665, 0.02), 0.13 + 0.05 * RN.randf()), 0.25, RN.randf_range(0.4, 1.0))
				k.pop()


## a chain with more in it than it needs, on a slope: it lies out sideways
static func _loop(a: Vector3, b: Vector3, out: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 9:
		var t := j / 8.0
		p.append(a.lerp(b, t) + Vector3(out, -out * 0.9, 0.0) * 4.0 * t * (1.0 - t))
	return p


# ------------------------------------------------------------------ THE FOURTH: presses, and the chains hang down before them
const PRESS_W := 1.62

static func _press(k: Kit) -> String:
	if k.has_part("dee_press"):
		return "dee_press"
	var p := k.part("dee_press", 0.0)
	var w := PRESS_W * 0.5
	var d := 0.44
	for e: float in [-1.0, 1.0]:
		_board(p, "m.dee_oakd", minf(e * w, e * (w - 0.045)), 0.0, 0.0, maxf(e * w, e * (w - 0.045)), 2.42, d, "nb")
		p.bx("m.dee_oakd", minf(e * w, e * (w - 0.075)), 0.0, d, maxf(e * w, e * (w - 0.075)), 2.42, d + 0.022, 0.006, "nb")
	for y: float in [0.10, 0.56, 1.00, 1.46, 1.92]:
		_board(p, "m.dee_oakd", -w + 0.045, y - 0.034, 0.02, w - 0.045, y, d, "n")
	p.bx("m.dee_oakd", -w, 0.0, 0.02, w, 0.07, d - 0.02, 0.0, "nb")
	p.bx("m.dee_oakd", -w - 0.05, 2.42, 0.0, w + 0.05, 2.50, d + 0.075, 0.014, "n")
	p.bx("m.dee_oakd", -w - 0.02, 2.36, 0.0, w + 0.02, 2.42, d + 0.040, 0.008, "n")
	var crest := PackedVector2Array([V(-w, 2.50)])
	for j in 13:
		var t := -1.0 + j / 6.0
		crest.append(V(t * w * 0.94, 2.52 + 0.24 * (1.0 - t * t)))
	crest.append(V(w, 2.50))
	P.slab(p, "m.dee_oakd", crest, d - 0.05, d + 0.01)
	for q: Array in [[2.38, 1.00], [0.98, 0.10]]:
		var y1 := float(q[0])
		var y0 := float(q[1])
		M.q4(p, "m.dee_edges", [Vector3(-w + 0.045, y0, d - 0.055), Vector3(w - 0.045, y0, d - 0.055), Vector3(w - 0.045, y1, d - 0.055), Vector3(-w + 0.045, y1, d - 0.055)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(0, y1 - y0), V(2.0 * w - 0.09, y1 - y0), V(2.0 * w - 0.09, 0), V(0, 0)])
	# the desk that is part of it
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 1.0, d + 0.01)))
	_board(p, "m.dee_oakd", -w + 0.01, -0.03, 0.0, w - 0.01, 0.0, 0.40)
	p.bx("m.dee_oakd", -w + 0.01, -0.03, 0.40, w - 0.01, 0.022, 0.422, 0.004)
	p.pop()
	for x: float in [-0.62, 0.62]:
		p.face("m.dee_oakd", PackedVector3Array([Vector3(x + 0.02, 0.96, d), Vector3(x + 0.02, 0.60, d), Vector3(x + 0.02, 0.885, d + 0.36)]), Vector3.RIGHT)
		p.face("m.dee_oakd", PackedVector3Array([Vector3(x - 0.02, 0.96, d), Vector3(x - 0.02, 0.60, d), Vector3(x - 0.02, 0.885, d + 0.36)]), Vector3.LEFT)
		p.quad("m.dee_oakd", Vector3(x - 0.02, 0.60, d), Vector3(x + 0.02, 0.60, d), Vector3(x + 0.02, 0.885, d + 0.36), Vector3(x - 0.02, 0.885, d + 0.36), Vector3(0, -0.8, 0.6))
	for y: float in [1.435, 1.895, 2.355]:
		p.tube("m.brass", PackedVector3Array([Vector3(-w, y, d + 0.038), Vector3(w, y, d + 0.038)]), 0.0075, 7, true)
	p.bx("m.iron", w - 0.07, 1.30, d + 0.022, w - 0.005, 2.40, d + 0.030, 0.0, "n")      # the plate that locks all three
	p.sol_box(-w, 0.0, 0.0, w, 2.5, d + 0.06)
	p.sol_box(-w, 0.8, d, w, 1.02, d + 0.42)
	return "dee_press"


## what hangs from one rod (part): twenty chains, and each goes up behind to its book
static func _hang(k: Kit, j: int) -> String:
	var nm := "dee_hang%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 46.0)
	var RN := RandomNumberGenerator.new()
	RN.seed = 90 + j
	for i in 19:
		var x := -0.70 + 0.0775 * i + RN.randf_range(-0.018, 0.018)
		if RN.randf() < 0.08:
			continue
		var l := RN.randf_range(0.17, 0.33)
		var way := PackedVector3Array()
		for q in 9:
			var t := q / 8.0
			var dn := 4.0 * t * (1.0 - t)
			way.append(Vector3(x + 0.045 * t, lerpf(0.0, -0.10, t) - l * dn, lerpf(0.0, -0.075, t) + 0.018 * dn))
		_chain(p, way, RN.randf_range(0.2, 1.0) if RN.randf() < 0.45 else 0.1, 0.0, 0.017)
	return nm


static func _fourth(k: Kit) -> void:
	var a := baz(4)
	var xs: Array = []
	for i in 5:
		xs.append(back(a + (i - 2.0) * 6.75, 0.10))
	for e: float in [-1.0, 1.0]:
		for i in 2:
			xs.append(side(4, e, 9.72 + 1.72 * i))
	for i in xs.size():
		k.put(_press(k), xs[i])
		for j in 3:
			k.put(_hang(k, (i * 2 + j) % 5), (xs[i] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, [1.435, 1.895, 2.355][j], 0.478)))
	k.push(back(a, 0.10) * Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 1.0, 0.45)))
	k.put(P.open_book(k), k.at(Vector3(0.02, 0.002, 0.20)))
	_chain(k, PackedVector3Array([Vector3(0.20, 0.03, 0.08), Vector3(0.33, 0.012, 0.10), Vector3(0.40, 0.012, 0.03), Vector3(0.38, 0.10, -0.01), Vector3(0.36, 0.30, -0.02), Vector3(0.35, 0.43, 0.04)]), 1.0, 0.5, 0.020)
	k.pop()
	k.put(P.bench(k, 1.9, "m.dee_oakd", 0.38), S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11.0)))
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11.0)))
	k.sol_box(-0.95, 0.0, -0.19, 0.95, 0.45, 0.19)
	k.pop()


# ------------------------------------------------------------------ THE FIFTH: a dovecote
static func _fifth(k: Kit) -> void:
	var a := baz(5)
	var r := 15.46
	var run := M.Bow.new(V(0, 0), r, a - 18.72, a + 18.72, true, 2.5)
	var ops: Array = []
	for j in 7:
		for i in 23:
			ops.append({"az": a + (i - 11) * 1.60, "y": 0.62 + 0.44 * j, "w": 0.29, "h": 0.31, "rise": 0.26, "n": 6, "shut": true, "fill": "m.black", "fill_d": 0.40, "deep": 0.40})
	M.wall(k, "m.dee_5", run, 0.46, 0.0, 3.86, ops, {"cap": "m.dee_5"})
	for j in 7:      # (a ledge to every row: it was built by somebody who knew what one is for)
		P.mould(k, "m.dee_5", run, 0.62 + 0.44 * j - 0.075, PackedVector2Array([V(0.0, 0.0), V(0.045, 0.02), V(0.07, 0.045), V(0.07, 0.068), V(0.0, 0.072)]))
	P.mould(k, "m.dee_5", run, 3.70, P.cornice(0.16, 0.12))
	for key: String in ["c.saff", "c.maro", "c.wool", "c.grey", "c.dee_moss"]:
		var p := k.part("dee_roll_" + key, 30.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([V(0.086, -0.32), V(0.090, -0.02), V(0.074, 0.0), V(0.030, 0.004), V(0.026, -0.006), V(0.0, -0.006)]), 14)
		p.lathe("m.dee_oak", PackedVector2Array([V(0.017, -0.02), V(0.017, 0.030), V(0.024, 0.034), V(0.022, 0.046), V(0.0, 0.049)]), 10)
		p.pop()
		p.quad("c.white", Vector3(-0.016, -0.115, 0.018), Vector3(0.016, -0.115, 0.018), Vector3(0.014, -0.010, 0.040), Vector3(-0.014, -0.010, 0.040), Vector3(0, 0.2, 1))
	var RN := RandomNumberGenerator.new()
	RN.seed = 505
	var keys := ["c.saff", "c.maro", "c.maro", "c.wool", "c.saff", "c.grey", "c.dee_moss", "c.wool"]
	for j in 7:
		for i in 23:
			if RN.randf() < 0.09 or j == 2 and i == 11:
				continue
			k.put("dee_roll_" + str(keys[RN.randi() % keys.size()]), back(a + (i - 11) * 1.60 + RN.randf_range(-0.05, 0.05), R - r - 0.05, 0.62 + 0.44 * j + 0.094))


	k.put("dee_roll_c.saff", back(a, R - r + 0.17, 0.62 + 0.88 + 0.094))      # (one is half out)
	# a low table with a roller at either end, and what is being read on it
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -10.7)))
	k.quad("c.dee_mat", Vector3(-1.45, 0.006, 1.05), Vector3(1.45, 0.006, 1.05), Vector3(1.45, 0.006, -1.05), Vector3(-1.45, 0.006, -1.05), Vector3.UP)
	k.put(P.low_table(k, 1.70, 0.58, 0.36, "m.dee_oak"), Transform3D.IDENTITY)
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(e * 0.72, 0.420, -0.26)))
		k.lathe("m.dee_oak", PackedVector2Array([V(0.0, -0.045), V(0.018, -0.040), V(0.018, 0.0), V(0.034, 0.004), V(0.034, 0.516), V(0.018, 0.520), V(0.018, 0.560), V(0.0, 0.565)]), 14)
		k.lathe("c.white", PackedVector2Array([V(0.034, 0.03), V(0.046 if e < 0.0 else 0.058, 0.035), V(0.046 if e < 0.0 else 0.058, 0.485), V(0.034, 0.49)]), 16)
		k.pop()
		for q: float in [-0.27, 0.27]:
			k.bx("m.dee_oak", e * 0.72 - 0.045, 0.36, q - 0.016, e * 0.72 + 0.045, 0.462, q + 0.016, 0.008, "b")
	k.quad("page.f", Vector3(-0.66, 0.366, 0.21), Vector3(0.0, 0.363, 0.21), Vector3(0.0, 0.363, -0.21), Vector3(-0.66, 0.366, -0.21), Vector3.UP)
	k.panel("page.f", Vector3(-0.66, 0.368, 0.21), Vector3(0.0, 0.3655, 0.21), Vector3(0.0, 0.3655, -0.21), Vector3(-0.66, 0.368, -0.21), Vector3.UP)
	k.panel("page.d", Vector3(0.0, 0.3655, 0.21), Vector3(0.66, 0.368, 0.21), Vector3(0.66, 0.368, -0.21), Vector3(0.0, 0.3655, -0.21), Vector3.UP)
	k.put(P.cushion(k, "c.wool", false), k.at(Vector3(-0.42, 0.006, 0.72), 0.05))
	k.put(P.cushion(k, "c.dee_moss", false), k.at(Vector3(0.46, 0.006, 0.74), -0.12))
	k.sol_box(-0.86, 0.0, -0.30, 0.86, 0.46, 0.30)
	k.pop()


# ------------------------------------------------------------------ THE SIXTH: a picture that is there as long as every book is
const PIC_W := 8.64
const PIC_H := 2.88

static func _sixth(k: Kit, z: Variant) -> void:
	var a := baz(6)
	var each := PIC_W / 6.0
	var r := 15.52
	for i in 6:
		k.push(back(a + (i - 2.5) * rad_to_deg(each / r), R - r))
		var x := each * 0.5
		for j in 9:
			_board(k, "m.dee_oak", -x, 0.34 + 0.36 * j - 0.030, -0.38, x, 0.34 + 0.36 * j, 0.0, "nwe")
		M.q4(k, "m.dee_pic", [Vector3(-x, 0.34, -0.048), Vector3(x, 0.34, -0.048), Vector3(x, 0.34 + PIC_H, -0.048), Vector3(-x, 0.34 + PIC_H, -0.048)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(each * i, PIC_H), V(each * (i + 1), PIC_H), V(each * (i + 1), 0), V(each * i, 0)])
		k.bx("m.dee_oak", -x, 0.0, -0.38, x, 0.32, -0.006, 0.0, "nweb")
		k.bx("m.dee_oak", -x + 0.10, 0.075, -0.006, x - 0.10, 0.25, 0.012, 0.010, "n")
		k.bx("m.dee_oak", -x, 3.21, -0.38, x, 3.36, 0.020, 0.0, "nwe")
		k.bx("m.giltm", -x, 3.235, 0.018, x, 3.250, 0.026, 0.0, "nwe")
		k.bx("m.dee_oak", -x - 0.01, 3.36, -0.38, x + 0.01, 3.43, 0.090, 0.012, "nwe")
		k.sol_box(-x, 0.0, -0.4, x, 3.4, 0.03)
		k.pop()
		for e: float in ([-1.0, 1.0] if i == 0 or i == 5 else []):
			if e < 0.0 and i == 0 or e > 0.0 and i == 5:
				k.push(back(a + (i - 2.5) * rad_to_deg(each / r), R - r))
				k.bx("m.dee_oak", minf(e * x, e * (x + 0.09)), 0.0, -0.40, maxf(e * x, e * (x + 0.09)), 3.43, 0.05, 0.010, "nb")
				k.pop()
	# it has a lamp to itself: a trough of brass on two arms, white inside, and five glasses in it
	k.push(back(a, 1.60, 3.30))
	var tr := PackedVector2Array()
	for j in 9:
		var t := -1.0 + j / 4.0
		tr.append(V(0.115 * t, 0.085 * (1.0 - t * t)))
	for j in 8:
		var y0 := tr[j]
		var y1 := tr[j + 1]
		var nn := Vector3(0, y1.x - y0.x, -(y1.y - y0.y)).normalized()
		M.q4(k, "m.brass", [Vector3(-1.5, y0.y, y0.x), Vector3(1.5, y0.y, y0.x), Vector3(1.5, y1.y, y1.x), Vector3(-1.5, y1.y, y1.x)], [nn, nn, nn, nn], [V(0, j * 0.03), V(3.0, j * 0.03), V(3.0, j * 0.03 + 0.03), V(0, j * 0.03 + 0.03)])
		M.q4(k, "m.mold", [Vector3(-1.5, y0.y - 0.004, y0.x), Vector3(1.5, y0.y - 0.004, y0.x), Vector3(1.5, y1.y - 0.004, y1.x), Vector3(-1.5, y1.y - 0.004, y1.x)], [-nn, -nn, -nn, -nn], [V(0, j * 0.03), V(3.0, j * 0.03), V(3.0, j * 0.03 + 0.03), V(0, j * 0.03 + 0.03)])
	for e: float in [-1.5, 1.5]:
		k.push(k.at(Vector3(e, 0, 0)) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
		P.slab(k, "m.brass", tr, -0.004, 0.004)
		k.pop()
	for e: float in [-0.95, 0.95]:
		k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(e, 0.13, -1.12), Vector3(e, 0.17, -0.40), Vector3(e, 0.085, 0.0)]), 0.12, 4), 0.010, 7)
	for i in 5:
		k.push(k.at(Vector3(-1.2 + 0.6 * i, 0, 0)))
		k.lathe("g.oil", PackedVector2Array([V(0.0, -0.030), V(0.020, -0.022), V(0.028, 0.004), V(0.020, 0.034), V(0.008, 0.055)]), 10)
		k.pop()
	k.pop()
	# a table to look at it from
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -10.8)))
	k.put(P.table(k, 2.1, 0.86, {"key": "m.dee_oak"}), Transform3D.IDENTITY)
	k.sol_box(-1.05, 0.0, -0.43, 1.05, 0.76, 0.43)
	k.put(P.open_book(k), k.at(Vector3(0.45, 0.762, 0.12), 0.06))
	for q: Array in [[0.45, 0.86, 0.05, 2], [-0.52, 0.93, -0.20, 1]]:
		k.put(P.chair(k, "m.dee_oak", ""), k.at(Vector3(q[0], 0, q[1]), PI + float(q[2])))
		k.sol_cyl(k.at(Vector3(q[0], 0, q[1])).origin, 0.22, 0.90)
	for j in 3:
		k.put(_codex(k, 0.22, 0.30, 0.055, ["m.dee_calf", "m.dee_vell", "m.dee_calfr"][j]), k.at(Vector3(-0.62 + 0.02 * j, 0.762 + 0.063 * j, 0.10), 0.4 - 0.25 * j) * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0, 0)))
	k.pop()
	for e: float in [-1.0, 1.0]:
		k.put(P.bench(k, 2.0, "m.dee_oak", 0.36), side(6, e, 10.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.24)))
		k.push(side(6, e, 10.5))
		k.sol_box(-1.0, 0.0, 0.0, 1.0, 0.45, 0.44)
		k.pop()
	# whoever puts one back looks here first: the picture as it was painted, on one board
	k.push(side(6, 1.0, 10.5, 1.72))
	k.bx("m.dee_oak", -1.20, -0.45, 0.0, 1.20, 0.45, 0.022, 0.0, "n")
	for q: Array in [[-1.24, -0.49, 1.24, -0.42], [-1.24, 0.42, 1.24, 0.49], [-1.24, -0.42, -1.17, 0.42], [1.17, -0.42, 1.24, 0.42]]:
		k.bx("m.dee_oakd", q[0], q[1], 0.0, q[2], q[3], 0.050, 0.010, "n")
	P.pic(k, "m.mural", Vector3(-1.17, -0.39, 0.024), Vector3(1.17, -0.39, 0.024), Vector3(1.17, 0.39, 0.024), Vector3(-1.17, 0.39, 0.024), Vector3.BACK)
	k.pop()
	var from := back(a, 1.60, 3.24)
	var to := back(a, 0.45, 1.55)
	z.area(from.origin, to.origin - from.origin, 3.4, 0.2, WARM, 9.0, 7.5, {"att": 1.0, "spec": 0.4, "name": "Trough"})


# ------------------------------------------------------------------ THE SEVENTH: calf, behind brass, under lock
static func _seventh(k: Kit) -> void:
	var a := baz(7)
	if not k.has_part("dee_glazed"):
		var p := k.part("dee_glazed", 0.0)
		var w := 0.885
		var d := 0.44
		p.bx("m.dee_maho", -w - 0.03, 0.0, 0.0, w + 0.03, 0.16, d + 0.05, 0.012, "nb")
		p.bx("m.dee_maho", -w, 0.16, 0.0, w, 0.86, d + 0.02, 0.0, "nbwe")
		for e: float in [-1.0, 1.0]:      # its foot: two panels, and a drawer over each
			p.bx("m.dee_maho", minf(e * 0.06, e * (w - 0.10)), 0.22, d + 0.02, maxf(e * 0.06, e * (w - 0.10)), 0.60, d + 0.035, 0.012, "n")
			p.bx("m.dee_maho", minf(e * 0.06, e * (w - 0.10)), 0.65, d + 0.02, maxf(e * 0.06, e * (w - 0.10)), 0.81, d + 0.035, 0.010, "n")
			p.lathe_z("m.brass", Vector3(e * 0.43, 0.73, d + 0.035), 0.016, 0.022, 10)
		p.bx("m.dee_maho", -w - 0.02, 0.86, 0.0, w + 0.02, 0.92, d + 0.07, 0.012, "n")
		for e: float in [-1.0, 1.0]:
			p.bx("m.dee_maho", minf(e * w, e * (w - 0.10)), 0.92, 0.0, maxf(e * w, e * (w - 0.10)), 2.86, d - 0.02, 0.006, "nbt")
			for q in 3:
				p.bx("m.dee_maho", e * (w - 0.05) - 0.028 + 0.022 * q, 0.99, d - 0.02, e * (w - 0.05) - 0.016 + 0.022 * q, 2.78, d - 0.008, 0.003, "n")
		for j in 5:
			_board(p, "m.dee_maho", -w + 0.10, 0.94 + 0.38 * j - 0.022, 0.02, w - 0.10, 0.94 + 0.38 * j, d - 0.09, "nwe")
		M.q4(p, "m.dee_sets", [Vector3(-w + 0.10, 0.94, d - 0.13), Vector3(w - 0.10, 0.94, d - 0.13), Vector3(w - 0.10, 2.84, d - 0.13), Vector3(-w + 0.10, 2.84, d - 0.13)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(0, 1.90), V(2.0 * w - 0.20, 1.90), V(2.0 * w - 0.20, 0), V(0, 0)])
		for e: float in [-1.0, 1.0]:      # two doors of brass wire
			var x0 := minf(e * 0.004, e * (w - 0.102))
			var x1 := maxf(e * 0.004, e * (w - 0.102))
			for q: Array in [[x0, 0.935, x0 + 0.058, 2.85], [x1 - 0.058, 0.935, x1, 2.85]]:
				p.bx("m.dee_maho", q[0], q[1], d - 0.055, q[2], q[3], d - 0.022, 0.005)
			for q: Array in [[0.935, 1.00], [1.86, 1.90], [2.78, 2.85]]:
				p.bx("m.dee_maho", x0 + 0.058, q[0], d - 0.055, x1 - 0.058, q[1], d - 0.022, 0.005, "we")
			p.quad("x.netb", Vector3(x0 + 0.05, 0.99, d - 0.040), Vector3(x1 - 0.05, 0.99, d - 0.040), Vector3(x1 - 0.05, 2.80, d - 0.040), Vector3(x0 + 0.05, 2.80, d - 0.040), Vector3.BACK)
		p.bx("m.brass", 0.012, 1.60, d - 0.022, 0.050, 1.72, d - 0.017, 0.002, "n")      # the lock
		p.lathe_z("m.black", Vector3(0.031, 1.675, d - 0.018), 0.0052, 0.002, 8)
		p.bx("m.black", 0.0285, 1.648, d - 0.018, 0.0335, 1.675, d - 0.0162, 0.0, "n")
		p.bx("m.dee_maho", -w - 0.02, 2.86, 0.0, w + 0.02, 2.95, d + 0.01, 0.008, "n")
		p.bx("m.brassl", -w - 0.02, 2.952, d - 0.10, w + 0.02, 2.964, d + 0.022, 0.0, "n")
		p.bx("m.dee_maho", -w - 0.06, 2.964, 0.0, w + 0.06, 3.05, d + 0.10, 0.022, "n")
		p.sol_box(-w, 0.0, 0.0, w, 3.0, d + 0.05)
	for i in 5:
		k.put("dee_glazed", back(a + (i - 2.0) * 6.72, 0.10))
	# the lock that has no key: somebody has seen to it with wax
	k.push(back(a + 6.72, 0.10))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.031, 1.662, 0.424)))
	k.lathe("m.dee_wax", PackedVector2Array([V(0.021, 0.0), V(0.020, 0.005), V(0.014, 0.0065), V(0.012, 0.0045), V(0.0, 0.0045)]), 14)
	k.pop()
	k.pop()
	# a rail over their heads, and steps on wheels that hang from it
	var rail := PackedVector3Array()
	for j in 15:
		rail.append(back(a - 16.6 + 33.2 * j / 14.0, 0.66, 2.70).origin)
	k.tube("m.brass", rail, 0.014, 8, true)
	for i in 6:
		var x := back(a - 16.6 + 33.2 * i / 5.0, 0.60, 2.70)
		k.push(x)
		k.tube("m.brass", PackedVector3Array([Vector3(0, 0.0, -0.10), Vector3(0, 0, 0.06)]), 0.007, 6)
		k.pop()
	k.push(back(a - 11.6, 0.0))
	for e: float in [-0.21, 0.21]:
		k.tube("m.dee_maho", PackedVector3Array([Vector3(e, 0.06, 1.38), Vector3(e, 2.86, 0.70)]), 0.021, 8, true)
		k.lathe_z("m.brass", Vector3(e, 0.045, 1.37), 0.045, 0.018, 14, true)
		k.tube("m.brass", PackedVector3Array([Vector3(e, 2.78, 0.72), Vector3(e, 2.80, 0.66), Vector3(e, 2.72, 0.63)]), 0.007, 6)
	for j in 9:
		var t := (j + 0.7) / 9.6
		var c := Vector3(0, 0.06, 1.38).lerp(Vector3(0, 2.86, 0.70), t)
		k.bx("m.dee_maho", -0.20, c.y - 0.012, c.z - 0.055, 0.20, c.y + 0.012, c.z + 0.055, 0.004)
	k.sol_box(-0.24, 0.0, 0.70, 0.24, 2.0, 1.42)
	k.pop()
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -10.4)))
	k.put(P.table(k, 1.7, 0.86, {"key": "m.dee_maho", "top": "m.dee_maho"}), Transform3D.IDENTITY)
	k.bx("m.dee_green", -0.72, 0.760, -0.33, 0.72, 0.7635, 0.33, 0.0, "b")
	k.put(P.open_book(k), k.at(Vector3(0.0, 0.7645, 0.08), 0.0))
	k.sol_box(-0.85, 0.0, -0.43, 0.85, 0.78, 0.43)
	k.put(P.chair(k, "m.dee_maho", "m.dee_green"), k.at(Vector3(0.05, 0, 0.88), PI - 0.12))
	k.sol_cyl(k.at(Vector3(0.05, 0, 0.88)).origin, 0.22, 0.90)
	k.lathe_at("m.brassd", V(0.52, -0.16), PackedVector2Array([V(0.0, 0.764), V(0.045, 0.764), V(0.048, 0.775), V(0.030, 0.800), V(0.034, 0.815), V(0.0, 0.817)]), 14)
	k.pop()
	for e: float in [-1.0, 1.0]:      # wainscot on either side
		var p0 := side(7, e, PR + 0.46).origin
		var p1 := side(7, e, 12.62).origin
		var mid := S.pol(12.0, a)
		var run := M.Flat.new(V(p0.x, p0.z), V(p1.x, p1.z), V(mid.x, mid.z))
		P.strip(k, "m.dee_maho", run, 0.0, 1.10, 0.030)
		P.mould(k, "m.dee_maho", run, 1.08, P.rail(0.09, 0.075))
		P.mould(k, "m.dee_maho", run, 0.0, P.skirting(0.20, 0.055))
		for i in 5:
			k.push(side(7, e, PR + 0.46 + (12.62 - PR - 0.46) * (i + 0.5) / 5.0))
			k.bx("m.dee_maho", -0.31, 0.30, 0.02, 0.31, 0.98, 0.048, 0.014, "n")
			k.pop()


# ------------------------------------------------------------------ THE EIGHTH: steel that rolls
const RANGES := 9
const RANGE_W := 0.80                  # a case, and the boards of two faces
const AISLE := 0.98
const RANGE_Z := -14.36                # their ends, seen from the bay
const RANGE_L := 1.56

static func _eighth(k: Kit, z: Variant) -> void:
	k.push(Transform3D.IDENTITY)
	for q in 3:      # the rails they run on
		k.bx("m.iron", -4.62, 0.0, RANGE_Z - 0.20 - 0.58 * q, 4.62, 0.010, RANGE_Z - 0.15 - 0.58 * q, 0.0, "b")
	k.pop()
	k.push(k.at(Vector3(-2.35, 0, -11.7), 0.0))
	k.bx("m.dee_steel", -0.80, 0.735, -0.40, 0.80, 0.765, 0.40, 0.006)
	k.bx("m.dee_steeld", -0.76, 0.66, -0.36, 0.76, 0.735, 0.36, 0.0, "t")
	for e: Array in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
		k.tube("m.dee_steeld", PackedVector3Array([Vector3(e[0] * 0.72, 0.0, e[1] * 0.32), Vector3(e[0] * 0.72, 0.70, e[1] * 0.32)]), 0.020, 8, true)
	_letters(k)
	k.sol_box(-0.80, 0.0, -0.40, 0.80, 0.78, 0.40)
	k.put(P.chair(k, "m.dee_steeld", "c.grey"), k.at(Vector3(0.05, 0, 0.86), PI + 0.10))
	k.sol_cyl(k.at(Vector3(0.05, 0, 0.86)).origin, 0.22, 0.90)
	for j in 2:      # (two of the years, down for somebody)
		k.bx("m.dee_linen", -0.66 + 0.02 * j, 0.766 + 0.052 * j, -0.24, -0.42 + 0.02 * j, 0.816 + 0.052 * j, 0.09, 0.004, "b")
		k.bx("m.parch", -0.655 + 0.02 * j, 0.771 + 0.052 * j, -0.245, -0.415 + 0.02 * j, 0.811 + 0.052 * j, 0.085, 0.0, "b")
	k.pop()
	var movers: Array = []
	for i in RANGES:
		var p := Kit.new()
		_range(p, i)
		movers.append(z.mover("Range%d" % i, p, Transform3D(Basis.IDENTITY, Vector3(range_x(i, 5), 0, RANGE_Z)), true))
	var host: Node = z.host
	var at := {"open": 5, "x": []}
	for i in RANGES:
		(at["x"] as Array).append(range_x(i, 5))
	var turns: Array = []
	for i in range(1, RANGES):
		turns.append(z.use(Vector3(range_x(i, 5), 1.22, RANGE_Z + 0.10), "Turn the wheel", func(_c: Dictionary) -> bool:
			at["open"] = i
			host.call("sound", "wheel", (z.transform as Transform3D) * Vector3(range_x(i, i), 1.2, RANGE_Z), 0.7)
			return true, {"id": "wheel%d" % i, "reach": 1.45, "name": "A wheel with eight spokes", "sub": "It moves a ton with one hand", "shapes": [movers[i]],
			"when": func() -> bool: return int(at["open"]) != i and not _within(z)}))
	z.tick(func(dt: float) -> void:
		var xs: Array = at["x"]
		for i in RANGES:
			var to := range_x(i, int(at["open"]))
			var was: float = xs[i]
			if absf(was - to) < 0.0005:
				continue
			var now := move_toward(was, to, dt * 0.55)
			xs[i] = now
			(movers[i] as Node3D).position.x = now
			if i > 0:
				(turns[i - 1] as Dictionary)["p"] = Vector3(now, 1.22, RANGE_Z + 0.10))


## what is out on the steel table: a tray with eleven letters in it, one of them open; and the summer party's folder, with a rope lying on it
static func _letters(k: Kit) -> void:
	k.push(k.at(Vector3(0.02, 0.766, -0.02), 0.05))
	for q: Array in [[-0.17, -0.15, 0.17, -0.146], [-0.17, 0.146, 0.17, 0.15], [-0.17, -0.146, -0.166, 0.146], [0.166, -0.146, 0.17, 0.146]]:
		k.bx("m.dee_steeld", q[0], 0.0, q[1], q[2], 0.034, q[3], 0.0, "b")
	k.bx("m.dee_steeld", -0.166, 0.0, -0.146, 0.166, 0.003, 0.146, 0.0, "b")
	for i in 10:      # (they have been read so often that they do not lie flat)
		k.push(Transform3D(Basis(Vector3.UP, 0.05 * sin(i * 2.7)) * Basis(Vector3.RIGHT, 1.02), Vector3(-0.004 + 0.007 * sin(i * 4.1), 0.022, -0.108 + 0.0165 * i)))
		k.bx("m.dee_vell" if i % 4 == 1 else "m.parch", -0.112, -0.0022, -0.058, 0.112, 0.0022, 0.058, 0.0012)
		k.pop()
	k.push(k.at(Vector3(0.03, 0.036, 0.085), -0.10))
	for q: Array in [[-0.098, 0.0, 0.006], [0.0, 0.098, -0.006]]:      # (the last, unfolded: it keeps the fold)
		M.q4(k, "m.parch", [Vector3(-0.125, 0.004 + absf(q[2]) * 0.6, float(q[0])), Vector3(0.125, 0.004 + absf(q[2]) * 0.6, float(q[0])), Vector3(0.125, 0.004 + absf(q[2]) * 0.6, float(q[1])), Vector3(-0.125, 0.004 + absf(q[2]) * 0.6, float(q[1]))],
			[Vector3(0, 1, q[2]).normalized(), Vector3(0, 1, q[2]).normalized(), Vector3(0, 1, q[2]).normalized(), Vector3(0, 1, q[2]).normalized()], [V(0, q[0]), V(0.25, q[0]), V(0.25, q[1]), V(0, q[1])])
	k.panel("page.h", Vector3(-0.105, 0.0084, 0.088), Vector3(0.105, 0.0084, 0.088), Vector3(0.105, 0.0084, -0.088), Vector3(-0.105, 0.0084, -0.088), Vector3.UP)
	k.pop()
	k.pop()
	k.push(k.at(Vector3(0.56, 0.766, 0.02), -0.12))
	k.bx("m.dee_linen", -0.135, 0.0, -0.18, 0.135, 0.022, 0.18, 0.004, "b")
	k.bx("m.parch", -0.128, 0.004, -0.183, 0.138, 0.018, 0.184, 0.0, "b")
	var pts := PackedVector3Array()
	for j in 145:      # (a longer one has been asked for)
		var a := TAU * j / 36.0
		var g := 0.098 + 0.012 * sin(j * 0.14)
		pts.append(Vector3(cos(a) * g, 0.031 + 0.0150 * (j / 36.0) + 0.003 * sin(a * 3.0), sin(a) * g * 1.12))
	pts.append(Vector3(0.128, 0.050, 0.03))
	pts.append(Vector3(0.158, 0.028, 0.07))
	pts.append(Vector3(0.176, 0.010, 0.13))
	k.tube("c.dee_rope", pts, 0.0088, 7, true)
	k.pop()


## where a case stands when the way is open before the i-th
static func range_x(i: int, open: int) -> float:
	var x := (i - (RANGES - 1) * 0.5) * RANGE_W
	return x + (AISLE * 0.5 if i >= open else -AISLE * 0.5)


## is whoever is here between two of them
static func _within(z: Variant) -> bool:
	var p: Vector3 = (z.transform as Transform3D).affine_inverse() * (z.host.call("eye_feet") as Vector3)
	return absf(p.x) < 4.8 and p.z < RANGE_Z + 0.20 and p.z > RANGE_Z - 2.2 and absf(p.y) < 1.0


## one of them: x across it, its end at z 0, going back
static func _range(p: Kit, i: int) -> void:
	var w := RANGE_W * 0.5 - 0.006
	var h := 2.34
	p.bx("m.dee_steel", -w, 0.10, -0.022, w, h, 0.0, 0.006)
	p.bx("m.dee_steel", -w, 0.10, -RANGE_L, w, h, -RANGE_L + 0.022, 0.006)
	p.bx("m.dee_steel", -w, h - 0.03, -RANGE_L, w, h + 0.03, 0.012, 0.006)
	p.bx("m.dee_steeld", -w + 0.03, 0.02, -RANGE_L + 0.03, w - 0.03, 0.10, -0.03, 0.0, "t")
	_board(p, "m.dee_steel", -0.012, 0.10, -RANGE_L, 0.012, h, -0.02, "tb")
	for j in 6:
		var y := 0.115 + 0.37 * j
		p.bx("m.dee_steel", -w + 0.004, y - 0.018, -RANGE_L + 0.02, w - 0.004, y, -0.02, 0.0, "ns")
	for e: float in [-1.0, 1.0]:      # what stands in them: a hundred years to a face, twenty-five to a shelf, and over and under them nothing yet
		var n := Vector3(e, 0, 0)
		var x := e * (w - 0.030)
		var y0 := 0.115 + 0.37
		var y1 := 0.115 + 0.37 * 5
		var key := "m.dee_years" if i == 4 and e > 0.0 else "m.dee_boxes"
		var u0 := 0.0 if e > 0.0 else RANGE_L - 0.04
		var u1 := RANGE_L - 0.04 - u0
		if key == "m.dee_boxes":
			y0 = 0.115
		M.q4(p, key, [Vector3(x, y0, -0.02), Vector3(x, y0, -RANGE_L + 0.02), Vector3(x, y1, -RANGE_L + 0.02), Vector3(x, y1, -0.02)], [n, n, n, n], [V(u0 + i * 3.7 * (0.0 if key == "m.dee_years" else 1.0), y1 - y0), V(u1 + i * 3.7 * (0.0 if key == "m.dee_years" else 1.0), y1 - y0), V(u1 + i * 3.7 * (0.0 if key == "m.dee_years" else 1.0), 0), V(u0 + i * 3.7 * (0.0 if key == "m.dee_years" else 1.0), 0)])
	# its end: a card in a frame, and the wheel
	p.bx("m.brass", -0.075, 1.66, 0.0, 0.075, 1.78, 0.006, 0.002, "n")
	p.bx("m.parch", -0.065, 1.67, 0.004, 0.065, 1.77, 0.0075, 0.0, "n")
	for q in 3:
		p.bx("m.black", -0.05, 1.685 + 0.026 * q, 0.0076, -0.05 + 0.03 + 0.02 * ((i * 3 + q) % 4), 1.692 + 0.026 * q, 0.0080, 0.0, "n")
	p.push(p.at(Vector3(0, 1.22, 0.075)))
	P.wheel(p, 0.205, {"key": "m.brass", "d": 0.022, "both": true, "glass": false, "lobes": false})
	p.pop()
	p.tube("m.dee_steeld", PackedVector3Array([Vector3(0, 1.22, -0.01), Vector3(0, 1.22, 0.10)]), 0.017, 10, true)
	p.push(p.at(Vector3(0.15, 1.31, 0.075)))
	p.tube("m.dee_oak", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 0.085)]), PackedFloat32Array([0.012, 0.016]), 8, true)
	p.pop()
	p.sol_box(-w, 0.0, -RANGE_L, w, h, 0.0)


# ------------------------------------------------------------------ THE NINTH: what there is from before
const LEAVES := 31
const LEAF_EACH := 0.30                # one is a hand and a bit across, and a hand's breadth from the next
const SHELF_Y := 1.07                  # the middle of the one shelf that is not empty, and how it lies
const SHELF_R := 15.25
const SLOPE := 0.52

static func _ninth(k: Kit, z: Variant) -> void:
	var a := baz(9)
	var r := 15.52
	# seventeen rows, and they go up as far as the horn does
	for j in 18:
		var y := 0.19 + 0.42 * j
		if j == 2:      # (that one is not level)
			continue
		var f := 18.72
		if y > WALL:
			var q := 1.0 - (y + 0.04 - WALL) / (crown(r) - WALL)
			if q < 0.02:
				break
			f = (20.0 - rad_to_deg(asin(FT / r))) * sqrt(q) + 0.3
		var n := maxi(4, ceili(f / 1.6))
		k.prism("m.dee_bare", S.sector(r, R + 0.02, a - f, a + f, n), y - 0.034, y, {"bot": true})
	for i in 9:
		var f := -18.6 + 4.65 * i
		var top := shell(r, clampf(f, -18.4, 18.4))
		k.push(back(a + f, 0.0))
		_board(k, "m.dee_bare", -0.018, 0.0, -0.02, 0.018, top, R - r + 0.004, "b")
		k.pop()
	k.lathe("m.dee_bare", PackedVector2Array([V(r + 0.04, 0.0), V(r + 0.04, 0.16)]), 24, deg_to_rad(a - 18.7 - 90.0), deg_to_rad(a + 18.7 - 90.0), true)
	Cat.block(k, r, R, a - 18.8, a + 18.8, 0.0, 4.0, 9.4)
	# the thirty-one
	if not k.has_part("dee_leaf"):
		for q in 3:
			var p := k.part(["dee_leaf", "dee_leaf1", "dee_leaf2"][q], 0.0)
			var rows: Array = []
			for j in 6:
				var row := PackedVector3Array()
				for i in 5:
					var u := i / 4.0 - 0.5
					var v := j / 5.0 - 0.5
					row.append(Vector3(u * 0.20, 0.003 + 0.030 * maxf(0.0, absf(u) * [1.4, 0.7, 1.9][q] - 0.45) + 0.022 * pow(absf(v) * 2.0, 3.0) * [0.4, 1.0, 0.2][q] + 0.006 * sin(u * 9.0 + v * 7.0 + q), v * 0.29))
				rows.append(row)
			P.cloth(p, "m.dee_leaf", rows)
	var lean := Transform3D(Basis(Vector3.RIGHT, SLOPE), Vector3(0, SHELF_Y, -SHELF_R))      # one board all along, laid as a reader lays a book
	var n9 := 24
	for j in n9:
		var f0 := a - 17.9 + 35.8 * j / n9
		var f1 := a - 17.9 + 35.8 * (j + 1) / n9
		for q: Array in [[0.0, -0.215, 0.0, 0.215, "t"], [-0.024, 0.215, 0.0, 0.215, "f"], [0.0, 0.215, 0.030, 0.215, "l"], [0.030, 0.215, 0.030, 0.200, "l"], [0.030, 0.200, 0.0, 0.200, "l"]]:
			var c: Array = []
			var ns: Array = []
			for g: Array in [[f0, 2, 3], [f1, 2, 3], [f1, 0, 1], [f0, 0, 1]]:
				var x := S.turn(g[0]) * lean
				c.append(x * Vector3(0, q[g[1]], q[g[2]]))
				ns.append(x.basis * (Vector3.UP if q[4] == "t" or q[0] == q[2] else (Vector3.FORWARD if float(q[2]) < float(q[0]) else Vector3.BACK)))
			M.q4(k, "m.dee_bare", c, ns, [V(float(q[3]), deg_to_rad(f0) * SHELF_R), V(float(q[3]), deg_to_rad(f1) * SHELF_R), V(float(q[1]) + float(q[0]) * 3.0, deg_to_rad(f1) * SHELF_R), V(float(q[1]) + float(q[0]) * 3.0, deg_to_rad(f0) * SHELF_R)])
	for i in 9:      # what it lies on
		k.push(S.turn(a - 17.4 + 4.35 * i) * lean)
		k.bx("m.dee_bare", -0.022, -0.075, -0.20, 0.022, -0.002, 0.17, 0.006, "t")
		k.pop()
		k.push(S.turn(a - 17.4 + 4.35 * i))
		k.bx("m.dee_bare", -0.022, 0.55, -SHELF_R - 0.24, 0.022, SHELF_Y + 0.05, -SHELF_R - 0.18, 0.004, "")
		k.pop()
	Cat.block(k, SHELF_R - 0.20, R, a - 18.4, a + 18.4, 0.55, 1.0, 9.2)
	for j in n9:      # (on a cloth that is as dark as they are not)
		var g0 := a - 17.5 + 35.0 * j / n9
		var g1 := a - 17.5 + 35.0 * (j + 1) / n9
		var x0 := S.turn(g0) * lean
		var x1 := S.turn(g1) * lean
		var ny := (x0.basis * Vector3.UP + x1.basis * Vector3.UP).normalized()
		M.q4(k, "c.dee_bed", [x0 * Vector3(0, 0.0025, 0.197), x1 * Vector3(0, 0.0025, 0.197), x1 * Vector3(0, 0.0025, -0.165), x0 * Vector3(0, 0.0025, -0.165)], [ny, ny, ny, ny], [V(deg_to_rad(g0) * SHELF_R, 0.36), V(deg_to_rad(g1) * SHELF_R, 0.36), V(deg_to_rad(g1) * SHELF_R, 0.0), V(deg_to_rad(g0) * SHELF_R, 0.0)])
	for i in LEAVES:
		var f := (i - 15) * rad_to_deg(LEAF_EACH / SHELF_R)
		k.put(["dee_leaf", "dee_leaf1", "dee_leaf2"][(i * 7 + i / 3) % 3], S.turn(a + f) * lean * Transform3D(Basis(Vector3.UP, 0.014 * sin(i * 5.1)), Vector3(0, 0.0032, 0.030)))
	# a straw across the twelfth. And the sleeve: it was not a leaf, and there is a shelf for it
	k.push(S.turn(a - 4.0 * rad_to_deg(LEAF_EACH / SHELF_R)) * lean * Transform3D(Basis(Vector3.UP, 0.10), Vector3(0.022, 0.0085, 0.03)))
	k.tube("m.reed", PackedVector3Array([Vector3(0, 0.012, -0.19), Vector3(0.001, 0.004, 0.0), Vector3(-0.002, 0.007, 0.185)]), 0.0022, 5)
	k.pop()
	k.push(S.turn(a + 1.6, 0.19 + 0.42 * 3) * Transform3D(Basis(Vector3.UP, 0.16), Vector3(0, 0, -15.74)))
	var cloth: Array = []
	for i in 9:
		var x := lerpf(-0.27, 0.27, i / 8.0)
		var wd := lerpf(0.070, 0.115, i / 8.0)
		var row := PackedVector3Array()
		for j in 17:
			var g := TAU * (j % 16) / 16.0
			row.append(Vector3(x + 0.014 * sin(g * 3.0) * (1.0 if i in [0, 8] else 0.0), 0.016 + 0.014 * sin(g) + 0.006 * sin(x * 31.0 + g), cos(g) * wd + 0.02 * sin(x * 9.0)))
		cloth.append(row)
	k.sheet("c.dee_shroud", cloth, true, 1.0, true, true)
	k.sheet("m.black", [_scorch(cloth[7], 0.62), _scorch(cloth[8], 1.02)], true, 1.0, true, true)
	k.pop()
	# where one has stood
	k.flat("f.dee_worn", S.sector(14.20, 14.98, a - 16.6, a + 16.6, 20), 0.003)
	k.put(P.bench(k, 1.7, "m.dee_bare", 0.36), S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11.2)))
	k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -11.2)))
	k.sol_box(-0.85, 0.0, -0.18, 0.85, 0.45, 0.18)
	k.pop()
	_lamp_on_a_rail(k, z)


static func _scorch(row: PackedVector3Array, t: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for j in row.size():
		o.append(Vector3(row[j].x + (0.020 * sin(j * 1.9) if t < 1.0 else 0.001), 0.017 + (row[j].y - 0.017) * 1.12, row[j].z * 1.03))
	return o


## the lamp over them hangs from a rail, and there are seven places where it has always been left
const RAIL_R := 14.98
const STOPS := [-15.0, -10.0, -5.0, 0.0, 5.0, 10.0, 15.0]

static func _lamp_on_a_rail(k: Kit, z: Variant) -> void:
	var a := baz(9)
	var rail := PackedVector3Array()
	for j in 21:
		rail.append(S.pol(RAIL_R, a - 17.2 + 34.4 * j / 20.0, 2.02))
	k.tube("m.brass", rail, 0.011, 8, true)
	for i in 5:
		var f := a - 16.4 + 8.2 * i
		k.tube("m.brass", PackedVector3Array([S.pol(15.53, f, 2.10), S.pol(RAIL_R, f, 2.02)]), 0.007, 6)
	var q := Kit.new()
	q.put(_lamp(q), Transform3D(Basis.IDENTITY, Vector3(0, -0.10, 0)))
	_chain(q, PackedVector3Array([Vector3(0, -0.098, 0), Vector3(0, 0.0, 0)]), 0.8, 0.8, 0.018)
	q.lathe_z("m.brass", Vector3(0, 0.012, -0.012), 0.022, 0.024, 12, true)
	var host: Node = z.host
	var node: Node3D = z.mover("LeafLamp", q)
	var l: Light3D = z.spot(Vector3.ZERO, Vector3(0, -1, 0), Color(1.0, 0.70, 0.42), 4.2, 4.2, 66.0, {"att": 1.0, "edge": 0.7, "name": "Leaves", "live": true})
	var g: Light3D = z.omni(Vector3.ZERO, Color(1.0, 0.68, 0.38), 1.5, 7.0, {"att": 1.1, "name": "LeavesRound"})
	var st := {"i": 2, "f": float(STOPS[2]), "way": 1, "was": -99.0}
	z.use(S.pol(RAIL_R, a - 5.0, 1.75), "Draw the lamp along", func(_c: Dictionary) -> bool:
		var i: int = st["i"]
		if i + int(st["way"]) >= STOPS.size() or i + int(st["way"]) < 0:
			st["way"] = -int(st["way"])
		st["i"] = i + int(st["way"])
		host.call("sound", "wheel", (z.transform as Transform3D) * node.position, 0.35)
		return true, {"id": "lamp", "reach": 2.3, "name": "A lamp on a rail", "sub": "It shows five of them at a time", "shapes": [node]})
	z.tick(func(dt: float) -> void:
		var to: float = STOPS[st["i"]]
		st["f"] = move_toward(float(st["f"]), to, dt * 2.6)
		if absf(float(st["f"]) - float(st["was"])) < 0.001:
			return
		st["was"] = st["f"]
		var p := S.pol(RAIL_R, a + float(st["f"]), 2.02)
		node.transform = Transform3D(S.turn(a + float(st["f"])).basis, p)
		l.position = p + Vector3(0, -0.34, 0)
		g.position = p + Vector3(0, -0.36, 0))


# ------------------------------------------------------------------ THE STRANGE: a drum on short feet, the hill, the ground
const GLASS := 1.56                    # how high the glass between the feet is
const PORT := 13.0                     # half of what stands on the ground beside a door, in degrees

static func _drum(k: Kit) -> void:
	for d: float in [0.0, 180.0]:
		var run := M.Bow.new(V(0, 0), HUB, d - PORT, d + PORT, false, 2.6)
		M.wall(k, "m.dee_drum", run, 0.5, 0.0, 7.1, [{"az": d, "w": 1.5, "h": 2.5, "rise": 1.375, "deep": 0.5, "trim": ["m.dee_drum", 0.17, 0.05]}], {"back": true, "backkey": "m.black"})
		for e: float in [-1.0, 1.0]:      # (its two ends)
			var a := d + e * PORT
			var t := S.pol(1.0, a + 90.0) * e
			k.face("m.dee_drum", PackedVector3Array([S.pol(4.8, a, 0.0), S.pol(HUB, a, 0.0), S.pol(HUB, a, GLASS + 0.1), S.pol(4.8, a, GLASS + 0.1)]), t)
		var o := M.Bow.new(V(0, 0), HUB, d + PORT, d + 180.0 - PORT, false, 3.0)
		M.wall(k, "m.dee_drum", o, 0.5, GLASS + 0.06, 7.1, [], {"back": true, "backkey": "m.black", "foot": "m.dee_drum", "solid": false})
		Cat.block(k, 4.8, HUB, d + PORT, d + 180.0 - PORT, 0.0, 3.0, 7.7)
		_hoop(k, "m.dee_drum", 4.82, HUB + 0.05, 0.0, 0.09, d + PORT, d + 180.0 - PORT, "bi")
		_hoop(k, "m.dee_drum", 4.82, HUB + 0.06, GLASS - 0.02, GLASS + 0.10, d + PORT, d + 180.0 - PORT, "it")
		# the glass, and what goes by behind it
		var g := M.Bow.new(V(0, 0), 4.98, d + PORT, d + 180.0 - PORT, false, 3.0)
		var m := ceili(g.L / 0.26)
		for i in m:
			var s0 := g.L * i / m
			var s1 := g.L * (i + 1) / m
			M.q4(k, "p.dee_snow", [g.p(s0, 0.06, 0.0), g.p(s1, 0.06, 0.0), g.p(s1, GLASS, 0.0), g.p(s0, GLASS, 0.0)], [g.n(s0), g.n(s1), g.n(s1), g.n(s0)], [V(s0 + d, GLASS - 0.06), V(s1 + d, GLASS - 0.06), V(s1 + d, 0.0), V(s0 + d, 0.0)])
	for a: float in feet():
		k.put(_foot(k), S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -5.09)))


static func feet() -> Array:
	var out: Array = []
	for d: float in [0.0, 180.0]:
		for i in 7:
			out.append(d + PORT + (i + 0.5) * (180.0 - 2.0 * PORT) / 7.0)
	return out


## what the shaft stands on: an hourglass of granite no higher than one's chest
static func _foot(k: Kit) -> String:
	if k.has_part("dee_foot"):
		return "dee_foot"
	var p := k.part("dee_foot", 0.0)
	var prof := PackedVector2Array()
	for j in 13:
		var t := -1.0 + 2.0 * j / 12.0
		prof.append(V(0.135 + 0.125 * t * t, 0.09 + (GLASS - 0.10) * (0.5 + 0.5 * t)))
	p.lathe("m.dee_drum", prof, 18)
	p.bx("m.dee_drum", -0.29, 0.0, -0.27, 0.29, 0.10, 0.27, 0.012, "b")
	return "dee_foot"


static func _ground(k: Kit) -> void:
	for q: Array in [[4.7, 7.55, 5], [7.55, 10.10, 5], [10.10, 12.70, 5], [12.70, 16.3, 5]]:
		for j in 24:
			k.flat("f.dee_slab", S.sector(q[0], q[1], 15.0 * j, 15.0 * j + 15.0, q[2]), 0.0)
	Cat.block(k, 4.6, 17.3, 0.0, 360.0, -0.5, 0.0, 11.25)
	Cat.block(k, 14.35, 17.3, 0.0, 360.0, 0.0, 2.4, 11.25)      # (there the hill is at the height of one's forehead)
	# the hill, as far as it has been taken away: from the shaft's head to the floor in one line
	var RN := FastNoiseLite.new()
	RN.seed = 41
	RN.frequency = 0.30
	RN.fractal_octaves = 3
	var rows: Array = []
	for i in 30:
		var r := lerpf(HUB - 0.04, 16.12, i / 29.0)
		var row := PackedVector3Array()
		for j in 181:
			var a := 2.0 * (j % 180)
			var p := S.pol(r, a)
			var n := RN.get_noise_3d(p.x * 1.6, 0.0, p.z * 1.6) * 0.42 * smoothstep(HUB, HUB + 1.5, r) * smoothstep(16.2, 14.0, r)
			row.append(p + Vector3(0, maxf(hill(r) + n, 0.0) - 0.02, 0))
		rows.append(row)
	for i in 29:
		var r0: PackedVector3Array = rows[i]
		var r1: PackedVector3Array = rows[i + 1]
		var up: PackedVector3Array = rows[mini(i + 2, 29)]
		var dn: PackedVector3Array = rows[maxi(i - 1, 0)]
		for j in 180:
			var c := [r0[j], r0[j + 1], r1[j + 1], r1[j]]
			var ns: Array = []
			for q: Array in [[j, dn, r0, r1], [j + 1, dn, r0, r1], [j + 1, r0, r1, up], [j, r0, r1, up]]:
				var row: PackedVector3Array = q[2]
				var t := row[(int(q[0]) + 1) % 180] - row[(int(q[0]) + 179) % 180]
				var o := (q[3] as PackedVector3Array)[q[0]] - (q[1] as PackedVector3Array)[q[0]]
				var nn := o.cross(t).normalized()
				ns.append(nn if nn.y < 0.0 else -nn)
			var uv: Array = []
			for v: Vector3 in c:
				uv.append(V(v.x, v.z))
			M.q4(k, "m.dee_hill", c, ns, uv)


# ------------------------------------------------------------------ a cage to a book
## [on which ring of slabs (0 the second, 1 the third), which slab of it, which book (w, h, thick, binding), what is odd about it]
const CAGES := [
	[0, 2, 0, ""], [0, 5, 3, "cloth"], [0, 8, 1, ""], [0, 13, 0, "open"], [0, 15, 2, "vault"], [0, 17, 1, ""], [0, 20, 3, ""], [0, 22, 0, ""],
	[1, 1, 2, ""], [1, 4, 1, ""], [1, 5, 0, ""], [1, 6, 3, ""], [1, 8, 1, "wheel"], [1, 10, 2, ""], [1, 13, 0, "great"], [1, 17, 3, ""], [1, 19, 1, ""], [1, 21, 0, "two"], [1, 22, 2, ""],
	[1, 24, 3, ""], [1, 26, 1, "pile"], [1, 29, 0, ""], [1, 31, 2, ""],
]
const BOUND := [[0.22, 0.30, 0.070, "m.dee_calfd"], [0.20, 0.28, 0.090, "m.dee_vell"], [0.23, 0.29, 0.055, "m.dee_calfr"], [0.21, 0.31, 0.110, "m.dee_calf"]]
const WAIST := 1.085                   # how high a book hangs in its cage

static func slab_at(q: int, i: int) -> Array:
	return [8.83, (i + 0.5) * 15.0] if q == 0 else [11.40, (i + 0.5) * 11.25]


## a cage: an hourglass of eight bars. `way`: with a door in it that stands open
static func _cage(k: Kit, way := false) -> String:
	var nm := "dee_cage_o" if way else "dee_cage"
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var bar := func(a: float, y0: float, y1: float, g: float) -> void:
		var pts := PackedVector3Array()
		var n := maxi(4, ceili((y1 - y0) / 0.16))
		for j in n + 1:
			var y := lerpf(y0, y1, float(j) / n)
			var t := (y - WAIST) / 0.965
			var r := 0.205 + 0.21 * t * t
			pts.append(Vector3(cos(a) * r, y, sin(a) * r))
		p.tube("m.dee_iron", pts, g, 6)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		if way and (j == 1 or j == 2):      # (they went with the door)
			bar.call(a, 0.12, 0.98, 0.0095)
			bar.call(a, 1.62, 2.05, 0.0095)
		else:
			bar.call(a, 0.12, 2.05, 0.0095)
	for q: Array in [[0.12, 0.0125], [0.98, 0.009], [1.62, 0.009], [2.05, 0.0125]]:
		var t := (float(q[0]) - WAIST) / 0.965
		p.tube("m.dee_iron", P.circle(0.205 + 0.21 * t * t, q[0], 28), q[1], 6)
	for j in 3:      # what its book lies on
		p.bx("m.dee_iron", -0.204, WAIST - 0.018, -0.10 + 0.10 * j - 0.012, 0.204, WAIST - 0.010, -0.10 + 0.10 * j + 0.012, 0.0)
	p.tube("m.dee_iron", P.circle(0.205, WAIST - 0.014, 24), 0.010, 6)
	for j in 4:      # its floor is a cross, and there is nothing on it
		var a := TAU * j / 4.0
		p.tube("m.dee_iron", PackedVector3Array([Vector3(0, 0.12, 0), Vector3(cos(a) * 0.41, 0.12, sin(a) * 0.41)]), 0.008, 5)
	p.ball("m.dee_iron", Vector3(0, 0.12, 0), 0.024, 8)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		p.tube("m.dee_iron", PackedVector3Array([Vector3(cos(a) * 0.41, 2.05, sin(a) * 0.41), Vector3(cos(a) * 0.17, 2.20, sin(a) * 0.17), Vector3(cos(a) * 0.022, 2.40, sin(a) * 0.022)]), 0.007, 5)
	p.lathe("m.dee_iron", PackedVector2Array([V(0.0, 2.36), V(0.032, 2.375), V(0.036, 2.40), V(0.022, 2.42), V(0.014, 2.45), V(0.0, 2.46)]), 12)
	p.tube("m.dee_iron", _upright(0.030, 2.482), 0.0065, 5)
	# the lock, and what it is called
	p.bx("m.brassd", -0.030, 1.16, 0.203, 0.030, 1.25, 0.226, 0.004)
	p.lathe_z("m.black", Vector3(0, 1.215, 0.226), 0.0065, 0.0012, 8)
	if way:
		p.push(Transform3D(Basis(Vector3.UP, -1.75), Vector3(cos(TAU * 3.5 / 8.0) * 0.215, 0.0, sin(TAU * 3.5 / 8.0) * 0.215)))
		for x: float in [0.0, 0.165, 0.33]:
			p.tube("m.dee_iron", PackedVector3Array([Vector3(x, 0.99, 0.0), Vector3(x, 1.61, 0.03)]), 0.008, 5)
		for y: float in [0.99, 1.61]:
			p.tube("m.dee_iron", PackedVector3Array([Vector3(0, y, 0.03 * (y - 0.99) / 0.62), Vector3(0.33, y, 0.03 * (y - 0.99) / 0.62)]), 0.009, 5)
		p.pop()
	p.sol_cyl(Vector3.ZERO, 0.40, 2.1)
	return nm


## a ring that stands on its edge, for a chain to go through
static func _upright(r: float, y: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	for j in 13:
		p.append(Vector3(cos(TAU * j / 12.0) * r, y + sin(TAU * j / 12.0) * r, 0))
	return p


static func _cages(k: Kit) -> void:
	for q: Array in CAGES:
		var at := slab_at(q[0], q[1])
		var r: float = at[0]
		var odd: String = q[3]
		var foot := S.pol(r, at[1])
		var xf := Transform3D(S.turn(at[1]).basis, foot)
		var top := hill(r) + 0.35
		var b: Array = BOUND[q[2]]
		var up := 2.51
		var g := 1.0
		if odd == "great":
			g = 1.50
			up *= g
		if odd == "wheel":      # it does not hang straight. It is drawn to the north
			var pin := foot + Vector3(0, top, 0)
			xf = Transform3D(Basis(Vector3.RIGHT, 0.082), pin) * Transform3D(S.turn(at[1]).basis, -Vector3(0, top, 0))
			_chain(k, PackedVector3Array([xf * Vector3(0, up, 0), pin.lerp(xf * Vector3(0, up, 0), 0.5), pin]), 0.0, 0.0, 0.030)
			for i in 9:
				var c := foot + Vector3(0.006 * sin(i * 2.3), 0.0, -0.045 * i)
				for j in 5:      # (chalk skips)
					var a0 := TAU * (j / 5.0 + 0.13 * i)
					var a1 := a0 + TAU * (0.13 + 0.045 * fposmod(i * 0.37 + j * 0.61, 1.0))
					var ou := PackedVector2Array()
					var inn := PackedVector2Array()
					for t in 9:
						var a := lerpf(a0, a1, t / 8.0)
						ou.append(V(c.x + cos(a) * 0.440, c.z + sin(a) * 0.440))
						inn.append(V(c.x + cos(a) * 0.426, c.z + sin(a) * 0.426))
					for t in 8:
						var yc := 0.003 + 0.0003 * i
						M.q4(k, "c.dee_chalk", [Vector3(ou[t].x, yc, ou[t].y), Vector3(ou[t + 1].x, yc, ou[t + 1].y), Vector3(inn[t + 1].x, yc, inn[t + 1].y), Vector3(inn[t].x, yc, inn[t].y)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(t, 0), V(t + 1, 0), V(t + 1, 0.1), V(t, 0.1)])
		else:
			_chain(k, PackedVector3Array([foot + Vector3(0, up, 0), foot + Vector3(0, (up + top) * 0.5, 0), foot + Vector3(0, top, 0)]), 0.0, 0.0, 0.030)
		k.put(_cage(k, odd == "open"), xf * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * g), Vector3.ZERO))
		# the book, lying on its back in the narrowest of it
		var lie := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, WAIST - 0.009, 0))
		match odd:
			"open":
				pass
			"great":
				k.put(_codex(k, 0.36, 0.44, 0.150, "m.dee_calfd"), xf * Transform3D(Basis.IDENTITY, Vector3(0, WAIST * 0.5 + 0.0, 0)) * lie * Transform3D(Basis.IDENTITY, Vector3(0, -0.22, 0)))
			"two":
				k.put(_codex(k, 0.21, 0.29, 0.070, "m.dee_calfd"), xf * lie * Transform3D(Basis.IDENTITY, Vector3(0, -0.145, 0)))
				k.put(_codex(k, 0.17, 0.23, 0.045, "m.dee_vell"), xf * lie * Transform3D(Basis(Vector3.BACK, 0.22), Vector3(0.02, -0.12, 0.076)))
			"pile":
				k.push(xf)
				k.bx("m.dee_lead", -0.125, WAIST - 0.009, -0.155, 0.125, WAIST + 0.115, 0.155, 0.018)
				for e: float in [-0.055, 0.055]:
					k.bx("m.brassd", e - 0.007, WAIST - 0.012, -0.158, e + 0.007, WAIST + 0.118, 0.158, 0.0)
				k.pop()
			_:
				k.put(_codex(k, b[0], b[1], b[2], b[3]), xf * lie * Transform3D(Basis(Vector3.BACK, 0.06 * sin(float(at[1]))), Vector3(0, -float(b[1]) * 0.5, 0)))
		if odd == "cloth":      # one has a cloth over it, as one has at night over a bird
			k.push(xf)
			var rows: Array = []
			for i in 13:
				var y := lerpf(2.30, 0.34, i / 12.0)
				var t := (y - WAIST) / 0.965
				var r0 := 0.225 + 0.225 * t * t if y < 2.08 else 0.45 * sqrt(clampf((2.32 - y) / 0.24, 0.0, 1.0))
				var row := PackedVector3Array()
				for j in 41:
					var a := TAU * (j % 40) / 40.0
					var f := r0 * (1.0 + 0.10 * (i / 12.0) * sin(a * 7.0 + 0.5 * sin(a * 3.0)))
					row.append(Vector3(cos(a) * f, y + 0.02 * sin(a * 7.0) * (i / 12.0), sin(a) * f))
				rows.append(row)
			k.sheet("c.dee_shroud", rows, true, 1.0, true)
			k.tube("m.rope", P.circle(0.243, WAIST, 24), 0.008, 5)
			k.pop()
	# there is a ring over every slab of the two middle rows, for the ones that are not here yet
	if not k.has_part("dee_ring"):
		var p := k.part("dee_ring", 26.0)
		p.tube("m.dee_iron", _upright(0.045, -0.02), 0.007, 5)
		p.tube("m.dee_iron", PackedVector3Array([Vector3(0, 0.03, 0), Vector3(0, 0.30, 0)]), 0.011, 5)
	for q in 2:
		for i: int in [24, 32][q]:
			var used := false
			for c: Array in CAGES:
				used = used or c[0] == q and c[1] == i
			if not used:
				var at := slab_at(q, i)
				k.put("dee_ring", S.turn(at[1], hill(at[0]) - 0.32) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -float(at[0]))))


# ------------------------------------------------------------------ eleven lamps
## Whoever came down brought one along, from wherever they were, and left it here on the way up. [azimuth, how far out, how high its light, how strong, how far]
static func _eleven(k: Kit, z: Variant) -> void:
	var glow := func(az: float, r: float, y: float, e: float, far := 3.6, col := WARM, nm := "") -> Light3D:
		return z.omni(S.pol(r, az, DOWN + y), col, e, far, {"att": 1.2, "name": nm, "spec": 0.6})
	var on := func(az: float, r: float, yaw := 0.0) -> void:
		k.push(S.turn(az) * Transform3D(Basis(Vector3.UP, yaw), Vector3(0, 0, -r)))
	# 1: over the reader. It is the one they have upstairs
	var top := hill(8.05) + 0.3
	var p1 := S.pol(8.05, 207.5)
	k.put(_lamp(k), Transform3D(Basis.IDENTITY, p1 + Vector3(0, 1.78, 0)))
	_chain(k, PackedVector3Array([p1 + Vector3(0, 1.775, 0), p1 + Vector3(0, 3.6, 0), p1 + Vector3(0, top, 0)]), 0.2, 0.0, 0.020)
	glow.call(207.5, 8.05, 1.50, 2.2, 4.6, WARM, "Reader")
	# 2: green, from the desks of the Stacks, on a stool
	on.call(66.0, 10.15, 0.4)
	k.put(P.stool(k, "m.timb"), k.at(Vector3.ZERO))
	k.put(P.desk_lamp(k), k.at(Vector3(0, 0.46, 0)))
	k.sol_cyl(Vector3.ZERO, 0.20, 0.9)
	k.pop()
	glow.call(66.0, 10.15, 0.78, 1.3, 3.4, WARM, "Desk")
	# 3: butter, on a stone somebody carried in for it
	on.call(121.0, 10.3, 0.7)
	k.bx("m.gran", -0.17, 0.0, -0.13, 0.17, 0.11, 0.13, 0.02, "b")
	P.light_butter(k, Vector3(0, 0.11, 0), 0.0, 1.3)
	k.pop()
	glow.call(121.0, 10.3, 0.34, 1.0, 2.8, Color(1.0, 0.63, 0.32), "Butter")
	# 4: a shaft of paper, that stood in a cell
	on.call(237.0, 10.1, 0.2)
	k.put(P.stand_lamp(k, 1.05, 0.15), Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 0.20, 1.05)
	k.pop()
	glow.call(237.0, 10.1, 0.75, 1.3, 3.8, WARM, "Paper")
	# 5: a lantern on a crook: somebody came in from the garden
	on.call(290.0, 9.7, -0.5)
	k.tube("m.timb", Kit.bend(PackedVector3Array([Vector3(0, 0, 0), Vector3(0.02, 1.62, 0), Vector3(0.05, 1.86, 0.0), Vector3(0.30, 1.80, 0.0), Vector3(0.30, 1.66, 0.0)]), 0.12, 4), 0.017, 7, true)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.iron", PackedVector3Array([Vector3(0.004, 0.34, 0), Vector3(cos(a) * 0.24, 0.0, sin(a) * 0.24)]), 0.009, 5)
	k.put(P.lantern(k, 0.10, 0.12, 0.30), k.at(Vector3(0.30, 1.70, 0)))
	k.sol_cyl(Vector3.ZERO, 0.12, 1.8)
	var p5 := k.xf * Vector3(0.30, 1.45, 0.0)
	k.pop()
	z.omni(p5 + Vector3(0, 0.0, 0), WARM, 1.2, 3.8, {"att": 1.2, "name": "Crook"})
	# 6: a candle in what has run off it
	on.call(23.0, 10.05)
	k.lathe("g.wax", PackedVector2Array([V(0.075, 0.0), V(0.062, 0.008), V(0.034, 0.016), V(0.021, 0.034), V(0.019, 0.11), V(0.015, 0.118), V(0.0, 0.112)]), 14)
	k.put(P.flame(k, 0.016, 0.055), k.at(Vector3(0, 0.115, 0)))
	k.pop()
	glow.call(23.0, 10.05, 0.24, 0.8, 2.5, Color(1.0, 0.63, 0.32), "Candle")
	# 7: a storm lamp from the shaft's foot. This is the one that is out
	on.call(334.0, 9.85, 0.6)
	_storm(k)
	k.pop()
	# 8: a miner's, of brass and gauze: from where the seam is
	on.call(99.5, 10.25, -0.3)
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.047, 0.010), V(0.047, 0.062), V(0.036, 0.070)]), 16)
	k.lathe("g.oil", PackedVector2Array([V(0.030, 0.070), V(0.032, 0.095), V(0.031, 0.130)]), 14)
	for j in 5:
		var a := TAU * j / 5.0
		k.tube("m.brass", PackedVector3Array([Vector3(cos(a) * 0.040, 0.066, sin(a) * 0.040), Vector3(cos(a) * 0.040, 0.136, sin(a) * 0.040)]), 0.0028, 4)
	k.lathe("m.brassd", PackedVector2Array([V(0.043, 0.130), V(0.043, 0.142), V(0.034, 0.146), V(0.032, 0.215), V(0.026, 0.226), V(0.0, 0.232)]), 16)
	k.tube("m.brass", PackedVector3Array([Vector3(-0.030, 0.222, 0), Vector3(-0.026, 0.275, 0), Vector3(0.0, 0.292, 0), Vector3(0.026, 0.275, 0), Vector3(0.030, 0.222, 0)]), 0.003, 5)
	k.pop()
	glow.call(99.5, 10.25, 0.20, 0.9, 2.8, WARM, "Miner")
	# 9: a cup of alabaster with a wick, off somebody's altar
	on.call(262.0, 7.45)
	k.lathe("g.wax", PackedVector2Array([V(0.0, 0.0), V(0.036, 0.0), V(0.040, 0.006), V(0.022, 0.018), V(0.022, 0.030), V(0.060, 0.062), V(0.074, 0.105), V(0.071, 0.108), V(0.056, 0.080), V(0.0, 0.066)]), 18)
	k.put(P.flame(k, 0.013, 0.045), k.at(Vector3(0, 0.07, 0)))
	k.pop()
	glow.call(262.0, 7.45, 0.22, 0.8, 2.6, WARM, "Cup")
	# 10: a tin with holes in it. That is a kitchen's
	on.call(150.5, 9.55, 0.9)
	k.lathe("m.dee_tin", PackedVector2Array([V(0.0, 0.0), V(0.060, 0.0), V(0.060, 0.0), V(0.060, 0.17), V(0.064, 0.174), V(0.062, 0.178), V(0.022, 0.222), V(0.018, 0.240), V(0.0, 0.242)]), 18)
	for j in 4:
		for i in 9:
			var a := TAU * (i + 0.5 * (j % 2)) / 9.0
			k.push(Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a) * 0.0602, 0.035 + 0.036 * j, sin(a) * 0.0602)))
			k.lathe_z("g.oil", Vector3.ZERO, 0.0052, 0.0008, 7)
			k.pop()
	k.tube("m.dee_tin", PackedVector3Array([Vector3(0.0, 0.236, -0.02), Vector3(0.0, 0.285, -0.024), Vector3(0.0, 0.285, 0.024), Vector3(0.0, 0.236, 0.02)]), 0.003, 5)
	k.pop()
	glow.call(150.5, 9.55, 0.26, 0.9, 2.8, WARM, "Tin")
	# 11: a bulb, at the end of forty fathoms of wire. It comes in by the door
	on.call(166.0, 7.5)
	k.tube("m.timb", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.62, 0)]), 0.015, 6, true)
	k.lathe("m.gran", PackedVector2Array([V(0.13, 0.0), V(0.11, 0.09), V(0.05, 0.155), V(0.0, 0.16)]), 9)
	k.tube("m.timb", PackedVector3Array([Vector3(0, 1.56, 0), Vector3(-0.17, 1.60, 0)]), 0.010, 6, true)
	k.lathe_at("m.brassd", V(-0.16, 0.0), PackedVector2Array([V(0.0, 1.40), V(0.016, 1.40), V(0.017, 1.44), V(0.010, 1.46), V(0.0, 1.46)]), 10)
	k.push(k.at(Vector3(-0.16, 1.36, 0)))
	k.ball("m.bulb", Vector3.ZERO, 0.032, 12)
	k.pop()
	k.tube("m.black", Kit.bend(PackedVector3Array([Vector3(-0.16, 1.45, 0), Vector3(-0.16, 1.60, 0), Vector3(0.0, 1.59, 0.02), Vector3(0.02, 0.10, 0.05), Vector3(0.10, 0.008, 0.10)]), 0.03, 2), 0.0042, 5)
	k.sol_cyl(Vector3.ZERO, 0.12, 1.6)
	var c0 := k.xf * Vector3(0.10, 0.008, 0.10)
	var p11 := k.xf * Vector3(-0.16, 1.33, 0.0)
	k.pop()
	z.omni(p11, Color(1.0, 0.80, 0.56), 1.3, 3.9, {"att": 1.2, "name": "Bulb"})
	var wire := PackedVector3Array([c0])
	for q: Array in [[7.15, 168.0], [7.0, 171.0], [6.55, 172.4], [6.1, 172.6], [5.6, 172.2], [5.3, 172.15], [4.9, 172.0]]:
		wire.append(S.pol(q[0], q[1], 0.008))
	k.tube("m.black", Kit.bend(wire, 0.10, 3), 0.0042, 5)


## a storm lamp (its foot at the origin)
static func _storm(k: Kit) -> void:
	k.lathe("m.dee_tin", PackedVector2Array([V(0.0, 0.0), V(0.078, 0.0), V(0.082, 0.008), V(0.082, 0.050), V(0.074, 0.060), V(0.036, 0.066), V(0.036, 0.085), V(0.044, 0.090), V(0.044, 0.098)]), 18)
	k.lathe("m.dee_glass", PackedVector2Array([V(0.040, 0.098), V(0.058, 0.135), V(0.060, 0.170), V(0.048, 0.215), V(0.038, 0.240)]), 18)
	k.lathe("m.dee_tin", PackedVector2Array([V(0.046, 0.238), V(0.046, 0.250), V(0.034, 0.262), V(0.034, 0.300), V(0.048, 0.306), V(0.030, 0.330), V(0.0, 0.334)]), 18)
	k.tube("m.black", PackedVector3Array([Vector3(0, 0.085, 0), Vector3(0, 0.122, 0)]), 0.004, 5)
	for e: float in [-1.0, 1.0]:
		k.tube("m.dee_tin", Kit.bend(PackedVector3Array([Vector3(e * 0.074, 0.03, 0), Vector3(e * 0.094, 0.14, 0), Vector3(e * 0.090, 0.26, 0), Vector3(e * 0.034, 0.300, 0)]), 0.04, 3), 0.0065, 6)
	k.tube("m.dee_iron", PackedVector3Array([Vector3(-0.088, 0.255, 0), Vector3(-0.085, 0.34, 0.03), Vector3(-0.03, 0.40, 0.05), Vector3(0.03, 0.40, 0.05), Vector3(0.085, 0.34, 0.03), Vector3(0.088, 0.255, 0)]), 0.0025, 5)


# ------------------------------------------------------------------ whoever is here
## the open cage, a stool, a blanket; and, by the glass, the chair of whoever has the watch: it faces the sand
static func _reader(k: Kit, z: Variant) -> void:
	var at := slab_at(0, 13)
	k.push(S.turn(207.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -8.05)))
	# a slope on two trestles, and the one book that is out
	k.put(P.low_table(k, 0.80, 0.52, 0.62, "m.timb"), k.at(Vector3(0, 0, -0.10)))
	k.sol_box(-0.42, 0.0, -0.38, 0.42, 0.66, 0.18)
	k.put(P.open_book(k), k.at(Vector3(0.0, 0.625, -0.09)))
	k.put(P.stool(k, "m.timb"), k.at(Vector3(0.02, 0, 0.62)))
	k.sol_box(-0.24, 0.0, 0.42, 0.28, 0.48, 0.82)
	k.pop()
	# the blanket: somebody has folded it once and laid it over the stool
	k.push(S.turn(207.5) * Transform3D(Basis(Vector3.UP, 0.16), Vector3(0.02, 0, -8.05 + 0.62)))
	var rows: Array = []
	for i in 15:
		var t := -1.0 + i / 7.0
		var x := 0.33 * t
		var row := PackedVector3Array()
		for j in 9:
			var u := j / 8.0 - 0.5
			var drop := maxf(0.0, absf(x) - 0.165)
			var hx := signf(x) * (minf(absf(x), 0.165) + 0.03 * sin(minf(drop * 14.0, 1.6)) + drop * 0.10)
			row.append(Vector3(hx, 0.468 - drop * 0.97 * (1.0 if absf(x) > 0.165 else 0.0) + 0.006 * sin(u * 9.0 + t * 3.0), u * 0.40 + 0.012 * sin(t * 4.0 + u * 3.0)))
		rows.append(row)
	k.sheet("c.dee_rug", rows, false, -1.0, true)
	k.pop()
	# the chair by the glass
	k.push(S.turn(280.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -6.62)))
	k.put(P.chair(k, "m.timb", "c.maro"), k.at(Vector3.ZERO, 0.0))
	k.sol_box(-0.24, 0.0, -0.24, 0.24, 0.45, 0.24)
	k.sol_box(-0.24, 0.45, -0.31, 0.24, 1.08, -0.20)
	k.quad("c.wool", Vector3(-0.42, 0.008, 0.95), Vector3(0.42, 0.008, 0.95), Vector3(0.42, 0.008, 0.28), Vector3(-0.42, 0.008, 0.28), Vector3.UP)
	k.pop()
	# cloaks, by the door: it is colder than it was upstairs
	k.push(S.turn(199.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -6.35)))
	k.tube("m.timb", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.98, 0)]), PackedFloat32Array([0.040, 0.030]), 10, true)
	k.lathe("m.gran", PackedVector2Array([V(0.26, 0.0), V(0.24, 0.05), V(0.10, 0.10), V(0.0, 0.10)]), 16)
	k.ball("m.brass", Vector3(0, 2.0, 0), 0.036, 10)
	for j in 6:
		var a := TAU * j / 6.0
		k.tube("m.timb", PackedVector3Array([Vector3(cos(a) * 0.03, 1.72, sin(a) * 0.03), Vector3(cos(a) * 0.15, 1.80, sin(a) * 0.15)]), 0.012, 6, true)
	for q: Array in [[0, "c.maro"], [2, "c.dee_moss"], [3, "c.maro"]]:
		var a := TAU * int(q[0]) / 6.0
		k.put(_cloak(k, q[1]), Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a) * 0.145, 1.79, sin(a) * 0.145)))
	k.sol_cyl(Vector3.ZERO, 0.26, 1.9)
	k.pop()


## a cloak on a peg (part): it hangs from the origin, its back to -z
static func _cloak(k: Kit, key: String) -> String:
	var nm := "dee_cloak_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var rows: Array = []
	for i in 13:
		var t := i / 12.0
		var row := PackedVector3Array()
		var w := 0.030 + 0.165 * pow(t, 0.55)
		var d := 0.020 + 0.075 * pow(t, 0.7)
		for j in 33:
			var a := TAU * (j % 32) / 32.0
			var f := 1.0 + 0.20 * smoothstep(0.05, 0.5, t) * sin(a * 6.0 + 0.8 * sin(a * 2.0))
			row.append(Vector3(cos(a) * w * f, 0.02 - 1.28 * t - 0.025 * sin(a * 6.0) * t, sin(a) * d * f + 0.02))
		rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	p.lathe(key, PackedVector2Array([V(0.0, 0.055), V(0.022, 0.045), V(0.032, 0.02), V(0.030, 0.0)]), 10)
	return nm


# ------------------------------------------------------------------ clocks, and what there is to do
## The shaft's clocks lose more the deeper they hang (ls_z_neck.gd), and so do these two: a ring of iron with twelve holes in it, two hands, and what swings. `lost`: seconds a day;
## `beat`: how long it takes to come back
static func _clock(k: Kit, z: Variant, nm: String, xf: Transform3D, lost: float, beat: float) -> void:
	k.push(xf)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.050)))
	k.lathe("m.dee_iron", PackedVector2Array([V(0.170, -0.008), V(0.232, -0.008), V(0.232, -0.008), V(0.232, 0.006), V(0.228, 0.010), V(0.174, 0.010), V(0.170, 0.006), V(0.170, -0.008)]), 48)
	k.pop()
	for i in 12:
		var a := TAU * i / 12.0
		var c := Vector3(sin(a) * 0.201, cos(a) * 0.201, 0.0585)
		k.lathe_z("m.brassl" if i % 3 == 0 else "m.black", c, 0.0135 if i % 3 == 0 else 0.0085, 0.0045, 14)
	for i in 3:
		var a := TAU * (i + 0.25) / 3.0
		k.tube("m.dee_iron", PackedVector3Array([Vector3(sin(a) * 0.20, cos(a) * 0.20, -0.06), Vector3(sin(a) * 0.20, cos(a) * 0.20, 0.045)]), 0.007, 6)
	k.tube("m.dee_iron", PackedVector3Array([Vector3(0, -0.172, 0.045), Vector3(0, 0.0, 0.045), Vector3(0, 0.172, 0.045)]), 0.008, 6)
	k.lathe_z("m.brassd", Vector3(0, 0, 0.040), 0.046, 0.020, 20)
	k.lathe_z("m.black", Vector3(0, 0, 0.060), 0.007, 0.016, 10)
	k.pop()
	var two: Array = []
	for q: Array in [[0.105, 0.0075, 0.064], [0.166, 0.0052, 0.069]]:
		var h := Kit.new()
		h.prism("m.brassl", PackedVector2Array([V(-float(q[1]), 0.035), V(float(q[1]), 0.035), V(float(q[1]) * 0.45, -float(q[0])), V(-float(q[1]) * 0.45, -float(q[0]))]), 0.0, 0.0022)
		two.append([z.mover("%sHand%d" % [nm, two.size()], h), xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, q[2]))])
	var pe := Kit.new()
	pe.tube("m.dee_iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.46, 0)]), 0.0032, 5)
	pe.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.46, 0)))
	pe.lathe("m.brassl", PackedVector2Array([V(0.0, -0.014), V(0.030, -0.011), V(0.050, 0.0), V(0.030, 0.011), V(0.0, 0.014)]), 24)
	pe.pop()
	var swing: Node3D = z.mover("%sSwing" % nm, pe)
	for c: Node in swing.get_children():      # (it throws no shadow: or every lamp near it would draw its whole room anew, in every frame)
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var host: Node = z.host
	var was := {"h": -9.0, "t": 0.0, "side": 1.0}
	var o := xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.030))
	var rate := 1.0 - lost / 86400.0
	z.tick(func(dt: float) -> void:
		var feet: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(xf.origin.y - feet.y) > 5.0:
			return
		was["t"] = float(was["t"]) + dt * rate
		var a := float(was["t"]) * TAU / beat
		swing.transform = o * Transform3D(Basis(Vector3.BACK, 0.11 * sin(a)), Vector3.ZERO)
		var sd := signf(cos(a))
		if sd != float(was["side"]):
			was["side"] = sd
			if xf.origin.distance_to(feet) < 5.5:
				host.call("sound", "tick", (z.transform as Transform3D) * xf.origin, 0.30)
		var h: float = host.get("sim_hour")
		if absf(h - float(was["h"])) < 0.004:
			return
		was["h"] = h
		var t := 5.0 + fposmod(h - 5.0, 24.0) * rate
		for i in 2:
			var g := TAU * (fposmod(t, 12.0) / 12.0 if i == 0 else fposmod(t, 1.0))
			(two[i][0] as Node3D).transform = (two[i][1] as Transform3D) * Transform3D(Basis(Vector3.BACK, -g) * Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))


## a lamp on an arm, on the shaft's wall
static func _arm(k: Kit, z: Variant, az: float, y: float, nm: String) -> void:
	var xf := S.turn(az, y) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -HUB))
	k.push(xf)
	k.lathe_z("m.brass", Vector3(0, 0, 0.0), 0.060, 0.020, 18)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, -0.02, 0.16), Vector3(0, 0.16, 0.34), Vector3(0, 0.10, 0.50), Vector3(0, 0.0, 0.52)]), 0.12, 5), 0.0095, 8, true)
	k.put(_lamp(k), k.at(Vector3(0, 0.012, 0.52)))
	var at := k.xf * Vector3(0, -0.24, 0.52)
	k.pop()
	z.omni(at, WARM, 1.2, 6.0, {"att": 1.15, "name": nm})


## across from every bay, on the shaft's wall: what it was swept with. There are nine hooks
static func _brooms(k: Kit) -> void:
	for c in range(1, 10):
		var az := baz(c) + float({3: -5.0, 4: 5.5, 8: 14.5}.get(c, 0.0))
		k.push(S.turn(az, 1.84) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -HUB)))
		k.lathe_z("m.dee_iron", Vector3(0, 0, 0), 0.018, 0.006, 10)
		k.tube("m.dee_iron", Kit.bend(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.012, 0.055), Vector3(0, 0.030, 0.075)]), 0.02, 3), 0.0055, 6, true)
		if c < 9:
			k.push(Transform3D(Basis(Vector3.BACK, 0.035 * sin(c * 2.1)), Vector3(0, -0.01, 0.055)))
			_broom(k, c)
			k.pop()
		k.pop()


## it hangs from the origin by a loop. The older, the shorter
static func _broom(k: Kit, c: int) -> void:
	var len_: float = [0.92, 0.98, 1.02, 1.00, 1.04, 1.08, 1.10, 1.14][c - 1]
	var left: float = [0.10, 0.20, 0.24, 0.27, 0.30, 0.17, 0.14, 0.17][c - 1]      # how much there still is of it to sweep with
	var wood: String = ["m.beam", "m.dee_oakd", "m.dee_oak", "m.dee_oak", "m.pale", "m.dee_oak", "m.dee_maho", "m.dee_steeld"][c - 1]
	k.tube("m.rope" if c < 7 else "m.black", PackedVector3Array([Vector3(-0.004, -0.10, 0.0), Vector3(-0.022, -0.03, 0.0), Vector3(0.0, 0.006, 0.0), Vector3(0.022, -0.03, 0.0), Vector3(0.004, -0.10, 0.0)]), 0.0028, 5)
	var bow := 0.020 if c < 3 else 0.0
	k.tube(wood, PackedVector3Array([Vector3(0, -0.07, 0), Vector3(bow, -0.07 - len_ * 0.4, 0), Vector3(-bow * 0.6, -0.07 - len_ * 0.8, 0), Vector3(0, -0.07 - len_, 0)]), 0.0145 if c < 6 else 0.0125, 8, true)
	var y := -0.07 - len_
	if c < 6:      # bound: twigs, then reed, then broomcorn
		var key: String = ["m.beam", "m.dee_oakd", "m.reed", "m.reed", "m.reed"][c - 1]
		var flat: float = [1.0, 1.0, 0.75, 0.42, 0.30][c - 1]
		var g: float = [0.040, 0.044, 0.050, 0.066, 0.080][c - 1]
		k.push(Transform3D(Basis.from_scale(Vector3(1, 1, flat)), Vector3.ZERO))
		k.lathe(key, PackedVector2Array([V(0.0, y - 0.02), V(g * 0.86, y - 0.015), V(g, y + 0.05), V(g * 0.92, y + 0.13), V(g * 0.60, y + 0.19), V(0.014, y + 0.21)]), 14)
		for i in (2 if c < 3 else 3):
			k.lathe("m.rope", PackedVector2Array([V(g * 1.03, y + 0.045 + 0.034 * i), V(g * 1.08, y + 0.052 + 0.034 * i), V(g * 1.03, y + 0.059 + 0.034 * i)]), 14)
		for i in 26:      # and what sticks out below
			var a := i * 2.39996
			var r := g * 0.92 * sqrt((i + 0.5) / 26.0)
			var l := left * (0.72 + 0.28 * fposmod(i * 0.618, 1.0))
			k.tube(key, PackedVector3Array([Vector3(cos(a) * r * 0.9, y, sin(a) * r * 0.9), Vector3(cos(a) * r * 1.35, y - l * 0.6, sin(a) * r * 1.35), Vector3(cos(a) * r * 1.6 + 0.012 * sin(i * 1.7), y - l, sin(a) * r * 1.6)]), PackedFloat32Array([0.0062, 0.0045, 0.0022]), 4)
		k.pop()
		return
	# a head of wood, or steel, and bristles
	var w: float = [0.14, 0.16, 0.21][c - 6]
	k.bx(wood, -w, y - 0.035, -0.026, w, y + 0.006, 0.026, 0.008)
	k.tube("m.brass" if c == 7 else wood, PackedVector3Array([Vector3(0, y, 0), Vector3(0, y + 0.06, 0)]), 0.019, 10, true)
	k.taper("m.black" if c == 8 else "m.reed", PackedVector2Array([V(-w * 1.05, -0.034), V(w * 1.05, -0.034), V(w * 1.05, 0.034), V(-w * 1.05, 0.034)]), y - 0.035 - left * 0.55, PackedVector2Array([V(-w * 0.96, -0.021), V(w * 0.96, -0.021), V(w * 0.96, 0.021), V(-w * 0.96, 0.021)]), y - 0.035, {"bot": true})


## round the drum, over the glass, a peg for every slab, in the slabs' own order; and on it, if there is a cage over the slab, a tag of lead. There is one
## tag more than there are cages
static func _pegs(k: Kit) -> void:
	if not k.has_part("dee_peg"):
		var p := k.part("dee_peg", 30.0)
		p.tube("m.dee_iron", PackedVector3Array([Vector3(0, 0, -0.02), Vector3(0, 0.0, 0.045), Vector3(0, 0.014, 0.058)]), 0.0048, 6, true)
		var q := k.part("dee_tag", 30.0)
		q.tube("m.rope", PackedVector3Array([Vector3(0.0, -0.075, 0.040), Vector3(-0.012, -0.03, 0.042), Vector3(0, 0.007, 0.046), Vector3(0.012, -0.03, 0.042), Vector3(0.0, -0.075, 0.040)]), 0.0016, 4)
		q.prism("m.dee_lead", PackedVector2Array([V(-0.024, 0.036), V(0.024, 0.036), V(0.024, 0.040), V(-0.024, 0.040)]), -0.150, -0.066)
	var hung := {}
	for c: Array in CAGES:
		hung[(17 if int(c[0]) == 0 else 41) + int(c[1])] = true
	hung[61] = true      # (and there is no cage over that one, or over the other)
	for i in 112:
		var row := i / 28
		var col := i % 28
		var az := 15.5 + 149.0 * ((col % 14) + 0.5) / 14.0 + (0.0 if col < 14 else 180.0)
		var xf := S.turn(az, 2.50 - 0.22 * row) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -HUB))
		k.put("dee_peg", xf)
		if bool(hung.get(i, false)):
			k.put("dee_tag", xf * Transform3D(Basis(Vector3.BACK, 0.10 * sin(i * 1.3)), Vector3.ZERO))


static func _watch(k: Kit, z: Variant) -> void:
	# the keeper's table, at the shaft's wall, beside the north door
	k.push(S.turn(340.0) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -5.68)))      # (+z away from the shaft)
	k.put(P.table(k, 1.25, 0.56, {"key": "m.dee_oak"}), Transform3D.IDENTITY)
	k.sol_box(-0.62, 0.0, -0.28, 0.62, 0.78, 0.28)
	k.put(P.open_book(k), k.at(Vector3(-0.10, 0.762, 0.06)))
	k.put(P.chair(k, "m.dee_oak", "c.maro"), k.at(Vector3(0.0, 0, 0.72), PI + 0.08))
	k.sol_cyl(k.at(Vector3(0.0, 0, 0.72)).origin, 0.22, 0.90)
	for i in 5:      # (tallies: a stick to a book that is not in its place)
		k.bx("m.pale", 0.28 + 0.042 * i, 0.760, -0.10, 0.306 + 0.042 * i, 0.768, 0.12 + 0.02 * (i % 2), 0.002, "b")
	k.lathe_at("m.pot", V(0.46, -0.16), PackedVector2Array([V(0.0, 0.762), V(0.045, 0.762), V(0.050, 0.80), V(0.040, 0.85), V(0.043, 0.855), V(0.036, 0.852), V(0.034, 0.80), V(0.0, 0.79)]), 14)
	k.pop()
	_arm(k, z, 340.0, 1.92, "NorthLamp")
	_arm(k, z, 168.0, 1.98, "SouthLamp")
	# the eighth boss, on its cloth
	k.push(S.turn(0.0) * Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.50, 0, -7.60)))
	k.bx("c.maro", -0.15, 0.0, -0.13, 0.15, 0.005, 0.13, 0.002, "b")
	k.lathe_at("m.brassl", V(0.0, 0.0), PackedVector2Array([V(0.036, 0.005), V(0.034, 0.010), V(0.024, 0.016), V(0.010, 0.019), V(0.0, 0.0195)]), 16)
	k.pop()
	_clock(k, z, "Own", S.turn(192.0, 1.95) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -HUB)), 90.0, 1.55)
	_clock(k, z, "Slow", S.turn(204.0, DOWN + 2.45) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -HUB)), 840.0, 4.2)


static func _deeds(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	# the picture: two books have changed places, and can be put right
	var pic := m.call("mat", "m.dee_pic") as ShaderMaterial
	var where := func(q: Vector2) -> Vector3:
		var x := (q.y + 0.5) * 0.052 - PIC_W * 0.5
		return back(280.0 + rad_to_deg(x / 15.52), 0.52, 0.34 + PIC_H - 0.36 * (q.x + 0.55)).origin
	var ONE := V(4, 61)
	var TWO := V(5, 118)
	var b1: Vector3 = where.call(ONE)
	var b2: Vector3 = where.call(TWO)
	var sl := Kit.new()      # (neither of them is pushed quite home: there is a line of shadow down either side)
	for q: Vector2 in [ONE, TWO]:
		sl.push(back(280.0 + rad_to_deg(((q.y + 0.5) * 0.052 - PIC_W * 0.5) / 15.52), R - 15.56, 0.34 + PIC_H - 0.36 * (q.x + 0.55)))
		for e: float in [-0.0255, 0.0255]:
			sl.quad("m.black", Vector3(e - 0.0018, -0.145, 0), Vector3(e + 0.0018, -0.145, 0), Vector3(e + 0.0018, 0.145, 0), Vector3(e - 0.0018, 0.145, 0), Vector3.BACK)
		sl.pop()
	var slits: Node3D = z.mover("Slits", sl, Transform3D.IDENTITY)
	var u: Dictionary = {}
	u = z.use(b1, "Put the two right", func(_c: Dictionary) -> bool:
		slits.visible = false
		pic.set_shader_parameter("one", V(-9, -9))
		pic.set_shader_parameter("two", V(-9, -9))
		u["off"] = true
		host.call("sound", "wood", (z.transform as Transform3D) * b1, 0.6)
		host.call("toast", "Two books", "Each goes into the other's place, and the river is a river again from one end to the other.\n\nThey had been taken out together, and were put back by somebody who was reading.", 9.0)
		return true, {"id": "right", "reach": 2.0, "name": "A picture, on the backs of books", "sub": "Two of them stand in each other's places", "shapes": [slits]})
	# the stool
	var st := S.pol(7.43, 207.5, DOWN + 0.95)
	z.use(st, "Sit under the blanket", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", (z.transform as Transform3D) * st, 0.6)
		host.call("pass_time", 1.0, "An hour", "It is a warm blanket, and somebody else has been warm in it. The sand goes by. One listens for it to stop between two grains, and once it nearly does.\n\nBy the clock on the wall it was half a minute less.", Callable())
		return true, {"id": "sit", "reach": 2.0, "name": "A stool, and a blanket", "sub": "Somebody has left it for whoever comes next", "boxes": [[st.x - 0.30, DOWN, st.z - 0.30, st.x + 0.30, DOWN + 0.52, st.z + 0.30]]})
	# a cloak from the stand by the door
	var q := Kit.new()
	q.put(_cloak(q, "c.wool"), Transform3D.IDENTITY)
	var a := TAU * 4.0 / 6.0
	var peg := S.turn(199.0, DOWN) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -6.35)) * Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a) * 0.145, 1.79, sin(a) * 0.145))
	var cloak: Node3D = z.mover("Cloak", q, peg)
	var c1: Dictionary = {}
	var c2: Dictionary = {}
	c1 = z.use(peg * Vector3(0, -0.45, 0.05), "Take a cloak", func(_c: Dictionary) -> bool:
		cloak.visible = false
		c1["off"] = true
		c2["off"] = false
		host.call("sound", "cloth", (z.transform as Transform3D) * peg.origin, 0.7)
		host.call("toast", "A cloak", "It smells of juniper, and of whoever had it last. There is a slip of paper in the sleeve: *hang it up dry*.", 7.0)
		return true, {"id": "cloak", "reach": 2.0, "name": "Cloaks by the door", "sub": "It is colder than it was upstairs", "shapes": [cloak]})
	c2 = z.use(peg.origin, "Hang up the cloak", func(_c: Dictionary) -> bool:
		cloak.visible = true
		c1["off"] = false
		c2["off"] = true
		host.call("sound", "cloth", (z.transform as Transform3D) * peg.origin, 0.7)
		return true, {"id": "cloak.back", "reach": 2.0, "name": "An empty peg", "sub": "It is quite dry", "off": true, "boxes": [[peg.origin.x - 0.09, peg.origin.y - 0.12, peg.origin.z - 0.09, peg.origin.x + 0.09, peg.origin.y + 0.10, peg.origin.z + 0.09]]})


# ------------------------------------------------------------------ the light
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.dee_moon", "energy", 1.15, 0.03)
	host.call("with_day", "p.dee_snow", "energy", 1.0, 0.05)
	z.star(z.omni(Vector3(0, 2.4, 0), PALE, 25.0, 18.0, {"att": 0.75, "shadow": true, "size": 0.12, "spec": 0.3, "fog": 1.2, "cube": true, "name": "Moons"}))
	z.star(z.omni(Vector3(0, DOWN + 0.42, 0), Color(0.90, 0.95, 0.97), 9.0, 17.0, {"att": 0.70, "shadow": true, "size": 0.06, "spec": 0.5, "fog": 2.0, "cube": true, "name": "Under"}))
	# the shade of what falls, on the end wall of every bay that has a light
	for c in range(1, 9):
		var a := baz(c)
		var run := M.Bow.new(V(0, 0), R - 0.05, a - 10.0, a + 10.0, true, 2.5)
		var mid := run.L * 0.5
		for j in 6:
			var s0 := mid - 0.6 + 0.2 * j
			var s1 := s0 + 0.2
			M.q4(k, "sh.dee_shade", [run.p(s0, 4.3, 0.0), run.p(s1, 4.3, 0.0), run.p(s1, 7.6, 0.0), run.p(s0, 7.6, 0.0)], [run.n(s0), run.n(s1), run.n(s1), run.n(s0)],
				[V(s0 - mid, 5.97 - 4.3), V(s1 - mid, 5.97 - 4.3), V(s1 - mid, 5.97 - 7.6), V(s0 - mid, 5.97 - 7.6)])
	z.bounce(Vector3(0, 3.9, 0), Vector3(33.6, 9.4, 33.6), {"energy": 0.55, "prop": 0.55, "without": ["m.brass", "m.dee_chain"]})
	z.bounce(Vector3(0, DOWN + 3.4, 0), Vector3(33.6, 8.4, 33.6), {"energy": 1.0, "prop": 0.55, "more": true, "without": ["m.brass", "m.dee_chain"]})
	for e: float in [-1.0, 1.0]:
		z.probe(Vector3(0, 4.0, e * 8.2), Vector3(32.4, 8.3, 16.4), {"off": Vector3(0, -1.9, -e * 1.4), "far": 34.0, "blend": 0.6})
		z.probe(Vector3(0, DOWN + 3.5, e * 8.2), Vector3(32.4, 7.3, 16.4), {"off": Vector3(0, -1.9, -e * 1.4), "far": 34.0, "blend": 0.6})
	z.set_meta("airs", [{"box": AABB(Vector3(-17, DOWN - 1.0, -17), Vector3(34, 8.8, 34)), "fog": 4.6, "exp": 1.5}])
