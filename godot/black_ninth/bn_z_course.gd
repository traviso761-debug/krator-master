extends RefCounted
## THE EIGHT KINDNESSES (PLAN.md, section 4; b. the course; no hue but fire below and a strip of sky above). Its one image: a cleft in the rock, seventy
## metres long, roped, iced, spiked and dripping, with galleries of people looking down; and at its far end, small and white and warm, a room with a bed.
## Eight obstacles, each named for what it spares one. Each has a rhythm that can be learnt, and a fair way through. Nobody dies of any of them:
## there is a net, and somebody with a hook, and it takes time. Then there is a bell.
##   1 the Blink      an eye that shuts for a breath now and then. Whoever moves while it is open gets the thorns
##   2 the Pages      six leaves of a book that is being read toward one
##   3 the Fire Road  two lanes of it; it walks, and is always out behind itself
##   4 the Kettle     three of them, on chains, on the boil
##   5 the Ice        a beam, highest in the middle, over water that has been kept cold for this
##   6 the Dark       eight swinging logs with bells on; and one without
##   7 the Storm      a post with arms, going round to the left hand. One goes with it
##   8 the Kindness   a white room, a bed, a bowl. Whoever rests is at the beginning
## Axes: x east, z south; one comes in from the hall at the south (z -0.8) at y 0.5, climbs to y 5 at the bell. All that moves goes by one clock
## (meta `course`, t), and by the functions below it (`eye`, `page`, `fire`, `kettle`, `timber`, `arms`), which the tests drive too.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Relics := preload("res://black_ninth/bn_relics.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const Rooms := preload("res://black_ninth/bn_dojo_rooms.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Tread := preload("res://black_ninth/bn_tread.gd")
const KEYS := ["flame", "flame.b", "g.oil", "g.ember", "f.yard", "f.board", "p.bone", "p.oil", "p.lant", "p.dark", "x.net", "x.step", "x.star", "water", "glass", "h.black", "h.flag", "obs"]

const PIT := -6.2
const RIM := 15.5
const S0 := -0.8
# the seven spans over the pit: south edge, north edge; how high; their middles
const SPAN := [[-7.0, -12.0], [-14.5, -19.5], [-22.0, -27.0], [-29.5, -34.5], [-37.0, -42.0], [-44.5, -49.3], [-51.6, -56.2]]
const YS := [0.5, 1.06, 1.62, 2.18, 2.74, 3.30, 3.86, 5.0]
const CXS := [0.0, -1.2, 1.2, -1.4, 0.8, -1.9, 0.0]
const BACK := [Vector3(1.0, 0.5, -6.1), Vector3(-1.2, 1.06, -14.05), Vector3(1.2, 1.62, -21.55), Vector3(-1.4, 2.18, -29.05), Vector3(0.8, 2.74, -36.55), Vector3(-1.9, 3.30, -44.05), Vector3(0.0, 3.86, -51.15), Vector3(0.0, 5.0, -58.62)]      # where one is put back, before each
# the planks of the first
const PLANKS := [[0.25, -6.9, 1.75, -8.7], [-1.05, -8.5, 0.55, -10.3], [-2.25, -10.1, -0.70, -12.1]]
const EYE := Vector3(-0.3, 4.42, -14.0)
const EYE_K := 1.45                   # (modelled 0.80 across the half)
const STORM := Vector3(0.0, 3.86, -53.9)
const STORM_R := 2.28
const THROUGH := [Vector3(0.0, 2.1, 1.0), Vector3(0.0, 1.0, 1.0), Vector3(-12.4, 6.6, -63.0), Vector3(-7.2, 6.6, -63.0)]      # the two doors one looks in by: from the dojo, from the kora
const HOUSE := [-2.2, -62.0, 2.2, -58.95]      # the Kindness
const BELL := Vector3(0.0, 5.0, -65.7)
const LEAN := Vector3(-6.13, 5.0, -65.95)      # the lamp under the hands
const RECORD := 13.0                 # seconds: the house's best. It is signed with a broom


const NOTES := [
	{"kind": "read", "id": "rules", "name": "The rules", "say": "Read the rules", "sub": "In eight hands", "p": Vector3(-0.95, 2.1, -1.9), "toward": Vector3(-0.95, 2.1, -0.8), "reach": 2.0, "box": [-1.36, 1.48, -0.87, -0.54, 2.72, -0.80], "title": "The Eight Kindnesses",
		"pages": ["Each is named for what it spares one.\n\n*The Blink* spares one haste. *The Pages* spare one doubt. *The Fire Road,* the barber. *The Kettle,* self-importance. *The Ice,* pride. *The Dark,* the sight of it. *The Storm,* an opinion.\n\n*The Kindness* spares one nothing.",
			"There is a net. There is a man with a hook. Whoever falls goes back to the ledge before; the glass goes on running.\n\nWhoever lies down goes back to the beginning.\n\nThe book closes when the rope is stepped over. The fire is fed with the sticks of whoever bet on the wrong one."],
		"note": "*No. 361.* There was a ninth line, and somebody has sanded it out. One can still read it with a finger. It says *please*."},
	{"kind": "look", "id": "undyed", "name": "Eight belts", "say": "Look at the belts", "sub": "Undyed", "p": Vector3(4.2, 2.0, -2.0), "toward": Vector3(4.3, 1.85, -0.85), "reach": 2.0, "box": [3.15, 1.2, -0.98, 5.55, 2.26, -0.80],
		"text": "*No. 371.* Eight belts, undyed. A novice is given his on the first *Tarsḍē* and hangs it here before he steps over the rope. It is waiting for him at the other end, if he gets there.\n\nIt is never the same colour."},
	{"kind": "look", "id": "down", "name": "The fire", "say": "Look down", "sub": "It is quite light down there on a Tarsḍē", "p": Vector3(3.0, 1.9, -6.4), "toward": Vector3(2.2, -5.0, -11.0), "reach": 1.9, "view": true, "box": [-1.5, -6.2, -14.0, 4.0, -4.4, -8.0],
		"text": "*No. 370.* It is lit on *Tarsḍē* at noon and fed with sticks out of the book. Nobody has ever reached it: the net is changed every other year, and in the years between it is looked at.\n\nThe thorns along the walls are from below. They are for people who would like to hold on to something."},
	{"kind": "look", "id": "blink", "name": "The Blink", "say": "Look at the eye", "sub": "It looks for two breaths, and shuts for one", "p": Vector3(0.7, 2.0, -6.0), "toward": Vector3(-0.3, 4.42, -14.0), "reach": 1.9, "view": true, "box": [-1.65, 3.1, -15.3, 1.05, 5.75, -12.7],
		"text": "*No. 362. The Blink.* A ball of bone, from the workshop where the faces are made, in two lids of boiler iron. It sees whatever moves, and it has no interest in anything else.\n\nA novice once stood before it for an hour, to see which of them would give up. It was suppertime. He gave up."},
	{"kind": "look", "id": "pages", "name": "The Pages", "say": "Look at the pages", "sub": "The last turns first", "p": Vector3(-1.2, 2.3, -13.9), "toward": Vector3(-1.2, 1.06, -16.0), "reach": 1.8, "view": true, "box": [-2.35, 1.0, -19.5, -0.05, 1.12, -14.5],
		"text": "*No. 363. The Pages.* Six boards out of the old library, written on both sides. Each clicks before it turns, and each turns by itself if one stands on it thinking.\n\nWhat is written on them is the rule against running."},
	{"kind": "look", "id": "fire", "name": "The Fire Road", "say": "Look at the road", "sub": "It comes to meet one", "p": Vector3(1.2, 2.9, -21.4), "toward": Vector3(1.2, 1.62, -23.4), "reach": 1.8, "view": true, "box": [-0.1, 1.3, -27.0, 2.5, 1.78, -22.0],
		"text": "*No. 364. The Fire Road.* Bronze pipe and lamp oil; the bellows are trodden by whoever came last the week before. It is lit from the far end, so that it always walks toward one, and it is always out behind itself.\n\nThe barber is paid by the year."},
	{"kind": "look", "id": "kettle", "name": "The Kettle", "say": "Look at the kettles", "sub": "For sixty cups each", "p": Vector3(-1.4, 3.6, -28.95), "toward": Vector3(-1.4, 3.9, -30.6), "reach": 1.8, "view": true, "box": [-2.1, 2.7, -34.2, -0.7, 5.9, -30.0],
		"text": "*No. 365. The Kettle.* There are three. They are filled and lit an hour before, so that it is not only the weight, and they are dented on one side.\n\nThe first two are for the forehead. It is the third that has taught people to look behind them."},
	{"kind": "look", "id": "ice", "name": "The Ice", "say": "Look at the beam", "sub": "It is highest in the middle", "p": Vector3(0.8, 4.0, -36.4), "toward": Vector3(0.8, 2.6, -39.0), "reach": 1.8, "view": true, "box": [0.25, 1.9, -42.0, 1.35, 2.78, -37.0],
		"text": "*No. 366. The Ice.* A trunk, and over it a bucket of water every night for nine winters. There is nothing in the pool. People always ask, and one answers them, and they do not look relieved.\n\nIt cannot be run over. That has been gone into by eleven people."},
	{"kind": "look", "id": "dark", "name": "The Dark", "say": "Listen at the curtain", "sub": "Eight bells", "p": Vector3(-1.9, 4.6, -43.95), "toward": Vector3(-1.9, 4.7, -44.6), "reach": 1.8, "view": true, "box": [-3.45, 3.3, -44.75, -0.35, 6.4, -44.45],
		"text": "*No. 367. The Dark.* Felt, from the tents of a caravan that had no more use for them. The logs go together, like a wave; who walks as they go is not touched. Each has a bell.\n\nThe count of the bells is correct. It is the count of the logs that people get wrong."},
	{"kind": "look", "id": "storm", "name": "The Storm", "say": "Look at the post", "sub": "It goes round to the left hand", "p": Vector3(0.0, 5.1, -50.95), "toward": Vector3(0.0, 4.9, -53.9), "reach": 1.8, "view": true, "box": [-0.5, 3.9, -54.4, 0.5, 7.2, -53.4],
		"text": "*No. 368. The Storm.* It goes round to the left hand, as the house does. It was a mill once, for one winter; what came out of it could not be sold as flour.\n\nOne may go the other way about. It is allowed."},
	{"kind": "look", "id": "kindness", "name": "The Kindness", "say": "Look at the white room", "sub": "There is a light on", "p": Vector3(1.0, 6.2, -58.72), "toward": Vector3(1.6, 6.2, -58.95), "reach": 1.5, "box": [1.12, 5.0, -59.02, 2.24, 7.4, -58.88],
		"text": "*No. 369. The Kindness.* White paper, white felt; a bed with the covers turned back, and soup. It is the only warm room between the kitchen and the tower, and it can be seen from the beginning.\n\nOf those who got as far as this in the first year, eleven in twelve slept very well."},
	# the gallery
	{"kind": "look", "id": "odds", "name": "The book", "say": "Look at the sticks", "sub": "Each is half of one", "p": Vector3(-7.55, 6.2, -14.9), "toward": Vector3(-9.36, 6.55, -14.75), "reach": 2.1, "box": [-9.4, 5.98, -16.25, -9.3, 7.35, -13.25],
		"text": "*No. 373.* A stick for every wager, split down the middle: one half to the house, the other to the fool.\n\nThe nail at the top is for people who have bet on themselves. There is no rule against it. There are nine halves on it, and eight are burnt at one end."},
	{"kind": "look", "id": "hook", "name": "The hook", "say": "Look at the windlass", "sub": "Forty ells of rope", "p": Vector3(-7.0, 6.2, -27.1), "toward": Vector3(-7.72, 5.8, -28.4), "reach": 1.9, "box": [-8.15, 5.0, -29.35, -7.28, 5.98, -27.75],
		"text": "*No. 374.* A windlass, and a boat hook with its point turned in. The man who has it has had it for twenty years, and has never asked anybody what happened. He does not care for people who jump.\n\nThe blankets are his own."},
	{"kind": "look", "id": "horns", "name": "Eight horns", "say": "Look at the horns", "sub": "They point at the Dark", "p": Vector3(-7.25, 6.2, -42.6), "toward": Vector3(-6.55, 6.13, -42.4), "reach": 1.8, "box": [-6.75, 5.95, -45.3, -6.2, 6.32, -40.8],
		"text": "*No. 375.* From here one cannot see into the Dark, so one listens, and bets on the bells. The horns were made for a deaf uncle of the Sultan. He is managing without.\n\nThere is a ninth hook, and no horn on it. Somebody hears well enough."},
	{"kind": "look", "id": "alone", "name": "A seat", "say": "Look at the seat", "sub": "There is no lamp here", "p": Vector3(-8.45, 6.1, -54.1), "toward": Vector3(-8.72, 5.35, -55.5), "reach": 1.7, "box": [-9.06, 5.14, -55.9, -8.4, 5.36, -55.1],
		"text": "*No. 376.* One seat, behind a screen, at the end where the lantern does not burn. One sees from it what everybody else sees, and one sees them seeing it.\n\nThe cushion is worn. The broom is always put back, if somebody moves it."},
	# the bell, and the way out
	{"kind": "read", "id": "times", "name": "The board", "say": "Read the board", "sub": "The first of them has signed with a broom", "p": Vector3(-3.2, 6.4, -66.2), "toward": Vector3(-3.35, 6.5, -67.35), "reach": 2.0, "box": [-4.75, 5.7, -67.65, -1.95, 7.32, -67.05], "title": "Who has rung the bell",
		"pages": ["A broom: *thirteen.*\n\nThe mistress of the Long Wall, in her nineteenth year: *nineteen.*\n\nThe same, in her sixtieth: *nineteen.*\n\nA novice of the Veil, with a dog behind him: *twenty-two.*\n\nOne who had bet on himself: *thirty-one.*",
			"The cook, for a wager, with the soup: *fifty-eight,* and none spilt.\n\nA smuggler, by the wrong door: *two hundred and six.*\n\nThe Keeper of the Relics: *three nights.*"],
		"note": "*No. 377.* The first line is older than the board. I have asked whose it is. I was told that it must be somebody who sweeps here."},
	{"kind": "look", "id": "leaned", "name": "Hands", "say": "Look at the wall", "sub": "As high as a chest", "p": Vector3(-5.35, 6.4, -66.0), "toward": Vector3(-6.4, 6.35, -66.2), "reach": 2.2, "box": [-6.42, 5.95, -68.15, -6.37, 6.80, -64.62],
		"text": "In ash, one beside the other, as far as the corner. They are right hands, nearly all of them. The left was holding something shut.\n\nFrom here to the bell it is nine steps. One can see that this has been thought about. Somebody keeps a lamp burning under it."},
	{"kind": "look", "id": "dyed", "name": "Eight belts", "say": "Look at the belts", "sub": "Black", "p": Vector3(3.1, 6.3, -66.45), "toward": Vector3(3.2, 6.3, -67.5), "reach": 2.0, "box": [1.85, 5.5, -67.8, 4.55, 6.74, -67.35],
		"text": "*No. 379.* Eight belts, black. They hung at the other end this morning and were white. Nobody dyes them. Nobody carries them here either; there is one way, and it has been watched.\n\nThe ninth peg is in the middle, and is kept free."},
	{"kind": "look", "id": "mirror", "name": "A mirror", "say": "Look into the mirror", "sub": "Black steel", "p": Vector3(-9.9, 6.4, -63.0), "toward": Vector3(-9.9, 6.55, -64.15), "reach": 1.8, "box": [-10.36, 5.92, -64.2, -9.44, 7.2, -64.12],
		"text": "*No. 378.* Polished black steel, with a basin. One is asked to look at oneself before one goes out among people.\n\nOn the first *Tarsḍē* of the month there is a queue. On the others nobody has got so far."},
	{"kind": "look", "id": "ledge", "name": "A ledge", "say": "Look at the ledge", "sub": "The ninth roll has been begun", "p": Vector3(-8.80, 6.4, -63.05), "toward": Vector3(-8.86, 6.12, -64.06), "reach": 1.8, "box": [-9.29, 5.62, -64.37, -8.43, 6.63, -63.98],
		"text": "Linen, salve, a needle with the thread already in it. All of it stands as high as a chest: nobody who comes in by that door likes to bend.\n\nThe bowl is for teeth. On the first of the year they are given back, to whoever knows his own."},
]

const HINTS := {}

const LIES := [
	["qud", -0.220, 0.497, -9.350, 20.0, "Somebody dropped it here. One would have to stop for it", 1],
	["shoe", -2.450, 2.180, -29.050, 130.0, "One. It is not known whose", 1],
	["dice", -8.14, 5.452, -19.1, 15.0, "Left when somebody fell", 1],
	["tally", -8.160, 5.970, -15.350, 30.0, "On the wrong one", 2],
	["cup", -8.160, 5.430, -33.700, 0.0, "Still warm", 1],
	["apricots", -9.020, 5.750, -47.600, 0.0, "For the Dark. It takes a while", 1],
	["twigs", -8.980, 5.000, -56.350, 40.0, "Off the broom", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "stakes", "p": Vector3(-9.02, 5.0, -16.62), "yaw": 90.0, "w": 0.56, "d": 0.36, "h": 0.38, "name": "The stakes", "sub": "It is not locked. It is counted", "says": "The bank of the book. It has never been robbed; it is a house of thieves, and one has manners.",
		"in": [{"name": "In the coffer", "sub": "Counted this morning", "with": [["qud", 6], ["tally", 2]]}]},
	{"is": "basket", "id": "net", "p": Vector3(-9.02, 5.0, -31.12), "yaw": 90.0, "name": "Out of the net", "sub": "Since the spring", "says": "What was in it when it was last changed. Nobody has asked for any of it.",
		"in": [{"name": "In the basket", "sub": "Singed, most of it", "with": ["shoe", "pin", "letter"]}]},
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


# ------------------------------------------------------------------ the clockwork: what each does at a time t. Nothing else decides it
## the eye: how far open, 0..1. It looks for two breaths, and shuts for one
const EYE_T := 3.2
static func eye(t: float) -> float:
	var u := fposmod(t, EYE_T)
	return smoothstep(0.66, 0.94, u) - smoothstep(3.00, 3.18, u)


## does it see: from a moment after it is open to the moment it begins to shut
static func eye_sees(t: float) -> bool:
	var u := fposmod(t, EYE_T)
	return u > 1.00 and u < 3.02


## the page j (0 the nearest): how far it has turned, 0..1 (half a turn, the other side up). The last of the book turns first, and it comes toward one
const PAGE_T := 3.0
const PAGES := 6
static func page(j: int, t: float) -> float:
	var u := fposmod(t - (PAGES - 1 - j) * 0.20, PAGE_T)
	return smoothstep(0.42, 1.02, u)


static func page_click(j: int, t: float) -> bool:
	return fposmod(t - (PAGES - 1 - j) * 0.20, PAGE_T) < 0.42


static func page_bears(j: int, t: float) -> bool:
	var e := page(j, t)
	return e < 0.10 or e > 0.90


## the fire: is lane (0 west, 1 east), row (0 the nearest, of eight) alight, 0..1
const FIRE_T := 2.3
const FIRE_V := 2.6
const ROWS := 8
static func fire(lane: int, row: int, t: float) -> float:
	var u := fposmod(t - (ROWS - 1 - row) * 0.625 / FIRE_V + lane * FIRE_T * 0.5, FIRE_T)
	return smoothstep(0.0, 0.05, u) * (1.0 - smoothstep(0.36, 0.46, u))


## the kettles: how far off the walk's middle, in radians of their chains
const KETTLE_T := 3.2
const KETTLE_L := 2.55
static func kettle(j: int, t: float) -> float:
	return 0.86 * sin(TAU * (t / KETTLE_T + [0.0, 0.36, 0.12][j]))


## the logs in the dark, nine of them, metres off the middle; the ninth has no bell, and does not go with the others
const LOG_T := 2.4
static func timber(j: int, t: float) -> float:
	return 1.16 * sin(TAU * (t / LOG_T - 0.0262 * j + (0.25 if j == 8 else 0.0)))


static func timber_z(j: int) -> float:
	return -44.90 - 0.40 * j - (0.88 if j == 8 else 0.0)


## the post's three low arms: where they stand, round to the left hand
const ARM_W := 1.9
const ARMS := [0.0, 1.95, 4.20]
static func arms(j: int, t: float) -> float:
	return fposmod(t * ARM_W + float(ARMS[j]), TAU)


## how high the way is at z
static func way_y(z: float) -> float:
	if z >= -7.0:
		return YS[0]
	for j in 7:
		var s: Array = SPAN[j]
		if z <= float(s[0]) and z >= float(s[1]):
			return YS[j]
		if z < float(s[1]) and (j == 6 or z > float(SPAN[j + 1][0])):
			var a := float(s[1]) - (0.45 if j < 6 else 0.05)
			return lerpf(YS[j], YS[j + 1], clampf((a - z) / (1.12 if j < 6 else 2.24), 0.0, 1.0))
	return YS[7]


static func materials(m: Object) -> void:
	m.call("add", "s.rock", BnMats.rock(m, "rock.basalt.titanium", {"tile": 3.4, "tint": Vector3(1.05, 0.98, 0.95), "wet": 0.6, "rime": 0.12, "rough_mul": 0.85}))
	var ice := ShaderMaterial.new()      # (a photograph of ice, laid on a thing one can walk round, was marble)
	ice.shader = load("res://black_ninth/shaders/bn_ice.gdshader")
	m.call("add", "s.ice", {"mat": ice, "gi": Color(0.26, 0.29, 0.30)})
	m.call("add", "s.rime", {"lib": "ice.glacier", "tile": 1.7, "tint": "bcc3c8", "gain": 0.80, "sat": 0.5, "nscale": 0.9, "spec": 0.3})
	var lk := ShaderMaterial.new()      # (the photograph of a lake had its cracks in white ink: marble again)
	lk.shader = load("res://black_ninth/shaders/bn_lake.gdshader")
	m.call("add", "s.lake", {"mat": lk, "gi": Color(0.04, 0.05, 0.055)})
	var fo := lk.duplicate() as ShaderMaterial
	fo.set_shader_parameter("frost", 0.150)
	fo.set_shader_parameter("rough", 0.16)
	m.call("add", "s.floe", {"mat": fo, "gi": Color(0.22, 0.24, 0.26)})
	var fr := ShaderMaterial.new()      # (thin snow, blown over a stone and half gone again)
	fr.shader = load("res://black_ninth/shaders/bn_blot.gdshader")
	for q: Array in [["col", Vector3(0.33, 0.36, 0.40)], ["k", 0.60], ["rough", 0.95], ["spec", 0.15], ["edge", 0.66], ["wob", 1.50], ["grain", 4.6]]:
		fr.set_shader_parameter(q[0], q[1])
	fr.render_priority = 1      # (over what is wet, under what is snow: the three of them lie a millimetre apart)
	m.call("add", "s.frost", {"mat": fr, "gi": Color(0.2, 0.2, 0.2), "cast": false})
	var wt := ShaderMaterial.new()      # (and where it is open: rings, from what drips off the fall)
	wt.shader = load("res://sanctum/shaders/sn_water.gdshader")
	for q: Array in [["deep", Vector3(0.0040, 0.0062, 0.0070)], ["rough", 0.03], ["ripple", 0.016], ["flow", 0.035], ["drop", Vector4(38.0 + 2.55, 44.0 - 39.15, 4.0, 0.075)], ["ring", Vector3(0.23, 4.4, 0.55)], ["ringk", Vector2(26.0, 3.2)]]:
		wt.set_shader_parameter(q[0], q[1])
	m.call("add", "s.pool", {"mat": wt, "gi": Color(0.02, 0.03, 0.03), "cast": false})
	Tread.materials(m)
	Rooms.linen(m)
	var bl := fr.duplicate() as ShaderMaterial      # (what has come through a bandage)
	for q: Array in [["col", Vector3(0.060, 0.0085, 0.0060)], ["k", 0.94], ["rough", 0.85], ["edge", 0.42], ["wob", 0.70], ["grain", 9.0]]:
		bl.set_shader_parameter(q[0], q[1])
	m.call("add", "s.stain", {"mat": bl, "gi": Color(0, 0, 0), "cast": false})
	var pr := ShaderMaterial.new()      # (palms on a wall, in ash)
	pr.shader = load("res://black_ninth/shaders/bn_prints.gdshader")
	m.call("add", "s.ash", {"mat": pr, "gi": Color(0.08, 0.08, 0.08), "cast": false})
	m.call("add", "s.log", {"lib": "wood.timber", "tile": 1.7, "tint": "5e554d", "gain": 0.8, "sat": 0.6, "nscale": 0.5, "calm": 0.4, "macro_k": 0.6, "spec": 0.3})
	m.call("add", "s.path", BnMats.rock(m, "rock.basalt.polygonal", {"tile": 2.3, "tint": Vector3(0.62, 0.60, 0.62), "nscale": 0.7, "wet": 0.35, "worn": 0.25, "rime": 0.10, "rough_mul": 0.9}))
	var fl := ShaderMaterial.new()      # (what runs along a trough of oil: low, red, quick)
	fl.shader = load("res://black_ninth/shaders/bn_flame.gdshader")
	fl.set_shader_parameter("wild", 0.85)
	fl.set_shader_parameter("speed", 1.5)
	fl.set_shader_parameter("core", Vector3(1.7, 0.66, 0.09))
	fl.set_shader_parameter("mid", Vector3(0.66, 0.10, 0.002))
	fl.set_shader_parameter("edge", Vector3(0.22, 0.012, 0.0))
	m.call("add", "s.flame", {"mat": fl, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.42, 0.13), "e": 0.5})
	for j in 4:
		BnMats.page(m, "crs%d" % j, V(2.1, 0.80), [8, 9, 7, 8][j], 11.0 + 9.0 * j, {"on": "bone"})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(1.0, 0.55, -1.9), 0.0])
	z.set_meta("course", {"t": 0.0, "run": false, "t0": 0.0, "falls": 0, "was": Vector3.INF, "stand": -1, "stood": 0.0, "own": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "own_j": -1, "said": 0, "hit": 0.0})
	_cleft(z, k)
	_begin(z, k)
	_ledges(k)
	_nets(k)
	_pit(z, k)
	_blink(z, k)
	_pages(z, k)
	_fire_road(z, k)
	_kettles(z, k)
	_ice(z, k)
	_dark(z, k)
	_storm(z, k)
	_kindness(z, k)
	_bell(z, k)
	_gallery(z, k)
	_lobby(z, k)
	_logic(z)
	_light(z)
	_quiet(z)


## what never stands still throws no shadow (every lamp in reach would draw all its sides anew in every frame), but for the kettles and the
## post's arms: they are seen by the two lamps that draw nothing except what moves
static func _quiet(z: Node3D) -> void:
	for n: Node in z.get_children():
		if not n.has_meta("moves"):
			continue
		var seen := String(n.name).begins_with("Kettle") or String(n.name) == "Storm"
		for c: Node in n.get_children():
			if c is GeometryInstance3D:
				if seen:
					(c as GeometryInstance3D).layers |= Kit.STANDS
				else:
					(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ------------------------------------------------------------------ the rock
static func _cleft(z: Node3D, k: Kit) -> void:
	var o := {"step": 0.62, "amp": 1.0, "size": 5.0, "strata": 1.25, "seed": 41, "body": false}
	# over its head the rock goes back to the hill the cleft is in (bn_land.gd, whose sheet ends in three straight lines round it), and down under that sheet's edge
	var brow := func(east_west: bool, at: Array) -> Callable:
		return func(p: Vector3) -> Array:
			var r: Array = []
			for j in 3:
				var q := W(at[j], 0, p.z) if east_west else W(p.x, 0, at[j])
				q.y = Land.ground(q.x + 38.0, q.z + 44.0) + 5.0 + float([0.20, 0.12, -0.5][j])
				r.append(q)
			return r
	# the east wall, all the way; it comes in overhead, till there is a strip of sky
	var east := Crag.wall(k, "s.rock", PackedVector2Array([V(6.5, 0.4), V(6.2, -7.0), V(5.8, -13.0), V(6.7, -21.0), V(5.7, -29.0), V(6.5, -37.0), V(6.0, -45.0), V(6.7, -53.0), V(6.3, -61.0), V(6.9, -69.5)]), PIT, RIM, o.merged({"at": V(0, -34), "lean": 0.085, "foot": 0.8, "ledges": [-1.5, 6.5, 11.0], "brow": brow.call(true, [6.25, 6.9, 7.8])}, true))
	# the west: below the gallery, and above its roof
	var west := Crag.wall(k, "s.rock", PackedVector2Array([V(-5.9, -6.6), V(-6.3, -13.0), V(-5.7, -22.0), V(-6.5, -31.0), V(-5.9, -39.0), V(-6.6, -47.0), V(-6.1, -59.0)]), PIT, 4.78, o.merged({"at": V(0, -34), "seed": 97, "lean": 0.0, "foot": 0.8, "amp": 0.8, "ledges": [-1.5], "lid": 0.8}, true))
	Crag.wall(k, "s.rock", PackedVector2Array([V(-6.9, -6.0), V(-6.7, -14.0), V(-7.0, -24.0), V(-6.6, -36.0), V(-7.0, -48.0), V(-6.7, -60.0), V(-7.1, -69.5)]), 8.55, RIM, o.merged({"at": V(0, -34), "seed": 23, "lean": 0.26, "amp": 1.1, "foot": -0.9, "ledges": [11.0], "brow": brow.call(true, [-6.05, -6.7, -7.6])}, true))
	# the north end
	var north := Crag.wall(k, "s.rock", PackedVector2Array([V(7.6, -68.4), V(3.0, -69.0), V(-2.0, -68.5), V(-7.6, -69.0)]), 4.9, RIM, o.merged({"at": V(0, -34), "seed": 61, "lean": 0.10, "amp": 1.2, "foot": 0.5, "brow": brow.call(false, [-68.65, -69.3, -70.2])}, true))
	k.set_meta("rock", {"e": east, "w": west})
	# what one can lay a hand on, and only that: as high as a man over the way that goes by beside it (the rock comes a metre and more out of the line it was laid along)
	Crag.lining(k, east, V(-1, 0), func(p: Vector3) -> Vector2: return V(way_y(p.z) - 0.4, way_y(p.z) + 2.2))
	Crag.lining(k, west, V(1, 0), func(p: Vector3) -> Vector2: return V(way_y(p.z) - 0.4, minf(way_y(p.z) + 2.2, 4.70)))
	Crag.lining(k, north, V(0, 1), func(_p: Vector3) -> Vector2: return V(4.8, 7.2))
	# (seen from outside there is nothing behind them yet: they throw their shadow with boxes)
	var cast: Array = z.get("cast_only")
	cast.append([Transform3D(Basis.IDENTITY, W(8.6, 4.6, -34.0)), W(3.0, 22.0, 72.0)])
	cast.append([Transform3D(Basis.IDENTITY, W(-11.2, 4.6, -34.0)), W(3.0, 22.0, 72.0)])
	for q: Array in [[6.15, 7.4, -7.0, -0.6, 0.5, 5.0], [6.0, 7.4, -68.6, -56.2, 3.6, 9.0], [-6.4, 6.6, -69.8, -68.05, 5.0, 9.0]]:
		k.sol_box(q[0], q[4], q[2], q[1], q[5], q[3])


## the floor of the cleft: cinders, and down the middle of them what is burning
static func _pit(z: Node3D, k: Kit) -> void:
	for q: Array in [[-7.0, -36.6], [-42.4, -56.6]]:
		k.quad("n.cinder", W(-7, PIT + 0.1, q[0]), W(7, PIT + 0.1, q[0]), W(7, PIT + 0.1, q[1]), W(-7, PIT + 0.1, q[1]), Vector3.UP)
	k.sol_floor(rect(-7.0, -57.0, 7.0, -6.5), PIT + 0.1, 0.5)
	for q: Array in [[-8.6, -35.6, 0], [-43.6, -55.8, 40]]:      # a bed of embers that wanders
		var rows: Array = []
		var n := int(absf(float(q[1]) - float(q[0])) / 0.7)
		for r in n + 1:
			var zz := lerpf(q[0], q[1], r / float(n))
			var cx := 1.3 * sin(zz * 0.31) + 0.6 * sin(zz * 0.83 + 1.0)
			var hw := 1.15 + 0.55 * sin(zz * 0.9 + int(q[2])) + 0.3 * sin(zz * 2.3)
			var row := PackedVector3Array()
			for c in 9:
				var u := c / 8.0 * 2.0 - 1.0
				row.append(W(cx + u * hw, PIT + 0.06 + 0.42 * (1.0 - u * u) + 0.10 * sin(zz * 3.0 + u * 4.0), zz))
			rows.append(row)
		k.sheet("g.ember", rows, false, 1.0)
		for j in int(n / 1.4):
			var zz := lerpf(float(q[0]) - 0.8, float(q[1]) + 0.8, P.h1(j, 31 + int(q[2])))
			var cx := 1.3 * sin(zz * 0.31) + 0.6 * sin(zz * 0.83 + 1.0)
			var a := P.h1(j, 32) * TAU
			var l := 0.9 + 0.8 * P.h1(j, 33)
			var d := W(cos(a), 0.12, sin(a)) * l * 0.5
			var c := W(cx + (P.h1(j, 34) - 0.5) * 2.4, PIT + 0.42 + 0.15 * P.h1(j, 35), zz)
			k.tube("n.tar", PackedVector3Array([c - d, c + W(0, 0.05, 0), c + d]), [0.11, 0.14, 0.09], 7, true)
	var fl: Array = []
	for j in 15:
		var zz := -9.0 - 2.0 * j if j < 13 else -46.0 - 7.0 * (j - 13)
		if j >= 13:
			zz = [-45.6, -49.6][j - 13]
		var cx := 1.3 * sin(zz * 0.31) + 0.6 * sin(zz * 0.83 + 1.0)
		var h := 1.5 + 1.5 * P.h1(j, 41)
		for s: float in [-0.42, 0.30]:
			k.put(O.flame(k, 0.34, 1.0, "flame.b"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h * (1.0 if s < 0.0 else 0.72)), W(cx + s * h * 0.6, PIT + 0.35, zz + s * 0.8)))
		fl.append(zz)
	# thorns up the walls, where one would otherwise be tempted to hold on
	var th := k.part("thorn", 34.0)
	A.quill(th, 0.62, 0.020)
	for j in 150:
		var s := -1.0 if j % 2 == 0 else 1.0
		var zz := -7.6 - 48.0 * P.h1(j, 51)
		var y := -3.6 + 5.2 * P.h1(j, 52)
		if zz < -36.0 and zz > -43.0:
			continue
		var d := W(-s, 0.35 + 0.5 * P.h1(j, 53), 0.7 * (P.h1(j, 54) - 0.5)).normalized()
		k.put("thorn", Transform3D(Basis(Quaternion(Vector3.RIGHT, d)).scaled(Vector3.ONE * (0.7 + 0.9 * P.h1(j, 55))), W(s * (5.75 - 0.35 * P.h1(j, 56)), y, zz)))


## ice: what hangs from an edge (a to b), so many, so long at the most
static func icicles(k: Kit, a: Vector3, b: Vector3, n: int, long: float, seed: int) -> void:
	for t in 3:
		var nm := "icicle%d" % t
		if not k.has_part(nm):
			var p := k.part(nm, 45.0)
			var pr := PackedVector2Array()
			for j in 8:
				var u := j / 7.0
				pr.append(V(0.040 * pow(1.0 - u, 0.8) * (1.0 + 0.16 * sin(j * 2.3 + t * 2.0)) + 0.001, -u))
			pr.append(V(0.0, -1.03))
			pr.reverse()
			p.lathe("s.ice", pr, 7)
	for j in n:
		var u := (j + P.h1(j, seed)) / n
		var l := long * (0.25 + 0.75 * pow(P.h1(j, seed + 1), 2.0))
		k.put("icicle%d" % (j % 3), Transform3D(Basis(Vector3.UP, j * 1.7).scaled(W(0.6 + l * 0.5, l, 0.6 + l * 0.5)), a.lerp(b, u) + W(0, 0.02, 0)))


## how far out (|x|) the drawn rock stands at a place, east (s 1) or west (s -1), by the rows it was laid with
static func rock_x(k: Kit, s: float, y: float, zz: float) -> float:
	var rows: Array = (k.get_meta("rock") as Dictionary)["e" if s > 0.0 else "w"]
	var r := 0
	while r < rows.size() - 2 and (rows[r + 1] as PackedVector3Array)[0].y < y:
		r += 1
	var at := PackedFloat32Array()
	for q: int in [r, r + 1]:
		var row: PackedVector3Array = rows[q]
		var c := 0
		while c < row.size() - 2 and row[c + 1].z > zz:      # (they run north)
			c += 1
		at.append(lerpf(row[c].x, row[c + 1].x, clampf((zz - row[c].z) / (row[c + 1].z - row[c].z), 0.0, 1.0)))
	var y0 := (rows[r] as PackedVector3Array)[0].y
	var y1 := (rows[r + 1] as PackedVector3Array)[0].y
	return absf(lerpf(at[0], at[1], clampf((y - y0) / maxf(y1 - y0, 1e-5), 0.0, 1.0)))


## (x: where it stands out farthest within a square of 2 r round that place; y: where least)
static func face(k: Kit, s: float, y: float, zz: float, r: float) -> Vector2:
	var o := Vector2(1e9, 0.0)
	for a: float in [-r, 0.0, r]:
		for b: float in [-r, 0.0, r]:
			var x := rock_x(k, s, y + a, zz + b)
			o = Vector2(minf(o.x, x), maxf(o.y, x))
	return o


## a jar's side through these points, without a corner in it: n pieces between each two
static func _belly(p: PackedVector2Array, n: int) -> PackedVector2Array:
	var o := PackedVector2Array([p[0]])
	for j in p.size() - 1:
		var a := p[maxi(j - 1, 0)]
		var d := p[mini(j + 2, p.size() - 1)]
		for c in range(1, n + 1):
			o.append(p[j].cubic_interpolate(p[j + 1], a, d, c / float(n)))
	return o


## a corbel, seen from the side: its top at the origin, out along x so far, two rolls of it; `hw` half its width. It goes into the rock behind it
static func corbel(k: Kit, key: String, out: float, h: float, hw: float) -> void:
	var p := PackedVector2Array([V(-0.55, 0.0), V(out, 0.0)])
	for j in 6:
		var t := PI * 0.5 * j / 5.0
		p.append(V(out * 0.57 + out * 0.43 * cos(t), -h * 0.14 - h * 0.33 * sin(t)))
	for j in 6:
		var t := PI * 0.5 * j / 5.0
		p.append(V(out * 0.05 + out * 0.50 * cos(t), -h * 0.55 - h * 0.45 * sin(t)))
	p.append(V(-0.55, -h))
	O.slab(k, key, p, -hw, hw)


## ROCK THAT CLOSES ROUND SOMETHING (part): round a hole 0.155 through its half, whose axis is z, the rock's foremost point z 0 and the cleft toward +z: a rough lip, and from it back into whatever
## the rock does there, over sixty centimetres
static func _collar(k: Kit, v: int) -> String:
	var nm := "collar%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		var prof := [V(0.155, -0.02), V(0.163, 0.085), V(0.212, 0.125), V(0.325, 0.100), V(0.470, 0.030), V(0.660, -0.120), V(0.900, -0.420)]
		for r in prof.size():
			var row := PackedVector3Array()
			for b in 25:
				var a := TAU * (b % 24) / 24.0
				var e := 0.0 if r < 2 else 0.50 * sin(a * 3.0 + v * 2.1) + 0.35 * sin(a * 5.0 + v * 4.7 + r * 0.9) + 0.9 * (P.h1(b % 24, 700 + v * 10 + r) - 0.5)
				var q: Vector2 = prof[r]
				row.append(W(cos(a) * q.x * (1.0 + 0.13 * e), sin(a) * q.x * (1.0 + 0.13 * e), q.y + 0.040 * e))
			rows.append(row)
		p.sheet("s.rock", rows, true, -1.0)
	return nm


## A LOG LET INTO THE ROCK (part; for a log 0.15 through its half): its middle the origin, the rock's face z 0, the cleft toward +z. The rock closes round it (_collar); a corbel stands out under
## it; and two wedges are driven in over it
static func _shoe(k: Kit) -> String:
	if k.has_part("shoe"):
		return "shoe"
	var p := k.part("shoe", 0.0)
	var a := 0.150
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(0, -a - 0.004, 0)))
	corbel(p, "n.cut", 0.42, 0.34, a + 0.02)
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO))
	for q: Array in [[-0.082, -0.010, 0.26], [0.008, 0.076, 0.20]]:
		O.slab(p, "n.pale", PackedVector2Array([V(-0.10, a - 0.012), V(q[2], a - 0.012), V(q[2], a + 0.058), V(-0.10, a + 0.030)]), q[0], q[1])
	p.pop()
	return "shoe"


## a trunk from wall to wall, forty centimetres into either
static func trunk(k: Kit, z: float, y: float, r := 0.14, x0 := -6.6, x1 := 6.6, seed := 0) -> void:
	x1 += 1.3
	if y < 4.3:      # (over that there is the gallery)
		x0 -= 0.9
	var at := func(x: float) -> Vector3:
		var u := (x - x0) / (x1 - x0)
		return W(x, y + 0.05 * sin(u * 5.0 + seed) - 0.03 * sin(u * PI), z + 0.05 * sin(u * 4.0 + seed * 2.0))
	var ends := PackedFloat32Array([x0, x1])
	for s: float in [-1.0, 1.0]:
		if s < 0.0 and y > 4.3:
			continue
		var f := face(k, s, y, z, r + 0.20)
		var x := s * f.x
		var c: Vector3 = at.call(x)
		ends[0 if s < 0.0 else 1] = s * (f.y + 0.40)
		var fit := Vector3.ONE * r * lerpf(1.12, 0.90, (x - x0) / (x1 - x0)) / 0.15
		var turn := Basis(Vector3.UP, -s * PI * 0.5)
		k.put(_shoe(k), Transform3D(turn.scaled(fit), c))
		k.put(_collar(k, absi(int(z * 3.0) + int(s)) % 4), Transform3D(turn.scaled(fit), c))
		if P.h1(absi(int(z * 7.0)), 90 + int(s)) > 0.4:
			icicles(k, c + W(-s * 0.36, -0.26, -0.16), c + W(-s * 0.36, -0.26, 0.16), 3, 0.42, 91 + absi(int(z * 3.0)))
	var pts := PackedVector3Array()
	var rs: Array = []
	for j in 9:
		var x := lerpf(ends[0], ends[1], j / 8.0)
		pts.append(at.call(x))
		rs.append(r * lerpf(1.12, 0.90, (x - x0) / (x1 - x0)))
	k.tube("s.log", pts, rs, 9, true)


# ------------------------------------------------------------------ the beginning, and the stair to the gallery
static func _begin(z: Node3D, k: Kit) -> void:
	var y := 0.5
	k.flat("f.yard", rect(-5.0, -7.0, 6.6, S0), y)
	k.sol_floor(rect(-5.0, -7.0, 6.6, S0), y, 0.6)
	Crag.wall(k, "s.rock", PackedVector2Array([V(-6.6, -6.95), V(-2.0, -7.02), V(2.0, -6.98), V(6.9, -7.0)]), PIT, y - 0.07, {"at": V(0, -34), "step": 0.55, "amp": 0.6, "size": 3.0, "seed": 7, "body": false, "foot": 0.6, "lid": true})
	k.bx("n.bas", -5.0, y - 0.16, -7.10, 6.4, y + 0.012, -6.72, 0.02, "s")
	# the house's own wall, with the door out of the hall
	k.wall("n.wall", V(6.6, S0), V(-5.0, S0), 0.3, y, 13.0, [{"s": 5.6, "w": 2.4, "h": 3.0, "y": y, "deep": 0.02}], {"at": V(0, -5), "revkey": "n.lac", "sillkey": "f.yard"})
	k.wall("n.wall", V(-5.0, S0), V(-5.0, -7.75), 0.4, y, 13.0, [{"s": 6.0, "w": 1.2, "h": 2.4, "y": 5.0, "deep": 0.02}], {"at": V(0, -5), "revkey": "n.lac", "sillkey": "f.board"})
	k.wall("n.wall", V(-4.6, -7.75), V(-6.7, -7.75), 0.3, PIT, 13.0, [], {"at": V(-5, -20)})
	k.quad("n.wall", W(-6.7, 4.9, -7.75), W(-6.7, 4.9, -7.40), W(-6.7, 13.0, -7.40), W(-6.7, 13.0, -7.75), Vector3.LEFT)
	k.sb("n.wall", -5.0, PIT, -7.75, -4.6, 13.0, -7.02, 0.0, "tbn")
	k.bx("n.slate", -5.2, 13.0, -7.95, 6.8, 13.16, S0 + 0.3, 0.02)
	k.push(k.at(W(1.0, y, S0), PI))
	O.frame(k, 2.4, 3.0, {"hue": "none", "cloth": false})
	k.pop()
	# up to the gallery: along the west wall to the corner, and back above it
	k.push(k.at(W(-3.30, y, -6.50), PI))
	k.stair("n.bas", 0.0, 0.0, 0.0, 1.10, 0.15517, 0.29, 15)
	k.pop()
	k.sb("n.bas", -5.0, y, -2.15, -2.75, y + 2.3276, S0, 0.012, "nws")
	k.stair("n.bas", -4.425, y + 2.3276, -2.15, 1.15, 0.15517, 0.29, 14)
	k.sb("n.bas", -5.0, y, -6.21, -3.85, y + 2.32, -2.15, 0.0, "tbws")
	k.sb("n.bas", -5.0, 4.66, -7.40, -3.85, 5.0, -6.21, 0.012, "w")
	k.sb("n.bas", -5.0, y, -7.02, -3.85, 4.67, -6.21, 0.0, "tbw")
	O.slope(k, W(-2.79, y, -6.50), W(-2.79, y + 2.3276, -2.15), {})
	O.slope(k, W(-3.90, y + 2.3276, -2.15), W(-3.90, 5.0, -6.21), {})
	O.rail(k, V(-2.79, -2.15), V(-2.79, S0 - 0.05), y + 2.3276, {"no_first": true})
	O.rail(k, V(-3.90, -6.21), V(-3.90, -7.36), 5.0, {"no_first": true})
	O.rail(k, V(-3.90, -7.36), V(-4.95, -7.36), 5.0, {"no_first": true})
	k.flat("f.board", rect(-6.6, -7.40, -5.0, -6.20), 5.0)
	k.sol_floor(rect(-9.4, -7.40, -5.0, -6.20), 5.0, 0.3)
	for zz: float in [-7.40, -6.20]:
		var s := 1.0 if zz < -7.0 else -1.0
		k.quad("n.wash", W(-6.7, 5.0, zz), W(-5.0, 5.0, zz), W(-5.0, 7.4, zz), W(-6.7, 7.4, zz), W(0, 0, s))
		k.sol_box(-6.7, 5.0, minf(zz, zz - s * 0.4), -5.0, 7.4, maxf(zz, zz - s * 0.4))
	k.quad("n.lac", W(-6.7, 7.4, -7.40), W(-5.0, 7.4, -7.40), W(-5.0, 7.4, -6.20), W(-6.7, 7.4, -6.20), Vector3.DOWN)
	k.put(O.lantern(k, 0.12, 0.15, 0.34, "p.oil"), k.at(W(-5.42, 7.4, -6.80)))
	# and one over its foot, on an iron arm out of the landing
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-3.90, 4.36, -6.80), W(-3.28, 4.46, -6.80), W(-3.28, 4.30, -6.80)]), 0.08, 4), 0.013, 6)
	k.put(O.lantern(k, 0.30, 0.13, 0.30, "p.oil"), k.at(W(-3.28, 4.33, -6.80)))
	k.quad("n.giltb", W(-2.746, y + 0.13, -6.50), W(-2.746, y + 2.46, -2.15), W(-2.746, y + 2.476, -2.15), W(-2.746, y + 0.146, -6.50), Vector3.RIGHT)
	Tread.way(k, PackedVector2Array([V(0.9, -0.95), V(1.1, -3.4), V(1.0, -6.7)]), y)
	Tread.way(k, PackedVector2Array([V(0.6, -1.6), V(-1.8, -3.4), V(-2.9, -6.2), V(-3.3, -6.9)]), y)
	Tread.corner(k, V(6.35, S0 - 0.02), -1.6, -1.1, y)
	# the line: a black cord on two iron pins, and the rules beside it
	for x: float in [-2.2, 2.6]:
		k.lathe_at("n.iron", V(x, -6.82), PackedVector2Array([V(0.09, y), V(0.09, y + 0.03), V(0.022, y + 0.05), V(0.018, y + 0.16), V(0.030, y + 0.18), V(0.0, y + 0.21)]), 12)
	k.tube("n.ropek", PackedVector3Array([W(-2.2, y + 0.14, -6.82), W(-1.2, y + 0.02, -6.84), W(0.2, y + 0.012, -6.80), W(1.6, y + 0.02, -6.83), W(2.6, y + 0.14, -6.82)]), 0.010, 6)
	O.brazier(k, W(4.55, y, -5.6), 0.40, 0.80)
	# eight belts that nobody has dyed, on their pegs; who leaves one takes it back at the other end. The ninth peg is empty
	k.push(k.at(W(4.35, y, S0), PI))
	k.bx("n.lac", -1.15, 1.56, 0.0, 1.15, 1.70, 0.04, 0.008, "n")
	k.bx("n.giltb", -1.15, 1.625, 0.04, 1.15, 1.635, 0.044, 0.0, "n")
	for j in 9:
		var x := 1.0 - 0.25 * j
		k.lathe_z("n.iron", W(x, 1.63, 0.12), 0.010, 0.09, 8)
		if j < 8:
			_belt(k, x, "c.wool", 0.62 + 0.10 * P.h1(j, 61))
	k.pop()
	k.push(k.at(W(-0.95, y, S0 + 0.0), PI))
	k.panel(BnMats.page(z.get("mats"), "rules", V(0.70, 1.10), 9, 71.0, {"on": "wood"}), W(-0.35, 1.05, 0.045), W(0.35, 1.05, 0.045), W(0.35, 2.15, 0.045), W(-0.35, 2.15, 0.045), Vector3.BACK)
	k.bx("n.lac", -0.40, 1.00, 0.0, 0.40, 2.20, 0.040, 0.01, "n")
	k.pop()
	icicles(k, W(-4.9, 13.0, -7.9), W(6.4, 13.0, -7.9), 26, 0.9, 71)
	_glass(z, k, W(3.45, y, -6.25))


## the sandglass by the rope: a minute of black sand. It turns itself over when somebody steps across
const GLASS_SECS := 60.0
static func _glass(z: Node3D, k: Kit, at: Vector3) -> void:
	k.push(k.at(at))
	k.bx("n.bas", -0.30, 0.0, -0.17, 0.30, 0.09, 0.17, 0.014)
	for s: float in [-1.0, 1.0]:
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(s * 0.24, 0.06, 0), W(s * 0.27, 0.70, 0), W(s * 0.27, 1.06, 0)]), 0.10, 4), 0.017, 8, true)
		k.lathe_z("n.giltb", W(s * 0.27, 1.06, -0.020), 0.034, 0.040, 12, true)
	k.sol_box(-0.32, 0.0, -0.20, 0.32, 1.5, 0.20)
	k.pop()
	var bulb := PackedVector2Array([V(0.012, 0.0), V(0.016, 0.022), V(0.060, 0.070), V(0.112, 0.130), V(0.134, 0.205), V(0.126, 0.280), V(0.090, 0.330)])
	var f := Kit.new()
	for e: float in [0.0, PI]:
		f.push(Transform3D(Basis(Vector3.RIGHT, e), Vector3.ZERO))
		f.lathe("glass", bulb, 22)
		f.lathe("n.brz", PackedVector2Array([V(0.155, 0.332), V(0.163, 0.340), V(0.163, 0.352), V(0.155, 0.360), V(0.0, 0.362)]), 24)
		f.lathe("n.brz", PackedVector2Array([V(0.0, 0.332), V(0.155, 0.332)]), 24, 0.0, TAU, true)
		f.pop()
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		f.tube("n.brz", PackedVector3Array([W(cos(a) * 0.146, -0.335, sin(a) * 0.146), W(cos(a) * 0.146, 0.335, sin(a) * 0.146)]), 0.0075, 6)
	f.tube("n.iron", PackedVector3Array([W(-0.27, 0, 0), W(-0.02, 0, 0)]), 0.010, 6)
	f.tube("n.iron", PackedVector3Array([W(0.02, 0, 0), W(0.27, 0, 0)]), 0.010, 6)
	var home := at + W(0, 1.06, 0)
	var frame: Node3D = z.call("mover", "Glass", f, Transform3D(Basis.IDENTITY, home))
	var up := Kit.new()      # what is still above, its foot in the neck; and what has come down, its foot on the plate
	up.lathe("n.cinder", PackedVector2Array([V(0.0, 0.004), V(0.010, 0.022), V(0.055, 0.072), V(0.106, 0.132), V(0.127, 0.205), V(0.0, 0.200)]), 18)
	var dn := Kit.new()
	dn.lathe("n.cinder", PackedVector2Array([V(0.084, 0.0), V(0.120, 0.050), V(0.127, 0.095), V(0.0, 0.165)]), 18)
	var hi: Node3D = z.call("mover", "SandAbove", up, Transform3D(Basis.IDENTITY, home))
	var lo: Node3D = z.call("mover", "SandBelow", dn, Transform3D(Basis.IDENTITY, home + W(0, -0.330, 0)))
	var th := Kit.new()
	th.tube("n.cinder", PackedVector3Array([W(0, 0.01, 0), W(0, -0.315, 0)]), 0.0028, 5)
	var fall: Node3D = z.call("mover", "SandFalls", th, Transform3D(Basis.IDENTITY, home))
	var st := _st(z)
	st["turned"] = -1.0e9
	z.call("tick", func(_dt: float) -> void:
		var t := float(st["t"]) - float(st["turned"])
		var e := smoothstep(0.0, 0.75, t)
		frame.rotation.x = PI * e
		var left := clampf(1.0 - (t - 0.75) / GLASS_SECS, 0.0, 1.0)
		hi.visible = e >= 1.0 and left > 0.01
		lo.visible = (e >= 1.0 and left < 0.99) or e <= 0.0
		fall.visible = e >= 1.0 and left > 0.0
		if hi.visible:
			hi.scale = W(1, 1, 1) * maxf(0.05, pow(left, 0.36))
		if lo.visible:
			var h := maxf(0.04, pow(1.0 - left, 0.6))
			lo.scale = W(lerpf(0.72, 1.0, h), h, lerpf(0.72, 1.0, h)))


## the seven stacks of rock that stand in the pit, and the steps up each
static func _ledges(k: Kit) -> void:
	for j in 6:
		var zs: float = SPAN[j][1]
		var ze: float = SPAN[j + 1][0]
		var a: float = [-1.45, -1.2, 1.2, -1.4, 0.8, -1.9][j]
		var b: float = CXS[j + 1]
		var x0 := minf(a, b) - 1.65
		var x1 := maxf(a, b) + 1.65
		var y0: float = YS[j]
		var y1: float = YS[j + 1]
		var dam := j == 3 or j == 4
		if dam:      # these two hold the water, and go from wall to wall
			x0 = -6.7
			x1 = 6.9
		k.flat("s.path", rect(x0 - 0.05, zs - 0.62, x1 + 0.05, zs + 0.0), y0)
		k.stair("n.bas", (x0 + x1) * 0.5, y0, zs - 0.45, x1 - x0, 0.14, 0.28, 4)
		k.flat("s.path", rect(x0 - 0.05, ze, x1 + 0.05, zs - 1.576), y1)
		for c in 5 if not dam else 13:      # thin snow, where nobody treads: blown over the stone, and never over its edge
			var u := (c + 0.5) / (5.0 if not dam else 13.0)
			var x := lerpf(x0 + 0.15, x1 - 0.15, u) + 0.3 * (P.h1(c, 340 + j) - 0.5)
			if absf(x - a) < 0.75 and absf(x - b) < 0.75 or P.h1(c, 344 + j) < 0.30:
				continue
			var zb := ze + (0.16 if j == 5 else 0.0)      # (the last of them ends at the sill of the storm)
			var zc := lerpf(zb + 0.34, zs - 1.576 - 0.34, P.h1(c, 341 + j))
			var rr := minf(zc - zb, zs - 1.576 - zc) - 0.02
			var sx := lerpf(1.3, 2.4, P.h1(c, 342 + j))
			if x - rr * sx > x0 and x + rr * sx < x1:
				Tread.blot(k, V(x, zc), rr, y1 + 0.002 + 0.0007 * c, "s.frost", sx)
		if dam:      # (and a little of the real thing at both its ends, against the rock)
			_drift(k, W(-5.75 + 0.2 * j, y1, ze + 0.42), 0.40, 0.09)
			_drift(k, W(5.30 - 0.2 * j, y1, zs - 1.95), 0.34, 0.07)
		k.bx("n.rub", x0 - 0.02, y0 - 0.3, ze, x1 + 0.02, y1 - 0.005, zs - 1.50, 0.02, "ts")
		k.sol_box(x0, y0 - 3.0, ze, x1, y1, zs - 1.57)
		k.sol_box(x0, y0 - 3.0, zs - 1.57, x1, y0, zs)
		var o := {"step": 0.55, "amp": 0.55, "size": 2.6, "seed": 200 + j * 11, "body": false, "foot": 1.0, "strata": 0.9, "lid": true}
		if dam:
			Crag.wall(k, "s.rock", PackedVector2Array([V(x0 - 0.5, zs - 0.12), V((x0 + x1) * 0.5, zs - 0.05), V(x1 + 0.5, zs - 0.12)]), PIT, y0 - 0.02, o.merged({"at": V(0, 60)}, true))
			Crag.wall(k, "s.rock", PackedVector2Array([V(x0 - 0.5, ze + 0.12), V((x0 + x1) * 0.5, ze + 0.05), V(x1 + 0.5, ze + 0.12)]), PIT, y1 - 0.02, o.merged({"at": V(0, -160), "seed": 201 + j * 11}, true))
		else:      # (one skin all round it: four faces that only met at their ends were open at every corner)
			var xm := (x0 + x1) * 0.5
			var round_ := Crag.rounded(PackedVector2Array([V(xm, zs - 0.06), V(x1 - 0.02, zs - 0.06), V(x1 - 0.02, ze + 0.02), V(x0 + 0.02, ze + 0.02), V(x0 + 0.02, zs - 0.06), V(xm, zs - 0.06)]), 0.40)
			Crag.wall(k, "s.rock", round_, PIT, y1 - 0.02, o.merged({"outside": true, "step": 0.45, "head": func(p: Vector2) -> float: return lerpf(y1, y0, smoothstep(ze + 0.2, ze + 0.8, p.y)) - 0.02}, true))
		icicles(k, W(x0, y0 - 0.05, zs + 0.16), W(x1, y0 - 0.05, zs + 0.16), 9 if not dam else 24, 0.8, 80 + j)


## what is stretched under it all
static func _nets(k: Kit) -> void:
	for q: Array in [[-7.3, -36.2], [-43.2, -56.3]]:
		var rows: Array = []
		var n := int((float(q[0]) - float(q[1])) / 0.9)
		for r in n + 1:
			var zz := lerpf(q[0], q[1], r / float(n))
			var row := PackedVector3Array()
			for c in 13:
				var u := c / 12.0 * 2.0 - 1.0
				row.append(W(u * 5.7, net_y(zz) + 0.75 * u * u + 0.10 * sin(zz * 1.3 + u * 3.0), zz))
			rows.append(row)
		k.sheet("x.net", rows, false, 1.0, true)
		for c: int in [0, 6, 12]:
			var pts := PackedVector3Array()
			for r in n + 1:
				pts.append(rows[r][c])
			k.tube("n.rope", pts, 0.022, 5)
		for r in range(0, n + 1, 4):
			k.tube("n.rope", rows[r], 0.016, 5)


static func net_y(z: float) -> float:
	return way_y(z) - 3.55


# ------------------------------------------------------------------ 1. the Blink
static func _st(z: Node3D) -> Dictionary:
	return z.get_meta("course")


static func _me(z: Node3D) -> Vector3:
	return z.transform.affine_inverse() * ((z.get("host") as Node).get("walker") as Node3D).global_position


## planks laid side by side along z over a frame: x0..x1, z0 (south)..z1, their top at y
static func _boards(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float, seed := 0, solid := true) -> void:
	var n := maxi(2, int(roundf((x1 - x0) / 0.25)))
	var w := (x1 - x0) / n
	for j in n:
		var a := 0.10 * (P.h1(j, 300 + seed) - 0.3)
		var b := 0.10 * (P.h1(j, 310 + seed) - 0.3)
		var d := 0.006 * P.h1(j, 320 + seed)
		k.bx("s.log", x0 + w * j + 0.006, y - 0.055 - d, z1 - b, x0 + w * (j + 1) - 0.006, y - d, z0 + a, 0.008)
	for t: float in [0.12, 0.88]:
		var zz := lerpf(z0, z1, t)
		k.bx("s.log", x0 - 0.08, y - 0.15, zz - 0.055, x1 + 0.08, y - 0.055, zz + 0.055, 0.010)
	if solid:
		k.sol_box(x0, y - 0.20, z1, x1, y, z0)


static func _blink(z: Node3D, k: Kit) -> void:
	var y: float = YS[0]
	for j in 3:
		var q: Array = PLANKS[j]
		_boards(k, q[0], q[1], q[2], q[3], y, j)
	for q: Array in [[-7.55, 0], [-9.35, 1], [-11.25, 2]]:
		trunk(k, q[0], y - 0.30, 0.15, -6.4, 6.5, q[1])
	# the eye: a ball of bone and glass in two lids of iron, on a chain from a trunk between the walls
	trunk(k, EYE.z - 0.05, 6.95, 0.17, -6.66, 6.3, 9)
	var zp := EYE.z - 0.05
	k.sb("n.lac", -6.76, 5.0, zp - 0.10, -6.57, 8.36, zp + 0.10, 0.012)      # (a post more in the gallery's row, with a housing for its end and a knee under it)
	k.bx("n.lac", -6.86, 6.66, zp - 0.27, -6.46, 7.24, zp + 0.27, 0.025)
	for yy: float in [6.72, 7.18]:
		k.bx("n.giltb", -6.462, yy - 0.006, zp - 0.24, -6.455, yy + 0.006, zp + 0.24)
	k.tube("n.lac", PackedVector3Array([W(-6.62, 5.96, zp), W(-6.10, 6.30, zp), W(-5.72, 6.78, zp)]), [0.075, 0.070, 0.060], 8, true)
	k.tube("n.iron", PackedVector3Array(range(13).map(func(j: int) -> Vector3: return W(-6.36, 6.965 + 0.202 * cos(TAU * j / 12.0), zp + 0.03 + 0.202 * sin(TAU * j / 12.0)))), 0.016, 6)
	var e := Kit.new()
	var ball := PackedVector2Array()
	for j in 19:
		var a := PI * j / 18.0
		ball.append(V(0.80 * sin(a), -0.80 * cos(a)))
	e.lathe("n.white", ball, 40)
	e.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (its front is +z)
	for q: Array in [["n.ox", 0.44, 0.46, 0.012], ["n.giltb", 0.40, 0.44, 0.022], ["g.oil", 0.10, 0.40, 0.018]]:
		var rows: Array = []
		for r in 5:
			var rr := lerpf(q[1], q[2], r / 4.0)
			var row := PackedVector3Array()
			for c in 41:
				var a := TAU * c / 40.0
				row.append(W(cos(a) * rr, sqrt(maxf(0.0, 0.64 - rr * rr)) + float(q[3]), sin(a) * rr))
			rows.append(row)
		e.sheet(q[0], rows, false, 1.0, true)
	for j in 24:      # the iris is spoked with iron; the pupil is a slit
		e.push(Transform3D(Basis(Vector3.UP, TAU * j / 24.0), Vector3.ZERO))
		e.bx("n.iron", -0.006, 0.70, 0.12, 0.006, 0.80, 0.41, 0.0)
		e.pop()
	var slit := PackedVector2Array()
	for j in 24:
		var a := TAU * j / 24.0
		slit.append(V(cos(a) * 0.095, signf(sin(a)) * pow(absf(sin(a)), 1.6) * 0.40))
	e.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0, 0.70, 0)))
	O.slab(e, "obs", slit, 0.0, 0.125)
	e.pop()
	e.pop()
	z.call("mover", "Eye", e, Transform3D(Basis(Vector3.RIGHT, 0.42).scaled(Vector3.ONE * EYE_K), EYE))
	var lids: Array = []
	for s: float in [1.0, -1.0]:
		var l := Kit.new()
		l.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))      # (turned about x)
		for q: Array in [[0.875, 1.0], [0.835, -1.0]]:
			var rows: Array = []
			for r in 13:
				var a := lerpf(0.0, 1.80, r / 12.0) * s
				var row := PackedVector3Array()
				for c in 25:
					var b := lerpf(-PI * 0.5, PI * 0.5, c / 24.0)
					row.append(W(sin(a) * cos(b), sin(b), cos(a) * cos(b)) * float(q[0]))
				rows.append(row)
			l.sheet("n.iron2" if float(q[1]) > 0.0 else "n.lac", rows, false, -1.0 if float(q[1]) * s > 0.0 else 1.0, false)
		var rim := PackedVector3Array()
		for c in 25:
			var b := lerpf(-PI * 0.5, PI * 0.5, c / 24.0)
			rim.append(W(0, sin(b), cos(b)) * 0.860)
		l.tube("n.giltb", rim, 0.024, 7, true)
		for j in 9:      # rivets, and lashes on the upper: eight, and the ninth is broken off
			var b := lerpf(-1.05, 1.05, j / 8.0)
			var o := W(sin(0.16) * s * cos(b), sin(b), cos(0.16) * cos(b)) * 0.875
			l.ball("n.iron", o, 0.020, 7)
			if s > 0.0:
				var d := W(0.62, sin(b) * 0.9, cos(b)).normalized()
				l.push(Transform3D(Basis(Quaternion(Vector3.RIGHT, d)), W(0.02, sin(b), cos(b)) * 0.870))
				A.quill(l, 0.42 if j != 5 else 0.09, 0.017)
				l.pop()
		l.pop()
		lids.append(z.call("mover", "Lid%s" % ("U" if s > 0.0 else "L"), l, Transform3D(Basis(Vector3.RIGHT, 0.42).scaled(Vector3.ONE * EYE_K), EYE)))
	for s: float in [-1.0, 1.0]:      # what it hangs in
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), EYE + W(s * 0.92 * EYE_K, 0, 0)))
		k.lathe_z("n.iron", W(0, 0, -0.05), 0.12, 0.10, 16, true)
		k.lathe_z("n.giltb", W(0, 0, -0.066), 0.055, 0.132, 12, true)
		k.pop()
		k.tube("n.iron", Kit.bend(PackedVector3Array([EYE + W(s * 0.95 * EYE_K, 0, 0), EYE + W(s * 0.95 * EYE_K, 1.45, -0.05), EYE + W(s * 0.36, 1.85, -0.05), EYE + W(s * 0.36, 2.5, -0.05)]), 0.25, 5), 0.036, 7)
	# the organ that the thorns come out of, on the east wall
	k.push(k.at(W(5.72, 1.62, -9.7), -PI * 0.5))
	k.bx("n.lac", -0.62, -0.42, -0.35, 0.62, 0.42, 0.0, 0.02, "n")
	k.bx("n.giltb", -0.60, 0.34, 0.0, 0.60, 0.35, 0.004, 0.0, "n")
	for j in 9:
		var x := (float(j % 3) - 1.0) * 0.36
		var yy := (float(j / 3) - 1.0) * 0.24
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(x, yy - 0.02, 0.0)))
		k.lathe("n.iron", PackedVector2Array([V(0.060, 0.0), V(0.060, 0.20), V(0.066, 0.21), V(0.066, 0.24), V(0.048, 0.24), V(0.044, 0.05)]), 14)
		k.pop()
		if j != 8:
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(x, yy - 0.02, 0.06)))
			A.quill(k, 0.26, 0.014)
			k.pop()
	k.pop()
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(6.3, 1.0, -9.9), W(6.2, 5.0, -10.4), W(5.0, 6.6, EYE.z)]), 0.4, 5), 0.028, 6)      # (it is worked by the same chain)
	var da := Kit.new()
	for j in 5:
		da.push(da.at(W(-0.10 * P.h1(j, 3), 0.10 * (j - 2) + 0.03 * P.h1(j, 4), 0.14 * (P.h1(j, 5) - 0.5))))
		A.quill(da, 0.26, 0.014)
		da.bx("c.black", -0.05, -0.012, -0.001, 0.02, 0.012, 0.001)
		da.pop()
	var darts: Node3D = z.call("mover", "Darts", da, Transform3D(Basis.IDENTITY, W(5.6, -4.0, -9.7)))
	darts.visible = false
	z.set_meta("darts", darts)
	var beam: Light3D = z.call("spot", EYE + Vector3(0, -0.34, 0.80) * EYE_K, W(-0.2, y, -9.2), Color(1.0, 0.80, 0.52), 0.0, 13.0, 30.0, {"att": 0.6, "edge": 0.5, "shadow": true, "fog": 2.2, "spec": 0.5, "nogi": true, "name": "EyeBeam"})
	var st := _st(z)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		var e2 := eye(st["t"])
		(lids[0] as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, 0.42 - 0.78 * e2).scaled(Vector3.ONE * EYE_K), EYE)
		(lids[1] as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, 0.42 + 0.60 * e2).scaled(Vector3.ONE * EYE_K), EYE)
		beam.light_energy = 9.0 * e2
		beam.visible = e2 > 0.01
		if e2 > 0.02 and not bool(st.get("eye_up", false)):
			st["eye_up"] = true
			host.call("sound", "latch", z.transform * EYE, 0.8)
		elif e2 < 0.01:
			st["eye_up"] = false)


# ------------------------------------------------------------------ 2. the Pages
static func page_z(j: int) -> float:
	return -14.5 - 5.0 * (j + 0.5) / PAGES


static func _pages(z: Node3D, k: Kit) -> void:
	var y: float = YS[1]
	var cx: float = CXS[1]
	var hw := 1.12
	for s: float in [-1.0, 1.0]:      # what they turn in: two baulks, on two trunks
		k.bx("s.log", cx + s * (hw + 0.13) - 0.09, y - 0.17, -19.75, cx + s * (hw + 0.13) + 0.09, y + 0.03, -14.25, 0.015)
		k.bx("n.giltb", cx + s * (hw + 0.13) - 0.092, y - 0.06, -19.4, cx + s * (hw + 0.13) + 0.092, y - 0.045, -14.6)
	trunk(k, -15.4, y - 0.33, 0.15, -6.5, 6.6, 3)
	trunk(k, -18.7, y - 0.33, 0.15, -6.3, 6.7, 5)
	k.sol_box(cx - hw - 0.22, y - 0.10, -19.5, cx + hw + 0.22, y, -14.5)
	var m: Object = z.get("mats")
	assert(m != null)
	var leaves: Array = []
	for j in PAGES:
		var q := Kit.new()
		var d := 5.0 / PAGES * 0.5 - 0.02
		q.bx("s.log", -hw, -0.026, -d, hw, 0.026, d, 0.010)
		for s: float in [-1.0, 1.0]:
			q.panel("leaf.crs%d" % ((j * 2 + int(s > 0.0)) % 4), W(-hw + 0.05, 0.031 * s, (d - 0.03) * s), W(hw - 0.05, 0.031 * s, (d - 0.03) * s), W(hw - 0.05, 0.031 * s, -(d - 0.03) * s), W(-hw + 0.05, 0.031 * s, -(d - 0.03) * s), W(0, s, 0))
			q.bx("n.giltb", -hw, 0.026 * s - 0.003, s * d - 0.012, hw, 0.026 * s + 0.003, s * d + 0.0, 0.0)
			q.tube("n.iron", PackedVector3Array([W(s * hw, 0, 0), W(s * (hw + 0.12), 0, 0)]), 0.022, 8, true)
		leaves.append(z.call("mover", "Page%d" % j, q, k.at(W(cx, y - 0.028, page_z(j)))))
	var st := _st(z)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		for j in PAGES:
			var t: float = st["t"]
			var e := page(j, t) + float((st["own"] as Array)[j])
			var n := floorf((t - (PAGES - 1 - j) * 0.20) / PAGE_T)
			var shake := 0.018 * sin(t * 90.0) if page_click(j, t) and page(j, t) < 0.01 else 0.0
			(leaves[j] as Node3D).rotation.x = -PI * fposmod(n + e, 2.0) + shake
			var key := "p%d" % j
			if page_click(j, t) != bool(st.get(key, false)):
				st[key] = page_click(j, t)
				if st[key]:
					host.call("sound", "latch", z.transform * W(cx, y, page_z(j)), 0.5))


# ------------------------------------------------------------------ 3. the Fire Road
static func fire_x(lane: int) -> float:
	return float(CXS[2]) + (-0.60 if lane == 0 else 0.60)


static func fire_z(row: int) -> float:
	return -22.0 - 0.625 * (row + 0.5)


static func _fire_road(z: Node3D, k: Kit) -> void:
	var y: float = YS[2]
	var cx: float = CXS[2]
	# a road of iron bars on two pipes; the pipes are what it comes out of
	for j in 13:
		var x := cx - 1.20 + 0.20 * j
		if j == 3 or j == 9:      # (here are the troughs)
			k.quad("obs", W(x - 0.145, y - 0.078, -26.98), W(x + 0.145, y - 0.078, -26.98), W(x + 0.145, y - 0.078, -22.02), W(x - 0.145, y - 0.078, -22.02), Vector3.UP)
			k.bx("n.iron", x - 0.155, y - 0.120, -27.02, x + 0.155, y - 0.100, -21.98)
			for s: float in [-1.0, 1.0]:
				k.bx("n.iron", x + s * 0.150 - 0.006, y - 0.118, -27.02, x + s * 0.150 + 0.006, y + 0.014, -21.98)
			continue
		k.bx("n.iron2", x - 0.045, y - 0.05, -27.05, x + 0.045, y, -21.95, 0.006)
	for j in 9:
		var zz := -22.0 - 0.625 * j
		k.bx("n.iron", cx - 1.26, y - 0.085, zz - 0.03, cx + 1.26, y - 0.045, zz + 0.03, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", cx + s * 1.27 - 0.035, y - 0.16, -27.2, cx + s * 1.27 + 0.035, y + 0.05, -21.8, 0.008)
		k.push(k.at(W(cx + s * 0.60, y - 0.21, 0.0)))
		k.tube("n.brz", PackedVector3Array([W(0, 0, -27.6), W(0, 0, -21.5)]), 0.085, 12, true)
		k.pop()
		for j in ROWS:
			k.lathe_at("n.brz", V(cx + s * 0.60, fire_z(j)), PackedVector2Array([V(0.05, y - 0.15), V(0.036, y - 0.09), V(0.060, y - 0.05), V(0.060, y - 0.05), V(0.040, y - 0.052)]), 10)
	k.bx("n.iron2", cx - 0.045, y, -27.05, cx + 0.045, y + 0.05, -21.95, 0.01)
	trunk(k, -23.0, y - 0.42, 0.15, -6.3, 6.8, 7)
	trunk(k, -26.0, y - 0.42, 0.15, -6.2, 6.4, 8)
	k.sol_box(cx - 1.30, y - 0.20, -27.0, cx + 1.30, y, -22.0)
	# the skin of oil it is fed from, on the ledge behind: a jar taller than a man, sweating
	var fx := face(k, 1.0, YS[3] - 0.1, -28.75, 0.42)
	k.sb("n.cut", 2.56, YS[3] - 0.15, -29.15, fx.y + 0.30, YS[3] + 0.014, -28.35, 0.022)
	k.push(Transform3D(Basis(Vector3.UP, PI), W(fx.x, YS[3] - 0.15, -28.75)))
	corbel(k, "n.cut", 0.42, 0.42, 0.24)
	k.pop()
	k.put(_collar(k, 1), Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(W(2.75, 0.62, 0.75)), W(fx.x, YS[3] - 0.068, -28.75)))
	k.sol_cyl(W(3.35, YS[3], -28.75), 0.40, 1.5)
	k.push(k.at(W(3.35, YS[3] + 0.014, -28.75)))
	k.lathe("n.tar", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0)]) + _belly(PackedVector2Array([V(0.20, 0.0), V(0.37, 0.35), V(0.42, 0.75), V(0.34, 1.13), V(0.17, 1.38)]), 5) + PackedVector2Array([V(0.17, 1.38), V(0.22, 1.46), V(0.21, 1.50), V(0.15, 1.48)]), 36)
	k.pop()
	k.tube("n.brz", Kit.bend(PackedVector3Array([W(3.24, y + 0.90, -28.44), W(3.20, y + 0.88, -28.22), W(3.06, y + 0.22, -28.18), W(2.50, y + 0.06, -28.12)]), 0.10, 5), 0.045, 9)
	var jets: Array = []
	for lane in 2:
		for r in ROWS:
			var q := Kit.new()
			for e in 8:
				var c := r * 8 + e
				q.put(O.flame(q, 0.085, 0.42, "s.flame"), Transform3D(Basis.IDENTITY.scaled(W(0.75 + 0.55 * P.h1(c, 181 + lane), 0.55 + 0.80 * P.h1(c, 183 + lane), 1.0)), W(0.16 * (P.h1(c, 185 + lane) - 0.5), -0.05, lerpf(-0.29, 0.29, e / 7.0))))
			var n: Node3D = z.call("mover", "Jet%d%d" % [lane, r], q, k.at(W(fire_x(lane), y - 0.04, fire_z(r))))
			n.visible = false
			jets.append([n, lane, r])
	var lamps: Array = []
	for lane in 2:
		lamps.append(z.call("omni", W(fire_x(lane), y + 0.50, -24.5), Color(1.0, 0.50, 0.18), 0.0, 7.0, {"spec": 0.5, "fog": 1.2, "nogi": true, "name": "Front%d" % lane}))
	var st := _st(z)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		var t: float = st["t"]
		for lane in 2:
			var c := 0.0
			var s := 0.0
			for r in ROWS:
				var e := fire(lane, r, t)
				var n: Node3D = jets[lane * ROWS + r][0]
				n.visible = e > 0.02
				if n.visible:
					n.scale = W(0.5 + 0.5 * e, maxf(0.05, e), 0.5 + 0.5 * e)
				c += e * fire_z(r)
				s += e
				var key := "f%d%d" % [lane, r]
				if (e > 0.5) != bool(st.get(key, false)):
					st[key] = e > 0.5
					if e > 0.5 and r % 3 == 0:
						host.call("sound", "cloth", z.transform * W(fire_x(lane), y, fire_z(r)), 0.5)
			var l: Light3D = lamps[lane]
			l.visible = s > 0.02
			if l.visible:
				l.position.z = c / s
				l.light_energy = 2.2 * minf(1.0, s) * (0.82 + 0.11 * sin(t * 31.0 + lane) + 0.07 * sin(t * 47.3 + lane * 2.0)))


# ------------------------------------------------------------------ 4. the Kettle
static func kettle_z(j: int) -> float:
	return -30.45 - 1.55 * j


static func _kettles(z: Node3D, k: Kit) -> void:
	var y: float = YS[3]
	var cx: float = CXS[3]
	_boards(k, cx - 0.62, -29.4, cx + 0.62, -34.6, y, 4)
	trunk(k, -30.2, y - 0.31, 0.15, -6.6, 6.3, 11)
	trunk(k, -33.8, y - 0.31, 0.15, -6.6, 6.4, 12)
	# three trestles and a ridge, for the chains
	var top := y + 0.98 + KETTLE_L
	for zz: float in [-29.62, -34.38]:
		for s: float in [-1.0, 1.0]:
			k.tube("s.log", PackedVector3Array([W(cx + s * 3.25, y - 0.55, zz), W(cx + s * 0.16, top + 0.14, zz)]), [0.105, 0.085], 8, true)
			P.pole(k, W(cx + s * 3.25, y - 0.55, zz), W(cx + s * 0.16, top + 0.14, zz), 0.08)
		k.tube("n.rope", PackedVector3Array([W(cx - 0.18, top + 0.05, zz - 0.10), W(cx + 0.18, top + 0.18, zz + 0.10), W(cx - 0.16, top + 0.20, zz + 0.08), W(cx + 0.18, top + 0.02, zz - 0.08)]), 0.022, 5)
		trunk(k, zz, y - 0.62, 0.13, -6.5, 6.4, int(-zz))
	k.tube("s.log", PackedVector3Array([W(cx, top + 0.10, -29.2), W(cx, top + 0.06, -32.0), W(cx, top + 0.10, -34.8)]), 0.115, 9, true)
	var st := _st(z)
	var nodes: Array = []
	for j in 3:
		k.tube("n.iron", PackedVector3Array([W(cx - 0.02, top + 0.21, kettle_z(j) - 0.05), W(cx + 0.14, top + 0.06, kettle_z(j) - 0.05), W(cx, top - 0.09, kettle_z(j)), W(cx - 0.14, top + 0.06, kettle_z(j) + 0.05), W(cx + 0.02, top + 0.21, kettle_z(j) + 0.05)]), 0.020, 7)
		var q := Kit.new()
		q.push(q.at(W(0, -KETTLE_L, 0)))
		var pr := PackedVector2Array([V(0.0, -0.36), V(0.16, -0.355), V(0.32, -0.24), V(0.405, -0.02), V(0.375, 0.18), V(0.26, 0.31), V(0.20, 0.335), V(0.20, 0.335), V(0.225, 0.36), V(0.205, 0.385), V(0.10, 0.42), V(0.05, 0.445), V(0.055, 0.485), V(0.0, 0.50)])
		q.lathe("n.iron2", pr, 30)
		for yy: float in [-0.02, 0.18]:
			q.lathe("n.iron", PackedVector2Array([V(0.40 if yy < 0.1 else 0.372, yy - 0.022), V(0.424 if yy < 0.1 else 0.396, yy), V(0.40 if yy < 0.1 else 0.372, yy + 0.022)]), 30)
		for c in 8:      # eight bosses round its belly, and the ninth is its spout
			var a := TAU * (c + 0.5) / 8.0
			q.ball("n.giltb", W(cos(a) * 0.40, 0.08, sin(a) * 0.40), 0.026, 7)
		var sp := Kit.bend(PackedVector3Array([W(0, -0.02, 0.36), W(0, 0.06, 0.56), W(0, 0.30, 0.62), W(0, 0.36, 0.70)]), 0.07, 4)
		q.tube("n.iron2", sp, A.taper(sp, [[0.0, 0.075], [0.35, 0.056], [1.0, 0.034]]), 10)
		q.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.38, 0.12, 0), W(-0.36, 0.72, 0), W(0.36, 0.72, 0), W(0.38, 0.12, 0)]), 0.25, 6), 0.022, 8)
		q.pop()
		var n := 14
		for c in n:      # a chain, link by link
			var yy := -0.10 - c * (KETTLE_L - 0.86) / n
			q.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * (c % 2)), W(0, yy, 0)))
			var pts := PackedVector3Array()
			for a in 11:
				pts.append(W(cos(TAU * a / 10.0) * 0.036, sin(TAU * a / 10.0) * 0.078, 0))
			q.tube("n.iron", pts, 0.0125, 5)
			q.pop()
		var node: Node3D = z.call("mover", "Kettle%d" % j, q, k.at(W(cx, top, kettle_z(j))))
		nodes.append(node)
		var sm := _steam(26, 0.55)
		sm.position = W(0.0, -KETTLE_L + 0.40, 0.68)
		node.add_child(sm)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		var seen: bool = z.call("watched", THROUGH)      # (what swings where nobody looks has four lamps' shadows drawn again in every frame)
		for j in 3:
			var a := kettle(j, st["t"])
			if seen:
				(nodes[j] as Node3D).rotation.z = a
			var key := "k%d" % j
			if (a > 0.0) != bool(st.get(key, false)):
				st[key] = a > 0.0
				host.call("sound", "chain", z.transform * W(cx, y + 1.0, kettle_z(j)), 0.35))


## steam: `n` puffs, so wide when they are gone
static func _steam(n: int, size: float, up := 0.9) -> GPUParticles3D:
	var sp := GPUParticles3D.new()
	sp.amount = n
	sp.lifetime = 2.1
	sp.local_coords = false
	sp.preprocess = 2.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0.35)
	pm.spread = 16.0
	pm.initial_velocity_min = up * 0.7
	pm.initial_velocity_max = up * 1.25
	pm.gravity = Vector3(0, 0.25, 0)
	pm.damping_min = 0.25
	pm.damping_max = 0.5
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.16))
	sc.add_point(Vector2(1, 1.0))
	var sct := CurveTexture.new()
	sct.curve = sc
	pm.scale_curve = sct
	var g := Gradient.new()
	g.set_color(0, Color(0.86, 0.84, 0.80, 0.0))
	g.set_color(1, Color(0.80, 0.80, 0.82, 0.0))
	g.add_point(0.12, Color(0.86, 0.84, 0.80, 0.34))
	g.add_point(0.55, Color(0.80, 0.80, 0.80, 0.12))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	sp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(size, size)
	qm.material = _puff()
	sp.draw_pass_1 = qm
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sp


static var _puff_mat: StandardMaterial3D = null
static func _puff() -> StandardMaterial3D:
	if _puff_mat == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.45))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 64
		t.height = 64
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.albedo_texture = t
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.proximity_fade_enabled = true
		m.proximity_fade_distance = 0.3
		m.metallic_specular = 0.0
		_puff_mat = m
	return _puff_mat


# ------------------------------------------------------------------ 5. the Ice
static func _ice(z: Node3D, k: Kit) -> void:
	var y: float = YS[4]
	var cx: float = CXS[4]
	k.quad("s.pool", W(-7.0, 1.55, -36.9), W(7.2, 1.55, -36.9), W(7.2, 1.55, -42.1), W(-7.0, 1.55, -42.1), Vector3.UP)
	k.quad("s.rock", W(-7.0, 0.1, -36.9), W(7.2, 0.1, -36.9), W(7.2, 0.1, -42.1), W(-7.0, 0.1, -42.1), Vector3.UP)
	k.sol_floor(rect(-7.0, -42.2, 7.2, -36.8), 0.1, 0.5)
	# the beam: it was a trunk once; every night of a winter somebody has poured a bucket over it
	var rows: Array = []
	for r in 55:
		var t := r / 54.0
		var zz := lerpf(-36.8, -42.2, t)
		var row := PackedVector3Array()
		var w := 0.47 + 0.05 * sin(zz * 2.7) + 0.02 * sin(zz * 7.0)
		for c in 21:
			var a := lerpf(-0.12 * PI, 1.12 * PI, c / 20.0)
			var s := sin(a)
			var side := 1.0 + 0.05 * sin(zz * 3.1 + a * 2.0) + (0.0 if s > 0.75 else 0.045 * sin(zz * 11.0 + cos(a) * 3.0))      # (it has run down its sides in ribs)
			row.append(W(cx - cos(a) * w * side, y - 0.42 + 0.42 * pow(maxf(0.0, s), 0.55) if s > 0.0 else y - 0.42 + 0.34 * s, zz))
		rows.append(row)
	k.sheet("s.ice", rows, false, 1.0)
	k.tube("s.log", PackedVector3Array([W(cx, y - 0.30, -36.6), W(cx + 0.02, y - 0.32, -39.5), W(cx, y - 0.30, -42.4)]), 0.17, 10, true)
	k.sol_box(cx - 0.47, y - 0.5, -42.05, cx + 0.47, y, -36.95)
	for s: float in [-1.0, 1.0]:
		icicles(k, W(cx + s * 0.42, y - 0.40, -36.9), W(cx + s * 0.42, y - 0.40, -42.1), 17, 0.85, 120 + int(s))
	_lake(k, cx)
	_fall(k)


## THE POOL has frozen over, black and clear, but for a lead of a metre and a half to either side under the beam, which is kept open; and what has been broken out of it swims there. Four kinds of it: a plate,
## a sliver off its edge, a cake that has been turning since the autumn and has a rim to it, and crumbs
static func _lake(k: Kit, cx: float) -> void:
	var top := 1.588
	var n := 20
	for s: float in [-1.0, 1.0]:
		var e := PackedVector2Array()
		for j in n + 1:
			var zz := lerpf(-36.55, -42.45, j / float(n))
			e.append(V(cx + s * (1.42 + 0.20 * sin(zz * 1.7 + s) + 0.42 * (P.h1(j, 160 + int(s)) - 0.5)), zz + 0.16 * (P.h1(j, 163 + int(s)) - 0.5)))
		var far := -7.2 if s < 0.0 else 6.4
		var poly := PackedVector2Array([V(far, -36.5)])
		poly.append_array(e)
		poly.append(V(far, -42.5))
		k.flat("s.lake", poly, top)
		for j in n:      # its broken edge: five centimetres thick, and white for a hand's breadth
			var a := e[j]
			var b := e[j + 1]
			var w0 := s * (0.030 + 0.085 * P.h1(j, 166))
			var w1 := s * (0.030 + 0.085 * P.h1(j + 1, 166))
			k.quad("s.floe", W(a.x, 1.50, a.y), W(b.x, 1.50, b.y), W(b.x, top + 0.006, b.y), W(a.x, top + 0.006, a.y), W(-s, 0, 0))
			k.quad("s.floe", W(a.x, top + 0.006, a.y), W(b.x, top + 0.006, b.y), W(b.x + w1 * 2.0, top + 0.001, b.y), W(a.x + w0 * 2.0, top + 0.001, a.y), Vector3.UP)
		# frost along the two walls that hold it, where nobody has broken it
		for j in 7:
			var x := cx + s * lerpf(1.9, 5.6 if s < 0.0 else 3.4, (j + P.h1(j, 170 + int(s))) / 7.0)
			_drift(k, W(x, top, -37.12 if P.h1(j, 173 + int(s)) > 0.5 else -41.88), 0.22 + 0.34 * P.h1(j, 176), 0.035 + 0.03 * P.h1(j, 177), "n.snow", false)
	for q: Array in [[0, -1.02, -37.75, 0.36, 0.4, 0.020], [2, -0.98, -38.72, 0.27, 0.0, 0.012], [1, 0.98, -38.05, 0.46, 1.9, 0.0], [3, 0.96, -38.95, 0.40, 0.0, 0.0], [0, 1.06, -40.02, 0.40, 2.1, 0.034], [3, -1.00, -39.70, 0.36, 1.0, 0.0],
			[2, -1.05, -40.60, 0.32, 0.8, -0.016], [1, -0.92, -41.52, 0.40, -1.2, 0.0], [2, 0.92, -41.05, 0.20, 0.3, 0.02], [0, 1.02, -41.75, 0.27, 0.9, -0.03]]:
		_floe(k, q[0], W(cx + float(q[1]), 1.555, q[2]), q[3], q[4], q[5])
	# two that somebody has pushed up on the edge, getting out
	for q: Array in [[-1.62, -39.05, 0.40, 0.5, 0.42], [-1.78, -39.35, 0.30, 1.1, 0.25]]:
		k.push(Transform3D(Basis(Vector3.UP, q[3]) * Basis(Vector3.BACK, q[4]), W(cx + float(q[0]), 1.66, q[1])))
		_floe(k, 0, Vector3.ZERO, q[2], 0.0, 0.0)
		k.pop()


static func _floe(k: Kit, kind: int, at: Vector3, r: float, yaw: float, tilt: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, tilt), at))
	var seed := int(absf(at.z) * 10.0 + absf(at.x) * 7.0 + kind)
	var plate := func(c: Vector2, po: PackedVector2Array, h: float, key: String) -> void:
		var top := PackedVector2Array()
		for q: Vector2 in po:
			top.append(c + q)
		var inn := PackedVector2Array()
		for j in po.size():
			inn.append(c + po[j] * (0.84 + 0.09 * P.h1(j, seed)))
		k.prism(key, top, -0.035, h - 0.013, {"top": false})
		k.taper(key, top, h - 0.013, inn, h, {})
	if kind == 0:      # a plate, with corners
		var po := PackedVector2Array()
		var m := 5 + seed % 2
		for j in m:
			var a := TAU * (j + 0.55 * P.h1(j, 180 + seed)) / m
			po.append(V(cos(a), sin(a)) * r * (0.72 + 0.45 * P.h1(j, 183 + seed)))
		plate.call(Vector2.ZERO, po, 0.045, "s.floe")
	elif kind == 1:      # a sliver, bent as the edge is
		var po := PackedVector2Array()
		for j in 7:
			var a := lerpf(-0.75, 0.75, j / 6.0)
			po.append(V(cos(a) * r * 1.3 - r * 1.1, sin(a) * r * 1.3))
		for j in 7:
			var a := lerpf(0.62, -0.62, j / 6.0)
			po.append(V(cos(a) * r * (1.02 + 0.05 * P.h1(j, 186 + seed)) - r * 1.1, sin(a) * r * 1.12))
		plate.call(Vector2.ZERO, po, 0.038, "s.floe")
	elif kind == 2:      # a cake, round, its rim turned up
		var po := PackedVector2Array()
		for j in 18:
			var a := TAU * j / 18.0
			po.append(V(cos(a), sin(a)) * r * (0.95 + 0.07 * sin(a * 3.0 + seed)))
		plate.call(Vector2.ZERO, po, 0.030, "s.floe")
		var rim := PackedVector3Array()
		for j in 19:
			rim.append(W(po[j % 18].x * 0.94, 0.034 + 0.008 * sin(j * 2.1 + seed), po[j % 18].y * 0.94))
		k.tube("s.floe", rim, 0.026, 7)
	else:      # crumbs
		for e in 7:
			var c := V((P.h1(e, 190 + seed) - 0.5) * r * 1.5, (P.h1(e, 191 + seed) - 0.5) * r * 2.6)
			var rr := r * (0.12 + 0.20 * P.h1(e, 192 + seed))
			var po := PackedVector2Array()
			for j in 4:
				var a := TAU * (j + 0.6 * P.h1(j, 193 + e + seed)) / 4.0
				po.append(V(cos(a), sin(a)) * rr * (0.7 + 0.5 * P.h1(j, 194 + e)))
			plate.call(c, po, 0.018 + 0.014 * P.h1(e, 195), "s.floe")
	k.pop()


## THE FALL that feeds it, stopped in its first winter. Down to the ledge at 6.5 it is a skin on the rock. There it comes out over the edge, and from there it hangs: pipes of ice side by side, some of them down
## to a foot that has grown up to meet them, some that end in the air, and along the whole of the edge what is still on its way, a hand long to two feet
static func _fall(k: Kit) -> void:
	var z0 := -39.5
	var lip := func(zz: float) -> float: return rock_x(k, 1.0, 6.42, zz) - 0.11
	var rows: Array = []
	for r in 36:
		var t := minf(1.0, r / 31.0)
		var yy := lerpf(12.9, 6.52, t) if r < 32 else [6.44, 6.36, 6.30, 6.29][r - 32] as float
		var hw := lerpf(0.30, 1.45, pow(t, 0.75)) * (1.0 + 0.13 * sin(yy * 1.9 + 1.0) * (1.0 - t))
		var row := PackedVector3Array()
		for c in 27:
			var u := c / 26.0 * 2.0 - 1.0
			var zz := z0 + u * hw + 0.12 * sin(yy * 1.3) * (1.0 - t)
			var th := (0.12 + 0.055 * absf(sin(u * 6.0 + 0.8 * sin(yy * 0.8))) + 0.035 * sin(yy * 4.2 + u * 3.0)) * pow(maxf(0.0, 1.0 - u * u), 0.45) - 0.05
			var x := rock_x(k, 1.0, maxf(yy, 6.52), zz) - th
			var over := smoothstep(7.05, 6.56, yy) * smoothstep(1.0, 0.86, absf(u))      # (it fills the ledge, and rolls over its edge)
			x = lerpf(x, float(lip.call(zz)) - 0.05 - 0.05 * absf(sin(u * 9.0)), over)
			if r >= 32:
				x += [0.0, 0.02, 0.09, 0.34][r - 32]
			row.append(W(x, yy, zz))
		rows.append(row)
	k.sheet("s.ice", rows, false, -1.0)
	for j in 17:
		var u := (j + 0.5 + 0.6 * (P.h1(j, 141) - 0.5)) / 17.0 * 2.0 - 1.0
		var zz := z0 + u * 1.40
		var whole := absf(u) < 0.66 and P.h1(j, 142) > 0.25
		var R := lerpf(0.085, 0.20, P.h1(j, 143)) * (1.0 if whole else 0.74)
		var y1 := 1.60 if whole else 6.35 - lerpf(0.8, 3.0, P.h1(j, 144)) * (1.15 - absf(u))
		var x: float = float(lip.call(zz)) + 0.05 + 0.13 * P.h1(j, 145)
		var n := int((6.42 - y1) / 0.15) + 3
		var ring: Array = []
		for r in n + 1:
			var t := r / float(n)
			var yy := lerpf(6.42, y1, t)
			var rr := R * (0.60 + 0.60 * pow(1.0 - t, 3.0) + 0.80 * pow(t, 5.0) if whole else pow(maxf(0.0, 1.0 - t), 0.70) * 1.2 + 0.01) * (1.0 + 0.10 * sin(yy * 5.3 + j * 2.0) + 0.05 * sin(yy * 13.0 + j))
			var row := PackedVector3Array()
			for c in 15:
				var a := TAU * c / 14.0
				var e := rr * (1.0 + 0.12 * sin(a * 3.0 + j + yy * 0.5) + 0.08 * sin(a * 7.0 + j * 2.0))
				row.append(W(x + 0.03 * sin(yy * 0.9 + j) + cos(a) * e, yy, zz + 0.04 * sin(yy * 0.7 + j * 1.3) * t + sin(a) * e))
			ring.append(row)
		k.sheet("s.ice", ring, true, 1.0)
	for j in 6:      # along the edge, and on past both its ends
		var za := z0 + 2.1 - 0.7 * j
		icicles(k, W(float(lip.call(za)) + (0.0 if j > 0 and j < 5 else 0.09), 6.38, za), W(float(lip.call(za - 0.7)) + (0.0 if j > 0 and j < 5 else 0.09), 6.38, za - 0.7), 10, 0.60, 150 + j * 3)
	# its foot
	var c0 := W(float(lip.call(z0)) + 0.24, 1.56, z0)
	rows = []
	for a in 11:
		var t := a / 10.0
		var row := PackedVector3Array()
		for b in 41:
			var th := TAU * b / 40.0
			var e := 1.0 + 0.13 * sin(th * 3.0 + 1.0) + 0.08 * sin(th * 7.0 + 2.0) + 0.04 * sin(th * 13.0)
			var h := 0.78 * pow(1.0 - t, 1.5) + 0.10 * absf(sin(th * 5.0 + t * 7.0)) * (1.0 - t) * t * 3.0
			row.append(c0 + W(cos(th) * 1.15 * e * t, h - 0.02 * t, sin(th) * 1.95 * e * t))
		rows.append(row)
	k.sheet("s.ice", rows, true, 1.0)
	for j in 24:      # and what has spat there and stayed
		var th := lerpf(0.52, 1.48, P.h1(j, 200)) * PI
		var t := lerpf(0.25, 0.88, P.h1(j, 201))
		var h := 0.78 * pow(1.0 - t, 1.5)
		k.ball("s.ice", c0 + W(cos(th) * 1.15 * t, h, sin(th) * 1.95 * t), lerpf(0.07, 0.21, pow(P.h1(j, 202), 1.6)), 10, 0.72)


# ------------------------------------------------------------------ 6. the Dark
static func _dark(z: Node3D, k: Kit) -> void:
	var y: float = YS[5]
	var cx: float = CXS[5]
	_boards(k, cx - 1.30, -44.4, cx + 1.30, -49.45, y, 9)
	trunk(k, -45.6, y - 0.31, 0.15, -6.6, 6.2, 13)
	trunk(k, -48.3, y - 0.31, 0.15, -6.6, 6.4, 14)
	var arch := func(zz: float, grow: float) -> PackedVector3Array:
		var pts := PackedVector3Array()
		for c in 17:
			var a := lerpf(0.0, PI, c / 16.0)
			pts.append(W(cx - cos(a) * (1.52 + grow) * (1.0 - 0.10 * sin(a)), y - 0.12 + (3.18 + grow) * pow(sin(a), 0.62), zz))
		return pts
	var rows_in: Array = []
	var rows_out: Array = []
	for r in 21:
		var t := r / 20.0
		var zz := lerpf(-44.55, -49.35, t)
		var sag := 0.10 * absf(sin(t * PI * 5.0))
		rows_in.append(arch.call(zz, -sag * 0.8))
		rows_out.append(arch.call(zz, 0.05 - sag))
	k.sheet("n.felt", rows_out, false, 1.0, true)
	k.sheet("c.black", rows_in, false, 1.0, true)
	for j in 6:
		k.tube("s.log", arch.call(lerpf(-44.55, -49.35, j / 5.0), 0.07), 0.040, 7, true)
	k.tube("s.log", PackedVector3Array([W(cx, y + 3.12, -44.3), W(cx, y + 3.10, -47.0), W(cx, y + 3.12, -49.6)]), 0.075, 8, true)
	for q: Array in [[-44.58, -1.0], [-49.32, 1.0]]:      # its two ends are shut by curtains, but for the width of a man
		for s: float in [-1.0, 1.0]:
			var rows: Array = []
			for r in 9:
				var t := r / 8.0
				var row := PackedVector3Array()
				for c in 13:
					var u := c / 12.0
					var x := lerpf(0.50 + 0.14 * t * (1.0 - t) * 4.0 * 0.5, 1.50, u)
					var yy := lerpf(2.62 - 1.9 * maxf(0.0, u - 0.55), 0.03, t)
					row.append(W(cx + s * x, y + yy, float(q[0]) + 0.045 * sin(u * 24.0 + t * 1.5) * (0.5 + 0.5 * t)))
				rows.append(row)
			k.sheet("c.black", rows, false, 1.0, true)
		k.sheet("c.black", [PackedVector3Array([W(cx - 1.2, y + 2.95, q[0]), W(cx, y + 3.10, q[0]), W(cx + 1.2, y + 2.95, q[0])]), PackedVector3Array([W(cx - 1.35, y + 2.35, float(q[0]) + 0.02), W(cx, y + 2.38, float(q[0]) - 0.02), W(cx + 1.35, y + 2.35, float(q[0]) + 0.02)])], false, 1.0, true)
	for s: float in [-1.0, 1.0]:
		k.sol_box(cx + s * 1.36, y, -49.3, cx + s * 1.56, y + 2.4, -44.55)
	var nodes: Array = []
	for j in 9:
		var q := Kit.new()
		q.tube("s.log", PackedVector3Array([W(0, -2.90, 0), W(0.008, -2.1, 0.005), W(0, -1.32, 0)]), [0.125, 0.130, 0.115], 11, true)
		for yy: float in [-1.55, -2.70]:
			q.lathe("n.iron", PackedVector2Array([V(0.122, yy - 0.03), V(0.137, yy - 0.025), V(0.137, yy + 0.025), V(0.122, yy + 0.03)]), 14)
		for s: float in [-1.0, 1.0]:
			q.tube("n.rope", PackedVector3Array([W(s * 0.05, 0, 0), W(s * 0.10, -1.36, 0)]), 0.012, 5)
		if j < 8:      # (its bell)
			q.lathe("n.brz", PackedVector2Array([V(0.0, -3.00), V(0.050, -3.005), V(0.040, -2.955), V(0.024, -2.915), V(0.0, -2.905)]), 12)
		nodes.append(z.call("mover", "Log%d" % j, q, k.at(W(cx, y + 3.05, timber_z(j)))))
	var st := _st(z)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		for j in 9:
			var x := timber(j, st["t"])
			(nodes[j] as Node3D).rotation.z = asin(clampf(x / 2.10, -0.9, 0.9))
			var key := "l%d" % j
			if (x > 0.0) != bool(st.get(key, false)):
				st[key] = x > 0.0
				if j < 8 and j % 2 == 0:
					host.call("sound", "bell", z.transform * W(cx, y + 0.3, timber_z(j)), 0.22))


# ------------------------------------------------------------------ 7. the Storm
static func _storm(z: Node3D, k: Kit) -> void:
	var y := STORM.y
	var c := V(STORM.x, STORM.z)
	var half := func(s: float) -> PackedVector2Array:
		var p := PackedVector2Array()
		for j in 15:
			var a := lerpf(-0.08, PI + 0.08, j / 14.0)
			p.append(c + V(cos(a), sin(a) * s) * (STORM_R - 0.10))
		return p
	for s: float in [1.0, -1.0]:
		Crag.wall(k, "s.rock", half.call(s), PIT, y - 0.02, {"at": c + V(0, s * 90.0), "step": 0.5, "amp": 0.45, "size": 2.4, "seed": 301 + int(s), "foot": 1.1, "body": false, "strata": 0.9, "lid": true})
	var disc := PackedVector2Array()
	for j in 40:
		disc.append(c + Vector2.from_angle(TAU * j / 40.0) * (STORM_R + 0.06))
	k.prism("n.flag", disc, y - 0.10, y)
	k.sol_cyl(W(c.x, y - 1.0, c.y), STORM_R + 0.04, 1.0)
	for q: Array in [[1.98, 2.02], [0.42, 0.46]]:
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for j in 40:
			a.append(c + Vector2.from_angle(TAU * j / 40.0) * float(q[1]))
			b.append(c + Vector2.from_angle(TAU * j / 40.0) * float(q[0]))
		k.band("n.iron", a, b, y + 0.004)
	k.sol_cyl(W(c.x, y, c.y), 0.20, 3.0)
	# bridges to it, a stone's width
	for q: Array in [[-51.75, -51.45], [-56.35, -56.0]]:
		k.sol_box(-1.2, y - 0.4, q[0], 1.2, y, q[1])
		k.bx("n.bas", -1.2, y - 0.16, q[0], 1.2, y + 0.004, q[1], 0.01)
	trunk(k, STORM.z, y + 3.95, 0.16, -7.0, 6.2, 17)
	for x: float in [-6.75, -6.58]:      # (it hangs under the gallery's head beam, in two iron stirrups)
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(x, 8.10, STORM.z - 0.22), W(x, y + 3.75, STORM.z - 0.22), W(x, y + 3.75, STORM.z + 0.22), W(x, 8.10, STORM.z + 0.22)]), 0.16, 5), 0.017, 6)
	var p := Kit.new()
	p.lathe("s.log", PackedVector2Array([V(0.15, 0.0), V(0.165, 0.06), V(0.15, 0.4), V(0.14, 2.6), V(0.12, 3.3), V(0.05, 3.36), V(0.045, 3.82)]), 16)
	for q: Array in [[0.28, 0.72], [1.20, 1.55], [2.25, 2.5]]:
		p.lathe("n.iron", PackedVector2Array([V(0.15, q[0]), V(0.175, float(q[0]) + 0.01), V(0.175, float(q[1]) - 0.01), V(0.15, q[1])]), 16)
	for j in 3:
		var a: float = ARMS[j]
		p.push(Transform3D(Basis(Vector3.UP, a - PI * 0.5), W(0, 0.50, 0)))      # (+x of an arm lies where `arms` says: from +z toward +x)
		p.tube("s.log", PackedVector3Array([W(0.10, 0, 0), W(1.2, 0.0, 0), W(1.92, 0.0, 0)]), [0.062, 0.056, 0.050], 9, true)
		for c2 in 9:
			var x := 1.34 + 0.062 * c2
			var pts := PackedVector3Array()
			for e in 13:
				var b := TAU * e / 12.0
				pts.append(W(x + 0.010 * sin(b), cos(b) * 0.078, sin(b) * 0.078))
			p.tube("n.rope", pts, 0.031, 6)
		p.pop()
		# and over it two whips of rope, knotted; nobody has been able to say what they are for
		for q: Array in [[1.42, 0.55, 1.45], [2.40, 1.55, 1.15]]:
			p.push(Transform3D(Basis(Vector3.UP, a - PI * 0.5 + float(q[1])), W(0, q[0], 0)))
			var l: float = q[2]
			p.tube("n.ropek", PackedVector3Array([W(0.12, 0, 0), W(l * 0.4, -0.02, 0.05), W(l * 0.75, -0.14, 0.18), W(l, -0.32, 0.40)]), [0.018, 0.016, 0.014, 0.012], 6, true)
			for t: float in [0.55, 0.8]:
				p.ball("n.ropek", W(l * t, -0.07 - 0.12 * (t - 0.5), 0.05 + 0.35 * (t - 0.4)), 0.034, 7)
			p.pop()
	var node: Node3D = z.call("mover", "Storm", p, Transform3D(Basis.IDENTITY, STORM))
	var st := _st(z)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		if z.call("watched", THROUGH):
			node.rotation.y = fposmod(float(st["t"]) * ARM_W, TAU)
		var q := int(float(st["t"]) * ARM_W / TAU)
		if q != int(st.get("turns", -1)):
			st["turns"] = q
			host.call("sound", "wheel", z.transform * STORM, 0.4))


# ------------------------------------------------------------------ 8. the Kindness
static func _kindness(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0: float = HOUSE[0]
	var z0: float = HOUSE[1]
	var x1: float = HOUSE[2]
	var z1: float = HOUSE[3]
	var y := 5.0
	var h := 2.46
	k.push(k.at(W(0, y, 0)))
	k.bx("n.bas", x0 - 0.12, -0.02, z0 - 0.12, x1 + 0.12, 0.014, z1 + 0.12, 0.01)
	k.flat("n.wash", rect(x0 + 0.06, z0 + 0.06, x1 - 0.06, z1 - 0.06), 0.018)
	k.bx("c.white", -1.95, 0.018, z0 + 0.35, 1.95, 0.040, z1 - 0.35, 0.010)      # one walks on felt
	var side := func(a: Vector2, b: Vector2, door: bool) -> void:
		var L := a.distance_to(b)
		var u := (b - a) / L
		k.push(Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), W(a.x, 0, a.y)))
		var n := 4
		for j in n + 1:
			if door and j == 2:
				continue
			var x := L * j / n
			k.bx("n.lac", x - 0.05, 0.0, -0.05, x + 0.05, h, 0.05, 0.008, "tb")
		k.bx("n.lac", 0.0, h - 0.10, -0.055, L, h + 0.02, 0.055, 0.008)
		k.bx("n.giltb", 0.0, h - 0.108, -0.058, L, h - 0.100, 0.058)
		for j in n:
			if door and (j == 1 or j == 2):
				continue
			var xa := L * j / n + 0.05
			var xb := L * (j + 1) / n - 0.05
			k.bx("n.lac", xa, 0.0, -0.030, xb, 0.42, 0.030, 0.005, "tb")
			k.bx("n.lac", xa, 0.40, -0.035, xb, 0.45, 0.035, 0.004)
			for s: float in [-1.0, 1.0]:
				k.quad("p.bone", W(xa, 0.45, 0.004 * s), W(xb, 0.45, 0.004 * s), W(xb, h - 0.10, 0.004 * s), W(xa, h - 0.10, 0.004 * s), W(0, 0, s))
				k.quad("x.step", W(xa, 0.45, 0.026 * s), W(xb, 0.45, 0.026 * s), W(xb, h - 0.10, 0.026 * s), W(xa, h - 0.10, 0.026 * s), W(0, 0, s))
			k.sol_box(xa, 0.0, -0.05, xb, h, 0.05)
		if door:
			k.bx("n.lac", L * 0.25, 2.14, -0.045, L * 0.75, 2.22, 0.045, 0.006)
			for s: float in [-1.0, 1.0]:
				k.quad("p.bone", W(L * 0.25, 2.22, 0.004 * s), W(L * 0.75, 2.22, 0.004 * s), W(L * 0.75, h - 0.10, 0.004 * s), W(L * 0.25, h - 0.10, 0.004 * s), W(0, 0, s))
		k.pop()
	side.call(V(x0, z1), V(x1, z1), true)
	side.call(V(x1, z0), V(x0, z0), true)
	side.call(V(x1, z1), V(x1, z0), false)
	side.call(V(x0, z0), V(x0, z1), false)
	# a black roof with a white one on it
	var ring := rect(x0 - 0.62, z0 - 0.62, x1 + 0.62, z1 + 0.62)
	var inn := rect(x0 - 0.05, z0 - 0.05, x1 + 0.05, z1 + 0.05)
	k.band("n.lac", ring, inn, h + 0.02, false)
	k.taper("n.lac", ring, h + 0.02, rect(x0 - 0.70, z0 - 0.70, x1 + 0.70, z1 + 0.70), h + 0.13, {})
	var cz := (z0 + z1) * 0.5
	k.taper("n.slate", rect(x0 - 0.70, z0 - 0.70, x1 + 0.70, z1 + 0.70), h + 0.13, rect(-0.75, cz - 0.10, 0.75, cz + 0.10), h + 1.42, {})
	k.taper("n.snow", rect(x0 - 0.42, z0 - 0.42, x1 + 0.42, z1 + 0.42), h + 0.27, rect(x0 - 0.40, z0 - 0.40, x1 + 0.40, z1 + 0.40), h + 0.36, {"top": false})
	k.taper("n.snow", rect(x0 - 0.40, z0 - 0.40, x1 + 0.40, z1 + 0.40), h + 0.36, rect(-0.80, cz - 0.15, 0.80, cz + 0.15), h + 1.50, {})
	k.flat("n.wash", rect(x0 + 0.05, z0 + 0.05, x1 - 0.05, z1 - 0.05), h - 0.02, false)
	for s: float in [-1.0, 1.0]:
		icicles(k, W(x0 - 0.68, h + 0.06, z1 + 0.68) if s > 0.0 else W(x0 - 0.68, h + 0.06, z0 - 0.68), W(x1 + 0.68, h + 0.06, z1 + 0.68) if s > 0.0 else W(x1 + 0.68, h + 0.06, z0 - 0.68), 26, 0.34, 210 + int(s))
	k.lathe_at("n.gilt", V(0, cz), PackedVector2Array([V(0.10, h + 1.40), V(0.13, h + 1.50), V(0.05, h + 1.58), V(0.09, h + 1.70), V(0.03, h + 1.80), V(0.0, h + 2.12)]), 14)
	# the bed; the bowl; slippers. The covers are turned back
	k.put(Rooms.cot(k, 1, "c.white"), k.at(W(x0 + 0.62, 0.02, z0 + 0.42)))
	k.put(Rooms.stool(k), k.at(W(x0 + 1.42, 0.03, z0 + 0.75), 0.4))
	k.put(P.bowl(k, "n.white", 0.10), k.at(W(x0 + 1.42, 0.46, z0 + 0.75)))
	k.lathe_at("n.wax", V(x0 + 1.42, z0 + 0.75), PackedVector2Array([V(0.082, 0.50), V(0.0, 0.502)]), 16)
	k.put(P.pair(k, 2), k.at(W(x0 + 1.12, 0.04, z0 + 1.62), PI * 0.5))
	k.put(O.hexlamp(k, 0.16, 0.20, 0.36, "p.bone"), k.at(W(1.05, h - 0.02, cz)))
	k.pop()
	var sm := _steam(12, 0.16, 0.22)
	sm.position = W(x0 + 1.42, y + 0.53, z0 + 0.75)
	z.add_child(sm)
	z.call("omni", W(0.6, y + 1.9, cz), Color(1.0, 0.86, 0.66), 3.0, 9.0, {"shadow": true, "spec": 0.4, "fog": 0.8, "size": 0.12, "name": "Kindness"})
	var rest := func(how: String, title: String, text: String) -> void:
		var a := _me(z)
		var st := _st(z)
		st["falls"] = int(st["falls"]) + 1
		host.call("set_flag", "course.rested", true)
		host.call("sound", how, z.transform * a, 0.5)
		host.call("haul_in", "course", [a, a + W(0.001, -0.25, 0), a + W(0.002, -0.9, 0), BACK[0] + W(0, 0.0, 0.0)], 3.4, {"dark": 1.0, "then": func() -> void:
			st["was"] = Vector3.INF
			host.call("toast", title, text, 8.0)})
	z.call("use", W(x0 + 0.70, y + 0.55, z0 + 1.4), "Lie down", func(_c: Dictionary) -> bool:
		rest.call("cloth", "The Kindness", "You slept very well. You are at the beginning.\n\n*No. 8* spares one nothing. Somebody has put your shoes beside you, side by side.")
		return true, {"kind": "use", "id": "bed", "reach": 2.0, "name": "A bed", "sub": "The covers are turned back", "box": [x0 + 0.2, y + 0.3, z0 + 0.42, x0 + 1.04, y + 0.62, z0 + 2.4]})
	z.call("use", W(x0 + 1.42, y + 0.55, z0 + 0.75), "Eat", func(_c: Dictionary) -> bool:
		rest.call("water", "The Kindness", "It was very good soup. There was something in it, but it was very good soup.\n\nYou are at the beginning.")
		return true, {"kind": "use", "id": "soup", "reach": 1.8, "name": "A bowl", "sub": "Still hot. Nobody has been seen to bring it", "box": [x0 + 1.30, y + 0.44, z0 + 0.63, x0 + 1.54, y + 0.56, z0 + 0.87]})


# ------------------------------------------------------------------ the bell
static func _bell(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var y := 5.0
	k.stair("n.bas", 0.0, YS[6], -56.25, 2.7, 0.1425, 0.28, 8)
	k.flat("f.yard", rect(-6.9, -69.2, 7.2, -58.49), y)
	k.sol_floor(rect(-6.9, -69.2, 7.2, -58.49), y, 0.6)
	var o := {"step": 0.55, "amp": 0.6, "size": 3.0, "seed": 401, "body": false, "foot": 0.8, "strata": 0.9, "lid": true}
	Crag.wall(k, "s.rock", PackedVector2Array([V(-6.9, -58.45), V(-3.0, -58.52), V(3.0, -58.50), V(7.2, -58.45)]), PIT, y - 0.03, o.merged({"at": V(0, 60)}, true))
	for s: float in [-1.0, 1.0]:
		Crag.wall(k, "s.rock", PackedVector2Array([V(s * 1.32, -56.1), V(s * 1.42, -57.4), V(s * 1.34, -58.6)]), PIT, 3.90, o.merged({"at": V(s * 60.0, -57.0), "seed": 407 + int(s), "lid": 0.30}, true))
		k.bx("n.bas", minf(s * 1.35, s * 6.9), y - 0.17, -58.80, maxf(s * 1.35, s * 6.9), y + 0.02, -58.42, 0.02)
		# a rope on iron pins along the edge
		for j in 4:
			var x := s * (1.55 + 1.6 * j)
			k.lathe_at("n.iron", V(x, -58.62), PackedVector2Array([V(0.08, y + 0.02), V(0.08, y + 0.05), V(0.020, y + 0.07), V(0.016, y + 0.86), V(0.034, y + 0.89), V(0.0, y + 0.94)]), 10)
			if j > 0:
				var pts := PackedVector3Array()
				for c in 7:
					var u := c / 6.0
					pts.append(W(x - s * 1.6 * (1.0 - u), y + 0.84 - 0.20 * sin(u * PI), -58.62))
				k.tube("n.ropek", pts, 0.013, 6)
		k.sol_box(minf(s * 1.5, s * 6.9), y, -58.68, maxf(s * 1.5, s * 6.9), y + 1.0, -58.56)
		# nobody goes round the white room: black stone from it to the rock, and thorns on that
		k.wall("n.dry", V(s * 2.24, -60.3) if s > 0.0 else V(-6.9, -60.3), V(7.2, -60.3) if s > 0.0 else V(-2.24, -60.3), 0.5, y, y + 2.35, [], {"at": V(s * 4.0, -50.0), "back": true, "solid": true})
		k.bx("n.slate", minf(s * 2.24, s * 7.0), y + 2.35, -60.86, maxf(s * 2.24, s * 7.0), y + 2.43, -60.24, 0.015)
		for j in 30:
			var d := W(P.h1(j, 421) - 0.5, 1.3, P.h1(j, 422) - 0.5).normalized()
			k.put("thorn", Transform3D(Basis(Quaternion(Vector3.RIGHT, d)).scaled(Vector3.ONE * (0.55 + 0.5 * P.h1(j, 423))), W(s * (2.4 + 4.4 * j / 29.0), y + 2.42, -60.55 + 0.22 * (P.h1(j, 424) - 0.5))))
	# the west side of it: masonry between two rocks, with the door in it by which one leaves
	k.wall("n.wall", V(-6.4, -58.2), V(-6.4, -69.2), 0.8, y, 8.75, [{"s": 4.8, "w": 1.4, "h": 2.3, "y": y}], {"at": V(0, -64), "revkey": "n.lac", "sillkey": "f.yard"})
	k.push(k.at(W(-6.4, y, -63.0), PI * 0.5))
	O.frame(k, 1.4, 2.3, {"hue": "none", "cloth": false})
	k.pop()
	_leaned(k, y)
	# the bell: from a trunk between the walls, like everything here. One can stand under it and look up into it
	var at := BELL + W(0, 3.72, 0)
	trunk(k, BELL.z, at.y + 0.20, 0.20, -6.9, 6.6, 21)
	trunk(k, BELL.z - 0.52, at.y + 0.02, 0.13, -6.9, 6.6, 22)
	k.tube("n.rope", PackedVector3Array([at + W(-0.22, 0.42, 0.0), at + W(-0.22, 0.05, -0.24), at + W(0.22, 0.05, -0.24), at + W(0.22, 0.42, 0.0), at + W(-0.22, 0.44, 0.02)]), 0.030, 6)
	var q := Kit.new()
	q.push(q.at(W(0, -1.62, 0)))
	q.lathe("n.brz", PackedVector2Array([V(0.600, 0.0), V(0.610, 0.035), V(0.585, 0.09), V(0.540, 0.20), V(0.510, 0.38), V(0.490, 0.39), V(0.490, 0.42), V(0.505, 0.43), V(0.470, 0.66), V(0.440, 0.90), V(0.448, 0.91), V(0.448, 0.94), V(0.426, 0.95), V(0.365, 1.08), V(0.235, 1.17), V(0.0, 1.19)]), 44)
	q.lathe("n.gilt", PackedVector2Array([V(0.606, 0.006), V(0.6165, 0.014), V(0.6165, 0.030), V(0.609, 0.040)]), 44)      # (its lip is bright from being rung)
	q.lathe("n.brz", PackedVector2Array([V(0.0, 1.08), V(0.23, 1.08), V(0.34, 1.00), V(0.40, 0.86), V(0.46, 0.38), V(0.51, 0.10), V(0.600, 0.0)]), 44)
	for j in 24:
		var a := TAU * j / 24.0
		q.put(O.boss(q, 0.034), q.at(W(sin(a) * 0.450, 0.79, cos(a) * 0.450), a))
	for j in 4:      # its panels: the wheel on every other
		var a := TAU * j / 4.0
		q.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.13), W(sin(a) * 0.496, 0.60, cos(a) * 0.496)))
		O.wheel(q, 0.115, {"rim": "n.giltb", "spoke": "n.giltb", "iron": "n.iron", "thick": 0.012, "beads": false})
		q.pop()
	q.pop()
	q.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.12, -0.44, 0), W(-0.12, 0.02, 0), W(0.12, 0.02, 0), W(0.12, -0.44, 0)]), 0.10, 5), 0.036, 8, true)
	var bell: Node3D = z.call("mover", "Bell", q, Transform3D(Basis.IDENTITY, at))
	var c := Kit.new()
	c.tube("n.iron", PackedVector3Array([W(0, -0.62, 0), W(0, -1.50, 0)]), 0.018, 8, true)
	c.ball("n.iron", W(0, -1.50, 0), 0.085, 14)
	c.tube("n.ropek", PackedVector3Array([W(0, -1.58, 0), W(0.01, -2.1, 0.01), W(0, -2.62, 0)]), 0.017, 7, true)
	c.ball("c.black", W(0, -2.66, 0), 0.062, 12)
	c.lathe("c.black", PackedVector2Array([V(0.0, -2.98), V(0.045, -2.97), V(0.030, -2.74), V(0.0, -2.70)]), 10)
	var clap: Node3D = z.call("mover", "Clapper", c, Transform3D(Basis.IDENTITY, at))
	var w := Kit.new()
	w.ball("c.wool", W(0, -1.50, 0), 0.17, 16, 0.92)
	for j in 3:
		w.tube("n.rope", PackedVector3Array([W(-0.17, -1.44 - 0.06 * j, 0.0), W(0, -1.44 - 0.06 * j, 0.172), W(0.17, -1.44 - 0.06 * j, 0.0), W(0, -1.44 - 0.06 * j, -0.172), W(-0.17, -1.44 - 0.06 * j, 0.0)]), 0.008, 5)
	var wool: Node3D = z.call("mover", "Wool", w, Transform3D(Basis.IDENTITY, at))
	var sw := {"a": 0.0, "t": 0.0}
	var st := _st(z)
	z.call("tick", func(dt: float) -> void:
		wool.visible = not bool(st["run"]) and float(sw["a"]) < 0.02
		if float(sw["a"]) < 0.0005:
			return
		sw["t"] = float(sw["t"]) + dt
		sw["a"] = float(sw["a"]) * exp(-dt * 0.42)
		bell.rotation.x = float(sw["a"]) * sin(float(sw["t"]) * 3.3)
		clap.rotation.x = float(sw["a"]) * 1.7 * sin(float(sw["t"]) * 3.3 - 0.9))
	z.call("use", BELL + W(0, 1.02, 0), "Ring the bell", func(_c: Dictionary) -> bool:
		return _ring(z, sw), {"kind": "use", "id": "bell", "reach": 2.6, "name": "The bell", "sub": "It is heard in the kitchens", "round": 0.35})
	# the board of times; a broom has been left against it
	k.push(k.at(W(-3.35, y, -67.35), 0.16))
	for s: float in [-1.0, 1.0]:
		k.sb("n.lac", s * 1.30 - 0.06, 0.0, -0.06, s * 1.30 + 0.06, 2.42, 0.06, 0.01)
	k.bx("n.lac", -1.34, 0.72, -0.03, 1.34, 2.28, 0.03, 0.01)
	k.panel(BnMats.page(z.get("mats"), "times", V(2.2, 1.42), 8, 83.0, {"on": "wood"}), W(-0.98, 0.79, 0.034), W(1.22, 0.79, 0.034), W(1.22, 2.21, 0.034), W(-0.98, 2.21, 0.034), Vector3.BACK)
	k.bx("n.giltb", -1.24, 0.755, 0.031, 1.24, 0.765, 0.036)
	k.bx("n.giltb", -1.24, 2.235, 0.031, 1.24, 2.245, 0.036)
	k.taper("n.slate", rect(-1.62, -0.30, 1.62, 0.36), 2.40, rect(-1.45, -0.03, 1.45, 0.03), 2.66, {})
	k.flat("n.slate", rect(-1.62, -0.30, 1.62, 0.36), 2.401, false)
	k.bx("n.lac", -1.60, 2.34, -0.28, 1.60, 2.41, 0.34, 0.01)
	k.push(Transform3D(Basis(Vector3.BACK, 0.62), W(-1.12, 2.115, 0.036)))      # the first of them signs with a broom
	k.bx("n.gilt", -0.0055, -0.02, 0.0, 0.0055, 0.125, 0.006)
	O.slab(k, "n.gilt", PackedVector2Array([V(-0.014, -0.02), V(0.014, -0.02), V(0.040, -0.115), V(-0.040, -0.115)]), 0.0, 0.006)
	k.pop()
	for r in range(1, 8):      # the others with a thumb, in soot; and strokes for the nights it took
		k.push(k.at(W(-1.12, 2.12 - 0.177 * r, 0.034)))
		O.slab(k, "n.pale", _disc(0.026, 1.35), 0.0, 0.003)
		k.pop()
	k.pop()
	k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.17) * Basis(Vector3.BACK, 0.10), W(-1.72, y, -66.95)))
	# and the pegs where the belts are when they come back; eight, and one that has been waiting
	k.push(k.at(W(3.2, y, -67.6), -0.10))
	for s: float in [-1.0, 1.0]:
		k.sb("n.lac", s * 1.20 - 0.05, 0.0, -0.05, s * 1.20 + 0.05, 1.86, 0.05, 0.01)
	k.bx("n.lac", -1.30, 1.56, -0.02, 1.30, 1.70, 0.03, 0.008)
	k.bx("n.giltb", -1.30, 1.625, 0.03, 1.30, 1.635, 0.034)
	for j in 9:
		var x := -1.0 + 0.25 * j
		k.lathe_z("n.iron", W(x, 1.63, 0.11), 0.010, 0.09, 8)
		if j != 4:
			_belt(k, x, "c.black", 0.62 + 0.10 * P.h1(j, 431))
	k.pop()
	O.brazier(k, W(4.7, y, -64.6), 0.44, 0.84)
	icicles(k, W(-6.0, 8.95, BELL.z), W(6.0, 8.95, BELL.z), 14, 0.7, 441)
	k.push(k.at(W(-3.35, y, -67.35), 0.16))
	k.put(O.lantern(k, 0.05, 0.10, 0.25, "p.oil"), k.at(W(1.47, 2.34, 0.22)))
	k.pop()
	# snow: what comes down here is swept, or blown against the rock, and lies along its foot with a ragged edge; deepest in the two corners
	var rows: Array = []
	for a in 8:
		var t := a / 7.0
		var row := PackedVector3Array()
		for b in 91:
			var x := -6.7 + 0.15 * b
			var far := pow(absf(x) / 6.7, 2.0)
			var z0 := -67.55 + 0.95 * far + 0.24 * sin(x * 1.1 + 0.6) + 0.15 * sin(x * 2.7 + 2.0) + 0.07 * sin(x * 6.1) + 0.035 * sin(x * 13.7)
			var h := (0.17 + 0.42 * far) * (1.0 + 0.22 * sin(x * 0.8 + 1.0))
			row.append(W(x, y + 0.003 + h * t * t * (3.0 - 2.0 * t) + (0.012 * sin(x * 3.3 + t * 5.0) * t * (1.0 - t)), lerpf(z0, -69.15, t)))
		rows.append(row)
	k.sheet("n.snow", rows, false, 1.0)
	P.from_above(k, "n.snow", 8 * 91)
	for hm: Array in [["f.damp", -0.10, 0.52, 0.002], ["f.snow", -0.14, 0.17, 0.004]]:      # (its edge is not cut: it frays, and the stone before it is wet)
		var a0 := PackedVector2Array()
		var a1 := PackedVector2Array()
		for p: Vector3 in rows[0]:
			a0.append(V(p.x, p.z + float(hm[1])))
			a1.append(V(p.x, p.z + float(hm[2])))
		Tread.hem(k, a0, a1, y + float(hm[3]), hm[0])
	_drift(k, W(6.2, y, -62.6), 1.0, 0.16)
	Tread.way(k, PackedVector2Array([V(0.0, -62.4), V(0.2, -63.8), V(0.0, -65.4)]), y)
	Tread.way(k, PackedVector2Array([V(0.0, -64.6), V(-2.0, -63.9), V(-4.2, -63.1), V(-6.1, -63.0)]), y)
	# a small lamp hangs behind the bell on an arm from the second trunk: whoever comes out of the white room sees its edge
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.33, at.y + 0.10, BELL.z - 0.52), W(-0.33, at.y + 0.16, BELL.z - 1.24), W(-0.33, at.y - 0.10, BELL.z - 1.24)]), 0.10, 4), 0.014, 6)
	k.put(O.lantern(k, 1.05, 0.10, 0.25, "p.oil"), k.at(W(-0.33, at.y - 0.08, BELL.z - 1.24)))


## WHERE THEY HAVE LEANED: whoever gets as far as this has nine steps to go to the bell, and stands at the wall first. Their hands are on it, in ash, at the height of a chest:
## right hands, nearly all of them. Three have slipped
static func _leaned(k: Kit, y: float) -> void:
	k.push(k.at(W(-6.4, y, -66.35), PI * 0.5))      # (along the wall x, and -x is toward the door)
	var b := k.buf("s.ash")
	for j in 64:
		var slip: float = {11: 0.30, 29: 0.46, 50: 0.22}.get(j, 0.0)
		var x := lerpf(-1.62, 1.66, pow(P.h1(j, 451), 1.35)) + 0.10 * (P.h1(j, 452) - 0.5)
		var h := 1.37 + 0.30 * (P.h1(j, 453) + P.h1(j, 454) - 1.0) - 0.05 * x
		var t := Transform3D(Basis(Vector3.BACK, 0.0 if slip > 0.0 else 0.62 * (P.h1(j, 455) - 0.42)), W(x, h, 0.004))
		var side := -1.0 if j % 21 == 8 else 1.0
		var base := b.v.size()
		for c: Vector2 in [V(-0.11, -0.10 - slip), V(-0.11, 0.17), V(0.11, 0.17), V(0.11, -0.10 - slip)]:
			b.v.append(k.xf * (t * W(c.x, c.y, 0.0)))
			b.n.append((k.xf.basis * Vector3.BACK).normalized())
			b.t.append_array(PackedFloat32Array([0.0, 1.0, 0.0, 1.0]))
			b.u.append(V(c.x * side + (4.0 if slip > 0.0 else 0.0), c.y))
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
	k.pop()
	# somebody keeps a lamp burning under them
	k.push(k.at(LEAN, 0.3))
	k.sb("n.bas", -0.13, 0.0, -0.11, 0.13, 0.16, 0.11, 0.015)
	k.pop()
	O.light_butter(k, LEAN + W(0, 0.16, 0), 0.0, 1.3)


## a little snow that has come to lie at c, so far across and so deep
static func _drift(k: Kit, c: Vector3, r: float, h: float, key := "n.snow", damp := true) -> void:
	var rows: Array = []
	for a in 6:
		var t := lerpf(0.004, 1.0, a / 5.0)
		var row := PackedVector3Array()
		for b in 25:
			var th := TAU * b / 24.0
			var e := r * (0.80 + 0.14 * sin(th * 3.0 + c.x * 5.0) + 0.09 * sin(th * 5.0 + c.z * 3.0))
			row.append(c + W(cos(th) * e * t, h * pow(cos(t * PI * 0.5), 1.5) * (1.0 + 0.12 * sin(th * 2.0 + c.z)) - 0.006 * t, sin(th) * e * t * 0.82))
		rows.append(row)
	k.sheet(key, rows, true, 1.0)
	P.from_above(k, key, 6 * 25)
	if damp:      # (it melts at its rim, and the stone round it is wet)
		Tread.blot(k, V(c.x, c.z), r * 1.05 + 0.26, c.y + 0.002, "f.damp")
		Tread.blot(k, V(c.x, c.z), r * 1.20 + 0.05, c.y + 0.006, "f.snow")


static func _disc(r: float, sy := 1.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 12:
		p.append(V(cos(TAU * j / 12.0) * r, sin(TAU * j / 12.0) * r * sy))
	return p


## a belt over a peg at (x, 1.63), its two ends hanging. On the peg it lies along it, and further down it turns its face to the room (hung straight, all one saw of it was its edge)
static func _belt(k: Kit, x: float, key: String, l: float) -> void:
	var i := roundi(x * 4.0) + 8
	var rows: Array = []
	for r in 7:
		var a := PI * r / 6.0
		rows.append(PackedVector3Array([W(x - cos(a) * 0.0130, 1.630 + sin(a) * 0.0130, 0.0795), W(x - cos(a) * 0.0130, 1.630 + sin(a) * 0.0130, 0.1145)]))
	k.sheet(key, rows, false, 1.0, true)
	for s: float in [-1.0, 1.0]:
		rows = []
		var turn := s * (1.15 + 0.40 * P.h1(i, 434 + int(s)))
		for r in 12:
			var t := r / 11.0
			var a := turn * smoothstep(0.03, 0.40, t) + 0.10 * sin(t * 5.0 + i) * smoothstep(0.1, 0.5, t)
			var c := W(x + s * (0.0130 + 0.0130 * smoothstep(0.0, 0.35, t)) + 0.005 * sin(t * 3.5 + i * 1.3) * t, 1.630 - (l + 0.05 * s) * t, 0.097 + 0.006 * sin(t * 2.6 + i * 1.7) * t)
			var d := W(sin(a), 0.0, cos(a)) * 0.0175
			rows.append(PackedVector3Array([c - d, c, c + d]))
		k.sheet(key, rows, false, 1.0, true)


static func _ring(z: Node3D, sw: Dictionary) -> bool:
	var host: Node = z.get("host")
	var st := _st(z)
	sw["t"] = 0.0
	if not bool(st["run"]):
		sw["a"] = 0.10
		host.call("sound", "cloth", z.transform * BELL, 0.6)
		host.call("toast", "The bell", "It says nothing. There is wool round its tongue. It is taken off for whoever comes by the other way.", 6.0)
		return true
	var secs := float(st["t"]) - float(st["t0"])
	var falls := int(st["falls"])
	st["run"] = false
	sw["a"] = 0.30
	host.call("sound", "bell", z.transform * (BELL + W(0, 2, 0)), 2.5)
	var best: float = host.call("flag", "course.best", 0.0)
	var first := not bool(host.call("has", "course.done"))
	host.call("set_flag", "course.done", true)
	host.call("set_flag", "course.last", secs)
	host.call("set_flag", "course.falls", falls)
	if best <= 0.0 or secs < best:
		host.call("set_flag", "course.best", secs)
	var how := "%.1f. " % secs
	how += "The hook was not wanted." if falls == 0 else "Fished out once." if falls == 1 else "Fished out twice, and dried." if falls == 2 else "Fished out %d times. The man with the hook asks to be remembered." % falls
	if secs < RECORD:
		how += "\n\nThe house's best was %d. Somebody is already sweeping round the board." % int(RECORD)
	elif best > 0.0 and secs < best:
		how += "\n\nBetter than the last time, which was %.1f." % best
	elif best > 0.0:
		how += "\n\nYou have done it in %.1f." % best
	if first:
		host.call("give", "belt", 1)
		how += "\n\nThere is a belt on the ninth peg. It is yours, and it is black; nobody has dyed it."
	if bool(host.call("flag", "course.bet", false)):
		host.call("set_flag", "course.bet", false)
		if falls == 0:
			host.call("give", "qud", 9)
			how += "\n\nYou had a stick on yourself. Nine, and the bookmaker does not look at you while he counts it."
		else:
			how += "\n\nYou had a stick on yourself, without the hook. It is on the fire."
	host.call("toast", "You have rung the bell", how, 12.0)
	return true


# ------------------------------------------------------------------ the gallery
const BAYS := [-8.05, -12.5, -17.0, -21.5, -26.0, -31.0, -35.6, -40.2, -44.9, -49.4, -53.6, -57.85]
static func _gallery(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var y := 5.0
	var x0 := -9.4
	var x1 := -6.6
	var top := 8.36
	k.flat("f.board", rect(x0, -58.0, x1, -4.0), y + 0.004)      # (over the terrace's flags, where the two meet)
	k.sol_floor(rect(x0 - 0.2, -58.2, x1, -4.0), y, 0.4)
	# back, ends, ceiling
	k.wall("n.rub", V(x0, -4.0), V(x0, -58.0), 0.4, y, top, [], {"at": V(-7, -30)})
	k.wall("n.rub", V(x1, -4.0), V(x0, -4.0), 0.4, y, top, [], {"at": V(-8, -20)})
	k.wall("n.rub", V(-6.7, -6.2), V(-6.7, -4.0), 0.3, y, top, [], {"at": V(-8, -5)})
	k.quad("n.rub", W(-6.7, 7.4, -7.40), W(-6.7, 7.4, -6.20), W(-6.7, top, -6.20), W(-6.7, top, -7.40), Vector3.LEFT)      # (over the way in from the stair)
	k.wall("n.rub", V(x0, -58.0), V(-6.3, -58.0), 0.3, y, top, [{"s": 1.4, "w": 1.2, "h": 2.3, "y": y}], {"at": V(-8, -20), "revkey": "n.lac", "sillkey": "f.board"})
	k.quad("n.tar", W(x0, top, -4.0), W(-6.15, top, -4.0), W(-6.15, top, -58.0), W(x0, top, -58.0), Vector3.DOWN)
	k.bx("n.slate", -7.1, top + 0.005, -58.3, -6.05, top + 0.13, -7.9, 0.015)
	k.sheet("n.snow", [PackedVector3Array([W(-6.08, top + 0.135, -58.3), W(-6.08, top + 0.135, -8.0)]), PackedVector3Array([W(-6.16, top + 0.20, -58.3), W(-6.16, top + 0.20, -8.0)]), PackedVector3Array([W(-6.9, top + 0.34, -58.3), W(-6.9, top + 0.34, -8.0)])], false, 1.0, true)
	icicles(k, W(-6.09, top + 0.02, -8.2), W(-6.09, top + 0.02, -58.0), 120, 0.62, 451)
	for j in 48:      # its rafters above, and under it the ends of what it stands on
		var zz := -8.45 - 1.05 * j
		k.bx("n.beam", x0, top - 0.13, zz - 0.05, -6.17, top, zz + 0.05, 0.008, "tw")
		k.tube("s.log", PackedVector3Array([W(-7.2, y - 0.52, zz), W(-6.12 + 0.12 * P.h1(j, 452), y - 0.50, zz)]), 0.095, 8, true)
	k.bx("n.lac", -6.80, y - 0.42, -58.0, -6.52, y - 0.004, -7.9, 0.015)
	k.bx("n.giltb", -6.52, y - 0.12, -58.0, -6.514, y - 0.10, -7.9)
	icicles(k, W(-6.55, y - 0.41, -8.2), W(-6.55, y - 0.41, -58.0), 100, 0.80, 453)
	# twelve posts, the rail between them, a cloth along the head
	for j in BAYS.size():
		var zz: float = BAYS[j]
		k.sb("n.lac", -6.75, y, zz - 0.085, -6.58, top, zz + 0.085, 0.012)
		k.bx("n.giltb", -6.582, y + 1.3, zz - 0.02, -6.576, top - 0.62, zz + 0.02)
		k.bx("n.bas", -6.80, y, zz - 0.14, -6.53, y + 0.16, zz + 0.14, 0.015)
		for s: float in [-1.0, 1.0]:      # brackets
			k.tube("n.lac", PackedVector3Array([W(-6.665, top - 0.78, zz + s * 0.06), W(-6.665, top - 0.46, zz + s * 0.32), W(-6.665, top - 0.32, zz + s * 0.72)]), [0.05, 0.045, 0.04], 6, true)
		k.sb("n.tar", x0, y, zz - 0.07, x0 + 0.10, top, zz + 0.07, 0.01)
		if j > 0:
			var za: float = BAYS[j - 1]
			O.rail(k, V(-6.665, za - 0.09), V(-6.665, zz + 0.09), y, {"bay": 1.5, "no_first": true, "no_last": true, "fill": "x.step" if j % 3 != 1 else "x.net"})
			k.push(k.at(W(-6.60, 0.0, (za + zz) * 0.5), PI * 0.5))
			var hw := (za - zz) * 0.5 - 0.09
			O.valance(k, "h.black", -hw, hw, top - 0.06, 0.46, 0.0)
			k.pop()
	k.bx("n.lac", -6.77, top - 0.30, -58.0, -6.56, top - 0.02, -7.9, 0.012)
	# benches, in two rows, where there is nothing else
	for q: Array in [[-8.5, -12.2], [-17.5, -25.6], [-31.6, -35.0], [-37.2, -40.0], [-45.4, -52.9]]:
		var za: float = q[0]
		var zb: float = q[1]
		k.sb("n.tar", x0, y, zb, -8.42, y + 0.30, za, 0.012, "wb")
		k.bx("n.giltb", -8.42, y + 0.262, zb, -8.415, y + 0.272, za)
		_bench(k, -9.02, y + 0.30, za, zb)
		_bench(k, -8.16, y, za, zb)
	_glasses(k, y)
	_odds(z, k, y)
	_windlass(z, k, y)
	_horns(k, y)
	# the brazier, and round it the marks of people who were cold
	O.brazier(k, W(-8.55, y, -36.1), 0.36, 0.72)
	k.put(Rooms.stool(k), k.at(W(-9.05, y, -36.8), 0.7))
	k.put(P.bowl(k, "n.tar", 0.05), k.at(W(-9.05, y + 0.43, -36.8)))
	# the last bay has no lamp, and one seat behind a screen
	k.push(k.at(W(-8.62, y, -55.5)))
	k.bx("n.lac", -0.78, 0.0, -0.80, 0.55, 0.16, 0.80, 0.012)
	k.sol_box(-0.78, 0.0, -0.80, 0.55, 0.16, 0.80)
	k.push(k.at(W(-0.12, 0.16, 0), PI * 0.5))
	P.cushion(k, 0.62, 0.16, "c.black", "n.giltb")
	k.pop()
	k.pop()
	k.push(k.at(W(-7.90, y, -55.5), PI * 0.5))
	O.screen(k, "x.star", -0.95, 0.0, 0.95, 1.52, 0.0, {"solid": true})
	k.pop()
	k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.12) * Basis(Vector3.UP, 1.1), W(-9.12, y + 0.02, -56.75)))
	# eight lanterns; and a ninth
	for j in 9:
		var zz: float = [-10.3, -14.8, -19.3, -23.8, -28.5, -33.3, -42.6, -47.2, -55.5][j]
		k.put(O.lantern(k, 0.24, 0.19, 0.44, "p.oil" if j < 8 else "p.dark"), k.at(W(-7.15, top - 0.02, zz)))


static func _bench(k: Kit, x: float, y: float, za: float, zb: float) -> void:
	k.bx("n.beam", x - 0.17, y + 0.38, zb, x + 0.17, y + 0.43, za, 0.010)
	var n := maxi(2, int(roundf((za - zb) / 1.5)))
	for j in n + 1:
		var zz := lerpf(za - 0.18, zb + 0.18, j / float(n))
		k.bx("n.beam", x - 0.14, y, zz - 0.035, x + 0.14, y + 0.38, zz + 0.035, 0.006)
	k.sol_box(x - 0.17, y, zb, x + 0.17, y + 0.43, za)
	for j in int((za - zb) / 0.62):      # felts, for those who come every week
		if P.h1(j, int(-za * 10.0 + x)) < 0.45:
			continue
		var zz := za - 0.35 - 0.62 * j
		k.push(k.at(W(x, y + 0.432, zz), 0.16 * (P.h1(j, 461) - 0.5)))
		k.bx(["n.felt", "c.wool", "n.hide"][j % 3], -0.155, 0.0, -0.21, 0.155, 0.018, 0.21, 0.008)
		k.pop()


## what is left between the seats of a Tarsde: cups, a pair of shoes, nutshells
static func _glasses(k: Kit, y: float) -> void:
	for j in 16:
		var zz := -9.0 - 43.0 * P.h1(j, 471)
		if zz < -26.0 and zz > -31.5 or zz < -40.0 and zz > -45.4 or zz < -12.4 and zz > -17.4 or zz < -35.0 and zz > -37.2:
			continue
		k.put(P.bowl(k, ["n.tar", "n.white", "n.brz"][j % 3], 0.045), k.at(W(-8.10 if j % 2 == 0 else -9.0, y + (0.432 if j % 2 == 0 else 0.732), zz)))


## the book: who will fall, and of what
static func _odds(z: Node3D, k: Kit, y: float) -> void:
	var host: Node = z.get("host")
	k.push(k.at(W(-9.36, y + 0.62, -14.75), PI * 0.5))
	Relics.tallies(k, 3.0, 1.72)
	k.pop()
	k.sb("n.lac", -8.42, y, -16.2, -8.02, y + 0.92, -13.6, 0.014)
	k.bx("n.lac", -8.48, y + 0.92, -16.28, -7.94, y + 0.97, -13.52, 0.012)
	k.bx("n.giltb", -7.94, y + 0.94, -16.26, -7.934, y + 0.95, -13.54)
	for j in 8:      # on its front a hole for each of them, to put the stick in; a ninth has been nailed up
		k.push(k.at(W(-8.02, y + 0.58, -13.86 - 0.26 * j), PI * 0.5))
		k.lathe_z("n.giltb", W(0, 0, 0.006), 0.052, 0.012, 16)
		k.lathe_z("n.tar", W(0, 0, 0.010), 0.036, 0.014, 14)
		k.pop()
	k.bx("n.pale", -8.022, y + 0.52, -16.02, -8.008, y + 0.64, -15.90, 0.004)
	k.put(P.coins(k, 0.15, 0.04), k.at(W(-8.28, y + 0.97, -15.8)))
	k.put(P.bowl(k, "n.brz", 0.12), k.at(W(-8.22, y + 0.97, -14.0)))
	k.push(k.at(W(-8.24, y + 0.97, -14.9)))      # a balance
	k.lathe("n.brz", PackedVector2Array([V(0.075, 0.0), V(0.075, 0.012), V(0.012, 0.03), V(0.009, 0.36), V(0.018, 0.375), V(0.0, 0.40)]), 14)
	k.tube("n.brz", PackedVector3Array([W(0, 0.352, -0.20), W(0, 0.366, 0), W(0, 0.340, 0.20)]), 0.006, 6)
	for s: float in [-1.0, 1.0]:
		var yy := 0.352 if s < 0.0 else 0.340
		for a: float in [0.0, 2.09, 4.19]:
			k.tube("n.brz", PackedVector3Array([W(0, yy, s * 0.20), W(cos(a) * 0.055, yy - 0.20, s * 0.20 + sin(a) * 0.055)]), 0.0016, 4)
		k.lathe_at("n.brz", V(0, s * 0.20), PackedVector2Array([V(0.0, yy - 0.215), V(0.04, yy - 0.210), V(0.06, yy - 0.196), V(0.058, yy - 0.196), V(0.0, yy - 0.206)]), 14)
	k.pop()
	k.put(Rooms.stool(k), k.at(W(-9.0, y, -15.1), 0.3))
	z.call("use", W(-8.10, y + 0.80, -14.9), "Put one on yourself", func(_c: Dictionary) -> bool:
		if bool(host.call("flag", "course.bet", false)):
			host.call("toast", "The book", "You are down already. One stick, on nobody else.", 5.0)
			return true
		if not bool(host.call("hand_over", "qud")):
			host.call("toast", "The book", "It is one qud. There is a bowl for it, and a line in chalk that says how many have promised to pay tomorrow.", 6.0)
			return true
		host.call("set_flag", "course.bet", true)
		host.call("sound", "coin", z.transform * W(-8.24, y + 1.0, -14.9), 0.8)
		host.call("toast", "The book", "Nine for one that you ring the bell without the hook. The stick goes on the nail at the top, which is a short nail.", 8.0)
		return true, {"kind": "use", "id": "bet", "reach": 1.9, "name": "The book", "sub": "Eight holes, one for each", "box": [-8.48, y + 0.4, -16.28, -7.93, y + 1.0, -13.52]})


## the windlass, its rope, and the hook: how one comes out of the net
static func _windlass(z: Node3D, k: Kit, y: float) -> void:
	var c := W(-7.72, y, -28.55)
	for s: float in [-1.0, 1.0]:
		k.sb("n.tar", c.x - 0.34, y, c.z + s * 0.62 - 0.06, c.x + 0.34, y + 0.10, c.z + s * 0.62 + 0.06, 0.01)
		for t: float in [-1.0, 1.0]:
			k.tube("n.tar", PackedVector3Array([W(c.x + t * 0.28, y + 0.08, c.z + s * 0.62), W(c.x, y + 0.86, c.z + s * 0.62)]), 0.045, 7, true)
	k.sol_box(c.x - 0.36, y, c.z - 0.82, c.x + 0.36, y + 0.95, c.z + 0.82)
	k.push(k.at(W(c.x, y + 0.80, c.z)))
	k.lathe_z("s.log", W(0, 0, -0.80), 0.105, 1.60, 14, true)
	for j in 13:
		var pts := PackedVector3Array()
		for a in 15:
			var b := TAU * a / 14.0
			pts.append(W(cos(b) * 0.128, sin(b) * 0.128, -0.42 + 0.052 * j + 0.052 * a / 14.0))
		k.tube("n.rope", pts, 0.024, 6)
	for s: float in [-1.0, 1.0]:      # four bars at each end; a fifth would only be in the way
		for a in 2:
			var b := 0.35 + PI * 0.5 * a + (0.5 if s > 0.0 else 0.0)
			k.tube("n.tar", PackedVector3Array([W(-cos(b) * 0.52, -sin(b) * 0.52, s * 0.74), W(cos(b) * 0.52, sin(b) * 0.52, s * 0.74)]), 0.022, 7, true)
	k.pop()
	# the jib, out over the pit
	k.tube("s.log", PackedVector3Array([W(-7.05, y + 0.02, c.z), W(-6.45, y + 1.9, c.z), W(-5.15, y + 3.05, c.z)]), [0.10, 0.09, 0.07], 10, true)
	k.tube("n.rope", PackedVector3Array([W(-7.15, 8.0, c.z), W(-5.2, y + 3.0, c.z)]), 0.014, 5)
	k.push(k.at(W(-5.12, y + 2.94, c.z)))
	k.lathe_z("n.iron", W(0, 0, -0.03), 0.085, 0.06, 18, true)
	k.pop()
	k.tube("n.rope", PackedVector3Array([W(c.x + 0.09, y + 0.91, c.z), W(-6.35, y + 2.15, c.z), W(-5.18, y + 3.03, c.z), W(-5.05, y + 2.98, c.z), W(-5.02, y + 2.86, c.z), W(-5.02, y + 0.30, c.z)]), 0.018, 6)
	k.push(k.at(W(-5.02, y + 0.30, c.z)))      # the hook: its point has been turned in, for manners
	k.lathe("n.iron", PackedVector2Array([V(0.0, -0.16), V(0.030, -0.15), V(0.034, 0.0), V(0.016, 0.04), V(0.0, 0.05)]), 10)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(0, -0.12, 0), W(0, -0.40, 0), W(0.22, -0.44, 0), W(0.22, -0.20, 0), W(0.10, -0.18, 0), W(0.10, -0.27, 0)]), 0.07, 5), 0.019, 8, true)
	k.pop()
	for j in 4:      # what one is given afterwards
		k.bx(["c.wool", "n.felt", "c.sack", "c.wool"][j], -9.33 + 0.02 * j, y + 0.085 * j, -30.5 + 0.03 * j, -8.80 - 0.015 * j, y + 0.085 * (j + 1) - 0.008, -29.7 - 0.02 * j, 0.03)
	k.sol_box(-9.35, y, -30.5, -8.80, y + 0.34, -29.7)
	k.put(P.rope(k, 0.24, "n.rope"), k.at(W(-9.398, y + 1.62, -27.4), PI * 0.5))      # (it hangs: a coil of this kind has its nail at the top)


## into the Dark one cannot see. Eight horns lie along the rail there, to listen with
static func _horns(k: Kit, y: float) -> void:
	if not k.has_part("earhorn"):
		var p := k.part("earhorn", 40.0)
		p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))      # (its mouth to +x)
		p.lathe("n.brz", PackedVector2Array([V(0.0, -0.30), V(0.012, -0.30), V(0.014, -0.26), V(0.022, -0.05), V(0.045, 0.12), V(0.095, 0.24), V(0.150, 0.30), V(0.158, 0.305)]), 20)
		p.lathe("n.gilt2", PackedVector2Array([V(0.158, 0.305), V(0.146, 0.297), V(0.090, 0.235), V(0.040, 0.115), V(0.0, 0.0)]), 20)
		p.pop()
	for j in 9:
		if j == 6:
			continue
		var zz := -41.0 - 0.46 * j - (0.9 if j > 7 else 0.0)
		if zz < -44.7:
			zz -= 0.4
		k.put("earhorn", Transform3D(Basis(Vector3.UP, 0.30 + 0.05 * sin(j * 2.0)) * Basis(Vector3.BACK, -0.16), W(-6.55, y + 1.13, zz)))
		k.bx("n.iron", -6.70, y + 1.02, zz - 0.012, -6.63, y + 1.10, zz + 0.012)
	k.put(Rooms.stool(k), k.at(W(-7.6, y, -41.5), 0.2))
	k.put(Rooms.stool(k), k.at(W(-7.7, y, -42.9), 1.0))
	k.put(Rooms.stool(k), k.at(W(-7.5, y, -44.0), 0.5))


# ------------------------------------------------------------------ where the winners go out
static func _lobby(z: Node3D, k: Kit) -> void:
	var y := 5.0
	var h := 2.8
	var at := {"at": V(-9.6, -63.0), "revkey": "n.lac", "sillkey": "f.nflag"}
	k.flat("f.nflag", rect(-12.4, -64.2, -7.2, -61.8), y)
	k.sol_floor(rect(-13.8, -64.2, -6.2, -57.9), y, 0.5)
	k.wall("n.wash", V(-12.4, -61.8), V(-12.4, -64.2), 1.4, y, y + h, [{"s": 1.2, "w": 1.4, "h": 2.3, "y": y, "deep": 0.602, "nosill": true}], at)
	k.flat("f.nflag", rect(-13.002, -63.7, -12.38, -62.3), y + 0.004)
	k.wall("n.wash", V(-12.4, -64.2), V(-7.2, -64.2), 0.3, y, y + h, [{"s": LEDGE.x + 12.4, "w": LEDGE_W, "h": LEDGE_H, "y": LEDGE.y, "deep": 0.17, "shut": true}], at)
	_ledge(k)
	k.wall("n.wash", V(-7.2, -64.2), V(-7.2, -61.8), 0.05, y, y + h, [{"s": 1.2, "w": 1.4, "h": 2.3, "y": y, "deep": 0.004}], at)
	k.wall("n.wash", V(-7.2, -61.8), V(-12.4, -61.8), 0.1, y, y + h, [{"s": 0.8, "w": 1.2, "h": 2.3, "y": y}], at)
	k.flat("n.lac", rect(-12.4, -64.2, -7.2, -61.8), y + h, false)
	for j in 5:
		k.bx("n.beam", -12.0 + 1.1 * j, y + h - 0.14, -64.2, -11.88 + 1.1 * j, y + h, -61.8, 0.008, "t")
	# the corridor from the gallery
	k.flat("f.board", rect(-8.6, -61.7, -7.4, -58.3), y)
	for q: Array in [[-8.6, 1.0], [-7.4, -1.0]]:
		var x: float = q[0]
		k.quad("n.wash", W(x, y, -61.7), W(x, y, -58.3), W(x, y + 2.3, -58.3), W(x, y + 2.3, -61.7), W(q[1], 0, 0))
		k.sol_box(minf(x, x - float(q[1]) * 0.4), y, -61.8, maxf(x, x - float(q[1]) * 0.4), y + 2.3, -58.0)
	k.quad("n.lac", W(-8.6, y + 2.3, -61.7), W(-7.4, y + 2.3, -61.7), W(-7.4, y + 2.3, -58.3), W(-8.6, y + 2.3, -58.3), Vector3.DOWN)
	k.push(k.at(W(-7.4, y + 1.36, -60.55), -PI * 0.5))      # (a flame in it, or it was a black hole beside the brightest thing in the room)
	k.sb("n.bas", -0.085, -0.050, 0.0, 0.085, 0.0, 0.150, 0.006)
	k.sb("n.bas", -0.050, -0.110, 0.0, 0.050, -0.050, 0.080, 0.006)
	k.pop()
	O.light_butter(k, W(-7.480, y + 1.36, -60.55), 0.0, 1.15)
	# a mirror of black steel; under it a basin; over it nothing
	k.push(k.at(W(-9.9, y, -64.2)))
	k.bx("n.lac", -0.46, 0.92, 0.0, 0.46, 2.18, 0.05, 0.012)
	for e: Array in [[-0.42, 0.96, 0.42, 0.975], [-0.42, 2.125, 0.42, 2.14], [-0.42, 0.96, -0.405, 2.14], [0.405, 0.96, 0.42, 2.14]]:
		k.bx("n.gilt", e[0], e[1], 0.05, e[2], e[3], 0.058)
	k.quad("n.blade2", W(-0.40, 0.98, 0.053), W(0.40, 0.98, 0.053), W(0.40, 2.12, 0.053), W(-0.40, 2.12, 0.053), Vector3.BACK)
	k.sb("n.bas", -0.30, 0.0, 0.05, 0.30, 0.62, 0.45, 0.02)
	k.lathe_at("n.brz", V(0, 0.25), PackedVector2Array([V(0.0, 0.64), V(0.12, 0.64), V(0.21, 0.70), V(0.24, 0.76), V(0.255, 0.76), V(0.255, 0.77), V(0.225, 0.77), V(0.18, 0.70), V(0.0, 0.665)]), 24)
	k.lathe_at("water", V(0, 0.25), PackedVector2Array([V(0.21, 0.735), V(0.0, 0.736)]), 20)
	k.pop()
	k.push(k.at(W(-11.4, y, -61.8), PI))
	k.sb("n.beam", -0.62, 0.36, 0.0, 0.62, 0.42, 0.34, 0.01)
	for s: float in [-1.0, 1.0]:
		k.bx("n.beam", s * 0.52 - 0.03, 0.0, 0.04, s * 0.52 + 0.03, 0.36, 0.30, 0.006)
	k.pop()
	k.put(P.pair(k, 3), k.at(W(-11.2, y, -62.25), PI))
	k.put(P.hanglamp(k, 0.19, 0.58), k.at(W(-9.74, y + 2.08, -62.95)))
	O.hanging(k, z.get("mats"), "h.bone", 0.92, 1.62, {"p": W(-9.74, y + 2.34, -61.86), "yaw": PI, "mat": {"seed": 47.0}})
	var l := Relics.arm_lamp(k, W(-11.6, y + 2.0, -64.18), 0.32)
	z.set_meta("lobby_lamp", l)
	# (the door itself is the kora's, bn_z_kora.gd: from there it is seen when nothing of this is drawn)


const LEDGE := Vector3(-8.86, 6.0, -64.2)      # the middle of its edge at the wall
const LEDGE_W := 0.66
const LEDGE_H := 0.60


## what whoever has rung the bell comes to first: a recess as high as a chest with a small flame in it. Eight rolls of linen and one that has been begun, salve, a needle with
## the thread already in it; and a bowl
static func _ledge(k: Kit) -> void:
	var hw := LEDGE_W * 0.5
	k.push(k.at(LEDGE))
	O.niche(k, LEDGE_W, LEDGE_H, 0.17, {"back": "n.giltb", "side": "n.lac", "steps": 0})
	k.push(k.at(W(0, 0, -0.006)))
	O.cusped(k, "n.lac", LEDGE_W - 0.006, LEDGE_H, {"spring": 0.27, "rise": 0.27, "foils": 7, "depth": 0.030, "t": 0.030, "lw": 0.0055})
	k.pop()
	for e: Array in [[-hw - 0.016, 0.0, -hw - 0.004, LEDGE_H + 0.016], [hw + 0.004, 0.0, hw + 0.016, LEDGE_H + 0.016], [-hw - 0.004, LEDGE_H + 0.004, hw + 0.004, LEDGE_H + 0.016]]:
		k.bx("n.giltb", e[0], e[1], 0.0, e[2], e[3], 0.008, 0.0, "n")
	k.sb("n.bas", -0.41, -0.055, 0.0, 0.41, 0.0, 0.19, 0.008)
	for s: float in [-1.0, 1.0]:
		k.sb("n.bas", s * 0.27 - 0.034, -0.155, 0.0, s * 0.27 + 0.034, -0.105, 0.070, 0.007)
		k.sb("n.bas", s * 0.27 - 0.034, -0.105, 0.0, s * 0.27 + 0.034, -0.055, 0.135, 0.007)
	k.sol_box(-0.41, -0.155, 0.0, 0.41, 0.0, 0.19)
	O.light_butter(k, W(-0.235, 0.004, -0.062), 0.0, 1.25)
	if not k.has_part("linroll"):      # (lying, its ends to the front and the back)
		var p := k.part("linroll", 16.0)
		var r := 0.0335
		var prof := PackedVector2Array([V(0.0, -0.072), V(r, -0.072), V(r, -0.072), V(r, 0.072), V(r, 0.072)])
		for f: float in [0.86, 0.70, 0.54, 0.38, 0.22]:      # (one winding inside the other)
			prof.append(V(r * (f + 0.07), 0.0725))
			prof.append(V(r * f, 0.0690))
		prof.append(V(0.0, 0.0705))
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, r, 0)))
		p.lathe("d.linen", prof, 18)
		for q: float in [-0.022, 0.022]:
			p.lathe("n.ropek", PackedVector2Array([V(r * 1.005, q - 0.0022), V(r * 1.045, q), V(r * 1.005, q + 0.0022)]), 18)
		p.pop()
	for q: Array in [[0.045, 0.0], [0.113, 0.0], [0.181, 0.0], [0.249, 0.0], [0.079, 0.0585], [0.147, 0.0585], [0.215, 0.0585], [0.147, 0.117]]:
		k.put("linroll", Transform3D(Basis(Vector3.BACK, 1.7 * float(q[0]) * 20.0), W(q[0], 0.004 + float(q[1]) + 0.0335, -0.066 + 0.010 * sin(float(q[0]) * 90.0))) * Transform3D(Basis.IDENTITY, W(0, -0.0335, 0)))
	# the ninth: a roll that has been begun, and what is left of it hangs over the edge
	var x := 0.236
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(x, 0.0255, 0.086)))
	k.lathe("d.linen", PackedVector2Array([V(0.0, -0.0375), V(0.024, -0.0375), V(0.024, -0.0375), V(0.024, 0.0375), V(0.024, 0.0375), V(0.0, 0.0375)]), 16)
	k.pop()
	var way := [V(0.092, 0.0020), V(0.130, 0.0026), V(0.170, 0.0030), V(0.1905, 0.0022), V(0.1950, -0.0060), V(0.1965, -0.040), V(0.1990, -0.100), V(0.2020, -0.165), V(0.2010, -0.235), V(0.1985, -0.300), V(0.1995, -0.352)]
	var rows: Array = []
	for j in way.size():
		var w: Vector2 = way[j]
		var t := float(j) / (way.size() - 1)
		var row := PackedVector3Array()
		for c in 5:
			var u := c / 4.0 * 2.0 - 1.0
			row.append(W(x + 0.012 * t * sin(t * 4.0) + u * 0.0365, w.y - (0.010 * u * t if j > 4 else 0.0), w.x + 0.0022 * t * sin(u * 3.0 + t * 5.0)))
		rows.append(row)
	k.sheet("d.linen", rows, false, 1.0, true)
	for q: Array in [[6, 9, 0.80], [8, 10, 0.55]]:      # (it has been used)
		var b: Variant = k.buf("s.stain")
		var base: int = b.v.size()
		var n: int = int(q[1]) - int(q[0])
		for j in n + 1:
			for c in 5:
				b.v.append(k.xf * ((rows[int(q[0]) + j] as PackedVector3Array)[c] + W(0, 0, 0.0016)))
				b.n.append(k.xf.basis * Vector3.BACK)
				b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				b.u.append(V((c / 4.0 * 2.0 - 1.0) / float(q[2]) + (0.25 if q[0] == 8 else -0.10), float(j) / n * 2.0 - 1.0))
		for j in n:
			for c in 4:
				var i := base + j * 5 + c
				b.i.append_array(PackedInt32Array([i, i + 1, i + 6, i, i + 6, i + 5]))
	# salve, and where two fingers have been in it
	k.lathe_at("n.white", V(-0.085, 0.085), PackedVector2Array([V(0.0, 0.0), V(0.032, 0.0), V(0.044, 0.012), V(0.044, 0.044), V(0.044, 0.044), V(0.039, 0.044), V(0.038, 0.036), V(0.0, 0.034)]), 20)
	rows = []
	for r in 9:
		var row := PackedVector3Array()
		for c in 25:
			var a := TAU * c / 24.0
			var d := V(cos(a), sin(a)) * 0.0385 * r / 8.0
			var cut := 0.0
			for g: float in [-0.0085, 0.0085]:
				cut += exp(-pow((d.x - g - 0.35 * d.y) / 0.0050, 2.0)) * smoothstep(0.030, 0.018, absf(d.y + 0.004))
			row.append(W(-0.085 + d.x, 0.0415 - 0.0062 * minf(cut, 1.0), 0.085 + d.y))
		rows.append(row)
	k.sheet("n.wax", rows, true, 1.0, true)
	# a needle, stuck where one finds it, with the thread already in it
	k.ball("c.crimson", W(0.045, 0.013, 0.112), 0.0225, 14, 0.72)
	k.tube("n.blade2", PackedVector3Array([W(0.045, 0.020, 0.112), W(0.054, 0.078, 0.108)]), 0.0010, 5, true)
	k.tube("n.tar", PackedVector3Array([W(0.0537, 0.0765, 0.108), W(0.066, 0.062, 0.113), W(0.078, 0.030, 0.124), W(0.084, 0.0035, 0.140), W(0.070, 0.0016, 0.158), W(0.050, 0.0016, 0.166), W(0.036, 0.0016, 0.150)]), 0.0007, 4)
	# and the bowl
	k.put(P.bowl(k, "n.brz", 0.054), k.at(W(-0.245, 0.0, 0.098)))
	for j in 8:
		var a := j * 2.4
		k.push(Transform3D(Basis(Vector3.UP, a * 1.7) * Basis(Vector3.RIGHT, 1.35 + 0.3 * sin(j * 2.0)), W(-0.245 + cos(a) * 0.0105 * sqrt(j), 0.0415 + 0.0015 * (j % 3), 0.098 + sin(a) * 0.0105 * sqrt(j))))
		k.bx("n.tooth", -0.0036, 0.0015, -0.0030, 0.0036, 0.0085, 0.0030, 0.0014)
		for e: float in [-0.0018, 0.0018]:
			k.tube("n.tooth", PackedVector3Array([W(e, 0.002, 0), W(e * 1.2, -0.0065, 0.0008)]), PackedFloat32Array([0.0018, 0.0007]), 5, true)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ what happens to one
static func _logic(z: Node3D) -> void:
	var host: Node = z.get("host")
	var st := _st(z)
	(z.get("pticks") as Array).append(func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		st["hit"] = maxf(0.0, float(st["hit"]) - dt)
		for j in PAGES:      # a page that one has stood on too long
			var own: float = (st["own"] as Array)[j]
			var to := ceilf(own - 0.0001)
			if j == int(st["own_j"]) and own == to:
				st["own_d"] = float(st.get("own_d", 0.0)) + dt
				if float(st["own_d"]) > 0.35:
					(st["own"] as Array)[j] = own + 0.001
					st["own_j"] = -1
			elif own < to:
				(st["own"] as Array)[j] = minf(to, own + dt / 0.6)
		if not bool(host.get("walk_mode")) or not (host.get("haul_now") as Dictionary).is_empty():
			st["was"] = Vector3.INF
			return
		var p := _me(z)
		if p.x < -6.9 and p.y > 4.0 and p.z > -58.4 or p.x < -5.0 and p.z > -7.7 or p.z > S0 + 0.1 or absf(p.x) > 14.0 or p.z < -70.0:      # in the gallery, or gone home
			st["run"] = false
			st["was"] = Vector3.INF
			return
		var was: Vector3 = st["was"]
		st["was"] = p
		if was == Vector3.INF:
			return
		var v := V(p.x - was.x, p.z - was.z).length() / maxf(dt, 0.001)
		if p.z < -7.0 and was.z >= -7.0 and not bool(st["run"]):
			st["run"] = true
			st["t0"] = st["t"]
			st["turned"] = st["t"]
			st["falls"] = 0
			host.call("sound", "horn", z.transform * W(-7, 6, -9), 0.7)
			host.call("toast", "The glass is turned over", "Somebody has turned it. There is nobody by it.", 4.0)
		if p.z >= -7.0 or p.z < -58.5:
			return
		var over := p.y - way_y(p.z)
		var past := 0
		for q in 7:
			if p.z < float(SPAN[q][1]):
				past = q + 1
		if absf(over) < 0.30 and (host.get("walker") as CharacterBody3D).is_on_floor() and (past == 7 or p.z > float(SPAN[past][0])):
			st["ledge"] = past
		# whoever leaps over the Pages, the Fire Road or the Ice at a run is had out of the air
		if v > 8.5 and over > 0.40:
			for q: int in [1, 2, 4]:
				if p.z < float(SPAN[q][0]) and p.z > float(SPAN[q][1]):
					_down(z, q, [p, p + W(0.0, 0.30, 0.3), p + W(-0.7, 0.55, 0.9)], "That was the hook. He does not care for people who jump, and he had you before you came down.")
					return
		# --- 1
		if p.z > float(SPAN[0][1]) - 0.1:
			st["seen"] = float(st.get("seen", 0.0)) + dt if eye_sees(st["t"]) and v > 0.4 else 0.0
			if float(st["seen"]) > 0.17 and over > -0.7:
				st["seen"] = 0.0
				_shot(z, p)
				return
		# --- 2
		elif p.z < float(SPAN[1][0]) and p.z > float(SPAN[1][1]) and absf(p.x - float(CXS[1])) < 1.20 and over < 0.25 and over > -0.4:
			var j := clampi(int((-14.5 - p.z) / (5.0 / PAGES)), 0, PAGES - 1)
			if j != int(st["stand"]):
				st["stand"] = j
				st["stood"] = 0.0
			st["stood"] = float(st["stood"]) + dt
			var o: float = (st["own"] as Array)[j]
			if float(st["stood"]) > 0.9 and int(st["own_j"]) < 0 and o == roundf(o):
				st["own_j"] = j
				st["own_d"] = 0.0
				host.call("sound", "latch", z.transform * p, 0.8)
			st["ran"] = float(st.get("ran", 0.0)) + dt if v > 8.5 else 0.0
			if float(st["ran"]) > 0.08:
				st["ran"] = 0.0
				(st["own"] as Array)[j] = floorf(o) + 0.02
				_down(z, 1, [p, p + W(0.0, -0.5, 0.35)], "It is written on them that one does not run. One would have had to stop to read it.\n\n*The Pages* spare one doubt.")
				return
			if not page_bears(j, st["t"]) or fposmod(o, 1.0) > 0.10 and fposmod(o, 1.0) < 0.90:
				_down(z, 1, [p, p + W(0.0, -0.5, 0.25)], "It clicked. It always clicks.\n\n*The Pages* spare one doubt.")
				return
		# --- 3
		elif p.z < float(SPAN[2][0]) + 0.3 and p.z > float(SPAN[2][1]) - 0.3 and over < 0.62 and over > -0.4:
			for lane in 2:
				for r in ROWS:
					if absf(p.x - fire_x(lane)) < 0.62 and absf(p.z - fire_z(r)) < 0.36 and fire(lane, r, st["t"]) > 0.35:
						_down(z, 2, [p, p + W((-0.9 if lane == 0 else 0.9) + (fire_x(lane) - p.x), 0.55, 0.9), p + W((-1.9 if lane == 0 else 1.9) + (fire_x(lane) - p.x), -0.4, 1.3)], "You had eyebrows there a moment ago.\n\n*The Fire Road* spares one the barber.")
						return
		# --- 4
		elif p.z < float(SPAN[3][0]) and p.z > float(SPAN[3][1]):
			for j in 3:
				var a := kettle(j, st["t"])
				var x := float(CXS[3]) + KETTLE_L * sin(a)
				if absf(p.x - x) < 0.72 and absf(p.z - kettle_z(j)) < 0.62 and over < 1.5 and over > -0.4:
					var s := signf(cos(TAU * (float(st["t"]) / KETTLE_T + [0.0, 0.36, 0.12][j])))
					host.call("sound", "bell", z.transform * p, 0.7)
					_down(z, 3, [p, p + W(s * 1.4, 0.35, 0.1), p + W(s * 2.6, -0.5, 0.2)], ["The first. Nobody has ever been hit by the first.", "The second. You were looking at the first.", "The one behind. It is always the one behind."][j] + "\n\n*The Kettle* spares one self-importance.")
					return
		# --- 5
		elif p.z < float(SPAN[4][0]) + 0.1 and p.z > float(SPAN[4][1]) - 0.1:
			if p.y < 1.75 or over < -0.30:
				_splash(z, p)
				return
			if absf(over) < 0.25:
				var off := p.x - float(CXS[4])
				var slide := clampf((off * 2.7 + 0.55 * sin(float(st["t"]) * 1.7)) * (0.45 + minf(v, 7.0) / 6.5), -2.2, 2.2)
				if absf(off) > 0.85:
					slide = 0.0
				elif v > 8.0:      # (nobody has ever run over it)
					slide = minf(4.6 + 14.0 * absf(off), 7.0) * (signf(off) if absf(off) > 0.02 else signf(sin(float(st["t"]) * 1.7)))
				var w: CharacterBody3D = host.get("walker")
				w.global_position += z.transform.basis * W(slide * dt, 0.0, 0.0)
		# --- 6
		elif p.z < float(SPAN[5][0]) and p.z > float(SPAN[5][1]):
			for j in 9:
				if absf(p.x - float(CXS[5]) - timber(j, st["t"])) < 0.44 and absf(p.z - timber_z(j)) < 0.36 and over > -0.4:
					var s := signf(cos(TAU * (float(st["t"]) / LOG_T - 0.0262 * j + (0.25 if j == 8 else 0.0))))
					_down(z, 5, [p, p + W(s * 1.1, 0.12, 0.0), p + W(s * 2.2, -0.6, 0.1)], ("That was the ninth. It has no bell." if j == 8 else "Under the felt there is a flap, for people to go out by. You have gone out by it.") + "\n\n*The Dark* spares one the sight of it.")
					return
		# --- 7
		elif p.z < float(SPAN[6][0]) and p.z > float(SPAN[6][1]) and over < 0.42 and over > -0.4:
			var d := V(p.x - STORM.x, p.z - STORM.z)
			var r := d.length()
			var th := atan2(d.x, d.y)
			for j in 3:
				var b := wrapf(th - arms(j, st["t"]), -PI, PI)
				if cos(b) > 0.0 and r < 2.36 and absf(r * sin(b)) < 0.33:
					var g := W(cos(th), 0.0, -sin(th))      # (the way it goes: to the left hand)
					var out := W(sin(th), 0.0, cos(th))
					_down(z, 6, [p, p + g * 1.2 + out * 0.5 + W(0, 0.45, 0), p + g * 2.2 + out * 1.5 + W(0, -0.5, 0)], "It only wanted company. It goes round to the left hand, like everything here.\n\n*The Storm* spares one an opinion.")
					return
		if over < -0.95:
			_down(z, mini(past, int(st.get("ledge", past))), [p], "There is a net. It is changed every other year.", {"flat": true}))


## one is off it: into the net, and out of the net on a hook, to the ledge before the obstacle j
static func _down(z: Node3D, j: int, path: Array, line: String, _o := {}) -> void:
	var host: Node = z.get("host")
	var st := _st(z)
	st["falls"] = int(st["falls"]) + 1
	st["was"] = Vector3.INF
	st["stand"] = -1
	st["last_down"] = j
	var p: Vector3 = path[path.size() - 1]
	var n := W(clampf(p.x * 1.1, -4.4, 4.4), 0.0, clampf(p.z, -55.6, -7.9))
	if n.z < -36.0 and n.z > -43.4:      # (nothing is hung over the water)
		n.z = -36.0 if n.z > -39.5 else -43.5
	n.y = net_y(n.z) + 0.30
	path.append(n)
	var b: Vector3 = BACK[j] + W(0, 0.02, 0)
	var secs := sqrt(maxf(0.6, float((path[0] as Vector3).y) - n.y) / 10.0) + 0.16 * (path.size() - 2)
	host.call("sound", "cloth", z.transform * p, 1.0)
	host.call("haul_in", "course", path, secs, {"fall": true, "then": func() -> void:
		host.call("sound", "rope", z.transform * n, 1.0)
		host.call("haul_in", "course", [n, n + W(0, -0.55, 0), n + W(0, 0.22, 0), n + W(0, -0.10, 0)], 0.75, {"then": func() -> void:
			host.call("sound", "wheel", z.transform * W(-7.7, 6.0, -28.5), 1.0)
			host.call("haul_in", "course", [n + W(0, -0.10, 0), W(lerpf(n.x, b.x, 0.45), b.y + 2.3, lerpf(n.z, b.z, 0.45)), b + W(0, 0.7, 0), b], 2.8, {"dark": 0.92, "look": b + W(0, 1.5, -9.0), "then": func() -> void:
				host.call("toast", "Fished out", line, 6.0)})})})


## the thorns of the Blink: one comes to on the ledge where one began
static func _shot(z: Node3D, p: Vector3) -> void:
	var host: Node = z.get("host")
	var st := _st(z)
	st["falls"] = int(st["falls"]) + 1
	st["was"] = Vector3.INF
	st["last_down"] = 0
	var d: Node3D = z.get_meta("darts")
	var a := W(5.45, 1.62, -9.7)
	var b := p + W(0, 1.25, 0)
	var dir := (b - a).normalized()
	d.visible = true
	d.transform = Transform3D(Basis(Quaternion(Vector3.RIGHT, dir)), a)
	var tw := d.create_tween()
	tw.tween_property(d, "position", b - dir * 0.20, 0.13)
	tw.tween_interval(1.4)
	tw.tween_callback(func() -> void: d.visible = false)
	host.call("sound", "gate", z.transform * a, 1.0)
	var back: Vector3 = BACK[0] + W(0, 0.02, 0)
	host.call("haul_in", "course", [p, p + W(-0.12, 0, 0), p + W(-0.22, -0.55, 0.05), p + W(-0.25, -0.95, 0.10)], 1.15, {"dark": 1.0, "look": EYE, "then": func() -> void:
		host.call("haul_in", "course", [back + W(0, -0.9, 0), back + W(0, -0.4, 0), back], 1.6, {"look": EYE, "then": func() -> void:
			host.call("toast", "It saw you", "Most people can keep still for as long as nobody tells them to.\n\n*The Blink* spares one haste.", 6.0)})})


static func _splash(z: Node3D, p: Vector3) -> void:
	var host: Node = z.get("host")
	var st := _st(z)
	st["falls"] = int(st["falls"]) + 1
	st["was"] = Vector3.INF
	st["last_down"] = 4
	var b: Vector3 = BACK[4] + W(0, 0.02, 0)
	host.call("sound", "splash", z.transform * p, 1.5)
	host.call("haul_in", "course", [p, W(p.x, 0.35, p.z), W(lerpf(p.x, b.x, 0.5), 0.6, lerpf(p.z, b.z, 0.5))], 0.8, {"dark": 1.0, "then": func() -> void:
		host.call("haul_in", "course", [W(b.x, 1.3, b.z - 0.7), b + W(0, 0.5, -0.4), b], 1.8, {"look": b + W(0, 1.5, -9.0), "then": func() -> void:
			host.call("toast", "Out of the water", "It is changed every spring. This is not the spring.\n\n*The Ice* spares one pride.", 6.0)})})


# ------------------------------------------------------------------ light: a fire under everything; at the end one white room
static func _light(z: Node3D) -> void:
	var fire_col := Color(1.0, 0.47, 0.17)
	var lamps: Array = []
	for q: Array in [[-10.0, 13.0, true], [-17.5, 11.0, false], [-25.0, 13.0, true], [-32.5, 11.0, false], [-47.5, 13.0, true], [-54.0, 9.0, false]]:
		var x := 1.3 * sin(float(q[0]) * 0.31) + 0.6 * sin(float(q[0]) * 0.83 + 1.0)
		if float(q[0]) == -54.0:      # (it stood inside the rock the Storm's post stands on, and lit the bell's room through it)
			x = 3.8
		lamps.append([z.call("omni", W(x, PIT + 2.1, q[0]), fire_col, q[1], 17.0, {"shadow": q[2], "att": 0.85, "spec": 0.35, "fog": 0.9, "size": 0.35, "name": "Pit%d" % lamps.size()}), q[1], P.h1(lamps.size(), 501) * 20.0])
	# the strip of sky: the edge that everything black has up here
	z.call("area", W(-0.6, 14.4, -33.0), W(0.30, -1.0, 0.0), 2.4, 52.0, Color(0.46, 0.62, 1.0), 0.75, 24.0, {"att": 0.6, "spec": 0.3, "fog": 0.3, "nogi": true, "name": "Strip"})      # (not in the bake: it lies across the yard and is ninety metres long, and shone blue into the bounced light of the kora and of the tower)
	z.call("tick", func(_dt: float) -> void:
		var t := Time.get_ticks_msec() * 0.001
		for e: Array in lamps:
			(e[0] as Light3D).light_energy = float(e[1]) * (0.90 + 0.07 * sin(t * 7.0 + float(e[2])) + 0.05 * sin(t * 17.3 + float(e[2]) * 2.0)))
	# the start: a brazier, and the open door of the hall behind one
	z.call("omni", W(4.35, 1.75, -5.4), Color(1.0, 0.62, 0.32), 3.4, 9.5, {"shadow": true, "att": 1.1, "spec": 0.4, "fog": 0.6, "size": 0.1, "name": "Start"})
	z.call("omni", W(-5.60, 6.72, -6.62), Color(1.0, 0.74, 0.44), 1.9, 7.5, {"att": 1.0, "spec": 0.3, "fog": 0.5, "name": "Stairhead"})
	# the gallery's eight, two to a lamp
	for zz: float in [-12.5, -21.5, -31.0, -44.9]:
		z.call("omni", W(-7.3, 7.35, zz), Color(1.0, 0.74, 0.44), 2.4, 10.0, {"att": 1.0, "spec": 0.4, "fog": 0.7, "name": "Gallery%d" % int(-zz)})
	# and one that looks across, past the kettles: they go to and fro on the far wall three times as large
	z.call("spot", W(-7.2, 7.1, -32.0), W(5.6, 0.6, -32.0), Color(1.0, 0.74, 0.44), 5.0, 19.0, 40.0, {"att": 0.5, "edge": 0.7, "shadow": true, "casts": Kit.STANDS, "spec": 0.2, "fog": 0.5, "bias": 0.03, "nbias": 0.5, "name": "Across"})
	z.call("omni", W(-8.2, 6.0, -36.1), Color(1.0, 0.56, 0.26), 1.2, 6.0, {"shadow": true, "att": 1.2, "spec": 0.4, "fog": 0.6, "name": "GalleryFire"})
	# the ice: what comes down from the sky
	z.call("spot", W(1.5, 13.5, -39.2), W(3.4, 2.0, -39.6), Color(0.72, 0.81, 1.0), 9.0, 17.0, 26.0, {"att": 0.7, "edge": 0.9, "shadow": true, "fog": 1.5, "spec": 0.6, "name": "Sky"})
	# and on the mill: its arms go round over the stone a second time, as shadows
	z.call("spot", W(2.2, 13.6, -50.2), W(-0.2, 3.9, -54.1), Color(0.62, 0.74, 1.0), 11.0, 17.0, 22.0, {"att": 0.65, "edge": 0.9, "shadow": true, "fog": 1.4, "spec": 0.5, "name": "SkyStorm"})
	# and on the bell: the one place of it all where the sky comes down to the floor
	z.call("spot", W(-1.1, 15.0, -61.4), BELL + W(0, 2.75, 0), Color(0.66, 0.77, 1.0), 17.0, 17.0, 13.0, {"att": 0.6, "edge": 0.9, "shadow": true, "fog": 1.8, "spec": 0.8, "name": "SkyBell"})      # (over the white room, on to the side of the bell one comes from)
	z.call("omni", W(-3.6, 10.4, -64.6), Color(0.46, 0.62, 1.0), 0.01, 8.5, {"att": 0.8, "spec": 0.0, "fog": 0.0, "gi": 800.0, "name": "SkyBack"})      # (for the bounced light only: what the strip of sky gives the rock at the bell's left; it ends inside the course's own box)
	z.call("omni", W(-2.35, 7.0, -66.55), Color(1.0, 0.74, 0.44), 0.62, 7.4, {"spec": 0.1, "fog": 0.3, "name": "Board"})      # (three times as bright, it outshone the bell; it reaches the wall with the hands)
	z.call("omni", LEAN + W(0.10, 0.36, 0), Color(1.0, 0.68, 0.38), 0.30, 4.6, {"att": 1.0, "spec": 0.15, "fog": 0.3, "nogi": true, "name": "Leaned"})
	z.call("omni", W(-0.33, BELL.y + 2.44, BELL.z - 1.24), Color(1.0, 0.72, 0.42), 1.5, 5.0, {"shadow": true, "att": 1.0, "spec": 0.3, "fog": 0.5, "size": 0.05, "nogi": true, "name": "BellBack"})
	z.call("omni", W(-3.28, 3.86, -6.80), Color(1.0, 0.74, 0.44), 1.5, 6.5, {"shadow": true, "att": 1.0, "spec": 0.0, "fog": 0.4, "size": 0.05, "nogi": true, "name": "StairFoot"})
	# the white room is a lamp itself: what it throws on the Storm
	z.call("omni", W(0.0, 6.9, -57.4), Color(1.0, 0.86, 0.66), 0.9, 9.0, {"att": 1.0, "spec": 0.3, "fog": 0.4, "nogi": true, "name": "White"})
	z.call("spot", W(0.0, 7.3, -58.7), W(0.0, 3.9, -53.4), Color(1.0, 0.86, 0.66), 4.5, 12.0, 46.0, {"att": 0.8, "edge": 0.7, "shadow": true, "casts": Kit.STANDS, "spec": 0.2, "fog": 0.8, "nogi": true, "bias": 0.03, "nbias": 0.5, "name": "WhiteDoor"})
	z.call("omni", W(0.0, 7.2, -63.6), Color(1.0, 0.86, 0.66), 1.4, 8.0, {"att": 1.0, "spec": 0.4, "fog": 0.4, "nogi": true, "name": "WhiteBack"})
	z.call("omni", W(4.5, 6.35, -64.6), Color(1.0, 0.60, 0.30), 2.8, 10.0, {"shadow": true, "att": 1.0, "spec": 0.4, "fog": 0.6, "size": 0.1, "name": "BellFire"})
	z.call("lights_too", z.call("omni", (z.get_meta("lobby_lamp") as Vector3) + W(0, 0.12, 0.10), Color(1.0, 0.72, 0.42), 1.2, 6.0, {"shadow": true, "att": 1.1, "spec": 0.4, "name": "Lobby"}), ["kora"])      # (the winners' door is the kora's)
	z.call("omni", LEDGE + W(-0.200, 0.225, 0.090), Color(1.0, 0.70, 0.40), 0.95, 5.0, {"shadow": true, "att": 1.0, "spec": 0.25, "fog": 0.3, "size": 0.02, "name": "Ledge"})      # (as high as a chest, at the end one comes in by)
	z.call("omni", W(-7.58, 6.60, -60.55), Color(1.0, 0.70, 0.40), 0.60, 3.0, {"shadow": true, "att": 1.0, "spec": 0.2, "fog": 0.2, "size": 0.02, "far": 24.0, "name": "Passage"})      # (it does not reach the seat that has no lamp)
	z.call("omni", W(-9.74, 6.94, -62.95), Color(1.0, 0.76, 0.48), 1.2, 5.5, {"att": 1.0, "spec": 0.3, "fog": 0.3, "name": "Hood"})
	z.call("bounce", W(5.15, 10.55, -34.5), W(35.5, 35.5, 71.0), {"energy": 1.0})      # (as far west as the winners' door: it ended in the middle of that room, and half of it was black with an edge like a knife's)
	z.call("probe", W(0.0, 3.0, -21.0), W(15.0, 20.0, 30.0), {"off": W(0, 1.0, 0)})
	z.call("probe", W(0.0, 6.0, -52.0), W(15.0, 20.0, 34.0), {"off": W(0, 1.0, 0)})
	z.call("probe", W(-0.6, 4.6, -39.5), W(14.4, 6.6, 5.6), {"off": W(-0.6, -1.6, 0), "blend": 0.3})      # (the pool gives back what hangs over it)
	z.call("probe", W(-9.8, 6.4, -63.0), W(5.4, 3.0, 2.6), {"interior": true})
	z.call("dust", W(0, 2.0, -28.0), W(11.0, 14.0, 52.0), 240, Color(1.0, 0.52, 0.20, 0.75), 0.018)      # sparks, all the way up
	# and snow, a little, all the way down: it does not get there
	for q: Array in [[W(0.4, 9.6, -29.0), W(9.0, 10.0, 56.0), 520], [W(-0.2, 10.0, -65.2), W(7.0, 10.0, 6.0), 130]]:
		var sn: GPUParticles3D = z.call("dust", q[0], q[1], q[2], Color(1.0, 1.0, 1.0), 0.026)
		var pm := sn.process_material as ParticleProcessMaterial
		pm.direction = Vector3(0.12, -1.0, 0.05)
		pm.spread = 14.0
		pm.initial_velocity_min = 0.42
		pm.initial_velocity_max = 0.78
		pm.gravity = Vector3.ZERO
		((sn.draw_pass_1 as QuadMesh).material as StandardMaterial3D).albedo_color = Color(0.95, 0.97, 1.0, 0.85)


# ------------------------------------------------------------------ for the residents
## what is done here and where, in the zone's axes. `yaw` in degrees: 0 looks north (-z), 90 west, -90 east, 180 south
static func marks() -> Array:
	var o: Array = []
	var seats := 0
	for q: Array in [[-8.5, -12.2], [-17.5, -25.6], [-31.6, -35.0], [-37.2, -40.0], [-45.4, -52.9]]:
		for row in 2:
			var n := int((float(q[0]) - float(q[1])) / 0.72)
			for j in n:
				var zz := float(q[0]) - 0.45 - 0.72 * j
				o.append({"id": "seat%02d" % seats, "do": "sit", "p": W(-8.16 if row == 0 else -9.02, 5.43 if row == 0 else 5.73, zz), "feet": W(-7.80 if row == 0 else -8.62, 5.0 if row == 0 else 5.30, zz), "yaw": -90.0, "who": "house", "when": "tarsde 14"})
				seats += 1
	for j in 10:
		o.append({"id": "rail%d" % j, "do": "stand", "p": W(-7.05, 5.0, [-9.6, -11.4, -18.6, -20.2, -22.6, -24.8, -32.4, -41.4, -46.8, -51.2][j]), "yaw": -90.0, "who": "house", "when": "tarsde 14"})
	o.append({"id": "book", "do": "count", "p": W(-8.86, 5.0, -14.5), "yaw": -90.0, "who": "bookmaker", "when": "tarsde 13"})
	o.append({"id": "windlass_n", "do": "haul", "p": W(-7.72, 5.0, -27.35), "yaw": 0.0, "who": "hook", "when": "tarsde 14"})
	o.append({"id": "windlass_s", "do": "haul", "p": W(-7.72, 5.0, -29.80), "yaw": 180.0, "who": "hook", "when": "tarsde 14"})
	for j in 3:
		o.append({"id": "listen%d" % j, "do": "sit", "p": W([-7.6, -7.7, -7.5][j], 5.43, [-41.5, -42.9, -44.0][j]), "yaw": -90.0, "who": "house", "when": "tarsde 14"})
	o.append({"id": "alone", "do": "seated", "p": W(-8.62, 5.32, -55.5), "yaw": -90.0, "who": "abbot", "when": "tarsde 14"})
	for j in 8:
		o.append({"id": "queue%d" % j, "do": "stand", "p": W(1.9 - 0.62 * (j % 4) + 0.2 * int(j / 4), 0.5, -2.6 - 0.9 * int(j / 4) - 0.12 * (j % 3)), "yaw": 0.0, "who": "novice", "when": "tarsde 14"})
	o.append({"id": "starter", "do": "stand", "p": W(3.4, 0.5, -5.3), "yaw": 20.0, "who": "master", "when": "tarsde 14"})
	# one run of it, at an even walk: where the feet go, by the second (see `fair`)
	o.append({"id": "run", "do": "run", "path": [BACK[0], W(1.0, 0.5, -7.9), W(-0.25, 0.5, -9.4), W(-1.45, 0.5, -11.2), BACK[1], W(-1.2, 1.06, -19.8), BACK[2], W(1.2, 1.62, -27.3), BACK[3], W(-1.4, 2.18, -34.8), BACK[4], W(0.8, 2.74, -42.3), BACK[5], W(-1.9, 3.30, -49.5), BACK[6], W(1.55, 3.86, -53.9), W(0.0, 3.86, -56.0), BACK[7], W(0.35, 5.0, -60.4), W(0.0, 5.0, -64.7)], "who": "novice", "when": "tarsde 14", "rings": true})
	o.append({"id": "sweeper", "do": "sweep", "path": [W(-2.6, 5.0, -66.4), W(-4.9, 5.0, -66.0), W(-5.2, 5.0, -64.0), W(-2.9, 5.0, -63.4)], "who": "broom", "when": "any 4"})
	return o
