extends RefCounted
## XI. THE VEIL (PLAN.md, section 4; S7, Violet: the Violet Storm mocked). Its one image: a black veil six metres high that moves, and on it, from behind, the
## shadows of three giants. Its one light: two fires, blown about by open shutters. Whoever has something to ask of the house asks it here, on his knees, and three
## voices answer him. Behind the veil: three coats on broomsticks, three lamps, three speaking trumpets, one stool, and a cup of tea.
## Axes: the tower's; +z is south. One comes up through a hatch in the south-east corner.
##   T10: the gilt door of honour, the finest door in the house, opens on the air
##   the way on is where the wind lifts the veil: at its west end, and up a stair behind it, into the white

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Abbot := preload("res://black_ninth/bn_abbot.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Arms := preload("res://black_ninth/bn_arms.gd")
const KEYS := ["flame", "g.oil", "g.ember", "h.veil", "h.black", "h.violet", "k.violet", "p.white", "c.white", "parch"]

const HALF := 8.2
const H := 6.9
const COLX := 4.25
const COLZ := [-2.2, 6.4]                    # the columns; the two in the south stand under the beams that go north, so that nothing stands before whoever comes up the ladder
const BEAMZ := [-2.2, 5.0]                   # the beams across
const MID := Vector2(0.0, 1.4)               # the middle of the hall: the white room's disc is over it
const VZ := -2.65                            # the veil
const VX := -6.9                             # ... and where it ends
const VH := 6.02
const HATCH := [5.0, 5.6, 6.2, 6.8]          # x0, z0, x1, z1
const DOOR := 1.4                            # the door of honour's z
const FIRE := Color(1.0, 0.72, 0.42)
const TELL := ["Three voices"]

## what the three of them say to whoever kneels: left, middle, right
const REPLIES := [
	"“Ask,” says the one on the left.\n\n“He has asked,” says the one in the middle.\n\n“It was the wrong question,” says the one on the right, quite kindly.",
	"“Is there a sixth?” says the one on the left.\n\n“There is always a sixth,” says the one in the middle.\n\nThe one on the right says nothing. Something is written down.",
	"“We know your brother,” says the one on the left.\n\n“He does not have a brother,” says the one in the middle.\n\n“He will have,” says the one on the right.",
	"“Closer,” says the one on the left.\n\n“Not so close,” says the one in the middle.\n\n“There was a line on the floor for that,” says the one on the right. “They have worn it away.”",
	"“You came up by the ladder,” says the one on the left. “Nobody woke.”\n\n“Somebody woke,” says the one in the middle.\n\n“He was told to lie still,” says the one on the right.",
	"“It is granted,” says the one on the left.\n\n“It is refused,” says the one in the middle.\n\n“One of us is lying,” says the one on the right. There is a sound like somebody putting down a cup.",
]

const NOTES := [
	{"kind": "look", "id": "veil", "name": "A veil", "say": "Look at the veil", "sub": "Silk, black, or a violet that has given up", "p": Vector3(0.0, 1.6, -0.6), "toward": Vector3(0, 2.6, -2.65), "reach": 2.2, "view": true, "box": [-6.9, 0.4, -2.75, 8.1, 6.0, -2.55],
		"text": "*No. 92. Veil, silk, in five widths.* Woven at Erewhon for the Sultan's bed.\n\nI have it in the book as *gnats, against*. The three behind it have not moved since noon. It takes most people four visits to notice that."},
	{"kind": "look", "id": "corner", "name": "The end of the veil", "say": "Look at the corner", "sub": "The wind has it", "p": Vector3(-7.4, 1.5, -1.9), "reach": 2.0, "box": [-8.1, 0.2, -2.8, -6.7, 3.2, -2.5],
		"text": "It lifts here every night at about this time, and one sees a step, and white light on it.\n\nI offered to sew a weight into it. He said that people ought to be given the chance."},
	{"kind": "look", "id": "sabres", "name": "Eight sabres", "say": "Look at the sabres", "sub": "Violet Storm work, and one peg too many", "p": Vector3(-0.6, 1.6, 7.3), "toward": Vector3(-0.6, 1.7, 8.2), "reach": 2.4, "box": [-1.34, 0.4, 7.85, 0.14, 2.35, 8.2],
		"text": "*Nos. 332 to 339.* Eight, each from somebody who said that he would be buried with it.\n\nThe ninth peg is for the one the Abbot wore on the day they struck his name out. He was made to leave it behind. The peg is dusted every morning, and it is not the novices who do it."},
	{"kind": "look", "id": "honour", "name": "The door of honour", "say": "Look at the door", "sub": "Gilt, both sides", "p": Vector3(6.9, 1.6, 1.4), "toward": Vector3(8.2, 1.7, 1.4), "reach": 2.0, "till": "fell.honour", "box": [8.0, 0.0, 0.4, 8.4, 3.2, 2.4],
		"text": "*No. 1,120. Doors, a pair, gilt, from the summer house at Erewhon.* It is the best door in the house. It is shown to people whom the house wishes to thank.\n\nThey have all said, afterwards, that it was a great honour."},
	{"kind": "look", "id": "honour2", "name": "The door of honour", "say": "Look at the door", "sub": "It is swinging a little", "p": Vector3(6.9, 1.6, 1.4), "toward": Vector3(8.2, 1.7, 1.4), "reach": 2.0, "after": "fell.honour", "box": [8.0, 0.0, 0.4, 8.4, 3.2, 2.4],
		"text": "I am told that you have had the honour. There are eleven hats in the net. It would be twelve, but one of them was let keep his, for being polite about it."},
	{"kind": "look", "id": "coats", "name": "Three coats", "say": "Look at them", "sub": "Each on two brooms", "p": Vector3(0.0, 1.5, -3.5), "toward": Vector3(0, 1.4, -4.9), "reach": 1.9, "view": true, "box": [-0.75, 0.4, -5.4, 0.75, 2.6, -4.4],
		"text": "*Nos. 5, 6 and 7.* Two brooms each, a basket, a pair of yak's horns, and a colander.\n\nThe one with the colander is the one that people are afraid of."},
	{"kind": "look", "id": "lamps", "name": "A lamp in a box", "say": "Look at the lamp", "sub": "On the floor, behind each of them", "p": Vector3(5.4, 0.9, -6.0), "reach": 1.7, "box": [5.1, 0.0, -6.75, 5.7, 0.75, -6.2],
		"text": "A hand to the left and the shadow is two storeys high. A hand to the right and it is a man on a bench.\n\nThere are chalk marks. Somebody has moved them for a joke, and somebody has moved them back."},
	{"kind": "look", "id": "trumpets", "name": "Three trumpets", "say": "Look at the trumpets", "sub": "Long, middling, short", "p": Vector3(-2.7, 1.1, -3.1), "toward": Vector3(-2.7, 0.9, -3.9), "reach": 1.7, "box": [-3.3, 0.5, -4.35, -2.1, 1.35, -3.7],
		"text": "The long one is for threats, the middle one for sums. The short one says that the interview is over.\n\nOne mouthpiece is worn more than the other two. It is the one for sums."},
	{"kind": "read", "id": "prompt", "name": "A prompt-book", "say": "Read the prompt-book", "sub": "In three inks", "p": Vector3(-3.25, 1.0, -3.55), "reach": 1.6, "box": [-3.62, 0.62, -4.1, -3.05, 0.98, -3.55], "title": "The three of them", "hand": true,
		"pages": ["**For a man who wants his brother back**\n\n*Long:* Which brother?\n\n*Middling:* The tall one.\n\n*Short:* They were all tall when they came.\n\n(Count nine.)\n\n*Middling:* Six hundred and forty.\n\n(He will weep. Have tea sent round.)",
			"**For a smuggler**\n\n*Long:* We know what is under the tea.\n\n(There always is.)\n\n*Short:* Tell him a sixth.\n\n*Middling:* He has been told.\n\n(If he offers a fifth, laugh. The long one only.)",
			"**For somebody from the Palace**\n\n(All three together, very low:) *Hm.*\n\n(Then nothing. He will go on talking until it is light.)",
			"**For somebody who has come behind the veil**\n\n*Long:* You have come a long way up.\n\n(Put down the trumpet. Offer tea.)\n\n(In eleven years nobody has needed the next line, so I have not written one.)"],
		"note": "It is in my hand. He dictates, I write, and she says them."},
	{"kind": "look", "id": "bed", "name": "The Hand's bed", "say": "Look at the bed", "sub": "Made, and never slept in", "p": Vector3(4.4, 1.0, -6.3), "reach": 1.9, "box": [2.9, 0.0, -8.15, 5.1, 0.95, -6.95],
		"text": "She was a captain of horse. She sleeps sitting up, over there, with one boot on.\n\nThe bed is for her coat."},
	{"kind": "look", "id": "disc", "name": "A wheel in the ceiling", "say": "Look up", "sub": "Gilt, and there is no axle to it", "p": Vector3(0.0, 1.8, 2.3), "toward": Vector3(0, 7.1, 1.4), "reach": 2.2, "view": true, "box": [-2.4, 6.9, -1.0, 2.4, 7.3, 3.8],
		"text": "It is the underside of somebody else's floor.\n\nThe cushions below it are the best in the house, and there are a great many of them, and nobody here has ever told a petitioner why."},
]
const HINTS := {
	"Kneel and ask": {"sub": "They are waiting. They have been waiting since noon", "name": "The middle cushion"},
	"Speak into the long one": {"sub": "It is still warm", "name": "A speaking trumpet"},
	"Hold a hand before the lamp": {"sub": "It is a very bright one", "name": "A lamp in a box"},
}
const LIES := [
	["cup", -2.280, 0.500, -3.520, 0.0, "Honey, and lemon peel", 1],
	["pin", -2.260, 0.500, -3.530, 71.0, "It kept the place, until somebody finished the page", 1],
	["salt", 5.750, 0.000, -7.900, 10.0, "", 1],
	["apricots", 0.350, 0.340, -0.950, 0.0, "Somebody has brought them a present", 1],
	["unworn", 6.000, 0.000, 1.100, 60.0, "Somebody stood here, and turned it over, and dropped it", 1],
	["quill", -2.090, 0.499, -3.500, 100.0, "It keeps the next place", 1],
]
const HOLDS := [
	{"is": "coffer", "id": "s7.campaign", "p": Vector3(7.35, 0.0, -6.55), "yaw": -90.0, "name": "A campaign chest", "sub": "It has been in the rain with her", "says": "Everything in it is folded as if for tomorrow.", "w": 0.95, "d": 0.5, "h": 0.5, "n": 3,
		"in": [{"name": "On the top", "with": ["scarf", ["qud", 14]]}, {"name": "Under it", "sub": "Letters from a horse's owner", "with": ["dice", "powder", "gunlock"]}, {"name": "At the bottom", "sub": "Wrapped in a violet sleeve", "says": "The badge of a captain of the Violet Storm, cut in half with shears. She has kept both halves.", "with": ["cellkey", "salt"]}]},
]


static func materials(m: Object) -> void:
	Abbot.materials(m)
	# silk with a lamp behind it: little of what falls on its face, much of what comes from its back
	BnMats.variant(m, "h.veil", "h.veil7", {"size": Vector2(3.3, VH), "tint": Vector3(0.010, 0.006, 0.017), "back": 230.0, "sway": 0.15, "gusts": 1.0, "sheen": 2.6, "edge_w": 0.0})
	BnMats.variant(m, "h.veil", "h.veil7w", {"size": Vector2(1.5, VH), "tint": Vector3(0.010, 0.006, 0.017), "back": 230.0, "sway": 0.34, "gusts": 1.4, "sheen": 2.6, "edge_w": 0.0})
	BnMats.variant(m, "h.veil", "h.white7", {"size": Vector2(0.9, 2.7), "tint": Vector3(0.62, 0.60, 0.56), "back": 0.9, "sway": 0.20, "gusts": 1.2, "sheen": 0.3, "edge_w": 0.0})
	# where they go: from the hatch to the cushions, and to the door of honour; from the panel along the wall to the corner of the veil; and a few from the cushions straight to that corner; and behind it whoever sees to the lamps
	var way: Array = []
	for q: Array in [[[5.6, 5.45], [5.1, 4.55], [2.9, 3.7]], [[6.0, 4.9], [6.8, 3.2], [7.4, 1.4]], [[-7.7, 7.9], [-7.2, 6.6], [-6.95, 3.6], [-7.3, 0.4], [-7.45, -2.7], [-7.25, -4.1], [-7.6, -5.6]], [[-3.0, 1.0], [-6.1, -0.3], [-7.4, -2.0]], [[-7.2, -4.4], [-4.6, -4.75], [-1.6, -4.85], [2.0, -5.0], [5.9, -6.3]]]:
		for j in q.size():
			way.append(Vector4(q[j][0], q[j][1], 1.0 if j == q.size() - 1 else 0.0, 0.38))
	BnMats.variant(m, "f.temple", "f.storm", {"slab": Vector2(1.1, 1.1), "tint": Vector3(3.4, 2.9, 4.2), "joint_col": Vector3(0.24, 0.09, 0.45), "pools": 0.55,
		"worn": PackedVector4Array(way), "worn_n": way.size(), "worn_k": 0.8, "worn_rag": 0.25, "worn_to": Vector2(1.7, 0.30), "worn_c": Vector3(0.052, 0.047, 0.060)})
	BnMats.variant(m, "n.ends", "n.ends7", {"dye": Vector3(0.062, 0.026, 0.098)})
	BnMats.variant(m, "c.rug", "c.rug7", {"tint": Vector3(0.20, 0.11, 0.34)})


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(60.0, 60.0, 8.68)), Kit.span(Vector3(-60.0, -60.0, 8.68), Vector3(60.0, 60.0, 60.0))]      # (the Veil, and the stair inside its wall)
	z.set_meta("start", [Vector3(5.6, 0.1, 4.9), 28.0])
	_floor(z, k)
	_walls(z, k)
	_over(k)
	_veil(z, k)
	_petition(z, k)
	_honour(z, k)
	_shrine(z, k)
	_arms(z, k)
	_behind(z, k)
	_stair(z, k)
	_light(z)


# ------------------------------------------------------------------ the hall
static func _floor(z: Node3D, k: Kit) -> void:
	var hole := rect(HATCH[0], HATCH[1], HATCH[2], HATCH[3])
	for a: PackedVector2Array in [rect(-8.45, -8.45, HATCH[0], 8.45), rect(HATCH[2], -8.45, 8.45, 8.45), rect(HATCH[0], -8.45, HATCH[2], HATCH[1]), rect(HATCH[0], HATCH[3], HATCH[2], 8.45)]:
		k.flat("f.storm", a, 0.0)
		k.sol_floor(a, 0.0, 0.45)
	assert(hole.size() == 4)
	# a border of violet tile along the walls, and the line one used to stop at
	k.band("t.violet", rect(-7.75, -2.0, 7.75, 7.75), rect(-7.45, -1.7, 7.45, 7.45), 0.006)
	k.band("n.giltb", rect(-7.79, -2.04, 7.79, 7.79), rect(-7.75, -2.0, 7.75, 7.75), 0.007)
	k.band("n.giltb", rect(-7.45, -1.7, 7.45, 7.45), rect(-7.41, -1.66, 7.41, 7.41), 0.007)
	k.flat("c.rug7", rect(-3.1, 0.15, 3.1, 4.55), 0.014)
	k.band("n.felt", rect(-3.14, 0.11, 3.14, 4.59), rect(-3.1, 0.15, 3.1, 4.55), 0.012)
	# the hatch: its sides, the head of the ladder, a rail on three sides, the lid laid back
	for q: Array in [[HATCH[0], HATCH[1], HATCH[2], HATCH[1], W(0, 0, 1)], [HATCH[0], HATCH[3], HATCH[2], HATCH[3], W(0, 0, -1)], [HATCH[0], HATCH[1], HATCH[0], HATCH[3], W(1, 0, 0)], [HATCH[2], HATCH[1], HATCH[2], HATCH[3], W(-1, 0, 0)]]:
		k.quad("n.tar", W(q[0], -0.62, q[1]), W(q[2], -0.62, q[3]), W(q[2], 0.0, q[3]), W(q[0], 0.0, q[1]), q[4])
	for q: Array in [[4.93, 5.53, 5.0, 6.87], [6.2, 5.53, 6.27, 6.87], [5.0, 6.8, 6.2, 6.87], [5.0, 5.53, 6.2, 5.6]]:
		k.bx("n.lac", q[0], 0.0, q[1], q[2], 0.05, q[3], 0.006, "b")
	O.rail(k, V(4.90, 6.94), V(6.30, 6.94), 0.0, {"bay": 1.4})
	O.rail(k, V(4.90, 5.5), V(4.90, 6.94), 0.0, {"bay": 1.44, "no_last": true})
	O.rail(k, V(6.30, 6.94), V(6.30, 5.5), 0.0, {"bay": 1.44, "no_first": true})
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), W(5.6 + 0.27 * s, -1.6, 6.25)))
		k.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.028, 2.72), V(0.0, 2.75)]), 9)
		k.pop()
	for j in 5:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), W(5.6, -1.6, 6.25)))
		k.tube("n.pale", PackedVector3Array([W(-0.29, 0.30 + 0.32 * j, 0), W(0.29, 0.30 + 0.32 * j, 0)]), 0.017, 7, true)
		k.pop()
	var host: Node = z.get("host")
	var down := func(from: Vector3) -> void:
		host.call("set_flag", "ladder.down")
		host.call("sound", "ladder", z.transform * W(5.6, 0.0, 6.0), 0.4)
		host.call("haul_in", "s7", [from, W(5.6, 0.0, 6.28), W(5.6, -2.4, 6.72), W(5.6, -6.48, 7.62)], 6.2, {"look": W(5.6, -3.0, 5.2)})
	z.call("snare", W(5.6, -0.30, 6.2), W(0.62, 0.42, 0.60), func() -> void:      # (whoever walks into the hole has his hands on the ladder before he knows it)
		down.call(W(5.6, 0.0, 6.0)), {"again": true})
	z.call("use", W(5.6, 0.10, 6.05), "Climb down", func(_c: Dictionary) -> bool:
		down.call(W(5.6, 0.02, 4.95))
		return true, {"kind": "use", "reach": 1.9, "name": "The hatch", "sub": "A ladder. It is dark down there, and somebody is breathing", "box": [HATCH[0], -0.25, HATCH[1], HATCH[2], 0.06, HATCH[3]]})
	k.sol_box(4.98, 0.0, 7.50, 6.22, 1.22, 7.84)
	k.push(k.at(W(5.6, 0.0, 7.55), PI))
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3.ZERO))
	k.bx("n.lac", -0.62, 0.0, -0.05, 0.62, 1.24, 0.0, 0.008)
	k.bx("f.boardk", -0.60, 0.02, 0.0, 0.60, 1.22, 0.012, 0.0, "n")
	k.pop()
	k.pop()


static func _walls(z: Node3D, k: Kit) -> void:
	var o := {"at": Vector2.ZERO, "revkey": "n.tar"}
	var d7: Dictionary = Way.door(7)
	# south: the sabres' wall, with the house's own panel in its west end
	k.wall("n.wall", V(-HALF, HALF), V(HALF, HALF), 0.5, 0.0, H, [{"s": float(d7["c"]) + HALF, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	# east: the door of honour, and a window with its shutters thrown open behind the veil
	k.wall("n.wall", V(HALF, -HALF), V(HALF, HALF), 0.5, 0.0, H, [{"s": DOOR + HALF, "w": 1.7, "h": 2.9, "nosill": true}, {"s": 3.2, "w": 1.3, "h": 2.4, "y": 0.9}], o)
	# north: another
	k.wall("n.wall", V(-HALF, -HALF), V(HALF, -HALF), 0.5, 0.0, H, [{"s": HALF + 6.3, "w": 1.3, "h": 2.2, "y": 1.5}], o)
	# west: the Master's niche
	k.wall("n.wall", V(-HALF, -HALF), V(-HALF, HALF), 0.5, 0.0, H, [{"s": HALF + 1.4, "w": 2.3, "h": 3.7, "y": 0.0, "shut": true, "nosill": true}], o)
	for q: Array in [[W(HALF, 0.9, -5.0), -PI * 0.5, 1.3, 2.4, 0.4], [W(6.3, 1.5, -HALF), 0.0, 1.3, 2.2, -0.5]]:
		_shutters(z, k, Transform3D(Basis(Vector3.UP, float(q[1])), q[0]), q[2], q[3], q[4])
	# a dado of black lacquer panels with violet in them, and over it the band of twigs, under the beams' level
	for j in 4:
		k.push(k.at(Vector3.ZERO, j * PI * 0.5))      # (0 north, 1 west, 2 south, 3 east)
		var cut: Array = [[], [[-2.65, -0.15]], [[7.15, 8.25]], [[0.45, 2.35], [-5.75, -4.25]]][j]      # ... where its face is broken, along its own x
		if j == 1:
			cut = [[-1.4 - 1.25, -1.4 + 1.25]]
		if j == 3:
			cut = [[1.4 - 0.98, 1.4 + 0.98], [-5.75, -4.25]]
			k.bx("n.bas", -5.75, 0.0, -HALF, -4.25, 0.22, -HALF + 0.09, 0.012, "nb")      # (under the window, as high as its sill)
			k.bx("n.lac", -5.75, 0.22, -HALF, -4.25, 0.87, -HALF + 0.045, 0.004, "nb")
		_dado(k, cut)
		O.eave(k, PackedVector2Array([V(-HALF, -HALF), V(HALF, -HALF)]), H - 1.02, 0.98, {"at": Vector2.ZERO, "boss": 1.6, "board": "n.lac", "twig": "n.ends7"})
		k.pop()


## the dado of one wall, on its face at z -HALF, x -HALF..HALF, but for the stretches in `cut`
static func _dado(k: Kit, cut: Array) -> void:
	var runs: Array = [V(-HALF, HALF)]
	for c: Array in cut:
		var next: Array = []
		for r: Vector2 in runs:
			if c[1] <= r.x or c[0] >= r.y:
				next.append(r)
				continue
			if c[0] - r.x > 0.05:
				next.append(V(r.x, c[0]))
			if r.y - c[1] > 0.05:
				next.append(V(c[1], r.y))
		runs = next
	for r: Vector2 in runs:
		var L := r.y - r.x
		k.bx("n.bas", r.x, 0.0, -HALF, r.y, 0.22, -HALF + 0.09, 0.012, "nb")
		k.bx("n.lac", r.x, 0.22, -HALF, r.y, 1.30, -HALF + 0.045, 0.004, "nb")
		k.bx("n.lac", r.x, 1.30, -HALF, r.y, 1.40, -HALF + 0.085, 0.010, "nb")
		k.bx("n.giltb", r.x, 1.400, -HALF, r.y, 1.418, -HALF + 0.06, 0.0, "nb")
		var n := maxi(1, int(roundf(L / 0.82)))
		for j in n:
			var x0 := r.x + L * j / n + 0.07
			var x1 := r.x + L * (j + 1) / n - 0.07
			if x1 - x0 < 0.12:
				continue
			k.bx("n.giltb", x0, 0.32, -HALF + 0.045, x1, 1.20, -HALF + 0.052, 0.0, "nb")
			k.bx("l.violet", x0 + 0.016, 0.336, -HALF + 0.045, x1 - 0.016, 1.184, -HALF + 0.056, 0.0, "nb")


## a window whose shutters bang: deep, right through the wall, and the night in it. xf: the middle of its sill, on the wall's face, looking into the room
static func _shutters(z: Node3D, k: Kit, xf: Transform3D, w: float, h: float, lean: float) -> void:
	k.push(xf)
	O.frame(k, w, h, {"hue": "violet", "y": 0.0, "hood": true, "cloth": false})
	var d := 3.05
	var wq := w * 0.5 + 0.004      # (as wide as the wall's own reveal it goes on from, and a hair more: where they lap both were in one plane)
	for s: float in [-1.0, 1.0]:
		k.quad("n.rub", W(s * wq, -0.004, -0.48), W(s * wq, -0.004, -d), W(s * wq, h + 0.004, -d), W(s * wq, h + 0.004, -0.48), W(-s, 0, 0))
	k.quad("n.rub", W(-wq, -0.004, -0.48), W(wq, -0.004, -0.48), W(wq, -0.004, -d), W(-wq, -0.004, -d), Vector3.UP)
	k.quad("n.rub", W(-wq, h + 0.004, -0.48), W(wq, h + 0.004, -0.48), W(wq, h + 0.004, -d), W(-wq, h + 0.004, -d), Vector3.DOWN)
	for j in 4:      # iron bars: one can see out, and that is all
		var x := w * ((j + 0.5) / 4.0 - 0.5)
		k.tube("n.iron", PackedVector3Array([W(x, -0.02, -1.4), W(x, h + 0.02, -1.4)]), 0.014, 7)
	k.sol_box(-w * 0.5, 0.0, -1.46, w * 0.5, h, -1.34)
	k.pop()
	var nm := "Shutter%d" % (z.get("uses") as Array).size()
	var leaves: Array = []
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		q.push(Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3.ZERO))
		q.bx("n.tar", 0.0, 0.03, -0.022, w * 0.5 - 0.01, h - 0.03, 0.022, 0.004)
		for p: Array in [[0.10, 0.72], [0.84, h - 0.84], [h - 0.72, h - 0.10]]:      # (three framed violet panels between cross-rails)
			q.bx("n.giltb", 0.055, float(p[0]) - 0.012, -0.0246, w * 0.5 - 0.065, float(p[1]) + 0.012, 0.0246, 0.0)
			q.bx("l.violet", 0.067, p[0], -0.0272, w * 0.5 - 0.077, p[1], 0.0272, 0.0)
		for y: float in [0.28, h * 0.5, h - 0.28]:
			q.bx("n.iron", 0.0, y - 0.03, -0.031, w * 0.44, y + 0.03, 0.031, 0.002)
		q.pop()
		var hx := xf * Transform3D(Basis.IDENTITY, W(s * (w * 0.5 - 0.01), 0, 0.03))
		leaves.append([z.call("mover", "%s%s" % [nm, "L" if s < 0.0 else "R"], q, hx), hx, s])
		for c: Node in (leaves[-1][0] as Node3D).get_children():      # (the wind never leaves them alone: with a shadow, five lamps would draw the storey again in every frame)
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var st := {"t": lean * 7.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		for q: Array in leaves:
			var s: float = q[2]
			var a := 1.92 + 0.16 * sin(t * 0.83 + s) * sin(t * 0.31 + 2.0 * s) + 0.07 * sin(t * 2.1 + s * 1.7)
			(q[0] as Node3D).transform = (q[1] as Transform3D) * Transform3D(Basis(Vector3.UP, s * a), Vector3.ZERO))


static func _over(k: Kit) -> void:
	# the flat of it: painted night, between beams
	for r: PackedVector2Array in [rect(-8.3, -8.3, -0.9, -2.45), rect(0.9, -8.3, 8.3, -2.45), rect(-0.9, -8.3, 0.9, -7.5), rect(-0.9, -2.9, 0.9, -2.45), rect(-8.3, 5.25, 8.3, 8.3), rect(-8.3, -2.45, -4.5, 5.25), rect(4.5, -2.45, 8.3, 5.25)]:
		k.flat("n.night", r, H, false)
	for zz: float in BEAMZ:
		O.beam(k, V(-HALF, zz), V(HALF, zz), H + 0.001, 0.54, 0.50, {"hue": "violet", "bay": 2.05})
	for x: float in [-COLX, COLX]:
		O.beam(k, V(x, -HALF), V(x, HALF), H - 0.012, 0.52, 0.50, {"hue": "violet", "bay": 2.05})
	# the well one goes up by: its sides
	for s: float in [-1.0, 1.0]:
		k.quad("n.lac", W(s * 0.903, H, -7.503), W(s * 0.903, H, -2.9), W(s * 0.903, 7.5, -2.9), W(s * 0.903, 7.5, -7.503), W(-s, 0, 0))
	k.quad("n.lac", W(-0.9, H, -7.503), W(0.9, H, -7.503), W(0.9, 7.5, -7.503), W(-0.9, 7.5, -7.503), Vector3.BACK)
	k.quad("n.lac", W(-0.9, H, -2.9), W(0.9, H, -2.9), W(0.9, 7.5, -2.9), W(-0.9, 7.5, -2.9), Vector3.FORWARD)
	# the wheel in steps, and no hub: the white room's floor stands in it
	k.push(k.at(W(MID.x, 0, MID.y)))
	O.ceiling(k, [["sq", 3.36, 6.50], ["oct", 2.98, 6.76], ["circ", 2.60, 6.99]], "k.violet", {"soffits": ["n.lac", "n.mgilt"], "deep": 0.20, "open": V(2.45, 0.51), "wash": 0.34})
	k.pop()
	for s: float in [-1.0, 1.0]:      # (the bay is longer than it is wide)
		k.quad("n.mgilt", W(s * 3.36, 6.50, -1.96), W(s * 4.01, 6.50, -1.96), W(s * 4.01, 6.50, 4.76), W(s * 3.36, 6.50, 4.76), Vector3.DOWN)
		k.bx("n.giltb", minf(s * 3.36, s * 3.40), 6.485, -1.96, maxf(s * 3.36, s * 3.40), 6.505, 4.76, 0.0, "t")
	# four columns in violet
	var col := O.column(k, 6.38, 0.33, {"a": "tab.violet", "b": "tab.black", "collar": "col.violet", "span": 2.5})
	for x: float in [-COLX, COLX]:
		for zz: float in COLZ:
			k.put(col, k.at(W(x, 0, zz), PI * 0.5 if zz > 0.0 else 0.0))      # (its brackets lie along the beam it carries)
			k.sol_cyl(W(x, 0, zz), 0.46, 6.0)


# ------------------------------------------------------------------ the veil
static func _veil(z: Node3D, k: Kit) -> void:
	# its beam: a black pole as thick as a thigh, on iron hooks from the ceiling
	k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(-8.15, VH + 0.14, VZ)))
	k.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.085, 0.0), V(0.085, 16.3), V(0.0, 16.3)]), 16)
	for y: float in [0.1, 4.1, 8.15, 12.2, 16.1]:
		k.lathe("n.giltb", PackedVector2Array([V(0.087, y - 0.07), V(0.10, y - 0.05), V(0.10, y + 0.05), V(0.087, y + 0.07)]), 16)
	k.pop()
	for x: float in [-6.1, -2.1, 2.1, 6.1]:
		k.bx("n.iron", x - 0.02, VH + 0.02, VZ - 0.115, x + 0.02, H, VZ - 0.095, 0.003)
		k.bx("n.iron", x - 0.02, VH + 0.02, VZ - 0.115, x + 0.02, VH + 0.045, VZ + 0.10, 0.003)
	for j in 5:
		k.put(P.width(k, "veil7", "h.veil7", 3.26, VH, 5.0), k.at(W(VX + 1.51 + 3.02 * j, VH + 0.05, VZ + (0.03 if j % 2 == 0 else -0.03))))
	k.put(P.width(k, "veil7w", "h.veil7w", 1.42, VH, 2.0), k.at(W(-7.52, VH + 0.05, VZ - 0.02)))
	# the rail before it, a pace in front, so that nobody touches
	O.rail(k, V(VX, -1.42), V(8.1, -1.42), 0.0, {"h": 0.86, "bay": 1.86})
	k.sol_box(VX, 0.0, VZ - 0.12, 8.2, 2.4, VZ + 0.12)
	k.bx("n.lac", VX, 0.0, VZ - 0.10, 8.2, 0.07, VZ + 0.10, 0.01, "b")
	k.sb("n.lac", VX - 0.07, 0.0, VZ - 0.10, VX + 0.07, VH + 0.05, VZ + 0.10, 0.012, "b")


# ------------------------------------------------------------------ where one asks
static func _petition(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	for s: float in [-1.0, 1.0]:
		O.brazier(k, W(s * 2.55, 0, -0.62), 0.40, 0.82)
	k.shadeless("brazier_40_82")
	# nine cushions, and the middle one is a heap
	for x in 3:
		for r in 3:
			if x == 1 and r == 1:
				continue
			var nm := "cush7_%d" % ((x + r) % 2)
			if not k.has_part(nm):
				P.cushion(k.part(nm, 0.0), 0.86, 0.17, "c.violet" if (x + r) % 2 else "c.black", "n.gilt")
			k.put(nm, k.at(W(-1.75 + 1.75 * x, 0.014, 0.95 + 1.45 * r), 0.09 * (P.h1(x, r) - 0.5)))
	if not k.has_part("heap7"):
		var p := k.part("heap7", 0.0)
		P.cushion(p, 1.62, 0.26, "c.black", "n.gilt")
		p.push(k.at(W(0.02, 0.21, 0.0), 0.10))
		P.cushion(p, 1.34, 0.24, "c.violet", "n.gilt")
		p.pop()
	k.put("heap7", k.at(W(0, 0.014, 2.4), 0.05))
	k.sol_box(-0.70, 0.0, 1.72, 0.70, 0.40, 3.08)
	# what people bring: a low table by the rail, a bowl, three bricks of tea, a hen in a basket would have been too much
	k.push(k.at(W(0, 0, -0.95)))
	k.put(P.lowtable(k, 1.7, 0.40, 0.34), Transform3D.IDENTITY)
	k.sol_box(-0.85, 0.0, -0.20, 0.85, 0.34, 0.20)
	k.put(P.bowl(k, "n.gilt2", 0.13), k.at(W(0, 0.34, 0)))
	k.put(P.coins(k, 0.10, 0.03), k.at(W(0, 0.355, 0)))
	k.put(P.torma(k, 0), k.at(W(-0.62, 0.34, 0.0)))
	k.put(P.torma(k, 1), k.at(W(0.68, 0.34, 0.02)))
	k.pop()
	var said := {"n": 0}
	z.call("use", W(0, 0.62, 2.4), "Kneel and ask", func(_c: Dictionary) -> bool:
		var j: int = int(said["n"]) % REPLIES.size()
		said["n"] = int(said["n"]) + 1
		host.call("bow")
		host.call("sound", "horn", z.transform * W(-5.4 if j % 2 == 0 else 5.4, 1.0, VZ), 0.35)
		host.call("toast", TELL[0], REPLIES[j], 11.0)
		return true, {"kind": "use", "reach": 2.0, "id": "ask", "toward": W(0, 2.6, VZ), "box": [-0.85, 0.0, 1.6, 0.85, 0.52, 3.2]})
	# black banners with the Song on them, between the beams, on the two side walls
	var m: RefCounted = z.get("mats")
	for q: Array in [[W(-HALF + 0.085, 5.55, 3.9), PI * 0.5, 0.0], [W(-HALF + 0.085, 5.55, -1.1), PI * 0.5, 5.0], [W(HALF - 0.085, 5.55, 3.9), -PI * 0.5, 7.0], [W(HALF - 0.085, 5.55, -1.1), -PI * 0.5, 2.0], [W(-6.4, 5.55, HALF - 0.085), PI, 4.0], [W(6.35, 5.55, HALF - 0.085), PI, 1.0]]:
		O.hanging(k, m, "h.black", 0.95, 4.0, {"p": q[0], "yaw": q[1], "mat": {"strip": q[2], "own_k": 0.0}})      # (each its own verse)


# ------------------------------------------------------------------ T10: the door of honour
## A leaf of it, hinged at x 0 and running to +x, both its faces alike: from the Sultan's summer house, and nothing on it is painted. Gilt stiles and rails as thick as a finger; below and above, in
## steps, a lozenge round a wheel; between them a cusped arch on two thin columns, and behind the arch stars cut out of one plate, with violet behind them
static func _leaf(q: Kit, w: float, h: float) -> void:
	var a := 0.088
	var f := w - 2.0 * a      # a field's width
	var steps := func(r: float, n: int) -> PackedVector2Array:
		var o := PackedVector2Array()
		for c in 4:
			for j in n:
				var e := r * (n - j) / n
				var g := r * j / n
				for v: Vector2 in [V(e, g), V(e, r * (j + 1) / n)]:
					var t := v
					for _i in c:
						t = V(-t.y, t.x)
					o.append(t)
		return o
	q.bx("n.lac", 0.0, 0.0, -0.024, w, h, 0.024, 0.004)
	for s: float in [1.0, -1.0]:
		q.push(Transform3D.IDENTITY if s > 0.0 else Transform3D(Basis(Vector3.UP, PI), W(w, 0, 0)))
		for x: float in [0.0, w - a]:
			q.bx("n.gilt", x, 0.0, 0.024, x + a, h, 0.046, 0.007, "n")
		for y: Array in [[0.0, 0.13], [0.72, 0.81], [2.02, 2.11], [h - 0.10, h]]:
			q.bx("n.gilt", a, y[0], 0.024, w - a, y[1], 0.046, 0.007, "new")
			for j in 3:
				q.put(O._stud(q), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.62), W(a + f * (j + 0.5) / 3.0, (float(y[0]) + float(y[1])) * 0.5, 0.045)))
		for c: Array in [[0.13, 0.72], [2.11, h - 0.10]]:
			var y: float = (float(c[0]) + float(c[1])) * 0.5
			q.quad("n.mgilt", W(a, c[0], 0.0264), W(w - a, c[0], 0.0264), W(w - a, c[1], 0.0264), W(a, c[1], 0.0264), Vector3.BACK)
			q.push(Transform3D(Basis.IDENTITY, W(w * 0.5, y, 0.0)))
			for l: Array in [["n.lac", 0.288, 0.024, 0.032], ["n.gilt", 0.262, 0.030, 0.042], ["l.violet", 0.196, 0.040, 0.0445], ["n.gilt", 0.150, 0.042, 0.052]]:
				O.slab(q, l[0], steps.call(l[1], 5 if float(l[1]) > 0.2 else 3), l[2], l[3])
			q.put(O.boss(q, 0.17), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.50), W(0, 0, 0.050)))
			q.pop()
		q.quad("l.violet", W(a, 0.81, 0.0264), W(w - a, 0.81, 0.0264), W(w - a, 2.02, 0.0264), W(a, 2.02, 0.0264), Vector3.BACK)
		q.quad("x.starg", W(a, 0.81, 0.0330), W(w - a, 0.81, 0.0330), W(w - a, 2.02, 0.0330), W(a, 2.02, 0.0330), Vector3.BACK)
		q.push(Transform3D(Basis.IDENTITY, W(w * 0.5, 0.81, 0.0440)))
		O.cusped(q, "n.gilt", f, 1.21, {"spring": 0.72, "rise": 0.38, "foils": 9, "t": 0.018, "line": "n.gilt2", "lw": 0.007})
		q.pop()
		for x: float in [a + 0.020, w - a - 0.020]:
			q.lathe_at("n.gilt2", V(x, 0.036), PackedVector2Array([V(0.022, 0.81), V(0.022, 0.85), V(0.012, 0.88), V(0.011, 1.46), V(0.018, 1.49), V(0.021, 1.54)]), 10)
		q.put(O.pull(q), Transform3D(Basis.IDENTITY, W(w - 0.080 if s > 0.0 else 0.080, 1.12, 0.044)))
		q.pop()


static func _honour(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var g := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, DOOR))      # its own axes: +z into the room, x along the wall
	k.push(g)
	O.frame(k, 1.7, 2.9, {"hue": "gold", "out": 0.42, "hood": true, "cloth": false})
	# round it a sun of gilt slats: nobody could miss it
	for j in 17:
		var a := PI * j / 16.0
		var c := V(cos(a), sin(a))
		if c.y < 0.12:
			continue
		k.push(Transform3D(Basis(Vector3.BACK, a), W(0, 3.62, 0.03)))
		k.bx("n.gilt" if j % 2 == 0 else "n.giltb", 0.42, -0.028, -0.02, 1.02 if j % 2 == 0 else 0.80, 0.028, 0.012, 0.003, "n")
		k.pop()
	k.lathe_z("n.gilt", W(0, 3.62, 0.03), 0.40, 0.05, 40)
	k.push(k.at(W(0, 3.62, 0.055)))
	O.wheel(k, 0.33, {"thick": 0.028, "beads": false})
	k.pop()
	# the way through the wall: white, all of it, and a floor like a mirror
	var d := 3.1
	for s: float in [-1.0, 1.0]:
		k.quad("n.white", W(s * 0.85, 0, -0.498), W(s * 0.85, 0, -d), W(s * 0.85, 2.9, -d), W(s * 0.85, 2.9, -0.498), W(-s, 0, 0))
		k.sol_box(minf(s * 0.85, s * 1.2), 0.0, -d, maxf(s * 0.85, s * 1.2), 2.9, -0.45)
	k.quad("n.white", W(-0.85, 2.9, -0.498), W(0.85, 2.9, -0.498), W(0.85, 2.9, -d), W(-0.85, 2.9, -d), Vector3.DOWN)
	k.flat("f.white", PackedVector2Array([V(-0.85, -d), V(0.85, -d), V(0.85, 0.02), V(-0.85, 0.02)]), 0.004)
	k.sol_floor(PackedVector2Array([V(-0.95, -d + 0.02), V(0.95, -d + 0.02), V(0.95, 0.1), V(-0.95, 0.1)]), 0.0, 0.5)
	k.quad("n.bas", W(-0.85, -0.5, -d + 0.004), W(0.85, -0.5, -d + 0.004), W(0.85, 0, -d + 0.004), W(-0.85, 0, -d + 0.004), Vector3.FORWARD)
	k.tube("n.gilt", PackedVector3Array([W(-0.83, 2.78, -2.42), W(0.83, 2.78, -2.42)]), 0.014, 8)
	for s: float in [-1.0, 1.0]:
		k.put(P.width(k, "white7", "h.white7", 0.96, 2.72, 3.0), k.at(W(s * 0.42, 2.78, -2.42 + 0.04 * s)))
	k.pop()
	P.gates(z, "Honour", g * Transform3D(Basis.IDENTITY, W(0, 0.0, -0.20)), 1.64, 2.86, {"hue": "gold", "leaf": _leaf, "near": 1.7, "rest": [0.26, 0.0], "full": 1.45, "speed": 0.55, "sound": 0.5})
	# paid: a board with a rail is run out under the sill
	var b := Kit.new()
	b.bx("n.plank", -0.80, -0.06, -1.62, 0.80, 0.0, 0.0, 0.006)
	for s: float in [-1.0, 1.0]:
		b.bx("n.beam", s * 0.72 - 0.05, -0.20, -1.60, s * 0.72 + 0.05, -0.06, 2.0, 0.006)
	O.rail(b, V(-0.78, -0.05), V(-0.78, -1.58), 0.0, {"bay": 1.5})
	O.rail(b, V(-0.78, -1.58), V(0.78, -1.58), 0.0, {"bay": 1.56, "no_first": true})
	O.rail(b, V(0.78, -1.58), V(0.78, -0.05), 0.0, {"bay": 1.5, "no_first": true})
	b.sol_box(-0.80, -0.16, -1.62, 0.80, 0.0, 0.0)
	var out := g * Transform3D(Basis.IDENTITY, W(0, -0.012, -d + 0.005))
	var hid := g * Transform3D(Basis.IDENTITY, W(0, -1.30, -d + 1.60))
	var bal: Node3D = z.call("mover", "Balcony", b, hid, true)
	bal.visible = false
	var st := {"e": 0.0}
	z.call("tick", func(dt: float) -> void:
		var want := 1.0 if bool(host.call("paid", "violet")) else 0.0
		if float(st["e"]) == want:
			return
		st["e"] = move_toward(float(st["e"]), want, dt * 0.4)
		var e: float = smoothstep(0.0, 1.0, st["e"])
		bal.visible = e > 0.0
		bal.transform = g * Transform3D(Basis.IDENTITY, W(0, lerpf(-0.75, -0.012, minf(1.0, e * 1.4)), lerpf(-d + 1.62, -d + 0.005, e)))
		if e == 1.0:
			bal.transform = out)
	z.call("snare", g * W(0, 0.9, -d - 0.35), W(0.55, 1.6, 1.1), func() -> void:
		host.call("sound", "cloth", g * W(0, 1.5, -d), 1.0)
		var land := W(4.6, -6.42, 1.4) if (host.get("zones") as Dictionary).has("s6") else W(6.0, 0.08, 1.4)
		host.call("haul_in", z.get("id"), [g * W(0, 0, -d - 0.25), g * W(0, -0.5, -d - 0.75), g * W(0.1, -5.0, -d - 1.1), g * W(0.1, -9.6, -d - 1.2), g * W(0.1, -9.9, -d - 1.2)], 1.45, {"fall": true, "then": func() -> void:
			host.call("set_flag", "fell.honour")
			host.call("sound", "rope", z.transform * (g * W(0, -9.6, -d - 1.2)), 1.0)
			host.call("haul_in", z.get("id"), [g * W(0.1, -9.9, -d - 1.2), g * W(0.3, -9.7, -d - 0.6), land], 3.4, {"dark": 1.0, "then": func() -> void:
				host.call("toast", "A net", "There were eleven hats in it.\n\nA man with a long hook has drawn one in at a window, put one down on the boards, and gone back to sleep. He has done it before. He did not take off his blanket.", 10.0)})})
		, {"when": func() -> bool: return not bool(host.call("paid", "violet")) and not host.call("has", "seat.honour"), "again": true})
	# for whoever comes up the ladder: a wick on a bracket. Another across from it, or the wall one comes toward would be a hole with a banner in it
	_bracket(z, k, W(HALF, 0.0, 5.2), -PI * 0.5, "ByTheHatch", {"fog": 0.15})
	_bracket(z, k, W(-HALF, 0.0, 5.35), PI * 0.5, "AcrossFromIt", {"fog": 0.10, "nogi": true}, 1.6, 6.6)
	P.hook(z, k, W(HALF - 0.05, 1.62, 3.05), -PI * 0.5, "violet", "Outside, below the sill, somebody runs out a board, and a rail with it. The door of honour is a door.")


## a wick on a bracket, and a gilt plate behind it as large as a face; at its foot the wall, looking into the room
static func _bracket(z: Node3D, k: Kit, p: Vector3, yaw: float, name: String, o: Dictionary, e := 1.15, r := 5.0) -> void:
	k.push(k.at(p, yaw))
	k.bx("n.lac", -0.17, 1.50, 0.0, 0.17, 1.530, 0.26, 0.006, "n")
	k.bx("n.giltb", -0.17, 1.508, 0.26, 0.17, 1.522, 0.264, 0.0, "nb")
	k.bx("n.lac", -0.018, 1.44, 0.0, 0.018, 1.50, 0.18, 0.004, "nt")
	k.lathe_z("n.gilt2", W(0, 1.86, 0.0), 0.185, 0.016, 32)
	k.lathe_z("n.lac", W(0, 1.86, 0.0), 0.205, 0.008, 32)
	O.light_butter(k, W(0, 1.530, 0.13), 0.0, 1.5)
	k.pop()
	var so := {"shadow": true, "spec": 0.10, "att": 1.0, "casts": Kit.STANDS, "name": name}
	so.merge(o)
	z.call("omni", p + Basis(Vector3.UP, yaw) * W(0, 1.95, 0.32), FIRE, e, r, so)


# ------------------------------------------------------------------ the Master
static func _shrine(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.push(k.at(W(-HALF, 0, 1.4), PI * 0.5))
	O.niche(k, 2.3, 3.7, 1.15, {"back": "l.violet", "side": "n.lac", "steps": 5, "rise": 0.95})
	k.sb("n.bas", -1.15, 0.0, -1.15, 1.15, 0.30, 0.30, 0.02, "nb")
	k.push(k.at(W(0, 0.30, -0.30)))
	k.sb("n.lac", -0.80, 0.0, -0.26, 0.80, 0.70, 0.26, 0.012, "b")
	k.bx("n.giltb", -0.83, 0.70, -0.29, 0.83, 0.735, 0.29, 0.005)
	O.valance(k, "c.violet", -0.80, 0.80, 0.69, 0.36, 0.275)
	k.pop()
	for j in 8:
		O.light_butter(k, W(-0.62 + 0.62 * 2.0 * j / 7.0, 1.035, -0.20), 0.0, 1.0)
	k.put(P.torma(k, 2), k.at(W(0, 1.035, -0.36)))
	k.tube("n.iron", PackedVector3Array([W(0, 1.03, -0.62), W(0, 2.2, -0.66)]), 0.020, 8)
	k.put(Masks.mask(k, m, "master", 0.44), k.at(W(0, 2.36, -0.52)))
	k.pop()
	z.call("spot", W(-6.55, 1.15, 0.55), W(-HALF + 0.55, 2.45, 1.4), Color(1.0, 0.78, 0.52), 5.0, 4.6, 40.0, {"shadow": true, "att": 0.7, "fog": 0.3, "spec": 0.12, "edge": 0.7})
	z.call("omni", W(-HALF + 0.35, 1.45, 1.4), FIRE, 0.9, 2.6, {"fog": 0.2, "spec": 0.1, "att": 1.0})


# ------------------------------------------------------------------ the armoury's better half
static func _arms(z: Node3D, k: Kit) -> void:
	for q: Array in [[-0.6, 1.36, "sabre"], [-2.45, 1.5, "bow"], [1.15, 1.2, "katar"]]:
		k.push(k.at(W(q[0], 0, HALF - 0.05), PI))
		var list: Array = []
		var n: int = 8 if q[2] == "sabre" else 5
		for j in n:
			match q[2]:
				"sabre": list.append(Arms.sabre(k))
				"bow": list.append(Arms.bow(k))
				_: list.append(Arms.katar(k) if j % 2 == 0 else Arms.dagger(k))
		Arms.rack(k, q[1], list, {} if n == 8 else {"n": 6, "gap": 0.30})
		k.pop()
	z.call("spot", W(-0.6, 4.6, 5.3), W(-0.6, 0.95, HALF), Color(1.0, 0.82, 0.60), 4.6, 6.5, 40.0, {"shadow": false, "att": 0.45, "fog": 0.0, "spec": 0.35, "edge": 0.5})
	z.call("omni", W(0, 3.2, 4.2), Color(1.0, 0.82, 0.62), 0.32, 7.5, {"shadow": false, "att": 0.5, "fog": 0.0, "spec": 0.0})


# ------------------------------------------------------------------ behind it
static func _stand(k: Kit, kind: int) -> String:
	var nm := "stand7_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	# a bench, two brooms for a back and arms
	p.sb("n.tar", -0.62, 0.38, -0.26, 0.62, 0.44, 0.26, 0.008)
	for s: float in [-1.0, 1.0]:
		p.bx("n.tar", s * 0.50 - 0.03, 0.0, -0.20, s * 0.50 + 0.03, 0.38, 0.20, 0.006)
	p.tube("n.pale", PackedVector3Array([W(0, 0.44, 0), W(0, 1.60, 0)]), 0.014, 7, true)
	p.tube("n.pale", PackedVector3Array([W(-0.52, 1.28, 0.02), W(0.52, 1.30, 0.02)]), 0.014, 7, true)
	match kind:
		0:      # a turban with a comb of twigs in it
			for j in 7:
				var a := lerpf(-0.75, 0.75, j / 6.0)
				p.tube("n.twigk", PackedVector3Array([W(0.10 * sin(a), 1.93, -0.02), W(0.36 * sin(a), 1.93 + 0.36 * cos(a), -0.02)]), PackedFloat32Array([0.013, 0.004]), 6, true)
		1:      # a basket with a pair of yak's horns
			p.lathe_at("n.reed", Vector2.ZERO, PackedVector2Array([V(0.0, 1.85), V(0.15, 1.79), V(0.17, 1.68), V(0.15, 1.50), V(0.17, 1.50), V(0.19, 1.68), V(0.17, 1.80), V(0.10, 1.87), V(0.0, 1.88)]), 18)
			for s: float in [-1.0, 1.0]:
				Masks.horn(p, "n.lac", [W(s * 0.12, 1.80, 0), W(s * 0.34, 1.84, 0), W(s * 0.48, 2.02, 0), W(s * 0.42, 2.28, 0)], 0.050, 0.006)
		_:      # a colander, and nine spoons
			p.lathe_at("n.iron2", Vector2.ZERO, PackedVector2Array([V(0.0, 1.82), V(0.11, 1.80), V(0.18, 1.70), V(0.20, 1.545), V(0.235, 1.545), V(0.235, 1.555), V(0.21, 1.56), V(0.19, 1.72), V(0.12, 1.82), V(0.0, 1.84)]), 20)
			for j in 9:
				var a := lerpf(-1.25, 1.25, j / 8.0)
				var d := W(sin(a), cos(a), 0)
				p.tube("n.iron", PackedVector3Array([W(0, 1.66, 0) + d * 0.17, W(0, 1.66, 0) + d * (0.42 if j != 4 else 0.62)]), 0.008, 6, true)
				p.ball("n.iron", W(0, 1.66, 0) + d * (0.45 if j != 4 else 0.65), 0.034, 8, 1.5)
	return nm


static func _behind(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	for j in 3:
		var x := -5.4 + 5.4 * j
		var at := k.at(W(x, 0, -4.9))
		k.put(_stand(k, j), at)
		k.put(Abbot.robes(k, true), at * Transform3D(Basis.IDENTITY.scaled(W(1.12, 1.0, 0.9)), W(0, 0.44, 0)))
		if j == 0:
			k.put(Abbot.turban(k, true), at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.1), W(0, 0.44, 0) + Abbot.NECK + W(0, 0.10, 0)))
		k.sol_box(x - 0.62, 0.0, -5.25, x + 0.62, 1.8, -4.55)
		# its lamp, in a box with one side: its mark in chalk
		if not k.has_part("footlight"):
			var p := k.part("footlight", 0.0)
			p.bx("n.iron", -0.20, 0.10, -0.24, 0.20, 0.13, 0.16, 0.004)
			for s: float in [-1.0, 1.0]:
				p.bx("n.iron", s * 0.20 - 0.008, 0.13, -0.24, s * 0.20 + 0.008, 0.62, 0.16, 0.002)
				p.bx("n.iron", s * 0.15 - 0.02, 0.0, -0.20, s * 0.15 + 0.02, 0.10, 0.12, 0.002)
			p.bx("n.iron", -0.20, 0.13, -0.24, 0.20, 0.66, -0.225, 0.002)
			for s: float in [-1.0, 1.0]:      # (bright inside, so that nothing of it is lost)
				p.quad("n.gilt2", W(s * 0.1890, 0.135, -0.222), W(s * 0.1890, 0.135, 0.158), W(s * 0.1890, 0.615, 0.158), W(s * 0.1890, 0.615, -0.222), W(-s, 0, 0))
			p.bx("n.iron", -0.22, 0.62, -0.26, 0.22, 0.64, 0.18, 0.004)
			p.bx("n.gilt2", -0.185, 0.14, -0.224, 0.185, 0.612, -0.215, 0.0)
			p.lathe("n.brz", PackedVector2Array([V(0.0, 0.13), V(0.085, 0.13), V(0.09, 0.22), V(0.05, 0.27), V(0.02, 0.29)]), 14)
			k.shadeless("footlight")
		k.put("footlight", k.at(W(x, 0, -6.45)))
		k.put(O.flame(k, 0.13, 0.26), k.at(W(x, 0.28, -6.45)))
		k.sol_box(x - 0.2, 0.0, -6.7, x + 0.2, 0.62, -6.28)
		k.bx("n.white", x - 0.34, 0.001, -6.10, x + 0.34, 0.003, -6.085, 0.0, "b")
		k.bx("n.white", x + 0.33, 0.001, -6.60, x + 0.345, 0.003, -6.10, 0.0, "b")
		z.call("omni", W(x, 0.44, -6.35), Color(1.0, 0.80, 0.56), 0.30, 1.3, {"shadow": false, "fog": 0.0, "spec": 0.20, "att": 1.0, "nogi": true})
		z.call("spot", W(x, 0.50, -6.36), W(x, 2.55, VZ), Color(1.0, 0.86, 0.72), 16.0, 6.4, 44.0, {"shadow": true, "att": 0.35, "fog": 0.05, "spec": 0.05, "edge": 0.55, "bias": 0.02})
	z.call("use", W(0.0, 0.7, -6.0), "Hold a hand before the lamp", func(_c: Dictionary) -> bool:
		host.call("toast", "On the veil", "A black hand, four metres across, closes on the horns of the one in the middle.\n\nFrom the far side of the silk, somebody who had been about to ask for something can be heard to go down a ladder.", 8.0)
		return true, {"kind": "use", "reach": 1.6, "id": "hand", "box": [-0.24, 0.0, -6.72, 0.24, 0.68, -6.26]})
	_trumpets(z, k)
	# the Hand's corner: a bed under a coat, a chest, and a place to sit up in
	k.push(k.at(W(4.0, 0, -7.55)))
	k.sb("n.lac", -1.08, 0.0, -0.58, 1.08, 0.34, 0.58, 0.012, "b")
	k.bx("n.giltb", -1.09, 0.30, -0.59, 1.09, 0.315, 0.59, 0.0, "tb")
	k.bx("c.violet", -1.02, 0.34, -0.52, 1.02, 0.47, 0.52, 0.05, "b")
	k.bx("c.fur", -0.36, 0.45, -0.55, 1.05, 0.52, 0.56, 0.03, "b")
	k.push(k.at(W(-0.76, 0.45, 0)))
	P.cushion(k, 0.44, 0.15, "c.black", "n.gilt")
	k.pop()
	k.put(P.cloak(k, 1, "c.violet"), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5), W(0.95, 0.60, 0.05)))
	k.pop()
	# (over it a small window's worth of nothing: a hanging)
	O.hanging(k, z.get("mats"), "h.violet", 1.9, 2.3, {"p": W(4.0, 3.5, -HALF + 0.02), "mat": {"sway": 0.02}})
	k.put(P.stool(k), k.at(W(6.65, 0, -7.55), 0.5))
	k.put(P.pair(k, 3), k.at(W(6.1, 0.0, -7.2), 0.4))
	k.put(Arms.harness(k), k.at(W(7.45, 0, -7.55), -0.6))
	k.sol_box(7.15, 0.0, -7.85, 7.75, 1.7, -7.25)
	z.call("omni", W(5.9, 1.75, -7.4), Color(1.0, 0.76, 0.48), 1.0, 4.2, {"shadow": true, "fog": 0.15, "spec": 0.5, "att": 1.1})
	k.bx("n.lac", 5.72, 1.32, -HALF, 6.08, 1.35, -HALF + 0.28, 0.006, "n")
	O.light_butter(k, W(5.9, 1.35, -HALF + 0.15), 0.0, 1.3)


## the speaker's place, in the dark between two pools: a stool, a cup, a book on its stand, and three horns whose pipes run away over the floor to the three coats
static func _trumpets(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	k.push(k.at(W(-2.7, 0, -3.95)))
	k.sb("n.tar", -0.62, 0.0, -0.14, 0.62, 0.62, 0.14, 0.010, "b")
	for q: Array in [[-0.40, 0.24, 1.00], [0.0, 0.17, 0.92], [0.40, 0.12, 0.84]]:      # their mouthpieces, side by side, looking at the stool
		var x: float = q[0]
		var y: float = q[2]
		k.tube("n.brz", Kit.bend(PackedVector3Array([W(x, 0.62, -0.02), W(x, y - 0.10, -0.02), W(x, y, 0.06), W(x, y, 0.14)]), 0.06, 5), 0.022, 10)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(x, y, 0.13)))
		k.lathe("n.gilt", PackedVector2Array([V(0.022, 0.0), V(0.030, 0.02), V(0.030 + 0.12 * float(q[1]), 0.05), V(0.050 + 0.16 * float(q[1]), 0.075), V(0.044 + 0.16 * float(q[1]), 0.080), V(0.018, 0.02)]), 18)
		k.pop()
	k.pop()
	var ends: Array = [[-3.10, -5.4], [-2.70, 0.0], [-2.30, 5.4]]
	for j in 3:
		var x0: float = ends[j][0]
		var x1: float = ends[j][1]
		var zz := -4.12 - 0.10 * j
		k.tube("n.brz", Kit.bend(PackedVector3Array([W(x0, 0.30, -4.02), W(x0, 0.045, zz), W(x1 + (0.55 if j == 0 else -0.55), 0.045, zz), W(x1 + (0.55 if j == 0 else -0.55), 0.045, -3.35), W(x1 + (0.55 if j == 0 else -0.55), 0.34, -3.10)]), 0.10, 6), 0.030, 10)
		k.push(Transform3D(Basis(Vector3.RIGHT, 1.15), W(x1 + (0.55 if j == 0 else -0.55), 0.32, -3.12)))      # the bell, at the hem of the veil
		k.lathe("n.brz", PackedVector2Array([V(0.030, 0.0), V(0.045, 0.10), V(0.09, 0.20), V(0.19 - 0.03 * j, 0.28), V(0.18 - 0.03 * j, 0.285), V(0.08, 0.20), V(0.028, 0.02)]), 22)
		k.pop()
	k.put(P.stool(k), k.at(W(-2.7, 0, -3.28), 0.12))
	k.sol_cyl(W(-3.34, 0.0, -3.82), 0.17, 0.95)      # (the book on its stand)
	k.push(k.at(W(-2.7, 0.43, -3.28)))
	P.cushion(k, 0.34, 0.06, "c.violet", "n.gilt")
	k.pop()
	k.sb("n.tar", -2.46, 0.0, -3.70, -2.06, 0.50, -3.36, 0.010, "b")
	# the book
	k.push(k.at(W(-3.34, 0, -3.82), 0.55))
	k.tube("n.lac", PackedVector3Array([W(0, 0.0, 0), W(0, 0.70, 0)]), 0.022, 8)
	k.lathe("n.lac", PackedVector2Array([V(0.16, 0.0), V(0.16, 0.025), V(0.03, 0.06)]), 16)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), W(0, 0.74, 0)))
	k.bx("n.lac", -0.24, -0.02, -0.17, 0.24, 0.0, 0.17, 0.004)
	var m: RefCounted = z.get("mats")
	R.open_book(k, 0.42, 0.29, BnMats.page(m, "prompt_l", V(0.21, 0.29), 13, 41, {}), BnMats.page(m, "prompt_r", V(0.21, 0.29), 11, 42, {}))
	k.pop()
	k.pop()
	z.call("omni", W(-3.05, 1.55, -3.55), Color(1.0, 0.78, 0.52), 1.05, 3.6, {"fog": 0.0, "spec": 0.12, "att": 0.9})
	z.call("use", W(-3.10, 1.02, -3.80), "Speak into the long one", func(_c: Dictionary) -> bool:
		host.call("sound", "horn", z.transform * W(-5.4, 1.0, VZ), 1.0)
		if bool(host.call("has", "voice.long")):
			host.call("toast", "Out there", "A voice like a landslide says that it would like some more.\n\nThere is no more. They have run out of cups.", 7.0)
			return true
		host.call("set_flag", "voice.long")
		host.call("give", "tea", 1)
		host.call("toast", "Out there", "On the other side of the veil a voice like a landslide asks for tea.\n\nThere is the sound of somebody running. The tea that comes is very good tea.", 9.0)
		return true, {"kind": "use", "reach": 1.6, "box": [-3.24, 0.80, -4.0, -2.96, 1.12, -3.68]})


# ------------------------------------------------------------------ up, into the white
static func _stair(z: Node3D, k: Kit) -> void:
	var r := 7.5 / 46.0
	var white := func(w: float, run: float, n: int) -> void:
		for j in n:
			k.quad("n.white", W(-w, r * j + 0.02, -run * j + 0.004), W(w, r * j + 0.02, -run * j + 0.004), W(w, r * (j + 1) - 0.035, -run * j + 0.004), W(-w, r * (j + 1) - 0.035, -run * j + 0.004), Vector3.BACK)
	# five steps along the west wall and a corner: the long flight has the whole of the north wall, and its foot would stand in the west one
	var y0 := r * 5
	k.push(k.at(W(-7.6, 0, -5.75)))
	k.stair("n.lac", 0.0, 0.0, 0.0, 1.2, r, 0.25, 5)
	white.call(0.50, 0.25, 5)
	k.pop()
	k.sb("n.lac", -8.2, 0.0, -8.2, -7.0, y0, -7.0, 0.0, "btwnse")
	k.flat("f.boardk", rect(-8.2, -8.2, -7.0, -7.0), y0 + 0.002)
	k.quad("n.lac", W(-7.0, 0, -7.0), W(-7.0, 0, -5.75), W(-7.0, 0.02, -5.75), W(-7.0, 0.02, -7.0), Vector3.RIGHT)
	var x1 := -0.91
	var t := (x1 + 7.0) / 24.0
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(-7.0, y0, -7.6)))
	k.stair("n.lac", 0.0, 0.0, 0.0, 1.2, r, t, 24)
	white.call(0.50, t, 24)
	k.pop()
	k.sb("n.lac", -7.0, 0.0, -8.2, x1, y0, -7.0, 0.0, "btwn")
	var y := r * 29
	k.sb("n.lac", x1, y - 0.22, -8.2, 0.9, y, -7.0, 0.008, "t")
	k.flat("f.boardk", rect(x1, -8.2, 0.9, -7.0), y + 0.002)
	k.push(Transform3D(Basis(Vector3.UP, PI), W(0, y, -7.0)))
	k.stair("n.lac", 0.0, 0.0, 0.0, 1.8, r, 0.241, 17, {"open": true})      # (it has an underside: one stands below it, looking up)
	white.call(0.78, 0.241, 17)
	k.pop()
	# what carries it: strings, two posts under the landing
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, -atan2(r * 17, 0.241 * 17)), W(s * 0.86, y - 0.24, -7.05)))
		k.bx("n.beam", -0.05, -0.12, 0.0, 0.05, 0.14, sqrt(pow(r * 17, 2.0) + pow(0.241 * 17, 2.0)) - 0.06, 0.008)
		k.pop()
		k.sb("n.beam", s * 0.82 - 0.08, 0.0, -7.14, s * 0.82 + 0.08, y - 0.22, -6.98, 0.012, "tb")
	var up := atan2(r, t)
	k.push(Transform3D(Basis(Vector3.BACK, up), W(-7.0, y0 - 0.06, -7.0)))
	k.bx("n.beam", 0.02, -0.10, -0.03, (x1 + 7.0) / cos(up) - 0.04, 0.10, 0.028, 0.008)
	k.bx("n.giltb", 0.02, 0.055, 0.0, (x1 + 7.0) / cos(up) - 0.04, 0.070, 0.032, 0.0, "n")
	k.pop()
	# and under it, as under any stair in a house that has things to put away, cupboards: a door to every three steps
	for j in 7:
		var a := -7.0 + t * 3.0 * j + 0.05
		var b := a + t * 3.0 - 0.05
		var top := y0 + r / t * (a + 7.0) - 0.24
		var cuts: Array = [0.09, top] if top < 1.7 else [0.09, 1.02, top] if top < 2.6 else [0.09, 1.02, 1.95, top]
		for i in cuts.size() - 1:
			var lo: float = cuts[i] + 0.012
			var hi: float = cuts[i + 1] - 0.012
			k.bx("n.beam", a, lo, -7.01, b, hi, -6.984, 0.006, "n")
			for e: Array in [[a + 0.035, lo + 0.035, b - 0.035, lo + 0.043], [a + 0.035, hi - 0.043, b - 0.035, hi - 0.035], [a + 0.035, lo + 0.035, a + 0.043, hi - 0.035], [b - 0.043, lo + 0.035, b - 0.035, hi - 0.035]]:
				k.bx("n.giltb", e[0], e[1], -6.99, e[2], e[3], -6.981, 0.0, "n")
			var at := W(b - 0.10 if (i + j) % 2 == 0 else a + 0.10, (lo + hi) * 0.5, -6.984)
			k.lathe_z("n.iron2", at, 0.028, 0.008, 12)
			var ring := PackedVector3Array()
			for c in 13:
				ring.append(at + W(0.024 * sin(TAU * c / 12.0), -0.022 - 0.024 * cos(TAU * c / 12.0), 0.014))
			k.tube("n.iron2", ring, 0.0032, 5)
	O.slope(k, W(-6.96, r * 0.5, -5.70), W(-6.96, y0 + r * 0.4, -6.96), {"bay": 1.35, "h": 0.98, "no_last": true})
	O.slope(k, W(-6.96, y0 + r * 0.4, -6.96), W(-0.98, y, -6.96), {"bay": 1.35, "h": 0.98})
	for s: float in [-1.0, 1.0]:
		O.slope(k, W(s * 0.93, y, -6.95), W(s * 0.93, 7.5 - r, -3.05), {"bay": 1.3, "h": 0.94, "no_first": s < 0.0, "no_last": true})
	O.rail(k, V(0.93, -8.15), V(0.93, -6.95), y, {"bay": 1.2, "no_first": true, "no_last": true})


# ------------------------------------------------------------------ light: two fires, and what comes through the silk
static func _light(z: Node3D) -> void:
	for s: float in [-1.0, 1.0]:
		z.call("omni", W(s * 2.55, 1.42, -0.55), FIRE, 4.6, 11.0, {"shadow": true, "cube": true, "att": 1.05, "fog": 0.30, "spec": 0.02})
	# white, from the room above, on the stair
	z.call("area", W(0, 6.85, -5.2), Vector3.DOWN, 1.7, 4.4, Color(1.0, 0.98, 0.94), 0.55, 7.0, {"spec": 0.0, "fog": 0.2})
	# the white room above, coming down its own stair: the way on is the one thing back here that is lit from the top
	z.call("spot", W(0.55, 7.25, -6.0), W(-4.6, 2.5, -7.55), Color(1.0, 0.98, 0.95), 8.0, 13.0, 33.0, {"shadow": true, "att": 0.4, "fog": 0.5, "spec": 0.15, "edge": 0.5, "bias": 0.02, "name": "FromAbove"})
	z.call("omni", W(-7.4, 2.7, -5.6), Color(1.0, 0.97, 0.92), 0.85, 4.2, {"fog": 0.1, "spec": 0.05, "att": 0.9})
	# the bait: the gilt door has a lamp of its own, and there is light behind it
	z.call("spot", W(5.5, 5.0, DOOR + 2.1), W(HALF, 1.65, DOOR), Color(1.0, 0.83, 0.58), 5.4, 6.4, 33.0, {"shadow": true, "att": 0.5, "fog": 0.15, "spec": 0.0, "edge": 0.6})
	z.call("omni", W(HALF + 1.7, 2.3, DOOR), Color(0.82, 0.90, 1.0), 1.5, 3.2, {"fog": 0.3, "spec": 0.2, "att": 0.9})
	# from below, what little light the sleepers have
	z.call("lights_too", z.call("omni", W(5.6, -0.8, 6.2), Color(0.45, 0.60, 1.0), 0.7, 2.4, {"fog": 0.2, "spec": 0.1, "att": 1.0}), ["s6"])      # (the shaft it hangs in is the sleepers')
	z.call("bounce", W(0.2, 3.15, 0.05), W(17.2, 8.6, 17.2), {"energy": 1.0})
	z.call("probe", W(0, 3.45, 0), W(16.8, 7.3, 16.8), {"off": W(0, -1.4, 2.2)})
	var k: Kit = z.get("k")
	Way.build(z, k, 7, func(q: Kit, side: int) -> void:
		q.bx("n.lac" if side == 0 else "n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")
		if side == 0:
			q.bx("n.giltb", -0.40, 0.30, 0.0, 0.40, 1.98, 0.006, 0.0, "n")
			q.bx("l.violet", -0.384, 0.316, 0.0, 0.384, 1.964, 0.010, 0.0, "n"), {"prompt": "Push the violet panel", "name": "A panel that gives", "sub": "It has no dado. All the others have", "peep": [
				{"u": 7.0, "eye": W(-3.5, 3.72, 7.9), "at": W(0.4, 1.0, 0.0), "title": "Behind the iron face", "text": "Nine cushions, two fires, and whoever is kneeling, seen from over his left shoulder.\n\nThere is a slate on a nail here, with a number on it. It is what they think he will pay."}],
			"dress": [["cloaks", 1.9, 1.0], ["brooms", 13.6, 1.0]]})
	# the face whose eyes those are
	k.push(k.at(W(-3.5, 3.70, HALF - 0.02), PI))
	k.put(Masks.mask(k, z.get("mats"), "unblinking", 0.21, {"iron": true}), Transform3D.IDENTITY)
	k.pop()
