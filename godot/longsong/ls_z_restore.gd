extends RefCounted
## THE RESTORATION HALLS (PLAN.md section 5: the wheel's north-east). Things are returned as nearly as possible to before.
##   A BOWL IN FORTY PIECES HANGS IN THE AIR, each on its wire, in the place it will have. Twenty of them are done. From a brass nail in the floor by the door the bowl is whole:
##   every piece hangs on the line from there to where it belongs, and one step on it falls apart. The line runs on, through a lens a metre and a half across, to a fire.
##   Over it a saw-toothed roof: twenty conoid shells of brick, straight at their feet and round at their glass, and in every glass the Order's wheel. The valley lies far to the south,
##   so north light is the sun's own: twenty wheels of it go through the hall in a day, and twice a year two rows of them roll along the two brass lines of the south wall.
##   East a kiln stands in its room like a guest: it was here first, its chimney is the axle of the roof. South the menders of books under ten low vaults, a yard where paper is buried,
##   a room full of last winter, and a table made of what was left of eleven tables, under twelve beams that hold one another up.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")

# the lens hall: x -30 to 0, z -16.4 to 1; four teeth deep, five bays broad
const LX0 := -30.0
const LX1 := 0.0
const LZ0 := -16.4
const LZ1 := 1.0
const EAVE := 6.05                     # where the shells spring
const RISE := 2.72                     # how high one stands at its glass
const TOOTH := 4.35
const BAY := 6.0
const HALF := 2.85                     # half a shell
const EYE := Vector2(1.16, 0.74)       # the round window in it: its middle over the eaves, its radius
const ARCH := Vector2(8.25, 5.15)      # half an arch, and its height
const RAIL_A := 1.84                   # two lines on the south wall: at the equinox the lower rims of the second and the third row of windows stand on them all day long,
const RAIL_B := 4.16                   # for then the sun is, for every metre it is to the north, 0.5317 m up, whatever the hour
const BAYS := [-27.0, -21.0, -15.0, -9.0, -3.0]
const BENCH_N := -14.55
const BENCH_S := -0.85
# the line: from the nail in the floor, through the bowl and the lens, to the kiln's door
const NAIL := Vector2(-29.0, -10.6)
const LINE := 0.08725                  # so far south for every metre east
const BOWL_X := -15.0
const BOWL_S := 1.45                   # it is drawn in a measure of its own, and so many times as large: 2.84 m from lip to lip
const BOWL_Y := 0.11                   # its foot over the floor (in that measure)
const BOWL_R := 0.98
const BOWL_H := 0.72
const BOWL_T := 0.04
const WIRE_Y := 3.41                   # where the wires end (in that measure) ...
const WIRE_W := 4.95                   # ... and in the hall's
const LENS_X := -5.6
const LENS_Y := 1.72
const DAYBOOK := Vector3(-29.3, 0.0, -13.0)
# the fire room: x 1.6 to 30. Its roof is a wheel about the kiln's chimney
const FX0 := 1.6
const FX1 := 30.0
const KILN := Vector3(14.2, 0.0, -6.831)
const KILN_R := 3.1
const KILN_IN := 2.25
const KILN_H := 3.15
const KILN_AZ := 275.0                 # its door, toward the nail
const HUB := Vector2(1.06, 1.78)       # a ring of day between the chimney and the roof
const POSTS := 7.85
const ROSE := Vector3(-7.0, 3.0, 1.35) # the round window in the east wall: z, y, its radius
const FURN := Vector3(5.4, 0.0, -13.6)
const SEALS := Vector2(19.4, 0.9)
# the menders of books, the cold room, the table
const TABLE_Z := 12.9
const SEWING := [-27.0, -21.0, -9.0, -3.0]
const LINE_Z := 6.2                    # eighty sheets hang here
const CX1 := 13.0
const TX0 := 14.6
const RING := Vector2(22.3, 9.8)
const RING_SEAT := 5.35
# the way in, on the slant
const WAY_O := Vector3(-42.6, 0.0, -22.6)
const WAY_W := 1.6
const WAY_END := -31.2


# ------------------------------------------------------------------ what is said about it
const NOTES := [
	{"kind": "look", "id": "nail", "name": "A nail in the floor", "say": "Stand on the nail", "sub": "Brass, and worn flat", "p": Vector3(-28.75, 0.75, -10.58), "reach": 1.7, "toward": Vector3(-29.0, 0.0, -10.6), "box": [-29.05, 0.0, -10.65, -28.95, 0.012, -10.55], "wide": 1.6,
		"title": "From here", "text": "From here the bowl is whole.\n\nOne step on, it is in forty pieces."},
	{"kind": "look", "id": "copies", "name": "Thirty-one sherds", "say": "Look at the sherds", "sub": "All of one shape", "p": Vector3(-15.3, 1.35, -4.75), "reach": 2.3, "toward": Vector3(-15.2, 0.98, -5.40), "box": [-16.85, 0.80, -5.85, -13.3, 1.30, -4.95],
		"title": "Too blue, too grey, too new", "text": "The fortieth piece was never found. These have been made in its place, thirty-one so far, and none of them has the green.\n\nThe thirty-second is in the kiln."},
	{"kind": "look", "id": "pots", "name": "Three benches, one teapot", "say": "Look at the teapot", "sub": "This is the third", "p": Vector3(-9.0, 1.25, -13.7), "reach": 2.3, "toward": Vector3(-9.0, 0.90, -14.45), "box": [-9.32, 0.755, -14.70, -8.78, 1.03, -14.20],
		"title": "Three benches", "text": "On the first it is in seventeen pieces. On the second it is mended. On this one it has never been broken.\n\nThe third is how they know where the pieces go."},
	{"kind": "look", "id": "through", "name": "The great lens", "say": "Look through the lens", "sub": "At the hall", "p": Vector3(-4.25, 1.62, -8.44), "reach": 1.9, "toward": Vector3(-5.60, 1.72, -8.558), "first": 0.6, "view": 14.0,
		"title": "The other way up", "text": "The bowl stands on the roof, and its wires grow out of it like grass.\n\nWhat one can see through is a finger wider every year. Nine rings are left."},
	{"kind": "look", "id": "piece", "name": "A sherd, still warm", "say": "Look at the sherd", "sub": "On top of the middle stack", "p": Vector3(13.95, 1.35, -6.85), "reach": 2.0, "toward": Vector3(14.50, 0.94, -6.80), "box": [14.22, 0.89, -7.08, 14.78, 1.06, -6.52],
		"title": "The thirty-second", "text": "As long as a forearm, and one edge of it like a coast. It is still warm.\n\nIt is a little too green."},
	{"kind": "look", "id": "seals", "name": "Six hundred seals", "say": "Look at the seals", "sub": "One is pulled out a little", "p": Vector3(25.39, 1.72, -15.55), "reach": 2.3, "toward": Vector3(25.39, 2.18, -16.28), "box": [25.29, 2.10, -16.40, 25.50, 2.30, -16.24], "wide": 1.8,
		"title": "Each the wrong way round", "text": "One for every house, and for every house that was. Each is cut the wrong way round, so that the paper has it right.\n\nOne of them has nothing on it. It is the most worn."},
	{"kind": "look", "id": "horizon", "name": "A long book", "say": "Look at the long book", "sub": "It has been stood up", "p": Vector3(-14.0, 1.35, 8.75), "reach": 2.0, "toward": Vector3(-15.0, 0.98, 9.35), "box": [-15.14, 0.76, 8.0, -14.86, 1.19, 14.38], "wide": 2.2, "view": 9.0,
		"title": "The mountains, from the roof", "text": "One strip of paper, in seventy-two leaves. Going down along it one has the mountains as they were seen. Coming back, as they were said to be: higher, and one more of them.\n\nOne leaf is new. There are only dots on it."},
	{"kind": "look", "id": "cold", "name": "Books, in boxes", "say": "Look at the boxes", "sub": "The day each came in is on its lid", "p": Vector3(6.98, 1.35, 7.0), "reach": 1.7, "toward": Vector3(6.10, 1.25, 7.0), "box": [5.24, 0.16, 6.3, 6.14, 1.90, 7.7],
		"title": "Until spring", "text": "COLD_COUNT books, and in every one of them somebody has been eating.\n\nNothing is done to the worms. It is cold, and they are left alone with it."},
	{"kind": "look", "id": "floor", "name": "A floor of pieces", "say": "Look at the floor", "sub": "The last ring is not closed", "p": Vector3(24.95, 0.95, 4.35), "reach": 1.9, "toward": Vector3(25.3, 0.02, 3.42), "box": [24.85, 0.0, 3.05, 25.75, 0.03, 3.85], "wide": 1.6,
		"title": "What could not be mended", "text": "It is in the floor. Ten years make a ring; the thread of brass is a hundred.\n\nThe outermost ring is still open. In the corners there is room for four hundred years more."},
	{"kind": "read", "id": "daybook", "name": "The daybook", "say": "Read the daybook", "sub": "What comes in, and what goes out", "p": Vector3(-28.80, 1.42, -13.0), "reach": 1.9, "toward": Vector3(-29.28, 1.09, -13.0), "box": [-29.46, 0.98, -13.23, -29.12, 1.20, -12.77], "book": "res.daybook",
		"title": "The daybook", "text": "Manḍē. In: a bell, cracked. By the cold, the ringer says. The cold has been asked, and says nothing.\n\nṬyūsḍē. Out: the teapot. One can see where it was broken. One is meant to.\n\nVensḍē. In: a clock that strikes thirteen. Nothing is wrong with the clock.\n\nTarsḍē. Out: a stool, on three legs. It came on two. It is a finger lower than it was, and so by now is whose it is.\n\nFiraiḍē. The thirty-second is in the kiln. The glaze looked right going in. It has looked right thirty-one times.\n\nSa'arḍē. Out: the week's waste paper, to the yard, and under the earth, with eleven words said over it. The kiln is nearer."},
]

## [ware, x, y, z, yaw, what is said of it, how many]
const LIES := [
	["lens", -1.32, 0.76, -0.78, 0.0, "Ground, and not yet polished", 2],
	["gear", -8.98, 0.76, -0.60, 20.0, "The thirty-ninth, cut again", 1],
	["watch", -1.20, 0.76, -14.42, 200.0, "It goes. It has not been fetched", 1],
	["valve", -25.75, 0.76, -0.68, 40.0, "Off something that leaked", 1],
	["leaf", -16.05, 0.76, -14.45, 10.0, "For the seams", 3],
	["quire", -7.72, 0.76, 13.10, 95.0, "Next under the needle", 1],
	["seal", 29.32, 0.76, -5.72, 90.0, "Nearly", 1],
	["block", 29.34, 0.76, -8.30, 70.0, "Soapstone, squared", 2],
	["bun", 20.86, 0.76, 13.92, 0.0, "Somebody was called away", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "res.over", "p": Vector3(-17.7, 0.0, 0.66), "yaw": 180.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "What was left over", "sub": "By the way through to the binders", "says": "Something always is. It is kept, in case the thing was right.",
		"in": [{"name": "In the coffer", "sub": "Each with a slip saying what it did not belong to", "with": [["gear", 2], ["valve", 1], ["key", 1], ["glasslet", 1]]}]},
	{"is": "press", "id": "res.offcuts", "p": Vector3(-24.0, 0.0, 16.70), "yaw": 180.0, "w": 1.1, "d": 0.42, "h": 1.40, "name": "The binders' cupboard", "sub": "Between two windows", "says": "Offcuts by colour, thread, a pot of paste with a skin on it. The good needle, in a cork, with a name on the cork.",
		"in": [{"name": "Behind the doors", "sub": "What is not lying about", "with": [["slip", 3], ["quire", 1], ["bookling", 1], ["pen", 1]]}]},
	{"is": "casket", "id": "res.houses", "p": Vector3(29.46, 0.76, -10.25), "yaw": -90.0, "w": 0.36, "d": 0.26, "h": 0.17, "name": "A box with a slot in its lid", "sub": "At the end of the cutters' bench", "says": "When a house closes, its seal comes back here by the next caravan. Its place on the wall is kept.",
		"in": [{"name": "In the box", "sub": "They have been washed", "with": [["seal", 3]]}]},
]


static func placed(row: Dictionary) -> Dictionary:
	if str(row["id"]) == "cold":
		return {"text": str(row["text"]).replace("COLD_COUNT", "Three hundred and forty-two")}
	return {}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func _h(n: float) -> float:
	return fposmod(sin(n * 12.9898 + 4.137) * 43758.5453, 1.0)


# ------------------------------------------------------------------ stuffs
static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.brick", "m.res_shell", {"gi": Color(0.60, 0.545, 0.46), "tint": "f3dfc8", "gain": 1.12, "sat": 0.62, "macro_k": 0.26, "nscale": 0.65})      # the roof's: washed with thin lime once, and never again
	LsMats.variant(m, "m.brick", "m.res_brick", {"tint": "ecd0b0", "gain": 1.02, "sat": 0.55, "macro_k": 0.50, "nscale": 0.9})
	LsMats.variant(m, "m.brick", "m.res_soot", {"tint": "c8a890", "gain": 0.56, "sat": 0.55, "macro_k": 0.60, "nscale": 0.9})
	LsMats.variant(m, "m.brick", "m.res_glazed", {"tint": "a88c62", "gain": 0.50, "sat": 0.70, "macro_k": 0.55, "nscale": 0.7, "rough_mul": 0.30, "rough_add": 0.06, "spec": 0.6})      # eight hundred years of salt and ash
	m.call("add", "m.res_wood", {"lib": "wood.timber", "tile": 1.7, "tint": "eedcc0", "gain": 1.55, "sat": 0.62, "nscale": 0.18, "macro_k": 0.28, "rough_mul": 0.45, "rough_add": 0.30})
	m.call("add", "m.res_bench", {"lib": "wood.timber", "tile": 1.5, "tint": "d8bc98", "gain": 1.20, "sat": 0.70, "nscale": 0.18, "macro_k": 0.50, "rough_mul": 0.45, "rough_add": 0.28})
	m.call("add", "m.res_dark", {"lib": "wood.beam", "tile": 1.8, "tint": "c8b096", "gain": 0.66, "sat": 0.62, "nscale": 0.4, "macro_k": 0.4, "rough_add": 0.10})
	m.call("add", "f.res_block", {"s": "sn_floor", "lib": "wood.timber", "lib2": "wood.timber", "tile": 1.1, "slab": Vector2(0.36, 0.18), "tint": "e4c49c", "gain": 1.05, "rough_mul": 0.55, "rough_add": 0.22, "vary": 0.26, "joint": 0.004, "joint_metal": 0.0,
		"joint_col": Vector3(0.05, 0.03, 0.018), "gi": Color(0.205, 0.172, 0.146)})
	m.call("add", "m.res_cel", {"lib": "ceramic.celadon.glazed", "tile": 1.1, "tint": "e6f2e2", "gain": 1.15, "sat": 0.80, "nscale": 0.25, "macro_k": 0.20, "rough_mul": 0.55, "rough_add": 0.06, "spec": 0.55})
	for j in 5:      # (the same green, as near as one gets)
		var t: String = ["bcd6d4", "dfe2b6", "c2d0bc", "f0efe4", "a8c79a"][j]
		m.call("add", ["m.res_g0", "m.res_g1", "m.res_g2", "m.res_g3", "m.res_g4"][j], {"lib": "ceramic.celadon.glazed", "tile": 1.1, "tint": t, "gain": [1.2, 1.1, 0.72, 1.35, 0.92][j], "sat": [0.7, 1.0, 0.7, 0.35, 1.0][j], "nscale": 0.25,
			"macro_k": 0.20, "rough_mul": 0.55, "rough_add": 0.06, "spec": 0.55})
	m.call("add", "m.res_bisc", {"lib": "ceramic.terracotta", "tile": 0.7, "tint": "f4e4cc", "gain": 2.3, "sat": 0.35, "nscale": 0.5, "macro_k": 0.2, "rough_add": 0.15})
	m.call("add", "m.res_raw", {"lib": "ceramic.terracotta", "tile": 0.7, "tint": "ece6da", "gain": 1.30, "sat": 0.10, "nscale": 0.12, "macro_k": 0.25, "rough_add": 0.20})      # clay that has not been in the fire
	m.call("add", "m.res_sagg", {"gi": Color(0.25, 0.18, 0.12), "lib": "ground.gravelly_sand", "tile": 0.55, "tint": "f4e2cc", "gain": 1.55, "sat": 0.62, "nscale": 0.45, "macro_k": 0.55, "rough_add": 0.10, "spec": 0.25})      # fireclay with grog in it, and forty firings
	m.call("add", "m.res_brown", {"lib": "ceramic.glaze", "tile": 0.8, "tint": "8a5a34", "gain": 0.9, "sat": 0.9, "nscale": 0.2, "macro_k": 0.35, "rough_mul": 0.6, "rough_add": 0.04, "spec": 0.55})
	m.call("add", "m.res_straw", {"both": true, "lib": "reed.mat.woven", "tile": 0.8, "tint": "f0dc9c", "sat": 0.85, "gain": 1.1, "nscale": 1.0, "macro_k": 0.45, "rough_add": 0.15, "spec": 0.15})
	LsMats.variant(m, "m.turf", "m.res_turf", {"both": true})
	LsMats.variant(m, "m.moss", "m.res_moss", {"both": true})
	m.call("add", "m.res_earth", {"both": true, "lib": "ground.sand.dune", "tile": 1.4, "tint": "8a6a4c", "gain": 0.42, "sat": 0.8, "nscale": 0.9, "macro_k": 0.6, "spec": 0.15})
	m.call("add", "f.res_flag", {"s": "sn_floor", "lib": "stone.tuff.polished", "lib2": "stone.flag.basalt", "tile": 2.1, "slab": Vector2(0.96, 0.62), "tint": "dccfc0", "gain": 0.56, "sat": 0.40, "gi": Color(0.225, 0.195, 0.165), "vary": 0.30, "joint": 0.006, "joint_metal": 0.0, "rough_mul": 0.8, "rough_add": 0.12,
		"joint_col": Vector3(0.045, 0.036, 0.030)})
	m.call("add", "f.res_kiln", {"lib": "brick.buff", "tile": 1.3, "tint": "d8b898", "gain": 0.34, "sat": 0.62, "gi": Color(0.17, 0.125, 0.09), "macro_k": 0.6, "rough_add": 0.1})
	m.call("add", "m.res_back", {"lib": "cloth.cotton.muslin", "tile": 0.8, "tint": "c8ad84", "gain": 0.70, "sat": 0.9, "nscale": 0.5, "macro_k": 0.7, "spec": 0.15})
	m.call("add", "m.res_than", LsMats.pat(m, "order/thangka-register", Vector2(1.9, 2.85), {}))
	m.call("add", "m.res_board", {"lib": "wood.timber", "tile": 1.9, "tint": "f6eee0", "gain": 2.5, "sat": 0.40, "nscale": 0.18, "macro_k": 0.35, "rough_mul": 0.5, "rough_add": 0.34})
	LsMats.variant(m, "m.giltm", "m.res_gold", {"gain": 1.35, "metal": 0.30, "rough_add": 0.20})      # (gold leaf in a seam as thin as a thread: it has to be seen in the shade too)
	LsMats.variant(m, "m.plank", "f.res_oak", {"gi": Color(0.175, 0.150, 0.125), "tint": "e6cda8", "gain": 1.05, "rough_mul": 0.62, "rough_add": 0.10, "nscale": 0.45})
	for j in 3:
		m.call("add", ["m.res_t0", "m.res_t1", "m.res_t2"][j], {"lib": "ceramic.terracotta" if j < 2 else "ceramic.terracotta.sooty", "both": true, "tile": 0.5, "tint": ["f0c8a4", "dca684", "e8c4a4"][j], "gain": [1.10, 0.92, 1.15][j], "sat": [0.52, 0.58, 0.48][j], "nscale": 0.4, "macro_k": 0.4, "rough_add": 0.12})
	LsMats.variant(m, "m.wall", "m.res_wall", {"sat": 0.62, "gain": 1.12})
	LsMats.variant(m, "m.limes", "m.res_vault", {"tint": "f2e8d8", "gain": 1.0, "macro_k": 0.22})
	LsMats.variant(m, "m.maho", "m.res_maho", {"tint": "ecd2ba", "gain": 1.75, "sat": 0.42, "rough_add": 0.10})
	LsMats.variant(m, "m.parch", "m.res_paper", {"tint": "f2ead8", "gain": 1.25, "sat": 0.55})
	LsMats.variant(m, "m.hone", "m.res_stone", {"tint": "efe4d2", "gain": 1.05, "sat": 0.8, "macro_k": 0.35})
	m.call("add", "m.res_green", {"lib": "cloth.silk.slub", "tile": 0.5, "tint": "6f8f3c", "gain": 0.85, "sat": 1.0, "nscale": 0.3, "both": true, "spec": 0.25, "cast": false})
	m.call("add", "m.res_pulp", {"lib": "paper.parchment", "tile": 0.6, "tint": "f4efe2", "gain": 1.35, "sat": 0.35, "nscale": 0.6, "rough_mul": 0.35, "rough_add": 0.05, "spec": 0.5})
	var d: Array = LsMats.PAPERS["p.sky"]
	m.call("add", "p.res_day", LsMats.paper(m, Vector3(0.80, 0.89, 1.0), 1.7, d[2], {"day": 1.0}).merged({"cast": true}, true))
	m.call("add", "p.res_sky", LsMats.paper(m, Vector3(0.62, 0.79, 1.0), 1.35, d[2], {"day": 1.0}))
	m.call("add", "p.res_ring", LsMats.paper(m, Vector3(0.84, 0.91, 1.0), 2.4, d[2], {"day": 1.0}))
	m.call("add", "g.res_ember", {"s": "sn_glow", "lib": "stone.obsidian", "glow": Vector3(1.0, 0.33, 0.07), "energy": 1.6, "tile": 0.35, "rim": 0.0, "flick": 0.35, "lit": 1.0})
	m.call("add", "g.res_glass", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.56, 0.18), "energy": 3.0, "tile": 0.5, "rim": 0.0, "flick": 0.15, "lit": 1.0})
	m.call("add", "g.res_lamp", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.72, 0.42), "energy": 2.6, "tile": 0.4, "rim": 0.0, "flick": 0.05, "lit": 1.0})
	for q: Array in [["g.res_lens", "ls_restore_lens", Color(0.1, 0.12, 0.11)], ["m.res_leaf", "ls_restore_leaf", Color(0.55, 0.42, 0.26)], ["m.res_fold", "ls_restore_fold", Color(0.50, 0.41, 0.28)], ["m.res_seal", "ls_restore_seal", Color(0.22, 0.13, 0.10)], ["f.res_sherd", "ls_restore_sherds", Color(0.33, 0.32, 0.27)], ["g.res_ice", "ls_restore_ice", Color(0.42, 0.50, 0.50)], ["m.res_ice", "ls_restore_ice", Color(0.42, 0.50, 0.50)]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/%s.gdshader" % q[1])
		if q[0] in ["m.res_leaf", "m.res_fold"]:
			s.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
		elif q[0] == "m.res_seal":
			s.set_shader_parameter("alb", m.call("tex", "stone.soapstone", "albedo"))
		elif q[0] == "f.res_sherd":
			s.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
			s.set_shader_parameter("glz", m.call("tex", "ceramic.celadon.glazed", "albedo"))
		elif q[0] == "m.res_ice":
			s.set_shader_parameter("energy", 0.012)
		m.call("add", q[0], {"mat": s, "gi": q[2], "cast": q[0] in ["m.res_leaf", "m.res_fold"]})


# ------------------------------------------------------------------ who is here, and what is kept
static func places() -> Array:
	var mend: Array = []
	for x: float in BAYS:
		for dx: float in [-1.4, 0.0, 1.4]:
			mend.append([x + dx, 0.0, -15.42, 180.0])
	for x: float in [-27.0, -21.0]:
		for dx: float in [-1.4, 0.0, 1.4]:
			mend.append([x + dx, 0.0, 0.16, 0.0])
	for z: float in [-9.6, -7.0, -4.4]:
		mend.append([28.32, 0.0, z, 90.0])
	var small: Array = []
	for x: float in [-9.0, -3.0]:
		for dx: float in [-1.05, 1.05]:
			small.append([x + dx, 0.0, 0.16, 0.0])
	var bind: Array = []
	for x: float in SEWING:
		for e: float in [-1.0, 1.0]:
			bind.append([x - 0.72, 0.0, TABLE_Z + 0.86 * e, 180.0 if e < 0.0 else 0.0])
			bind.append([x + 0.72, 0.0, TABLE_Z + 0.86 * e, 180.0 if e < 0.0 else 0.0])
	var eat: Array = []
	for j in 40:
		var a := _seat_az(j)
		var p := S.pol(RING_SEAT, a)
		eat.append([snappedf(RING.x + p.x, 0.001), 0.0, snappedf(RING.y + p.z, 0.001), fmod(a + 180.0, 360.0)])
	return [
		{"id": "res.mend", "room": "res.lens", "name": "The benches", "acts": ["WORK"], "work": "repair", "pose": "sit", "h": 0.45, "at": mend.slice(0, 21)},
		{"id": "res.seals", "room": "res.fire", "name": "The seal cutters' window", "acts": ["WORK"], "work": "repair", "pose": "sit", "h": 0.45, "at": mend.slice(21)},
		{"id": "res.great", "room": "res.lens", "name": "The great lens", "acts": ["WORK"], "work": "polish", "pose": "stand", "h": 0.0, "at": [[-6.75, 0.0, -7.55, 60.0], [-4.40, 0.0, -9.60, 240.0]]},
		{"id": "res.small", "room": "res.lens", "name": "The lathes and the laps", "acts": ["WORK"], "work": "polish", "pose": "sit", "h": 0.45, "at": small},
		{"id": "res.hot", "room": "res.fire", "name": "The fires", "acts": ["WORK"], "work": "forge", "pose": "stand", "h": 0.0, "at": [[7.55, 0.0, -11.75, 315.0], [5.15, 0.0, -11.0, 0.0], [10.2, 0.0, -9.6, 100.0], [24.6, 0.0, -13.3, 0.0], [26.7, 0.0, -13.3, 0.0]]},
		{"id": "res.bind", "room": "res.books", "name": "The sewing frames", "acts": ["WORK"], "work": "bind", "pose": "sit", "h": 0.45, "at": bind.slice(0, 14)},
		{"id": "res.eat", "room": "res.tea", "name": "The Workshops' Table", "acts": ["EAT"], "pose": "sit", "h": 0.45, "at": eat},
	]


static func _seat_az(j: int) -> float:      # (forty of them, and a gap in the north for whoever pours)
	return 9.0 + 342.0 * (j + 0.5) / 40.0


static func stores() -> Array:
	return [
		{"id": "res.brass", "room": "res.lens", "kind": "bar rack", "good": "brass", "kg": 90.0, "m3": 0.011, "p": [-0.45, 0.0, -10.4], "n": 1},
		{"id": "res.steel", "room": "res.fire", "kind": "bar rack", "good": "steel", "kg": 60.0, "m3": 0.0077, "p": [28.0, 0.0, -15.9], "n": 1},
		{"id": "res.lenses", "room": "res.lens", "kind": "felt tray", "good": "lenses", "kg": 12.0, "m3": 0.02, "p": [-3.0, 0.76, -0.8], "n": 1},
		{"id": "res.reagents", "room": "res.fire", "kind": "jar", "good": "reagents", "kg": 40.0, "m3": 0.05, "p": [2.3, 0.0, -15.6], "n": 4},
		{"id": "res.clockwork", "room": "res.lens", "kind": "drawers", "good": "clockwork", "kg": 60.0, "m3": 0.05, "p": [-29.7, 0.0, -3.6], "n": 1},
		{"id": "res.gear", "room": "res.lens", "kind": "chest", "good": "order_gear", "kg": 40.0, "m3": 0.12, "p": [-0.6, 0.0, -12.0], "n": 1},
		{"id": "res.relicseals", "room": "res.fire", "kind": "seal shelf", "good": "relic_seals", "kg": 12.0, "m3": 0.01, "p": [24.5, 0.9, -16.2], "n": 1},
		{"id": "res.minis", "room": "res.lens", "kind": "chest", "good": "mini_procrastinator", "kg": 8.0, "m3": 0.03, "p": [-0.6, 0.0, -14.0], "n": 1},
		{"id": "res.wood", "room": "res.fire", "kind": "wood stack", "good": "fuelwood", "kg": 200.0, "m3": 0.55, "p": [2.1, 0.0, -3.4], "n": 1},
		{"id": "res.paper", "room": "res.books", "kind": "paper shelf", "good": "bark_paper", "kg": 60.0, "m3": 0.10, "p": [-0.4, 0.0, 14.2], "n": 1},
		{"id": "res.cloth", "room": "res.books", "kind": "cloth shelf", "good": "cloth", "kg": 30.0, "m3": 0.12, "p": [-0.4, 0.0, 12.0], "n": 1},
	]


# ------------------------------------------------------------------ small tools
## where the line from the nail in the floor to the fire is, at x across; and a frame that lies along it, its own x toward the fire
static func on(x: float) -> float:
	return NAIL.y + (x - NAIL.x) * LINE


static func along(x: float, y := 0.0) -> Transform3D:
	var e := Vector3(1.0, 0.0, LINE).normalized()
	return Transform3D(Basis(e, Vector3.UP, Vector3(-e.z, 0, e.x)), Vector3(x, y, on(x)))


## rows of points, the right way round for whoever stands at `eye` (`both`: and for everybody else)
static func _sheet(k: Kit, key: String, rows: Array, eye: Vector3, both := false) -> void:
	var r0: PackedVector3Array = rows[0]
	var r1: PackedVector3Array = rows[1]
	var i := r0.size() / 2
	var j := i - 1
	if r0[i].distance_squared_to(r0[j]) < 1e-9:
		r0 = rows[rows.size() - 1]
		r1 = rows[rows.size() - 2]
		var nb := (r0[i] - r0[j]).cross(r0[j] - r1[j])
		k.sheet(key, rows, false, 1.0 if nb.dot(eye - r0[j]) > 0.0 else -1.0, both)
		return
	var n := (r0[i] - r0[j]).cross(r1[j] - r0[j])
	k.sheet(key, rows, false, 1.0 if n.dot(eye - r0[j]) > 0.0 else -1.0, both)


## a board, its grain along its length
static func _board(p: Kit, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, skip := "") -> void:
	var a := [Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)]
	var d := Vector3(x1 - x0, y1 - y0, z1 - z0)
	var ax := 0 if d.x >= d.y and d.x >= d.z else (1 if d.y >= d.z else 2)
	var off := fposmod(y0 * 3.7 + x0 * 1.3 + z0 * 2.1, 5.0)
	for f: Array in [["n", [1, 0, 4, 5], Vector3(0, 0, -1)], ["s", [3, 2, 6, 7], Vector3(0, 0, 1)], ["w", [0, 3, 7, 4], Vector3(-1, 0, 0)], ["e", [2, 1, 5, 6], Vector3(1, 0, 0)], ["t", [7, 6, 5, 4], Vector3(0, 1, 0)], ["b", [0, 1, 2, 3], Vector3(0, -1, 0)]]:
		if skip.contains(f[0]):
			continue
		var c: Array = []
		var uv: Array = []
		var n: Vector3 = f[2]
		var na := 0 if absf(n.x) > 0.5 else (1 if absf(n.y) > 0.5 else 2)
		var la := ax if ax != na else (0 if na != 0 else 2)
		var ca := 3 - na - la
		for i: int in f[1]:
			var q: Vector3 = a[i]
			c.append(q)
			uv.append(V(q[ca] + off, q[la] + off))
		M.q4(p, key, c, [n, n, n, n], uv)


## a round wheel with teeth, lying in x and y, `d` thick about z 0
static func _gear(k: Kit, key: String, r: float, teeth: int, d: float, spokes := 5, back := true) -> void:      # (`back` false: it lies or hangs, and nobody sees its other side)
	var per := 4 if r > 0.045 else 2
	var seg := teeth * per
	var o := PackedVector2Array()
	var q := PackedVector2Array()
	var add := minf(TAU * r / teeth * 0.42, r * 0.12)
	var inn := r * (0.80 if r > 0.06 else 0.30)
	for j in seg:
		var a := TAU * j / seg
		o.append(Vector2.from_angle(a) * (r + (add * 0.5 if (j % 4 in [1, 2] if per == 4 else j % 2 == 1) else -add * 0.5)))
		q.append(Vector2.from_angle(a) * inn)
	k.push(k.at(Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.band(key, o, q, d * 0.5, true)
	if back:
		k.band(key, o, q, -d * 0.5, false)
	for j in seg:
		var a := o[j]
		var b := o[(j + 1) % seg]
		var n := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
		k.quad(key, Vector3(a.x, -d * 0.5, a.y), Vector3(b.x, -d * 0.5, b.y), Vector3(b.x, d * 0.5, b.y), Vector3(a.x, d * 0.5, a.y), n)
	if r > 0.03:
		k.lathe(key, PackedVector2Array([V(inn, -d * 0.5), V(inn, d * 0.5)]), mini(seg, 28), 0.0, TAU, true)
	if r > 0.06:
		k.lathe(key, PackedVector2Array([V(0.0, -d * 0.62), V(r * 0.17, -d * 0.62), V(r * 0.17, -d * 0.62), V(r * 0.17, d * 0.62), V(r * 0.17, d * 0.62), V(0.0, d * 0.62)]), 12)
	k.pop()
	if r > 0.06:
		for j in spokes:
			k.push(k.at(Vector3.ZERO) * Transform3D(Basis(Vector3.BACK, TAU * (j + 0.3) / spokes), Vector3.ZERO))
			k.bx(key, -r * 0.045, r * 0.10, -d * 0.36, r * 0.045, r * 0.84, d * 0.36, 0.0, "tb")
			k.pop()


static func _gear_part(k: Kit, r: float, teeth: int) -> String:
	var nm := "res_gear_%d_%d" % [roundi(r * 1000.0), teeth]
	if not k.has_part(nm):
		_gear(k.part(nm, 14.0 + 120.0 * r), "m.brass" if teeth % 3 else "m.iron", r, teeth, clampf(r * 0.10, 0.004, 0.022), 4 + teeth % 3, teeth < 8)
	return nm


# ------------------------------------------------------------------ INSTRUMENTS AND LENSES: the walls, and a roof of twenty shells
## how high the shell stands at u (-1..1 across a bay) and t (0 at its glass, 1 where it comes down to the next one's sill)
static func shell_y(u: float, t: float) -> float:
	return EAVE + (RISE * (1.0 - t) + 0.10 * t) * (1.0 - u * u)


static func _lens_walls(k: Kit) -> void:
	k.flat("f.res_block", R(LX0, LZ0, LX1, LZ1), 0.0)
	k.sol_floor(R(LX0 - 0.6, LZ0 - 0.6, LX1 + 0.8, LZ1 + 0.8), 0.0, 0.5)
	var north := M.Flat.new(V(LX0, LZ0), V(LX1, LZ0), V(-15, 0))
	var south := M.Flat.new(V(LX0, LZ1), V(LX1, LZ1), V(-15, -8))
	var west := M.Flat.new(V(LX0, LZ0), V(LX0, LZ1), V(-15, -8))
	var east := M.Flat.new(V(LX1, LZ0), V(LX1, LZ1), V(-15, -8))
	M.wall(k, "m.lime", north, 0.6, 0.0, EAVE, [], {"back": true, "backkey": "m.black"})
	var b := {"s": 15.0, "w": 2.4, "h": 3.2, "rise": 1.76}
	M.wall(k, "m.lime", south, 0.8, 0.0, EAVE, [b], {"revkey": "m.lime", "sillkey": "m.hone"})
	var w := {"s": -10.6 - LZ0, "w": 2.4, "h": 3.4, "rise": 1.9}
	M.wall(k, "m.lime", west, 0.6, 0.0, EAVE, [w], {"revkey": "m.lime", "sillkey": "m.hone"})
	var e := {"s": -8.0 - LZ0, "w": 2.6, "h": 3.4, "rise": 1.9}
	M.wall(k, "m.lime", east, 0.8, 0.0, EAVE, [e], {"revkey": "m.lime", "sillkey": "m.hone"})
	for q: Array in [[south, b], [west, w], [east, e]]:
		M.band(k, "m.res_wood", q[0], q[1], 0.0, 0.20, -0.055, 0.0)
		M.band(k, "m.terra", q[0], q[1], 0.20, 0.25, -0.035, 0.0)
	# a dado of boards all round, and over the southern one two rails for the sun (in the second the wheels of the third row stand, in the first those of the second)
	var gap_s := [V(15.0 - 1.45, 15.0 + 1.45)]
	P.mould(k, "m.res_dark", north, 0.0, P.skirting(0.24, 0.05))
	P.mould(k, "m.res_dark", south, 0.0, P.skirting(0.24, 0.05), gap_s)
	P.mould(k, "m.res_dark", west, 0.0, P.skirting(0.24, 0.05), [V(4.35, 7.25)])
	P.mould(k, "m.res_dark", east, 0.0, P.skirting(0.24, 0.05), [V(6.85, 9.95)])
	for q: Array in [[LX0, -16.45], [-13.55, LX1]]:
		var n := int((float(q[1]) - float(q[0])) / 0.24)
		for j in n:
			var x: float = lerpf(q[0], q[1], float(j) / n)
			_board(k, "m.res_wood", x + 0.002, 0.24, LZ1 - 0.030 - 0.004 * (j % 2), x + 0.238, RAIL_A - 0.02, LZ1, "stb")
	var rail := PackedVector2Array([V(0.0, -0.10), V(0.035, -0.10), V(0.045, -0.07), V(0.045, -0.02), V(0.085, -0.02), V(0.085, 0.0), V(0.0, 0.0)])
	P.mould(k, "m.res_dark", south, RAIL_A, rail, gap_s)
	P.mould(k, "m.brass", south, RAIL_A + 0.012, PackedVector2Array([V(0.0, -0.012), V(0.070, -0.012), V(0.070, 0.0), V(0.0, 0.0)]), gap_s)
	P.mould(k, "m.res_dark", south, RAIL_B, rail)
	P.mould(k, "m.brass", south, RAIL_B + 0.012, PackedVector2Array([V(0.0, -0.012), V(0.070, -0.012), V(0.070, 0.0), V(0.0, 0.0)]))
	for j in 31:      # (a stroke every metre, a longer one at every bay)
		var x := LX0 + j
		if absf(x + 15.0) > 1.4:
			k.bx("m.brass", x - 0.004, RAIL_A - (0.075 if j % 6 == 3 else 0.045), LZ1 - 0.048, x + 0.004, RAIL_A - 0.022, LZ1 - 0.0445, 0.0, "sbt")


static func _lens_roof(k: Kit) -> void:
	var lun := _lunette(k)
	for i in 5:
		var xc: float = BAYS[i]
		for j in 4:
			var z0 := LZ0 + TOOTH * j
			k.put(lun, k.at(Vector3(xc, EAVE, z0 + (0.02 if j == 0 else 0.0))))
			var rows: Array = []
			var back: Array = []
			for a in 9:
				var t := a / 8.0
				var row := PackedVector3Array()
				var top := PackedVector3Array()
				for c in 25:
					var u := -1.0 + 2.0 * c / 24.0
					var y := shell_y(u, t)
					row.append(Vector3(xc + u * HALF, y, z0 + 0.02 + t * (TOOTH - 0.02)))
					if c % 2 == 0:
						top.append(Vector3(xc + u * (HALF + 0.12), y + 0.12, z0 + t * TOOTH))
				rows.append(row)
				if a % 2 == 0:
					back.append(top)
			_sheet(k, "m.res_shell", rows, Vector3(xc, 0, z0 + 2.0))
			_sheet(k, "m.res_soot", back, Vector3(xc, 60, z0 + 2.0))
	for j in 6:      # what the shells stand on: a beam in every valley, and one under every glass
		var x := LX0 + BAY * j
		_board(k, "m.res_wood", x - (0.15 if j > 0 else 0.0), EAVE - 0.42, LZ0, x + (0.15 if j < 5 else 0.0), EAVE + 0.10, LZ1, "ns" + ("w" if j == 0 else "") + ("e" if j == 5 else ""))
	for j in range(1, 4):
		for i in 5:
			_board(k, "m.res_wood", LX0 + BAY * i + 0.15, EAVE - 0.30, LZ0 + TOOTH * j - 0.12, LX0 + BAY * (i + 1) - 0.15, EAVE + 0.03, LZ0 + TOOTH * j + 0.12, "ew")
	for x: float in [-24.0, -18.0, -12.0, -6.0]:
		_arch(k, x)


## one tooth's glass (part; its foot's middle is the origin, the room is to the south): a round window with the Order's wheel in it, and its eight spokes go on to the brick.
## The round part is open to the sun; all about it the glass is ground, and lets in the day
static func _lunette(k: Kit) -> String:
	var nm := "res_lunette"
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var c := V(0.0, EYE.x)
	var r := EYE.y
	var ang: Array = []
	for j in 44:
		ang.append(TAU * j / 44.0)
	for e: float in [-1.0, 1.0]:
		ang.append(fposmod(atan2(-c.y, e * HALF), TAU))
	ang.sort()
	var n := ang.size()
	for j in n:
		var a: float = ang[j]
		var b: float = ang[(j + 1) % n]
		var pa := c + Vector2.from_angle(a) * (r + 0.03)
		var pb := c + Vector2.from_angle(b) * (r + 0.03)
		var qa := c + Vector2.from_angle(a) * _reach_(c, a)
		var qb := c + Vector2.from_angle(b) * _reach_(c, b)
		p.quad("p.res_day", Vector3(qa.x, qa.y, 0.06), Vector3(qb.x, qb.y, 0.06), Vector3(pb.x, pb.y, 0.06), Vector3(pa.x, pa.y, 0.06), Vector3.BACK)
		p.quad("m.black", Vector3(qa.x, qa.y, 0.04), Vector3(qb.x, qb.y, 0.04), Vector3(pb.x, pb.y, 0.04), Vector3(pa.x, pa.y, 0.04), Vector3.FORWARD)
	# the wheel
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, c.y, 0.06)))
	p.lathe("m.lead", PackedVector2Array([V(r - 0.05, -0.05), V(r + 0.05, -0.05), V(r + 0.05, -0.05), V(r + 0.05, 0.06), V(r + 0.05, 0.06), V(r - 0.05, 0.06), V(r - 0.05, 0.06), V(r - 0.05, -0.05)]), 36)
	p.lathe("m.lead", PackedVector2Array([V(0.0, -0.05), V(0.15, -0.05), V(0.15, -0.05), V(0.15, 0.05), V(0.15, 0.05), V(0.0, 0.07)]), 20)
	p.pop()
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		p.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3(c.x, c.y, 0.06)))
		p.bx("m.lead", -0.045, 0.13, -0.035, 0.045, r - 0.03, 0.035, 0.008, "tb")
		p.bx("m.lead", -0.022, r + 0.03, -0.03, 0.022, _reach_(c, a) - 0.02, 0.045, 0.0, "tb")
		p.pop()
	for f: float in [0.45, 0.72]:      # (two more lines about it, that open toward the brick)
		var pts := PackedVector3Array()
		for j in n + 1:
			var a: float = ang[j % n]
			var q := c + Vector2.from_angle(a) * lerpf(r, _reach_(c, a), f)
			pts.append(Vector3(q.x, q.y, 0.075))
		p.tube("m.lead", pts, 0.014, 4)
	p.bx("m.lead", -HALF + 0.02, -0.085, 0.0, HALF - 0.02, 0.045, 0.085, 0.0, "n")
	# the shell's own edge, a brick and a half deep, and under the glass its sill
	var rows: Array = []
	for d: Array in [[0.0, 0.05], [0.0, 0.26], [0.10, 0.26], [0.16, 0.05]]:
		var row := PackedVector3Array()
		for j in 25:
			var u := -1.0 + 2.0 * j / 24.0
			var dir := V(2.0 * RISE * u / HALF, 1.0).normalized()
			var q := V(u * HALF, RISE * (1.0 - u * u)) - dir * (0.16 - float(d[0]))
			row.append(Vector3(q.x, maxf(q.y, 0.0), d[1]))
		rows.append(row)
	_sheet(p, "m.res_brick", [rows[1], rows[0]], Vector3(0, 0, 0.1))
	_sheet(p, "m.res_brick", [rows[1], rows[2]], Vector3(0, 0, 5))
	return nm


static func _reach_(c: Vector2, a: float) -> float:      # from the wheel's middle to the edge of the glass
	var d := Vector2.from_angle(a)
	var best := 1e9
	if d.y < -1e-5:
		var t := -c.y / d.y
		if absf(d.x * t) <= HALF + 1e-4:
			best = t
	var A := RISE * d.x * d.x / (HALF * HALF)
	var C := c.y - RISE
	var t1 := 0.0
	if A < 1e-7:
		t1 = -C / d.y if d.y > 0.0 else 1e9
	else:
		t1 = (-d.y + sqrt(d.y * d.y - 4.0 * A * C)) / (2.0 * A)
	return minf(best, t1)


## one of the four arches: planks no longer than a man, three thick, bolted through; and the posts by which they carry the beam
static func _arch(k: Kit, x: float) -> void:
	var c := (LZ0 + LZ1) * 0.5
	for q: Array in [[-0.105, 0.0, 0.40], [0.0, -0.045, 0.49], [0.105, 0.0, 0.40]]:
		M.rib(k, "m.res_wood", Vector3(x + float(q[0]), 0.0, c), Vector3(0, 0, 1), 2.0 * (ARCH.x + float(q[1])), ARCH.y + float(q[1]), 0.098, q[2], {"n": 44, "top": true, "solid": is_zero_approx(float(q[0]))})
	var line := PackedVector2Array()
	for j in 121:
		var u := -1.0 + j / 60.0
		line.append(V(u * ARCH.x, ARCH.y * (1.0 - u * u)))
	var acc := 0.0
	var next := 0.55
	var i := 0
	for j in 120:
		var l := line[j].distance_to(line[j + 1])
		while acc + l > next:
			var p := line[j].lerp(line[j + 1], (next - acc) / l)
			var t := (line[j + 1] - line[j]).normalized()
			var nn := V(-t.y, t.x)
			nn = nn if nn.y > 0.0 or p.y < 0.4 and nn.x * p.x > 0.0 else -nn
			for s: float in [-1.0, 1.0]:
				if (i + (0 if s > 0.0 else 1)) % 2 == 0:
					var ny := Vector3(0, nn.y, nn.x)
					var zz := Vector3(s, 0, 0)
					k.put(_joint(k), Transform3D(Basis(ny.cross(zz), ny, zz), Vector3(x + s * 0.1545, p.y, c + p.x)))
			i += 1
			next += 0.72
		acc += l
	for q: float in [2.7, 4.7, 6.5]:
		for s: float in [-1.0, 1.0]:
			var u := q / ARCH.x
			var sl := 2.0 * ARCH.y * u / ARCH.x
			var y := ARCH.y * (1.0 - u * u) + 0.40 * sqrt(1.0 + sl * sl) - 0.06
			_board(k, "m.res_wood", x - 0.075, y, c + s * q - 0.075, x + 0.075, EAVE - 0.41, c + s * q + 0.075, "tb")
			k.bx("m.iron", x - 0.085, EAVE - 0.56, c + s * q - 0.085, x + 0.085, EAVE - 0.50, c + s * q + 0.085, 0.004, "tb")
	for s: float in [-1.0, 1.0]:      # its feet stand in shoes of stone
		var f := c + s * (ARCH.x + 0.24)
		k.bx("m.hone", x - 0.26, 0.0, f - 0.30, x + 0.26, 0.30, f + 0.30, 0.03, "b")
		k.sol_box(x - 0.26, 0.0, f - 0.30, x + 0.26, 0.30, f + 0.30)


static func _joint(k: Kit) -> String:
	if not k.has_part("res_joint"):
		var p := k.part("res_joint", 30.0)
		p.bx("m.black", -0.003, 0.0, -0.002, 0.003, 0.39, 0.0008, 0.0, "ntb")
		for q: Array in [[-0.10, 0.10], [0.10, 0.10], [-0.10, 0.29], [0.10, 0.29]]:
			p.bx("m.iron", q[0] - 0.022, q[1] - 0.022, 0.0, q[0] + 0.022, q[1] + 0.022, 0.004, 0.0, "n")
			p.bx("m.iron", q[0] - 0.009, q[1] - 0.009, 0.004, q[0] + 0.009, q[1] + 0.009, 0.014, 0.0, "n")
	return "res_joint"


# ------------------------------------------------------------------ WHAT IS BROKEN: a round pot is laid flat, cut into pieces there, and bent back
## prof: (how wide, how high) from the middle of its foot to its lip. A point of the flat sheet is as far from the middle as one would go along the pot's side
class Pot:
	var s := PackedFloat32Array()
	var q := PackedVector2Array()
	var S := 0.0
	func _init(prof: PackedVector2Array) -> void:
		for j in prof.size():
			S += prof[j].distance_to(prof[j - 1]) if j > 0 else 0.0
			s.append(S)
			q.append(prof[j])
	func at(rho: float) -> Vector2:
		var j := 1
		while j < s.size() - 1 and s[j] < rho:
			j += 1
		return q[j - 1].lerp(q[j], clampf((rho - s[j - 1]) / maxf(s[j] - s[j - 1], 1e-9), 0.0, 1.0))
	func out(rho: float) -> Vector2:
		var t := (at(minf(rho + 0.02 * S, S)) - at(maxf(rho - 0.02 * S, 0.0))).normalized()
		return Vector2(t.y, -t.x)
	func p(u: Vector2, d: float) -> Vector3:      # d: out of its glaze (below nought: into the clay)
		var l := u.length()
		var rho := minf(l, S)
		var e := u / maxf(l, 1e-6)
		var o := at(rho) + out(rho) * d
		return Vector3(e.x * o.x, o.y, e.y * o.x)
	func n(u: Vector2) -> Vector3:
		var l := u.length()
		var e := u / maxf(l, 1e-6)
		var o := out(minf(l, S))
		return Vector3(e.x * o.x, o.y, e.y * o.x).normalized()


## `many` pieces of it, from the foot outward: [{c: a piece's middle on the flat sheet, line: its edge, who: beyond each stretch of it, the neighbour's number, or -1: the lip}]
static func _pieces(pot: Pot, many: int, seed_: int, step: float, amp: float) -> Array:
	var rn := RandomNumberGenerator.new()
	rn.seed = seed_
	var at := PackedVector2Array()
	for i in many:
		var rho := pot.S * sqrt((i + 0.5) / many)
		at.append(Vector2.from_angle(i * 2.39996 + rn.randf_range(-0.30, 0.30)) * rho * rn.randf_range(0.93, 1.03))
	var out: Array = []
	for i in many:
		var pts := PackedVector2Array()
		var who := PackedInt32Array()
		for j in 96:
			pts.append(Vector2.from_angle(TAU * j / 96.0) * pot.S)
			who.append(-1)
		for j in many:
			if j == i:
				continue
			var mid := (at[i] + at[j]) * 0.5
			var d := (at[j] - at[i]).normalized()
			var np := PackedVector2Array()
			var nw := PackedInt32Array()
			for a in pts.size():
				var b := (a + 1) % pts.size()
				var da := (pts[a] - mid).dot(d)
				var db := (pts[b] - mid).dot(d)
				if da <= 0.0:
					np.append(pts[a])
					nw.append(who[a])
					if db > 0.0:
						np.append(pts[a].lerp(pts[b], da / (da - db)))
						nw.append(j)
				elif db <= 0.0:
					np.append(pts[a].lerp(pts[b], da / (da - db)))
					nw.append(who[a])
			pts = np
			who = nw
		var line := PackedVector2Array()
		var lw := PackedInt32Array()
		for a in pts.size():
			for q: Vector2 in _crack(pts[a], pts[(a + 1) % pts.size()], i, who[a], pot.S, step, amp):
				line.append(q)
				lw.append(who[a])
		var c := Vector2.ZERO
		for q: Vector2 in pts:
			c += q
		out.append({"c": c / pts.size(), "line": line, "who": lw})
	return out


## the crack from a to b: every point after a, up to and with b. It is the same line whichever of its two sides asks
static func _crack(a: Vector2, b: Vector2, i: int, j: int, S_: float, step: float, amp: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := maxi(1, ceili(a.distance_to(b) / step))
	if j < 0:
		for q in range(1, n + 1):
			out.append(a.lerp(b, float(q) / n).normalized() * S_)
		return out
	var flip := a.x > b.x
	var p0 := b if flip else a
	var p1 := a if flip else b
	var nn := (p1 - p0).orthogonal().normalized()
	var h := _h(mini(i, j) * 57.0 + maxi(i, j) * 3.1)
	for q in range(1, n + 1):
		var t := float(q) / n
		var u := 1.0 - t if flip else t
		var f := sin(u * (5.0 + 5.0 * h) + h * 20.0) * 0.6 + sin(u * (13.0 + 8.0 * h) + h * 7.0) * 0.4
		out.append(p0.lerp(p1, u) + nn * f * amp * minf(1.0, 5.0 * minf(u, 1.0 - u)))
	return out


## one piece where it belongs: outside, inside, and the raw edges between
static func _sherd(k: Kit, pot: Pot, c: Dictionary, thick: float, out_: String, in_: String, raw: String, lip: String) -> void:
	var line: PackedVector2Array = c["line"]
	var who: PackedInt32Array = c["who"]
	var m: Vector2 = c["c"]
	var n := line.size()
	for side: float in [0.0, -thick]:
		var rows: Array = []
		for f: float in [1.0, 0.66, 0.33, 0.0]:
			var row := PackedVector3Array()
			for j in n + 1:
				row.append(pot.p(m + (line[j % n] - m) * f, side))
			rows.append(row)
		_sheet(k, out_ if side == 0.0 else in_, rows, pot.p(m, 3.0 if side == 0.0 else -3.0) if side == 0.0 else pot.p(m, 0.0) - pot.n(m) * 3.0)
	for j in n:
		var a := pot.p(line[j], 0.0)
		var b := pot.p(line[(j + 1) % n], 0.0)
		var a1 := pot.p(line[j], -thick)
		var b1 := pot.p(line[(j + 1) % n], -thick)
		var nn := (b - a).cross(a1 - a).normalized()
		if nn.length_squared() < 0.5:
			continue
		nn = nn if nn.dot(a - pot.p(m, 0.0)) > 0.0 else -nn
		k.quad(lip if who[(j + 1) % n] < 0 else raw, a, b, b1, a1, nn)


## the gold in the crack between two pieces that are together again
static func _seam(k: Kit, pot: Pot, c: Dictionary, with: Callable, thick: float, r: float) -> void:
	var line: PackedVector2Array = c["line"]
	var who: PackedInt32Array = c["who"]
	var n := line.size()
	for side: float in [0.0, -thick]:
		var j := 0
		while j < n:
			if not bool(with.call(who[j])):
				j += 1
				continue
			var w := who[j]
			var pts := PackedVector3Array([pot.p(line[(j + n - 1) % n], side)])
			while j < n and who[j] == w:
				pts.append(pot.p(line[j], side))
				j += 1
			k.tube("m.res_gold", pts, r, 5)


## where a piece is when it lies on a table with its glaze up: what brings it there from where it belongs
static func _laid(pot: Pot, c: Dictionary, thick: float) -> Transform3D:
	var m: Vector2 = c["c"]
	var n := pot.n(m)
	var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var t := Transform3D(Basis(x, n, x.cross(n)), pot.p(m, 0.0)).affine_inverse()
	var low := 1e9
	for q: Vector2 in c["line"]:
		low = minf(low, (t * pot.p(q, -thick)).y)
	return Transform3D(Basis.IDENTITY, Vector3(0, -low, 0)) * t


# ------------------------------------------------------------------ THE BOWL: whole from the door, in forty pieces from anywhere else
static var _pot: Pot = null
static var _forty: Array = []
static var _gone := 0                  # which of them was never found

static func bowl() -> Transform3D:      # (the frame it is drawn in)
	var t := along(BOWL_X, BOWL_Y * BOWL_S)
	return Transform3D(t.basis * Basis.from_scale(Vector3.ONE * BOWL_S), t.origin)


static func _great(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var prof := PackedVector2Array()
	for j in 41:
		var r := BOWL_R * j / 40.0
		prof.append(V(r, BOWL_H * (r / BOWL_R) * (r / BOWL_R)))
	_pot = Pot.new(prof)
	_forty = _pieces(_pot, 40, 23, 0.055, 0.016)
	var base := bowl()
	var far := (BOWL_X - NAIL.x) * sqrt(1.0 + LINE * LINE)
	var eye := Vector3(-far, 1.62 - BOWL_Y * BOWL_S, 0.0) / BOWL_S
	var best := 1e9
	for i in range(21, 40):
		var c: Vector2 = _forty[i]["c"]
		var l := c.length() / _pot.S
		if l > 0.62 and l < 0.88:
			var off := absf(angle_difference(c.angle(), PI))
			if off < best:
				best = off
				_gone = i
	k.push(base)
	for i in 20:      # what is done
		_sherd(k, _pot, _forty[i], BOWL_T, "m.res_cel", "m.res_cel", "m.res_bisc", "m.res_cel")
		_seam(k, _pot, _forty[i], func(w: int) -> bool: return w > i and w < 20, BOWL_T, 0.0055)
	_stand_(k)
	k.pop()
	k.push(along(BOWL_X))
	k.sol_cyl(Vector3.ZERO, 0.95, 0.60)
	k.sol_cyl(Vector3(0, 0.45, 0), 1.26, 0.70)
	k.pop()
	# what hangs: every piece on the line from the nail in the floor to its place, those of the near side nearer, those of the far side farther
	var rows: Array = []
	for i in range(20, 40):
		var c: Vector3 = _pot.p(_forty[i]["c"], 0.0)
		var to := c - eye
		var way := (-1.0 if c.x < 0.0 else 1.0) * (0.26 + 0.98 * _h(i * 3.7)) * (0.30 + 0.70 * minf(1.0, absf(c.x) / 0.55))
		var f := 1.0 + way / to.length()
		var fr := Transform3D(Basis.from_scale(Vector3.ONE * f), eye * (1.0 - f))
		var top := fr * c
		top.y = WIRE_Y - BOWL_Y
		rows.append({"i": i, "fr": fr, "top": top, "ph": _h(i * 9.1) * TAU, "a": 0.0})
	var swing: Array = []
	for q: Dictionary in rows:
		var i: int = q["i"]
		var top: Vector3 = q["top"]
		var rung := Kit.new()
		_board(rung, "m.res_dark", -0.022, -0.018, -1.29 - top.z, 0.022, 0.018, 1.29 - top.z)
		rung.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.05, -0.02)))
		rung.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.034, 0.0), V(0.034, 0.006), V(0.020, 0.010), V(0.020, 0.030), V(0.034, 0.034), V(0.034, 0.040), V(0.034, 0.040), V(0.0, 0.040)]), 14)
		rung.pop()
		var at := base * Transform3D(Basis.IDENTITY, top)
		var body := Kit.new()
		body.push(Transform3D(Basis.IDENTITY, -top) * (q["fr"] as Transform3D))
		var wire := Kit.new()
		if i != _gone:
			_sherd(body, _pot, _forty[i], BOWL_T, "m.res_cel", "m.res_cel", "m.res_bisc", "m.res_cel")
			var ring := Vector3(0, ((q["fr"] as Transform3D) * _pot.p(_forty[i]["c"], 0.0)).y - top.y + 0.34, 0)
			for h: Vector3 in _hooks(i):
				var e: Vector3 = body.xf * h
				wire.tube("m.iron", PackedVector3Array([e, ring]), 0.0022, 4)
				wire.ball("m.brassl", e, 0.010, 7)
			wire.ball("m.brassl", ring, 0.009, 7)
			wire.tube("m.iron", PackedVector3Array([ring, Vector3(0, -0.05, 0)]), 0.0028, 4)
			if i == 20:      # (this year's has a slip on it)
				wire.quad("c.maro", ring + Vector3(-0.022, -0.02, 0.0), ring + Vector3(0.022, -0.02, 0.0), ring + Vector3(0.022, 0.10, 0.0), ring + Vector3(-0.022, 0.10, 0.0), Vector3.BACK)
			var pts := PackedVector3Array()
			for u: Vector2 in _forty[i]["line"]:
				pts.append(base * ((q["fr"] as Transform3D) * _pot.p(u, 0.0)))
				pts.append(base * ((q["fr"] as Transform3D) * _pot.p(u, -BOWL_T)))
			if i != 20:
				k.sol_hull(pts)
		else:      # the last wire: a hook, and nothing on it
			var y := ((q["fr"] as Transform3D) * _pot.p(_forty[i]["c"], 0.0)).y - top.y + 0.16
			wire.tube("m.iron", PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0, y, 0)]), 0.0028, 4)
			wire.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, y, 0), Vector3(0, y - 0.05, 0), Vector3(0.020, y - 0.075, 0), Vector3(0.040, y - 0.05, 0), Vector3(0.036, y - 0.03, 0)]), 0.012, 3), 0.0030, 6, true)
		body.pop()
		var n0: Node3D = z.mover("Rung%d" % i, rung, at)
		var n1: Node3D = z.mover("Wire%d" % i, wire, at)
		q["at"] = at
		q["n"] = [n0, n1]
		if i != _gone:
			var n2: Node3D = z.mover("Sherd%d" % i, body, at)
			(q["n"] as Array).append(n2)
		swing.append(q)
	k.push(base)
	_overhead(k)
	k.pop()
	_set_one(z, base, eye, swing[0])
	z.tick(func(dt: float) -> void:      # (nothing hangs quite still, least of all when somebody goes by)
		var me: Vector3 = base.affine_inverse() * (z.transform.affine_inverse() * (host.call("eye_feet") as Vector3))
		if absf(me.x) > 16.0 or absf(me.z) > 14.0:
			return
		var now := Time.get_ticks_msec() * 0.001
		for q: Dictionary in swing:
			if q.has("done"):
				continue
			var t: Vector3 = q["top"]
			var near := V(me.x - t.x, me.z - t.z).length()
			q["a"] = maxf(float(q["a"]) * exp(-dt * 0.22), (1.0 - near / 1.5) * 1.5 if near < 1.5 else 0.0)
			var am := deg_to_rad(0.10 + float(q["a"]))
			var w := now * 1.62 + float(q["ph"])
			var tr: Transform3D = (q["at"] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, am * sin(w)) * Basis(Vector3.BACK, am * 0.7 * sin(w * 0.93 + 1.3)) * Basis(Vector3.UP, am * 1.6 * sin(w * 0.41)), Vector3.ZERO)
			for j in range(1, (q["n"] as Array).size()):
				((q["n"] as Array)[j] as Node3D).transform = tr)


## where a piece is held: its highest point, and the highest one a good way off
static func _hooks(i: int) -> Array:
	var line: PackedVector2Array = _forty[i]["line"]
	var a := 0
	for j in line.size():
		if _pot.p(line[j], 0.0).y > _pot.p(line[a], 0.0).y:
			a = j
	var pa := _pot.p(line[a], -0.5 * BOWL_T)
	var b := -1
	for j in line.size():
		var q := _pot.p(line[j], 0.0)
		if q.distance_to(pa) > 0.15 and (b < 0 or q.y > _pot.p(line[b], 0.0).y):
			b = j
	return [pa, _pot.p(line[maxi(b, 0)], -0.5 * BOWL_T)]


## this year's: it runs along its line to its place, and somebody has to hold it
static func _set_one(z: Variant, base: Transform3D, eye: Vector3, q: Dictionary) -> void:
	var host: Node = z.host
	var gold := Kit.new()
	_seam(gold, _pot, _forty[20], func(w: int) -> bool: return w >= 0 and w < 20, BOWL_T, 0.0055)
	var seam: Node3D = z.mover("Gold", gold, base)
	seam.visible = false
	var n: Array = q["n"]
	var f0 := (q["fr"] as Transform3D).basis.x.x
	var c := _pot.p(_forty[20]["c"], 0.0)
	var st := {"t": -1.0}
	var go := func(t: float) -> void:      # t 0: as it hangs; 1: home
		var f := lerpf(f0, 1.0, t)
		var fr := Transform3D(Basis.from_scale(Vector3.ONE * f), eye * (1.0 - f))
		var top := fr * c
		var by := Transform3D(Basis.from_scale(Vector3.ONE * (f / f0)), eye * (1.0 - f / f0))
		var at: Transform3D = q["at"]
		(n[2] as Node3D).transform = base * by * base.affine_inverse() * at
		for j in 2:
			(n[j] as Node3D).transform = Transform3D(at.basis, base * Vector3(top.x, WIRE_Y - BOWL_Y, top.z))
	var home := func() -> void:
		q["done"] = true
		go.call(1.0)
		seam.visible = true
		(n[1] as Node3D).visible = false
	if bool(host.call("has", "res.sherd")):
		home.call()
		return
	var u: Dictionary = {}
	var hold: Vector3 = base * ((q["fr"] as Transform3D) * c)
	u = z.use(hold, "Set the sherd", func(_c: Variant = null) -> bool:
		if float(st["t"]) >= 0.0 or q.has("done"):
			return false
		st["t"] = 0.0
		q["done"] = true
		host.call("sound", "rope", z.transform * hold, 0.5)
		return true, {"id": "sherd", "name": "This year's sherd", "sub": "It has a red slip on its wire", "reach": 2.0, "shapes": [n[2]]})
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0 or float(st["t"]) > 9.0:
			return
		var t := minf(1.0, float(st["t"]) + dt / 3.4)
		st["t"] = t
		go.call(t * t * (3.0 - 2.0 * t))
		if t < 1.0:
			return
		st["t"] = 10.0
		u["off"] = true
		host.call("sound", "clack", z.transform * (base * c), 0.45)
		host.call("set_flag", "res.sherd")
		host.call("pass_time", 1.0, "The twenty-first", "The gold takes an hour to hold, and until then somebody has to.\n\nNineteen to go.", func() -> void: home.call()))


## the two long beams over it, on which the rungs run, and the rungs of those that are done
static func _overhead(k: Kit) -> void:
	var y := WIRE_Y - BOWL_Y
	for s: float in [-1.0, 1.0]:
		_board(k, "m.res_wood", -2.90, y - 0.08, s * 1.25 - 0.05, 2.90, y + 0.08, s * 1.25 + 0.05)
		for e: float in [-1.0, 1.0]:
			k.bx("m.iron", e * 2.90 - 0.07, y - 0.10, s * 1.25 - 0.07, e * 2.90 + 0.07, y + 0.10, s * 1.25 + 0.07, 0.006)
			k.tube("m.iron", PackedVector3Array([Vector3(e * 2.98, y - 0.02, s * 1.25), Vector3(e * 2.98, y + 1.75, s * 1.25)]), 0.010, 6)      # (up into the brick)
	for i in 20:
		var x := lerpf(-2.72, 2.72, (i + 0.5 + 0.3 * sin(i * 2.7)) / 20.0)
		_board(k, "m.res_dark", x - 0.022, y - 0.018, -1.29, x + 0.022, y + 0.018, 1.29)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y - 0.05, 0.8 * sin(i * 4.1) - 0.02)))
		k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.034, 0.0), V(0.034, 0.006), V(0.020, 0.010), V(0.020, 0.030), V(0.034, 0.034), V(0.034, 0.040), V(0.034, 0.040), V(0.0, 0.040)]), 14)
		k.pop()


## what it stands in: a ring of iron on six blocks, felt where they touch; and under all of it a bed of raked sand, so that whatever falls falls softly
static func _stand_(k: Kit) -> void:
	var r := BOWL_R * sqrt(0.16)
	k.lathe("m.iron", PackedVector2Array([V(r - 0.02, BOWL_H * 0.16 - 0.075), V(r + 0.035, BOWL_H * 0.16 - 0.075), V(r + 0.035, BOWL_H * 0.16 - 0.075), V(r + 0.035, BOWL_H * 0.16 - 0.035), V(r + 0.035, BOWL_H * 0.16 - 0.035), V(r - 0.02, BOWL_H * 0.16 - 0.035),
		V(r - 0.02, BOWL_H * 0.16 - 0.035), V(r - 0.02, BOWL_H * 0.16 - 0.075)]), 40)
	for j in 6:
		var a := TAU * j / 6.0
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r, BOWL_H * 0.16 - 0.030, sin(a) * r)))
		k.bx("c.felt", -0.022, -0.012, -0.05, 0.026, 0.020, 0.05, 0.006)
		k.pop()
	for j in 6:
		k.push(k.at(Vector3.ZERO, TAU * (j + 0.5) / 6.0))
		k.taper("m.res_dark", R(-0.055, r - 0.075, 0.055, r + 0.105), -BOWL_Y, R(-0.045, r - 0.045, 0.045, r + 0.060), BOWL_H * 0.16 - 0.075, {"bot": true})
		k.pop()
	# the sand
	var y := -BOWL_Y
	var o := PackedVector2Array()
	for j in 72:
		o.append(V(cos(TAU * j / 72.0) * 2.45, sin(TAU * j / 72.0) * 1.46))
	k.flat("m.days", o, y + 0.006)
	for i in 13:
		var f := 1.0 - 0.072 * (i + 0.4)
		var rows: Array = []
		for q: Vector2 in [V(0.024, 0.006), V(0.0, 0.020), V(-0.024, 0.006)]:
			var row := PackedVector3Array()
			for j in 73:
				var a := TAU * j / 72.0
				var d := V(cos(a) * (2.37 * f + 0.25 * (1.0 - f)), sin(a) * (1.39 * f))
				var n := V(cos(a) / 1.7, sin(a)).normalized()
				row.append(Vector3(d.x + n.x * q.x, y + q.y, d.y + n.y * q.x))
			rows.append(row)
		_sheet(k, "m.days", rows, Vector3(0, 9, 0))
	var rim := PackedVector3Array()
	for j in 73:
		rim.append(Vector3(cos(TAU * j / 72.0) * 2.46, y + 0.004, sin(TAU * j / 72.0) * 1.47))
	k.tube("m.brass", rim, 0.010, 5)


## the nail in the floor, and the line that goes from it to the fire
static func _nail(k: Kit) -> void:
	k.push(along(NAIL.x))
	k.lathe("m.brass", PackedVector2Array([V(0.030, 0.0), V(0.030, 0.0), V(0.028, 0.004), V(0.012, 0.0055), V(0.0, 0.0055)]), 16)
	var L := sqrt(1.0 + LINE * LINE)
	var a := (BOWL_X - 3.57 - NAIL.x) * L
	var b := (BOWL_X + 3.57 - NAIL.x) * L
	for q: Array in [[0.10, a], [b, (0.8 - NAIL.x) * L]]:
		k.quad("m.brass", Vector3(q[0], 0.0025, 0.006), Vector3(q[1], 0.0025, 0.006), Vector3(q[1], 0.0025, -0.006), Vector3(q[0], 0.0025, -0.006), Vector3.UP)
	k.pop()


## thirty-one times the one that was never found: they lie against one another like cards, in the order of their years, and the place of the thirty-second is chalked on the felt
static func _copies(k: Kit) -> void:
	k.push(along(BOWL_X) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 4.0)))
	k.put(P.table(k, 3.7, 0.96, {"key": "m.res_wood", "top": "m.res_bench"}), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)))
	k.sol_box(-1.85, 0.0, -0.48, 1.85, 0.76, 0.48)
	k.push(k.at(Vector3(0, 0.76, 0)))
	k.flat("c.dark", R(-1.78, -0.42, 1.78, 0.42), 0.004)
	var lay := Transform3D(Basis.from_scale(Vector3.ONE * BOWL_S), Vector3.ZERO) * _laid(_pot, _forty[_gone], BOWL_T)
	var turn := 0.0      # (which way it is narrowest: that way they follow one another)
	var x1 := 0.0
	var least := 1e9
	for j in 32:
		var a := PI * j / 32.0
		var lo := 1e9
		var hi := -1e9
		for u: Vector2 in _forty[_gone]["line"]:
			var q := Basis(Vector3.UP, a) * (lay * _pot.p(u, 0.0))
			lo = minf(lo, q.x)
			hi = maxf(hi, q.x)
		if hi - lo < least:
			least = hi - lo
			turn = a
			x1 = hi
	var pitch := 0.0915
	var tilt := asin(minf(0.9, BOWL_T * BOWL_S * 1.03 / pitch))
	var x0 := -1.34
	for j in 31:
		var key: String = ["m.res_g0", "m.res_g1", "m.res_g2", "m.res_g3", "m.res_g4"][(j * 3 + j / 7) % 5]
		var nm := "res_copy_" + key.substr(6)
		if not k.has_part(nm):
			var p := k.part(nm, 60.0)
			p.push(Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO) * lay)
			_sherd(p, _pot, _forty[_gone], BOWL_T, key, key, "m.res_bisc", key)
			p.pop()
		k.put(nm, k.at(Vector3(x0 + pitch * j, 0.006, 0.01 * sin(j * 2.3))) * Transform3D(Basis(Vector3.BACK, -tilt), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(-x1, 0, 0)))
		k.bx("m.parch", x0 + pitch * j - 0.02, 0.0045, 0.335, x0 + pitch * j + 0.045, 0.0057, 0.375, 0.0, "b")
	# what the first one leans on
	var h := least * sin(tilt) * 0.72
	k.push(k.at(Vector3(x0 - BOWL_T * BOWL_S / sin(tilt) - 0.004, 0.004, 0)))
	k.taper("m.res_dark", R(-0.30, -0.16, 0.0, 0.16), 0.0, R(-0.30, -0.16, -h / tan(tilt), 0.16), h, {})
	k.pop()
	var ring := PackedVector3Array()
	for u: Vector2 in _forty[_gone]["line"]:
		var q := Basis(Vector3.UP, turn) * (lay * _pot.p(u, 0.0))
		ring.append(Vector3(1.60 + (q.x - x1) * 0.62, 0.0052, q.z * 0.62))
	ring.append(ring[0])
	k.tube("m.white", ring, 0.0022, 4)
	k.pop()
	k.sol_box(-1.5, 0.76, -0.25, 1.45, 1.05, 0.25)
	k.pop()


# ------------------------------------------------------------------ THE GREAT LENS
static func _great_lens(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var base := along(LENS_X)
	k.push(base * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))      # (its own z is the way one looks through it)
	k.lathe("m.iron", PackedVector2Array([V(0.70, 0.0), V(0.70, 0.0), V(0.70, 0.05), V(0.62, 0.09), V(0.62, 0.09), V(0.62, 0.13), V(0.62, 0.13), V(0.0, 0.13)]), 40)
	for j in 24:      # (the table it turns on has teeth)
		k.push(k.at(Vector3.ZERO, TAU * j / 24.0))
		k.bx("m.brass", -0.030, 0.095, 0.615, 0.030, 0.125, 0.660, 0.006, "n")
		k.pop()
	for s: float in [-1.0, 1.0]:
		var pl := PackedVector2Array()
		for j in 13:
			var t := j / 12.0
			pl.append(V(0.10 + 0.20 * pow(absf(t - 0.55) * 1.8, 2.0), 0.13 + (LENS_Y - 0.02 - 0.13) * t))
		for j in range(12, -1, -1):
			pl.append(V(-pl[j].x, pl[j].y))
		k.push(k.at(Vector3(s * 1.02, 0, 0), PI * 0.5))
		P.slab(k, "m.iron", pl, -0.035, 0.035)
		k.pop()
		k.push(k.at(Vector3(s * 0.94, LENS_Y, 0)) * Transform3D(Basis(Vector3.BACK, -PI * 0.5 * s), Vector3.ZERO))
		k.lathe("m.brass", PackedVector2Array([V(0.0, -0.02), V(0.075, -0.02), V(0.075, -0.02), V(0.075, 0.03), V(0.045, 0.045), V(0.045, 0.16), V(0.045, 0.16), V(0.0, 0.17)]), 18)
		k.pop()
		_board(k, "m.res_wood", minf(s * 0.50, s * 1.30), 0.0, -0.09, maxf(s * 0.50, s * 1.30), 0.12, 0.09)
	# the ring that does not turn
	k.push(k.at(Vector3(0, LENS_Y, 0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.iron", PackedVector2Array([V(0.865, -0.075), V(0.945, -0.075), V(0.945, -0.075), V(0.945, 0.075), V(0.945, 0.075), V(0.865, 0.075), V(0.865, 0.075), V(0.865, -0.075)]), 64)
	k.pop()
	k.sol_box(-1.30, 0.0, -0.14, 1.30, 2.68, 0.14)
	k.sol_cyl(Vector3.ZERO, 0.70, 0.13)
	k.pop()
	# what turns: the glass in its own ring, and eight handles, one of them bound with red
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	var cap := PackedVector2Array()
	for j in 13:
		var r := 0.75 * j / 12.0
		cap.append(V(r, -0.085 * (1.0 - r * r / 0.5625) - 0.012))
	for j in range(12, -1, -1):
		var r := 0.75 * j / 12.0
		cap.append(V(r, 0.085 * (1.0 - r * r / 0.5625) + 0.012))
	q.lathe("g.res_lens", cap, 72)
	q.lathe("m.brass", PackedVector2Array([V(0.74, -0.055), V(0.86, -0.055), V(0.86, -0.055), V(0.86, 0.055), V(0.86, 0.055), V(0.74, 0.055), V(0.74, 0.055), V(0.76, 0.0), V(0.74, -0.055)]), 72)
	q.pop()
	for j in 8:
		q.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
		for e: float in [-1.0, 1.0]:
			q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * e), Vector3(0, 0.80, e * 0.055)))
			q.lathe("m.brass", PackedVector2Array([V(0.022, 0.0), V(0.014, 0.02), V(0.012, 0.055), V(0.020, 0.075), V(0.018, 0.100), V(0.0, 0.106)]), 10)
			if j == 0:
				q.lathe("c.maro", PackedVector2Array([V(0.0145, 0.022), V(0.0165, 0.026), V(0.0165, 0.050), V(0.0145, 0.054)]), 10)
			q.pop()
		q.pop()
	var home := base * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, LENS_Y, 0))
	var glass: Node3D = z.mover("Lens", q, home)
	var st := {"a": 0.0, "to": 0.0}
	z.use(base * Vector3(-0.25, 1.45, 0.98), "Turn the lens a quarter", func(_c: Variant = null) -> bool:
		if absf(float(st["to"]) - float(st["a"])) > 0.02:
			return false
		st["to"] = float(st["to"]) + PI * 0.5
		host.call("sound", "wheel", z.transform * home.origin, 0.7)
		return true, {"id": "turn", "name": "The great lens", "sub": "After every hundred strokes, a quarter", "reach": 2.2, "wide": 0.9, "toward": base * Vector3(0, LENS_Y, 0.5), "shapes": [glass]})
	z.tick(func(dt: float) -> void:
		var a: float = st["a"]
		if a == float(st["to"]):
			return
		a = move_toward(a, float(st["to"]), dt * minf(0.95, 0.08 + 2.2 * minf(float(st["to"]) - a, a - (float(st["to"]) - PI * 0.5) + 0.05)))
		if float(st["to"]) - a < 0.002:
			a = float(st["to"])
			host.call("sound", "tick", z.transform * home.origin, 0.5)
		st["a"] = a
		glass.transform = home * Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
	# beside it: the pitch in its pan, the red that is rubbed in, and the round cap of felt that goes over the glass when the sun comes that way
	k.push(base)
	k.put(_stool(k), k.at(Vector3(-0.55, 0, -1.72)))
	k.sol_cyl(Vector3(-0.55, 0, -1.72), 0.19, 0.45)
	k.push(k.at(Vector3(-0.55, 0.45, -1.72)))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.004), V(0.10, 0.004), V(0.10, 0.004), V(0.125, 0.055), V(0.125, 0.055), V(0.115, 0.055), V(0.095, 0.016), V(0.0, 0.016)]), 22)
	k.lathe("c.maro", PackedVector2Array([V(0.108, 0.036), V(0.0, 0.040)]), 18)
	k.pop()
	k.push(k.at(Vector3(0.30, 0.90, 2.02)) * Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, -0.20), Vector3.ZERO))
	k.lathe_z("c.grey", Vector3(0, 0.0, 0.0), 0.88, 0.07, 48, true)
	k.lathe_z("c.dark", Vector3(0, 0.0, 0.071), 0.82, 0.006, 48)
	k.bx("m.res_dark", -0.03, -0.86, 0.078, 0.03, 0.86, 0.10, 0.006, "n")
	k.pop()
	k.sol_box(-0.54, 0.0, 1.64, 1.14, 1.78, 2.44)
	k.pop()


# ------------------------------------------------------------------ THE BENCHES. On every one of them is a job, half done
static func _bench(k: Kit) -> String:
	if not k.has_part("res_bench"):
		var p := k.part("res_bench", 0.0)
		for j in 4:
			_board(p, "m.res_bench", -2.20, 0.700 - 0.002 * (j % 2), -0.475 + 0.2375 * j + 0.0015, 2.20, 0.760, -0.475 + 0.2375 * (j + 1) - 0.0015)
		for s: float in [-1.0, 1.0]:
			_board(p, "m.res_dark", s * 2.205 - 0.022, 0.685, -0.478, s * 2.205 + 0.022, 0.764, 0.478)
			for e: float in [-1.0, 1.0]:
				_board(p, "m.res_wood", s * 1.95 - 0.045, 0.0, e * 0.38 - 0.045, s * 1.95 + 0.045, 0.70, e * 0.38 + 0.045, "tb")
			_board(p, "m.res_wood", s * 1.95 - 0.03, 0.11, -0.34, s * 1.95 + 0.03, 0.19, 0.34)
			_board(p, "m.res_wood", s * 1.95 - 0.03, 0.60, -0.40, s * 1.95 + 0.03, 0.70, 0.40, "t")
		_board(p, "m.res_wood", -1.92, 0.12, -0.03, 1.92, 0.18, 0.03)
		_board(p, "m.res_wood", -1.92, 0.60, 0.36, 1.92, 0.70, 0.40, "t")
		_board(p, "m.res_wood", -1.92, 0.60, -0.40, -1.10, 0.70, -0.36, "t")
		for j in 3:      # three drawers on the side where one sits
			var x := -1.05 + 1.0 * j
			_board(p, "m.res_wood", x + 0.01, 0.575, -0.45, x + 0.97, 0.695, -0.40, "s")
			p.ball("m.brassl", Vector3(x + 0.49, 0.635, -0.462), 0.014, 8)
	return "res_bench"


## where the benches stand: the middle, and which way whoever works there is turned (their backs are to the wall)
static func _set_bench(k: Kit, x: float, north: bool) -> void:
	var at := Transform3D(Basis(Vector3.UP, 0.0 if north else PI), Vector3(x, 0, BENCH_N if north else BENCH_S))
	k.put(_bench(k), at)
	k.push(at)
	k.sol_box(-2.23, 0.55, -0.48, 2.23, 0.765, 0.48)
	k.sol_box(-2.23, 0.0, -0.40, 2.23, 0.55, 0.42)
	k.pop()


## a tool, hung on a wall by its upper end (part; it hangs down from the origin and looks to +z)
static func _tool(k: Kit, w: int) -> String:
	var nm := "res_tool_%d" % w
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 16.0)
	var hd := "m.res_dark"
	var st := "m.iron"
	match w:
		0, 1, 2:      # a chisel, and two that are nearly the same
			var L := 0.13 + 0.03 * w
			p.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 0, 0.016)))
			p.lathe(hd, PackedVector2Array([V(0.0, 0.0), V(0.013, 0.004), V(0.015, 0.05), V(0.011, 0.105), V(0.008, 0.115)]), 8)
			p.pop()
			p.bx(st, -0.006 - 0.003 * w, -0.115 - L, 0.012, 0.006 + 0.003 * w, -0.112, 0.018)
		3:      # a hammer
			_board(p, hd, -0.010, -0.30, 0.008, 0.010, 0.0, 0.026)
			p.bx(st, -0.055, -0.028, 0.004, 0.045, 0.002, 0.030, 0.005)
		4:      # pliers
			for s: float in [-1.0, 1.0]:
				p.tube(st, PackedVector3Array([Vector3(s * 0.020, 0.0, 0.012), Vector3(s * 0.026, -0.08, 0.012), Vector3(0, -0.13, 0.012), Vector3(-s * 0.010, -0.19, 0.012)]), 0.0055, 5, true)
		5:      # a saw
			P.slab(p, st, PackedVector2Array([V(-0.05, -0.12), V(0.05, -0.12), V(0.02, -0.46), V(-0.045, -0.46)]), 0.008, 0.011)
			P.slab(p, hd, PackedVector2Array([V(-0.055, -0.13), V(0.055, -0.13), V(0.045, 0.0), V(0.012, 0.012), V(0.012, -0.08), V(-0.022, -0.08), V(-0.022, 0.008), V(-0.055, -0.01)]), 0.0, 0.022)
		6:      # dividers
			for s: float in [-1.0, 1.0]:
				p.tube("m.brassl", PackedVector3Array([Vector3(0, 0, 0.012), Vector3(s * 0.022, -0.09, 0.012), Vector3(s * 0.048, -0.24, 0.012)]), PackedFloat32Array([0.007, 0.005, 0.0015]), 5, true)
			p.ball("m.brassl", Vector3(0, 0.004, 0.012), 0.011, 8)
		7:      # a square
			_board(p, hd, -0.012, -0.17, 0.004, 0.012, 0.0, 0.022)
			p.bx("m.brassl", 0.010, -0.028, 0.010, 0.19, -0.002, 0.014)
		8:      # a file
			p.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 0, 0.014)))
			p.lathe(hd, PackedVector2Array([V(0.0, 0.0), V(0.012, 0.004), V(0.014, 0.06), V(0.007, 0.095)]), 8)
			p.pop()
			p.bx(st, -0.009, -0.30, 0.010, 0.009, -0.092, 0.017)
		9:      # a loop of wire
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.085, 0.014)))
			for j in 3:
				var o := PackedVector3Array()
				for i in 25:
					o.append(Vector3(cos(TAU * i / 24.0) * (0.082 - 0.004 * j), 0.004 * j, sin(TAU * i / 24.0) * (0.085 - 0.003 * j)))
				p.tube("m.brassl", o, 0.0016, 4)
			p.pop()
	return nm


static func _tool_board(k: Kit, seed_: int) -> void:      # (looks to +z; 3.6 wide)
	_board(k, "m.res_board", -1.8, 1.16, 0.0, 1.8, 2.46, 0.028, "n")
	_board(k, "m.res_wood", -1.84, 2.44, 0.0, 1.84, 2.50, 0.075, "n")
	_board(k, "m.res_wood", -1.84, 1.10, 0.0, 1.84, 1.16, 0.12, "n")
	var rn := RandomNumberGenerator.new()
	rn.seed = seed_
	for row in 2:
		var x := -1.68
		var y := 2.36 - 0.62 * row
		while x < 1.66:
			var w := rn.randi() % 10
			var many := 1 + rn.randi() % (4 if w < 3 or w == 8 else 1)
			for j in many:
				if x > 1.66:
					break
				if rn.randf() < 0.09:      # (now and then one is in somebody's hand; its shadow is painted on the board)
					var L: float = [0.25, 0.28, 0.31, 0.30, 0.19, 0.46, 0.24, 0.17, 0.30, 0.17][w]
					var W: float = [0.011, 0.013, 0.015, 0.012, 0.022, 0.050, 0.030, 0.012, 0.011, 0.080][w]
					k.bx("m.res_bench", x - W, y - L, 0.028, x + W, y, 0.0292, 0.0, "n")
				else:
					k.put(_tool(k, w), k.at(Vector3(x, y + 0.02 * sin(x * 9.0), 0.030)) * Transform3D(Basis(Vector3.BACK, rn.randf_range(-0.05, 0.05)), Vector3.ZERO))
				k.tube("m.brassl", PackedVector3Array([Vector3(x, y + 0.012 + 0.02 * sin(x * 9.0), 0.027), Vector3(x, y + 0.016 + 0.02 * sin(x * 9.0), 0.062)]), 0.0028, 4)
				x += [0.055, 0.060, 0.065, 0.16, 0.12, 0.17, 0.15, 0.26, 0.065, 0.24][w]
			x += 0.05
	for j in 9:      # and along the ledge what has no place
		var xx := -1.6 + 0.4 * j + rn.randf_range(-0.1, 0.1)
		if rn.randf() < 0.7:
			k.put(_little_jar(k, ["m.pot", "m.res_g2", "m.res_brown"][rn.randi() % 3]), k.at(Vector3(xx, 1.16, 0.062), rn.randf() * 3.0))


static func _little_jar(k: Kit, key: String) -> String:
	var nm := "res_little_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 18.0)
		p.lathe(key, PackedVector2Array([V(0.026, 0.0), V(0.039, 0.030), V(0.038, 0.066), V(0.026, 0.084), V(0.028, 0.092), V(0.020, 0.100), V(0.0, 0.101)]), 11)
	return nm


static func _felt(k: Kit, w: float, d: float, key := "c.grey") -> void:      # (on a bench: y 0 is its top)
	k.bx(key, -w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.0035, d * 0.5, 0.0, "b")


# the pot of the three benches
static func _tea_pot() -> Pot:
	return Pot.new(PackedVector2Array([V(0.0, 0.004), V(0.052, 0.004), V(0.060, 0.000), V(0.066, 0.006), V(0.094, 0.026), V(0.113, 0.054), V(0.119, 0.084), V(0.110, 0.113), V(0.086, 0.136), V(0.056, 0.146), V(0.050, 0.156)]))


static func _spout(k: Kit, key: String) -> void:
	k.tube(key, Kit.bend(PackedVector3Array([Vector3(0.100, 0.060, 0), Vector3(0.150, 0.078, 0), Vector3(0.176, 0.140, 0), Vector3(0.196, 0.152, 0)]), 0.03, 4), 0.0135, 12, true)


static func _handle(k: Kit, key: String) -> void:
	k.tube(key, Kit.bend(PackedVector3Array([Vector3(-0.092, 0.122, 0), Vector3(-0.158, 0.138, 0), Vector3(-0.182, 0.085, 0), Vector3(-0.150, 0.034, 0), Vector3(-0.100, 0.038, 0)]), 0.035, 5), 0.0085, 10)


static func _lid(k: Kit, key: String) -> void:
	k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.052, 0.0), V(0.054, 0.004), V(0.054, 0.004), V(0.046, 0.014), V(0.020, 0.024), V(0.008, 0.027), V(0.008, 0.027), V(0.0075, 0.034), V(0.013, 0.041), V(0.010, 0.049), V(0.0, 0.051)]), 24)


static func _pots(k: Kit) -> void:
	var pot := _tea_pot()
	var cut := _pieces(pot, 17, 5, 0.010, 0.0030)
	var T := 0.0045
	# the third, that has never been broken: on the bench at -9
	k.push(k.at(Vector3(-9.0, 0.76, BENCH_N + 0.10)))
	_felt(k, 0.60, 0.46, "c.dark")
	_turntable(k)
	k.push(k.at(Vector3(0, 0.052, 0), -0.5))
	k.lathe("m.res_cel", pot.q, 40)
	k.lathe("m.res_brown", PackedVector2Array([V(0.046, 0.155), V(0.052, 0.144), V(0.082, 0.134), V(0.106, 0.112)]), 32)
	_spout(k, "m.res_cel")
	_handle(k, "m.res_cel")
	k.push(k.at(Vector3(0, 0.156, 0)))
	_lid(k, "m.res_cel")
	k.pop()
	k.pop()
	k.pop()
	# the second, mended
	k.push(k.at(Vector3(-15.0, 0.76, BENCH_N + 0.10)))
	_felt(k, 0.60, 0.46, "c.dark")
	_turntable(k)
	k.push(k.at(Vector3(0, 0.052, 0), -0.5))
	for i in 17:
		_sherd(k, pot, cut[i], T, "m.res_cel", "m.res_brown", "m.res_bisc", "m.res_cel")
		_seam(k, pot, cut[i], func(w: int) -> bool: return w > i, T, 0.0013)
	_spout(k, "m.res_cel")
	_handle(k, "m.res_cel")
	for q: Vector3 in [Vector3(0.112, 0.062, 0), Vector3(-0.096, 0.120, 0), Vector3(-0.104, 0.040, 0)]:
		k.push(k.at(q) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
		k.lathe("m.res_gold", PackedVector2Array([V(0.0150 if q.x > 0.0 else 0.0098, -0.0014), V(0.0162 if q.x > 0.0 else 0.0110, 0.0), V(0.0150 if q.x > 0.0 else 0.0098, 0.0014)]), 16)
		k.pop()
	k.push(k.at(Vector3(0, 0.156, 0), 0.9))
	_lid(k, "m.res_cel")
	k.tube("m.res_gold", PackedVector3Array([Vector3(-0.05, 0.0105, -0.018), Vector3(-0.028, 0.0225, -0.010), Vector3(-0.010, 0.0262, 0.004), Vector3(0.018, 0.0250, 0.008), Vector3(0.036, 0.0185, 0.022), Vector3(0.043, 0.0095, 0.031)]), 0.0013, 5)
	k.pop()
	k.pop()
	k.pop()
	# the first: seventeen pieces, laid out as they came, the foot in the middle; handle, spout and lid apart
	k.push(k.at(Vector3(-21.0, 0.76, BENCH_N + 0.06)))
	_felt(k, 1.24, 0.72, "c.dark")
	for i in 17:
		var c: Vector2 = cut[i]["c"]
		var p := c * 1.62
		k.push(k.at(Vector3(p.x * 1.10, 0.0045, p.y * 0.82 + 0.01), 0.5 * sin(i * 3.1)) * _laid(pot, cut[i], T))
		_sherd(k, pot, cut[i], T, "m.res_cel", "m.res_brown", "m.res_bisc", "m.res_cel")
		k.pop()
	k.push(k.at(Vector3(0.42, 0.018, 0.14), 0.7) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.15, 0, -0.09)))
	_spout(k, "m.res_cel")
	k.pop()
	k.push(k.at(Vector3(-0.44, 0.0125, 0.12), -0.4) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.14, 0, -0.08)))
	_handle(k, "m.res_cel")
	k.pop()
	k.push(k.at(Vector3(0.43, 0.004, -0.20)))
	_lid(k, "m.res_cel")
	k.pop()
	k.put(P.jar(k, 0.028, 0.055, "m.res_bisc", true), k.at(Vector3(-0.50, 0.0035, -0.24)))
	k.tube("m.res_dark", PackedVector3Array([Vector3(-0.42, 0.007, -0.28), Vector3(-0.27, 0.007, -0.25)]), PackedFloat32Array([0.0035, 0.0012]), 6, true)
	k.pop()


static func _turntable(k: Kit) -> void:
	k.lathe("m.res_dark", PackedVector2Array([V(0.0, 0.0035), V(0.07, 0.0035), V(0.07, 0.0035), V(0.05, 0.018), V(0.028, 0.026), V(0.028, 0.036), V(0.13, 0.040), V(0.13, 0.040), V(0.13, 0.051), V(0.13, 0.051), V(0.0, 0.051)]), 32)


## a clock, taken apart: every wheel it has, in the order in which they came out, wound up like a snail; the frame beside them
static func _train(k: Kit) -> void:
	k.push(k.at(Vector3(-27.0, 0.76, BENCH_N + 0.02)))
	_felt(k, 1.70, 0.84)
	var a := 0.6
	var r := 0.036
	for j in 46:
		var gr := 0.0050 + 0.052 * pow(j / 45.0, 1.35)
		a += (gr + 0.010) / r * 1.02
		r += (gr * 2.0 + 0.010) * (gr + 0.010) / (TAU * r) * 0.92
		if j == 38:      # (its place is empty: it is at the lathe, being cut again)
			k.lathe_at("m.parch", V(cos(a) * r * 1.35 - 0.12, sin(a) * r * 0.86), PackedVector2Array([V(gr, 0.0042), V(0.0, 0.0042)]), 18)
			continue
		k.push(k.at(Vector3(cos(a) * r * 1.35 - 0.12, 0.0036 + gr * 0.06, sin(a) * r * 0.86), a * 3.0) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.put(_gear_part(k, snappedf(gr, 0.004), 12 + 4 * int(gr * 220.0)), k.at(Vector3.ZERO))
		k.pop()
	for s: float in [0.0, 1.0]:      # the frame: two plates on four pillars, one of them off
		k.bx("m.brass", 0.56, 0.0036 + 0.09 * s, -0.30, 0.80, 0.0076 + 0.09 * s, 0.02, 0.0015)
	for q: Array in [[0.575, -0.285], [0.785, -0.285], [0.575, 0.005], [0.785, 0.005]]:
		k.lathe_at("m.brass", V(q[0], q[1]), PackedVector2Array([V(0.006, 0.0076), V(0.004, 0.014), V(0.006, 0.05), V(0.004, 0.088), V(0.006, 0.0936)]), 8)
	k.push(k.at(Vector3(0.66, 0.0036, 0.24), 0.3))
	k.lathe("m.white", PackedVector2Array([V(0.105, 0.0), V(0.105, 0.0), V(0.105, 0.003), V(0.0, 0.006)]), 40)
	for j in 12:
		k.push(k.at(Vector3.ZERO, TAU * j / 12.0))
		k.bx("m.black", -0.0022, 0.0034, -0.094, 0.0022, 0.0046, -0.076, 0.0, "b")
		k.pop()
	k.pop()
	k.tube("m.iron", PackedVector3Array([Vector3(-0.78, 0.006, 0.34), Vector3(-0.62, 0.006, 0.31)]), 0.003, 5, true)
	k.pop()


## the sky, as far as it has been put together again: a pillar, five arms on it one over the other, and beside it what is still to come
static func _orrery(k: Kit) -> void:
	k.push(k.at(Vector3(-3.0, 0.76, BENCH_N + 0.02)))
	_felt(k, 1.9, 0.80, "c.dark")
	k.push(k.at(Vector3(-0.42, 0.0035, 0.0)))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.15, 0.0), V(0.15, 0.0), V(0.155, 0.012), V(0.13, 0.022), V(0.045, 0.034), V(0.018, 0.060), V(0.018, 0.17), V(0.026, 0.18), V(0.026, 0.18), V(0.014, 0.19), V(0.014, 0.44), V(0.014, 0.44), V(0.0, 0.445)]), 28)
	for j in 5:      # the wheels that drive it, and the arms
		var y := 0.195 + 0.026 * j
		k.push(k.at(Vector3(0, y, 0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.put(_gear_part(k, 0.10 - 0.012 * j, 48 - 4 * j), k.at(Vector3.ZERO))
		k.pop()
		var a := 0.9 + 1.7 * j
		var L := 0.15 + 0.055 * j
		var e := Vector3(cos(a) * L, 0, sin(a) * L)
		k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, y + 0.010, 0), e + Vector3(0, y + 0.010, 0), e + Vector3(0, 0.40, 0)]), 0.03, 4), 0.0032, 6, true)
		k.ball(["m.res_cel", "m.white", "m.res_brown", "m.brz2", "m.res_g3"][j], e + Vector3(0, 0.40 + [0.012, 0.018, 0.015, 0.024, 0.014][j], 0), [0.012, 0.018, 0.015, 0.024, 0.014][j], 14)
	k.ball("m.gilt", Vector3(0, 0.475, 0), 0.034, 20)
	k.pop()
	# the giant and its rings, lying in a ring of felt; three more arms; the moons in a dish
	k.push(k.at(Vector3(0.42, 0.0035, 0.05)))
	k.lathe("c.grey", PackedVector2Array([V(0.075, 0.0), V(0.095, 0.004), V(0.095, 0.030), V(0.075, 0.034), V(0.060, 0.020)]), 24)
	k.ball("m.kund", Vector3(0, 0.105, 0), 0.098, 28)
	k.pop()
	for j in 3:
		k.push(k.at(Vector3(0.78, 0.0045 + 0.004 * j, 0.02 + 0.02 * j), 0.4 * j) * Transform3D(Basis(Vector3.BACK, 0.02 * j), Vector3.ZERO))
		k.lathe(["m.brass", "m.brz2", "m.brass"][j], PackedVector2Array([V(0.135 - 0.028 * j, 0.0), V(0.156 - 0.028 * j, 0.0), V(0.156 - 0.028 * j, 0.0), V(0.156 - 0.028 * j, 0.0022), V(0.156 - 0.028 * j, 0.0022), V(0.135 - 0.028 * j, 0.0022), V(0.135 - 0.028 * j, 0.0022), V(0.135 - 0.028 * j, 0.0)]), 44)
		k.pop()
	for j in 3:
		k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0.05 + 0.05 * j, 0.007, -0.30), Vector3(0.09 + 0.05 * j, 0.007, 0.0), Vector3(0.15 + 0.05 * j, 0.007, 0.02)]), 0.03, 3), 0.0032, 6, true)
	k.lathe_at("m.res_dark", V(0.40, -0.26), PackedVector2Array([V(0.0, 0.004), V(0.06, 0.004), V(0.075, 0.022), V(0.071, 0.022), V(0.056, 0.009), V(0.0, 0.009)]), 20)
	for j in 11:
		var a := j * 2.4
		k.ball(["m.white", "m.res_bisc", "m.iron"][j % 3], Vector3(0.40 + cos(a) * 0.012 * sqrt(j), 0.0145, -0.26 + sin(a) * 0.012 * sqrt(j)), 0.0052, 8)
	k.pop()


## a lute, its belly off and glued on again; a prayer wheel, opened, and what was in it
static func _lute(k: Kit) -> void:
	k.push(k.at(Vector3(-27.0, 0.76, BENCH_S - 0.02), PI) * Transform3D(Basis(Vector3.UP, 0.10), Vector3.ZERO))
	_felt(k, 1.5, 0.66)
	for s: float in [-0.42, -0.06]:      # two cradles
		_board(k, "m.res_dark", s - 0.02, 0.0035, -0.16, s + 0.02, 0.05, 0.16)
	var rows: Array = []
	var top := PackedVector3Array()
	var low := PackedVector3Array()
	for j in 25:      # the belly: a pear, seen from over it; the back: its ribs
		var t := j / 24.0
		var x := -0.62 + 0.72 * t
		var w := 0.175 * sqrt(maxf(0.0, sin(PI * pow(t, 0.62)))) * (1.0 - 0.45 * smoothstep(0.45, 1.0, t)) + 0.024 * smoothstep(0.75, 1.0, t)
		top.append(Vector3(x, 0.172, -w))
		low.append(Vector3(x, 0.172, w))
		var row := PackedVector3Array()
		for c in 11:
			var a := PI * c / 10.0
			row.append(Vector3(x, 0.172 - sin(a) * w * 0.78, -cos(a) * w))
		rows.append(row)
	k.sheet("m.pale", [top, low], false, 1.0, true)
	_sheet(k, "m.maho", rows, Vector3(-0.3, -3, 0), true)
	k.lathe_at("m.black", V(-0.24, 0.0), PackedVector2Array([V(0.042, 0.1726), V(0.0, 0.1726)]), 24)
	k.lathe_at("m.res_dark", V(-0.24, 0.0), PackedVector2Array([V(0.043, 0.1735), V(0.050, 0.1735)]), 24)
	_board(k, "m.res_dark", 0.06, 0.150, -0.027, 0.62, 0.180, 0.027)
	_board(k, "m.black", 0.02, 0.180, -0.025, 0.62, 0.186, 0.025)
	for j in 9:
		k.bx("m.brassl", 0.08 + 0.054 * j, 0.186, -0.025, 0.083 + 0.054 * j, 0.1885, 0.025)
	k.push(k.at(Vector3(0.62, 0.17, 0)) * Transform3D(Basis(Vector3.BACK, -0.9), Vector3.ZERO))
	_board(k, "m.res_dark", 0.0, -0.014, -0.030, 0.17, 0.010, 0.030)
	for j in 6:
		k.tube("m.pale", PackedVector3Array([Vector3(0.03 + 0.024 * j, -0.002, 0.030 * (1 if j % 2 else -1)), Vector3(0.03 + 0.024 * j, -0.002, 0.070 * (1 if j % 2 else -1))]), 0.005, 6, true)
	k.pop()
	for q: Array in [[-0.50, 0.12], [-0.44, -0.14], [-0.30, 0.15], [-0.22, -0.15], [-0.08, 0.10], [-0.04, -0.09]]:      # six clamps
		var s := signf(float(q[1]))
		k.bx("m.res_wood", float(q[0]) - 0.012, 0.06, float(q[1]) + s * 0.016 - 0.010, float(q[0]) + 0.012, 0.25, float(q[1]) + s * 0.016 + 0.010, 0.003)
		k.bx("m.res_wood", float(q[0]) - 0.012, 0.225, minf(float(q[1]) - s * 0.05, float(q[1]) + s * 0.026), float(q[0]) + 0.012, 0.245, maxf(float(q[1]) - s * 0.05, float(q[1]) + s * 0.026), 0.003)
		k.tube("m.res_dark", PackedVector3Array([Vector3(q[0], 0.176, float(q[1]) - s * 0.03), Vector3(q[0], 0.285, float(q[1]) - s * 0.03)]), 0.006, 6, true)
	k.pop()


static func _open_wheel(k: Kit) -> void:
	k.push(k.at(Vector3(-21.0, 0.76, BENCH_S), PI))
	_felt(k, 1.9, 0.78)
	for s: float in [-0.62, -0.18]:
		_board(k, "m.res_dark", s - 0.02, 0.0035, -0.17, s + 0.02, 0.09, 0.17)
	k.push(k.at(Vector3(-0.40, 0.235, 0.0)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
	k.lathe("m.wheel", PackedVector2Array([V(0.150, -0.24), V(0.150, 0.24)]), 40, 0.6, TAU - 0.5)
	k.lathe("m.brass", PackedVector2Array([V(0.148, -0.24), V(0.148, 0.24)]), 40, 0.6, TAU - 0.5, true)
	for s: float in [-1.0, 1.0]:
		k.lathe("m.brass", PackedVector2Array([V(0.146, s * 0.24 - 0.012), V(0.158, s * 0.24 - 0.012), V(0.158, s * 0.24 - 0.012), V(0.158, s * 0.24 + 0.012), V(0.158, s * 0.24 + 0.012), V(0.146, s * 0.24 + 0.012)]), 40)
	k.lathe("m.res_dark", PackedVector2Array([V(0.0, -0.30), V(0.012, -0.30), V(0.012, -0.30), V(0.012, 0.30), V(0.012, 0.30), V(0.0, 0.30)]), 10)
	k.lathe("m.parch", PackedVector2Array([V(0.012, -0.21), V(0.085, -0.21), V(0.085, -0.21), V(0.085, 0.21), V(0.085, 0.21), V(0.012, 0.21)]), 28)
	k.pop()
	# the strip comes out of it, and runs along the bench, over the edge and into a basket: eleven hundred times the same line
	var pts: Array = [[-0.31, 0.235], [-0.28, 0.30], [-0.21, 0.31], [-0.14, 0.20], [-0.08, 0.06], [0.0, 0.012], [0.20, 0.006], [0.50, 0.006], [0.74, 0.007], [0.90, 0.012], [0.955, -0.02], [0.965, -0.12], [0.97, -0.34], [0.99, -0.50]]
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for q: Array in pts:
		a.append(Vector3(q[0], q[1], -0.20))
		b.append(Vector3(q[0], q[1], 0.20))
	k.sheet("m.parch", [a, b], false, 1.0, true)
	for j in 11:      # (the line, as far as one reads it from where one sits: strokes, no letters)
		var x := 0.10
		var zz := -0.165 + 0.033 * j
		while x < 0.84:
			var w := 0.012 + 0.030 * _h(x * 31.0)
			k.quad("m.black", Vector3(x, 0.0095, zz + 0.012), Vector3(x + w, 0.0095, zz + 0.012), Vector3(x + w, 0.0095, zz), Vector3(x, 0.0095, zz), Vector3.UP)
			x += w + 0.011
	k.put(P.basket(k, 0.24, 0.34, "m.reed"), k.at(Vector3(1.02 + 0.22, -0.76, 0.0)))
	k.pop()


## two small lathes, each with its treadle; and where lenses are made: laps like shallow bowls, and twelve that are done
static func _small(k: Kit) -> void:
	for dx: float in [-1.05, 1.05]:
		k.push(k.at(Vector3(-9.0 + dx, 0.76, BENCH_S), PI))
		k.bx("m.iron", -0.42, 0.0, -0.05, 0.42, 0.05, 0.05, 0.006, "b")
		for q: Array in [[-0.34, 0.10], [0.30, 0.05]]:
			k.bx("m.iron", float(q[0]) - float(q[1]), 0.05, -0.05, float(q[0]) + float(q[1]), 0.17, 0.05, 0.012, "b")
		k.push(k.at(Vector3(0, 0.15, 0)) * Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
		k.lathe("m.brass", PackedVector2Array([V(0.0, -0.50), V(0.07, -0.50), V(0.07, -0.50), V(0.055, -0.485), V(0.07, -0.47), V(0.07, -0.47), V(0.014, -0.465), V(0.014, -0.24), V(0.036, -0.235), V(0.036, -0.235), V(0.036, -0.18), V(0.036, -0.18), V(0.010, -0.175)]), 20)
		k.lathe("m.pale" if dx < 0.0 else "m.brass", PackedVector2Array([V(0.010, -0.18), V(0.028, -0.16), V(0.028, -0.08), V(0.012, -0.05), V(0.024, 0.0), V(0.030, 0.06), V(0.012, 0.11), V(0.012, 0.19)]), 14)
		k.lathe("m.iron", PackedVector2Array([V(0.004, 0.18), V(0.014, 0.21), V(0.014, 0.42), V(0.014, 0.42), V(0.0, 0.42)]), 12)
		k.pop()
		k.bx("m.iron", -0.10, 0.05, -0.16, 0.06, 0.12, -0.10, 0.006, "b")
		for j in 9:      # (what has come off it)
			k.tube("m.pale" if dx < 0.0 else "m.brassl", PackedVector3Array([Vector3(-0.05 + 0.04 * sin(j * 5.0), 0.004, 0.10 + 0.02 * j), Vector3(-0.03 + 0.05 * sin(j * 5.0 + 1.0), 0.013, 0.12 + 0.02 * j), Vector3(0.0 + 0.05 * sin(j * 5.0 + 2.0), 0.004, 0.12 + 0.02 * j)]), 0.0014, 3)
		k.pop()
		k.push(k.at(Vector3(-9.0 + dx, 0.0, BENCH_S), PI))      # the wheel under it, its cord, the board one treads
		k.push(k.at(Vector3(0.45, 0.30, 0)) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
		k.put(_gear_part(k, 0.24, 6), k.at(Vector3.ZERO))
		k.pop()
		k.pop()
	k.push(k.at(Vector3(-3.0, 0.76, BENCH_S), PI))
	for q: Array in [[-0.95, 0.16, 0.05], [-0.42, 0.13, 0.07], [0.02, 0.10, 0.06]]:
		k.push(k.at(Vector3(q[0], 0, 0.05)))
		k.lathe("m.iron", PackedVector2Array([V(0.05, 0.0), V(0.05, 0.03), V(q[1], 0.05), V(q[1], 0.05), V(q[1], 0.07), V(float(q[1]) * 0.6, 0.07 - float(q[2]) * 0.45), V(0.0, 0.07 - float(q[2]) * 0.65)]), 28)
		k.lathe("m.res_brown", PackedVector2Array([V(float(q[1]) * 0.72, 0.058 - float(q[2]) * 0.30), V(float(q[1]) * 0.4, 0.074 - float(q[2]) * 0.55), V(0.0, 0.0745 - float(q[2]) * 0.62)]), 22)
		k.pop()
	k.bx("m.res_dark", 0.32, 0.0, -0.24, 1.06, 0.018, 0.24, 0.004, "b")      # the tray: three rows of four, on felt
	k.flat("c.grey", PackedVector2Array([V(0.34, -0.22), V(1.04, -0.22), V(1.04, 0.22), V(0.34, 0.22)]), 0.0185)
	for j in 12:
		k.put(_disc_lens(k), k.at(Vector3(0.43 + 0.173 * (j % 4), 0.0185, -0.145 + 0.145 * (j / 4))) * Transform3D(Basis.from_scale(Vector3.ONE * [1.0, 0.8, 0.62][j / 4]), Vector3.ZERO))
	k.pop()


static func _disc_lens(k: Kit) -> String:
	if not k.has_part("res_lens"):
		var p := k.part("res_lens", 10.0)
		var prof := PackedVector2Array()
		for j in range(4, -1, -1):
			prof.append(V(0.062 * j / 4.0, 0.028 - 0.012 * (j / 4.0) * (j / 4.0)))
		p.lathe("glass", prof, 22)
		p.lathe("m.brassl", PackedVector2Array([V(0.066, 0.002), V(0.066, 0.019), V(0.066, 0.019), V(0.061, 0.019)]), 22)
	return "res_lens"


# ------------------------------------------------------------------ ... AND WHAT LIES ABOUT ON THEM (parts; y 0 is the bench's top; the side one works from is -z)
static func _on_bench(k: Kit, w: String) -> String:
	var nm := "res_c_" + w
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 24.0)
	match w:
		"cab":      # a chest for what is lost at once: fifteen drawers, one of them open
			p.bx("m.res_wood", -0.17, 0.0, -0.10, 0.17, 0.36, 0.11, 0.0, "b")
			for r in 5:
				for c in 3:
					var x := -0.158 + 0.107 * c
					var y := 0.014 + 0.068 * r
					var o := 0.085 if r == 3 and c == 1 else 0.0
					p.bx("m.res_bench", x, y, -0.106 - o, x + 0.102, y + 0.062, -0.098 - o, 0.002, "s")
					p.bx("m.brassl", x + 0.044, y + 0.026, -0.113 - o, x + 0.058, y + 0.036, -0.106 - o, 0.0, "s")
					if o > 0.0:
						p.bx("m.res_dark", x + 0.004, y + 0.006, -0.100 - o, x + 0.098, y + 0.012, -0.098, 0.0, "bns")
						for s: float in [0.004, 0.094]:
							p.bx("m.res_wood", x + s, y + 0.006, -0.100 - o, x + s + 0.004, y + 0.052, -0.098, 0.0, "bns")
						for j in 5:
							p.bx("m.brassl", x + 0.018 + 0.014 * j, y + 0.012, -0.165 + 0.011 * (j % 3), x + 0.027 + 0.014 * j, y + 0.017, -0.155 + 0.011 * (j % 3), 0.0, "b")
			p.bx("m.res_dark", -0.18, 0.36, -0.115, 0.18, 0.374, 0.12, 0.003)
		"brush":      # brushes, in a pot that has lost its handle
			p.lathe("m.res_g3", PackedVector2Array([V(0.030, 0.0), V(0.044, 0.02), V(0.047, 0.07), V(0.041, 0.105), V(0.041, 0.105), V(0.037, 0.105), V(0.040, 0.06), V(0.0, 0.05)]), 14)
			for j in 8:
				var a := j * 2.4
				var r := 0.012 + 0.0022 * j
				var e := Vector3(cos(a) * (r + 0.045), 0.205 + 0.012 * (j % 4), sin(a) * (r + 0.045))
				var b := Vector3(cos(a) * r, 0.055, sin(a) * r)
				p.tube("m.res_dark" if j % 3 else "m.pale", PackedVector3Array([b, e]), 0.0032, 5, true)
				p.tube("c.white" if j % 2 else "c.dark", PackedVector3Array([e, e + (e - b).normalized() * 0.030]), PackedFloat32Array([0.0050, 0.0010]), 6)
		"tray0", "tray1", "tray2":      # a tray in twelve, each with what is alike
			var seed_ := int(w.right(1))
			p.bx("m.res_dark", -0.21, 0.0, -0.15, 0.21, 0.008, 0.15, 0.0, "b")
			for q: Array in [[-0.21, -0.15, 0.21, -0.142], [-0.21, 0.142, 0.21, 0.15], [-0.21, -0.142, -0.202, 0.142], [0.202, -0.142, 0.21, 0.142], [-0.106, -0.142, -0.101, 0.142], [-0.002, -0.142, 0.003, 0.142], [0.101, -0.142, 0.106, 0.142], [-0.202, -0.050, 0.202, -0.045], [-0.202, 0.045, 0.202, 0.050]]:
				p.bx("m.res_wood", q[0], 0.008, q[1], q[2], 0.034, q[3], 0.0, "b")
			for r in 3:
				for c in 4:
					var o := Vector3(-0.153 + 0.102 * c, 0.008, -0.096 + 0.096 * r)
					var kind := (r * 4 + c * 7 + seed_ * 5) % 6
					var key: String = ["m.brassl", "m.iron", "m.res_bisc", "m.brz2", "m.white", "m.brassl"][kind]
					for j: int in int([5, 6, 4, 3, 5, 7][kind]):
						var a := j * 2.4 + r
						var at := o + Vector3(cos(a), 0, sin(a)) * 0.010 * sqrt(j * 2.2)
						match kind:
							0, 3:      # little wheels, lying
								p.lathe_at(key, V(at.x, at.z), PackedVector2Array([V(0.012 - 0.0012 * j, 0.008 + 0.0022 * j), V(0.012 - 0.0012 * j, 0.0115 + 0.0022 * j), V(0.012 - 0.0012 * j, 0.0115 + 0.0022 * j), V(0.0, 0.0115 + 0.0022 * j)]), 9)
							1, 5:      # pins
								p.bx(key, at.x - 0.016, 0.008 + 0.002 * j, at.z - 0.0014, at.x + 0.016, 0.011 + 0.002 * j, at.z + 0.0014, 0.0, "b")
							_:      # beads, or teeth
								p.bx(key, at.x - 0.006, 0.008, at.z - 0.006, at.x + 0.006, 0.019, at.z + 0.006, 0.004, "b")
		"vice":
			p.bx("m.iron2", -0.050, 0.0, -0.06, 0.050, 0.030, 0.10, 0.006, "b")
			p.bx("m.iron2", -0.030, 0.030, -0.02, 0.030, 0.085, 0.09, 0.008, "b")
			p.bx("m.iron2", -0.060, 0.085, 0.005, 0.060, 0.135, 0.050, 0.006)
			p.bx("m.iron2", -0.060, 0.085, -0.062, 0.060, 0.135, -0.022, 0.006)
			p.bx("m.brassl", -0.056, 0.115, -0.022, 0.056, 0.137, -0.016, 0.0, "n")
			p.bx("m.brassl", -0.056, 0.115, -0.001, 0.056, 0.137, 0.005, 0.0, "s")
			p.tube("m.iron2", PackedVector3Array([Vector3(0, 0.100, -0.06), Vector3(0, 0.100, -0.155)]), 0.011, 8, true)
			p.tube("m.iron2", PackedVector3Array([Vector3(-0.075, 0.118, -0.146), Vector3(0.075, 0.082, -0.146)]), 0.006, 6, true)
		"scale":      # scales, and their weights in a row
			p.bx("m.res_dark", -0.17, 0.0, -0.07, 0.17, 0.022, 0.07, 0.004, "b")
			p.lathe("m.brass", PackedVector2Array([V(0.022, 0.022), V(0.010, 0.036), V(0.0065, 0.06), V(0.0065, 0.33), V(0.012, 0.340), V(0.0, 0.352)]), 10)
			p.tube("m.brass", PackedVector3Array([Vector3(-0.135, 0.312, 0), Vector3(-0.05, 0.331, 0), Vector3(0, 0.329, 0), Vector3(0.05, 0.325, 0), Vector3(0.135, 0.300, 0)]), PackedFloat32Array([0.002, 0.004, 0.006, 0.004, 0.002]), 6, true)
			for s: float in [-1.0, 1.0]:
				var top := Vector3(s * 0.135, 0.306 - s * 0.006, 0)
				var y := 0.115 - s * 0.006
				for j in 3:
					p.tube("m.brass", PackedVector3Array([top, Vector3(top.x + cos(TAU * j / 3.0) * 0.046, y + 0.008, sin(TAU * j / 3.0) * 0.046)]), 0.0009, 3)
				p.push(p.at(Vector3(top.x, y, 0)))
				p.lathe("m.brass", PackedVector2Array([V(0.0, -0.004), V(0.030, -0.002), V(0.048, 0.008), V(0.048, 0.008), V(0.046, 0.0085), V(0.029, 0.0), V(0.0, -0.002)]), 16)
				p.pop()
			for j in 5:
				p.lathe_at("m.brass", V(-0.12 + 0.034 * j, -0.045), PackedVector2Array([V(0.012 - 0.0018 * j, 0.022), V(0.012 - 0.0018 * j, 0.044 - 0.003 * j), V(0.0, 0.046 - 0.003 * j)]), 8)
		"dome":      # under glass, what is waiting for one part
			p.lathe("m.res_dark", PackedVector2Array([V(0.125, 0.0), V(0.125, 0.018), V(0.112, 0.026), V(0.0, 0.026)]), 26)
			p.bx("m.brass", -0.055, 0.046, -0.035, 0.055, 0.050, 0.035, 0.0)
			p.bx("m.brass", -0.055, 0.116, -0.035, 0.055, 0.120, 0.035, 0.0)
			for s: float in [-1.0, 1.0]:
				for e: float in [-1.0, 1.0]:
					p.lathe_at("m.brass", V(s * 0.048, e * 0.028), PackedVector2Array([V(0.005, 0.026), V(0.003, 0.046), V(0.003, 0.128), V(0.0, 0.130)]), 6)
			for q: Array in [[-0.022, 0.0, 0.024, 0.062], [0.018, 0.006, 0.019, 0.074], [0.0, -0.014, 0.014, 0.088], [-0.004, 0.010, 0.022, 0.100]]:
				p.lathe_at("m.brz2", V(q[0], q[1]), PackedVector2Array([V(q[2], q[3]), V(q[2], float(q[3]) + 0.003), V(q[2], float(q[3]) + 0.003), V(0.0, float(q[3]) + 0.003)]), 14)
			p.tube("m.brass", P.circle(0.026, 0.146, 16), 0.0014, 4)
			p.tube("m.brass", PackedVector3Array([Vector3(-0.026, 0.146, 0), Vector3(0.026, 0.146, 0)]), 0.0011, 4)
			p.lathe("glass", PackedVector2Array([V(0.100, 0.026), V(0.100, 0.150), V(0.090, 0.195), V(0.062, 0.226), V(0.028, 0.240), V(0.0, 0.242)]), 24)
			p.ball("glass", Vector3(0, 0.254, 0), 0.013, 8)
		"loupe":      # a glass on an arm of two pieces
			p.lathe("m.iron2", PackedVector2Array([V(0.060, 0.0), V(0.060, 0.014), V(0.050, 0.024), V(0.012, 0.030), V(0.0, 0.030)]), 18)
			p.tube("m.brass", PackedVector3Array([Vector3(0, 0.028, 0), Vector3(0.02, 0.235, 0.01)]), 0.005, 6, true)
			p.tube("m.brass", PackedVector3Array([Vector3(0.02, 0.235, 0.01), Vector3(-0.015, 0.265, -0.155)]), 0.0042, 6, true)
			p.ball("m.brass", Vector3(0.02, 0.235, 0.01), 0.011, 8)
			p.push(Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(-0.022, 0.258, -0.205)))
			p.lathe("m.brass", PackedVector2Array([V(0.050, -0.006), V(0.055, -0.006), V(0.055, -0.006), V(0.055, 0.006), V(0.055, 0.006), V(0.050, 0.006)]), 22)
			p.lathe("glass", PackedVector2Array([V(0.050, 0.0), V(0.030, 0.007), V(0.0, 0.010)]), 18)
			p.pop()
		"roll":      # tools in their cloth
			p.bx("c.maro", -0.24, 0.0, -0.15, 0.20, 0.004, 0.15, 0.0, "b")
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.225, 0.026, 0)))
			p.lathe("c.maro", PackedVector2Array([V(0.0, -0.15), V(0.026, -0.15), V(0.026, -0.15), V(0.026, 0.15), V(0.026, 0.15), V(0.0, 0.15)]), 12)
			p.pop()
			p.bx("c.maro", -0.24, 0.004, -0.02, 0.20, 0.007, 0.15, 0.0, "b")
			for j in 9:
				var x := -0.215 + 0.045 * j
				if j == 6:
					continue
				p.tube("m.res_dark" if j % 2 else "m.pale", PackedVector3Array([Vector3(x, 0.011, 0.02), Vector3(x, 0.011, -0.055 - 0.012 * (j % 3))]), PackedFloat32Array([0.0055, 0.0075]), 6, true)
				p.tube("m.iron", PackedVector3Array([Vector3(x, 0.011, -0.055 - 0.012 * (j % 3)), Vector3(x, 0.011, -0.110 - 0.012 * (j % 3))]), 0.0028, 4, true)
		"draw":      # a drawing of the pot, cut through; a stone keeps it flat
			for j in 3:
				p.push(p.at(Vector3(0.004 * j, 0.0012 * j, 0.003 * j), 0.03 * j - 0.03))
				p.bx("m.parch", -0.21, 0.0, -0.15, 0.21, 0.0011, 0.15, 0.0, "b")
				p.pop()
			var q := _tea_pot().q
			for s: float in [-1.0, 1.0]:
				for i in q.size() - 1:
					_line(p, V(s * q[i].x * 0.95 + 0.02, 0.085 - q[i].y * 0.95), V(s * q[i + 1].x * 0.95 + 0.02, 0.085 - q[i + 1].y * 0.95), 0.0022, 0.0042)
			_line(p, V(0.02, 0.115), V(0.02, -0.110), 0.0008, 0.0042)
			_line(p, V(-0.118, 0.105), V(0.158, 0.105), 0.0008, 0.0042)
			for x: float in [-0.093, 0.133]:
				_line(p, V(x, 0.098), V(x, 0.112), 0.0010, 0.0042)
			for j in 5:
				_line(p, V(-0.185, -0.105 + 0.013 * j), V(-0.185 + 0.045 + 0.02 * _h(j * 3.7), -0.105 + 0.013 * j), 0.0024, 0.0042)
			p.lathe_at("m.res_stone", V(0.165, -0.115), PackedVector2Array([V(0.022, 0.0035), V(0.030, 0.014), V(0.020, 0.026), V(0.0, 0.029)]), 9)
		"glass":      # six bottles in a rack
			p.bx("m.res_wood", -0.19, 0.0, -0.045, 0.19, 0.016, 0.045, 0.003, "b")
			for s: float in [-0.186, 0.176]:
				p.bx("m.res_wood", s, 0.016, -0.045, s + 0.010, 0.085, 0.045, 0.0, "b")
			p.bx("m.res_wood", -0.176, 0.066, -0.045, 0.176, 0.078, -0.038, 0.0)
			p.bx("m.res_wood", -0.176, 0.066, 0.038, 0.176, 0.078, 0.045, 0.0)
			for j in 6:
				var c := V(-0.146 + 0.0585 * j, 0.0)
				p.lathe_at("glass", c, PackedVector2Array([V(0.024, 0.016), V(0.024, 0.088), V(0.010, 0.108), V(0.010, 0.124), V(0.013, 0.126)]), 12)
				var h: float = [0.060, 0.032, 0.071, 0.045, 0.064, 0.018][j]
				p.lathe_at(["m.res_g1", "m.res_brown", "m.white", "m.brz2", "c.maro", "m.res_g3"][j], c, PackedVector2Array([V(0.021, 0.018), V(0.021, 0.018 + h), V(0.021, 0.018 + h), V(0.0, 0.018 + h)]), 9)
				p.lathe_at("m.pale", c, PackedVector2Array([V(0.009, 0.122), V(0.011, 0.140), V(0.0, 0.141)]), 7)
		"cramps":      # three wooden cramps
			for j in 3:
				p.push(p.at(Vector3(0.05 * j - 0.03, 0.0, 0.035 * j - 0.04), 0.35 * j - 0.2))
				for s: float in [-1.0, 1.0]:
					p.bx("m.res_wood", -0.13, 0.0, s * 0.040 - 0.016, 0.13, 0.034, s * 0.040 + 0.016, 0.004, "b")
				for x: float in [-0.02, 0.085]:
					p.tube("m.res_dark", PackedVector3Array([Vector3(x, 0.017, -0.075), Vector3(x, 0.017, 0.075)]), 0.0085, 7, true)
					p.tube("m.res_dark", PackedVector3Array([Vector3(x, 0.017, 0.072 if x < 0.0 else -0.072), Vector3(x, 0.017, 0.155 if x < 0.0 else -0.155)]), PackedFloat32Array([0.015, 0.012]), 8, true)
				p.pop()
		"mortar":
			p.lathe("m.res_stone", PackedVector2Array([V(0.040, 0.0), V(0.046, 0.012), V(0.040, 0.024), V(0.066, 0.080), V(0.066, 0.080), V(0.056, 0.080), V(0.030, 0.034), V(0.0, 0.028)]), 18)
			p.lathe("m.res_g1", PackedVector2Array([V(0.040, 0.052), V(0.018, 0.058), V(0.0, 0.056)]), 12)
			p.tube("m.res_stone", PackedVector3Array([Vector3(0.006, 0.050, 0.0), Vector3(0.070, 0.135, 0.022)]), PackedFloat32Array([0.017, 0.010]), 8, true)
		"glue":      # a pot of glue on three feet over a little fire, that is out
			p.lathe("m.brz2", PackedVector2Array([V(0.0, 0.072), V(0.040, 0.072), V(0.052, 0.088), V(0.052, 0.135), V(0.052, 0.135), V(0.047, 0.135), V(0.047, 0.115), V(0.0, 0.115)]), 16)
			for j in 3:
				var a := TAU * j / 3.0
				p.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.046, 0.080, sin(a) * 0.046), Vector3(cos(a) * 0.068, 0.0, sin(a) * 0.068)]), 0.0042, 5)
			p.lathe("m.res_brown", PackedVector2Array([V(0.030, 0.0), V(0.033, 0.020), V(0.022, 0.028), V(0.0, 0.028)]), 12)
			p.tube("m.res_dark", PackedVector3Array([Vector3(0.012, 0.118, 0.0), Vector3(-0.055, 0.215, 0.030)]), 0.0050, 6, true)
			p.tube("m.brz2", Kit.bend(PackedVector3Array([Vector3(0.050, 0.126, 0), Vector3(0.095, 0.130, 0), Vector3(0.100, 0.095, 0)]), 0.015, 3), 0.0040, 5)
		"box":      # a box with its lid off, wool in it, and in the wool a hollow
			for q: Array in [[-0.13, -0.09, 0.13, -0.08], [-0.13, 0.08, 0.13, 0.09], [-0.13, -0.08, -0.12, 0.08], [0.12, -0.08, 0.13, 0.08]]:
				p.bx("m.res_wood", q[0], 0.0, q[1], q[2], 0.095, q[3], 0.0, "b")
			var rows: Array = []
			for i in 6:
				var row := PackedVector3Array()
				for j in 8:
					var x := -0.12 + 0.24 * j / 7.0
					var zz := -0.08 + 0.16 * i / 5.0
					row.append(Vector3(x, 0.074 + 0.010 * sin(x * 90.0) * cos(zz * 80.0) - 0.030 * exp(-(x * x * 240.0 + zz * zz * 420.0)), zz))
				rows.append(row)
			_sheet(p, "c.white", rows, Vector3(0, -9, 0), false)
			p.push(Transform3D(Basis(Vector3.BACK, 1.18), Vector3(0.150, 0.0, 0.01)))
			p.bx("m.res_wood", 0.0, -0.014, -0.095, 0.27, 0.0, 0.095, 0.002)
			p.pop()
	return nm


## a stroke on paper, from a to b (x and z), w wide, at the height y
static func _line(k: Kit, a: Vector2, b: Vector2, w: float, y: float, key := "m.black") -> void:
	var n := (b - a).orthogonal().normalized() * w * 0.5
	k.quad(key, Vector3(a.x + n.x, y, a.y + n.y), Vector3(b.x + n.x, y, b.y + n.y), Vector3(b.x - n.x, y, b.y - n.y), Vector3(a.x - n.x, y, a.y - n.y), Vector3.UP)


## who works where, and with what: [bench's middle, on the north side?, [what, x, z, yaw] ...] (x and z on the bench, whose working side is -z)
const ABOUT := [
	[-27.0, true, [["cab", 1.72, 0.06, 1.35], ["loupe", 1.02, 0.10, 2.9], ["dome", -1.86, 0.20, 0.4], ["tray0", -1.30, 0.22, 0.05], ["roll", -1.42, -0.24, 0.1], ["cup1", 1.28, -0.28, 0.0]]],
	[-21.0, true, [["brush", 0.92, 0.26, 0.0], ["glass", 1.36, 0.32, 0.06], ["mortar", 1.12, -0.12, 0.7], ["cab", -1.74, 0.10, -1.45], ["box", -1.12, 0.22, 0.2], ["cup2", -0.96, -0.26, 0.0], ["tray1", 1.72, -0.20, 1.45]]],
	[-15.0, true, [["draw", 0.74, -0.06, -0.12], ["brush", 0.50, 0.30, 1.0], ["mortar", -0.52, 0.24, 2.0], ["glue", -0.86, 0.30, 0.6], ["roll", -1.02, -0.20, -0.1], ["books", 1.74, 0.08, 0.2], ["loupe", 0.42, 0.02, 2.2], ["cup0", 1.24, 0.30, 0.0]]],
	[-9.0, true, [["draw", -0.72, -0.10, 0.10], ["scale", 0.92, 0.22, 0.12], ["box", 1.52, 0.18, -0.3], ["books", -1.76, 0.12, -0.15], ["cup1", -1.20, 0.28, 0.0], ["loupe", -0.42, 0.24, 2.5]]],
	[-3.0, true, [["dome", 1.99, 0.30, 0.0], ["tray2", 1.40, -0.22, 0.1], ["cab", -1.80, 0.14, -1.35], ["cup2", -1.28, 0.30, 0.0], ["loupe", -1.18, -0.02, 2.6]]],
	[-27.0, false, [["glue", 0.96, 0.24, 0.0], ["cramps", 1.36, -0.10, 0.4], ["box", -1.10, 0.26, 0.1], ["cab", -1.76, 0.06, -1.4], ["roll", 1.74, 0.20, 1.3], ["cup0", 0.98, -0.30, 0.0]]],
	[-21.0, false, [["tray1", -1.36, 0.22, 0.0], ["mortar", -1.18, -0.24, 1.2], ["books", -1.86, 0.04, 0.3], ["brush", 1.22, 0.30, 0.0], ["cup1", 1.70, -0.10, 0.0], ["cramps", 1.72, 0.26, 1.2]]],
	[-9.0, false, [["vice", 2.04, -0.36, 0.0], ["tray0", 0.0, 0.30, 0.0], ["cab", 1.86, 0.22, 1.5], ["cup2", -1.92, 0.24, 0.0], ["roll", 0.42, -0.29, 0.15]]],
	[-3.0, false, [["glass", -1.52, 0.30, 0.0], ["mortar", -1.26, -0.32, 0.4], ["scale", 1.46, 0.26, 0.2], ["cup0", 1.62, -0.24, 0.0], ["loupe", 1.24, -0.30, 0.6], ["cab", -1.90, 0.04, -1.5]]],
]

static func _about(k: Kit) -> void:
	for b: Array in ABOUT:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if b[1] else PI), Vector3(b[0], 0.76, BENCH_N if b[1] else BENCH_S)))
		for q: Array in b[2]:
			var at := k.at(Vector3(q[1], 0.0, q[2]), q[3])
			var w: String = q[0]
			if w == "books":      # three books and, on them, an open one
				k.put(P.pecha(k, 0.20, 0.07, "c.maro", 0.32), k.at(Vector3(q[1], 0.035, float(q[2]) + 0.16), q[3]))
				k.put(P.pecha(k, 0.20, 0.06, "c.saff", 0.32), k.at(Vector3(float(q[1]) + 0.01, 0.100, float(q[2]) + 0.16), float(q[3]) + 0.14))
				k.put(P.open_book(k), k.at(Vector3(q[1], 0.132, q[2]), float(q[3]) + PI))
			elif w.begins_with("cup"):
				k.put(_cup(k, ["m.res_g2", "m.white", "m.res_brown"][int(w.right(1))], 1 + int(w.right(1))), at)
			else:
				k.put(_on_bench(k, w), at)
		k.pop()


## over the northern benches: thin boards, one for the edge of every arch in the house, one inside the other; and for its round windows, hoops
static func _boards_of_arches(k: Kit) -> void:
	for x: float in [-21.0, -9.0]:
		_board(k, "m.res_dark", x - 2.36, 3.13, LZ0, x + 2.36, 3.17, LZ0 + 0.20, "n")
		_board(k, "m.res_dark", x - 2.36, 3.17, LZ0 + 0.185, x + 2.36, 3.20, LZ0 + 0.20)
		for s: float in [-2.1, -0.7, 0.7, 2.1]:
			k.bx("m.res_dark", x + s - 0.022, 2.98, LZ0, x + s + 0.022, 3.13, LZ0 + 0.045, 0.004, "nt")
			k.bx("m.res_dark", x + s - 0.022, 3.07, LZ0 + 0.045, x + s + 0.022, 3.13, LZ0 + 0.150, 0.004, "nt")
	# the arches: as wide as the doors are (and one that is as wide as a door that is nowhere in the house)
	var y0 := 3.17
	var i := 0
	for w: float in [0.95, 1.2, 1.6, 2.0, 2.4, 2.8, 3.2, 3.6]:
		_strip(k, "m.res_wood" if i % 3 != 1 else "m.pale", Vector3(-21.30, y0, LZ0 + 0.020 + 0.017 * i), w * 0.5, w * 0.73, 0.050, 0.012)
		i += 1
	k.push(Transform3D(Basis(Vector3.BACK, PI), Vector3(-18.98, 5.62, LZ0 + 0.03)))
	_strip(k, "m.res_dark", Vector3.ZERO, 0.53, 1.75, 0.050, 0.012)
	k.pop()
	for s: float in [-0.53, 0.53]:
		k.tube("m.iron", PackedVector3Array([Vector3(-18.98 + s * 0.955, 5.60, LZ0), Vector3(-18.98 + s * 0.955, 5.61, LZ0 + 0.07)]), 0.005, 5, true)
	# the hoops: they stand one in the other, and lean on the wall
	i = 0
	for r: float in [0.25, 0.44, 0.63, 0.82, 1.01, 1.20]:
		var c := Vector3(-9.35, y0 + r + 0.004, LZ0 + 0.022 + 0.018 * i)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
		k.lathe("m.res_wood" if i % 2 else "m.pale", PackedVector2Array([V(r - 0.045, 0.0), V(r, 0.0), V(r, 0.0), V(r, 0.012), V(r, 0.012), V(r - 0.045, 0.012), V(r - 0.045, 0.012), V(r - 0.045, 0.0)]), 24 + int(r * 24.0))
		k.pop()
		i += 1


## half a chain, stood on its head: the board an arch is drawn by (h over its feet, a to either side; its feet at `at`, it looks to +z)
static func _strip(k: Kit, key: String, at: Vector3, a: float, h: float, wide: float, thick: float) -> void:
	var n := 28
	for j in n:
		var q: Array = []
		for i in 2:
			var u := -1.0 + 2.0 * (j + i) / n
			var c := V(a * u, h * (1.0 - u * u))
			var t := V(a, -2.0 * h * u).normalized()
			var o := V(t.y, -t.x)      # (inward)
			q.append(at + Vector3(c.x, c.y, thick))
			q.append(at + Vector3(c.x + o.x * wide, maxf(0.0, c.y + o.y * wide), thick))
		var g0 := h * 2.2 * j / n
		var g1 := h * 2.2 * (j + 1) / n
		M.q4(k, key, [q[0], q[2], q[3], q[1]], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(0, g0), V(0, g1), V(wide, g1), V(wide, g0)])
		for e in 2:      # its two edges
			var p0: Vector3 = q[e]
			var p1: Vector3 = q[e + 2]
			var d := (p1 - p0).normalized()
			var nn := Vector3(-d.y, d.x, 0) * (1.0 if e == 0 else -1.0)
			M.q4(k, key, [p0 - Vector3(0, 0, thick), p1 - Vector3(0, 0, thick), p1, p0], [nn, nn, nn, nn], [V(0, g0), V(0, g1), V(thick, g1), V(thick, g0)])


## what stands along the lens hall's other walls: west, the drawers of samples; east, every wheel there is, by size, and what is ready to go back
static func _lens_walls_things(k: Kit) -> void:
	for x: float in BAYS:
		_set_bench(k, x, true)
		k.push(k.at(Vector3(x, 0, LZ0)))
		_tool_board(k, int(200.0 + x))
		k.pop()
		if x != -15.0:
			_set_bench(k, x, false)
	_train(k)
	_pots(k)
	_orrery(k)
	_lute(k)
	_open_wheel(k)
	_small(k)
	# three hundred and eight drawers, on the front of each a piece of what is in it
	var keys := ["m.maho", "m.pale", "m.res_cel", "m.brass", "m.verd", "c.maro", "c.felt", "m.white", "m.res_brown", "m.terra", "m.iron", "m.neph", "c.saff", "m.bas", "m.res_g2", "m.lead", "m.lacr", "m.res_bisc"]
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(LX0, 0, -4.0)))      # (its x runs north, its z into the room)
	_board(k, "m.res_dark", -4.20, 0.0, 0.0, 4.20, 0.10, 0.40, "nb")
	_board(k, "m.res_wood", -4.22, 2.30, 0.0, 4.22, 2.36, 0.44, "n")
	for s: float in [-1.0, 1.0]:
		_board(k, "m.res_wood", s * 4.20 - 0.02, 0.0, 0.0, s * 4.20 + 0.02, 2.30, 0.42, "nb")
	k.quad("m.black", Vector3(-4.2, 0.1, 0.385), Vector3(4.2, 0.1, 0.385), Vector3(4.2, 2.3, 0.385), Vector3(-4.2, 2.3, 0.385), Vector3.BACK)
	for c in 28:
		for r in 11:
			var out := 0.0
			if (c * 17 + r * 5) % 97 == 11:
				out = 0.10 + 0.08 * _h(c + r * 30.0)
			k.put(_sample(k, keys[int(_h(c * 3.0 + int(r / 3) * 41.0) * 17.99)] if _h(c * 7.0 + r) < 0.72 else keys[(c * 5 + r * 7) % 18]), k.at(Vector3(-4.05 + 0.30 * c, 0.20 + 0.19 * r, 0.386 + out)))
	k.sol_box(-4.24, 0.0, 0.0, 4.24, 2.36, 0.43)
	for q: Array in [[-3.6, 0], [-2.5, 1], [-1.2, 2], [0.3, 0], [1.6, 3], [2.4, 1], [3.5, 2]]:
		match int(q[1]):
			0: k.put(P.jar(k, 0.13, 0.34, "m.res_cel", true), k.at(Vector3(q[0], 2.36, 0.20)))
			1: k.put(P.basket(k, 0.17, 0.22, "m.reed"), k.at(Vector3(q[0], 2.36, 0.20)))
			2: k.put(P.jar(k, 0.15, 0.26, "m.res_brown", false), k.at(Vector3(q[0], 2.36, 0.21)))
			3: k.put(P.crate(k, 0.55, 0.32, 0.30, "m.pale"), k.at(Vector3(q[0], 2.36, 0.20), 0.05))
	k.pop()
	# the wheels: a hundred and nine, the largest first
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(LX1, 0, -2.75)))      # (its x runs south, its z into the room)
	_board(k, "m.res_dark", -3.15, 0.50, 0.0, 3.15, 0.56, 0.12, "n")
	var x := -3.05
	var y := 0.62
	var high := 0.0
	var rad := 0.40
	for j in 109:
		if x + rad * 2.0 > 3.08:
			x = -3.05
			y += high + 0.045
			high = 0.0
		if high == 0.0:
			high = rad * 2.0
		var c := Vector3(x + rad, y + high * 0.5, 0.055)
		k.tube("m.brassl", PackedVector3Array([Vector3(c.x, c.y, 0.0), Vector3(c.x, c.y + 0.004, 0.095)]), minf(0.008, rad * 0.28), 6, true)
		if j == 41:      # (the one that is on the bench)
			k.quad("m.parch", c + Vector3(-0.030, -0.085, 0.004), c + Vector3(0.030, -0.085, 0.004), c + Vector3(0.030, 0.0, 0.004), c + Vector3(-0.030, 0.0, 0.004), Vector3.BACK)
		else:
			k.put(_gear_part(k, snappedf(rad, 0.004), 10 + 4 * int(6.0 + rad * 40.0)), k.at(c) * Transform3D(Basis(Vector3.BACK, _h(j) * 6.0), Vector3.ZERO))
		x += rad * 2.0 + 0.035
		rad = maxf(rad * 0.9645, 0.0085)
	k.sol_box(-3.2, 0.40, 0.0, 3.2, 1.5, 0.12)
	k.pop()
	# what can go back: it waits here for a carrier, each with its slip
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(LX1, 0, -13.05)))
	for yy: float in [1.02, 1.62, 2.22]:
		_board(k, "m.res_wood", -2.8, yy, 0.0, 2.8, yy + 0.035, 0.36, "n")
		for s: float in [-2.6, -0.9, 0.9, 2.6]:
			k.bx("m.iron", s - 0.012, yy - 0.16, 0.0, s + 0.012, yy, 0.018, 0.0, "t")
			k.tube("m.iron", PackedVector3Array([Vector3(s, yy - 0.15, 0.012), Vector3(s, yy - 0.012, 0.30)]), 0.007, 5)
	k.sol_box(-2.8, 0.86, 0.0, 2.8, 2.6, 0.37)
	var on_: Array = [[-2.45, 1.055, 0], [-1.95, 1.055, 1], [-1.2, 1.055, 2], [-0.35, 1.055, 3], [0.35, 1.055, 1], [1.2, 1.055, 4], [2.1, 1.055, 0], [-2.3, 1.655, 5], [-1.5, 1.655, 0], [-0.6, 1.655, 4], [0.4, 1.655, 2], [1.35, 1.655, 5], [2.2, 1.655, 3], [-2.2, 2.255, 6], [-0.8, 2.255, 6], [0.5, 2.255, 1], [1.9, 2.255, 6]]
	for q: Array in on_:
		k.push(k.at(Vector3(q[0], q[1], 0.18), 0.3 * sin(float(q[0]) * 5.0)))
		match int(q[2]):
			0: P.bell(k, 0.10, 0.20, "m.brz2")
			1: P.hourglass(k, 0.30, 0.075, {})
			2:      # a glass for looking far
				k.push(k.at(Vector3(0, 0.055, 0)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
				k.lathe("m.brass", PackedVector2Array([V(0.0, -0.30), V(0.030, -0.30), V(0.030, -0.30), V(0.030, -0.06), V(0.036, -0.055), V(0.036, 0.10), V(0.044, 0.11), V(0.044, 0.30), V(0.050, 0.305), V(0.050, 0.33), V(0.050, 0.33), V(0.0, 0.325)]), 18)
				k.pop()
				for s: float in [-0.12, 0.14]:
					k.bx("m.res_dark", s - 0.012, 0.0, -0.05, s + 0.012, 0.03, 0.05)
			3:      # a clock that goes
				_board(k, "m.maho", -0.11, 0.0, -0.06, 0.11, 0.34, 0.06)
				k.lathe_z("m.white", Vector3(0, 0.23, 0.06), 0.085, 0.004, 28)
				k.bx("m.black", -0.003, 0.23, 0.0645, 0.003, 0.295, 0.0665)
				k.bx("m.black", 0.0, 0.227, 0.0645, 0.045, 0.233, 0.0665)
			4: k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.004), V(0.06, 0.004), V(0.12, 0.05), V(0.135, 0.12), V(0.135, 0.12), V(0.128, 0.12), V(0.112, 0.054), V(0.056, 0.012), V(0.0, 0.012)]), 28)
			5: k.lathe("m.res_cel", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.05, 0.0), V(0.09, 0.08), V(0.095, 0.16), V(0.05, 0.24), V(0.032, 0.29), V(0.045, 0.32), V(0.045, 0.32), V(0.036, 0.32), V(0.024, 0.285), V(0.0, 0.28)]), 24)
			6: k.put(P.pecha(k, 0.20, 0.13, ["c.maro", "c.saff", "c.grey"][int(absf(float(q[0])) * 3.0) % 3], 0.50), k.at(Vector3.ZERO))
		k.pop()
		k.tube("m.rope", PackedVector3Array([Vector3(float(q[0]) + 0.05, float(q[1]) - 0.002, 0.355), Vector3(float(q[0]) + 0.055, float(q[1]) - 0.09, 0.365)]), 0.0016, 3)
		k.quad("m.parch", Vector3(float(q[0]) + 0.03, float(q[1]) - 0.15, 0.366), Vector3(float(q[0]) + 0.08, float(q[1]) - 0.15, 0.366), Vector3(float(q[0]) + 0.08, float(q[1]) - 0.09, 0.366), Vector3(float(q[0]) + 0.03, float(q[1]) - 0.09, 0.366), Vector3.BACK)
	k.pop()
	k.put(P.chest(k, 1.1, 0.55, 0.55, "m.res_dark"), k.at(Vector3(-0.62, 0, -12.0), -PI * 0.5))
	k.put(P.chest(k, 0.9, 0.46, 0.44, "m.lacr"), k.at(Vector3(-0.60, 0, -14.0), -PI * 0.5))
	k.sol_box(-0.92, 0.0, -12.56, -0.34, 0.60, -11.44)
	k.sol_box(-0.85, 0.0, -14.46, -0.36, 0.48, -13.54)
	# brass, in bars
	for yy: float in [0.16, 0.42, 0.68]:
		for s: float in [-10.95, -9.85]:
			k.bx("m.iron", -0.60, yy - 0.03, s - 0.02, -0.08, yy, s + 0.02)
	for s: float in [-10.95, -9.85]:
		for e: float in [-0.60, -0.10]:
			k.bx("m.iron", e - 0.02, 0.0, s - 0.02, e + 0.02, 0.86, s + 0.02, 0.0, "b")
	for j in 21:
		var r := 0.006 + 0.007 * _h(j * 4.4)
		k.tube("m.brass", PackedVector3Array([Vector3(-0.55 + 0.065 * (j % 7), [0.16, 0.42, 0.68][j / 7] + r, -11.15 - 0.1 * _h(j)), Vector3(-0.55 + 0.065 * (j % 7), [0.16, 0.42, 0.68][j / 7] + r, -9.62 + 0.1 * _h(j * 3.0))]), r, 6, true)
	k.sol_box(-0.64, 0.0, -11.2, -0.05, 0.88, -9.6)
	# the desk with the daybook, by the door
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), DAYBOOK))
	_lectern(k)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), DAYBOOK) * Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3(0, 1.06, 0)))
	k.put(P.open_book(k), k.at(Vector3.ZERO))
	k.pop()


static func _sample(k: Kit, key: String) -> String:      # the front of a drawer: a pull under it, and set into it a disc of the stuff
	var nm := "res_sample_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 26.0)
		p.bx("m.res_wood", -0.144, 0.0, 0.0, 0.144, 0.176, 0.018, 0.003, "n")
		p.lathe_z(key, Vector3(-0.05, 0.095, 0.018), 0.056, 0.006, 14)
		p.bx("m.brassl", 0.070, 0.078, 0.018, 0.094, 0.098, 0.036, 0.004, "n")
	return nm


static func _lectern(k: Kit) -> void:      # (whoever reads stands at +z)
	_board(k, "m.res_dark", -0.05, 0.0, -0.05, 0.05, 1.02, 0.05, "b")
	for s: float in [-1.0, 1.0]:
		_board(k, "m.res_dark", -0.03, 0.0, minf(0.0, s * 0.27), 0.03, 0.06, maxf(0.0, s * 0.27), "b")
		_board(k, "m.res_dark", minf(0.0, s * 0.27), 0.0, -0.03, maxf(0.0, s * 0.27), 0.06, 0.03, "b")
	k.push(k.at(Vector3(0, 1.06, 0)) * Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3.ZERO))
	_board(k, "m.res_dark", -0.34, -0.03, -0.24, 0.34, 0.0, 0.24)
	_board(k, "m.res_dark", -0.34, 0.0, 0.20, 0.34, 0.022, 0.235)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.30, 1.1)


# ------------------------------------------------------------------ THE STOVE AND THE SEAL MAKERS: the roof is a wheel, and its axle is a chimney
static func roof_y(r: float) -> float:
	var a := 6.62 - 0.213 * (minf(r, POSTS) - HUB.y)
	return a - 0.085 * maxf(0.0, r - POSTS)


static func _fire(k: Kit, z: Variant) -> void:
	var floor_ := R(FX0, LZ0, FX1, LZ1)
	k.flat("f.res_flag", floor_, 0.0)
	k.sol_floor(R(FX0 - 0.9, LZ0 - 0.6, FX1 + 0.6, LZ1 + 0.8), 0.0, 0.5)
	var north := M.Flat.new(V(FX0, LZ0), V(FX1, LZ0), V(14, 0))
	var south := M.Flat.new(V(FX0, LZ1), V(FX1, LZ1), V(14, -8))
	var west := M.Flat.new(V(FX0, LZ0), V(FX0, LZ1), V(14, -8))
	var east := M.Flat.new(V(FX1, LZ0), V(FX1, LZ1), V(14, -8))
	var cold := {"s": 7.0 - FX0, "w": 1.2, "h": 2.3, "rise": 0.62}
	var tea := {"s": 22.0 - FX0, "w": 1.8, "h": 2.6, "rise": 1.35}
	var way := {"s": -8.0 - LZ0, "w": 2.6, "h": 3.4, "rise": 1.9}
	var o := {"revkey": "m.wall", "sillkey": "m.hone"}
	var up := 3.05
	M.wall(k, "m.wall", north, 0.6, 0.0, up, [], o)
	M.wall(k, "m.wall", south, 0.8, 0.0, up, [cold, tea], o)
	M.wall(k, "m.wall", west, 0.8, 0.0, 5.2, [way], o)
	var sq := {"s": ROSE.x - LZ0, "w": ROSE.z * 2.0 + 0.3, "h": ROSE.z * 2.0 + 0.3, "y": ROSE.y - ROSE.z - 0.15, "head": "flat", "deep": 0.001, "nosill": true, "shut": true}
	M.wall(k, "m.res_wall", east, 0.6, 0.0, 5.2, [sq], o)
	_rose(k, "m.res_wall", east, ROSE.x - LZ0, ROSE.y, ROSE.z, 0.6, "p.res_ring")
	for w: M.Run in [north, south]:
		M.wall(k, "m.limes", w, 0.6, up, 5.4, [], {})
		P.mould(k, "m.res_dark", w, up, P.rail(0.12, 0.05))
	for q: Array in [[west, way, 0.62], [south, tea, 0.5], [south, cold, 0.4]]:
		M.band(k, "m.res_dark", q[0], q[1], 0.0, 0.16, -0.05, 0.0)
	P.mould(k, "m.hone", north, 0.0, P.skirting(0.30, 0.05))
	P.mould(k, "m.hone", east, 0.0, P.skirting(0.30, 0.05))
	P.mould(k, "m.hone", west, 0.0, P.skirting(0.30, 0.05), [V(8.4 - 1.5, 8.4 + 1.5)])
	P.mould(k, "m.hone", south, 0.0, P.skirting(0.30, 0.05), [V(7.0 - FX0 - 0.80, 7.0 - FX0 + 0.80), V(22.0 - FX0 - 1.1, 22.0 - FX0 + 1.1)])
	_wheel_roof(k)
	_kiln(k, z)
	_furnace(k)
	_seals(k)
	_potters(k)
	_drying(k)


## a round window: the wall's face about it, its reveal, a ring, the wheel, ground glass
static func _rose(k: Kit, key: String, run: M.Run, s: float, y: float, r: float, t: float, glass := "p.res_day") -> void:
	var a: Array = []
	for j in 64:
		var g := TAU * j / 64.0
		var d := V(cos(g), sin(g))
		var f := (r + 0.15) / maxf(absf(d.x), absf(d.y))
		a.append([d * r, d * f, d])
	var ua := run.t(s)
	for j in 64:
		var p: Array = a[j]
		var q: Array = a[(j + 1) % 64]
		var P0: Vector2 = p[0]
		var P1: Vector2 = q[0]
		var Q0: Vector2 = p[1]
		var Q1: Vector2 = q[1]
		var n := run.n(s)
		M.q4(k, key, [run.p(s + P0.x, y + P0.y, 0.0), run.p(s + P1.x, y + P1.y, 0.0), run.p(s + Q1.x, y + Q1.y, 0.0), run.p(s + Q0.x, y + Q0.y, 0.0)], [n, n, n, n], [V(P0.x, -P0.y), V(P1.x, -P1.y), V(Q1.x, -Q1.y), V(Q0.x, -Q0.y)])
		var e0 := -(ua * (p[2] as Vector2).x + Vector3(0, (p[2] as Vector2).y, 0))
		var e1 := -(ua * (q[2] as Vector2).x + Vector3(0, (q[2] as Vector2).y, 0))
		var u := r * TAU * j / 64.0
		M.q4(k, key, [run.p(s + P0.x, y + P0.y, 0.0), run.p(s + P1.x, y + P1.y, 0.0), run.p(s + P1.x, y + P1.y, t), run.p(s + P0.x, y + P0.y, t)], [e0, e1, e1, e0], [V(0, u), V(0, u + r * TAU / 64.0), V(t, u + r * TAU / 64.0), V(t, u)])
		k.quad(glass, run.p(s, y, t * 0.6), run.p(s, y, t * 0.6), run.p(s + P1.x, y + P1.y, t * 0.6), run.p(s + P0.x, y + P0.y, t * 0.6), n)
	var c := run.p(s, y, t * 0.6 - 0.02)
	var nn := run.n(s)
	k.push(Transform3D(Basis(Vector3.UP.cross(nn), Vector3.UP, nn), c))
	k.push(k.at(Vector3.ZERO) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.res_dark", PackedVector2Array([V(r - 0.10, -0.02), V(r - 0.10, 0.07), V(r - 0.10, 0.07), V(r + 0.01, 0.07)]), 56, 0.0, TAU, true)
	k.lathe("m.res_dark", PackedVector2Array([V(0.0, 0.08), V(0.17, 0.07), V(0.17, 0.07), V(0.17, -0.01)]), 24, 0.0, TAU, true)
	k.pop()
	for j in 8:
		k.push(k.at(Vector3.ZERO) * Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
		_board(k, "m.res_dark", -0.032, 0.14, -0.01, 0.032, r - 0.06, 0.06, "tbn")
		k.pop()
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP.cross(nn), Vector3.UP, nn), run.p(s, y, 0.0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.hone", PackedVector2Array([V(r + 0.11, 0.0), V(r + 0.11, 0.035), V(r + 0.11, 0.035), V(r - 0.005, 0.035)]), 56)
	k.lathe("m.hone", PackedVector2Array([V(r - 0.005, 0.0), V(r - 0.005, 0.035)]), 56, 0.0, TAU, true)
	k.pop()


## a flat piece of timber from a to b (the middles of its upper edge), w broad and h deep
static func _spar(k: Kit, key: String, a: Vector3, b: Vector3, w: float, h: float, skip := "") -> void:
	var x := (b - a).normalized()
	var zz := x.cross(Vector3.UP).normalized()
	var y := zz.cross(x)
	k.push(k.at(Vector3.ZERO) * Transform3D(Basis(x, y, zz), a))
	_board(k, key, 0.0, -h, -w * 0.5, a.distance_to(b), 0.0, w * 0.5, skip)
	k.pop()


static func _clip(poly: Array, box: Rect2) -> Array:      # [Vector3] cut to a rectangle in x and z
	for side in 4:
		var out: Array = []
		for j in poly.size():
			var a: Vector3 = poly[j]
			var b: Vector3 = poly[(j + 1) % poly.size()]
			var fa: float = [a.x - box.position.x, box.end.x - a.x, a.z - box.position.y, box.end.y - a.z][side]
			var fb: float = [b.x - box.position.x, box.end.x - b.x, b.z - box.position.y, box.end.y - b.z][side]
			if fa >= 0.0:
				out.append(a)
			if (fa >= 0.0) != (fb >= 0.0):
				out.append(a.lerp(b, fa / (fa - fb)))
		poly = out
		if poly.is_empty():
			break
	return poly


## boards between two spars, one after the other from the hub out, each lying a finger over the one below it. `spar`: which line (0, 1, 2 ..) at which distance -> a point
static func _boards(k: Kit, key: String, a: Callable, b: Callable, rs: Array, box: Rect2, lap := 0.014) -> void:
	for i in rs.size() - 1:
		var r0: float = rs[i]
		var r1: float = rs[i + 1]
		var A: Vector3 = a.call(r0)
		var B: Vector3 = b.call(r0)
		var C: Vector3 = b.call(r1)
		var D: Vector3 = a.call(r1)
		var n := (B - A).cross(D - A).normalized()
		n = n if n.y < 0.0 else -n
		var down := Vector3(0, -lap, 0)
		var poly := _clip([A, B, C + down, D + down], box)
		if poly.size() < 3:
			continue
		var along_ := (B - A).normalized()
		var over := n.cross(along_)
		var off := 0.37 * i + 1.7 * _h(i + A.x)
		var uv := func(p: Vector3) -> Vector2: return V((p - A).dot(over) + off, (p - A).dot(along_) + off * 3.0)
		for j in range(1, poly.size() - 1):
			M.q4(k, key, [poly[0], poly[j], poly[j + 1], poly[j + 1]], [n, n, n, n], [uv.call(poly[0]), uv.call(poly[j]), uv.call(poly[j + 1]), uv.call(poly[j + 1])])
		var lip := _clip([D, C, C + down, D + down], box)
		if lip.size() > 2:
			var m := (D + C - A - B)
			m.y = 0.0
			for j in range(1, lip.size() - 1):
				M.q4(k, key, [lip[0], lip[j], lip[j + 1], lip[j + 1]], [m, m, m, m], [uv.call(lip[0]), uv.call(lip[j]), uv.call(lip[j + 1]), uv.call(lip[j + 1])])


static func _wheel_roof(k: Kit) -> void:
	var c := KILN
	var box := Rect2(FX0 - 0.25, LZ0 - 0.25, FX1 - FX0 + 0.5, LZ1 - LZ0 + 0.5)
	var at := func(j: int, r: float) -> Vector3:
		var p := S.pol(r, 22.5 * j)
		return Vector3(c.x + p.x, roof_y(r), c.z + p.z)
	var rs: Array = [HUB.y]
	while float(rs[rs.size() - 1]) < 19.2:
		var r: float = rs[rs.size() - 1]
		rs.append(POSTS if r < POSTS and r + 0.46 > POSTS - 0.1 else r + 0.46)
	for j in 16:
		_boards(k, "m.res_wood", func(r: float) -> Vector3: return at.call(j, r), func(r: float) -> Vector3: return at.call(j + 1, r), rs, box)
	for j in 16:
		var far := 19.0
		var e := S.pol(1.0, 22.5 * j)
		for q: Array in [[e.x, (box.end.x if e.x > 0.0 else box.position.x) - c.x], [e.z, (box.end.y if e.z > 0.0 else box.position.y) - c.z]]:
			if absf(float(q[0])) > 1e-4:
				far = minf(far, float(q[1]) / float(q[0]))
		var a: Vector3 = at.call(j, HUB.y - 0.05)
		var m: Vector3 = at.call(j, POSTS)
		var f: Vector3 = at.call(j, far)
		_spar(k, "m.res_dark", a, m, 0.13, 0.27, "t")
		if far > POSTS:
			_spar(k, "m.res_dark", m, f, 0.13, 0.27, "t")
	# the ring it all leans on, and the glass between it and the chimney
	k.push(k.at(Vector3(c.x, 0, c.z)))
	k.lathe("m.res_wood", PackedVector2Array([V(HUB.y - 0.13, 6.30), V(HUB.y + 0.13, 6.30), V(HUB.y + 0.13, 6.30), V(HUB.y + 0.13, 6.66)]), 48)
	k.lathe("m.res_wood", PackedVector2Array([V(HUB.y - 0.13, 6.30), V(HUB.y - 0.13, 6.94)]), 48, 0.0, TAU, true)
	k.lathe("p.res_ring", PackedVector2Array([V(HUB.x - 0.1, 6.92), V(HUB.y - 0.1, 6.92)]), 48)
	for j in 16:
		k.push(k.at(Vector3.ZERO, TAU * j / 16.0))
		k.bx("m.lead", -0.022, 6.86, HUB.x - 0.1, 0.022, 6.92, HUB.y - 0.12, 0.0, "tns")
		k.pop()
	k.pop()
	# eight posts, and between them eight low arches
	for j in 8:
		var a := S.pol(POSTS, 22.5 + 45.0 * j)
		var b := S.pol(POSTS, 67.5 + 45.0 * j)
		var pa := Vector3(c.x + a.x, 0, c.z + a.z)
		var pb := Vector3(c.x + b.x, 0, c.z + b.z)
		k.push(k.at(pa, -deg_to_rad(22.5 + 45.0 * j)))
		k.bx("m.hone", -0.24, 0.0, -0.24, 0.24, 0.34, 0.24, 0.04, "b")
		k.bx("m.res_wood", -0.14, 0.34, -0.14, 0.14, 4.94, 0.14, 0.035, "tb")
		k.bx("m.iron", -0.15, 0.36, -0.15, 0.15, 0.42, 0.15, 0.03, "tb")
		k.sol_box(-0.24, 0.0, -0.24, 0.24, 0.34, 0.24)
		k.sol_box(-0.14, 0.3, -0.14, 0.14, 4.9, 0.14)
		k.pop()
		_spar(k, "m.res_wood", pa + Vector3(0, 5.06, 0), pb + Vector3(0, 5.06, 0), 0.22, 0.24)
		var mid := (pa + pb) * 0.5
		var w := pa.distance_to(pb)
		M.rib(k, "m.res_wood", mid + Vector3(0, 3.55, 0), pb - pa, w - 0.52, 1.13, 0.12, 0.13, {"top": true, "solid": false, "n": 30})
		k.bx("m.res_dark", mid.x - 0.08, 5.04, mid.z - 0.08, mid.x + 0.08, 5.30, mid.z + 0.08, 0.0, "tb")


# ------------------------------------------------------------------ the kiln: it was here before the room
static func hat(t: float) -> Vector2:      # (how far out, how high; 0 at the brim)
	return V(1.0 + 2.66 * pow(1.0 - t, 1.32), KILN_H - 0.02 + (6.20 - KILN_H) * t)


static func _kiln(k: Kit, _z: Variant) -> void:
	var c := V(KILN.x, KILN.z)
	var run := M.Bow.new(c, KILN_R, 0.0, 360.0, false, 7.5)
	var wicket := {"az": KILN_AZ, "w": 1.66, "h": 2.78, "rise": 1.62, "n": 14}
	var ops: Array = [wicket]
	for j in 8:
		ops.append({"az": fposmod(KILN_AZ + 22.5 + 45.0 * j, 360.0), "w": 0.56, "h": 0.62, "y": 0.20, "rise": 0.36, "deep": 0.46, "shut": true, "n": 8, "fill": "g.res_ember", "fill_d": 0.40})
	M.wall(k, "m.res_brick", run, KILN_R - KILN_IN, 0.0, KILN_H, ops, {"revkey": "m.res_soot", "sillkey": "m.res_soot"})
	# inside, its bricks are glazed by all that has flown through it
	M.wall(k, "m.res_glazed", M.Bow.new(c, KILN_IN, 0.0, 360.0, true, 7.5), 0.1, 0.0, KILN_H - 0.1, [{"az": KILN_AZ, "w": 1.66 * KILN_IN / KILN_R, "h": 2.78, "rise": 1.62, "n": 14, "deep": 0.001, "nosill": true}], {"solid": false})
	k.push(k.at(KILN))
	k.lathe("f.res_kiln", PackedVector2Array([V(KILN_IN, 0.004), V(0.0, 0.004)]), 40)
	k.lathe("f.res_kiln", PackedVector2Array([V(4.46, 0.005), V(KILN_R - 0.05, 0.005)]), 64)
	k.lathe("m.hone", PackedVector2Array([V(4.58, 0.007), V(4.46, 0.007)]), 64)
	var prof := PackedVector2Array()
	for j in 15:
		var t := j / 14.0
		prof.append(V(0.78 + (KILN_IN - 0.78) * (1.0 - t * t) * (1.0 - 0.25 * t), KILN_H - 0.12 + (6.0 - KILN_H + 0.12) * t))
	prof.append(V(0.78, 6.0))
	prof.append(V(0.78, 7.10))
	k.lathe("m.res_glazed", prof, 40, 0.0, TAU, true)
	k.lathe("p.res_ring", PackedVector2Array([V(0.0, 7.08), V(0.80, 7.08)]), 28)
	# outside: three hoops, a kerb, the hat
	for q: Array in [[1.06, 0.06], [2.02, 0.06], [2.92, 0.07]]:
		for s: Array in ([[KILN_AZ + 17.5, KILN_AZ + 342.5]] if float(q[0]) < 2.6 else [[KILN_AZ + 5.0, KILN_AZ + 355.0]]):
			var a0 := deg_to_rad(float(s[0]) - 90.0)
			var a1 := deg_to_rad(float(s[1]) - 90.0)
			k.lathe("m.iron", PackedVector2Array([V(KILN_R, q[0]), V(KILN_R + 0.018, q[0]), V(KILN_R + 0.018, q[0]), V(KILN_R + 0.018, float(q[0]) + float(q[1])), V(KILN_R + 0.018, float(q[0]) + float(q[1])), V(KILN_R, float(q[0]) + float(q[1]))]), 64, a0, a1)
	k.lathe("m.res_soot", PackedVector2Array([V(KILN_R - 0.05, KILN_H - 0.06), V(3.66, KILN_H - 0.10), V(3.66, KILN_H - 0.10), V(3.66, KILN_H - 0.02)]), 64)
	var many := 17
	for i in many:
		var a := hat(float(i) / many)
		var b := hat(float(i + 1) / many)
		var n := int(TAU * a.x / 0.235)
		var d := b - a
		var tilt := atan2(-d.x, d.y)      # (from upright, inward)
		var L := d.length()
		for j in n:
			var az := 360.0 * (j + 0.5 * (i % 2)) / n
			var s := (TAU * a.x / n) / 0.235
			k.put(_tile(k, [0, 0, 1, 0, 2, 0, 1][(j * 5 + i * 3) % 7]), k.at(S.pol(a.x + 0.012, az, a.y), -deg_to_rad(az) + PI) * Transform3D(Basis(Vector3.RIGHT, -tilt + 0.05) * Basis.from_scale(Vector3(s * 0.985, (L + 0.085) / 0.30, 1.0)), Vector3.ZERO))
	k.lathe("m.res_soot", PackedVector2Array([V(3.60, KILN_H - 0.03), V(2.2, KILN_H + 1.45), V(1.30, KILN_H + 2.45), V(0.96, 6.18)]), 48)
	k.lathe("m.res_brick", PackedVector2Array([V(0.98, 6.10), V(0.98, 7.3)]), 40)
	k.lathe("m.iron", PackedVector2Array([V(0.98, 6.40), V(1.00, 6.40), V(1.00, 6.40), V(1.00, 6.47), V(1.00, 6.47), V(0.98, 6.47)]), 40)
	# saggars, in stacks round the wall; in the middle one stack, lower than the others
	var rn := RandomNumberGenerator.new()
	rn.seed = 77
	for j in 11:
		var az := KILN_AZ + 42.0 + 27.6 * j
		var p := S.pol(1.86, az)
		var n := 4 + (j * 5) % 4
		var y := 0.0
		for i in n:
			k.put(_saggar(k), k.at(Vector3(p.x + rn.randf_range(-0.012, 0.012), y, p.z + rn.randf_range(-0.012, 0.012)), rn.randf() * 6.0))
			y += 0.215
		if j % 3 != 1:
			k.put(_saggar_lid(k), k.at(Vector3(p.x, y, p.z)))
		k.sol_cyl(p, 0.27, 0.215 * n)
	for i in 4:
		k.put(_saggar(k), k.at(Vector3(0.30, 0.215 * i, 0.03), i * 1.3))
	k.put(_saggar_lid(k), k.at(Vector3(0.30, 0.86, 0.03)))
	k.sol_cyl(Vector3(0.30, 0, 0.03), 0.27, 0.9)
	# on it, the thirty-second
	k.push(Transform3D(Basis(Vector3.UP, 0.7) * Basis.from_scale(Vector3.ONE * BOWL_S), Vector3(0.30, 0.898, 0.03)) * _laid(_pot, _forty[_gone], BOWL_T))
	_sherd(k, _pot, _forty[_gone], BOWL_T, "m.res_g4", "m.res_g4", "m.res_bisc", "m.res_g4")
	k.pop()
	k.pop()
	# what it is fed with, and what is not given to it
	k.push(k.at(Vector3(9.75, 0.0, -10.15)))
	for q: Array in [[0.0, 0.0, 0.34, 0.62], [0.74, -0.42, 0.30, 0.54]]:
		k.put(P.basket(k, q[2], q[3], "m.reed"), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), q[2], q[3])
		for j in 26:
			var a := j * 2.39996
			var r: float = float(q[2]) * 0.86 * sqrt((j % 13 + 0.5) / 13.0)
			k.put(_crumple(k, j % 3), k.at(Vector3(float(q[0]) + cos(a) * r, float(q[3]) - 0.07 + 0.055 * (j / 13) + 0.04 * (1.0 - r / 0.34), float(q[1]) + sin(a) * r), a * 3.0) * Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO))
	k.pop()


static func _tile(k: Kit, w: int) -> String:      # a tongue of fired clay: 0.235 broad, 0.30 long, its lower edge at the origin (it looks to -z)
	var key: String = ["m.res_t0", "m.res_t1", "m.res_t2"][w]
	var nm := "res_tile_%d" % w
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var pts := PackedVector2Array()
		for j in 7:
			var a := PI * j / 6.0
			pts.append(V(-cos(a) * 0.1175, 0.055 - sin(a) * 0.055))
		pts.append(V(0.1175, 0.30))
		pts.append(V(-0.1175, 0.30))
		var o := PackedVector3Array()
		for q: Vector2 in pts:
			o.append(Vector3(q.x, q.y, -0.012 - 0.010 * (1.0 - pow(q.x / 0.1175, 2.0))))
		var mid := Vector3(0, 0.16, -0.024)
		for j in o.size():
			var a := o[j]
			var b := o[(j + 1) % o.size()]
			var n := (b - a).cross(mid - a).normalized()
			n = n if n.z < 0.0 else -n
			M.q4(p, key, [a, b, mid, mid], [n, n, n, n], [V(a.x, -a.y), V(b.x, -b.y), V(mid.x, -mid.y), V(mid.x, -mid.y)])
			if j < 6:
				p.quad(key, a, b, Vector3(b.x, b.y, 0.0), Vector3(a.x, a.y, 0.0), Vector3(a.x + b.x, a.y + b.y - 0.11, 0.0).normalized())
	return nm


static func _saggar(k: Kit) -> String:
	if not k.has_part("res_saggar"):
		k.part("res_saggar", 24.0).lathe("m.res_sagg", PackedVector2Array([V(0.215, 0.002), V(0.235, 0.012), V(0.228, 0.10), V(0.236, 0.205), V(0.236, 0.205), V(0.206, 0.212), V(0.206, 0.212), V(0.200, 0.03), V(0.0, 0.025)]), 16)
	return "res_saggar"


static func _saggar_lid(k: Kit) -> String:
	if not k.has_part("res_saggar_lid"):
		k.part("res_saggar_lid", 24.0).lathe("m.res_sagg", PackedVector2Array([V(0.0, 0.0), V(0.240, 0.0), V(0.240, 0.0), V(0.244, 0.030), V(0.236, 0.036), V(0.0, 0.037)]), 16)
	return "res_saggar_lid"


static func _crumple(k: Kit, w: int) -> String:
	var nm := "res_waste_%d" % w
	if not k.has_part(nm):
		var p := k.part(nm, 18.0)
		var rows: Array = []
		for i in 7:
			var row := PackedVector3Array()
			for j in 9:
				var u := -0.10 + 0.20 * i / 6.0
				var v := -0.07 + 0.14 * j / 8.0
				row.append(Vector3(u * 0.7 + 0.018 * sin(i * 3.0 + j * 2.0 + w), 0.045 * sin(u * 26.0 + w * 2.0 + v * 9.0) + 0.030 * sin(v * 40.0 + i * 1.7), v * 0.8 + 0.015 * sin(j * 4.0 + i + w)))
			rows.append(row)
		p.sheet(["m.parch", "m.res_paper", "m.parch"][w], rows, false, 1.0, true)
	return nm


# ------------------------------------------------------------------ the glass furnace, and who works it
static func _furnace(k: Kit) -> void:
	var c := V(FURN.x, FURN.z)
	var run := M.Bow.new(c, 1.25, 0.0, 360.0, false, 15.0)
	var ops: Array = []
	for a: float in [95.0, 145.0, 195.0]:
		ops.append({"az": a, "w": 0.36, "h": 0.40, "y": 1.00, "rise": 0.20, "deep": 0.22, "shut": true, "n": 8, "fill": "g.res_glass", "fill_d": 0.20})
	M.wall(k, "m.res_brick", run, 0.3, 0.0, 1.62, ops, {"revkey": "m.res_soot", "sillkey": "m.res_soot"})
	for op: Dictionary in ops:
		M.band(k, "m.iron", run, op, 0.0, 0.07, -0.035, 0.0)
		k.push(S.turn(float(op["az"])).translated(Vector3(c.x, 0, c.y)))
		k.bx("m.iron", -0.26, 0.94, -1.46, 0.26, 0.98, -1.22, 0.006)
		k.sol_box(-0.27, 0.0, -1.47, 0.27, 0.98, -1.15)
		for s: float in [-0.2, 0.2]:
			k.tube("m.iron", PackedVector3Array([Vector3(s, 0.94, -1.43), Vector3(s, 0.62, -1.24)]), 0.012, 5)
		k.pop()
	k.push(k.at(FURN))
	var prof := PackedVector2Array([V(1.25, 1.62), V(1.31, 1.62), V(1.31, 1.62), V(1.31, 1.70)])
	for j in 11:
		var t := j / 10.0
		prof.append(V(1.28 - 0.96 * t, 1.70 + 1.05 * (1.0 - (1.0 - t) * (1.0 - t))))
	prof.append(V(0.30, 2.80))
	prof.append(V(0.30, 5.3))
	k.lathe("m.res_brick", prof, 32)
	for y: float in [0.42, 1.52, 3.1, 4.2]:
		var r := 1.25 if y < 1.6 else 0.30
		k.lathe("m.iron", PackedVector2Array([V(r, y), V(r + 0.014, y), V(r + 0.014, y), V(r + 0.014, y + 0.05), V(r + 0.014, y + 0.05), V(r, y + 0.05)]), 32)
	k.sol_cyl(Vector3.ZERO, 1.27, 2.4)
	k.pop()
	# the iron table, the chair with two rails, pipes in their rack, a bucket; and the blue, which has a lid
	k.push(k.at(Vector3(8.1, 0, -13.7), 0.12))
	k.bx("m.iron", -0.50, 0.74, -0.32, 0.50, 0.79, 0.32, 0.006)
	for a: float in [-0.42, 0.42]:
		for b: float in [-0.25, 0.25]:
			k.bx("m.iron", a - 0.025, 0.0, b - 0.025, a + 0.025, 0.74, b + 0.025, 0.0, "tb")
	k.sol_box(-0.5, 0.0, -0.32, 0.5, 0.79, 0.32)
	k.pop()
	k.push(k.at(Vector3(3.15, 0, -10.7), -0.5))
	_board(k, "m.res_wood", -0.62, 0.42, -0.20, 0.62, 0.47, 0.20)
	for s: float in [-0.60, 0.60]:
		_board(k, "m.res_wood", s - 0.03, 0.0, -0.20, s + 0.03, 0.78, -0.13, "b")
		_board(k, "m.res_wood", s - 0.03, 0.0, 0.32, s + 0.03, 0.78, 0.39, "b")
		_board(k, "m.res_wood", s - 0.025, 0.75, -0.24, s + 0.025, 0.80, 0.62)
		k.bx("m.iron", s - 0.027, 0.80, -0.24, s + 0.027, 0.806, 0.62, 0.0, "b")
		_board(k, "m.res_wood", s - 0.025, 0.36, -0.16, s + 0.025, 0.42, 0.36)
	k.tube("m.iron", PackedVector3Array([Vector3(-0.86, 0.822, 0.30), Vector3(0.70, 0.822, 0.30)]), 0.011, 8, true)
	k.sol_box(-0.66, 0.0, -0.24, 0.66, 0.82, 0.62)
	k.pop()
	k.push(k.at(Vector3(FX0, 0, -12.6)))      # five pipes on the west wall
	for y: float in [0.75, 1.55]:
		_board(k, "m.res_dark", 0.0, y, -0.55, 0.05, y + 0.07, 0.55, "w")
		for j in 5:
			k.tube("m.iron", PackedVector3Array([Vector3(0.05, y + 0.035, -0.40 + 0.2 * j), Vector3(0.115, y + 0.035, -0.40 + 0.2 * j), Vector3(0.125, y + 0.06, -0.40 + 0.2 * j)]), 0.005, 5)
	for j in 5:
		if j != 3:
			k.tube("m.iron", PackedVector3Array([Vector3(0.085, 0.30, -0.40 + 0.2 * j + 0.012), Vector3(0.085, 1.84, -0.40 + 0.2 * j + 0.012)]), 0.0115, 7, true)
	k.pop()
	k.put(_bucket(k), k.at(Vector3(4.05, 0, -11.35)))
	k.sol_cyl(Vector3(4.05, 0, -11.35), 0.17, 0.32)
	k.push(k.at(Vector3(2.35, 0, -14.35)))
	k.put(P.crate(k, 0.70, 0.52, 0.46, "m.res_dark"), k.at(Vector3.ZERO, PI * 0.5))
	k.sol_box(-0.27, 0.0, -0.36, 0.27, 0.48, 0.36)
	for j in 24:      # broken blue, heaped on it as it was tipped out
		var a := j * 2.39996
		var r := 0.17 * sqrt((j + 0.5) / 24.0)
		k.put(_cullet(k, j % 2), k.at(Vector3(cos(a) * r, 0.475 + 0.075 * (1.0 - r / 0.18), sin(a) * r * 1.3), a) * Transform3D(Basis(Vector3.RIGHT, a * 2.0), Vector3.ZERO))
	k.pop()
	for j in 4:
		k.put(P.jar(k, 0.17, 0.44, ["m.res_brown", "m.pot"][j % 2], true), k.at(Vector3(2.10 + 0.42 * (j % 2), 0, -15.98 + 0.42 * (j / 2))))
		k.sol_cyl(Vector3(2.10 + 0.42 * (j % 2), 0, -15.98 + 0.42 * (j / 2)), 0.19, 0.46)


static func _bucket(k: Kit) -> String:
	if not k.has_part("res_bucket"):
		var p := k.part("res_bucket", 26.0)
		p.lathe("m.res_wood", PackedVector2Array([V(0.0, 0.01), V(0.14, 0.0), V(0.14, 0.0), V(0.17, 0.30), V(0.17, 0.30), V(0.152, 0.30), V(0.146, 0.24)]), 20)
		p.lathe("water", PackedVector2Array([V(0.150, 0.245), V(0.0, 0.245)]), 20)
		for y: float in [0.06, 0.22]:
			p.lathe("m.iron", PackedVector2Array([V(0.140 + 0.1 * y, y), V(0.146 + 0.1 * y, y), V(0.146 + 0.1 * y, y), V(0.146 + 0.1 * (y + 0.025), y + 0.025), V(0.140 + 0.1 * (y + 0.025), y + 0.025)]), 20)
	return "res_bucket"


static func _cullet(k: Kit, w: int) -> String:
	var nm := "res_cullet_%d" % w
	if not k.has_part(nm):
		var p := k.part(nm, 14.0)
		var s := 0.035 + 0.012 * w
		p.taper("g.blue", PackedVector2Array([V(-s, -s * 0.6), V(s * 0.8, -s), V(s, s * 0.7), V(-s * 0.4, s)]), -s * 0.45, PackedVector2Array([V(-s * 0.5, -s * 0.3), V(s * 0.6, -s * 0.5), V(s * 0.4, s * 0.5), V(-s * 0.2, s * 0.4)]), s * 0.5, {"bot": true})
	return nm


# ------------------------------------------------------------------ six hundred seals
static func seal_at(c: float, r: float) -> Vector3:      # (column, row: the middle of its face)
	return Vector3(SEALS.x + 0.255 * (c + 0.5), SEALS.y + 0.20 * (r + 0.5), LZ0)


static func _seals(k: Kit) -> void:
	var x0 := SEALS.x
	var x1 := SEALS.x + 0.255 * 40.0
	var y0 := SEALS.y
	k.quad("m.black", Vector3(x0, y0, LZ0 + 0.012), Vector3(x1, y0, LZ0 + 0.012), Vector3(x1, y0 + 3.0, LZ0 + 0.012), Vector3(x0, y0 + 3.0, LZ0 + 0.012), Vector3.BACK)
	for r in 16:
		_board(k, "m.res_dark", x0, y0 + 0.20 * r - 0.012, LZ0, x1, y0 + 0.20 * r, LZ0 + 0.105, "nwe")
	for s: Array in [[x0 - 0.11, x0], [x1, x1 + 0.11]]:
		_board(k, "m.res_wood", s[0], y0 - 0.10, LZ0, s[1], y0 + 3.10, LZ0 + 0.15, "n")
	_board(k, "m.res_wood", x0 - 0.16, y0 + 3.0, LZ0, x1 + 0.16, y0 + 3.13, LZ0 + 0.19, "n")
	_board(k, "m.res_wood", x0 - 0.11, y0 - 0.14, LZ0, x1 + 0.11, y0 - 0.012, LZ0 + 0.17, "n")
	for c in 40:
		for r in 15:
			var a := _h(c * 7.0 + r * 113.0)
			var hw := 0.066 + 0.018 * _h(c * 3.0 + r * 61.0)
			var hh := hw if a > 0.35 else minf(0.088, hw * 1.12)
			var z := LZ0 + 0.082 + 0.030 * a + (0.040 if c == 23 and r == 6 else 0.0)
			var p := Vector3(x0 + 0.255 * (c + 0.5) + 0.012 * (a - 0.5), y0 + 0.20 * r + hh, z)
			var uv := func(u: float, v: float) -> Vector2: return V(c + u, r + v)
			M.q4(k, "m.res_seal", [p + Vector3(-hw, -hh, 0), p + Vector3(hw, -hh, 0), p + Vector3(hw, hh, 0), p + Vector3(-hw, hh, 0)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [uv.call(0.02, 0.02), uv.call(0.98, 0.02), uv.call(0.98, 0.98), uv.call(0.02, 0.98)])
			var key: String = ["m.res_dark", "m.bas", "m.neph", "m.res_wood", "m.brz2"][int(a * 4.99)]
			k.bx(key, p.x - hw, p.y - hh, LZ0 + 0.012, p.x + hw, p.y + hh, z, 0.0, "nsb")
	k.sol_box(x0 - 0.1, y0 - 0.1, LZ0, x1 + 0.1, y0 + 3.1, LZ0 + 0.12)
	# steel, in bars, under them
	for x: float in [26.6, 28.0, 29.4]:
		k.bx("m.iron", x - 0.03, 0.0, LZ0 + 0.10, x + 0.03, 0.30, LZ0 + 0.60, 0.004, "b")
		k.bx("m.iron", x - 0.03, 0.30, LZ0 + 0.56, x + 0.03, 0.44, LZ0 + 0.60, 0.004, "b")
	for j in 9:
		k.tube("m.iron2", PackedVector3Array([Vector3(26.4 + 0.1 * _h(j), 0.315, LZ0 + 0.14 + 0.045 * j), Vector3(29.7 - 0.3 * _h(j * 2.0), 0.315, LZ0 + 0.14 + 0.045 * j)]), 0.012 + 0.005 * _h(j * 5.0), 6, true)
	k.sol_box(26.4, 0.0, LZ0, 29.8, 0.46, LZ0 + 0.62)
	# the cutters' bench under the round window, and on it three seals at three stages
	k.push(k.at(Vector3(29.40, 0, -7.0), -PI * 0.5))      # (its x runs south; its z looks into the room)
	for j in 3:
		_board(k, "m.res_bench", -3.7, 0.70, -0.42 + 0.27 * j, 3.7, 0.76, -0.42 + 0.27 * (j + 1) - 0.003)
	for s: float in [-3.5, -1.3, 1.3, 3.5]:
		_board(k, "m.res_wood", s - 0.05, 0.0, -0.36, s + 0.05, 0.70, 0.32, "t")
	_board(k, "m.res_wood", -3.5, 0.58, 0.30, 3.5, 0.70, 0.34)
	_board(k, "m.res_dark", -3.7, 0.76, -0.45, 3.7, 0.92, -0.42)
	k.sol_box(-3.72, 0.0, -0.45, 3.72, 0.78, 0.38)
	for j in 3:
		k.push(k.at(Vector3(-2.6 + 2.6 * j, 0.76, 0.02)))
		k.bx("m.res_dark", -0.09, 0.0, -0.09, 0.09, 0.05, 0.09, 0.006, "b")      # a wooden vice, and in it a block of soapstone
		k.bx("m.res_wood", -0.11, 0.05, -0.05, -0.036, 0.13, 0.05, 0.004)
		k.bx("m.res_wood", 0.036, 0.05, -0.05, 0.11, 0.13, 0.05, 0.004)
		k.bx(["m.neph", "m.bas", "m.res_bisc"][j], -0.036, 0.05, -0.036, 0.036, 0.15 + 0.01 * j, 0.036, 0.003, "b")
		for i in 7:
			k.tube("m.iron2", PackedVector3Array([Vector3(0.22 + 0.028 * i, 0.005, 0.10 - 0.01 * (i % 3)), Vector3(0.225 + 0.028 * i, 0.005, -0.06)]), PackedFloat32Array([0.0045, 0.002]), 5, true)
		k.bx("m.white", -0.42, 0.0, -0.06, -0.24, 0.022, 0.10, 0.004, "b")      # the stone they are ground on, the red, the paper they are tried on
		k.lathe_at("m.res_g3", V(-0.55, 0.0), PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.048, 0.030), V(0.048, 0.030), V(0.042, 0.030), V(0.036, 0.022)]), 18)
		k.lathe_at("c.maro", V(-0.55, 0.0), PackedVector2Array([V(0.040, 0.024), V(0.0, 0.028)]), 14)
		k.quad("m.parch", Vector3(-0.90, 0.002, 0.18), Vector3(-0.68, 0.002, 0.18), Vector3(-0.68, 0.002, -0.12), Vector3(-0.90, 0.002, -0.12), Vector3.UP)
		k.pop()
	k.pop()
	# where bronze ones are cast: a small furnace between two boxes of sand
	k.push(k.at(Vector3(25.65, 0, -14.25)))
	k.lathe("m.res_brick", PackedVector2Array([V(0.40, 0.0), V(0.42, 0.76), V(0.42, 0.76), V(0.24, 0.80), V(0.24, 0.80), V(0.22, 0.60)]), 24)
	k.lathe("g.res_ember", PackedVector2Array([V(0.225, 0.62), V(0.0, 0.66)]), 20)
	k.lathe("m.iron", PackedVector2Array([V(0.41, 0.36), V(0.425, 0.36), V(0.425, 0.36), V(0.427, 0.41), V(0.427, 0.41), V(0.41, 0.41)]), 24)
	k.lathe_at("m.lead", V(0.02, 0.0), PackedVector2Array([V(0.05, 0.64), V(0.075, 0.76), V(0.075, 0.76), V(0.062, 0.76), V(0.05, 0.70), V(0.0, 0.69)]), 16)
	k.sol_cyl(Vector3.ZERO, 0.43, 0.82)
	for s: float in [-1.0, 1.0]:
		_board(k, "m.res_wood", s * 1.05 - 0.42, 0.60, -0.28, s * 1.05 + 0.42, 0.66, 0.28)
		for a: float in [-0.36, 0.36]:
			_board(k, "m.res_wood", s * 1.05 + a - 0.03, 0.0, -0.24, s * 1.05 + a + 0.03, 0.60, 0.24, "tb")
		for e: Array in [[-0.30, -0.18, -0.26, 0.18], [0.26, -0.18, 0.30, 0.18], [-0.30, -0.22, 0.30, -0.18], [-0.30, 0.18, 0.30, 0.22]]:
			_board(k, "m.res_dark", s * 1.05 + float(e[0]), 0.66, e[1], s * 1.05 + float(e[2]), 0.78, e[3], "b")
		k.flat("m.days", R(s * 1.05 - 0.26, -0.18, s * 1.05 + 0.26, 0.18), 0.755)
		for j in 6:
			k.put(_stud_mark(k), k.at(Vector3(s * 1.05 - 0.17 + 0.17 * (j % 3), 0.7555, -0.07 + 0.14 * (j / 3))))
		k.sol_box(s * 1.05 - 0.42, 0.0, -0.28, s * 1.05 + 0.42, 0.78, 0.28)
	k.pop()


static func _stud_mark(k: Kit) -> String:      # what a seal leaves in the sand
	if not k.has_part("res_mark"):
		var p := k.part("res_mark", 9.0)
		p.lathe("m.res_earth", PackedVector2Array([V(0.046, 0.0), V(0.040, 0.0012), V(0.0, 0.0012)]), 14)
	return "res_mark"


# ------------------------------------------------------------------ pots, on their way through
## eight rows of forty bowls, raw, on their lips: they lie about the kiln as the roof does. Each has a stroke on its foot
static func _drying(k: Kit) -> void:
	k.push(k.at(KILN))
	var p := k.part("res_raw", 40.0)
	p.lathe("m.res_raw", PackedVector2Array([V(0.072, 0.0), V(0.063, 0.032), V(0.034, 0.055), V(0.030, 0.067), V(0.023, 0.067), V(0.019, 0.060), V(0.0, 0.060)]), 10)
	p.bx("m.res_dark", -0.0028, 0.055, -0.0175, 0.0028, 0.0606, 0.0, 0.0, "bnsew")
	var a0 := 44.0
	for i in 8:
		for j in 40:
			var az := a0 + 2.0 * (j + 0.5)
			k.put("res_raw", k.at(S.pol(4.94 + 0.27 * i, az, 0.0075), -deg_to_rad(az) + PI * 0.25 * (2.0 if i == 5 and j == 23 else 3.0)))
	# a cord round them, on pins
	var pin := k.part("res_pin", 26.0)
	pin.lathe("m.res_stone", PackedVector2Array([V(0.062, 0.0), V(0.058, 0.026), V(0.0, 0.034)]), 9)
	pin.tube("m.iron", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 0.40, 0), Vector3(0.012, 0.415, 0), Vector3(0.0, 0.43, 0), Vector3(-0.012, 0.415, 0), Vector3(0, 0.40, 0)]), 0.0045, 5)
	var at: Array = []
	for j in 7:
		at.append(S.pol(4.74, a0 - 2.0 + 14.0 * j, 0.0))
	for j in 9:
		at.append(S.pol(7.06, a0 + 82.0 - 10.5 * j, 0.0))
	for j in at.size():
		var a: Vector3 = at[j]
		var b: Vector3 = at[(j + 1) % at.size()]
		k.put("res_pin", k.at(a, j * 1.3))
		var pts := PackedVector3Array()
		for i in 7:
			var t := i / 6.0
			pts.append(a.lerp(b, t) + Vector3(0, 0.413 - 0.16 * t * (1.0 - t), 0))
		k.tube("m.rope", pts, 0.0036, 4)
	for j in 8:
		var h := PackedVector3Array()
		for az: float in [a0 - 2.0 + 10.5 * j, a0 - 2.0 + 10.5 * j + 10.6]:
			for r: float in [4.72, 7.08]:
				h.append(S.pol(r, az, 0.0))
				h.append(S.pol(r, az, 0.56))
		k.sol_hull(h)
	k.pop()


## what everybody here sits on
static func _stool(k: Kit) -> String:
	if not k.has_part("res_stool"):
		var p := k.part("res_stool", 60.0)
		p.lathe("m.res_wood", PackedVector2Array([V(0.0, 0.405), V(0.155, 0.405), V(0.168, 0.425), V(0.160, 0.452), V(0.0, 0.440)]), 14)
		for j in 3:
			var a := TAU * j / 3.0
			var d := Vector3(cos(a), 0, sin(a))
			p.tube("m.res_wood", PackedVector3Array([d * 0.205, d * 0.105 + Vector3(0, 0.41, 0)]), PackedFloat32Array([0.017, 0.022]), 5)
			var e := Vector3(cos(a + TAU / 3.0), 0, sin(a + TAU / 3.0))
			p.tube("m.res_wood", PackedVector3Array([d * 0.168 + Vector3(0, 0.15 + 0.03 * j, 0), e * 0.168 + Vector3(0, 0.15 + 0.03 * j, 0)]), 0.008, 4)
	return "res_stool"


static func _potters(k: Kit) -> void:
	k.push(k.at(Vector3(14.4, 0, LZ1), PI))      # a rack along the south wall, between two posts
	for x: float in [-2.4, -0.8, 0.8, 2.4]:
		_board(k, "m.res_wood", x - 0.035, 0.0, 0.02, x + 0.035, 2.15, 0.09, "b")
		_board(k, "m.res_wood", x - 0.035, 0.0, 0.40, x + 0.035, 2.15, 0.47, "b")
	var glz := ["m.res_cel", "m.res_brown", "m.res_g3", "m.res_bisc", "m.res_g2", "m.terra"]
	for j in 4:
		var y := 0.24 + 0.56 * j
		_board(k, "m.res_wood", -2.5, y, 0.02, 2.5, y + 0.035, 0.25)
		_board(k, "m.res_wood", -2.5, y, 0.255, 2.5, y + 0.035, 0.49)
		if j == 3:
			continue
		var x := -2.24
		var i := 0
		while x < 2.2:
			var w := int(_h(j * 17.0 + i * 3.3) * 5.0)
			var nm := _vessel(k, w, glz[int(_h(i * 5.1 + j) * 5.99)] if j != 1 else "m.res_bisc")
			var r: float = [0.11, 0.085, 0.13, 0.10, 0.075][w]
			x += r
			if _h(i * 9.7 + j * 2.0) > 0.12:
				k.put(nm, k.at(Vector3(x, y + 0.035, 0.26 + 0.05 * sin(i * 2.0)), i * 1.1))
			x += r + 0.045
			i += 1
	k.sol_box(-2.5, 0.0, 0.0, 2.5, 2.0, 0.50)
	k.pop()
	k.push(k.at(Vector3(18.9, 0, -0.35), -2.6))      # a wheel one kicks, and the clay on it
	k.lathe("m.chis", PackedVector2Array([V(0.0, 0.06), V(0.42, 0.06), V(0.42, 0.06), V(0.42, 0.15), V(0.42, 0.15), V(0.0, 0.15)]), 36)
	k.lathe("m.iron", PackedVector2Array([V(0.02, 0.0), V(0.02, 0.60), V(0.15, 0.60), V(0.15, 0.60), V(0.15, 0.625), V(0.15, 0.625), V(0.0, 0.625)]), 24)
	k.lathe("m.res_raw", PackedVector2Array([V(0.075, 0.625), V(0.080, 0.64), V(0.115, 0.70), V(0.125, 0.76), V(0.120, 0.762), V(0.108, 0.70), V(0.06, 0.65), V(0.0, 0.645)]), 28)
	_board(k, "m.res_wood", -0.55, 0.44, -0.86, 0.55, 0.50, -0.56)
	for s: float in [-0.52, 0.52]:
		_board(k, "m.res_wood", s - 0.03, 0.0, -0.86, s + 0.03, 0.62, 0.50, "b")
	_board(k, "m.res_wood", -0.55, 0.58, 0.22, 0.55, 0.62, 0.50)
	k.put(_vessel(k, 1, "m.res_brown"), k.at(Vector3(0.36, 0.62, 0.36)))
	k.sol_box(-0.56, 0.0, -0.88, 0.56, 0.74, 0.52)
	k.pop()
	# wood for the stove
	k.push(k.at(Vector3(FX0, 0, -3.4), PI * 0.5))      # (its x runs north, its z into the room)
	for s: float in [-1.16, 1.16]:
		_board(k, "m.res_dark", s - 0.04, 0.0, 0.05, s + 0.04, 1.02, 0.12, "b")
		_board(k, "m.res_dark", s - 0.04, 0.0, 0.42, s + 0.04, 1.02, 0.49, "b")
	var y := 0.0
	for r in 8:
		var x := -1.06 + 0.055 * (r % 2)
		while x < 1.09 - 0.02 * r:
			if r < 7 or _h(x * 13.0) > 0.4:
				k.put(_log(k, int(_h(x * 7.0 + r) * 2.99)), k.at(Vector3(x, 0.056 + 0.098 * r, 0.27 + 0.03 * sin(x * 40.0 + r))) * Transform3D(Basis(Vector3.BACK, _h(x + r * 3.0) * 6.0), Vector3.ZERO))
			x += 0.112
		y += 0.098
	k.sol_box(-1.2, 0.0, 0.0, 1.2, 0.86, 0.55)
	k.pop()


static func _log(k: Kit, w: int) -> String:      # (lies along z)
	var nm := "res_log_%d" % w
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		var a0: float = [0.0, 0.3, 1.0][w]
		var span: float = [TAU, PI * 1.1, PI * 0.72][w]
		var L := 0.24
		p.lathe("m.bark", PackedVector2Array([V(0.054, -L), V(0.056, 0.0), V(0.054, L)]), 9, a0, a0 + span)
		for s: float in [-1.0, 1.0]:
			var pts := PackedVector3Array()
			for j in 8:
				var a := a0 + span * j / (8.0 if w == 0 else 7.0)
				pts.append(Vector3(cos(a) * 0.054, s * L, sin(a) * 0.054))
			p.face("m.pale", pts, Vector3(0, s, 0))
		if w > 0:
			var a := Vector3(cos(a0) * 0.054, 0, sin(a0) * 0.054)
			var b := Vector3(cos(a0 + span) * 0.054, 0, sin(a0 + span) * 0.054)
			var n := Vector3(b.z - a.z, 0, a.x - b.x).normalized()
			n = -n if n.dot(Vector3(cos(a0 + span * 0.5), 0, sin(a0 + span * 0.5))) > 0.0 else n
			p.quad("m.pale", a + Vector3(0, -L, 0), b + Vector3(0, -L, 0), b + Vector3(0, L, 0), a + Vector3(0, L, 0), n)
		p.pop()
	return nm


static func _vessel(k: Kit, w: int, key: String) -> String:
	var nm := "res_v%d_%s" % [w, key]
	if not k.has_part(nm):
		var p := k.part(nm, 24.0)
		var prof: Array = [
			[V(0.0, 0.0), V(0.05, 0.0), V(0.05, 0.0), V(0.105, 0.05), V(0.11, 0.09), V(0.11, 0.09), V(0.104, 0.09), V(0.09, 0.05), V(0.0, 0.012)],
			[V(0.0, 0.0), V(0.05, 0.0), V(0.05, 0.0), V(0.082, 0.09), V(0.080, 0.17), V(0.045, 0.225), V(0.05, 0.25), V(0.05, 0.25), V(0.042, 0.25), V(0.036, 0.22), V(0.0, 0.2)],
			[V(0.0, 0.0), V(0.075, 0.0), V(0.075, 0.0), V(0.12, 0.10), V(0.125, 0.19), V(0.09, 0.27), V(0.075, 0.28), V(0.085, 0.30), V(0.085, 0.30), V(0.072, 0.30), V(0.06, 0.27), V(0.0, 0.25)],
			[V(0.0, 0.0), V(0.04, 0.0), V(0.04, 0.0), V(0.035, 0.015), V(0.095, 0.045), V(0.10, 0.055), V(0.10, 0.055), V(0.093, 0.055), V(0.0, 0.025)],
			[V(0.0, 0.0), V(0.048, 0.0), V(0.048, 0.0), V(0.066, 0.05), V(0.070, 0.12), V(0.070, 0.12), V(0.064, 0.12), V(0.058, 0.05), V(0.0, 0.02)]][w]
		p.lathe(key, PackedVector2Array(prof), 20)
		if key != "m.res_bisc" and key != "m.terra" and w < 3:      # (every one of them has been in pieces)
			var pts := PackedVector3Array()
			for j in 6:
				var t := j / 5.0
				var a := 0.4 + 1.1 * t + 0.18 * sin(j * 2.3)
				var q := (prof[2] as Vector2).lerp(prof[3], t)
				pts.append(Vector3(cos(a) * (q.x + 0.0005), q.y, sin(a) * (q.x + 0.0005)))
			p.tube("m.gilt", pts, 0.0016, 4)
	return nm


# ------------------------------------------------------------------ MENDERS OF BOOKS: ten low vaults on four pillars, and a yard
const BX := [-27.0, -21.0, -15.0, -9.0, -3.0]
const SPRING := 1.9
const RI := 3.3

static func _books(k: Kit, z: Variant) -> void:
	k.flat("f.res_oak", R(LX0, 2.6, LX1, 17.0), 0.0)
	k.sol_floor(R(LX0 - 0.6, 1.8, LX1 + 0.8, 17.9), 0.0, 0.5)
	var north := M.Flat.new(V(LX0, 2.6), V(LX1, 2.6), V(-15, 9))
	var south := M.Flat.new(V(LX0, 17.0), V(LX1, 17.0), V(-15, 9))
	var west := M.Flat.new(V(LX0, 2.6), V(LX0, 17.0), V(-15, 9))
	var east := M.Flat.new(V(LX1, 2.6), V(LX1, 17.0), V(-15, 9))
	var a := {"s": 15.0, "w": 2.4, "h": 3.2, "rise": 1.76}
	M.wall(k, "m.lime", north, 0.8, 0.0, 5.4, [a], {"revkey": "m.lime", "sillkey": "m.hone"})
	M.band(k, "m.res_wood", north, a, 0.0, 0.18, -0.05, 0.0)
	M.wall(k, "m.lime", west, 0.6, 0.0, 5.4, [], {})
	M.wall(k, "m.lime", east, 0.8, 0.0, 5.4, [], {})
	var ops: Array = []
	for x: float in BX:
		ops.append({"s": x - LX0, "w": 3.2, "h": 2.35, "y": 0.92, "rise": 1.9, "shut": true, "trim": ["m.res_wood", 0.14, 0.035, true], "frame": ["m.res_wood", 0.09, 0.09, 0.50]})
	M.wall(k, "m.lime", south, 0.9, 0.0, 5.4, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	for x: float in BX:      # their bars: three uprights and a rail
		for dx: float in [-0.8, 0.0, 0.8]:
			_board(k, "m.res_wood", x + dx - 0.028, 0.95, 17.46, x + dx + 0.028, 0.92 + 2.35 - 1.9 * pow(dx / 1.6, 2.0), 17.54, "tb")
		_board(k, "m.res_wood", x - 1.58, 1.62, 17.465, x + 1.58, 1.67, 17.535, "ew")
	for run: M.Run in [north, west, east]:
		P.mould(k, "m.hone", run, 0.0, P.skirting(0.24, 0.05), [V(13.55, 16.45)] if run == north else [])
	P.mould(k, "m.hone", south, 0.0, P.skirting(0.24, 0.05))
	# the vaults: where two barrels meet
	for x: float in BX:
		for zc: float in [6.2, 13.4]:
			for e: float in [-1.0, 1.0]:
				_web(k, Vector3(x, SPRING, zc), 3.0, 3.6, e, false)
				_web(k, Vector3(x, SPRING, zc), 3.6, 3.0, e, true)
	for x: float in [-24.0, -18.0, -12.0, -6.0]:
		for zc: float in [6.2, 13.4]:
			M.rib(k, "m.res_stone", Vector3(x, SPRING, zc), Vector3(0, 0, 1), 6.62, RI - 0.13, 0.34, 0.24, {"solid": false, "n": 26})
		k.push(k.at(Vector3(x, 0, 9.8)))
		k.lathe("m.res_stone", PackedVector2Array([V(0.40, 0.0), V(0.40, 0.10), V(0.40, 0.10), V(0.33, 0.16), V(0.33, 0.20), V(0.27, 0.26), V(0.245, 0.34), V(0.255, 0.90), V(0.235, 1.40), V(0.235, 1.40), V(0.265, 1.42), V(0.265, 1.46), V(0.235, 1.48), V(0.235, 1.48), V(0.27, 1.60), V(0.36, 1.74)]), 28)
		k.prism("m.res_stone", PackedVector2Array([V(-0.31, -0.26), V(-0.26, -0.31), V(0.26, -0.31), V(0.31, -0.26), V(0.31, 0.26), V(0.26, 0.31), V(-0.26, 0.31), V(-0.31, 0.26)]), 1.70, 1.93, {"bot": true})
		k.sol_cyl(Vector3.ZERO, 0.28, 1.93)
		k.sol_cyl(Vector3.ZERO, 0.40, 0.16)
		k.pop()
		for zz: float in [2.6, 17.0]:
			var s := 1.0 if zz < 9.0 else -1.0
			k.taper("m.res_stone", R(x - 0.13, minf(zz, zz + s * 0.06), x + 0.13, maxf(zz, zz + s * 0.06)), 1.52, R(x - 0.22, minf(zz, zz + s * 0.30), x + 0.22, maxf(zz, zz + s * 0.30)), 1.93, {"bot": true})
	for x: float in BX:
		M.rib(k, "m.res_stone", Vector3(x, SPRING, 9.8), Vector3.RIGHT, 5.42, RI - 0.13, 0.34, 0.24, {"solid": false, "n": 24})
	for x: float in [LX0, LX1]:
		var s := 1.0 if x < -9.0 else -1.0
		k.taper("m.res_stone", R(minf(x, x + s * 0.06), 9.67, maxf(x, x + s * 0.06), 9.93), 1.52, R(minf(x, x + s * 0.30), 9.58, maxf(x, x + s * 0.30), 10.02), 1.93, {"bot": true})
	_yard(k)
	_sheets(k, z)
	_binders(k)
	_painting(k)
	_long_book(k)


## a quarter of a groined bay: of a barrel `a` to either side of its middle and RI high, that runs on toward `e`, what is left where the other one cuts it off at the diagonals (b: half
## the bay the way it runs). Limed over boards: one still sees them, along the barrel
static func _web(k: Kit, c: Vector3, a: float, b: float, e: float, turned: bool) -> void:
	var n := 24
	var m := 4
	var pos: Array = []
	var nor: Array = []
	var uv: Array = []
	var arc := 0.0
	var last := V(-a, 0.0)
	for j in n + 1:
		var u := -1.0 + 2.0 * j / n
		var here := V(a * u, RI * (1.0 - u * u))
		arc += here.distance_to(last)
		last = here
		var nn := V(-2.0 * RI * u / a, -1.0).normalized()
		for i in m + 1:
			var w := e * b * lerpf(absf(u), 1.0, float(i) / m)
			pos.append(c + (Vector3(w, here.y, here.x) if turned else Vector3(here.x, here.y, w)))
			nor.append(Vector3(0, nn.y, nn.x) if turned else Vector3(nn.x, nn.y, 0))
			uv.append(V(w + c.x * 0.37, arc + c.z))
	for j in n:
		for i in m:
			var p := j * (m + 1) + i
			var q := p + m + 1
			M.q4(k, "m.res_vault", [pos[p], pos[q], pos[q + 1], pos[p + 1]], [nor[p], nor[q], nor[q + 1], nor[p + 1]], [uv[p], uv[q], uv[q + 1], uv[p + 1]])


## the colour of every ten years
static func leaf_x(i: float) -> float:      # (0, this year's, is the easternmost)
	return (-1.15 - 0.3175 * i) if i < 40.0 else (-16.15 - 0.3175 * (i - 40.0))


static func _sheets(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var hw := 0.145
	var strip := func(q: Kit, id: float, x: float, zz: float, w: float, y1: float, h: float) -> void:
		for e: float in [1.0]:
			for i in 3:
				for j in 5:
					var a := V(-1.0 + 2.0 * i / 3.0, h * j / 5.0)
					var b := V(-1.0 + 2.0 * (i + 1) / 3.0, h * (j + 1) / 5.0)
					var p: Array = [Vector3(x + a.x * w, y1 - b.y, zz), Vector3(x + b.x * w, y1 - b.y, zz), Vector3(x + b.x * w, y1 - a.y, zz), Vector3(x + a.x * w, y1 - a.y, zz)]
					var n := Vector3(0, 0, e)
					var u0 := id + 0.4995 + 0.4990 * a.x
					var u1 := id + 0.4995 + 0.4990 * b.x
					M.q4(q, "m.res_leaf", p, [n, n, n, n], [V(u0, b.y), V(u1, b.y), V(u1, a.y), V(u0, a.y)])
	for i in 80:
		var x := leaf_x(i)
		strip.call(k, float(i), x, LINE_Z, hw, 1.97, 0.52)
		for s: float in [-0.09, 0.09]:
			k.bx("m.pale", x + s - 0.006, 1.925, LINE_Z - 0.010, x + s + 0.006, 1.99, LINE_Z + 0.010)
	for q: Array in [[LX0, -15.9], [-14.1, LX1]]:
		k.tube("m.rope", PackedVector3Array([Vector3(q[0], 1.975, LINE_Z), Vector3(q[1], 1.975, LINE_Z)]), 0.005, 5, true)
	for x: float in [-15.9, -14.1]:      # it ends at two posts, one at either side of the way through
		_board(k, "m.res_wood", x - 0.035, 0.0, LINE_Z - 0.035, x + 0.035, 2.08, LINE_Z + 0.035, "b")
		k.lathe_at("m.hone", V(x, LINE_Z), PackedVector2Array([V(0.17, 0.0), V(0.17, 0.05), V(0.17, 0.05), V(0.06, 0.09), V(0.0, 0.09)]), 20)
		k.sol_cyl(Vector3(x, 0, LINE_Z), 0.10, 2.05)
	for q: Array in [[leaf_x(39.0) - 0.16, leaf_x(0.0) + 0.16], [leaf_x(79.0) - 0.16, leaf_x(40.0) + 0.16]]:
		k.sol_box(q[0], 1.38, LINE_Z - 0.02, q[1], 2.0, LINE_Z + 0.02)
	for x: float in [-26.0, -21.0, -9.0, -4.0]:
		k.tube("m.rope", PackedVector3Array([Vector3(x, 1.98, LINE_Z), Vector3(x, 5.05, LINE_Z)]), 0.003, 4)
	# one leaf, to hold against them: it is the colour of the five hundred and thirtieth year back
	var own := Kit.new()
	strip.call(own, 53.0, 0.0, 0.0, 0.085, 0.0, 0.30)
	var leaf: Node3D = z.mover("Leaf", own, Transform3D(Basis.IDENTITY, Vector3(-15, 1.86, LINE_Z)))
	leaf.visible = false
	var st := {"t": 0.0, "i": 0, "side": 1.0}
	var u: Dictionary = z.use(Vector3(-13.6, 1.55, LINE_Z), "Hold the leaf against the line", func(_c: Variant = null) -> bool:
		var me: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var i := int(st["i"])
		var side := 1.0 if me.z > LINE_Z else -1.0
		leaf.transform = Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(leaf_x(i), 1.80, LINE_Z + side * 0.035))
		leaf.visible = true
		st["t"] = 6.0
		host.call("sound", "paper", z.transform * leaf.position, 0.5)
		var says := "Held against the line it is a brown stain. The year it is from lies farther west." if i < 45 else "Nearly. The edge still shows." if absi(i - 53) < 9 and i != 53 else "It shines there like a tooth. One has gone past it, toward the first years."
		if i == 53:
			says = "It is gone. There is the line, and a hand, and nothing between them.\n\nThe patch will be made from that sheet."
			host.call("set_flag", "res.leaf")
		elif i in [51, 52, 54, 55]:
			says = "Where the leaf is one can only tell by its shadow."
		host.call("toast", "Sheet %s" % _nth(i + 1), says, 6.0)
		return true, {"id": "leaf", "name": "Eighty sheets on a line", "sub": "It has a hole, and wants a patch of its own colour", "reach": 1.5, "wide": 1.0, "box": [-14.0, 1.42, LINE_Z - 0.05, -1.0, 2.0, LINE_Z + 0.05]})
	z.tick(func(dt: float) -> void:
		var me: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(me.z - LINE_Z) < 3.0 and me.x < 0.5 and me.x > -30.5 and absf(me.y) < 1.0:
			var i := clampi(roundi((-1.15 - me.x) / 0.3175), 0, 39) if me.x > -15.0 else clampi(40 + roundi((-16.15 - me.x) / 0.3175), 40, 79)
			st["i"] = i
			u["p"] = Vector3(leaf_x(i), 1.55, LINE_Z)
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) <= 0.0:
				leaf.visible = false)


static func _nth(n: int) -> String:
	var a := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	var b := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty"]
	return a[n] if n < 20 else (b[n / 10] + ("-" + str(a[n % 10]) if n % 10 else ""))


# what lies on the binders' tables
static func _binders(k: Kit) -> void:
	for x: float in SEWING:
		k.put(P.table(k, 3.0, 1.1, {"key": "m.res_wood", "top": "m.res_bench"}), k.at(Vector3(x, 0, TABLE_Z)))
		k.sol_box(x - 1.5, 0.0, TABLE_Z - 0.55, x + 1.5, 0.76, TABLE_Z + 0.55)
	for i in 3:
		var x: float = SEWING[i]
		for e: float in [-1.0, 1.0]:
			k.push(k.at(Vector3(x + 0.72 * e, 0.76, TABLE_Z + 0.24 * e), 0.0 if e > 0.0 else PI))
			_frame(k, i * 2 + (1 if e > 0.0 else 0))
			k.pop()
		k.put(_vessel(k, 4, "m.res_g3"), k.at(Vector3(x + 0.05, 0.76, TABLE_Z - 0.10)))
		k.tube("m.res_wood", PackedVector3Array([Vector3(x + 0.05, 0.80, TABLE_Z - 0.10), Vector3(x + 0.12, 1.02, TABLE_Z - 0.06)]), 0.006, 6, true)
		for j in 3:
			k.lathe_at("c.white", V(x - 0.20 + 0.10 * j, TABLE_Z + 0.36), PackedVector2Array([V(0.0, 0.76), V(0.020, 0.76), V(0.024, 0.79), V(0.020, 0.82), V(0.0, 0.82)]), 12)
	# the fourth: a leaf with a hole in it, in a tray of water with a floor of reeds; pulp is poured in, and stays where the water runs away: in the hole
	k.push(k.at(Vector3(-3.0, 0.76, TABLE_Z)))
	for q: Array in [[-0.46, -0.36, 0.46, -0.32], [-0.46, 0.32, 0.46, 0.36], [-0.50, -0.36, -0.46, 0.36], [0.46, -0.36, 0.50, 0.36]]:
		_board(k, "m.res_wood", q[0], 0.0, q[1], q[2], 0.11, q[3], "b")
	k.flat("m.reed", R(-0.46, -0.32, 0.46, 0.32), 0.045)
	k.flat("water", R(-0.46, -0.32, 0.46, 0.32), 0.075)
	var o := PackedVector2Array()
	var hole := PackedVector2Array()
	for j in 40:
		var a := TAU * j / 40.0
		var d := V(cos(a), sin(a))
		var f := 1.0 / maxf(absf(d.x) / 0.30, absf(d.y) / 0.21)
		o.append(d * (f - 0.004 * _h(j)) )
		hole.append(V(0.07, -0.02) + d * (0.070 + 0.022 * sin(a * 3.0 + 1.0) + 0.012 * sin(a * 7.0)))
	k.band("m.res_paper", o, hole, 0.0605, true)
	k.put(_vessel(k, 0, "m.res_g3"), k.at(Vector3(0.78, 0, -0.18)))
	k.put(_vessel(k, 0, "m.res_cel"), k.at(Vector3(0.86, 0, 0.14)))
	for q: Array in [[0.78, -0.18], [0.86, 0.14]]:
		k.lathe_at("m.res_paper", V(q[0], q[1]), PackedVector2Array([V(0.096, 0.070), V(0.0, 0.072)]), 18)
	k.lathe_at("m.reed", V(-0.80, 0.08), PackedVector2Array([V(0.0, 0.004), V(0.12, 0.004), V(0.135, 0.05), V(0.128, 0.05), V(0.11, 0.012), V(0.0, 0.012)]), 22)
	k.pop()
	# two presses with wooden screws, against the west wall; in one of them a year's letters
	for zz: float in [12.0, 15.0]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-29.35, 0, zz)))
		_press(k, 0.18 if zz < 13.0 else 0.42)
		k.pop()
	# paper and cloth, on the east wall
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(LX1, 0, 13.1)))      # (its x runs south, its z into the room)
	for s: float in [-2.3, -0.02, 2.26]:
		_board(k, "m.res_wood", s, 0.0, 0.0, s + 0.05, 2.02, 0.62, "nb")
	for y: float in [0.12, 0.56, 1.00, 1.44, 1.97]:
		_board(k, "m.res_wood", -2.3, y, 0.0, 2.31, y + 0.035, 0.62, "n")
	k.quad("m.res_dark", Vector3(-2.3, 0, 0.01), Vector3(2.3, 0, 0.01), Vector3(2.3, 2, 0.01), Vector3(-2.3, 2, 0.01), Vector3.BACK)
	for r in 4:
		for c in 3:
			var h := 0.06 + 0.26 * _h(r * 5.0 + c * 3.3)
			k.bx(["m.parch", "m.res_paper", "m.parch"][(r + c) % 3], 0.14 + 0.72 * c, 0.155 + 0.44 * r, 0.06, 0.72 + 0.72 * c, 0.155 + 0.44 * r + h, 0.58, 0.004, "b")
		for c in 4:
			var y := 0.155 + 0.44 * r + 0.055
			for j in 3:
				if _h(r * 9.0 + c * 4.0 + j) > 0.18:
					k.push(k.at(Vector3(-2.10 + 0.52 * c + 0.13 * (j % 2) + 0.03, y + (0.10 if j == 2 else 0.0), 0.06)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
					k.lathe(["c.maro", "c.saff", "c.grey", "c.white", "c.wool"][(r * 2 + c + j) % 5], PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.055, 0.0), V(0.055, 0.50), V(0.055, 0.50), V(0.012, 0.505), V(0.0, 0.50)]), 14)
					k.pop()
	k.sol_box(-2.3, 0.0, 0.0, 2.31, 2.0, 0.62)
	k.pop()
	# along the north wall, what is to be done, and has been waiting
	for q: Array in [[-27.0, 11], [-21.0, 12], [-9.0, 13], [-3.0, 14]]:
		k.push(k.at(Vector3(q[0], 0, 2.6)))
		P.pecha_rack(k, 4.6, 2.30, {"d": 0.40, "key": "m.res_dark", "base": 0.34, "cell": [0.46, 0.30], "seed": q[1], "gaps": 0.20})
		k.pop()
	# the vat, the mould, and a stack of new sheets under a stone
	k.push(k.at(Vector3(-21.0, 0, 9.0)))
	for q: Array in [[-0.80, -0.50, 0.80, -0.44], [-0.80, 0.44, 0.80, 0.50], [-0.80, -0.44, -0.74, 0.44], [0.74, -0.44, 0.80, 0.44]]:
		_board(k, "m.res_wood", q[0], 0.0, q[1], q[2], 0.82, q[3], "b")
	for y: float in [0.14, 0.62]:
		for q: Array in [[-0.815, -0.515, 0.815, -0.50], [-0.815, 0.50, 0.815, 0.515], [-0.815, -0.5, -0.80, 0.5], [0.80, -0.5, 0.815, 0.5]]:
			k.bx("m.iron", q[0], y, q[1], q[2], y + 0.05, q[3])
	k.flat("m.res_pulp", R(-0.74, -0.44, 0.74, 0.44), 0.68)
	k.push(k.at(Vector3(0.10, 0.83, 0.0), 0.18))
	for q: Array in [[-0.36, -0.25, 0.36, -0.22], [-0.36, 0.22, 0.36, 0.25], [-0.36, -0.22, -0.33, 0.22], [0.33, -0.22, 0.36, 0.22]]:
		_board(k, "m.res_dark", q[0], 0.0, q[1], q[2], 0.025, q[3])
	k.quad("m.reed", Vector3(-0.33, 0.012, 0.22), Vector3(0.33, 0.012, 0.22), Vector3(0.33, 0.012, -0.22), Vector3(-0.33, 0.012, -0.22), Vector3.UP)
	for e: float in [-0.7, 0.7]:
		_board(k, "m.res_wood", e * 0.5 - 0.02, -0.014, -0.52, e * 0.5 + 0.02, 0.0, 0.52)
	k.pop()
	k.sol_box(-0.82, 0.0, -0.52, 0.82, 0.86, 0.52)
	k.pop()
	k.push(k.at(Vector3(-22.75, 0, 9.05), 0.06))
	_board(k, "m.res_wood", -0.42, 0.0, -0.30, 0.42, 0.10, 0.30)
	for j in 11:
		k.bx("c.white" if j % 2 else "m.parch", -0.37 + 0.006 * _h(j), 0.10 + 0.022 * j, -0.26, 0.37, 0.10 + 0.022 * (j + 1), 0.26 - 0.006 * _h(j * 2.0), 0.004, "b")
	k.bx("m.chis", -0.20, 0.342, -0.15, 0.19, 0.50, 0.16, 0.03)
	k.sol_box(-0.42, 0.0, -0.30, 0.42, 0.50, 0.30)
	k.pop()


## a painting as high as a door, on its face; its back is being given new paper, and its head has been turned over to see whether anything came through
static func _painting(k: Kit) -> void:
	k.push(k.at(Vector3(-9.0, 0, 8.36)))
	k.put(P.table(k, 3.3, 2.1, {"key": "m.res_wood", "top": "m.res_bench", "h": 0.72}), k.at(Vector3.ZERO))
	k.sol_box(-1.65, 0.0, -1.05, 1.65, 0.74, 1.05)
	k.push(k.at(Vector3(0, 0.72, 0)))
	var w := 0.95
	k.flat("m.res_back", R(-1.42, -w, 0.74, w), 0.0035)
	var prof: Array = [V(0.72, 0.0045), V(0.755, 0.014), V(0.782, 0.042), V(0.782, 0.076), V(0.755, 0.102), V(0.70, 0.112), V(0.58, 0.098), V(0.42, 0.062), V(0.27, 0.030), V(0.14, 0.012), V(0.06, 0.0085)]
	var run := PackedFloat32Array([0.0])
	for j in prof.size() - 1:
		run.append(run[j] + (prof[j] as Vector2).distance_to(prof[j + 1]))
	var L := run[run.size() - 1]
	for j in prof.size() - 1:
		var a: Vector2 = prof[j]
		var b: Vector2 = prof[j + 1]
		var n0 := V(b.y - a.y, a.x - b.x).normalized()
		n0 = n0 if (j < 3 and n0.x > 0.0) or (j >= 3 and n0.y > 0.0) else -n0
		var n := Vector3(n0.x, n0.y, 0)
		for i in 4:
			var z0 := lerpf(-w, w, i / 4.0)
			var z1 := lerpf(-w, w, (i + 1) / 4.0)
			var lift := 0.010 * sin(i * 1.9) * smoothstep(0.5, 0.2, a.x)
			var l1 := 0.010 * sin((i + 1) * 1.9) * smoothstep(0.5, 0.2, a.x)
			M.q4(k, "m.res_than", [Vector3(a.x, a.y + maxf(lift, 0.0), z0), Vector3(b.x, b.y + maxf(lift, 0.0), z0), Vector3(b.x, b.y + maxf(l1, 0.0), z1), Vector3(a.x, a.y + maxf(l1, 0.0), z1)], [n, n, n, n], [V(w - z0, L - run[j]), V(w - z0, L - run[j + 1]), V(w - z1, L - run[j + 1]), V(w - z1, L - run[j])])
	# where it was folded for two hundred years: strips of new paper, and one patch as large as a hand
	var rn := RandomNumberGenerator.new()
	rn.seed = 77
	for q: Array in [[-1.10, -0.40, 0.62, 0.0], [-1.10, 0.34, 0.70, 0.03], [-0.62, -0.60, 0.50, -0.02], [-0.62, 0.10, 0.66, 0.02], [-0.62, 0.70, 0.40, 0.0], [-0.14, -0.28, 0.72, 0.02], [-0.14, 0.52, 0.60, -0.03], [-0.86, 0.02, 0.42, 1.55], [-0.36, 0.44, 0.46, 1.60], [-0.38, -0.50, 0.38, 1.52]]:
		k.push(k.at(Vector3(q[0], 0.0042, q[1]), q[3]))
		k.bx("m.res_paper", -0.032, 0.0, -float(q[2]) * 0.5, 0.032, 0.0011, float(q[2]) * 0.5, 0.0, "b")
		k.pop()
	k.push(k.at(Vector3(-1.22, 0.0042, 0.72), 0.2))
	k.bx("m.res_paper", -0.11, 0.0, -0.08, 0.10, 0.0012, 0.09, 0.0, "b")
	k.pop()
	for q: Array in [[-1.30, -0.84], [-1.30, 0.86], [-0.50, -0.86], [0.30, -0.86], [0.24, 0.88], [-0.46, 0.87]]:      # stones hold it down
		k.lathe_at("m.res_stone", V(q[0], q[1]), PackedVector2Array([V(0.050, 0.0045), V(0.064, 0.022), V(0.050, 0.046), V(0.0, 0.052)]), 11)
	for j in 2:      # brushes as broad as a hand, and the paste
		k.push(k.at(Vector3(1.10 + 0.16 * j, 0.0, 0.30 - 0.10 * j), 0.35 - 0.5 * j))
		k.bx("m.pale", -0.060, 0.004, -0.10, 0.060, 0.018, 0.0, 0.004, "b")
		k.bx("m.pale", -0.016, 0.005, 0.0, 0.016, 0.017, 0.15, 0.004, "b")
		k.bx("c.white", -0.058, 0.004, -0.155, 0.058, 0.016, -0.10, 0.003, "b")
		k.pop()
	k.put(_vessel(k, 0, "m.res_cel"), k.at(Vector3(1.30, 0, -0.42)))
	k.lathe_at("m.res_pulp", V(1.30, -0.42), PackedVector2Array([V(0.094, 0.066), V(0.0, 0.068)]), 16)
	for j in 5:      # strips, cut and waiting
		k.bx("m.res_paper", 1.02 + 0.075 * j, 0.0, -0.96 + 0.01 * _h(j), 1.085 + 0.075 * j, 0.0014, -0.62, 0.0, "b")
	k.pop()
	k.pop()
	# what falls when one cuts
	rn.seed = 1207
	for c: Array in [[-27.0, 12.0, 14], [-21.0, 12.0, 16], [-9.0, 12.1, 12], [-9.0, 9.9, 16], [-28.6, 13.6, 14], [-3.0, 12.2, 8]]:
		for j in int(c[2]):
			var p := V(float(c[0]) + rn.randfn(0.0, 0.95), float(c[1]) + rn.randfn(0.0, 0.42))
			if p.x < LX0 + 0.2 or p.x > LX1 - 0.2:
				continue
			var s := rn.randf_range(0.02, 0.055)
			k.push(k.at(Vector3(p.x, 0.0035 + 0.0008 * (j % 4), p.y), rn.randf() * TAU))
			k.flat("m.res_paper" if j % 3 else "m.parch", PackedVector2Array([V(-s, -s * 0.4), V(s * rn.randf_range(0.6, 1.8), -s * 0.5), V(s * 1.1, s * 0.4), V(-s * 0.7, s * 0.5)]), 0.0)
			k.pop()


## the horizon as it is from the roof, right round, on one strip of paper in seventy-two leaves, stood up down the middle of the room: sixty are open, the last twelve still shut. What it shows
## depends on where one is going (ls_restore_fold). One leaf is new; the one it is for lies beside it
const BOOK := Vector3(-15.0, 0.765, 8.05)      # its first fold, on the bench
const LEAF := Vector2(0.20, 0.42)
const NEW_LEAF := 26
static func _long_book(k: Kit) -> void:
	# boards on trestles, for as long as it takes
	var z0 := BOOK.z - 0.30
	var z1 := BOOK.z + 6.95
	for j in 3:
		_board(k, "m.res_bench", BOOK.x - 0.42 + 0.282 * j, 0.71, z0 + 0.02 * (j % 2), BOOK.x - 0.42 + 0.282 * j + 0.276, 0.755, z1 - 0.03 * ((j + 1) % 2))
	for j in 5:
		var zz := lerpf(z0 + 0.38, z1 - 0.38, j / 4.0)
		_board(k, "m.res_wood", BOOK.x - 0.40, 0.63, zz - 0.045, BOOK.x + 0.40, 0.71, zz + 0.045)
		for e: float in [-1.0, 1.0]:
			for f: float in [-1.0, 1.0]:
				_spar(k, "m.res_wood", Vector3(BOOK.x + e * 0.30, 0.635, zz + f * 0.02), Vector3(BOOK.x + e * 0.38, 0.0, zz + f * 0.22), 0.045, 0.045)
			_board(k, "m.res_wood", BOOK.x + e * 0.345 - 0.012, 0.24, zz - 0.150, BOOK.x + e * 0.345 + 0.012, 0.285, zz + 0.150)
	k.sol_box(BOOK.x - 0.42, 0.0, z0, BOOK.x + 0.42, 0.755, z1)
	k.bx("c.wool", BOOK.x - 0.20, 0.755, z0 + 0.06, BOOK.x + 0.20, 0.7605, z1 - 0.09, 0.0, "b")
	# the folds: every leaf is as broad as the next, so where one is opened wider the bench gets shorter
	var at := PackedVector2Array()
	var zc := BOOK.z
	var last := 0.0
	for i in 73:
		var open_ := i <= 60
		var x := (0.0865 + (0.010 * (_h(i * 1.7) - 0.5) if open_ else 0.013)) * (-1.0 if i % 2 == 0 else 1.0)
		if open_:
			x += 0.030 * sin(i * 0.11 + 0.6)
		else:
			x += 0.030 * sin(60 * 0.11 + 0.6)
		if i > 0:
			zc += sqrt(maxf(LEAF.x * LEAF.x - (x - last) * (x - last), 0.0001))
		at.append(V(x, zc))
		last = x
	for i in 72:
		var a := at[i]
		var b := at[i + 1]
		var n := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
		var y0 := BOOK.y
		var y1 := BOOK.y + LEAF.y
		var X := BOOK.x
		M.q4(k, "m.res_fold", [Vector3(X + a.x, y0, a.y), Vector3(X + b.x, y0, b.y), Vector3(X + b.x, y1, b.y), Vector3(X + a.x, y1, a.y)], [n, n, n, n], [V(i + 0.0005, 0.0), V(i + 0.9995, 0.0), V(i + 0.9995, LEAF.y), V(i + 0.0005, LEAF.y)])
	# its two boards: the first stands open like a door, the last leans on what is still shut
	for q: Array in [[at[0], 0.10, -1.0], [at[72], PI * 0.5, 1.0]]:
		var p: Vector2 = q[0]
		var way := V(1.0 if p.x < 0.0 else -1.0, 0)
		var ang: float = q[1]
		var d := V(way.x * sin(ang), float(q[2]) * cos(ang)).normalized()
		k.push(Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(d.x, 0, d.y).cross(Vector3.UP)), Vector3(BOOK.x + p.x, BOOK.y - 0.004, p.y + 0.010 * float(q[2]))))
		k.bx("c.maro", -0.004, 0.0, -0.006, LEAF.x + 0.008, LEAF.y + 0.010, 0.006, 0.002)
		k.pop()
	# the box it lives in, and the lid
	k.push(k.at(Vector3(BOOK.x + 0.06, 0.755, z1 - 0.24), 0.14))
	for q: Array in [[-0.245, -0.125, 0.245, -0.111], [-0.245, 0.111, 0.245, 0.125], [-0.245, -0.111, -0.231, 0.111], [0.231, -0.111, 0.245, 0.111]]:
		_board(k, "m.res_dark", q[0], 0.0, q[1], q[2], 0.205, q[3], "b")
	k.flat("c.wool", R(-0.231, -0.111, 0.231, 0.111), 0.012)
	k.push(Transform3D(Basis(Vector3.RIGHT, -1.02), Vector3(0.03, 0.006, -0.262)))
	_board(k, "m.res_dark", -0.252, 0.0, -0.132, 0.252, 0.014, 0.132)
	k.pop()
	k.pop()
	# stones, that it may stay as it stands
	for q: Array in [[-0.145, 0.62], [0.150, 1.71], [-0.150, 2.42], [0.140, 3.93], [-0.140, 4.70], [0.150, 5.36]]:
		k.lathe_at("m.res_stone", V(BOOK.x + float(q[0]), BOOK.z + float(q[1])), PackedVector2Array([V(0.036, 0.7605), V(0.048, 0.775), V(0.038, 0.794), V(0.0, 0.799)]), 11)
	# by the new leaf: paste, a brush, a bone, a pencil; and the old leaf, of which the worms have left the edges
	var w := BOOK.z + 2.62
	k.put(_vessel(k, 0, "m.res_cel"), Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3(BOOK.x + 0.315, 0.755, w - 0.36)))
	k.lathe_at("m.res_pulp", V(BOOK.x + 0.315, w - 0.36), PackedVector2Array([V(0.058, 0.7965), V(0.0, 0.798)]), 14)
	k.push(k.at(Vector3(BOOK.x + 0.335, 0.755, w - 0.10), 0.22))
	k.bx("m.pale", -0.022, 0.003, -0.05, 0.022, 0.012, 0.02, 0.003, "b")
	k.bx("m.pale", -0.007, 0.004, 0.02, 0.007, 0.011, 0.13, 0.003, "b")
	k.bx("c.white", -0.021, 0.003, -0.085, 0.021, 0.011, -0.05, 0.002, "b")
	k.pop()
	k.push(k.at(Vector3(BOOK.x + 0.275, 0.755, w + 0.10), -0.5))
	k.bx("c.white", -0.009, 0.0, -0.08, 0.009, 0.005, 0.08, 0.002, "b")
	k.bx("m.black", 0.030, 0.0, -0.07, 0.036, 0.006, 0.07, 0.001, "b")
	k.pop()
	k.push(k.at(Vector3(BOOK.x - 0.300, 0.7562, w - 0.02), 0.08))
	var o := PackedVector2Array()
	var hole := PackedVector2Array()
	for j in 48:
		var a := TAU * j / 48.0
		var d := V(cos(a), sin(a))
		var f := 1.0 / maxf(absf(d.x) / 0.098, absf(d.y) / 0.208)
		o.append(d * (f - 0.004 * _h(j * 1.3)))
		hole.append(d * f * (0.60 + 0.16 * sin(a * 5.0 + 0.8) + 0.10 * sin(a * 11.0) + 0.05 * _h(j)))
	k.band("m.res_back", o, hole, 0.0, true)
	k.pop()
	k.put(P.desk_lamp(k), k.at(Vector3(BOOK.x + 0.30, 0.755, w + 0.42)))
	k.put(_stool(k), k.at(Vector3(BOOK.x + 0.86, 0, w + 0.02), 0.7))
	k.sol_cyl(Vector3(BOOK.x + 0.86, 0, w + 0.02), 0.17, 0.45)


static func _frame(k: Kit, w: int) -> void:      # (whoever sews sits at +z)
	_board(k, "m.res_dark", -0.32, 0.0, -0.22, 0.32, 0.032, 0.16)
	for s: float in [-0.27, 0.27]:
		k.tube("m.res_wood", PackedVector3Array([Vector3(s, 0.03, -0.17), Vector3(s, 0.44, -0.17)]), 0.013, 8, true)
		k.lathe_at("m.res_wood", V(s, -0.17), PackedVector2Array([V(0.0, 0.355), V(0.027, 0.355), V(0.027, 0.38), V(0.0, 0.38)]), 10)
	_board(k, "m.res_wood", -0.31, 0.38, -0.188, 0.31, 0.405, -0.152)
	for j in 4:
		k.tube("m.rope", PackedVector3Array([Vector3(-0.135 + 0.09 * j, 0.03, -0.17), Vector3(-0.135 + 0.09 * j, 0.39, -0.17)]), 0.0024, 4)
	var n := 5 + (w * 5) % 9      # so many gatherings are sewn
	for j in n:
		k.bx("m.res_paper" if (j + w) % 4 else "m.parch", -0.19, 0.032 + 0.0085 * j, -0.165, 0.19, 0.032 + 0.0085 * (j + 1) - 0.001, 0.09, 0.0)
	k.push(k.at(Vector3(0.0, 0.032 + 0.0085 * n, -0.165)) * Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3.ZERO))      # and one is open
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for j in 9:
		var t := j / 8.0
		a.append(Vector3(-0.19, 0.004 + 0.075 * sin(t * 1.5), 0.25 * t))
		b.append(Vector3(0.19, 0.004 + 0.075 * sin(t * 1.5), 0.25 * t))
	k.sheet("m.parch", [a, b], false, 1.0, true)
	k.pop()


static func _press(k: Kit, open_: float) -> void:      # (its back to a wall, it looks to +z)
	for s: float in [-1.0, 1.0]:
		_board(k, "m.res_dark", s * 0.52 - 0.09, 0.0, -0.11, s * 0.52 + 0.09, 2.05, 0.11, "b")
		_board(k, "m.res_dark", s * 0.52 - 0.13, 0.0, -0.34, s * 0.52 + 0.13, 0.14, 0.40, "b")
	_board(k, "m.res_dark", -0.70, 1.62, -0.15, 0.70, 1.90, 0.15)
	_board(k, "m.res_dark", -0.44, 0.34, -0.30, 0.44, 0.50, 0.32)
	var y := 0.50 + open_
	k.bx("m.res_wood", -0.36, 0.50, -0.25, 0.36, 0.53, 0.27, 0.004, "b")
	for j in 6:
		k.bx(["m.parch", "m.res_wood", "m.res_paper", "m.res_wood", "m.parch", "m.res_wood"][j], -0.30, 0.53 + (open_ - 0.03) * j / 6.0, -0.20, 0.30, 0.53 + (open_ - 0.03) * (j + 1) / 6.0 - 0.002, 0.23, 0.002, "b")
	_board(k, "m.res_dark", -0.42, y, -0.30, 0.42, y + 0.12, 0.32)
	k.lathe("m.res_wood", PackedVector2Array([V(0.0, y + 0.12), V(0.12, y + 0.12), V(0.12, y + 0.12), V(0.12, y + 0.36), V(0.12, y + 0.36), V(0.075, y + 0.40), V(0.075, 2.30), V(0.0, 2.32)]), 20)
	var pts := PackedVector3Array()      # its thread
	var n := int((2.26 - y - 0.44) / 0.035 * 10.0)
	for j in n:
		var a := TAU * j / 10.0
		pts.append(Vector3(cos(a) * 0.078, y + 0.44 + 0.0035 * j, sin(a) * 0.078))
	k.tube("m.res_dark", pts, 0.0085, 4)
	k.tube("m.res_wood", PackedVector3Array([Vector3(-0.56, y + 0.24, 0.30), Vector3(0.50, y + 0.25, -0.27)]), 0.021, 8, true)
	k.sol_box(-0.66, 0.0, -0.34, 0.66, 2.0, 0.40)


## the yard: paper that is done with goes under the earth here, and see what comes up
static func _yard(k: Kit) -> void:
	var y0 := -0.16
	k.flat("m.res_earth", R(LX0, 17.9, LX1, 23.5), y0)
	var wall := M.Flat.new(V(LX0, 23.5), V(LX1, 23.5), V(-15, 18))
	M.wall(k, "m.dry", wall, 0.45, y0, 2.9, [], {"solid": false})
	M.wall(k, "m.dry", M.Flat.new(V(LX0, 17.9), V(LX0, 23.5), V(-15, 20)), 0.4, y0, 2.9, [], {"solid": false})
	M.wall(k, "m.dry", M.Flat.new(V(LX1, 17.9), V(LX1, 23.5), V(-15, 20)), 0.4, y0, 2.9, [], {"solid": false})
	k.bx("m.flag", LX0 - 0.1, 2.9, 23.38, LX1 + 0.1, 3.02, 24.0, 0.02)
	for x: float in [LX0 - 0.4, LX1 - 0.06]:
		k.bx("m.flag", x, 2.9, 17.9, x + 0.46, 3.02, 23.4, 0.02)
	# the sky over it, as far as it is seen from the tables
	var rows: Array = []
	for q: Array in [[24.6, 2.8], [25.0, 5.0], [23.6, 7.6], [21.0, 8.8], [17.7, 9.0]]:
		var row := PackedVector3Array()
		for j in 7:
			row.append(Vector3(-37.0 + 44.0 * j / 6.0, q[1], q[0]))
		rows.append(row)
	_sheet(k, "p.res_sky", rows, Vector3(-15, 0, 19))
	for e: float in [-1.0, 1.0]:
		var side: Array = []
		for q: Array in [[24.8, 2.8], [21.0, 2.8], [17.8, 2.8]]:
			var row := PackedVector3Array()
			for i in 4:
				row.append(Vector3(-15.0 + e * 17.5, 2.8 + 2.1 * i, q[0]))
			side.append(row)
		_sheet(k, "p.res_sky", side, Vector3(-15, 2, 20))
	# the mounds: the farther from the door, the flatter
	var rn := RandomNumberGenerator.new()
	rn.seed = 41
	for i in 13:
		for r in 2:
			var c := V(-28.4 + 2.24 * i + rn.randf_range(-0.12, 0.12), 19.55 + 2.35 * r + rn.randf_range(-0.12, 0.12))
			var h := lerpf(0.10, 0.44, clampf((12 - i) * 0.08 + 0.10 * r + 0.08 * rn.randf(), 0.0, 1.0))
			var fresh := i == 0 and r == 1
			var rows2: Array = []
			for a in 7:
				var t := a / 6.0
				var row := PackedVector3Array()
				for j in 25:
					var g := TAU * j / 24.0
					var f := t * (1.0 + 0.05 * sin(g * 3.0 + i))
					row.append(Vector3(c.x + cos(g) * 0.86 * f, y0 - 0.01 + h * pow(1.0 - t * t, 1.3) + 0.012 * sin(g * 5.0 + a * 2.0 + i), c.y + sin(g) * 0.90 * f))
				rows2.append(row)
			_sheet(k, "m.res_earth" if fresh or i < 2 else "m.res_moss" if (i + r) % 3 else "m.res_turf", rows2, Vector3(c.x, 30, c.y))
			if i >= 1 and (i * 2 + r) % 3 != 1:
				k.push(k.at(Vector3(c.x + 0.1, y0 + h * 0.7, c.y), rn.randf() * 6.0) * Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.55, 1.0, i / 12.0)), Vector3.ZERO))
				_mulberry(k, (i + r) % 3)
				k.pop()
	k.push(k.at(Vector3(-28.9, y0, 21.1), 0.5))      # a spade, and the basket it came in
	k.tube("m.res_wood", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0.10, 1.25, 0.05)]), 0.016, 7, true)
	P.slab(k, "m.iron2", PackedVector2Array([V(-0.09, 0.22), V(0.09, 0.22), V(0.075, -0.04), V(0.0, -0.10), V(-0.075, -0.04)]), 0.0, 0.006)
	k.pop()
	k.put(P.basket(k, 0.34, 0.62, "m.reed"), k.at(Vector3(-27.4, y0, 19.7)))


## paper mulberry, cut back every year to the same stump: a fist, and out of it rods as high as a room, with leaves like hands
static func _mulberry(p: Kit, w: int) -> void:
	p.lathe("m.bark", PackedVector2Array([V(0.15, -0.1), V(0.11, 0.10), V(0.14, 0.26), V(0.12, 0.36), V(0.0, 0.40)]), 11)
	var rn := RandomNumberGenerator.new()
	rn.seed = 300 + w
	for j in 7:
		var a := TAU * j / 7.0 + rn.randf() * 0.6
		var out := 0.42 + 0.55 * rn.randf()
		var H := 2.7 + 1.3 * rn.randf()
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for i in 7:
			var t := i / 6.0
			pts.append(Vector3(cos(a) * (0.06 + out * pow(t, 0.75)), 0.28 + H * t, sin(a) * (0.06 + out * pow(t, 0.75))))
			rad.append(0.020 * (1.0 - 0.72 * t))
		p.tube("m.bark", pts, rad, 5)
		for i in 15:
			var t := 0.34 + 0.66 * i / 14.0
			var f := t * 6.0
			var q := pts[mini(int(f), 5)].lerp(pts[mini(int(f), 5) + 1], f - minf(int(f), 5.0))
			var b := a + 2.4 * i
			var s := 0.11 + 0.05 * rn.randf()
			var d := Vector3(cos(b), 0.18, sin(b))
			var side := Vector3(-sin(b), 0, cos(b))
			var c := q + d * 0.05
			var tip := c + d * s * 1.5 + Vector3(0, -s * 0.9, 0)
			var m := c + d * s * 0.7 + Vector3(0, -s * 0.10, 0)
			var n := side.cross(d).normalized()
			n = n if n.y > 0.0 else -n
			for e: float in [1.0, -1.0]:
				M.q4(p, "m.res_green", [c, m + side * s * 0.62, tip, m - side * s * 0.62], [n * e, n * e, n * e, n * e], [V(0, 0), V(0.3, 0.3), V(0, 0.6), V(-0.3, 0.3)])


# ------------------------------------------------------------------ THE COLD ROOM: a winter, put by
static func _cold(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	k.flat("f.gran", R(FX0, 2.6, CX1, 17.0), 0.0)
	k.sol_floor(R(FX0 - 0.6, 1.8, CX1 + 0.6, 17.6), 0.0, 0.5)
	var north := M.Flat.new(V(FX0, 2.6), V(CX1, 2.6), V(7, 9))
	var o := {"s": 7.0 - FX0, "w": 1.2, "h": 2.3, "rise": 0.62}
	M.wall(k, "m.wall", north, 0.8, 0.0, 3.8, [o], {"revkey": "m.res_dark", "sillkey": "m.hone"})
	M.wall(k, "m.wall", M.Flat.new(V(FX0, 2.6), V(FX0, 17.0), V(7, 9)), 0.6, 0.0, 1.5, [])
	M.wall(k, "m.wall", M.Flat.new(V(CX1, 2.6), V(CX1, 17.0), V(7, 9)), 0.6, 0.0, 1.5, [])
	M.vault(k, "m.wall", V(7.3, 2.6), V(7.3, 17.0), CX1 - FX0, 1.38, 2.32, {"n": 30, "m": 6})
	for q: Array in [[FX0 - 0.2, 2.12], [CX1 - 0.52, CX1 + 0.2]]:      # (where the vault comes down there is no standing)
		k.sol_box(q[0], 0.0, 2.6, q[1], 2.6, 4.4)
	for zz: float in [5.6, 8.8, 12.0, 15.2]:
		M.rib(k, "m.res_dark", Vector3(7.3, 1.38, zz), Vector3.RIGHT, CX1 - FX0 - 0.36, 2.32 - 0.13, 0.14, 0.14, {"feet": 1.38, "solid": false, "n": 34})
	# the door: two hand's breadths of oak and felt, and a wheel that pulls it to
	P.door(z, "res.cold", Transform3D(Basis(Vector3.UP, PI), Vector3(7.0, 0, 1.0)), 1.2, 2.3, {"one": true, "t": 0.26, "back": 0.30, "speed": 0.55, "sound": 0.9, "name": "the Cold Room's door", "draw": func(q: Kit, w: float, h: float) -> void:
		for j in 5:
			_board(q, "m.res_wood", 0.01 + (w - 0.02) * j / 5.0 + 0.003, 0.01, 0.10, 0.01 + (w - 0.02) * (j + 1) / 5.0 - 0.003, h, 0.13)
			_board(q, "m.res_wood", 0.01 + (w - 0.02) * j / 5.0 + 0.003, 0.01, -0.13, 0.01 + (w - 0.02) * (j + 1) / 5.0 - 0.003, h, -0.10)
		q.bx("c.felt", 0.02, 0.02, -0.10, w - 0.02, h - 0.01, 0.10, 0.0)
		for s: float in [-1.0, 1.0]:
			for y: float in [0.30, 1.05, 1.90]:
				q.bx("m.iron2", 0.0, y, minf(s * 0.13, s * 0.142), w - 0.10, y + 0.075, maxf(s * 0.13, s * 0.142), 0.002)
				for x: float in [0.16, 0.45, 0.74, 1.0]:
					q.ball("m.iron2", Vector3(x, y + 0.037, s * 0.144), 0.013, 7)
			q.tube("m.iron2", Kit.bend(PackedVector3Array([Vector3(w - 0.16, 0.92, s * 0.14), Vector3(w - 0.16, 0.92, s * 0.21), Vector3(w - 0.16, 1.24, s * 0.21), Vector3(w - 0.16, 1.24, s * 0.14)]), 0.03, 4), 0.012, 7, true)})
	# ice: to the vault at the far end, with the day behind it; along the sides three courses, under straw
	var end := PackedVector3Array()
	var u: Array = []
	var zz := 16.05
	for j in 25:
		var q := -1.0 + j / 12.0
		end.append(Vector3(7.3 + q * 5.7, 1.38 + 2.32 * (1.0 - q * q), zz))
	for j in 24:
		M.q4(k, "g.res_ice", [Vector3(end[j].x, 0, zz), Vector3(end[j + 1].x, 0, zz), end[j + 1], end[j]], [Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD], [V(end[j].x, 0), V(end[j + 1].x, 0), V(end[j + 1].x, -end[j + 1].y), V(end[j].x, -end[j].y)])
	k.sol_box(FX0, 0.0, zz, CX1, 3.7, zz + 0.5)
	for e: float in [-1.0, 1.0]:
		var x := 7.3 + e * 4.42
		var nn := Vector3(-e, 0, 0)
		for i in 12:
			var z0 := 4.35 + 0.96 * i
			var hh := 1.38 if i % 5 != 3 else 0.92
			M.q4(k, "m.res_ice", [Vector3(x, 0, z0), Vector3(x, 0, z0 + 0.96), Vector3(x, hh, z0 + 0.96), Vector3(x, hh, z0)], [nn, nn, nn, nn], [V(z0, 0), V(z0 + 0.96, 0), V(z0 + 0.96, -hh), V(z0, -hh)])
			M.q4(k, "m.res_ice", [Vector3(x, hh, z0), Vector3(x, hh, z0 + 0.96), Vector3(x + e * 1.28, hh, z0 + 0.96), Vector3(x + e * 1.28, hh, z0)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(z0, 0), V(z0 + 0.96, 0), V(z0 + 0.96, -1.28), V(z0, -1.28)])
			for s: float in [0.0, 0.96]:
				var ns := Vector3(0, 0, -1.0 if s == 0.0 else 1.0)
				M.q4(k, "m.res_ice", [Vector3(x, 0, z0 + s), Vector3(x + e * 1.28, 0, z0 + s), Vector3(x + e * 1.28, hh, z0 + s), Vector3(x, hh, z0 + s)], [ns, ns, ns, ns], [V(0, 0), V(1.28, 0), V(1.28, -hh), V(0, -hh)])
			if hh > 1.0:
				_straw(k, Vector3(x + e * 0.60, hh, z0 + 0.48), 0.68, 0.50, 0.10 + 0.08 * _h(i * 3.0 + e))
		k.sol_box(minf(x - e * 0.20, x + e * 1.28), 0.0, 4.25, maxf(x - e * 0.20, x + e * 1.28), 1.56, 15.97)
		for i in 5:      # (what has fallen, and been left)
			_straw(k, Vector3(x - e * (0.16 + 0.10 * _h(i)), 0.0, 5.2 + 2.3 * i), 0.36, 0.62, 0.035)
	_straw(k, Vector3(7.3, 0.0, 15.75), 2.6, 0.42, 0.10)
	# the shelves, and what is on them: a box for every book, and on it when it came
	var many := 0
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(7.3 + e * 1.62, 0, 9.4)))
		for s: float in [-4.6, -2.3, 0.0, 2.3, 4.6]:
			for a: float in [-0.40, 0.40]:
				_board(k, "m.res_wood", a - 0.03, 0.0, s - 0.03, a + 0.03, 1.98, s + 0.03, "b")
		for r in 4:
			var y := 0.16 + 0.46 * r
			for j in 6:
				_board(k, "m.res_wood", -0.43 + 0.147 * j, y, -4.66, -0.43 + 0.147 * j + 0.118, y + 0.022, 4.66)
			for side: float in [-1.0, 1.0]:
				for j in 24:
					var zz2 := -4.38 + 0.382 * j
					if absf(fposmod(zz2 + 2.3 * 2.0, 2.3)) < 0.02 or _h(j * 3.7 + r * 11.0 + side * 5.0 + e * 23.0) < 0.12:
						continue
					k.put(_wormbox(k, int(_h(j * 1.7 + r * 5.0 + e) * 2.99)), k.at(Vector3(side * 0.215, y + 0.022, zz2), PI * 0.5 * side + 0.05 * sin(j * 5.0 + r)))
					many += 1
		k.sol_box(-0.43, 0.0, -4.66, 0.43, 2.0, 4.66)
		k.pop()
	boxed = many
	# a sledge, a saw as long as a man, and two pairs of tongs: they are for one week in the year
	k.push(k.at(Vector3(10.9, 0, 3.35), 0.12))
	for s: float in [-0.30, 0.30]:
		k.tube("m.res_dark", Kit.bend(PackedVector3Array([Vector3(-0.75, 0.03, s), Vector3(0.60, 0.03, s), Vector3(0.86, 0.26, s)]), 0.16, 5), 0.028, 7, true)
	for j in 6:
		_board(k, "m.res_wood", -0.72 + 0.24 * j, 0.11, -0.36, -0.72 + 0.24 * j + 0.16, 0.135, 0.36)
		for s: float in [-0.30, 0.30]:
			k.bx("m.res_dark", -0.66 + 0.24 * j, 0.05, s - 0.02, -0.62 + 0.24 * j, 0.11, s + 0.02, 0.0, "tb")
	k.sol_box(-0.78, 0.0, -0.36, 0.88, 0.22, 0.36)
	k.pop()
	k.push(k.at(Vector3(3.6, 0, 2.6)))
	P.slab(k, "m.iron2", PackedVector2Array([V(-0.95, 1.62), V(0.55, 1.66), V(0.55, 1.80), V(-0.95, 1.86)]), 0.03, 0.036)
	for j in 24:
		P.slab(k, "m.iron2", PackedVector2Array([V(-0.95 + 0.0625 * j, 1.6215 + 0.0016 * j), V(-0.90 + 0.0625 * j, 1.6215 + 0.0016 * j), V(-0.925 + 0.0625 * j, 1.585)]), 0.03, 0.036)
	k.tube("m.res_dark", PackedVector3Array([Vector3(0.62, 1.60, 0.033), Vector3(0.60, 1.88, 0.033)]), 0.018, 8, true)
	k.tube("m.res_dark", PackedVector3Array([Vector3(-0.98, 1.60, 0.033), Vector3(-0.98, 1.88, 0.033)]), 0.018, 8, true)
	for x: float in [-0.6, 0.3]:
		k.tube("m.iron", PackedVector3Array([Vector3(x, 1.86, 0.0), Vector3(x, 1.87, 0.06)]), 0.007, 5)
	k.pop()
	_breath(z, host)


static var boxed := 0

static func _wormbox(k: Kit, w: int) -> String:
	var nm := "res_wormbox_%d" % w
	if not k.has_part(nm):
		var p := k.part(nm, 24.0)
		var h: float = [0.17, 0.23, 0.29][w]
		p.bx(["m.res_wood", "m.pale", "m.res_wood"][w], -0.165, 0.0, -0.18, 0.165, h, 0.18, 0.004, "b")
		p.bx("m.res_dark", -0.170, h - 0.030, -0.185, 0.170, h + 0.004, 0.185, 0.004, "b")
		p.quad("m.parch", Vector3(-0.05, h * 0.30, 0.1815), Vector3(0.05, h * 0.30, 0.1815), Vector3(0.05, h * 0.30 + 0.055, 0.1815), Vector3(-0.05, h * 0.30 + 0.055, 0.1815), Vector3.BACK)
		for j in 2:
			p.quad("m.black", Vector3(-0.036, h * 0.30 + 0.014 + 0.018 * j, 0.1822), Vector3(0.020 + 0.012 * j, h * 0.30 + 0.014 + 0.018 * j, 0.1822), Vector3(0.020 + 0.012 * j, h * 0.30 + 0.022 + 0.018 * j, 0.1822), Vector3(-0.036, h * 0.30 + 0.022 + 0.018 * j, 0.1822), Vector3.BACK)
	return nm


## straw, heaped: hx by hz to either side, h high in the middle, and some of it standing up
static func _straw(k: Kit, c: Vector3, hx: float, hz: float, h: float) -> void:
	var rows: Array = []
	for i in 6:
		var t := i / 5.0
		var row := PackedVector3Array()
		for j in 19:
			var g := TAU * j / 18.0
			var f := t * (1.0 + 0.10 * sin(g * 5.0 + c.z * 3.0) + 0.06 * sin(g * 9.0 + c.x))
			row.append(c + Vector3(cos(g) * hx * f, h * (1.0 - t * t) + 0.012 * sin(g * 7.0 + i * 2.0) * (1.0 - t), sin(g) * hz * f))
		rows.append(row)
	_sheet(k, "m.res_straw", rows, c + Vector3(0, 9, 0))
	for j in 9:
		var a := _h(j * 3.1 + c.z) * TAU
		var r := 0.35 + 0.6 * _h(j * 7.7 + c.x)
		var p := c + Vector3(cos(a) * hx * r, h * (1.0 - r * r) + 0.004, sin(a) * hz * r)
		var b := _h(j * 1.9 + c.z * 2.0) * TAU
		k.tube("m.pale", PackedVector3Array([p, p + Vector3(cos(b) * 0.09, 0.012, sin(b) * 0.09), p + Vector3(cos(b) * 0.19, 0.020 * _h(j), sin(b) * 0.19)]), 0.0022, 3)


## one sees one's breath in here, and only in here
static func _breath(z: Variant, host: Node) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_restore_breath.gdshader")
	var puffs: Array = []
	for j in 2:
		var mi := MeshInstance3D.new()
		mi.name = "Breath%d" % j
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		mi.mesh = q
		mi.material_override = s.duplicate()
		mi.layers = z.layers()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.visible = false
		(z as Node3D).add_child(mi)
		puffs.append({"n": mi, "t": 9.0, "v": Vector3.ZERO, "p": Vector3.ZERO})
	var st := {"next": 1.0, "i": 0}
	z.tick(func(dt: float) -> void:
		var cam: Camera3D = host.get("cam")
		if cam == null:
			return
		var inv: Transform3D = z.transform.affine_inverse()
		var e: Vector3 = inv * cam.global_position
		var inside := e.x > FX0 and e.x < CX1 and e.z > 2.4 and e.z < 16.2 and e.y > 0.0 and e.y < 4.0
		st["next"] = float(st["next"]) - dt
		if inside and float(st["next"]) <= 0.0:
			st["next"] = 3.7
			var q: Dictionary = puffs[int(st["i"]) % 2]
			st["i"] = int(st["i"]) + 1
			var f: Vector3 = inv.basis * -cam.global_basis.z
			q["t"] = 0.0
			q["p"] = e + f * 0.30 + Vector3(0, -0.16, 0)
			q["v"] = f * 0.34 + Vector3(0, 0.03, 0)
		for q: Dictionary in puffs:
			var t: float = q["t"]
			var n: MeshInstance3D = q["n"]
			if t > 3.2:
				n.visible = false
				continue
			q["t"] = t + dt
			q["p"] = (q["p"] as Vector3) + (q["v"] as Vector3) * dt * exp(-t * 1.6)
			n.visible = inside
			n.position = q["p"]
			n.scale = Vector3.ONE * (0.10 + 0.46 * (1.0 - exp(-t * 1.1)))
			(n.material_override as ShaderMaterial).set_shader_parameter("a", 0.30 * smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(1.0, 3.2, t)))
			(n.material_override as ShaderMaterial).set_shader_parameter("t", t))


# ------------------------------------------------------------------ THE WORKSHOPS' TABLE: twelve beams that lean on one another, and a table out of eleven
const EYE_R := 1.5
static func _tea(k: Kit, z: Variant) -> void:
	k.flat("f.res_sherd", R(TX0, 2.6, FX1, 17.0), 0.0)
	k.sol_floor(R(TX0 - 0.6, 1.8, FX1 + 1.7, 17.9), 0.0, 0.5)
	var north := M.Flat.new(V(TX0, 2.6), V(FX1, 2.6), V(22, 9))
	var south := M.Flat.new(V(TX0, 17.0), V(FX1, 17.0), V(22, 9))
	var west := M.Flat.new(V(TX0, 2.6), V(TX0, 17.0), V(22, 9))
	var east := M.Flat.new(V(FX1, 2.6), V(FX1, 17.0), V(22, 9))
	var a := {"s": 22.0 - TX0, "w": 1.8, "h": 2.6, "rise": 1.35}
	var b := {"s": 10.0 - 2.6, "w": 1.2, "h": 2.4, "rise": 0.7}
	var o := {"revkey": "m.lime", "sillkey": "m.hone"}
	M.wall(k, "m.lime", north, 0.8, 0.0, 3.7, [a], o)
	M.wall(k, "m.lime", west, 0.6, 0.0, 3.7, [], o)
	M.wall(k, "m.lime", east, 1.7, 0.0, 3.7, [b], o)
	var ops: Array = []
	for x: float in [18.1, 22.3, 26.5]:
		ops.append({"s": x - TX0, "w": 2.3, "h": 1.85, "y": 0.95, "rise": 1.45, "shut": true, "fill": "p.res_day", "fill_d": 0.55, "net": "x.quarry", "net_d": 0.48, "trim": ["m.res_wood", 0.12, 0.03, true]})
	M.wall(k, "m.lime", south, 0.9, 0.0, 3.7, ops, o)
	M.band(k, "m.res_wood", north, a, 0.0, 0.16, -0.05, 0.0)
	M.band(k, "m.res_wood", east, b, 0.0, 0.14, -0.05, 0.0)
	var gaps := {north: [V(6.4, 8.4)], east: [V(6.65, 8.15)], west: [], south: []}
	for run: M.Run in gaps:      # boards to the height of a chair's back, and pegs
		for g: Array in _runs(run.L, gaps[run]):
			var n := maxi(1, int((float(g[1]) - float(g[0])) / 0.22))
			for j in n:
				var s0 := lerpf(g[0], g[1], float(j) / n)
				var s1 := lerpf(g[0], g[1], float(j + 1) / n)
				var p0 := run.p(s0 + 0.002, 0.0, -0.028 - 0.004 * (j % 2))
				var p1 := run.p(s1 - 0.002, 0.0, -0.028 - 0.004 * (j % 2))
				var nn := run.n(0.0)
				M.q4(k, "m.res_wood", [p0, p1, p1 + Vector3(0, 0.88, 0), p0 + Vector3(0, 0.88, 0)], [nn, nn, nn, nn], [V(s0 + j * 0.31, 0), V(s1 + j * 0.31, 0), V(s1 + j * 0.31, -0.88), V(s0 + j * 0.31, -0.88)])
		P.mould(k, "m.res_dark", run, 0.88, PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.055, 0.025), V(0.045, 0.045), V(0.0, 0.045)]), gaps[run])
	_lean_roof(k)
	_ring(k)
	_laying(k)
	_hearth(k)
	_shelf(k)


## where the floor is still being laid: the end of the eightieth ring, this year's pieces, lime, and what one kneels on
static func _laying(k: Kit) -> void:
	var c := Vector3(RING.x, 0, RING.y)
	k.put(P.cushion(k, "c.wool"), k.at(c + S.pol(6.30, 36.5), -0.60))
	k.put(P.desk_lamp(k), k.at(c + S.pol(6.95, 17.5), 2.4))
	k.sol_cyl(c + S.pol(6.95, 17.5), 0.16, 0.50)
	k.push(k.at(c + S.pol(6.62, 34.0)))
	k.put(P.basket(k, 0.19, 0.20, "m.reed"), k.at(Vector3.ZERO))
	k.push(k.at(Vector3(0, 0.13, 0)))
	_shards(k, "m.res_cel", 9, 0.12)
	_shards(k, "m.res_brown", 6, 0.10)
	_shards(k, "m.white", 4, 0.07)
	k.pop()
	k.pop()
	k.push(k.at(c + S.pol(6.66, 21.5)))      # a tub of lime
	k.lathe("m.res_wood", PackedVector2Array([V(0.165, 0.0), V(0.185, 0.20), V(0.185, 0.20), V(0.168, 0.20), V(0.160, 0.14)]), 18)
	k.lathe("m.lime", PackedVector2Array([V(0.163, 0.145), V(0.09, 0.150), V(0.0, 0.146)]), 18)
	for y: float in [0.04, 0.155]:
		k.lathe("m.iron", PackedVector2Array([V(0.166 + 0.1 * y, y), V(0.172 + 0.1 * y, y), V(0.172 + 0.1 * y, y + 0.022), V(0.166 + 0.1 * y, y + 0.022)]), 18)
	k.pop()
	k.push(k.at(c + S.pol(7.02, 29.0, 0.006), -0.9))      # the trowel
	k.prism("m.iron", PackedVector2Array([V(0.0, -0.15), V(0.045, -0.02), V(0.036, 0.0), V(-0.036, 0.0), V(-0.045, -0.02)]), 0.0, 0.003, {"top": true})
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0.004, -0.02), Vector3(0, 0.035, 0.02), Vector3(0, 0.035, 0.05)]), 0.005, 5)
	k.tube("m.res_wood", PackedVector3Array([Vector3(0, 0.035, 0.05), Vector3(0, 0.028, 0.16)]), PackedFloat32Array([0.013, 0.016]), 7, true)
	k.pop()
	k.push(k.at(c + S.pol(7.10, 25.4, 0.004)))      # the next three, laid out dry
	_shards(k, "m.res_g1", 3, 0.10)
	k.pop()


static func _runs(L: float, gaps: Array) -> Array:
	var out: Array = []
	var s := 0.0
	for g: Vector2 in gaps:
		out.append([s, g.x])
		s = g.y
	out.append([s, L])
	return out


## twelve beams, none of which reaches the wall opposite: each lies on the next one, and the twelfth on the first. In the middle is what they leave open
static func lean(j: int, s: float) -> Vector3:      # (beam j's upper edge, s along it from where it is nearest to the middle)
	var a := TAU * j / 12.0
	return Vector3(RING.x - sin(a) * EYE_R + cos(a) * s, 4.22 - 0.150 * s, RING.y + cos(a) * EYE_R + sin(a) * s)


static func _lean_roof(k: Kit) -> void:
	var box := Rect2(TX0 - 0.2, 2.4, FX1 - TX0 + 0.4, 14.8)
	var rs: Array = [0.80]
	while float(rs[rs.size() - 1]) < 11.4:
		rs.append(float(rs[rs.size() - 1]) + 0.40)
	for j in 12:
		_boards(k, "m.res_wood", func(s: float) -> Vector3: return lean(j, s), func(s: float) -> Vector3: return lean(j + 1, s), rs, box, 0.010)
		var d := lean(j, 1.0) - lean(j, 0.0)
		var far := 14.0
		for q: Array in [[d.x, (box.end.x if d.x > 0.0 else box.position.x) - lean(j, 0.0).x], [d.z, (box.end.y if d.z > 0.0 else box.position.y) - lean(j, 0.0).z]]:
			if absf(float(q[0])) > 1e-4:
				far = minf(far, float(q[1]) / float(q[0]))
		_spar(k, "m.res_dark", lean(j, -0.62), lean(j, far), 0.17, 0.24)
	k.push(k.at(Vector3(RING.x, 0, RING.y)))
	k.lathe("p.res_ring", PackedVector2Array([V(0.0, 4.62), V(1.75, 4.62)]), 36)
	k.lathe("m.lime", PackedVector2Array([V(1.62, 4.075), V(1.62, 4.64)]), 36, 0.0, TAU, true)
	k.lathe("m.lime", PackedVector2Array([V(1.62, 4.075), V(1.80, 4.075), V(1.80, 4.075), V(1.80, 4.18)]), 36)
	k.pop()


static func _ring(k: Kit) -> void:
	var keys := ["m.res_wood", "m.res_maho", "m.res_dark", "m.pale", "m.beam", "m.timb", "m.res_bench", "m.res_maho", "m.plank", "m.res_wood", "m.res_dark"]
	k.push(k.at(Vector3(RING.x, 0, RING.y)))
	var from := 8.0
	var n := 11
	var cuts: Array = [0.0]
	for j in n:
		cuts.append(float(cuts[j]) + 0.72 + 0.56 * _h(j * 4.3))
	for j in n:
		var a0 := from + (360.0 - 2.0 * from) * float(cuts[j]) / float(cuts[n])
		var a1 := from + (360.0 - 2.0 * from) * float(cuts[j + 1]) / float(cuts[n])
		var m := maxi(2, roundi((a1 - a0) / 6.0))
		var th := 0.040 + 0.022 * _h(j * 9.0)
		for ring in 3:      # three boards broad, their grain along the bench
			var r0 := 4.2 + 0.8 * ring / 3.0 + 0.002
			var r1 := 4.2 + 0.8 * (ring + 1) / 3.0 - 0.002
			var off := 1.3 * j + 0.4 * ring
			for i in m:
				var b0 := lerpf(a0, a1, float(i) / m)
				var b1 := lerpf(a0, a1, float(i + 1) / m)
				var P0 := S.pol(r0, b0, 0.76)
				var P1 := S.pol(r1, b0, 0.76)
				var P2 := S.pol(r1, b1, 0.76)
				var P3 := S.pol(r0, b1, 0.76)
				var s0 := deg_to_rad(b0) * 4.6
				var s1 := deg_to_rad(b1) * 4.6
				M.q4(k, keys[j], [P0, P1, P2, P3], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(r0 + off, s0 + off), V(r1 + off, s0 + off), V(r1 + off, s1 + off), V(r0 + off, s1 + off)])
				if ring == 0 or ring == 2:
					var A := P0 if ring == 0 else P1
					var B := P3 if ring == 0 else P2
					var nn := (A + B) * Vector3(1, 0, 1) * (-1.0 if ring == 0 else 1.0)
					M.q4(k, keys[j], [A - Vector3(0, th, 0), B - Vector3(0, th, 0), B, A], [nn, nn, nn, nn], [V(off, s0), V(off, s1), V(off + th, s1), V(off + th, s0)])
				if ring == 1:
					var U0 := S.pol(4.21, b0, 0.76 - th)
					var U1 := S.pol(4.99, b0, 0.76 - th)
					var U2 := S.pol(4.99, b1, 0.76 - th)
					var U3 := S.pol(4.21, b1, 0.76 - th)
					M.q4(k, "m.res_dark", [U0, U1, U2, U3], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(0, s0), V(0.8, s0), V(0.8, s1), V(0, s1)])
		if j == 0 or j == n - 1:      # its two ends
			var ae := a0 if j == 0 else a1
			var e0 := S.pol(4.2, ae, 0.76)
			var e1 := S.pol(5.0, ae, 0.76)
			var en := S.pol(1.0, ae + (-90.0 if j == 0 else 90.0))
			k.quad(keys[j], e0 - Vector3(0, th, 0), e1 - Vector3(0, th, 0), e1, e0, en)
		if j > 0:      # where two of them meet: three swallowtails of brass
			for r: float in [4.33, 4.60, 4.87]:
				k.push(S.turn(a0))
				k.flat("m.brass", PackedVector2Array([V(-0.062, -r - 0.034), V(0.0, -r - 0.012), V(0.062, -r - 0.034), V(0.062, -r + 0.034), V(0.0, -r + 0.012), V(-0.062, -r + 0.034)]), 0.7612)
				k.pop()
		# and each has kept its own legs
		for i in (2 if a1 - a0 > 24.0 else 1):
			var al := lerpf(a0, a1, 0.5 if a1 - a0 <= 24.0 else (0.22 if i == 0 else 0.78))
			for r: float in [4.32, 4.88]:
				var c := S.pol(r, al)
				k.push(k.at(c, -deg_to_rad(al)))
				match j % 5:
					0: _board(k, keys[j], -0.045, 0.0, -0.045, 0.045, 0.72, 0.045, "tb")
					1: k.lathe(keys[j], PackedVector2Array([V(0.026, 0.0), V(0.034, 0.05), V(0.024, 0.09), V(0.044, 0.30), V(0.030, 0.46), V(0.046, 0.50), V(0.046, 0.56), V(0.036, 0.60), V(0.040, 0.73)]), 14)
					2: k.tube(keys[j], PackedVector3Array([Vector3(0, 0, 0.05 if r < 4.6 else -0.05), Vector3(0, 0.73, 0)]), PackedFloat32Array([0.026, 0.040]), 9)
					3: k.taper(keys[j], R(-0.026, -0.026, 0.026, 0.026), 0.0, R(-0.046, -0.046, 0.046, 0.046), 0.73)
					4: k.lathe(keys[j], PackedVector2Array([V(0.045, 0.0), V(0.045, 0.06), V(0.030, 0.08), V(0.030, 0.62), V(0.045, 0.66), V(0.045, 0.73)]), 8)
				k.pop()
			var c0 := S.pol(4.32, al)
			var c1 := S.pol(4.88, al)
			_spar(k, keys[j], Vector3(c0.x, 0.24, c0.z), Vector3(c1.x, 0.24, c1.z), 0.035, 0.05)
	for j in 43:      # solid, a hull for every eighth of a turn's eighth
		var a0 := from + (360.0 - 2.0 * from) * j / 43.0
		var a1 := from + (360.0 - 2.0 * from) * (j + 1) / 43.0 + 0.05
		var pts := PackedVector3Array()
		for q: Array in [[4.2, a0], [5.0, a0], [4.2, a1], [5.0, a1]]:
			pts.append(S.pol(q[0], q[1], 0.0))
			pts.append(S.pol(q[0], q[1], 0.76))
		k.sol_hull(pts)
	# forty cups. All but one have been in pieces
	var kinds := ["m.res_cel", "m.res_brown", "m.res_g3", "m.res_g2", "m.res_g1", "m.white", "m.res_g0"]
	for j in 40:
		var az := _seat_az(j)
		var p := S.pol(4.72 + 0.05 * sin(j * 2.1), az + 1.4 * sin(j * 3.7), 0.76)
		k.put(_cup(k, kinds[(j * 5 + j / 7) % 7], 0 if j == WHOLE else 1 + (j * 3) % 4), k.at(p, _h(j) * 6.0))
	k.pop()


const WHOLE := 20

static func _cup(k: Kit, key: String, seam: int) -> String:
	var nm := "res_cup_%s_%d" % [key, seam]
	if not k.has_part(nm):
		var p := k.part(nm, 16.0)
		var prof: Array = [V(0.0, 0.004), V(0.022, 0.004), V(0.022, 0.0), V(0.026, 0.0), V(0.026, 0.006), V(0.040, 0.022), V(0.047, 0.050), V(0.048, 0.068), V(0.048, 0.068), V(0.0445, 0.068), V(0.043, 0.050), V(0.034, 0.018), V(0.0, 0.012)]
		p.lathe(key, PackedVector2Array(prof), 22)
		p.lathe("m.res_brown", PackedVector2Array([V(0.0425, 0.046), V(0.0, 0.0465)]), 18)
		for j in seam:
			var a := 1.1 + 2.0 * j
			var pts := PackedVector3Array()
			for i in 7:
				var t := i / 6.0
				var r: float = lerpf(0.0405, 0.0484, smoothstep(0.0, 0.6, t))
				var g := a + (0.9 - 0.25 * j) * t + 0.16 * sin(i * 2.6 + j)
				pts.append(Vector3(cos(g) * r, 0.022 + 0.046 * t, sin(g) * r))
			for i in 4:      # over the lip, and down inside
				var t := i / 3.0
				var g := a + (0.9 - 0.25 * j) + 0.16 * sin(6 * 2.6 + j) + 0.2 * t
				var r := lerpf(0.0444, 0.0425, t)
				pts.append(Vector3(cos(g) * r, 0.068 - 0.022 * t, sin(g) * r))
			p.tube("m.res_gold", pts, 0.0010, 4)
	return nm


## the fire in the middle, and the kettle over it, on a chain that comes down through the eye of the roof
static func _hearth(k: Kit) -> void:
	k.push(k.at(Vector3(RING.x, 0, RING.y)))
	k.lathe("m.res_stone", PackedVector2Array([V(1.02, 0.0), V(1.02, 0.34), V(1.02, 0.34), V(1.06, 0.36), V(1.06, 0.42), V(1.06, 0.42), V(0.74, 0.42), V(0.74, 0.42), V(0.70, 0.24)]), 40)
	k.lathe("m.res_soot", PackedVector2Array([V(0.72, 0.25), V(0.0, 0.29)]), 32)
	k.lathe("g.res_ember", PackedVector2Array([V(0.44, 0.272), V(0.30, 0.33), V(0.0, 0.36)]), 24)
	for j in 6:
		k.push(k.at(Vector3(0.24 * cos(j * 1.05), 0.36, 0.24 * sin(j * 1.05)), -j * 1.05 + 0.3) * Transform3D(Basis(Vector3.BACK, 0.30), Vector3.ZERO))
		k.tube("m.bark", PackedVector3Array([Vector3(-0.22, 0, 0), Vector3(0.20, 0, 0)]), 0.032, 7, true)
		k.pop()
	k.sol_cyl(Vector3.ZERO, 1.05, 0.42)
	k.sol_cyl(Vector3.ZERO, 0.42, 1.5)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 1.32, 0), Vector3(0, 4.62, 0)]), 0.0075, 5)
	for j in 62:
		k.push(k.at(Vector3(0, 1.36 + 0.052 * j, 0), PI * 0.5 * (j % 2)))
		k.bx("m.iron", -0.016, -0.022, -0.004, 0.016, 0.022, 0.004, 0.003)
		k.pop()
	k.push(k.at(Vector3(0, 0.72, 0)))
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.27, 0.06), V(0.30, 0.16), V(0.26, 0.27), V(0.14, 0.33), V(0.12, 0.345), V(0.12, 0.345), V(0.115, 0.36), V(0.03, 0.385), V(0.03, 0.385), V(0.035, 0.41), V(0.0, 0.42)]), 32)
	k.tube("m.brz2", PackedVector3Array([Vector3(0.24, 0.12, 0), Vector3(0.38, 0.20, 0), Vector3(0.43, 0.31, 0)]), PackedFloat32Array([0.045, 0.030, 0.021]), 10, true)
	var hd := PackedVector3Array()
	for j in 15:
		var a := PI * j / 14.0
		hd.append(Vector3(cos(a) * 0.22, 0.27 + sin(a) * 0.35, 0))
	k.tube("m.iron", hd, 0.011, 7)
	k.pop()
	for q: Array in [[0.9, 40.0], [0.9, 160.0], [0.9, 275.0]]:
		k.push(k.at(S.pol(q[0], q[1], 0.42), float(q[1])))
		k.lathe("m.res_brown", _tea_pot().q, 24)
		_spout(k, "m.res_brown")
		_handle(k, "m.res_brown")
		k.push(k.at(Vector3(0, 0.156, 0)))
		_lid(k, "m.res_brown")
		k.pop()
		k.pop()
	k.pop()


## along the west wall: what holds the tea, and a row of things that are too old to be used and are used
static func _shelf(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(TX0, 0, 9.8)))      # (its x runs north, its z into the room)
	_board(k, "m.res_dark", -3.0, 0.0, 0.03, 3.0, 0.84, 0.52, "nbt")
	_board(k, "m.res_bench", -3.05, 0.84, 0.03, 3.05, 0.90, 0.56, "n")
	for j in 6:
		k.bx("m.res_wood", -2.92 + 0.985 * j, 0.10, 0.52, -2.92 + 0.985 * j + 0.92, 0.78, 0.535, 0.006, "n")
		k.ball("m.brassl", Vector3(-2.92 + 0.985 * j + 0.46, 0.60, 0.55), 0.015, 8)
	for y: float in [1.45, 1.95]:
		_board(k, "m.res_wood", -3.0, y, 0.0, 3.0, y + 0.035, 0.30, "n")
	for j in 22:
		var x := -2.75 + 0.262 * j
		if j not in [6, 15]:
			k.put(_vessel(k, [1, 4, 2, 4, 0, 1, 4][j % 7], ["m.res_brown", "m.res_cel", "m.res_g3", "m.res_g2", "m.res_g1"][(j * 3) % 5]), k.at(Vector3(x, 1.485 if j % 2 else 1.985, 0.16), j * 1.3))
	for j in 5:
		k.put(P.jar(k, 0.12, 0.30, ["m.res_brown", "m.pot"][j % 2], true), k.at(Vector3(-2.4 + 0.42 * j, 0.90, 0.24), j * 1.0))
	for j in 7:
		k.bx("m.reed" if j < 6 else "m.res_dark", 0.55 + 0.012 * _h(j), 0.90 + 0.048 * j, 0.12, 0.84 if j < 6 else 0.71, 0.946 + 0.048 * j, 0.40, 0.006)      # bricks of tea, in leaves; the last is begun
		if j < 6:
			k.bx("m.rope", 0.69 + 0.012 * _h(j), 0.899 + 0.048 * j, 0.119, 0.70 + 0.012 * _h(j), 0.947 + 0.048 * j, 0.4015, 0.0, "tb")
	k.put(P.basket(k, 0.16, 0.20, "m.reed"), k.at(Vector3(1.5, 0.90, 0.28)))
	k.lathe_at("m.brz2", V(2.3, 0.28), PackedVector2Array([V(0.0, 0.904), V(0.11, 0.904), V(0.19, 0.96), V(0.21, 1.05), V(0.21, 1.05), V(0.20, 1.05), V(0.18, 0.965), V(0.10, 0.914), V(0.0, 0.914)]), 26)
	k.sol_box(-3.05, 0.0, 0.0, 3.05, 0.90, 0.56)
	k.sol_box(-3.0, 1.4, 0.0, 3.0, 2.2, 0.30)
	k.pop()


# ------------------------------------------------------------------ THE WAY: on the left what comes in, on the right the same when it goes out
static func _way_xf() -> Transform3D:      # (local -z goes in; the origin is the joint with the Round)
	var s := sqrt(0.5)
	return Transform3D(Basis(Vector3(-s, 0, s), Vector3.UP, Vector3(-s, 0, -s)), WAY_O)


static func _way_t(x: float) -> float:      # how far in the wall stands, at x across
	return (WAY_END - WAY_O.x) / sqrt(0.5) + x


static func _way(k: Kit, z: Variant) -> void:
	k.push(_way_xf())
	var w := WAY_W
	k.flat("f.gran", PackedVector2Array([V(-w, 0), V(w, 0), V(w, -_way_t(w)), V(-w, -_way_t(-w))]), 0.0)
	k.sol_floor(PackedVector2Array([V(-w - 0.5, 0), V(w + 0.5, 0), V(w + 0.5, -_way_t(w) - 2.0), V(-w - 0.5, -_way_t(-w) - 2.0)]), 0.0, 0.5)
	var joint := M.Flat.new(V(-w, -0.7), V(w, -0.7), V(0, -5))
	var op := {"s": w, "w": 3.0, "h": 4.2, "rise": 2.3}
	M.wall(k, "m.wall", joint, 0.7, 0.0, 4.7, [op], {"revkey": "m.lime", "sillkey": "m.hone"})
	# the joint with the Round: its wall is a ring and this one is straight, and at the jambs there are six centimetres between them. A rib of stone
	# goes round over the joint, and a threshold under it
	for q: Array in [[-0.034, 0.10, 0.072], [-0.056, -0.03, 0.040]]:
		M.band(k, "m.hone", joint, op, q[0], q[1], 0.70 - float(q[2]), 0.68 + float(q[2]))
		M.band(k, "m.hone", M.Flat.new(V(-w, q[2]), V(w, q[2]), V(0, 5)), op, q[0], q[1], 0.0, 0.02)
	k.bx("m.hone", -1.47, 0.0, -0.075, 1.47, 0.015, 0.075, 0.006, "b")
	var spring := 1.95
	var rise := 2.55
	for e: float in [-1.0, 1.0]:
		M.wall(k, "m.lime", M.Flat.new(V(e * w, 0), V(e * w, -_way_t(e * w)), V(0, -6)), 0.6, 0.0, spring + 0.1, [])
		P.mould(k, "m.hone", M.Flat.new(V(e * w, -0.7), V(e * w, -_way_t(e * w)), V(0, -6)), 0.0, P.skirting(0.28, 0.05))
	# a boat's inside, upside down: strake over strake
	var n := 14
	for j in n:
		var a := -1.0 + 2.0 * j / n
		var b := -1.0 + 2.0 * (j + 1) / n
		var lap := 0.016 * (1.0 if b <= 0.0 else -1.0)
		var pa := V(a * w, spring + rise * (1.0 - a * a))
		var pb := V(b * w, spring + rise * (1.0 - b * b))
		var nn := V(pb.y - pa.y, pa.x - pb.x).normalized()
		nn = nn if nn.y < 0.0 else -nn
		if a < 0.0:
			pb += nn * 0.016
		else:
			pa += nn * 0.016
		var l := pa.distance_to(pb)
		var N := Vector3(nn.x, nn.y, 0)
		var ta := _way_t(a * w)
		var tb := _way_t(b * w)
		M.q4(k, "m.res_wood", [Vector3(pa.x, pa.y, 0), Vector3(pa.x, pa.y, -ta), Vector3(pb.x, pb.y, -tb), Vector3(pb.x, pb.y, 0)], [N, N, N, N], [V(j * 0.37, 0), V(j * 0.37, ta), V(j * 0.37 + l, tb), V(j * 0.37 + l, 0)])
		var edge := pb if a < 0.0 else pa
		var way := V(pb.x - pa.x, pb.y - pa.y).normalized() * (1.0 if a < 0.0 else -1.0)
		var te := tb if a < 0.0 else ta
		M.q4(k, "m.res_dark", [Vector3(edge.x, edge.y, 0), Vector3(edge.x, edge.y, -te), Vector3(edge.x - nn.x * 0.018, edge.y - nn.y * 0.018, -te), Vector3(edge.x - nn.x * 0.018, edge.y - nn.y * 0.018, 0)], [Vector3(way.x, way.y, 0), Vector3(way.x, way.y, 0), Vector3(way.x, way.y, 0), Vector3(way.x, way.y, 0)], [V(0, 0), V(0, te), V(0.018, te), V(0.018, 0)])
		if lap > 9.0:
			break
	for t: float in [1.5, 3.7, 5.9, 8.1, 10.3, 12.5]:
		M.rib(k, "m.res_dark", Vector3(0, spring, -t), Vector3.RIGHT, 2.0 * w - 0.20, rise - 0.12, 0.11, 0.12, {"feet": spring, "solid": false, "n": 28})
	k.bx("m.res_dark", -0.07, spring + rise - 0.17, -15.6, 0.07, spring + rise + 0.02, 0.0, 0.0, "ns")
	# the two walls: shelf for shelf the same nine things
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * e), Vector3(e * w, 0, -6.4)))
		for y: float in [0.86, 1.42]:
			_board(k, "m.res_wood", -4.6, y, 0.0, 4.6, y + 0.035, 0.30, "n")
			for s: float in [-4.3, -2.15, 0.0, 2.15, 4.3]:
				k.bx("m.res_dark", s - 0.03, y - 0.20, 0.0, s + 0.03, y, 0.03, 0.0, "tn")
				_spar(k, "m.res_dark", Vector3(s, y - 0.15, 0.02), Vector3(s, y - 0.003, 0.26), 0.035, 0.035)
		k.sol_box(-4.6, 0.80, 0.0, 4.6, 1.75, 0.31)
		_pairs(k, e)
		k.pop()
	for t: float in [4.4, 8.4, 12.4]:      # (the last one does not reach the hall behind the wall)
		k.put(P.lantern(k, 0.62, 0.17, 0.44), k.at(Vector3(0, spring + rise - 0.17, -t)))
		z.omni(_way_xf() * Vector3(0, 2.75, -t), Color(1.0, 0.76, 0.50), 1.45, 7.6 if t < 10.0 else 5.2, {"att": 1.2, "fog": 0.6, "gi": 0})
	k.pop()
	# the hall's wall, and the door in it: one comes up to it on the slant
	var end := M.Flat.new(V(WAY_END, -13.46), V(WAY_END, -8.94), V(-34, -11))
	var d := {"s": 2.86, "w": 2.4, "h": 3.4, "rise": 1.9}
	M.wall(k, "m.lime", end, -30.6 - WAY_END, 0.0, 4.7, [d], {"revkey": "m.lime", "sillkey": "m.hone"})
	M.band(k, "m.mold", end, d, 0.0, 0.06, -0.062, 0.0)
	M.band(k, "m.black", end, d, 0.06, 0.27, -0.030, 0.0)
	M.band(k, "m.terra", end, d, 0.27, 0.33, -0.046, 0.0)
	k.flat("f.gran", R(WAY_END, -11.8, -30.6, -9.4), 0.0)
	# a small lantern right before it, off the way's own line, since the door is: shut, the leaf stops its light, and opened it lets a fan of it into the hall
	k.put(P.lantern(k, 0.16, 0.13, 0.32), k.at(Vector3(-31.9, 3.66, -10.6)))
	z.omni(Vector3(-31.9, 2.72, -10.6), Color(1.0, 0.76, 0.50), 1.30, 5.6, {"att": 1.2, "fog": 0.5, "gi": 0, "shadow": true, "far": 40.0, "name": "WayDoor"})
	P.door(z, "res.lens.door", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-30.6, 0, -10.6)), 2.4, 3.4, {"rise": 1.9, "back": 0.04, "name": "the Restoration Halls' door"})
	z.probe(_way_xf() * Vector3(0, 2.2, -8.0), Vector3(12.5, 4.8, 12.5), {"far": 18.0, "blend": 0.4, "box": false})


## nine things on two shelves: e -1: as they were handed in, each with a ticket; e +1: as they are fetched. Opposite each other
static func _pairs(k: Kit, e: float) -> void:
	var well := e > 0.0
	for j in 9:
		var x := (-3.9 + 1.95 * (j / 2) + (0.95 if j % 2 else 0.0)) * -e      # (one wall is the other's mirror)
		var y := 0.895 if j % 2 == 0 else 1.455
		k.push(k.at(Vector3(x, y, 0.15), (0.25 * sin(j * 2.7)) * -e))
		match j:
			0, 5:      # a jar
				var key := "m.res_brown" if j == 0 else "m.res_g3"
				if well:
					k.put(_vessel(k, 2, key), k.at(Vector3.ZERO))
				else:
					_shards(k, key, 9, 0.16)
			1:      # an hourglass: its glass is gone, and the sand is in a dish
				if well:
					P.hourglass(k, 0.30, 0.075, {})
				else:
					for yy: float in [0.0, 0.284]:
						k.lathe("m.brass", PackedVector2Array([V(0.0, yy), V(0.092, yy), V(0.092, yy), V(0.098, yy + 0.008), V(0.092, yy + 0.016), V(0.092, yy + 0.016), V(0.0, yy + 0.016)]), 22)
					for i in 4:
						k.lathe_at("m.brass", V(cos(TAU * (i + 0.5) / 4.0), sin(TAU * (i + 0.5) / 4.0)) * 0.084, PackedVector2Array([V(0.004, 0.016), V(0.007, 0.024), V(0.003, 0.09), V(0.007, 0.15), V(0.003, 0.21), V(0.007, 0.276), V(0.004, 0.284)]), 7)
					k.put(_vessel(k, 3, "m.res_brown"), k.at(Vector3(0.24, 0.0, 0.0)))
					k.lathe_at("m.days", V(0.24, 0.0), PackedVector2Array([V(0.080, 0.045), V(0.0, 0.085)]), 18)
			2:      # a stool, on two legs, and on three
				for i in 3:
					var a := TAU * i / 3.0
					if well or i != 1:
						k.tube("m.maho", PackedVector3Array([Vector3(cos(a) * 0.12, 0.0, sin(a) * 0.10), Vector3(cos(a) * 0.07, 0.30, sin(a) * 0.06)]), 0.014, 7, true)
				if well:
					k.lathe("m.maho", PackedVector2Array([V(0.0, 0.29), V(0.13, 0.29), V(0.14, 0.31), V(0.13, 0.335), V(0.0, 0.33)]), 24)
				else:
					k.push(k.at(Vector3(0, 0.0, 0)) * Transform3D(Basis(Vector3.BACK, 0.0), Vector3(0.0, 0.0, 0.0)))
					k.lathe("m.maho", PackedVector2Array([V(0.0, 0.29), V(0.13, 0.29), V(0.14, 0.31), V(0.13, 0.335), V(0.0, 0.33)]), 24, 0.0, PI * 1.45)
					k.pop()
					k.tube("m.maho", PackedVector3Array([Vector3(-0.28, 0.014, 0.05), Vector3(-0.05, 0.014, 0.11)]), 0.014, 7, true)
			3:      # a bell, cracked; and rung
				P.bell(k, 0.11, 0.22, "m.brz2")
				if not well:
					k.tube("m.black", PackedVector3Array([Vector3(0.105, 0.004, 0.036), Vector3(0.095, 0.07, 0.040), Vector3(0.085, 0.12, 0.028), Vector3(0.070, 0.16, 0.030)]), 0.0022, 4)
			4:      # a book: loose leaves, and bound
				if well:
					k.put(P.pecha(k, 0.20, 0.13, "c.saff", 0.40), k.at(Vector3(-0.16, 0.07, 0.0), PI * 0.5))
				else:
					for i in 14:
						k.push(k.at(Vector3(0.05 * sin(i * 3.0), 0.002 + 0.006 * i, 0.03 * cos(i * 5.0)), 0.5 * sin(i * 7.0)))
						k.bx("m.res_paper" if i % 3 else "m.parch", -0.19, 0.0, -0.075, 0.19, 0.0035, 0.075, 0.0, "b")
						k.pop()
			6:      # a pair of spectacles for somebody far-sighted; a clock
				_board(k, "m.maho", -0.11, 0.0, -0.06, 0.11, 0.34, 0.06)
				if well:
					k.lathe_z("m.white", Vector3(0, 0.23, 0.06), 0.085, 0.004, 28)
					k.bx("m.black", -0.003, 0.23, 0.0645, 0.003, 0.295, 0.0665)
					k.bx("m.black", 0.0, 0.227, 0.0645, 0.045, 0.233, 0.0665)
				else:
					k.lathe_z("m.black", Vector3(0, 0.23, 0.060), 0.085, 0.001, 28)
					k.put(_gear_part(k, 0.048, 24), k.at(Vector3(0.02, 0.235, 0.064)))
					k.put(_gear_part(k, 0.028, 16), k.at(Vector3(0.20, 0.004, 0.05)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			7:      # a plate
				if well:
					k.push(k.at(Vector3(0, 0.0, -0.07)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.22), Vector3(0, 0, -0.17)))
					k.lathe("m.res_cel", PackedVector2Array([V(0.0, 0.004), V(0.09, 0.004), V(0.165, 0.026), V(0.165, 0.026), V(0.160, 0.030), V(0.088, 0.010), V(0.0, 0.010)]), 32)
					k.tube("m.res_gold", PackedVector3Array([Vector3(-0.158, 0.0285, 0.02), Vector3(-0.09, 0.012, 0.0), Vector3(-0.02, 0.0115, 0.035), Vector3(0.05, 0.0115, 0.02), Vector3(0.09, 0.012, 0.06), Vector3(0.14, 0.0245, 0.07)]), 0.0018, 4)
					k.pop()
				else:
					_shards(k, "m.res_cel", 6, 0.17)
			8:      # a shoe: the sole is off; and on. (It is a right one)
				k.put(P.overshoe(k, "c.felt"), k.at(Vector3(0, 0.0 if well else 0.02, 0), 0.4))
				if not well:
					k.bx("m.res_dark", -0.26, 0.0, -0.05, -0.06, 0.012, 0.05, 0.004)
		if not well:
			k.tube("m.rope", PackedVector3Array([Vector3(0.05, -0.012, 0.13), Vector3(0.05, -0.09, 0.155)]), 0.0014, 3)
			k.quad("m.parch", Vector3(0.02, -0.15, 0.156), Vector3(0.08, -0.15, 0.156), Vector3(0.08, -0.085, 0.156), Vector3(0.02, -0.085, 0.156), Vector3.BACK)
		k.pop()


static func _shards(k: Kit, key: String, n: int, r: float) -> void:
	for i in n:
		var a := i * 2.39996
		var d := r * sqrt((i + 0.3) / n)
		var s := 0.035 + 0.022 * _h(i * 3.0 + r)
		k.push(k.at(Vector3(cos(a) * d, 0.004 + 0.016 * (i % 3), sin(a) * d * 0.62), a) * Transform3D(Basis(Vector3.RIGHT, 0.16 * sin(i * 3.0)), Vector3.ZERO))
		k.taper(key, PackedVector2Array([V(-s, -s * 0.5), V(s * 0.7, -s * 0.9), V(s * 1.1, s * 0.5), V(-s * 0.2, s)]), 0.0, PackedVector2Array([V(-s * 0.97, -s * 0.48), V(s * 0.68, -s * 0.87), V(s * 1.07, s * 0.48), V(-s * 0.19, s * 0.97)]), 0.009, {"bot": true})
		k.pop()


# ------------------------------------------------------------------ THE LIGHT: the valley's north is where its sun is
const AMBER := Color(1.0, 0.70, 0.40)
const DAYC := Color(0.76, 0.86, 1.0)

## a lamp on two arms: whoever works draws it to where it is wanted. (part; the wall is at its back, z 0; it hangs 0.56 under the bracket and 1.5 m out)
static func _swing(k: Kit) -> String:
	if not k.has_part("res_swing"):
		var p := k.part("res_swing", 0.0)
		p.bx("m.iron", -0.05, -0.12, 0.0, 0.05, 0.12, 0.022, 0.004, "n")
		p.tube("m.iron", PackedVector3Array([Vector3(0, -0.09, 0.045), Vector3(0, 0.09, 0.045)]), 0.012, 7, true)
		p.tube("m.brassl", PackedVector3Array([Vector3(0, 0.0, 0.045), Vector3(-0.42, 0.0, 0.72)]), 0.010, 7)
		p.tube("m.iron", PackedVector3Array([Vector3(-0.42, -0.05, 0.72), Vector3(-0.42, 0.045, 0.72)]), 0.013, 8, true)
		p.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(-0.42, -0.02, 0.72), Vector3(0.0, -0.02, 1.50), Vector3(0.0, -0.38, 1.50)]), 0.05, 4), 0.009, 7)
		p.push(p.at(Vector3(0, -0.56, 1.50)))
		p.lathe("m.brassl", PackedVector2Array([V(0.165, -0.02), V(0.160, 0.0), V(0.120, 0.075), V(0.045, 0.135), V(0.022, 0.185), V(0.0, 0.19)]), 26)
		p.lathe("m.white", PackedVector2Array([V(0.1630, -0.0195), V(0.108, 0.070), V(0.030, 0.135), V(0.0, 0.160)]), 26, 0.0, TAU, true)
		p.ball("g.res_lamp", Vector3(0, 0.045, 0), 0.040, 12)
		p.pop()
	return "res_swing"


static func _light(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.res_day", "up", 1.0, 0.02)
	host.call("with_day", "p.res_ring", "up", 1.0, 0.02)
	host.call("with_day", "p.res_sky", "up", 1.0, 0.02)
	host.call("with_day", "g.res_ice", "energy", 0.42, 0.008)
	# the hall: four rows of glass, and the sun by twenty wheels
	for j in 4:
		for x: float in [-22.5, -7.5]:
			z.lit(z.area(Vector3(x, EAVE + 1.10, LZ0 + TOOTH * j + 0.20), Vector3(0, -0.62, 1), 14.0, 1.7, DAYC, 0.40, 22.0, {"spec": 0.4, "fog": 0.6}), "day", 0.02)
	var sun: SpotLight3D = z.sun("Sun", Vector3(-15.0, 6.4, -8.0), 18.5, 11.5, {"az": Vector2(-76, 76), "reach": 60.0, "soft": 0.08})
	_beams(z, "Wheels", Vector3(LX0, 0.03, LZ0), Vector3(LX1, 8.7, LZ1), sun)
	for e: float in [-1.0, 1.0]:      # (nothing by the sides, nor over the walls' heads)
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(-15.0 + e * 16.4, 4.6, -7.7)), Vector3(0.3, 9.2, 20.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(16.0, 3.7, -17.2)), Vector3(29.4, 7.6, 0.3)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(16.0, 7.35, -7.7)), Vector3(29.4, 0.2, 19.0)])
	for x: float in [-30.5, 0.8]:      # (... nor through the binders' walls, nor over the cold and the table but by the eye in its roof)
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(x, 2.95, 9.6)), Vector3(0.3, 6.2, 16.8)])
	for q: Array in [[16.0, 4.9, 29.8, 6.2], [16.0, 14.75, 29.8, 6.3], [10.8, 9.8, 19.4, 3.6], [27.5, 9.8, 6.8, 3.6]]:
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(q[0], 4.95, q[1])), Vector3(q[2], 0.2, q[3])])
	for j in 12:
		var g := TAU * j / 12.0
		z.cast_only.append([Transform3D(Basis(Vector3.UP, -g), Vector3(RING.x + cos(g) * 2.18, 4.80, RING.y + sin(g) * 2.18)), Vector3(1.12, 0.3, 1.46)])
	z.sun("Eye", Vector3(RING.x, 4.62, RING.y), 1.75, 11.0, {"az": Vector2(-75, 75), "reach": 24.0, "soft": 0.05})
	for x: float in BAYS:      # a lamp for every bench
		k.put(_swing(k), k.at(Vector3(x + 0.25, 2.78, LZ0)))
		z.lit(z.omni(Vector3(x + 0.25, 1.96, LZ0 + 1.52), AMBER, 1.5, 5.8, {"att": 1.25, "fog": 0.5, "spec": 0.4}), "night", 0.10)
		if x != -15.0:
			k.put(_swing(k), k.at(Vector3(x - 0.25, 2.78, LZ1), PI))
			z.lit(z.omni(Vector3(x - 0.25, 1.96, LZ1 - 1.52), AMBER, 1.3, 5.4, {"att": 1.25, "fog": 0.5, "spec": 0.4}), "night", 0.10)
	# the bowl's own: two on the ends of the beams it hangs from, on the side of the nail
	var base := along(BOWL_X, 0.0)
	for s: float in [-1.0, 1.0]:
		k.push(base)
		k.push(k.at(Vector3(-4.38, WIRE_W - 0.06, s * 1.81)))
		k.tube("m.brassl", PackedVector3Array([Vector3(0.05, 0.02, 0), Vector3(-0.12, 0.02, 0), Vector3(-0.12, -0.10, 0)]), 0.011, 6)
		k.lathe_at("m.brassl", V(-0.12, 0.0), PackedVector2Array([V(0.125, -0.235), V(0.120, -0.22), V(0.075, -0.13), V(0.022, -0.095), V(0.0, -0.09)]), 22)
		k.push(k.at(Vector3(-0.12, 0, 0)))
		k.lathe("m.white", PackedVector2Array([V(0.1235, -0.234), V(0.072, -0.135), V(0.030, -0.110), V(0.0, -0.100)]), 22, 0.0, TAU, true)
		k.pop()
		k.ball("g.res_lamp", Vector3(-0.12, -0.175, 0), 0.034, 10)
		k.pop()
		k.pop()
		z.lit(z.spot(base * Vector3(-4.50, WIRE_W - 0.42, s * 1.81), base * Vector3(0.0, 0.75, 0.0), AMBER, 6.5, 9.5, 27.0, {"att": 0.8, "fog": 0.8, "shadow": s < 0.0, "edge": 0.5}), "night", 0.06)
	# by day the bowl has the second row of windows over it to itself: what hangs there throws its shadow on the sand
	z.lit(z.spot(Vector3(-15.0, 8.1, -12.3), base * Vector3(0.1, 0.6, 0.0), Color(0.86, 0.92, 1.0), 12.0, 12.5, 21.0, {"att": 0.5, "fog": 0.9, "spec": 0.08, "shadow": true, "edge": 0.6, "soft": 0.35}), "day", 0.01)
	# the fire room: a ring of day about the chimney, what comes down it, and three fires
	var c := KILN
	z.lit(z.omni(Vector3(c.x, 6.62, c.z), DAYC, 3.6, 13.0, {"att": 0.95, "fog": 0.5, "spec": 0.3, "stands": "the ring of day about the chimney", "name": "Ring"}), "day", 0.02)
	z.lit(z.area(Vector3(FX1 - 0.25, ROSE.y, ROSE.x), Vector3(-1, -0.12, 0), 2.6, 2.6, DAYC, 1.7, 19.0, {"spec": 0.5, "fog": 0.7}), "day", 0.02)
	z.lit(z.spot(Vector3(c.x, 6.9, c.z), Vector3(c.x + 0.25, 0.0, c.z), Color(0.84, 0.91, 1.0), 9.0, 9.0, 13.0, {"att": 0.5, "fog": 2.2, "edge": 0.5}), "day", 0.02)
	for a: float in [320.0, 50.0, 140.0, 230.0]:
		z.omni(c + S.pol(4.0, a, 0.62), Color(1.0, 0.70, 0.43), 0.95, 6.2, {"att": 1.15, "fog": 0.5, "spec": 0.3, "gi": 0.55, "name": "Mouth%d" % int(a)})
	z.omni(Vector3(c.x - 1.0, 1.75, c.z - 0.9), Color(1.0, 0.72, 0.44), 0.55, 4.4, {"att": 1.2, "fog": 0.6, "spec": 0.4, "gi": 0})
	z.omni(FURN + S.pol(1.85, 145.0, 1.35), Color(1.0, 0.78, 0.53), 2.0, 9.5, {"att": 1.2, "fog": 0.7, "spec": 0.5, "gi": 0.6})
	z.omni(Vector3(25.65, 1.35, -14.0), Color(1.0, 0.72, 0.46), 0.8, 4.4, {"att": 1.2, "fog": 0.5, "spec": 0.4})
	for x: float in [21.45, 26.0]:      # ... and over the seals two lamps, that are never put out: they are for whoever has lost something with a seal on it
		k.put(_swing(k), k.at(Vector3(x, 4.42, LZ0)))
		z.omni(Vector3(x, 3.60, LZ0 + 1.42), AMBER, 1.35, 5.6, {"att": 1.2, "fog": 0.5, "spec": 0.35})
	for s: float in [-9.0, -5.0]:
		k.put(P.desk_lamp(k), k.at(Vector3(29.62, 0.76, s), -PI * 0.5))
	z.lit(z.omni(Vector3(28.95, 1.55, -7.0), Color(1.0, 0.80, 0.48), 1.2, 5.5, {"att": 1.2, "fog": 0.4, "spec": 0.3}), "night", 0.15)
	z.lit(z.omni(Vector3(15.0, 2.9, -0.6), AMBER, 1.0, 6.5, {"att": 1.2, "fog": 0.5, "spec": 0.3}), "night", 0.12)
	k.put(P.lantern(k, 0.9, 0.15, 0.40), k.at(Vector3(15.0, 4.6, -0.6)))
	# ... and in the morning, until the Dark, the sun comes in by the rose: a wheel of it goes down the kiln, and over the floor to the potters
	z.sun("Rose", Vector3(30.3, ROSE.y, ROSE.x), 1.95, 12.0, {"az": Vector2(38, 112), "reach": 46.0, "soft": 0.05})
	for j in 16:
		var g := TAU * j / 16.0
		z.cast_only.append([Transform3D(Basis(Vector3.RIGHT, g), Vector3(30.32, ROSE.y + cos(g) * 1.98, ROSE.x + sin(g) * 1.98)), Vector3(0.3, 1.22, 0.86)])
	# the binders: five windows on a yard, and the sun on the yard's far wall
	for x: float in [-24.0, -9.0]:
		z.lit(z.area(Vector3(x, 2.1, 16.35), Vector3(0, 0.02, -1), 9.0, 2.2, Color(0.80, 0.88, 1.0), 0.62, 15.0, {"spec": 0.4, "fog": 0.6}), "day", 0.02)
	z.lit(z.area(Vector3(-15.0, 6.6, 20.6), Vector3(0, -1, 0.05), 28.0, 4.6, Color(0.70, 0.83, 1.0), 0.55, 10.0, {"spec": 0.0, "fog": 0.0}), "day", 0.01)
	z.sun("Yard", Vector3(-15.0, 1.5, 21.5), 17.0, 9.0, {"az": Vector2(-80, 80), "reach": 30.0, "soft": 0.10})
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(-15.0, 5.75, 9.6)), Vector3(33.0, 0.3, 16.8)])
	z.lit(z.area(Vector3(-15.0, 2.25, 16.35), Vector3(0, -0.06, -1), 3.0, 2.2, Color(0.80, 0.88, 1.0), 1.0, 13.0, {"spec": 0.4, "fog": 0.6}), "day", 0.02)
	z.lit(z.omni(Vector3(BOOK.x + 0.62, 1.72, BOOK.z + 2.90), Color(1.0, 0.82, 0.50), 2.1, 6.4, {"att": 1.2, "fog": 0.5, "spec": 0.25, "gi": 0}), "night", 0.18)
	for x: float in SEWING:
		k.put(P.desk_lamp(k), k.at(Vector3(x + 0.02, 0.76, TABLE_Z)))
		z.lit(z.omni(Vector3(x, 1.72, TABLE_Z), Color(1.0, 0.82, 0.50), 1.35, 5.2, {"att": 1.25, "fog": 0.5, "spec": 0.25}), "night", 0.22)
	for x: float in [-22.6, -7.4]:
		z.lit(z.omni(Vector3(x, 2.6, 7.4), AMBER, 1.0, 5.6, {"att": 1.2, "fog": 0.5, "spec": 0.2}), "night", 0.08)
		k.put(P.lantern(k, 1.7, 0.13, 0.34), k.at(Vector3(x, 4.6 if absf(x + 22.6) < 0.1 else 4.6, 7.4)))
	for x: float in [-27.0, -15.0, -3.0]:      # ... and three by the wall where the books wait
		z.lit(z.omni(Vector3(x, 2.85, 4.5), AMBER, 1.15, 7.0, {"att": 1.15, "fog": 0.5, "spec": 0.2, "gi": 0.8 if x == -15.0 else 0.0}), "night", 0.06)
		k.put(P.lantern(k, 1.9, 0.12, 0.32), k.at(Vector3(x, 5.12, 4.5)))
	# last winter
	z.lit(z.area(Vector3(7.3, 1.7, 15.95), Vector3(0, 0.0, -1), 9.5, 2.8, Color(0.74, 0.94, 0.95), 0.62, 15.0, {"spec": 0.5, "fog": 1.2}), "day", 0.015)
	k.put(P.lantern(k, 0.42, 0.12, 0.30), k.at(Vector3(7.3, 3.55, 5.6)))
	z.omni(Vector3(7.3, 2.45, 5.6), Color(1.0, 0.74, 0.46), 0.75, 5.5, {"att": 1.2, "fog": 0.8, "spec": 0.4})
	# the table: an eye of day, three windows, and a fire that is never let out
	z.lit(z.area(Vector3(RING.x, 4.45, RING.y), Vector3(0.02, -1, 0), 2.8, 2.8, DAYC, 1.05, 11.0, {"spec": 0.4, "fog": 1.2}), "day", 0.02)
	z.lit(z.area(Vector3(RING.x, 1.95, 16.85), Vector3(0, 0, -1), 11.5, 1.7, DAYC, 0.50, 13.0, {"spec": 0.4, "fog": 0.5}), "day", 0.02)
	z.lit(z.omni(Vector3(RING.x, 0.0, RING.y) + S.pol(6.80, 19.5, 0.62), AMBER, 0.75, 3.0, {"att": 1.2, "fog": 0.3, "spec": 0.3, "gi": 0}), "night", 0.45)
	z.omni(Vector3(RING.x, 0.95, RING.y), Color(1.0, 0.70, 0.42), 1.3, 7.2, {"att": 1.15, "fog": 0.7, "spec": 0.3})
	for a: float in [45.0, 135.0, 225.0, 315.0]:
		var p := S.pol(4.6, a)
		var at := Vector3(RING.x + p.x, 0, RING.y + p.z)
		k.put(P.lantern(k, 1.45, 0.13, 0.34), k.at(at + Vector3(0, 3.50, 0)))
		z.lit(z.omni(at + Vector3(0, 1.72, 0), AMBER, 1.05, 5.2, {"att": 1.2, "fog": 0.5, "spec": 0.3}), "night", 0.10)
	var without := ["m.brass", "m.brassl", "m.gilt", "m.brz2", "g.res_lens", "g.res_ember", "g.res_glass", "m.brass.s", "m.brassl.s", "m.gilt.s", "m.brz2.s"]
	z.bounce(Vector3(-15.0, 4.35, -7.825), Vector3(32.4, 10.2, 19.15), {"energy": 0.50, "prop": 0.45, "without": without})
	z.bounce(Vector3(15.8, 3.6, -7.825), Vector3(30.4, 8.6, 19.15), {"energy": 1.4, "prop": 0.62, "more": true, "without": without})
	z.bounce(Vector3(-15.0, 3.2, 12.925), Vector3(32.4, 7.6, 22.15), {"energy": 1.0, "prop": 0.56, "more": true, "without": without})
	z.bounce(Vector3(15.8, 2.2, 9.925), Vector3(30.4, 5.8, 16.15), {"energy": 0.9, "prop": 0.56, "more": true, "without": without})
	z.probe(Vector3(-15.0, 4.4, -7.7), Vector3(30.4, 8.9, 17.8), {"off": Vector3(0, -1.6, 0.6), "far": 45.0})
	z.probe(Vector3(15.8, 3.5, -7.7), Vector3(28.8, 7.4, 17.8), {"off": Vector3(-5.6, -1.2, 3.0), "far": 36.0})
	z.probe(Vector3(-15.0, 2.7, 9.8), Vector3(30.4, 5.6, 14.8), {"off": Vector3(0, -0.8, 0.6), "far": 34.0})
	z.probe(Vector3(7.3, 1.9, 9.8), Vector3(11.8, 3.9, 14.8), {"off": Vector3(0, -0.1, 0), "far": 18.0})
	z.probe(Vector3(22.3, 2.3, 9.8), Vector3(15.8, 4.8, 14.8), {"off": Vector3(0, 0.3, 2.2), "far": 20.0})
	z.dust(Vector3(-15, 4.0, -7.7), Vector3(28, 7.0, 16), 420, Color(1.0, 0.95, 0.84), 0.011)
	z.dust(Vector3(15.8, 3.0, -7.7), Vector3(26, 5.0, 16), 220, Color(1.0, 0.88, 0.70), 0.010)
	z.dust(Vector3(-15, 2.4, 10.0), Vector3(27, 4.0, 13), 200, Color(1.0, 0.95, 0.84), 0.009)
	z.set_meta("airs", [
		{"box": AABB(Vector3(KILN.x - 2.3, -1, KILN.z - 2.3), Vector3(4.6, 6.0, 4.6)), "fog": 3.4, "exp": 1.35},
		{"box": AABB(Vector3(FX0 - 0.4, -1, 2.0), Vector3(12.0, 5.2, 15.6)), "fog": 5.0, "exp": 1.22},
		{"box": AABB(Vector3(-44, -1, -24), Vector3(12.8, 6.0, 14.5)), "fog": 1.6, "exp": 1.15}])


static func _beams(z: Variant, nm: String, lo: Vector3, hi: Vector3, sun: SpotLight3D) -> void:
	var b := BoxMesh.new()
	b.size = hi - lo
	var st := SurfaceTool.new()
	st.append_from(b, 0, Transform3D(Basis.IDENTITY, (lo + hi) * 0.5))
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_restore_beams.gdshader")
	s.set_shader_parameter("lo", lo)
	s.set_shader_parameter("hi", hi)
	s.set_shader_parameter("roof", Vector4(EAVE, RISE, TOOTH, LZ0))
	s.set_shader_parameter("bays", Vector4(BAYS[0], BAY, HALF, 5.0))
	s.set_shader_parameter("eye_at", EYE)
	s.set_shader_parameter("sun", sun.position)
	s.set_shader_parameter("k", 0.0050)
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


# ------------------------------------------------------------------ what else a hand finds
static func _tea_cup(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var az := _seat_az(WHOLE)
	var c := S.pol(4.72, az)
	var at := Vector3(RING.x + c.x, 0.76, RING.y + c.z)
	k.push(k.at(at, 0.4))
	k.bx("c.white", -0.11, 0.0, -0.11, 0.11, 0.003, 0.11, 0.0, "b")
	k.pop()
	var q := Kit.new()
	q.put(_cup(q, "m.white", 0), Transform3D.IDENTITY)
	var cup: Node3D = z.mover("Whole", q, k.at(at + Vector3(0, 0.003, 0)))
	var st := {"t": 9.0}
	z.use(at + Vector3(0, 0.12, 0), "Drink from the whole cup", func(_c: Variant = null) -> bool:
		if float(st["t"]) < 2.5:
			return false
		st["t"] = 0.0
		host.call("sound", "bowl", z.transform * at, 0.4)
		host.call("toast", "Tea", "Forty cups, and thirty-nine of them have been in pieces. The whole one is for visitors.\n\nIt will do until it has been dropped.", 7.0)
		return true, {"id": "cup", "name": "The whole cup", "sub": "It stands by itself, on a cloth", "reach": 2.0, "shapes": [cup]})
	z.tick(func(dt: float) -> void:
		var t: float = st["t"]
		if t > 2.5:
			return
		st["t"] = t + dt
		var f := sin(PI * clampf(t / 2.4, 0.0, 1.0))
		cup.position = at + Vector3(0, 0.003 + 0.34 * f, 0) + Vector3(c.x, 0, c.z).normalized() * 0.42 * f
		cup.basis = Basis(Vector3(-c.z, 0, c.x).normalized(), -0.9 * f * f))


# ------------------------------------------------------------------ the whole
## what the southern rooms are made of beside what the northern ones are: a stuff both have gets a second name, but for what gives light itself
static func _join(k: Kit, z: Variant, north: Dictionary) -> void:
	var south: Dictionary = k.bufs
	k.bufs = north
	for key: String in south:
		if not north.has(key):
			north[key] = south[key]
		elif key.left(2) in ["m.", "f.", "c.", "h."]:
			z.mats.call("add", key + ".s", z.mats.call("spec", key))
			north[key + ".s"] = south[key]
		else:
			var a: Variant = north[key]
			var b: Variant = south[key]
			var v: PackedVector3Array = a.v
			var n: PackedVector3Array = a.n
			var t: PackedFloat32Array = a.t
			var u: PackedVector2Array = a.u
			var i: PackedInt32Array = a.i
			var o := v.size()
			v.append_array(b.v)
			n.append_array(b.n)
			t.append_array(b.t)
			u.append_array(b.u)
			for j: int in (b.i as PackedInt32Array):
				i.append(o + j)
			a.v = v
			a.n = n
			a.t = t
			a.u = u
			a.i = i


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(-29.0, 0.1, -10.6), -95.0])
	_way(k, z)
	_lens_walls(k)
	_lens_roof(k)
	_great(k, z)
	_nail(k)
	_copies(k)
	_great_lens(k, z)
	_lens_walls_things(k)
	_about(k)
	_boards_of_arches(k)
	_fire(k, z)
	var north: Dictionary = k.bufs      # (the engine gives a mesh the light of two bounce boxes and no more: the southern rooms' stuffs are meshes of their own)
	k.bufs = {}
	_books(k, z)
	_cold(k, z)
	_tea(k, z)
	_tea_cup(k, z)
	_join(k, z, north)
	_light(k, z)
	for row: Dictionary in places():
		if str(row["pose"]) == "sit":
			P.seats(k, _stool(k), row["at"])
	print("restore: %d boxes in the cold room" % boxed)
