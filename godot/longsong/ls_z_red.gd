extends RefCounted
# THE RED DOOR, THE LOST HOUSE AND THE RED STAIR (ZONES.md, part D). A threshold, then a gate that is not there, then forty-five metres of steps.
# THE VESTIBULE is a room with two round ends, and both are hung from the skirting to the springing with small boards on nails. THE LOST HOUSE is one vault that stands on the floor like
# an upturned boat, grey, so that nothing in it has a colour but what somebody said. In it the first monastery's gate stands three times: what was found of it (granite and burnt
# timber, one half), what is told of it (a painted front, struts behind), and what follows from both (cord). From one place in the Vestibule, and from no other, the three have one
# outline: `gy` and the K's below are that outline, as slopes from the eye that stands there. THE RED STAIR goes round an open well, on flights that are arches.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

# the Vestibule: two half circles and what is between them
const AX := 5.7
const MZ := 6.7
const RA := 6.3
const NZ := 0.4
const SZ := 13.0
const SPV := 4.9
const TOPV := 8.2
const DOOR := {"w": 3.0, "h": 4.4, "rise": 2.7}
const GATE := {"w": 3.0, "h": 4.6, "rise": 1.1}
const TAG_ROWS := 21
const TAG_BY := 0.122
const TAG_Y := 0.185
const MOUTH := 87.27                    # where the stair opens in the east end (it is thirty centimetres off the middle)
const FREE := [262.0, 1.590]            # the nail that is kept free: azimuth, height

# the Lost House: a parabola that stands on the floor
const LN := 14.6
const LS := 32.0
const LW := 12.0
const LH := 8.2
const BAY := 1.45
const RUN_Z := 21.0

# THE ONE OUTLINE: where one stands, how far off each of the three is, and the outline's slopes (sideways or up, a metre away)
const EYE := Vector3(0.0, 1.62, 7.0)
const NOON := Vector3(0.0, 13.1, -50.6)  # where the Assembly's eye is from here: its noon lies on this door for three weeks of autumn (days 217 to 236), and again as it goes back
const LEAN := 0.065                     # what follows from the half that was found leans: by so much a metre, away from whoever comes
const DEEP := 0.80                      # and is so deep
const AJAR := 0.246                    # how far the leaves then stand in: a hand's breadth of light between them
const D1 := 11.0
const D2 := 15.6
const D3 := 20.5
const KF := 0.0791                      # its foot
const KI := 0.115                       # inside its posts
const KO := 0.19                        # outside them
const KU := 0.19                        # under its lintel
const KT := 0.235                       # over it
const KE := 0.22                        # the lintel's ends
const KR := 0.30                        # its ridge

# the stair
const X0 := 13.5
const X1 := 20.5
const Z0 := 0.4
const Z1 := 12.4
const ZN := 2.7                         # the half landings are north of this ...
const ZS := 9.9                         # ... and the landings south of this
const BX := Vector2(17.05, 18.70)       # the flight that goes up southward
const FX := Vector2(18.85, 20.50)       # and the one that goes up northward, along the wall
const WELL := Vector2(16.1, 6.3)
const HEAD := 45.0
const STOREY := 9.0

const NOTES := [
	{"kind": "look", "id": "tags", "name": "Small boards on nails", "say": "Look at the boards", "sub": "There are more higher up", "p": Vector3(9.75, 1.5, 2.55), "reach": 2.2, "toward": Vector3(10.45, 1.62, 2.46), "wide": 1.6, "box": [10.05, 0.9, 1.75, 10.9, 2.2, 3.0],
		"title": "One each", "text": "Each has a line down it, in its own hand. The low ones are new. The high ones are as brown as the wood behind them, and were hung by people on a ladder.\n\nNone is signed."},
	{"kind": "read", "id": "wrong", "name": "A thick book", "say": "Read what is copied out", "sub": "The boards that have come down", "p": Vector3(-10.35, 1.2, 6.45), "reach": 2.0, "toward": Vector3(-10.98, 0.80, 6.45), "book": "red.wrong",
		"title": "Boards that have come down", "text": "When the cord goes, the board is picked up, copied here, and burnt.\n\n*That it would be colder here.*\n*That she would write first.*\n*The third digit.*\n*My brother.*\n*That nobody had noticed.*\n*That I would know what to put.*"},
	{"kind": "look", "id": "shoes", "name": "Shoes, in rows", "say": "Look at the shoes", "sub": "Two by two, along the wall", "p": Vector3(-3.55, 1.0, 1.75), "reach": 2.2, "toward": Vector3(-3.65, 0.35, 0.72), "wide": 1.8, "box": [-5.35, 0.02, 0.45, -1.95, 0.75, 0.95],
		"title": "Left here", "text": "One goes in without. At the far end stands a pair that nobody has come out for.\n\nThey are dusted, and turned round once a year, so that they are ready."},
	{"kind": "look", "id": "line", "name": "The line in the floor", "say": "Look at the brass", "sub": "It comes in under the door", "p": Vector3(0.0, 0.3, 3.1), "reach": 2.4, "toward": Vector3(0.0, 0.0, 3.6), "wide": 0.6, "plate": [-0.16, 0.012, 1.6, 0.16, 5.4],
		"title": "Where the brass ends", "text": "It comes in under the door, and ends between two hollows the size of feet.\n\nIn the weeks when the door is left open at noon the sun lies along it: on the first day as far as the sill, on the last as far as the ash."},
	{"kind": "look", "id": "half", "name": "Half of a gate", "say": "Look at the stone", "sub": "Granite, and it has split", "p": Vector3(1.15, 2.2, 17.6), "reach": 2.2, "toward": Vector3(1.82, 2.75, 18.35), "wide": 1.0, "box": [1.53, 0.8, 17.95, 2.12, 3.7, 18.8],
		"title": "What was found", "text": "Granite does not burn. It splits, from the outside in, at about the heat at which lead runs.\n\nThe other foot has its place kept for it."},
	{"kind": "look", "id": "mark", "name": "A dark mark", "say": "Look at the mark", "sub": "On the post, at the height of a hand", "p": Vector3(0.85, 2.2, 17.45), "reach": 1.9, "toward": Vector3(1.43, 1.88, 17.95), "wide": 0.35, "box": [1.27, 1.70, 17.90, 1.53, 2.02, 18.06],
		"title": "Not from the fire", "text": "Brown, and as wide as a palm, where somebody took hold of the post to get through. It goes round the edge, as four fingers do.\n\nThose who dust here dust round it."},
	{"kind": "look", "id": "behind", "name": "The back of it", "say": "Look at the back", "sub": "Nobody has painted this", "p": Vector3(2.4, 1.6, 24.35), "reach": 2.6, "toward": Vector3(2.4, 2.1, 22.85), "wide": 1.6, "box": [1.75, 0.4, 22.75, 3.0, 3.9, 23.2],
		"title": "What is told", "text": "Boards, four struts, and a stone on the foot of each. Only the small wheel in the middle of the great one has a back.\n\nIt is painted again every ninth year, and each time the wheel is remembered as a little larger."},
	{"kind": "look", "id": "cord", "name": "Cords, and pins in the floor", "say": "Look at the cords", "sub": "They are quite tight", "p": Vector3(1.5, 1.5, 26.7), "reach": 2.4, "toward": Vector3(2.32, 1.55, 27.5), "wide": 0.9, "box": [2.29, 0.0, 27.46, 3.98, 3.4, 28.56],
		"title": "What follows", "text": "Between the cords there is air. The air has been measured, and is thought to be right to within a hand.\n\nThere are no steps. The ground here was level, and probably mud."},
	{"kind": "read", "id": "three", "name": "Three testimonies", "say": "Read the three", "sub": "In one cover", "p": Vector3(7.75, 1.2, 20.2), "reach": 2.0, "toward": Vector3(8.35, 0.86, 20.2), "book": "red.three",
		"title": "Of the gate", "text": "*Seen*: the left half, and a post. *Said*: by one who had lived there, at eighty, to the painters. *Inferred*: by somebody with a cord.\n\nFive steps, three steps, none."},
	{"kind": "look", "id": "beam", "name": "The end of a beam", "say": "Look at it", "sub": "It has not been moved", "p": Vector3(0.2, 1.0, 28.55), "reach": 2.6, "toward": Vector3(0.5, 0.28, 30.0), "wide": 1.2, "box": [-0.3, 0.1, 29.4, 1.3, 0.6, 30.7],
		"title": "What is certain", "text": "One end of a beam, black to the middle, on what the rest of it became.\n\nThe ash is not swept. It is the one floor in the house of which that is so."},
	{"kind": "look", "id": "rope", "name": "The rope along the wall", "say": "Take hold of the rope", "sub": "It is thinner here", "p": Vector3(19.75, 13.1, 5.6), "reach": 2.0, "toward": Vector3(20.42, 12.60, 5.6), "wide": 0.8,
		"title": "Where one stops", "text": "At the foot it is as thick as a wrist. Here, half way to the second landing, it is as thick as a thumb.\n\nThis is where everybody finds out how many steps there are, and holds on."},
	{"kind": "look", "id": "spare", "name": "A rope, coiled", "say": "Look at the coil", "sub": "Under the first flight", "p": Vector3(18.55, 1.2, 4.75), "reach": 2.2, "toward": Vector3(19.55, 0.25, 4.5), "wide": 0.7,
		"title": "The new one", "text": "As thick as a wrist from one end to the other. It has been dusted often.\n\nWhoever puts it up takes the old one down, and so far everybody has had something else to do first."},
]
const HOLDS := [
	{"is": "casket", "id": "blank", "p": Vector3(-10.98, 0.62, 7.48), "yaw": 84.0, "w": 0.36, "d": 0.24, "h": 0.16, "name": "A box on the table", "sub": "It rattles", "says": "Pens, ink, and paper to try it on first. A board is not given out until there is a sentence to go on it.",
		"in": [{"name": "For a first attempt", "sub": "Most people need several", "with": [["card", 4], ["pen", 1], ["ink", 1]]}]},
]
const LIES := [["broom", 3.55, 0.0, 28.62, 250.0, "Never used on the other side of the kerb", 1], ["card", -10.815, 0.62, 5.77, 96.0, "One is allowed to think about it", 1], ["bun", -10.66, 0.45, 26.4, 10.0, "Somebody has sat here all morning", 1]]
const HINTS := {
	"Say it": {"kind": "use", "id": "say", "name": "The Red Door", "sub": "There is a small grille in it, at the height of a mouth"},
	"Hang it up": {"kind": "use", "id": "hang", "name": "A nail that is free", "sub": "Somebody has left a blank board under it"},
	"Look into the basket": {"kind": "look", "id": "tea", "name": "A basket on a line", "sub": "It hangs in the well"},
	"Set it swinging": {"kind": "use", "id": "plumb", "name": "A lead on a line", "sub": "It hangs quite still"},
}
const LINES := {"hang": ["Mine"], "plumb": ["Plumb"], "say": ["RedDoorL", "RedDoorR"], "tea": ["Tea"]}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rnd(a: float, b := 0.0) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


## the outline's height at a distance, and where that distance is
static func gy(d: float, k: float) -> float:
	return EYE.y + d * k


static func gz(d: float) -> float:
	return EYE.z + d


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("rd.tag"):
		return
	var s := func(file: String, lib: String, o: Dictionary) -> ShaderMaterial:
		var f := ShaderMaterial.new()
		f.shader = load("res://longsong/shaders/" + file)
		if lib != "":
			for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
				f.set_shader_parameter(q[0], m.call("tex", lib, q[1]))
		for q: String in o:
			f.set_shader_parameter(q, o[q])
		return f
	m.call("add", "rd.tag", {"mat": s.call("ls_red_tags.gdshader", "wood.softwood", {"feet": 40.0, "floor_y": 40.0}), "gi": Color(0.20, 0.13, 0.08), "cast": false})
	# (the red: by a lamp it goes to blood, so it is a good deal paler here than it is to look like)
	LsMats.variant(m, "m.red", "rd.wall", {"tile": 3.4, "tint": "e2d0c4", "gain": 1.0, "sat": 0.34, "gi": Color(0.32, 0.19, 0.15)})
	m.call("add", "rd.stair", {"mat": s.call("ls_red_lime.gdshader", "plaster.limewash.red", {"tint": Vector3(1.14, 1.00, 0.84), "sat": 0.40, "tile": 3.6, "nscale": 0.6}), "gi": Color(0.36, 0.21, 0.165)})
	LsMats.variant(m, "m.red", "rd.soff", {"tint": "f6dcc2", "gain": 1.25, "sat": 0.30, "gi": Color(0.42, 0.29, 0.24)})
	LsMats.variant(m, "m.lime", "rd.under", {"tint": "f2e4d0", "gain": 1.12, "gi": Color(0.56, 0.51, 0.44)})      # (the stair itself: white, that what light there is goes down by it)
	LsMats.variant(m, "m.plank", "rd.board", {"tint": "c8a488", "gain": 0.80, "gi": Color(0.13, 0.085, 0.06)})
	LsMats.variant(m, "m.beamd", "rd.edge", {"gain": 0.95, "rough_mul": 0.62})
	LsMats.variant(m, "m.lacr", "rd.door", {"gain": 1.35, "rough_mul": 0.72})
	LsMats.variant(m, "m.lacr", "rd.verm", {"tint": "ffb49a", "gain": 1.5, "rough_mul": 1.1})
	LsMats.variant(m, "m.gilt", "rd.tile", {"lib": "roof.scale.gilt", "tile": 1.5, "nscale": 0.8, "gain": 1.0})
	# the Lost House: no colour, so that what somebody said has all of it
	m.call("add", "rd.web", {"lib": "wood.reclaimed", "tile": 1.55, "tint": "dcdcde", "gain": 0.66, "sat": 0.12, "nscale": 0.9, "macro_k": 0.6, "rough_add": 0.1, "spec": 0.25, "gi": Color(0.25, 0.25, 0.255)})
	m.call("add", "rd.rib", {"lib": "wood.timber", "tile": 1.4, "tint": "dcdce0", "gain": 1.05, "sat": 0.10, "nscale": 0.8, "macro_k": 0.4, "rough_add": 0.1, "spec": 0.25, "gi": Color(0.26, 0.26, 0.265)})
	LsMats.variant(m, "f.gran", "rd.flo", {"tint": "ced0d4", "gain": 0.72, "sat": 0.15, "slab": Vector2(1.2, BAY * 0.5), "org": Vector2(0.6, 118.0 + LN), "rough_mul": 0.80, "rough_add": 0.10, "vary": 0.20, "joint": 0.010, "joint_metal": 0.0, "joint_col": Vector3(0.018, 0.018, 0.018), "gi": Color(0.17, 0.17, 0.175)})
	LsMats.variant(m, "m.chis", "rd.step", {"tint": "d4d6da", "gain": 0.78, "sat": 0.12, "gi": Color(0.20, 0.20, 0.205)})
	m.call("add", "rd.gran", {"mat": s.call("ls_chapels_soot.gdshader", "rock.granite.tor", {"tint": Vector3(1.22, 1.08, 1.0), "sat": 0.55, "at": Vector3(0.6, 42.6, 136.0), "way": Vector3(-0.02, 0.42, 0.0), "least": 0.05, "most": 0.80, "nscale": 0.9, "tile": 1.9, "greasy": 0.0}), "gi": Color(0.26, 0.22, 0.20)})
	LsMats.variant(m, "m.gran", "rd.raw", {"tint": "f4e4da", "gain": 1.35, "sat": 0.5})
	m.call("add", "rd.char", {"mat": s.call("ls_red_char.gdshader", "wood.timber", {"deep": 1.0}), "gi": Color(0.012, 0.012, 0.012)})
	m.call("add", "rd.scorch", {"mat": s.call("ls_red_char.gdshader", "wood.timber", {"deep": 0.55, "ash": 0.15}), "gi": Color(0.035, 0.025, 0.018)})
	m.call("add", "rd.cord", {"mat": s.call("ls_red_cord.gdshader", "", {"r": 0.004, "least": 1.9, "glow": 0.16}), "gi": Color(0.5, 0.48, 0.44), "cast": false})
	m.call("add", "rd.wire", {"mat": s.call("ls_red_cord.gdshader", "", {"r": 0.0022, "least": 1.1, "col": Vector3(0.20, 0.19, 0.18)}), "gi": Color(0.1, 0.1, 0.1), "cast": false})
	m.call("add", "rd.lead", {"mat": s.call("ls_red_cord.gdshader", "", {"r": 0.003, "least": 1.5, "col": Vector3(0.012, 0.012, 0.014)}), "gi": Color(0.02, 0.02, 0.02), "cast": false})
	m.call("add", "rd.mark", {"mat": s.call("ls_red_hand.gdshader", "", {}), "gi": Color(0.05, 0.02, 0.015), "cast": false})
	LsMats.variant(m, "m.days", "rd.ash", {"lib": "ash.hearth", "tile": 1.7, "tint": "d8dae0", "gain": 0.80, "sat": 0.25, "nscale": 0.9})
	LsMats.variant(m, "m.black", "rd.coal", {"gain": 0.5})
	# (where people have walked: in at the door and to the place, on to the gate, to the table, and round by the stair)
	var way := PackedVector4Array()
	for line: Array in [
			[[0.0, 0.0, 1.1], [0.0, 2.4, 0.62], [0.0, 5.9, 0.50], [0.0, 7.6, 0.55], [0.0, 13.2, 0.75]],
			[[-0.2, 2.2, 0.5], [-3.6, 4.6, 0.42], [-9.9, 6.5, 0.55]],
			[[0.2, 2.2, 0.5], [4.8, 5.4, 0.48], [12.4, 6.4, 0.70]],
			[[-3.6, 1.55, 0.42], [-1.0, 1.7, 0.42], [1.0, 1.7, 0.42], [4.2, 1.55, 0.42]]]:
		for j in line.size():
			way.append(Vector4(line[j][0], float(line[j][1]) + 118.0, 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var ways := way.size()
	way.resize(36)
	LsMats.variant(m, "f.flag", "rd.floor", {"lib": "wood.timber", "lib2": "wood.timber", "grain": 1.0, "slab": Vector2(0.29, 3.1), "tile": 1.7, "tint": "c79878", "gain": 0.78, "sat": 0.8, "joint": 0.005, "joint_metal": 0.0, "joint_col": Vector3(0.010, 0.007, 0.006),
		"rough_mul": 0.40, "rough_add": 0.05, "vary": 0.26, "worn": way, "worn_n": ways, "worn_k": 0.85, "worn_to": Vector2(1.55, -0.06), "worn_rag": 0.35, "gi": Color(0.14, 0.09, 0.06)})
	# (the well's floor: from the door round the ring to the foot of the first flight, eight hundred years of it)
	var round_ := PackedVector4Array()
	for q: Array in [[12.7, 6.4, 0.60], [14.5, 7.5, 0.52], [16.6, 9.7, 0.46], [18.6, 10.9, 0.46], [19.7, 10.2, 0.50]]:
		round_.append(Vector4(q[0], float(q[1]) + 118.0, 0.0, q[2]))
	round_[4].z = 1.0
	round_.resize(36)
	LsMats.variant(m, "f.gran", "rd.pit", {"tint": "dccabc", "gain": 0.66, "sat": 0.30, "slab": Vector2(1.05, 0.70), "org": Vector2(X0, 118.0 + Z0), "rough_mul": 0.80, "rough_add": 0.10, "vary": 0.26, "joint": 0.012, "joint_metal": 0.0, "joint_col": Vector3(0.020, 0.016, 0.014),
		"worn": round_, "worn_n": 5, "worn_k": 0.8, "worn_to": Vector2(1.5, -0.12), "worn_rag": 0.35, "gi": Color(0.2, 0.16, 0.14)})
	LsMats.variant(m, "m.hone", "rd.tread", {"tint": "c8b6aa", "gain": 0.78, "sat": 0.6})
	LsMats.variant(m, "m.pale", "rd.lime", {"tint": "f0dcc0", "gain": 1.15})
	LsMats.variant(m, "m.white", "rd.pink", {"tint": "e89a84", "gain": 0.72, "rough_mul": 0.7})
	LsMats.variant(m, "m.white", "rd.pale", {"tint": "ece2d4", "gain": 0.92})
	LsMats.variant(m, "m.timb", "rd.cedar", {"tint": "e9a98a", "gain": 1.05, "sat": 1.05})
	LsMats.variant(m, "m.brass2", "rd.copper", {"tint": "f0b48c", "gain": 0.80, "sat": 1.1})
	# (what the stair is made of has a name of its own there: a mesh is lit by two bounces at most, and one that ran through both rooms and up the well would touch three)
	for q: String in ["m.hone", "m.beamd", "rd.step", "m.rope", "m.iron", "m.timb", "m.brassd", "m.pot", "m.reed", "c.maro", "m.white", "rd.pale", "rd.coal"]:
		LsMats.variant(m, q, "rs." + q.get_slice(".", 1), {})
	LsMats.variant(m, "m.pale", "rs.new", {})
	LsMats.variant(m, "m.maho", "rs.maho", {})
	LsMats.variant(m, "c.saff", "rs.saff", {})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0.0, 0.1, 3.0), 180.0])
	_vestibule(k)
	_tags(k, m, z)
	_door(k, z)
	_shoes(k)
	_desk(k)
	_shell(k)
	_seen(k)
	_said(k)
	_inferred(k, z)
	_ash(k)
	_three(k)
	_stair(k)
	_niches(k)
	_hoist(k, z)
	_light(k, z)
	_do(k, z)


# ------------------------------------------------------------------ the Vestibule
static func bow(e: int) -> M.Bow:      # (0: the east end, 1: the west end)
	return M.Bow.new(V(AX, MZ), RA, 0.0, 180.0, true, 5.0) if e == 0 else M.Bow.new(V(-AX, MZ), RA, 180.0, 360.0, true, 5.0)


static func _vestibule(k: Kit) -> void:
	var n := M.Flat.new(V(-AX, NZ), V(AX, NZ), V(0, 5))
	var s := M.Flat.new(V(AX, SZ), V(-AX, SZ), V(0, 5))
	var dr := DOOR.merged({"s": AX, "trim": ["m.hone", 0.20, 0.05]})
	var gt := GATE.merged({"s": AX, "trim": ["rd.step", 0.24, 0.06]})
	M.wall(k, "rd.wall", n, 0.90, 0.0, SPV, [dr], {"revkey": "rd.wall", "sillkey": "m.hone"})
	M.wall(k, "rd.board", s, 0.80, 0.0, SPV, [gt], {"revkey": "rd.step", "sillkey": "rd.step"})
	# (the Round's wall is round and this one is not: a ring in the jambs hides the four centimetres between them)
	M.band(k, "m.hone", n, dr, -0.055, 0.0, 0.80, 0.965)
	# (and its jambs are splayed, a hand's breadth to a side by the time they get here: seen from there a rebate of stone goes round the leaf)
	M.band(k, "m.hone", M.Flat.new(V(AX, -0.565), V(-AX, -0.565), V(0, -9)), DOOR.merged({"s": AX}), -0.055, 0.60, 0.0, 0.16)
	# (the Round's wall is a metre thick, and this door hangs nearly two metres behind its face: between them an arch of the Vestibule's own, a finger narrower, and a stone under it)
	M.band(k, "m.lime", M.Flat.new(V(AX, -1.47), V(-AX, -1.47), V(0, -9)), DOOR.merged({"s": AX}), -0.03, 0.64, 0.0, 0.94)
	k.flat("m.hone", PackedVector2Array([V(-1.62, -1.465), V(1.62, -1.465), V(1.62, -0.46), V(-1.62, -0.46)]), 0.003)
	k.quad("m.hone", Vector3(-1.62, -0.034, -1.465), Vector3(1.62, -0.034, -1.465), Vector3(1.62, 0.003, -1.465), Vector3(-1.62, 0.003, -1.465), Vector3.FORWARD)
	k.sol_floor(PackedVector2Array([V(-1.9, -1.7), V(1.9, -1.7), V(1.9, NZ - 0.8), V(-1.9, NZ - 0.8)]), 0.0, 0.6)
	for e: float in [-1.0, 1.0]:
		k.sol_box(minf(e * 1.47, e * 2.25), 0.0, -1.5, maxf(e * 1.47, e * 2.25), 4.4, -0.36)
	k.bx("m.hone", -1.47, 0.0, -0.575, 1.47, 0.014, -0.40, 0.006, "b")
	var st := {"az": MOUTH, "w": 2.0, "h": 3.2, "rise": 2.0, "trim": ["m.hone", 0.16, 0.05]}
	M.wall(k, "rd.board", bow(0), 0.80, 0.0, SPV, [st], {"revkey": "rd.wall", "sillkey": "m.hone"})
	M.wall(k, "rd.board", bow(1), 0.50, 0.0, SPV, [])
	M.band(k, "rd.wall", M.Flat.new(V(12.8, 4.4), V(12.8, 8.4), V(5, 6.4)), {"s": 2.0, "w": 2.0, "h": 3.2, "rise": 2.0}, 0.0, 0.24, -0.11, 0.01)
	# the vault: a barrel between two tents, on ribs of dark timber that stand on stones in the wall
	M.vault(k, "rd.wall", V(-AX, MZ), V(AX, MZ), RA * 2.0, SPV, TOPV - SPV)
	for x: float in [-AX, -1.9, 1.9, AX]:
		for az: float in [0.0, 180.0]:
			_arm(k, "m.beamd", V(x, MZ), az, 0.24, 0.27)
			_corbel(k, "m.hone", Vector3(x, SPV - 0.10, MZ) + S.pol(RA, az), az, 0.26)
		k.push(k.at(Vector3(x, TOPV - 0.29, MZ)))
		k.lathe("m.beamd", PackedVector2Array([V(0.0, -0.20), V(0.05, -0.19), V(0.12, -0.10), V(0.20, -0.06), V(0.24, 0.0), V(0.24, 0.10)]), 20)
		k.pop()
	for e in 2:
		var c := V(AX if e == 0 else -AX, MZ)
		for j in 6:
			_fan(k, "rd.wall", c, 180.0 * e + 30.0 * j, 180.0 * e + 30.0 * (j + 1))
			if j > 0:
				var az := 180.0 * e + 30.0 * j
				_arm(k, "m.beamd", c, az, 0.20, 0.24)
				_corbel(k, "m.hone", Vector3(c.x, SPV - 0.10, c.y) + S.pol(RA, az), az, 0.22)
	# a timber lies on the wall's head all the way round, and a course of stone at its foot
	for q: Array in [[n, 0], [s, 0], [bow(0), 1], [bow(1), 0]]:
		var r: M.Run = q[0]
		P.mould(k, "m.beamd", r, SPV - 0.20, PackedVector2Array([V(0.0, 0.0), V(0.09, 0.0), V(0.11, 0.025), V(0.11, 0.20), V(0.0, 0.20)]))
		var g: Array = []
		if q[1] == 1:
			g = [V(r.L * MOUTH / 180.0 - 1.16, r.L * MOUTH / 180.0 + 1.16)]
		elif r is M.Flat:
			g = [V(AX - 1.72, AX + 1.72)]
		P.mould(k, "rd.step", r, 0.0, PackedVector2Array([V(0.035, 0.0), V(0.035, 0.34), V(0.0, 0.38)]), g)
	# the floor, and a line in it: it comes from the door, and stops where one does
	var fl := PackedVector2Array()
	for j in 25:
		fl.append(V(AX, MZ) + V(sin(PI * j / 24.0), -cos(PI * j / 24.0)) * RA)
	for j in 25:
		fl.append(V(-AX, MZ) + V(-sin(PI * j / 24.0), cos(PI * j / 24.0)) * RA)
	k.flat("rd.floor", fl, 0.0)
	var ring := func(r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for e: float in [1.0, -1.0]:
			for j in 25:
				out.append(V(e * AX, MZ) + V(sin(PI * j / 24.0), -cos(PI * j / 24.0)) * e * r)
		return out
	k.band("rd.edge", ring.call(RA + 0.02), ring.call(RA - 0.46), 0.003)
	k.band("m.brassl", ring.call(RA - 0.460), ring.call(RA - 0.474), 0.0042)
	k.sol_floor(PackedVector2Array([V(-12.3, NZ - 0.9), V(12.8, NZ - 0.9), V(12.8, LN - 0.8), V(-12.3, LN - 0.8)]), 0.0, 0.6)
	k.bx("m.brassl", -0.018, 0.0, NZ - 0.86, 0.018, 0.0045, EYE.z - 0.30, 0.0, "b")
	for e: float in [-1.0, 1.0]:      # (two hollows, as long as a foot)
		_hollow(k, "rd.floor", Vector3(e * 0.115, 0.0035, EYE.z + 0.02), 0.055, 0.145, e * -0.10)


## a hollow worn into a floor: nothing but the way its light goes round it
static func _hollow(k: Kit, key: String, p: Vector3, a: float, b: float, yaw: float) -> void:
	var u := Vector3(cos(yaw), 0, sin(yaw)) * a
	var v := Vector3(-sin(yaw), 0, cos(yaw)) * b
	var was: Array = []
	for q: Array in [[1.0, 0.10], [0.82, 0.62], [0.50, 0.50], [0.0, 0.0]]:
		var ring: Array = []
		for j in 21:
			var t := TAU * j / 20.0
			var o := u * cos(t) + v * sin(t) * (1.0 + 0.10 * sin(t))
			ring.append([p + o * float(q[0]), (Vector3.UP * cos(float(q[1])) - o.normalized() * sin(float(q[1]))).normalized()])
		if not was.is_empty():
			for j in 20:
				var c: Array = [was[j], was[j + 1], ring[j + 1], ring[j]]
				M.q4(k, key, c.map(func(x: Array) -> Vector3: return x[0]), c.map(func(x: Array) -> Vector3: return x[1]), c.map(func(x: Array) -> Vector2: return V((x[0] as Vector3).x, (x[0] as Vector3).z)))
		was = ring


## half a rib: from the wall at azimuth az to the crown over c. b broad, d deep
static func _arm(k: Kit, key: String, c: Vector2, az: float, b: float, d: float) -> void:
	var o := S.pol(1.0, az)
	var s := S.pol(b * 0.5, az + 90.0)
	var h := TOPV - SPV
	var q0 := Vector3.ZERO
	var p0 := Vector3.ZERO
	var e0 := Vector3.UP
	var acc := 0.0
	for j in 19:
		var u := 1.0 - j / 18.0
		var q := Vector3(c.x, SPV + h * (1.0 - u * u), c.y) + o * RA * u
		var e := (o * (2.0 * h * u / RA) + Vector3.UP).normalized()
		var p := q - e * d
		if j > 0:
			var l := p.distance_to(p0)
			M.q4(k, key, [p0 - s, p0 + s, p + s, p - s], [-e0, -e0, -e, -e], [V(acc, 0), V(acc, b), V(acc + l, b), V(acc + l, 0)])
			for g: float in [-1.0, 1.0]:
				var nn := s.normalized() * g
				M.q4(k, key, [p0 + s * g, p + s * g, q + s * g, q0 + s * g], [nn, nn, nn, nn], [V(acc, 0), V(acc + l, 0), V(acc + l, d), V(acc, d)])
			acc += l
		q0 = q
		p0 = p
		e0 = e


static func _corbel(k: Kit, key: String, p: Vector3, az: float, b: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(az)), p))
	k.bx(key, -b * 0.5 - 0.05, -0.12, -0.10, b * 0.5 + 0.05, 0.0, 0.34, 0.015)
	k.bx(key, -b * 0.5, -0.27, -0.10, b * 0.5, -0.12, 0.25, 0.015)
	k.bx(key, -b * 0.5 + 0.03, -0.44, -0.10, b * 0.5 - 0.03, -0.27, 0.15, 0.015)
	k.pop()


## the web between two ribs of an end: where it stands on the wall it is as round as the wall, and higher up it is straight from rib to rib
static func _fan(k: Kit, key: String, c: Vector2, a0: float, a1: float) -> void:
	var half := deg_to_rad((a1 - a0) * 0.5)
	var rows: Array = []
	for j in 13:
		var u := maxf(0.02, 1.0 - j / 12.0)
		var row := PackedVector3Array()
		for i in 7:
			var az := lerpf(a0, a1, i / 6.0)
			var r := RA * u * lerpf(cos(half) / cos(deg_to_rad(az - (a0 + a1) * 0.5)), 1.0, pow(u, 5.0))
			row.append(Vector3(c.x, SPV + (TOPV - SPV) * (1.0 - u * u), c.y) + S.pol(r, az))
		rows.append(row)
	k.sheet(key, rows, false, 1.0)


# ------------------------------------------------------------------ what people have been wrong about
## every nail there is: [end, azimuth, height, whether something hangs on it, how it hangs]
static func nails() -> Array:
	var out: Array = []
	for r in TAG_ROWS:      # (beside the gate)
		for j in 62:
			var q := 20011 + r * 613 + j
			var x := (1.90 + TAG_BY * (j / 2 + 0.5 + 0.30 * (rnd(q, 2.0) - 0.5))) * (1.0 if j % 2 == 0 else -1.0)
			if absf(x) < 5.62:
				out.append([2, x, 0.66 + TAG_Y * r + 0.012 * (rnd(q, 3.0) - 0.5), rnd(q, 1.0) > 0.045, rnd(q, 4.0)])
	for e in 2:
		var n := floori(deg_to_rad(172.0) * RA / TAG_BY)
		for r in TAG_ROWS:
			var y := 0.66 + TAG_Y * r
			for j in n:
				var q := e * 7919 + r * 613 + j
				var az := 180.0 * e + 4.0 + 172.0 * (j + 0.5 + 0.30 * (rnd(q, 2.0) - 0.5)) / n
				if e == 0 and absf(deg_to_rad(az - MOUTH)) * RA < 1.30 and y < 3.60:
					continue
				if e == 1 and absf(deg_to_rad(az - float(FREE[0]))) * RA < 0.07 and absf(y - float(FREE[1])) < 0.07:
					continue
				out.append([e, az, y + 0.012 * (rnd(q, 3.0) - 0.5), rnd(q, 1.0) > 0.045, rnd(q, 4.0)])
	return out


static func hung(e: int, az: float, y: float, how: float) -> Transform3D:
	var tilt := Basis(Vector3.BACK, (how - 0.5) * 0.12)
	var big := Vector3.ONE * (1.20 + 0.30 * fposmod(how * 7.0, 1.0))
	if e == 2:      # (the south wall: az is an x)
		return Transform3D((Basis(Vector3.UP, PI) * tilt).scaled(big), Vector3(az, y, SZ - 0.030))
	var c := Vector3(AX if e == 0 else -AX, y, MZ)
	return Transform3D((Basis(Vector3.UP, -deg_to_rad(az)) * tilt).scaled(big), c + S.pol(RA - 0.030, az))


static func _board(p: Kit) -> void:
	var w := 0.0185
	var t := 0.0045
	p.face("rd.tag", PackedVector3Array([Vector3(-w, -0.098, t), Vector3(w, -0.098, t), Vector3(w, 0.002, t), Vector3(w * 0.55, 0.013, t), Vector3(-w * 0.55, 0.013, t), Vector3(-w, 0.002, t)]), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		p.quad("rd.tag", Vector3(s * w, -0.098, 0), Vector3(s * w, -0.098, t), Vector3(s * w, 0.002, t), Vector3(s * w, 0.002, 0), Vector3(s, 0, 0))
	p.quad("rd.tag", Vector3(-w, -0.098, 0), Vector3(w, -0.098, 0), Vector3(w, -0.098, t), Vector3(-w, -0.098, t), Vector3.DOWN)


static func _tags(k: Kit, m: RefCounted, z: Variant) -> void:
	# the battens they are nailed to
	for e in 2:
		var r := bow(e)
		for j in TAG_ROWS:
			var y := 0.66 + TAG_Y * j
			var g: Array = []
			if e == 0 and y < 3.45:
				g = [V(r.L * MOUTH / 180.0 - 1.20, r.L * MOUTH / 180.0 + 1.20)]
			P.strip(k, "rd.board", r, y - 0.022, y + 0.022, 0.024, g)
	for j in TAG_ROWS:
		var y := 0.66 + TAG_Y * j
		P.strip(k, "rd.board", M.Flat.new(V(AX, SZ), V(-AX, SZ), V(0, 5)), y - 0.022, y + 0.022, 0.024, [V(AX - 1.76, AX + 1.76)])
	_board(k.part("rd_tag", 46.0))
	k.part_calm["rd_tag"] = true
	var nl := k.part("rd_nail", 9.0)
	nl.bx("m.iron", -0.002, -0.002, 0.0, 0.002, 0.002, 0.014, 0.0, "n")
	k.part_calm["rd_nail"] = true
	var n := 0
	for q: Array in nails():
		if bool(q[3]):
			k.put("rd_tag", hung(q[0], q[1], q[2], q[4]))
			n += 1
		else:
			k.put("rd_nail", hung(q[0], q[1], q[2], 0.5))
	if OS.has_environment("KRATOR_SAY"):
		print("red: %d boards on %d nails" % [n, nails().size() + 1])
	# whoever goes by sets them going
	var host: Node = z.host
	var mt: ShaderMaterial = m.call("mat", "rd.tag")
	var walk := PackedVector4Array()
	for j in 10:
		walk.append(Vector4(0, 0, 0, 99))
	var st := {"p": Vector3(1e6, 0, 0), "i": 0, "walk": walk, "t": 0.0, "hush": 0.0}
	mt.set_shader_parameter("walk", walk)
	z.tick(func(dt: float) -> void:
		var f: Vector3 = host.call("eye_feet")
		var w: PackedVector4Array = st["walk"]
		st["t"] = float(st["t"]) + dt
		st["hush"] = float(st["hush"]) - dt
		var d := Vector2(f.x - (st["p"] as Vector3).x, f.z - (st["p"] as Vector3).z).length()
		var moved := false
		for j in 10:
			if w[j].w < 9.0:
				w[j].w += dt
				moved = true
		if d > 0.45:
			if d < 3.0:
				w[int(st["i"])] = Vector4(f.x, f.z, clampf(d / maxf(float(st["t"]), 0.02) / 2.2, 0.15, 1.5), 0.0)
				st["i"] = (int(st["i"]) + 1) % 10
				moved = true
				# (and close by them one hears it: lime wood on fir, very light)
				var l: Vector3 = (z.transform as Transform3D).affine_inverse() * f
				var x := absf(l.x) - AX
				var off := RA - V(x, l.z - MZ).length() if x > 0.0 else SZ - l.z if x > -3.9 else 9.0
				if off < 1.5 and absf(l.y) < 1.0 and float(st["hush"]) <= 0.0:
					st["hush"] = 0.5 + 0.5 * rnd(f.x, f.z)
					host.call("sound", "wood", f + Vector3(0.0, 1.5, 0.0), 0.10)
			st["p"] = f
			st["t"] = 0.0
		if moved:
			st["walk"] = w
			mt.set_shader_parameter("feet", f.y)
			mt.set_shader_parameter("walk", w))


# ------------------------------------------------------------------ the door
static func _door(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var which := [0]
	var draw := func(q: Kit, w: float, h: float) -> void:
		P.leaf(q, w, h, {"full": 3.0, "rise": 2.7, "t": 0.085, "key": "rd.door", "strap": "m.brassd", "rails": [0.075, 0.38, 0.94]})
		var core := PackedVector2Array([V(0.004, 0.003), V(w - 0.004, 0.003)])      # (two skins of boards with a black one between them: the only light through this door is the line where it shuts)
		for i in 13:
			var x := lerpf(w - 0.004, 0.004, i / 12.0)
			core.append(V(x, h - 2.7 * pow(1.0 - clampf(x / 1.5, 0.0, 1.0), 2.0) - 0.004))
		P.slab(q, "m.black", core, -0.006, 0.006)
		if int(which[0]) == 1:      # (a small grille, at the height of a mouth: its middle is bright, and the lacquer round it has gone dull)
			for s: float in [-1.0, 1.0]:
				q.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(w - 0.42, 1.47, s * 0.0435)))
				q.lathe_z("rd.board", Vector3.ZERO, 0.150, 0.0015, 28)
				q.lathe_z("m.brassd", Vector3(0, 0, 0.001), 0.084, 0.007, 28)
				q.lathe_z("m.brass", Vector3(0, 0, 0.007), 0.050, 0.002, 24)
				for i in 19:
					var a := i * 2.39996
					var r := 0.0095 * sqrt(float(i))
					q.lathe_z("rd.coal", Vector3(cos(a) * r, sin(a) * r, 0.0085), 0.0032, 0.0008, 6)
				q.pop()
		which[0] = int(which[0]) + 1
	var d: Dictionary = P.door(z, "RedDoor", Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.5)), 3.0, 4.4, {"rise": 2.7, "draw": draw, "back": 0.30, "ring": 4, "open": 1.42, "near": 1.7, "t": 0.0425, "sound": 0.9, "speed": 0.75})
	# when the noon of the Assembly comes as far as this, it is left open by a hand's breadth, and a blade of it goes in along the brass
	var leaf: Array = [z.get_node("RedDoorL"), z.get_node("RedDoorR")]
	var shut: Array = [(leaf[0] as Node3D).transform, (leaf[1] as Node3D).transform]
	var st := {"a": 0.0}
	z.tick(func(dt: float) -> void:
		var s: Vector3 = host.get("sun_dir")
		var t := (NOON.z + 0.5) / minf(s.z, -0.2)
		var on := s.z < -0.4 and absf(NOON.x - s.x * t) < 8.0 and absf(NOON.y - s.y * t - 2.3) < 3.0 and float(host.get("sun_k")) > 0.05
		var was: float = st["a"]
		var a := move_toward(was, AJAR if on else 0.0, dt * 0.16)
		if was <= 0.0 and a <= 0.0:
			return
		if was <= 0.0:
			host.call("sound", "door", z.transform * Vector3(0, 1.2, -0.3), 0.3)
		st["a"] = a
		var e: float = d["open"]
		var w := lerpf(a, float(d["side"]) * 1.42, e * e * (3.0 - 2.0 * e))
		for i in 2:
			(leaf[i] as Node3D).transform = (shut[i] as Transform3D) * Transform3D(Basis(Vector3.UP, (1.0 - 2.0 * i) * w), Vector3.ZERO))
	# one thing one has been wrong about: it is the only key it has
	z.use(Vector3(0.20, 1.5, -1.30), "Say it", func() -> void:
		host.call("sound", "wood", z.transform * Vector3(0, 1.4, -0.3), 0.35)
		host.call("deed", "wrong", "It has been said", "It is the first that comes to mind. It usually is.\n\nNobody is behind the door. It opens all the same."),
		{"when": func() -> bool: return not bool(host.call("has", "wrong")), "sub": "One thing one has been wrong about", "reach": 2.2, "toward": Vector3(0.42, 1.47, -0.26), "wide": 1.0, "id": "say", "name": "The Red Door"})


# ------------------------------------------------------------------ shoes, a table, a ladder
static func _sandal(k: Kit) -> String:
	if not k.has_part("rd_sandal"):
		var p := k.part("rd_sandal", 30.0)
		var o := PackedVector2Array()
		for q: Array in [[0.0, 0.0], [0.030, 0.006], [0.037, 0.05], [0.032, 0.12], [0.044, 0.20], [0.041, 0.25], [0.018, 0.278], [-0.012, 0.280], [-0.034, 0.26], [-0.040, 0.20], [-0.029, 0.12], [-0.035, 0.05], [-0.028, 0.006]]:
			o.append(V(q[0], q[1]))
		p.prism("m.reed", o, 0.0, 0.016)
		for q: Array in [[0.205, 0.05], [0.115, 0.055]]:
			p.tube("c.dark", PackedVector3Array([Vector3(-0.038, 0.014, q[0]), Vector3(-0.026, float(q[1]), float(q[0]) + 0.01), Vector3(0.0, float(q[1]) + 0.012, float(q[0]) + 0.016), Vector3(0.026, float(q[1]), float(q[0]) + 0.01), Vector3(0.040, 0.014, q[0])]), 0.008, 5)
	return "rd_sandal"


static func _boot(k: Kit, key: String) -> String:
	var nm := "rd_boot_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		p.lathe_at(key, V(0.0, 0.055), PackedVector2Array([V(0.050, 0.05), V(0.050, 0.12), V(0.056, 0.22), V(0.058, 0.27), V(0.052, 0.272), V(0.046, 0.20), V(0.0, 0.10)]), 12)
	return nm


static func _shoes(k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		var a := e * 1.98
		var b := e * 5.35
		var x0 := minf(a, b)
		var x1 := maxf(a, b)
		for y: float in [0.13, 0.45]:
			k.bx("m.timb", x0, y - 0.028, NZ + 0.05, x1, y, NZ + 0.42, 0.006)
		for x: float in [x0 + 0.03, (x0 + x1) * 0.5, x1 - 0.03]:
			k.bx("m.timb", x - 0.028, 0.0, NZ + 0.05, x + 0.028, 0.56, NZ + 0.42, 0.006, "b")
		k.sol_box(x0, 0.0, NZ, x1, 0.6, NZ + 0.44)
		var n := 11
		for r in 2:
			for j in n:
				var q := j + r * 20 + (100 if e > 0.0 else 0)
				if rnd(q, 5.0) < 0.17 and not (e < 0.0 and r == 0 and j == n - 1):
					continue
				var x := a + e * (0.20 + (3.37 - 0.40) * j / (n - 1.0))
				_pair(k, Vector3(x, [0.13, 0.45][r], NZ + 0.36), PI + 0.10 * (rnd(q, 6.0) - 0.5), int(rnd(q, 7.0) * 5.0), q)
	k.put(P.stool(k), k.at(Vector3(5.95, 0.0, 1.55), 0.3))
	k.sol_cyl(Vector3(5.95, 0.0, 1.55), 0.18, 0.45)
	# what they had on lies over a peg
	for e: float in [-1.0, 1.0]:
		k.bx("m.timb", minf(e * 1.98, e * 5.35), 1.78, NZ, maxf(e * 1.98, e * 5.35), 1.88, NZ + 0.035, 0.006, "n")
		for j in 9:
			var x := e * (2.16 + 0.375 * j)
			k.tube("m.pale", PackedVector3Array([Vector3(x, 1.83, NZ + 0.03), Vector3(x, 1.855, NZ + 0.13)]), 0.011, 6, true)
			var q := j + (30.0 if e > 0.0 else 0.0)
			if rnd(q, 21.0) < 0.62:
				_cloak(k, Vector3(x, 1.85, NZ + 0.10), ["c.maro", "c.dark", "c.maro", "c.grey", "c.saff", "c.wool"][int(rnd(q, 22.0) * 6.0)], 0.95 + 0.32 * rnd(q, 23.0), q)
	# (somebody was in a hurry)
	_pair(k, Vector3(1.86, 0.0, 1.30), PI + 0.75, 0, 3)


static func _pair(k: Kit, p: Vector3, yaw: float, what: int, seed_: int) -> void:
	for s: float in [-1.0, 1.0]:
		var t := Transform3D(Basis(Vector3.UP, yaw), p) * Transform3D(Basis(Vector3.UP, 0.09 * (rnd(seed_, s + 3.0) - 0.5)), Vector3(s * 0.060, 0.0, 0.03 * (rnd(seed_, s + 5.0) - 0.5)))
		match what:
			0, 1:
				k.put(_sandal(k), t)
			2:
				k.put(P.overshoe(k, "c.felt"), t)
			3:
				k.put(P.overshoe(k, "c.dark"), t)
				k.put(_boot(k, "c.dark"), t)
			_:
				k.put(P.overshoe(k, "c.maro"), t)
				k.put(_boot(k, "c.maro"), t)


## where they are written: blank boards, a box of nails, a hammer, and the book for those that have come down
static func _desk(k: Kit) -> void:
	var c := Vector3(-11.02, 0, 6.70)
	k.push(k.at(c, PI * 0.5))      # (its own +z looks east, at whoever sits there)
	k.put(P.table(k, 2.1, 0.62, {"key": "m.beam", "top": "m.beam", "h": 0.62}), Transform3D.IDENTITY)
	k.sol_box(-1.05, 0.0, -0.31, 1.05, 0.62, 0.31)
	k.put(P.open_book(k), k.at(Vector3(0.25, 0.62, 0.02), 0.0))
	for j in 14:      # blank ones, in two heaps
		k.push(Transform3D(Basis(Vector3.UP, 0.5 * (rnd(j, 1.0) - 0.5)), Vector3(-0.16 - 0.10 * (j % 2), 0.6215 + 0.005 * (j / 2), 0.02 + 0.03 * (rnd(j, 2.0) - 0.5))))
		_blank(k)
		k.pop()
	k.put(P.desk_lamp(k), k.at(Vector3(0.88, 0.62, -0.12)))
	k.lathe_at("m.pot", V(0.62, 0.10), PackedVector2Array([V(0.030, 0.62), V(0.046, 0.635), V(0.050, 0.665), V(0.044, 0.67), V(0.040, 0.645), V(0.0, 0.64)]), 14)
	k.lathe_at("m.black", V(0.62, 0.10), PackedVector2Array([V(0.041, 0.655), V(0.0, 0.656)]), 14)
	k.tube("m.timb", PackedVector3Array([Vector3(0.70, 0.628, 0.20), Vector3(0.80, 0.63, 0.02)]), PackedFloat32Array([0.005, 0.003]), 6, true)
	# a hammer, a dish of nails
	k.tube("m.pale", PackedVector3Array([Vector3(-0.26, 0.633, 0.235), Vector3(-0.53, 0.635, 0.20)]), 0.011, 7, true)
	k.push(k.at(Vector3(-0.55, 0.634, 0.197), 1.70))
	k.bx("m.iron", -0.060, -0.013, -0.013, 0.045, 0.013, 0.013, 0.003)
	k.pop()
	k.lathe_at("m.brass2", V(-0.42, -0.12), PackedVector2Array([V(0.0, 0.622), V(0.06, 0.624), V(0.085, 0.65), V(0.080, 0.652), V(0.055, 0.632), V(0.0, 0.630)]), 18)
	for j in 26:
		var a := rnd(j, 1.0) * TAU
		var o := Vector3(-0.42 + 0.03 * cos(a * 3.0), 0.634 + 0.0006 * j, -0.12 + 0.03 * sin(a * 5.0))
		k.tube("m.iron", PackedVector3Array([o - Vector3(cos(a), 0, sin(a)) * 0.018, o + Vector3(cos(a), 0.1, sin(a)) * 0.018]), 0.0013, 3)
	k.pop()
	k.put(P.stool(k), k.at(Vector3(-10.22, 0.0, 6.55)))
	k.sol_cyl(Vector3(-10.22, 0.0, 6.55), 0.18, 0.45)
	# a ladder, for those who want to hang it high
	k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(236.0)), Vector3(-AX, 0, MZ) + S.pol(RA - 0.10, 236.0)))
	for s: float in [-0.21, 0.21]:
		k.tube("m.timb", PackedVector3Array([Vector3(s * 1.12, 0.0, 1.18), Vector3(s * 0.88, 4.35, 0.03)]), 0.026, 7, true)
	for j in 14:
		var t := (j + 0.7) / 14.4
		k.tube("m.timb", PackedVector3Array([Vector3(-0.235 + 0.05 * t, 4.35 * t, 1.18 - 1.15 * t), Vector3(0.235 - 0.05 * t, 4.35 * t, 1.18 - 1.15 * t)]), 0.015, 6)
	k.sol_hull(PackedVector3Array([Vector3(-0.26, 0, 1.24), Vector3(0.26, 0, 1.24), Vector3(-0.26, 0, 0.9), Vector3(0.26, 0, 0.9), Vector3(-0.24, 2.2, 0.66), Vector3(0.24, 2.2, 0.66), Vector3(-0.24, 2.2, 0.40), Vector3(0.24, 2.2, 0.40)]))
	k.pop()


static func _blank(k: Kit) -> void:      # (lying: its face up)
	var w := 0.0185
	k.prism("rd.lime", PackedVector2Array([V(-w, -0.098), V(w, -0.098), V(w, 0.002), V(w * 0.55, 0.013), V(-w * 0.55, 0.013), V(-w, 0.002)]), 0.0, 0.0045)


# ------------------------------------------------------------------ the Lost House
static func over(x: float) -> float:      # how high its vault is there
	return LH * (1.0 - x * x / (LW * LW))


static func out(y: float) -> float:      # and how far from the middle it stands at this height
	return LW * sqrt(maxf(0.0, 1.0 - y / LH))


static func _shell(k: Kit) -> void:
	# a web between every two ribs, blown up a little like a sail; low down, where one leans on it, it is straight
	var qr := -sqrt(1.0 - 2.1 / LH)
	for j in 12:
		var z0 := LN + BAY * j
		var z1 := z0 + BAY
		var cut := RUN_Z > z0 and RUN_Z < z1
		var qs := PackedFloat32Array([qr]) if cut else PackedFloat32Array()
		for c in 45:
			var q := -1.0 + c / 22.0
			if not cut or q > qr + 0.01:
				qs.append(q)
		var rows: Array = []
		for r in 5:
			var t := r / 4.0
			var row := PackedVector3Array()
			for q: float in qs:
				var y := LH * (1.0 - q * q)
				var e := Vector3(2.0 * LH * q / LW, 1.0, 0.0).normalized()
				row.append(Vector3(LW * q, y, lerpf(z0, z1, t)) + e * 0.05 * (1.0 - pow(2.0 * t - 1.0, 2.0)) * smoothstep(2.0, 4.2, y))
			rows.append(row)
		var along: Array = []      # (the boards run from rib to rib)
		for c in qs.size():
			var row := PackedVector3Array()
			for r in 5:
				row.append((rows[r] as PackedVector3Array)[c])
			along.append(row)
		k.sheet("rd.web", along, false, -1.0)
		if cut:
			for zz: Array in [[z0, RUN_Z - 0.475], [RUN_Z + 0.475, z1]]:
				var low: Array = []
				for t: float in zz:
					var row := PackedVector3Array()
					for c in 6:
						var q := lerpf(-1.0, qr, c / 5.0)
						row.append(Vector3(LW * q, LH * (1.0 - q * q), t))
					low.append(row)
				var al: Array = []
				for c in 6:
					al.append(PackedVector3Array([(low[0] as PackedVector3Array)[c], (low[1] as PackedVector3Array)[c]]))
				k.sheet("rd.web", al, false, -1.0)
	for j in 13:
		k_rib(k, clampf(LN + BAY * j, LN + 0.12, LS - 0.12))
	# the way in behind it, for whoever knows of it
	for e: float in [-1.0, 1.0]:
		var zz := RUN_Z + 0.475 * e
		k.face("rd.rib", PackedVector3Array([Vector3(-12.8, 0, zz), Vector3(-LW, 0, zz), Vector3(-out(1.05), 1.05, zz), Vector3(-out(2.1), 2.1, zz), Vector3(-12.8, 2.1, zz)]), Vector3(0, 0, -e))
	k.quad("rd.rib", Vector3(-12.8, 2.1, RUN_Z - 0.475), Vector3(-12.8, 2.1, RUN_Z + 0.475), Vector3(-out(2.1), 2.1, RUN_Z + 0.475), Vector3(-out(2.1), 2.1, RUN_Z - 0.475), Vector3.DOWN)
	k.bx("rd.step", -out(2.1) - 0.30, 2.10, RUN_Z - 0.66, -out(2.1) + 0.10, 2.30, RUN_Z + 0.66, 0.015)
	# its two ends
	M.tympanum(k, "rd.web", V(0, LN), V(1, 0), V(0, 20), LW * 2.0, 0.0, LH, 0.0, [GATE.merged({"s": LW, "y": 0.0, "trim": ["rd.step", 0.26, 0.06]})], {"t": 0.80, "revkey": "rd.step", "sillkey": "rd.step"})
	M.tympanum(k, "rd.web", V(0, LS), V(1, 0), V(0, 20), LW * 2.0, 0.0, LH, 0.0, [{"s": LW, "w": 0.17, "y": 1.1, "h": 6.1, "rise": 0.12, "deep": 1.4, "fill": "p.sky", "fill_d": 1.4, "shut": true, "n": 4}], {"t": 1.4, "revkey": "rd.rib", "sillkey": "rd.rib"})
	# the floor, and a bench along either side of it, where the vault is still too low to walk under
	k.flat("rd.flo", PackedVector2Array([V(-LW, LN), V(LW, LN), V(LW, LS), V(-LW, LS)]), 0.0)
	k.flat("rd.flo", PackedVector2Array([V(-12.8, RUN_Z - 0.475), V(-LW, RUN_Z - 0.475), V(-LW, RUN_Z + 0.475), V(-12.8, RUN_Z + 0.475)]), 0.0)
	k.sol_floor(PackedVector2Array([V(-12.9, LN - 0.9), V(12.9, LN - 0.9), V(12.9, LS + 0.6), V(-12.9, LS + 0.6)]), 0.0, 0.6)
	for q: Array in [[-1.0, LN, RUN_Z - 0.80], [-1.0, RUN_Z + 0.80, LS], [1.0, LN, LS]]:
		var e: float = q[0]
		var a := minf(e * 10.40, e * 11.74)
		var b := maxf(e * 10.40, e * 11.74)
		k.bx("rd.step", a, 0.0, q[1], b, 0.39, q[2], 0.0, "b")
		k.bx("rd.rib", minf(e * 10.36, e * 11.66), 0.39, float(q[1]) - 0.0, maxf(e * 10.36, e * 11.66), 0.45, q[2], 0.012, "b")
		k.sol_box(a, 0.0, q[1], b, 0.45, q[2])
	for q: Array in [[-1.0, LN, RUN_Z - 0.475], [-1.0, RUN_Z + 0.475, LS], [1.0, LN, LS]]:
		var e: float = q[0]
		for v: Array in [[0.05, 1.15, 2.1], [2.0, 3.0, 4.4]]:
			var h := PackedVector3Array()
			for zz: float in [q[1], q[2]]:
				for y: float in v:
					h.append(Vector3(e * out(y), y, zz))
				h.append(Vector3(e * 12.6, v[0], zz))
				h.append(Vector3(e * 12.6, v[2], zz))
			k.sol_hull(h)


static func k_rib(k: Kit, z: float) -> void:
	M.rib(k, "rd.rib", Vector3(0, 0, z), Vector3(1, 0, 0), LW * 2.0 - 0.44, LH - 0.25, 0.24, 0.34, {"solid": false, "n": 46})


## a stone whose corners have gone
static func _lump(k: Kit, key: String, x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, seed_: float, o := {}) -> void:
	var c: Array = [V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)]
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	var big: float = o.get("cut", 0.06)
	for i in 4:
		var p: Vector2 = c[i]
		for j: int in [3, 1]:
			var d := ((c[(i + j) % 4] as Vector2) - p).normalized()
			a.append(p + d * big * (0.35 + 0.9 * rnd(seed_ + i, j)))
			b.append(p + d * big * (0.35 + 0.9 * rnd(seed_ + i, j + 7.0)) + V(rnd(seed_ + i, 11.0 + j) - 0.5, rnd(seed_ + i, 13.0 + j) - 0.5) * float(o.get("lean", 0.02)))
	k.taper(key, a, y0, b, y1, {"top": true, "bot": o.get("bot", y0 > 0.8)})


## a squared timber from a to b, w wide (level) and h high; gone: how far from either end the fire has eaten into it
static func _timber(k: Kit, key: String, a: Vector3, b: Vector3, w: float, h: float, gone: Vector2, seed_: float) -> void:
	var l := a.distance_to(b)
	var x := (b - a) / l
	var s := x.cross(Vector3.UP).normalized()
	var u := s.cross(x).normalized()
	var n := maxi(8, ceili(l / 0.09))
	var at := func(i: int, c: int) -> Vector3:
		var t := l * i / n
		var f := 1.0
		if gone.x > 0.0:
			f = minf(f, 0.16 + 0.84 * smoothstep(-0.03, gone.x, t))
		if gone.y > 0.0:
			f = minf(f, 0.16 + 0.84 * smoothstep(-0.03, gone.y, l - t))
		var k1 := f * (1.0 + 0.11 * (rnd(i * 3.0 + seed_, c) - 0.5))
		return a + x * t + s * float([-1, 1, 1, -1][c]) * w * 0.5 * k1 + u * (float([-1, -1, 1, 1][c]) * h * 0.5 * k1 - (1.0 - f) * h * 0.18)
	for c in 4:
		var r0 := PackedVector3Array()
		var r1 := PackedVector3Array()
		for i in n + 1:
			r0.append(at.call(i, c))
			r1.append(at.call(i, (c + 1) % 4))
		k.sheet(key, [r0, r1], false, 1.0)
	k.quad(key, at.call(0, 0), at.call(0, 1), at.call(0, 2), at.call(0, 3), -x)
	k.quad(key, at.call(n, 0), at.call(n, 1), at.call(n, 2), at.call(n, 3), x)


## WHAT WAS FOUND: one foot of it and half a lintel, five steps, the ends of a roof. The base under the old stone is new, and grey, so that nobody takes it for more than it is
static func _seen(k: Kit) -> void:
	var zf := gz(D1)
	var f := gy(D1, -KF)
	var xi := D1 * KI
	var xo := D1 * KO
	var xp := xi + 0.245      # (the stone goes as far as this; then there is a post)
	var yu := gy(D1, KU)
	var yt := gy(D1, KT)
	var xe := D1 * KE
	var za := 15.90
	var zb := 19.30
	k.bx("rd.step", -2.70, 0.0, 17.20, 2.70, 0.58, zb, 0.0, "b")
	for j in 5:
		var y := f * (j + 1) / 5.0
		var z0 := za + 0.30 * j
		var xs := [-2.74, -0.95 + 0.7 * (rnd(j, 1.0) - 0.5), 0.92 + 0.7 * (rnd(j, 2.0) - 0.5), 2.74]
		for i in 3:
			if j < 4:
				_lump(k, "rd.gran", float(xs[i]) + 0.006, z0, float(xs[i + 1]) - 0.006, z0 + 0.36, y - 0.16, y - 0.008 * rnd(i, j), j * 7.0 + i, {"cut": 0.035})
			else:
				for q: Array in [[z0, 18.02], [18.032, zb]]:
					_lump(k, "rd.gran", float(xs[i]) + 0.006, q[0], float(xs[i + 1]) - 0.006, q[1], y - 0.17, y, j * 7.0 + i + float(q[0]), {"cut": 0.03, "lean": 0.004})
	for j in 5:      # (down on the other side: new)
		k.bx("rd.step", -2.70, 0.0, zb, 2.70, f - 0.15 * (j + 1), zb + 0.30 * (j + 1), 0.012, "bn") if j < 4 else null
	k.sol_box(-2.72, 0.0, 17.10, 2.72, f, zb)
	for q: Array in [[za - 0.15, 17.12], [zb + 1.35, zb - 0.02]]:
		k.sol_hull(PackedVector3Array([Vector3(-2.72, 0, q[0]), Vector3(2.72, 0, q[0]), Vector3(-2.72, 0, q[1]), Vector3(2.72, 0, q[1]), Vector3(-2.72, f, q[1]), Vector3(2.72, f, q[1])]))
	# the foot (on one's left, as one comes up the road): three blocks. The middle one has split from top to bottom, and the pieces have been stood up again as they fit
	var z1 := zf + 0.76
	_lump(k, "rd.gran", xp, zf, xo, z1, f, 1.70, 41.0, {"cut": 0.07})
	_lump(k, "rd.gran", 1.80, zf + 0.015, xo - 0.01, z1 - 0.02, 1.712, 2.655, 42.0, {"cut": 0.05, "lean": 0.03})
	_lump(k, "rd.gran", xp, zf - 0.02, 1.772, z1 - 0.05, 1.712, 2.64, 43.0, {"cut": 0.06, "lean": 0.03})
	_lump(k, "rd.gran", xp, zf, xo, z1, 2.668, yu - 0.005, 44.0, {"cut": 0.08})
	k.sol_box(xi, f, zf - 0.03, xo, yu, z1)
	_post(k, xi, xp - 0.022, zf - 0.03, f, yu - 0.004)
	# half a lintel: it broke where the fire was hottest, and shows its inside
	_lump(k, "rd.gran", 0.62, zf - 0.06, xe, z1 + 0.06, yu, yt, 45.0, {"cut": 0.05, "bot": true})
	_lump(k, "rd.raw", 0.30, zf - 0.03, 0.72, z1 - 0.10, yu + 0.05, yt - 0.03, 46.0, {"cut": 0.11, "bot": true, "lean": 0.09})
	_lump(k, "rd.raw", 0.13, zf + 0.02, 0.42, z1 - 0.30, yu + 0.16, yt - 0.06, 47.0, {"cut": 0.10, "bot": true, "lean": 0.08})
	# it hangs from the vault now
	for zz: float in [zf + 0.14, zf + 0.60]:
		k.tube("m.iron", PackedVector3Array([Vector3(0.58, yu - 0.02, zz), Vector3(0.58, over(0.58) + 0.1, zz)]), 0.013, 7)
	k.bx("m.iron", 0.53, yu - 0.035, zf - 0.10, 0.63, yu - 0.005, z1 + 0.10, 0.004)
	# the ends of a roof
	_timber(k, "rd.char", Vector3(xe + 0.42, yt + 0.13, zf + 0.20), Vector3(0.74, yt + 0.12, zf + 0.23), 0.24, 0.24, V(0.0, 0.75), 3.0)
	_timber(k, "rd.char", Vector3(xe + 0.20, yt + 0.12, zf + 0.60), Vector3(1.30, yt + 0.13, zf + 0.58), 0.22, 0.23, V(0.30, 0.55), 5.0)
	for q: Array in [[2.32, 1.30, 0.95], [1.74, 0.85, 0.70], [1.18, 0.50, 0.32]]:
		_timber(k, "rd.scorch" if float(q[0]) > 2.0 else "rd.char", Vector3(q[0], yt + 0.33, zf + 0.36 - float(q[1])), Vector3(float(q[0]) - 0.05, yt + 0.335, zf + 0.38 + float(q[2])), 0.15, 0.17, V(0.45, 0.35), float(q[0]) * 5.0)
	# the other foot has its place
	for q: Array in [[-xo, zf, -xi, zf + 0.022], [-xo, z1 - 0.022, -xi, z1], [-xi - 0.022, zf, -xi, z1], [-xo, zf, -xo + 0.022, z1]]:
		k.bx("m.brassd", q[0], f - 0.004, q[1], q[2], f + 0.005, q[3], 0.0, "b")
	for j in 7:      # (and what is thought to be of it lies there by size)
		var a := 0.15 - 0.014 * j
		var x := -0.30 - 0.19 * j + 0.010 * j * j
		_lump(k, "rd.gran" if j % 3 != 1 else "rd.raw", x - a, 18.98 - a * 0.6, x, 18.98 + a * 0.5, f, f + a * (0.55 + 0.4 * rnd(j, 3.0)), 60.0 + j, {"cut": a * 0.30, "lean": a * 0.3})


## THE POST: cedar. On the road's side one still sees the plane; on the house's side there is no side. Where the stone leaves room for four fingers there is a mark, and it is not from the fire
static func _post(k: Kit, x0: float, x1: float, z0: float, y0: float, y1: float) -> void:
	var n := 26
	var at := func(c: int, j: int) -> Vector3:
		var y := lerpf(y0, y1, float(j) / n)
		var gone := 0.17 * exp(-pow((y - 2.55) / 0.62, 2.0)) + 0.05 * exp(-pow((y - 1.25) / 0.25, 2.0))
		var d := 0.355 - gone - 0.035 * rnd(j, 1.0)
		match c:
			0: return Vector3(x0, y, z0)
			1: return Vector3(x1, y, z0)
			2: return Vector3(x1 - 0.004 * rnd(j, 2.0), y, z0 + 0.11)
			3: return Vector3(x1 - 0.022 - 0.022 * rnd(j, 3.0) - gone * 0.25, y, z0 + d)
			4: return Vector3(x0 + 0.022 + 0.026 * rnd(j, 4.0) + gone * 0.30, y, z0 + d * (0.93 + 0.06 * rnd(j, 5.0)))
		return Vector3(x0 + 0.004 * rnd(j, 6.0), y, z0 + 0.10)
	var keys := ["rd.cedar", "rd.scorch", "rd.char", "rd.char", "rd.char", "rd.scorch"]
	for c in 6:
		var rows: Array = []      # (from side to side, so that the grain runs up it)
		for j in n + 1:
			rows.append(PackedVector3Array([at.call(c, j), at.call((c + 1) % 6, j)]))
		k.sheet(keys[c], rows, false, -1.0)
	# (the hand is one picture, folded round the edge)
	var ym := y0 + 1.12
	k.panel("rd.mark", Vector3(x1, ym - 0.23, z0 - 0.0015), Vector3(x1 - 0.16, ym - 0.23, z0 - 0.0015), Vector3(x1 - 0.16, ym + 0.11, z0 - 0.0015), Vector3(x1, ym + 0.11, z0 - 0.0015), Vector3.FORWARD, V(0.07 / 0.23, 1.0))
	k.panel("rd.mark", Vector3(x1 + 0.0015, ym - 0.23, z0 + 0.07), Vector3(x1 + 0.0015, ym - 0.23, z0), Vector3(x1 + 0.0015, ym + 0.11, z0), Vector3(x1 + 0.0015, ym + 0.11, z0 + 0.07), Vector3.RIGHT, V(0.0, 0.07 / 0.23))


## a bare flame on an iron; dish: a copper dish behind it, which sends all of it that way
static func _lampiron(k: Kit, p: Vector3, h: float, way := Vector3.ZERO, solid := true) -> void:
	k.tube("m.iron", PackedVector3Array([p, p + Vector3(0, h, 0)]), 0.010, 7)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		k.tube("m.iron", PackedVector3Array([p + Vector3(0, 0.17, 0), p + Vector3(cos(a) * 0.14, 0.06, sin(a) * 0.14), p + Vector3(cos(a) * 0.19, 0.0, sin(a) * 0.19)]), 0.007, 5)
	if solid:
		k.sol_cyl(p, 0.10, h + 0.25)
	k.lathe_at("m.iron", V(p.x, p.z), PackedVector2Array([V(0.0, p.y + h - 0.015), V(0.075, p.y + h - 0.005), V(0.080, p.y + h + 0.015), V(0.0, p.y + h + 0.008)]), 16)
	P.light_butter(k, p + Vector3(0, h + 0.005, 0), 0.0, 1.35)
	if way != Vector3.ZERO:
		_copper(k, p + Vector3(0, h + 0.17, 0), way)


static func _copper(k: Kit, p: Vector3, way: Vector3) -> void:
	var d := way.normalized()
	k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.RIGHT, PI * 0.5), p - d * 0.125))
	k.lathe("rd.copper", PackedVector2Array([V(0.0, -0.045), V(0.07, -0.038), V(0.13, -0.014), V(0.165, 0.020), V(0.170, 0.022)]), 26)
	k.pop()


## WHAT IS TOLD: whole, and gold, and with a roof more than anything stood under in that valley. It is a front: boards, painted, and behind them struts
static func _said(k: Kit) -> void:
	var f := gy(D2, -KF)
	var xi := D2 * KI
	var xo := D2 * KO
	var yu := gy(D2, KU)
	var yt := gy(D2, KT)
	var xe := D2 * KE
	k.push(k.at(Vector3(0, 0, gz(D2)), PI))      # (its own axes: +z toward whoever comes)
	# three steps
	for j in 3:
		var z1 := 1.05 - 0.35 * j
		var y := f * (j + 1) / 3.0
		k.bx(["rd.verm", "rd.pale", "rd.verm"][j], -xe, 0.0, -0.10, xe, y, z1, 0.004, "bn")
		k.bx("m.gilt", -xe, y - 0.030, z1 - 0.002, xe, y + 0.004, z1 + 0.010, 0.002, "")
	k.bx("m.pale", -xe, 0.0, -1.25, xe, f, -0.10, 0.0, "bs")
	k.bx("m.pale", -xe + 0.4, 0.0, -1.60, xe - 0.4, f * 0.5, -1.25, 0.0, "b")
	k.sol_box(-xe, 0.0, -1.25, xe, f, 0.38)
	k.sol_hull(PackedVector3Array([Vector3(-xe, 0, 1.22), Vector3(xe, 0, 1.22), Vector3(-xe, 0, 0.34), Vector3(xe, 0, 0.34), Vector3(-xe, f, 0.34), Vector3(xe, f, 0.34)]))
	k.sol_box(-xe + 0.4, 0.0, -1.60, xe - 0.4, f * 0.5, -1.25)
	# its feet: a lotus, and three pictures one over the other
	for e: float in [-1.0, 1.0]:
		var a := minf(e * xi, e * xo)
		var b := maxf(e * xi, e * xo)
		k.bx("rd.verm", a, f, -0.12, b, yu, 0.0, 0.005, "bn")
		k.bx("rd.pale", a + 0.001, f, 0.0, b - 0.001, f + 0.30, 0.05, 0.012, "bn")
		for j in 6:
			var x := lerpf(a, b, (j + 0.5) / 6.0)
			var w := (b - a) / 12.0 * 0.92
			P.relief(k, "rd.pink", PackedVector2Array([V(x - w, f + 0.04), V(x + w, f + 0.04), V(x + w * 0.95, f + 0.15), V(x, f + 0.27), V(x - w * 0.95, f + 0.15)]), 0.05, 0.068, 0.02)
		k.bx("m.gilt", a, f + 0.30, 0.0, b, f + 0.345, 0.065, 0.006, "n")
		for x: float in [a + 0.045, b - 0.045]:
			k.bx("m.gilt", x - 0.045, f + 0.345, 0.0, x + 0.045, yu, 0.030, 0.006, "nb")
		var y0 := f + 0.42
		var h := (yu - 0.06 - y0) / 3.0
		for j in 3:
			var p0 := y0 + h * j
			var p1 := y0 + h * (j + 1) - 0.10
			k.quad("m.kund", Vector3(a + 0.13, p0, 0.010), Vector3(b - 0.13, p0, 0.010), Vector3(b - 0.13, p1, 0.010), Vector3(a + 0.13, p1, 0.010), Vector3.BACK)
			for q: Array in [[a + 0.10, p0 - 0.03, b - 0.10, p0], [a + 0.10, p1, b - 0.10, p1 + 0.03], [a + 0.10, p0, a + 0.13, p1], [b - 0.13, p0, b - 0.10, p1]]:
				k.bx("m.gilt", q[0], q[1], 0.0, q[2], q[3], 0.026, 0.004, "n")
		k.bx("m.pale", a, f, -0.145, b, yu, -0.119, 0.0, "b")
		k.sol_box(a, f, -0.16, b, yu, 0.07)
	# the lintel, and the wheel in it
	k.bx("rd.verm", -xe, yu, -0.12, xe, yt, 0.10, 0.006, "n")
	k.bx("m.pale", -xe, yu, -0.145, xe, yt, -0.119, 0.0, "")
	for q: Array in [[-xe, yu, xe, yu + 0.05], [-xe, yt - 0.05, xe, yt]]:
		k.bx("m.gilt", q[0], q[1], 0.10, q[2], q[3], 0.125, 0.006, "n")
	for e: float in [-1.0, 1.0]:
		k.quad("m.kund", Vector3(minf(e * 0.62, e * (xe - 0.22)), yu + 0.10, 0.108), Vector3(maxf(e * 0.62, e * (xe - 0.22)), yu + 0.10, 0.108), Vector3(maxf(e * 0.62, e * (xe - 0.22)), yt - 0.10, 0.108), Vector3(minf(e * 0.62, e * (xe - 0.22)), yt - 0.10, 0.108), Vector3.BACK)
	k.push(k.at(Vector3(0, (yu + yt) * 0.5, 0.12)))
	P.wheel(k, 0.30, {"d": 0.05})
	k.pop()
	# a roof; and over it the wheel
	_roof(k, xo + 0.25, yt, 0.56, 0.585)
	k.bx("m.pale", -xo - 0.20, yt + 0.02, -0.145, xo + 0.20, yt + 1.0, -0.06, 0.0, "")
	_wheel(k, yt + 1.13, yt - 0.30)
	# behind: bars across the boards, four struts, and a stone on the foot of each
	for q: Array in [[xo + 0.10, 1.30], [xo + 0.10, 2.85], [xe - 0.10, yt - 0.30]]:
		var x: float = q[0]
		if float(q[1]) < yu:
			for e: float in [-1.0, 1.0]:
				k.bx("m.timb", minf(e * (xi - 0.10), e * x), float(q[1]) - 0.05, -0.215, maxf(e * (xi - 0.10), e * x), float(q[1]) + 0.05, -0.145, 0.006)
		else:
			k.bx("m.timb", -x, float(q[1]) - 0.05, -0.215, x, float(q[1]) + 0.05, -0.145, 0.006)
	for x: float in [-xo + 0.24, -xi - 0.18, xi + 0.18, xo - 0.24]:
		var top := Vector3(x, 3.75 if absf(x) > 2.3 else yt - 0.30, -0.22)
		var foot := Vector3(x + signf(x) * 0.12, 0.06, -2.05 if absf(x) > 2.3 else -2.55)
		P.slope(k, "m.timb", foot, top, 0.085, 0.10)
		k.bx("m.timb", foot.x - 0.06, 0.0, foot.z - 0.38, foot.x + 0.06, 0.075, foot.z + 0.55, 0.006, "b")
		_lump(k, "rd.step", foot.x - 0.17, foot.z - 0.36, foot.x + 0.17, foot.z - 0.06, 0.075, 0.34, x * 9.0, {"cut": 0.07, "lean": 0.05})
		k.sol_hull(PackedVector3Array([foot + Vector3(-0.17, -0.06, -0.38), foot + Vector3(0.17, -0.06, -0.38), foot + Vector3(-0.08, -0.06, 0.4), foot + Vector3(0.08, -0.06, 0.4), foot + Vector3(-0.17, 0.3, -0.38), foot + Vector3(0.17, 0.3, -0.38), top + Vector3(-0.05, 0, 0), top + Vector3(0.05, 0, 0)]))
	# (somebody is at it: the red, the white and a brush for the gold)
	for q: Array in [[-0.62, -1.02, "rd.verm"], [-0.36, -0.94, "rd.pale"], [-0.50, -0.72, "m.gilt"]]:
		k.lathe_at("m.pot", V(q[0], q[1]), PackedVector2Array([V(0.085, f), V(0.10, f + 0.02), V(0.105, f + 0.12), V(0.098, f + 0.125), V(0.092, f + 0.09)]), 16)
		k.lathe_at(q[2], V(q[0], q[1]), PackedVector2Array([V(0.094, f + 0.092), V(0.0, f + 0.094)]), 16)
	k.tube("m.pale", PackedVector3Array([Vector3(-0.42, f + 0.085, -0.95), Vector3(-0.24, f + 0.21, -0.88)]), PackedFloat32Array([0.010, 0.005]), 6, true)
	k.pop()


## THE WHEEL, as high as a house. The one in the middle is carved, gilded, and has a back. Round it runs another, of boards, and round that a third: every nine years it was remembered as larger. Under it is the bar its post stands on
static func _wheel(k: Kit, y: float, bar: float) -> void:
	var z0 := -0.30      # (behind the roof, and between two ribs of the vault)
	var cut := 0.24
	k.push(k.at(Vector3(0, y, z0)))
	P.wheel(k, 0.72, {"d": 0.050, "both": true, "rim": 0.10, "key": "m.giltm"})
	for q: Array in [[1.02, 1.14, "m.giltm"], [1.36, 1.52, "m.gilt"]]:
		var r0: float = q[0]
		var r1: float = q[1]
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		var prof := PackedVector2Array([V(r0, 0.0), V(r0, 0.030), V(r0, 0.030), V(r0 + 0.022, 0.048), V(r0 + 0.022, 0.048), V(r1 - 0.022, 0.048), V(r1 - 0.022, 0.048), V(r1, 0.030), V(r1, 0.030), V(r1, 0.0)])
		prof.reverse()
		k.lathe(q[2], prof, 54, -PI - cut, cut)
		k.lathe("m.pale", PackedVector2Array([V(r0, 0.0), V(r1, 0.0)]), 54, -PI - cut, cut)
		k.pop()
		for e: float in [-1.0, 1.0]:      # (what its two ends stand in)
			var x := e * (r0 + r1) * 0.5 * cos(cut)
			var yy := -(r0 + r1) * 0.5 * sin(cut)
			k.bx("m.timb", x - 0.15, yy - 0.075, -0.045, x + 0.15, yy + 0.045, 0.062, 0.006)
	for j in 9:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5 - PI * j / 8.0), Vector3.ZERO))
		if j % 2 == 0:
			k.bx("m.giltm", -0.034, 0.70, 0.0, 0.034, 1.03, 0.036, 0.010, "b")
			k.bx("m.pale", -0.030, 0.64, -0.040, 0.030, 1.10, 0.0, 0.003, "")
			k.push(k.at(Vector3(0, 0.88, 0)))
			k.bx("m.giltm", -0.062, -0.062, 0.0, 0.062, 0.062, 0.046, 0.022, "b")
			k.pop()
		k.bx("m.gilt", -0.030 if j % 2 == 0 else -0.018, 1.13, 0.0, 0.030 if j % 2 == 0 else 0.018, 1.37, 0.036, 0.008, "b")
		k.bx("m.pale", -0.024, 1.06, -0.030, 0.024, 1.45, 0.0, 0.003, "")
		k.pop()
	k.pop()
	# what holds it up
	k.bx("m.timb", -0.05, bar - 0.10, z0 - 0.135, 0.05, y + 1.49, z0 - 0.052, 0.006)
	k.bx("m.timb", -0.16, bar - 0.05, z0 - 0.052, 0.16, bar + 0.05, -0.215, 0.006)
	for e: float in [-1.0, 1.0]:
		k.bx("m.timb", minf(e * 1.19, e * 1.31), bar - 0.10, z0 - 0.115, maxf(e * 1.19, e * 1.31), y - 0.22, z0 - 0.045, 0.006)
		k.bx("m.timb", minf(e * 1.17, e * 1.33), bar - 0.05, z0 - 0.045, maxf(e * 1.17, e * 1.33), bar + 0.05, -0.215, 0.006)
		k.bx("m.timb", minf(e * 0.90, e * 1.64), y - 0.40, z0 - 0.045, maxf(e * 0.90, e * 1.64), y - 0.31, z0 + 0.05, 0.006)
	# and behind it, on an arm, the evening
	k.tube("m.iron", PackedVector3Array([Vector3(0, y + 0.78, z0 - 0.13), Vector3(0, y + 0.80, z0 - 0.30), Vector3(0, y + 0.90, z0 - 0.50)]), 0.012, 7)
	k.lathe_at("m.iron", V(0.0, z0 - 0.50), PackedVector2Array([V(0.0, y + 0.885), V(0.075, y + 0.895), V(0.080, y + 0.915), V(0.0, y + 0.908)]), 16)
	P.light_butter(k, Vector3(0, y + 0.905, z0 - 0.50), 0.0, 1.35)
	_copper(k, Vector3(0, y + 1.07, z0 - 0.50), Vector3(0, -0.0, 1))


## the wheel, as it lies on the road in the evening: what a lamp at `at` that looks to `to` has to throw. The ends of its spokes are toward whoever comes; its hub is at the foot of the gate
static var _road: ImageTexture = null


static func _spokes(at: Vector3, to: Vector3, ang: float) -> ImageTexture:
	if _road != null:
		return _road
	var n := 320
	var im := Image.create(n, n, false, Image.FORMAT_L8)
	im.fill(Color.BLACK)
	var b := Basis.looking_at((to - at).normalized(), Vector3.UP)
	var t := tan(deg_to_rad(ang))
	var hub := V(0.0, 20.75)
	var big := 5.75 / 1.52
	for i in 160:
		var px := (2.0 * (i + 0.5) / n - 1.0) * t
		for j in n:
			var py := (1.0 - 2.0 * (j + 0.5) / n) * t
			var d := -b.z + b.x * px + b.y * py
			if d.y > -0.12:
				continue
			var h := at + d * (at.y / -d.y)
			var q := (V(h.x, h.z) - hub) / big
			if q.y > 0.10:
				continue
			var r := q.length()
			if r > 1.60 or r < 0.10:
				continue
			var a := absf(atan2(q.x, -q.y))      # (from the road's middle)
			var w := 0.014 + 0.012 * r           # (how soft an edge is)
			var v := smoothstep(0.17 - w, 0.17 + w, r)
			for e: Array in [[0.67, 0.05], [1.08, 0.06], [1.44, 0.08]]:
				v = minf(v, smoothstep(float(e[1]) - w, float(e[1]) + w, absf(r - float(e[0]))))
			if r > 1.44:
				v = 0.0
			var s8 := absf(fposmod(a + PI / 8.0, PI / 4.0) - PI / 8.0) * r
			v = minf(v, smoothstep(0.032 - w, 0.032 + w, s8))
			if r > 1.08:
				var s16 := absf(fposmod(a + PI / 16.0, PI / 8.0) - PI / 16.0) * r
				v = minf(v, smoothstep(0.019 - w, 0.019 + w, s16))
			v *= smoothstep(0.10, -0.05, q.y)
			if v > 0.0:
				var c := Color(v, v, v)
				im.set_pixel(i, j, c)
				im.set_pixel(n - 1 - i, j, c)
	im.generate_mipmaps()
	_road = ImageTexture.create_from_image(im)
	return _road


## a painted roof on a front: beam ends, and tiles of gilt wood over them
static func _roof(k: Kit, hw: float, y: float, d: float, up: float) -> void:
	P.eaves(k, hw, y, d, "rd.verm")
	k.bx("m.pale", -hw - 0.10, y + 0.08, -0.05, hw + 0.10, y + 0.42, 0.0, 0.0, "")      # (and a board to nail them to: one can walk round behind this)
	var y0 := y + 0.42
	var n := roundi(hw * 2.0 / 0.16)
	var rows: Array = []
	for r in 5:
		var t := r / 4.0
		var row := PackedVector3Array()
		var w := hw + 0.16 - 0.34 * t + 0.10 * pow(1.0 - t, 3.0)
		for c in n + 1:
			var q := -1.0 + 2.0 * c / n
			row.append(Vector3(q * w, y0 + up * pow(t, 1.35) + 0.16 * pow(absf(q), 7.0) * (1.0 - t), (d + 0.10) * (1.0 - t) + 0.02))
		rows.append(row)
	k.sheet("rd.tile", rows, false, 1.0, true)
	k.tube("m.gilt", PackedVector3Array([Vector3(-hw + 0.16, y0 + up + 0.02, 0.02), Vector3(hw - 0.16, y0 + up + 0.02, 0.02)]), 0.040, 8, true)
	k.tube("m.gilt", rows[0], 0.026, 7, true)


static func _cord(k: Kit, a: Vector3, b: Vector3, r := 0.004, key := "rd.cord") -> void:
	k.tube(key, PackedVector3Array([a, b]), r, 5)


static func _wire(k: Kit, a: Vector3, b: Vector3) -> void:      # (what a cord is held by, as far as the vault: and a pin there)
	_cord(k, a, b, 0.0022, "rd.wire")
	k.put("rd_pin", Transform3D(Basis(Quaternion(Vector3.UP, (a - b).normalized())), b))


## WHAT FOLLOWS: cord, drawn tight along every edge it must have had. A finger's breadth wide of the other two, all the way round
static func _inferred(k: Kit, z: Variant) -> void:
	var zf := gz(D3)
	# IT LEANS toward the house. Each of its corners has gone back along the line from where one stands, so that from there nothing of it is to be seen; from the side it is as plain as the lead that hangs in it
	var p := func(kx: float, ky: float, back: float) -> Vector3:
		var d := (D3 + EYE.y * LEAN) / (1.0 - LEAN * ky)
		return Vector3(kx * d, EYE.y + ky * d, EYE.z + d + back)
	var ki := KI * 0.985
	var ko := KO * 1.015
	var ku := KU * 0.985
	var kt := KT * 1.012
	var ke := KE * 1.01
	var kr := 0.243
	var ridge: Vector3 = p.call(0.0, KR, 0.0)
	var pin := k.part("rd_pin", 30.0)
	pin.lathe("m.brass", PackedVector2Array([V(0.0, 0.050), V(0.005, 0.048), V(0.006, 0.020), V(0.016, 0.012), V(0.020, 0.0)]), 9)
	k.part_calm["rd_pin"] = true
	var knot := k.part("rd_knot", 40.0)
	knot.ball("m.brass", Vector3.ZERO, 0.011, 8)
	k.part_calm["rd_knot"] = true
	var tie := func(a: Vector3) -> void:      # (and up to the vault)
		k.put("rd_knot", k.at(a))
		_wire(k, a, Vector3(a.x, over(a.x) + 0.02, a.z))
	for back: float in [0.0, DEEP]:
		for e: float in [-1.0, 1.0]:
			for kx: float in [ki, ko]:
				var foot := Vector3(e * kx * D3, 0.05, zf + back)
				var top: Vector3 = p.call(e * kx, ku, back)
				_cord(k, foot, top)
				k.put("rd_pin", k.at(Vector3(foot.x, 0, foot.z)))
				tie.call(top)
			var u: Vector3 = p.call(e * ke, ku, back)
			var t: Vector3 = p.call(e * ke, kt, back)
			var r: Vector3 = p.call(e * kr, kt, back)
			_cord(k, u, t)
			_cord(k, r, p.call(0.0, KR, back))
			for q: Vector3 in [u, t, r]:
				k.put("rd_knot", k.at(q))
			_wire(k, u, Vector3(e * out(u.y), u.y, u.z))
			_wire(k, r, Vector3(e * out(r.y), r.y, r.z))
		_cord(k, p.call(-ke, ku, back), p.call(ke, ku, back))
		_cord(k, p.call(-kr, kt, back), p.call(kr, kt, back))
		tie.call(p.call(0.0, KR, back))
	for q: Array in [[ki, ku], [ko, ku], [ke, ku], [ke, kt], [kr, kt], [0.0, KR]]:
		for e: float in ([-1.0, 1.0] if float(q[0]) > 0.0 else [1.0]):
			_cord(k, p.call(e * float(q[0]), q[1], 0.0), p.call(e * float(q[0]), q[1], DEEP))
	for e: float in [-1.0, 1.0]:      # (one does not walk through a post, drawn or not)
		var x0 := minf(e * ki, e * ko) * D3 - 0.02
		var x1 := maxf(e * ki, e * ko) * D3 + 0.02
		var off := 2.6 * LEAN
		k.sol_hull(PackedVector3Array([Vector3(x0, 0, zf - 0.02), Vector3(x1, 0, zf - 0.02), Vector3(x0, 0, zf + DEEP + 0.02), Vector3(x1, 0, zf + DEEP + 0.02),
			Vector3(x0, 2.6, zf - 0.02 + off), Vector3(x1, 2.6, zf - 0.02 + off), Vector3(x0, 2.6, zf + DEEP + 0.02 + off), Vector3(x1, 2.6, zf + DEEP + 0.02 + off)]))
	# a lead on a line, from the middle of its ridge. In the floor there is a rule, from the pin in the middle of the threshold to where the lead points; and there it has been marked nineteen times
	var hang := ridge + Vector3(0, 0, DEEP * 0.5)
	var w := Kit.new()
	var l := hang.y - 0.30
	w.tube("rd.lead", PackedVector3Array([Vector3.ZERO, Vector3(0, -l, 0)]), 0.003, 5)
	w.push(w.at(Vector3(0, -l - 0.13, 0)))
	w.lathe("m.brass2", PackedVector2Array([V(0.0, -0.115), V(0.020, -0.045), V(0.044, 0.030), V(0.046, 0.075), V(0.030, 0.100), V(0.012, 0.106), V(0.010, 0.130), V(0.0, 0.132)]), 20)
	w.pop()
	var nd: Node3D = z.mover("Plumb", w, k.at(hang))
	k.put("rd_pin", k.at(Vector3(0, 0, zf + DEEP * 0.5)))
	k.bx("m.brassd", -0.020, 0.0, zf + DEEP * 0.5 + 0.03, 0.020, 0.004, hang.z + 0.12, 0.0, "b")
	for j in 19:
		var zz := hang.z + 0.034 * (rnd(j, 21.0) - 0.5)
		k.bx("rd.char", -0.019 + 0.012 * rnd(j, 22.0), 0.004, zz, 0.019 - 0.012 * rnd(j, 23.0), 0.0046, zz + 0.0011, 0.0, "b")
	var host: Node = z.host
	var st := {"t": 99.0}
	z.tick(func(dt: float) -> void:
		var t: float = st["t"]
		if t > 60.0:
			return
		st["t"] = t + dt
		var a := 0.036 * exp(-t / 15.0) * sin(t * 1.15) if t < 59.0 else 0.0
		nd.transform.basis = Basis(Vector3.BACK, a) * Basis(Vector3.RIGHT, a * 0.22 * cos(t * 0.21)))
	z.use(Vector3(0.66, 1.25, hang.z - 0.12), "Set it swinging", func() -> void:
		st["t"] = 0.0
		host.call("sound", "chain", z.transform * Vector3(0, 0.4, hang.z), 0.12)
		host.call("toast", "Eleven to a minute", "Each a little shorter than the last. When it is done it hangs where it hung before, a cubit behind the pin in the threshold. There are nineteen scratches there, all in one place.", 9.0),
		{"when": func() -> bool: return float(st["t"]) > 60.0, "sub": "It hangs quite still", "reach": 1.9, "toward": Vector3(0.0, 0.28, hang.z), "wide": 0.6, "id": "plumb", "name": "A lead on a line"})


## a floor of ash, inside a kerb. On it, one end of a beam
static func _ash(k: Kit) -> void:
	var x := 4.30
	var z0 := 28.95
	var z1 := LS - 0.02
	for q: Array in [[-x, z0, x, z0 + 0.24], [-x, z0 + 0.24, -x + 0.24, z1], [x - 0.24, z0 + 0.24, x, z1]]:
		k.bx("rd.step", q[0], 0.0, q[1], q[2], 0.26, q[3], 0.018, "b")
		k.sol_box(q[0], 0.0, q[1], q[2], 0.60, q[3])
	k.sol_box(-x, 0.0, z0, x, 0.55, z1)
	var rows: Array = []
	for r in 23:
		var row := PackedVector3Array()
		var zz := lerpf(z0 + 0.22, z1, r / 22.0)
		for c in 47:
			var xx := lerpf(-x + 0.22, x - 0.22, c / 46.0)
			var h := 0.105 + 0.035 * sin(xx * 1.9 + 0.7) * sin(zz * 2.3) + 0.022 * sin(xx * 5.3 + zz * 3.1) + 0.030 * (rnd(r, c) - 0.5) * 0.5
			h += 0.09 * exp(-(pow(xx - 0.5, 2.0) * 1.1 + pow(zz - 30.1, 2.0) * 2.2)) + 0.10 * smoothstep(1.2, 0.0, z1 - zz)
			row.append(Vector3(xx, h, zz))
		rows.append(row)
	k.sheet("rd.ash", rows, false, -1.0)
	_timber(k, "rd.char", Vector3(1.16, 0.33, 29.72), Vector3(-0.22, 0.24, 30.52), 0.33, 0.35, V(0.0, 0.85), 11.0)
	for j in 40:      # (what has come off it)
		var a := rnd(j, 1.0) * TAU
		var r := 0.35 + 0.8 * pow(rnd(j, 2.0), 1.6)
		var q := V(0.35 + cos(a) * r * 1.3, 30.15 + sin(a) * r * 0.8)
		if q.y > z0 + 0.4 and q.y < z1 - 0.1:
			_lump(k, "rd.char", q.x - 0.03, q.y - 0.02, q.x + 0.03, q.y + 0.02, 0.10, 0.155 + 0.03 * rnd(j, 5.0), j, {"cut": 0.015, "lean": 0.02})


# ------------------------------------------------------------------ the Red Stair
const RISE := 0.18
const RUN := 0.30
const STEPS := 25                       # risers from a landing to the next: four and a half metres
const SPRING := 42.2


## four walls, forty-five metres of them; landings that are arches from wall to wall, and flights that are arches from landing to landing
static func _stair(k: Kit) -> void:
	var c := V(17.0, 6.3)
	var w := M.Flat.new(V(X0, Z0), V(X0, Z1), c)
	var e := M.Flat.new(V(X1, Z0), V(X1, Z1), c)
	var n := M.Flat.new(V(X0, Z0), V(X1, Z0), c)
	var s := M.Flat.new(V(X0, Z1), V(X1, Z1), c)
	var tr := ["rs.hone", 0.16, 0.045]
	var wd: Array = [{"s": 6.0, "w": 2.0, "h": 3.2, "rise": 2.0, "y": 0.0, "trim": tr}]
	for q: Array in [[9.0, 1.8, 2.8, 1.6], [18.0, 1.8, 2.8, 1.6], [27.0, 1.4, 2.6, 1.3], [36.0, 1.6, 2.6, 1.5]]:
		wd.append({"s": 6.0, "w": q[1], "h": q[2], "rise": q[3], "y": q[0], "trim": tr})
	M.wall(k, "rd.stair", w, 0.70, 0.0, SPRING, wd, {"revkey": "rd.soff", "sillkey": "rd.tread"})
	var ed: Array = [{"s": 6.0, "w": 1.2, "h": 2.4, "rise": 1.1, "y": 36.0, "trim": tr, "deep": 0.60}]
	for j in 5:
		ed.append(_slot(k, e, 10.75, STOREY * j))
	M.wall(k, "rd.stair", e, 0.60, 0.0, SPRING, ed, {"revkey": "rd.soff", "sillkey": "rd.tread"})
	var nd: Array = []
	for j in 4:
		nd.append(_slot(k, n, 2.60, STOREY * j + 4.5))
		nd.append(_niche(6.18, STOREY * j + 4.5))
	M.wall(k, "rd.stair", n, 0.85, 0.0, SPRING, nd, {"revkey": "rd.soff", "sillkey": "rd.tread", "back": true})
	var sd: Array = [{"s": 3.5, "w": 1.6, "h": 2.6, "rise": 1.5, "y": 9.0, "trim": tr}, {"s": 1.4, "w": 1.8, "h": 2.6, "rise": 1.6, "y": 18.0, "trim": tr, "deep": 0.70}]
	for j in 5:
		sd.append(_niche(6.05 if j == 1 else 4.4, STOREY * j))
	M.wall(k, "rd.stair", s, 0.80, 0.0, SPRING, sd, {"revkey": "rd.soff", "sillkey": "rd.tread"})
	# over each of its doors a sign, as everywhere in the house. (Behind one of them nobody speaks: there the square has nothing in it)
	for q: Array in [[Vector3(X0, 11.8, 6.4), 0.5, 7], [Vector3(17.0, 11.6, Z1), 1.0, 8], [Vector3(X0, 20.8, 6.4), 0.5, 0], [Vector3(14.9, 20.6, Z1), 1.0, 99], [Vector3(X0, 29.6, 6.4), 0.5, 3],
			[Vector3(X0, 38.6, 6.4), 0.5, 6], [Vector3(X1, 38.4, 6.4), -0.5, 13]]:
		k.put(P.sigil(k, q[2], "rs.hone"), Transform3D(Basis(Vector3.UP, PI * float(q[1])) * Basis.from_scale(Vector3(0.46, 0.46, 0.8)), (q[0] as Vector3) + Vector3(0, 0.48, 0)))
	# its head: a barrel, and a round-headed window at the north end of it
	M.vault(k, "rd.soff", V(17.0, Z0), V(17.0, Z1), X1 - X0, SPRING, HEAD - SPRING)
	M.tympanum(k, "rd.stair", V(17.0, Z0), V(1, 0), c, X1 - X0, SPRING, HEAD - SPRING, SPRING, [{"s": 3.5, "w": 1.5, "h": 1.9, "rise": 1.5, "y": SPRING + 0.25, "fill": "p.sky", "fill_d": 0.72, "shut": true, "trim": ["rs.hone", 0.14, 0.05, true]}], {"t": 0.85, "revkey": "rd.soff", "sillkey": "rd.tread", "solid": false})
	M.tympanum(k, "rd.stair", V(17.0, Z1), V(1, 0), c, X1 - X0, SPRING, HEAD - SPRING, SPRING, [], {"solid": false})
	for z: float in [Z0 + 0.14, 3.35, 6.4, 9.45, Z1 - 0.14]:
		M.rib(k, "rs.beamd", Vector3(17.0, SPRING, z), Vector3(1, 0, 0), X1 - X0 - 0.36, HEAD - SPRING - 0.22, 0.22, 0.26, {"solid": false, "n": 22})
		for x: float in [X0, X1]:
			k.bx("rs.hone", x - 0.24, SPRING - 0.24, z - 0.15, x + 0.24, SPRING, z + 0.15, 0.015)
	for r: M.Run in [w, e, n, s]:
		P.mould(k, "rs.beamd", r, SPRING - 0.16, PackedVector2Array([V(0.0, 0.0), V(0.07, 0.0), V(0.09, 0.03), V(0.09, 0.16), V(0.0, 0.16)]))
		P.mould(k, "rs.step", r, 0.0, PackedVector2Array([V(0.035, 0.0), V(0.035, 0.30), V(0.0, 0.34)]), [V(4.84, 7.16)] if r == w else [])
	# the floor of the well: rings, seen from up there as one sees the bottom of a cup
	k.flat("rd.pit", PackedVector2Array([V(X0, Z0), V(X1, Z0), V(X1, Z1), V(X0, Z1)]), 0.0)
	k.sol_floor(PackedVector2Array([V(X0 - 0.8, Z0 - 0.9), V(X1 + 0.7, Z0 - 0.9), V(X1 + 0.7, Z1 + 0.9), V(X0 - 0.8, Z1 + 0.9)]), 0.0, 0.6)
	k.push(k.at(Vector3(WELL.x, 0.0, WELL.y)))
	for q: Array in [["rs.pale", 0.0, 0.34, 0.006], ["rs.coal", 0.34, 0.40, 0.004], ["rs.pale", 0.80, 0.98, 0.005], ["rs.pale", 2.27, 2.35, 0.005]]:
		k.lathe(q[0], PackedVector2Array([V(q[2], q[3]), V(q[1], q[3])]), 48)
	k.pop()
	# landings and flights
	for j in 8:
		var y := 4.5 * (j + 1)
		var south := j % 2 == 1
		_landing(k, y, south)
		_flight(k, y - 4.5, not south)
	for y: float in [9.0, 18.0, 27.0, 36.0]:
		_gallery(k, y, X0, 1.0)
	_gallery(k, 36.0, X1, -1.0)
	_ropes(k)
	# under the first flight: a rope that is to take the place of the other, three baskets, a pail
	for j in 7:
		var ring := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			var r := 0.255 + 0.020 * sin(j * 2.1) + 0.006 * sin(a * 3.0 + j)
			ring.append(Vector3(19.55 + cos(a) * r, 0.032 + 0.052 * j, 4.5 + sin(a) * r))
		k.tube("rs.rope", ring, 0.0275, 8)
	k.tube("rs.rope", PackedVector3Array([Vector3(19.80, 0.34, 4.5), Vector3(19.86, 0.20, 4.72), Vector3(19.80, 0.03, 4.95), Vector3(19.50, 0.028, 5.15)]), 0.0275, 8, true)
	k.sol_cyl(Vector3(19.55, 0.0, 4.5), 0.30, 0.38)
	for q: Array in [[20.12, 3.55, 0.24, 0.34], [19.62, 3.40, 0.21, 0.28], [20.10, 3.52, 0.20, 0.27]]:
		var up: float = 0.34 if float(q[2]) < 0.205 else 0.0
		k.put(P.basket(k, q[2], q[3]), k.at(Vector3(q[0], up, q[1]), float(q[2]) * 9.0))
	k.sol_cyl(Vector3(20.10, 0.0, 3.53), 0.27, 0.6)
	k.sol_cyl(Vector3(19.62, 0.0, 3.40), 0.23, 0.28)


## a window one can stand in: a recess as wide as two shoulders, and in the back of it the slot. Gives the recess back, for the wall it is in
static func _slot(k: Kit, run: M.Run, s: float, y: float) -> Dictionary:
	var a := run.p(s - 0.62, 0.0, 0.40)
	var b := run.p(s + 0.62, 0.0, 0.40)
	var t := run.p(s, 0.0, -3.0)
	M.wall(k, "rd.soff", M.Flat.new(V(a.x, a.z), V(b.x, b.z), V(t.x, t.z)), 0.42, y + 0.40, y + 3.9, [{"s": 0.62, "w": 0.34, "h": 2.35, "y": y + 1.02, "rise": 0.35, "fill": "p.sky", "fill_d": 0.40, "shut": true}], {"solid": false, "revkey": "rd.soff", "sillkey": "rd.tread", "back": true})
	return {"s": s, "w": 1.10, "h": 3.22, "y": y + 0.50, "rise": 1.0, "deep": 0.402, "shut": true, "trim": ["rs.hone", 0.12, 0.04, true]}


static func _niche(s: float, y: float) -> Dictionary:
	return {"s": s, "w": 0.66, "h": 0.92, "y": y + 1.10, "rise": 0.46, "deep": 0.36, "fill": "rd.soff", "fill_d": 0.36, "shut": true, "trim": ["rs.hone", 0.09, 0.035, true]}


static func _landing(k: Kit, y: float, south: bool) -> void:
	var run := M.Flat.new(V(X0, ZS), V(X1, ZS), V(17, 6)) if south else M.Flat.new(V(X0, ZN), V(X1, ZN), V(17, 6))
	var t := Z1 - ZS if south else ZN - Z0
	M.wall(k, "rd.under", run, t, y - 1.5, y, [{"s": 3.5, "w": 6.96, "h": 1.16, "rise": 1.16, "y": y - 1.5, "n": 30, "nosill": true}], {"solid": false, "revkey": "rd.under", "cap": "rd.tread"})
	k.sol_floor(PackedVector2Array([V(X0 - 0.2, ZS if south else Z0 - 0.2), V(X1 + 0.2, ZS if south else Z0 - 0.2), V(X1 + 0.2, Z1 + 0.2 if south else ZN), V(X0 - 0.2, Z1 + 0.2 if south else ZN)]), y, 0.30)
	# (where nothing leaves or arrives its edge is a kerb of stone)
	var ze := ZS if south else ZN
	var g := 1.0 if south else -1.0
	var x1 := BX.x
	k.bx("rd.tread", WELL.x - 0.90 if south else X0, y - 0.10, minf(ze - g * 0.035, ze + g * 0.13), x1, y + 0.075, maxf(ze - g * 0.035, ze + g * 0.13), 0.012, "")
	_rail(k, [Vector3(WELL.x - 0.90 if south else X0 + 0.06, y + 0.07, ze + g * 0.06), Vector3(x1 - 0.02, y + 0.07, ze + g * 0.06)])


## one flight. It leaves from the south landing and climbs northward along the wall, or from the half landing southward along the well; its underside is a rampant arch
static func _flight(k: Kit, y0: float, north: bool) -> void:
	var g := -1.0 if north else 1.0
	var zf := ZS if north else ZN
	var x := FX if north else BX
	var sides: Array = [-1.0] if north else [-1.0, 1.0]
	var L := ZS - ZN
	var y_n := func(t: float) -> float: return y0 + RISE + t * (STEPS - 1) * RISE
	var y_s := func(t: float) -> float: return float(y_n.call(t)) - 0.40 - 0.80 * pow(2.0 * t - 1.0, 2.0)
	var xa := x.x + 0.11
	var xb := x.y if north else x.y - 0.11
	for j in STEPS - 1:
		var z0 := zf + g * RUN * j
		var z1 := z0 + g * RUN
		var y := y0 + RISE * (j + 1)
		k.bx("rd.tread", xa, y - 0.23, minf(z0 - g * 0.028, z1 + g * 0.01), xb, y, maxf(z0 - g * 0.028, z1 + g * 0.01), 0.016, "b")
	var under: Array = []
	var n := 20
	for i in n + 1:
		var t := float(i) / n
		under.append(PackedVector3Array([Vector3(x.x, y_s.call(t), zf + g * L * t), Vector3(x.y, y_s.call(t), zf + g * L * t)]))
	k.sheet("rd.under", under, false, g)
	for t: float in [0.0, 1.0]:      # (its two ends stand on the landings' faces, and go down farther than those do)
		var w := g * (1.0 - 2.0 * t)
		var zz := zf + g * L * t + w * 0.004
		var y := y0 + 4.5 * t - 0.03
		k.quad("rd.under", Vector3(x.x, y_s.call(t), zz), Vector3(x.y, y_s.call(t), zz), Vector3(x.y, y, zz), Vector3(x.x, y, zz), Vector3(0, 0, -w))
	for e: float in sides:
		var xo := x.x if e < 0.0 else x.y
		var xi := xo - e * 0.11
		var lo := PackedVector3Array()
		var hi := PackedVector3Array()
		var ho := PackedVector3Array()
		var hl := PackedVector3Array()
		for i in n + 1:
			var t := float(i) / n
			var zz := zf + g * L * t
			lo.append(Vector3(xo, y_s.call(t), zz))
			hi.append(Vector3(xo, float(y_n.call(t)) + 0.09, zz))
			ho.append(Vector3(xi, float(y_n.call(t)) + 0.09, zz))
			hl.append(Vector3(xi, float(y_n.call(t)) - 0.25, zz))
		k.sheet("rd.under", [lo, hi], false, -g * e)
		# (one red line goes up with it, a hand under the kerb)
		var l0 := PackedVector3Array()
		var l1 := PackedVector3Array()
		for hp: Vector3 in ho:
			l0.append(Vector3(xo + e * 0.003, hp.y - 0.175, hp.z))
			l1.append(Vector3(xo + e * 0.003, hp.y - 0.145, hp.z))
		k.sheet("rd.stair", [l0, l1], false, -g * e)
		k.sheet("rd.tread", [hi, ho], false, -g * e)
		k.sheet("rd.under", [hl, ho], false, g * e)
		# a stone at its foot and one at its head, where the rail begins
		for t: float in [0.0, 1.0]:
			var zz := zf + g * (L * t + (0.02 if t < 0.5 else -0.08))
			var y := y0 + (0.0 if t < 0.5 else 4.5 - RISE)
			k.bx("rd.tread", minf(xo, xi) - 0.012, y - 0.02, minf(zz - g * 0.13, zz + g * 0.13), maxf(xo, xi) + 0.012, y + 0.40, maxf(zz - g * 0.13, zz + g * 0.13), 0.014, "b")
		var line: Array = []
		for t: float in [0.0, 1.0]:
			line.append(Vector3((xo + xi) * 0.5, float(y_n.call(t)) + 0.09, zf + g * (L * t + (0.02 if t < 0.5 else -0.08))))
		_rail(k, line)
	# for the feet: a slope, and nothing under it
	var p := PackedVector3Array()
	for xx: float in [x.x, x.y + (0.2 if north else 0.0)]:
		for q: Array in [[-RUN * 0.5, y0], [-RUN * 0.5, y0 - 0.35], [L, y0 + 4.5], [L + 0.25, y0 + 4.5], [L + 0.25, y0 + 3.9], [L, y0 + 3.7]]:
			p.append(Vector3(xx, q[1], zf + g * float(q[0])))
	k.sol_hull(p)


## from the wall out over the well, on a quarter of an arch: x the wall's face, e the way it goes
static func _gallery(k: Kit, y: float, x: float, e: float) -> void:
	var z0 := 5.2
	var z1 := ZS
	var d := 1.70 if e > 0.0 else 1.65
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		rows.append(PackedVector3Array([Vector3(x + e * d * t, y - 0.24 - 1.25 * (1.0 - t) * (1.0 - t), z0), Vector3(x + e * d * t, y - 0.24 - 1.25 * (1.0 - t) * (1.0 - t), z1)]))
	k.sheet("rd.under", rows, false, -e)
	var side := PackedVector3Array([Vector3(x, y, z0)])
	for r: PackedVector3Array in rows:
		side.append(r[0])
	side.append(Vector3(x + e * d, y, z0))
	k.face("rd.under", side, Vector3(0, 0, -1))
	var a := minf(x, x + e * d)
	var b := maxf(x, x + e * d)
	k.quad("rd.under", Vector3(x + e * d, y - 0.24, z0), Vector3(x + e * d, y - 0.24, z1), Vector3(x + e * d, y, z1), Vector3(x + e * d, y, z0), Vector3(e, 0, 0))
	k.flat("rd.tread", PackedVector2Array([V(a, z0), V(b, z0), V(b, z1), V(a, z1)]), y)
	k.bx("rd.tread", minf(x + e * (d - 0.13), x + e * (d + 0.035)), y - 0.10, z0 - 0.035, maxf(x + e * (d - 0.13), x + e * (d + 0.035)), y + 0.075, z1 + 0.13, 0.012)
	k.bx("rd.tread", a, y - 0.10, z0 - 0.035, b, y + 0.075, z0 + 0.13, 0.012)
	k.sol_floor(PackedVector2Array([V(a - (0.8 if e > 0.0 else 0.0), z0), V(b + (0.0 if e > 0.0 else 0.8), z0), V(b + (0.0 if e > 0.0 else 0.8), z1 + 0.1), V(a - (0.8 if e > 0.0 else 0.0), z1 + 0.1)]), y, 0.22)
	_rail(k, [Vector3(x + e * 0.05, y + 0.07, z0 + 0.05), Vector3(x + e * (d - 0.05), y + 0.07, z0 + 0.05), Vector3(x + e * (d - 0.05), y + 0.07, z1 + 0.06)])


## iron posts, a rope to hold, and a thinner one at the knee
static func _rail(k: Kit, line: Array) -> void:
	if not k.has_part("rd_post"):
		var p := k.part("rd_post", 70.0)
		p.lathe("rs.iron", PackedVector2Array([V(0.030, 0.0), V(0.028, 0.012), V(0.013, 0.030), V(0.011, 0.80), V(0.011, 0.86), V(0.024, 0.875), V(0.026, 0.90), V(0.018, 0.925), V(0.0, 0.935)]), 8)
		k.part_calm["rd_post"] = true
	for j in line.size() - 1:
		var a: Vector3 = line[j]
		var b: Vector3 = line[j + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 1.15))
		for i in range(0 if j == 0 else 1, n + 1):
			k.put("rd_post", k.at(a.lerp(b, float(i) / n)))
		for q: Array in [[0.86, 0.018, 0.045], [0.45, 0.009, 0.030]]:
			var pts := PackedVector3Array()
			for i in n * 4 + 1:
				var t := float(i) / (n * 4)
				var f := fposmod(t * n, 1.0)
				pts.append(a.lerp(b, t) + Vector3(0, float(q[0]) - float(q[2]) * 4.0 * f * (1.0 - f), 0))
			k.tube("rs.rope", pts, q[1], 6)
		var s := (b - a).cross(Vector3.UP).normalized() * 0.03
		k.sol_hull(PackedVector3Array([a - s, a + s, b - s, b + s, a - s + Vector3(0, 0.95, 0), a + s + Vector3(0, 0.95, 0), b - s + Vector3(0, 0.95, 0), b + s + Vector3(0, 0.95, 0)]))


## the rope on the wall: as thick as it was where nobody needs it, and thin where everybody does
static func _ropes(k: Kit) -> void:
	for j in 4:
		var y0 := STOREY * j
		var pts := PackedVector3Array()
		var rr := PackedFloat32Array()
		var n := 48
		for i in n + 1:
			var t := float(i) / n
			var f := fposmod(t * 6.0, 1.0)
			var y := y0 + RISE + 4.32 * t + 0.92 - 0.16 * f * (1.0 - f)
			pts.append(Vector3(X1 - 0.075, y, ZS + 0.12 - (ZS - ZN + 0.24) * t))
			var worn: float = exp(-pow((t - 0.60) / 0.26, 2.0)) * [0.35, 1.0, 0.75, 0.5][j]
			rr.append(lerpf(0.0285, 0.0105, worn))
		k.tube("rs.rope", pts, rr, 8, true)
		for i in 7:
			var t := i / 6.0
			var p := Vector3(X1, y0 + RISE + 4.32 * t + 0.92, ZS + 0.12 - (ZS - ZN + 0.24) * t)
			k.tube("rs.iron", PackedVector3Array([p + Vector3(0.0, 0.03, 0), p + Vector3(-0.05, 0.035, 0), p + Vector3(-0.105, 0.01, 0), p + Vector3(-0.108, -0.03, 0), p + Vector3(-0.075, -0.042, 0), p + Vector3(-0.03, -0.035, 0), p + Vector3(0.0, -0.03, 0)]), 0.0065, 5)


## nine lamps, one at each turn, and beside each of them something that somebody has put there
static func _niches(k: Kit) -> void:
	for j in 9:
		var south := j % 2 == 0
		var y := 4.5 * j + 1.105
		var x := (X0 + 6.05 if j == 2 else X0 + 4.4) if south else X0 + 6.18
		k.push(Transform3D(Basis(Vector3.UP, PI if south else 0.0), Vector3(x, y, Z1 + 0.17 if south else Z0 - 0.17)))
		P.light_butter(k, Vector3(-0.17, 0.0, 0.02), 0.0, 1.0)
		k.push(k.at(Vector3(0.10, 0, 0.0)))
		_kept(k, j)
		k.pop()
		k.pop()


static func _kept(k: Kit, j: int) -> void:
	match j:
		0:      # a cart
			k.bx("rs.new", -0.075, 0.035, -0.035, 0.075, 0.075, 0.035, 0.004)
			k.bx("rs.new", -0.060, 0.045, -0.028, 0.068, 0.078, 0.028, 0.002, "b")
			for x: float in [-0.045, 0.045]:
				for e: float in [-1.0, 1.0]:
					k.lathe_z("rs.timb", Vector3(x, 0.026, e * 0.041), 0.026, 0.010, 14, true)
			k.tube("rs.maro", PackedVector3Array([Vector3(0.075, 0.05, 0), Vector3(0.12, 0.012, 0.02), Vector3(0.10, 0.004, 0.09), Vector3(0.02, 0.004, 0.11)]), 0.003, 4)
		1:      # stones from a river
			for q: Array in [[0.0, 0.030, 0.062, 0.48], [0.008, 0.078, 0.045, 0.44], [-0.004, 0.113, 0.031, 0.50]]:
				k.ball("m.gran" if float(q[2]) != 0.045 else "rs.white", Vector3(q[0], q[1], 0), q[2], 14, q[3])
		2:      # a bell that has cracked
			P.bell(k, 0.062, 0.115)
		3:      # letters, under a stone
			for i in 5:
				k.push(k.at(Vector3(0.0, 0.004 * i, 0.0), 0.22 * (rnd(i, 3.0) - 0.5)))
				k.bx("m.parch", -0.085, 0.0, -0.05, 0.085, 0.0034, 0.05, 0.0, "b")
				k.pop()
			k.ball("m.gran", Vector3(0.01, 0.042, 0.0), 0.036, 12, 0.62)
		4:      # three apricots
			k.lathe("rs.timb", PackedVector2Array([V(0.030, 0.0), V(0.034, 0.010), V(0.072, 0.036), V(0.078, 0.052), V(0.074, 0.052), V(0.066, 0.038), V(0.0, 0.020)]), 20)
			for i in 3:
				var a := i * TAU / 3.0 + 0.4
				k.ball("m.terra", Vector3(cos(a) * 0.026, 0.050, sin(a) * 0.026), 0.022, 10, 0.94)
		5:      # grass, dry
			k.lathe("rs.pot", PackedVector2Array([V(0.030, 0.0), V(0.046, 0.030), V(0.048, 0.065), V(0.022, 0.105), V(0.026, 0.125), V(0.022, 0.124), V(0.017, 0.105), V(0.0, 0.10)]), 16)
			for i in 15:
				var a := rnd(i, 1.0) * TAU
				var r := 0.03 + 0.09 * rnd(i, 2.0)
				var h := 0.30 + 0.16 * rnd(i, 3.0)
				k.tube("rs.reed", PackedVector3Array([Vector3(0, 0.10, 0), Vector3(cos(a) * r * 0.3, 0.10 + h * 0.5, sin(a) * r * 0.25), Vector3(cos(a) * r, 0.10 + h, sin(a) * r * 0.5)]), PackedFloat32Array([0.0016, 0.0013, 0.004]), 4)
		6:      # beads
			for i in 28:
				var a := TAU * i / 28.0
				k.ball("rs.maho", Vector3(cos(a) * 0.055 * (1.0 + 0.18 * sin(a * 3.0)), 0.008, sin(a) * 0.045), 0.0078, 7)
			k.tube("rs.saff", PackedVector3Array([Vector3(0.055, 0.008, 0.0), Vector3(0.085, 0.006, 0.02), Vector3(0.10, 0.004, 0.05)]), 0.005, 5)
		7:      # an hourglass. All of it has run down
			P.hourglass(k, 0.24, 0.045, {"frame": "rs.timb", "full": 0.0})
		8:      # and here a small board, with nothing on it
			k.push(Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.BACK, PI) * Basis(Vector3.RIGHT, PI * 0.5 + 0.16), Vector3(0.0, 0.10, -0.10)))
			_blank(k)
			k.pop()


const LIFT := {"x": 16.1, "z": 9.25, "foot": 9.62, "head": 36.55, "top": 41.62}


## a line without an end, over a wheel at the top and round one at the foot. On one side of it a basket, on the other a stone
static func _hoist(k: Kit, z: Variant) -> void:
	var x: float = LIFT.x
	var zz: float = LIFT.z
	var top: float = LIFT.top
	k.bx("rs.beamd", X0 - 0.1, top + 0.10, zz - 0.11, X1 + 0.1, top + 0.34, zz + 0.11, 0.012)
	for q: Array in [[top - 0.02, 0.16], [0.42, 0.16]]:
		k.push(k.at(Vector3(x, q[0], zz)))
		k.lathe_z("rs.timb", Vector3(0, 0, -0.022), 0.150, 0.044, 26, true)
		k.lathe_z("rs.brassd", Vector3(0, 0, -0.030), 0.030, 0.060, 12, true)
		k.pop()
	for e: float in [-0.036, 0.036]:
		k.bx("rs.iron", x - 0.022, top - 0.10, zz + e - 0.004, x + 0.022, top + 0.12, zz + e + 0.004, 0.0)
		k.bx("rs.iron", x - 0.022, 0.0, zz + e - 0.004, x + 0.022, 0.50, zz + e + 0.004, 0.0)
	k.bx("rs.step", x - 0.20, 0.0, zz - 0.15, x + 0.20, 0.09, zz + 0.15, 0.012, "b")
	k.sol_box(x - 0.20, 0.0, zz - 0.15, x + 0.20, 0.6, zz + 0.15)
	for e: float in [-1.0, 1.0]:
		k.tube("rs.rope", PackedVector3Array([Vector3(x + e * 0.150, 0.42, zz), Vector3(x + e * 0.150, 14.0, zz), Vector3(x + e * 0.150, 28.0, zz), Vector3(x + e * 0.150, top, zz)]), 0.0085, 6)
	# (on the first landing the side one pulls on goes through an eye, where a hand finds it)
	var ey := Vector3(x + 0.150, 10.70, zz)
	k.tube("rs.iron", PackedVector3Array([Vector3(ey.x, 9.02, 9.90), Vector3(ey.x, 10.40, 9.90), Vector3(ey.x, 10.62, 9.80), Vector3(ey.x, 10.69, 9.60), Vector3(ey.x, 10.70, zz + 0.030)]), 0.011, 7)
	var eye := PackedVector3Array()
	for i in 13:
		eye.append(ey + Vector3(sin(TAU * i / 12.0) * 0.032, 0.0, cos(TAU * i / 12.0) * 0.032))
	k.tube("rs.iron", eye, 0.0075, 6)
	# the basket: a pot, two bowls, a cloth
	var b := Kit.new()
	b.lathe("rs.reed", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.155, 0.05), V(0.170, 0.16), V(0.176, 0.17), V(0.168, 0.172), V(0.150, 0.06), V(0.120, 0.012), V(0.0, 0.010)]), 22)
	for i in 3:
		var y := 0.045 + 0.045 * i
		b.lathe("rs.beamd", PackedVector2Array([V(0.155 + 0.005 * i, y - 0.004), V(0.162 + 0.005 * i, y), V(0.155 + 0.005 * i, y + 0.004)]), 22)
	var hoop := PackedVector3Array()
	for i in 13:
		var a := PI * i / 12.0
		hoop.append(Vector3(0.170 * cos(a), 0.165 + 0.24 * sin(a), 0.0))
	b.tube("rs.reed", hoop, 0.008, 6)
	b.tube("rs.rope", PackedVector3Array([Vector3(0, 0.405, 0), Vector3(0.05, 0.47, 0), Vector3(0.15 - 0.0, 0.52, 0)]), 0.006, 5)
	b.lathe_at("rs.pot", V(-0.035, -0.01), PackedVector2Array([V(0.050, 0.015), V(0.074, 0.06), V(0.076, 0.11), V(0.052, 0.155), V(0.036, 0.165), V(0.0, 0.17)]), 18)
	for i in 2:
		b.lathe_at("rs.white", V(0.085, 0.045 - 0.10 * i), PackedVector2Array([V(0.020, 0.015), V(0.026, 0.03), V(0.046, 0.062), V(0.043, 0.062), V(0.0, 0.03)]), 14)
	var rows: Array = []
	for r in 9:
		var row := PackedVector3Array()
		for c in 9:
			var u := -1.0 + c / 4.0
			var v := -1.0 + r / 4.0
			var q := V(u * 0.125 - 0.035, v * 0.125 - 0.01)
			var d := maxf(absf(u), absf(v))
			row.append(Vector3(q.x, 0.183 - 0.085 * pow(d, 2.6) + 0.007 * sin(u * 7.0 + v * 4.0) * d, q.y))
		rows.append(row)
	b.sheet("rs.maro", rows, false, -1.0, true)
	var basket: Node3D = z.mover("Tea", b, k.at(Vector3(x - 0.150, LIFT.foot, zz)))
	var st := Kit.new()
	st.lathe("rs.hone", PackedVector2Array([V(0.0, -0.26), V(0.06, -0.25), V(0.095, -0.19), V(0.100, -0.10), V(0.080, -0.03), V(0.0, -0.01)]), 14)
	st.tube("rs.iron", PackedVector3Array([Vector3(0, -0.03, 0), Vector3(0, 0.05, 0), Vector3(0.0, 0.09, 0)]), 0.008, 5)
	var stone: Node3D = z.mover("Stone", st, k.at(Vector3(x + 0.150, LIFT.head - 5.4, zz)))
	var host: Node = z.host
	var go := {"t": -1.0}
	var span: float = LIFT.head - LIFT.foot
	z.tick(func(dt: float) -> void:
		var t: float = go["t"]
		if t < 0.0:
			return
		var was := floorf(t / 1.6)
		t += dt
		go["t"] = t
		# (thirty seconds up, twelve there, thirty down)
		var q := smoothstep(0.0, 30.0, t) if t < 42.0 else 1.0 - smoothstep(42.0, 72.0, t)
		var y: float = LIFT.foot + span * q
		var sway := 0.02 * sin(t * 1.7) * (1.0 if t < 30.0 or t > 42.0 else exp(-(t - 30.0) * 0.4))
		basket.position = Vector3(x - 0.150, y, zz)
		basket.basis = Basis(Vector3.BACK, sway)
		stone.position = Vector3(x + 0.150, LIFT.head - 5.4 - span * q, zz)
		if floorf(t / 1.6) != was and (t < 30.0 or t > 42.0):
			host.call("sound", "rope", z.transform * Vector3(x, minf(y, 14.0), zz), 0.18)
		if t > 72.0:
			go["t"] = -1.0
			basket.basis = Basis.IDENTITY
			host.call("sound", "wood", z.transform * basket.position, 0.2)
			host.call("deed", "tea_up", "Back again", "Cold, and full. On the cloth lies a slip with the hour on it, and after the hour two words: *up here*."))
	z.use(Vector3(x - 0.30, 10.3, 10.05), "Look into the basket", func() -> void:
		host.call("toast", "For the top", "A pot, two bowls, and a cloth over the pot. It goes up warm.\n\nIt comes down cold, and as a rule full. Then it goes up again.", 10.0),
		{"when": func() -> bool: return float(go["t"]) < 0.0, "sub": "It hangs in the well", "reach": 1.9, "toward": Vector3(x - 0.15, 9.78, zz), "wide": 0.35, "box": [x - 0.33, LIFT.foot, zz - 0.18, x + 0.03, LIFT.foot + 0.42, zz + 0.18], "id": "tea", "name": "A basket on a line"})
	z.use(Vector3(x - 0.10, 10.5, 10.05), "Send it up", func() -> void:
		go["t"] = 0.0
		host.call("sound", "rope", z.transform * Vector3(x, 10.0, zz), 0.4)
		host.call("toast", "It goes up", "One pulls down on the one side, and on the other it rises, a hand at a time, past three landings.", 7.0),
		{"when": func() -> bool: return float(go["t"]) < 0.0, "sub": "The line runs over a wheel at the very top", "reach": 1.9, "toward": Vector3(x + 0.15, 10.70, zz), "wide": 0.35, "box": [x + 0.10, 8.80, zz - 0.05, x + 0.20, 10.76, 9.96], "id": "tea_line", "name": "A line without an end"})


# ------------------------------------------------------------------ light
const AMBER := Color(1.0, 0.70, 0.40)
const PALE := Color(1.0, 0.86, 0.68)
const SKY := Color(0.74, 0.86, 1.0)


## a light no broader than a hand, however far it falls
static func _thin() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4885, 0.4940, 0.5060, 0.5115, 1.0])
	g.colors = PackedColorArray([Color.BLACK, Color.BLACK, Color.WHITE, Color.WHITE, Color.BLACK, Color.BLACK])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 1024
	t.height = 8
	t.fill_from = Vector2(0.0, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


static func _light(k: Kit, z: Variant) -> void:
	(z.host as Node).call("with_day", "p.sky", "up", 1.0, 0.02)
	# THE VESTIBULE: one lamp, over the way to the gate and lower than the boards it lights
	var ln := P.lantern(k, 2.9, 0.27, 0.62, "p.oil")
	k.part_calm[ln] = true
	k.put(ln, k.at(Vector3(0, TOPV - 0.30, 6.7)))
	z.omni(Vector3(0, 4.70, 6.7), AMBER, 9.5, 18.0, {"att": 1.0, "shadow": true, "cube": true, "size": 0.08, "spec": 0.5, "fog": 0.6, "name": "Lamp"})
	z.spot(Vector3(0.0, 3.3, -3.4), Vector3(0.0, 1.9, -0.2), AMBER, 3.6, 5.6, 54.0, {"att": 0.7, "shadow": true, "size": 0.05, "spec": 0.25, "fog": 0.0, "name": "Out"})
	z.omni(Vector3(-10.90, 0.99, 6.02), AMBER, 1.0, 4.4, {"att": 1.3, "spec": 0.3, "fog": 0.3, "name": "Desk"})
	# (noon, out of the Assembly's eye: it stands on this door, and what goes in between the leaves lies along the brass)
	z.sun("Noon", NOON, 0.55, 36.0, {"az": Vector2(-8, 8), "reach": 160.0, "soft": 0.012, "bounce": 0.5, "bias": 0.08})      # (`soft` is meant at the Assembly's eye: here, fifty metres on, an edge is two and a half times as wide, and what comes in between the leaves is a hand's breadth)
	# SEEN: a bare flame, and what is broken throws its shadow. (Its stand is drawn by itself, so that the bake leaves it out: a cell of the grid is a foot wide and
	# solid, and the lamp stood inside one. And its light is where the flame is widest, four centimetres over the rim of the cup: level with the rim the cup was the
	# nearest thing in the way of everything below, the engine made of that an edge some metres wide, and a little of it got out by the arch and lay in the
	# Vestibule's floor as a white patch, at the foot of a wall that let nothing through)
	var bare := Kit.new()
	_lampiron(bare, Vector3.ZERO, 1.06, Vector3.ZERO, false)
	z.mover("Bare", bare, k.at(Vector3(3.45, 0.0, 16.6)))
	k.sol_cyl(Vector3(3.45, 0.0, 16.6), 0.10, 1.31)
	z.omni(Vector3(3.45, 1.225, 16.6), Color(1.0, 0.80, 0.58), 2.8, 11.0, {"att": 1.05, "shadow": true, "cube": true, "size": 0.05, "spec": 0.5, "fog": 0.6, "name": "Seen"})
	# SAID: lamps before it, as before a picture
	for e: float in [-1.0, 1.0]:
		_lampiron(k, Vector3(e * 3.9, 0.0, 20.75), 0.80, Vector3(-e * 3.1, 0.0, 1.85))
		z.spot(Vector3(e * 3.9, 0.93, 20.75), Vector3(e * 0.8, 4.4, 22.6), Color(1.0, 0.74, 0.44), 7.0, 9.0, 46.0, {"att": 1.0, "shadow": true, "size": 0.05, "spec": 1.0, "fog": 0.5, "name": "Said%d" % int(e)})
	# (and an evening behind its wheel, which lies on the road before it)
	var wat := Vector3(0.0, 7.62, 22.52)
	var wto := Vector3(0.0, 0.0, 16.9)
	var wl: SpotLight3D = z.spot(wat, wto, Color(1.0, 0.66, 0.33), 13.0, 15.0, 41.0, {"att": 0.6, "edge": 0.35, "shadow": true, "size": 0.0, "spec": 0.12, "fog": 1.1, "name": "Evening"})
	wl.light_projector = _spokes(wat, wto, 41.0)
	z.omni(Vector3(0.0, 7.16, 21.80), Color(1.0, 0.72, 0.42), 1.1, 3.2, {"att": 1.0, "spec": 1.0, "fog": 0.0, "name": "Crown"})
	z.omni(Vector3(0.0, 7.44, 23.44), Color(1.0, 0.72, 0.42), 1.0, 3.4, {"att": 1.0, "spec": 0.5, "fog": 0.6, "name": "Behind"})
	# INFERRED: day, from one side
	z.lit(z.area(Vector3(0.0, 4.2, 31.6), Vector3(0, -0.15, -1), 0.5, 5.6, SKY, 2.4, 18.0, {"spec": 0.6, "fog": 0.8, "name": "Slit"}), "day", 0.05)
	# (what comes in by the slit: a line of day, as far as the place where one stands)
	var line: SpotLight3D = z.spot(Vector3(0.0, 7.15, 31.75), Vector3(0.0, 0.0, 24.4), Color(0.86, 0.93, 1.0), 6.0, 34.0, 41.0, {"att": 0.6, "edge": 0.2, "shadow": true, "size": 0.0, "spec": 0.06, "fog": 1.4, "name": "Line"})
	line.light_projector = _thin()
	z.lit(line, "day", 0.03)
	# THE STAIR
	for j in 5:
		z.lit(z.area(Vector3(X1 - 0.10, STOREY * j + 2.35, Z0 + 10.75), Vector3(-1, -0.32, -0.25), 0.9, 2.6, SKY, 4.4 if j == 0 else 3.2, 12.0, {"shadow": true, "spec": 0.3, "fog": 0.6, "name": "East%d" % j}), "day", 0.04)
	for j in 4:
		z.lit(z.area(Vector3(X0 + 2.6, STOREY * j + 6.85, Z0 + 0.10), Vector3(0, -0.35, 1), 0.9, 2.6, SKY, 4.4 if j == 0 else 3.6, 13.0, {"shadow": true, "spec": 0.3, "fog": 0.6, "name": "North%d" % j}), "day", 0.04)
	z.lit(z.area(Vector3(17.0, 43.1, Z0 + 0.2), Vector3(0, -0.6, 1), 1.4, 1.6, SKY, 5.0, 18.0, {"spec": 0.3, "fog": 0.6, "name": "Head"}), "day", 0.04)
	# (the two highest slots and the window over them look out over the Round: the sun comes in there)
	z.sun("Sun", Vector3(16.4, 34.6, 0.0), 10.8, 11.5, {"az": Vector2(-56, 56), "reach": 60.0, "soft": 0.08})
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(17.0, HEAD + 0.4, 6.4)), Vector3(10.0, 0.3, 16.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(X0 - 0.62, 25.0, 6.4)), Vector3(0.12, 42.0, 15.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(X1 + 0.85, 22.4, 6.4)), Vector3(0.12, 46.0, 15.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(0.0, TOPV + 0.5, 6.7)), Vector3(25.6, 0.2, 14.4)])
	# (and over the well one that nobody passes: from the foot of the stair it is a star)
	var lh := P.lantern(k, 3.3, 0.24, 0.56, "p.oil")
	k.part_calm[lh] = true
	k.put(lh, k.at(Vector3(WELL.x, 44.5, 6.4)))
	k.push(k.at(Vector3(WELL.x, 44.5, 6.4)))      # (it has a glass in its foot for that)
	k.lathe("p.oil", PackedVector2Array([V(0.012, -3.908), V(0.118, -3.908)]), 20)
	k.pop()
	z.omni(Vector3(WELL.x, 40.92, 6.4), AMBER, 5.0, 12.0, {"att": 1.1, "shadow": true, "size": 0.06, "spec": 0.4, "fog": 0.5, "name": "Lantern"})
	for j in 9:
		var south := j % 2 == 0
		var x := (X0 + 6.05 if j == 2 else X0 + 4.4) if south else X0 + 6.18
		z.omni(Vector3(x + (0.17 if south else -0.17), 4.5 * j + 1.42, Z1 - 0.12 if south else Z0 + 0.12), AMBER, 3.0, 8.5 if j == 0 else 7.2, {"att": 1.15, "spec": 0.3, "fog": 0.4, "name": "Turn%d" % j})
	z.bounce(Vector3(0, 4.3, 16.2), Vector3(25.0, 9.4, 33.0), {"energy": 1.0, "prop": 0.55, "without": ["rd.cord", "rd.wire", "rd.lead", "rd.tag", "m.rope", "m.iron", "m.brassl"]})
	z.bounce(Vector3(17.08, 21.4, 6.4), Vector3(8.44, 48.4, 13.6), {"energy": 1.0, "prop": 0.55, "more": true, "without": ["rs.rope", "rs.iron"]})
	z.probe(Vector3(0, 3.0, 6.7), Vector3(25.0, 9.0, 13.4))
	z.probe(Vector3(0, 3.0, 23.3), Vector3(25.0, 9.0, 18.0))
	z.probe(Vector3(17.0, 10.0, 6.4), Vector3(7.6, 22.0, 12.6))
	z.probe(Vector3(17.0, 32.0, 6.4), Vector3(7.6, 24.0, 12.6))


# ------------------------------------------------------------------ what there is to do
static func _do(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	# the one place
	z.lean(Vector3(0.0, 1.0, 7.35), EYE, Vector3(0.0, 2.6, 22.0), "Stand here", "Two hollows in the floor, as long as a foot", "From here", "One gate.

Half a step to either side there are three.", {"toward": Vector3(0.0, 0.1, EYE.z), "wide": 0.5, "id": "stand", "name": "Two hollows in the floor"})
	# down the well
	z.lean(Vector3(16.1, 37.4, 10.5), Vector3(16.1, 37.55, 9.72), Vector3(16.1, 0.0, 6.5), "Look down", "Over the rope", "Two hundred steps", "At the bottom there is a ring of pale stone. From here it is as large as a coin, held out.", {"toward": Vector3(16.1, 36.9, 9.9), "wide": 0.8, "id": "well", "name": "The well of the stair"})
	# one of one's own
	var me := Kit.new()
	_board(me)
	var mine: Node3D = z.mover("Mine", me, hung(1, FREE[0], FREE[1], 0.62))
	mine.visible = bool(host.call("has", "wrong_hung"))
	var nail := hung(1, FREE[0], FREE[1], 0.5)
	k.put("rd_nail", nail)
	z.use(nail.origin + Vector3(0.75, 0.05, 0.10), "Hang it up", func() -> void:
		mine.visible = true
		host.call("sound", "wood", z.transform * nail.origin, 0.3)
		host.call("deed", "wrong_hung", "It hangs", "It swings a little, and the ones beside it do too. In a week nobody will be able to say which of them it is."),
		{"when": func() -> bool: return bool(host.call("has", "wrong")) and not mine.visible, "sub": "A nail that is free", "reach": 1.9, "toward": nail.origin, "wide": 0.4, "id": "hang", "name": "A nail that is free"})


static func places() -> Array:
	return [
		{"id": "red.desk", "room": "red.hall", "name": "Copying out what has fallen", "acts": ["RITE", "WORK"], "work": "copy", "pose": "sit", "h": 0.45, "at": [[-10.22, 0.0, 6.55, 270.0]]},
		{"id": "red.door", "room": "red.hall", "name": "The stool beside the door", "acts": ["GUARD", "WATCH"], "pose": "sit", "h": 0.45, "at": [[5.95, 0.0, 1.55, 200.0]]},
		{"id": "red.benches", "room": "red.lost", "name": "The benches along the vault", "acts": ["WATCH"], "pose": "sit", "h": 0.45, "at": [[-10.62, 0.0, 18.6, 90.0], [-10.62, 0.0, 23.6, 90.0], [-10.62, 0.0, 27.4, 90.0], [10.62, 0.0, 18.2, 270.0], [10.62, 0.0, 23.2, 270.0], [10.62, 0.0, 27.6, 270.0]]},
	]


static func stores() -> Array:
	return []


## what the three testimonies lie on: a stone from the ash that was squared for something else
static func _three(k: Kit) -> void:
	k.push(k.at(Vector3(8.35, 0.0, 20.2), -PI * 0.5))
	_lump(k, "rd.gran", -0.30, -0.22, 0.30, 0.22, 0.0, 0.79, 77.0, {"cut": 0.05, "lean": 0.02})
	k.bx("m.maho", -0.29, 0.79, -0.20, 0.29, 0.815, 0.20, 0.006, "b")
	k.put(P.open_book(k), k.at(Vector3(0.0, 0.815, 0.0)))
	k.sol_box(-0.28, 0.0, -0.21, 0.28, 0.82, 0.21)
	k.pop()


## a cloak on a peg: it hangs from one point, in folds that open as they go down
static func _cloak(k: Kit, p: Vector3, key: String, l: float, seed_: float) -> void:
	var rows: Array = []
	for r in 10:
		var t := r / 9.0
		var row := PackedVector3Array()
		var w := lerpf(0.035, 0.205, pow(t, 0.42))
		for c in 21:
			var u := -1.0 + c / 10.0
			var f := sin(u * 9.0 + seed_ * 1.7) * 0.6 + sin(u * 17.0 + seed_ * 2.9 + t) * 0.4
			row.append(p + Vector3(u * w + 0.012 * sin(t * 3.0 + seed_), -l * t * (1.0 - 0.10 * u * u * t) + 0.02 * (1.0 - t), (0.030 + 0.050 * t) * f * smoothstep(0.0, 0.25, t) - 0.055 * t + 0.03 * (1.0 - u * u) * (0.3 + t)))
		rows.append(row)
	k.sheet(key, rows, false, -1.0, true)
