extends RefCounted
## JANG, THE NINE CHAINS. North across the river, a quarter of an hour on foot: a street that ends in a tower, and through the tower's arch stands the whole house, with nine chains
## running at it. Forty-four homes in twenty-three houses on a low bank over the river. (The bridge and what belongs to it: ls_jang.gd. HAMLETS.md section 3.)
## Image: the arch, and the house in it. Verb: strike. Material: iron. House one can enter: the bridge keepers', over the road. What nobody explains: the third board; the tune.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const F := preload("res://longsong/ls_face.gd")
const A := preload("res://longsong/ls_approach.gd")
const B := preload("res://longsong/ls_avenue.gd")
const Land := preload("res://longsong/ls_land.gd")
const Vale := preload("res://longsong/ls_vale.gd")
const Marks := preload("res://longsong/ls_marks.gd")
const Roads := preload("res://longsong/ls_roads.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const Farm := preload("res://longsong/ls_farm.gd")
const Hearth := preload("res://longsong/ls_hearth.gd")
const Jang := preload("res://longsong/ls_jang.gd")
const Way := preload("res://longsong/ls_wayside.gd")
const Life := preload("res://longsong/ls_hamlet_life.gd")
const Beasts := preload("res://longsong/ls_beasts.gd")

const STREET := [[0.0, -9.0], [1.5, -45.0], [-2.0, -92.0], [1.0, -150.0], [4.0, -178.0]]
const HALF := 2.6                  # half the street
const TREE := Vector2(-11.4, 2.6)
const FORGE := Vector2(15.6, -6.4)
const FERRY := Vector2(-17.0, 29.0)
const YEARS := Vector2(-9.4, 32.0)
const RINGS := Vector2(-3.9, -148.6)
const WASH := Vector2(13.0, 35.6)

const NOTES := [
	# the square and the street
	{"kind": "look", "id": "hollow", "name": "A stone in the paving", "say": "Stand on the stone", "sub": "It is hollow in the middle", "p": Vector3(0.0, 5.4, -5.0), "reach": 1.5, "toward": Vector3(0, 4.7, -5.0), "box": [-0.47, 4.55, -5.47, 0.47, 4.80, -4.53],
		"title": "A stone in the paving", "text": "It is worn hollow, like a stair. From here the arch holds the whole house, from the Great Gate to the last roof, with nothing left over.\n\nOne step to the left, and a tower is missing."},
	{"kind": "look", "id": "rings", "name": "A post with two rings", "say": "Look at the rings", "sub": "There is fresh straw", "rings": true, "reach": 2.0,
		"title": "Two rings in a post", "text": "The upper one is for whoever comes home. The lower one is for the mule.\n\nThey went up with the others two hundred and six years ago. The straw is from this morning."},
	{"kind": "look", "id": "ladle", "name": "A ladle on a door", "say": "Look at the ladle", "sub": "It hangs with its bowl upward", "ladle": true, "reach": 2.2,
		"title": "A ladle on a door", "text": "It hangs from the ring with its bowl upward. Nobody knocks at this door today.\n\nSomebody has put an egg into it."},
	{"kind": "look", "id": "link", "name": "A link, unfinished", "say": "Look at what is on the anvil", "sub": "It has not been closed", "forge": Vector3(0.18, 0.86, 0.10), "reach": 1.9,
		"title": "A link, unfinished", "text": "It takes nine days: one day to make it, and eight to look at it."},
	# under the arch
	{"kind": "look", "id": "pegs", "name": "Two rows of pegs", "say": "Look at the pegs", "sub": "Over, and back", "p": Vector3(1.0, 6.3, 16.2), "reach": 1.9, "toward": Vector3(1.5, 6.3, 16.2), "box": [1.40, 6.12, 15.62, 1.52, 6.48, 16.78],
		"title": "Over, and back", "text": "The upper row is moved when somebody goes over, the lower one when somebody comes back. In the evening the two are made equal, by hand.\n\nIt is two short at the moment. It is always two short. They are counted as late."},
	# the bridge
	{"kind": "look", "id": "middle", "name": "A strip of iron", "say": "Look at the strip", "sub": "It goes across the boards", "p": Vector3(0.0, 1.9, 113.2), "reach": 1.7, "toward": Vector3(0, 1.28, 113.2), "box": [-1.5, 1.22, 113.12, 1.5, 1.34, 113.28],
		"title": "The middle", "text": "This is where the two halves met, in the year 604. They were out by the breadth of a thumb.\n\nBoth sides still know which of them it was."},
	{"kind": "look", "id": "roots", "name": "Where the chains end", "say": "Look at the rings", "sub": "Four of the nine", "p": Vector3(2.5, 3.8, 208.6), "reach": 2.4, "toward": Vector3(2.45, 3.0, 210.4), "box": [2.1, 2.86, 206.0, 2.75, 5.0, 211.6],
		"title": "At the other end", "text": "The house gave the stone, and the lanterns that stand on it. The rings are Jang's own.\n\nBeside the last one somebody has scratched: *Pull here to bring the monks.*"},
	# the room of the chains
	{"kind": "look", "id": "drum", "name": "A trunk of walnut", "say": "Look at the trunk", "sub": "Nine chains go over it", "p": Vector3(3.0, 1.5, 17.2), "reach": 2.3, "toward": Vector3(2.7, 3.0, 18.1), "box": [-3.62, 2.62, 17.76, 3.62, 3.44, 18.54], "wide": 1.4,
		"title": "The trunk", "text": "It is as thick as two people can reach round. Nine grooves have been worn into it by nine chains that do not move."},
	{"kind": "look", "id": "wood", "name": "One link of wood", "say": "Look at the wooden link", "sub": "In every chain there is one", "p": Vector3(0.0, 0.85, 16.45), "reach": 2.0, "toward": Vector3(0.0, 1.15, 15.76), "box": [-0.13, 0.98, 15.55, 0.13, 1.34, 15.96],
		"title": "One link of wood", "text": "It is newer than the others. It carries what they carry."},
	{"kind": "look", "id": "old", "name": "A box of links", "say": "Look into the box", "sub": "They are of walnut", "p": Vector3(-3.1, 0.55, 16.95), "reach": 1.9, "toward": Vector3(-3.55, 0.05, 16.95), "box": [-3.80, -0.40, 16.50, -3.30, 0.16, 17.42],
		"title": "Twenty-seven links", "text": "Each has the year burnt in, in which it was taken out: the first 611, the last 793. They have hung in a bridge, under yaks.\n\nThere is not a mark on them."},
	{"kind": "look", "id": "holes", "name": "Holes in the rock", "say": "Look at the holes", "sub": "Over each ring there are some", "p": Vector3(-0.75, 0.75, 15.9), "reach": 2.6, "toward": Vector3(-0.75, 0.52, 14.8), "box": [-1.62, 0.38, 14.55, 1.62, 0.72, 15.05], "wide": 0.9,
		"title": "Holes in the rock", "text": "Over the middle ring there is one, over the first there are two, over the last three. Somebody has drilled them with a nail, and not in a day."},
	{"kind": "look", "id": "shirt", "name": "On the fifth chain", "say": "Look at the fifth chain", "sub": "It is Manḍē", "p": Vector3(0.35, 2.1, 19.15), "reach": 2.1, "toward": Vector3(0.0, 3.1, 19.3), "box": [-0.14, 2.62, 18.55, 0.14, 3.62, 19.90],
		"title": "On the fifth chain", "text": "A shirt and two stockings. They drip."},
	{"kind": "look", "id": "sacks", "name": "Nine sacks", "say": "Look at the sacks", "sub": "For the house", "p": Vector3(0.0, 0.75, 19.05), "reach": 1.8, "toward": Vector3(0.0, 0.5, 19.6), "box": [-1.20, -0.40, 19.36, 1.20, 0.92, 19.92],
		"title": "Nine sacks", "text": "Barley, for the tithe. This is the driest room in Jang, and so they stand in here.\n\nTwo are wet at one corner."},
	# the keepers'
	{"kind": "look", "id": "bells", "name": "Nine small bells", "say": "Look at the bells", "sub": "Each hangs on a thread", "p": Vector3(1.4, 10.3, 19.3), "reach": 2.0, "toward": Vector3(1.85, 10.6, 19.3), "box": [1.76, 10.54, 18.02, 1.90, 10.80, 20.58],
		"title": "Nine bells", "text": "The threads go down through the floor. When somebody crosses the bells stir, one after another. A goat is two.\n\nBad news is said to be all nine at once."},
	{"kind": "look", "id": "bed", "name": "A bed", "say": "Look at the bed", "sub": "It is made", "p": Vector3(-3.7, 9.75, 13.75), "reach": 1.9, "toward": Vector3(-3.9, 9.2, 13.1), "box": [-5.02, 8.77, 12.55, -2.88, 9.32, 13.52],
		"title": "A bed", "text": Hearth.BED},
	{"kind": "look", "id": "cord", "name": "A cord on a nail", "say": "Look at the cord", "sub": "Beside the door", "p": Vector3(-4.75, 10.2, 18.70), "reach": 1.6, "toward": Vector3(-5.1, 10.1, 18.70), "box": [-5.13, 9.62, 18.62, -5.05, 10.42, 18.78],
		"title": "A cord", "text": "It has sixty knots in it. It hangs where in other houses one hangs the key."},
	{"kind": "look", "id": "bowls", "name": "Three bowls", "say": "Look at the table", "sub": "Two people live here", "p": Vector3(-2.9, 9.45, 17.3), "reach": 1.9, "toward": Vector3(-2.8, 9.12, 17.85), "box": [-3.35, 9.08, 17.60, -2.35, 9.42, 18.12],
		"title": "Three bowls", "text": "The third is for whoever has just come over, and is looking at their own hands."},
	# by the river
	{"kind": "look", "id": "years", "name": "A post with cuts", "say": "Look at the cuts", "sub": "Where the river has been", "years": true, "reach": 2.0,
		"title": "Where the river has been", "text": "Every cut has a year. 340 is the lowest: it hardly rained.\n\nThe highest is over one's head. It has no year yet."},
	{"kind": "look", "id": "ferry", "name": "A boat, upside down", "say": "Look up into the boat", "sub": "It has been a roof for a long time", "p": Vector3(-17.0, 0.95, 28.2), "reach": 3.2, "toward": Vector3(-17.0, 1.7, 29.2), "ferry": true,
		"title": "The ferry", "text": "It has been a roof since the bridge was finished. It is tarred every spring, the outside and the inside.\n\nThe oars hang where one could find them in the dark."},
]
const HOLDS := [
	{"is": "coffer", "id": "jan.keepers", "p": Vector3(3.2, 8.77, 20.95), "yaw": 180.0, "w": 1.0, "d": 0.5, "h": 0.5, "name": "The keepers' chest", "sub": "It is not locked", "says": "Everything in it has been given to them by people who had got across.",
		"in": [{"name": "On top", "sub": "This year's", "with": [["apricots", 2], ["scarf", 1], ["cheese", 1]]}, {"name": "Under that", "sub": "Last year's, and the one before", "with": [["beads", 1], ["honey", 1], ["lens", 1]]}]},
	{"is": "basket", "id": "jan.smith", "p": Vector3(14.2, 4.72, -10.55), "yaw": 300.0, "w": 0.5, "d": 0.42, "h": 0.32, "name": "What people have brought", "sub": "To be mended, some day", "says": "A key without its lock, a gear that somebody found, a valve. Not one of them says for what.",
		"in": [{"name": "In the basket", "sub": "The smith's own word is *later*", "with": [["key", 1], ["gear", 1], ["valve", 1]]}]},
]
const LIES := [
	["apricots", -2.62, 9.11, 18.10, 30.0, "Beside the third bowl", 1],
	["flag", 1.10, 2.89, 207.4, 70.0, "It has come down off the chains", 1],
]
const HINTS := {}
const LINES := {}

## whose the houses are, and what is said through the door
const SAID := {
	"w0": ["The weaver's", ["\"Come in, come in.\" The door is barred. \"Oh. Then do not.\"", "The loom goes on. It was the loom that spoke, one could almost think."]],
	"w1": ["A house with a court", ["\"If it is the yeast, put it on the sill. If it is my brother, I am out.\""]],
	"w2": ["A narrow house", ["\"One moment, I am on the stairs.\" It is a ladder. One hears every rung, and then every rung again."]],
	"w3": ["The house of the two sisters", ["\"She will go.\"\n\n\"She will go.\"\n\nNobody goes."]],
	"w4": ["The ferryman's", ["\"No crossing today.\" It has been said at this door for a hundred and ninety-three years."]],
	"w5": ["The goatherd's", ["\"Eleven?\" somebody asks. One says yes. \"Good.\""]],
	"w6": ["A low door", ["\"Duck,\" says a voice, too late for whoever it was said to first."]],
	"w7": ["The last house", ["\"Going, or coming?\" One says which. \"Then shut the gate after you.\" It is said to both."]],
	"e0": ["The smith's", ["\"I am at the forge.\" It comes from inside. \"I have forgotten something. I do not know what.\""]],
	"e1": ["A house with a loft", ["Somebody is learning an instrument with strings. They have got as far as the second finger."]],
	"e2": ["A tall house", ["Behind the door nine people stop eating. Nobody says anything. After a time they go on."]],
	"e4": ["A house with a green sill", ["\"He has gone over.\" That is said here of people who have crossed the bridge, and of nobody else."]],
	"e5": ["The basket maker's", ["\"They hang outside. Take one, and put what you like on the step.\" There are no baskets, and a good deal on the step."]],
	"e6": ["A house with a new door", ["\"It sticks,\" says somebody, pulling. It does."]],
	"e7": ["A door", ["\"We gave last week.\" A pause. \"You are not from the house. Then we have some left.\""]],
	"r0": ["A house with its back to the river", ["\"We do not hear it any more,\" somebody shouts. \"What?\""]],
	"r2": ["The rope maker's", ["\"The bridge is outside. Everybody asks.\""]],
	"r4": ["A house on the bank", ["\"If it is about the smell, that is the tar. If it is about the other smell, that is my father's cheese.\""]],
	"r5": ["A door", ["\"Is it raining at the other end?\" It is a hundred and eighty-four metres away."]],
}


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	Vale.materials(m)
	Farm.materials(m)
	Way.materials(m)
	A.materials(m)
	Jang.materials(m)
	Marks.far_materials(m)
	LsMats.variant(m, "m.plank", "ja.tar", {"lib": "wood.tarred", "tile": 1.5, "tint": "e8e0d8", "gain": 1.25, "spec": 0.5, "nscale": 0.8})
	LsMats.variant(m, "m.wall", "ja.lime", {})


## the middle of the street at a height of the map
static func mid(zz: float) -> float:
	for i in STREET.size() - 1:
		var a: Array = STREET[i]
		var b: Array = STREET[i + 1]
		if zz <= float(a[1]) and zz >= float(b[1]):
			return lerpf(a[0], b[0], (zz - float(a[1])) / (float(b[1]) - float(a[1])))
	return 0.0 if zz > -9.0 else 4.0


static func lots() -> Array:
	var o: Array = []
	# along the street: [id, z, w, d, how far it stands back, what is upstairs, more]
	for q: Array in [["w0", -20.5, 10.5, 8.5, 0.3, "left", {"smoke": true}], ["w1", -37.0, 11.5, 8.0, 4.8, "left", {"court": 5.2, "logs": 0.9}], ["w2", -53.0, 9.0, 8.6, 0.1, "full", {"third": "left", "flag": true}], ["w3", -70.0, 12.0, 8.0, 4.4, "left", {"court": 4.8, "smoke": true, "door": -1.6}],
			["w4", -88.0, 10.0, 8.6, 0.3, "back", {"smoke": true}], ["w5", -105.5, 11.0, 9.0, 5.0, "left", {"court": 5.4, "cabin": true}], ["w6", -123.5, 9.0, 8.0, 0.6, "left", {}], ["w7", -140.5, 11.0, 8.5, 3.8, "left", {"court": 4.2, "smoke": true, "flag": true}],
			["e0", -24.5, 10.0, 8.0, 0.3, "right", {}], ["e1", -40.5, 10.5, 8.6, 4.8, "right", {"court": 5.2, "cabin": true, "smoke": true}], ["e2", -57.0, 9.5, 8.4, 0.1, "full", {"third": "right", "smoke": true}], ["e3", -73.5, 11.5, 8.4, 4.4, "right", {"court": 4.8, "door": 1.4, "flag": true, "lit": 1.0}],
			["e4", -91.0, 9.6, 8.6, 0.3, "right", {}], ["e5", -108.0, 11.0, 8.4, 4.6, "right", {"court": 5.0, "smoke": true}], ["e6", -125.5, 10.0, 8.2, 0.5, "back", {}], ["e7", -142.5, 10.5, 8.6, 4.0, "right", {"court": 4.4, "cabin": true}]]:
		var e := -1.0 if (q[0] as String).begins_with("w") else 1.0
		var x := mid(q[1]) + e * (HALF + 1.2 + float(q[4]) + float(q[3]) * 0.5)
		var turn := 4.0 * (F.rnd(int(absf(q[1])), 3) - 0.5)
		o.append({"id": q[0], "at": [x, q[1]], "az": (90.0 if e < 0.0 else 270.0) + turn, "w": q[2], "d": q[3], "up": q[5], "seed": hash(q[0]) & 0xfff}.merged(q[6]))
	# along the bank, with their backs to the river
	for q: Array in [["r0", -29.0, 3.0, 10.5, 8.0, "back", {"smoke": true}], ["r1", -44.5, 3.4, 9.5, 8.0, "left", {}], ["r2", -60.0, 3.8, 11.0, 8.2, "u", {"flag": true}], ["r3", -76.0, 2.4, 10.0, 8.0, "back", {"smoke": true}],
			["r4", 31.0, 3.0, 11.0, 8.0, "right", {"flag": true}], ["r5", 46.5, 2.4, 9.5, 8.0, "back", {"smoke": true}], ["r6", 61.5, -1.4, 10.5, 8.0, "left", {}]]:
		o.append({"id": q[0], "at": [q[1], q[2]], "az": 6.0 * (F.rnd(int(absf(q[1])), 4) - 0.5), "w": q[3], "d": q[4], "up": q[5], "seed": hash(q[0]) & 0xfff}.merged(q[6]))
	for q: Dictionary in o:
		if SAID.has(q["id"]):
			q["name"] = SAID[q["id"]][0]
			q["knock"] = SAID[q["id"]][1]
	o[11]["name"] = "The house with the ladle"
	o[11]["knock"] = ["One's hand has gone up by itself. One takes it down again."]
	return o


static func lot(id: String) -> Dictionary:
	for q: Dictionary in lots():
		if q["id"] == id:
			return q
	return {}


## as the house sees it from its terrace
static func far() -> Dictionary:
	return {"lots": lots().map(func(q: Dictionary) -> Array: return [q["at"][0], q["at"][1], q["az"], q["w"], q["d"], 5.4 if q.get("third", "") == "" else 8.2]), "mark": [0.0, 113.2, 180.0]}


static func placed(row: Dictionary) -> Dictionary:
	# (it knows the ground only once it is built: `spots`, which `build` fills)
	for q: String in ["rings", "ladle", "forge", "years", "ferry"]:
		if row.has(q):
			return spots.get(row["id"], {})
	return {}


static var spots := {}


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	Land.load_data()
	var bare := Vale.Ground.new()
	bare.c = z.transform.origin
	var all := lots()
	var lie := Farm.levels(all, func(x: float, zz: float) -> float: return Jang.ground(x, zz, bare.raw(x, zz)))
	var g := Vale.ground(z, {"shape": func(x: float, zz: float, y: float) -> float: return lie.call(x, zz, Jang.ground(x, zz, y))})
	var line := PackedVector2Array()
	for q: Array in STREET:
		line.append(V(q[0], q[1]))
	# what is trodden, and what is paved
	Farm.paved(k, g, line, HALF, {"key": "fm.cobble", "crown": 0.06})
	Farm.drape(k, g, "fm.cobble", square(), 0.055)
	g.yard(square(), 0.9)
	for w: Array in lanes():
		var l := PackedVector2Array()
		for q: Array in w[1]:
			l.append(V(q[0], q[1]))
		g.tread(l, w[0], w[2])
	# houses, their courts, what stands about in them
	for q: Dictionary in all:
		var h := Farm.house(z, k, g, "jang", q)
		if q.has("court"):
			Farm.court(k, g, "jang", q, q["court"], {"gate": float(q.get("door", 0.0)) * 0.4 + (1.6 if (q["id"] as String).begins_with("w") else -1.6)})
		_about(z, k, g, q, h)
	_strings(k, g)
	Jang.build(z, k, g)
	_square(z, k, g)
	_forge(z, k, g)
	_ferry(k, g)
	_shore(z, k, g)
	_rings(k, g)
	_gardens(k, g)
	_fields(k, g)
	_trees(k, g)
	_stones(z)
	k.bx("fm.iron", -1.5, Jang.deck(113.2) - 0.002, 113.15, 1.5, Jang.deck(113.2) + 0.036, 113.25, 0.004, "b")
	Vale.waymark(z, k, g, V(-5.6, 217.0), 90.0)
	g.lay()
	Vale.meadow(g, k, 104.0, {"h": 0.15})
	z.set_meta("wet", -1.3)
	(z.get("host") as Node).call("with_day", "fm.pane", "energy", 0.0, 0.9)
	_living(z, g)


# ------------------------------------------------------------------ ways
static func square() -> PackedVector2Array:
	return PackedVector2Array([V(-15.5, -8.0), V(-8.0, -11.0), V(8.0, -11.0), V(12.0, -9.6), V(12.0, -3.0), V(17.5, -2.0), V(17.0, 7.0), V(13.0, 11.4), V(-13.0, 11.4), V(-17.0, 7.0)])


## [half breadth, line, how bare]
static func lanes() -> Array:
	return [[1.5, [[-14.0, -5.6], [-34.0, -7.4], [-60.0, -6.0], [-88.0, -9.0], [-128.0, -16.0]], 0.9], [1.5, [[17.0, -4.6], [40.0, -7.2], [66.0, -9.0], [92.0, -12.0], [130.0, -20.0]], 0.9],
		[2.2, [[4.0, -176.0], [8.0, -210.0], [12.0, -238.0]], 1.0], [1.2, [[6.85, 22.4], [6.0, 26.0], [-4.0, 28.0], [-16.0, 27.0], [-26.0, 31.0]], 0.9], [1.0, [[6.0, 26.0], [9.0, 31.0], [13.0, 34.0]], 0.9],
		[1.7, [[0.0, 212.0], [2.0, 236.0], [9.0, 254.0]], 1.0], [1.1, [[-1.0, 213.0], [-3.4, 217.0]], 0.9], [0.9, [[-34.0, -7.4], [-37.0, -40.0], [-36.0, -92.0]], 0.7], [0.9, [[40.0, -7.2], [39.0, -46.0], [41.0, -96.0]], 0.7]]


static func ways() -> Array:
	var o: Array = [STREET.duplicate(), [[0.0, 11.6], [0.0, -9.0]], [[0.0, 11.6], [0.0, 21.4], [0.0, 113.0], [0.0, 205.0], [0.0, 212.0]], [[-14.0, -5.6], [0.0, -5.0], [17.0, -4.6]], [[-9.0, 0.4], [0.0, -1.0], [9.0, 3.0]],
		[[0.0, 9.4], [6.85, 10.6], [6.85, 22.4], [3.55, 23.0], [3.55, 19.4], [2.6, 17.4], [0.0, 17.2], [-2.6, 17.4]], [[-1.0, 9.4], [-6.14, 9.6], [-6.14, 18.8], [-6.0, 19.5], [-4.4, 19.4], [-2.2, 19.6]]]
	for w: Array in lanes():
		o.append(w[1])
	for q: Dictionary in lots():
		var d := Farm.door_of(q, 1.0)
		var z0: float = q["at"][1]
		if (q["id"] as String).begins_with("r"):
			o.append([[d[0], d[1]], [d[0], -6.6]])
		elif q.has("court"):
			var gx := float(q.get("door", 0.0)) * 0.4 + (1.6 if (q["id"] as String).begins_with("w") else -1.6)
			var a := Farm.ground_of(q, gx, float(q["d"]) * 0.5 + 1.6)
			var b := Farm.ground_of(q, gx, float(q["d"]) * 0.5 + float(q["court"]) + 1.0)
			o.append([[d[0], d[1]], [a.x, a.y], [b.x, b.y], [mid(b.y), b.y]])
		else:
			o.append([[d[0], d[1]], [mid(z0), d[1]]])
	return o


static func homes() -> Array:
	return lots().map(func(q: Dictionary) -> Array: return Farm.door_of(q, 1.0).slice(0, 2) + [q["az"], 2, q.get("name", "")])


static func away() -> Array:
	return [[12.0, -238.0], [-128.0, -16.0], [130.0, -20.0], [9.0, 254.0]]


## where one can walk (the test's question)
static func walked() -> PackedVector2Array:
	return PackedVector2Array([V(-90, -165), V(90, -165), V(95, 20), V(30, 32), V(16, 200), V(16, 235), V(-16, 235), V(-16, 200), V(-40, 40), V(-95, 20)])


# ------------------------------------------------------------------ about the houses
static func _about(z: Node3D, k: Kit, g: Variant, q: Dictionary, h: Dictionary) -> void:
	var s: int = q["seed"]
	var fr: Transform3D = h["fr"]
	var hd := float(q["d"]) * 0.5
	var hw := float(q["w"]) * 0.5
	var dx: float = q.get("door", 0.0)
	var on := func(x: float, zz: float, yaw: float) -> Transform3D:
		var p := fr * Vector3(x, 0, zz)
		return Transform3D(fr.basis * Basis(Vector3.UP, yaw), Vector3(p.x, float(g.call("at", p.x, p.z)), p.z))
	var side := -1.0 if dx > 0.3 or s % 2 == 0 and dx > -0.3 else 1.0      # (at which hand of the door there is room)
	k.put(Farm.bench(k, 1.5), on.call(dx + side * 2.0, hd + 0.42, 0.0))
	var b: Transform3D = on.call(dx + side * 2.0, hd + 0.42, 0.0)
	k.push(b)
	k.sol_box(-0.76, -0.1, -0.2, 0.76, 0.45, 0.2)
	k.pop()
	if q["id"] == "e3":      # the ladle
		var p := fr * Vector3(dx + 0.30, 1.40, hd + 0.075)
		k.put(ladle(k), Transform3D(fr.basis, p))
		spots["ladle"] = {"p": fr * Vector3(dx + 0.30, 1.30, hd + 0.55), "toward": p, "box": _box(fr, dx + 0.20, 1.02, hd + 0.02, dx + 0.40, 1.46, hd + 0.16)}
	if q.has("court"):
		var out: float = q["court"]
		k.put(Farm.trough(k, 1.7), on.call(-side * (hw - 1.4), hd + out - 0.75, 0.0))
		var t: Transform3D = on.call(-side * (hw - 1.4), hd + out - 0.75, 0.0)
		k.push(t)
		k.sol_box(-0.9, -0.2, -0.32, 0.9, 0.5, 0.32)
		k.pop()
		k.put(Farm.hay(k, s % 3, 0.9), on.call(-side * (hw - 1.1), hd + 1.2, s * 0.7))
		k.put(Farm.logs(k, 1.6, 3 + s % 3, s % 3), on.call(side * (hw - 0.55), hd + out * 0.5, -side * PI * 0.5))
		if s % 3 == 0:
			var a := fr * Vector3(-hw + 0.7, 2.05, hd + out * 0.62)
			var c := fr * Vector3(hw - 0.7, 2.05, hd + out * 0.62)
			Farm.washing(k, a, c, s)
			for p: Vector3 in [a, c]:
				k.tube("fm.grey", PackedVector3Array([Vector3(p.x, float(g.call("at", p.x, p.z)) - 0.2, p.z), p + Vector3(0, 0.08, 0)]), 0.045, 7, true)
	elif s % 2 == 0:
		k.put(Farm.logs(k, 1.6, 4, s % 3), on.call(-side * (hw - 1.1), hd + 0.24, 0.0))
	else:
		k.put(Farm.ladder(k, 2.9), on.call(-side * (hw - 0.9), hd + 0.80, 0.0))


static func _box(fr: Transform3D, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Array:
	var b := AABB(fr * Vector3(x0, y0, z0), Vector3.ZERO)
	for i in 8:
		b = b.expand(fr * Vector3(x1 if i & 1 else x0, y1 if i & 2 else y0, z1 if i & 4 else z0))
	return [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]


static func ladle(k: Kit) -> String:
	var nm := "ja_ladle"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 40.0)
	q.tube("m.pale", PackedVector3Array([Vector3(0, 0.02, 0.02), Vector3(0, -0.05, 0.012), Vector3(0, -0.22, 0.008), Vector3(0, -0.29, 0.02)]), [0.008, 0.010, 0.010, 0.013], 7, true)
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.355, 0.055)))
	q.lathe("m.pale", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.006), V(0.050, 0.030), V(0.056, 0.062), V(0.051, 0.063), V(0.045, 0.034), V(0.0, 0.010)]), 14)
	q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 1.25, 1.0)), Vector3(0, 0.040, 0)))
	q.ball("fm.chalk", Vector3.ZERO, 0.022, 10)
	q.pop()
	q.pop()
	return nm


## lines of flags from roof to roof, over the street
static func _strings(k: Kit, _g: Variant) -> void:
	for q: Array in [["w0", "e0", 0.8], ["w2", "e2", 1.0], ["w4", "e4", 0.9], ["w6", "e6", 0.9]]:
		var a := lot(q[0])
		var b := lot(q[1])
		var pa := Farm.ground_of(a, 0.0, float(a["d"]) * 0.5 - 0.5)
		var pb := Farm.ground_of(b, 0.0, float(b["d"]) * 0.5 - 0.5)
		var ha := 5.6 if a["up"] != "full" else 8.2
		var hb := 5.6 if b["up"] != "full" else 8.2
		Farm.flags(k, Vector3(pa.x, 4.5 + ha + 0.7, pa.y), Vector3(pb.x, 4.5 + hb + 0.7, pb.y), q[2])


# ------------------------------------------------------------------ the square
static func _square(z: Node3D, k: Kit, g: Variant) -> void:
	# the stone one stands on
	var y: float = float(g.call("at", 0.0, -5.0)) + 0.055
	k.lathe_at("m.chis", V(0, -5.0), PackedVector2Array([V(0.0, y + 0.012), V(0.16, y + 0.016), V(0.28, y + 0.030), V(0.38, y + 0.050), V(0.45, y + 0.048), V(0.47, y - 0.05)]), 22)
	# an apricot, and a seat round it
	var ty: float = g.call("at", TREE.x, TREE.y)
	k.put(Flora.apricot(k, 1), Transform3D(Basis(Vector3.UP, 0.8).scaled(Vector3(1.25, 1.25, 1.25)), Vector3(TREE.x, ty, TREE.y)))
	k.put(Flora.petals(k, 1, 3.4, 170), Transform3D(Basis.IDENTITY, Vector3(TREE.x + 0.5, ty + 0.075, TREE.y + 0.3)))
	k.arc("m.chis", Vector3(TREE.x, 0, TREE.y), 1.05, 1.55, 0.0, TAU, ty + 0.46, 0.09, 24, {"under": true, "edge": true})
	k.arc("fm.dry", Vector3(TREE.x, 0, TREE.y), 1.12, 1.45, 0.0, TAU, ty + 0.38, 0.55, 24, {"edge": true})
	k.flat("fm.soil", _ring(TREE, 1.13, 16), ty + 0.24, true)
	k.sol_cyl(Vector3(TREE.x, ty - 0.2, TREE.y), 1.52, 0.66)
	g.call("keep", _ring(TREE, 1.7, 12), 0.1)
	# two benches before the tower, for those who wait
	for x: float in [-4.0, 4.0]:
		var b := Vector3(x, float(g.call("at", x, 10.9)), 10.9)
		k.put(Farm.bench(k, 2.2), k.at(b, PI))
		k.sol_box(x - 1.1, b.y - 0.1, 10.7, x + 1.1, b.y + 0.45, 11.1)
	# a cart that has got as far as this
	var c := Vector3(12.4, float(g.call("at", 12.4, 7.4)) + 0.05, 7.4)
	k.put(Way.cart(k), k.at(c, 2.5))
	Way._cart_firm(k, c, 2.5)
	k.push(k.at(c, 2.5))
	for i in 4:
		k.put(Way.sack(k, "c.wool" if i % 2 == 0 else "c.grey"), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.1 * i), Vector3(-0.26 + 0.52 * (i % 2), 0.71 + 0.0, -0.45 + 0.85 * (i / 2))))
	k.pop()
	# wood for the winter that is over
	for i in 3:
		k.put(Farm.logs(k, 1.6, 5 - i, i), Transform3D(Basis(Vector3.UP, 0.10), Vector3(-15.2 + 1.66 * i, float(g.call("at", -14.0, 9.4)), 9.3 - 0.16 * i)))
	k.sol_box(-16.0, 4.0, 8.9, -11.0, 5.9, 9.7)
	z.call("lit", z.call("omni", Vector3(0.0, 7.3, 11.4), Color(1.0, 0.72, 0.42), 1.0, 9.0, {"att": 1.1, "name": "SquareLamp", "shadow": false}), "night", 0.0)


static func _ring(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in n:
		o.append(c + V(sin(-TAU * i / n), -cos(-TAU * i / n)) * r)
	return o


# ------------------------------------------------------------------ the smithy
static func _forge(z: Node3D, k: Kit, g: Variant) -> void:
	var host: Node = z.get("host")
	var y: float = g.call("at", FORGE.x, FORGE.y)
	var fr := Transform3D(Basis(Vector3.UP, P.face(270.0)), Vector3(FORGE.x, y, FORGE.y))      # (+z looks at the square)
	g.call("keep", PackedVector2Array([V(FORGE.x - 2.6, FORGE.y - 3.4), V(FORGE.x - 2.6, FORGE.y + 3.4), V(FORGE.x + 2.6, FORGE.y + 3.4), V(FORGE.x + 2.6, FORGE.y - 3.4)]), 0.2)
	k.push(fr)
	k.flat("fm.flag", F.box(-3.3, -2.5, 3.3, 2.5), 0.085, true)
	k.bx("m.gran", -3.4, -0.4, 2.45, 3.4, 0.085, 2.62, 0.02, "b")
	k.sol_box(-3.4, -0.5, -2.6, 3.4, 0.085, 2.62)
	# three walls, the side ones half as long
	for q: Array in [[V(-3.4, -2.5), V(3.4, -2.5), 2.75, V(0, -9)], [V(3.4, -2.5), V(3.4, -0.4), 2.75, V(9, 0)], [V(-3.4, -0.4), V(-3.4, -2.5), 2.75, V(-9, 0)]]:
		var o := M.Flat.new(q[0], q[1], q[3])
		M.wall(k, "fm.river", o, 0.42, -0.4, q[2], [], {"solid": true, "back": true, "backkey": "fm.dry", "cap": "m.gran"})
	# posts, a roof of one slope with stones on it
	for x: float in [-3.25, 0.0, 3.25]:
		k.tube("m.beam", PackedVector3Array([Vector3(x, 0.0, 2.32), Vector3(x, 2.62, 2.32)]), [0.12, 0.10], 8)
		k.lathe_at("m.gran", V(x, 2.32), PackedVector2Array([V(0.2, -0.1), V(0.19, 0.20), V(0.0, 0.20)]), 8)
		k.sol_cyl(Vector3(x, 0, 2.32), 0.14, 2.6)
	k.bx("m.beamd", -3.6, 2.60, 2.20, 3.6, 2.80, 2.44, 0.012, "")
	k.bx("m.beamd", -3.6, 3.36, -2.44, 3.6, 3.54, -2.22, 0.012, "")
	var a := Vector3(-3.95, 2.72, 3.05)
	var b := Vector3(3.95, 2.72, 3.05)
	var c := Vector3(3.95, 3.70, -3.0)
	var d := Vector3(-3.95, 3.70, -3.0)
	var n := (b - a).cross(d - a).normalized()
	n = n if n.y > 0.0 else -n
	var up := Vector3(0, 0.09, 0)
	M.q4(k, "fm.shingle", [a + up, b + up, c + up, d + up], [n, n, n, n], [V(0, 0), V(7.9, 0), V(7.9, -6.1), V(0, -6.1)])
	M.q4(k, "m.plank", [a, b, c, d], [-n, -n, -n, -n], [V(0, 0), V(7.9, 0), V(7.9, -6.1), V(0, -6.1)])
	for q: Array in [[a, b, Vector3.BACK], [c, d, Vector3.FORWARD], [b, c, Vector3.RIGHT], [d, a, Vector3.LEFT]]:
		k.quad("m.beamd", q[0], q[1], (q[1] as Vector3) + up, (q[0] as Vector3) + up, q[2])
	for j in 3:
		var m := a.lerp(d, 0.14 + 0.33 * j) + up
		k.bx("m.beamd", -3.85, m.y, m.z - 0.045, 3.85, m.y + 0.055, m.z + 0.045, 0.0, "b")
		for i in 6:
			k.put(Farm.stone(k, (i + j) % 4, 0.17), Transform3D(Basis(Vector3.UP, i * 2.1 + j), Vector3(-3.2 + 1.25 * i + 0.2 * j, m.y + 0.07, m.z - 0.13)))
	for i in 6:
		var x := -3.3 + 1.32 * i
		k.tube("m.beam", PackedVector3Array([Vector3(x, 2.70, 2.98), Vector3(x, 3.64, -2.92)]), 0.055, 6, true)
	# the hearth, its hood, and the coals
	k.bx("fm.river", -2.55, 0.0, -2.0, -0.95, 0.82, -0.70, 0.03, "b")
	k.bx("m.gran", -2.62, 0.82, -2.05, -0.88, 0.92, -0.62, 0.02)
	k.sol_box(-2.62, 0.0, -2.1, -0.88, 0.92, -0.62)
	k.taper("ja.lime", F.box(-2.55, -2.08, -0.95, -0.85), 1.75, F.box(-2.05, -2.05, -1.45, -1.55), 3.2, {"top": false})
	for i in 16:
		var t := i * 2.4
		var r := 0.085 * sqrt(i)
		k.put(Farm.stone(k, i % 4, 0.055, "o.dark"), Transform3D(Basis(Vector3.UP, t), Vector3(-1.75 + r * cos(t), 0.93, -1.35 + r * 0.8 * sin(t))))
	k.lathe_at("g.wax", V(-1.75, -1.35), PackedVector2Array([V(0.17, 0.935), V(0.10, 0.962), V(0.0, 0.968)]), 12)
	k.put(P.flame(k, 0.10, 0.17, "flame.b"), k.at(Vector3(-1.72, 0.95, -1.33)))
	var glow: OmniLight3D = z.call("omni", fr * Vector3(-1.70, 1.28, -1.15), Color(1.0, 0.50, 0.22), 0.8, 5.0, {"att": 1.2, "name": "ForgeFire", "size": 0.1})
	z.call("tick", func(_dt: float) -> void:
		var t := Time.get_ticks_msec() * 0.001
		glow.light_energy = 0.62 + 0.10 * sin(t * 7.1) + 0.07 * sin(t * 12.3 + 1.0))
	# bellows: two boards and a hide
	k.push(k.at(Vector3(-3.0, 0.86, -1.35), PI * 0.5))
	for e: float in [0.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.16 * e), Vector3(0, 0.10 * e, 0)))
		k.prism("m.plank", PackedVector2Array([V(-0.06, 0.32), V(0.06, 0.32), V(0.24, -0.30), V(0.0, -0.42), V(-0.24, -0.30)]) if e < 0.5 else PackedVector2Array([V(-0.06, 0.32), V(0.06, 0.32), V(0.24, -0.30), V(0.0, -0.42), V(-0.24, -0.30)]), 0.0, 0.03, {"bot": true})
		k.pop()
	k.tube("c.felt", PackedVector3Array([Vector3(-0.20, 0.07, -0.28), Vector3(0.20, 0.07, -0.28)]), 0.075, 8, true)
	k.pop()
	# the anvil on its stump, with what is on it
	k.lathe_at("fm.bark", V(0.18, 0.10), PackedVector2Array([V(0.27, 0.08), V(0.24, 0.30), V(0.25, 0.56)]), 14)
	k.lathe_at("fm.cut", V(0.18, 0.10), PackedVector2Array([V(0.25, 0.56), V(0.0, 0.565)]), 14)
	k.taper("fm.iron", F.box(0.04, -0.06, 0.32, 0.26), 0.56, F.box(0.10, 0.02, 0.26, 0.18), 0.66, {"top": false})
	k.taper("fm.iron", F.box(0.10, 0.02, 0.26, 0.18), 0.66, F.box(-0.02, 0.0, 0.36, 0.20), 0.76, {})
	k.bx("fm.iron", -0.04, 0.76, -0.01, 0.38, 0.845, 0.21, 0.006, "b")
	k.tube("fm.iron", PackedVector3Array([Vector3(0.37, 0.80, 0.10), Vector3(0.50, 0.815, 0.10), Vector3(0.62, 0.835, 0.10)]), [0.045, 0.034, 0.008], 10, true)
	k.sol_cyl(Vector3(0.18, 0.0, 0.10), 0.30, 0.86)
	var pts := PackedVector3Array()
	for i in 11:      # (it is still open)
		var t := lerpf(0.55, TAU - 0.55, i / 10.0)
		pts.append(Vector3(0.18 + 0.115 * cos(t), 0.863 + (0.05 if i == 0 else 0.0), 0.10 + 0.062 * sin(t)))
	k.tube("fm.iron", pts, 0.0175, 8, true)
	spots["link"] = {"p": fr * Vector3(0.18, 1.35, 0.55), "toward": fr * Vector3(0.18, 0.86, 0.10), "box": _box(fr, 0.02, 0.84, 0.0, 0.34, 0.94, 0.20)}
	# water, hammers, a chain that is being looked at
	k.lathe_at("m.plank", V(1.35, -0.7), PackedVector2Array([V(0.27, 0.08), V(0.33, 0.62), V(0.30, 0.62), V(0.28, 0.45)]), 16)
	k.lathe_at("w.still", V(1.35, -0.7), PackedVector2Array([V(0.30, 0.52), V(0.0, 0.52)]), 16)
	for q in [0.16, 0.50]:
		k.lathe_at("fm.iron", V(1.35, -0.7), PackedVector2Array([V(0.285 + 0.11 * q, q), V(0.297 + 0.11 * q, q + 0.005), V(0.300 + 0.11 * q, q + 0.045), V(0.290 + 0.11 * q, q + 0.05)]), 16)
	k.sol_cyl(Vector3(1.35, 0, -0.7), 0.34, 0.64)
	k.bx("m.timb", 0.4, 1.62, -2.08, 2.9, 1.70, -2.02, 0.005, "n")
	for i in 7:
		var x := 0.6 + 0.35 * i
		k.tube("m.pale", PackedVector3Array([Vector3(x, 1.70, -1.97), Vector3(x + 0.01, 1.24 - 0.05 * (i % 3), -1.97)]), 0.011, 6, true)
		k.bx("fm.iron", x - 0.055 - 0.01 * (i % 3), 1.18 - 0.05 * (i % 3), -2.0, x + 0.055 + 0.01 * (i % 3), 1.245 - 0.05 * (i % 3), -1.94, 0.005)
	Jang.string(k, PackedVector3Array([Vector3(2.55, 2.55, -1.6), Vector3(2.55, 0.20, -1.6)]))
	Jang.string(k, PackedVector3Array([Vector3(2.95, 2.55, -1.2), Vector3(2.95, 0.72, -1.2)]))
	k.lathe_at("o.dark", V(2.5, -1.4), PackedVector2Array([V(0.62, 0.085), V(0.42, 0.20), V(0.16, 0.34), V(0.0, 0.36)]), 10)
	k.pop()
	z.call("use", fr * Vector3(-0.35, 1.2, -0.3), "Work the bellows", func() -> void:
		host.call("sound", "steam", z.global_transform * (fr * Vector3(-1.7, 1.0, -1.3)), 0.5)
		glow.light_energy = 2.2
		host.call("toast", "The bellows", ["The coals open one eye.", "\"Slower,\" says the smith, without looking up.", "\"Slower than that.\""][randi() % 3], 4.5),
		{"id": "bellows", "name": "The hearth", "sub": "It has been burning since the year 601", "reach": 2.4, "toward": fr * Vector3(-1.7, 0.95, -1.3), "box": _box(fr, -2.6, 0.80, -2.0, -0.9, 1.15, -0.65)})


# ------------------------------------------------------------------ by the river
static func _ferry(k: Kit, g: Variant) -> void:
	var y: float = g.call("under", F.box(FERRY.x - 4.5, FERRY.y - 1.7, FERRY.x + 4.5, FERRY.y + 1.7)).y
	g.call("keep", F.box(FERRY.x - 4.6, FERRY.y - 1.8, FERRY.x + 4.6, FERRY.y + 1.8), 0.2)
	var fr := Transform3D(Basis(Vector3.UP, 0.05), Vector3(FERRY.x, y, FERRY.y))
	k.push(fr)
	var top := 1.62
	for q: Array in [[-4.0, -1.55, -3.45, 1.55], [3.45, -1.55, 4.0, 1.55], [-3.45, 1.05, 3.45, 1.55]]:      # (open to the north)
		k.taper("fm.dry", F.box(q[0], q[1], q[2], q[3]), -0.7, F.box(float(q[0]) + 0.05, float(q[1]) + 0.05, float(q[2]) - 0.05, float(q[3]) - 0.05), top)
		k.sol_box(q[0], -0.7, q[1], q[2], top, q[3])
	# the boat: its sides from end to end, and the keel on top
	var rows: Array = []
	for i in 13:
		var a := PI * i / 12.0
		var row := PackedVector3Array()
		for j in 21:
			var u := j / 10.0 - 1.0
			var w := 1.42 * pow(maxf(0.0, 1.0 - pow(absf(u), 2.6)), 0.62)
			var h := 0.86 + 0.0 * u
			var c := cos(a)
			var s := pow(sin(a), 0.72)
			row.append(Vector3(4.35 * u, top + 0.03 - 0.26 * u * u + h * s * (1.0 - 0.10 * u * u), -w * signf(c) * pow(absf(c), 0.80)))
		rows.append(row)
	k.sheet("ja.tar", rows, false, 1.0, true)
	k.tube("m.beamd", PackedVector3Array(range(11).map(func(j: int) -> Vector3: return Vector3(4.38 * (j / 5.0 - 1.0), top + 0.03 - 0.26 * pow(j / 5.0 - 1.0, 2.0) + 0.87 * (1.0 - 0.10 * pow(j / 5.0 - 1.0, 2.0)), 0.0))), 0.055, 6, true)
	for j in 9:      # ribs, seen from under it
		var u := -0.80 + 0.20 * j
		var w := 1.40 * pow(maxf(0.0, 1.0 - pow(absf(u), 2.6)), 0.62)
		var rib := PackedVector3Array()
		for i in 9:
			var a := PI * i / 8.0
			rib.append(Vector3(4.35 * u, top - 0.26 * u * u + 0.82 * pow(sin(a), 0.72) * (1.0 - 0.10 * u * u), -w * 0.97 * signf(cos(a)) * pow(absf(cos(a)), 0.80)))
		k.tube("m.beam", rib, 0.030, 5)
	for u: float in [-0.45, 0.05, 0.50]:
		var w := 1.36 * pow(1.0 - pow(absf(u), 2.6), 0.62)
		k.bx("m.plank", 4.35 * u - 0.13, top + 0.20, -w, 4.35 * u + 0.13, top + 0.245, w, 0.004)
	for e: float in [-1.0, 1.0]:      # the oars
		k.tube("m.pale", PackedVector3Array([Vector3(-2.3, top + 0.14, 0.42 * e), Vector3(1.6, top + 0.14, 0.42 * e)]), 0.025, 7, true)
		k.bx("m.pale", 1.55, top + 0.125, 0.42 * e - 0.085, 2.35, top + 0.155, 0.42 * e + 0.085, 0.010)
	for x: float in [-1.96, 0.22]:
		k.tube("m.rope", PackedVector3Array([Vector3(x, top + 0.21, -0.55), Vector3(x, top + 0.105, -0.42), Vector3(x, top + 0.105, 0.42), Vector3(x, top + 0.21, 0.55)]), 0.008, 5)
	k.sol_box(-3.9, top, -1.5, 3.9, top + 0.9, 1.5)
	# under it: a pot of tar, a brush, a bench, what is waiting to be mended
	k.put(Hearth.pot(k, 0.22), k.at(Vector3(-2.6, 0.02, -0.2)))
	k.put(Hearth.broom(k), k.at(Vector3(-3.3, 0.0, 0.4), PI * 0.5))
	k.put(Farm.bench(k, 1.8, "fm.grey"), k.at(Vector3(0.4, 0.0, 0.75), PI))
	k.sol_box(-0.5, 0.0, 0.55, 1.3, 0.45, 0.95)
	k.put(Hearth.coil(k), Transform3D(Basis(Vector3.UP, PI), Vector3(2.4, 1.35, 1.04)))
	k.put(Hearth.coil(k), Transform3D(Basis(Vector3.UP, PI), Vector3(2.9, 1.28, 1.04)))
	k.put(P.basket(k, 0.24, 0.36), k.at(Vector3(2.9, 0.0, 0.2)))
	k.pop()
	spots["ferry"] = {"p": fr * Vector3(0.3, 1.25, -1.1), "toward": fr * Vector3(0.3, top + 0.3, 0.0), "box": _box(fr, -4.3, top + 0.0, -1.42, 4.3, top + 0.95, 1.42)}
	# where the river has been
	var p := Vector3(YEARS.x, float(g.call("at", YEARS.x, YEARS.y)), YEARS.y)
	k.push(k.at(p, 0.2))
	k.taper("m.gran", F.box(-0.17, -0.15, 0.17, 0.15), -0.5, F.box(-0.13, -0.11, 0.13, 0.11), 2.75, {"top": true})
	k.sol_box(-0.17, -0.5, -0.15, 0.17, 2.75, 0.15)
	for i in 9:
		var h: float = [0.12, 0.42, 0.55, 0.61, 0.78, 0.96, 1.30, 1.44, 2.32][i]
		k.bx("o.dark", -0.165 + 0.012 * h, h, -0.156 + 0.013 * h, 0.03 + 0.03 * F.rnd(i, 9), h + 0.012, -0.10, 0.0, "s")
	k.pop()
	g.call("keep", F.box(YEARS.x - 0.3, YEARS.y - 0.3, YEARS.x + 0.3, YEARS.y + 0.3), 0.2)
	spots["years"] = {"p": p + Vector3(0.0, 1.3, -0.6), "toward": p + Vector3(0, 1.2, 0), "box": [p.x - 0.24, p.y, p.z - 0.24, p.x + 0.24, p.y + 2.75, p.z + 0.24]}


static func _shore(_z: Node3D, k: Kit, g: Variant) -> void:
	# flat stones at the water's edge, worn by linen; what has been washed hangs behind the houses
	for i in 4:
		var p := Vector3(WASH.x - 2.4 + 1.6 * i, 0, WASH.y + 0.5 * sin(i * 1.9) - 0.42 * i)
		p.y = maxf(float(g.call("at", p.x, p.z)), -1.42)
		k.push(k.at(p, 0.25 * i))
		k.taper("m.chis", F.box(-0.62, -0.42, 0.62, 0.42), -0.4, F.box(-0.56, -0.36, 0.56, 0.36), 0.20)
		k.sol_box(-0.6, -0.4, -0.4, 0.6, 0.20, 0.4)
		k.pop()
		g.call("keep", F.box(p.x - 0.7, p.z - 0.5, p.x + 0.7, p.z + 0.5), 0.1)
	for i in 2:
		k.put(P.basket(k, 0.30, 0.30), k.at(Vector3(WASH.x - 1.7 + 2.9 * i, float(g.call("at", WASH.x - 1.7 + 2.9 * i, WASH.y - 1.5)), WASH.y - 1.5)))
	for i in 14:      # and stones as the river has left them
		var x := -30.0 + 5.1 * i + 2.0 * F.rnd(i, 5)
		var zz := 40.0 - 0.32 * x + 3.0 * (F.rnd(i, 6) - 0.5) - 1.6
		k.put(Farm.stone(k, i % 4, 0.24 + 0.34 * F.rnd(i, 7), "m.gran"), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(x, float(g.call("at", x, zz)) + 0.02, zz)))
	for q: Array in [[23.5, 8.6, 37.5, 8.2, 3], [-37.5, 8.9, -23.5, 8.6, 5], [-53.5, 9.2, -39.0, 9.0, 8]]:      # (seen from the bridge: Jang's washing)
		var a := Vector3(q[0], float(g.call("at", q[0], q[1])) + 1.95, q[1])
		var b := Vector3(q[2], float(g.call("at", q[2], q[3])) + 1.95, q[3])
		Farm.washing(k, a, b, q[4])
		for p: Vector3 in [a, b]:
			k.tube("fm.grey", PackedVector3Array([p - Vector3(0, 2.2, 0), p + Vector3(0, 0.08, 0)]), 0.05, 7, true)
			k.sol_cyl(p - Vector3(0, 2.0, 0), 0.07, 2.0)


# ------------------------------------------------------------------ the other end of the street
static func _rings(k: Kit, g: Variant) -> void:
	var p := Vector3(RINGS.x, float(g.call("at", RINGS.x, RINGS.y)), RINGS.y)
	k.push(k.at(p, PI * 0.5))
	k.taper("fm.grey", F.box(-0.11, -0.10, 0.11, 0.10), -0.5, F.box(-0.09, -0.085, 0.09, 0.085), 1.72)
	k.sol_box(-0.12, -0.5, -0.12, 0.12, 1.72, 0.12)
	for y: float in [1.42, 0.78]:
		k.bx("fm.iron", -0.025, y - 0.02, 0.07, 0.025, y + 0.02, 0.135, 0.005)
		var pts := PackedVector3Array()
		for i in 17:
			var t := TAU * i / 16.0
			pts.append(Vector3(0.075 * sin(t), y - 0.075 + 0.075 * cos(t), 0.115 + 0.012 * (1.0 - cos(t))))
		k.tube("fm.iron", pts, 0.0095, 7)
	k.pop()
	k.put(Farm.hay(k, 1, 0.55), Transform3D(Basis(Vector3.UP, 0.6).scaled(Vector3(1.0, 0.35, 1.0)), Vector3(p.x + 0.7, p.y, p.z + 0.1)))
	g.call("keep", F.box(p.x - 0.4, p.z - 0.8, p.x + 1.4, p.z + 0.9), 0.1)
	spots["rings"] = {"p": p + Vector3(0.85, 1.2, 0.0), "toward": p + Vector3(0.1, 1.1, 0.0), "box": [p.x - 0.12, p.y, p.z - 0.14, p.x + 0.24, p.y + 1.74, p.z + 0.14]}


# ------------------------------------------------------------------ what grows
static func _gardens(k: Kit, g: Variant) -> void:
	for q: Array in [[-1.0, -28.0, 13.0, 12.0, "greens"], [-1.0, -44.0, 14.0, 13.0, "bare"], [-1.0, -61.5, 13.0, 12.0, "greens"], [-1.0, -96.5, 13.0, 12.0, "greens"], [1.0, -32.0, 13.0, 12.0, "greens"], [1.0, -65.0, 14.0, 12.0, "greens"], [1.0, -99.0, 13.0, 13.0, "bare"], [1.0, -116.0, 13.0, 12.0, "greens"]]:
		var e: float = q[0]
		var x0 := mid(q[1]) + e * 19.5
		var x1 := x0 + e * float(q[2])
		var z0: float = float(q[1]) - float(q[3]) * 0.5
		var z1: float = float(q[1]) + float(q[3]) * 0.5
		var poly := PackedVector2Array([V(minf(x0, x1), z0), V(maxf(x0, x1), z0 + 0.8), V(maxf(x0, x1), z1), V(minf(x0, x1), z1 - 0.6)])
		Farm.field(k, g, poly, {"crop": q[4], "az": 90.0, "wall": 0.72, "gaps": [[float(q[2]) + 4.4, float(q[2]) + 5.8]] if e < 0.0 else [[float(q[2]) * 2.0 + float(q[3]) + 4.4, float(q[2]) * 2.0 + float(q[3]) + 5.8]]})
		for j in 2:
			var p := V(lerpf(x0, x1, 0.30 + 0.42 * j), lerpf(z0, z1, 0.24 + 0.5 * ((int(absf(q[1])) + j) % 2)))
			k.put(Flora.apricot(k, (int(absf(q[1])) + j) % 3), Transform3D(Basis(Vector3.UP, 1.7 * j + z0), g.call("on", p.x, p.y)))
			k.sol_cyl(g.call("on", p.x, p.y), 0.16, 2.0)


static func _fields(k: Kit, g: Variant) -> void:
	var crops := ["barley", "bare", "barley", "barley", "bare", "barley", "barley"]
	for j in 7:
		var z0 := -20.0 - 20.0 * j
		var w0 := 41.0 + 3.0 * sin(j * 1.7)
		var w1 := 88.0 + 9.0 * sin(j * 2.3 + 1.0)
		var d := 17.6
		var s := 1.8 * sin(j * 1.1)
		Farm.field(k, g, PackedVector2Array([V(-w1, z0 - d + s), V(-w0, z0 - d), V(-w0, z0), V(-w1, z0 + s)]), {"crop": crops[j], "az": 86.0 + 4.0 * sin(j * 2.0)})
		if j > 0:
			var e1 := 84.0 + 8.0 * sin(j * 1.9 + 2.0)
			Farm.field(k, g, PackedVector2Array([V(w0 + 1.0, z0 - d), V(e1, z0 - d - s), V(e1, z0 - s), V(w0 + 1.0, z0)]), {"crop": crops[(j + 3) % 7], "az": 94.0 + 4.0 * sin(j * 2.6)})
	# stones out of them, laid along the lane; and one heap that has become a hill
	Farm.dry(k, g, PackedVector2Array([V(-40.0, -10.4), V(-62.0, -9.4), V(-88.0, -12.4), V(-104.0, -15.0)]), {"h": 0.7, "cope": ""})
	Farm.dry(k, g, PackedVector2Array([V(44.0, -11.0), V(66.0, -13.0), V(92.0, -16.0)]), {"h": 0.7, "cope": ""})


static func _trees(k: Kit, g: Variant) -> void:
	for j in 9:
		var x := -42.0 - 7.2 * j
		var p: Vector3 = g.call("on", x, -3.4 - 0.04 * (x + 42.0) * -1.0 + 0.6 * sin(j * 2.0))
		k.put(Flora.poplar(k, j % 3, 12.0 + j % 3), Transform3D(Basis(Vector3.UP, j * 1.9), p))
		k.sol_cyl(p, 0.22, 3.0)
	for q: Array in [[-8.5, -163.0, 13.0], [10.5, -164.0, 14.0], [76.0, -4.0, 12.0], [82.0, -5.0, 13.0], [-9.0, 226.0, 12.0], [13.0, 224.0, 13.0], [17.5, 229.0, 12.0], [-22.0, 216.0, 14.0]]:
		var p: Vector3 = g.call("on", q[0], q[1])
		k.put(Flora.poplar(k, int(q[2]) % 3, q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), p))
		k.sol_cyl(p, 0.22, 3.0)
	for q: Array in [[-13.5, 206.0, 2.6], [12.0, 208.0, 3.0], [-19.0, 13.5, 2.4], [22.0, 14.0, 2.8], [27.0, 12.0, 2.2]]:
		k.put(Flora.juniper(k, int(absf(q[0])) % 3, q[2]), Transform3D(Basis(Vector3.UP, float(q[0])), g.call("on", q[0], q[1])))


# ------------------------------------------------------------------ stones for over there
static func _stones(z: Node3D) -> void:
	var host: Node = z.get("host")
	var y1 := Jang.deck(Jang.ZS)
	for q: Array in [["here", Vector3(-1.93, 5.55, 17.62), [-2.22, 5.18, 17.32, -1.64, 5.62, 17.92], "the other bank"], ["there", Vector3(-2.75, y1 + 0.55, Jang.ZS + 1.3), [-3.05, y1 - 0.02, Jang.ZS + 1.0, -2.45, y1 + 0.42, Jang.ZS + 1.6], "this one"]]:
		var here: bool = q[0] == "here"
		z.call("use", q[1], "Take a stone along", func() -> void:
			host.call("give", "pebble")
			host.call("set_flag", "stone_from", q[0])
			host.call("sound", "stone", z.global_transform * (q[1] as Vector3), 0.5)
			host.call("toast", "A stone for over there" if here else "A stone for home", "There is a board with an arrow. Whoever crosses takes one along, so that the other bank gets no smaller." if here else "The arrow on this board points back.", 7.0),
			{"id": "stone_" + str(q[0]), "name": "A basket of round stones", "sub": "And a board with an arrow", "reach": 2.2, "box": q[2], "when": func() -> bool: return host.call("flag", "stone_from") != ("there" if here else "here") and not bool(host.call("carries", "pebble"))})
		z.call("use", (q[1] as Vector3) + Vector3(0, 0.02, 0), "Put it with the others", func() -> void:
			if not bool(host.call("hand_over", "pebble")):
				return
			var was: Variant = host.call("flag", "stone_from")
			host.call("set_flag", "stone_from", null)
			host.call("sound", "stone", z.global_transform * (q[1] as Vector3), 0.7)
			var n := int(host.call("flag", "stones", 0)) + 1
			host.call("set_flag", "stones", n)
			if was == q[0]:
				host.call("toast", "Put back", "Nobody has seen it.", 5.0)
			else:
				host.call("toast", ["One more", "Another", "And another"][mini(n - 1, 2)], ["It makes a small sound, as if it had been expected.", "It may be the same stone. One would have to have looked.", "It is said that nobody has ever carried an odd number and slept well."][mini(n - 1, 2)], 7.0),
			{"id": "put_" + str(q[0]), "name": "A basket of round stones", "sub": "And a board with an arrow", "reach": 2.2, "box": q[2], "when": func() -> bool: return bool(host.call("carries", "pebble"))})


# ------------------------------------------------------------------ who lives here
static func _living(z: Node3D, g: Variant) -> void:
	var on := func(x: float, zz: float) -> float: return Jang.on(g, x, zz)
	Life.new().settle(z, load("res://longsong/ls_h_jang.gd"), on, 52)
	var over := [V(0, -4), V(0, 12), V(0.2, 21), V(-0.2, 113), V(0, 206), V(1, 222)]
	var goats: Array = Beasts.herd(z, "goat", 11, [[6.7, [V(-22, -7), V(-8, -5)] + over + [V(-14, 232)]], [16.9, [V(-14, 232), V(1, 222), V(0, 206), V(-0.2, 113), V(0.2, 21), V(0, 12), V(0, -4), V(-8, -5), V(-22, -7)]]], {"on": on, "bells": true, "solid": false})
	var yaks: Array = Beasts.herd(z, "yak", 4, [[7.4, [V(24, -6), V(8, -5)] + over + [V(20, 236)]], [17.5, [V(20, 236), V(1, 222), V(0, 206), V(-0.2, 113), V(0.2, 21), V(0, 12), V(0, -4), V(8, -5), V(24, -6)]]], {"on": on, "clip": "graze", "solid": false})
	Beasts.stand(z, "donkey", g.call("on", 9.6, 4.6) + Vector3(0, 0.055, 0), 300.0, {"tack": ["Slot_Tack_SaltPanniers"], "clip": "idle"})
	Beasts.stand(z, "herding_dog", g.call("on", -2.4, 9.4) + Vector3(0, 0.055, 0), 40.0, {"clip": "idle", "solid": false})
	Beasts.stand(z, "yak", g.call("on", -31.5, -13.0), 130.0, {"clip": "graze"})
	var st := {"t": 0.0}
	var herd := goats + yaks
	z.call("tick", func(dt: float) -> void:      # how many of them are on the boards: the bells in the keepers' room want to know
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) > 0.0:
			return
		st["t"] = 0.4
		var n := 0
		for b: Variant in herd:
			var r: Node3D = (b["root"] if b is Dictionary else b) as Node3D
			if r != null and r.position.z > Jang.ZN and r.position.z < Jang.ZS:
				n += 1
		z.set_meta("crossing", n))


static func folk() -> Array:
	return [
		{"id": "tenpa", "name": "Tenpa", "sex": "m", "age": "elder", "look": "villager", "calling": "keeper of the bridge", "home": 0,
			"says": ["It holds. It has always held. That is what one says to it.", "She says that there are eight and a cough. There are nine.", "Seven years, and then the wooden one comes out. It would have held another seven. That is when one takes it out.", "When I was a boy my father struck them. When he was a boy it was his mother. It has never been anybody who could sing."],
			"day": [[5.9, "ja.keepers"], [6.25, "ja.harp"], [6.75, "ja.guard"], [12.0, "ja.table"], [13.0, "ja.guard"], [18.2, "ja.harp"], [18.75, "ja.table"], [21.5, "home"]]},
		{"id": "norzin", "name": "Norzin", "sex": "f", "age": "elder", "look": "lay2", "calling": "keeper of the bridge", "home": 0,
			"says": ["He hears nine. I hear eight, and a cough.", "The shirt is his. So was the idea of hanging it there.", "When the yaks go over I put down whatever I am holding.", "That is my cousin's bed. He has not been well. He is on the road. It depends which cousin."],
			"day": [[5.8, "ja.keepers"], [9.0, "ja.window"], [11.3, "ja.stove"], [12.1, "ja.table2"], [13.4, "ja.wash"], [15.6, "ja.window"], [17.6, "ja.stove"], [18.8, "ja.table2"], [21.6, "home"]]},
		{"id": "yangchen", "name": "Old Yangchen", "sex": "f", "age": "elder", "look": "lay2", "calling": "eighty-four", "home": 4,
			"says": ["My grandmother's grandmother was going to marry the ferryman.", "It is quicker now. Everybody says so.", "I am not waiting. I am sitting where one would wait."],
			"day": [[7.6, "ja.wait"], [12.0, "home"], [13.2, "ja.wait"], [18.4, "home"]]},
		{"id": "eadmer", "name": "Brother Eadmer", "sex": "m", "age": "adult", "look": "monk", "calling": "a clerk of the house", "home": 11,
			"says": ["I have written *a birth at Jang*. They are still deciding to whom.", "It is only one line. It has to be the right one.", "They have asked me what we call it when nothing is wrong. I have told them that I would look it up."],
			"day": [[7.9, "ja.step"], [11.9, "ja.wait2"], [13.1, "ja.step"], [17.2, "away"]]},
		{"id": "dorji", "name": "Dorji", "sex": "m", "age": "young", "look": "villager", "calling": "", "home": 11,
			"says": ["It is a girl. Did I say that?", "They have sent me out for wood. There is enough wood.", "She has looked at me. The other one has only looked at the ceiling.", "I was going to mend the gate today."],
			"day": [[6.2, "ja.wood"], [12.2, "home"], [12.9, "ja.wood"], [19.0, "home"]]},
		{"id": "dawa", "name": "Dawa", "sex": "f", "age": "adult", "look": "artisan", "calling": "the smith", "home": 8,
			"says": ["Iron is easy. It tells one.", "Nobody has ever asked me for a wooden one.", "The house wants its nails by weight. I count them. We have never come to the same number, and nobody has ever sent any back."],
			"day": [[7.0, "ja.smith"], [12.0, "home"], [13.2, "ja.smith"], [18.0, "ja.eve"], [20.4, "home"]]},
		{"id": "pasang", "name": "Pasang", "sex": "m", "age": "young", "look": "villager", "calling": "the goatherd", "home": 5,
			"says": ["There are eleven. One of them is two.", "They go over first. I go over when they have finished looking at it.", "The brown one has been to the house. She walked in at the gate and came out again an hour later. Nobody has said anything, so I have not either."],
			"day": [[6.6, "ja.goats"], [17.0, "ja.eve"], [20.0, "home"]]},
	]


static func says() -> Dictionary:
	return {"": ["Mind the third board. No, the other third.", "It is quicker since the bridge.", "One does not look down. One looks at the house. That is what it is there for."],
		"WORK": ["It wants doing.", "Barley is in. Second week, as always.", "If one leaves a wall alone for a winter it goes back to the field."],
		"FARM": ["The second week. Shingkha is always a week late, and always right.", "There are more stones than last year. One would think that somebody sowed them."],
		"WASH": ["It is cold until the elbows, and then one does not notice.", "The river has had a stocking from every house in Jang."],
		"REST": ["I am looking at the house. It is looking at us.", "Somebody has gone over with a cheese and come back without it."],
		"EAT": ["Sit down. There is more than enough. There is enough."],
		"evening": ["That was a day.", "They are making the pegs equal. Then one can sleep.", "Eleven goats, four yaks. Nobody is missing whom one could call."]}


static func places() -> Array:
	var o: Array = []
	var add := func(id: String, what: String, acts: Array, pose: String, h: float, at: Array, more := {}) -> void:
		o.append({"id": id, "room": "h_jang", "name": what, "acts": acts, "pose": pose, "h": h, "at": at, "ground": true}.merged(more, true))
	var inside := {"ground": false}
	# those who are always there
	add.call("ja.keepers", "the keepers' door", ["KEEP_"], "stand", 0.0, [[-4.3, 8.77, 18.6, 90.0], [-1.0, 8.77, 14.4, 0.0]], inside)
	add.call("ja.harp", "the room of the chains", ["KEEP_"], "stand", 0.0, [[0.95, Jang.CELL, 17.35, 0.0]], inside)
	add.call("ja.guard", "the head of the bridge", ["KEEP_"], "stand", 0.0, [[-1.05, 4.78, 13.4, 60.0]], inside.merged({"bring": "staff"}))
	add.call("ja.table", "the keepers' table", ["KEEP_"], "cushion", 0.085, [[-3.0, 8.77, 17.05, 180.0]], inside)
	add.call("ja.table2", "the keepers' table", ["KEEP_"], "cushion", 0.085, [[-2.4, 8.77, 18.75, 0.0]], inside)
	add.call("ja.window", "the window over the bridge", ["KEEP_"], "stand", 0.0, [[0.7, 8.77, 20.95, 180.0]], inside)
	add.call("ja.stove", "the keepers' stove", ["KEEP_"], "stand", 0.0, [[0.62, 8.77, 13.98, 0.0]], inside.merged({"work": "cook"}))
	add.call("ja.wait", "the bench at the arch", ["KEEP_"], "sit", 0.45, [[4.0, 0.0, 10.85, 0.0]])
	add.call("ja.wait2", "the bench at the arch", ["KEEP_"], "sit", 0.45, [[-4.5, 0.0, 10.85, 0.0]])
	var birth := lot("e3")
	var step := Farm.ground_of(birth, float(birth["door"]) - 1.0, float(birth["d"]) * 0.5 + 0.9)
	add.call("ja.step", "the house with the ladle", ["KEEP_"], "stand", 0.0, [[step.x, 0.0, step.y, float(birth["az"])]], {"work": "clerk"})
	var chop := Farm.ground_of(birth, 2.6, float(birth["d"]) * 0.5 + 2.6)
	add.call("ja.wood", "the court of the house with the ladle", ["KEEP_"], "stand", 0.0, [[chop.x, 0.0, chop.y, 200.0]], {"bring": "wood"})
	add.call("ja.smith", "the smithy", ["KEEP_"], "stand", 0.0, [[FORGE.x - 0.62, 4.69, FORGE.y - 0.18, 90.0]], inside.merged({"work": "forge"}))
	add.call("ja.goats", "the meadow over the river", ["KEEP_"], "stand", 0.0, [[-9.0, 0.0, 230.0, 200.0]], {"bring": "staff"})
	add.call("ja.eve", "the square in the evening", ["TALK"], "stand", 0.0, [[7.0, 0.0, 1.6, 300.0], [6.0, 0.0, 0.8, 90.0], [6.4, 0.0, 2.6, 170.0]], {"from": 16.5})
	# everybody else
	add.call("ja.square", "the square", ["TALK", "REST"], "stand", 0.0, [[-6.4, 0.0, -1.2, 90.0], [-5.2, 0.0, -1.0, 270.0], [5.0, 0.0, 7.0, 200.0], [5.9, 0.0, 5.9, 320.0], [-7.6, 0.0, 7.6, 60.0], [-6.6, 0.0, 8.2, 290.0], [9.0, 0.0, -1.6, 90.0]])
	add.call("ja.tree", "the seat round the apricot", ["REST", "TALK", "WATCH"], "sit", 0.46, range(5).map(func(i: int) -> Array: return [TREE.x + 1.34 * sin(deg_to_rad(40.0 + 62.0 * i)), 0.0, TREE.y - 1.34 * cos(deg_to_rad(40.0 + 62.0 * i)), 40.0 + 62.0 * i]))
	var sits: Array = []
	for q: Dictionary in lots():
		if q["id"] in ["w0", "w2", "w4", "e2", "e4", "e6", "r0", "r4"]:
			var s: int = q["seed"]
			var dx: float = q.get("door", 0.0)
			var side := -1.0 if dx > 0.3 or s % 2 == 0 and dx > -0.3 else 1.0
			var p := Farm.ground_of(q, dx + side * 2.0, float(q["d"]) * 0.5 + 0.44)
			sits.append([p.x, 0.0, p.y, float(q["az"])])
	add.call("ja.bench", "a bench by a door", ["REST", "TALK", "WORK"], "sit", 0.45, sits, {"work": "mend"})
	add.call("ja.wash", "the washing stones", ["WASH", "WORK"], "stand", 0.0, range(4).map(func(i: int) -> Array: return [WASH.x - 2.4 + 1.6 * i, 0.0, WASH.y + 0.5 * sin(i * 1.9) - 0.42 * i - 0.78, 180.0]), {"work": "launder", "to": 17.0})
	add.call("ja.gardens", "the gardens", ["WORK", "FARM"], "stand", 0.0, [[-25.5, 0.0, -27.0, 80.0], [-28.0, 0.0, -60.0, 200.0], [-26.0, 0.0, -95.0, 140.0], [26.0, 0.0, -33.0, 280.0], [27.0, 0.0, -66.0, 20.0], [25.0, 0.0, -115.0, 330.0]], {"work": "garden", "to": 17.5})
	add.call("ja.fields", "the fields", ["FARM"], "stand", 0.0, [[-52.0, 0.0, -47.0, 90.0], [-58.0, 0.0, -48.6, 100.0], [-66.0, 0.0, -108.0, 80.0], [-49.0, 0.0, -86.0, 260.0], [56.0, 0.0, -68.0, 270.0], [62.0, 0.0, -69.4, 250.0], [70.0, 0.0, -110.0, 90.0]], {"work": "garden", "to": 17.0, "much": 1.4})
	add.call("ja.sweep", "the street", ["WORK"], "stand", 0.0, [[1.6, 0.0, -30.0, 180.0], [-2.6, 0.0, -78.0, 20.0], [2.0, 0.0, 6.4, 200.0]], {"work": "sweep", "bring": "broom", "to": 15.0})
	add.call("ja.over", "the other bank", ["WORK"], "stand", 0.0, [[-1.6, 0.0, 214.6, 150.0], [1.4, 0.0, 215.6, 210.0], [2.4, 0.0, 219.0, 20.0], [0.2, 0.0, 221.0, 40.0]], {"work": "carry", "bring": "sack", "to": 16.0, "much": 2.2})
	add.call("ja.tar", "the old ferry", ["WORK"], "stand", 0.0, [[-15.4, 0.0, 26.6, 180.0]], {"work": "repair", "to": 16.0})
	add.call("ja.boat", "the bench under the ferry", ["REST"], "sit", 0.45, [[-16.4, 0.0, 29.62, 0.0]])
	return o


static func stores() -> Array:
	return []
