extends RefCounted
## VIII. THE GARDEN OF BAD HERBS (PLAN.md, section 4; S4, Green: the Viridian Thought mocked, who plant tea and think). Its one image: a garden at night, indoors, with
## its lamps in the leaves; and on a mat beyond the pool somebody has poured one a cup. It is polite to be offered tea. Its light: small lamps of iron and paper that
## stand among the plants, so that whatever is green here is green because there is a flame behind it. Everything in it is poison but one thing, and that is the red one.
## Axes: the tower's; +z is south, floor at world 26.5. One comes up through the floor in the pan of the great balance (S3's, bn_z_s3.gd: its hole is left open here),
## steps out to the east, and goes round with the left hand to the pools: north under the arbour, west through the tea pavilion, south past the workshop to a small door,
## and out of doors: the way to the next storey is a stair on the outside of the tower.
##   T7: the tea. The plant beside the guests' mat has been dead for eleven years. Whoever has paid the storey its thread gets tea with nothing in it but tea

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Herbs := preload("res://black_ninth/bn_herbs.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Tread := preload("res://black_ninth/bn_tread.gd")
const S3 := preload("res://black_ninth/bn_z_s3.gd")
const KEYS := ["flame", "g.oil", "g.ember", "p.oil", "p.green", "p.bone", "k.green", "k.green4", "t.green4", "l.green", "c.green", "c.red", "h.black", "h.flag", "h.green", "water", "glass", "clear", "parch"]

const HALF := 9.7
const H := 5.95                          # the outer ceiling; the wheel in it goes up to 6.5
const BX := 5.2                          # the island: two beds and two pools round the shaft of the balance; half its length
const BED := [3.1, 6.3]
const POOL := [1.25, 3.1]
const NOTCH := [2.25, 0.42]              # ... where the pools come in to the slot
const CASE := [5.2, 4.4, 9.7, 6.1]       # the glass case of the cobra lilies: x0, z0, x1, z1
const TEA := [-9.7, -2.45, -6.70, 2.45]  # the pavilion: a carved platform against the west wall (what is left before it is a way of a metre and a half)
const DECK := 0.35                       # ... which is so high, three steps
const STEPS := [1.28, 2.26, 0.28]        # ... cut into its front, two flights: from z, to z, and how deep a tread
const HEARTH := Vector3(-8.30, 0.35, 0.0)
const DOORX := -8.7                      # the small door, in the south wall
const FACE := 12.8                       # the tower's own outside; the storey above stands half a metre farther in
const FX := -7.8                         # the outside stair: its foot, then 21 steps, a landing, 21 steps
const RISE := 7.0 / 42.0
const RUN := 0.27
const LAND := 1.2
const SZ := [12.82, 14.50]
const MIDX := FX + 21 * RUN              # the landing begins here
const TOPX := MIDX + LAND + 21 * RUN     # and here the head of it
const UPDOOR := 5.5                      # the door of the storey above
const EAVES := [[-11.35, -7.30, 2.72], [-7.30, -3.50, 5.15], [-3.50, 0.30, 7.25], [0.30, 7.70, 9.55]]
const WARM := Color(1.0, 0.80, 0.54)
const FIRE := Color(1.0, 0.72, 0.44)
const UPWARD := 0.05

const SPOTS := {
	"host": [[-8.30, 0.35, 1.28, 180.0]],
	"guests": [[-8.30, 0.35, -1.25, 0.0], [-7.22, 0.35, -0.35, -90.0]],
	"still": [[3.15, 0.0, 7.55, 0.0]],
	"bench": [[-0.4, 0.0, 8.15, 0.0]],
	"water": [[-3.0, 0.0, -6.95, 0.0], [2.6, 0.0, -6.95, 0.0], [5.85, 0.0, -4.4, -90.0], [-1.6, 0.0, 6.95, 180.0]],
	"beds": [[7.55, 0.60, 7.0, 90.0]],
	"smoke": [[-10.2, 0.0, 13.9, 0.0]],
}

const NOTES := [
	{"kind": "look", "id": "wheel", "name": "A wheel that is growing", "say": "Look at the trellis", "sub": "Eight climb it, and a ninth does not", "p": Vector3(8.3, 1.7, 0.0), "toward": Vector3(9.6, 2.3, 0.0), "reach": 2.4, "view": true, "box": [9.35, 0.4, -1.85, 9.72, 4.2, 1.85],
		"text": "They have never been trained. They all go round to the left by themselves; it is something in the water.\n\nHe has put nine in. The ninth dies every spring. Every spring he puts in another, and says that it was the soil."},
	{"kind": "look", "id": "uncles", "name": "Nettle", "say": "Look at the first pot", "sub": "*For uncles*", "p": Vector3(8.0, 1.5, -8.6), "toward": Vector3(8.0, 1.4, -9.8), "reach": 1.35, "box": [7.56, 0.802, -10.13, 8.44, 1.97, -9.45], "text": "In soup. The uncle always complains of the soup."},
	{"kind": "look", "id": "dogs", "name": "Snail begonia", "say": "Look at the second pot", "sub": "*For dogs*", "p": Vector3(6.0, 1.5, -8.6), "toward": Vector3(6.0, 1.4, -9.8), "reach": 1.35, "box": [5.56, 0.802, -10.13, 6.44, 1.97, -9.45], "text": "It does them no harm. They sleep, and in the morning they are ashamed. I have asked, and there is nothing like it for people."},
	{"kind": "look", "id": "truth", "name": "Lantern lobelia", "say": "Look at the third pot", "sub": "*For the truth*", "p": Vector3(4.0, 1.5, -8.6), "toward": Vector3(4.0, 1.4, -9.8), "reach": 1.35, "box": [3.56, 0.802, -10.13, 4.44, 1.97, -9.45], "text": "One talks for two days and leaves nothing out. They tried it on a poet, and had to ask him to stop."},
	{"kind": "look", "id": "sleep", "name": "Ghost pipe", "say": "Look at the fourth pot", "sub": "*For sleep*", "p": Vector3(2.0, 1.5, -8.6), "toward": Vector3(2.0, 1.4, -9.8), "reach": 1.35, "box": [1.56, 0.802, -10.13, 2.44, 1.97, -9.45], "text": "It has no green in it at all. It lives on what is under it."},
	{"kind": "look", "id": "heart", "name": "Skull pod", "say": "Look at the fifth pot", "sub": "*For the heart*", "p": Vector3(0.0, 1.5, -8.6), "toward": Vector3(0.0, 1.4, -9.8), "reach": 1.35, "box": [-0.44, 0.802, -10.13, 0.44, 1.97, -9.45], "text": "Three seeds, and it beats again. Four, and it does not.\n\nThe physicians of the White Lily buy it from us by the ounce, and do not ask who we are. We do not ask who it is for either."},
	{"kind": "look", "id": "forget", "name": "Night rosette", "say": "Look at the sixth pot", "sub": "*For forgetting*", "p": Vector3(-2.0, 1.5, -8.6), "toward": Vector3(-2.0, 1.4, -9.8), "reach": 1.35, "box": [-2.44, 0.802, -10.13, -1.56, 1.97, -9.45], "text": "There is a note under this pot in my own hand. It says that I have already written one."},
	{"kind": "look", "id": "love", "name": "Lace pitcher", "say": "Look at the seventh pot", "sub": "*For love*", "p": Vector3(-4.0, 1.5, -8.6), "toward": Vector3(-4.0, 1.4, -9.8), "reach": 1.35, "box": [-4.44, 0.802, -10.13, -3.56, 1.97, -9.45], "text": "It does nothing whatever. It is the one that sells."},
	{"kind": "look", "id": "wedding", "name": "Hemlock", "say": "Look at the eighth pot", "sub": "*For weddings*", "p": Vector3(-6.0, 1.5, -8.6), "toward": Vector3(-6.0, 1.4, -9.8), "reach": 1.35, "box": [-6.44, 0.802, -10.13, -5.56, 1.97, -9.45], "text": "It takes a day and a half. Everybody has gone home by then, and says how well he looked."},
	{"kind": "look", "id": "ninth", "name": "A niche with nothing in it", "say": "Look for the ninth pot", "sub": "There is a ring in the dust where it stood", "p": Vector3(-8.0, 1.5, -8.6), "toward": Vector3(-8.0, 1.4, -9.8), "reach": 1.45, "box": [-8.48, 0.8, -10.1, -7.52, 2.4, -9.62], "text": "Its label says *for guests.*\n\nIt is in the tea."},
	{"kind": "look", "id": "carrion", "name": "The flower in the north bed", "say": "Look at the flower", "sub": "It opens one night in nine years", "p": Vector3(-2.0, 1.9, -6.6), "toward": Vector3(-2.0, 1.6, -4.8), "reach": 1.9, "view": true, "box": [-2.9, 0.45, -5.5, -1.1, 2.95, -3.9],
		"text": "It smells of a dead horse. The flies believe it. So did a man who had come about the taxes: he said that he could see we had troubles of our own, and went down again."},
	{"kind": "look", "id": "lilies", "name": "Eight lilies and a bud", "say": "Look at the pool", "sub": "Black water, and no fish", "p": Vector3(5.75, 1.3, -2.1), "toward": Vector3(3.6, 0.4, -2.1), "reach": 2.2, "view": true, "box": [-5.2, 0.0, -3.1, 5.2, 0.62, -0.42],
		"text": "They open when it gets dark and are shut by breakfast. So does everybody here.\n\nThe ninth has not opened since I came. The herb monk says it is not shut. It is listening."},
	{"kind": "look", "id": "cobra", "name": "Eight cobra lilies", "say": "Look into the case", "sub": "They look back", "p": Vector3(7.4, 1.6, 3.5), "toward": Vector3(7.4, 1.5, 5.2), "reach": 2.2, "view": true, "box": [5.2, 0.0, 4.4, 9.7, 3.3, 6.1],
		"text": "They have no eyes. They have a great many small windows, so that whatever has got in believes that it can get out.\n\nThey turn after anybody who comes. The ninth looks at the teapot. I should take the ninth's opinion."},
	{"kind": "look", "id": "host", "name": "The Host", "say": "Look at the face", "sub": "One of the eight. It pours", "p": Vector3(-6.0, 1.7, 0.3), "toward": Vector3(-9.2, 2.3, 0.0), "reach": 2.6, "view": true, "box": [-10.2, 0.98, -0.95, -8.1, 3.05, 0.95],
		"text": "Downstairs it only has its tongue out. Here it is of some use.\n\nHe that is bad to his guests, says the Song, eats alone. So nobody in this house has ever been bad to a guest. They have been buried with every attention."},
	{"kind": "look", "id": "plant", "name": "A plant by the guests' mat", "say": "Look at the plant", "sub": "It was a fern", "p": Vector3(-6.0, 1.3, -1.05), "toward": Vector3(-6.92, 0.75, -1.05), "reach": 1.6, "box": [-7.26, 0.352, -1.27, -6.60, 1.22, -0.74],
		"text": "It has stood at the guests' elbow for eleven years, and in that time it has been given a great deal of tea by people with good manners and quick hands.\n\nHe has never moved it, and has never said a word."},
	{"kind": "look", "id": "still", "name": "The still", "say": "Look at the still", "sub": "A drop at a time", "p": Vector3(2.6, 1.3, 7.5), "toward": Vector3(3.0, 1.1, 8.9), "reach": 2.0, "view": true, "box": [1.7, 0.0, 8.0, 5.0, 2.3, 9.65],
		"text": "The bottle under the spout was put there on the day of the betrothal at Kirstabal, and it is nearly full. He likes to be in time for people."},
	{"kind": "read", "id": "daybook", "name": "The herb monk's daybook", "say": "Read the daybook", "sub": "Left open to dry", "p": Vector3(0.95, 1.2, 8.4), "toward": Vector3(0.95, 0.92, 9.1), "reach": 1.7, "box": [0.55, 0.84, 8.75, 1.36, 1.12, 9.42], "title": "What was asked for, and what was sent", "pages": [
		"*For the brother of a man at Theodiga.* Nettle, in soup. He complained of the soup.\n\n*For the dogs at the Mint, eleven of them.* Begonia, in liver. All of them awake again by the third bell. One of them has written to thank us; that is, the watchman has, he slept as well.\n\n*For a lady of the Court, for love.* The usual, in a blue flask. She says that it worked. It always does, if it costs enough.",
		"*For a judge.* Truth. Four drops, not five: at five they begin with their childhood.\n\n*For the same judge, two days later, and from the other side.* Forgetting. He is a well man and remembers nothing, and is thought to be the best judge they have had.\n\n*For the Abbot.* Nothing. He has asked for the red one to be watered.",
		"*For guests, this month:* nineteen cups. Eleven drunk. Eight into the fern.\n\nThose who pour it into the fern I do not send down. They have been well brought up and will go far. I give them something for the road."], "note": "He writes it up at the end of the day, with the window open. I have asked him what he puts down when somebody does not wake. He said that he has another book."},
	{"kind": "look", "id": "red", "name": "The red one", "say": "Look at the red flower", "sub": "In a pot of its own, by the door", "p": Vector3(-6.4, 1.3, 8.0), "toward": Vector3(-6.4, 1.0, 9.1), "reach": 1.8, "box": [-6.72, 0.0, 8.76, -6.08, 1.45, 9.40],
		"text": "It is a hand, and it is open, and it is perfectly harmless. One can eat it. It is said to be good for a cough.\n\nThere are visitors who go round the whole garden without fear, and will not walk past this."},
	{"kind": "look", "id": "stump", "name": "The ninth bush", "say": "Look at the stump", "sub": "Eight tea bushes, clipped, and this", "p": Vector3(-3.7, 1.2, 6.8), "toward": Vector3(-4.35, 0.5, 5.35), "reach": 1.9, "box": [-4.75, 0.43, 4.95, -3.95, 0.85, 5.75],
		"text": "There were nine. This one turned out to be tea."},
	{"kind": "look", "id": "flags", "name": "Black prayer flags", "say": "Look at the flags", "sub": "On the outside stair", "p": Vector3(-10.4, 1.7, 13.9), "toward": Vector3(-9.4, 2.4, 14.8), "reach": 2.6, "view": true, "box": [-11.3, 1.9, 14.4, -7.3, 2.75, 14.9],
		"text": "Below, in the villages, one writes a prayer on a flag, and the wind says it over until the cloth is gone.\n\nHere one writes a name."},
	{"kind": "look", "id": "prints", "name": "Two feet", "say": "Look at the snow", "sub": "Side by side, by the rail", "p": Vector3(6.42, 8.6, 13.25), "toward": Vector3(6.42, 7.06, 14.18), "reach": 1.5, "box": [6.20, 7.0, 13.95, 6.64, 7.12, 14.36],
		"text": "Somebody has stood here, looking at the road, long enough to melt it to the boards. No step leads there, and none leads away.\n\nI asked the boy who sweeps this stair. He said that he sweeps this stair, and that he would have seen."},
	{"kind": "look", "id": "below", "name": "A post, worn thin at the height of a hand", "say": "Hold on, and look down", "sub": "The rail is low here", "p": Vector3(6.15, 8.6, 13.55), "toward": Vector3(5.78, 8.24, 14.46), "reach": 1.5, "box": [5.70, 7.98, 14.44, 5.86, 8.50, 14.60],
		"text": "Past the edge of the porch one sees into the lower court, where one came in. There are eight lights in it, and room for a ninth.\n\nEverybody who stops here counts them. I did. I have been told that it is what the low place is for: it takes one just as long as it takes somebody to come up behind."},
	{"kind": "look", "id": "ring", "name": "A ring in the wall", "say": "Look at the ring", "sub": "It is worn as thin as a finger", "p": Vector3(-10.3, 1.2, 13.4), "toward": Vector3(-11.1, 0.7, 13.0), "reach": 1.7, "box": [-11.25, 0.0, 12.78, -10.45, 1.05, 13.35],
		"text": "For the ropes. Twenty-six metres, in the dark, in felt shoes. The herb monk says that in all these years they have never trodden on one of his pots."},
]

const HINTS := {
	"Take the cup": {"name": "A cup of tea", "sub": "It is still steaming. Somebody knew when one would come", "round": [0.10, 0.10, 0.02]},
	"Drink it": {"name": "A cup of tea", "sub": "It has no smell. Tea has", "view": true},
	"Pour it into the pot": {"name": "The plant by the mat", "sub": "It is dead already"},
	"Touch the leaves": {"name": "A bed of small leaves", "sub": "They do not like it"},
	"Let one go": {"name": "The flag at the end of the line", "sub": "Its knot is a bow"},
	"Open the tap": {"name": "The spout of the still"},
	"Step into the pan": {"name": "The great balance", "sub": "Down again. It asks nothing of whoever goes down"},
	"Pull the chain": {"name": "A chain with a ring", "sub": "It calls the pan"},
}

const LIES := [
	["cup", -8.220, 0.602, -0.730, 30.0, "One of eight. Somebody drank out of it", 1],
	["sleep", -1.52, 0.862, 9.18, 0.0, "Blue wax", 1],
	["bane", -1.38, 0.862, 9.24, 0.0, "Green wax", 1],
	["incense", -0.62, 0.862, 9.30, 0.0, "To keep off the flies", 1],
	["candle", 0.42, 0.862, 9.34, 0.0, "", 1],
	["twigs", -9.42, 0.0, 8.35, 65.0, "By the wall, tied up. Somebody comes for them", 1],
	["quill", 0.060, 0.862, 9.260, 20.0, "For pricking the pods. It does not take the poison", 1],
]

const HOLDS := [
	{"is": "press", "id": "s4.press", "p": Vector3(-3.30, 0.0, 9.42), "yaw": 180.0, "name": "A press with four drawers", "sub": "They are labelled in a small clear hand", "says": "*For uncles, for dogs, for judges, and for the road.*", "w": 0.95, "d": 0.42, "h": 1.15, "n": 4, "of": "n.lac", "trim": "n.gilt",
		"in": [{"name": "For uncles", "sub": "Smells of soup", "with": ["leaf"]}, {"name": "For dogs", "with": [["sleep", 2]]}, {"name": "For judges", "with": ["bane"]}, {"name": "For the road", "sub": "The only one with a lock, and it is open", "with": ["cure"]}]},
	{"is": "coffer", "id": "s4.tea", "p": Vector3(5.55, 0.0, 9.22), "yaw": 180.0, "name": "A chest of tea", "sub": "It comes up on *Manḍē*, by mule", "says": "The Viridian Order grows it, and thinks while it does so. It is very good tea. It would be a pity to waste it.", "w": 0.95, "d": 0.52, "h": 0.52, "n": 1, "of": "n.plank", "trim": "n.iron",
		"in": [{"name": "Inside", "sub": "Pressed, and stamped twice", "with": [["tea", 2]]}]},
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func materials(m: Object) -> void:
	Herbs.materials(m)
	BnMats.variant(m, "f.nflag", "f.garden", {"pools": 0.34, "wet": 0.5, "rough_mul": 0.62, "tint": "9ea296", "joint_col": Vector3(0.010, 0.016, 0.008)})
	BnMats.variant(m, "n.moss", "n.mossd", {"tint": "4c6638", "gain": 0.62})
	BnMats.variant(m, "n.plank", "n.worn4", {"tint": "cdbca4", "gain": 1.25})      # treads out of doors, scrubbed by the weather
	# (second draft: the green is to be the leaves', lit from among them. The tiles are dark and take a lamp in their glaze, the ceiling's steps are half of what they were)
	BnMats.variant(m, "t.green", "t.green4", {"tint": "4f8468", "gain": 0.62, "rough_mul": 0.42})
	BnMats.variant(m, "k.green", "k.green4", {"energy": 0.40, "fall": 3.4})
	for q: Array in [["n.feltw", "cfc4aa", 1.0], ["n.feltg", "33563c", 1.0], ["n.feltk", "1e1d1b", 1.0]]:
		BnMats.variant(m, "n.felt", q[0], {"tint": q[1], "gain": q[2]})
	Tread.materials(m)
	var sn := ShaderMaterial.new()      # (old snow on a step: grey, thin, with what was blown along with it)
	sn.shader = load("res://black_ninth/shaders/bn_blot.gdshader")
	for q: Array in [["col", W(0.215, 0.228, 0.252)], ["k", 0.92], ["rough", 0.95], ["spec", 0.15], ["edge", 0.70], ["wob", 1.10], ["grain", 4.2]]:
		sn.set_shader_parameter(q[0], q[1])
	m.call("add", "n.blown4", {"mat": sn, "gi": Color(0, 0, 0), "cast": false})
	BnMats.variant(m, "n.snow", "n.snow4", {"tint": "c2c7d1", "gain": 0.62})      # (white, beside a lamp, it was paper)
	BnMats.variant(m, "f.snow", "f.snow4", {"col": W(0.205, 0.217, 0.238), "edge": 0.62})
	m.call("add", "lf.mim", Herbs.leaf(m, ["lf.mim", "fern.green", 1.0, 3, 0.60, "a8c890", 2.2, 0.8], {"lie": Vector4(0, 0, 0, 0), "sway": 0.008}))
	m.call("add", "fl.leafy", Herbs.flesh({"skin": W(0.034, 0.066, 0.022), "vein": W(0.012, 0.026, 0.009), "gap": 0.02, "net": 0.8, "back": 0.5, "rough": 0.7}))


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(10.18, 60.0, 12.7)), Kit.span(Vector3(10.18, -60.0, -60.0), Vector3(60.0, 60.0, 12.7)), Kit.span(Vector3(-60.0, -60.0, 12.7), Vector3(60.0, 60.0, 60.0))]      # (the garden, the stair inside its wall, and the one outside)
	z.set_meta("start", [Vector3(5.75, 0.1, 0.0), 86.0])
	_shell(k)
	_walls(z, k)
	O.ceiling(k, [["sq", HALF + 0.03, H], ["sq", 7.2, 6.16], ["oct", 5.0, 6.34], ["circ", 2.9, 6.50]], "k.green4", {"soffits": ["n.lac", "n.coff"], "hub": 0.5, "axle": 1.3, "wash": 0.5})
	_pools(z, k)
	_north_bed(k)
	_south_bed(k)
	_shaft(z, k)
	_arrival(z, k)
	_case(z, k)
	_arbour(k)
	_pots(z, k)
	_tea(z, k)
	_workshop(z, k)
	_shy(z, k)
	_out(z, k)
	_light(z, k)


# ------------------------------------------------------------------ the shell
static func _shell(k: Kit) -> void:
	for q: PackedVector2Array in S3.around(rect(-HALF - 0.05, -HALF - 0.05, HALF + 0.05, HALF + 0.05)):
		k.flat("f.garden", q, 0.0)
		k.sol_floor(q, 0.0, 0.45)
	var o := {"at": V(0, 0), "revkey": "n.lac"}
	var pots: Array = []
	for j in 9:
		pots.append({"s": HALF - 8.0 + 2.0 * j, "w": 0.98, "h": 1.62, "y": 0.80, "shut": true, "nosill": true})
	k.wall("t.green4", V(-HALF, -HALF), V(HALF, -HALF), 0.5, 0.0, H + 0.1, pots, o)
	k.wall("t.green4", V(HALF, -HALF), V(HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": float(Way.door(4)["c"]) + HALF, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	k.wall("t.green4", V(-HALF, HALF), V(HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": DOORX + HALF, "w": 1.30, "h": 2.40, "nosill": true}], o)
	k.wall("t.green4", V(-HALF, -HALF), V(-HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": HALF, "w": 1.72, "h": 2.91, "shut": true, "nosill": true}], o)
	O.eave(k, rect(-HALF, -HALF, HALF, HALF), H - 0.93, 0.90, {"closed": true, "at": Vector2.ZERO, "boss": 1.7, "twig": "n.twigk", "tip": "n.giltb"})
	# where feet go: out of the pan, round by the north, past the pavilion and along the bench to the small door; and two corners where nobody has swept
	Tread.way(k, PackedVector2Array([V(5.35, 0.0), V(6.7, -0.3), V(6.9, -7.1), V(0.0, -7.25), V(-5.95, -7.0), V(-5.95, 6.9), V(-6.9, 7.7), V(DOORX, 8.3), V(DOORX, 9.6)]), 0.0, 1.0)
	Tread.way(k, PackedVector2Array([V(-5.7, 7.1), V(0.0, 7.0), V(3.6, 7.0), V(4.6, 7.4), V(7.6, 7.9)]), 0.0, 0.9)
	for c: Array in [[HALF, -HALF, -1.0, 1.0], [HALF, HALF, -1.0, -1.0], [-HALF, -HALF, 1.0, 1.0]]:
		Tread.corner(k, V(c[0], c[1]), float(c[2]) * 1.2, float(c[3]) * 1.2, 0.0)


## a wall's own order, on its face (z 0, x from 0 to L): a plinth, a dado of inlaid flowers under a cap of paler stone, black posts, a rail under the eave. cuts: [from, to, how
## high] with nothing over them
static func _order(k: Kit, xf: Transform3D, L: float, cuts: Array, pitch := 2.0, first := 1.0, dado := true) -> void:
	k.push(xf)
	var runs: Array = [V(0, L)]
	for c: Array in cuts:
		var out: Array = []
		for r: Vector2 in runs:
			if float(c[1]) <= r.x or float(c[0]) >= r.y:
				out.append(r)
				continue
			if float(c[0]) > r.x:
				out.append(V(r.x, c[0]))
			if float(c[1]) < r.y:
				out.append(V(c[1], r.y))
		runs = out
	for r: Vector2 in runs:
		if r.y - r.x < 0.06:
			continue
		k.bx("n.bas", r.x, 0.0, 0.0, r.y, 0.15, 0.075, 0.012, "nb")
		if dado:
			k.quad("n.pietra", W(r.x, 0.15, 0.022), W(r.y, 0.15, 0.022), W(r.y, 0.70, 0.022), W(r.x, 0.70, 0.022), Vector3.BACK)
			k.bx("n.giltb", r.x, 0.688, 0.0, r.y, 0.704, 0.034, 0.0, "nb")
			k.bx("n.bas.b", r.x, 0.704, 0.0, r.y, 0.785, 0.075, 0.012, "nb")
	var x := first
	while x < L - 0.05:
		var free := true
		for c: Array in cuts:
			free = free and (x < float(c[0]) - 0.07 or x > float(c[1]) + 0.07)
		if free:
			k.bx("n.lac", x - 0.07, 0.785 if dado else 0.15, 0.0, x + 0.07, H - 1.12, 0.085, 0.014, "nb")
			k.bx("n.giltb", x - 0.012, 0.785 if dado else 0.15, 0.085, x + 0.012, H - 1.12, 0.091, 0.0, "nb")
		x += pitch
	k.bx("n.lac", 0.0, H - 1.12, 0.0, L, H - 0.93, 0.11, 0.014, "nb")
	k.bx("n.giltb", 0.0, H - 1.135, 0.0, L, H - 1.12, 0.095, 0.0, "n")
	k.pop()


static func _walls(z: Node3D, k: Kit) -> void:
	var L := 2.0 * HALF
	_order(k, k.at(W(-HALF, 0, -HALF)), L, [], 2.0, 0.70)
	var d: float = float(Way.door(4)["c"])
	_order(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, -HALF)), L, [[HALF - 1.95, HALF + 1.95, 5.0], [HALF + d - 0.5, HALF + d + 0.5, 2.2]], 1.95, 1.95)
	_order(k, Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), L, [[HALF - DOORX - 0.80, HALF - DOORX + 0.80, 2.5]], 2.0, 0.9)
	_order(k, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF)), L, [[HALF - 1.0, HALF + 1.0, 3.03]], 2.0, 0.75)
	# what hangs down over them from the eave, longer in the corners
	for j in 34:
		var side := j % 4
		var t := (h1(j, 3) * 2.0 - 1.0) * (HALF - 0.5)
		var l := 1.3 + 1.5 * h1(j, 5) + 0.9 * pow(absf(t) / HALF, 3.0)
		if side == 1 and absf(t) < 2.1 or side == 3 and absf(t) < 3.0 or side == 2 and t < -7.0:
			continue
		var p: Vector3 = [W(t, H - 0.16, -HALF + 0.44), W(HALF - 0.44, H - 0.16, t), W(t, H - 0.16, HALF - 0.44), W(-HALF + 0.44, H - 0.16, t)][side]
		k.put(Herbs.vine(k, "lf.vine%d" % (j % 3), 1.0 + 0.4 * h1(j, 7), snappedf(l, 0.4), j % 2), k.at(p, h1(j, 9) * TAU))
	# ... and out of the wheel in the ceiling, over the pools
	for j in 9:
		var a := TAU * (j + 0.5) / 9.0
		k.put(Herbs.vine(k, "lf.vine%d" % (j % 3), 1.1, [2.0, 1.2, 1.6][j % 3], 0), k.at(W(cos(a) * 3.35, 6.36, sin(a) * 3.35), a))
	for j in 12:
		var a := TAU * (j + 0.2) / 12.0
		k.put(Herbs.vine(k, "lf.moss", 0.9, [0.8, 1.2][j % 2], 1), k.at(W(cos(a) * 5.35, 6.2, sin(a) * 5.35), a * 2.0))
	assert(z != null)


# ------------------------------------------------------------------ water
static func _pool(k: Kit, s: float) -> void:
	# one of the two, s -1 the north one: a kerb round black water, drawn in to the slot of the balance
	var p := PackedVector2Array([V(-BX, s * float(POOL[0])), V(-float(NOTCH[0]), s * float(POOL[0])), V(-float(NOTCH[0]), s * float(NOTCH[1])), V(float(NOTCH[0]), s * float(NOTCH[1])), V(float(NOTCH[0]), s * float(POOL[0])), V(BX, s * float(POOL[0])), V(BX, s * float(POOL[1])), V(-BX, s * float(POOL[1]))])
	if s < 0.0:
		p.reverse()
	var i := Kit.inset(p, 0.17)
	k.prism("n.bas", Kit.inset(p, 0.025), 0.0, 0.40, {"top": false})
	k.prism("n.bas", p, 0.40, 0.46, {"top": false})
	k.band("n.bas", p, Kit.inset(p, 0.025), 0.40, false)
	k.band("n.bas.b", p, i, 0.46)
	for j in p.size():
		var a := i[j]
		var b := i[(j + 1) % i.size()]
		var n := V(-(b - a).y, (b - a).x).normalized() * (1.0 if Kit.area2(p) > 0.0 else -1.0)
		k.quad("n.bas", W(a.x, 0.30, a.y), W(b.x, 0.30, b.y), W(b.x, 0.46, b.y), W(a.x, 0.46, a.y), W(n.x, 0, n.y))
		var q := p[j]
		var r := p[(j + 1) % p.size()]
		k.sol_hull(PackedVector3Array([W(q.x, 0, q.y), W(r.x, 0, r.y), W(a.x, 0, a.y), W(b.x, 0, b.y), W(q.x, 0.46, q.y), W(r.x, 0.46, r.y), W(a.x, 0.46, a.y), W(b.x, 0.46, b.y)]))
		var g0 := q.lerp(a, 0.32)
		var g1 := r.lerp(b, 0.32)
		k.tube("n.giltb", PackedVector3Array([W(g0.x, 0.460, g0.y), W(g1.x, 0.460, g1.y)]), 0.0055, 5)
	k.flat("water", i, 0.375)


static func _pools(z: Node3D, k: Kit) -> void:
	_pool(k, -1.0)
	_pool(k, 1.0)
	var pads := [[-4.25, -2.20, 1.22], [-3.05, -2.32, 0.86], [-1.85, -2.12, 1.28], [-1.05, -0.98, 0.70], [0.40, -2.28, 1.10], [1.45, -1.12, 0.86], [2.35, -2.24, 1.24], [4.15, -2.15, 1.30], [3.35, -1.66, 0.46], [-3.55, -1.66, 0.42],
		[-4.35, 2.30, 1.05], [-2.60, 2.10, 1.30], [-1.35, 1.05, 0.78], [-0.75, 2.42, 0.80], [0.95, 2.05, 1.26], [2.55, 2.30, 0.92], [3.90, 2.12, 1.24], [1.72, 0.92, 0.50]]
	for j in pads.size():
		var q: Array = pads[j]
		k.put(Herbs.pad(k), Transform3D(Basis(Vector3.UP, h1(j, 11) * TAU).scaled(Vector3.ONE * float(q[2])), W(q[0], 0.375, q[1])))
	for q: Array in [[-3.62, -2.72, 0, 1.15], [-0.62, -1.62, 0, 1.25], [-0.42, -2.62, 1, 1.0], [3.25, -2.62, 0, 1.2], [1.42, -2.72, 1, 0.9], [-3.55, 1.62, 0, 1.2], [0.10, 1.42, 0, 1.25], [3.05, 1.58, 1, 1.05]]:
		k.put(Herbs.lily(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0).scaled(Vector3.ONE * float(q[3])), W(q[0], 0.372, q[1])))
	k.put(Herbs.lily(k, 2, "fl.petalk"), Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 1.35), W(-0.06, 0.372, -0.80)))
	for s: float in [-1.0, 1.0]:      # on the corner of each bed where one arrives, a lamp for the floor
		k.put(_bedlamp(k, 0.06), k.at(W(5.09, 0.50, s * 3.21), s))
	# a lamp afloat on each, in a folded leaf of brass
	for q: Array in [[-0.10, -1.95], [-3.35, 2.72]]:
		_boat(k, W(q[0], 0.375, q[1]))
		z.call("omni", W(q[0], 0.72, q[1]), WARM, 0.55, 2.8, {"shadow": false, "spec": 0.5, "fog": 0.1, "att": 1.0, "nogi": true})


static func _boat(k: Kit, p: Vector3) -> void:
	if not k.has_part("lampboat"):
		var q := k.part("lampboat", 0.0)
		q.lathe("n.gilt2", PackedVector2Array([V(0.0, 0.006), V(0.07, 0.008), V(0.115, 0.030), V(0.130, 0.055), V(0.130, 0.055), V(0.122, 0.052), V(0.10, 0.028), V(0.0, 0.020)]), 20)
		q.taper("p.oil", PackedVector2Array([V(-0.062, -0.062), V(0.062, -0.062), V(0.062, 0.062), V(-0.062, 0.062)]), 0.03, PackedVector2Array([V(-0.075, -0.075), V(0.075, -0.075), V(0.075, 0.075), V(-0.075, 0.075)]), 0.235, {"top": false})
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				q.tube("n.lac", PackedVector3Array([W(s * 0.063, 0.03, t * 0.063), W(s * 0.077, 0.245, t * 0.077)]), 0.005, 5)
	k.put("lampboat", k.at(p, 0.5))


# ------------------------------------------------------------------ the beds
## a lamp that stands among the plants (part), its foot in the earth: an iron stem, a small house of paper under a black lid
static func _bedlamp(k: Kit, h := 0.55) -> String:
	var nm := "bedlamp%d" % int(h * 100)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.tube("n.iron", PackedVector3Array([W(0, -0.05, 0), W(0, h, 0)]), 0.012, 6)
		p.lathe("n.iron", PackedVector2Array([V(0.0, h - 0.02), V(0.05, h - 0.015), V(0.075, h), V(0.0, h + 0.004)]), 6)
		p.lathe("p.oil", PackedVector2Array([V(0.066, h), V(0.080, h + 0.20)]), 6)
		for j in 6:
			var a := TAU * j / 6.0
			p.tube("n.lac", PackedVector3Array([W(cos(a) * 0.068, h, sin(a) * 0.068), W(cos(a) * 0.082, h + 0.205, sin(a) * 0.082)]), 0.005, 4)
		p.lathe("n.iron2", PackedVector2Array([V(0.145, h + 0.185), V(0.150, h + 0.195), V(0.075, h + 0.255), V(0.018, h + 0.285), V(0.024, h + 0.300), V(0.0, h + 0.325)]), 6)
	return nm


static func _north_bed(k: Kit) -> void:
	var y := Herbs.trough(k, -BX, -float(BED[1]), BX, -float(BED[0]), 0.50, 0.20, "n.bas", "n.mossd")
	_gilt_line(k, -BX, -float(BED[1]), BX, -float(BED[0]), 0.50)
	k.push(k.at(W(-2.0, y - 0.02, -4.70), 0.4))
	Herbs.carrion(k, 2.45)
	k.pop()
	k.sol_cyl(W(-2.0, y, -4.70), 0.30, 2.2)
	for q: Array in [["lf.vein", -0.95, -3.92, 0.8, 0.62, 8], ["lf.vein", 3.60, -5.75, 0.9, 0.8, 8], ["lf.big", -4.20, -3.72, 0.9, 0.42, 7], ["lf.big", 4.55, -3.85, 1.0, 0.48, 7], ["lf.big", -1.35, -5.35, 1.0, 0.50, 7], ["lf.fern", -4.35, -4.55, 1.7, 1.35, 9], ["lf.fern", 0.35, -5.00, 1.6, 1.45, 9], ["lf.fern", 4.05, -4.35, 1.8, 1.55, 10], ["lf.frond", 2.75, -5.30, 1.2, 1.0, 9], ["lf.frond", -0.15, -3.95, 1.1, 0.9, 8], ["lf.frond", -3.65, -5.55, 1.1, 0.9, 8],
			["lf.cobra", 1.15, -4.10, 0.9, 0.95, 9], ["lf.cobra", 1.75, -3.80, 0.8, 0.75, 8], ["lf.cobra", -3.55, -3.85, 0.8, 0.85, 8], ["lf.cups", 3.05, -3.85, 1.1, 0.8, 9], ["lf.cups", -4.75, -3.75, 0.9, 0.7, 8], ["lf.bells", 4.65, -5.55, 0.9, 0.9, 8], ["lf.bells", 1.05, -5.70, 0.8, 0.8, 7],
			["lf.night", 2.35, -3.62, 0.6, 0.32, 9], ["lf.night", 0.65, -3.56, 0.6, 0.30, 9], ["lf.night", -2.85, -3.60, 0.6, 0.30, 9], ["lf.lace", 2.05, -4.75, 0.7, 0.8, 7]]:
		k.put(Herbs.clump(k, q[0], q[3], q[4], q[5], int(absf(float(q[1])) * 10.0) % 3), k.at(W(q[1], y, q[2]), float(q[1]) * 3.1))
	for q: Array in [["lf.castor", 1.55, -5.05, 1.05, 2.15, 1], ["lf.hemlock", 2.10, -4.40, 0.80, 1.35, 0], ["lf.castor", 2.55, -5.00, 0.95, 1.75, 4], ["lf.yam", -4.80, -5.35, 0.75, 2.05, 2], ["lf.hemlock", 4.60, -5.05, 1.15, 2.10, 5], ["lf.yam", -0.55, -5.60, 0.65, 1.60, 7], ["lf.hemlock", -3.05, -5.30, 0.70, 1.05, 3]]:
		k.put(Herbs.stalk(k, q[0], q[3], q[4], q[5]), k.at(W(q[1], y, q[2]), float(q[1])))
	# laurel, sage, and what has blue berries: three bushes of three makes, none of them round
	for q: Array in [["lf.laurel", 3.55, -4.35, 4, 0.46, 0, 0.26], ["lf.sage", -3.05, -4.25, 3, 0.50, 1, 0.24], ["lf.laurel", 0.35, -4.45, 2, 0.44, 2, 0.24]]:
		k.put(Herbs.bush(k, q[0], q[3], q[4], q[5], q[6]), k.at(W(q[1], y, q[2]), float(q[1])))
	# three of the eight stand out here as well, each under a glass of its own, so that nobody waters them by mistake
	for q: Array in [[1.35, -3.55, 5], [-1.55, -3.52, 3], [4.05, -3.50, 1]]:
		k.put(Herbs.bell(k, 0.215, 0.52), k.at(W(q[0], y - 0.01, q[1])))
		k.put(Herbs.poison(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0).scaled(Vector3.ONE * 0.80), W(q[0], y + 0.038, q[1])))
	for j in 7:
		k.put(Herbs.stalk(k, "lf.skull", 0.26, 0.75 + 0.15 * h1(j, 1), j), k.at(W(3.35 + 0.42 * (h1(j, 2) - 0.5), y, -5.55 + 0.6 * (h1(j, 4) - 0.5)), j * 1.3))
	for j in 12:
		k.put(Herbs.stalk(k, "lf.ghost", 0.16, 0.24 + 0.08 * h1(j, 6), j % 5), k.at(W(-3.35 + 0.9 * (h1(j, 7) - 0.5), y, -5.95 + 0.45 * (h1(j, 8) - 0.5)), j * 0.9))
	Herbs.frill(k, "lf.nettle", W(-5.0, y, -6.02), W(-4.0, y, -6.02), 0.62, 1)
	Herbs.frill(k, "lf.nettle", W(-2.6, y, -5.98), W(-0.4, y, -5.98), 0.66, 5)
	Herbs.frill(k, "lf.snail", W(0.1, y, -6.02), W(4.95, y, -6.02), 0.40, 2)
	Herbs.frill(k, "lf.snail", W(-4.95, y, -3.36), W(-0.6, y, -3.36), 0.36, 3)
	Herbs.frill(k, "lf.frond", W(2.6, y, -3.38), W(4.95, y, -3.38), 0.42, 4)
	Herbs.frill(k, "lf.frond", W(-5.02, y, -5.9), W(-5.02, y, -3.4), 0.46, 7)
	Herbs.frill(k, "lf.nettle", W(5.02, y, -5.9), W(5.02, y, -3.4), 0.50, 8)
	for q: Array in [[-3.45, -4.95, 0.62], [0.95, -4.55, 0.55], [3.60, -4.95, 0.70]]:
		k.put(_bedlamp(k, q[2]), k.at(W(q[0], y, q[1]), float(q[0])))


static func _gilt_line(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	for q: Array in [[x0 + 0.06, z0 + 0.06, x1 - 0.06, z0 + 0.06], [x1 - 0.06, z0 + 0.06, x1 - 0.06, z1 - 0.06], [x1 - 0.06, z1 - 0.06, x0 + 0.06, z1 - 0.06], [x0 + 0.06, z1 - 0.06, x0 + 0.06, z0 + 0.06]]:
		k.tube("n.giltb", PackedVector3Array([W(q[0], y, q[1]), W(q[2], y, q[3])]), 0.0055, 5)





static func _south_bed(k: Kit) -> void:
	var y := Herbs.trough(k, -BX, BED[0], BX, BED[1], 0.50, 0.20, "n.bas", "n.earth")
	_gilt_line(k, -BX, BED[0], BX, BED[1], 0.50)
	for q: Array in [[-3.15, 4.02, 0, 0.56], [-1.35, 4.06, 1, 0.60], [0.55, 4.02, 2, 0.58], [2.45, 4.06, 0, 0.62], [-2.45, 5.36, 1, 0.55], [-0.50, 5.40, 2, 0.62], [1.50, 5.38, 3, 0.66], [3.45, 5.34, 1, 0.62]]:      # (clipped round, picked flat, in clouds: no two are the same)
		k.put(Herbs.bush(k, "lf.tea", q[2], q[3], int(float(q[0]) * 2.0) + 7), k.at(W(q[0], y, q[1]), float(q[0]) * 2.0))
	for q: Array in [[-4.35, 3.62, 2], [-0.42, 3.55, 6], [3.62, 3.55, 0]]:
		k.put(Herbs.bell(k, 0.215, 0.52), k.at(W(q[0], y - 0.01, q[1])))
		k.put(Herbs.poison(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0).scaled(Vector3.ONE * 0.80), W(q[0], y + 0.038, q[1])))
	# the ninth of them: a stump with an old axe in it
	k.lathe_at("fl.wood", V(-4.35, 5.35), PackedVector2Array([V(0.115, y - 0.02), V(0.085, y + 0.06), V(0.075, y + 0.20), V(0.075, y + 0.20), V(0.0, y + 0.212)]), 14)
	k.push(Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.BACK, 0.62), W(-4.35, y + 0.21, 5.35)))
	O.slab(k, "n.iron", PackedVector2Array([V(-0.015, -0.035), V(0.05, -0.02), V(0.045, 0.12), V(-0.045, 0.12), V(-0.050, -0.02)]), -0.008, 0.008)
	k.tube("n.beam", PackedVector3Array([W(-0.09, 0.095, 0), W(0.36, 0.105, 0)]), 0.014, 6, true)
	k.pop()
	for j in 26:      # rows of seedlings, each under its own stick
		var x := -4.85 + 0.375 * j
		if absf(x + 4.35) > 0.32 and absf(x + 0.42) > 0.32 and absf(x - 3.62) > 0.32:      # (not where a glass stands)
			k.put(Herbs.clump(k, "lf.lace" if j % 5 == 2 else "lf.snail", 0.22, 0.20, 5, j % 3), k.at(W(x, y, 3.42), j * 1.7))
		k.put(Herbs.clump(k, "lf.bells" if j % 4 == 1 else "lf.tea", 0.26, 0.24, 5, j % 3), k.at(W(x + 0.1, y, 6.0), j * 1.1))
	for q: Array in [["lf.castor", 4.62, 3.95, 0.90, 1.55, 2], ["lf.yam", 4.78, 4.70, 0.60, 1.90, 0], ["lf.hemlock", 4.55, 5.45, 0.95, 1.70, 6]]:
		k.put(Herbs.stalk(k, q[0], q[3], q[4], q[5]), k.at(W(q[1], y, q[2]), float(q[2])))
	k.put(Herbs.bush(k, "lf.sage", 3, 0.42, 4, 0.22), k.at(W(-4.55, y, 4.55), 0.6))
	for q: Array in [[-1.45, 4.72, 0.60], [1.00, 4.66, 0.66], [2.75, 4.70, 0.58]]:
		k.put(_bedlamp(k, q[2]), k.at(W(q[0], y, q[1]), float(q[0])))
	# a line of small tags on sticks, all of them blank but one
	for j in 9:
		k.push(k.at(W(-4.6 + 1.15 * j, y, 3.36), 0.12 * sin(j * 2.0)))
		k.bx("n.pale", -0.004, -0.02, -0.002, 0.004, 0.13, 0.002, 0.0, "b")
		k.bx("n.bone", -0.030, 0.12, -0.003, 0.030, 0.165, 0.003, 0.0)
		k.pop()


# ------------------------------------------------------------------ the balance comes up here (bn_z_s3.gd)
static func _shaft(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x1: float = S3.PANH[1]
	O.rail(k, V(-x1 - 0.13, 1.30), V(-x1 - 0.13, -1.30), 0.0, {"h": 1.02, "bay": 1.25})
	# the bar across the way into the pan: it is up when there is a pan behind it
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(x1 + 0.13, 0, s * 1.24)))
		k.lathe("n.iron2", PackedVector2Array([V(0.11, 0.0), V(0.11, 0.03), V(0.055, 0.06), V(0.042, 0.20), V(0.042, 0.92), V(0.062, 0.95), V(0.062, 1.0), V(0.03, 1.03), V(0.046, 1.08), V(0.0, 1.13)]), 14)
		k.sol_cyl(Vector3.ZERO, 0.07, 1.1)
		k.pop()
	var q := Kit.new()
	for y: float in [0.0, 0.42]:
		q.tube("n.iron", PackedVector3Array([W(0, y, 0), W(0, y, 2.46)]), 0.022, 7, true)
	for j in 9:
		q.tube("n.iron", PackedVector3Array([W(0, 0, 0.15 + 0.27 * j), W(0, 0.42, 0.15 + 0.27 * j)]), 0.009, 5)
	q.tube("n.gilt", PackedVector3Array([W(0, 0.21, 0.15), W(0, 0.21, 2.31)]), 0.012, 5)
	q.sol_box(-0.05, -0.35, 0.0, 0.05, 0.45, 2.46)
	var home := W(x1 + 0.13, 0.46, -1.23)
	var bar: Node3D = z.call("mover", "PanBar", q, k.at(home), true)
	var st := {"up": 0.0}
	var pan := func() -> Dictionary:
		var zs: Dictionary = host.get("zones")
		return (zs["s3"] as Node3D).get_meta("balance") if zs.has("s3") and (zs["s3"] as Node3D).has_meta("balance") else {}
	z.call("tick", func(dt: float) -> void:
		var b: Dictionary = pan.call()
		var here: bool = not b.is_empty() and float(b["h"]) > S3.LIFT - 0.4
		var was: float = st["up"]
		st["up"] = move_toward(was, 1.0 if here else 0.0, dt * 0.9)
		if float(st["up"]) != was or not st.has("laid"):
			st["laid"] = true
			bar.transform = Transform3D(Basis(Vector3.RIGHT, -1.42 * smoothstep(0.0, 1.0, float(st["up"]))), home))
	z.call("use", W(x1 + 0.13, 1.0, 0.0), "Step into the pan", func(_c: Dictionary) -> bool:
		var b: Dictionary = pan.call()
		if not b.is_empty() and not bool(b["ride"]):
			((host.get("zones") as Dictionary)["s3"].get_meta("ride") as Callable).call(false)
		return true, {"kind": "use", "reach": 1.9, "until": func() -> bool:
			var b: Dictionary = pan.call()
			return b.is_empty() or float(b["h"]) < S3.LIFT - 0.1})
	k.tube("n.iron", PackedVector3Array([W(x1 + 0.13, 1.06, -1.24), W(x1 + 0.27, 1.05, -1.28), W(x1 + 0.30, 0.80, -1.28)]), 0.006, 5)
	k.push(k.at(W(x1 + 0.30, 0.76, -1.28), 0.5))
	var ring := PackedVector3Array()
	for j in 17:
		ring.append(W(cos(TAU * j / 16.0) * 0.045, sin(TAU * j / 16.0) * 0.045, 0))
	k.tube("n.gilt", ring, 0.007, 6)
	k.pop()
	z.call("use", W(x1 + 0.30, 0.82, -1.28), "Pull the chain", func(_c: Dictionary) -> bool:
		var b: Dictionary = pan.call()
		if not b.is_empty():
			b["call"] = true
			host.call("sound", "chain", z.transform * W(0, 0.5, 0), 0.9)
		return true, {"kind": "use", "reach": 1.7, "until": func() -> bool:
			var b: Dictionary = pan.call()
			return b.is_empty() or float(b["h"]) > S3.LIFT - 0.1})


# ------------------------------------------------------------------ where one steps out: a wheel that grows on the wall
static func _arrival(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, 0)))
	var c := W(0, 2.62, 0.16)
	k.push(k.at(c))
	O.wheel(k, 1.52, {"rim": "n.lac", "spoke": "n.lac", "iron": "n.iron", "grip": "n.iron2", "thick": 0.050, "beads": false})
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.tube("n.iron", PackedVector3Array([W(s * 1.1, 2.62, 0.0), W(s * 1.1, 2.62, 0.16)]), 0.02, 6)
	# what climbs it: round the rim and out along eight spokes, never on the ninth, which is a sword
	var n := 0
	for j in 46:
		var a := TAU * j / 46.0
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.20 or absf(wrapf(a - PI * 0.5, -PI, PI)) < 0.14:
			continue
		var r := 1.36 + 0.10 * sin(j * 2.3)
		k.put(Herbs.clump(k, "lf.ivy", 0.36, 0.30, 6, j % 3, 1.5), Transform3D(Basis(Vector3.BACK, 0.7 * (h1(j, 2) - 0.5)) * Basis(Vector3.UP, j * 1.9).scaled(Vector3.ONE * (0.75 + 0.5 * h1(j, 3))), c + W(cos(a) * r, sin(a) * r - 0.10, 0.06)))
	for s in 8:
		var a := TAU * (s + 0.5) / 8.0
		for j in 5:
			n += 1
			var r := 0.42 + 0.20 * j
			k.put(Herbs.clump(k, "lf.ivy", 0.32, 0.26, 5, n % 3, 1.5), Transform3D(Basis(Vector3.UP, n * 2.1).scaled(Vector3.ONE * (0.65 + 0.45 * h1(n, 5))), c + W(cos(a) * r, sin(a) * r - 0.08, 0.05)))
	# their feet in a trough, and the ninth's
	k.push(k.at(W(0, 0, 0)))
	var y := Herbs.trough(k, -1.85, 0.0, 1.85, 0.46, 0.46, 0.08, "n.bas", "n.earth")
	for j in 9:
		var x := -1.60 + 0.40 * j
		if j == 4:
			k.tube("n.pale", PackedVector3Array([W(x, y - 0.03, 0.25), W(x + 0.02, y + 0.42, 0.22), W(x - 0.03, y + 0.66, 0.20)]), [0.010, 0.007, 0.004], 5)
			k.put(P.tag(k), k.at(W(x + 0.02, y + 0.45, 0.24), 0.2))
			continue
		var a := lerpf(-PI + 0.35, -0.35, j / 8.0)
		var to := c + W(cos(a) * 1.40, sin(a) * 1.40, 0.0)
		k.tube("fl.wood", Kit.bend(PackedVector3Array([W(x, y - 0.04, 0.25), W(x + 0.03, y + 0.18, 0.22), W(lerpf(x, to.x, 0.7), lerpf(y, to.y, 0.6), 0.18), to]), 0.12, 4), 0.014, 6)
		k.put(Herbs.clump(k, "lf.ivy", 0.36, 0.30, 6, j % 3, 1.4), k.at(W(x, y, 0.27), j))
	k.pop()
	k.panel(BnMats.sign(m, "garden", V(1.30, 0.34), "wood"), W(-0.65, 4.32, 0.10), W(0.65, 4.32, 0.10), W(0.65, 4.66, 0.10), W(-0.65, 4.66, 0.10), Vector3.BACK)
	k.bx("n.lac", -0.70, 4.27, 0.0, 0.70, 4.71, 0.09, 0.012, "n")
	k.pop()
	# a lamp over the court, and a stone to sit on while one gets used to the smell
	k.put(O.hexlamp(k, 2.75, 0.24, 0.46, "p.oil"), k.at(W(7.45, H, -3.5)))
	k.push(k.at(W(9.18, 0, -4.85), 0.0))
	k.sb("n.bas", -0.30, 0.0, -0.75, 0.34, 0.40, 0.75, 0.03, "b")
	k.pop()
	k.put(P.pair(k, 2), k.at(W(8.62, 0.0, -4.45), -1.2))
	k.put(Herbs.pot(k, 2, 0.24), k.at(W(9.25, 0, -6.05)))
	k.put(Herbs.stalk(k, "lf.fern", 1.1, 1.3, 1), k.at(W(9.25, Herbs.pot_h(2, 0.24), -6.05), 0.7))
	k.sol_cyl(W(9.25, 0, -6.05), 0.25, 0.6)
	k.put(Herbs.pot(k, 0, 0.27), k.at(W(9.20, 0, 3.75)))
	k.put(Herbs.clump(k, "lf.cobra", 0.8, 0.9, 8, 1), k.at(W(9.20, Herbs.pot_h(0, 0.27), 3.75), 0.7))
	k.sol_cyl(W(9.20, 0, 3.75), 0.28, 0.5)


# ------------------------------------------------------------------ eight that turn their heads
static func _case(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0: float = CASE[0]
	var z0: float = CASE[1]
	var x1: float = CASE[2]
	var z1: float = CASE[3]
	var top := 3.20
	k.prism("n.bas", rect(x0 + 0.03, z0 + 0.03, x1, z1 - 0.03), 0.0, 0.56, {"top": false})
	k.prism("n.bas.b", rect(x0, z0, x1, z1), 0.56, 0.62, {"bot": true, "top": false})
	k.band("n.bas.b", rect(x0, z0, x1, z1), rect(x0 + 0.13, z0 + 0.13, x1 - 0.02, z1 - 0.13), 0.62)
	for q: Array in [[x0 + 0.13, z1 - 0.13, x0 + 0.13, z0 + 0.13], [x0 + 0.13, z0 + 0.13, x1, z0 + 0.13], [x1, z1 - 0.13, x0 + 0.13, z1 - 0.13]]:      # (the kerb has an inside too)
		k.quad("n.bas.b", W(q[0], 0.565, q[1]), W(q[2], 0.565, q[3]), W(q[2], 0.62, q[3]), W(q[0], 0.62, q[1]), W((x0 + x1) * 0.5 - (float(q[0]) + float(q[2])) * 0.5, 0, (z0 + z1) * 0.5 - (float(q[1]) + float(q[3])) * 0.5))
	k.flat("n.mossd", rect(x0 + 0.004, z0 + 0.004, x1, z1 - 0.004), 0.57)
	for q: Array in [[z0 + 0.07, 1.0], [z1 - 0.07, -1.0]]:
		var zz: float = q[0]
		for j in 6:
			var x := lerpf(x0 + 0.05, x1 - 0.05, j / 5.0)
			k.bx("n.lac", x - 0.028, 0.62, zz - 0.028, x + 0.028, top, zz + 0.028, 0.006, "b")
			k.bx("n.giltb", x - 0.006, 0.62, zz - 0.032, x + 0.006, top, zz + 0.032, 0.0, "tb")
		for y: float in [2.42, top - 0.05]:
			k.bx("n.lac", x0, y - 0.022, zz - 0.022, x1, y + 0.022, zz + 0.022, 0.005, "ew")
		k.quad("glass", W(x0 + 0.02, 0.62, zz), W(x1, 0.62, zz), W(x1, top - 0.05, zz), W(x0 + 0.02, top - 0.05, zz), Vector3.BACK)
		k.quad("x.step", W(x0 + 0.05, 2.44, zz + 0.004), W(x1 - 0.05, 2.44, zz + 0.004), W(x1 - 0.05, top - 0.07, zz + 0.004), W(x0 + 0.05, top - 0.07, zz + 0.004), Vector3.BACK)
	for j in 2:
		var zz := lerpf(z0 + 0.07, z1 - 0.07, float(j))
		k.bx("n.lac", x0 + 0.02, 0.62, zz - 0.03, x0 + 0.08, top, zz + 0.03, 0.006, "b")
	k.quad("glass", W(x0 + 0.05, 0.62, z0 + 0.07), W(x0 + 0.05, 0.62, z1 - 0.07), W(x0 + 0.05, top - 0.05, z1 - 0.07), W(x0 + 0.05, top - 0.05, z0 + 0.07), Vector3.LEFT)
	k.bx("n.lac", x0 - 0.04, top - 0.03, z0 - 0.02, x1, top + 0.10, z1 + 0.02, 0.014, "e")
	k.bx("n.giltb", x0 - 0.045, top - 0.02, z0 - 0.025, x1, top, z1 + 0.025, 0.0, "e")
	k.sol_box(x0, 0.0, z0, x1, top + 0.1, z1)
	# their pools of moss, stones, small things that grow at their feet
	for j in 30:
		var p := W(lerpf(x0 + 0.35, x1 - 0.25, h1(j, 21)), 0.57, lerpf(z0 + 0.25, z1 - 0.25, h1(j, 22)))
		k.put(Herbs.clump(k, ["lf.snail", "lf.night", "lf.lace"][j % 3], 0.30, 0.20, 6, j % 3), k.at(p, j * 1.3))
	# (each stands by itself and turns; they are the same three plants, set differently)
	var at := [[5.75, 4.95, 1.42, 0], [6.35, 5.55, 1.66, 1], [6.90, 4.88, 1.30, 2], [7.35, 5.50, 1.78, 0], [7.85, 4.92, 1.52, 1], [8.30, 5.55, 1.40, 2], [8.75, 4.90, 1.70, 0], [9.20, 5.48, 1.55, 1], [6.05, 4.72, 1.10, 2]]
	var heads: Array = []
	for j in 9:
		var q: Array = at[j]
		var c := Kit.new()
		Herbs.cobra(c, q[2], q[3])
		var n: Node3D = z.call("mover", "Cobra%d" % j, c, k.at(W(q[0], 0.55, q[1])))
		for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (they are never still, and the lamp over them has the whole garden in its reach)
		heads.append(n)
	var yaw: Array = []
	for j in 9:
		yaw.append(PI + 0.4 * sin(j * 2.0))
	var t := [0.0]
	z.call("tick", func(dt: float) -> void:
		if not bool(z.call("watched", [])):
			return      # (they do not turn their heads after somebody who is on another storey)
		t[0] = float(t[0]) + dt
		var eye: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var near := absf(eye.x) < 12.0 and absf(eye.z) < 16.0 and eye.y > -1.0 and eye.y < 5.0
		for j in 9:
			var q: Array = at[j]
			var to := W(HEARTH.x, 0, HEARTH.z) if j == 8 else (eye if near else W(7.4 + 6.0 * sin(float(t[0]) * 0.05 + j), 0, 0))
			var want := atan2(to.x - float(q[0]), to.z - float(q[1]))
			var was: float = yaw[j]
			var d := wrapf(want - was, -PI, PI)
			yaw[j] = was + clampf(d, -1.0, 1.0) * minf(1.0, dt * (0.9 + 0.5 * h1(j, 31)))      # (one after the other, and none of them quickly)
			(heads[j] as Node3D).transform = Transform3D(Basis(Vector3.UP, float(yaw[j])) * Basis(Vector3.RIGHT, 0.02 * sin(float(t[0]) * 0.8 + j)), W(q[0], 0.55, q[1])))
	z.call("omni", W(7.45, 2.86, 5.25), WARM, 1.5, 3.4, {"shadow": false, "spec": 0.3, "fog": 0.0, "att": 0.8})
	k.put(_bedlamp(k, 0.30), k.at(W(7.62, 0.55, 5.20)))
	z.call("omni", W(7.62, 1.02, 5.20), WARM, 1.0, 2.4, {"shadow": false, "spec": 0.3, "fog": 0.0, "att": 0.9})


# ------------------------------------------------------------------ the north side: an arbour of trumpets, and nine pots
static func _arbour(k: Kit) -> void:
	var zs := [-8.95, -6.12]
	for j in 7:
		var x := -9.0 + 3.0 * j
		if absf(x) <= BX:
			k.bx("n.lac", x - 0.07, 0.43, zs[1] - 0.07, x + 0.07, 3.12, zs[1] + 0.07, 0.012, "b")
		k.bx("n.lac", x - 0.06, 3.10, -HALF, x + 0.06, 3.24, -5.62, 0.010, "n")
		O.slab(k, "n.giltb", PackedVector2Array([V(x - 0.05, 3.08), V(x + 0.05, 3.08), V(x + 0.05, 3.10), V(x - 0.05, 3.10)]), -5.63, -5.60)
	for zz: float in [-9.0, -7.95, -6.12]:
		k.bx("n.lac", -HALF, 3.24, zz - 0.05, HALF, 3.35, zz + 0.05, 0.008, "ew")
	for j in 38:
		var x := -9.4 + 0.51 * j
		k.bx("n.pale", x - 0.016, 3.35, -9.45, x + 0.016, 3.385, -5.75, 0.0, "")
	# trumpets, all of them mouth down; nobody has to stoop, and everybody does
	for j in 9:
		var x := -8.4 + 2.1 * j
		var zz := -8.45 if j % 2 else -7.35
		Herbs.trumpets(k, W(x - 0.95, 3.34, zz + 0.35), W(x + 0.95, 3.06, zz - 0.25), 6, j * 13)
	for j in 16:
		var x := -9.2 + 1.22 * j
		k.put(Herbs.vine(k, "lf.vine%d" % (j % 3), 0.8, [0.6, 1.0][j % 2], j % 2), k.at(W(x, 3.42, [-9.2, -6.0][j % 2]), j * 1.1))
	# cups: some of them have a lamp in them
	for q: Array in [[-7.05, -6.45, 1], [-4.35, -6.35, 0], [-3.05, -8.95, 1], [-1.35, -6.45, 0], [0.15, -6.30, 1], [1.65, -8.95, 0], [2.95, -6.40, 0], [4.25, -8.90, 1], [5.95, -6.60, 0], [7.35, -6.85, 1], [-8.65, -6.75, 0], [8.85, -8.85, 0]]:
		k.put(Herbs.cup(k, int(q[2]) == 1), Transform3D(Basis(Vector3.UP, float(q[0]) * 1.7).scaled(Vector3.ONE * 1.15), W(q[0], 3.10, q[1])))


static func _pots(z: Node3D, k: Kit) -> void:
	for j in 9:
		var x := 8.0 - 2.0 * j
		k.push(k.at(W(x, 0.80, -HALF)))
		O.niche(k, 0.96, 1.60, 0.46, {"back": "t.green4", "side": "n.lac", "floor": "n.bas.b", "steps": 3, "rise": 0.42})
		k.bx("n.bas.b", -0.56, -0.075, -0.02, 0.56, 0.0, 0.15, 0.014, "n")
		for s: float in [-1.0, 1.0]:
			k.bx("n.lac", s * 0.525 - 0.045, 0.0, 0.0, s * 0.525 + 0.045, 1.66, 0.07, 0.010, "nb")
			k.bx("n.giltb", s * 0.490 - 0.006, 0.0, 0.05, s * 0.490 + 0.006, 1.62, 0.074, 0.0, "nb")
		k.bx("n.lac", -0.62, 1.62, 0.0, 0.62, 1.74, 0.09, 0.012, "n")
		# each of them under a glass, and a butter lamp beside it: the colour is in the berries, and one sees it across the room
		if j < 8:
			k.put(Herbs.bell(k, 0.285, 0.86), k.at(W(0.04, 0, -0.17), j * 0.7))
			k.put(Herbs.pot(k, [0, 2, 0, 1, 2, 0, 1, 0][j], [0.140, 0.085, 0.135, 0.130, 0.080, 0.150, 0.130, 0.135][j]), k.at(W(0.04, 0.050, -0.17)))
			k.put(Herbs.poison(k, j), k.at(W(0.04, 0.050 + Herbs.pot_h([0, 2, 0, 1, 2, 0, 1, 0][j], [0.140, 0.085, 0.135, 0.130, 0.080, 0.150, 0.130, 0.135][j]), -0.17), j * 1.3))
			O.light_butter(k, W(-0.385, 0.0, -0.10), 0.0, 0.95)
			z.call("omni", W(x - 0.36, 0.80 + 0.20, -HALF - 0.05), WARM, 0.42, 1.35, {"shadow": false, "spec": 0.35, "fog": 0.0, "att": 0.7, "nogi": true})
		else:
			k.lathe_at("n.dung", V(0.04, -0.17), PackedVector2Array([V(0.325, 0.0052), V(0.300, 0.0062), V(0.285, 0.0052)]), 36)      # (the ring a glass has left, and its lamp, which is out)
			k.put(O.butter(k), Transform3D(Basis.from_scale(Vector3.ONE * 0.95), W(-0.385, 0.0, -0.10)))
		k.put(P.tag(k), k.at(W(0.30, 0.10, 0.155), 0.0))
		k.pop()
	# the water for them: a crock, a dipper, a stool on which whoever talks to them sits
	k.push(k.at(W(-9.15, 0, -8.95)))
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.31, 0.22), V(0.33, 0.45), V(0.27, 0.66), V(0.29, 0.70), V(0.29, 0.70), V(0.25, 0.70), V(0.24, 0.62)]), 24)
	k.lathe("water", PackedVector2Array([V(0.27, 0.60), V(0.0, 0.60)]), 24)
	k.tube("n.pale", PackedVector3Array([W(0.10, 0.62, 0.10), W(0.36, 0.86, 0.26)]), 0.012, 6, true)
	k.sol_cyl(Vector3.ZERO, 0.33, 0.7)
	k.pop()
	k.put(P.stool(k), k.at(W(-7.0, 0, -9.12), 0.3))


# ------------------------------------------------------------------ T7. the tea pavilion
## one side of its platform, in the plane z 0 and facing +z, from x0 to x1: a row of n black arches cut in small foils, inlaid stone behind them, a moulding with a gilt line
static func _skirt(k: Kit, x0: float, x1: float, n: int) -> void:
	var w := (x1 - x0) / n
	k.quad("n.pietra", W(x0, 0.0, -0.055), W(x1, 0.0, -0.055), W(x1, DECK - 0.05, -0.055), W(x0, DECK - 0.05, -0.055), Vector3.BACK)
	k.bx("n.lac", x0, 0.0, -0.05, x1, 0.045, 0.014, 0.006, "nb")
	k.bx("n.lac", x0, DECK - 0.055, -0.05, x1, DECK, 0.022, 0.008, "tn")
	k.quad("n.lac", W(x0, DECK, 0.0155), W(x1, DECK, 0.0155), W(x1, DECK, -0.001), W(x0, DECK, -0.001), Vector3.UP)      # (the boards end where the arches begin)
	k.bx("n.giltb", x0, DECK - 0.068, -0.02, x1, DECK - 0.055, 0.015, 0.0, "tn")
	for j in n:
		k.push(k.at(W(x0 + w * (j + 0.5), 0.045, 0.0)))
		O.cusped(k, "n.lac", w - 0.046, DECK - 0.113, {"spring": 0.080, "rise": 0.128, "foils": 7, "depth": 0.013, "t": 0.045})
		k.pop()
	for j in n + 1:
		var x := x0 + w * j
		k.bx("n.lac", maxf(x0, x - 0.024), 0.045, -0.05, minf(x1, x + 0.024), DECK - 0.068, 0.012, 0.004, "tbn")


## a bolster (part): `L` long, r thick, lying along x with its foot at y 0; its ends drawn together under a gilt button, two bands of another stuff round it
static func _bolster(k: Kit, L: float, r: float, key: String, band: String) -> String:
	var nm := "bolster_%d_%s" % [int(L * 100.0), key.replace(".", "")]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(-L * 0.5, r * 0.94, 0)))
		p.lathe(key, PackedVector2Array([V(0.0, 0.020), V(r * 0.30, 0.012), V(r * 0.72, 0.004), V(r * 0.93, 0.030), V(r, 0.080), V(r * 1.03, L * 0.30), V(r * 1.015, L * 0.5), V(r * 1.03, L * 0.70), V(r, L - 0.080), V(r * 0.93, L - 0.030), V(r * 0.72, L - 0.004), V(r * 0.30, L - 0.012), V(0.0, L - 0.020)]), 26)
		for y: float in [0.115, L - 0.115]:
			p.lathe(band, PackedVector2Array([V(r * 1.005, y - 0.034), V(r * 1.040, y - 0.030), V(r * 1.040, y + 0.030), V(r * 1.005, y + 0.034)]), 26)
		for y: float in [0.012, L - 0.012]:
			p.ball("n.gilt", W(0, y, 0), r * 0.17, 9)
		p.pop()
	return nm


## a rug of white felt from (x0, z0) to (x1, z1) on a floor at y, with a border and nine lozenges of two other felts sewn on it. The fire stands on the ninth
static func _felt(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	k.bx("n.feltw", x0, y, z0, x1, y + 0.010, z1, 0.004, "b")
	for e: Array in [[0.050, 0.165, "n.feltg"], [0.190, 0.212, "n.feltk"]]:
		k.band(e[2], rect(x0 + float(e[0]), z0 + float(e[0]), x1 - float(e[0]), z1 - float(e[0])), rect(x0 + float(e[1]), z0 + float(e[1]), x1 - float(e[1]), z1 - float(e[1])), y + 0.0125)
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	var px := (x1 - x0 - 0.46) / 3.0
	var pz := (z1 - z0 - 0.46) / 3.0
	for a in 3:
		for b in 3:
			var c := V(cx + px * (a - 1.0), cz + pz * (b - 1.0))
			for q: Array in [[0.96, "n.feltg", 0.0122], [0.62, "n.feltw", 0.0140], [0.44, "n.feltk", 0.0156], [0.16, "n.feltw", 0.0172]]:
				var u := px * 0.5 * float(q[0])
				var v := pz * 0.5 * float(q[0])
				k.flat(q[1], PackedVector2Array([c + V(0, -v), c + V(u, 0), c + V(0, v), c + V(-u, 0)]), y + float(q[2]))


static func _tea(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var host: Node = z.get("host")
	var x0: float = TEA[0]
	var z0: float = TEA[1]
	var x1: float = TEA[2]
	var z1: float = TEA[3]
	var hx := HEARTH.x
	var ni: float = STEPS[0]
	var no: float = STEPS[1]
	var td: float = STEPS[2]
	var xs := x1 - 2.0 * td
	# the platform, with two flights of three steps let into its front
	for q: Array in [[x0, -ni, x1, ni], [x0, -no, xs, -ni], [x0, ni, xs, no], [x0, z0, x1, -no], [x0, no, x1, z1]]:
		k.flat("f.boardk", rect(q[0], q[1], q[2], q[3]), DECK)
		k.sol_box(q[0], -0.2, q[1], q[2], DECK, q[3])
	for s: float in [-1.0, 1.0]:
		var za := minf(s * ni, s * no)
		var zb := maxf(s * ni, s * no)
		for j in 2:
			var xb := x1 - td * j
			k.sb("n.beam", xb - td, 0.0, za, xb, DECK * (j + 1) / 3.0, zb, 0.006, "bwsn")
			k.bx("n.giltb", xb - 0.010, DECK * (j + 1) / 3.0 - 0.030, za, xb + 0.003, DECK * (j + 1) / 3.0 - 0.014, zb, 0.0, "wsn")
		k.quad("n.lac", W(xs, DECK * 2.0 / 3.0, za), W(xs, DECK * 2.0 / 3.0, zb), W(xs, DECK, zb), W(xs, DECK, za), Vector3.RIGHT)
		k.bx("n.giltb", xs - 0.010, DECK - 0.026, za, xs + 0.004, DECK - 0.010, zb, 0.0, "wsn")
		for q: Array in [[s * ni, s], [s * no, -s]]:
			k.quad("n.lac", W(xs, 0.0, q[0]), W(x1, 0.0, q[0]), W(x1, DECK, q[0]), W(xs, DECK, q[0]), W(0, 0, q[1]))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(x1, 0, 0)))
	_skirt(k, -ni, ni, 4)
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", minf(s * no, s * z1), 0.0, -0.05, maxf(s * no, s * z1), DECK, 0.016, 0.006, "tnb")
		k.quad("n.lac", W(minf(s * no, s * z1), DECK, 0.0115), W(maxf(s * no, s * z1), DECK, 0.0115), W(maxf(s * no, s * z1), DECK, -0.001), W(minf(s * no, s * z1), DECK, -0.001), Vector3.UP)
		k.bx("n.giltb", minf(s * no, s * z1), DECK - 0.068, -0.02, maxf(s * no, s * z1), DECK - 0.055, 0.019, 0.0, "tn")
	k.pop()
	k.push(k.at(W(0, 0, z1)))
	_skirt(k, x0, x1, 5)
	k.pop()
	k.push(k.at(W(0, 0, z0), PI))
	_skirt(k, -x1, -x0, 5)
	k.pop()
	# felt on it: a white rug under everything, a green one in front of the fire
	_felt(k, -9.46, -2.12, -7.30, 2.12, DECK)
	k.bx("n.feltg", -7.25, DECK, -1.20, -6.76, DECK + 0.010, 1.20, 0.004, "b")
	k.band("n.feltw", rect(-7.215, -1.165, -6.795, 1.165), rect(-7.195, -1.145, -6.815, 1.145), DECK + 0.0122)
	# the fire: a brazier of brass on four bent legs, on a plate of iron, and it stands on the ninth lozenge
	k.push(k.at(W(hx, DECK + 0.010, 0)))
	k.sb("n.iron2", -0.40, 0.0, -0.40, 0.40, 0.014, 0.40, 0.004, "b")
	k.prism("n.brz", rect(-0.235, -0.235, 0.235, 0.235), 0.195, 0.300, {"bot": true, "top": false})
	k.prism("n.brz", rect(-0.275, -0.275, 0.275, 0.275), 0.300, 0.328, {"bot": true, "top": false})
	k.band("n.brz", rect(-0.275, -0.275, 0.275, 0.275), rect(-0.225, -0.225, 0.225, 0.225), 0.328)
	for q: Array in [[-0.278, -0.278, 0.278, -0.274], [-0.278, 0.274, 0.278, 0.278], [-0.278, -0.274, -0.274, 0.274], [0.274, -0.274, 0.278, 0.274]]:
		k.bx("n.giltb", q[0], 0.306, q[1], q[2], 0.321, q[3], 0.0)
	k.flat("g.ember", rect(-0.226, -0.226, 0.226, 0.226), 0.308)
	k.lathe("g.ember", PackedVector2Array([V(0.19, 0.309), V(0.13, 0.336), V(0.05, 0.352), V(0.0, 0.354)]), 14)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var leg := Kit.bend(PackedVector3Array([W(sx * 0.205, 0.285, sz * 0.205), W(sx * 0.300, 0.205, sz * 0.300), W(sx * 0.215, 0.085, sz * 0.215), W(sx * 0.290, 0.024, sz * 0.290)]), 0.06, 4)
			var thick := PackedFloat32Array()
			for e in leg.size():
				var t := e / float(leg.size() - 1)
				thick.append(lerpf(0.027, 0.015, smoothstep(0.0, 0.75, t)) + 0.008 * smoothstep(0.85, 1.0, t))
			k.tube("n.brz", leg, thick, 8, true)
			k.ball("n.gilt2", W(sx * 0.268, 0.345, sz * 0.268), 0.022, 9)
	for j in 6:
		var a := TAU * j / 6.0
		k.tube("n.tar", PackedVector3Array([W(cos(a) * 0.04, 0.362, sin(a) * 0.04), W(cos(a + 0.2) * 0.19, 0.322, sin(a + 0.2) * 0.19)]), 0.018, 6, true)
	k.put(O.flame(k, 0.06, 0.16), k.at(W(0.02, 0.340, 0.02)))
	k.put(O.flame(k, 0.045, 0.11), k.at(W(-0.09, 0.335, -0.06)))
	k.put(O.flame(k, 0.045, 0.11), k.at(W(0.08, 0.332, 0.10)))
	k.sol_box(-0.30, 0.0, -0.30, 0.30, 0.34, 0.30)
	k.pop()
	# four posts, beams over them, a roof with the same eaves as the tower's; before it an arch as wide as the platform, cut in seventeen foils
	var px := x1 - 0.10
	var pz := z1 - 0.09
	var top := 2.97
	for q: Array in [[px, -pz], [-9.58, -pz], [px, pz], [-9.58, pz]]:
		k.bx("n.lac", float(q[0]) - 0.065, DECK, float(q[1]) - 0.065, float(q[0]) + 0.065, top, float(q[1]) + 0.065, 0.014, "b")
		for e: Array in [[DECK, 0.10, "n.iron", 0.010], [DECK + 0.10, 0.018, "n.giltb", 0.014], [1.78, 0.016, "n.giltb", 0.006], [2.06, 0.016, "n.giltb", 0.006]]:
			k.bx(e[2], float(q[0]) - 0.065 - float(e[3]), e[0], float(q[1]) - 0.065 - float(e[3]), float(q[0]) + 0.065 + float(e[3]), float(e[0]) + float(e[1]), float(q[1]) + 0.065 + float(e[3]), 0.003, "")
		k.sol_cyl(W(q[0], 0, q[1]), 0.08, top)
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", x0, top, s * pz - 0.06, x1 + 0.12, top + 0.13, s * pz + 0.06, 0.012, "w")
		O.valance(k, "c.green", -9.50, px - 0.07, top - 0.01, 0.24, s * pz)
		O.rail(k, V(-9.51, s * pz), V(px - 0.07, s * pz), DECK, {"h": 0.40, "bay": 1.35, "no_first": true, "no_last": true})
	for x: float in [-9.58, -8.19, px]:
		k.bx("n.lac", x - 0.05, top + 0.02, z0 - 0.06, x + 0.05, top + 0.12, z1 + 0.06, 0.010, "")
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(px + 0.030, 2.14, 0)))
	O.cusped(k, "n.lac", 2.0 * (pz - 0.065), top - 2.14, {"spring": 0.05, "rise": 0.60, "foils": 17, "depth": 0.040, "t": 0.06, "back": true})
	k.pop()
	k.flat("n.coff", rect(x0, z0 + 0.03, x1 + 0.105, z1 - 0.03), top + 0.135, false)
	O.eave(k, PackedVector2Array([V(x0, z0 + 0.06), V(x1 + 0.10, z0 + 0.06), V(x1 + 0.10, z1 - 0.06), V(x0, z1 - 0.06)]), top + 0.13, 0.56, {"at": V(-7.5, -12.0), "boss": 0.0, "deep": 0.62, "twig": "n.twigk", "tip": "n.giltb"})
	k.flat("n.slate", rect(x0, z0 - 0.32, x1 + 0.48, z1 + 0.32), top + 0.692)
	k.flat("n.slate", rect(x0, z0 - 0.32, x1 + 0.48, z1 + 0.32), top + 0.6885, false)
	for j in 14:      # the moss on its roof, and what has sown itself there
		k.put(Herbs.clump(k, ["lf.frond", "lf.ivy", "lf.lace"][j % 3], 0.6, 0.42, 7, j % 3), k.at(W(lerpf(x0 + 0.4, x1 + 0.2, h1(j, 41)), top + 0.69, lerpf(z0 - 0.1, z1 + 0.1, h1(j, 42))), j * 1.2))
	for j in 7:
		k.put(Herbs.vine(k, "lf.vine%d" % (j % 3), 0.8, [0.6, 0.8][j % 2], j % 2), k.at(W(x1 + 0.45, top + 0.72, -2.1 + 0.7 * j), j))
	for s: float in [-1.0, 1.0]:      # a lamp at either corner of the roof: they light the steps, and what is carved in front of them
		k.put(O.hexlamp(k, 0.22, 0.13, 0.27, "p.oil"), k.at(W(-6.06, top + 0.14, s * 2.45)))
	z.set_meta("tealamps", top + 0.14 - 0.22 - 0.15)
	# the Host in his niche, two lamps at his feet; his tongue is a ladle, and there is something in it
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, DECK, 0)))
	O.niche(k, 1.70, 2.54, 0.52, {"back": "t.green4", "side": "n.lac", "floor": "n.bas.b", "steps": 5, "rise": 0.70})
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.90 - 0.05, 0.0, 0.0, s * 0.90 + 0.05, 2.60, 0.07, 0.010, "nb")
		O.light_butter(k, W(s * 0.68, 0.004, -0.22), 0.0, 1.2)
	k.tube("n.iron", PackedVector3Array([W(0, 1.92, -0.51), W(0, 1.92, 0.20)]), 0.030, 8)
	k.pop()
	var up := DECK - 0.12
	var s := 0.55
	var c := W(hx - 1.84 * s, 0.88 + 2.06 * s + up, 0.0)
	k.put(Masks.mask(k, m, "host", s, {}), Transform3D(Basis(Vector3.UP, PI * 0.5), c))
	k.sol_box(-HALF, DECK, -0.64, -8.96, 3.0, 0.64)
	k.sol_box(-8.96, DECK, -0.13, hx - 0.30, 2.0, 0.13)
	k.sol_box(hx - 0.30, 1.0, -0.10, hx + 0.15, 1.6, 0.10)
	k.tube("l.green", PackedVector3Array([W(hx - 0.01, 0.875 + up, 0.0), W(hx + 0.004, 0.80 + up, 0.0), W(hx + 0.004, 0.965, 0.0)]), [0.007, 0.004, 0.003], 5)
	# the kettle over the coals, on its chain
	k.push(k.at(W(0, 0.385, 0)))
	k.lathe_at("n.iron2", V(hx, 0), PackedVector2Array([V(0.0, 0.365), V(0.10, 0.37), V(0.150, 0.43), V(0.155, 0.50), V(0.125, 0.575), V(0.085, 0.60), V(0.085, 0.60), V(0.075, 0.595), V(0.10, 0.56), V(0.0, 0.54)]), 22)
	k.lathe_at("water", V(hx, 0), PackedVector2Array([V(0.105, 0.568), V(0.0, 0.568)]), 18)
	k.tube("n.iron2", Kit.bend(PackedVector3Array([W(hx, 0.46, 0.13), W(hx, 0.50, 0.21), W(hx, 0.585, 0.245)]), 0.05, 4), 0.016, 7)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(hx - 0.13, 0.56, 0.0), W(hx - 0.15, 0.80, -0.10), W(hx, 1.05, -0.16), W(hx + 0.15, 0.80, -0.10), W(hx + 0.13, 0.56, 0.0)]), 0.09, 4), 0.007, 6)
	k.tube("n.iron", PackedVector3Array([W(hx, 1.02, -0.16), W(hx, top + 0.13 - 0.385, -0.16)]), 0.009, 6)
	for j in 4:
		k.ball("n.iron", W(hx, 1.10 + 0.40 * j, -0.16), 0.022, 7)
	k.pop()
	P.steam(z, "TeaSteam", W(hx, 1.00, 0.02), 0.20, 1.20, {"opacity": 0.34})
	# cushions for two and one for him; bolsters along the rails
	var y := DECK + 0.012
	for q: Array in [[-7.16, -0.35, PI * 0.5, "c.green"], [-8.30, -1.36, 0.0, "c.green"], [-8.30, 1.38, 0.0, "c.black"]]:
		k.push(k.at(W(q[0], y, q[1]), q[2]))
		P.cushion(k, 0.62, 0.10, q[3])
		k.pop()
	for q: Array in [[-9.02, -2.17, 0.02, "c.green", "n.feltw"], [-8.16, -2.17, -0.03, "n.feltw", "c.green"], [-7.86, 2.17, 0.04, "c.green", "n.feltw"]]:
		k.put(_bolster(k, 0.78, 0.115, q[3], q[4]), k.at(W(q[0], y, q[1]), q[2]))
	# three small tables: one for each guest, and his, with four tins on it, a bowl for the slops, and a churn of cedar and brass beside it
	k.put(P.lowtable(k, 0.44, 0.27, 0.24), k.at(W(-7.72, y, -0.45), PI * 0.5))
	k.put(P.lowtable(k, 0.44, 0.27, 0.24), k.at(W(-8.30, y, -0.73)))
	k.put(P.lowtable(k, 0.82, 0.27, 0.24), k.at(W(-9.06, y, 2.00)))
	var ty := y + 0.24
	for j in 4:
		var p := V(-9.36 + 0.17 * j, 2.02)
		k.lathe_at(["l.green", "n.lac", "n.bone", "l.green"][j], p, PackedVector2Array([V(0.0, ty), V(0.050, ty), V(0.060, ty + 0.036), V(0.058, ty + 0.116), V(0.034, ty + 0.146), V(0.034, ty + 0.146), V(0.036, ty + 0.166), V(0.0, ty + 0.171)]), 14)
		k.lathe_at("n.giltb", p, PackedVector2Array([V(0.0588, ty + 0.096), V(0.0605, ty + 0.102), V(0.0588, ty + 0.108)]), 14)
	k.push(k.at(W(-8.80, ty, 1.98)))
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.075, 0.05), V(0.075, 0.05), V(0.066, 0.05), V(0.044, 0.01), V(0.0, 0.008)]), 16)
	k.tube("n.pale", PackedVector3Array([W(-0.03, 0.05, -0.02), W(0.12, 0.13, 0.05)]), [0.013, 0.006], 6, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, 0.03), W(-9.30, y, 1.30)))
	k.lathe("n.beam", PackedVector2Array([V(0.0, 0.0), V(0.098, 0.0), V(0.088, 0.36), V(0.080, 0.72), V(0.080, 0.72), V(0.066, 0.72), V(0.066, 0.66)]), 22)
	for e: Array in [[0.012, 0.045, 0.100], [0.170, 0.030, 0.0955], [0.345, 0.045, 0.091], [0.520, 0.030, 0.0875], [0.672, 0.050, 0.0835]]:
		k.lathe("n.mantra" if float(e[1]) > 0.04 else "n.brz", PackedVector2Array([V(float(e[2]) - 0.004, float(e[0])), V(float(e[2]) + 0.0025, float(e[0]) + 0.004), V(float(e[2]) + 0.0025, float(e[0]) + float(e[1]) - 0.004), V(float(e[2]) - 0.004, float(e[0]) + float(e[1]))]), 22)
	k.lathe("n.pale", PackedVector2Array([V(0.066, 0.690), V(0.0, 0.692)]), 18)
	k.tube("n.pale", PackedVector3Array([W(0, 0.66, 0), W(0.012, 1.02, 0.008)]), 0.013, 8)
	k.ball("n.brz", W(0.012, 1.035, 0.008), 0.028, 10)
	k.sol_cyl(Vector3.ZERO, 0.10, 1.0)
	k.pop()
	k.put(O.hexlamp(k, 0.30, 0.15, 0.30, "p.oil"), k.at(W(-9.05, top + 0.12, -1.55)))
	k.put(O.hexlamp(k, 0.30, 0.15, 0.30, "p.oil"), k.at(W(-7.55, top + 0.12, 1.62)))
	P.hook(z, k, W(px, 1.42, -pz - 0.068), PI, "green", "Over the hearth a ladle turns, and goes on dripping, into the fire. “Ah,” says the monk. “You will want the *other* tin.”")
	# the plant at the guests' elbow
	var pot := W(-6.92, DECK + 0.012, -1.02)
	k.put(Herbs.pot(k, 0, 0.17), k.at(pot))
	k.sol_cyl(pot, 0.17, 0.3)
	var py := pot.y + Herbs.pot_h(0, 0.17)
	for j in 9:
		var a := j * 2.4
		k.tube("n.twig", Kit.bend(PackedVector3Array([W(pot.x + 0.03 * cos(a), py - 0.02, pot.z + 0.03 * sin(a)), W(pot.x + 0.07 * cos(a), py + 0.30 + 0.05 * (j % 3), pot.z + 0.07 * sin(a)), W(pot.x + 0.24 * cos(a), py + 0.36 - 0.05 * (j % 4), pot.z + 0.24 * sin(a))]), 0.12, 4), 0.0035, 4)
	for j in 5:      # its leaves are on the felt
		k.push(Transform3D(Basis(Vector3.UP, j * 1.7) * Basis(Vector3.RIGHT, 0.06), W(pot.x - 0.20 + 0.19 * cos(j * 1.3 + 2.2), pot.y + 0.007, pot.z + 0.20 + 0.16 * sin(j * 1.3 + 2.2))))
		k.quad("n.straw", W(-0.018, 0, 0.055), W(0.018, 0, 0.055), W(0.012, 0.004, -0.055), W(-0.012, 0.004, -0.055), Vector3.UP)
		k.pop()
	var lk := Kit.new()
	lk.quad("n.straw", W(-0.020, 0, 0.06), W(0.020, 0, 0.06), W(0.012, 0.010, -0.06), W(-0.012, 0.010, -0.06), Vector3.UP)
	lk.quad("n.straw", W(-0.012, 0.009, -0.06), W(0.012, 0.009, -0.06), W(0.020, -0.001, 0.06), W(-0.020, -0.001, 0.06), Vector3.DOWN)
	var hang := Transform3D(Basis(Vector3.RIGHT, 1.1), W(pot.x - 0.20, py + 0.30, pot.z + 0.10))
	var last: Node3D = z.call("mover", "LastLeaf", lk, hang)
	# the cup
	var ck := Kit.new()
	ck.lathe("n.bone", PackedVector2Array([V(0.0, 0.0), V(0.026, 0.0), V(0.026, 0.0), V(0.030, 0.008), V(0.048, 0.030), V(0.052, 0.058), V(0.052, 0.058), V(0.048, 0.058), V(0.043, 0.030), V(0.0, 0.012)]), 20)
	ck.lathe("l.green", PackedVector2Array([V(0.047, 0.047), V(0.0, 0.047)]), 18)
	var cat := W(-7.72, ty + 0.001, -0.45)
	var cup: Node3D = z.call("mover", "TeaCup", ck, k.at(cat))
	var curl := P.steam(z, "CupSteam", cat + W(0, 0.05, 0), 0.07, 0.42, {"opacity": 0.26})
	var st := {"in": "tray", "leaf": -1.0}
	var good := func() -> bool: return bool(host.call("paid", "green"))
	z.call("use", cat + W(0, 0.05, 0), "Take the cup", func(_c: Dictionary) -> bool:
		st["in"] = "hand"
		cup.visible = false
		curl.visible = false
		host.call("sound", "tick", z.transform * cat, 0.4)
		if bool(good.call()):
			host.call("toast", "Tea", "He has moved another tin to the front of the shelf. It smells of smoke, and of rain on a road.", 7.0)
		else:
			host.call("toast", "“Please,” says the monk", "He has not looked at your hands. It is a clear deep green, like a pond, and it has no smell at all.\n\nThere is a fern at your elbow. That is, there was.", 9.0)
		return true, {"kind": "use", "reach": 2.3, "id": "cup", "until": func() -> bool: return str(st["in"]) != "tray"})
	var back := func() -> void:
		var tw := z.create_tween()
		tw.tween_interval(40.0)
		tw.tween_callback(func() -> void:
			st["in"] = "tray"
			cup.visible = true
			curl.visible = true)
	z.call("use", cat + W(0, 0.22, 0), "Drink it", func(_c: Dictionary) -> bool:
		st["in"] = "drunk"
		back.call()
		if bool(good.call()):
			host.call("toast", "Only tea", "It is very good. That is what is so sad about it, says the monk: they grow such tea, and then they think over it, and it gets cold.", 8.0)
			return true
		host.call("set_flag", "fell.tea")
		var zs: Dictionary = host.get("zones")
		host.call("pass_time", 2.6, "“It is polite,” somebody says", "One has been put away very neatly, with one's shoes side by side. One's bag is not here, but there is a tag where it was.\n\n*Next door. Nothing has been taken out that was not ours.*" if zs.has("under") and (zs["under"] as Node).has_meta("cell") else "One has been laid down on the mat, on one's side, with one's shoes side by side and a cushion under one's head. The monk has gone on with his work.\n\n“You were tired,” he says.", func() -> void:
			if zs.has("under") and (zs["under"] as Node).has_meta("cell"):
				var cell: Array = (zs["under"] as Node).get_meta("cell")
				(zs["under"] as Node).call("receive", "tea")
				host.call("stand", "under", cell[0], cell[1])
			else:
				host.call("stand", "s4", W(-7.72, DECK + 0.05, 1.55), 120.0))
		return true, {"kind": "use", "reach": 9.0, "id": "drink", "until": func() -> bool: return str(st["in"]) != "hand"})
	z.call("use", W(pot.x, py + 0.12, pot.z), "Pour it into the pot", func(_c: Dictionary) -> bool:
		st["in"] = "poured"
		st["leaf"] = 0.0
		back.call()
		host.call("sound", "splash", z.transform * pot, 0.25)
		if bool(host.call("has", "tea.poured")):
			host.call("toast", "Again?", "“It cannot get any deader,” he says, “but it likes to be asked.”", 6.0)
			return true
		host.call("set_flag", "tea.poured")
		host.call("give", "cure", 1)
		host.call("toast", "The last leaf comes off", "He watches it all the way down.\n\n“Now that,” says the monk, “is what I call well brought up,” and he gives you something for the road. It has white wax on it. *Before,* he says, *not after.*", 10.0)
		return true, {"kind": "use", "reach": 2.0, "id": "pour", "until": func() -> bool: return str(st["in"]) != "hand"})
	z.call("tick", func(dt: float) -> void:
		var t: float = st["leaf"]
		if t < 0.0 or t > 2.6:
			return
		t += dt
		st["leaf"] = t
		var f := clampf(t / 2.4, 0.0, 1.0)
		last.transform = Transform3D(Basis(Vector3.UP, 2.4 * f) * Basis(Vector3.RIGHT, 1.1 * (1.0 - f) + 0.7 * sin(t * 5.0) * (1.0 - f)), hang.origin.lerp(W(pot.x - 0.27, pot.y + 0.008, pot.z + 0.30), f) + W(0.07 * sin(t * 4.0) * (1.0 - f), 0, 0)))


# ------------------------------------------------------------------ the south side: where it is made
## what stands on the board under the bench: crocks with a cloth tied over each, a flat basket of what has dried, a sack
static func _under_the_bench(k: Kit) -> void:
	for v in 3:
		var nm := "crock%d" % v
		if not k.has_part(nm):
			var p := k.part(nm, 0.0)
			var r: float = [0.115, 0.095, 0.130][v]
			var h: float = [0.36, 0.28, 0.24][v]
			p.lathe(["n.bone", "n.brz", "n.bone"][v], PackedVector2Array([V(0.0, 0.0), V(r * 0.70, 0.0), V(r * 0.78, 0.012), V(r, h * 0.42), V(r * 0.98, h * 0.62), V(r * 0.70, h * 0.88), V(r * 0.72, h * 0.93)]), 20)
			var rows: Array = []      # the cloth: a cap, a waist where the string is, a frill that stands off below it
			for q: Vector2 in [V(0.004, h + 0.014), V(r * 0.55, h + 0.010), V(r * 0.78, h - 0.012), V(r * 0.77, h * 0.905), V(r * 1.02, h * 0.79)]:
				var row := PackedVector3Array()
				for c in 25:
					var a := TAU * c / 24.0
					var w := 1.0 + (0.075 * sin(a * 9.0) if q.y < h * 0.85 else 0.0)
					row.append(W(cos(a) * q.x * w, q.y, sin(a) * q.x * w))
				rows.append(row)
			p.sheet("c.sack", rows, true, 1.0, true)
	for v: Array in [["crock0", -2.02, 9.02, 0.3], ["crock1", -1.74, 8.99, 1.2], ["crock0", -1.47, 9.05, 2.2], ["crock2", -1.17, 9.00, 0.7], ["crock1", -0.90, 9.04, 2.9], ["crock2", -1.60, 9.36, 1.9], ["crock0", -1.05, 9.38, 0.1], ["crock1", 1.14, 9.03, 0.4]]:
		k.put(v[0], k.at(W(v[1], 0.27, v[2]), v[3]))
		var r: float = {"crock0": 0.115, "crock1": 0.095, "crock2": 0.130}[v[0]]
		var h: float = {"crock0": 0.36, "crock1": 0.28, "crock2": 0.24}[v[0]]
		k.lathe_at("n.ropek", V(v[1], v[2]), PackedVector2Array([V(r * 0.77, 0.27 + h * 0.893), V(r * 0.83, 0.27 + h * 0.905), V(r * 0.77, 0.27 + h * 0.917)]), 16)
	# the basket: a rim, a shallow bowl of reed, and three handfuls
	k.lathe_at("n.reed", V(0.26, 9.08), PackedVector2Array([V(0.0, 0.275), V(0.17, 0.275), V(0.265, 0.345), V(0.275, 0.385), V(0.275, 0.385), V(0.258, 0.385), V(0.16, 0.300), V(0.0, 0.296)]), 26)
	k.lathe_at("n.rope", V(0.26, 9.08), PackedVector2Array([V(0.262, 0.380), V(0.272, 0.396), V(0.282, 0.380), V(0.272, 0.368), V(0.262, 0.380)]), 26)
	for j in 3:
		k.put(Herbs.clump(k, ["lf.dry", "lf.moss", "lf.dry"][j], 0.26, 0.20, 7, j), k.at(W(0.18 + 0.10 * j, 0.300, 9.02 + 0.07 * (j % 2)), j * 1.9))
	k.put(P.sack(k, 1), Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 0.62), W(0.74, 0.272, 9.12)))


static func _workshop(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	# the bench
	k.bx("n.beam", -2.30, 0.80, 8.78, 1.40, 0.86, 9.60, 0.010)
	for x: float in [-2.20, -0.45, 1.30]:
		k.bx("n.beam", x - 0.05, 0.0, 8.86, x + 0.05, 0.80, 8.96, 0.008, "tb")
		k.bx("n.beam", x - 0.05, 0.0, 9.46, x + 0.05, 0.80, 9.56, 0.008, "tb")
	k.bx("n.plank", -2.24, 0.24, 8.84, 1.34, 0.27, 9.58, 0.006)
	k.sol_box(-2.30, 0.0, 8.78, 1.40, 0.86, 9.65)
	_under_the_bench(k)
	k.push(k.at(W(-1.02, 0.86, 9.10)))      # a mortar as big as a head
	k.lathe("n.bas.b", PackedVector2Array([V(0.0, 0.0), V(0.075, 0.0), V(0.085, 0.02), V(0.062, 0.05), V(0.105, 0.12), V(0.120, 0.20), V(0.120, 0.20), V(0.098, 0.20), V(0.070, 0.10), V(0.0, 0.07)]), 24)
	k.tube("n.bas", PackedVector3Array([W(0.02, 0.085, 0.0), W(-0.10, 0.30, 0.03)]), [0.030, 0.016], 9, true)
	k.pop()
	k.push(k.at(W(-0.22, 0.86, 9.08), 0.12))      # a board, a knife like a new moon, what is on the board
	k.bx("n.pale", -0.24, 0.0, -0.15, 0.24, 0.025, 0.15, 0.006, "b")
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0.05, 0.030, 0.06)))
	var bl := PackedVector2Array()
	for j in 13:
		var a := PI * j / 12.0
		bl.append(V(cos(a) * 0.095, -sin(a) * 0.055))
	for j in range(12, -1, -1):
		var a := PI * j / 12.0
		bl.append(V(cos(a) * 0.085, -sin(a) * 0.022 + 0.004))
	O.slab(k, "n.blade2", bl, -0.002, 0.002)
	k.pop()
	k.put(Herbs.clump(k, "lf.night", 0.24, 0.12, 7, 2, 2.0), k.at(W(-0.12, 0.026, -0.04)))
	k.pop()
	# twenty-four small bottles, in three colours of wax, and a gap
	k.bx("n.lac", -2.16, 0.86, 9.36, -1.20, 0.90, 9.54, 0.006, "b")
	k.bx("n.lac", -2.16, 0.90, 9.45, -1.20, 0.98, 9.54, 0.006, "b")
	for j in 24:
		if j == 14:
			continue
		var row := j / 12
		var p := W(-2.11 + 0.080 * (j % 12), 0.90 if row == 0 else 0.98, 9.405 if row == 0 else 9.495)
		var hue: String = ["blue", "green", "white"][(j % 12) / 4]
		if not k.has_part("vial_" + hue):
			var q := k.part("vial_" + hue, 22.0)
			q.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.0), V(0.027, 0.02), V(0.026, 0.055), V(0.010, 0.075), V(0.010, 0.095), V(0.0, 0.096)]), 10)
			q.lathe("l." + hue, PackedVector2Array([V(0.0135, 0.082), V(0.014, 0.100), V(0.0, 0.107)]), 9)
		k.put("vial_" + hue, k.at(p, j * 1.0))
	# the daybook, open
	k.push(Transform3D(Basis(Vector3.UP, PI - 0.10), W(0.95, 0.862, 9.08)))
	k.bx("n.hide", -0.26, 0.0, -0.18, 0.26, 0.012, 0.18, 0.004, "b")
	for s: float in [-1.0, 1.0]:
		var key := BnMats.page(m, "herbs%d" % int(s + 1.0), V(0.24, 0.33), 13, 31 + int(s), {})
		var rows: Array = []
		for r in 2:
			var row := PackedVector3Array()
			for c in 7:
				var u := c / 6.0
				row.append(W(s * (0.004 + 0.24 * u), 0.014 + 0.022 * sin(PI * pow(u, 0.6)), -0.165 + 0.33 * r))
			if s < 0.0:
				row.reverse()
			rows.append(row)
		O.cloth(k, key, rows)
	k.pop()
	# herbs hung head down along a beam to dry
	k.bx("n.beam", -4.80, 2.92, 8.52, 5.00, 3.02, 8.62, 0.008, "")
	for x: float in [-4.3, 0.0, 4.4]:
		k.tube("n.ropek", PackedVector3Array([W(x, 2.97, 8.57), W(x, H - 0.9, 8.75)]), 0.009, 5)
	for j in 19:
		var x := -4.6 + 0.51 * j
		k.put(Herbs.vine(k, ["lf.dry", "lf.moss", "lf.dry", "lf.vine0"][j % 4], 0.40, [0.6, 0.45, 0.55][j % 3], j % 2), k.at(W(x, 2.90, 8.57), j * 0.7))
	# the still: a hearth, a copper belly with a long neck, a barrel of cold water, and a spout
	k.sb("n.bas.b", 2.05, 0.0, 8.42, 3.35, 0.62, 9.56, 0.025, "b")
	k.bx("n.bas", 1.99, 0.62, 8.36, 3.41, 0.69, 9.60, 0.014, "")
	k.push(k.at(W(2.70, 0, 8.415), PI))
	k.quad("n.tar", W(-0.24, 0.10, 0.004), W(0.24, 0.10, 0.004), W(0.24, 0.46, 0.004), W(-0.24, 0.46, 0.004), Vector3.BACK)
	for e: Array in [[-0.30, 0.04, -0.24, 0.52], [0.24, 0.04, 0.30, 0.52], [-0.24, 0.46, 0.24, 0.52], [-0.24, 0.04, 0.24, 0.10]]:
		k.bx("n.iron", e[0], e[1], 0.0, e[2], e[3], 0.035, 0.005, "n")
	k.quad("g.ember", W(-0.22, 0.10, 0.010), W(0.22, 0.10, 0.010), W(0.17, 0.215, 0.010), W(-0.17, 0.215, 0.010), Vector3.BACK)
	for j in 4:
		k.put(O.flame(k, 0.07, 0.19), k.at(W(-0.14 + 0.095 * j, 0.15, 0.02)))
	k.pop()
	k.lathe_at("n.mantra", V(2.70, 9.02), PackedVector2Array([V(0.0, 0.69), V(0.30, 0.69), V(0.41, 0.80), V(0.44, 0.98), V(0.40, 1.16), V(0.27, 1.30), V(0.17, 1.34), V(0.17, 1.34), V(0.19, 1.36), V(0.19, 1.40), V(0.17, 1.42), V(0.17, 1.42), V(0.24, 1.52), V(0.25, 1.64), V(0.18, 1.76), V(0.075, 1.84), V(0.0, 1.85)]), 34)
	var neck := Kit.bend(PackedVector3Array([W(2.70, 1.78, 9.02), W(2.95, 2.08, 9.02), W(3.45, 2.06, 9.03), W(4.36, 1.34, 9.05)]), 0.24, 6)
	var radii: Array = []
	for j in neck.size():
		radii.append(lerpf(0.075, 0.028, j / float(neck.size() - 1)))
	k.tube("n.mantra", neck, radii, 12)
	k.lathe_at("n.pale", V(4.40, 9.05), PackedVector2Array([V(0.0, 0.30), V(0.30, 0.30), V(0.335, 0.62), V(0.345, 0.85), V(0.330, 1.14), V(0.310, 1.32), V(0.310, 1.32), V(0.280, 1.32), V(0.285, 1.22)]), 22)
	k.lathe_at("water", V(4.40, 9.05), PackedVector2Array([V(0.30, 1.25), V(0.0, 1.25)]), 22)
	for y: float in [0.42, 0.74, 1.18]:
		k.lathe_at("n.iron", V(4.40, 9.05), PackedVector2Array([V(0.31 + 0.03 * sin((y - 0.3) * 2.6), y), V(0.347 + 0.005 * sin((y - 0.3) * 2.6), y + 0.004), V(0.347 + 0.005 * sin((y - 0.3) * 2.6), y + 0.045), V(0.31, y + 0.05)]), 22)
	for q: Array in [[4.18, 8.85], [4.62, 8.85], [4.18, 9.27], [4.62, 9.27]]:
		k.bx("n.beam", float(q[0]) - 0.045, 0.0, float(q[1]) - 0.045, float(q[0]) + 0.045, 0.30, float(q[1]) + 0.045, 0.006, "tb")
	k.sol_box(4.05, 0.0, 8.70, 4.75, 1.32, 9.45)
	k.sol_cyl(W(2.70, 0.62, 9.02), 0.42, 1.2)
	var spout := W(4.40, 0.44, 8.56)
	k.tube("n.mantra", Kit.bend(PackedVector3Array([W(4.40, 0.52, 8.76), W(4.40, 0.52, 8.60), spout]), 0.04, 4), 0.012, 7)
	k.lathe_at("n.gilt2", V(4.40, 8.66), PackedVector2Array([V(0.0, 0.545), V(0.010, 0.55), V(0.028, 0.575), V(0.0, 0.58)]), 8)
	k.lathe_at("glass", V(4.40, 8.56), PackedVector2Array([V(0.0, 0.004), V(0.075, 0.004), V(0.085, 0.03), V(0.085, 0.16), V(0.030, 0.22), V(0.022, 0.31), V(0.030, 0.325)]), 18)
	k.lathe_at("l.green", V(4.40, 8.56), PackedVector2Array([V(0.0, 0.008), V(0.072, 0.008), V(0.080, 0.03), V(0.080, 0.150), V(0.080, 0.150), V(0.0, 0.150)]), 18)
	var dk := Kit.new()
	dk.ball("l.green", Vector3.ZERO, 0.0065, 7, 1.35)
	var drop: Node3D = z.call("mover", "Drop", dk, k.at(spout))
	var dt0 := {"t": 0.0, "every": 7.0, "fast": 0.0}
	z.call("tick", func(dt: float) -> void:
		dt0["t"] = float(dt0["t"]) + dt
		dt0["fast"] = maxf(0.0, float(dt0["fast"]) - dt)
		if float(dt0["t"]) > (0.55 if float(dt0["fast"]) > 0.0 else float(dt0["every"])):
			dt0["t"] = 0.0
			host.call("sound", "tick", z.transform * spout, 0.10)
		var f: float = dt0["t"]
		drop.position = spout + W(0, -minf(0.27, 4.9 * f * f), 0)
		drop.visible = f < 0.235)
	z.call("use", W(4.40, 0.62, 8.62), "Open the tap", func(_c: Dictionary) -> bool:
		dt0["fast"] = 5.0
		host.call("toast", "The spout of the still", "It runs for a moment, and then it drips again. At Kirstabal a wedding has come a day nearer.", 6.0)
		return true, {"kind": "use", "reach": 1.8, "box": [3.85, 0.0, 8.40, 4.95, 1.80, 9.68]})
	P.steam(z, "StillSteam", W(4.40, 1.26, 9.05), 0.34, 0.9, {"opacity": 0.20})
	# the monk's hammock, from a post to the wall
	k.bx("n.lac", 5.42, 0.0, 6.92, 5.56, 2.0, 7.06, 0.012, "b")
	k.sol_cyl(W(5.49, 0, 6.99), 0.09, 2.0)
	k.ball("n.gilt", W(5.49, 2.03, 6.99), 0.055, 10)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(5.55, 1.72, 6.99), W(5.78, 1.86, 6.99), W(5.86, 1.74, 6.99)]), 0.05, 4), 0.008, 6)      # what he reads by
	k.put(O.hexlamp(k, 0.10, 0.075, 0.15, "p.oil"), k.at(W(5.86, 1.745, 6.99)))
	var rows: Array = []
	for r in 9:
		var v := r / 8.0 * 2.0 - 1.0
		var row := PackedVector3Array()
		for c in 21:
			var u := c / 20.0
			var gather := 1.0 - 0.55 * pow(absf(u * 2.0 - 1.0), 3.0)
			row.append(W(6.35 + 2.25 * u, 0.62 + 0.85 * pow(u * 2.0 - 1.0, 2.0) * 0.55 + 0.26 * v * v * gather, 6.99 + v * 0.52 * gather))
		rows.append(row)
	k.sheet("c.sack", rows, false, -1.0, true)
	for e: Array in [[6.36, 5.60], [8.59, 9.64]]:
		k.sol_hull(PackedVector3Array([W(e[0], 1.02, 6.76), W(e[0], 1.02, 7.22), W(e[0], 1.36, 6.76), W(e[0], 1.36, 7.22), W(e[1], 1.56, 6.96), W(e[1], 1.56, 7.02), W(e[1], 1.68, 6.96), W(e[1], 1.68, 7.02)]))
	for v: float in [-0.45, -0.22, 0.0, 0.22, 0.45]:
		k.tube("n.rope", PackedVector3Array([W(6.36, 1.09 + 0.5 * absf(v), 6.99 + v * 0.45), W(5.62, 1.62, 6.99)]), 0.005, 4)
		k.tube("n.rope", PackedVector3Array([W(8.59, 1.09 + 0.5 * absf(v), 6.99 + v * 0.45), W(9.62, 1.62, 6.99)]), 0.005, 4)
	k.push(k.at(W(9.62, 1.62, 6.99), -PI * 0.5))
	k.lathe_z("n.iron", Vector3.ZERO, 0.045, 0.05, 12)
	k.pop()
	k.sol_box(6.5, 0.45, 6.55, 8.45, 0.95, 7.43)
	# the red one, by itself
	k.push(k.at(W(-6.40, 0, 9.08)))
	k.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.19, 0.0), V(0.19, 0.03), V(0.06, 0.09), V(0.035, 0.30), V(0.045, 0.62), V(0.17, 0.72), V(0.20, 0.74), V(0.20, 0.74), V(0.20, 0.775), V(0.0, 0.775)]), 24)
	k.lathe("n.giltb", PackedVector2Array([V(0.202, 0.748), V(0.206, 0.757), V(0.202, 0.766)]), 24)
	k.push(k.at(W(0, 0.775, 0)))
	k.put(Herbs.pot(k, 1, 0.115), k.at(Vector3.ZERO))
	k.put(Herbs.stalk(k, "lf.hand", 0.46, 0.52, 0), k.at(W(0, Herbs.pot_h(1, 0.115), 0), 0.4))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.2, 0.8)
	k.pop()
	assert(m != null)


# ------------------------------------------------------------------ a bed of small leaves that do not like it
static func _shy(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	var x1 := -8.92
	var z0 := 3.05
	var z1 := 7.70
	var y := Herbs.trough(k, -HALF + 0.02, z0, x1, z1, 0.46, 0.09, "n.bas", "n.mossd")
	_gilt_line(k, -HALF + 0.02, z0, x1, z1, 0.46)
	var j := 0
	var zz := z0 + 0.20
	while zz < z1 - 0.12:
		for e in 3:
			j += 1
			k.put(Herbs.clump(k, "lf.mim", 0.36, 0.30, 7, j % 3, 1.3), Transform3D(Basis(Vector3.UP, j * 1.7).scaled(Vector3.ONE * (0.8 + 0.4 * h1(j, 51))), W(-9.52 + 0.22 * e, y, zz + 0.05 * sin(j * 2.0))))
		zz += 0.215
	var mat: ShaderMaterial = m.call("mat", "lf.mim")
	var st := {"t": -1.0, "at": Vector3.ZERO}
	z.call("use", W(-9.28, 0.66, 5.3), "Touch the leaves", func(_c: Dictionary) -> bool:
		var eye: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		st["t"] = 0.0
		st["at"] = z.transform * W(-9.25, 0.6, clampf(eye.z, z0 + 0.2, z1 - 0.2))
		host.call("sound", "cloth", st["at"], 0.3)
		if not bool(host.call("has", "touched.leaves")):
			host.call("set_flag", "touched.leaves")
			host.call("toast", "They lie down", "One after the other, all along the bed, as if something had been said.\n\nHe grows them by the door. They have never yet been wrong about anybody.", 8.0)
		return true, {"kind": "use", "reach": 2.2, "wide": true, "box": [-9.68, 0.40, z0, x1, 0.80, z1]})
	z.call("tick", func(dt: float) -> void:
		var t: float = st["t"]
		if t < 0.0:
			return
		t += dt
		st["t"] = t if t < 14.0 else -1.0
		var p: Vector3 = st["at"]
		mat.set_shader_parameter("lie", Vector4(p.x, p.z, 0.3 + 3.4 * t, clampf((14.0 - t) / 7.0, 0.0, 1.0))))


# ------------------------------------------------------------------ out of doors: the stair to the next storey
static func _climb(x: float) -> float:      # how high the foot stands on it at x
	if x <= FX:
		return 0.0
	if x < MIDX:
		return RISE * (floorf((x - FX) / RUN) + 1.0)
	if x < MIDX + LAND:
		return 3.5
	return minf(7.0, 3.5 + RISE * (floorf((x - MIDX - LAND) / RUN) + 1.0))


## the face of the tower on this side with the stair on it: what is seen of this storey from the courts and the road. The shell stands the same thing up in its place
## while the storey is away (bn_z_shell.gd: with a plain tread, for it has not these boards)
static func outside(k: Kit, tread := "n.worn4") -> void:
	var z0: float = SZ[0]
	var z1: float = SZ[1]
	# the tower's own face, from this floor to the next
	k.wall("n.wall", V(-FACE, FACE), V(FACE, FACE), 0.35, 0.0, 7.0, [{"s": FACE + DOORX, "w": 1.30, "h": 2.40, "nosill": true}], {"at": V(0, 30), "revkey": "n.lac"})
	for q: Array in [[-5.35, 2.55], [-1.52, 4.75], [2.55, 6.55]]:
		k.push(k.at(W(q[0], float(q[1]) - 0.95, FACE)))
		O.window(k, 0.72, 1.10, {"hue": "green", "hood": true, "y": 0.0, "back": -0.012, "paper": "p.green", "lattice": "x.step"})
		k.pop()
		k.sol_box(float(q[0]) - 0.80, float(q[1]) + 0.47, FACE, float(q[0]) + 0.80, float(q[1]) + 1.0, FACE + 0.48)      # (the hood is at the height of a head)
	# the deck, on the roof of the storey below
	k.bx("n.lac", -11.35, -0.30, FACE - 0.05, FX, -0.012, z1 + 0.10, 0.012, "tn")
	k.flat("f.boardk", rect(-11.35, FACE - 0.05, FX + 0.02, z1 + 0.10), 0.0)
	k.sol_box(-11.35, -0.4, FACE - 0.1, FX + 0.1, 0.0, z1 + 0.10)
	for q: Array in [[-FACE, TOPX - 0.06], [7.76, FACE]]:      # (the wall is half a metre thicker than the one over it, and there the roof begins: no ledge to walk along)
		k.sol_box(q[0], 7.0, 12.28, q[1], 8.3, FACE + 0.03)
	var mid := (z0 + z1) * 0.5
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(FX, 0.0, mid)))
	k.stair(tread, 0.0, 0.0, 0.0, z1 - z0, RISE, RUN, 21, {"open": true, "nose": "n.iron"})
	k.pop()
	k.bx("n.lac", MIDX, 3.20, z0 - 0.06, MIDX + LAND, 3.5 - 0.006, z1 + 0.10, 0.010, "t")
	k.flat("f.boardk", rect(MIDX - 0.02, z0 - 0.06, MIDX + LAND + 0.02, z1 + 0.10), 3.504)
	k.sol_box(MIDX, 3.2, z0 - 0.06, MIDX + LAND, 3.5, z1 + 0.10)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(MIDX + LAND, 3.5, mid)))
	k.stair(tread, 0.0, 0.0, 0.0, z1 - z0, RISE, RUN, 21, {"open": true, "nose": "n.iron"})
	k.pop()
	k.bx("n.lac", TOPX, 6.70, 12.30, 7.70, 7.0 - 0.006, z1 + 0.10, 0.010, "tn")
	k.flat("f.boardk", rect(TOPX - 0.02, 12.28, 7.70, z1 + 0.10), 7.004)
	k.sol_box(TOPX, 6.7, 12.2, 7.70, 7.0, z1 + 0.10)
	for s: float in [-1.0, 1.0]:      # (on both sides of the next storey's door its wall, which the shell draws)
		k.sol_box(UPDOOR + minf(s * 0.66, s * 2.4), 7.0, 11.9, UPDOOR + maxf(s * 0.66, s * 2.4), 9.6, 12.30)
	# the strings it runs in, black, a gilt line on them
	for q: Array in [[FX, 0.0, MIDX, 3.5], [MIDX + LAND, 3.5, TOPX, 7.0]]:
		var a := V(q[0], q[1])
		var b := V(q[2], q[3])
		for e: Array in [[z1 - 0.02, z1 + 0.06], [z0 - 0.02, z0 + 0.03]]:
			O.slab(k, "n.lac", PackedVector2Array([a + V(-0.10, -0.26), a + V(0.20, -0.30), b + V(0.10, -0.36), b + V(0.10, 0.02), a + V(-0.05, 0.12)]), e[0], e[1])
		k.tube("n.giltb", PackedVector3Array([W(a.x - 0.04, a.y + 0.06, z1 + 0.062), W(b.x + 0.08, b.y - 0.04, z1 + 0.062)]), 0.009, 5)
	# its rails
	var rz := z1 + 0.02
	O.rail(k, V(-11.27, FACE + 0.1), V(-11.27, rz), 0.0, {"bay": 1.6, "no_last": true})
	O.rail(k, V(-11.27, rz), V(FX - 0.06, rz), 0.0, {"bay": 1.7})
	O.slope(k, W(FX + 0.02, RISE, rz), W(MIDX, 3.5, rz), {"bay": 1.45, "no_first": true})
	O.rail(k, V(MIDX, rz), V(MIDX + LAND, rz), 3.5, {"bay": 1.2, "no_first": true})
	O.slope(k, W(MIDX + LAND + 0.02, 3.5 + RISE, rz), W(TOPX, 7.0, rz), {"bay": 1.45, "no_first": true})
	# ... and of the upper landing. One bay of it is low, with a post to hold on to: from there one looks down past the porch's roof into the lower court, whose lanterns are all
	# there is to see at night. (Whoever leans on it is kept back as high as by the rest)
	var b0 := BAY[0]
	var b1 := BAY[1]
	O.rail(k, V(TOPX, rz), V(b0, rz), 7.0, {"bay": 1.04, "no_first": true, "no_last": true})
	O.rail(k, V(b1, rz), V(7.62, rz), 7.0, {"bay": 0.56})
	k.bx("n.lac", b0, 7.375, rz - 0.055, b1, 7.465, rz + 0.055, 0.014, "ew")
	k.bx("n.giltb", b0, 7.352, rz - 0.024, b1, 7.375, rz + 0.024, 0.0, "tew")
	k.bx("n.lac", b0, 7.10, rz - 0.035, b1, 7.17, rz + 0.035, 0.006, "ew")
	k.quad("x.step", W(b0, 7.17, rz), W(b1, 7.17, rz), W(b1, 7.352, rz), W(b0, 7.352, rz), Vector3.BACK)
	k.sol_box(b0, 7.0, rz - 0.06, b1, 8.06, rz + 0.06)
	k.bx("n.lac", b0 - 0.058, 7.0, rz - 0.058, b0 + 0.058, 8.02, rz + 0.058, 0.012, "b")
	k.bx("n.lac", b0 - 0.058, 8.46, rz - 0.058, b0 + 0.058, 9.552, rz + 0.058, 0.012, "t")
	for y: float in [8.02, 8.44]:
		k.bx("n.giltb", b0 - 0.066, y, rz - 0.066, b0 + 0.066, y + 0.020, rz + 0.066, 0.004, "")
	k.lathe_at("n.mantra", V(b0, rz), PackedVector2Array([V(0.050, 8.040), V(0.044, 8.075), V(0.0375, 8.16), V(0.0360, 8.24), V(0.0375, 8.32), V(0.044, 8.405), V(0.050, 8.440)]), 20)      # (thinner by a finger where hands have been)
	k.sol_cyl(W(b0, 7.0, rz), 0.06, 2.5)
	O.rail(k, V(7.62, rz), V(7.62, 12.40), 7.0, {"bay": 1.1, "no_first": true})
	# posts from the roof below to the roofs above, and four small roofs that climb with it
	var tops := {}
	for e: Array in EAVES:
		for x: float in [float(e[0]) + 0.09, float(e[1]) - 0.09]:
			var key := roundi(x)
			if not tops.has(key) or float((tops[key] as Vector2).y) < float(e[2]):
				tops[key] = V(x, e[2])
	for key: int in tops:
		var t: Vector2 = tops[key]
		k.bx("n.lac", t.x - 0.075, -1.55, z1 + 0.10, t.x + 0.075, t.y + 0.05, z1 + 0.25, 0.014, "b")      # (down to the slates of the third storey's roof, which falls away under them: bn_z_shell.gd)
		k.bx("n.giltb", t.x - 0.082, t.y - 0.42, z1 + 0.093, t.x + 0.082, t.y - 0.39, z1 + 0.257, 0.0, "")
		k.sol_box(t.x - 0.075, -0.3, z1 + 0.10, t.x + 0.075, t.y, z1 + 0.25)
	for j in EAVES.size():
		var e: Array = EAVES[j]
		var a: float = e[0]
		var b: float = e[1]
		var y: float = e[2]
		var back := FACE if y < 7.0 else 12.3
		var out := z1 + 0.27
		k.flat("n.plank", rect(a, back - 0.05, b, out), y + 0.002, false)
		for x: float in [a + 0.09, (a + b) * 0.5, b - 0.09]:
			k.bx("n.lac", x - 0.05, y - 0.11, back, x + 0.05, y + 0.01, out + 0.02, 0.008, "t")
		k.bx("n.lac", a, y - 0.13, z1 + 0.10, b, y + 0.01, z1 + 0.24, 0.010, "t")
		O.eave(k, PackedVector2Array([V(a, back), V(a, out), V(b, out), V(b, back)]), y, 0.52, {"at": V(a - 9.0, (back + out) * 0.5), "boss": 0.0, "deep": 0.60, "twig": "n.twigk", "tip": "l.green"})
		var o := 0.32
		var ty := y + 0.525
		k.face("n.slate", PackedVector3Array([W(a - o, ty, out + o), W(b + o, ty, out + o), W(b + o * 0.2, ty + 0.62, back), W(a - o * 0.2, ty + 0.62, back)]), W(0, 0.94, 0.34).normalized())
		k.face("n.slate", PackedVector3Array([W(a - o, ty, back), W(a - o, ty, out + o), W(a - o * 0.2, ty + 0.62, back)]), W(-0.95, 0.3, 0).normalized())
		k.face("n.slate", PackedVector3Array([W(b + o, ty, out + o), W(b + o, ty, back), W(b + o * 0.2, ty + 0.62, back)]), W(0.95, 0.3, 0).normalized())
		k.put(O.hexlamp(k, 0.30, 0.15, 0.30, "p.oil"), k.at(W([-9.85, -5.6, -1.52, 5.95][j], y, 13.75)))
	_snow(k, tread != "n.plank")
	# a pair of lamps at the head of either flight, low, one at each side: the next step is to be the brightest thing there is
	for q: Array in STEP_LAMPS:
		k.put(_steplamp(k), k.at(W(q[0], q[1], q[2])))
		k.sol_cyl(W(q[0], q[1], q[2]), 0.075, 0.30)
	# prayer flags, and one that is only waiting for a hand
	O.flags(k, W(-11.2, 2.55, z1 + 0.30), W(-7.45, 2.60, z1 + 0.30), 0.22, {"gap": 0.40, "w": 0.32, "h": 0.30})
	O.flags(k, W(-7.2, 4.75, z1 + 0.30), W(-3.6, 4.95, z1 + 0.30), 0.35, {"gap": 0.40, "w": 0.32, "h": 0.30})
	O.flags(k, W(0.40, 9.2, z1 + 0.32), W(7.5, 9.2, z1 + 0.32), 0.55, {"gap": 0.46, "w": 0.36, "h": 0.32})


const STEP_LAMPS := [[4.85, 7.004, 14.37], [4.85, 7.004, 12.70], [-2.02, 3.504, 14.37], [-2.02, 3.504, 12.93]]


## a lamp to set beside a step (part): a hand high, a house of oiled paper under an iron lid
static func _steplamp(k: Kit) -> String:
	if not k.has_part("steplamp4"):
		var p := k.part("steplamp4", 0.0)
		k.shadeless("steplamp4")
		p.bx("n.lac", -0.075, 0.0, -0.075, 0.075, 0.035, 0.075, 0.006, "b")
		p.taper("p.oil", rect(-0.050, -0.050, 0.050, 0.050), 0.035, rect(-0.058, -0.058, 0.058, 0.058), 0.215, {"top": false})
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				p.tube("n.lac", PackedVector3Array([W(sx * 0.052, 0.03, sz * 0.052), W(sx * 0.061, 0.220, sz * 0.061)]), 0.006, 5)
		p.prism("n.iron2", rect(-0.088, -0.088, 0.088, 0.088), 0.215, 0.226, {"bot": true, "top": false})
		p.taper("n.iron2", rect(-0.088, -0.088, 0.088, 0.088), 0.226, rect(-0.022, -0.022, 0.022, 0.022), 0.272)
		var ring := PackedVector3Array()
		for j in 15:
			ring.append(W(cos(TAU * j / 14.0) * 0.026, 0.292 + sin(TAU * j / 14.0) * 0.026, 0))
		p.tube("n.iron", ring, 0.0045, 5)
	return "steplamp4"


## what the wind has left on a step: a film in the corner under the next riser, thicker against it, torn and soft toward the foot that comes. (Modelled, and white, it was a
## row of paper teeth, one to a step.) at: that corner, on the tread; s: the rail is toward +z (1), or the wall toward -z (-1); size: along the riser, how thick at it, how
## far out over the tread
static func _film(k: Kit, at: Vector3, s: float, size: Vector3) -> void:
	var b: Variant = k.buf("n.blown4")
	var base: int = b.v.size()
	var up := (k.xf.basis * W(-size.y, size.z, 0.0)).normalized()
	var t := (k.xf.basis * W(0.0, 0.0, -s)).normalized()
	for q: Vector2 in [V(0, 0), V(1, 0), V(1, 1), V(0, 1)]:
		b.v.append(k.xf * (at + W(-size.z * q.y, size.y * (1.0 - q.y), -s * size.x * q.x)))
		b.n.append(up)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(q)
	for j: int in ([0, 2, 1, 0, 3, 2] if s > 0.0 else [0, 1, 2, 0, 2, 3]):
		b.i.append(base + j)


## ... and on the small roofs over it, which in the first draft were black at the foot of the evening's one long look down
static func _on_roof(k: Kit, key: String, a: float, b: float, y: float, out: float, back: float, sd: float) -> void:
	var o := 0.32
	var nc := int((b - a) / 0.11)
	var rows: Array = []
	for r in 9:
		var t := r / 8.0
		var row := PackedVector3Array()
		for c in nc + 1:
			var f := c / float(nc)
			var x := lerpf(a, b, f)
			var low := 0.05 + 0.11 * (0.5 + 0.5 * sin(x * 2.9 + sd)) * (0.5 + 0.5 * sin(x * 7.1 + sd * 2.0))
			var v := lerpf(low, 0.985, t)
			var inn := lerpf(o, o * 0.2, v) - 0.05
			var px := lerpf(a - inn, b + inn, f)
			var th := (0.022 + 0.020 * sin(x * 2.1 + t * 3.0 + sd) * sin(x * 5.3 + 1.0) + 0.030 * smoothstep(0.7, 1.0, t)) * (1.0 if r > 0 and c > 0 and c < nc else 0.0)
			row.append(W(px, y + 0.525 + 0.62 * v + (th + 0.004 if th != 0.0 else -0.006), lerpf(out + o, back, v)))
		rows.append(row)
	var n0: int = k.buf(key).v.size()
	k.sheet(key, rows, false, 1.0)
	P.from_above(k, key, int(k.buf(key).v.size()) - n0)


## what the wind has left on a step in three, on one side of it or the other, and against the rail of the upper landing. In the drift up there are the prints of two feet, side
## by side, toes to the rail; and none that lead to them. (near: the steps' own is a film that nobody sees from the court)
static func _snow(k: Kit, near: bool) -> void:
	var rz: float = SZ[1] - 0.015
	var sn := "n.snow4" if near else "n.snow"
	for f: Array in [[FX, 0.0, 91], [MIDX + LAND, 3.5, 92]]:
		if not near:
			break
		for j in 21:
			var by := P.h1(j, int(f[2]))
			if by > 0.38:
				continue
			var s := 1.0 if by < 0.25 else -1.0
			var size := W(lerpf(0.26, 0.80, pow(P.h1(j, int(f[2]) + 10), 1.6)), lerpf(0.010, 0.030, P.h1(j, int(f[2]) + 20)), lerpf(0.10, 0.18, P.h1(j, int(f[2]) + 30)))
			_film(k, W(float(f[0]) + RUN * (j + 1) - 0.002, float(f[1]) + RISE * (j + 1) + 0.003, rz if s > 0.0 else float(SZ[0]) + 0.012), s, size * W(1.0 if s > 0.0 else 0.6, 1.0, 1.0))
	for e: Array in EAVES:
		_on_roof(k, sn, e[0], e[1], e[2], SZ[1] + 0.27, FACE if float(e[2]) < 7.0 else 12.3, float(e[0]))
	_drift(k, sn, MIDX + 0.02, MIDX + LAND - 0.02, 3.504, rz, 0.46, 0.08, 2.0, near)
	for q: Array in [[-5.35, 3.50], [-1.52, 5.70], [2.55, 7.50]]:      # (and on the windows' hoods, against the wall)
		k.push(k.at(W(q[0], float(q[1]) + 0.002, FACE), PI))
		_drift(k, sn, -0.76, 0.76, 0.0, 0.0, 0.50, 0.12, 3.0 + float(q[0]))
		k.pop()
	_drift(k, sn, TOP_SNOW[0], TOP_SNOW[1], 7.004, rz, TOP_SNOW[2], TOP_SNOW[3], TOP_SNOW[4], near)
	for sx: float in [-1.0, 1.0]:      # (two soles: pressed into the drift to the boards below)
		var q := PackedVector3Array()
		for e: Array in [[0.0, 0.0], [0.030, 0.012], [0.040, 0.060], [0.030, 0.125], [0.044, 0.200], [0.040, 0.250], [0.014, 0.278], [-0.022, 0.268], [-0.040, 0.215], [-0.034, 0.125], [-0.036, 0.055], [-0.026, 0.012]]:
			var x := 6.42 + sx * 0.105 + sx * float(e[0]) * 0.96
			var z := -0.40 + float(e[1])
			q.append(W(x, 7.004 + 0.001 + _lies(x, -z, TOP_SNOW[0], TOP_SNOW[1], TOP_SNOW[2], TOP_SNOW[3], TOP_SNOW[4]), rz + z))
		if sx < 0.0:
			q.reverse()
		k.face("n.worn4" if near else "n.plank", q, W(0, 0.96, -0.28).normalized())


const BAY := [5.78, 7.06]      # the low bay of the upper landing's rail
const TOP_SNOW := [4.98, 7.60, 0.84, 0.13, 5.0]      # the drift on the upper landing: from x, to x, how far it comes in, how high it lies at the rail, which one of its kind


## how far in from the rail a drift comes at x, and how high it lies `d` metres in from it
static func _edge(x: float, x0: float, x1: float, w: float, sd: float) -> float:
	var t := (x - x0) / (x1 - x0)
	return w * (0.56 + 0.22 * sin(x * 2.3 + sd) + 0.13 * sin(x * 5.9 + sd * 2.0) + 0.05 * sin(x * 14.0 + sd * 3.0)) * lerpf(0.25, 1.0, smoothstep(0.0, 0.22, t) * smoothstep(1.0, 0.86, t))


static func _lies(x: float, d: float, x0: float, x1: float, w: float, h: float, sd: float) -> float:
	var u := clampf(d / _edge(x, x0, x1, w, sd), 0.0, 1.0)
	return h * pow(1.0 - u, 1.6) * (0.80 + 0.20 * sin(x * 3.1 + sd * 1.3)) * (_edge(x, x0, x1, w, sd) / w + 0.35) + 0.010 * sin(x * 11.0 + d * 9.0) * (1.0 - u) * u


static func _drift(k: Kit, key: String, x0: float, x1: float, y: float, rz: float, w: float, h: float, sd: float, frays := false) -> void:
	var rows: Array = []
	for r in 10:
		var u := 1.0 - r / 9.0
		var row := PackedVector3Array()
		var n := maxi(8, int((x1 - x0) / 0.045))
		for c in n + 1:
			var x := lerpf(x0, x1, float(c) / n)
			var d := u * _edge(x, x0, x1, w, sd)
			row.append(W(x, y + (_lies(x, d, x0, x1, w, h, sd) + 0.002 if r > 0 else -0.006), rz - d))
		rows.append(row)
	var n0: int = k.buf(key).v.size()
	k.sheet(key, rows, false, -1.0)
	P.from_above(k, key, int(k.buf(key).v.size()) - n0)
	for hm: Array in ([["f.damp", -0.03, 0.20, 0.0032], ["f.snow4", -0.07, 0.10, 0.0066]] if frays else []):      # (its edge is not cut with a knife, and the boards before it are wet)
		var a0 := PackedVector2Array()
		var a1 := PackedVector2Array()
		for p: Vector3 in rows[0]:
			a0.append(V(p.x, p.z - float(hm[1])))
			a1.append(V(p.x, p.z - float(hm[2])))
		Tread.hem(k, a0, a1, y + float(hm[3]), hm[0])


static func _out(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var z0: float = SZ[0]
	var z1: float = SZ[1]
	# the passage through the wall, and its door
	for s: float in [-1.0, 1.0]:
		k.quad("n.tar", W(DOORX + s * 0.653, 0, HALF - 0.02), W(DOORX + s * 0.653, 0, FACE), W(DOORX + s * 0.653, 2.41, FACE), W(DOORX + s * 0.653, 2.41, HALF - 0.02), W(-s, 0, 0))      # (3 mm behind the reveals of the two walls it goes through)
		k.sol_box(DOORX + minf(s * 0.65, s * 1.0), 0.0, HALF, DOORX + maxf(s * 0.65, s * 1.0), 2.4, FACE)
		for zz: float in [10.75, 11.80]:
			k.bx("n.beam", DOORX + minf(s * 0.65, s * 0.57), 0.0, zz - 0.06, DOORX + maxf(s * 0.65, s * 0.57), 2.4, zz + 0.06, 0.008, "tb")
	k.quad("n.tar", W(DOORX - 0.66, 2.403, HALF - 0.02), W(DOORX + 0.66, 2.403, HALF - 0.02), W(DOORX + 0.66, 2.403, FACE), W(DOORX - 0.66, 2.403, FACE), Vector3.DOWN)
	for zz: float in [10.75, 11.80]:
		k.bx("n.beam", DOORX - 0.65, 2.28, zz - 0.06, DOORX + 0.65, 2.4, zz + 0.06, 0.008, "tew")
	k.flat("f.boardk", rect(DOORX - 0.66, HALF - 0.03, DOORX + 0.66, FACE + 0.02), 0.003)
	k.sol_floor(rect(DOORX - 0.8, HALF - 0.05, DOORX + 0.8, FACE + 0.1), 0.0, 0.4)
	k.push(Transform3D(Basis(Vector3.UP, PI), W(DOORX, 0, HALF)))
	O.frame(k, 1.30, 2.40, {"hue": "green", "out": 0.22, "hood": true, "cloth": false})
	k.pop()
	k.push(k.at(W(DOORX, 0, FACE)))
	O.frame(k, 1.30, 2.40, {"hue": "green", "out": 0.22, "hood": false, "cloth": false})
	k.pop()
	P.gates(z, "SmallDoor", Transform3D(Basis(Vector3.UP, PI), W(DOORX, 0.004, FACE - 0.42)), 1.29, 2.38, {"hue": "green", "near": 2.2, "one": true})
	O.light_butter(k, W(DOORX - 0.50, 1.46, 11.28), 0.0, 1.2)
	k.bx("n.beam", DOORX - 0.65, 1.40, 11.18, DOORX - 0.40, 1.46, 11.38, 0.006, "w")
	outside(k)
	var fk := Kit.new()
	var rows: Array = []
	for r in 6:
		var row := PackedVector3Array()
		for c in 6:
			row.append(W(0.34 * c / 5.0 - 0.17, -0.32 * r / 5.0, 0.02 * sin(c * 1.6 + r)))
		rows.append(row)
	O.cloth(fk, "h.flag", rows)
	var fa := W(-7.62, 1.98, z1 + 0.02)
	k.tube("n.ropek", PackedVector3Array([W(-7.40, 2.45, z1 + 0.15), W(-7.45, 2.02, z1 + 0.03), W(-7.80, 1.98, z1 + 0.02), W(-8.05, 2.40, z1 + 0.14)]), 0.006, 4)
	var flag: Node3D = z.call("mover", "Flag", fk, k.at(fa))
	var st := {"t": -1.0}
	z.call("use", fa + W(0, -0.18, 0), "Let one go", func(_c: Dictionary) -> bool:
		st["t"] = 0.0
		host.call("sound", "cloth", z.transform * fa, 0.7)
		host.call("set_flag", "let.go")
		host.call("toast", "It goes up, not down", "It goes over the roof of the storey above and does not come back.\n\nThere was a name on it. One of them is always blank, for visitors, and one hopes that it was that one.", 9.0)
		return true, {"kind": "use", "reach": 2.0, "until": func() -> bool: return float(st["t"]) >= 0.0})
	z.call("tick", func(dt: float) -> void:
		var t: float = st["t"]
		if t < 0.0 or not flag.visible:
			return
		t += dt
		st["t"] = t
		var d := W(1.1 * t + 0.5 * sin(t * 2.1), 0.35 * t + 0.42 * t * t, 0.9 * t + 0.4 * sin(t * 1.4))
		flag.transform = Transform3D(Basis(Vector3.UP, t * 1.9) * Basis(Vector3.RIGHT, 0.9 * sin(t * 3.0)) * Basis(Vector3.BACK, t * 1.1), fa + d)
		if t > 9.0:
			flag.visible = false)
	# where the ropes go down
	k.push(k.at(W(-10.86, 0.86, FACE), 0.0))
	k.lathe_z("n.iron", Vector3.ZERO, 0.09, 0.03, 16)
	var ring := PackedVector3Array()
	for j in 19:
		ring.append(W(cos(TAU * j / 18.0) * 0.085, -0.075 + sin(TAU * j / 18.0) * 0.085, 0.06))
	k.tube("n.iron", ring, 0.013, 7)
	k.pop()
	k.put(P.rope(k, 0.24, "n.rope"), k.at(W(-10.26, 1.46, FACE + 0.002)))      # (what is left of one, on its nail)
	z.set_meta("airs", [{"box": AABB(W(-13.5, -1.0, FACE - 0.10), W(27.0, 14.0, 6.0)), "sky": true, "fog": 1.2, "exp": 1.25, "ambe": 2.4}, {"box": AABB(W(-10.6, -0.5, 5.5), W(4.0, 4.0, 7.4)), "sky": true, "pane": true}])


# ------------------------------------------------------------------ the lamps
static func _light(z: Node3D, k: Kit) -> void:
	var leafy := {"shadow": false, "spec": 0.0, "fog": 0.16, "att": 0.9, "nogi": true}      # (no lantern hangs where they are: nothing of them in the floor. Nor in the bake: it has room for thirty-two lamps, and these stand in the leaves they light)
	# in the leaves of the two beds
	for q: Array in [[-3.45, 1.12, -4.95, 1.9, 4.6], [0.95, 1.05, -4.55, 1.7, 4.4], [3.60, 1.20, -4.95, 1.9, 4.8], [-1.45, 1.10, 4.72, 1.7, 4.6], [1.00, 1.16, 4.66, 1.7, 4.6], [2.75, 1.08, 4.70, 1.3, 4.0]]:
		z.call("omni", W(q[0], q[1], q[2]), WARM, q[3], q[4], leafy)
	for s: float in [-1.0, 1.0]:
		z.call("omni", W(5.26, 0.69, s * 3.21), WARM, 0.95, 3.6, {"shadow": false, "spec": 0.05, "fog": 0.10, "att": 1.0, "nogi": true})
	z.call("omni", W(6.02, 1.46, 6.86), WARM, 0.75, 3.4, {"shadow": false, "spec": 0.10, "fog": 0.10, "att": 1.0, "nogi": true, "name": "Hammock"})
	# what the lamps among the leaves and on the water throw up at the wheel overhead: it is a painted one, and was black
	z.call("area", W(0, 0.62, 0), Vector3.UP, 10.0, 6.0, Color(1.0, 0.86, 0.60), UPWARD, 9.0, {"shadow": false, "spec": 0.0, "fog": 0.0, "att": 0.4, "nogi": true, "name": "FromBelow"})
	# ... and the lamps in the cups through the laths of the arbour, on the wall over it: as far as the ceiling there was nothing on it at all
	z.call("area", W(0, 3.46, -7.6), Vector3.UP, 17.0, 2.6, Color(0.86, 1.0, 0.62), 0.16, 5.0, {"shadow": false, "spec": 0.0, "fog": 0.0, "att": 0.5, "nogi": true, "name": "FromArbour"})
	# over the court where one arrives
	z.call("omni", W(7.45, H - 3.05, -3.5), WARM, 2.3, 7.0, {"shadow": true, "spec": 0.12, "fog": 0.15, "att": 0.9})
	z.call("spot", W(6.4, 5.4, 1.6), W(HALF, 2.4, 0.0), WARM, 3.2, 6.5, 30.0, {"shadow": false, "spec": 0.2, "fog": 0.05, "att": 0.6, "edge": 0.6})
	# under the arbour, from three of the cups
	for q: Array in [[-3.05, 2.42, -8.95], [0.15, 2.40, -6.55], [4.25, 2.42, -8.90], [7.35, 2.40, -7.05], [-7.05, 2.40, -6.65]]:
		z.call("omni", W(q[0], q[1], q[2]), Color(1.0, 0.92, 0.56), 1.05, 4.2, {"shadow": false, "spec": 0.03, "fog": 0.10, "att": 1.0, "nogi": true})
	# the pavilion: a lamp by either wall, and the fire, which is what lights the Host from under his chin; and one behind him, for the wall he is seen against
	z.call("omni", W(-9.05, 2.50, -1.55), WARM, 1.25, 4.4, {"shadow": true, "spec": 0.12, "fog": 0.12, "att": 1.0})
	z.call("omni", W(-7.55, 2.50, 1.62), WARM, 1.25, 4.4, {"shadow": false, "spec": 0.12, "fog": 0.12, "att": 1.0})
	z.call("omni", W(HEARTH.x + 0.42, DECK + 0.62, 0.50), FIRE, 1.5, 3.2, {"shadow": true, "spec": 0.12, "fog": 0.20, "att": 1.0})
	z.call("omni", W(-HALF - 0.10, DECK + 0.38, 0.0), FIRE, 2.3, 2.7, {"shadow": false, "spec": 0.0, "fog": 0.0, "att": 1.0, "nogi": true, "name": "HostFeet"})
	for s: float in [-1.0, 1.0]:
		z.call("omni", W(-6.02, float(z.get_meta("tealamps")), s * 2.45), WARM, 2.0, 4.4, {"shadow": false, "spec": 0.12, "fog": 0.10, "att": 1.0, "nogi": true, "name": "TeaFront%d" % int(s)})
	# the workshop
	z.call("omni", W(2.70, 0.42, 8.05), FIRE, 1.4, 3.6, {"shadow": false, "spec": 0.12, "fog": 0.12, "att": 1.0})
	k.put(O.hexlamp(k, 2.55, 0.20, 0.38, "p.oil"), k.at(W(-0.5, H - 0.9, 8.05)))
	z.call("omni", W(-0.5, H - 3.75, 8.05), WARM, 2.4, 6.4, {"shadow": true, "spec": 0.12, "fog": 0.12, "att": 0.9})
	z.call("spot", W(-6.4, 2.9, 8.1), W(-6.4, 0.95, 9.08), Color(1.0, 0.86, 0.66), 3.6, 3.6, 24.0, {"shadow": true, "spec": 0.2, "fog": 0.05, "att": 0.8})
	k.put(O.hexlamp(k, 2.0, 0.16, 0.30, "p.oil"), k.at(W(-7.4, H - 0.9, 6.0)))
	z.call("omni", W(-7.4, H - 3.05, 6.0), WARM, 1.7, 5.6, {"shadow": false, "spec": 0.12, "fog": 0.12, "att": 0.95})
	# what the green steps of the ceiling let down, on the tops of everything
	z.call("area", W(0, 6.30, 0), Vector3.DOWN, 5.4, 5.4, Color(0.72, 1.0, 0.64), 0.045, 9.0, {"shadow": true, "spec": 0.0, "fog": 0.0, "att": 0.4})
	# the passage, and out of doors
	z.call("omni", W(DOORX - 0.35, 1.72, 11.28), FIRE, 0.95, 3.05, {"shadow": false, "spec": 0.12, "fog": 0.15, "att": 1.0, "nogi": true})
	for q: Array in [[-9.85, 2.10], [-5.6, 4.55], [-1.52, 6.65], [5.95, 8.95]]:
		z.call("lights_too", z.call("omni", W(q[0], float(q[1]) - 0.12, 13.75), WARM, 2.7, 5.8, {"shadow": float(q[0]) > 5.0, "spec": 0.15, "fog": 0.10, "att": 0.9, "nogi": true}), ["shell", "s5"])
	for q: Array in STEP_LAMPS:
		z.call("lights_too", z.call("omni", W(float(q[0]) - 0.16, float(q[1]) + 0.24, q[2]), WARM, 1.35, 2.9, {"shadow": false, "spec": 0.12, "fog": 0.04, "att": 0.9, "nogi": true}), ["shell", "s5"])
	z.call("bounce", W(-3.85, 3.15, -3.6), W(28.0, 7.0, 28.0), {"energy": 3.5, "prop": 0.7, "without": ["flame", "p.oil"], "once": true})
	z.call("probe", W(0, 2.9, 0), W(19.6, 6.4, 19.6), {"off": W(6.9, -1.0, -5.0), "interior": true})
	Way.build(z, k, 4, func(q: Kit, side: int) -> void:
		if side == 1:
			q.bx("n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")
			return
		q.quad("t.green4", W(-0.47, 0, 0), W(0.47, 0, 0), W(0.47, 2.088, 0), W(-0.47, 2.088, 0), Vector3.BACK)
		q.bx("n.bas", -0.47, 0.0, 0.0, 0.47, 0.15, 0.075, 0.010, "nb")
		q.quad("n.pietra", W(-0.47, 0.15, 0.022), W(0.47, 0.15, 0.022), W(0.47, 0.70, 0.022), W(-0.47, 0.70, 0.022), Vector3.BACK)
		q.bx("n.bas.b", -0.47, 0.70, 0.0, 0.47, 0.785, 0.075, 0.010, "nb"), {"prompt": "Push the wall where the flowers are worn", "name": "A piece of the wall", "sub": "Somebody has rubbed a rose away with his shoulder", "deep": 1.0, "t": 0.10,
			"peep": [{"u": 6.8, "eye": W(9.42, 1.72, 5.20), "at": W(-8.3, 0.7, -0.3), "title": "Between the hoods", "text": "One looks out between nine flowers, and all of them look the other way.\n\nFrom here one sees both of the guest's hands, and the pot with the fern. There are strokes on the sill: nineteen, and eight of them crossed out."}],
			"dress": [["cloaks", 2.0, 1.0], ["shoes", 5.2, 1.0]]})
