extends RefCounted
## S6, BLUE: THE SLEEPERS (PLAN.md, sections 4 and 5). An empty room with a black floor one could see oneself in, and the moon in four long bars across it. There is
## nobody here. Then one looks up: the twelve who are feared from Kirstabal to the sea hang in nets under the ceiling, wound in black, with an arm or a foot over the edge;
## and from every great toe a black thread goes straight down, taut, through a hole in the floor (what holds the other end: bn_z_deep.gd).
## The middle of the floor sings. A blue carpet leads the polite across it to the Sleeper's face (T9); whoever lives here goes round by the wall, where the boards are bare.
## Axes: the tower's (north is -z), y 0 is this storey's floor. One comes up in the north-east corner, goes round with the left hand to the middle, and out by a ladder
## through the ceiling in the south-east: past the twelfth man's face.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Arms := preload("res://black_ninth/bn_arms.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const People := preload("res://black_ninth/bn_people.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Ancient := preload("res://black_ninth/bn_ancient.gd")

const HALF := 8.7
const H := 5.2                          # the ceiling between its beams (they come down to LOW)
const LOW := 4.82
const TOP := 6.5                        # the floor above
const HOLE := [6.8, -6.16, 8.4, -1.2]   # where the stair comes up: x0, z0, x1, z1
const HATCH := [5.0, 5.6, 6.2, 6.8]     # ... and where the ladder goes out (bn_z_s7.gd)
const SLITS := [-5.4, -1.8, 1.8, 5.4]
const SW := 0.34
const SY := 0.90                        # a slit's sill, its height, how much higher it is outside
const SH := 3.0
const SLOPE := 1.13
const FACE := 11.8                      # the tower's own north face
const ED := 7.45                        # the singing floor's edge
const NET := 4.80                       # the hooks they hang from
const MAN := 3.62
const NICHE := [2.50, 3.30]
const TOE := Vector3(-0.0288, -0.558, 0.1135)      # of the figure `shank`
const CORD := Vector3(-8.50, 1.55, 7.70)
const FOOTZ := 7.11                     # the ladder's foot
const TILT := 0.16
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.78, 0.52)
const MOON := Color(0.55, 0.70, 1.0)

const SPOTS := [
	["walk", Vector3(7.7, 0, -7.7), PI * 0.7], ["walk", Vector3(3.6, 0, -8.0), PI * 0.5], ["walk", Vector3(-3.6, 0, -8.0), PI * 0.5], ["walk", Vector3(-8.0, 0, -8.0), PI], ["walk", Vector3(-8.0, 0, -3.0), PI],
	["walk", Vector3(-8.0, 0, 3.0), PI], ["walk", Vector3(-8.0, 0, 8.0), -PI * 0.5], ["walk", Vector3(-3.0, 0, 8.0), -PI * 0.5], ["pray", Vector3(0, 0, 7.95), PI], ["walk", Vector3(3.4, 0, 8.0), -PI * 0.5],
	["walk", Vector3(5.6, 0, 7.7), 0.0], ["stand", Vector3(-8.0, 0, 0.0), -PI * 0.5],
]

## the twelve: [x and z of his toe, which way his head is (-1 south, 1 north, 0: along x), which side his foot is over, the figure, an arm as well]
const MEN := [
	[5.4, -5.10, -1, 1, 0, true], [1.8, -4.70, -1, -1, 1, false], [-1.8, -5.20, -1, 1, 1, true], [-5.4, -4.60, -1, -1, 0, false],
	[-5.4, 0.10, -1, 1, 1, false], [-1.8, -0.40, -1, -1, 0, true], [1.8, 0.20, -1, 1, 0, false], [5.4, -0.25, -1, -1, 1, true],
	[-5.4, 4.60, -1, 1, 0, true], [-1.8, 4.20, -1, -1, 1, false], [1.8, 4.75, -1, 1, 1, true], [6.55, 5.12, 0, -1, 0, true],
]

## what each keeps by the wall: [where, yaw, the thing]
const PLACES := [
	[3.60, -8.7, 0.0, "shoe"], [0.0, -8.7, 0.0, "string"], [-3.60, -8.7, 0.0, "ticket"],
	[-8.7, -5.35, 0.5, "orange"], [-8.7, -3.05, 0.5, "tooth"], [-8.7, -0.75, 0.5, "camel"], [-8.7, 1.55, 0.5, "spoon"], [-8.7, 3.85, 0.5, "key"], [-8.7, 6.15, 0.5, "letter"],
	[-5.10, 8.7, 1.0, "stone"], [-2.75, 8.7, 1.0, "bell"], [2.75, 8.7, 1.0, "nothing"],
]

const NOTES := [
	{"kind": "look", "id": "floor6", "name": "The floor", "say": "Look at the floor", "sub": "Black, and as smooth as water", "p": Vector3(6.35, 0.6, -7.75), "toward": Vector3(5.2, 0.0, -6.6), "reach": 2.0, "view": true, "box": [-7.45, 0.0, -7.45, 6.2, 0.04, 7.45],
		"text": "It was laid by a man who used to make dulcimers. There are six hundred boards in it, and no two of them say the same.\n\nWe go round by the wall."},
	{"kind": "look", "id": "runner6", "name": "A blue carpet", "say": "Look at the carpet", "sub": "It goes straight across, and there is a lamp to either side", "p": Vector3(0.0, 0.7, -8.0), "toward": Vector3(0.0, 0.0, -6.6), "reach": 1.9, "view": true, "box": [-0.66, 0.03, -7.40, 0.66, 0.07, 7.30],
		"text": "It is put down for guests.\n\nIt belonged to the governor of Theodiga, who had come up to see whether what one hears about the floor is true."},
	{"kind": "look", "id": "nets6", "name": "Under the ceiling", "say": "Look up", "sub": "There is somebody", "p": Vector3(-8.0, 1.7, -1.9), "toward": Vector3(-5.4, 3.5, -0.4), "reach": 1.9, "view": true, "one": true, "box": [-7.0, 2.6, -6.6, 7.2, 4.2, 6.4], "at": [Vector3(-8.0, 1.7, -1.9), Vector3(6.2, 1.7, -7.9)], "till": ["guest.gone", "nets.empty"],
		"text": "Twelve men. They come home by the ropes, and fold away the black, and climb up there in the wool that they came in, years ago; and nobody sees them again until they are wanted.\n\nOne ought to hear breathing. One does, after a time: all of it together, as if there were only one of them."},
	{"kind": "look", "id": "nets6c", "name": "Under the ceiling", "say": "Look up", "sub": "There ought to be more of them", "p": Vector3(-8.0, 1.7, -1.9), "toward": Vector3(-5.4, 3.5, -0.4), "reach": 1.9, "view": true, "one": true, "box": [-7.0, 2.6, -6.6, 7.2, 4.2, 6.4], "at": [Vector3(-8.0, 1.7, -1.9), Vector3(6.2, 1.7, -7.9)], "till": "guest.gone", "after": "nets.empty",
		"text": "Twelve nets, and in most of them a blanket. They have been left as one leaves a bed that one means to come back to before it is cold. Each has tied his thread to his net, so that it is as taut as ever, and nothing down there need know. Each has put out his own light.\n\nOn such nights I look up first, and then, quite slowly, round."},
	{"kind": "look", "id": "nets6b", "name": "Under the ceiling", "say": "Look up", "sub": "Somebody turns over", "p": Vector3(-8.0, 1.7, -1.9), "toward": Vector3(-5.4, 3.5, -0.4), "reach": 1.9, "view": true, "after": "guest.gone", "box": [-7.0, 2.6, -6.6, 7.2, 4.2, 6.4],
		"text": "They are breathing each for himself. The third has thrown off his blanket. The ninth has said a name, twice, and it was a woman's.\n\nI have been eleven years in this house, and never knew that one of them snored."},
	{"kind": "look", "id": "thread6", "name": "A black thread", "say": "Look at the thread", "sub": "It goes from his toe through the floor", "p": Vector3(-7.85, 1.5, 0.10), "toward": Vector3(-5.4, 1.4, 0.10), "reach": 2.4, "first": 0.3, "view": true, "till": "guest.gone", "box": [-5.45, 0.03, 0.05, -5.35, 2.9, 0.15],
		"text": "There is one on every great toe in the house. When I came I was told that it was for waking us.\n\nIt is always taut. It has never once been pulled from this end."},
	{"kind": "look", "id": "thread6b", "name": "A black thread", "say": "Look at the thread", "sub": "It hangs", "p": Vector3(-7.85, 1.5, 0.10), "toward": Vector3(-5.4, 1.4, 0.10), "reach": 2.9, "view": true, "after": "guest.gone", "box": [-5.6, 0.03, -0.10, -5.2, 2.9, 0.3],
		"text": "It has come up through the floor by itself, all of it, and there is nothing at the end."},
	{"kind": "look", "id": "hole6", "name": "A hole with a brass ring", "say": "Look at the ring in the floor", "sub": "As wide as a thumb", "p": Vector3(1.8, 0.5, -8.0), "toward": Vector3(1.8, 0.0, -4.70), "reach": 3.4, "view": true, "box": [1.70, 0.0, -4.80, 1.90, 0.06, -4.60],
		"text": "Twelve in this room; sixty-four in the Comb; and one beside my own bed.\n\nIf one lays one's ear to it one hears nothing. It is a very particular nothing, and it stops when one breathes in."},
	{"kind": "look", "id": "moon6", "name": "Four slits", "say": "Look at the slits in the wall", "sub": "Three metres deep", "p": Vector3(-3.6, 1.7, -7.95), "toward": Vector3(-1.8, 2.4, -8.7), "reach": 2.4, "view": true, "box": [-1.98, 0.9, -8.8, -1.62, 3.9, -8.6],
		"text": "By where it lies on the floor they know the hour without opening their eyes.\n\nWhen there is no moon there is no hour, and they get up when they like."},
	{"kind": "look", "id": "sleeper6", "name": "The Sleeper", "say": "Look at the face", "sub": "One of the eight. Its eyes are shut", "p": Vector3(0.0, 1.8, 7.85), "toward": Vector3(0.0, 2.1, 9.4), "reach": 2.2, "view": true, "box": [-1.0, 1.0, 8.75, 1.0, 3.2, 9.7],
		"text": "The Azure Dream teach that whoever sleeps well has somewhere to be.\n\nNobody in this house dreams. I have asked all of them. They say that it is restful, and look at one as if one had asked about a brother."},
	{"kind": "read", "id": "roster6", "name": "The sleepers' list", "say": "Read the list", "sub": "By the head of the stair. It is quite short", "p": Vector3(7.60, 1.5, -8.2), "toward": Vector3(7.60, 1.45, -8.7), "reach": 1.5, "box": [7.38, 1.18, -8.72, 7.82, 1.76, -8.64], "title": "The sleepers' list", "hand": true, "pages": [
		"*Talks:* nobody.\n\n*Walks:* the fourth. Let him. He goes to the window and looks out, and comes back, and does not know it.\n\n*Snores:* two. They have been sent down to hum.\n\n*Laughs:* it has not happened.",
		"*To be woken for:* fire; the bell, if it is rung nine times; the old man, if he asks.\n\n*Not to be woken for:* anything else.\n\n*How to wake them:* walk across the middle."], "note": "I read it to them once, when I was new, to see whether one of them would object. They breathed."},
	{"kind": "look", "id": "twelfth6", "name": "The twelfth", "say": "Look at the man by the ladder", "sub": "He has kept his face on", "p": Vector3(5.6, 1.7, 7.9), "toward": Vector3(5.95, 3.5, 5.5), "reach": 2.6, "view": true, "box": [5.2, 3.1, 5.1, 7.6, 3.9, 5.9],
		"text": "He always does. The others say that he has forgotten that there is anything under it.\n\nHe is thought to be the best of them. He has been to Erewhon and back, and was in the Sultan's own box, and saw the play."},
	{"kind": "look", "id": "place.shoe", "name": "A child's shoe", "say": "Look at the shelf", "sub": "The left one", "p": Vector3(3.6, 1.45, -8.1), "toward": Vector3(3.6, 1.18, -8.62), "reach": 1.3, "box": [3.38, 1.10, -8.68, 3.82, 1.30, -8.48],
		"text": "He bought it in the market at Gihon. He does not say who has the right."},
	{"kind": "look", "id": "place.string", "name": "A string off a dulcimer", "say": "Look at the shelf", "sub": "Rolled up, and tied", "p": Vector3(0.0, 1.45, -8.1), "toward": Vector3(0.0, 1.18, -8.62), "reach": 1.3, "box": [-0.22, 1.10, -8.68, 0.22, 1.30, -8.48],
		"text": "He was a musician. He says that it was the string's fault."},
	{"kind": "look", "id": "place.ticket", "name": "A ticket", "say": "Look at the shelf", "sub": "The theatre at Erewhon, the third row", "p": Vector3(-3.6, 1.45, -8.1), "toward": Vector3(-3.6, 1.18, -8.62), "reach": 1.3, "box": [-3.82, 1.10, -8.68, -3.38, 1.30, -8.48],
		"text": "For a night nine years ago. He was called away in the second act. He would like to know how it ends, and none of us has had the heart."},
	{"kind": "look", "id": "place.orange", "name": "An orange", "say": "Look at the shelf", "sub": "Dry, with cloves in it", "p": Vector3(-8.1, 1.45, -5.35), "toward": Vector3(-8.62, 1.18, -5.35), "reach": 1.3, "box": [-8.68, 1.10, -5.57, -8.48, 1.30, -5.13],
		"text": "He was going through somebody's house at night, by the roof, and an old woman opened a window and gave it to him. She said that he looked thin."},
	{"kind": "look", "id": "place.tooth", "name": "A tooth", "say": "Look at the shelf", "sub": "His own", "p": Vector3(-8.1, 1.45, -3.05), "toward": Vector3(-8.62, 1.18, -3.05), "reach": 1.3, "box": [-8.68, 1.10, -3.27, -8.48, 1.30, -2.83],
		"text": "It came out in the middle of something, and he went back for it."},
	{"kind": "look", "id": "place.camel", "name": "A camel on wheels", "say": "Look at the shelf", "sub": "One wheel is new", "p": Vector3(-8.1, 1.45, -0.75), "toward": Vector3(-8.62, 1.18, -0.75), "reach": 1.3, "box": [-8.68, 1.10, -0.97, -8.48, 1.36, -0.53],
		"text": "He found it in an empty house at Strongwall, and looked for the child for two days. Then he mended the wheel."},
	{"kind": "look", "id": "place.spoon", "name": "A spoon", "say": "Look at the shelf", "sub": "Wood", "p": Vector3(-8.1, 1.45, 1.55), "toward": Vector3(-8.62, 1.18, 1.55), "reach": 1.3, "box": [-8.68, 1.10, 1.33, -8.48, 1.30, 1.77],
		"text": "Everybody has a spoon here. This one is his mother's. He eats with the other."},
	{"kind": "look", "id": "place.key", "name": "A key", "say": "Look at the shelf", "sub": "It has been oiled", "p": Vector3(-8.1, 1.45, 3.85), "toward": Vector3(-8.62, 1.18, 3.85), "reach": 1.3, "box": [-8.68, 1.10, 3.63, -8.48, 1.30, 4.07],
		"text": "To the front door of a house that has been burnt down. He knows. He was there."},
	{"kind": "look", "id": "place.letter", "name": "A letter", "say": "Look at the shelf", "sub": "It has not been opened", "p": Vector3(-8.1, 1.45, 6.15), "toward": Vector3(-8.62, 1.18, 6.15), "reach": 1.3, "box": [-8.68, 1.10, 5.93, -8.48, 1.30, 6.37],
		"text": "He knows the hand. He says that as long as it is shut there are two things that it may say."},
	{"kind": "look", "id": "place.stone", "name": "A stone", "say": "Look at the shelf", "sub": "Grey, and quite round", "p": Vector3(-5.10, 1.45, 8.1), "toward": Vector3(-5.10, 1.18, 8.62), "reach": 1.3, "box": [-5.32, 1.10, 8.48, -4.88, 1.30, 8.68],
		"text": "Out of the brook behind the house where he was born. There are a great many there, he says, and nobody will have missed it. He asked me to enter it all the same."},
	{"kind": "look", "id": "place.bell", "name": "A bell without a tongue", "say": "Look at the shelf", "sub": "Off a goat", "p": Vector3(-2.75, 1.45, 8.1), "toward": Vector3(-2.75, 1.18, 8.62), "reach": 1.3, "box": [-2.97, 1.10, 8.48, -2.53, 1.30, 8.68],
		"text": "He had the goat for six years. It came along on one or two occasions, which is why there is no tongue."},
	{"kind": "look", "id": "place.nothing", "name": "The twelfth man's shelf", "say": "Look at the shelf", "sub": "There is nothing on it", "p": Vector3(2.75, 1.45, 8.1), "toward": Vector3(2.75, 1.18, 8.62), "reach": 1.3, "box": [1.90, 1.00, 8.30, 3.60, 1.32, 8.76],
		"text": "I asked him what I should put down. He thought about it for some time, and said that he had forgotten what it was."},
]

const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"climb the ladder": ["Ladder6"],
}

const HINTS := {
	"Put on the felt soles": {"name": "A rack of felt soles", "sub": "Twelve pairs, and one that is smaller"},
	"Take hold of the thread": {"name": "A black thread", "sub": "As thin as a hair, and it does not give", "view": true},
	"Let go of the cord": {"name": "A cord with a black ball", "sub": "It goes up, and along under the beams"},
	"Climb the ladder": {"name": "A ladder", "sub": "Through the ceiling. There is a man asleep beside it"},
}

const LIES := [
	["quill", -5.320, 0.030, -4.520, 40.0, "It stands in the floor beside the hole. It has come up from below", 1],
	["candle", 0.860, 0.540, 8.800, 0.0, "", 1],
	["sleep", -0.860, 0.540, 8.800, 0.0, "Given to the Sleeper. It has been opened, and smelt at, and shut", 1],
	["scarf", 7.720, 0.605, -8.500, 15.0, "Silk, and as thin as smoke", 1],
]

const HOLDS := [
	{"is": "case", "id": "s6.kit", "p": Vector3(8.42, 0.0, 2.2), "yaw": -90.0, "w": 1.30, "d": 0.42, "h": 1.02, "n": 4, "name": "What they go out with", "sub": "Four drawers. Everything in them is wrapped in cloth", "says": "*Whatever rattles is left at home.*",
		"in": [{"name": "For walls", "sub": "Three hooks, and a coil as thin as string", "with": ["hook"]}, {"name": "For dogs", "sub": "Dumplings. They have been here since Manḍē", "with": [["dumpling", 2]]}, {"name": "For whoever comes after", "sub": "In a bag with sand", "with": [["caltrop", 4], "smoke"]},
			{"name": "For themselves", "sub": "Twelve small bottles, one to a man. All of them are full", "with": ["bane"]}]},
]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func materials(m: RefCounted) -> void:
	People.materials(m)
	BnMats.variant(m, "f.boardk", "f.sing", {"slab": Vector2(0.30, 4.4), "tint": "2a3342", "rough_mul": 0.30, "rough_add": 0.03, "vary": 0.22, "joint": 0.008})
	BnMats.variant(m, "f.board", "f.worn6", {"tint": "8c7a68", "gain": 0.9, "rough_mul": 0.95})
	BnMats.variant(m, "c.blue", "c.quilt6", {"tile": 0.55, "tint": "2b4f9a", "gain": 1.35, "rough_add": 0.18, "spec": 0.10})
	BnMats.variant(m, "c.rug", "c.rug6", {"tint": "3e62b4", "sat": 0.25, "gain": 1.25, "tile": 1.24})
	m.call("add", "p.field6", BnMats.paper(m, Vector3(0.05, 0.17, 1.0), 0.17, Vector3(0.012, 0.030, 0.10), {}))
	m.call("add", "g.sky6", {"s": "sn_glow", "glow": Vector3(0.10, 0.17, 0.42), "energy": 0.55, "rim": 0.0, "gi": Color(0.2, 0.3, 0.6), "emit": Color.BLACK, "e": 0.0, "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(7.75, 0.1, -7.45), 128.0])
	_shell(k)
	_slits(z, k)
	_order(k)
	_ceiling(k)
	_middle(k)
	_places(z, k)
	_shrine(z, k)
	_head(z, k)
	_nets(z, k)
	_ladder(z, k)
	_panel(z, k)
	_sing(z)
	_light(z, k)


# ------------------------------------------------------------------ the room
static func _shell(k: Kit) -> void:
	for q: PackedVector2Array in [rect(-HALF - 0.05, -HALF - 0.05, HOLE[0], HALF + 0.05), rect(HOLE[2], -HALF - 0.05, HALF + 0.05, HALF + 0.05), rect(HOLE[0], -HALF - 0.05, HOLE[2], HOLE[1]), rect(HOLE[0], HOLE[3], HOLE[2], HALF + 0.05)]:
		k.flat("f.worn6", q, 0.0)
		k.sol_floor(q, 0.0, 0.45)
	for q: Array in [[HOLE[0], HOLE[3] + 0.003, HOLE[2], HOLE[3] + 0.003, W(0, 0, -1)], [HOLE[0] - 0.003, HOLE[1], HOLE[0] - 0.003, HOLE[3], W(1, 0, 0)]]:      # (its fourth side is the lacquered block below)
		k.quad("n.tar", W(q[0], -0.62, q[1]), W(q[2], -0.62, q[3]), W(q[2], 0.0, q[3]), W(q[0], 0.0, q[1]), q[4])
	# a kerb and a rail round the well: on its west and south sides, and the wall is the east one
	k.bx("n.lac", HOLE[0] - 0.08, 0.0, HOLE[1], HOLE[0], 0.07, HOLE[3] + 0.08, 0.008, "b")
	k.bx("n.lac", HOLE[0] - 0.08, 0.0, HOLE[3], HOLE[2] + 0.02, 0.07, HOLE[3] + 0.08, 0.008, "b")
	O.rail(k, V(HOLE[0] - 0.04, HOLE[1] + 0.05), V(HOLE[0] - 0.04, HOLE[3] + 0.04), 0.0, {"bay": 1.6})
	O.rail(k, V(HOLE[0] - 0.04, HOLE[3] + 0.04), V(HOLE[2] + 0.22, HOLE[3] + 0.04), 0.0, {"bay": 1.8, "no_first": true})
	k.sb("n.lac", HOLE[2] + 0.003, -0.62, HOLE[1], HALF, 0.07, HOLE[3], 0.008, "bes")
	var o := {"at": V(0, 0), "revkey": "n.lac"}
	var ops: Array = []
	for x: float in SLITS:
		ops.append({"s": x + HALF, "w": SW, "h": SH, "y": SY, "nosill": true, "shut": true})
	k.wall("n.wash", V(-HALF, -HALF), V(HALF, -HALF), 0.12, 0.0, H + 0.1, ops, {"at": V(0, 0), "revkey": "n.lac", "solid": false})
	k.sol_box(-HALF - 0.4, 0.0, -HALF - 0.5, HALF + 0.4, H, -HALF)
	k.wall("n.wash", V(-HALF, -HALF), V(-HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": float(Way.door(6)["c"]) + HALF, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	k.wall("n.wash", V(-HALF, HALF), V(HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": HALF, "w": NICHE[0], "h": NICHE[1], "shut": true, "nosill": true}], o)
	k.wall("n.wash", V(HALF, -HALF), V(HALF, HALF), 0.5, 0.0, H + 0.1, [], o)


## four slits through three metres of wall, that climb as they go out: only a high moon gets in
static func _slits(z: Node3D, k: Kit) -> void:
	var a := -HALF - 0.122      # (where the lining of the opening ends)
	var b := -FACE
	for x: float in SLITS:
		var hw := SW * 0.5
		var u: float = SLOPE * (-a - HALF) / (FACE - HALF)
		for s: float in [-1.0, 1.0]:
			k.quad("n.lime", W(x + s * hw, SY + u, a), W(x + s * hw, SY + SLOPE, b), W(x + s * hw, SY + SH + SLOPE, b), W(x + s * hw, SY + SH + u, a), W(-s, 0, 0))
		k.quad("n.lime", W(x - hw, SY + u, a), W(x + hw, SY + u, a), W(x + hw, SY + SLOPE, b), W(x - hw, SY + SLOPE, b), Vector3.UP)
		k.quad("n.lime", W(x - hw, SY + SH + u, a), W(x + hw, SY + SH + u, a), W(x + hw, SY + SH + SLOPE, b), W(x - hw, SY + SH + SLOPE, b), Vector3.DOWN)
		k.bx("n.lac", x - hw, SY - 0.001, -HALF - 0.11, x + hw, SY + u + 0.02, -HALF + 0.01, 0.0, "bew")
		k.quad("g.sky6", W(x - hw - 0.02, SY + SLOPE - 0.02, b + 0.01), W(x + hw + 0.02, SY + SLOPE - 0.02, b + 0.01), W(x + hw + 0.02, SY + SH + SLOPE + 0.02, b + 0.01), W(x - hw - 0.02, SY + SH + SLOPE + 0.02, b + 0.01), Vector3.BACK)
		for y: float in [1.9, 2.9, 3.9]:
			k.tube("n.iron", PackedVector3Array([W(x - hw, y + 0.9, b + 0.5), W(x + hw, y + 0.9, b + 0.5)]), 0.012, 6)
	# what keeps a moon out of the wall beside them
	var cast: Array = z.get("cast_only")
	var m := -HALF - 0.55
	cast.append([Transform3D(Basis.IDENTITY, W(0, SY * 0.5 - 0.4, m)), W(2.0 * HALF + 3.0, SY + 0.8, 0.8)])
	cast.append([Transform3D(Basis.IDENTITY, W(0, SY + SH + 1.55, m)), W(2.0 * HALF + 3.0, 3.1, 0.8)])
	var e: Array = [-HALF - 1.5]
	for x: float in SLITS:
		e.append_array([x - SW * 0.5, x + SW * 0.5])
	e.append(HALF + 1.5)
	for j in 5:
		var x0: float = e[2 * j]
		var x1: float = e[2 * j + 1]
		cast.append([Transform3D(Basis.IDENTITY, W((x0 + x1) * 0.5, 2.4, m)), W(x1 - x0, 3.2, 0.8)])


## a panel of quilting (part): blue felt sewn down in lozenges, so that a cough goes no farther. Its foot's left corner is the origin
static func _quilt(k: Kit) -> String:
	if not k.has_part("quilt6"):
		var p := k.part("quilt6", 0.0)
		var w := 1.42
		var h := 3.06
		var nx := 26
		var ny := 56
		var rows: Array = []
		for r in ny + 1:
			var y := h * (1.0 - float(r) / ny)
			var row := PackedVector3Array()
			for c in nx + 1:
				var x := w * c / nx
				var u := x / 0.355
				var v := y / 0.4371
				var f := pow(absf(sin(PI * (u + v) * 0.5)) * absf(sin(PI * (u - v) * 0.5)), 0.42)
				var rim := minf(1.0, minf(minf(x, w - x), minf(y, h - y)) / 0.05)
				row.append(W(x, y, 0.012 + 0.046 * f * sqrt(maxf(rim, 0.0))))
			rows.append(row)
		p.sheet("c.quilt6", rows, false, -1.0)
		for r in 15:
			for c in 5:
				if (r + c) % 2 == 0 and r > 0 and r < 14 and c * 0.355 < w - 0.02 and c > 0:
					p.ball("n.giltb", W(c * 0.355, r * 0.2186, 0.016), 0.011, 6)
	return "quilt6"


## the walls' own order: boards to the height of the hip, black posts, quilting between them, a band of twigs under the beams
static func _order(k: Kit) -> void:
	var runs: Array = [      # [frame: x along the wall, z out of it; its length; the bays' posts]
		[Transform3D(Basis.IDENTITY, W(-HALF, 0, -HALF)), 2.0 * HALF, []],
		[Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF)), 2.0 * HALF, []],
		[Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), 2.0 * HALF, []],
		[Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, -HALF)), 2.0 * HALF, []],
	]
	for x: float in SLITS:
		(runs[0][2] as Array).append_array([x - 0.235 + HALF, x + 0.235 + HALF])
	for j in 4:
		(runs[0][2] as Array).append([-7.17, -3.6, 0.0, 3.6][j] + HALF)
	(runs[0][2] as Array).append_array([0.07, 7.17 + HALF, 2.0 * HALF - 0.07])
	var pc: float = Way.door(6)["c"]
	runs[1][2] = [0.07, 1.55, 3.10, 4.65, 6.20, 7.75, 9.30, 10.85, 12.40, 13.95, HALF - pc - 0.55, HALF - pc + 0.55, 2.0 * HALF - 0.07]
	runs[2][2] = [0.07, 1.55, 3.06, 4.57, 6.08, HALF - 1.45, HALF + 1.45, HALF + 2.62, HALF + 4.13, HALF + 5.64, HALF + 7.15, 2.0 * HALF - 0.07]
	runs[3][2] = [0.07, 1.62, 3.17, 4.72, 6.27, 7.82, 9.37, 10.92, 12.47, 14.02, 15.57, 2.0 * HALF - 0.07]
	for i in 4:
		var L: float = runs[i][1]
		var posts: Array = (runs[i][2] as Array).duplicate()
		posts.sort()
		k.push(runs[i][0])
		for j in posts.size() - 1:
			var a: float = posts[j]
			var b: float = posts[j + 1]
			var mid := (a + b) * 0.5
			var gap := (i == 0 and b - a < 0.50) or (i == 1 and absf(mid - (HALF - pc)) < 0.1) or (i == 2 and absf(mid - HALF) < 0.1)
			if gap:
				if i == 0:
					k.bx("n.lac", a, 0.0, 0.0, b, SY, 0.055, 0.0, "nbew")
				elif i == 1:
					k.bx("n.lac", a, 2.12, 0.0, b, 4.10, 0.05, 0.0, "nb")
				continue
			k.bx("n.lac", a, 0.0, 0.0, b, 0.14, 0.060, 0.010, "nbew")
			k.bx("n.lac", a, 0.14, 0.0, b, 0.86, 0.030, 0.0, "nbew")
			k.bx("l.blue", a, 0.818, 0.0, b, 0.846, 0.040, 0.0, "nbew")
			k.bx("n.giltb", a, 0.846, 0.0, b, 0.856, 0.038, 0.0, "nbew")
			k.bx("n.lac", a, 0.86, 0.0, b, 0.925, 0.062, 0.010, "nbew")
			k.quad("n.lac", W(a, 0.925, 0.004), W(b, 0.925, 0.004), W(b, 4.12, 0.004), W(a, 4.12, 0.004), Vector3.BACK)
			var w := b - a - 0.12
			if w > 0.8:
				k.put(_quilt(k), Transform3D(Basis.from_scale(W(w / 1.42, 1.0, 1.0)), W(a + 0.06, 0.965, 0.004)))
		for x: float in posts:
			k.bx("n.lac", x - 0.058, 0.0, 0.0, x + 0.058, 4.10, 0.078, 0.012, "nb")
			k.bx("n.giltb", x - 0.008, 0.93, 0.078, x + 0.008, 4.06, 0.083, 0.0, "nb")
		if i == 2:
			k.bx("n.lac", 0.0, 4.10, 0.0, L, 4.26, 0.10, 0.012, "nb")
		else:
			k.bx("n.lac", 0.0, 4.10, 0.0, L, 4.26, 0.10, 0.012, "nb")
		k.pop()
	O.eave(k, PackedVector2Array([V(-HALF, -HALF), V(-HALF, HALF), V(HALF, HALF), V(HALF, -HALF)]), 4.24, 0.66, {"at": V(0, 0), "closed": true, "boss": 1.8, "twig": "n.twigk", "tip": "l.blue"})


## black beams, and twelve coffers between them: one to a man
static func _coffers() -> Array:
	var out: Array = []
	for x: float in SLITS:
		for zz: float in [-4.8, 0.0, 4.8]:
			if x > 5.0 and zz > 4.0:
				out.append([3.90, 2.75, 6.90, 5.25])
			else:
				out.append([x - 1.5, zz - 2.05, x + 1.5, zz + 2.05])
	return out


static func _ceiling(k: Kit) -> void:
	# what lies between the coffers: strips along x, and across in the rows
	var cf := _coffers()
	for q: Array in [[-HALF - 0.05, -HALF - 0.05, HALF + 0.05, -6.85], [-HALF - 0.05, -2.75, HALF + 0.05, -2.05], [-HALF - 0.05, 2.05, HALF + 0.05, 2.75], [-HALF - 0.05, 6.85, HALF + 0.05, HALF + 0.05]]:
		k.flat("n.lac", rect(q[0], q[1], q[2], q[3]), H, false)
	for r: Array in [[-6.85, -2.75], [-2.05, 2.05]]:
		for q: Array in [[-HALF - 0.05, -6.9], [-3.9, -3.3], [-0.3, 0.3], [3.3, 3.9], [6.9, HALF + 0.05]]:
			k.flat("n.lac", rect(q[0], r[0], q[1], r[1]), H, false)
	for q: Array in [[-HALF - 0.05, 2.75, -6.9, 6.85], [-3.9, 2.75, -3.3, 6.85], [-0.3, 2.75, 0.3, 6.85], [3.3, 2.75, 3.9, 6.85], [6.9, 2.75, HALF + 0.05, 6.85], [3.9, 5.25, 6.9, HATCH[1]], [3.9, HATCH[1], HATCH[0], HATCH[3]], [HATCH[2], HATCH[1], 6.9, HATCH[3]], [3.9, HATCH[3], 6.9, 6.85]]:
		k.flat("n.lac", rect(q[0], q[1], q[2], q[3]), H, false)
	for q: Array in cf:
		O.coffer(k, q[0], q[1], q[2], q[3], H, [[0.34, 0.20], [0.72, 0.38]], "k.blue", {"wheels": 1, "soffits": ["n.night", "n.lac"], "field": "p.field6"})      # (the men hang before a dim blue field, and are what it lacks)
	# the well of the hatch
	for q: Array in [[HATCH[0], HATCH[1], HATCH[2], HATCH[1], W(0, 0, 1)], [HATCH[0], HATCH[3], HATCH[2], HATCH[3], W(0, 0, -1)], [HATCH[0], HATCH[1], HATCH[0], HATCH[3], W(1, 0, 0)], [HATCH[2], HATCH[1], HATCH[2], HATCH[3], W(-1, 0, 0)]]:
		k.quad("n.tar", W(q[0], H - 0.01, q[1]), W(q[2], H - 0.01, q[3]), W(q[2], TOP - 0.60, q[3]), W(q[0], TOP - 0.60, q[1]), q[4])
	for q: Array in [[HATCH[0] - 0.07, HATCH[1] - 0.07, HATCH[2] + 0.07, HATCH[1]], [HATCH[0] - 0.07, HATCH[3], HATCH[2] + 0.07, HATCH[3] + 0.07], [HATCH[0] - 0.07, HATCH[1], HATCH[0], HATCH[3]], [HATCH[2], HATCH[1], HATCH[2] + 0.07, HATCH[3]]]:
		k.bx("n.lac", q[0], H - 0.05, q[1], q[2], H + 0.01, q[3], 0.006, "t")
	# the beams: three along, two across, one round the wall; the hooks are in them
	for x: float in [-3.6, 0.0, 3.6]:
		O.beam(k, V(x, -HALF), V(x, HALF), H, H - LOW, 0.30, {"hue": "blue", "bay": 2.4})
	for zz: float in [-2.4, 2.4]:
		O.beam(k, V(-HALF, zz), V(HALF, zz), H, H - LOW - 0.03, 0.30, {"hue": "blue", "bay": 1.8})
	for zz: float in [-7.0, 7.0]:
		for q: Array in ([[-HALF, HALF]] if zz < 0.0 else [[-HALF, HATCH[0] - 0.1], [HATCH[2] + 0.1, HALF]]):
			k.bx("n.lac", q[0], LOW + 0.03, zz - 0.13, q[1], H, zz + 0.13, 0.012, "tew")


# ------------------------------------------------------------------ the middle of the floor
static func _outline() -> PackedVector2Array:
	return PackedVector2Array([V(-ED, -ED), V(6.2, -ED), V(6.2, -0.4), V(ED, -0.4), V(ED, 4.9), V(4.4, 4.9), V(4.4, ED), V(-ED, ED)])


static func _middle(k: Kit) -> void:
	var y := 0.030
	for q: PackedVector2Array in [rect(-ED, -ED, 6.2, -0.4), rect(-ED, -0.4, ED, 4.9), rect(-ED, 4.9, 4.4, ED)]:
		k.flat("f.sing", q, y)
		k.sol_floor(q, y, 0.4)
	# its edge: a black lip and a line of brass
	var p := _outline()
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		var d := (b - a).normalized()
		var n := V(d.y, -d.x)      # outward
		if n.dot(a - V(0.0, 0.0)) < 0.0 and i not in [2, 5]:
			n = -n
		if i in [2, 5]:
			n = V(0, -1) if i == 2 else V(1, 0) if i == 5 else n
		var q := PackedVector2Array([a, b, b + n * 0.045, a + n * 0.045])
		k.prism("n.lac", q if Geometry2D.is_polygon_clockwise(q) else PackedVector2Array([q[3], q[2], q[1], q[0]]), 0.0, y + 0.004, {"bot": false})
		var e := PackedVector2Array([a - n * 0.10, b - n * 0.10, b - n * 0.075, a - n * 0.075])
		k.flat("n.giltb", e, y + 0.0015)
	# the carpet for guests, and its border
	k.flat("c.rug6", rect(-0.62, -7.30, 0.62, 7.20), y + 0.010)
	k.band("n.felt", rect(-0.68, -7.36, 0.68, 7.26), rect(-0.62, -7.30, 0.62, 7.20), y + 0.008)
	k.band("n.giltb", rect(-0.57, -7.25, 0.57, 7.15), rect(-0.55, -7.23, 0.55, 7.13), y + 0.0118)
	for q: Array in [[-0.98, -7.02], [0.98, -7.02], [-0.98, 6.75], [0.98, 6.75]]:
		k.put(_low(k), k.at(W(q[0], y, q[1])))
		k.sol_cyl(W(q[0], y, q[1]), 0.15, 0.43)


## a paper lamp on the floor (part)
static func _low(k: Kit) -> String:
	if not k.has_part("low6"):
		var p := k.part("low6", 0.0)
		k.shadeless("low6")
		var r := 0.13
		var h := 0.40
		p.bx("n.lac", -r - 0.02, 0.0, -r - 0.02, r + 0.02, 0.045, r + 0.02, 0.006, "b")
		p.bx("n.lac", -r - 0.02, h, -r - 0.02, r + 0.02, h + 0.03, r + 0.02, 0.006)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				p.bx("n.lac", minf(sx * r, sx * (r + 0.016)), 0.045, minf(sz * r, sz * (r + 0.016)), maxf(sx * r, sx * (r + 0.016)), h, maxf(sz * r, sz * (r + 0.016)), 0.002, "tb")
		for j in 4:
			p.push(Transform3D(Basis(Vector3.UP, j * PI * 0.5), Vector3.ZERO))
			p.quad("p.oil", W(-r, 0.045, r), W(r, 0.045, r), W(r, h, r), W(-r, h, r), Vector3.BACK)
			p.bx("n.lac", -0.005, 0.045, r, 0.005, h, r + 0.006, 0.0, "nbt")
			p.bx("n.lac", -r, 0.215, r, r, 0.225, r + 0.005, 0.0, "nbt")
			p.pop()
	return "low6"


# ------------------------------------------------------------------ what each of them has by the wall
static func _places(z: Node3D, k: Kit) -> void:
	var mine: Array = []
	for i in PLACES.size():
		var q: Array = PLACES[i]
		var g := Transform3D(Basis(Vector3.UP, float(q[2]) * PI), W(q[0], 0, q[1]))
		k.push(g)
		var zf := 0.078
		# a board, two pegs, his face over it; the sword under it, and his blacks folded
		k.bx("n.lac", -0.50, 1.085, 0.05, 0.50, 1.110, zf + 0.165, 0.005, "n")
		k.bx("n.giltb", -0.50, 1.092, zf + 0.165, 0.50, 1.098, zf + 0.169, 0.0, "nb")
		for s: float in [-1.0, 1.0]:
			k.bx("n.lac", s * 0.40 - 0.014, 0.985, 0.05, s * 0.40 + 0.014, 1.085, zf + 0.12, 0.004, "nt")
		# what goes out with him, and comes home with him: his face off its nail, the sword, the blacks, and the wick that he lights himself (bn_sim_stage.gd, through
		# `at_home`). The twelfth has no wick and no face there, and looks as if nobody had the place
		var his := Kit.new()
		k.tube("n.iron", PackedVector3Array([W(0, 1.965, 0.0), W(0, 1.985, 0.075)]), 0.005, 6, true)
		if i != 11:
			his.put(People.face(his, [1, 2, 0, 3][i % 4], 1), Transform3D(Basis(Vector3.RIGHT, 0.07), W(0, 1.755, 0.040)) * Transform3D(Basis.IDENTITY, W(0, -1.595, 0)))      # (it leans about its own middle, not about the floor: so it once hung behind the quilt)
		for x: float in [-0.21, 0.24]:
			k.tube("n.lac", PackedVector3Array([W(x, 0.700, 0.02), W(x, 0.706, zf + 0.075), W(x, 0.728, zf + 0.085)]), 0.010, 6, true)
		his.put(Arms.sword(his), Transform3D(Basis(Vector3.BACK, PI if i % 3 == 0 else 0.0), W(0.0, 0.742, zf)))
		k.bx("n.lac", -0.34, 0.40, 0.05, 0.34, 0.422, zf + 0.25, 0.005, "n")
		k.sol_box(-0.50, 0.0, 0.0, 0.50, 1.20, zf + 0.25)
		his.put(_folded(his, i % 3), k.at(W(-0.03 + 0.06 * h1(i, 4), 0.422, zf + 0.125), 0.10 * (h1(i, 6) - 0.5)))
		k.push(k.at(W(0, 1.110, zf + 0.075), 0.0))
		_thing(k, q[3])
		k.pop()
		k.pop()
		var lamp: Light3D = null
		if i != 11:
			var p := W(0.40, 1.110, zf + 0.075)
			k.put(O.butter(k), Transform3D(g.basis.scaled(Vector3.ONE * 0.85), g * p))
			his.put(O.flame(his, 0.020, 0.062), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.85), p + W(0, 0.068, 0)))
			lamp = z.call("omni", g * (p + W(-0.14, 0.22, 0.17)), FIRE, 0.46, 2.6, {"shadow": false, "spec": 0.04, "fog": 0.10, "att": 1.0, "nogi": true})
		mine.append({"n": z.call("mover", "His%d" % i, his, g), "l": lamp, "home": true})
	z.set_meta("his", mine)


## whether man i is in the house: then his face is on its nail, and his wick burns
static func at_home(z: Node3D, i: int, there: bool) -> void:
	var d: Dictionary = (z.get_meta("his") as Array)[i]
	d["home"] = there
	_shown(d, there)


static func _shown(d: Dictionary, yes: bool) -> void:
	(d["n"] as Node3D).visible = yes
	if d["l"] != null:
		(d["l"] as Light3D).visible = yes


## a coat, trousers and four metres of turban, folded (part)
static func _folded(k: Kit, v: int) -> String:
	var nm := "folded6_%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 14.0)
		var y := 0.0
		for j in 4:
			var h: float = [0.045, 0.038, 0.030, 0.052][j]
			var w := 0.215 - 0.012 * j + 0.01 * h1(j, v)
			p.push(p.at(W(0.006 * (j % 2), y, 0), 0.05 * (h1(j, v + 7) - 0.5)))
			p.bx("c.wool" if j == 2 and v == 1 else "c.black", -w, 0.0, -0.105, w, h, 0.105, 0.016, "b")
			p.bx("c.black", -w + 0.008, h * 0.46, 0.105, w - 0.008, h * 0.54, 0.1085, 0.0, "nb")
			p.pop()
			y += h - 0.002
		if v != 2:
			p.lathe("c.black", PackedVector2Array([V(0.0, y), V(0.075, y + 0.002), V(0.098, y + 0.030), V(0.086, y + 0.058), V(0.050, y + 0.070), V(0.0, y + 0.062)]), 18)
	return nm


static func _thing(k: Kit, what: String) -> void:
	match what:
		"shoe":
			k.push(k.at(W(0.02, 0.0, -0.01), 0.7).scaled_local(Vector3.ONE * 0.62))
			P.shoe(k, 3, "l.crimson", "n.gilt")
			k.pop()
		"string":
			for j in 3:
				var c := PackedVector3Array()
				for i in 25:
					var a := TAU * i / 24.0 + j
					c.append(W(cos(a) * (0.044 + 0.003 * j), 0.004 + 0.003 * j + 0.002 * sin(a * 2.0 + j), sin(a) * (0.042 - 0.002 * j)))
				k.tube("n.gilt", c, 0.0012, 4)
			k.tube("c.blue", PackedVector3Array([W(0.040, 0.0, 0.004), W(0.044, 0.016, 0.0), W(0.052, 0.002, -0.004)]), 0.004, 5, true)
		"ticket":
			k.push(Transform3D(Basis(Vector3.UP, 0.25), W(0, 0.002, 0.0)))
			k.bx("p.dark", -0.055, 0.0, -0.030, 0.055, 0.0015, 0.030, 0.0, "b")
			k.bx("n.ox", -0.045, 0.0015, -0.020, -0.018, 0.002, 0.020, 0.0, "b")
			for j in 3:
				k.bx("n.lac", -0.008, 0.0015, -0.018 + 0.014 * j, 0.044 - 0.010 * j, 0.002, -0.014 + 0.014 * j, 0.0, "b")
			k.pop()
		"orange":
			k.ball("n.hide", W(0, 0.036, 0), 0.037, 16, 0.94)
			for j in 26:
				var y := 1.0 - 2.0 * (j + 0.5) / 26.0
				var a := j * 2.399
				var r := sqrt(1.0 - y * y)
				k.ball("n.lac", W(cos(a) * r * 0.0375, 0.036 + y * 0.0355, sin(a) * r * 0.0375), 0.0034, 5)
		"tooth":
			k.lathe_at("c.black", V(0, 0), PackedVector2Array([V(0.054, 0.0), V(0.052, 0.003), V(0.040, 0.006), V(0.0, 0.010)]), 16)
			k.lathe_at("n.tooth", V(0, 0), PackedVector2Array([V(0.004, 0.008), V(0.0070, 0.012), V(0.0092, 0.022), V(0.0075, 0.031), V(0.0, 0.034)]), 10)
		"camel":
			k.push(k.at(W(0, 0, 0), PI * 0.5 - 0.3).scaled_local(Vector3.ONE * 0.72))
			R.toy_camel(k)
			k.pop()
		"spoon":
			k.push(Transform3D(Basis(Vector3.UP, 1.25), W(0, 0.004, 0)))
			k.tube("n.pale", PackedVector3Array([W(0, 0.006, -0.085), W(0, 0.004, 0.0), W(0, 0.006, 0.030)]), [0.0055, 0.0040, 0.0060], 7, true)
			k.push(Transform3D(Basis.from_scale(W(1.0, 0.34, 1.35)), W(0, 0.008, 0.055)))
			k.ball("n.pale", Vector3.ZERO, 0.021, 14)
			k.pop()
			k.pop()
		"key":
			k.push(Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, PI * 0.5), W(0, 0.006, 0)))
			var c := PackedVector3Array()
			for i in 19:
				c.append(W(cos(TAU * i / 18.0) * 0.019 - 0.055, sin(TAU * i / 18.0) * 0.019, 0))
			k.tube("n.iron2", c, 0.0042, 6)
			k.tube("n.iron2", PackedVector3Array([W(-0.036, 0, 0), W(0.066, 0, 0)]), 0.0050, 7, true)
			k.bx("n.iron2", 0.044, -0.026, -0.003, 0.052, 0.0, 0.003, 0.0, "")
			k.bx("n.iron2", 0.056, -0.022, -0.003, 0.064, 0.0, 0.003, 0.0, "")
			k.pop()
		"letter":
			k.push(Transform3D(Basis(Vector3.UP, -0.2) * Basis(Vector3.RIGHT, -0.22), W(0, 0.0, 0.03)))
			k.bx("p.dark", -0.062, 0.0, -0.004, 0.062, 0.082, 0.0, 0.0, "")
			k.lathe_z("n.wax", W(0.0, 0.040, 0.0), 0.011, 0.003, 12)
			k.pop()
		"stone":
			k.push(Transform3D(Basis.from_scale(W(1.0, 0.72, 0.9)), W(0, 0.027, 0)))
			k.ball("n.stone", Vector3.ZERO, 0.038, 18)
			k.pop()
		"bell":
			k.push(Transform3D(Basis(Vector3.BACK, 0.0), W(0, 0.0, 0)))
			k.lathe_at("n.brz", V(0, 0), PackedVector2Array([V(0.042, 0.0), V(0.034, 0.018), V(0.026, 0.052), V(0.012, 0.068), V(0.0, 0.070)]), 18)
			k.tube("n.hide", PackedVector3Array([W(-0.012, 0.066, 0), W(-0.016, 0.092, 0), W(0.016, 0.092, 0), W(0.012, 0.066, 0)]), 0.004, 5)
			k.pop()


# ------------------------------------------------------------------ the Sleeper
static func _shrine(_z: Node3D, k: Kit) -> void:
	var m: RefCounted = _z.get("mats")
	k.push(Transform3D(Basis(Vector3.UP, PI), W(0, 0, HALF)))
	O.niche(k, NICHE[0], NICHE[1], 1.30, {"back": "n.lac", "steps": 4, "cove": "k.blue"})
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", minf(s * 1.25, s * 1.44), 0.0, 0.0, maxf(s * 1.25, s * 1.44), 3.30, 0.11, 0.012, "nb")
		k.bx("n.giltb", minf(s * 1.25, s * 1.275), 0.0, 0.11, maxf(s * 1.25, s * 1.275), 3.30, 0.122, 0.0, "nb")
	k.bx("n.lac", -1.56, 3.30, 0.0, 1.56, 3.47, 0.14, 0.012, "n")
	k.bx("n.giltb", -1.56, 3.35, 0.0, 1.56, 3.366, 0.148, 0.0, "ntb")
	# he lies back on a hill of blue cushions, as a face lies that has been put to bed
	k.put(Masks.mask(k, m, "sleeper", 0.62, {}), Transform3D(Basis(Vector3.RIGHT, -0.20), W(0, 2.02, -0.74)))
	k.put(P.lowtable(k, 2.10, 0.50, 0.54), k.at(W(0, 0, -0.26)))
	for j in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.4 * (h1(j, 31) - 0.5)) * Basis(Vector3.BACK, 0.10 * (h1(j, 32) - 0.5)), W(-0.72 + 0.36 * j, 0.56 + 0.05 * (j % 2), -0.66 - 0.05 * (j % 2))))
		k.bx("c.blue", -0.22, 0.0, -0.17, 0.22, 0.15, 0.17, 0.055)
		k.tube("n.giltb", PackedVector3Array([W(-0.18, 0.075, 0.172), W(0.18, 0.075, 0.172)]), 0.004, 5)
		k.pop()
	# what has been given: a bowl of water, twelve small bells tied up in cloth, a night-light
	k.put(P.bowl(k, "n.brz", 0.10), k.at(W(0.0, 0.54, -0.16)))
	for x: float in [-0.50, 0.50]:
		O.light_butter(k, W(x, 0.54, -0.10), 0.0, 1.35)
	for j in 6:
		k.ball("c.black", W(-0.30 + 0.12 * j, 0.558, -0.03 - 0.05 * (j % 2)), 0.019, 8)
	k.pop()


# ------------------------------------------------------------------ the head of the stair
static func _head(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	# the rack of felt soles, in the corner; the list over it
	k.push(k.at(W(7.60, 0, -HALF)))
	for r in 3:
		k.bx("n.lac", -0.62, 0.14 + 0.22 * r, 0.06, 0.62, 0.165 + 0.22 * r, 0.36, 0.005, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.62 - 0.02, 0.0, 0.06, s * 0.62 + 0.02, 0.66, 0.37, 0.006, "n")
	k.sol_box(-0.64, 0.0, 0.0, 0.64, 0.66, 0.37)
	for i in 13:
		var r := i / 6
		var c := i % 6
		var small := i == 12
		k.push(k.at(W(-0.50 + 0.20 * c if not small else 0.42, 0.165 + 0.22 * r if not small else 0.605, 0.10), 0.08 * (h1(i, 9) - 0.5)))
		for t: float in [-0.043, 0.043]:
			var l := 0.235 if not small else 0.165
			k.bx("n.felt", t - 0.036, 0.0, 0.0, t + 0.036, 0.022, l, 0.016, "b")
			k.tube("n.ropek", Kit.bend(PackedVector3Array([W(t - 0.034, 0.012, l * 0.45), W(t - 0.020, 0.060, l * 0.62), W(t + 0.020, 0.060, l * 0.62), W(t + 0.034, 0.012, l * 0.45)]), 0.02, 3), 0.0035, 5)
		k.pop()
	k.panel(BnMats.page(m, "roster6", V(0.40, 0.54), 9, 611, {}), W(-0.20, 1.20, 0.085), W(0.20, 1.20, 0.085), W(0.20, 1.74, 0.085), W(-0.20, 1.74, 0.085), Vector3.BACK)
	k.bx("n.lac", -0.24, 1.73, 0.07, 0.24, 1.76, 0.10, 0.004, "n")
	k.panel(BnMats.sign(m, "sleepers", V(0.94, 0.26), "wood"), W(-0.47, 2.06, 0.085), W(0.47, 2.06, 0.085), W(0.47, 2.32, 0.085), W(-0.47, 2.32, 0.085), Vector3.BACK)
	k.pop()
	O.light_butter(k, W(8.10, 0.605, -8.46), 0.0, 1.1)
	z.call("use", W(7.60, 0.72, -8.25), "Put on the felt soles", func(_c: Dictionary) -> bool:
		host.call("set_flag", "felt.on")
		host.call("sound", "cloth", z.transform * W(7.6, 0.4, -8.4), 0.8)
		host.call("toast", "Felt soles", "The small pair fits. Somebody has written a number in it, in ink, and crossed it out.\n\nOne walks as one walks in snow.", 7.0)
		return true, {"kind": "use", "reach": 1.7, "until": func() -> bool: return bool(host.call("has", "felt.on")), "box": [6.96, 0.12, -8.66, 8.24, 0.72, -8.32]})
	P.hook(z, k, W(5.62 + 0.55, 1.46, -HALF + 0.078), 0.0, "blue", "The hook takes it. Overhead somebody breathes out; and then all of them do.")


# ------------------------------------------------------------------ the twelve
## where man i hangs: the frame of his net (its length along x, its middle at the origin, at the height he lies), so that his toe is over the hole
static func man(i: int) -> Transform3D:
	var q: Array = MEN[i]
	var side: float = q[3]
	var yaw := 0.0 if int(q[2]) == 0 else PI * 0.5 * float(q[2]) * -1.0
	var g := Basis(Vector3.UP, yaw + (0.05 * (h1(i, 51) - 0.5) if int(q[2]) != 0 else 0.0))
	var toe := _leg(side) * TOE
	var at := g * toe
	return Transform3D(g, W(float(q[0]) - at.x, MAN + 0.10 * (h1(i, 53) - 0.5), float(q[1]) - at.z))


## his leg over the edge of the net, in the net's frame
static func _leg(side: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), W(0.42, -0.135, side * 0.25))


static func _nets(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var gone := bool(host.call("has", "guest.gone")) if host != null else false
	var nets: Array = []
	var taut: Array = []
	for i in 12:
		var g := man(i)
		var q := Kit.new()
		var off := W(0, g.origin.y - NET, 0)      # (the mover turns about its hooks)
		q.push(Transform3D(Basis.IDENTITY, off))
		q.put(S.sleeper(q, MEN[i][4]), Transform3D.IDENTITY)
		var side: float = MEN[i][3]
		q.put(S.part(q, "shank", {"skin": "s.skin", "sleeve": "s.raw"}), _leg(side))
		if bool(MEN[i][5]):
			q.put(S.part(q, "dangle", {"skin": "s.skin", "sleeve": "s.raw"}), Transform3D(Basis(Vector3.UP, (0.0 if side < 0.0 else PI) + 0.3 * (h1(i, 57) - 0.5)), W(-0.24, -0.175, -side * 0.25)))
		if i == 11:
			q.put(_porcelain(q), Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, 0.05), W(-0.66, -0.080, 0.130)))
		# from the net's ends to its hooks
		for s: float in [-1.0, 1.0]:
			q.tube("s.net", PackedVector3Array([W(s * 1.49, 0.588, 0), W(s * 2.05, -off.y - 0.02, 0)]), 0.012, 6, true)
		q.put(_slack(q, i % 2), Transform3D(Basis(Vector3.UP, PI if (i / 2) % 2 else 0.0), Vector3.ZERO))
		q.pop()
		var n: Node3D = z.call("mover", "Net%d" % i, q, Transform3D(g.basis, W(g.origin.x, NET, g.origin.z)))
		for c: Node in n.find_children("*", "GeometryInstance3D", true, false):
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if str(c.name).begins_with("P_slack6"):      # (his blanket, for when he is out: bn_sim_stage.gd)
				(c as GeometryInstance3D).visible = false
		nets.append([n, n.transform, i])
		for s: float in [-1.0, 1.0]:
			var hk := Transform3D(g.basis, W(g.origin.x, NET, g.origin.z)) * W(s * 2.05, 0, 0)
			k.lathe_at("n.iron", V(hk.x, hk.z), PackedVector2Array([V(0.0, NET + 0.004), V(0.012, NET + 0.010), V(0.030, LOW + 0.012), V(0.030, LOW + 0.05), V(0.0, LOW + 0.05)]), 10)
			k.tube("n.iron", PackedVector3Array([W(hk.x - 0.022, NET + 0.02, hk.z), W(hk.x - 0.018, NET - 0.022, hk.z), W(hk.x + 0.018, NET - 0.022, hk.z), W(hk.x + 0.022, NET + 0.02, hk.z)]), 0.006, 6)
			k.bx("n.lac", hk.x - 0.10, LOW + 0.02, hk.z - 0.10, hk.x + 0.10, H, hk.z + 0.10, 0.008, "t")
		var toe := g * (_leg(side) * TOE)
		taut.append([toe, W(MEN[i][0], 0.035, MEN[i][1])])
		k.put(_ring(k), k.at(W(MEN[i][0], 0.030 if _on_song(V(MEN[i][0], MEN[i][1])) else 0.0, MEN[i][1])))
	_threads(z, taut, gone)
	var st: Dictionary = {"nets": nets, "t": 0.0, "breath": 1.0}
	# (whoever goes out ties his thread to his net first, so that it is as taut as it was, and nothing down there need know that he is not in)
	st["tie"] = func(i: int, there: bool) -> void:
		var mm: MultiMesh = (z.get_node("Threads6") as MultiMeshInstance3D).multimesh
		mm.set_instance_transform(i, _strung(taut[i][0] if there else man(i) * W(0.42 * (-1.0 if (i / 2) % 2 else 1.0), low_of(0.42), 0.0), taut[i][1]))
	z.set_meta("nets", st)
	z.call("tick", func(dt: float) -> void: _breathe(z, st, dt))
	z.call("use", W(-5.40, 1.35, 0.10), "Take hold of the thread", func(_c: Dictionary) -> bool:
		host.call("set_flag", "touched.thread")
		(z.get_meta("threads") as ShaderMaterial).set_shader_parameter("plucked", Vector4(0.5 / 13.0 + 4.0 / 13.0, 0.0, 4.0, 0.0))
		z.set_meta("pluck", 0.0)
		host.call("sound", "deep.thread", z.transform * W(-5.4, 0.6, 0.1), 0.9)
		host.call("toast", "A black thread", "It is quite cold. One holds it between finger and thumb.\n\nThen, a long way down, something takes hold of the other end.", 8.0)
		return true, {"kind": "use", "reach": 1.5, "until": func() -> bool: return bool(host.call("has", "touched.thread")) or bool(host.call("has", "guest.gone")), "box": [-5.46, 0.9, 0.04, -5.34, 1.9, 0.16]})


## a net with nobody in it closes (its two ends stay where the ropes have them); and how low it hangs then, at x along it
static func shut() -> Transform3D:
	return Transform3D(Basis.from_scale(W(1.0, 0.86, 0.26)), W(0, 0.14 * 0.598, 0))


static func low_of(x: float) -> float:
	return 0.86 * (0.19 - 0.228 * clampf(1.04 - pow(absf(x) / 1.26, 3.0), 0.05, 1.0) - 0.42 * (1.0 - x * x / 1.1)) + 0.14 * 0.598


## what is in it then: his blanket, thrown in and not folded, a corner of it over the edge (part; in the net's frame)
static func _slack(k: Kit, kind: int) -> String:
	var nm := "slack6_%d" % kind
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		# (short, thick and blunt, in creases, and the net round the lower half of it: drawn out to both ends, as it was at first, it had wings, and flew)
		var thick := func(u: float) -> float: return pow(maxf(1.0 - pow(absf(u * 2.0 - 1.0), 3.4), 0.0004), 0.5) * (0.94 + 0.10 * sin(u * 9.0 + kind * 2.0))
		for i in 25:
			var u := i / 24.0
			var x := lerpf(-0.47, 0.45, u)
			var f: float = thick.call(u)
			var row := PackedVector3Array()
			for c in 25:
				var a := TAU * (c % 24) / 24.0
				var g := f * (1.0 + 0.10 * sin(23.0 * u + 1.7 * sin(a * 2.0 + kind) + 2.0 * a) + 0.09 * sin(3.0 * a + 5.0 * u + kind))
				row.append(W(x + 0.02 * sin(a * 2.0 + u * 8.0), low_of(x) + 0.130 * f + 0.128 * g * sin(a), 0.112 * g * cos(a)))
			rows.append(row)
		p.sheet("c.wool", rows, true, 1.0, true)
		for way: float in [-1.0, 1.0]:      # (the net's strands, aslant both ways, as far up as its two edges)
			for j in 25:
				var line := PackedVector3Array()
				for i in 41:
					var u := i / 40.0
					var v := (j - 18.0 + 18.6 * u) / 6.0
					if v < -0.001 or v > 1.001:
						continue
					var a := PI * (lerpf(0.90, 2.10, v) if way > 0.0 else lerpf(2.10, 0.90, v))
					var x := lerpf(-0.60, 0.58, u)
					var f: float = thick.call(u)
					line.append(W(x, low_of(x) + 0.128 * f + (0.140 * f + 0.004) * sin(a), (0.124 * f + 0.003) * cos(a)))
				if line.size() > 2:
					p.tube("s.net", line, 0.0042, 4)
		# the end of it: up out of the net, over its edge, and down in folds; nobody has pulled it straight
		var hang: Array = []
		for r in 19:
			var t := r / 18.0
			var over := clampf(t / 0.24, 0.0, 1.0)      # (over the edge)
			var d := clampf((t - 0.24) / 0.76, 0.0, 1.0)      # (and down)
			var row := PackedVector3Array()
			for c in 33:
				var v := c / 32.0
				var g := sin(v * TAU * 3.0 + 1.3 * sin(v * 5.0 + kind) + 0.5 * d) * (0.010 + 0.034 * d)
				var x := lerpf(-0.16, 0.44, v) + (v - 0.5) * (0.10 * d - 0.12 * over) + 0.03 * d * kind
				var y := low_of(0.15) + 0.14 + (0.150 + 0.010 * sin(v * 9.0)) * sin(over * PI * 0.62) - (0.30 + 0.34 * v * v + 0.030 * sin(v * 2.9 + 0.5 + kind) + 0.012 * sin(v * 17.0)) * d      # (one corner of it hangs lower)
				row.append(W(x, y, 0.010 + 0.142 * sin(over * PI * 0.5) + g * over - 0.018 * d))
			hang.append(row)
		p.sheet("c.wool", hang, false, 1.0, true)
	return nm


## a thread from a to b, as its ribbon wants it
static func _strung(a: Vector3, b: Vector3) -> Transform3D:
	var y := b - a
	var side := y.cross(Vector3.RIGHT).normalized()
	return Transform3D(Basis(side, y, side.cross(y).normalized()), a)


## the sculptor's white face (part)
static func _porcelain(k: Kit) -> String:
	return S.part(k, "face", {"skin": "s.porc", "tie": "s.black"})


static func _on_song(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, _outline())


static func _ring(k: Kit) -> String:
	if not k.has_part("ring6"):
		var p := k.part("ring6", 0.0)
		p.lathe("n.giltb", PackedVector2Array([V(0.060, 0.0), V(0.058, 0.005), V(0.046, 0.007), V(0.036, 0.004), V(0.033, 0.0012)]), 24)
		p.lathe("n.tar", PackedVector2Array([V(0.034, 0.0014), V(0.0, 0.0012)]), 16)
	return "ring6"


## the threads: one shader with those of the deep. When the Guest has gone they hang, and lie on the floor in a heap
static func _threads(z: Node3D, ends: Array, gone: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Ancient.ribbon(10)
	mm.instance_count = ends.size()
	var loose := Kit.new()
	for j in ends.size():
		var a: Vector3 = ends[j][0]
		var b: Vector3 = ends[j][1]
		mm.set_instance_transform(j, _strung(a, b))
		mm.set_instance_custom_data(j, Color(0.0, 0.30, 0.0, 0.6))
		mm.set_instance_color(j, Color((j + 0.5) / 13.0, h1(j, 61), h1(j, 62), 1.0))
		var pts := PackedVector3Array()
		for i in 15:
			var t := i / 14.0
			pts.append(a.lerp(b, t) + W(0.05 * sin(t * 5.0 + j) * t, 0, 0.05 * sin(t * 4.1 + j * 2.0) * t))
		for i in 22:      # a heap
			var an := i * 0.93 + j
			pts.append(b + W(cos(an) * (0.05 + 0.04 * h1(i, j)), 0.004 + 0.0012 * i, sin(an) * (0.05 + 0.04 * h1(i, j + 40))))
		loose.tube("s.net", pts, 0.0016, 4)
	var mi := MultiMeshInstance3D.new()
	mi.name = "Threads6"
	mi.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_thread.gdshader")
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(W(-9, 0, -9), W(18, 5, 18))
	z.add_child(mi)
	z.set_meta("threads", m)
	z.set_meta("pluck", -1.0)
	var l: Node3D = z.call("mover", "Loose6", loose, Transform3D.IDENTITY)
	l.visible = gone
	mi.visible = not gone


## they breathe, all of them together, and the nets with them; and stop when somebody treads on the wrong board
static func _breathe(z: Node3D, st: Dictionary, dt: float) -> void:
	var host: Node = z.get("host")
	st["t"] = float(st["t"]) + dt
	var t: float = st["t"]
	var gone := bool(host.call("has", "guest.gone"))
	var wake: float = z.get_meta("wake", 0.0)
	var still := wake >= 3.0 and not gone
	st["breath"] = move_toward(float(st["breath"]), 0.0 if still else 1.0, dt * (2.2 if still else 0.25))
	var br: float = st["breath"]
	for q: Array in st["nets"]:
		var n: Node3D = q[0]
		var i: int = q[2]
		var own := i * 1.7 if gone else 0.0
		var a := sin(t * (1.38 if not gone else 1.2 + 0.05 * i) + own)
		var up := 1.0 - 0.0062 * a * br
		var turn := 0.004 * sin(t * 0.37 + i * 2.1)
		var s: float = st.get("stir%d" % i, 0.0)
		if s > 0.001:
			s = maxf(0.0, s - dt * 0.35)
			st["stir%d" % i] = s
			turn += 0.055 * s * sin(t * 2.1 + i)
		n.transform = (q[1] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, turn).scaled(W(1.0, up, 1.0)), Vector3.ZERO)
	var m: ShaderMaterial = z.get_meta("threads")
	m.set_shader_parameter("t", t)
	m.set_shader_parameter("shake", clampf((wake - 2.0) / 4.0, 0.0, 1.0))
	var pk: float = z.get_meta("pluck", -1.0)
	if pk >= 0.0:
		pk += dt
		m.set_shader_parameter("plucked", Vector4(0.5 / 13.0 + 4.0 / 13.0, pk, 4.0, 0.0) if pk < 6.0 else Vector4(-1, 0, 0, 0))
		z.set_meta("pluck", pk if pk < 6.0 else -1.0)
	var mi := z.get_node_or_null("Threads6") as Node3D
	if mi != null and mi.visible == gone:
		mi.visible = not gone
		var l := z.find_child("Loose6", true, false) as Node3D
		if l != null:
			l.visible = gone


# ------------------------------------------------------------------ T9: the floor sings
## a man of the twelve, standing (part): black to the floor, a hood, a white face in it. kind 1: with a finger before his lips
static func _standing(k: Kit, kind: int) -> String:
	var nm := "stand6_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var prof: Array = [[0.02, 0.300, 0.250], [0.10, 0.292, 0.242], [0.35, 0.272, 0.218], [0.65, 0.252, 0.190], [0.95, 0.236, 0.166], [1.14, 0.246, 0.160], [1.28, 0.252, 0.155], [1.37, 0.232, 0.142], [1.43, 0.180, 0.122], [1.475, 0.120, 0.104], [1.50, 0.095, 0.092]]
	var rows: Array = []
	for q: Array in prof:
		var t: float = float(q[0]) / 1.5
		var row := PackedVector3Array()
		for c in 57:
			var a := TAU * c / 56.0
			var f := 0.024 * sin(11.0 * a + 1.6 * sin(t * 4.0 + kind)) * pow(1.0 - t, 0.75) + 0.008 * sin(25.0 * a + kind) * (1.0 - t)
			row.append(W(sin(a) * (float(q[1]) + f), q[0], cos(a) * (float(q[2]) + f)))
		rows.append(row)
	p.sheet("c.black", rows, true, 1.0, true)
	# the hood, and what is in it
	var hood: Array = []
	for r in 11:
		var t := r / 10.0
		var y := 1.445 + 0.335 * t
		var rr := 0.135 + 0.022 * sin(minf(t * 1.9, 1.0) * PI * 0.5) - 0.155 * pow(maxf(0.0, t - 0.52) / 0.48, 2.2)
		var gap := 0.74 + 0.22 * sin(minf(t * 1.35, 1.0) * PI) if t < 0.80 else lerpf(0.90, 0.30, (t - 0.80) / 0.20)
		var row := PackedVector3Array()
		for c in 27:
			var a := gap + (TAU - 2.0 * gap) * c / 26.0
			row.append(W(sin(a) * rr, y, cos(a) * rr * 1.10 + 0.020 * t))
		hood.append(row)
	p.sheet("c.black", hood, false, 1.0, true)
	return nm


static func _sing(z: Node3D) -> void:
	var host: Node = z.get("host")
	var men: Array = []
	for all in 2:      # (four stand round one on a night when most of them are out; else the twelve)
		var ring := Kit.new()
		_ring_of_men(ring, all)
		var n: Node3D = z.call("mover", "Awake6" + ["", "b"][all], ring, Transform3D.IDENTITY)
		n.visible = false
		men.append(n)
	_listen(z, host, men)


## the twelve in a ring: `which` 0 the four at its quarters, 1 the other eight
static func _ring_of_men(ring: Kit, which := -1) -> void:
	for i in 12:
		if which >= 0 and (i % 3 == 0) != (which == 0):
			continue
		var a := TAU * i / 12.0
		var r := 1.18 + 0.10 * (i % 2)
		var g := Transform3D(Basis(Vector3.UP, a), W(-sin(a) * r, 0, -cos(a) * r))      # (each looks at the middle; the first stands before whoever looks to -z)
		ring.put(_standing(ring, 1 if i == 0 else 0), g)
		if i == 0:
			ring.put(_porcelain(ring), g * Transform3D(Basis(Vector3.RIGHT, 0.06), W(0, 1.605, 0.080)))
			ring.put(S.part(ring, "hush", {"skin": "s.skin", "sleeve": "s.wool"}), g * Transform3D(Basis.IDENTITY, W(0.0, 0.0, 0.05)))
		else:
			ring.put(People.face(ring, [1, 2, 0, 3][i % 4], 1), g * Transform3D(Basis(Vector3.RIGHT, 0.05), W(0, 0.0, 0.062)))


## the walked metres, the board that chirps, and how near they are to waking
static func _listen(z: Node3D, host: Node, men: Array) -> void:
	var lamp: OmniLight3D = z.call("omni", W(0, 1.0, 0), Color(1.0, 0.84, 0.62), 0.0, 3.4, {"shadow": false, "spec": 0.0, "fog": 0.0, "att": 0.9, "live": true})
	var st := {"wake": 0.0, "gone": 0.0, "last": Vector3.INF, "said": 0, "woken": false}
	z.set_meta("wake", 0.0)
	z.call("tick", func(dt: float) -> void:
		if not bool(host.get("walk_mode")) or not (host.get("haul_now") as Dictionary).is_empty() or bool(st["woken"]):
			return
		var p: Vector3 = z.transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		var on := absf(p.y) < 0.5 and _on_song(V(p.x, p.z))
		var was: Vector3 = st["last"]
		st["last"] = p
		if not on or was == Vector3.INF:
			st["wake"] = maxf(0.0, float(st["wake"]) - dt * (0.25 if on else 0.40))
			z.set_meta("wake", st["wake"])
			if float(st["wake"]) < 0.5:
				st["said"] = 0
			return
		var d := V(p.x - was.x, p.z - was.z).length()
		if d < 0.0008:
			st["wake"] = maxf(0.0, float(st["wake"]) - dt * 0.25)
		elif d < 1.0:
			st["gone"] = float(st["gone"]) + d
		z.set_meta("wake", st["wake"])
		if float(st["gone"]) < 0.90:
			return
		st["gone"] = 0.0
		var felt := bool(host.call("has", "felt.on"))
		var known := bool(host.call("paid", "blue"))
		host.call("sound", "sing", z.transform * p, 0.35 if felt else 0.8)
		var net := 0
		var best := 1e9
		for i in 12:
			var e := V(float(MEN[i][0]) - p.x, float(MEN[i][1]) - p.z).length()
			if e < best:
				best = e
				net = i
		(z.get_meta("nets") as Dictionary)["stir%d" % net] = 1.0
		if known or bool(host.call("has", "guest.gone")):
			if int(st["said"]) == 0:
				st["said"] = 1
				host.call("toast", "The floor", "It says something under one's foot, quite high. Overhead somebody hums the next note, and turns over.", 5.0)
			return
		st["wake"] = float(st["wake"]) + (0.5 if felt else 1.0)
		var w: float = st["wake"]
		z.set_meta("wake", w)
		if w >= 1.0 and int(st["said"]) < 1:
			st["said"] = 1
			host.call("toast", "The floor", "It chirps, like something small that has been trodden on. Overhead somebody turns over.", 4.5)
		elif w >= 3.0 and int(st["said"]) < 2:
			st["said"] = 2
			host.call("toast", "The floor", "The breathing has stopped.", 4.5)
		elif w >= 6.0:
			st["woken"] = true
			_wake(z, st, men, lamp, p))


## twelve men stand round one, and there was not a sound; then one is at the head of the stair again
static func _wake(z: Node3D, st: Dictionary, men: Array, lamp: OmniLight3D, p: Vector3) -> void:
	var host: Node = z.get("host")
	var few := bool(host.call("has", "nets.empty"))
	host.call("sound", "clack", z.transform * p, 0.6)
	# (a ring of them needs room: not over the well, not in the wall)
	var c := W(clampf(p.x, -6.9, 5.0 if p.z < -0.2 else 6.9), 0.03, clampf(p.z, -6.9, 6.9))
	var yaw: float = host.get("yaw")
	host.call("haul_in", "s6", [p, c], 1.25, {"dark": 1.0, "then": func() -> void:
		for n: Node3D in men:
			n.transform = Transform3D(Basis(Vector3.UP, yaw), c)
			n.visible = n == men[0] or not few
		for d: Dictionary in z.get_meta("his"):      # (they have them on)
			_shown(d, false)
		lamp.position = c + Basis(Vector3.UP, yaw) * W(0, 0.86, -0.28)
		lamp.light_energy = 1.15
		lamp.visible = true
		host.set("pitch", 0.0)
		host.call("haul_in", "s6", [c, c + W(0.0, 0.0, 0.002)], 3.6, {"dark": 0.0, "look": c + Basis(Vector3.UP, yaw) * W(0, 1.60, -1.1), "then": func() -> void:
			host.call("haul_in", "s6", [c, c + W(0.0, 0.0, 0.002)], 1.2, {"dark": 1.0, "then": func() -> void:
				for n: Node3D in men:
					n.visible = false
				for d: Dictionary in z.get_meta("his"):
					_shown(d, bool(d["home"]))
				lamp.visible = false
				st["woken"] = false
				st["wake"] = 0.0
				st["said"] = 0
				st["last"] = Vector3.INF
				z.set_meta("wake", 0.0)
				host.call("set_flag", "fell.song")
				host.call("stand", "s6", W(7.70, 0.05, -7.30), 100.0)
				host.call("toast", "Nobody has said a word", "One is standing at the head of the stair again, with one's shoes beside one, side by side. They have been cleaned.\n\nThe faces are on their nails. There had not been time to take them down, either.\n\n" + ("Most of the nets are empty. One had looked at them, and had not counted." if few else "Overhead somebody breathes out; and then all of them do."), 9.0)})})})


# ------------------------------------------------------------------ the ladder
static func _rung(y: float) -> Vector3:
	return W(5.6, y, FOOTZ - y * tan(TILT))


static func _ladder(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# it is drawn up under the ceiling until somebody lets go of the cord
	var q := Kit.new()
	var L := 4.92 / cos(TILT)
	for s: float in [-1.0, 1.0]:
		q.lathe_at("n.pale", V(s * 0.27, 0.0), PackedVector2Array([V(0.0, 0.0), V(0.024, 0.0), V(0.031, 0.02), V(0.028, L), V(0.0, L)]), 9)
	for j in 15:
		q.tube("n.pale", PackedVector3Array([W(-0.29, 0.30 + 0.32 * j, 0), W(0.29, 0.30 + 0.32 * j, 0)]), 0.017, 7, true)
	var down := Transform3D(Basis(Vector3.RIGHT, -TILT), W(5.6, 0.01, FOOTZ))
	var up := Transform3D(Basis(Vector3.RIGHT, -TILT), _rung(2.95))
	var l: Node3D = z.call("mover", "Ladder6", q, up, true)
	var st := {"e": 1.0 if bool(host.call("has", "ladder.down")) else 0.0}
	z.call("tick", func(dt: float) -> void:
		var want := 1.0 if bool(host.call("has", "ladder.down")) else 0.0
		if float(st["e"]) == want and l.transform.origin.is_equal_approx((down if want > 0.5 else up).origin):
			return
		st["e"] = move_toward(float(st["e"]), want, dt * 0.55)
		l.transform = Transform3D(down.basis, up.origin.lerp(down.origin, smoothstep(0.0, 1.0, st["e"]))))
	# a mat where it stands
	k.flat("n.reed", rect(4.95, 6.70, 6.25, 7.70), 0.006)
	k.band("n.felt", rect(4.90, 6.65, 6.30, 7.75), rect(4.95, 6.70, 6.25, 7.70), 0.005)
	# the cord: from its cleat on the west wall up to the beams, along them, and down to the ladder's foot
	var c := CORD
	k.push(k.at(W(-HALF, c.y - 0.28, c.z), PI * 0.5))
	k.bx("n.lac", -0.10, -0.14, 0.078, 0.10, 0.14, 0.100, 0.006, "n")
	k.tube("n.iron", PackedVector3Array([W(0.0, 0.09, 0.10), W(0.0, 0.05, 0.16), W(0.0, -0.05, 0.16), W(0.0, -0.09, 0.10)]), 0.010, 6, true)
	k.pop()
	k.tube("n.ropek", PackedVector3Array([W(c.x, c.y - 0.42, c.z), W(c.x, c.y, c.z), W(c.x - 0.02, 4.0, c.z), W(c.x + 0.24, LOW + 0.02, c.z), W(4.6, LOW + 0.01, 7.70), W(5.32, LOW - 0.02, 7.0)]), 0.008, 6)
	k.ball("n.lac", W(c.x, c.y - 0.46, c.z), 0.040, 12)
	k.tube("c.blue", PackedVector3Array([W(c.x, c.y - 0.49, c.z), W(c.x, c.y - 0.62, c.z)]), [0.014, 0.022], 7, true)
	z.call("use", W(c.x + 0.05, c.y - 0.42, c.z), "Let go of the cord", func(_c: Dictionary) -> bool:
		host.call("set_flag", "ladder.down")
		host.call("sound", "rope", z.transform * W(5.6, 3.0, 6.6), 0.7)
		host.call("toast", "The ladder", "It comes down out of the ceiling at the other end of the room, hand under hand, and stands without a sound. Its feet are bound in felt.", 6.0)
		return true, {"kind": "use", "reach": 1.6, "until": func() -> bool: return bool(host.call("has", "ladder.down")), "box": [c.x - 0.08, c.y - 0.64, c.z - 0.08, c.x + 0.10, c.y + 0.3, c.z + 0.08]})
	z.call("use", _rung(1.25) + W(0, 0, 0.10), "Climb the ladder", func(_c: Dictionary) -> bool:
		host.call("sound", "ladder", z.transform * W(5.6, 1.5, 7.0), 0.4)
		var o := W(0, -1.10, 0.34)      # (where one's feet are when one's eyes are at that rung)
		host.call("haul_in", "s6", [W(5.6, 0.02, 7.62), _rung(1.5) + o, _rung(2.6) + o, _rung(3.9) + o], 4.6, {"look": W(5.72, 3.58, 5.30), "mid": func() -> void:
			if bool(host.call("has", "guest.gone")):
				host.call("toast", "The twelfth", "He is asleep, with his mouth open. His face has slipped off, and lies on his chest. He is about twenty.", 6.0)
			else:
				host.call("toast", "The twelfth", "“Left foot,” he says, without opening his eyes.", 5.0)
			, "then": func() -> void: host.call("haul_in", "s6", [_rung(3.9) + o, _rung(5.0) + o, _rung(6.2) + o, _rung(7.4) + o, W(5.6, TOP + 0.06, 6.30), W(5.6, TOP + 0.05, 4.85)], 4.4, {"look": W(4.2, TOP + 2.6, -2.6)})})
		return true, {"kind": "use", "reach": 1.9, "when": func() -> bool: return bool(host.call("has", "ladder.down")), "box": [5.28, 0.0, 6.7, 5.92, 2.2, 7.2]})


# ------------------------------------------------------------------ the house's own way in
static func _panel(z: Node3D, k: Kit) -> void:
	Way.build(z, k, 6, func(q: Kit, side: int) -> void:
		if side == 1:
			q.quad("n.tar", W(-0.47, 0, 0.0), W(0.47, 0, 0.0), W(0.47, 2.085, 0.0), W(-0.47, 2.085, 0.0), Vector3.BACK)
			for y: float in [0.25, 1.05, 1.85]:
				q.bx("n.beam", -0.46, y, 0.0, 0.46, y + 0.09, 0.022, 0.003, "n")
			return
		q.quad("n.lac", W(-0.47, 0, 0.0), W(0.47, 0, 0.0), W(0.47, 2.085, 0.0), W(-0.47, 2.085, 0.0), Vector3.BACK)
		q.bx("n.lac", -0.47, 0.0, 0.0, 0.47, 0.14, 0.055, 0.008, "nb")
		q.bx("l.blue", -0.47, 0.818, 0.0, 0.47, 0.846, 0.036, 0.0, "nbew")
		q.bx("n.lac", -0.47, 0.86, 0.0, 0.47, 0.925, 0.058, 0.008, "nb")
		var rows: Array = []
		for r in 22:
			var y := lerpf(2.06, 0.965, r / 21.0)
			var row := PackedVector3Array()
			for c in 18:
				var x := lerpf(-0.42, 0.42, c / 17.0)
				var u := (x + 0.71) / 0.355
				var v := (y - 0.965) / 0.4371
				var rim := minf(1.0, minf(minf(x + 0.42, 0.42 - x), minf(y - 0.965, 2.06 - y)) / 0.05)
				row.append(W(x, y, 0.010 + 0.040 * pow(absf(sin(PI * (u + v) * 0.5)) * absf(sin(PI * (u - v) * 0.5)), 0.42) * sqrt(maxf(rim, 0.0))))
			rows.append(row)
		q.sheet("c.quilt6", rows, false, -1.0),
		{"prompt": "Push the wall where the quilting is worn", "back": "Push the panel", "sub": "At the height of a hand", "name": "A panel that gives",
			"dress": [["shoes", 5.0, 1.0], ["ropes", 6.6, 1.0], ["cloaks", 1.9, -1.0]],
			"peep": [{"u": 11.6, "eye": W(-8.45, 2.05, 0.75), "at": W(2.0, 0.4, -1.5), "title": "Behind a face on the wall", "text": "One looks along the floor. Four bars of moon, twelve threads, and at the end of the blue carpet a face that is asleep.\n\nIf somebody were to walk across it, one would see every step."}]})


# ------------------------------------------------------------------ light
static func _light(z: Node3D, k: Kit) -> void:
	# the moon, once through each slit
	for j in 4:
		var x: float = SLITS[j]
		var l: Light3D = z.call("spot", W(x, 8.95, -26.7), W(x, 2.40, -HALF), MOON, 5.2, 48.0, 7.5, {"shadow": true, "size": 0.0, "blur": 0.7, "spec": 0.10, "fog": 0.0, "att": 0.0, "edge": 0.2, "name": "Moon%d" % j})
		z.call("lit", l, "night", 0.06)
		z.call("shafts", "MoonAir%d" % j, Transform3D(Basis(Vector3.UP, PI), W(x, 0, -HALF)), [[0.0, SW, SY, SH, 0.0, 0]], l, W(x - 0.6, 0.0, -HALF), W(x + 0.6, SY + SH + 0.1, 2.6), {"k": 0.007, "thick": 3.1, "grey": 0.20, "dust": 0.5})
		# what the bar on the floor gives back to the nets over it
		var b: Light3D = z.call("area", W(x, 0.06, -2.1), Vector3.UP, 0.40, 9.6, Color(0.50, 0.66, 1.0), 3.0, 6.5, {"spec": 0.0, "fog": 0.0, "att": 0.6})
		z.call("lit", b, "night", 0.06)
	# out of the coffers, hardly anything
	z.call("area", W(0, 4.70, 0), Vector3.DOWN, 13.0, 13.0, Color(0.20, 0.36, 1.0), 0.030, 7.0, {"spec": 0.0, "fog": 0.0, "att": 0.4})
	# what falls through the hatch from the storey above: the way on, on the rungs, on the twelfth man's shoulder and on the mat under them
	z.call("spot", W(5.6, TOP - 0.15, 6.60), W(5.64, 0.0, 5.75), FIRE, 3.4, 9.0, 23.0, {"shadow": true, "spec": 0.05, "fog": 0.30, "att": 0.35, "edge": 0.6})
	# the lamps at both ends of the carpet
	for q: Array in [[-0.98, -7.02, 1.0], [0.98, -7.02, 1.0], [-0.98, 6.75, 0.8], [0.98, 6.75, 0.8]]:
		z.call("omni", W(q[0], 0.38, q[1]), WARM, 0.95 * float(q[2]), 3.9, {"shadow": false, "spec": 0.05, "fog": 0.10, "att": 0.95})
	# the Sleeper, from below
	z.call("spot", W(0.0, 0.62, HALF - 0.02), W(0.0, 2.15, HALF + 0.85), WARM, 4.4, 4.2, 47.0, {"shadow": true, "spec": 0.15, "fog": 0.08, "att": 0.8, "edge": 0.6})
	# at the stair's head; over the list; at the cord; at the ladder's foot
	z.call("omni", W(7.95, 1.02, -8.05), FIRE, 0.95, 3.9, {"shadow": true, "spec": 0.05, "fog": 0.10, "att": 0.95})
	k.put(O.hexlamp(k, 1.95, 0.12, 0.23, "p.oil"), k.at(W(-7.95, LOW + 0.02, 7.95)))
	z.call("omni", W(-7.95, 2.62, 7.95), FIRE, 0.80, 4.2, {"shadow": false, "spec": 0.05, "fog": 0.10, "att": 0.95})
	k.put(_low(k), k.at(W(6.75, 0.0, 8.15), 0.3))
	k.sol_cyl(W(6.75, 0.0, 8.15), 0.16, 0.43)
	z.call("omni", W(6.75, 0.42, 8.05), FIRE, 0.95, 4.6, {"shadow": false, "spec": 0.05, "fog": 0.10, "att": 0.9})
	# the east side, where their things are
	k.put(_low(k), k.at(W(8.30, 0.0, 3.55), 0.2))
	k.sol_cyl(W(8.30, 0.0, 3.55), 0.16, 0.43)
	z.call("omni", W(8.18, 0.42, 3.55), FIRE, 0.60, 3.0, {"shadow": false, "spec": 0.05, "fog": 0.10, "att": 0.95})
	z.call("bounce", W(0, 2.55, 0), W(18.0, 5.9, 18.0), {"energy": 1.0, "without": ["flame", "p.oil"]})
	z.call("probe", W(0, 2.5, 0), W(17.6, 5.2, 17.6), {"off": W(-0.6, -0.9, -1.0), "interior": true})


## for the turntable: the twelve awake; one of them asleep; what lies on the shelves
static func sample(k: Kit, what := 0) -> void:
	match what:
		0:
			_ring_of_men(k)
		1:
			for i in 2:
				k.push(k.at(W(0, 1.2, -0.6 + 1.2 * i)))
				k.put(S.sleeper(k, i), Transform3D.IDENTITY)
				k.put(S.part(k, "shank", {"skin": "s.skin", "sleeve": "s.wool"}), _leg(1.0))
				k.put(S.part(k, "dangle", {"skin": "s.skin", "sleeve": "s.wool"}), Transform3D(Basis(Vector3.UP, 0.0), W(-0.24, -0.175, 0.25)))
				k.pop()
		2:
			for i in 11:
				k.push(k.at(W(-1.0 + 0.2 * i, 0.0, 0.0)))
				_thing(k, PLACES[i][3])
				k.pop()
			k.bx("n.lac", -1.2, -0.03, -0.12, 1.2, 0.0, 0.12, 0.004)
		3:
			k.put(_quilt(k), Transform3D.IDENTITY)
			k.put(_folded(k, 0), k.at(W(1.9, 0, 0.3)))
			k.put(_low(k), k.at(W(2.4, 0, 0.3)))
		4:      # nobody in it
			k.push(k.at(W(0, 1.2, 0)))
			k.put(_slack(k, 0), Transform3D.IDENTITY)
			for e: float in [-1.0, 1.0]:      # (the net's two edges, closed)
				var l := PackedVector3Array()
				for j in 17:
					var x := lerpf(-1.18, 1.18, j / 16.0)
					var r := 0.228 * clampf(1.04 - pow(absf(x) / 1.26, 3.0), 0.05, 1.0)
					l.append(shut() * W(x, 0.19 + 0.1288 * r - 0.42 * (1.0 - x * x / 1.1), e * 0.9917 * r * 1.12))
				k.tube("s.net", l, 0.011, 5)
			k.pop()
