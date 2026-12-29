extends RefCounted
## THE STACKS (PLAN.md section 3): two floors of what other people said about it, one under the other, round the shaft the sand falls down.
##   THE PEOPLES is a wheel, and its hub is a lantern: fourteen windows of alabaster, five metres high, and the day behind them that has come down the shaft. In each of them, wherever
##   one stands, there is the shadow of the sand. Sixteen cases are the spokes, and every one has its sign. Over them lies a floor of slats, so that whoever walks up there is heard, and
##   seen in strips; and over that all of the vault is one map of who lives where, and seven people have corrected it.
##   THE ANCIENTS is the same ring and nothing like it. The shaft is a drum of fortress stone with fourteen slits in it, a hand wide. The cases are the Ancients' own, grey, without a
##   joint anywhere, and they fill the north. The south is left to one table that goes half round: the day it ended, two centimetres to the minute, twenty-eight metres and eighty.
##   No flame comes in here. Between the cases it is dark until somebody walks in: then a lamp comes on, and goes out behind them when they have gone (_wake).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")
const Cat := preload("res://longsong/ls_z_catalogue.gd")

const HUB := 5.3                       # the shaft's wall as the books see it, and the middle of its doors
const MID := 4.8
const WALL := 16.0                     # the wall round it all, and the middle of the door from the Catalogue's steps
const JOINT := 17.03
const AZ_IN := 202.8
const EACH := 22.5                     # from spoke to spoke. A bay's middle is at a multiple of it, a spoke half way between
const C0 := 7.5                        # a case: from here to here, half so thick, so high
const C1 := 14.3
const HT := 0.36
const CASE := 3.72
const SHORT := 11.2                    # ... and as far as the two go that stand by the door
const G := 3.9                         # the floor of slats: its height, its edge over the hub's walk, and where the stairs come up
const G0 := 8.7
const G1 := 14.4
const UPPER := 2.35
const SPRING := 6.0                    # the ring of the vault
const CROWN := 8.0
const RM := 10.65
const HW := 5.35
const CELL := Vector2(0.50, 0.34)      # a shelf's share, as the shader has it
const CLIMB := [45.0, 135.0, 225.0, 315.0]
const DESKS := [22.5, 67.5, 112.5, 247.5, 292.5, 337.5]
const DOWN := -9.0                     # the second floor
const LONG := [22.5, 67.5, 292.5, 337.5]      # ... its desks among the cases, and those under the gallery
const UNDER := [112.5, 135.0, 225.0, 247.5]
const GS := 12.7                       # its gallery's edge, in the south
const DAY0 := 94.05                    # the table: from here to here, a metre less a hand deep, a minute to two centimetres on its middle line
const DAY1 := 265.95
const DAY_R := 9.6
const DAY_D := 0.45
const DAY_H := 0.92


# ------------------------------------------------------------------ what is said about it
const NOTES := [
	{"kind": "look", "id": "map", "name": "The vault", "say": "Look at the vault", "sub": "A map, in seven hands", "p": Vector3(-2.487, 1.6, -6.005), "reach": 2.4, "toward": Vector3(-4.056, 7.9, -9.793), "view": 16.0,
		"title": "Who lives where", "text": "Seven people have drawn the borders, each over the one before. Nobody has rubbed anything out.\n\nThe red ones are the newest. In two places the plaster is still damp."},
	{"kind": "look", "id": "cords", "name": "Knotted cords", "say": "Look at the cords", "sub": "It has been read", "p": Vector3(10.0, 1.5, -0.25), "reach": 2.2, "toward": Vector3(9.898, 1.75, -1.5), "box": [9.10, 0.98, -1.73, 10.70, 2.46, -1.27],
		"title": "A letter", "text": "A hundred and forty cords on one staff. The knots are numbers, and the red is a road.\n\nOne cord near the end has no knot in it, and is worn thin."},
	{"kind": "look", "id": "sticks", "name": "A lattice of sticks", "say": "Look at the sticks", "sub": "With shells tied to it", "p": Vector3(9.9, 1.5, 0.25), "reach": 2.2, "toward": Vector3(9.798, 1.85, 1.49), "box": [9.16, 1.31, 1.31, 10.44, 2.39, 1.67],
		"title": "A chart", "text": "The shells are islands. The sticks are what the sea does on their account.\n\nThe pilot who left it said one does not take it along. One learns it lying in the water."},
	{"kind": "look", "id": "one", "name": "The case of the somebody", "say": "Look at the sign", "sub": "The fourth", "p": Vector3(6.375, 1.6, -1.268), "reach": 2.2, "toward": Vector3(7.356, 2.42, -1.463), "box": [7.18, 2.16, -1.73, 7.48, 2.68, -1.18],
		"title": "Peoples of one", "text": "Whoever is the last of a people has a shelf in here. There are eleven shelves.\n\nThree of the eleven write every winter. One asks for more room."},
	{"kind": "look", "id": "reels", "name": "Red cord", "say": "Look at the reels", "sub": "Forty pegs", "p": Vector3(-3.926, 1.7, 14.062), "reach": 2.2, "toward": Vector3(-4.276, 1.85, 15.314), "box": [-5.12, 1.13, 15.01, -3.45, 2.67, 15.66],
		"title": "What goes out with a book", "text": "Thirty-six reels on forty pegs. When a book goes out, a cord goes with it, and its other end stays here.\n\nOf the four that are out, one goes up the stairs. One has gone out of the door, under it, and is quite tight."},
	{"kind": "look", "id": "day", "name": "The long table", "say": "Look at the table", "sub": "Two centimetres to a minute", "p": Vector3(7.24, -7.4, 3.85), "reach": 2.4, "toward": Vector3(8.3, -8.05, 4.413), "wide": 2.5, "view": 14.0,
		"title": "The day it ended", "text": "Everything that is known of that day lies here at its minute. The table is twenty-eight metres and eighty long.\n\nThere are nineteen things on it."},
	{"kind": "look", "id": "clocks", "name": "A clock that has stopped", "say": "Look at the clock", "sub": "One of nine", "p": Vector3(-2.374, -7.4, 7.849), "reach": 2.2, "toward": Vector3(-2.78, -8.02, 9.189), "box": [-2.91, -8.09, 9.09, -2.67, -7.90, 9.33],
		"title": "Stopped", "text": "Nine clocks from nine places, each laid at the hour where it stopped. No two of them are within an hour of each other.\n\nAll nine may have been right."},
	{"kind": "look", "id": "candle", "name": "An end of candle", "say": "Look at the candle", "sub": "The last thing on the table", "p": Vector3(-8.167, -7.4, 0.732), "reach": 2.2, "toward": Vector3(-9.412, -8.02, 0.844), "box": [-9.54, -8.10, 0.75, -9.34, -7.96, 0.95],
		"title": "The last thing", "text": "It has not burned down. Somebody blew it out, nine minutes before the end of the day.\n\nBefore it come six metres with nothing on them."},
	{"kind": "look", "id": "nowhere", "name": "A door", "say": "Look at the door", "sub": "It stands by itself", "p": Vector3(-5.311, -7.4, 11.384), "reach": 2.2, "toward": Vector3(-5.77, -7.6, 12.493), "box": [-6.48, -8.93, 12.08, -5.06, -6.53, 12.91],
		"title": "A door", "text": "It opens, it shuts, and it has never stuck. On the other side of it is this side.\n\nThe step is worn. Somebody oils the hinges."},
	{"kind": "look", "id": "hull", "name": "A piece of a hull", "say": "Look at the hull", "sub": "Three metres of it", "p": Vector3(-0.35, -7.4, 12.2), "reach": 2.6, "toward": Vector3(-0.35, -7.75, 14.2), "wide": 2.0, "box": [-1.95, -8.90, 13.55, 1.25, -7.00, 14.75],
		"title": "Half a name", "text": "The lower half of a name, in letters that were as high as a child. Whoever painted it did not hurry.\n\nFor the upper half there are twenty-three proposals. They are in a drawer upstairs, and so is a pot of the paint."},
	# the ten of the Peoples, where they were last put down
	{"kind": "read", "id": "heirs", "name": "A thick report", "say": "Read about the True Heirs", "sub": "The True Heirs: whether to deal with them", "p": Vector3(-2.849, 1.35, 13.708), "reach": 2.0, "toward": Vector3(-2.876, 1.03, 13.845), "box": [-3.14, 0.96, 13.63, -2.62, 1.06, 14.06], "book": "sta.heirs",
		"title": "The True Heirs: whether to deal with them", "text": "The question is on the first leaf. After that there is one answer to a leaf, in the hand of whoever had to give it that year. Yes. Yes. Not in writing. No. Yes, and count the spoons."},
	{"kind": "read", "id": "seers", "name": "A book somebody went off with", "say": "Read about the Seers", "sub": "What the Seers were asked", "p": Vector3(8.97, 5.05, 3.824), "reach": 2.0, "toward": Vector3(8.849, 4.68, 3.774), "box": [8.60, 4.63, 3.50, 9.09, 4.73, 4.05], "book": "sta.seers",
		"title": "What the Seers were asked", "text": "On the left what was asked, on the right what was said, and in the margin what then happened. The margin is broad, and mostly empty. People are busy."},
	{"kind": "read", "id": "izani", "name": "A traveller's notes", "say": "Read about the Izani", "sub": "The Izani, by somebody passing through", "p": Vector3(4.296, 1.15, -11.155), "reach": 2.0, "toward": Vector3(4.37, 0.79, -11.125), "box": [4.12, 0.74, -11.40, 4.61, 0.83, -10.85], "book": "sta.izani",
		"title": "The Izani, by somebody passing through", "text": "The first page says how one greets them. The last says how one leaves. Between the two are forty years, and a pressed thorn."},
	{"kind": "read", "id": "kimr", "name": "A book of plans", "say": "Read about the Kimr", "sub": "The Kimr: houses, and what they are built of", "p": Vector3(10.926, 1.15, -4.85), "reach": 2.0, "toward": Vector3(10.956, 0.79, -4.776), "box": [10.68, 0.74, -5.02, 11.23, 0.83, -4.53], "book": "sta.kimr",
		"title": "The Kimr: houses, and what they are built of", "text": "Forty houses, each drawn by a child who lived in it, and corrected by an aunt."},
	{"kind": "read", "id": "geomancers", "name": "Measured drawings", "say": "Read about the Geomancers", "sub": "The Geomancers of Locus: an account", "p": Vector3(11.155, 1.15, 4.296), "reach": 2.0, "toward": Vector3(11.125, 0.79, 4.37), "box": [10.85, 0.74, 4.12, 11.40, 0.83, 4.61], "book": "sta.geomancers",
		"title": "The Geomancers of Locus: an account", "text": "Everything in here was measured twice. Where the writer could not find out what a thing was for, it says so, and how heavy it was."},
	{"kind": "read", "id": "lizardmen", "name": "A watch book", "say": "Read about the Lizardmen", "sub": "The watch on the Vale", "p": Vector3(-10.926, 1.15, 4.85), "reach": 2.0, "toward": Vector3(-10.956, 0.79, 4.776), "box": [-11.23, 0.74, 4.53, -10.68, 0.83, 5.02], "book": "sta.lizardmen",
		"title": "The watch on the Vale", "text": "A line for every night. Most nights the line is *nothing*. One can see the handwriting improve."},
	{"kind": "read", "id": "republic", "name": "A bundle of forms", "say": "Read about the Iron Republic", "sub": "The Iron Republic, in its own words", "p": Vector3(-11.155, 1.15, -4.296), "reach": 2.0, "toward": Vector3(-11.125, 0.79, -4.37), "box": [-11.40, 0.74, -4.61, -10.85, 0.83, -4.12], "book": "sta.republic",
		"title": "The Iron Republic, in its own words", "text": "Every form there is, in order, each of them filled in correctly. Whoever did it was sent a medal, and the form on which to receive one."},
	{"kind": "read", "id": "riders", "name": "A stud book", "say": "Read about the Beast Riders", "sub": "The Beast Riders: mounts, by name", "p": Vector3(-4.85, 1.15, -10.926), "reach": 2.0, "toward": Vector3(-4.776, 0.79, -10.956), "box": [-5.02, 0.74, -11.23, -4.53, 0.83, -10.68], "book": "sta.riders",
		"title": "The Beast Riders: mounts, by name", "text": "Two thousand names, and beside each what that one would not put up with. The riders are mentioned where the mount minded them."},
	{"kind": "read", "id": "kuran", "name": "A thin book on a stand", "say": "Read about the Utari-Kuran", "sub": "The Utari-Kuran: what is sung", "p": Vector3(8.95, 1.4, -0.0), "reach": 2.0, "toward": Vector3(9.1, 1.06, -0.0), "box": [8.93, 0.97, -0.23, 9.27, 1.13, 0.23], "book": "sta.kuran",
		"title": "The Utari-Kuran: what is sung", "text": "They do not write. This was written down by somebody who had promised not to while it was being sung, and who went home rather fast."},
	{"kind": "read", "id": "snouts", "name": "Eleven printed pages", "say": "Read about the Two-Snouts", "sub": "On the Two-Snouts: an abstract", "p": Vector3(-5.8, 0.95, 0.0), "reach": 2.0, "toward": Vector3(-5.55, 0.47, 0.0), "box": [-5.71, 0.44, -0.20, -5.39, 0.51, 0.20], "book": "sta.snouts",
		"title": "On the Two-Snouts: an abstract", "text": "Printed, for a degree. Another hand has written *no* in the margin, four times, and once *who told you this*."},
	# and the eight of the Ancients
	{"kind": "read", "id": "fall", "name": "The state of the question", "say": "Read why, and when", "sub": "It lies at the end of the table", "p": Vector3(-9.121, -7.7, 1.201), "reach": 2.0, "toward": Vector3(-9.339, -8.04, 1.23), "box": [-9.54, -8.10, 0.98, -9.14, -8.00, 1.48], "book": "sta.fall",
		"title": "Why, and when: the state of the question", "text": "Sixty-one proposals. Each has a page for what speaks in its favour and a page for the rest. The second page is always full. The last leaf is headed *none of these*, and is worn."},
	{"kind": "read", "id": "record", "name": "One leaf on a stand", "say": "Read today's leaf", "sub": "The Record at Qiblai, as copied there", "p": Vector3(0.0, -7.6, -6.75), "reach": 2.0, "toward": Vector3(0.0, -7.94, -6.9), "box": [-0.23, -8.03, -7.07, 0.23, -7.87, -6.73], "book": "sta.record",
		"title": "The Record at Qiblai", "text": "A leaf a day is copied out at Qiblai, and a leaf a day comes here. This is today's. It says that the copying went well."},
	{"kind": "read", "id": "longcount", "name": "A book of columns", "say": "Read the long count", "sub": "How many days it has been", "p": Vector3(4.296, -7.85, -11.155), "reach": 2.0, "toward": Vector3(4.37, -8.21, -11.125), "box": [4.12, -8.25, -11.40, 4.61, -8.18, -10.85], "book": "sta.longcount",
		"title": "The long count", "text": "How many days it has been, by three ways of counting. At the foot of every page is how far they are apart. It is four days, and it has been four days for as long as the pages have had feet."},
	{"kind": "read", "id": "valley", "name": "Two lists", "say": "Read about the Valley", "sub": "The Ancients' Valley: what was brought out", "p": Vector3(-3.747, -7.6, 12.573), "reach": 2.0, "toward": Vector3(-3.804, -7.94, 12.712), "box": [-4.08, -8.03, 12.47, -3.53, -7.87, 12.96], "book": "sta.valley",
		"title": "The Ancients' Valley: what was brought out", "text": "What was brought out of it, by weight, and who went in, by name. The second list has nine names on it."},
	{"kind": "read", "id": "kyrene", "name": "A walker's measurements", "say": "Read about the Long Wreck", "sub": "The long wreck, on foot", "p": Vector3(-1.72, -7.6, 12.95), "reach": 2.0, "toward": Vector3(-1.72, -7.94, 13.1), "box": [-1.95, -8.03, 12.93, -1.49, -7.87, 13.27], "book": "sta.kyrene",
		"title": "The long wreck, on foot", "text": "Measured by walking. The writer had short legs, and gives their length at the front, so that it can be allowed for."},
	{"kind": "read", "id": "arcologies", "name": "Nine doors", "say": "Read about the arcologies", "sub": "Nine arcologies, visited", "p": Vector3(3.774, -7.7, 12.562), "reach": 2.0, "toward": Vector3(3.916, -8.1, 12.904), "box": [3.64, -8.16, 12.66, 4.19, -8.05, 13.15], "book": "sta.arcologies",
		"title": "Nine arcologies, visited", "text": "Nine doors, drawn from outside. Under seven of them it says who opened, and under one that it stood open. The ninth drawing has been left as it is."},
	{"kind": "read", "id": "megaliths", "name": "Drawings of stones", "say": "Read about the megaliths", "sub": "The standing stones: where, and which way", "p": Vector3(10.926, -7.85, -4.85), "reach": 2.0, "toward": Vector3(10.956, -8.21, -4.776), "box": [10.68, -8.25, -5.02, 11.23, -8.18, -4.53], "book": "sta.megaliths",
		"title": "The standing stones: where, and which way", "text": "Every stone was drawn from its north side, but for one that was drawn from a tree. There is a note about the dog."},
	{"kind": "read", "id": "frost", "name": "Drawings of the night", "say": "Read about Frost", "sub": "Frost, and the new Wanderer", "p": Vector3(-4.85, -7.85, -10.926), "reach": 2.0, "toward": Vector3(-4.776, -8.21, -10.956), "box": [-5.02, -8.25, -11.23, -4.53, -8.18, -10.68], "book": "sta.frost",
		"title": "Frost, and the new Wanderer", "text": "The moon, night after night. From the ninetieth leaf on there is a second light beside it in the drawings. Nothing is said about that until the ninety-fourth."},
]

## what lies about, and goes along with whoever wants it
const LIES := [
	["quire", 4.693, 0.760, -10.677, 1.2, "Unwritten, but for one word", 1],
	["pen", 10.139, 0.760, -3.875, 0.5, "Cut by somebody left-handed", 1],
	["slip", -10.837, 0.760, -4.673, 2.1, "A list of three books, the second underlined", 1],
	["card", -4.299, 0.760, -10.927, 0.9, "It has been used to mark a place", 1],
	["ink", -5.299, -8.240, -11.930, 0.2, "Black, from the lamps upstairs", 1],
	["slip", 12.171, -8.240, -4.717, -0.7, "It says *no*", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "sta.marks", "p": Vector3(-4.997, 0.0, 14.514), "yaw": 161.0, "w": 0.9, "d": 0.46, "h": 0.50, "name": "Between the pages", "sub": "What has been taken out of them", "says": "A pressed fern, a ticket, a strand of hair, a bill for eggs. Each has the shelf it came from written on it, and nobody has asked for one back.",
		"in": [{"name": "In the coffer", "sub": "What marked a place", "with": [["slip", 2], ["card", 1], ["glasslet", 1], ["bookling", 1]]}]},
	{"is": "press", "id": "sta.parts", "p": Vector3(-14.246, -9.0, -5.901), "yaw": 67.5, "w": 1.2, "d": 0.44, "h": 1.7, "name": "Small things without a use", "sub": "The Ancients', sorted by weight", "says": "One hundred and six of them. For four there are opinions.",
		"in": [{"name": "On the shelves", "sub": "By weight, there being nothing else to go by", "with": [["valve", 1], ["gear", 1], ["lens", 1], ["vial", 1], ["chip", 1]]}]},
]

const HINTS := {
	"Pull the cord": {"kind": "use", "id": "cord", "name": "A red cord", "sub": "It goes off along the floor"},
	"Take a lamp": {"kind": "use", "id": "lamp", "name": "Lamps on hooks", "sub": "Green glass, and no flame"},
	"Hang up the lamp": {"kind": "use", "id": "lamp.back", "name": "An empty hook", "sub": "The glass is still warm"},
}

static var lamps: Array = []           # [where the light is, kind, what it gives, how far]: all that come on for whoever walks by (_wake)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.lime", "m.sta_lime", {"tint": Vector3(1.34, 1.18, 0.92), "macro_k": 0.45})
	LsMats.variant(m, "m.timb", "m.sta_oak", {"tint": Vector3(1.16, 0.80, 0.48), "sat": 0.9, "nscale": 0.18, "rough_mul": 0.45, "rough_add": 0.30})
	LsMats.variant(m, "m.timb", "m.sta_dark", {"tint": Vector3(0.60, 0.40, 0.25), "nscale": 0.2, "rough_mul": 0.45, "rough_add": 0.34})
	LsMats.variant(m, "m.timb", "f.sta_board", {"tint": Vector3(0.98, 0.70, 0.44), "nscale": 0.2, "rough_mul": 0.45, "rough_add": 0.12})
	LsMats.variant(m, "m.brick", "m.sta_rib", {"tint": Vector3(0.86, 0.58, 0.42), "nscale": 0.8})
	LsMats.variant(m, "m.brick", "m.sta_soot", {"tint": Vector3(0.40, 0.35, 0.32), "sat": 0.6, "nscale": 0.8})
	m.call("add", "m.sta_grey", {"lib": "metal.steel.brushed", "tile": 1.7, "tint": "cdd6d6", "gain": 0.80, "sat": 0.4, "metal": 0.35, "nscale": 0.5, "rough_mul": 0.7, "rough_add": 0.20, "macro_k": 0.15})
	m.call("add", "m.sta_pale", {"lib": "metal.ancient.white.macro", "tile": 2.2, "tint": "e6e8e2", "gain": 0.75, "sat": 0.4, "metal": 0.15, "nscale": 0.8, "rough_add": 0.10})
	for q: Array in [["m.sta_books", 0, Color(0.20, 0.115, 0.07)], ["m.sta_anc", 1, Color(0.15, 0.15, 0.14)]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_stacks_shelf.gdshader")
		s.set_shader_parameter("nrm", m.call("tex", "cloth.wool.fulled", "normal"))
		s.set_shader_parameter("kind", q[1])
		s.set_shader_parameter("cell", CELL)
		m.call("add", q[0], {"mat": s, "gi": q[2]})
	var map := ShaderMaterial.new()
	map.shader = load("res://longsong/shaders/ls_stacks_map.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		map.set_shader_parameter(q[0], m.call("tex", "plaster.white_stucco_02", q[1]))
	m.call("add", "m.sta_map", {"mat": map, "gi": Color(0.46, 0.38, 0.25)})
	for q: Array in [["p.sta_alab", 0.61, 5.5, 0.42], ["p.sta_slit", 0.12, 6.0, 0.16]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_stacks_alab.gdshader")
		s.set_shader_parameter("alb", m.call("tex", "stone.alabaster", "albedo"))
		s.set_shader_parameter("hw", q[1])
		s.set_shader_parameter("top", q[2])
		s.set_shader_parameter("sand", q[3])
		m.call("add", q[0], {"mat": s, "cast": false, "lit": 1.0, "gi": Color(0.62, 0.54, 0.42)})
	var bl := ShaderMaterial.new()
	bl.shader = load("res://longsong/shaders/ls_stacks_blade.gdshader")
	m.call("add", "sh.sta_blade", {"mat": bl, "cast": false, "gi": Color(0, 0, 0)})
	var gl := ShaderMaterial.new()
	gl.shader = load("res://longsong/shaders/ls_stacks_lamp.gdshader")
	m.call("add", "g.sta_lamp", {"mat": gl, "cast": false, "gi": Color(0.05, 0.14, 0.08)})
	var day := ShaderMaterial.new()
	day.shader = load("res://longsong/shaders/ls_stacks_day.gdshader")
	day.set_shader_parameter("alb", m.call("tex", "stone.basalt.polished", "albedo"))
	day.set_shader_parameter("rgh", m.call("tex", "stone.basalt.polished", "roughness"))
	day.set_shader_parameter("deep", 2.0 * DAY_D)
	m.call("add", "m.sta_day", {"mat": day, "gi": Color(0.05, 0.05, 0.055)})


static func places() -> Array:
	var up: Array = []
	for a: float in DESKS:
		for x: float in [-0.80, 0.80]:
			for r: float in [11.20, 12.70]:
				up.append(_seat(a, x, r, 0.0, a - signf(x) * 90.0))
	var low: Array = []
	for a: float in LONG:
		for x: float in [-0.80, 0.80]:
			for r: float in [11.20, 12.70]:
				low.append(_seat(a, x, r, DOWN, a - signf(x) * 90.0))
	for a: float in UNDER:
		for x: float in [-0.52, 0.52]:
			low.append(_seat(a, x, 13.62, DOWN, a))
	return [
		{"id": "sta.study1", "room": "sta.one", "name": "The desks among the Peoples", "acts": ["STUDY"], "pose": "sit", "h": 0.47, "at": up},
		{"id": "sta.clerk1", "room": "sta.one", "name": "Where books are given out", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.47, "at": [_seat(213.75, -0.55, 12.05, 0.0, 123.75), _seat(213.75, 0.62, 13.10, 0.0, 303.75)]},
		{"id": "sta.keep1", "room": "sta.one", "name": "By the lamps", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [_seat(191.25, 0.30, 14.95, 0.0, 11.25)]},
		{"id": "sta.study2", "room": "sta.two", "name": "The desks among the Ancients", "acts": ["STUDY"], "pose": "sit", "h": 0.45, "at": low},
		{"id": "sta.clerk2", "room": "sta.two", "name": "At the table of the day", "acts": ["WORK"], "work": "clerk", "pose": "stand", "at": [_seat(207.0, 0.0, 8.55, DOWN, 207.0), _seat(127.0, 0.0, 8.55, DOWN, 127.0)]},
		{"id": "sta.keep2", "room": "sta.two", "name": "By the way out", "acts": ["KEEP"], "pose": "sit", "h": 0.45, "at": [_seat(202.0, 0.0, 6.35, DOWN, 202.0)]},
	]


## a place in a bay: x across it, r out along it, whom it faces
static func _seat(az: float, x: float, r: float, y: float, to: float) -> Array:
	var p := S.turn(az, y) * Vector3(x, 0, -r)
	return [snappedf(p.x, 0.001), y, snappedf(p.z, 0.001), fposmod(to, 360.0)]


# ------------------------------------------------------------------ the whole
static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	lamps = []
	z.set_meta("start", [S.pol(15.1, 202.6, 0.1), -22.6])
	_parts(k)
	# THE PEOPLES
	_floor_one(k)
	_lantern(k)
	_sky(k, "m.sta_map", "m.sta_rib")
	_cases_one(k, m)
	_tier(k, 0.0, CLIMB + [202.5], 180.0)
	_wall(k, z)
	_desks_one(k)
	_vestibule(k, z)
	_not_books(k)
	_cord(k, z)
	_lamps(k, 0.0, [0.0, 45.0, 90.0, 135.0, 157.5, 180.0, 202.5, 225.0, 270.0, 315.0], CLIMB + [202.5], 180.0)
	# THE ANCIENTS, nine metres further down
	k.push(k.at(Vector3(0, DOWN, 0)))
	_floor_two(k)
	_drum(k)
	_sky(k, "m.sta_soot", "m.sta_grey")
	_cases_two(k)
	_tier(k, DOWN, [45.0, 315.0], 78.75)
	_wall_two(k)
	_desks_two(k)
	_the_day(k)
	_hull(k)
	_nowhere(k, z)
	_things_two(k)
	_blades(k)
	_lamps(k, DOWN, [0.0, 45.0, 90.0, 157.5, 180.0, 202.5, 270.0, 315.0], [45.0, 315.0], 78.75)
	k.pop()
	_light(k, z)
	_wake(z)


## a piece that comes sixteen times or more is drawn where it stands, straight out to the north of the shaft, but it is hung up by a nail in the ring: what is
## measured from the shaft's middle is eleven metres from anything
static func _piece(k: Kit, name: String) -> Kit:
	var p := k.part(name, 0.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, RP)))
	return p


static func _stand(k: Kit, name: String, az: float, y := 0.0) -> void:
	k.put(name, S.turn(az, y) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -RP)))

const RP := 11.0


## a board whose grain runs the way the board does (along x or z; sn_kit's own box has it upright)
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


## the pieces themselves
static func _parts(k: Kit) -> void:
	_case(_piece(k, "sta_case"), 7.5, 12, 3, 10, 0.20, "m.sta_oak", "m.sta_books")
	_case(_piece(k, "sta_short"), 7.5, 6, 3, 10, 0.20, "m.sta_oak", "m.sta_books")
	_case(_piece(k, "sta_upper"), 8.95, 9, 3, 6, 0.12, "m.sta_oak", "m.sta_books")
	_shelved(_piece(k, "sta_wall"), 10, 0.20, "m.sta_oak", "m.sta_books")
	_shelved(_piece(k, "sta_wall_up"), 5, 0.14, "m.sta_oak", "m.sta_books")
	_grey_case(_piece(k, "sta_grey"), 7.5, 13.8, 10, 3.72, "m.sta_anc")
	_grey_case(_piece(k, "sta_grey_up"), 8.95, 13.75, 6, 2.28, "m.sta_anc")
	_grey_case(_piece(k, "sta_stub"), 12.9, 15.62, 10, 3.72, "m.sta_anc")
	_shelved(_piece(k, "sta_gwall"), 10, 0.20, "m.sta_grey", "m.sta_anc")
	_shelved(_piece(k, "sta_gwall_up"), 5, 0.08, "m.sta_grey", "m.sta_anc")
	for q: Array in [["sta_slat", 8.84, "m.sta_dark"], ["sta_slat_out", 13.92, "m.sta_dark"], ["sta_slat_g", 8.84, "m.sta_grey"], ["sta_slat_gs", 12.84, "m.sta_grey"], ["sta_slat_gout", 13.92, "m.sta_grey"]]:
		var p := _piece(k, q[0])
		var t := tan(deg_to_rad(5.625))
		var r: float = float(q[1]) + 0.06
		while r < WALL - 0.02:
			_board(p, q[2], -r * t + 0.034, -0.045, -r - 0.030, r * t - 0.034, 0.0, -r + 0.030, "ew")
			r += 0.12
	for q: Array in [["sta_joist", 8.72, "m.sta_dark"], ["sta_joist_out", 13.82, "m.sta_dark"], ["sta_joist_g", 8.72, "m.sta_grey"], ["sta_joist_gs", 12.72, "m.sta_grey"], ["sta_joist_gout", 13.82, "m.sta_grey"]]:
		_board(_piece(k, q[0]), q[2], -0.035, -0.18, -WALL, 0.035, 0.0, -float(q[1]), "ns")
	# a rib, from the hub to the wall
	M.rib(_piece(k, "sta_rib_warm"), "m.sta_rib", Vector3(0, SPRING - 0.02, -RM), Vector3(0, 0, 1), 2.0 * (HW - 0.15), CROWN - SPRING - 0.13, 0.30, 0.20, {"n": 26, "solid": false})
	M.rib(_piece(k, "sta_rib_grey"), "m.sta_grey", Vector3(0, SPRING - 0.02, -RM), Vector3(0, 0, 1), 2.0 * (HW - 0.20), CROWN - SPRING - 0.18, 0.14, 0.25, {"n": 26, "solid": false})
	# a column of the hub, half in its wall
	var c := _piece(k, "sta_shaft")
	c.lathe_at("m.redd", V(0, -HUB - 0.02), PackedVector2Array([V(0.0, 0.0), V(0.22, 0.0), V(0.22, 0.0), V(0.22, 0.30), V(0.22, 0.30), V(0.185, 0.36), V(0.155, 0.40), V(0.150, 5.36)]), 20)
	c.lathe_at("m.gilt", V(0, -HUB - 0.02), PackedVector2Array([V(0.150, 5.36), V(0.178, 5.385), V(0.178, 5.42), V(0.150, 5.44)]), 20)
	c.lathe_at("m.saff", V(0, -HUB - 0.02), PackedVector2Array([V(0.150, 5.44), V(0.158, 5.56), V(0.215, 5.78), V(0.235, 5.84), V(0.235, 5.84), V(0.235, 6.02)]), 20)
	c.lathe_at("m.gilt", V(0, -HUB - 0.02), PackedVector2Array([V(0.156, 1.30), V(0.170, 1.315), V(0.170, 1.345), V(0.156, 1.36)]), 20)


## A CASE with two faces, standing outward from r: `n` of the shader's shelves long, `rows` high, an upright every so many. Its own frame: -z is outward
static func _case(p: Kit, r: float, n: int, every: int, rows: int, head: float, key: String, books: String) -> void:
	var r0 := r + 0.15
	var r1 := r0 + CELL.x * n
	var y0 := 0.12
	var h := CELL.y * rows
	var y1 := y0 + h
	var deep := HT - 0.055
	_board(p, key, -HT - 0.02, 0.0, -r1 - 0.17, HT + 0.02, y0 - 0.015, -r + 0.02)
	_board(p, key, -HT - 0.012, y1, -r1 - 0.162, HT + 0.012, y1 + head - 0.07, -r + 0.012, "bt")
	_board(p, key, -HT - 0.045, y1 + head - 0.07, -r1 - 0.195, HT + 0.045, y1 + head, -r + 0.045)
	for e: Array in [[r, r0], [r1, r1 + 0.15]]:
		p.bx(key, -HT, y0 - 0.02, -float(e[1]), HT, y1 + 0.01, -float(e[0]), 0.010, "tb")
	for s: float in [-1.0, 1.0]:
		var nn := Vector3(s, 0, 0)
		var up := Vector3(0, h, 0)
		var a := Vector3(s * deep, y0, -r0)
		var b := Vector3(s * deep, y0, -r1)
		var u0 := 0.0 if s > 0.0 else r1 - r0
		var u1 := r1 - r0 - u0
		M.q4(p, books, [a, b, b + up, a + up], [nn, nn, nn, nn], [V(u0, 0.0), V(u1, 0.0), V(u1, -h), V(u0, -h)])
		var x0 := minf(s * HT, s * (deep - 0.01))
		var x1 := maxf(s * HT, s * (deep - 0.01))
		for j in rows:
			_board(p, key, x0, y0 + CELL.y * j, -r1, x1, y0 + CELL.y * j + 0.030, -r0, "nsw" if s > 0.0 else "nse")
		for j in range(every, n, every):
			var q := r0 + CELL.x * j
			p.bx(key, x0 + (0.003 if s < 0.0 else 0.0), y0, -q - 0.017, x1 - (0.003 if s > 0.0 else 0.0), y1, -q + 0.017, 0.0, "tb")


## six shelves' breadth of the wall, seen from the middle of the ring: its back is on the wall's chord
static func _shelved(p: Kit, rows: int, head: float, key: String, books: String) -> void:
	var f := -15.60
	var hw := CELL.x * 3.0
	var y0 := 0.12
	var h := CELL.y * rows
	_board(p, key, -hw - 0.045, 0.0, f - 0.30, hw + 0.045, y0 - 0.015, f + 0.02, "n")
	_board(p, key, -hw - 0.045, y0 + h, f - 0.30, hw + 0.045, y0 + h + head, f + 0.035, "n")
	for s: float in [-1.0, 1.0]:
		p.bx(key, minf(s * hw, s * (hw + 0.045)), y0 - 0.02, f - 0.30, maxf(s * hw, s * (hw + 0.045)), y0 + h, f, 0.004, "tbn")
	p.bx(key, -0.017, y0, f - 0.06, 0.017, y0 + h, f - 0.003, 0.0, "tbn")
	for j in rows:
		_board(p, key, -hw, y0 + CELL.y * j, f - 0.06, hw, y0 + CELL.y * j + 0.030, f, "ewn")
	M.q4(p, books, [Vector3(-hw, y0, f - 0.055), Vector3(hw, y0, f - 0.055), Vector3(hw, y0 + h, f - 0.055), Vector3(-hw, y0 + h, f - 0.055)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK],
		[V(0.0, 0.0), V(2.0 * hw, 0.0), V(2.0 * hw, -h), V(0.0, -h)])


## a square ring about the middle, from r0 to r1 and y0 to y1; skip: i(nner) o(uter) t b
static func _hoop(k: Kit, key: String, r0: float, r1: float, y0: float, y1: float, a0 := 0.0, a1 := 360.0, skip := "") -> void:
	var f := deg_to_rad(a0 - 90.0)
	var t := deg_to_rad(a1 - 90.0)
	var n := maxi(3, ceili((a1 - a0) / 3.75))
	for q: Array in [["i", V(r0, y1), V(r0, y0)], ["b", V(r0, y0), V(r1, y0)], ["o", V(r1, y0), V(r1, y1)], ["t", V(r1, y1), V(r0, y1)]]:
		if not skip.contains(q[0]):
			k.lathe(key, PackedVector2Array([q[1], q[2]]), n, f, t)


# ------------------------------------------------------------------ THE PEOPLES: a lantern in the middle of a wheel
static func _floor_one(k: Kit) -> void:
	for j in 32:
		var a := 11.25 * j
		k.flat("f.shell", S.sector(4.7, 7.36, a, a + 11.25, 3), 0.0)
		k.flat("f.shell", S.sector(13.86, WALL, a, a + 11.25, 3), 0.0)
	for j in 16:      # each bay's boards go straight out, as one walks into it
		k.push(S.turn(EACH * j))
		k.flat("f.sta_board", S.sector(7.40, 13.82, -11.25, 11.25, 8), 0.0)
		k.pop()
	for r: float in [7.36, 13.82]:
		k.band("m.brassl", S.ring(r + 0.04, 0.0, 360.0, 128), S.ring(r, 0.0, 360.0, 128), 0.001)
	Cat.block(k, 4.6, 17.3, 0.0, 360.0, -0.5, 0.0, 11.25)


static func _lantern(k: Kit) -> void:
	var run := M.Bow.new(V(0, 0), HUB, -11.25, 348.75, false, 3.75)
	var ops: Array = []
	for j in 16:
		var az := EACH * j
		if j == 0 or j == 8:
			ops.append({"az": az, "w": 1.5, "h": 2.5, "rise": 1.375, "deep": 0.5, "trim": ["m.redd", 0.15, 0.04]})
			ops.append({"az": az, "w": 1.24, "y": 3.15, "h": 2.35, "rise": 1.5, "fill": "p.sta_alab", "fill_d": 0.34, "trim": ["m.mold", 0.13, 0.035], "frame": ["m.brassd", 0.035, 0.05, 0.30], "shut": true})
		else:
			ops.append({"az": az, "w": 1.24, "y": 0.95, "h": 4.55, "rise": 2.2, "fill": "p.sta_alab", "fill_d": 0.34, "trim": ["m.mold", 0.13, 0.035], "frame": ["m.brassd", 0.035, 0.05, 0.30], "shut": true})
	M.wall(k, "m.sta_lime", run, 0.5, 0.0, 6.04, ops, {"revkey": "m.lime", "sillkey": "m.hone", "back": true, "backkey": "m.black"})
	_hoop(k, "m.black", 4.60, 5.02, 6.02, 8.60, 0.0, 360.0, "o")      # (and nothing of it goes over the top)
	for j in 16:
		_stand(k, "sta_shaft", 11.25 + EACH * j)
	# a bench round it, where one waits for one's eyes
	for q: Array in [[13.5, 166.5], [193.5, 346.5]]:
		_hoop(k, "m.hone", HUB - 0.05, 5.74, 0.0, 0.40, q[0], q[1], "ib")
		_hoop(k, "m.sta_oak", HUB - 0.05, 5.78, 0.40, 0.45, q[0], q[1], "i")
		Cat.block(k, HUB - 0.1, 5.76, q[0], q[1], 0.0, 0.45, 11.25)
		for a: float in q:      # its ends
			k.push(S.turn(a))
			var s := 1.0 if a == q[1] else -1.0
			k.quad("m.hone", Vector3(0, 0, -5.74), Vector3(0, 0, -5.25), Vector3(0, 0.40, -5.25), Vector3(0, 0.40, -5.74), Vector3(s, 0, 0))
			k.quad("m.sta_oak", Vector3(0, 0.40, -5.78), Vector3(0, 0.40, -5.25), Vector3(0, 0.45, -5.25), Vector3(0, 0.45, -5.78), Vector3(s, 0, 0))
			k.pop()
	_hoop(k, "m.mold", HUB - 0.05, 5.42, 5.86, 6.02, 0.0, 360.0, "i")
	for az: float in BYWAY:      # (one lamp by each way out to the sand, that nobody carries off)
		k.push(S.turn(az))
		k.tube("m.brass", PackedVector3Array([Vector3(0, 2.62, -HUB + 0.03), Vector3(0, 2.66, -HUB - 0.12), Vector3(0, 2.62, -HUB - 0.30)]), 0.010, 7, true)
		k.put(_carried(k), k.at(Vector3(0, 2.62, -HUB - 0.30)))
		k.pop()


## the ring that lies over it all, from the hub to the wall
static func _sky(k: Kit, key: String, rib: String) -> void:
	var prof := PackedVector2Array()
	for j in 29:
		var q := -1.0 + 2.0 * j / 28.0
		prof.append(V(RM + q * (HW + 0.03), SPRING + (CROWN - SPRING) * (1.0 - q * q)))
	k.lathe(key, prof, 128)
	for j in 16:
		_stand(k, "sta_rib_warm" if rib == "m.sta_rib" else "sta_rib_grey", 11.25 + EACH * j)


static func _solid_case(k: Kit, az: float, r0: float, r1: float, y0: float, y1: float) -> void:
	k.push(S.turn(az))
	k.sol_box(-HT, y0, -r1, HT, y1, -r0)
	k.pop()


static func _cases_one(k: Kit, m: RefCounted) -> void:
	var cloths := {33.75: ["h.kesa", 1.0], 56.25: ["h.feltr", -1.0], 123.75: ["h.brok", 1.0], 146.25: ["h.maro", -1.0], 213.75: ["h.felt", 1.0], 236.25: ["h.saff", -1.0], 303.75: ["h.feltr", 1.0], 326.25: ["h.kesa", -1.0]}
	var over := {191.25: ["h.kesa", 1.0], 213.75: ["h.brok", -1.0]}
	for j in 16:
		var az := 11.25 + EACH * j
		var short := j == 8 or j == 9
		_stand(k, "sta_short" if short else "sta_case", az)
		_solid_case(k, az, 7.5, 10.8 if short else 13.8, 0.0, 3.72)
		_stand(k, "sta_upper", az, G)
		_solid_case(k, az, 8.95, 13.75, G, G + UPPER)
		k.push(S.turn(az))
		# its sign, over the way into the bay, and under it what is kept here, on a card in a frame
		k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.46), Vector3(0, 2.42, -7.5)))
		k.put(P.sigil(k, j, "m.giltm", false), Transform3D.IDENTITY)
		k.pop()
		k.lathe_z("m.sta_dark", Vector3(0, 2.42, -7.5), 0.29, 0.010, 40, false)
		k.bx("m.brass", -0.15, 1.50, -7.5, 0.15, 1.66, -7.488, 0.003, "n")
		k.bx("m.parch", -0.135, 1.514, -7.49, 0.135, 1.646, -7.486, 0.0, "n")
		for i in 3:
			var w := 0.10 - 0.022 * ((i * 5 + j) % 3)
			k.bx("m.black", -w, 1.607 - 0.030 * i, -7.4865, w * 0.9, 1.617 - 0.030 * i, -7.4852, 0.0, "n")
		if short:      # (what stands under the slats where a case would have)
			k.lathe_at("m.sta_oak", V(0, -13.55), PackedVector2Array([V(0.0, 0.0), V(0.16, 0.0), V(0.16, 0.0), V(0.16, 0.16), V(0.16, 0.16), V(0.105, 0.24), V(0.098, 3.30), V(0.098, 3.30), V(0.16, 3.50), V(0.16, 3.50), V(0.16, 3.72)]), 16)
			k.sol_cyl(Vector3(0, 0, -13.55), 0.12, 3.7)
			k.bx("m.sta_dark", -0.05, 3.56, -13.8, 0.05, 3.72, -10.75, 0.006, "ns")
		k.pop()
		for c: Array in [cloths.get(az, []), over.get(az, [])]:      # over the stairs, and over the way in, nobody can get at the books: there a people's cloth hangs
			if c.is_empty():
				continue
			k.push(S.turn(az, G))
			P.hanging(k, m, c[0], 3.9, 1.86, {"p": Vector3(float(c[1]) * (HT + 0.03), 2.16, -11.35), "yaw": float(c[1]) * PI * 0.5})
			k.pop()


## the floor of slats, y0 + 3.9. climb: the bays with a stair in them; reach: how far from the north, either way, it comes in as far as r 8.7 (beyond that it is a gallery at r 12.7)
static func _tier(k: Kit, y0: float, climb: Array, reach: float) -> void:
	var grey := y0 < -1.0
	var g := "g" if grey else ""
	var beam := "m.sta_grey" if grey else "m.sta_dark"
	var thin := "m.sta_grey" if grey else "m.brassl"
	for i in 32:
		var az := 11.25 * i + 5.625
		var from := absf(wrapf(az, -180.0, 180.0))
		var bay := fposmod(EACH * roundi(az / EACH), 360.0)
		var r0 := 8.7
		var nm := "sta_slat" + ("_g" if grey else "")
		if from > reach:
			r0 = 12.7
			nm = "sta_slat_gs"
		elif climb.has(bay):
			r0 = 13.8
			nm = "sta_slat_" + g + "out"
		_stand(k, nm, az, G)
		_stand(k, {8.7: "sta_joist" + ("_g" if grey else ""), 12.7: "sta_joist_gs", 13.8: "sta_joist_" + g + "out"}[r0], az + 5.625, G)
		Cat.block(k, r0, WALL + 0.4, az - 5.625, az + 5.68, G - 0.07, G, 11.25)
	# what carries its edge
	if reach > 179.0:
		_hoop(k, beam, 8.70, 8.84, G - 0.30, G)
	else:
		_hoop(k, beam, 8.70, 8.84, G - 0.30, G, -reach, reach)
		_hoop(k, beam, 12.70, 12.84, G - 0.30, G, reach, 360.0 - reach)
	var edge := rad_to_deg(asin((HT + 0.005) / 8.78))
	var out := rad_to_deg(asin((HT + 0.005) / 13.86))
	var o := {"key": beam if grey else "m.sta_oak", "thin": thin, "lines": [0.14, 0.32, 0.50, 0.68, 0.86], "post": 4.4}
	for j in 16:
		var az := EACH * j
		if absf(wrapf(az, -180.0, 180.0)) > reach + 0.1:
			continue
		if not climb.has(az):
			S.rail(k, S.fine([V(az - 11.25 + edge, G), V(az + 11.25 - edge, G)], 2.6), 8.78, [], o)
			continue
		_hoop(k, beam, 13.80, 13.92, G - 0.30, G, az - 11.25, az + 11.25)
		if az == 202.5:      # (nothing goes up there: it is the hall one steps into)
			S.rail(k, S.fine([V(az - 11.25 + out, G), V(az + 11.25 - out, G)], 2.6), 13.86, [], o)
			continue
		var hw := rad_to_deg(asin((SW * 0.5 + 0.07) / 13.86))
		S.rail(k, S.fine([V(az - 11.25 + out, G), V(az - hw, G)], 2.6), 13.86, [], o)
		S.rail(k, S.fine([V(az + hw, G), V(az + 11.25 - out, G)], 2.6), 13.86, [], o)
		_stair(k, az, grey)
	if reach < 179.0:
		S.rail(k, S.fine([V(reach + rad_to_deg(asin(0.2 / 12.78)), G), V(360.0 - reach - rad_to_deg(asin(0.2 / 12.78)), G)], 3.75), 12.78, [], o)
		for e: float in [-1.0, 1.0]:      # (and between the last case and the gallery's edge)
			k.push(S.turn(e * reach, G))
			k.tube(beam, PackedVector3Array([Vector3(e * 0.33, 1.05, -8.8), Vector3(e * 0.33, 1.05, -8.96)]), 0.024, 8)
			k.pop()


const SW := 1.12
## a stair of twenty-two steps from the hub's walk to the outer one. Its flanks are shelves, and there is one shelf more to every half metre
static func _stair(k: Kit, az: float, grey: bool) -> void:
	k.push(S.turn(az))
	var key := "m.sta_grey" if grey else "m.sta_oak"
	k.stair(key, 0.0, 0.0, -8.3, SW, G / 22.0, 0.25, 22, {"nose": "m.brassl"} if not grey else {})
	for s: float in [-1.0, 1.0]:
		var nn := Vector3(s, 0, 0)
		var x := s * (SW * 0.5 + 0.003)
		for i in range(1, 11):
			var a := -8.3 - 0.5 * i
			var b := a - 0.5
			var h := CELL.y * i
			var u0 := 0.5 * i if s > 0.0 else 0.5 * (11 - i)
			var u1 := u0 + s * 0.5
			M.q4(k, "m.sta_anc" if grey else "m.sta_books", [Vector3(x, 0.0, a), Vector3(x, 0.0, b), Vector3(x, h, b), Vector3(x, h, a)], [nn, nn, nn, nn], [V(u0, 0.0), V(u1, 0.0), V(u1, -h), V(u0, -h)])
			_board(k, key, minf(x, x + s * 0.052), h, b, maxf(x, x + s * 0.052), h + 0.030, a + 0.016)
			k.bx(key, minf(x, x + s * 0.050), 0.0, a - 0.016, maxf(x, x + s * 0.050), h, a + 0.016, 0.0, "tb")
			for q in range(0, i):
				_board(k, key, minf(x, x + s * 0.052), CELL.y * q, b, maxf(x, x + s * 0.052), CELL.y * q + 0.030, a, "ns")
		k.bx(key, minf(x, x + s * 0.052), 0.0, -13.8, maxf(x, x + s * 0.052), 3.6, -13.77, 0.0, "tb")
		# a rail to hold, and lines under it
		var xr := s * (SW * 0.5 + 0.030)
		var low := Vector3(xr, 0.10, -8.42)
		var high := Vector3(xr, G + 0.0, -13.80)
		for q: Array in [[1.02, 0.022], [0.70, 0.007], [0.38, 0.007]]:
			k.tube(key if float(q[1]) > 0.01 else ("m.sta_grey" if grey else "m.brassl"), PackedVector3Array([low + Vector3(0, q[0], 0), high + Vector3(0, q[0], 0)]), q[1], 8 if float(q[1]) > 0.01 else 5, true)
		for j in 6:
			var c := low.lerp(high, j / 5.0)
			k.tube(key, PackedVector3Array([c + Vector3(0, -0.15, 0), c + Vector3(0, 1.02, 0)]), 0.014, 6)
		k.sol_hull(PackedVector3Array([low + Vector3(-0.03, -0.2, 0), low + Vector3(0.03, -0.2, 0), high + Vector3(-0.03, -0.2, 0), high + Vector3(0.03, -0.2, 0),
			low + Vector3(-0.03, 1.1, 0), low + Vector3(0.03, 1.1, 0), high + Vector3(-0.03, 1.1, 0), high + Vector3(0.03, 1.1, 0)]))
		k.sol_box(minf(x, x + s * 0.05), 0.0, -13.8, maxf(x, x + s * 0.05), 0.34, -8.8)
	k.pop()


## the wall round it: books below, books above, a rail for the ladders, and one door
static func _wall(k: Kit, z: Variant) -> void:
	var run := M.Bow.new(V(0, 0), WALL, 0.0, 360.0, true, 5.625)
	var op := {"az": AZ_IN, "w": 1.6, "h": 2.4, "rise": 1.35, "trim": ["m.redd", 0.16, 0.05]}
	M.wall(k, "m.sta_lime", run, 1.03, 0.0, 6.06, [op], {"revkey": "m.tuff", "sillkey": "m.hone"})
	P.door(z, "sta.door", Transform3D(Basis(Vector3.UP, -deg_to_rad(AZ_IN)), S.pol(JOINT, AZ_IN)), 1.6, 2.4, {"rise": 1.35, "back": 0.05, "key": "m.sta_oak", "name": "the Stacks' door"})
	for i in 32:
		var az := 11.25 * i + 5.625
		_stand(k, "sta_wall_up", az, G)
		if i == 17 or i == 18:
			continue
		_stand(k, "sta_wall", az)
	Cat.block(k, 15.62, WALL + 0.2, 0.0, 360.0, G, G + 1.96, 11.25)
	Cat.block(k, 15.62, WALL + 0.2, -146.25, 191.25, 0.0, 3.72, 11.25)
	for q: Array in [[-146.0, 191.0]]:
		var pts := PackedVector3Array()
		for j in 121:
			pts.append(S.pol(15.53, lerpf(q[0], q[1], j / 120.0), 2.80))
		k.tube("m.brass", pts, 0.013, 6, true)
		for j in 31:
			var a := lerpf(float(q[0]) + 0.25, float(q[1]) - 0.25, j / 30.0)
			k.tube("m.brassl", PackedVector3Array([S.pol(15.60, a, 2.80), S.pol(15.53, a, 2.80)]), 0.008, 5)
	var l := k.part("sta_ladder", 0.0)
	_ladder(l)
	for a: float in [16.0, 101.0, 171.0, 241.0, 285.0]:
		k.push(S.turn(a))
		k.put("sta_ladder", k.at(Vector3(0, 0, -15.60)))
		k.sol_hull(PackedVector3Array([Vector3(-0.25, 0, -14.72), Vector3(0.25, 0, -14.72), Vector3(-0.25, 0, -14.9), Vector3(0.25, 0, -14.9), Vector3(-0.21, 2.9, -15.42), Vector3(0.21, 2.9, -15.42), Vector3(-0.21, 2.9, -15.58), Vector3(0.21, 2.9, -15.58)]))
		k.pop()


## it leans on the rail, stands on two wheels, and has nine treads
static func _ladder(p: Kit) -> void:
	var foot := Vector3(0, 0.06, 0.80)
	var top := Vector3(0, 2.94, 0.11)
	for e: float in [-1.0, 1.0]:
		P.slope(p, "m.sta_oak", foot + Vector3(e * 0.22, 0, 0), top + Vector3(e * 0.19, 0, 0), 0.030, 0.075)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), foot + Vector3(e * 0.22, -0.005, 0)))
		p.lathe_z("m.brass", Vector3(0, 0, -0.012), 0.055, 0.024, 14, true)
		p.pop()
		p.tube("m.brass", PackedVector3Array([top + Vector3(e * 0.19, -0.14, 0), top + Vector3(e * 0.19, -0.08, -0.06), top + Vector3(e * 0.19, -0.16, -0.065)]), 0.008, 5, true)
	for j in 9:
		var t := (j + 0.9) / 10.0
		var q := foot.lerp(top, t)
		var hw := lerpf(0.22, 0.19, t)
		p.bx("m.sta_oak", -hw, q.y - 0.012, q.z - 0.050, hw, q.y + 0.012, q.z + 0.050, 0.004, "ew")


## six desks, four chairs to each, a lamp in the middle, and whatever was being read
static func _desks_one(k: Kit) -> void:
	var tab := P.table(k, 2.9, 0.96, {"key": "m.sta_oak"})
	var chair := P.chair(k, "m.sta_oak", "c.maro")
	P.seats(k, chair, places()[0]["at"], 0.26, 1.04)
	var RN := RandomNumberGenerator.new()
	RN.seed = 71
	for a: float in DESKS:
		k.push(S.turn(a))
		k.put(tab, k.at(Vector3(0, 0, -11.95), PI * 0.5))
		k.sol_box(-0.48, 0.0, -13.40, 0.48, 0.78, -10.50)
		_desk_lamp(k, a, Vector3(0, 0.76, -12.45), 0.0)
		for q: Array in [[-0.20, -12.9], [0.24, -10.9], [-0.26, -11.1]]:
			if RN.randf() < 0.75:
				k.put(P.open_book(k), k.at(Vector3(q[0], 0.762, q[1]), (PI * 0.5 if float(q[0]) > 0.0 else -PI * 0.5) + RN.randf_range(-0.2, 0.2)))
		_laid_open(k, DESKS.find(a))
		for i in RN.randi_range(1, 3):
			k.put(P.pecha(k, 0.18, 0.09, P.WRAPS[RN.randi() % 8], 0.46), k.at(Vector3(0.18, 0.812 + 0.098 * i - 0.098, -13.10), 0.1 * i + RN.randf_range(-0.1, 0.1)))
		k.pop()


## the book that is being read here, on the cloth it was wrapped in
static func _laid_open(k: Kit, j: int) -> void:
	var key: String = ["c.saff", "c.grey", "c.maro", "c.wool", "c.dark", "c.white"][j % 6]
	k.push(k.at(Vector3(-0.22, 0.76, -11.95), -PI * 0.5 + 0.05 * (j % 3 - 1)))
	k.bx(key, -0.25, 0.0, -0.17, 0.25, 0.004, 0.17, 0.0, "b")
	k.bx(key, 0.20, 0.0, -0.20, 0.29, 0.012, 0.12, 0.004, "b")
	k.put(P.open_book(k), k.at(Vector3(0, 0.004, 0)))
	k.pop()


## a lamp for a desk: brass, and over it a glass that is another matter (_wake)
static func _desk_lamp(k: Kit, az: float, p: Vector3, y0: float) -> void:
	if not k.has_part("sta_dlamp"):
		var q := k.part("sta_dlamp", 60.0)
		q.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.088, 0.0), V(0.088, 0.0), V(0.088, 0.010), V(0.070, 0.020), V(0.020, 0.030), V(0.010, 0.050), V(0.0085, 0.300), V(0.022, 0.312), V(0.0, 0.330)]), 18)
		q.lathe("m.brass", PackedVector2Array([V(0.0, 0.445), V(0.016, 0.440), V(0.020, 0.425), V(0.012, 0.412)]), 12)
	k.put("sta_dlamp", k.at(p))
	lamps.append([S.turn(az, y0) * (p + Vector3(0, 0.34, 0)), 1, 1.25, 4.6])


## one that hangs from the slats, over the way between the cases
static func _hung(k: Kit, az: float, r: float, y: float, drop: float, y0: float, e := 1.0, far := 4.8) -> void:
	var nm := "sta_drop_%d" % roundi(drop * 100.0)
	if not k.has_part(nm):
		var q := k.part(nm, 70.0)
		q.tube("m.brassl", PackedVector3Array([Vector3(0, drop, 0), Vector3(0, 0.12, 0)]), 0.005, 5)
		q.lathe("m.brass", PackedVector2Array([V(0.0, 0.145), V(0.020, 0.138), V(0.026, 0.110), V(0.018, 0.092)]), 12)
	k.put(nm, S.turn(az, y - (y0 if k.xf.origin.y < -1.0 else 0.0)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -r)))
	lamps.append([S.pol(r, az, y), 0, e, far])


## a lamp to every bay that has no desk, and up on the slats one to every bay there is
static func _lamps(k: Kit, y0: float, low: Array, climb: Array, reach: float) -> void:
	for az: float in low:
		_hung(k, az, 14.55 if climb.has(az) else (13.05 if absf(wrapf(az, -180.0, 180.0)) > reach else 11.2), y0 + 2.62, 1.16, y0)
	for j in 16:
		var az := EACH * j
		if absf(wrapf(az, -180.0, 180.0)) > reach + 0.1:
			_hung(k, az, 14.4, y0 + G + 2.15, 0.90, y0)
		elif climb.has(az):
			_hung(k, az, 14.55, y0 + G + 2.15, 0.78, y0)
		elif not (y0 > -1.0 and az == CUE):
			_hung(k, az, 11.2, y0 + G + 2.25, 1.80, y0)


## where one comes in: the lamps on their hooks, whoever keeps them, and the desk where a book is written down before it goes anywhere
static func _vestibule(k: Kit, z: Variant) -> void:
	# the keeper's counter, under the wall to the right of the door as one comes in
	k.push(S.turn(191.25))
	k.bx("m.sta_oak", -0.75, 0.0, -14.35, 0.95, 0.10, -13.95, 0.008, "b")
	k.bx("m.sta_oak", -0.72, 0.10, -14.32, 0.92, 0.94, -13.98, 0.008, "tb")
	k.bx("m.sta_dark", -0.80, 0.94, -14.42, 1.00, 0.985, -13.88, 0.012, "")
	for j in 3:
		k.bx("m.sta_dark", -0.64 + 0.53 * j, 0.20, -13.982, -0.18 + 0.53 * j, 0.84, -13.968, 0.004, "n")
	k.sol_box(-0.78, 0.0, -14.40, 0.98, 1.0, -13.90)
	k.put(P.open_book(k), k.at(Vector3(0.12, 0.987, -14.14), PI))
	k.put(P.pecha(k, 0.20, 0.09, "c.maro", 0.52), k.at(Vector3(-0.52, 1.035, -14.15), 0.1))
	k.pop()
	P.seats(k, P.stool(k, "m.sta_oak"), places()[2]["at"], 0.17, 0.45)
	# twelve hooks, and on the first a hand has worn the plaster
	k.push(S.turn(210.4))
	k.bx("m.sta_dark", -0.86, 1.58, -15.985, 0.86, 1.70, -15.94, 0.008, "n")
	for j in 6:
		var x := -0.70 + 0.28 * j
		k.tube("m.brass", PackedVector3Array([Vector3(x, 1.64, -15.94), Vector3(x, 1.60, -15.87), Vector3(x, 1.585, -15.83), Vector3(x, 1.61, -15.80)]), 0.007, 5, true)
		if j != 2:
			k.put(_carried(k), k.at(Vector3(x, 1.60, -15.83)))
	# over them the whole floor as a wheel, the door at its foot; a bead says where one is
	var c := Vector3(0.0, 2.78, -15.955)
	k.lathe_z("m.sta_dark", c, 0.70, 0.035, 72, false)
	for q: Array in [[0.665, 0.013], [0.445, 0.006], [0.150, 0.010]]:
		var ring := PackedVector3Array()
		for j in 65:
			ring.append(c + Vector3(cos(TAU * j / 64.0) * float(q[0]), sin(TAU * j / 64.0) * float(q[0]), 0.036))
		k.tube("m.giltm", ring, q[1], 6)
	for j in 16:
		var a := deg_to_rad(11.25 + EACH * j - 22.8)
		var way := Vector3(sin(a), cos(a), 0.0)
		k.push(Transform3D(Basis(Vector3.BACK, -a), c + Vector3(0, 0, 0.034)))
		k.bx("m.sta_oak", -0.017, 0.200, 0.0, 0.017, 0.300 if j == 8 or j == 9 else 0.415, 0.022, 0.003, "n")
		k.pop()
		k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.155), c + way * 0.555 + Vector3(0, 0, 0.034)))
		k.put(P.sigil(k, j, "m.giltm", false), Transform3D.IDENTITY)
		k.pop()
	k.ball("m.redd", c + Vector3(0.0, -0.520, 0.042), 0.017, 10)
	k.pop()
	# forty pegs, and a reel of red cord on each but four: when a book goes out, one of these goes with it
	k.push(S.turn(195.6))
	k.bx("m.sta_dark", -0.80, 1.18, -15.985, 0.80, 2.62, -15.93, 0.010, "n")
	k.bx("m.sta_oak", -0.84, 2.62, -15.985, 0.84, 2.67, -15.885, 0.008, "n")
	k.bx("m.sta_oak", -0.84, 1.13, -15.985, 0.84, 1.18, -15.885, 0.008, "n")
	for j in 40:
		var at := Vector3(-0.665 + 0.19 * (j % 8), 1.34 + 0.28 * (j / 8), -15.93)
		k.tube("m.brass", PackedVector3Array([at, at + Vector3(0, 0.004, 0.10), at + Vector3(0, 0.014, 0.112)]), 0.007, 6, true)
		if not [5, 18, 19, 34].has(j):
			k.put(_reel(k), k.at(at + Vector3(0, -0.012 + 0.002, 0.012)) * Transform3D(Basis(Vector3.BACK, j * 1.7), Vector3.ZERO))
	k.pop()
	# one of the four has gone out under the door, and is tight
	k.tube("c.maro", PackedVector3Array([Vector3(-4.534, 1.352, 15.18), Vector3(-4.523, 1.345, 15.141), Vector3(-5.602, 0.012, 14.926), Vector3(-5.839, 0.008, 15.336), Vector3(-6.138, 0.008, 15.893)]), 0.0055, 5, true)
	# the clerks' table
	k.push(S.turn(213.75))
	k.put(P.table(k, 1.9, 0.86, {"key": "m.sta_oak"}), k.at(Vector3(0.03, 0, -12.55), PI * 0.5))
	k.sol_box(-0.42, 0.0, -13.50, 0.46, 0.78, -11.60)
	_desk_lamp(k, 213.75, Vector3(0.05, 0.76, -12.62), 0.0)
	k.put(P.open_book(k), k.at(Vector3(-0.12, 0.762, -12.05), -PI * 0.5))
	k.put(P.open_book(k), k.at(Vector3(0.20, 0.762, -13.10), PI * 0.5))
	for i in 4:
		k.put(P.pecha(k, 0.18, 0.09, P.WRAPS[(i * 3 + 1) % 8], 0.46), k.at(Vector3(0.12 - 0.02 * i, 0.812 + 0.098 * i, -11.86), 0.12 * i))
	k.pop()
	P.seats(k, P.chair(k, "m.sta_oak", "c.maro"), places()[1]["at"], 0.26, 1.04)


## a reel of red cord, lying on its side with its hole to +z (part)
static func _reel(k: Kit) -> String:
	if not k.has_part("sta_reel"):
		var p := k.part("sta_reel", 30.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		for y: float in [0.0, 0.074]:
			p.lathe("m.pale", PackedVector2Array([V(0.012, y), V(0.066, y), V(0.066, y), V(0.066, y + 0.008), V(0.066, y + 0.008), V(0.012, y + 0.008)]), 18)
		p.lathe("c.maro", PackedVector2Array([V(0.050, 0.008), V(0.056, 0.014), V(0.055, 0.024), V(0.058, 0.034), V(0.056, 0.046), V(0.058, 0.058), V(0.054, 0.068), V(0.050, 0.074)]), 18)
		p.pop()
	return "sta_reel"


## one of those that are carried: it hangs from its ring, and has no flame (part)
static func _carried(k: Kit) -> String:
	if k.has_part("sta_carried"):
		return "sta_carried"
	var p := k.part("sta_carried", 40.0)
	var ring := PackedVector3Array()
	for j in 15:
		var a := TAU * j / 14.0
		ring.append(Vector3(sin(a) * 0.055, -0.055 - cos(a) * 0.055 + 0.0, 0))
	p.tube("m.brass", ring, 0.005, 5)
	p.lathe("m.brass", PackedVector2Array([V(0.0, -0.105), V(0.020, -0.11), V(0.058, -0.135), V(0.062, -0.150), V(0.062, -0.150), V(0.0, -0.150)]), 16)
	p.lathe("m.brass", PackedVector2Array([V(0.062, -0.335), V(0.066, -0.350), V(0.060, -0.375), V(0.0, -0.375)]), 16, 0.0, TAU, true)
	p.lathe("glass", PackedVector2Array([V(0.056, -0.340), V(0.070, -0.290), V(0.070, -0.200), V(0.056, -0.148)]), 16)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		p.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.064, -0.345, sin(a) * 0.064), Vector3(cos(a) * 0.078, -0.245, sin(a) * 0.078), Vector3(cos(a) * 0.062, -0.145, sin(a) * 0.062)]), 0.004, 5)
	p.ball("g.green", Vector3(0, -0.265, 0), 0.030, 10, 1.35)
	return "sta_carried"


## something to stand a book on, for whoever reads on their feet: the book's middle is 1.05 up (its own frame: one stands on its +z side)
static func _lectern(k: Kit, key: String, one_leaf := false) -> void:
	k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.20, 0.0), V(0.20, 0.030), V(0.15, 0.055), V(0.035, 0.085), V(0.026, 0.20), V(0.022, 0.92), V(0.045, 0.96), V(0.0, 0.98)]), 20)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 1.0, 0)))
	k.bx(key, -0.27, -0.024, -0.20, 0.27, 0.0, 0.20, 0.006)
	k.bx(key, -0.27, 0.0, 0.175, 0.27, 0.028, 0.198, 0.004, "b")
	if one_leaf:
		k.bx("m.parch", -0.15, 0.001, -0.155, 0.15, 0.0045, 0.160, 0.0, "b")
		P.pic(k, "page.h", Vector3(-0.13, 0.0052, 0.135), Vector3(0.13, 0.0052, 0.135), Vector3(0.13, 0.0052, -0.13), Vector3(-0.13, 0.0052, -0.13), Vector3.UP)
	else:
		k.put(P.open_book(k), k.at(Vector3(0, 0.001, 0.015)))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.20, 1.05)


## THE BAY THAT HAS NO BOOKS: what people have used instead. It hangs on boards over the shelves, to the left and the right of whoever walks in
static func _not_books(k: Kit) -> void:
	var RN := RandomNumberGenerator.new()
	RN.seed = 12
	for q: Array in [[78.75, 1.0], [101.25, -1.0]]:
		k.push(S.turn(q[0]))
		var s: float = q[1]
		k.bx("m.sta_dark", minf(s * HT, s * (HT + 0.03)), 0.80, -12.7, maxf(s * HT, s * (HT + 0.03)), 3.02, -8.9, 0.006, "")
		k.bx("m.sta_oak", minf(s * HT, s * (HT + 0.06)), 3.02, -12.76, maxf(s * HT, s * (HT + 0.06)), 3.09, -8.84, 0.008, "")
		k.bx("m.sta_oak", minf(s * HT, s * (HT + 0.06)), 0.73, -12.76, maxf(s * HT, s * (HT + 0.06)), 0.80, -8.84, 0.008, "")
		k.pop()
	# to the left: a letter in knots, and seven sticks with a harvest on each
	k.push(S.turn(78.75) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(HT + 0.03, 0, -10.0)))      # (x along the case, z out of it)
	k.tube("m.bark", PackedVector3Array([Vector3(-0.78, 2.42, 0.07), Vector3(-0.2, 2.435, 0.07), Vector3(0.3, 2.42, 0.07), Vector3(0.80, 2.44, 0.07)]), 0.017, 7, true)
	for x: float in [-0.60, 0.60]:
		k.tube("m.brass", PackedVector3Array([Vector3(x, 2.46, 0.0), Vector3(x, 2.40, 0.085), Vector3(x, 2.45, 0.10)]), 0.006, 5, true)
	var dyes := ["c.white", "c.wool", "c.maro", "c.saff", "c.wool", "c.grey"]
	for j in 140:
		var x := -0.72 + 1.44 * j / 139.0
		var l := 0.62 + 0.42 * absf(sin(j * 0.71)) + 0.26 * sin(j * 0.13 + 0.8)
		if j == 133:
			l = 1.22
		var key: String = "c.maro" if j % 23 == 7 else dyes[(j * 5 + j / 9) % 6]
		var zz := 0.088 + 0.006 * sin(j * 2.1)
		k.tube(key, PackedVector3Array([Vector3(x, 2.43, zz), Vector3(x + 0.004 * sin(j * 1.3), 2.43 - l * 0.5, zz + 0.004), Vector3(x + 0.010 * sin(j * 1.7), 2.43 - l, zz)]), 0.0034, 4)
		if j == 133:
			continue
		for i in 1 + (j * 7) % 4:
			k.ball(key, Vector3(x + 0.004 * sin(j * 1.3), 2.43 - l * (0.28 + 0.17 * i) - 0.02 * RN.randf(), zz + 0.004), 0.0075, 6, 1.5)
	for j in 7:
		var x := -2.35 + 0.17 * j
		k.push(k.at(Vector3(x, 1.36 + 0.02 * (j % 3), 0.012)) * Transform3D(Basis(Vector3.BACK, 0.02 * sin(j * 2.0)), Vector3.ZERO))
		k.bx("m.pale" if j % 3 else "m.bark", -0.022, 0.0, 0.0, 0.022, 1.12 - 0.05 * (j % 4), 0.022, 0.005, "n")
		for i in 24:
			if (i * 3 + j) % 7 != 2:
				k.bx("m.black", -0.022, 0.10 + 0.038 * i, 0.0205, -0.022 + (0.030 if i % 6 == j % 6 else 0.016), 0.106 + 0.038 * i, 0.0226, 0.0, "nw")
		k.pop()
	k.pop()
	# to the right: the sea, tied together from sticks, and half of a saddle
	k.push(S.turn(101.25) * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-HT - 0.03, 0, -9.9)))
	for q: Array in [[-0.55, -0.42, 0.55, -0.42, 0.0], [-0.55, 0.42, 0.55, 0.42, 0.0], [-0.55, -0.50, -0.55, 0.50, 0.0], [0.55, -0.50, 0.55, 0.50, 0.0], [-0.55, -0.42, 0.55, 0.42, 0.06], [-0.55, 0.42, 0.55, -0.42, -0.05], [0.0, -0.46, 0.0, 0.46, 0.04],
		[-0.55, 0.0, 0.55, 0.02, 0.09], [-0.55, 0.20, 0.55, 0.24, 0.12], [-0.50, -0.22, 0.52, -0.20, -0.11], [-0.28, -0.46, -0.30, 0.44, 0.07], [0.30, -0.44, 0.27, 0.46, -0.07], [-0.55, -0.42, 0.0, 0.42, 0.05], [0.0, 0.42, 0.55, -0.42, 0.05]]:
		var a := Vector3(q[0], 1.85 + float(q[1]), 0.045)
		var b := Vector3(q[2], 1.85 + float(q[3]), 0.045)
		var side := (b - a).cross(Vector3.BACK).normalized() * float(q[4])
		k.tube("m.reed" if absf(float(q[4])) > 0.03 else "m.bark", Kit.bend(PackedVector3Array([a, (a + b) * 0.5 + side * 2.0 + Vector3(0, 0, 0.012), b]), 0.4, 6), 0.0075, 6, true)
	for q: Array in [[0.0, 0.02], [-0.30, 0.21], [0.28, 0.23], [0.42, -0.31], [-0.55, 0.42], [-0.14, -0.21], [0.30, -0.20], [-0.42, -0.32], [0.55, 0.02], [0.02, 0.42], [-0.28, -0.42]]:
		k.ball("c.white", Vector3(q[0], 1.85 + float(q[1]), 0.062), 0.022, 9, 0.8)
		k.tube("m.rope", PackedVector3Array([Vector3(float(q[0]) - 0.016, 1.85 + float(q[1]) - 0.014, 0.05), Vector3(float(q[0]), 1.85 + float(q[1]) + 0.004, 0.078), Vector3(float(q[0]) + 0.016, 1.85 + float(q[1]) + 0.014, 0.05)]), 0.003, 4)
	k.tube("m.bark", PackedVector3Array([Vector3(1.12, 2.62, 0.06), Vector3(2.52, 2.64, 0.06)]), 0.020, 8, true)
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for c in 15:
			var u := c / 14.0 - 0.5
			row.append(Vector3(1.82 + 1.16 * u * (1.0 - 0.10 * sin(PI * t)), 2.645 - 1.18 * t, 0.075 + 0.010 * sin(u * 14.0) * (0.3 + t) + 0.02 * t))
		rows.append(row)
	P.cloth(k, "c.brok", rows)
	for j in 40:
		var x := 1.26 + 1.12 * j / 39.0
		k.tube(["c.saff", "c.maro", "c.white"][j % 3], PackedVector3Array([Vector3(x, 1.47, 0.098), Vector3(x + 0.008 * sin(j * 2.3), 1.30, 0.102)]), 0.0045, 4)
	k.pop()
	# a drum that carried further than a voice, on its cradle, and the book on those who only sing
	k.push(S.turn(90.0) * k.at(Vector3(0.0, 0.0, -12.55)))
	for e: float in [-1.0, 1.0]:
		k.bx("m.sta_oak", e * 0.40 - 0.035, 0.0, -0.36, e * 0.40 + 0.035, 0.09, 0.36, 0.010, "b")
		k.bx("m.sta_oak", e * 0.40 - 0.030, 0.09, -0.045, e * 0.40 + 0.030, 1.30, 0.045, 0.010, "b")
	k.bx("m.sta_oak", -0.44, 1.24, -0.038, 0.44, 1.31, 0.038, 0.010, "")
	k.push(k.at(Vector3(0, 0.82, 0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.redd", PackedVector2Array([V(0.300, -0.24), V(0.325, -0.12), V(0.332, 0.0), V(0.325, 0.12), V(0.300, 0.24)]), 32)
	k.lathe("m.parch", PackedVector2Array([V(0.0, -0.246), V(0.302, -0.244), V(0.302, -0.244), V(0.306, -0.215)]), 32)
	k.lathe("m.parch", PackedVector2Array([V(0.306, 0.215), V(0.302, 0.244), V(0.302, 0.244), V(0.0, 0.246)]), 32)
	for j in 24:
		var a := TAU * j / 24.0
		k.tube("m.rope", PackedVector3Array([Vector3(cos(a) * 0.306, -0.215, sin(a) * 0.306), Vector3(cos(a + 0.13) * 0.337, 0.0, sin(a + 0.13) * 0.337), Vector3(cos(a + 0.26) * 0.306, 0.215, sin(a + 0.26) * 0.306)]), 0.0035, 4)
	k.pop()
	k.sol_box(-0.44, 0.0, -0.36, 0.44, 1.3, 0.36)
	k.pop()
	k.push(S.turn(90.0) * k.at(Vector3(0, 0, -9.10)))
	_lectern(k, "m.sta_oak")
	k.pop()
	k.push(S.turn(270.0) * k.at(Vector3(0, 0.45, -5.55)))      # (and on the bench in the west somebody has left eleven pages)
	for j in 3:
		k.push(k.at(Vector3(0.012 * j - 0.01, 0.002 + 0.0022 * j, 0.008 * j), 0.05 * (j - 1)))
		k.bx("m.parch", -0.11, 0.0, -0.15, 0.11, 0.002, 0.15, 0.0, "b")
		k.pop()
	P.pic(k, "page.f", Vector3(-0.09, 0.0095, 0.14), Vector3(0.115, 0.0095, 0.13), Vector3(0.10, 0.0095, -0.125), Vector3(-0.105, 0.0095, -0.115), Vector3.UP)
	k.pop()


## A BOOK IS OUT: where it stood hangs a red cord, and the cord goes to wherever it is being read
const CUE := 112.5                     # up there, by the rail, over the lantern
static func _cord(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var p := PackedVector3Array()
	var a := S.turn(146.25)
	k.push(a)
	k.quad("m.black", Vector3(0.311, 1.172, -11.52), Vector3(0.311, 1.172, -11.68), Vector3(0.311, 1.46, -11.68), Vector3(0.311, 1.46, -11.52), Vector3.RIGHT)
	k.pop()
	for q: Vector3 in [Vector3(0.312, 1.178, -11.60), Vector3(0.365, 1.178, -11.60), Vector3(0.374, 1.12, -11.60), Vector3(0.40, 0.55, -11.59), Vector3(0.43, 0.03, -11.55), Vector3(0.47, 0.007, -11.40), Vector3(0.44, 0.007, -10.3), Vector3(0.50, 0.007, -9.2), Vector3(0.45, 0.007, -8.1), Vector3(0.42, 0.007, -7.35)]:
		p.append(a * q)
	for q: Vector2 in [Vector2(7.18, 145.5), Vector2(7.24, 142.0), Vector2(7.65, 139.0)]:
		p.append(S.pol(q.x, q.y, 0.007))
	var b := S.turn(135.0)
	for j in 22:
		var y := G / 22.0 * (j + 1) + 0.008
		p.append(b * Vector3(0.40 + 0.012 * sin(j * 1.9), y, -8.295 - 0.25 * j))
		p.append(b * Vector3(0.41 + 0.012 * sin(j * 1.3), y, -8.50 - 0.25 * j))
	for q: Vector2 in [Vector2(14.15, 133.6), Vector2(14.45, 130.0), Vector2(14.35, 126.0), Vector2(14.42, 122.0), Vector2(14.28, 118.0), Vector2(13.9, 114.6)]:
		p.append(S.pol(q.x, q.y, G + 0.007))
	var c := S.turn(CUE, G)
	for q: Vector3 in [Vector3(0.52, 0.007, -13.0), Vector3(0.62, 0.007, -11.8), Vector3(0.78, 0.007, -10.6), Vector3(0.71, 0.03, -9.75), Vector3(0.70, 0.72, -9.72), Vector3(0.66, 0.772, -9.70), Vector3(0.34, 0.768, -9.66)]:
		p.append(c * q)
	k.tube("c.maro", Kit.bend(p, 0.05, 2), 0.0055, 5, true)
	# where it ends: a small desk over the lantern, and a chair pushed back
	k.push(c)
	k.put(P.table(k, 1.4, 0.70, {"key": "m.sta_oak"}), k.at(Vector3(0, 0, -9.62)))
	k.sol_box(-0.70, 0.0, -9.97, 0.70, 0.78, -9.27)
	k.put(P.open_book(k), k.at(Vector3(0.10, 0.762, -9.62), PI))
	k.put(P.chair(k, "m.sta_oak", "c.maro"), k.at(Vector3(0.22, 0, -10.52), PI + 0.45))
	k.sol_cyl(Vector3(0.22, 0, -10.52), 0.24, 1.0)
	_desk_lamp(k, CUE, Vector3(-0.42, 0.76, -9.62), G)
	k.pop()
	var cue := lamps.size() - 1
	var bell := c * Vector3(0.60, 1.0, -9.62)
	var end := a * Vector3(0.385, 0.9, -11.60)
	z.use(a * Vector3(0.52, 1.25, -11.60), "Pull the cord", func(_c: Dictionary) -> bool:
		host.call("sound", "rope", z.transform * (a * Vector3(0.45, 1.0, -11.6)), 0.5)
		host.call("sound", "chime", z.transform * bell, 0.55)
		called = [cue, 26.0]
		var touch: Variant = host.get("touch")
		if touch is Node:
			(touch as Node).call("tell", {"kind": "look", "name": "A red cord", "title": "Out", "text": "Where the book stood, a cord is tied to the shelf. It is as long as the book has gone.\n\nSomewhere up over the lantern a small bell has rung. Whoever wants the book next need not ask. One goes along the cord."})
		return true, {"id": "cord", "name": "A red cord", "sub": "It goes off along the floor", "reach": 2.2, "toward": a * Vector3(0.40, 1.15, -11.6), "boxes": [[end.x - 0.11, 0.45, end.z - 0.11, end.x + 0.11, 1.22, end.z + 0.11]]})

const BYWAY := [14.5, 194.5]
static var called: Array = [-1, 0.0]      # a lamp somebody has rung for, and for how long yet


# ------------------------------------------------------------------ THE ANCIENTS (all of this in the pushed frame: y 0 is the lower floor)
static func _floor_two(k: Kit) -> void:
	for j in 32:
		var a := 11.25 * j
		k.flat("f.dark", S.sector(4.7, 10.4, a, a + 11.25, 3), 0.0)
		k.flat("f.dark", S.sector(10.4, WALL, a, a + 11.25, 3), 0.0)
	Cat.block(k, 4.6, 17.0, 0.0, 360.0, -0.5, 0.0, 11.25)


## the shaft down here is what holds the shaft up: great blocks, fourteen slits a hand wide, and under the vault a ring of low windows, so that the vault stands on light
static func _drum(k: Kit) -> void:
	var run := M.Bow.new(V(0, 0), HUB, -11.25, 348.75, false, 3.75)
	var ops: Array = [{"az": 180.0, "w": 1.5, "h": 2.5, "rise": 1.375, "deep": 0.5, "trim": ["m.bas", 0.16, 0.05]}]
	for j in 16:
		if j != 0 and j != 8:
			ops.append({"az": EACH * j, "w": 0.17, "y": 0.62, "h": 4.98, "rise": 0.30, "fill": "p.sta_slit", "fill_d": 0.40, "shut": true, "n": 6})
		ops.append({"az": 11.25 + EACH * j, "w": 1.16, "y": 5.06, "h": 0.56, "rise": 0.40, "fill": "p.sta_slit", "fill_d": 0.40, "shut": true, "n": 10})
	M.wall(k, "m.fort", run, 0.5, 0.0, 6.04, ops, {"revkey": "m.chis", "sillkey": "m.chis", "back": true, "backkey": "m.black"})
	for q: Array in [[8.7, 171.3], [188.7, 351.3]]:
		_hoop(k, "m.bas", HUB - 0.04, HUB + 0.10, 0.0, 0.34, q[0], q[1], "ib")
	_hoop(k, "m.bas", HUB - 0.04, HUB + 0.10, 0.0, 0.34, -8.7, 8.7, "ib")
	_hoop(k, "m.bas", HUB - 0.04, HUB + 0.12, 5.82, 6.04, 0.0, 360.0, "i")
	_hoop(k, "m.black", 4.60, 5.02, 6.02, 8.60, 0.0, 360.0, "o")      # (over it the shaft goes on up, and none of its light comes in over the vault)


## one of the Ancients' own: no joint, no screw, no corner. It stands on a shadow. Its own frame: from r0 to r1 outward
static func _grey_case(p: Kit, r0: float, r1: float, rows: int, h: float, books: String) -> void:
	var c0 := r0 + HT
	var c1 := r1 - HT
	var n := floori((c1 - c0) / CELL.x + 0.02)
	var a := (c0 + c1) * 0.5 - n * CELL.x * 0.5
	var b := a + n * CELL.x
	var y0 := 0.12
	var y1 := y0 + rows * CELL.y
	var deep := HT - 0.055
	var out := func(g: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for j in 13:
			var t := PI * j / 12.0
			o.append(V(cos(t) * (HT - g), -c0 + sin(t) * (HT - g)))
		for j in 13:
			var t := PI + PI * j / 12.0
			o.append(V(cos(t) * (HT - g), -c1 + sin(t) * (HT - g)))
		return o
	p.prism("m.black", out.call(0.05), 0.0, 0.06, {})
	p.prism("m.sta_grey", out.call(0.0), 0.06, y0, {"bot": true})
	p.prism("m.sta_grey", out.call(0.0), y1, h, {"bot": true})
	for e: Array in [[c0, 0.0, PI], [c1, PI, TAU]]:
		p.push(p.at(Vector3(0, 0, -float(e[0]))))
		p.lathe("m.sta_grey", PackedVector2Array([V(HT, y0 - 0.002), V(HT, y1 + 0.002)]), 14, e[1], e[2])
		p.pop()
	for s: float in [-1.0, 1.0]:
		var nn := Vector3(s, 0, 0)
		var up := Vector3(0, y1 - y0, 0)
		for q: Array in [[c0, a], [b, c1]]:
			if float(q[1]) - float(q[0]) > 0.004:
				p.quad("m.sta_grey", Vector3(s * HT, y0, -float(q[0])), Vector3(s * HT, y0, -float(q[1])), Vector3(s * HT, y1, -float(q[1])), Vector3(s * HT, y1, -float(q[0])), nn)
		var u0 := 0.0 if s > 0.0 else n * CELL.x
		var u1 := n * CELL.x - u0
		M.q4(p, books, [Vector3(s * deep, y0, -a), Vector3(s * deep, y0, -b), Vector3(s * deep, y1, -b), Vector3(s * deep, y1, -a)], [nn, nn, nn, nn], [V(u0, 0.0), V(u1, 0.0), V(u1, -up.y), V(u0, -up.y)])
		for q: float in [a, b]:
			p.quad("m.sta_grey", Vector3(s * deep, y0, -q), Vector3(s * HT, y0, -q), Vector3(s * HT, y1, -q), Vector3(s * deep, y1, -q), Vector3(0, 0, -1.0 if q == a else 1.0))
		for j in rows:
			p.bx("m.sta_grey", minf(s * HT, s * (deep - 0.01)), y0 + CELL.y * j, -b, maxf(s * HT, s * (deep - 0.01)), y0 + CELL.y * j + 0.030, -a, 0.0, "ns")
	# what is in it stands on its end, in a row of holes nobody has learned to read
	for j in 5:
		p.bx("m.black", -0.085 + 0.042 * j, 1.60 + 0.03 * ((j * 3) % 4), -r0 - 0.012, -0.065 + 0.042 * j, 1.62 + 0.03 * ((j * 3) % 4) + 0.02 * (j % 2), -r0 + 0.003 - 0.0035 * absf(j - 2.0), 0.0, "n")


static func _cases_two(k: Kit) -> void:
	for j in 16:
		var az := 11.25 + EACH * j
		if absf(wrapf(az, -180.0, 180.0)) < 80.0:
			_stand(k, "sta_grey", az)
			_stand(k, "sta_grey_up", az, G)
			_solid_case(k, az, 7.5, 13.8, 0.0, 3.72)
			_solid_case(k, az, 8.95, 13.75, G, G + UPPER)
		else:
			_stand(k, "sta_stub", az)
			_solid_case(k, az, 12.9, 15.62, 0.0, 3.72)


## its wall: blocks, and books only where one sits
static func _wall_two(k: Kit) -> void:
	M.wall(k, "m.fort", M.Bow.new(V(0, 0), WALL, 0.0, 360.0, true, 5.625), 0.6, 0.0, 6.06, [], {})
	for i in 32:
		var az := 11.25 * i + 5.625
		_stand(k, "sta_gwall_up", az, G)
		var bay := fposmod(EACH * roundi(az / EACH), 360.0)
		if absf(wrapf(az, -180.0, 180.0)) < 78.0 and i != 25 and i != 26 or UNDER.has(bay):
			_stand(k, "sta_gwall", az)
			Cat.block(k, 15.62, WALL + 0.2, az - 5.6, az + 5.6, 0.0, 3.72, 11.25)
	Cat.block(k, 15.62, WALL + 0.2, 0.0, 360.0, G, G + 1.90, 11.25)


## a seat of theirs: it is the right height for everybody, and nobody knows how that was done (part)
static func _seat_two(k: Kit) -> String:
	if not k.has_part("sta_seat"):
		var p := k.part("sta_seat", 0.0)
		p.lathe("m.sta_grey", PackedVector2Array([V(0.0, 0.0), V(0.165, 0.0), V(0.165, 0.0), V(0.165, 0.012), V(0.06, 0.05), V(0.045, 0.20), V(0.055, 0.34), V(0.17, 0.415), V(0.185, 0.43), V(0.185, 0.445), V(0.0, 0.445)]), 24)
		p.lathe("c.felt", PackedVector2Array([V(0.172, 0.445), V(0.168, 0.458), V(0.0, 0.460)]), 24)
	return "sta_seat"


static func _desk_two(k: Kit, w: float, d: float) -> String:
	var nm := "sta_desk_%d_%d" % [roundi(w * 100), roundi(d * 100)]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.bx("m.sta_pale", -w * 0.5, 0.722, -d * 0.5, w * 0.5, 0.76, d * 0.5, 0.016)
		for s: float in [-1.0, 1.0]:
			p.lathe_at("m.sta_grey", V(s * (w * 0.5 - 0.42), 0), PackedVector2Array([V(0.24, 0.0), V(0.24, 0.0), V(0.24, 0.012), V(0.10, 0.05), V(0.065, 0.16), V(0.065, 0.56), V(0.10, 0.67), V(0.24, 0.722)]), 24)
	return nm


static func _desks_two(k: Kit) -> void:
	P.seats(k, _seat_two(k), places()[3]["at"].map(func(q: Array) -> Array: return [q[0], 0.0, q[2], q[3]]), 0.18, 0.45)
	P.seats(k, _seat_two(k), places()[5]["at"].map(func(q: Array) -> Array: return [q[0], 0.0, q[2], q[3]]), 0.18, 0.45)
	var RN := RandomNumberGenerator.new()
	RN.seed = 29
	for a: float in LONG:
		k.push(S.turn(a))
		k.put(_desk_two(k, 2.9, 0.96), k.at(Vector3(0, 0, -11.95), PI * 0.5))
		k.sol_box(-0.48, 0.0, -13.40, 0.48, 0.78, -10.50)
		_desk_lamp(k, a, Vector3(0, 0.76, -12.45), DOWN)
		if a < 100.0 or a > 300.0:
			_laid_open(k, LONG.find(a) + 1)
		_on_desk(k, RN, a)
		k.put(P.open_book(k), k.at(Vector3(0.24, 0.762, -10.95), PI * 0.5 + RN.randf_range(-0.2, 0.2)))
		k.pop()
	for a: float in UNDER:
		k.push(S.turn(a))
		k.put(_desk_two(k, 2.1, 0.74), k.at(Vector3(0, 0, -14.62)))
		k.sol_box(-1.05, 0.0, -14.99, 1.05, 0.78, -14.25)
		_desk_lamp(k, a, Vector3(0, 0.76, -14.72), DOWN)
		k.put(P.open_book(k), k.at(Vector3(-0.52, 0.762, -14.50), RN.randf_range(-0.12, 0.12)))
		for i in 3:
			k.bx("m.sta_grey", 0.36 + 0.16 * i, 0.76, -14.86, 0.48 + 0.16 * i, 0.76 + 0.05 + 0.03 * ((i * 2 + int(a)) % 3), -14.70, 0.012, "b")
		k.pop()


## what is being weighed, counted or drawn on this one
static func _on_desk(k: Kit, RN: RandomNumberGenerator, a: float) -> void:
	if a < 40.0:      # a plate full of holes, and the paper it is being copied to, hole by hole
		k.bx("m.sta_grey", 0.10, 0.76, -11.80, 0.38, 0.768, -11.40, 0.003, "b")
		k.bx("m.parch", 0.08, 0.76, -12.30, 0.40, 0.762, -11.86, 0.0, "b")
		for j in 60:
			var c := Vector3(0.13 + 0.024 * (j % 10), 0.7685, -11.76 + 0.055 * (j / 10))
			if RN.randf() < 0.7:
				k.bx("m.black", c.x - 0.006, 0.768, c.z - 0.006, c.x + 0.006, 0.7688, c.z + 0.006, 0.0, "bnsew")
				if j < 37:
					k.bx("m.black", c.x - 0.006, 0.762, c.z - 0.465, c.x + 0.006, 0.7626, c.z - 0.453, 0.0, "bnsew")
	elif a < 100.0:      # stones for the stones: a model of a ring of them, in gravel
		k.lathe_at("m.sta_pale", V(0.22, -11.62), PackedVector2Array([V(0.0, 0.760), V(0.19, 0.760), V(0.19, 0.760), V(0.19, 0.775), V(0.18, 0.780), V(0.0, 0.778)]), 28)
		for j in 11:
			var c := V(0.22, -11.62) + Vector2.from_angle(TAU * j / 11.0) * 0.145
			k.push(k.at(Vector3(c.x, 0.778, c.y), -TAU * j / 11.0) * Transform3D(Basis(Vector3.RIGHT, 0.10 * sin(j * 3.1)), Vector3.ZERO))
			k.bx("m.rocks", -0.012, -0.004, -0.018, 0.012, 0.055 + 0.028 * absf(sin(j * 1.9)), 0.018, 0.005, "b")
			k.pop()
	elif a < 300.0:      # a pair of scales with nothing in one pan
		k.push(k.at(Vector3(0.22, 0.76, -11.65), 0.5))
		k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.07, 0.0), V(0.07, 0.012), V(0.012, 0.022), V(0.007, 0.27), V(0.0, 0.29)]), 16)
		k.tube("m.brass", PackedVector3Array([Vector3(-0.15, 0.292, 0), Vector3(0, 0.272, 0), Vector3(0.15, 0.252, 0)]), 0.0045, 6, true)
		for q: Array in [[-0.15, 0.292, 0.10], [0.15, 0.252, 0.06]]:
			for j in 3:
				k.tube("m.brassl", PackedVector3Array([Vector3(q[0], q[1], 0), Vector3(float(q[0]) + cos(TAU * j / 3.0) * 0.045, q[2], sin(TAU * j / 3.0) * 0.045)]), 0.0012, 4)
			k.push(k.at(Vector3(q[0], q[2], 0)))
			k.lathe("m.brass", PackedVector2Array([V(0.0, -0.010), V(0.030, -0.006), V(0.050, 0.002), V(0.0, -0.004)]), 16)
			k.pop()
		k.bx("m.sta_grey", 0.135, 0.056, -0.012, 0.165, 0.080, 0.014, 0.004, "")
		k.pop()
	else:      # the moon, forty nights of it on forty cards
		for j in 40:
			var c := Vector3(0.10 + 0.072 * (j % 5), 0.76, -12.36 + 0.105 * (j / 5))
			k.bx("m.parch", c.x - 0.030, 0.76, c.z - 0.044, c.x + 0.030, 0.7612, c.z + 0.044, 0.0, "b")
			k.push(k.at(Vector3(c.x, 0.7616, c.z)))
			k.lathe("m.black", PackedVector2Array([V(0.021, 0.0), V(0.0, 0.0)]), 14)
			var ph := absf(fmod(j / 20.0 + 0.2, 2.0) - 1.0)
			k.lathe("m.white", PackedVector2Array([V(0.004 + 0.0155 * ph, 0.0006), V(0.0, 0.0006)]), 12)
			k.pop()


## what one sees of the light between a slit and the wall: a leaf of it stands in every way, and the slats cut it in two
static func _blades(k: Kit) -> void:
	for j in 16:
		if j == 0 or j == 8:
			continue
		var az := EACH * j
		var lip := 8.7 if absf(wrapf(az, -180.0, 180.0)) < 80.0 else 12.7
		if [45.0, 315.0].has(az):
			lip = 13.8
		k.push(S.turn(az))
		var under: float = {8.7: 100.0, 12.7: 200.0, 13.8: 300.0}[lip]
		for i in 26:
			var r0 := lerpf(HUB + 0.02, 15.5, i / 26.0)
			var r1 := lerpf(HUB + 0.02, 15.5, (i + 1) / 26.0)
			var span := func(r: float) -> Array:
				var head := minf(4.7 + 0.18 * r, SPRING + (CROWN - SPRING) * (1.0 - pow((r - RM) / HW, 2.0)) - 0.02)
				var cut := 4.7 - (4.7 - G + 0.30) / lip * r
				return [maxf(0.02, 4.7 - 0.77 * r), head, cut]
			var a: Array = span.call(r0)
			var b: Array = span.call(r1)
			var n := Vector3.RIGHT
			if (r0 + r1) * 0.5 < lip:
				M.q4(k, "sh.sta_blade", [Vector3(0, a[0], -r0), Vector3(0, b[0], -r1), Vector3(0, b[1], -r1), Vector3(0, a[1], -r0)], [n, n, n, n], [V(r0, a[0]), V(r1, b[0]), V(r1, b[1]), V(r0, a[1])])
			else:
				M.q4(k, "sh.sta_blade", [Vector3(0, a[0], -r0), Vector3(0, b[0], -r1), Vector3(0, b[2], -r1), Vector3(0, a[2], -r0)], [n, n, n, n], [V(under + r0, a[0]), V(under + r1, b[0]), V(under + r1, b[2]), V(under + r0, a[2])])
				M.q4(k, "sh.sta_blade", [Vector3(0, G + 0.01, -r0), Vector3(0, G + 0.01, -r1), Vector3(0, b[1], -r1), Vector3(0, a[1], -r0)], [n, n, n, n], [V(400.0 + r0, G), V(400.0 + r1, G), V(400.0 + r1, b[1]), V(400.0 + r0, a[1])])
		k.pop()


# ------------------------------------------------------------------ THE DAY IT ENDED, two centimetres to the minute
## where a minute lies: r out from the middle, y over the table
static func minute(mn: float, r := DAY_R, y := 0.0) -> Vector3:
	return S.pol(r, DAY0 + (DAY1 - DAY0) * mn / 1440.0, DAY_H + y)


const CLOCKS := [96.0, 214.0, 468.0, 611.0, 748.0, 1003.0, 861.0, 1064.0, 1126.0]


static func _the_day(k: Kit) -> void:
	var r0 := DAY_R - DAY_D
	var r1 := DAY_R + DAY_D
	var n := 120
	var L := deg_to_rad(DAY1 - DAY0) * DAY_R
	for j in n:
		var a := lerpf(DAY0, DAY1, float(j) / n)
		var b := lerpf(DAY0, DAY1, float(j + 1) / n)
		var ua := L * j / n
		var ub := L * (j + 1) / n
		var up := Vector3.UP
		M.q4(k, "m.sta_day", [S.pol(r0, a, DAY_H), S.pol(r0, b, DAY_H), S.pol(r1, b, DAY_H), S.pol(r1, a, DAY_H)], [up, up, up, up], [V(ua, 0.0), V(ub, 0.0), V(ub, 2.0 * DAY_D), V(ua, 2.0 * DAY_D)])
	_hoop(k, "m.bas", r0, r1, DAY_H - 0.075, DAY_H, DAY0, DAY1, "t")
	for a: float in [DAY0, DAY1]:
		k.push(S.turn(a))
		var s := -1.0 if a == DAY0 else 1.0
		k.quad("m.bas", Vector3(0, DAY_H - 0.075, -r0), Vector3(0, DAY_H - 0.075, -r1), Vector3(0, DAY_H, -r1), Vector3(0, DAY_H, -r0), Vector3(s, 0, 0))
		k.pop()
	for j in 24:      # it stands on an hour each
		k.push(S.turn(DAY0 + (DAY1 - DAY0) * (j + 0.5) / 24.0))
		k.bx("m.bas", -0.11, 0.0, -DAY_R - 0.27, 0.11, DAY_H - 0.075, -DAY_R + 0.27, 0.012, "tb")
		k.pop()
	Cat.block(k, r0, r1, DAY0, DAY1, 0.0, DAY_H, 5.6)
	# what is known of it: nineteen things
	var put := func(mn: float, dr: float, yaw: float) -> void:
		var p := minute(mn, DAY_R + dr)
		k.push(S.turn(DAY0 + (DAY1 - DAY0) * mn / 1440.0) * k_at(Vector3(0, DAY_H, -DAY_R - dr), yaw))
		p.y = 0.0
	var tag := func(w: float) -> void:      # each has its slip
		k.bx("m.parch", -w, 0.0, 0.10, w, 0.0016, 0.155, 0.0, "b")
		for i in 2:
			k.bx("m.black", -w * 0.8, 0.0016, 0.116 + 0.016 * i, w * (0.7 - 0.35 * i), 0.0021, 0.121 + 0.016 * i, 0.0, "bnsew")
	put.call(371.0, 0.0, 0.3)      # a loaf that was in the oven
	k.push(Transform3D(Basis.from_scale(Vector3(1.5, 1.25, 0.92)), Vector3.ZERO))
	k.lathe("m.black", PackedVector2Array([V(0.0, 0.0), V(0.066, 0.0), V(0.080, 0.018), V(0.076, 0.044), V(0.052, 0.066), V(0.024, 0.074), V(0.0, 0.076)]), 20)
	k.pop()
	for i in 3:
		k.tube("m.sta_dark", PackedVector3Array([Vector3(-0.062 + 0.045 * i, 0.079 + 0.007 * (i % 2), -0.036), Vector3(-0.044 + 0.045 * i, 0.0915, 0.0), Vector3(-0.026 + 0.045 * i, 0.079, 0.036)]), 0.0042, 5, true)
	tag.call(0.05)
	k.pop()
	put.call(402.0, 0.05, -0.9)      # a child's shoe
	_shoe(k)
	tag.call(0.05)
	k.pop()
	put.call(415.0, -0.04, 0.15)      # a leaf out of a diary
	k.bx("m.parch", -0.055, 0.0, -0.080, 0.055, 0.0014, 0.080, 0.0, "b")
	for i in 7:
		k.bx("m.black", -0.044, 0.0014, -0.066 + 0.017 * i, 0.044 - 0.020 * ((i * 3) % 4) - (0.05 if i == 6 else 0.0), 0.0020, -0.062 + 0.017 * i, 0.0, "bnsew")
	tag.call(0.04)
	k.pop()
	put.call(540.0, 0.02, -0.2)      # a ticket, there and back
	k.bx("m.sta_pale", -0.036, 0.0, -0.018, 0.036, 0.0012, 0.018, 0.0, "b")
	k.bx("m.black", 0.004, 0.0012, -0.018, 0.006, 0.0018, 0.018, 0.0, "bnsew")
	tag.call(0.04)
	k.pop()
	put.call(655.0, 0.0, 0.0)      # a likeness, of a street
	k.bx("m.sta_grey", -0.075, 0.0, -0.055, 0.075, 0.004, 0.055, 0.001, "b")
	for i in 7:
		var x := -0.062 + 0.0185 * i
		k.bx("m.black", x, 0.004, 0.030 - 0.016 - 0.013 * ((i * 5) % 4), x + 0.013, 0.0046, 0.030, 0.0, "bnsew")
	tag.call(0.05)
	k.pop()
	put.call(702.0, 0.06, 0.6)      # a pair of glasses, whole
	for e: float in [-1.0, 1.0]:
		var ring := PackedVector3Array()
		for i in 15:
			ring.append(Vector3(e * 0.031 + cos(TAU * i / 14.0) * 0.022, 0.022 + sin(TAU * i / 14.0) * 0.020, 0.0))
		k.tube("m.brassl", ring, 0.0014, 5)
		k.tube("m.brassl", PackedVector3Array([Vector3(e * 0.053, 0.026, 0), Vector3(e * 0.055, 0.020, -0.055), Vector3(e * 0.052, 0.004, -0.108)]), 0.0014, 5)
	k.tube("m.brassl", PackedVector3Array([Vector3(-0.010, 0.030, 0), Vector3(0, 0.034, 0), Vector3(0.010, 0.030, 0)]), 0.0014, 5)
	tag.call(0.05)
	k.pop()
	put.call(830.0, -0.02, 0.0)      # a cup and its saucer, washed
	k.lathe("m.white", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.072, 0.012), V(0.070, 0.014), V(0.030, 0.007), V(0.020, 0.010), V(0.024, 0.014), V(0.036, 0.042), V(0.040, 0.066), V(0.037, 0.066), V(0.030, 0.030), V(0.0, 0.018)]), 22)
	k.tube("m.white", PackedVector3Array([Vector3(0.037, 0.056, 0), Vector3(0.058, 0.050, 0), Vector3(0.056, 0.030, 0), Vector3(0.034, 0.028, 0)]), 0.0035, 6)
	tag.call(0.05)
	k.pop()
	put.call(905.0, 0.03, -0.5)      # a key
	var bow := PackedVector3Array()
	for i in 13:
		bow.append(Vector3(cos(TAU * i / 12.0) * 0.016 - 0.045, 0.003, sin(TAU * i / 12.0) * 0.016))
	k.tube("m.iron2", bow, 0.0028, 5)
	k.tube("m.iron2", PackedVector3Array([Vector3(-0.029, 0.003, 0), Vector3(0.045, 0.003, 0)]), 0.003, 6, true)
	k.bx("m.iron2", 0.028, 0.0, 0.0, 0.042, 0.005, 0.018, 0.0, "b")
	tag.call(0.05)
	k.pop()
	put.call(931.0, 0.0, 0.2)      # half a pane of glass, and which way it fell
	k.face("g.green", PackedVector3Array([Vector3(-0.07, 0.003, 0.05), Vector3(0.05, 0.003, 0.06), Vector3(0.075, 0.003, -0.01), Vector3(0.01, 0.003, -0.055), Vector3(-0.055, 0.003, -0.03)]), Vector3.UP)
	k.tube("m.brass", PackedVector3Array([Vector3(-0.09, 0.004, -0.07), Vector3(0.05, 0.004, -0.085)]), 0.002, 5, true)
	tag.call(0.05)
	k.pop()
	for j in 9:      # nine clocks from nine places, no two within an hour of each other
		var mn: float = CLOCKS[j]
		put.call(mn, [0.02, -0.14, 0.10, -0.02, 0.18, -0.16, 0.02, 0.16, -0.06][j], [0.3, -0.2, 0.1, 0.0, -0.4, 0.2, 0.5, -0.1, -0.3][j])
		_clock(k, j, mn)
		tag.call(0.05)
		k.pop()
	put.call(1431.0, -0.12, 0.0)      # and the candle
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.050, 0.008), V(0.022, 0.010), V(0.016, 0.022), V(0.016, 0.030), V(0.0, 0.030)]), 18)
	k.lathe("m.days", PackedVector2Array([V(0.012, 0.026), V(0.0125, 0.085), V(0.009, 0.092), V(0.0, 0.088)]), 14)
	k.tube("m.black", PackedVector3Array([Vector3(0, 0.088, 0), Vector3(0.001, 0.097, 0), Vector3(0.005, 0.102, 0)]), 0.0012, 5, true)
	tag.call(0.05)
	k.pop()
	# at its end what has been made of it lies open, and beside that lie the pencils
	k.push(S.turn(262.5))
	k.put(P.open_book(k), k.at(Vector3(0, DAY_H, -9.42), PI))
	for i in 3:
		k.tube("m.redd" if i == 1 else "m.sta_dark", PackedVector3Array([Vector3(0.30 + 0.02 * i, DAY_H + 0.004, -9.33), Vector3(0.32 + 0.015 * i, DAY_H + 0.004, -9.50 + 0.02 * i)]), 0.0035, 6, true)
	k.pop()
	for j in 16:
		_hung(k, lerpf(DAY0 + 4.0, DAY1 - 4.0, j / 15.0), DAY_R, DOWN + 2.42, 5.42, DOWN, 1.15, 4.4)


## as long as a hand, its toe to +z, and somebody has tied it well
static func _shoe(k: Kit) -> void:
	var rows: Array = []
	for i in 19:
		var t := i / 18.0                                      # from the heel to the toe
		var w := (0.021 + 0.010 * sin(PI * clampf(t * 1.05 - 0.10, 0.0, 1.0))) * sqrt(clampf(1.0 - pow(absf(t * 2.0 - 1.0), 7.0), 0.0, 1.0)) + 0.002
		var h := lerpf(0.054, 0.046, smoothstep(0.0, 0.3, t)) * (1.0 - 0.52 * smoothstep(0.45, 0.95, t))
		var into := smoothstep(0.02, 0.06, t) * (1.0 - smoothstep(0.50, 0.54, t))      # how far one can put a foot in
		var row := PackedVector3Array()
		for j in 15:
			var u := j / 7.0 - 1.0
			var y := h * pow(1.0 - pow(absf(u), 5.0), 0.45)
			if absf(u) < 0.80:
				y = lerpf(y, 0.016, into)
			row.append(Vector3(u * w, 0.006 + y, -0.074 + 0.148 * t))
		rows.append(row)
	k.sheet("m.bark", rows, false, 1.0, true)
	var sole := PackedVector2Array()
	for i in 28:
		var t := 0.5 - 0.5 * cos(TAU * i / 28.0)
		var w := (0.023 + 0.010 * sin(PI * clampf(t * 1.05 - 0.10, 0.0, 1.0))) * sqrt(clampf(1.0 - pow(absf(t * 2.0 - 1.0), 7.0), 0.0, 1.0)) + 0.0015
		sole.append(V(w * (1.0 if i < 14 else -1.0), -0.077 + 0.154 * t))
	k.prism("m.black", sole, 0.0, 0.008, {})
	for i in 3:
		k.tube("c.maro", PackedVector3Array([Vector3(-0.017, 0.041 - 0.003 * i, 0.004 + 0.012 * i), Vector3(0.0, 0.0535 - 0.0045 * i, 0.006 + 0.012 * i), Vector3(0.017, 0.041 - 0.003 * i, 0.008 + 0.012 * i)]), 0.0016, 4, true)
	for e: float in [-1.0, 1.0]:
		k.tube("c.maro", PackedVector3Array([Vector3(0, 0.054, 0.004), Vector3(e * 0.014, 0.062, 0.002), Vector3(e * 0.020, 0.054, 0.008), Vector3(e * 0.004, 0.053, 0.005)]), 0.0015, 4, true)


static func k_at(p: Vector3, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), p)


## a clock that has stopped: of several sorts, and each at its own minute
static func _clock(k: Kit, j: int, mn: float) -> void:
	var s: float = [1.0, 0.55, 1.25, 0.42, 1.1, 0.8, 0.5, 1.35, 0.7][j]
	var key: String = ["m.brass", "m.sta_grey", "m.sta_dark", "m.brass", "m.iron2", "m.verd", "m.sta_pale", "m.sta_dark", "m.brass"][j]
	var flat: bool = j in [1, 3, 6, 8]
	k.push(Transform3D(Basis.IDENTITY if flat else Basis(Vector3.RIGHT, PI * 0.5 - 0.12), Vector3(0, 0.0 if flat else 0.058 * s, 0)))
	k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.050 * s, 0.0), V(0.055 * s, 0.006), V(0.055 * s, 0.020), V(0.049 * s, 0.026), V(0.047 * s, 0.021)]), 24)
	k.lathe("m.white", PackedVector2Array([V(0.047 * s, 0.021), V(0.0, 0.021)]), 24)
	for i in 12:
		k.push(k.at(Vector3(0, 0.0212, 0), TAU * i / 12.0))
		k.bx("m.black", -0.0012 * s, 0.0, -0.043 * s, 0.0012 * s, 0.0006, -0.036 * s, 0.0, "bnsew")
		k.pop()
	for q: Array in [[fmod(mn / 60.0, 12.0), 0.024, 0.0022], [fmod(mn, 60.0) / 5.0, 0.038, 0.0014]]:
		k.push(k.at(Vector3(0, 0.0222, 0), -TAU * float(q[0]) / 12.0))
		k.bx("m.black", -float(q[2]) * s, 0.0, -float(q[1]) * s, float(q[2]) * s, 0.0007, 0.006 * s, 0.0, "bnsew")
		k.pop()
	k.pop()
	if not flat:
		k.bx(key, -0.030 * s, 0.0, -0.016, 0.030 * s, 0.010 * s, 0.024, 0.002, "b")


# ------------------------------------------------------------------ A PIECE OF A HULL
## a place on it: u along (0 at the torn end), v up it; d proud of its skin
static func _skin(u: float, v: float, d := 0.0) -> Vector3:
	var lean := 0.30
	var bend := 0.16 * sin(PI * clampf(v, 0.0, 1.0) * 0.9 + 0.1)
	var o := bend + d
	return Vector3((u - 0.5) * 3.1, 0.22 + v * 1.62 * cos(lean) + o * sin(lean), -v * 1.62 * sin(lean) + o * cos(lean))


static func _hull(k: Kit) -> void:
	k.push(S.turn(180.0) * k_at(Vector3(-0.35, 0, -14.05), 0.0))
	var torn := func(u: float) -> float: return 0.80 + 0.085 * sin(u * 7.0 + 0.7) + 0.045 * sin(u * 19.0 + 1.0) + 0.022 * sin(u * 47.0) - 0.30 * smoothstep(0.86, 1.02, u) - 0.12 * smoothstep(0.10, -0.02, u)
	var foot := func(u: float) -> float: return 0.0 if u < 0.62 else 0.10 * smoothstep(0.62, 1.0, u) + 0.018 * sin(u * 41.0 + 2.0)
	for back in 2:
		var rows: Array = []
		for j in 15:
			var row := PackedVector3Array()
			for i in 61:
				var u := i / 60.0
				row.append(_skin(u, lerpf(foot.call(u), torn.call(u), j / 14.0), -0.085 * back))
			rows.append(row)
		k.sheet("m.sta_pale" if back == 0 else "m.iron2", rows, false, 1.0 if back == 0 else -1.0)
	for e in 2:      # the edges: how thick it was, and that it was made in layers
		for lay in 3:
			var rows: Array = []
			for d in 2:
				var row := PackedVector3Array()
				for i in 61:
					var u := i / 60.0
					row.append(_skin(u, (torn if e == 0 else foot).call(u), -0.085 * (lay + d) / 3.0))
				rows.append(row)
			k.sheet(["m.sta_pale", "m.lead", "m.iron2"][lay], rows, false, 1.0, true)
	for u: float in [0.0, 1.0]:
		var rows: Array = []
		for d in 2:
			var row := PackedVector3Array()
			for i in 13:
				row.append(_skin(u, lerpf(foot.call(u), torn.call(u), i / 12.0), -0.085 * d))
			rows.append(row)
		k.sheet("m.sta_pale", rows, false, 1.0, true)
	# where it was riveted to the next, and to what was behind
	for i in 26:
		for v: float in [0.09, 0.62]:
			var u := 0.03 + 0.0377 * i
			if v < torn.call(u) - 0.05 and v > foot.call(u) + 0.03 and (v < 0.5 or i % 5 == 0):
				k.ball("m.sta_pale", _skin(u, v, 0.002), 0.011, 6, 0.8)
	# the lower half of a name: the plate is torn through the middle of its letters. Whoever painted it did not hurry
	for q: Array in [[[0.045, 1.0], [0.045, 0.36], [0.175, 0.36], [0.175, 1.0]], [[0.110, 0.36], [0.110, 0.62]], [[0.320, 1.0], [0.320, 0.33]], [[0.320, 0.62], [0.252, 0.62]], [[0.320, 0.46], [0.252, 0.46]],
		[[0.445, 1.0], [0.445, 0.60]], [[0.445, 0.60], [0.407, 0.565], [0.390, 0.47], [0.407, 0.375], [0.445, 0.34], [0.483, 0.375], [0.500, 0.47], [0.483, 0.565], [0.445, 0.60]],
		[[0.570, 1.0], [0.570, 0.80], [0.590, 0.70], [0.640, 0.655], [0.690, 0.70], [0.710, 0.80], [0.710, 1.0]], [[0.640, 0.655], [0.640, 0.33]], [[0.775, 1.0], [0.835, 0.33], [0.872, 0.33]], [[0.945, 1.0], [0.945, 0.33], [0.915, 0.33]]]:
		for j in q.size() - 1:
			var a := V(q[j][0], q[j][1])
			var b := V(q[j + 1][0], q[j + 1][1])
			var d := V((b.x - a.x) * 3.1, (b.y - a.y) * 1.62).normalized()
			var side := V(-d.y / 3.1, d.x / 1.62) * 0.058
			var ends := V(d.x / 3.1, d.y / 1.62) * 0.056
			var rows: Array = []
			for i in 11:
				var p := (a - ends).lerp(b + ends, i / 10.0)
				var l := p - side
				var r := p + side
				rows.append(PackedVector3Array([_skin(l.x, minf(l.y, torn.call(l.x) - 0.004), 0.004), _skin(r.x, minf(r.y, torn.call(r.x) - 0.004), 0.004)]))
			k.sheet("m.redd", rows, false, 1.0, true)
	for x: float in [-1.0, 0.85]:      # what it stands on, and what it leans against
		k.bx("m.chis", x - 0.16, 0.0, -0.42, x + 0.16, 0.24, 0.34, 0.020, "b")
		k.bx("m.sta_dark", x - 0.05, 0.24, -0.62, x + 0.05, 1.62, -0.52, 0.010, "b")
		k.bx("m.sta_dark", x - 0.05, 0.24, -0.55, x + 0.05, 0.32, 0.10, 0.008, "b")
	k.sol_box(-1.6, 0.0, -0.66, 1.6, 1.9, 0.38)
	k.pop()
	k.push(S.turn(180.0) * k_at(Vector3(1.72, 0, -13.10), 0.0))
	_lectern(k, "m.sta_grey")
	k.pop()


# ------------------------------------------------------------------ A DOOR THAT BELONGS TO NOTHING
static func _nowhere(k: Kit, z: Variant) -> void:
	k.push(S.turn(202.5) * k_at(Vector3(0.55, 0, -13.75), 0.0))
	k.bx("m.chis", -0.95, 0.0, -0.42, 0.95, 0.07, 0.42, 0.015, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("m.sta_grey", minf(s * 0.53, s * 0.68), 0.07, -0.13, maxf(s * 0.53, s * 0.68), 2.42, 0.13, 0.030, "b")
		k.sol_box(minf(s * 0.53, s * 0.68), 0.0, -0.13, maxf(s * 0.53, s * 0.68), 2.4, 0.13)
	k.bx("m.sta_grey", -0.68, 2.27, -0.13, 0.68, 2.42, 0.13, 0.030, "")
	k.sol_hull(PackedVector3Array([Vector3(-0.95, 0, -0.62), Vector3(0.95, 0, -0.62), Vector3(-0.95, 0, 0.62), Vector3(0.95, 0, 0.62), Vector3(-0.95, 0.07, -0.42), Vector3(0.95, 0.07, -0.42), Vector3(-0.95, 0.07, 0.42), Vector3(0.95, 0.07, 0.42)]))
	for j in 4:      # (what it was fixed to went with the house)
		k.tube("m.iron2", PackedVector3Array([Vector3(0.68, 0.5 + 0.52 * j, 0.03), Vector3(0.76 + 0.02 * (j % 2), 0.49 + 0.52 * j, 0.03), Vector3(0.78, 0.46 + 0.52 * j, 0.03)]), 0.011, 6, true)
	k.pop()
	P.door(z, "sta.nowhere", S.turn(202.5, DOWN) * k_at(Vector3(0.55, 0.07, -13.75), 0.0), 1.06, 2.20, {"one": true, "key": "m.sta_pale", "strap": "m.sta_grey", "near": 1.35, "back": 0.0, "speed": 0.8, "sound": 0.35, "name": "a door"})
	k.push(S.turn(202.5) * k_at(Vector3(-1.35, 0, -13.20), 0.0))
	_lectern(k, "m.sta_grey")
	k.pop()


## nine arcologies as somebody saw them from the road, three great plates against the wall, and today's leaf
static func _things_two(k: Kit) -> void:
	k.push(S.turn(157.5) * k_at(Vector3(0, 0, -13.75), 0.0))
	k.bx("m.chis", -1.75, 0.0, -0.42, 1.75, 0.88, 0.42, 0.020, "b")
	k.bx("m.sta_grey", -1.80, 0.88, -0.46, 1.80, 0.90, 0.46, 0.006, "")
	k.sol_box(-1.80, 0.0, -0.46, 1.80, 0.92, 0.46)
	var x := -1.55
	for j in 9:
		var h: float = [0.42, 0.30, 0.56, 0.24, 0.62, 0.36, 0.48, 0.27, 0.40][j]
		k.push(k.at(Vector3(x + (0.10 if j == 0 else 0.0), 0.90, -0.12 + 0.06 * (j % 2))))
		_arcology(k, j, h)
		k.bx("m.parch", -0.05, 0.0, 0.20, 0.05, 0.0014, 0.24, 0.0, "b")
		k.pop()
		x += [0.36, 0.33, 0.32, 0.34, 0.33, 0.31, 0.30, 0.30, 0.0][j]
	k.put(P.open_book(k), k.at(Vector3(1.32, 0.90, 0.33), 0.12))
	k.pop()
	for q: Array in [[86.0, 1.3, 2.7, 0.0], [94.6, 1.1, 2.3, 0.4], [270.4, 1.5, 2.9, 0.8], [279.0, 1.0, 2.1, 1.3]]:      # moulds: what came out of them nobody has seen
		k.push(S.turn(q[0]) * k_at(Vector3(0, 0, -15.62), 0.0) * Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3.ZERO))
		var w: float = q[1]
		var h: float = q[2]
		k.bx("m.sta_pale", -w * 0.5, 0.0, -0.02, w * 0.5, h, 0.07, 0.020, "")
		k.bx("m.sta_grey", -w * 0.5 + 0.10, 0.10, 0.07, w * 0.5 - 0.10, h - 0.10, 0.074, 0.0, "n")
		for i in 3:
			for c in 2:
				var at := Vector3((c - 0.5) * w * 0.42, h * (0.20 + 0.30 * i), 0.074)
				var r := w * (0.10 + 0.07 * fposmod(float(q[3]) + i * 0.7 + c * 0.45, 1.0))
				k.lathe_z("m.lead", at, r + 0.03, 0.030, 28, false)
				k.lathe_z("m.black", at + Vector3(0, 0, 0.001), r, 0.031, 28, false)
				k.lathe_z("m.sta_grey", at + Vector3(0, 0, 0.002), r * 0.62, 0.036, 28, false)
		k.pop()
		k.push(S.turn(q[0]))
		k.sol_box(-w * 0.5, 0.0, -15.98, w * 0.5, h, -15.45)
		k.pop()
	k.push(S.turn(0.0) * k_at(Vector3(0, 0, -6.90), PI))
	_lectern(k, "m.sta_grey", true)
	k.pop()


static func _arcology(k: Kit, j: int, h: float) -> void:
	match j:
		0:      # terraces
			for i in 7:
				var w := 0.13 - 0.016 * i
				k.bx("m.white", -w, h * i / 7.0, -w, w, h * (i + 1) / 7.0 - 0.004, w, 0.003, "b")
		1:      # a drum under a lid
			k.lathe("m.sta_pale", PackedVector2Array([V(0.12, 0.0), V(0.12, h * 0.8), V(0.12, h * 0.8), V(0.135, h * 0.82), V(0.135, h * 0.9), V(0.135, h * 0.9), V(0.03, h), V(0.0, h)]), 28)
		2:      # three that lean together
			for i in 3:
				var a := TAU * i / 3.0
				k.push(k.at(Vector3(cos(a) * 0.075, 0, sin(a) * 0.075)))
				k.taper("m.white", PackedVector2Array([V(-0.05, -0.05), V(0.05, -0.05), V(0.05, 0.05), V(-0.05, 0.05)]), 0.0, PackedVector2Array([V(-0.02 - cos(a) * 0.05, -0.02 - sin(a) * 0.05), V(0.02 - cos(a) * 0.05, -0.02 - sin(a) * 0.05), V(0.02 - cos(a) * 0.05, 0.02 - sin(a) * 0.05), V(-0.02 - cos(a) * 0.05, 0.02 - sin(a) * 0.05)]), h)
				k.pop()
		3:      # a ring, and what is left out of it
			for i in 22:
				k.push(k.at(Vector3.ZERO, TAU * i / 26.0))
				k.bx("m.sta_pale", 0.085, 0.0, -0.014, 0.135, h * (0.75 + 0.25 * sin(i * 0.5)), 0.014, 0.002, "b")
				k.pop()
		4:      # one tower
			k.lathe("m.sta_grey", PackedVector2Array([V(0.085, 0.0), V(0.060, h * 0.18), V(0.048, h * 0.5), V(0.052, h * 0.82), V(0.040, h * 0.94), V(0.010, h), V(0.0, h)]), 24)
		5:      # half of one
			k.taper("m.white", PackedVector2Array([V(-0.12, -0.10), V(0.10, -0.10), V(0.10, 0.10), V(-0.12, 0.10)]), 0.0, PackedVector2Array([V(-0.09, -0.07), V(-0.02, -0.07), V(-0.05, 0.05), V(-0.09, 0.07)]), h)
			k.bx("m.sta_pale", 0.03, 0.0, 0.02, 0.17, 0.05, 0.13, 0.008, "b")
		6:      # a spindle
			k.lathe("m.white", PackedVector2Array([V(0.05, 0.0), V(0.10, h * 0.25), V(0.115, h * 0.42), V(0.10, h * 0.6), V(0.045, h * 0.85), V(0.0, h)]), 8)
		7:      # under a hill, and only its door
			k.lathe("m.moss", PackedVector2Array([V(0.15, 0.0), V(0.14, h * 0.2), V(0.10, h * 0.45), V(0.0, h * 0.6)]), 20)
			k.bx("m.sta_grey", -0.035, 0.0, 0.09, 0.035, 0.09, 0.15, 0.003, "b")
		_:      # not finished
			for i in 4:
				k.bx("m.sta_dark", -0.10 + 0.05 * i, 0.0, -0.006, -0.088 + 0.05 * i, h * (1.0 - 0.2 * i), 0.006, 0.0, "b")
			k.bx("m.sta_dark", -0.12, 0.0, -0.10, 0.10, 0.012, 0.10, 0.002, "b")


# ------------------------------------------------------------------ LIGHT: what the sand brings down, and what one brings oneself
const GREEN := Color(1.0, 0.98, 0.70)
const DAYL := Color(1.0, 0.90, 0.74)

static func _light(_k: Kit, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sta_alab", "energy", 1.30, 0.030)
	host.call("with_day", "p.sta_slit", "energy", 2.6, 0.04)
	host.call("with_day", "sh.sta_blade", "energy", 1.0, 0.0)
	# the lantern: one light in the middle of the shaft, and fourteen windows for it to come out by
	z.star(z.omni(Vector3(0, 5.2, 0), DAYL, 7.5, 19.0, {"att": 0.85, "shadow": true, "size": 0.22, "spec": 0.35, "fog": 1.5, "cube": true, "name": "Lantern"}))
	for j in 8:
		var az := 22.5 + 45.0 * j
		z.star(z.area(S.pol(HUB + 0.16, az, 3.2), S.pol(1.0, az, 0.0), 2.6, 4.4, DAYL, 0.34, 13.0, {"spec": 0.3, "fog": 0.4, "name": "Alab%d" % j}))
	for az: float in [0.0, 120.0, 240.0]:      # (and what the vault has of it)
		z.star(z.omni(S.pol(7.3, az, 6.4), DAYL, 0.55, 9.0, {"att": 1.0, "spec": 0.0, "fog": 0.0, "gi": 0}))
	# the drum: the same light, as fourteen blades
	z.star(z.omni(Vector3(0, DOWN + 4.7, 0), Color(0.95, 0.95, 0.90), 15.0, 21.0, {"att": 0.70, "shadow": true, "size": 0.10, "spec": 0.5, "fog": 3.2, "cube": true, "name": "Blades"}))
	for j in 4:
		z.star(z.omni(S.pol(6.6, 45.0 + 90.0 * j, DOWN + 3.0), Color(0.92, 0.95, 1.0), 0.45, 8.0, {"att": 1.0, "spec": 0.0, "fog": 0.0}))
	# what never goes out: one by the door, one where books are given out, one at the foot of the way from the sand, one over the end of the day
	for q: Array in [[S.pol(HUB + 0.42, BYWAY[0], 2.30), 0.9, 6.0], [S.pol(HUB + 0.42, BYWAY[1], 2.30), 0.9, 6.0], [S.pol(14.7, 208.0, 2.25), 1.3, 6.5], [S.turn(213.75) * Vector3(0.05, 1.24, -12.62), 0.7, 4.0], [S.pol(7.4, 180.0, DOWN + 2.7), 1.0, 7.0], [minute(1405.0, DAY_R, DOWN + 1.0), 0.8, 5.0]]:
		z.omni(q[0], GREEN, q[1], q[2], {"att": 1.2, "spec": 0.3, "fog": 0.5})
	z.bounce(Vector3(0, 3.9, 0), Vector3(33.6, 9.4, 33.6), {"energy": 1.05, "prop": 0.58, "without": ["m.brass", "m.brassl", "m.gilt", "m.sta_dark"]})
	z.bounce(Vector3(0, DOWN + 3.9, 0), Vector3(33.6, 9.4, 33.6), {"energy": 1.0, "prop": 0.55, "more": true, "without": ["m.brass", "m.brassl", "m.gilt", "sh.sta_blade"]})
	for y: float in [0.0, DOWN]:
		for e: float in [-1.0, 1.0]:
			z.probe(Vector3(0, y + 4.0, e * 8.2), Vector3(32.4, 8.3, 16.4), {"off": Vector3(0, -1.9, e * 0.2 - e * 1.6), "far": 34.0, "blend": 0.6})
	z.dust(Vector3(0, 3.6, 0), Vector3(24, 6.4, 24), 340, Color(1.0, 0.95, 0.84), 0.010)
	z.dust(Vector3(0, DOWN + 3.6, 0), Vector3(24, 6.4, 24), 260, Color(0.96, 0.97, 1.0), 0.010)
	z.set_meta("airs", [
		{"box": AABB(Vector3(-17, DOWN - 1.0, -17), Vector3(34, 8.8, 34)), "fog": 4.6, "exp": 1.5}])


## SOMEBODY WALKS IN, AND A LAMP COMES ON. A glass to every lamp, and five lights for all of them: they go to whichever burn brightest
static func _wake(z: Variant) -> void:
	var host: Node = z.host
	var glass: Array = []
	var lit := PackedFloat32Array()
	lit.resize(lamps.size())
	for j in lamps.size():
		var q := Kit.new()
		var desk := int(lamps[j][1]) == 1
		var pr := PackedVector2Array([V(0.158, -0.045), V(0.156, 0.0), V(0.125, 0.052), V(0.060, 0.082), V(0.016, 0.090)]) if desk else PackedVector2Array([V(0.150, -0.055), V(0.142, -0.020), V(0.100, 0.045), V(0.045, 0.085), V(0.018, 0.098)])
		q.lathe("g.sta_lamp", pr, 20)
		q.lathe("g.sta_lamp", pr, 20, 0.0, TAU, true)
		glass.append(z.mover("Glass%d" % j, q, Transform3D(Basis.IDENTITY, lamps[j][0])))
	var pool: Array = []
	for j in 5:
		var l: OmniLight3D = z.omni(Vector3(0, 3.0 - j * 0.1, 9.0), GREEN, 0.0, 4.8, {"att": 1.15, "spec": 0.35, "fog": 0.7, "gi": 0, "name": "Wake%d" % j})
		pool.append({"l": l, "of": -1})
	var mine: OmniLight3D = z.omni(Vector3(0, 1.0, 9.0), Color(0.66, 1.0, 0.68), 0.0, 5.2, {"att": 1.2, "spec": 0.25, "fog": 0.6, "gi": 0, "name": "Carried"})
	var st := {"t": 0.0, "mine": false}
	var hook: Vector3 = S.turn(210.4) * Vector3(-0.70 + 0.28 * 5, 1.60, -15.83)
	var hung := Kit.new()
	hung.put(_carried(hung), Transform3D.IDENTITY)
	var last: Node3D = z.mover("LastLamp", hung, Transform3D(Basis.IDENTITY, hook))
	var u: Dictionary = {}
	var b: Dictionary = {}
	u = z.use(hook + Vector3(0, -0.2, 0), "Take a lamp", func(_c: Dictionary) -> bool:
		st["mine"] = true
		last.visible = false
		u["off"] = true
		b["off"] = false
		host.call("sound", "latch", z.transform * hook, 0.5)
		return true, {"id": "lamp", "name": "Lamps on hooks", "sub": "Green glass, and no flame", "reach": 2.2, "shapes": [last]})
	b = z.use(hook + Vector3(0, -0.05, 0), "Hang up the lamp", func(_c: Dictionary) -> bool:
		st["mine"] = false
		last.visible = true
		u["off"] = false
		b["off"] = true
		host.call("sound", "latch", z.transform * hook, 0.5)
		return true, {"id": "lamp.back", "name": "An empty hook", "sub": "The glass is still warm", "reach": 2.2, "off": true, "boxes": [[hook.x - 0.07, hook.y - 0.07, hook.z - 0.07, hook.x + 0.07, hook.y + 0.07, hook.z + 0.07]]})
	z.tick(func(dt: float) -> void:
		var me: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		if bool(st["mine"]):
			var cam: Node3D = host.get("cam")
			var inside := absf(me.x) < 20.0 and absf(me.z) < 20.0 and me.y > DOWN - 1.0 and me.y < 9.0
			mine.light_energy = move_toward(mine.light_energy, 1.5 if inside else 0.0, dt * 2.0)
			if cam != null:
				var at: Vector3 = z.transform.affine_inverse() * (cam.global_position + cam.global_basis * Vector3(0.34, -0.42, -0.45))
				mine.position = mine.position.lerp(at, 1.0 - exp(-dt * 9.0))
		elif mine.light_energy > 0.0:
			mine.light_energy = move_toward(mine.light_energy, 0.0, dt * 2.0)
		if float(called[1]) > 0.0:
			called[1] = float(called[1]) - dt
		st["t"] = float(st["t"]) + dt
		if float(st["t"]) < 0.06:
			return
		var step: float = st["t"]
		st["t"] = 0.0
		if absf(me.x) > 24.0 or absf(me.z) > 30.0:
			return
		var best: Array = []
		for j in lamps.size():
			var p: Vector3 = lamps[j][0]
			var near := Vector2(p.x - me.x, p.z - me.z).length() < (3.9 if lit[j] < 0.02 else 4.6) and p.y - me.y > 0.4 and p.y - me.y < 3.8
			var want := 1.0 if near or (int(called[0]) == j and float(called[1]) > 0.0) else 0.0
			if want == 0.0 and lit[j] == 0.0:
				continue
			if want > 0.0 and lit[j] == 0.0:
				host.call("sound", "tick", z.transform * p, 0.22)
			lit[j] = move_toward(lit[j], want, step * (1.5 if want > 0.0 else 0.32))
			((glass[j] as Node3D).get_child(0) as GeometryInstance3D).set_instance_shader_parameter("lit", lit[j])
			var d := p.distance_to(me + Vector3(0, 1.5, 0))
			best.append([lit[j] / (1.0 + 0.10 * d * d), j])
		best.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
		var now := {}
		for q: Array in best.slice(0, pool.size()):
			now[q[1]] = true
		for q: Dictionary in pool:      # (whoever has one keeps it: a light does not jump)
			if int(q["of"]) >= 0 and now.has(q["of"]):
				now.erase(q["of"])
			else:
				q["of"] = -1
		for q: Dictionary in pool:
			var l: OmniLight3D = q["l"]
			if int(q["of"]) < 0 and not now.is_empty():
				q["of"] = now.keys()[0]
				now.erase(q["of"])
				l.position = (lamps[q["of"]][0] as Vector3) + Vector3(0, -0.10, 0)
				l.omni_range = lamps[q["of"]][3]
			l.light_energy = lit[q["of"]] * float(lamps[q["of"]][2]) * 1.35 if int(q["of"]) >= 0 else 0.0
			l.visible = l.light_energy > 0.001)

