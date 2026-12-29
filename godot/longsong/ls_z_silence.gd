extends RefCounted
## BROTHER SILENCE (longsong/PLAN.md; origin 36, 58, 138). A corridor with five doors, all the same, and behind the fifth a hum.
##   Five Doors         a narrow barrel, white over dark red. Five lamps, each a hand lower than the one before; the floor is worn most of all toward the last door.
##   four elders        four rooms of one plan, twelve metres deep and three wide, each with a shaft of sky at its far end, and four sections: a boat turned over (the North Desk),
##                      jack arches of brick (the Thief), courses of stone that lean together until one goes through a neck (Weights), a white barrel that rises toward the light and
##                      has nothing left in it (the Eldest but One)
##   the fifth          cut out of the rock. A mat, a wall, a bowl, a bed nobody has slept in; at the far end a hanging, and a line of light round it
##   the Radio Room     the Ancients' set, as long as a boat, on stocks, with valves for masts; the vault over it is quilted and full of wire
##   the Map Room       the crater twelve metres across, sawn out of boards, and its seas are glass with a lamp under them. A gallery with a round hole goes about it, hung from the net
##                      of the vault, and on that a lamp with a lid: one turn of a crank, and the Dark goes over the country
##   the Map Makers     the one room here with daylight: a roof like a saw, open to the north
##   the Wardrobe       under the radio: brick arches, and other people's clothes, by country
##   the Way Out        a stair down thirteen metres, to a door that has no handle outside
## Axes: the zone's own (x east, y up, z south).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const OX := 36.0
const OZ := 138.0                       # (a floor's wear is drawn in the world's metres)
# the corridor and the five
const CX := -21.1
const DZ := [-4.5, -0.7, 3.1, 6.9, 10.5]
const E0 := -19.0
const E1 := -6.6
const SHAFT := 1.05                     # how deep the shafts of sky are
# the radio, and the wardrobe under it
const RX0 := -4.4
const RX1 := 9.0
const RZ0 := -3.4
const RZ1 := 12.0
const RZM := 4.3
const RY := 1.70                        # where the quilted vault leaves the wall
const RH := 2.50
const SETC := Vector3(2.35, 0.0, 2.55)
const SETL := 4.70                      # half as long
const SETW := 1.16                      # half as wide
const POST := [-2.75, -0.92, 0.92, 2.75]    # where they sit along it
const WELL := Vector2(-3.0, -1.0)
const WR := 1.22
const WY := -5.0
# the map
const MC := Vector2(20.2, 4.3)
const MR := 5.92                        # the relief's edge
const MTOP := 0.56
const MGY := 3.0                        # the gallery
const MGR := 6.50
const MSP := 4.85                       # the net springs here
const MRISE := 2.15
const PLY := 0.030                      # one board of the relief
# the map makers
const DX0 := 31.4
const DX1 := 44.0
const DBAY := 3.85
# the way out
const SY := -18.0
const SC := Vector3(0.0, 0.0, 15.4)




# ------------------------------------------------------------------ WORDS (BUILDING.md 6)
const NOTES := [
	{"kind": "look", "id": "card", "name": "A card", "say": "Read the card", "sub": "It is rather thick", "p": Vector3(-20.35, 1.5, 9.50), "reach": 1.9, "toward": Vector3(-19.82, 1.50, 9.50), "box": [-19.86, 1.40, 9.36, -19.795, 1.60, 9.64],
		"title": "Sixty-one", "text": "*Brother Silence is under a vow.*\n\n*He has been for sixty-one years.*\n\nThe number is on a slip of its own. There is another slip under it, and another under that."},
	{"kind": "look", "id": "eight", "name": "Eight bowls", "say": "Look at the bowls", "sub": "They have come out empty", "p": Vector3(-20.45, 1.4, 11.30), "reach": 1.9, "toward": Vector3(-19.93, 1.24, 11.36), "box": [-20.08, 1.16, 11.12, -19.80, 1.36, 11.60],
		"title": "Eight portions", "text": "One spoon has been bent, for a left hand. On the rim of one of the bowls somebody has painted a very small cat, so as to know it again.\n\nOn the other side of the door there is one hermit."},
	{"kind": "look", "id": "tins", "name": "Nine tins", "say": "Look at the tins", "sub": "One is of another make", "p": Vector3(-17.5, 1.5, -3.95), "reach": 1.9, "toward": Vector3(-17.5, 1.42, -3.28), "wide": 1.4, "box": [-18.27, 1.334, -3.37, -16.77, 1.49, -3.21],
		"title": "Nine tins", "text": "They went north, eleven years ago, and eight came back as they had gone. The seventh was left up there, on purpose, for somebody.\n\nFour years later this one came instead, by a carter. It is not from here, and it is full."},
	{"kind": "look", "id": "fold", "name": "A map", "say": "Look at the map", "sub": "It stands up by itself", "p": Vector3(-7.75, 1.2, -4.62), "reach": 1.9, "toward": Vector3(-7.20, 0.79, -4.50), "wide": 1.2, "box": [-7.64, 0.765, -5.22, -6.76, 0.83, -3.78],
		"title": "One map", "text": "It has been folded so often that the folds have worn through, and two valleys and a bridge have gone with them.\n\nThe elder knows what was there, and has been asked to write it in. On a slip it says: *When I am back.* The slip is old."},
	{"kind": "look", "id": "locks", "name": "Forty locks", "say": "Look at the locks", "sub": "All of them are open", "p": Vector3(-13.55, 1.5, 0.35), "reach": 2.2, "toward": Vector3(-13.55, 1.47, 0.93), "wide": 3.4, "box": [-15.42, 0.85, 0.86, -11.68, 2.09, 1.0],
		"title": "Forty", "text": "Every one has a label: a town, a door, and how long it took. The first took a night. The last took less time than one needs to read the label.\n\nUnder most of them it says what was behind it. *A broom.* *Somebody asleep.*"},
	{"kind": "look", "id": "shut", "name": "A lock", "say": "Look at the lock", "sub": "It is shut", "p": Vector3(-8.40, 1.1, -1.15), "reach": 1.9, "toward": Vector3(-8.43, 0.80, -1.75), "box": [-8.57, 0.764, -1.94, -8.29, 0.84, -1.56],
		"title": "Nine years", "text": "It came by the ordinary post, with no key and no name. The elder could have had it open on the same evening.\n\nIt has been on that cloth for nine years. Nobody had ever given the elder one before."},
	{"kind": "read", "id": "nights", "name": "A book of nights", "say": "Read in it", "sub": "It is not the keepers'", "p": Vector3(-9.30, 1.35, 4.10), "reach": 1.9, "toward": Vector3(-9.30, 1.0, 4.60), "box": [-9.58, 0.96, 4.38, -9.02, 1.12, 4.80],
		"title": "What each night was short of", "text": "*In grams.*\n\n*3 Ceppaṭampar.* | 880\n*4.* | 880\n*5.* | 890\n*6.* | 890\n*7.* | 890\n*8.* | 900\n*9.* | 900\n*10.* | 900\n*11.* | 900\n*12.* | 910\n\n*I have used other sand, and another room, and a balance which I made myself.*\n\n*I have weighed myself as well. I am as I was.*"},
	{"kind": "look", "id": "pack", "name": "A pack, and boots", "say": "Look at the pack", "sub": "By the door", "p": Vector3(-18.0, 0.9, 7.70), "reach": 1.9, "toward": Vector3(-18.05, 0.35, 8.28), "wide": 1.2, "box": [-18.68, 0.0, 7.95, -17.34, 1.05, 8.60],
		"title": "Packed", "text": "It is light. There is bread in it, changed every Sanḍē, and a letter for whoever has the room next: which board creaks, and when the light comes.\n\nThe bed is stripped. The elder sleeps in the chair, so as to keep nobody waiting."},
	{"kind": "look", "id": "bed", "name": "A bed", "say": "Look at the bed", "sub": "The sheet is as tight as a drum", "p": Vector3(-11.8, 1.1, 10.45), "reach": 2.0, "toward": Vector3(-11.8, 0.5, 11.45), "wide": 1.9, "box": [-12.88, 0.0, 10.98, -10.72, 0.62, 12.0],
		"title": "Linen", "text": "It is changed on Sanḍē with everybody's, and goes to the laundry as it came.\n\nThe laundry has never said anything. They fold it more slowly than the rest."},
	{"kind": "look", "id": "bell", "name": "A bell on a spring", "say": "Look at the bell", "sub": "There is wool in it", "p": Vector3(-7.45, 1.6, 11.20), "reach": 2.0, "toward": Vector3(-7.42, 2.06, 11.84), "box": [-7.54, 1.98, 11.77, -7.30, 2.22, 11.92],
		"title": "Once, for soup", "text": "Its wire goes down through the floor. With the wool in it, it moves and makes no sound.\n\nIt moves once for soup. What is to be done if it should move twice is written up on the other side of the door. It has not been needed."},
	{"kind": "read", "id": "log", "name": "The log", "say": "Read the log", "sub": "Last night is still open", "book": "sil.log", "p": Vector3(8.00, 1.4, 7.55), "reach": 1.9, "toward": Vector3(8.58, 1.06, 7.55), "box": [8.28, 1.0, 7.18, 8.88, 1.24, 7.92],
		"title": "The log", "text": "Every hour is in it, and who sat there, and what the weather did to the wire."},
	{"kind": "read", "id": "stations", "name": "Nineteen houses, by ear", "say": "Read it", "sub": "How one knows them", "book": "sil.stations", "p": Vector3(8.15, 1.4, 6.15), "reach": 1.8, "toward": Vector3(8.83, 1.10, 6.15), "box": [8.62, 1.05, 5.86, 9.0, 1.18, 6.44],
		"title": "Nineteen houses", "text": "What each of them sounds like, before it has said who it is."},
	{"kind": "read", "id": "voth", "name": "News of the family", "say": "Read it", "sub": "Under a set that stands by itself", "book": "sil.voth", "p": Vector3(5.85, 1.35, 10.80), "reach": 1.8, "toward": Vector3(5.92, 0.79, 11.28), "box": [5.66, 0.758, 11.08, 6.18, 0.86, 11.48],
		"title": "News of the family", "text": "Aunts, uncles, and what they have been doing. Eleven have written."},
	{"kind": "look", "id": "four", "name": "Chair four", "say": "Look at chair four", "sub": "Somebody has just got up", "p": Vector3(0.55, 1.1, 5.75), "reach": 1.9, "toward": Vector3(1.10, 0.75, 5.35), "box": [0.62, 0.0, 4.95, 1.66, 0.98, 5.85],
		"title": "Chair four", "text": "The cup is warm. The porridge has been brought here, and has a skin on it.\n\nOn the desk lies a pair of phones. There is somebody in them, very small, who is still speaking."},
	{"kind": "look", "id": "came", "name": "A desk by itself", "say": "Look at the three trays", "sub": "One of them is empty", "p": Vector3(6.75, 1.25, -2.30), "reach": 2.1, "toward": Vector3(6.75, 0.95, -3.10), "wide": 1.0, "box": [5.85, 0.74, -3.36, 7.65, 1.38, -2.71],
		"title": "How it came", "text": "Before a slip goes down to the house, somebody decides how it came here. There is a dish of road dust, and a box of rings for the legs of pigeons.\n\nA card over the desk says: *When it rains, not by telescope.*"},
	{"kind": "look", "id": "clocks", "name": "Nineteen clocks", "say": "Look at the clocks", "sub": "Each has the hour of somewhere", "p": Vector3(7.9, 1.6, 1.6), "reach": 2.6, "toward": Vector3(8.96, 2.1, 1.4), "wide": 5.0, "box": [8.90, 1.2, -1.70, 9.0, 3.72, 7.90],
		"title": "Hours", "text": "They have been hung as the places lie, more or less, and so there is a hole in the middle, where the sea is.\n\nOne has stopped, at seven minutes past two. It is wound on Sanḍē with the others."},
	{"kind": "read", "id": "snouts", "name": "A report on the floor", "say": "Pick it up, and read", "sub": "Between Beasts and Peoples", "book": "sil.snouts", "p": Vector3(11.45, 0.9, -0.62), "reach": 1.9, "toward": Vector3(10.85, 0.03, -0.62), "box": [10.53, 0.0, -1.0, 11.17, 0.045, -0.28],
		"title": "On the neighbours", "text": "It could be put on neither shelf, and nobody would leave it on the bare floor. A clean cloth has been laid under it."},
	{"kind": "look", "id": "ninth", "name": "A peg", "say": "Look down at the peg", "sub": "It is in none of the eight colours", "p": Vector3(20.2, 4.5, -2.55), "reach": 2.6, "toward": Vector3(20.2, 1.35, 4.30), "wide": 0.8, "box": [20.10, 0.9, 4.20, 20.30, 1.70, 4.40], "view": 14.0,
		"title": "A ninth colour", "text": "It has been taken out four times, in the evening, and put into the box, and the box has been locked.\n\nThe clerks no longer ask one another. From below one does not see it."},
	{"kind": "look", "id": "plates", "name": "Twenty-four plates in the floor", "say": "Look at the plate", "sub": "A hole in it, as wide as a finger", "p": Vector3(13.71, 3.9, 0.50), "reach": 2.0, "toward": Vector3(14.057, 3.0, 0.753), "box": [14.007, 3.0, 0.703, 14.107, 3.012, 0.803],
		"title": "One for every hour", "text": "The lamp stands in one of them, and has its current from there. By day it goes round after the sun, from hole to hole. When work is over somebody puts it back at three in the afternoon, because of the shadows."},
	{"kind": "read", "id": "planet", "name": "The seventh planet", "say": "Read it", "sub": "Six columns", "book": "sil.planet", "p": Vector3(35.0, 1.5, 10.55), "reach": 1.9, "toward": Vector3(35.0, 1.22, 11.42), "box": [34.60, 1.198, 11.14, 35.40, 1.30, 11.70],
		"title": "The seventh planet", "text": "What was seen of it, by whom, and through what."},
	{"kind": "look", "id": "white", "name": "A map that is white in the middle", "say": "Look at the map", "sub": "Two lamps are kept on it", "p": Vector3(37.8, 1.3, 4.65), "reach": 2.0, "toward": Vector3(37.8, 0.77, 3.55), "wide": 2.8, "box": [36.42, 0.762, 2.74, 39.18, 0.82, 4.36],
		"title": "White", "text": "It is drawn as far as somebody has gone and come back.\n\nIn the corner is the day on which it was to be finished. The day has been struck out and put off, nine times, in nine hands."},
	{"kind": "read", "id": "kuran", "name": "A sheet with holes in it", "say": "Read what goes with it", "sub": "A lamp has been put under it", "book": "sil.kuran", "p": Vector3(41.65, 1.35, 10.35), "reach": 1.9, "toward": Vector3(42.45, 0.86, 10.35), "wide": 1.3, "box": [42.02, 0.845, 9.58, 43.08, 0.875, 11.14],
		"title": "Pricked with a pin", "text": "Held against a lamp, the holes make a line."},
	{"kind": "look", "id": "ready", "name": "A drawing of a room", "say": "Look at the drawing", "sub": "There is no house round it", "p": Vector3(33.35, 1.6, 11.05), "reach": 1.9, "toward": Vector3(33.35, 1.5, 11.98), "box": [32.99, 0.98, 11.95, 33.71, 2.04, 12.0],
		"title": "3.70 by 5.20", "text": "Two hundred and eleven people told it, each of them alone, and no line had to be drawn twice.\n\nUnder it somebody has asked where this is. The answer has been cut out, with a knife, very neatly."},
	{"kind": "read", "id": "stool", "name": "A drawing of a stool", "say": "Read what goes with it", "sub": "Three legs, and quite small", "book": "sil.vault", "p": Vector3(41.60, 1.5, 11.42), "reach": 1.9, "toward": Vector3(42.50, 1.5, 11.98), "box": [42.17, 1.03, 11.95, 42.93, 2.06, 12.0],
		"title": "The stool at the fourth door", "text": "It has been drawn from the front, and from above."},
	{"kind": "look", "id": "hanger", "name": "A hanger", "say": "Look at the empty hanger", "sub": "Among eleven grey and black ones", "p": Vector3(-1.75, -3.55, 7.25), "reach": 1.9, "toward": Vector3(-1.906, -3.42, 6.52), "box": [-2.02, -3.56, 6.28, -1.80, -3.28, 6.76],
		"title": "Out", "text": "*One coat, black, with a hood. One pair of boots, the second best. Nothing in the pockets.*\n\nIt ought to have been back on Firaiḍē. Beside it somebody has made a very small dot."},
	{"kind": "read", "id": "hat", "name": "A block for a hat", "say": "Read the slip", "sub": "The hat has been lent", "book": "sil.pile", "p": Vector3(5.15, -3.45, 9.65), "reach": 1.9, "toward": Vector3(5.15, -3.50, 10.35), "box": [5.02, -5.0, 10.20, 5.28, -3.36, 10.50],
		"title": "Lent", "text": "One hat, of leather, with a bracket for a lamp."},
	{"kind": "look", "id": "small", "name": "Small things on felt", "say": "Look along the shelf", "sub": "One square has nothing on it", "p": Vector3(-2.65, -3.7, 11.05), "reach": 1.9, "toward": Vector3(-2.65, -4.05, 11.80), "wide": 3.0, "box": [-4.12, -4.07, 11.62, -1.13, -3.97, 12.0],
		"title": "What gave them away", "text": "Each of these was in somebody's pocket, or on a finger, and somebody else saw it.\n\nThe last square is empty. On its slip it says: *Said thank you.*"},
	{"kind": "read", "id": "coat", "name": "What is sewn into a coat", "say": "Read it", "sub": "A leaf, folded small, and half out of the seam", "book": "sil.throne", "p": Vector3(5.12, -3.65, -0.10), "reach": 1.9, "toward": Vector3(5.12, -4.18, -0.84), "box": [4.88, -4.21, -0.98, 5.36, -4.14, -0.64],
		"title": "From a frontier", "text": "It has come across the sea in a seam, folded eight times."},
	{"kind": "look", "id": "gone", "name": "Robes, and shoes under them", "say": "Look at the robes", "sub": "They are of this house", "p": Vector3(2.9, -3.55, 11.05), "reach": 2.0, "toward": Vector3(2.9, -3.9, 11.86), "wide": 3.8, "box": [0.92, -5.0, 11.60, 5.18, -3.14, 12.0],
		"title": "Until they are back", "text": "Whoever goes out by this door hangs up their own things first. Nobody moves them. On the oldest there is dust, and nobody speaks of the dust.\n\nThere are four things in this house that nobody counts. This is one."},
	{"kind": "look", "id": "last", "name": "A slip by the door", "say": "Read the slip", "sub": "The last thing one reads here", "p": Vector3(-0.35, -16.5, 16.15), "reach": 1.9, "toward": Vector3(-0.72, -16.54, 16.76), "box": [-0.90, -16.66, 16.62, -0.58, -16.42, 16.90],
		"title": "Before one opens it", "text": "*Say your name aloud. Which hand do you eat with?*\n\nUnderneath, small, in another hand: *Come back.*"},
]
const HOLDS := [
	{"is": "casket", "id": "sil.tin", "p": Vector3(-13.12, 0.88, -2.18), "yaw": 0.0, "w": 0.36, "d": 0.24, "h": 0.13, "of": "m.iron2", "trim": "m.iron", "name": "A tin box", "sub": "It has a lock, and that is open too", "says": "What was in the elder's pockets, on the night of coming in over the wall. In the morning there was a key as well, to the front door. It has never been used.",
		"in": [{"name": "In the box", "sub": "And some fluff", "with": [["key", 1], ["chip", 1], ["lens", 1]]}]},
	{"is": "coffer", "id": "sil.hours", "p": Vector3(-2.35, 0.0, 11.68), "yaw": 180.0, "w": 1.0, "d": 0.5, "h": 0.52, "of": "ra.hull2", "trim": "m.brass", "name": "A chest of old logs", "sub": "All of them for the same hour", "says": "Two in the morning, for a hundred and three years. On each line there is a date, who was there, and *Nothing*.",
		"in": [{"name": "In the chest", "sub": "The last one is not full", "with": [["bookling", 1], ["slip", 2], ["pen", 1]]}]},
	{"is": "basket", "id": "sil.pockets", "p": Vector3(6.42, -4.24, -1.11), "yaw": 0.0, "w": 0.32, "d": 0.32, "h": 0.13, "name": "What was in the pockets", "sub": "A coat that has been lent comes back with something in it", "says": "They are kept for a year. Now and then somebody comes down and looks for a button.",
		"in": [{"name": "In the basket", "sub": "Crumbs, from a good many places", "with": [["beads", 1], ["watch", 1], ["salt", 1]]}]},
]
const LIES := [
	["valve", -4.10, 0.76, 7.31, 40.0, "Somebody has written a day on it", 1],
	["pen", 39.70, 0.76, 3.85, 60.0, "For the white part", 1],
	["seal", 6.05, -4.24, -0.62, 20.0, "It belongs to nobody in this house", 1],
]
const HINTS := {
	"Put a piece on": {"kind": "use", "id": "stove", "name": "A stove", "sub": "It has never been out"},
	"Put an eye to the hole": {"kind": "use", "id": "store", "name": "A door", "sub": "It leans, and leads nowhere"},
	"Put an ear to the wall": {"kind": "use", "id": "hum", "name": "The wall before the mat", "sub": "A round place on it is as smooth as a bowl"},
	"Turn the dial": {"kind": "use", "id": "dial", "name": "The dial", "sub": "Twelve places on it have been rubbed by a thumb"},
	"Move the peg": {"kind": "use", "id": "peg", "name": "A yellow peg", "sub": "It stands by a lake, within reach"},
	"Put it back": {"kind": "use", "id": "peg2", "name": "A yellow peg", "sub": "It stood by the lake"},
	"Turn the crank": {"kind": "use", "id": "dark", "name": "A lamp with a lid", "sub": "The lid goes round by a crank"},
	"Turn round": {"kind": "use", "id": "turn", "name": "A glass in three leaves", "sub": "The step before it is hollow in two places"},
}
const LINES := {"dial": ["DialWheel"], "peg": ["Peg"], "peg2": ["Peg"], "four": ["ChairFour"], "dark": ["Lid"]}


static func places() -> Array:
	var set8: Array = []
	for i in 8:
		if i != 3:
			var q := _seat_at(i)
			set8.append([q[0], 0.0, q[1], q[2]])
	set8.append([6.45, 0.0, RZ1 - 1.28, 180.0])
	var table: Array = []
	for az: float in [238.0, 262.0, 40.0, 77.0, 131.0, 172.0]:
		var p := S.pol(MR + 0.72, az)
		table.append([snappedf(MC.x + p.x, 0.001), 0.0, snappedf(MC.y + p.z, 0.001), fposmod(az + 180.0, 360.0)])
	var easels: Array = []
	for q: Array in EASELS:
		var o := Vector3(q[0], 0, q[1]) + Basis(Vector3.UP, q[2]) * Vector3(0.05, 0, 0.86)
		easels.append([snappedf(o.x, 0.001), 0.0, snappedf(o.z, 0.001), snappedf(fposmod(-rad_to_deg(float(q[2])), 360.0), 0.1)])
	return [
		{"id": "sil.listen", "room": "sil.radio", "name": "The set", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.485, "at": set8},
		{"id": "sil.pegs", "room": "sil.map", "name": "Round the country", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.485, "at": table},
		{"id": "sil.easel", "room": "sil.draw", "name": "The sloping tables", "acts": ["WORK"], "work": "draw", "pose": "sit", "h": 0.455, "at": easels},
		{"id": "sil.needle", "room": "sil.wardrobe", "name": "The mending table", "acts": ["WORK"], "work": "mend", "pose": "sit", "h": 0.455, "at": [[4.88, WY, -0.03, 0.0], [6.20, WY, -1.85, 180.0], [7.12, WY, -0.83, 270.0]]},
		{"id": "sil.north", "room": "sil.e1", "name": "A bunk between two ribs", "acts": ["SLEEP"], "pose": "lie", "h": 0.50, "at": [[-14.90, 0.0, -5.53, 270.0]]},
		{"id": "sil.loft", "room": "sil.e2", "name": "A bed over the door", "acts": ["SLEEP"], "pose": "lie", "h": 2.44, "at": [[-18.42, 0.0, -0.95, 0.0]]},
		{"id": "sil.stone", "room": "sil.e3", "name": "A bed as hard as a bench", "acts": ["SLEEP"], "pose": "lie", "h": 0.50, "at": [[-17.20, 0.0, 4.38, 270.0]]},
		{"id": "sil.chair", "room": "sil.e4", "name": "A chair that looks at the door", "acts": ["SLEEP", "REST"], "pose": "sit", "h": 0.485, "at": [[-11.30, 0.0, 7.25, 270.0]]},
		{"id": "sil.keep", "room": "sil.corridor", "name": "Across from the fifth door", "acts": ["KEEP"], "pose": "stand", "h": 0.0, "at": [[-22.02, 0.0, 9.55, 80.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "sil.pot", "room": "sil.radio", "kind": "a kettle that is never cold", "good": "butter_tea", "kg": 0.0, "m3": 0.014, "p": [RX0 + 0.40, 0.90, 7.02], "n": 1},
		{"id": "sil.jar", "room": "sil.radio", "kind": "a jar", "good": "tsampa", "kg": 8.0, "m3": 0.022, "p": [RX0 + 0.24, 0.0, 7.78], "n": 1},
		{"id": "sil.gear", "room": "sil.wardrobe", "kind": "a tray of boots, by the road", "good": "order_gear", "kg": 60.0, "m3": 0.18, "p": [4.55, WY, -3.09], "n": 8},
		{"id": "sil.cloth", "room": "sil.wardrobe", "kind": "bolts on a rack", "good": "cloth", "kg": 80.0, "m3": 0.32, "p": [8.79, WY, -1.20], "n": 40},
	]




# ------------------------------------------------------------------ small things of one's own
static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func rnd(a: float, b := 0.0) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


## a box by its two corners, whichever way round
static func bx(k: Kit, key: String, a: Vector3, b: Vector3, ch := 0.0, skip := "") -> void:
	k.bx(key, minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z), maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z), ch, skip)


static func pts(a: Array) -> PackedVector3Array:
	var p := PackedVector3Array()
	for q: Array in a:
		p.append(Vector3(q[0], q[1], q[2]))
	return p


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("si.lime"):
		return
	var s := func(file: String, lib: String, o: Dictionary) -> ShaderMaterial:
		var f := ShaderMaterial.new()
		f.shader = load("res://longsong/shaders/" + file)
		if lib != "":
			var t: Texture2D = m.call("tex", lib, "albedo")
			if t != null:
				f.set_shader_parameter("alb", t)
			var a: Color = m.call("avg", lib)
			f.set_shader_parameter("mean_c", Vector3(a.r, a.g, a.b))
		for q: String in o:
			f.set_shader_parameter(q, o[q])
		return f
	# the corridor
	LsMats.variant(m, "m.lime", "si.lime", {"tint": "f2e8d8", "gain": 1.0, "nscale": 0.18, "calm": 0.6, "macro_k": 0.5, "gi": Color(0.62, 0.57, 0.48)})
	LsMats.variant(m, "m.lime", "si.soot", {"tint": "a08c78", "gain": 0.34, "nscale": 0.3, "macro_k": 1.0, "cast": false})
	LsMats.variant(m, "m.red", "si.dado", {"tile": 2.6, "tint": "dccabe", "gain": 0.86, "sat": 0.28, "rough_mul": 0.8, "gi": Color(0.24, 0.15, 0.12)})
	LsMats.variant(m, "m.beam", "si.rib", {"tint": "e0b898", "gain": 0.85, "gi": Color(0.15, 0.10, 0.07)})
	LsMats.variant(m, "m.hone", "si.hone", {"tint": "cfc0b0", "gain": 0.85})
	LsMats.variant(m, "m.plank", "si.door", {"tint": "d8a47c", "gain": 0.80, "rough_mul": 0.8})
	LsMats.variant(m, "m.timb", "si.bowl", {"tint": "dca070", "gain": 0.72, "rough_mul": 0.55})
	LsMats.variant(m, "m.pale", "si.spoon", {"tint": "f0d0a0", "gain": 0.8, "rough_mul": 0.7})
	LsMats.variant(m, "m.white", "si.bud", {"tint": "fff6f0", "gain": 1.0, "cast": false})
	LsMats.variant(m, "m.parch", "si.card", {"tint": "f2e8d2", "gain": 1.0})
	var way := PackedVector4Array()
	for line: Array in [[[CX, -7.2, 0.44], [CX + 0.02, 7.6, 0.42], [CX + 0.5, 10.1, 0.46], [-19.2, 10.5, 0.44]], [[CX + 0.1, -5.4, 0.20], [-19.3, -4.5, 0.22]], [[CX + 0.1, -1.6, 0.13], [-19.3, -0.7, 0.13]],
			[[CX + 0.1, 2.2, 0.24], [-19.3, 3.1, 0.24]], [[CX + 0.1, 6.0, 0.18], [-19.3, 6.9, 0.18]]]:
		for j in line.size():
			way.append(Vector4(float(line[j][0]) + OX, float(line[j][1]) + OZ, 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var ways := way.size()
	way.resize(36)
	LsMats.variant(m, "f.flag", "si.floor", {"tint": "cbb8a4", "gain": 0.62, "sat": 0.6, "slab": Vector2(0.86, 0.62), "worn": way, "worn_n": ways, "worn_k": 0.9, "worn_to": Vector2(1.6, -0.10), "worn_rag": 0.3, "gi": Color(0.20, 0.17, 0.14)})
	# the North Desk's
	LsMats.variant(m, "m.pale", "sn.board", {"tint": "ead2b0", "gain": 0.86, "gi": Color(0.40, 0.31, 0.21)})
	LsMats.variant(m, "m.timb", "sn.rib", {"tint": "dcb48c", "gain": 0.80, "gi": Color(0.22, 0.15, 0.10)})
	LsMats.variant(m, "f.woodl", "sn.floor", {"gain": 0.80})
	for nm: String in ["sn.felt", "st.felt", "sw.felt", "se.felt", "sb.felt", "wa.felt"]:
		LsMats.variant(m, "c.wool", nm, {"tint": "b8a688", "gain": 1.9})
	LsMats.variant(m, "c.wool", "sn.fur", {"tint": "8a6e54", "gain": 1.6, "tile": 0.35, "nscale": 1.3})
	LsMats.variant(m, "c.grey", "sn.curt", {"tint": "707860", "gain": 1.5})
	# the Thief's
	LsMats.variant(m, "m.bricks", "st.brick", {"tint": "dcc6b0", "gain": 0.94, "sat": 0.46, "gi": Color(0.26, 0.19, 0.14)})
	LsMats.variant(m, "m.lime", "st.lime", {"tint": "ddd0ba", "gain": 0.80, "nscale": 0.6, "gi": Color(0.42, 0.37, 0.30)})
	LsMats.variant(m, "c.dark", "st.cloth", {"tint": "342c30", "gain": 1.6})
	LsMats.variant(m, "m.pale", "st.door", {"tint": "8a9a92", "gain": 0.60, "sat": 0.30, "gi": Color(0.15, 0.17, 0.16)})      # (a hundred years of rain, and before that a green)
	LsMats.variant(m, "m.pale", "st.fresh", {"tint": "e8cda4", "gain": 0.92, "gi": Color(0.42, 0.34, 0.24)})
	LsMats.variant(m, "f.brick", "st.floor", {"gain": 0.74, "sat": 0.5})
	LsMats.variant(m, "m.iron2", "st.steel", {"tint": "dfe0e2", "gain": 1.5, "rough_mul": 0.75})
	# the Elder of Weights'
	LsMats.variant(m, "m.chis", "sw.stone", {"tint": "d6c8b4", "gain": 0.92, "sat": 0.6, "gi": Color(0.34, 0.29, 0.23)})
	LsMats.variant(m, "m.sand", "sw.sand", {})
	LsMats.variant(m, "m.sand", "ra.dust", {"tint": "a08a70", "gain": 0.8})      # (road dust, from no road in particular)
	LsMats.variant(m, "c.white", "sw.sack", {"tint": "d6c09a", "gain": 1.05, "tile": 0.35})
	LsMats.variant(m, "f.shell", "sw.floor", {"gain": 0.72, "sat": 0.6})
	# the Eldest but One's
	LsMats.variant(m, "m.lime", "se.lime", {"tint": "eee6da", "gain": 0.90, "nscale": 0.35, "gi": Color(0.62, 0.58, 0.52)})
	LsMats.variant(m, "m.lime", "se.pale", {"tint": "fffaf0", "gain": 1.12, "nscale": 0.2, "cast": false})
	LsMats.variant(m, "f.wood", "se.floor", {"gain": 0.95})
	# the fifth cell
	LsMats.variant(m, "m.drill", "sb.rock", {"tint": "cabdb0", "gain": 0.72, "sat": 0.5, "tile": 1.7, "nscale": 1.0, "gi": Color(0.20, 0.18, 0.165)})
	m.call("add", "sb.hang", {"s": "sn_glow", "lib": "cloth.wool.fulled", "glow": Vector3(0.80, 0.10, 0.035), "energy": 0.17, "tile": 0.6, "rim": 0.8})
	LsMats.variant(m, "m.hone", "sb.slick", {"tint": "c2b6aa", "gain": 0.74, "sat": 0.4, "rough_mul": 0.7, "cast": false})
	LsMats.variant(m, "f.gran", "sb.floor", {"tint": "a89c92", "gain": 0.55, "sat": 0.3})
	LsMats.variant(m, "f.gran", "wa.grit", {"tint": "a89c92", "gain": 0.55, "sat": 0.3})
	LsMats.variant(m, "c.white", "sb.sheet", {"tint": "f0ebdf", "gain": 1.0})
	# the Radio Room
	m.call("add", "ra.quilt", {"mat": s.call("ls_silence_quilt.gdshader", "cloth.wool.fulled", {}), "gi": Color(0.10, 0.125, 0.09)})
	LsMats.variant(m, "m.lime", "ra.vault", {"tint": "f0e2c6", "gain": 0.86, "nscale": 0.3, "gi": Color(0.52, 0.45, 0.34)})
	LsMats.variant(m, "m.iron", "ra.iron", {"tint": "a8b0a0", "gain": 1.0, "gi": Color(0.05, 0.05, 0.045)})
	LsMats.variant(m, "m.lime", "ra.end", {"tint": "dcceb0", "gain": 0.78, "nscale": 0.5, "gi": Color(0.40, 0.35, 0.27)})
	LsMats.variant(m, "m.maho", "ra.hull", {"tint": "e6c0a0", "gain": 1.45, "sat": 0.66, "rough_mul": 0.72, "gi": Color(0.14, 0.075, 0.045)})
	LsMats.variant(m, "m.plank", "ra.hull2", {"tint": "d8ac84", "gain": 0.92, "gi": Color(0.16, 0.10, 0.07)})
	LsMats.variant(m, "m.brassd", "ra.brass", {"gain": 1.05})
	LsMats.variant(m, "m.brz2", "ra.copper", {"tint": "f0a884", "gain": 1.25})
	LsMats.variant(m, "m.lack", "ra.black", {"gain": 1.0, "rough_mul": 0.6})
	LsMats.variant(m, "m.shell", "ra.ivory", {"tint": "f2e6c8", "gain": 1.0})
	LsMats.variant(m, "m.white", "ra.china", {"tint": "f6f2ea", "gain": 1.0, "rough_mul": 0.35})
	LsMats.variant(m, "m.bas", "ra.slate", {"gain": 0.9, "rough_mul": 0.6})
	LsMats.variant(m, "c.felt", "ra.baize", {"gain": 0.75})
	LsMats.variant(m, "c.grey", "ra.felt", {"tint": "aaa48e", "gain": 1.55, "nscale": 0.5, "gi": Color(0.20, 0.185, 0.15)})
	LsMats.variant(m, "c.grey", "ra.feltw", {"tint": "8f8571", "gain": 1.05, "nscale": 0.2, "rough_add": 0.05, "cast": false})
	LsMats.variant(m, "m.brz2", "ra.shade", {"tint": "c88a66", "gain": 0.62, "metal": 0.5, "rough_mul": 0.8})
	LsMats.variant(m, "c.maro", "ra.seat", {"tint": "6a3a26", "gain": 1.6, "rough_mul": 0.55, "nscale": 0.3})
	var w2 := PackedVector4Array()
	for line: Array in [[[-4.6, 10.4, 0.44], [-1.6, 10.0, 0.42], [2.35, 9.0, 0.60], [5.4, 7.6, 0.45], [5.9, 4.0, 0.40], [9.2, 4.0, 0.55]], [[5.9, 4.0, 0.30], [5.2, -2.2, 0.28], [2.4, -2.9, 0.26], [-0.6, -2.2, 0.28], [-1.2, 3.4, 0.30], [-0.7, 8.2, 0.30], [0.4, 9.4, 0.30]],
			[[-1.0, 0.4, 0.26], [-2.0, -0.2, 0.3]]]:
		for j in line.size():
			w2.append(Vector4(float(line[j][0]) + OX, float(line[j][1]) + OZ, 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var n2 := w2.size()
	w2.resize(36)
	LsMats.variant(m, "f.flag", "ra.floor", {"lib": "wood.timber", "lib2": "wood.timber", "grain": 1.0, "slab": Vector2(0.19, 2.6), "tile": 1.7, "tint": "bca48c", "gain": 0.70, "sat": 0.5, "joint": 0.004, "joint_metal": 0.0, "joint_col": Vector3(0.010, 0.007, 0.006),
		"rough_mul": 0.40, "rough_add": 0.05, "vary": 0.24, "worn": w2, "worn_n": n2, "worn_k": 0.85, "worn_to": Vector2(1.6, -0.05), "worn_rag": 0.35, "gi": Color(0.13, 0.09, 0.06)})
	m.call("add", "ra.valve", {"mat": s.call("ls_silence_valve.gdshader", "", {}), "gi": Color(1.0, 0.45, 0.14), "cast": false})
	m.call("add", "ra.valveb", {"mat": s.call("ls_silence_valve.gdshader", "", {"hot": Vector3(0.55, 0.35, 1.0), "haze": Vector3(0.04, 0.12, 0.95), "energy": 2.0}), "gi": Color(0.10, 0.18, 0.9), "cast": false})
	m.call("add", "ra.dial", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.66, 0.32), "energy": 1.15, "tile": 0.7, "rim": 0.7, "lit": 1.0})
	m.call("add", "ra.gauge", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.76, 0.46), "energy": 0.42, "tile": 0.3, "rim": 0.8, "lit": 1.0})
	m.call("add", "ra.pilot", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.50, 0.16), "energy": 2.6, "tile": 0.4, "rim": 0.8, "lit": 1.0})
	m.call("add", "ra.cold", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.50, 0.16), "energy": 0.03, "tile": 0.4, "rim": 0.8})
	m.call("add", "ra.clock", {"mat": s.call("ls_chronicle_clock.gdshader", "", {"stopped": 2.117}), "gi": Color(0.55, 0.50, 0.40), "cast": false})
	# the Map Room
	LsMats.variant(m, "m.plank", "mp.wall", {"tint": "c49c7c", "gain": 0.62, "gi": Color(0.11, 0.08, 0.055)})
	LsMats.variant(m, "m.lime", "mp.vault", {"tint": "e8e2d2", "gain": 0.90, "nscale": 0.3, "gi": Color(0.58, 0.56, 0.50)})
	LsMats.variant(m, "m.beam", "mp.net", {"tint": "d8ac88", "gain": 0.78, "gi": Color(0.14, 0.09, 0.06)})
	LsMats.variant(m, "m.maho", "mp.table", {"tint": "e8b490", "gain": 1.35, "rough_mul": 0.7, "gi": Color(0.12, 0.065, 0.04)})
	LsMats.variant(m, "m.plank", "mp.deck", {"tint": "caa282", "gain": 0.72, "gi": Color(0.12, 0.085, 0.06)})
	LsMats.variant(m, "m.brassd", "mp.brass", {})
	LsMats.variant(m, "m.iron", "mp.iron", {})
	LsMats.variant(m, "f.flag", "mp.floor", {"tint": "a89888", "gain": 0.44, "sat": 0.4, "slab": Vector2(1.1, 1.1), "rough_mul": 0.7, "gi": Color(0.10, 0.085, 0.07)})
	m.call("add", "mp.relief", {"mat": s.call("ls_silence_relief.gdshader", "wood.softwood", {"foot": 58.0 + MTOP, "ply": PLY, "sea": 58.0 + MTOP + BOARDS}), "gi": Color(0.26, 0.17, 0.10)})
	m.call("add", "mp.sea", {"mat": s.call("ls_silence_sea.gdshader", "", {}), "gi": Color(0.10, 0.55, 0.60), "cast": false})
	for c: Array in [["mp.m0", "b8402c"], ["mp.m1", "e8a020"], ["mp.m2", "f0e8d4"], ["mp.m3", "4a7a46"], ["mp.m4", "28221f"], ["mp.m5", "8a4a7a"], ["mp.m6", "b89a5c"], ["mp.m7", "d8765a"]]:
		LsMats.variant(m, "m.lack", c[0], {"lib": "wood.softwood", "tint": c[1], "sat": 0.0, "gain": 1.7, "rough_mul": 0.45, "nscale": 0.1, "tile": 0.5})
	# the Map Makers
	LsMats.variant(m, "m.lime", "dr.shell", {"tint": "f4eee2", "gain": 1.02, "nscale": 0.2, "gi": Color(0.68, 0.65, 0.59)})
	LsMats.variant(m, "m.lime", "dr.wall", {"tint": "e4dccb", "gain": 0.92, "nscale": 0.4, "gi": Color(0.56, 0.52, 0.45)})
	LsMats.variant(m, "m.timb", "dr.wood", {"tint": "eccca4", "gain": 0.95, "gi": Color(0.30, 0.22, 0.15)})
	LsMats.variant(m, "m.beam", "dr.beam", {"tint": "e6c4a2", "gain": 0.95, "gi": Color(0.20, 0.14, 0.10)})
	LsMats.variant(m, "f.honey", "dr.floor", {"gain": 0.95, "sat": 0.7})
	LsMats.variant(m, "p.sky", "dr.sky", {"energy": 1.5})
	m.call("add", "dr.globe", {"mat": s.call("ls_bulb.gdshader", "", {"tint": Vector3(0.86, 0.90, 0.84), "body": 0.10, "edge": 0.55, "glow": Vector3(1.0, 0.68, 0.34)}), "cast": false})
	m.call("add", "dr.map", {"mat": s.call("ls_silence_map.gdshader", "paper.parchment", {}), "gi": Color(0.52, 0.46, 0.34), "cast": false})
	m.call("add", "dr.mapb", {"mat": s.call("ls_silence_map.gdshader", "paper.parchment", {"blank": 0.155, "aspect": 1.75, "grain": 4.6}), "gi": Color(0.58, 0.52, 0.40), "cast": false})
	m.call("add", "dr.mapf", {"mat": s.call("ls_silence_map.gdshader", "paper.parchment", {"folds": Vector2(8, 5), "grain": 2.6}), "gi": Color(0.50, 0.44, 0.33), "cast": false})
	m.call("add", "dr.mapp", {"mat": s.call("ls_silence_map.gdshader", "paper.parchment", {"pins": 1.0, "lamp": 0.22, "grain": 2.9}), "gi": Color(0.7, 0.55, 0.35), "cast": false})
	# the Wardrobe
	LsMats.variant(m, "m.brick", "wa.brick", {"tint": "efe4d0", "gain": 0.98, "sat": 0.42, "macro_k": 0.8, "gi": Color(0.46, 0.41, 0.33)})
	LsMats.variant(m, "m.lime", "wa.lime", {"tint": "eadcc4", "gain": 0.92, "nscale": 0.4, "gi": Color(0.54, 0.47, 0.37)})
	LsMats.variant(m, "m.beam", "wa.wood", {"tint": "e0b890", "gain": 0.92, "gi": Color(0.17, 0.11, 0.075)})
	LsMats.variant(m, "m.brassd", "wa.brass", {})
	LsMats.variant(m, "f.honey", "wa.floor", {"tint": "e6d8c4", "gain": 0.66, "sat": 0.45, "gi": Color(0.17, 0.14, 0.105)})
	LsMats.variant(m, "c.maro", "wa.robe", {"gain": 1.15})
	LsMats.variant(m, "c.maro", "wa.old", {"tint": "b8a8a0", "gain": 1.3, "sat": 0.45})      # (it has hung there for longer)
	LsMats.variant(m, "m.iron2", "wa.mirror", {"tint": "f0f2f4", "gain": 2.4, "rough_mul": 0.10, "nscale": 0.04, "metal": 1.0})
	for c: Array in [["wa.c0", "cf9440", 2.4], ["wa.c1", "5c8054", 2.3], ["wa.c2", "7a8070", 2.0], ["wa.c3", "eee4d0", 2.2], ["wa.c4", "7e5c44", 2.2], ["wa.c5", "934038", 2.2], ["wa.c6", "332c3a", 2.6], ["wa.c7", "c2aa72", 2.1], ["wa.g0", "d6b04a", 2.6], ["wa.g1", "2c2420", 2.6], ["wa.g2", "efe6d6", 2.4], ["wa.g3", "a4442e", 2.4]]:
		LsMats.variant(m, "c.saff", c[0], {"tint": c[1], "gain": c[2], "tile": 0.42, "nscale": 0.22, "macro_k": 0.5})
	LsMats.variant(m, "m.maho", "wa.hide", {"tint": "d09064", "gain": 1.2, "rough_mul": 0.8})
	LsMats.variant(m, "m.lack", "wa.boot", {"lib": "wood.softwood", "tint": "4a3224", "sat": 0.0, "gain": 1.5, "nscale": 0.15, "rough_mul": 0.55, "tile": 0.4})
	# the Way Out
	LsMats.variant(m, "m.tuff", "sp.rock", {"tint": "bcaea2", "gain": 0.82, "sat": 0.4, "gi": Color(0.24, 0.21, 0.19)})
	LsMats.variant(m, "m.chis", "sp.step", {"tint": "cbbdaa", "gain": 0.9, "sat": 0.5})
	# (a mesh takes its bounced light from two volumes at most: so what stands in several rooms has a name of its own in every one of them)
	for q: Array in [["si.rib", ["si.jamb", "st.rib", "sw.rib", "se.rib", "sp.rib"]], ["si.hone", ["si.sill", "st.hone", "sw.hone", "se.hone", "wa.hone", "sp.hone"]], ["si.lime", ["sn.well", "st.well", "sw.well"]]]:
		for nm: String in q[1]:
			LsMats.variant(m, str(q[0]), nm, {})




static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(CX, 0.1, -5.2), 180.0])
	(z.get("spec") as Dictionary)["bounces"] = 46      # (ten rooms, each with a volume of its own)
	_corridor(k, z)
	_north_desk(k, z)
	_thief(k, z)
	_weights(k, z)
	_eldest(k, z)
	_brother(k, m, z)
	_radio(k, m, z)
	_big_set(k, z)
	_dress_radio(k, m, z)
	_map(k, m, z)
	_dress_map(k, z)
	_draw(k, z)
	_wardrobe(k, m, z)
	_way_out(k, z)
	_things(k, z)
	z.set_meta("airs", [{"box": AABB(Vector3(-22.9, -0.5, -7.5), Vector3(3.4, 4.4, 20.4)), "fog": 1.6, "exp": 1.15, "amb": 0.012}, {"box": AABB(Vector3(-19.2, -0.5, -6.6), Vector3(13.4, 4.4, 15.4)), "fog": 1.4, "exp": 1.12, "amb": 0.012},
		{"box": AABB(Vector3(-19.2, -0.5, 8.8), Vector3(13.4, 4.4, 3.6)), "fog": 2.2, "exp": 1.3, "amb": 0.05, "ambc": Color(0.55, 0.66, 1.0)}, {"box": AABB(Vector3(-5.0, -0.3, -4.0), Vector3(14.4, 5.0, 16.6)), "fog": 1.6, "exp": 1.12},
		{"box": AABB(Vector3(9.6, -0.5, -4.0), Vector3(21.0, 8.2, 16.6)), "fog": 1.8, "exp": 1.12, "amb": 0.012, "ambc": Color(0.6, 0.8, 0.9)}, {"box": AABB(Vector3(30.8, -0.5, -4.0), Vector3(14.0, 6.0, 16.6)), "fog": 1.2, "exp": 1.14, "amb": 0.012},
		{"box": AABB(Vector3(-5.0, -5.5, -4.0), Vector3(14.4, 5.1, 16.6)), "fog": 1.6, "exp": 1.05}, {"box": AABB(Vector3(-2.2, -18.6, 12.6), Vector3(4.4, 18.6, 5.4)), "fog": 1.6, "exp": 1.2}])


# ------------------------------------------------------------------ FIVE DOORS
static func _corridor(k: Kit, z: Variant) -> void:
	var c := V(CX, 3.0)
	k.flat("si.floor", R(CX - 1.3, -6.2, CX + 1.3, 12.0), 0.0)
	k.sol_floor(R(CX - 1.7, -6.2, CX + 2.2, 12.6), 0.0, 0.5)
	k.sol_floor(R(CX - 1.0, -7.6, CX + 1.0, -6.2), 0.0, 0.5)
	var n := M.Flat.new(V(CX - 1.3, -6.2), V(CX + 1.3, -6.2), c)
	M.wall(k, "si.lime", n, 0.70, 0.0, 3.42, [{"s": 1.3, "w": 1.8, "h": 2.6, "rise": 1.6, "y": 0.0, "trim": ["si.hone", 0.14, 0.04]}], {"revkey": "si.dado", "sillkey": "si.hone"})
	# the west wall: five niches with a lamp in each, and every lamp a hand lower than the one before
	var w := M.Flat.new(V(CX - 1.3, -6.2), V(CX - 1.3, 12.0), c)
	var low: Array = [1.64, 1.54, 1.44, 1.34, 1.24]
	var ops: Array = []
	for j in 5:
		ops.append({"s": float(DZ[j]) + 6.2, "w": 0.40, "y": low[j], "h": 0.52, "rise": 0.24, "shut": true, "deep": 0.24, "rev": "si.soot", "fill": "si.soot", "fill_d": 0.24, "trim": ["si.hone", 0.06, 0.03, true]})
	M.wall(k, "si.lime", w, 0.6, 0.0, 2.22, ops, {"revkey": "si.lime", "sillkey": "si.hone"})
	# the east wall: five doors
	var e := M.Flat.new(V(CX + 1.3, -6.2), V(CX + 1.3, 12.0), c)
	var doors: Array = []
	var gaps: Array = []
	for j in 5:
		doors.append({"s": float(DZ[j]) + 6.2, "w": 0.95, "h": 2.1, "rise": 0.16, "y": 0.0, "trim": ["si.rib", 0.10, 0.045], "deep": 0.8})
		gaps.append(V(float(DZ[j]) + 6.2 - 0.58, float(DZ[j]) + 6.2 + 0.58))
	M.wall(k, "si.lime", e, 0.8, 0.0, 2.22, doors, {"revkey": "si.jamb", "sillkey": "si.sill"})
	var s := M.Flat.new(V(CX + 1.3, 12.0), V(CX - 1.3, 12.0), c)
	M.wall(k, "si.lime", s, 0.5, 0.0, 3.42, [{"s": 1.3, "w": 0.50, "y": 1.30, "h": 1.16, "rise": 0.62, "shut": true, "deep": 0.30, "fill": "si.dado", "fill_d": 0.30, "trim": ["si.hone", 0.07, 0.03, true]}], {"revkey": "si.lime", "sillkey": "si.hone"})
	for q: Array in [[w, []], [e, gaps], [s, []], [n, [V(0.22, 2.38)]]]:
		P.mould(k, "si.dado", q[0], 0.0, PackedVector2Array([V(0.016, 0.0), V(0.016, 1.12), V(0.0, 1.12)]), q[1])
		P.mould(k, "si.rib", q[0], 1.10, P.rail(0.055, 0.045), q[1])
		P.mould(k, "si.hone", q[0], 0.0, P.skirting(0.20, 0.035), q[1])
	# the barrel, and what holds it up
	M.vault(k, "si.lime", V(CX, -6.2), V(CX, 12.0), 2.6, 2.20, 1.20, {"n": 18, "m": 6})
	for x: float in [CX - 1.3, CX + 1.3]:
		k.bx("si.rib", x - 0.05, 2.15, -6.2, x + 0.05, 2.23, 12.0, 0.012, "ns")
	for zz: float in [-6.08, -2.6, 1.2, 5.0, 8.7, 11.88]:
		M.rib(k, "si.rib", Vector3(CX, 2.20, zz), Vector3.RIGHT, 2.34, 1.09, 0.20, 0.20, {"n": 20, "feet": 0.72 if zz > -6.0 and zz < 11.8 else 2.2, "solid": false})
		if zz > -6.0 and zz < 11.8:
			for x: float in [CX - 1.3, CX + 1.3]:
				var d := signf(CX - x)
				bx(k, "si.rib", Vector3(x, 1.30, zz - 0.085), Vector3(x + d * 0.13, 1.50, zz + 0.085), 0.03, "")
	# five lamps, each across from a door, on a tongue of stone before its niche: so near to the wall that one sees every stroke of the brush that limed it
	for j in 5:
		var y: float = low[j]
		var at: float = DZ[j]
		var tongue := PackedVector2Array()
		for i in 13:
			var a := -PI * 0.5 + PI * i / 12.0
			tongue.append(V(CX - 1.32 + cos(a) * 0.16, at + sin(a) * 0.125))
		k.prism("si.hone", tongue, y - 0.032, y, {"top": true, "bot": true})
		k.push(k.at(Vector3(CX - 1.30, y, at)))
		k.lathe("si.hone", PackedVector2Array([V(0.0, -0.135), V(0.040, -0.122), V(0.078, -0.084), V(0.100, -0.032)]), 14, -PI * 0.5, PI * 0.5)
		k.pop()
		k.sol_box(CX - 1.3, y - 0.12, at - 0.12, CX - 1.16, y + 0.06, at + 0.12)
		var p := Vector3(CX - 1.262, y + 0.003, at)
		P.light_butter(k, p)
		z.lit(z.omni(p + Vector3(0.075, 0.130, 0.0), Color(1.0, 0.70, 0.40), 1.45, 6.2, {"att": 1.0, "fog": 0.6, "shadow": true, "cube": true, "size": 0.022, "blur": 1.5, "gi": 0.9, "name": "Niche%d" % j}), "dusk", 0.75)
	# at the end of it, the one thing that is looked at: a branch in a jar
	k.push(k.at(Vector3(CX, 1.30, 12.16)))
	k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.075, 0.05), V(0.078, 0.11), V(0.04, 0.18), V(0.032, 0.23), V(0.040, 0.245), V(0.030, 0.245), V(0.026, 0.20)]), 20)
	for j in 5:
		var a := j * 1.3
		for i in 4:      # (it was cut a week ago, and has come out in here)
			var u := 0.62 + 0.125 * i
			var o := Vector3(cos(a) * (0.05 + (0.07 + 0.03 * j) * (u - 0.5) * 2.0) + 0.012 * sin(i * 5.0 + j), 0.36 + (0.16 + 0.05 * j) * (u - 0.5) * 2.0, sin(a) * 0.03 - 0.01 + 0.012 * cos(i * 3.0 + j))
			for q in 3:
				k.ball("si.bud", o + Vector3(sin(q * 2.1 + i) * 0.010, 0.004 * q, cos(q * 2.1 + i) * 0.010), 0.0105, 7, 0.75)
		k.tube("m.bark", Kit.bend(pts([[0, 0.18, 0], [cos(a) * 0.05, 0.36, sin(a) * 0.02], [cos(a) * (0.12 + 0.03 * j), 0.52 + 0.05 * j, sin(a) * 0.04 - 0.02]]), 0.08, 3), PackedFloat32Array([0.006, 0.005, 0.0045, 0.004, 0.003, 0.002]), 5)
	k.pop()
	P.light_butter(k, Vector3(CX + 0.155, 1.304, 12.10))
	z.lit(z.omni(Vector3(CX + 0.155, 1.43, 12.10), Color(1.0, 0.72, 0.42), 0.85, 3.4, {"att": 1.1, "fog": 0.5, "shadow": true, "size": 0.010, "blur": 1.1, "gi": 0.6}), "dusk", 0.8)
	# beside every door a shelf for a bowl, and what stands on it
	for j in 5:
		var zz := float(DZ[j]) + 0.86
		var x := CX + 1.3
		bx(k, "si.rib", Vector3(x - 0.26, 1.125, zz - 0.21), Vector3(x, 1.165, zz + 0.21), 0.010, "")
		k.sol_box(x - 0.26, 0.90, zz - 0.21, x, 1.17, zz + 0.21)
		var q := PackedVector2Array([V(0, 0), V(0, -0.24), V(0.05, -0.20), V(0.12, -0.10), V(0.21, -0.03), V(0.21, 0)])
		for o: float in [-0.13, 0.13]:
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 1.125, zz + o)))
			P.slab(k, "si.rib", q, -0.016, 0.016)
			k.pop()
	_shelves(k)
	# the doors: one leaf each, and nobody could tell one from another
	for j in 5:
		var o := {"one": true, "key": "si.door", "strap": "m.iron", "sound": 0.35, "speed": 0.8, "near": 1.2, "draw": func(p: Kit, lw: float, h: float) -> void: _leaf(p, lw, h)}
		if j == 4:
			o["ring"] = 4
			o["no"] = ["Brother Silence", "There is a card beside the door. It does not say anything about knocking."]
			o["speed"] = 0.55
		P.door(z, "sil.%d" % (j + 1), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(CX + 1.43, 0, DZ[j])), 0.95, 2.1, o)
	P.door(z, "sil.red", Transform3D(Basis(Vector3.UP, PI), Vector3(CX, 0, -6.9)), 1.8, 2.6, {"rise": 1.6, "back": 0.10, "key": "m.lacr", "sound": 0.7})
	z.bounce(Vector3(CX, 1.7, 2.9), Vector3(3.2, 4.0, 19.2), {"energy": 1.25, "prop": 0.62, "without": ["m.brass", "m.brassl", "m.gilt"]})
	z.probe(Vector3(CX, 1.7, 2.9), Vector3(2.8, 3.5, 18.4), {"far": 30.0})


## boards, two ledges and a brace; a ring to pull. Hinged at x 0
static func _leaf(p: Kit, w: float, h: float) -> void:
	var n := 5
	for j in n:
		p.bx("si.door", w * j / n + 0.002, 0.012, -0.026, w * (j + 1) / n - 0.002, h - 0.10 + 0.0, 0.026, 0.004)
	p.bx("si.door", 0.004, 0.02, -0.020, w - 0.004, h - 0.012, 0.020, 0.0)
	for e: float in [-1.0, 1.0]:
		for y: float in [0.26, 1.72]:
			p.bx("si.rib", 0.03, y - 0.055, minf(e * 0.026, e * 0.048), w - 0.03, y + 0.055, maxf(e * 0.026, e * 0.048), 0.006)
			for j in n:
				p.ball("m.iron", Vector3(w * (j + 0.5) / n, y, e * 0.049), 0.011, 7, 0.6)
		var ring := PackedVector3Array()
		for j in 17:
			var a := TAU * j / 16.0
			ring.append(Vector3(w - 0.12 + sin(a) * 0.045, 1.00 - 0.045 + cos(a) * 0.045, e * (0.050 + 0.006 * cos(a))))
		p.tube("m.iron", ring, 0.0065, 6)
		p.lathe_z("m.iron", Vector3(w - 0.12, 1.0, e * 0.030), 0.024, 0.022 * e, 12)


## what has been put out, and what has come back
static func _shelves(k: Kit) -> void:
	var nm := "si_bowl"
	var p := k.part(nm, 40.0)
	p.lathe("si.bowl", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.034, 0.010), V(0.062, 0.030), V(0.078, 0.062), V(0.076, 0.064), V(0.058, 0.036), V(0.030, 0.018), V(0.0, 0.014)]), 22)
	p = k.part("si_spoon", 30.0)
	p.ball("si.spoon", Vector3(0, 0.008, 0.070), 0.017, 10, 0.4)
	p.tube("si.spoon", pts([[0, 0.009, 0.056], [0, 0.013, 0.0], [0, 0.010, -0.075]]), PackedFloat32Array([0.0045, 0.0035, 0.0045]), 6, true)
	var x := CX + 1.17
	var y := 1.165
	var at := func(j: int, dx: float, dz: float) -> Vector3: return Vector3(x + dx, y, float(DZ[j]) + 0.86 + dz)
	# the first: eaten up, and a slip folded small under the rim
	k.put(nm, k.at(at.call(0, 0.0, -0.04)))
	k.put("si_spoon", k.at(at.call(0, -0.03, 0.10), 0.5))
	var q: Vector3 = at.call(0, 0.03, 0.055)
	k.push(k.at(q, 0.4))
	k.bx("si.card", -0.030, 0.0, -0.020, 0.030, 0.004, 0.020)
	k.bx("si.card", -0.030, 0.0045, -0.020, 0.028, 0.0075, 0.019)
	k.pop()
	# the second: the spoon has been put on a chain. The chain has a lock on it, and the lock is open
	k.put(nm, k.at(at.call(1, 0.02, -0.05)))
	k.put("si_spoon", k.at(at.call(1, -0.05, 0.11), 1.2))
	q = at.call(1, -0.02, 0.15)
	k.tube("st.steel", pts([[q.x - 0.04, q.y + 0.010, q.z - 0.02], [q.x - 0.07, q.y + 0.004, q.z - 0.10], [q.x - 0.02, q.y + 0.004, q.z - 0.16], [q.x + 0.05, q.y + 0.004, q.z - 0.24], [q.x + 0.11, q.y + 0.020, q.z - 0.26], [q.x + 0.128, q.y + 0.09, q.z - 0.26]]), 0.0030, 5)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5).rotated(Vector3.UP, 0.0), Vector3(CX + 1.293, y + 0.09, float(DZ[1]) + 0.75)).scaled_local(Vector3(0.5, 0.5, 0.5)))
	k.put(_lock(k, 0), Transform3D.IDENTITY)
	k.pop()
	# the third: the bowl stands in the pan of a small balance, and there is a scratch inside it as high as it is to be filled
	k.push(k.at(at.call(2, 0.0, 0.0), PI * 0.5))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.055, 0.012), V(0.012, 0.020), V(0.007, 0.05), V(0.007, 0.19), V(0.0, 0.20)]), 18)
	k.tube("m.brass", pts([[-0.13, 0.165, 0.0], [0.0, 0.185, 0.0], [0.13, 0.205, 0.0]]), 0.0045, 7)
	for e: float in [-1.0, 1.0]:
		var top := Vector3(e * 0.13, 0.185 + e * 0.020, 0.0)
		for j in 3:
			var a := TAU * j / 3.0
			k.tube("m.brass", pts([[top.x, top.y, 0.0], [top.x + cos(a) * 0.075, top.y - 0.150, sin(a) * 0.075]]), 0.0014, 4)
		k.lathe_at("m.brass", V(top.x, 0.0), PackedVector2Array([V(0.0, top.y - 0.158), V(0.060, top.y - 0.156), V(0.080, top.y - 0.146), V(0.078, top.y - 0.143), V(0.0, top.y - 0.152)]), 20)
	k.put(nm, k.at(Vector3(-0.13, 0.013, 0.0)))
	for j in 3:
		k.lathe_at("m.iron", V(0.13 + 0.024 * cos(j * 2.1), 0.024 * sin(j * 2.1)), PackedVector2Array([V(0.0, 0.053), V(0.014, 0.053), V(0.014, 0.075), V(0.005, 0.079), V(0.0, 0.086)]), 10)
	k.pop()
	# the fourth: upside down, on a cloth that has been folded in four
	q = at.call(3, 0.0, 0.0)
	k.push(k.at(q, 0.1))
	for j in 3:
		k.bx("sb.sheet", -0.085, 0.006 * j, -0.085, 0.085 - 0.004 * j, 0.0055 + 0.006 * j, 0.085 - 0.003 * j, 0.002)
	k.pop()
	k.put(nm, Transform3D(Basis(Vector3.RIGHT, PI), q + Vector3(0, 0.082, 0)))
	# the fifth: two fours
	for e in 2:
		for j in 4:
			k.put(nm, k.at((at.call(4, -0.03 + 0.05 * e, -0.10 + 0.175 * e) as Vector3) + Vector3(0.002 * sin(j * 2.0), 0.0265 * j, 0.002 * cos(j * 3.0)), j * 1.1))
	for j in 8:
		k.put("si_spoon", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.12 * sin(j * 5.0)), (at.call(4, 0.06, 0.02) as Vector3) + Vector3(0.0, 0.0085 * (j / 3), 0.022 * (j % 3) - 0.02)))




# ------------------------------------------------------------------ THE FOUR ELDERS
const DAYC := Color(0.78, 0.87, 1.0)
const AMBER := Color(1.0, 0.70, 0.40)
const YT := 9.6                         # where the shafts of sky end


## the inside of a corridor door: a hole in the room's west wall, with the post that goes round it
static func _west(k: Kit, key: String, trim: String, z0: float, z1: float, zd: float, h := 3.42) -> void:
	var r := M.Flat.new(V(E0, z0), V(E0, z1), V(-12.0, zd))
	M.wall(k, key, r, 0.02, 0.0, h, [{"s": zd - z0, "w": 0.95, "h": 2.1, "rise": 0.16, "y": 0.0, "deep": 0.004, "nosill": true, "rev": trim, "trim": [trim, 0.10, 0.04]}], {"solid": false})


## what is over the head of an arch, as walls that a head cannot go through: three slabs a side
static func _sides(k: Kit, x0: float, x1: float, zc: float, hw: float, y0: float, h: float) -> void:
	for e: float in [-1.0, 1.0]:
		var ys: Array = [0.0, 0.34, 0.62, 0.86]
		for j in 3:
			var p := PackedVector3Array()
			for y: float in [ys[j], ys[j + 1]]:
				var u := hw * sqrt(1.0 - y)
				for x: float in [x0, x1]:
					p.append(Vector3(x, y0 + y * h, zc + e * u))
					p.append(Vector3(x, y0 + y * h, zc + e * (hw + 0.2)))
			k.sol_hull(p)


## A SHAFT OF SKY at a room's far end: an opening in its last wall, and behind it a well that goes up. y0: its foot. Returns the middle of its floor
static func _sky(k: Kit, z: Variant, key: String, z0: float, z1: float, zc: float, w: float, y0: float, h: float, rise: float, o := {}) -> Vector3:
	var r := M.Flat.new(V(E1, z0), V(E1, z1), V(-12.0, zc))
	var op := {"s": zc - z0, "w": w, "y": y0, "h": h - y0, "rise": rise}
	if o.has("trim"):
		op["trim"] = o["trim"]
	var kk: String = o.get("well", "sn.well")
	M.wall(k, key, r, 0.30, 0.0, 3.42, [op], {"back": true, "backkey": kk, "revkey": o.get("rev", key), "sillkey": o.get("sill", "si.hone")})
	var x0 := E1 + 0.30
	var x1 := x0 + SHAFT
	var a := zc - w * 0.5 - 0.06
	var b := zc + w * 0.5 + 0.06
	k.quad(kk, Vector3(x1, y0, a), Vector3(x1, y0, b), Vector3(x1, YT, b), Vector3(x1, YT, a), Vector3.LEFT)
	k.quad(kk, Vector3(x0, y0, a), Vector3(x1, y0, a), Vector3(x1, YT, a), Vector3(x0, YT, a), Vector3.BACK)
	k.quad(kk, Vector3(x0, y0, b), Vector3(x1, y0, b), Vector3(x1, YT, b), Vector3(x0, YT, b), Vector3.FORWARD)
	k.quad(kk, Vector3(x0, 3.42, a), Vector3(x0, 3.42, b), Vector3(x0, YT, b), Vector3(x0, YT, a), Vector3.RIGHT)
	k.flat(o.get("sill", "si.hone"), R(x0, a, x1, b), y0)
	k.flat("p.sky", R(x0 - 0.02, a, x1 + 0.02, b), YT, false)
	k.bx("m.iron", x0, YT - 0.10, zc - 0.02, x1, YT - 0.03, zc + 0.02)
	k.sol_box(x1, 0.0, a - 0.2, x1 + 0.2, 3.6, b + 0.2)
	k.sol_box(x0, 0.0, a - 0.2, x1, 3.6, a)
	k.sol_box(x0, 0.0, b, x1, 3.6, b + 0.2)
	k.sol_box(x0, y0 - 0.4, a, x1, y0, b)
	if y0 < 0.05:      # (where it comes down to the floor there is a kerb: in spring the snow comes down it too)
		k.bx(o.get("kerb", o.get("sill", "si.hone")), E1 + 0.015, 0.0, a + 0.055, x0 - 0.02, 0.20, b - 0.055, 0.025, "b")
		k.sol_box(E1, 0.0, a, x0, 0.20, b)
	var mid := Vector3((x0 + x1) * 0.5, y0, zc)
	var e: float = o.get("e", 1.0)
	z.lit(z.spot(Vector3(mid.x + 0.10, YT - 0.25, zc), Vector3(mid.x - 0.20, y0, zc), DAYC, 13.0 * e, 12.0, 15.0, {"att": 0.6, "edge": 0.5, "fog": 1.6, "gi": 1.6, "shadow": true, "size": 0.05, "blur": 1.2}), "day", 0.035)
	z.lit(z.area(Vector3(E1 - 0.02, (y0 + h) * 0.5, zc), Vector3(-1.0, -0.12, 0.0), w * 0.9, (h - y0) * 0.8, DAYC, 0.85 * e, 9.0, {"fog": 0.4, "gi": 0.8}), "day", 0.03)
	return mid


static func _cell_light(z: Variant, zc: float, w: float) -> void:
	z.bounce(Vector3(-12.6, 1.75, zc), Vector3(13.8, 4.0, w + 0.5), {"energy": 1.15, "prop": 0.6, "more": true, "without": ["m.brass", "m.brassl", "m.gilt", "m.iron", "si.rib", "st.rib", "sw.rib", "se.rib", "si.lime", "si.hone", "m.parch", "si.bowl", "p.sky"]})
	z.probe(Vector3(-12.6, 1.7, zc), Vector3(13.0, 3.5, w), {"off": Vector3(1.0, 0, 0), "far": 24.0})


## THE NORTH DESK: a boat turned over. A stove that is never out, one map, and everything else that one would take
static func _north_desk(k: Kit, z: Variant) -> void:
	var zc := -4.5
	k.flat("sn.floor", R(E0, -6.2, E1, -2.8), 0.0)
	k.sol_floor(R(E0 - 0.2, -6.2, E1, -2.8), 0.0, 0.5)
	_strakes(k, zc)
	for j in 11:
		var x := lerpf(E0 + 0.10, E1 - 0.10, j / 10.0)
		M.rib(k, "sn.rib", Vector3(x, 0, zc), Vector3.BACK, 3.4 - 0.22, 3.4 - 0.13, 0.085, 0.115, {"n": 24, "solid": false})
	k.bx("sn.rib", E0, 3.24, zc - 0.07, E1, 3.42, zc + 0.07, 0.015, "ewt")      # her keel
	for e: float in [-1.0, 1.0]:      # two stringers a side, and the board she stands on
		for y: float in [1.12, 2.24]:
			var u := 1.7 * sqrt(1.0 - y / 3.4)
			k.push(k.at(Vector3(0, y, zc + e * (u - 0.045))))
			k.bx("sn.rib", E0, -0.05, -0.035, E1, 0.05, 0.035, 0.01, "ew")
			k.pop()
		k.bx("sn.rib", E0, 0.0, minf(zc + e * 1.56, zc + e * 1.70), E1, 0.16, maxf(zc + e * 1.56, zc + e * 1.70), 0.012, "ewb")
	_sides(k, E0, E1, zc, 1.62, 0.0, 3.4)
	_west(k, "sn.board", "sn.rib", -6.2, -2.8, zc)
	var mid := _sky(k, z, "sn.board", -6.2, -2.8, zc, 1.5, 0.92, 2.52, 1.0, {"trim": ["sn.rib", 0.09, 0.05, true], "rev": "sn.rib", "sill": "sn.rib", "e": 1.0})
	# felt on the floor, and a path trodden in it
	k.bx("sn.felt", -18.4, 0.0, zc - 0.62, -9.0, 0.012, zc + 0.62, 0.004, "b")
	P.rug(k, Vector3(-9.6, 0.004, zc), 2.0, 1.7, PI * 0.5)
	# the stove, amidships
	var st := Vector3(-12.5, 0, -3.42)
	k.push(k.at(st))
	k.bx("m.hone", -0.42, 0.0, -0.36, 0.42, 0.06, 0.34, 0.012, "b")
	k.lathe("m.iron", PackedVector2Array([V(0.0, 0.20), V(0.20, 0.20), V(0.235, 0.24), V(0.235, 0.80), V(0.26, 0.83), V(0.26, 0.86), V(0.0, 0.86)]), 28)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("m.iron", pts([[cos(a) * 0.18, 0.22, sin(a) * 0.18], [cos(a) * 0.24, 0.06, sin(a) * 0.24]]), 0.020, 6)
	k.lathe("m.brass", PackedVector2Array([V(0.236, 0.30), V(0.244, 0.31), V(0.244, 0.33), V(0.236, 0.34)]), 28)
	k.bx("m.iron", -0.095, 0.40, -0.262, 0.095, 0.62, -0.215, 0.01)
	for j in 4:
		k.bx("g.valve", -0.070, 0.435 + 0.045 * j, -0.266, 0.070, 0.452 + 0.045 * j, -0.261, 0.0, "s")
	k.tube("m.iron", Kit.bend(pts([[0.06, 0.85, 0.03], [0.06, 1.62, 0.03], [0.06, 2.55, -0.62], [0.06, 3.5, -0.62]]), 0.16, 5), 0.058, 14)
	for y: float in [1.1, 1.45]:
		k.lathe_at("m.iron2", V(0.06, 0.03), PackedVector2Array([V(0.058, y), V(0.068, y + 0.006), V(0.068, y + 0.024), V(0.058, y + 0.03)]), 14)
	k.push(k.at(Vector3(-0.09, 0.862, 0.0), 0.7))
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.0), V(0.085, 0.0), V(0.10, 0.03), V(0.092, 0.09), V(0.05, 0.12), V(0.036, 0.125), V(0.036, 0.133), V(0.008, 0.138), V(0.010, 0.152), V(0.0, 0.156)]), 22)
	k.tube("m.brz2", pts([[0.08, 0.05, 0], [0.14, 0.075, 0], [0.16, 0.12, 0]]), PackedFloat32Array([0.016, 0.012, 0.009]), 7)
	k.tube("m.iron", Kit.bend(pts([[-0.075, 0.10, 0], [-0.055, 0.21, 0], [0.055, 0.21, 0], [0.07, 0.10, 0]]), 0.04, 3), 0.006, 6)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.30, 1.0)
	k.pop()
	var glow: Light3D = z.omni(st + Vector3(0.0, 0.46, -0.42), Color(1.0, 0.52, 0.20), 1.6, 3.0, {"att": 1.3, "fog": 0.5, "size": 0.05, "shadow": true, "blur": 1.5})
	var fed := {"b": 0.0}
	var host: Node = z.host
	z.use(st + Vector3(0.25, 0.8, -0.75), "Put a piece on", func(_c: Dictionary) -> bool:
		fed["b"] = 1.0
		host.call("sound", "wood", z.transform * st, 0.5)
		host.call("deed", "stove", "It takes it", "It was lit by somebody who did not come back, and it has been kept in since then.\n\nWhoever goes by puts a piece on.")
		return true, {"id": "stove", "name": "A stove", "sub": "It has never been out", "reach": 2.0, "toward": st + Vector3(0, 0.55, 0), "box": [st.x - 0.27, 0.06, st.z - 0.27, st.x + 0.27, 0.88, st.z + 0.27]})
	z.tick(func(dt: float) -> void:
		fed["b"] = move_toward(float(fed["b"]), 0.0, dt * 0.06)
		var t := Time.get_ticks_msec() * 0.001
		glow.light_energy = (1.6 + 1.5 * float(fed["b"])) * (0.88 + 0.08 * sin(t * 7.3) + 0.07 * sin(t * 11.9 + 1.0)))
	for j in 9:      # what it eats
		k.bx("sn.rib", -11.62 + 0.012 * (j % 3), 0.02 + 0.075 * (j / 3), -3.42 + 0.115 * (j % 3), -11.18 + 0.02 * (j % 2), 0.085 + 0.075 * (j / 3), -3.33 + 0.115 * (j % 3), 0.012)
	# the bunk, between two ribs
	var b0 := -15.95
	var b1 := -13.85
	bx(k, "sn.rib", Vector3(b0, 0.0, -5.98), Vector3(b1, 0.36, -5.12), 0.012, "b")
	bx(k, "sn.board", Vector3(b0 + 0.10, 0.06, -5.128), Vector3(b1 - 0.10, 0.30, -5.112), 0.008, "n")
	bx(k, "sn.felt", Vector3(b0 + 0.04, 0.36, -5.90), Vector3(b1 - 0.04, 0.47, -5.15), 0.035, "b")
	bx(k, "sn.fur", Vector3(b0 + 0.60, 0.44, -5.92), Vector3(b1 - 0.02, 0.535, -5.11), 0.04, "b")
	bx(k, "sb.sheet", Vector3(b0 + 0.10, 0.46, -5.84), Vector3(b0 + 0.50, 0.56, -5.24), 0.045, "b")
	k.tube("m.brass", pts([[b0, 1.78, -5.20], [b1, 1.78, -5.20]]), 0.010, 8, true)
	var rows: Array = []
	for j in 9:
		var row := PackedVector3Array()
		for c in 33:
			var u := c / 32.0
			row.append(Vector3(b0 + 0.03 + 0.62 * u, 1.77 - 1.36 * j / 8.0, -5.20 + 0.030 * sin(u * 38.0) * (0.4 + 0.6 * j / 8.0)))
		rows.append(row)
	k.sheet("sn.curt", rows, false, 1.0, true)
	k.sol_box(b0, 0.0, -6.1, b1, 0.55, -5.12)
	k.put(P.overshoe(k), k.at(Vector3(b1 - 0.35, 0.0, -4.93), 0.2))
	k.put(P.overshoe(k), k.at(Vector3(b1 - 0.52, 0.0, -4.95), -0.1))
	# under the keel a sledge, on four ropes; on the ribs what one ties to one's feet, and an axe
	k.push(k.at(Vector3(-10.6, 2.36, zc)))
	for e: float in [-1.0, 1.0]:
		k.tube("sn.rib", Kit.bend(pts([[-1.10, 0.0, 0.24 * e], [0.85, 0.0, 0.24 * e], [1.12, 0.10, 0.24 * e], [1.10, 0.27, 0.23 * e]]), 0.12, 5), 0.017, 8, true)
		k.tube("sn.rib", pts([[-1.05, 0.17, 0.22 * e], [1.09, 0.19, 0.22 * e]]), 0.013, 7, true)
		for x: float in [-0.85, -0.30, 0.25, 0.75]:
			k.tube("sn.rib", pts([[x, 0.0, 0.24 * e], [x, 0.175, 0.22 * e]]), 0.010, 6)
		for x: float in [-0.75, 0.75]:
			k.tube("m.rope", pts([[x, 0.18, 0.22 * e], [x, 0.90, 0.06 * e]]), 0.005, 5)
	for j in 9:
		k.bx("sn.board", -1.0 + 0.235 * j, 0.185, -0.25, -0.94 + 0.235 * j, 0.197, 0.25, 0.003)
	k.pop()
	for j in 2:      # snow shoes
		var o := Vector3(-9.35 + 0.42 * j, 1.62, -5.62 + 0.0)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.52) * Basis(Vector3.BACK, 0.10 * (j - 0.5)), o))
		var ring := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			ring.append(Vector3(sin(a) * 0.155, cos(a) * 0.30 - (0.18 if cos(a) < -0.9 else 0.0), 0))
		k.tube("sn.rib", ring, 0.010, 7)
		for i in 5:
			var y := -0.18 + 0.09 * i
			var hw := 0.155 * sqrt(maxf(1.0 - pow(y / 0.30, 2.0), 0.0))
			k.tube("m.rope", pts([[-hw, y, 0], [hw, y + 0.05, 0]]), 0.0028, 4)
			k.tube("m.rope", pts([[-hw, y + 0.05, 0], [hw, y, 0]]), 0.0028, 4)
		k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.BACK, 0.05), Vector3(-10.75, 1.30, -3.42)))
	k.tube("sn.rib", pts([[0, -0.42, 0], [0, 0.42, 0]]), 0.014, 8, true)
	k.tube("m.iron", pts([[-0.17, 0.36, 0], [0.0, 0.43, 0], [0.16, 0.40, 0]]), PackedFloat32Array([0.004, 0.014, 0.009]), 6, true)
	k.pop()
	# at the far end, under the sky: a table, one map
	k.put(P.table(k, 1.9, 0.86, {"key": "sn.rib"}), k.at(Vector3(-7.22, 0, zc), -PI * 0.5))
	k.sol_box(-7.65, 0.0, zc - 0.95, -6.79, 0.76, zc + 0.95)
	k.push(k.at(Vector3(-7.20, 0.766, zc), -PI * 0.5))
	var mw := 1.36      # (it has been folded so often that it does not lie down any more)
	var md := 0.80
	k.pid += 1
	var u0 := float(k.pid)
	var grid: Array = []
	for i in 6:
		var row: Array = []
		for j in 9:
			row.append(Vector3(-mw * 0.5 + mw * j / 8.0, 0.004 + 0.011 * float((i + j) % 2) + 0.004 * rnd(i, j), md * 0.5 - md * i / 5.0))
		grid.append(row)
	for i in 5:
		for j in 8:
			var A: Vector3 = grid[i][j]
			var B: Vector3 = grid[i][j + 1]
			var C: Vector3 = grid[i + 1][j + 1]
			var D: Vector3 = grid[i + 1][j]
			var nn := (B - A).cross(D - A).normalized()
			nn = nn if nn.y > 0.0 else -nn
			M.q4(k, "dr.mapf", [A, B, C, D], [nn, nn, nn, nn], [V(u0 + j / 8.0 * 0.9999, i / 5.0), V(u0 + (j + 1) / 8.0 * 0.9999, i / 5.0), V(u0 + (j + 1) / 8.0 * 0.9999, (i + 1) / 5.0), V(u0 + j / 8.0 * 0.9999, (i + 1) / 5.0)])
	for q: Array in [[-0.58, 0.33, "m.gran"], [0.60, -0.30, "m.gran"], [0.62, 0.34, "m.white"]]:
		k.ball(q[2], Vector3(q[0], 0.030, q[1]), 0.038, 12, 0.7)
	k.put(P.desk_lamp(k), k.at(Vector3(-0.82, 0, -0.20)))
	k.pop()
	z.lit(z.spot(Vector3(-7.32, 1.14, zc - 0.62), Vector3(-7.2, 0.76, zc - 0.2), Color(1.0, 0.80, 0.54), 1.15, 2.6, 66.0, {"att": 1.0, "edge": 0.8, "gi": 0.9, "fog": 0.2}), "dusk", 0.3)
	z.lit(z.omni(Vector3(-7.34, 1.42, zc - 0.50), Color(1.0, 0.76, 0.48), 0.85, 4.4, {"att": 1.15, "gi": 0.9, "fog": 0.4}), "dusk", 0.25)
	k.put(P.chair(k, "sn.rib", "sn.felt"), k.at(Vector3(-8.12, 0, zc + 0.12), PI * 0.5 + 0.25))
	k.sol_box(-8.36, 0.0, zc - 0.12, -7.90, 0.90, zc + 0.36)
	# a row of tins by the door, all of one kind
	bx(k, "sn.rib", Vector3(-18.3, 1.30, -3.42), Vector3(-16.7, 1.335, -3.14), 0.006, "")
	for j in 9:
		k.lathe_at("m.brass2" if j != 6 else "m.iron2", V(-18.18 + 0.165 * j, -3.29), PackedVector2Array([V(0.0, 1.335), V(0.052, 1.335), V(0.052, 1.45), V(0.055, 1.452), V(0.055, 1.478), V(0.0, 1.480)]), 16)
	z.lit(z.omni(Vector3(-16.9, 1.75, -4.4), AMBER, 0.55, 3.4, {"att": 1.3, "fog": 0.2}), "dusk", 0.35)
	_cell_light(z, zc, 3.4)


## her skin, as one sees it from under her: every strake stands a finger proud of the next one down, and is riveted to it
static func _strakes(k: Kit, zc: float) -> void:
	var hw := 1.7
	var h := 3.4
	var pt := func(t: float, e: float) -> Vector3: return Vector3(0, h * (1.0 - t * t), zc + e * hw * t)
	var nn := func(t: float, e: float) -> Vector3: return Vector3(0, -hw, -e * 2.0 * h * t).normalized()
	var ts: Array = []      # (as wide as each other along the curve)
	var fine: Array = [0.0]
	for j in 200:
		fine.append(float(fine[j]) + (pt.call((j + 1) / 200.0, 1.0) as Vector3).distance_to(pt.call(j / 200.0, 1.0)))
	var g := 0
	for i in 11:
		while g < 200 and float(fine[g]) < float(fine[200]) * i / 10.0:
			g += 1
		ts.append(g / 200.0)
	var rove := k.part("sn_rove", 7.0)
	rove.ball("m.brz2", Vector3.ZERO, 0.0085, 6, 0.6)
	for e: float in [-1.0, 1.0]:
		for i in 10:
			var t0: float = ts[i]      # (nearer the keel)
			var t1: float = ts[i + 1]
			var a0: Vector3 = pt.call(t0, e)
			var a1: Vector3 = pt.call(t1, e)
			var n0: Vector3 = nn.call(t0, e)
			var n1: Vector3 = nn.call(t1, e)
			a1 += n1 * 0.018
			var w := a0.distance_to(a1)
			var s := 1.0 + 31.0 * i + (17.0 if e > 0.0 else 0.0)
			var cuts: Array = [E0]
			var x := E0 + 1.2 + 2.6 * rnd(s, 2.0)
			while x < E1 - 0.8:
				cuts.append(x)
				x += 2.6 + 1.4 * rnd(x, s)
			cuts.append(E1)
			for j in cuts.size() - 1:
				var xa: float = cuts[j] + (0.0015 if j > 0 else 0.0)
				var xb: float = cuts[j + 1]
				var u := rnd(s, j + 5.0) * 1.6
				var v := rnd(j + 3.0, s) * 1.6
				M.q4(k, "sn.board", [a0 + Vector3(xa, 0, 0), a0 + Vector3(xb, 0, 0), a1 + Vector3(xb, 0, 0), a1 + Vector3(xa, 0, 0)], [n0, n0, n1, n1], [V(u, xa + v), V(u, xb + v), V(u + w, xb + v), V(u + w, xa + v)])
				M.q4(k, "sn.rib", [a1 + Vector3(xa, 0, 0), a1 + Vector3(xb, 0, 0), a1 - n1 * 0.020 + Vector3(xb, 0, 0), a1 - n1 * 0.020 + Vector3(xa, 0, 0)], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(0, xa), V(0, xb), V(0.02, xb), V(0.02, xa)])
			if i < 9:
				for j in 30:
					k.put("sn_rove", Transform3D(Basis.IDENTITY, a1 + (a0 - a1).normalized() * 0.035 + n1 * 0.002 + Vector3(E0 + 0.22 + 0.413 * j, 0, 0)))


## a padlock, open: its body hangs at the origin, its bow up. Four makes (part)
static func _lock(k: Kit, j: int, shut := false) -> String:
	var nm := "st_lock%d%s" % [j, "s" if shut else ""]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 26.0)
	var key: String = ["st.steel", "m.brass2", "m.iron2", "m.brz2"][j]
	var w: float = [0.036, 0.030, 0.042, 0.026][j]
	var h: float = [0.052, 0.062, 0.046, 0.050][j]
	if j == 1:
		p.lathe_z(key, Vector3(0, -0.012, -0.013), 0.034, 0.026, 22)
	elif j == 3:
		p.prism(key, PackedVector2Array([V(-w, -0.013), V(w, -0.013), V(w, 0.013), V(-w, 0.013)]), -h + 0.018, 0.018, {"bot": true})
		p.ball(key, Vector3(0, -h + 0.018, 0), 0.020, 10, 0.7)
	else:
		p.bx(key, -w, -h + 0.020, -0.014, w, 0.020, 0.014, 0.006)
	p.lathe_z("m.lack", Vector3(0, -0.014, 0.012), 0.0075, 0.003, 10)
	p.bx("m.lack", -0.0022, -0.030, 0.0125, 0.0022, -0.014, 0.0155)
	var up := 0.0 if shut else 0.020
	var bow := pts([[-w * 0.66, 0.012 + up, 0], [-w * 0.66, 0.050 + up, 0], [0.0, 0.078 + up, 0], [w * 0.66, 0.050 + up, 0], [w * 0.66, (0.012 if shut else 0.030) + up, 0]])
	p.tube("st.steel", Kit.bend(bow, 0.022, 4), 0.0052, 8, true)
	return nm


## THE THIEF: brick, in six low arches from wall to wall. Forty locks on a board, all open
## the first door of the forty. When its house was pulled down they sent it here: it leans, and leads nowhere. But it has a hole where its lock was, and the light goes in at that
static func _store(k: Kit, z: Variant, z0: float) -> void:
	var dx := -17.05
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.160), Vector3(dx, 0.0, z0 + 0.39)))
	for j in 5:
		var xa := -0.527 + 0.212 * j
		var xb := xa + 0.206
		var top := 1.97 - 0.016 * rnd(j, 5.0)
		var foot := 0.004 + 0.020 * rnd(j, 2.0)
		if j == 4:      # (here its lock was)
			P.slab(k, "st.door", PackedVector2Array([V(xa, foot), V(xb, foot), V(xb, 0.94), V(xa, 0.94)]), -0.05, 0.0)
			P.slab(k, "st.door", PackedVector2Array([V(xa, 1.10), V(xb, 1.10), V(xb, top), V(xa, top)]), -0.05, 0.0)
			k.bx("st.door", xa + 0.156, 0.94, -0.05, xb, 1.10, 0.0, 0.0, "tb")
		elif j == 1:      # (and here a cat went in and out)
			var pl := PackedVector2Array([V(xa, foot), V(xa + 0.028, foot)])
			for i in 7:
				var a := PI - PI * i / 6.0
				pl.append(V((xa + xb) * 0.5 + cos(a) * 0.075, 0.11 + sin(a) * 0.075))
			pl.append_array(PackedVector2Array([V(xb - 0.028, foot), V(xb, foot), V(xb, top), V(xa, top)]))
			P.slab(k, "st.door", pl, -0.05, 0.0)
		else:
			P.slab(k, "st.door", PackedVector2Array([V(xa, foot), V(xb, foot), V(xb, top), V(xa, top)]), -0.05, 0.0)
	for y: float in [0.34, 1.62]:      # its straps, and the eyes it hung by
		P.slab(k, "m.iron", PackedVector2Array([V(-0.56, y - 0.030), V(0.30, y - 0.018), V(0.37, y), V(0.30, y + 0.018), V(-0.56, y + 0.030)]), 0.0, 0.010)
		k.push(k.at(Vector3(-0.575, y - 0.045, 0.002)))
		k.lathe("m.iron", PackedVector2Array([V(0.016, 0.0), V(0.028, 0.0), V(0.028, 0.0), V(0.028, 0.09), V(0.028, 0.09), V(0.016, 0.09), V(0.016, 0.09), V(0.016, 0.0)]), 14)
		k.pop()
		for i in 5:
			k.lathe_z("m.iron", Vector3(-0.46 + 0.18 * i, y, 0.010), 0.010, 0.006, 7)
	for q: Array in [[0.296, 0.895, 0.321, 1.145], [0.477, 0.895, 0.512, 1.145], [0.321, 0.895, 0.477, 0.94], [0.321, 1.10, 0.477, 1.145]]:      # (under the lock the wood has stayed young)
		k.bx("st.fresh", q[0], q[1], 0.0, q[2], q[3], 0.0016, 0.0, "n")
	k.lathe_z("m.iron", Vector3(0.40, 1.255, 0.0), 0.030, 0.010, 14)
	var ring := PackedVector3Array()
	for j in 21:
		ring.append(Vector3(0.40 + sin(TAU * j / 20.0) * 0.052, 1.203 + cos(TAU * j / 20.0) * 0.052, 0.020 + 0.006 * cos(TAU * j / 20.0)))
	k.tube("m.iron", ring, 0.0065, 7)
	k.pop()
	k.sol_box(dx - 0.61, 0.0, z0, dx + 0.53, 1.96, z0 + 0.41)
	# what was behind it, as big as a hand, on the plaster, with a burnt stick
	var o := Vector3(dx + 0.33, 0.935, z0 + 0.0126)
	var line := func(at: Vector2, l: Array) -> void:
		var p := PackedVector3Array()
		for q: Array in l:
			p.append(o + Vector3(at.x + float(q[0]), at.y + float(q[1]), 0.0))
		k.tube("m.lack", p, 0.0011, 4)
	for q: Array in [[4, -0.088], [3, -0.049], [2, -0.010]]:
		for i in int(q[0]):
			line.call(V(0.068 * (i - (int(q[0]) - 1) * 0.5) + 0.004 * sin(i * 3.0 + float(q[1]) * 50.0), q[1]), [[-0.029, -0.018], [-0.034, 0.0], [-0.028, 0.014], [-0.033, 0.022], [-0.016, 0.017], [0.0, 0.019], [0.016, 0.016], [0.032, 0.023], [0.027, 0.013], [0.033, -0.002], [0.029, -0.018], [0.0, -0.020], [-0.029, -0.018]])
	line.call(V(-0.030, 0.010), [[-0.034, 0.0], [-0.036, 0.013], [-0.026, 0.024], [-0.006, 0.026], [0.006, 0.021], [0.010, 0.034], [0.015, 0.026], [0.021, 0.026], [0.026, 0.034], [0.029, 0.020], [0.025, 0.010], [0.030, 0.0]])
	line.call(V(-0.030, 0.010), [[-0.034, 0.002], [-0.047, 0.001], [-0.053, 0.009]])
	for y: float in [0.074, 0.084]:
		line.call(V(0.0, y), [[-0.125, 0.0], [0.0, 0.002], [0.12, 0.001]])
	var host: Node = z.host
	z.use(Vector3(dx + 0.44, 1.0, z0 + 1.0), "Put an eye to the hole", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(dx + 0.425, 1.095, z0 + 0.41), z.transform * Vector3(dx + 0.335, 0.94, z0 + 0.012))):
			host.call("deed", "store", "The first of the forty", "On the plaster behind, as big as a hand, somebody has drawn what was in there: sacks up to the beams, and a cat that did not get up.\n\nThe elder was nine. When the store was pulled down, the street sent the door.")
		return true, {"id": "store", "name": "A door", "sub": "It leans, and leads nowhere", "reach": 1.9, "toward": Vector3(dx + 0.40, 1.0, z0 + 0.22), "box": [dx + 0.27, 0.86, z0 + 0.14, dx + 0.54, 1.16, z0 + 0.27]})


static func _thief(k: Kit, z: Variant) -> void:
	var z0 := -2.4
	var z1 := 1.0
	var zc := -0.7
	k.flat("st.floor", R(E0, z0, E1, z1), 0.0)
	k.sol_floor(R(E0 - 0.2, z0, E1 + 1.4, z1), 0.0, 0.5)
	var c := V(-12.0, zc)
	for r: M.Flat in [M.Flat.new(V(E0, z0), V(E1, z0), c), M.Flat.new(V(E1, z1), V(E0, z1), c)]:
		M.wall(k, "st.brick", r, 0.2, 0.0, 3.42, [])
		P.mould(k, "st.lime", r, 0.0, PackedVector2Array([V(0.012, 0.0), V(0.012, 2.05), V(0.0, 2.05)]))
		P.mould(k, "st.rib", r, 0.0, P.skirting(0.16, 0.03))
	var bay := (E1 - E0) / 6.0
	for j in 6:
		var x := E0 + bay * (j + 0.5)
		var y0 := 2.74 if j == 0 else 2.46
		M.vault(k, "st.brick", V(x, z0), V(x, z1), bay - 0.17, y0, 0.60 if j == 0 else 0.58, {"n": 14, "m": 1})
		if j > 0:
			var xb := E0 + bay * j
			k.bx("st.steel", xb - 0.085, 2.40, z0, xb + 0.085, 2.415, z1)
			k.bx("st.steel", xb - 0.012, 2.415, z0, xb + 0.012, 2.80, z1, 0.0, "ns")
			for e: float in [-1.0, 1.0]:
				k.quad("st.brick", Vector3(xb + e * 0.085, 2.415, z0), Vector3(xb + e * 0.085, 2.415, z1), Vector3(xb + e * 0.085, 2.80, z1), Vector3(xb + e * 0.085, 2.80, z0), Vector3(e, 0, 0))
			k.sol_box(xb - 0.09, 2.40, z0, xb + 0.09, 2.9, z1)
	_west(k, "st.lime", "st.rib", z0, z1, zc)
	# the last wall: a slit from the floor up. In the back of the well there are places for a hand, all the way
	var mid := _sky(k, z, "st.brick", z0, z1, zc + 0.55, 0.92, 0.0, 2.62, 0.9, {"rev": "st.lime", "sill": "st.hone", "well": "st.well", "e": 1.9})
	for j in 16:
		var y := 1.25 + 0.46 * j
		var zz := mid.z + (0.17 if j % 2 == 0 else -0.17) + 0.03 * sin(j * 4.0)
		k.bx("st.cloth", mid.x + SHAFT * 0.5 - 0.004, y, zz - 0.07, mid.x + SHAFT * 0.5 + 0.004, y + 0.055, zz + 0.07, 0.0)
		k.bx("st.hone", mid.x + SHAFT * 0.5 - 0.020, y - 0.022, zz - 0.085, mid.x + SHAFT * 0.5 + 0.002, y, zz + 0.085, 0.006)
	# the board
	var bx0 := -15.35
	var bx1 := -11.75
	k.bx("ra.black", bx0, 0.92, z1 - 0.050, bx1, 2.02, z1 - 0.012, 0.010, "s")
	for q: Array in [[bx0 - 0.05, bx0], [bx1, bx1 + 0.05]]:
		k.bx("st.rib", q[0], 0.86, z1 - 0.065, q[1], 2.08, z1 - 0.010, 0.008, "s")
	k.bx("st.rib", bx0 - 0.05, 2.02, z1 - 0.065, bx1 + 0.05, 2.08, z1 - 0.010, 0.008, "s")
	k.bx("st.rib", bx0 - 0.05, 0.86, z1 - 0.065, bx1 + 0.05, 0.92, z1 - 0.010, 0.008, "s")
	for i in 4:
		for j in 10:
			var p := Vector3(bx0 + 0.20 + 0.3555 * j, 1.86 - 0.262 * i, z1 - 0.072)
			k.lathe_z("m.brass", Vector3(p.x, p.y + 0.052, p.z - 0.004), 0.006, 0.030, 8)
			var kind := (i * 7 + j * 3 + (j / 4)) % 4
			k.put(_lock(k, kind), Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.10 * (rnd(i, j) - 0.5) + (0.16 if j % 3 == 0 else -0.05)), p + Vector3(0, -0.022, -0.004)))
			k.bx("si.card", p.x - 0.030, p.y - 0.130, z1 - 0.0535, p.x + 0.030, p.y - 0.104, z1 - 0.050)
	var rake := Vector3(bx0 - 0.36, 1.92, z1 - 0.30)
	k.tube("m.brass", Kit.bend(pts([[rake.x - 0.10, 1.70, z1 - 0.01], [rake.x - 0.10, 1.70, z1 - 0.20], [rake.x, 1.86, z1 - 0.30]]), 0.06, 4), 0.008, 7)
	k.push(k.at(rake + Vector3(0, -0.04, 0)))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.004), V(0.034, 0.030), V(0.020, 0.040)]), 14)
	k.pop()
	k.put(P.flame(k, 0.022, 0.066), k.at(rake + Vector3(0, 0.005, 0)))
	z.lit(z.omni(rake + Vector3(0.03, 0.06, -0.02), AMBER, 3.6, 5.2, {"att": 1.15, "shadow": true, "size": 0.015, "fog": 0.4, "blur": 1.0}), "dusk", 0.8)
	# across from it a bench as wide as a hand is long, a vice, files by size. He still keeps his hand in
	k.put(P.table(k, 2.1, 0.46, {"key": "st.rib", "h": 0.88}), k.at(Vector3(-13.4, 0, z0 + 0.25)))
	k.sol_box(-14.45, 0.0, z0, -12.35, 0.88, z0 + 0.48)
	k.push(k.at(Vector3(-12.75, 0.88, z0 + 0.30)))
	k.bx("m.iron", -0.05, 0.0, -0.07, 0.05, 0.03, 0.07, 0.006)
	k.bx("m.iron", -0.035, 0.03, -0.05, 0.035, 0.12, -0.012, 0.006)
	k.bx("m.iron", -0.035, 0.05, 0.012, 0.035, 0.12, 0.045, 0.006)
	k.lathe_z("m.iron", Vector3(0, 0.055, 0.045), 0.010, 0.06, 10)
	k.tube("m.iron", pts([[-0.05, 0.055, 0.10], [0.05, 0.055, 0.10]]), 0.005, 6, true)
	k.pop()
	for j in 9:
		k.tube("st.steel", pts([[-14.25 + 0.10 * j, 0.888, z0 + 0.12], [-14.25 + 0.10 * j, 0.888, z0 + 0.16 + 0.018 * j]]), 0.0045, 5, true)
		k.tube("si.bowl", pts([[-14.25 + 0.10 * j, 0.890, z0 + 0.06], [-14.25 + 0.10 * j, 0.890, z0 + 0.125]]), 0.0085, 6, true)
	for j in 3:      # and three coats, none of them his
		var q := Vector3(-11.45 + 0.42 * j, 0, z0 + 0.04)
		k.lathe_z("m.iron", Vector3(q.x, 1.80, q.z), 0.010, 0.07, 8)
		k.put(garment(k, "coat", ["wa.c2", "wa.c7", "wa.c6"][j], ["wa.g1", "wa.c4", "wa.g3"][j], {"l": 1.05 + 0.08 * j}), Transform3D(Basis.IDENTITY, Vector3(q.x, 1.78, q.z + 0.13)))
	k.sol_box(-11.72, 0.55, z0, -10.34, 1.74, z0 + 0.30)
	_store(k, z, z0)
	# where he sleeps: over the door. Whoever comes in, comes in under it
	k.bx("st.rib", E0, 2.17, z0, E0 + bay - 0.02, 2.29, z1, 0.0, "wns")
	k.sol_box(E0, 2.17, z0, E0 + bay, 2.42, z1)
	k.bx("st.felt", E0 + 0.12, 2.29, z0 + 0.12, E0 + 0.95, 2.40, z1 - 0.40, 0.035, "b")
	k.bx("st.cloth", E0 + 0.10, 2.38, z0 + 0.60, E0 + 1.00, 2.45, z1 - 0.38, 0.030, "b")
	k.bx("sb.sheet", E0 + 0.22, 2.39, z0 + 0.16, E0 + 0.80, 2.48, z0 + 0.50, 0.04, "b")
	for j in 5:
		var y := 0.42 + 0.40 * j
		k.tube("st.steel", Kit.bend(pts([[E0 + bay + 0.10, y, z1], [E0 + bay + 0.10, y, z1 - 0.13], [E0 + bay + 0.44, y, z1 - 0.13], [E0 + bay + 0.44, y, z1]]), 0.02, 2), 0.010, 7)
	# at the end a table; on it a cloth, and on the cloth one lock
	var tb := Vector3(-8.45, 0, z0 + 0.62)
	k.put(P.table(k, 1.15, 0.72, {"key": "st.rib"}), k.at(tb, 0.0))
	k.sol_box(tb.x - 0.58, 0.0, tb.z - 0.36, tb.x + 0.58, 0.76, tb.z + 0.36)
	k.push(k.at(tb + Vector3(0.02, 0.76, 0.02), 0.12))
	k.bx("st.cloth", -0.26, 0.0, -0.20, 0.26, 0.006, 0.20, 0.002, "b")
	k.put(_lock(k, 2, true), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 1.9), Vector3(0.0, 0.034, 0.03)))
	for j in 11:
		k.tube("st.steel", pts([[0.20 + 0.0, 0.008, -0.17 + 0.028 * j], [0.33, 0.008, -0.17 + 0.028 * j + 0.004 * sin(j * 2.0)]]), 0.0016, 4, true)
	k.pop()
	k.put(P.desk_lamp(k), k.at(tb + Vector3(-0.42, 0.76, -0.18)))
	z.lit(z.spot(tb + Vector3(-0.30, 1.14, -0.06), tb + Vector3(0.02, 0.76, 0.02), AMBER, 0.85, 2.4, 55.0, {"att": 1.1, "edge": 0.8, "gi": 0.6, "fog": 0.2}), "dusk", 0.35)
	k.put(P.stool(k, "st.rib"), k.at(tb + Vector3(0.05, 0, 0.72)))
	k.sol_cyl(tb + Vector3(0.05, 0, 0.72), 0.17, 0.455)
	_cell_light(z, zc, 3.4)


## WEIGHTS: stone, laid so that each course leans in a hand further than the one below; half way along, the walls come together, and one goes through where the sand would
static func _weights(k: Kit, z: Variant) -> void:
	var z0 := 1.4
	var z1 := 4.8
	var zc := 3.1
	k.flat("sw.floor", R(E0, z0, E1, z1), 0.0)
	k.sol_floor(R(E0 - 0.2, z0, E1 + 1.4, z1), 0.0, 0.5)
	var c := V(-12.0, zc)
	for r: M.Flat in [M.Flat.new(V(E0, z0), V(E1, z0), c), M.Flat.new(V(E1, z1), V(E0, z1), c)]:
		M.wall(k, "sw.stone", r, 0.2, 0.0, 1.74, [])
	var off: Array = [0.10, 0.23, 0.39, 0.58, 0.80, 1.05]
	for e: float in [-1.0, 1.0]:
		var zw := zc + e * 1.7
		for j in 6:
			var y := 1.72 + 0.255 * j
			var n := 7 + j % 2
			for i in n:
				var x0 := maxf(E0, E0 + (i - 0.5 * (j % 2)) * 1.80)
				var x1 := minf(E1, E0 + (i + 1 - 0.5 * (j % 2)) * 1.80)
				if x1 > x0 + 0.05:
					bx(k, "sw.stone", Vector3(x0 + 0.002, y, zw + e * 0.02), Vector3(x1 - 0.002, y + 0.253, zw - e * (float(off[j]) + 0.012 * rnd(i, j))), 0.012, "t")
			k.sol_box(E0, y, minf(zw, zw - e * float(off[j])), E1, y + 0.255, maxf(zw, zw - e * float(off[j])))
	k.flat("sw.stone", R(E0, zc - 0.7, E1, zc + 0.7), 3.25, false)
	# the neck
	for e: float in [-1.0, 1.0]:
		var poly := PackedVector2Array()
		for j in 17:
			var t := j / 8.0 - 1.0
			poly.append(V(-12.9 + 1.15 * t, zc + e * (0.60 + 1.12 * pow(absf(t), 2.2))))
		poly.append(V(-11.75, zc + e * 1.74))
		poly.append(V(-14.05, zc + e * 1.74))
		k.prism("sw.stone", poly, 0.0, 3.26, {"smooth": true})
		for j in 4:
			var t0 := -0.8 + 0.4 * j
			var pp := PackedVector3Array()
			for t: float in [t0, t0 + 0.4]:
				for y: float in [0.0, 3.2]:
					pp.append(Vector3(-12.9 + 1.15 * t, y, zc + e * (0.60 + 1.12 * pow(absf(t), 2.2))))
					pp.append(Vector3(-12.9 + 1.15 * t, y, zc + e * 1.74))
			k.sol_hull(pp)
	_west(k, "sw.stone", "sw.hone", z0, z1, zc)
	_sky(k, z, "sw.stone", z0, z1, zc, 1.30, 0.0, 3.05, 2.7, {"rev": "sw.stone", "sill": "sw.hone", "well": "sw.well", "e": 1.2})
	# before the neck: thirteen weeks, a bag to a night, with what that night was short of
	var x0 := -18.05
	for i in 7:
		var y := 0.34 + 0.196 * i
		k.bx("sw.rib", x0, y - 0.022, z0, x0 + 3.02, y, z0 + 0.20, 0.004, "n")
		for j in 13:
			if i * 13 + j >= 88:
				continue
			k.put(_bag(k, (i + j * 2) % 3), k.at(Vector3(x0 + 0.13 + 0.23 * j + 0.012 * rnd(j, i), y, z0 + 0.105 + 0.015 * rnd(i, j)), 0.5 * (rnd(j, i + 3.0) - 0.5)))
	for x: float in [x0 - 0.02, x0 + 1.50, x0 + 3.02]:
		k.bx("sw.rib", x - 0.016, 0.0, z0, x + 0.016, 1.66, z0 + 0.21, 0.004, "bn")
	k.sol_box(x0, 0.0, z0, x0 + 3.02, 1.7, z0 + 0.22)
	# across from them a bed as hard as a bench, and the weights, from a hand to a finger's end
	k.bx("sw.stone", -18.2, 0.0, z1 - 0.84, -16.2, 0.40, z1, 0.015, "bs")
	k.bx("sw.felt", -18.16, 0.40, z1 - 0.80, -16.24, 0.46, z1 - 0.04, 0.02, "b")
	k.bx("wa.c4", -17.55, 0.45, z1 - 0.83, -16.22, 0.505, z1 - 0.02, 0.025, "b")
	k.bx("sb.sheet", -18.08, 0.45, z1 - 0.70, -17.68, 0.55, z1 - 0.14, 0.04, "b")
	k.sol_box(-18.2, 0.0, z1 - 0.84, -16.2, 0.5, z1)
	k.bx("sw.rib", -15.85, 0.0, z1 - 0.40, -14.35, 0.62, z1, 0.012, "bs")
	k.sol_box(-15.85, 0.0, z1 - 0.40, -14.35, 0.62, z1)
	var xx := -15.72
	for j in 9:
		var r := 0.085 * pow(0.80, j)
		xx += r
		k.lathe_at("m.brz2" if j < 5 else "m.brass", V(xx, z1 - 0.20), PackedVector2Array([V(0.0, 0.62), V(r, 0.62), V(r, 0.62 + r * 1.5), V(r * 0.80, 0.62 + r * 1.72), V(r * 0.22, 0.62 + r * 1.80), V(r * 0.22, 0.62 + r * 2.0), V(r * 0.42, 0.62 + r * 2.2), V(r * 0.30, 0.62 + r * 2.5), V(0.0, 0.62 + r * 2.55)]), 20)
		xx += r + 0.030
	# beyond it: a table in the middle, and sand coming down on to a pan as fine as a hair
	var t := Vector3(-9.35, 0, zc)
	k.push(k.at(t))
	k.lathe("sw.stone", PackedVector2Array([V(0.30, 0.0), V(0.30, 0.05), V(0.17, 0.12), V(0.12, 0.40), V(0.17, 0.66), V(0.34, 0.72)]), 32)
	k.lathe("sw.hone", PackedVector2Array([V(0.34, 0.715), V(0.60, 0.72), V(0.615, 0.735), V(0.615, 0.755), V(0.60, 0.77), V(0.0, 0.77)]), 48)
	k.pop()
	k.sol_cyl(t, 0.60, 0.77)
	k.push(k.at(t + Vector3(0, 0.77, 0), PI * 0.5))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.13, 0.014), V(0.05, 0.026), V(0.014, 0.05), V(0.010, 0.30), V(0.014, 0.58), V(0.0, 0.60)]), 24)
	k.tube("m.brass", pts([[-0.34, 0.512, 0], [-0.17, 0.536, 0], [0.0, 0.54, 0], [0.17, 0.536, 0], [0.34, 0.512, 0]]), PackedFloat32Array([0.004, 0.0065, 0.010, 0.0065, 0.004]), 8, true)
	for e: float in [-1.0, 1.0]:
		for j in 3:
			var a := TAU * j / 3.0 + 0.5
			k.tube("m.brass", pts([[e * 0.34, 0.512, 0], [e * 0.34 + cos(a) * 0.105, 0.105, sin(a) * 0.105]]), 0.0014, 4)
		k.lathe_at("m.brass", V(e * 0.34, 0.0), PackedVector2Array([V(0.0, 0.085), V(0.07, 0.088), V(0.115, 0.108), V(0.112, 0.111), V(0.068, 0.092), V(0.0, 0.090)]), 26)
	k.lathe_at("sw.sand", V(-0.34, 0.0), PackedVector2Array([V(0.090, 0.099), V(0.035, 0.128), V(0.0, 0.146)]), 20)
	for j in 4:
		k.lathe_at("m.brz2", V(0.34 + 0.035 * cos(j * 1.6), 0.035 * sin(j * 1.6)), PackedVector2Array([V(0.0, 0.092), V(0.024 - 0.004 * j, 0.092), V(0.024 - 0.004 * j, 0.128), V(0.008, 0.133), V(0.010, 0.145), V(0.0, 0.147)]), 12)
	k.tube("m.brass", pts([[-0.34, 0.05, -0.20], [-0.34, 1.52, -0.20], [-0.34, 1.52, -0.02]]), 0.008, 7)      # what the bag hangs from
	k.lathe_at("m.brass", V(-0.34, 0.0), PackedVector2Array([V(0.004, 1.02), V(0.006, 1.08), V(0.10, 1.22), V(0.105, 1.235), V(0.10, 1.24), V(0.0, 1.10)]), 24)
	k.tube("m.brass", pts([[-0.34, 1.20, -0.20], [-0.34, 1.20, -0.10]]), 0.006, 6)
	k.pop()
	k.put(_bag(k, 0), Transform3D(Basis.IDENTITY.scaled(Vector3(1.25, 1.35, 1.25)), t + Vector3(0.0, 1.995, 0.34)))
	P.thread(z, V(t.x, t.z + 0.34), 0.92, 1.79, "WeightsThread")
	k.put(P.desk_lamp(k), k.at(t + Vector3(0.10, 0.77, -0.44), 0.4))
	z.lit(z.spot(t + Vector3(0.10, 1.15, -0.36), t + Vector3(0.0, 0.77, 0.10), AMBER, 0.80, 2.4, 60.0, {"att": 1.1, "edge": 0.8, "gi": 0.6, "fog": 0.2}), "dusk", 0.35)
	k.put(P.chair(k, "sw.rib", "wa.c4"), k.at(t + Vector3(-1.02, 0, -0.05), PI * 0.5 + 0.1))
	k.sol_box(t.x - 1.26, 0.0, t.z - 0.29, t.x - 0.78, 0.90, t.z + 0.19)
	# a book that is not the keepers', on a shelf in the stone
	k.push(k.at(Vector3(-9.30, 0, z1 - 0.20), PI))
	k.bx("sw.rib", -0.50, 0.92, -0.20, 0.50, 0.96, 0.18, 0.008, "n")
	k.bx("sw.rib", -0.44, 0.60, -0.20, -0.38, 0.92, 0.12, 0.01, "n")
	k.bx("sw.rib", 0.38, 0.60, -0.20, 0.44, 0.92, 0.12, 0.01, "n")
	k.put(P.open_book(k), Transform3D(Basis(Vector3.RIGHT, 0.22), Vector3(0, 0.985, 0.02)))
	k.pop()
	k.sol_box(-9.8, 0.55, z1 - 0.40, -8.8, 1.0, z1)
	z.lit(z.omni(Vector3(-16.2, 1.80, zc), AMBER, 1.3, 4.6, {"att": 1.25, "fog": 0.3, "shadow": true, "size": 0.03}), "dusk", 0.7)
	k.push(k.at(Vector3(-16.2, 3.25, zc)))
	k.tube("m.iron", pts([[0, 0, 0], [0, -1.28, 0]]), 0.005, 5)
	k.lathe("m.brass", PackedVector2Array([V(0.0, -1.42), V(0.045, -1.415), V(0.062, -1.38), V(0.045, -1.36), V(0.0, -1.365)]), 18)
	k.pop()
	k.put(P.flame(k, 0.022, 0.066), k.at(Vector3(-16.2, 1.885, zc)))
	_cell_light(z, zc, 3.4)


## a little bag, tied (three of them, not quite alike)
static func _bag(k: Kit, j: int) -> String:
	var nm := "sw_bag%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 22.0)
	var r := 0.052 + 0.003 * j
	p.lathe("sw.sack", PackedVector2Array([V(0.0, 0.0), V(r * 0.86, 0.0), V(r * 1.04, 0.022), V(r, 0.058), V(r * 0.62, 0.088), V(r * 0.26, 0.099), V(r * 0.24, 0.105), V(r * 0.52, 0.126 + 0.004 * j), V(r * 0.30, 0.120), V(0.0, 0.108)]), 12)
	p.lathe("m.rope", PackedVector2Array([V(r * 0.24, 0.096), V(r * 0.36, 0.099), V(r * 0.36, 0.106), V(r * 0.24, 0.109)]), 10)
	return nm


## THE ELDEST BUT ONE: a white barrel that rises toward the light; and everything has been taken down
static func _eldest(k: Kit, z: Variant) -> void:
	var z0 := 5.2
	var z1 := 8.6
	var zc := 6.9
	k.flat("se.floor", R(E0, z0, E1, z1), 0.0)
	k.sol_floor(R(E0 - 0.2, z0, E1 + 1.4, z1), 0.0, 0.5)
	var ys := func(x: float) -> float: return lerpf(1.02, 2.02, (x - E0) / (E1 - E0))
	var h := 1.40
	var nx := 9
	for i in nx:
		var x0 := lerpf(E0, E1, float(i) / nx)
		var x1 := lerpf(E0, E1, float(i + 1) / nx)
		var acc := 0.0
		for j in 20:
			var q0 := -1.0 + j / 10.0
			var q1 := -1.0 + (j + 1) / 10.0
			var f := func(x: float, q: float) -> Vector3: return Vector3(x, float(ys.call(x)) + h * (1.0 - q * q), zc + q * 1.7)
			var n := func(q: float) -> Vector3: return -Vector3(0, 1.0, 2.0 * h * q / 1.7).normalized()
			var l: float = (f.call(x0, q0) as Vector3).distance_to(f.call(x0, q1))
			M.q4(k, "se.lime", [f.call(x0, q0), f.call(x1, q0), f.call(x1, q1), f.call(x0, q1)], [n.call(q0), n.call(q0), n.call(q1), n.call(q1)], [V(x0, -acc), V(x1, -acc), V(x1, -acc - l), V(x0, -acc - l)])
			acc += l
		for e: float in [-1.0, 1.0]:
			var zz := zc + e * 1.7
			M.q4(k, "se.lime", [Vector3(x0, 0, zz), Vector3(x1, 0, zz), Vector3(x1, ys.call(x1), zz), Vector3(x0, ys.call(x0), zz)], [Vector3(0, 0, -e), Vector3(0, 0, -e), Vector3(0, 0, -e), Vector3(0, 0, -e)], [V(x0 * -e, 0), V(x1 * -e, 0), V(x1 * -e, -float(ys.call(x1))), V(x0 * -e, -float(ys.call(x0)))])
	for e: float in [-1.0, 1.0]:
		var zz := zc + e * 1.7
		k.sol_box(E0, 0.0, minf(zz, zz + e * 0.2), E1, 3.4, maxf(zz, zz + e * 0.2))
		for i in 2:      # (where the vault comes down low no head goes through it)
			for j in 3:
				var pp := PackedVector3Array()
				for q: float in [0.55 + 0.15 * j, 0.70 + 0.15 * j]:
					for x: float in [lerpf(E0, -8.6, i * 0.5), lerpf(E0, -8.6, i * 0.5 + 0.5)]:
						pp.append(Vector3(x, float(ys.call(x)) + h * (1.0 - q * q), zc + e * q * 1.7))
						pp.append(Vector3(x, 3.4, zc + e * q * 1.7))
				k.sol_hull(pp)
		P.slope(k, "se.rib", Vector3(E0, 1.02, zz - e * 0.02), Vector3(E1, 2.02, zz - e * 0.02), 0.055, 0.075, false)      # a rail that goes up with the vault
		k.bx("se.rib", E0, 0.0, minf(zz, zz - e * 0.022), E1, 0.12, maxf(zz, zz - e * 0.022), 0.005, "bew")
	_west(k, "se.lime", "se.rib", z0, z1, zc, 2.5)
	_sky(k, z, "se.lime", z0, z1, zc, 2.0, 0.0, 3.0, 1.5, {"rev": "se.lime", "sill": "se.floor", "kerb": "se.hone", "well": "se.lime", "e": 1.6})
	# where things hung: paler. The nails have been left for whoever is next
	for q: Array in [[-17.3, 1.0, 0.42, 0.55, -1], [-16.45, 0.98, 0.62, 0.44, -1], [-15.3, 1.12, 0.30, 0.40, -1], [-10.6, 1.25, 0.95, 0.70, -1], [-9.2, 1.10, 0.36, 0.86, -1], [-8.1, 1.42, 0.50, 0.40, -1], [-15.6, 0.72, 1.90, 0.03, 1], [-15.6, 1.02, 1.90, 0.03, 1], [-11.2, 1.0, 0.56, 0.80, 1], [-9.0, 0.95, 1.20, 0.90, 1]]:
		var zz := zc + float(q[4]) * 1.7
		var e := -float(q[4])
		bx(k, "se.pale", Vector3(float(q[0]) - float(q[2]) * 0.5, q[1], zz), Vector3(float(q[0]) + float(q[2]) * 0.5, float(q[1]) + float(q[3]), zz + e * 0.0025), 0.0, "")
		if float(q[3]) > 0.1:
			k.lathe_z("m.iron", Vector3(q[0], float(q[1]) + float(q[3]) + 0.035, zz + (0.0 if e > 0.0 else -0.028)), 0.0035, 0.028, 6)
	# a bed with nothing on it: its ropes, and the mattress rolled up at the foot
	k.push(k.at(Vector3(-12.6, 0, z0 + 0.52)))
	for x: float in [-0.98, 0.98]:
		for zz: float in [-0.42, 0.42]:
			k.bx("se.rib", x - 0.035, 0.0, zz - 0.035, x + 0.035, 0.62 if x < 0.0 else 0.50, zz + 0.035, 0.008, "b")
		k.bx("se.rib", x - 0.018, 0.30, -0.40, x + 0.018, 0.40, 0.40, 0.006)
	for zz: float in [-0.42, 0.42]:
		k.bx("se.rib", -0.96, 0.30, zz - 0.018, 0.96, 0.40, zz + 0.018, 0.006)
	for j in 13:
		k.tube("m.rope", pts([[-0.90 + 0.15 * j, 0.365, -0.41], [-0.90 + 0.15 * j, 0.350, 0.0], [-0.90 + 0.15 * j, 0.365, 0.41]]), 0.0045, 4)
	for j in 5:
		k.tube("m.rope", pts([[-0.96, 0.372, -0.32 + 0.16 * j], [0.0, 0.356, -0.32 + 0.16 * j], [0.96, 0.372, -0.32 + 0.16 * j]]), 0.0045, 4)
	var roll: Array = []
	for i in 2:
		var row := PackedVector3Array()
		for j in 37:
			var a := TAU * 2.6 * j / 36.0
			var r := 0.052 + 0.105 * j / 36.0
			row.append(Vector3(0.68 + cos(a) * r, 0.375 + 0.16 + sin(a) * r, -0.36 + 0.72 * i))
		roll.append(row)
	k.sheet("se.felt", roll, false, 1.0, true)
	for zz: float in [-0.20, 0.20]:
		var ring := PackedVector3Array()
		for j in 17:
			ring.append(Vector3(0.68 + cos(TAU * j / 16.0) * 0.162, 0.535 + sin(TAU * j / 16.0) * 0.162, zz))
		k.tube("m.rope", ring, 0.006, 5)
	k.sol_box(-1.0, 0.0, -0.45, 1.0, 0.65, 0.45)
	k.pop()
	# a chair that looks at the door; by the door what is to go. The cup has been washed, and turned over
	k.put(P.chair(k, "se.rib", "se.rib"), k.at(Vector3(-11.3, 0, zc + 0.35), -PI * 0.5))
	k.sol_box(-11.54, 0.0, zc + 0.11, -11.06, 0.90, zc + 0.59)
	k.put(P.pack(k, "se.felt", "wa.c4"), k.at(Vector3(-18.35, 0.0, z1 - 0.32), -0.4))
	k.sol_box(-18.6, 0.0, z1 - 0.55, -18.1, 0.6, z1 - 0.05)
	for e: float in [-1.0, 1.0]:
		k.put(boot(k, 2, "wa.hide"), k.at(Vector3(-17.80 + 0.055 * e, 0.0, z1 - 0.26), PI + 0.05 * e))
	k.tube("se.rib", pts([[-17.50, 0.0, z1 - 0.30], [-17.44, 0.75, z1 - 0.16], [-17.40, 1.02, z1 - 0.055]]), 0.013, 8, true)
	k.push(k.at(Vector3(-6.44, 0.20, zc + 0.70)))
	k.lathe("m.pot", PackedVector2Array([V(0.036, 0.0), V(0.030, 0.045), V(0.018, 0.062), V(0.018, 0.068), V(0.0, 0.068)]), 18)
	k.pop()
	P.light_butter(k, Vector3(-16.55, 0.0, z1 - 0.24))      # one lamp has been left, on the floor
	z.lit(z.omni(Vector3(-16.55, 0.30, z1 - 0.40), Color(1.0, 0.66, 0.36), 1.0, 4.6, {"att": 1.2, "fog": 0.3, "shadow": true, "size": 0.02, "blur": 1.2}), "dusk", 0.55)
	_cell_light(z, zc, 3.4)




# ------------------------------------------------------------------ THE FIFTH DOOR
## the cut in the rock: how it stands at x, q along its line from one foot (0) to the other (1)
static func _cut(x: float, q: float) -> Vector3:
	var a := PI * q
	var c := cos(a)
	var s := sin(a)
	var y := 3.28 * pow(maxf(s, 0.0), 0.62)
	var z := 10.5 - signf(c) * pow(absf(c), 0.55) * 1.5
	var n := sin(x * 2.1 + y * 1.7) * 0.030 + sin(x * 5.3 - y * 3.1 + z * 2.0) * 0.016 + sin(x * 0.9 + z * 4.0 + 1.0) * 0.030
	return Vector3(x, y - n * s, z + n * signf(c))


static func _brother(k: Kit, m: RefCounted, z: Variant) -> void:
	var z0 := 9.0
	var z1 := 12.0
	var zc := 10.5
	k.flat("sb.floor", R(E0, z0 - 0.1, E1, z1 + 0.1), 0.0)
	k.sol_floor(R(E0 - 0.2, z0, RX0 + 0.2, z1), 0.0, 0.5)
	# the rock, with a hole in it for the sky
	var hx0 := -12.30
	var hx1 := -10.90
	var nq := 34
	var xs: Array = []
	for j in 32:
		xs.append(lerpf(E0, E1, j / 31.0))
	xs.append(hx0)
	xs.append(hx1)
	xs.sort()
	for i in xs.size() - 1:
		var xa: float = xs[i]
		var xb: float = xs[i + 1]
		if xb - xa < 1e-3:
			continue
		var xm := (xa + xb) * 0.5
		var hole := xm > hx0 and xm < hx1
		for part: Array in ([[0.0, 0.565], [0.735, 1.0]] if hole else [[0.0, 0.565], [0.565, 0.735], [0.735, 1.0]]):
			var rows: Array = []
			for x: float in [xa, xb]:
				var row := PackedVector3Array()
				var n := maxi(3, roundi(nq * (float(part[1]) - float(part[0]))))
				for j in n + 1:
					row.append(_cut(x, lerpf(part[0], part[1], float(j) / n)))
				rows.append(row)
			_rock(k, "sb.rock", rows)
	var qa := _cut(hx0, 0.735)
	var qb := _cut(hx0, 0.565)
	var za := minf(qa.z, qb.z) - 0.02
	var zb := maxf(qa.z, qb.z) + 0.02
	var hs: Array = []
	for x: float in xs:
		if x > hx0 - 1e-4 and x < hx1 + 1e-4 and (hs.is_empty() or x - float(hs[hs.size() - 1]) > 1e-3):
			hs.append(x)
	for i in hs.size() - 1:
		for q: float in [0.565, 0.735]:
			var a := _cut(hs[i], q)
			var b := _cut(hs[i + 1], q)
			k.quad("sb.rock", a, b, Vector3(b.x, YT, b.z), Vector3(a.x, YT, a.z), Vector3.BACK if q < 0.6 else Vector3.FORWARD)
	for i in 6:
		for x: float in [hx0, hx1]:
			var a := _cut(x, lerpf(0.565, 0.735, i / 6.0))
			var b := _cut(x, lerpf(0.565, 0.735, (i + 1) / 6.0))
			k.quad("sb.rock", a, b, Vector3(x, YT, b.z), Vector3(x, YT, a.z), Vector3.RIGHT if x < -11.6 else Vector3.LEFT)
	k.flat("p.sky", R(hx0 - 0.02, za - 0.12, hx1 + 0.02, zb + 0.12), YT, false)
	for e: float in [z0, z1]:
		k.sol_box(E0, 0.0, e if e > 10.0 else e - 0.3, E1, 3.3, e + 0.3 if e > 10.0 else e)
	_west(k, "sb.rock", "sb.slick", z0, z1, zc)
	# the last wall: the way through, 2.2 metres of rock, and a door in the middle of it
	var r := M.Flat.new(V(E1, z0), V(E1, z1), V(-12.0, zc))
	M.wall(k, "sb.rock", r, 1.10, 0.0, 3.42, [{"s": 10.4 - z0, "w": 0.95, "h": 2.1, "rise": 0.16, "y": 0.0}], {"revkey": "sb.rock", "sillkey": "sb.floor"})
	P.door(z, "sil.warm", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-5.5, 0, 10.4)), 0.95, 2.1, {"one": true, "sound": 0.12, "speed": 0.55, "near": 1.0, "draw": func(p: Kit, lw: float, h: float) -> void: _felt_leaf(p, lw, h)})
	k.bx("ra.pilot", -5.560, 0.006, 9.96, -5.548, 0.024, 10.84)      # what comes out under it
	var hot := Color(1.0, 0.64, 0.32)
	z.omni(Vector3(-6.02, 0.90, 10.4), hot, 2.6, 3.6, {"att": 1.1, "shadow": true, "size": 0.05, "fog": 1.2, "blur": 1.5, "gi": 1.4})
	# it lies on the floor as high as a knee, for the hanging ends there; and everything that stands on the floor stands in it
	z.spot(Vector3(-5.66, 0.36, 10.4), Vector3(-12.0, 0.06, 10.36), hot, 9.0, 14.5, 52.0, {"att": 0.72, "edge": 0.45, "shadow": true, "size": 0.012, "fog": 2.4, "blur": 1.0, "gi": 1.2, "bias": 0.03, "name": "UnderTheDoor"})
	# the hanging before it. It moves aside for whoever comes
	var h := Kit.new()
	var rows: Array = []
	for j in 12:
		var row := PackedVector3Array()
		for c in 37:
			var u := c / 36.0
			row.append(Vector3(0.018 * sin(u * 26.0) * (0.45 + 0.55 * j / 11.0), -1.86 * j / 11.0, -0.545 + 1.09 * u))
		rows.append(row)
	h.sheet("sb.hang", rows, false, 1.0, true)
	h.bx("wa.robe", -0.008, -1.880, -0.545, 0.008, -1.850, 0.545, 0.003)
	var hang: Node3D = z.mover("Hanging", h, Transform3D(Basis.IDENTITY, Vector3(E1 - 0.065, 2.215, 10.4)), false)
	k.tube("m.iron", pts([[E1 - 0.065, 2.225, 9.74], [E1 - 0.065, 2.225, 11.06]]), 0.011, 8, true)
	for e: float in [9.80, 11.0]:
		k.tube("m.iron", pts([[E1 - 0.065, 2.225, e], [E1 + 0.01, 2.225, e]]), 0.009, 6)
	var st := {"o": 0.0, "to": 0.0}
	z.snare(Vector3(E1 - 0.06, 1.0, 10.4), Vector3(1.25, 1.6, 1.0), func() -> void:
		st["to"] = 1.0
		(z.host as Node).call("sound", "cloth", z.transform * Vector3(E1, 1.4, 10.4), 0.35), {"again": true, "out": func() -> void: st["to"] = 0.0})
	z.tick(func(dt: float) -> void:
		if is_equal_approx(float(st["o"]), float(st["to"])):
			return
		st["o"] = move_toward(float(st["o"]), float(st["to"]), dt * 2.6)
		var o := smoothstep(0.0, 1.0, float(st["o"]))
		hang.transform = Transform3D(Basis.from_scale(Vector3(1.0 + 1.6 * o, 1.0, 1.0 - 0.80 * o)), Vector3(E1 - 0.065, 2.215, 10.4 + 0.43 * o)))
	# a mat, and the wall in front of it
	var mt := Vector3(-15.6, 0, 9.78)
	k.bx("m.reed", mt.x - 0.48, 0.0, mt.z - 0.42, mt.x + 0.48, 0.016, mt.z + 0.50, 0.005, "b")
	k.put(P.cushion(k, "wa.c6", true), k.at(mt + Vector3(0, 0.016, 0.06)))
	var on := func(x: float, y: float) -> Vector3:      # (a point on the north wall's rock)
		var q := asin(pow(clampf(y / 3.28, 0.0, 1.0), 1.0 / 0.62)) / PI
		return _cut(x, q) + Vector3(0, 0, 0.004)
	var mid: Vector3 = on.call(mt.x, 0.88)
	for j in 24:
		var a := TAU * j / 24.0
		var b := TAU * (j + 1) / 24.0
		k.face("sb.slick", PackedVector3Array([mid, on.call(mt.x + cos(a) * 0.17, 0.88 + sin(a) * 0.12), on.call(mt.x + cos(b) * 0.17, 0.88 + sin(b) * 0.12)]), Vector3.BACK)
	# his bowl
	k.put("si_bowl", k.at(Vector3(mt.x + 0.72, 0.0, 9.52)))
	k.put("si_spoon", k.at(Vector3(mt.x + 0.86, 0.0, 9.56), 0.3))
	# the bed: linen drawn as tight as a drum, a blanket folded in three. It lies under the hole in the roof
	var b0 := -12.85
	var b1 := -10.75
	bx(k, "sb.rock", Vector3(b0, 0.0, 11.02), Vector3(b1, 0.40, 12.0), 0.03, "bs")
	bx(k, "sb.sheet", Vector3(b0 + 0.03, 0.39, 11.04), Vector3(b1 - 0.03, 0.50, 11.92), 0.018, "b")
	bx(k, "sb.sheet", Vector3(b1 - 0.52, 0.50, 11.16), Vector3(b1 - 0.10, 0.585, 11.82), 0.030, "b")
	for j in 3:
		bx(k, "sb.felt", Vector3(b0 + 0.10, 0.50 + 0.026 * j, 11.10), Vector3(b0 + 0.56 - 0.004 * j, 0.525 + 0.026 * j, 11.86), 0.010, "b")
	k.sol_box(b0, 0.0, 11.02, b1, 0.52, 12.0)
	z.lit(z.spot(Vector3(-11.6, YT - 0.3, (za + zb) * 0.5), Vector3(-11.75, 0.5, 11.35), DAYC, 16.0, 12.0, 10.5, {"att": 0.6, "edge": 0.4, "fog": 2.2, "gi": 1.6, "shadow": true}), "day", 0.045)
	z.lit(z.area(Vector3(-11.6, 3.05, 10.75), Vector3(0, -1, -0.1), 1.2, 0.8, DAYC, 0.9, 6.0, {"fog": 0.4}), "day", 0.035)
	# by the hanging, in a row, what has been put off. There is a bell over it, on a wire that comes out of the floor
	for j in 8:
		for e: float in [-1.0, 1.0]:
			k.put(slipper(k, j % 3), Transform3D(Basis(Vector3.UP, PI + 0.06 * sin(j * 3.0 + e)).scaled(Vector3.ONE * (0.90 + 0.028 * ((j * 5) % 8))), Vector3(-9.95 + 0.33 * j + 0.055 * e, 0.0, 11.70 + 0.012 * sin(j * 5.0))))
	var bl := Vector3(-7.45, 2.02, 11.84)
	var spring := PackedVector3Array()
	for j in 41:
		var a := TAU * 2.5 * j / 40.0
		var rr := 0.020 + 0.030 * j / 40.0
		spring.append(bl + Vector3(cos(a) * rr, 0.10 + sin(a) * rr, 0.0))
	k.tube("m.brass", spring, 0.0022, 5)
	k.push(k.at(bl + Vector3(0.05, 0.09, 0)))
	P.bell(k, 0.040, 0.060, "m.brass")
	k.pop()
	k.tube("m.brass", pts([[bl.x, bl.y + 0.10, bl.z], [bl.x, 0.0, bl.z + 0.02]]), 0.0016, 4)
	P.light_butter(k, Vector3(-17.9, 0.0, 9.34))
	z.lit(z.omni(Vector3(-17.75, 0.30, 9.60), Color(1.0, 0.66, 0.36), 0.9, 4.2, {"att": 1.25, "fog": 0.4, "size": 0.02, "shadow": true, "blur": 1.3}), "dusk", 0.7)
	_cell_light(z, zc, 3.0)


## a leaf padded with felt on both its faces, and nailed down in squares
static func _felt_leaf(p: Kit, w: float, h: float) -> void:
	p.bx("ra.hull2", 0.004, 0.03, -0.028, w - 0.004, h - 0.012, 0.028, 0.004)
	for e: float in [-1.0, 1.0]:
		p.bx("ra.baize", 0.03, 0.06, minf(e * 0.026, e * 0.050), w - 0.03, h - 0.04, maxf(e * 0.026, e * 0.050), 0.018)
		for i in 7:
			for j in 4:
				p.ball("ra.brass", Vector3(0.06 + (w - 0.12) * j / 3.0, 0.09 + (h - 0.17) * i / 6.0, e * 0.049), 0.009, 6, 0.6)
		p.tube("ra.brass", Kit.bend(pts([[w - 0.10, 0.92, e * 0.046], [w - 0.10, 0.92, e * 0.095], [w - 0.10, 1.14, e * 0.095], [w - 0.10, 1.14, e * 0.046]]), 0.02, 3), 0.008, 7)


static func _rock(k: Kit, key: String, rows: Array) -> void:
	var a: PackedVector3Array = rows[0]
	var b: PackedVector3Array = rows[1]
	var c := a.size() / 2
	var inw := Vector3(0, 1.3, 10.5) - Vector3(0, a[c].y, a[c].z)
	k.sheet(key, rows, false, 1.0 if (a[c + 1] - a[c - 1]).cross(b[c] - a[c]).dot(inw) > 0.0 else -1.0)


## a felt shoe for indoors: three colours of it (part). Its toe along +z
static func slipper(k: Kit, j: int) -> String:
	var nm := "sb_slip%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 24.0)
	_last(p, ["wa.c4", "sb.felt", "wa.c6"][j], 0.245, 0.092, 0.050, 0.055, 0.0)
	return nm


## a shoe on a last: l long, w wide, its toe t high, its heel q high, and a leg of `leg` over it. Its toe along +z, its heel at -0.4 l
static func _last(p: Kit, key: String, l: float, w: float, t: float, q: float, leg: float, sole := "m.lack", flare := 1.0) -> void:
	var n := 14
	var rows: Array = []
	var prof: Array = [[0.0, 1.0], [0.35, 1.03], [0.70, 0.86], [1.0, 0.46]]
	var line := func(a: float) -> Vector2:      # (the sole's outline)
		var s := cos(a)
		var u := sin(a)
		var hw := w * 0.5 * (0.80 + 0.20 * s) * (1.0 + 0.10 * s * (1.0 - absf(s)))
		return Vector2(u * hw, s * l * 0.5 + l * 0.10)
	for v: Array in prof:
		var row := PackedVector3Array()
		for j in n + 1:
			var a := TAU * j / n
			var o: Vector2 = line.call(a)
			var top := lerpf(q, t, clampf((o.y + l * 0.4) / l, 0.0, 1.0))
			row.append(Vector3(o.x * float(v[1]), 0.010 + (top - 0.010) * float(v[0]), (o.y - l * 0.10) * lerpf(1.0, float(v[1]), 0.6) + l * 0.10))
		rows.append(row)
	if leg > 0.0:
		for v: Array in [[0.10, 0.52, 0.42], [0.45, 0.60, 0.44], [0.85, 0.66 * flare, 0.47 * flare], [1.0, 0.68 * flare, 0.49 * flare]]:
			var row := PackedVector3Array()
			for j in n + 1:
				var a := TAU * j / n
				row.append(Vector3(sin(a) * w * float(v[1]), q + leg * float(v[0]), -l * 0.14 + cos(a) * l * 0.62 * float(v[2])))
			rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	var foot := PackedVector2Array()
	for j in n:
		var o: Vector2 = line.call(TAU * j / n)
		foot.append(Vector2(o.x * 1.04, o.y * 1.02))
	p.prism(sole, foot, 0.0, 0.012, {"bot": false})




# ------------------------------------------------------------------ THE RADIO ROOM
static func ray(z: float) -> float:      # the vault's height over z
	return RY + RH * (1.0 - pow((z - RZM) / 7.7, 2.0))


static func _radio(k: Kit, m: RefCounted, z: Variant) -> void:
	var c := V(2.3, RZM)
	# the floor, and the hole the stair goes down by
	var hole := PackedVector2Array()
	for j in 33:
		var a := TAU * j / 32.0 - PI * 0.5
		hole.append(WELL + V(cos(a), sin(a)) * (WR + 0.06))
	var fl := func(poly: PackedVector2Array) -> void: k.flat("ra.floor", poly, 0.0)
	var top := PackedVector2Array([V(RX0, RZ0), V(WELL.x, RZ0)])      # (cut along the well's middle: two pieces without a hole)
	for j in 17:
		top.append(hole[32 - j])
	top.append_array(PackedVector2Array([V(WELL.x, 0.6), V(RX0, 0.6)]))
	var tp2 := PackedVector2Array([V(WELL.x, RZ0), V(-1.4, RZ0), V(-1.4, 0.6), V(WELL.x, 0.6)])
	for j in 17:
		tp2.append(hole[16 - j])
	fl.call(top)
	fl.call(tp2)
	fl.call(R(-1.4, RZ0, RX1, 0.6))
	fl.call(R(RX0, 0.6, RX1, RZ1))
	k.sol_floor(R(-1.4, RZ0, RX1 + 1.4, 0.6), 0.0, 0.35)
	k.sol_floor(R(RX0, 0.6, RX1 + 1.4, RZ1), 0.0, 0.35)
	k.sol_floor(top, 0.0, 0.35)
	k.sol_floor(tp2, 0.0, 0.35)
	k.push(k.at(Vector3(WELL.x, 0, WELL.y)))
	k.lathe("ra.hull2", PackedVector2Array([V(WR + 0.06, -0.86), V(WR + 0.06, 0.02), V(WR + 0.06, 0.02), V(WR + 0.13, 0.02), V(WR + 0.13, 0.0)]), 32, 0.0, TAU, true)
	k.pop()
	# the walls: low on two sides, and quilted. Ribs of iron over the boat
	var n := M.Flat.new(V(RX0, RZ0), V(RX1, RZ0), c)
	var s := M.Flat.new(V(RX1, RZ1), V(RX0, RZ1), c)
	for r: M.Flat in [n, s]:
		M.wall(k, "ra.quilt", r, 0.4, 0.0, RY + 0.02, [])
		P.mould(k, "ra.hull2", r, 0.0, P.skirting(0.28, 0.05))
	var from := 0.115
	M.vault(k, "ra.quilt", V(RX0, RZM), V(RX1, RZM), 15.4, RY, RH, {"from": 0.0, "to": from, "n": 6, "m": 3})
	M.vault(k, "ra.quilt", V(RX0, RZM), V(RX1, RZM), 15.4, RY, RH, {"from": 1.0 - from, "to": 1.0, "n": 6, "m": 3})
	M.vault(k, "ra.vault", V(RX0, RZM), V(RX1, RZM), 15.4, RY, RH, {"from": from, "to": 1.0 - from, "n": 30, "m": 3})
	for e: float in [-1.0, 1.0]:
		var q := (1.0 - 2.0 * from)
		k.push(Transform3D(Basis(Vector3.RIGHT, e * atan2(2.0 * RH * q, 7.7)), Vector3(0, RY + RH * (1.0 - q * q), RZM + e * q * 7.7)))
		k.bx("ra.brass", RX0, -0.030, -0.022, RX1, 0.02, 0.022, 0.008, "ew")
		k.pop()
	for j in 7:
		var x := lerpf(RX0 + 0.09, RX1 - 0.09, j / 6.0)
		M.rib(k, "ra.iron", Vector3(x, RY, RZM), Vector3.BACK, 15.4 - 0.34, RH - 0.15, 0.13, 0.17, {"n": 40, "feet": RY, "solid": true})
		M.rib(k, "ra.iron", Vector3(x, RY, RZM), Vector3.BACK, 15.4 - 0.38, RH - 0.17, 0.22, 0.022, {"n": 40, "feet": RY, "solid": false})
		for e: float in [-1.0, 1.0]:
			k.bx("ra.iron", x - 0.13, 0.0, RZM + e * 7.53 - 0.16, x + 0.13, 0.26, RZM + e * 7.53 + 0.16, 0.02, "b")
			for i in 5:
				var u := e * (5.9 - 1.3 * i)
				k.lathe_at("ra.china", V(x, RZM + u), PackedVector2Array([V(0.0, ray(RZM + u) - 0.335), V(0.014, ray(RZM + u) - 0.33), V(0.026, ray(RZM + u) - 0.29), V(0.018, ray(RZM + u) - 0.27), V(0.026, ray(RZM + u) - 0.24), V(0.016, ray(RZM + u) - 0.18)]), 10)
	# its two ends
	var w := M.Flat.new(V(RX0, RZ0), V(RX0, RZ1), c)
	M.wall(k, "ra.end", w, 1.10, 0.0, 4.22, [{"s": 10.4 - RZ0, "w": 0.95, "h": 2.1, "rise": 0.16, "y": 0.0, "trim": ["ra.hull2", 0.11, 0.05]}], {"revkey": "ra.quilt", "sillkey": "ra.hull2"})
	var ea := M.Flat.new(V(RX1, RZ0), V(RX1, RZ1), c)
	M.wall(k, "ra.end", ea, 1.40, 0.0, 4.22, [{"s": 4.0 - RZ0, "w": 2.2, "h": 2.8, "rise": 1.7, "y": 0.0, "trim": ["ra.hull2", 0.16, 0.06]}], {"revkey": "mp.wall", "sillkey": "mp.deck"})
	for q: Array in [[w, [V(13.17, 14.43)]], [ea, [V(6.14, 8.66)]]]:
		P.mould(k, "ra.quilt", q[0], 0.0, PackedVector2Array([V(0.030, 0.0), V(0.030, 0.96), V(0.0, 0.96)]), q[1])
		P.mould(k, "ra.hull2", q[0], 0.95, P.rail(0.07, 0.05), q[1])
		P.mould(k, "ra.hull2", q[0], 0.0, P.skirting(0.28, 0.05), q[1])
	_well(k, z)
	# light: the masts, and a shade over every place
	var hot := Color(1.0, 0.70, 0.42)
	for q: Array in [[-2.6, 1.9, true], [0.0, 2.6, true], [2.6, 2.2, true]]:
		z.omni(SETC + Vector3(0.0, 2.05, float(q[0])), hot, q[1], 7.2, {"att": 1.1, "shadow": q[2], "size": 0.10, "fog": 0.7, "gi": 1.3, "blur": 1.6})
	z.omni(SETC + Vector3(0.1, 1.95, -3.75), Color(0.22, 0.36, 1.0), 2.6, 5.2, {"att": 1.15, "fog": 0.7, "gi": 0.9})
	z.bounce(Vector3(2.3, 2.1, RZM), Vector3(14.4, 5.0, 16.2), {"energy": 1.15, "prop": 0.58, "more": true, "without": ["m.brass", "m.brassl", "m.gilt", "ra.brass", "ra.copper", "ra.china", "m.iron", "m.parch", "m.rope", "si.bowl"]})
	z.probe(Vector3(2.3, 2.1, RZM), Vector3(13.4, 4.2, 15.4), {"off": Vector3(-3.6, -0.3, 4.4), "far": 30.0})
	z.dust(Vector3(2.3, 2.6, 2.6), Vector3(5.0, 2.4, 9.0), 90, Color(1.0, 0.74, 0.46), 0.006)


## the stair to the clothes: round an iron post, a turn and three quarters
static func _well(k: Kit, z: Variant) -> void:
	k.push(k.at(Vector3(WELL.x, 0, WELL.y)))
	S.flight(k, "ra_tread", 0.07, WR, 100.0, 700.0, 0.0, 5.0, 27, "ra.hull2", "ra.brass", {"th": 0.045})
	k.tube("ra.iron", pts([[0, WY, 0], [0, 1.12, 0]]), 0.075, 16, true)
	k.lathe("ra.brass", PackedVector2Array([V(0.075, 1.10), V(0.092, 1.12), V(0.092, 1.14), V(0.040, 1.165), V(0.036, 1.19), V(0.066, 1.215), V(0.070, 1.225), V(0.0, 1.225)]), 18)      # (on its head a lamp, so that one sees where it goes)
	k.ball("g.oil", Vector3(0, 1.292, 0), 0.074, 18, 1.06)
	k.lathe("ra.brass", PackedVector2Array([V(0.030, 1.362), V(0.030, 1.370), V(0.010, 1.382), V(0.008, 1.400), V(0.0, 1.404)]), 12)
	var path := S.fine([Vector2(100.0, 0.0), Vector2(722.0, WY)], 6.0)
	S.rail(k, path, WR - 0.05, [], {"key": "ra.brass", "thin": "ra.iron", "h": 0.98, "lines": [0.32, 0.65], "post": 24.0, "solid": true})
	S.plate(k, "ra.iron", path, WR - 0.02, WR + 0.012, 0.02, 0.24)
	# the head of it: one steps on from the east
	S.landing(k, 0.07, WR + 0.065, 32.0, 100.0, 0.0, "ra.hull2", "", 0.05)
	for q: Array in [[1.02, 0.020, "ra.brass"], [0.68, 0.009, "ra.iron"], [0.34, 0.009, "ra.iron"]]:
		k.tube(q[2], PackedVector3Array([S.pol(0.07, 31.0, q[0]), S.pol(WR + 0.11, 31.0, q[0])]), q[1], 8)
	var bar := PackedVector3Array()
	for az: float in [28.5, 31.5]:
		for r: float in [0.05, WR + 0.14]:
			bar.append(S.pol(r, az, -0.2))
			bar.append(S.pol(r, az, 1.10))
	k.sol_hull(bar)
	z.omni(Vector3(WELL.x, 1.52, WELL.y), Color(1.0, 0.74, 0.44), 1.7, 4.6, {"att": 1.25, "fog": 0.4, "gi": 0.7, "shadow": true, "size": 0.04})
	var rnd_ := S.fine([Vector2(100.0, 0.0), Vector2(392.0, 0.0)], 6.0)
	S.rail(k, rnd_, WR + 0.11, [], {"key": "ra.brass", "thin": "ra.iron", "h": 1.02, "lines": [0.34, 0.68], "post": 23.0})
	k.pop()


## THE SET. half its width, at t (-1 its bow in the north, 1 its stern in the south)
static func beam(t: float) -> float:
	return SETW * pow(maxf(1.0 - pow(absf(t), 2.4), 0.0), 0.62) + 0.12 * (1.0 - absf(t))


## a place on its sloping board: e (-1 west, 1 east), along it (metres from its middle), up the slope 0..1. +z comes out of the board, x runs along it
static func board(e: float, dz: float, u: float) -> Transform3D:
	var w := beam(dz / SETL)
	var w2 := beam(dz / SETL + 0.01)
	var a := atan2((w2 - w) * e, 0.01 * SETL)
	var x := w - 0.34 - 0.26 * u
	var o := SETC + Vector3(e * x, 0.80 + 0.52 * u, dz)
	var out := Vector3(e * 0.8944, 0.4472, 0.0)
	var along := Vector3(sin(a), 0, cos(a)) * -e
	out = (out - along * out.dot(along)).normalized()
	var up := out.cross(along).normalized()
	return Transform3D(Basis(along, up, out), o)


static func _big_set(k: Kit, z: Variant) -> void:
	var n := 40
	var line := func(f: Callable, y: float, e: float) -> PackedVector3Array:
		var p := PackedVector3Array()
		for j in n + 1:
			var t := -1.0 + 2.0 * j / n
			t = signf(t) * (1.0 - pow(1.0 - absf(t), 1.25))
			p.append(SETC + Vector3(e * float(f.call(beam(t), t)), y, t * SETL))
		return p
	for e: float in [-1.0, 1.0]:
		var strip := func(key: String, f0: Callable, y0: float, f1: Callable, y1: float, out: Vector3) -> void:
			var a: PackedVector3Array = line.call(f0, y0, e)
			var b: PackedVector3Array = line.call(f1, y1, e)
			k.sheet(key, [a, b], false, 1.0 if (a[21] - a[19]).cross(b[20] - a[20]).dot(out) > 0.0 else -1.0)
		# the hull under the desk: strakes, lapped, no two out of one tree
		for i in 7:
			var u0 := i / 7.0
			var u1 := (i + 1) / 7.0
			var y0 := lerpf(0.24, 0.70, u0)
			var y1 := lerpf(0.24, 0.70, u1)
			var g := func(u: float, lip: float) -> Callable: return func(w: float, _t: float) -> float: return maxf(w * lerpf(0.34, 0.86, pow(u, 0.62)) - 0.02 + lip, 0.0)
			strip.call("ra.hull" if i % 3 != 1 else "ra.hull2", g.call(u0, 0.014), y0, g.call(u1, 0.014), y1 + 0.012, Vector3(e, -0.6, 0))
			strip.call("ra.hull2", g.call(u1, 0.014), y1 + 0.012, g.call(u1, 0.0), y1 + 0.012, Vector3.UP)
		# the desk all round: baize, with a brass edge
		strip.call("ra.hull", func(w: float, _t: float) -> float: return maxf(w - 0.02, 0.0), 0.715, func(w: float, _t: float) -> float: return maxf(w * 0.80 - 0.02, 0.0), 0.715, Vector3.DOWN)
		strip.call("ra.brass", func(w: float, _t: float) -> float: return w, 0.715, func(w: float, _t: float) -> float: return w, 0.765, Vector3(e, 0, 0))
		strip.call("ra.brass", func(w: float, _t: float) -> float: return w, 0.765, func(w: float, _t: float) -> float: return maxf(w - 0.030, 0.0), 0.768, Vector3.UP)
		strip.call("ra.baize", func(w: float, _t: float) -> float: return maxf(w - 0.030, 0.0), 0.764, func(w: float, _t: float) -> float: return maxf(w - 0.33, 0.0), 0.764, Vector3.UP)
		# its board, and the deck
		strip.call("ra.brass", func(w: float, _t: float) -> float: return maxf(w - 0.325, 0.0), 0.764, func(w: float, _t: float) -> float: return maxf(w - 0.34, 0.0), 0.80, Vector3(e, 0.4, 0))
		strip.call("ra.black", func(w: float, _t: float) -> float: return maxf(w - 0.34, 0.0), 0.80, func(w: float, _t: float) -> float: return maxf(w - 0.60, 0.0), 1.32, Vector3(e, 0.5, 0))
		strip.call("ra.brass", func(w: float, _t: float) -> float: return maxf(w - 0.595, 0.0), 1.318, func(w: float, _t: float) -> float: return maxf(w - 0.63, 0.0), 1.345, Vector3(e, 0.6, 0))
		strip.call("ra.slate", func(w: float, _t: float) -> float: return maxf(w - 0.63, 0.0), 1.345, func(_w: float, _t: float) -> float: return 0.0, 1.375, Vector3.UP)
	# what is solid of it
	for j in 10:
		var t0 := -1.0 + 0.2 * j
		var w := maxf(beam(t0), beam(t0 + 0.2))
		k.sol_box(SETC.x - w, 0.0, SETC.z + t0 * SETL, SETC.x + w, 1.36, SETC.z + (t0 + 0.2) * SETL)
	# the stocks it stands on
	for zz: float in [-3.1, -1.1, 1.1, 3.1]:
		var w := beam(zz / SETL)
		k.bx("ra.hull2", SETC.x - w * 0.72, 0.0, SETC.z + zz - 0.10, SETC.x + w * 0.72, 0.14, SETC.z + zz + 0.10, 0.015, "b")
		for e: float in [-1.0, 1.0]:
			var q := PackedVector2Array([V(w * 0.20, 0.14), V(w * 0.70, 0.14), V(w * 0.70, 0.52), V(w * 0.52, 0.42), V(w * 0.34, 0.25)])
			if e < 0.0:
				for i in q.size():
					q[i].x = -q[i].x
				q.reverse()
			k.push(k.at(SETC + Vector3(0, 0, zz)))
			P.slab(k, "ra.hull2", q, -0.07, 0.07)
			k.pop()
	for e: float in [-1.0, 1.0]:      # and a knee under the stern
		k.push(k.at(SETC + Vector3(e * 0.30, 0, SETL - 0.20)))
		P.slab(k, "ra.hull2", PackedVector2Array([V(-0.09, 0.0), V(0.09, 0.0), V(0.12 + 0.10 * (e + 1.0), 0.74), V(-0.12 - 0.10 * (1.0 - e), 0.74)]), -0.12, 0.05)
		k.pop()
	k.bx("ra.hull2", SETC.x - 0.44, 0.0, SETC.z + SETL - 0.36, SETC.x + 0.44, 0.13, SETC.z + SETL - 0.10, 0.015, "b")
	k.sol_box(SETC.x - 0.66, 0.0, SETC.z + SETL - 0.36, SETC.x + 0.66, 1.58, SETC.z + SETL + 0.06)
	# hoops, as over a cart: seven, with the wires' china on them
	for j in 7:
		var zz := -3.6 + 1.2 * j
		var w := maxf(beam(zz / SETL) - 0.50, 0.10)
		var arch := PackedVector3Array()
		for i in 21:
			var a := PI * i / 20.0
			arch.append(SETC + Vector3(-cos(a) * w, 1.33 + pow(sin(a), 0.7) * (0.86 - 0.05 * absf(j - 3.0)), zz))
		k.tube("ra.copper", arch, 0.014, 8)
		for e: float in [-1.0, 1.0]:
			k.lathe_at("ra.brass", V(SETC.x + e * w, SETC.z + zz), PackedVector2Array([V(0.030, 1.325), V(0.030, 1.36), V(0.018, 1.37)]), 12)
	_masts(k, z)
	_boards(k)


## one valve, on its china (part): 0.26 high, or as large as it is put
static func _valve(k: Kit, blue := false) -> String:
	var nm := "ra_valve" + ("b" if blue else "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	p.lathe("ra.valveb" if blue else "ra.valve", PackedVector2Array([V(0.030, 0.0), V(0.036, 0.022), V(0.054, 0.052), V(0.060, 0.095), V(0.058, 0.150), V(0.046, 0.195), V(0.030, 0.224), V(0.014, 0.242), V(0.010, 0.254), V(0.0, 0.258)]), 22)
	p.lathe("ra.black", PackedVector2Array([V(0.040, -0.040), V(0.040, -0.006), V(0.034, -0.004), V(0.031, 0.004), V(0.0, 0.004)]), 18)
	p.lathe("ra.china", PackedVector2Array([V(0.050, -0.070), V(0.058, -0.066), V(0.058, -0.044), V(0.040, -0.040)]), 18)
	for j in 4:
		var a := TAU * j / 4.0 + 0.4
		p.ball("ra.brass", Vector3(cos(a) * 0.049, -0.042, sin(a) * 0.049), 0.006, 6)
	return nm


static func _masts(k: Kit, z: Variant) -> void:
	var by := 1.372
	# along the spine, tall and short by turns
	for q: Array in [[-3.30, 0.0, 1.55, true], [-2.72, 0.12, 1.30, false], [-2.10, -0.08, 2.05, false], [-1.45, 0.10, 1.45, false], [-0.80, -0.10, 1.75, false], [0.0, 0.0, 2.45, false], [0.72, 0.13, 1.40, false], [1.36, -0.10, 1.95, false], [2.02, 0.10, 1.35, false], [2.62, 0.0, 1.70, false], [-3.70, 0.0, 1.05, true]]:
		var s: float = q[2]
		k.put(_valve(k, q[3]), Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0).scaled(Vector3.ONE * s), SETC + Vector3(q[1], by + 0.068 * s, q[0])))
	# between them: coils, plates, and small ones by the dozen
	for q: Array in [[-1.78, 0.20, 0.070, 11], [-1.10, -0.26, 0.055, 9], [0.38, -0.24, 0.085, 13], [1.02, 0.26, 0.060, 10], [2.32, -0.18, 0.055, 9]]:
		var c := SETC + Vector3(q[1], by, q[0])
		var r: float = q[2]
		k.lathe_at("ra.china", V(c.x, c.z), PackedVector2Array([V(0.0, by), V(r * 0.90, by), V(r * 0.90, by + 0.30), V(0.0, by + 0.305)]), 18)
		var hel := PackedVector3Array()
		var turns: int = q[3]
		for j in turns * 10 + 1:
			var a := TAU * j / 10.0
			hel.append(c + Vector3(cos(a) * r, 0.03 + 0.24 * j / (turns * 10.0), sin(a) * r))
		k.tube("ra.copper", hel, 0.0085, 6)
	for q: Array in [[-2.42, -0.20], [-0.42, 0.24], [1.70, 0.24]]:
		for j in 9:
			k.bx("ra.brass", SETC.x + float(q[1]) - 0.09, by + 0.03, SETC.z + float(q[0]) - 0.10 + 0.024 * j, SETC.x + float(q[1]) + 0.09, by + 0.18, SETC.z + float(q[0]) - 0.097 + 0.024 * j)
		k.bx("ra.china", SETC.x + float(q[1]) - 0.11, by, SETC.z + float(q[0]) - 0.12, SETC.x + float(q[1]) + 0.11, by + 0.03, SETC.z + float(q[0]) + 0.12, 0.005, "b")
	for e: float in [-1.0, 1.0]:
		for j in 13:
			var dz := -2.9 + 0.48 * j
			var w := beam(dz / SETL) - 0.72
			if w < 0.16 or j == 4 or j == 9:
				continue
			k.put(_valve(k), Transform3D(Basis(Vector3.UP, j * 1.7).scaled(Vector3.ONE * (0.55 + 0.10 * rnd(j, e))), SETC + Vector3(e * w, by - 0.005 + 0.04, dz)))
	# the wires, from the hoops up to the china on the ribs
	for j in 7:
		var x := lerpf(RX0 + 0.09, RX1 - 0.09, j / 6.0)
		for e: float in [-1.0, 1.0]:
			for i in 5:
				if (i + j) % 2 == 1 and i > 0:
					continue
				var u := e * (5.9 - 1.3 * i)
				var b := Vector3(x, ray(RZM + u) - 0.29, RZM + u)
				var hoop := clampi(3 + roundi(u / 1.9), 0, 6)
				var a := SETC + Vector3(0.0, 2.17, -3.6 + 1.2 * hoop)
				if a.distance_to(b) > 7.6:
					continue
				var mid := a.lerp(b, 0.5) + Vector3(0, -0.10 - 0.02 * a.distance_to(b), 0)
				k.tube("ra.copper", PackedVector3Array([a, a.lerp(mid, 0.5) + Vector3(0, -0.02, 0), mid, mid.lerp(b, 0.5) + Vector3(0, -0.02, 0), b]), 0.0032, 4)
	# the voice: one at the stern that breathes when somebody speaks
	var v := Kit.new()
	v.put(_valve(v), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.9), Vector3.ZERO))
	z.mover("Voice", v, k.at(SETC + Vector3(0.0, by + 0.07 * 1.9, 3.35)))


static func _boards(k: Kit) -> void:
	# round faces with a needle; knobs; keys to flick; small lamps. No two places have the same, and it has all been mended with what there was
	var p := k.part("ra_face", 14.0)
	p.lathe_z("ra.brass", Vector3(0, 0, 0), 0.058, 0.020, 26)
	p.lathe_z("ra.gauge", Vector3(0, 0, 0.018), 0.050, 0.0035, 26)
	for j in 9:
		var a := lerpf(-1.05, 1.05, j / 8.0)
		var d := Vector3(sin(a), cos(a), 0)
		p.face("ra.black", PackedVector3Array([d * 0.040 + Vector3(-d.y, d.x, 0) * 0.0011 + Vector3(0, -0.012, 0.0222), d * 0.040 - Vector3(-d.y, d.x, 0) * 0.0011 + Vector3(0, -0.012, 0.0222), d * 0.049 - Vector3(-d.y, d.x, 0) * 0.0011 + Vector3(0, -0.012, 0.0222), d * 0.049 + Vector3(-d.y, d.x, 0) * 0.0011 + Vector3(0, -0.012, 0.0222)]), Vector3.BACK)
	p = k.part("ra_needle", 12.0)
	p.face("ra.black", pts([[-0.0012, -0.018, 0.0236], [0.0012, -0.018, 0.0236], [0.0006, 0.028, 0.0236], [-0.0006, 0.028, 0.0236]]), Vector3.BACK)
	p.lathe_z("ra.brass", Vector3(0, -0.012, 0.022), 0.005, 0.004, 8)
	p = k.part("ra_knob", 14.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("ra.black", PackedVector2Array([V(0.030, 0.0), V(0.030, 0.006), V(0.020, 0.008), V(0.019, 0.026), V(0.016, 0.029), V(0.0, 0.029)]), 16)
	p.pop()
	p.bx("ra.ivory", -0.0012, 0.004, 0.029, 0.0012, 0.018, 0.0300)
	p = k.part("ra_flick", 10.0)
	p.lathe_z("ra.brass", Vector3.ZERO, 0.0075, 0.006, 8)
	p.tube("ra.brass", pts([[0, 0, 0.004], [0, 0.012, 0.022]]), PackedFloat32Array([0.0028, 0.0040]), 6, true)
	p = k.part("ra_pilot", 20.0)
	p.lathe_z("ra.brass", Vector3.ZERO, 0.0105, 0.006, 10)
	p.ball("ra.pilot", Vector3(0, 0, 0.006), 0.0075, 8, 1.0)
	p = k.part("ra_pilot0", 20.0)
	p.lathe_z("ra.brass", Vector3.ZERO, 0.0105, 0.006, 10)
	p.ball("ra.cold", Vector3(0, 0, 0.006), 0.0075, 8, 1.0)
	for e: float in [-1.0, 1.0]:
		for i in 4:
			var seat := i + (4 if e > 0.0 else 0)
			var c: float = POST[i]
			# this place's own piece of board
			var key: String = ["ra.hull", "ra.slate", "ra.brass", "ra.ivory", "ra.hull2", "ra.black", "ra.copper", "ra.slate"][seat]
			for g in 6:
				var a := board(e, c - 0.62 + 0.2067 * g, 0.03)
				var b := board(e, c - 0.62 + 0.2067 * (g + 1), 0.03)
				var a1 := board(e, c - 0.62 + 0.2067 * g, 0.95)
				var b1 := board(e, c - 0.62 + 0.2067 * (g + 1), 0.95)
				var off := a.basis.z * 0.006
				M.q4(k, key, [a.origin + off, b.origin + off, b1.origin + off, a1.origin + off], [a.basis.z, b.basis.z, b.basis.z, a.basis.z], [V(0.2067 * g, 0), V(0.2067 * (g + 1), 0), V(0.2067 * (g + 1), -0.55), V(0.2067 * g, -0.55)])
			for g in 2:      # (screwed down at its corners)
				for h in 2:
					var t := board(e, c - 0.60 + 1.20 * g, 0.07 + 0.84 * h)
					k.lathe_at("ra.brass", V(t.origin.x, t.origin.z), PackedVector2Array([V(0.0, t.origin.y + 0.010), V(0.006, t.origin.y + 0.009), V(0.007, t.origin.y)]), 8)
			var put := func(nm: String, dz: float, u: float, turn := 0.0, s := 1.0) -> void:
				var t := board(e, c + dz, u)
				k.put(nm, Transform3D(t.basis * Basis(Vector3.BACK, turn) * Basis.from_scale(Vector3.ONE * s), t.origin + t.basis.z * 0.006))
			var faces: Array = [[[-0.40, 0.70, 1.25], [-0.20, 0.70, 1.25], [0.0, 0.70, 1.25]], [[-0.10, 0.62, 2.0], [0.28, 0.72, 1.0], [0.44, 0.72, 1.0]], [[-0.45, 0.74, 0.95], [-0.32, 0.74, 0.95], [-0.19, 0.74, 0.95], [-0.06, 0.74, 0.95], [0.07, 0.74, 0.95]], [[0.30, 0.62, 1.8], [-0.36, 0.72, 1.1]],
				[[-0.42, 0.70, 1.1], [0.42, 0.70, 1.1]], [[0.0, 0.62, 2.2]], [[-0.30, 0.68, 1.4], [0.02, 0.68, 1.4], [0.34, 0.68, 1.4]], [[-0.44, 0.76, 0.85], [-0.44, 0.45, 0.85], [-0.28, 0.76, 0.85], [-0.28, 0.45, 0.85]]][seat]
			for f: Array in faces:
				put.call("ra_face", f[0], f[1], 0.0, f[2])
				put.call("ra_needle", f[0], f[1], -1.0 + 1.9 * rnd(seat, float(f[0]) * 7.0), f[2])
			for g in 3 + seat % 3:
				put.call("ra_knob", -0.36 + 0.19 * g + 0.02 * seat, 0.24, rnd(g, seat) * 5.0, 1.0 + 0.5 * float((g + seat) % 3 == 0))
			for g in 6 + (seat * 5) % 7:
				put.call("ra_flick", 0.12 + 0.042 * g if seat % 2 == 0 else 0.50 - 0.045 * g, 0.44 if seat != 7 else 0.60, PI if (g * 3 + seat) % 4 == 0 else 0.0)
			for g in 5 + seat % 4:
				put.call("ra_pilot" if (g * 7 + seat * 3) % 5 != 0 else "ra_pilot0", -0.52 + 0.036 * g if seat % 3 != 1 else 0.20 + 0.05 * g, 0.92 if seat % 3 != 1 else 0.30)
	# where a piece was missing and nobody had another: leather, a coin, the lid of a tin
	for q: Array in [[-1.0, 1.84, 0.5, "m.trenc", 0.06, 0.16], [1.0, -1.84, 0.45, "m.brass2", 0.05, 0.10], [1.0, 0.0, 0.5, "ra.copper", 0.045, 0.18], [-1.0, -1.84, 0.55, "m.verd", 0.05, 0.14], [-1.0, 0.0, 0.5, "ra.hull2", 0.05, 0.2]]:
		var t := board(q[0], q[1], q[2])
		k.push(t)
		k.bx(q[3], -float(q[4]), -float(q[5]), 0.0, q[4], q[5], 0.007, 0.002, "n")
		for g in 4:
			k.ball("ra.brass", Vector3(float(q[4]) * 0.8 * (-1.0 if g % 2 == 0 else 1.0), float(q[5]) * 0.88 * (-1.0 if g < 2 else 1.0), 0.007), 0.005, 6)
		k.pop()




## [hours ahead of this house, x on the east wall (z), y, radius, on a hook that is another wood]. Hung as the places lie, more or less, and not as the wall would have it
const CLOCKS := [[0.0, 4.0, 3.42, 0.24], [0.07, 5.62, 2.86, 0.15], [0.09, 6.12, 2.42, 0.13], [-0.55, 2.42, 2.62, 0.17], [-0.55, 1.72, 2.12, 0.13], [-1.02, 0.55, 2.42, 0.20], [-1.56, -0.62, 1.86, 0.14], [-1.60, -1.42, 1.56, 0.12], [-0.98, 0.98, 1.86, 0.13],
	[-0.92, 1.22, 1.38, 0.12], [-0.60, 2.02, 1.62, 0.11], [-1.20, -0.10, 1.38, 0.15], [-1.52, -1.02, 2.12, 0.11], [0.75, 6.95, 2.10, 0.16], [0.42, 6.42, 1.72, 0.12], [-0.42, 2.62, 3.12, 0.12], [0.62, 7.62, 1.66, 0.13], [-1.48, 0.08, 1.92, 0.11], [-99.0, 7.12, 1.34, 0.14]]


static func _seat_at(i: int) -> Array:      # [x, z, which way whoever sits there looks]
	var e := -1.0 if i < 4 else 1.0
	var dz: float = POST[i % 4]
	return [SETC.x + e * (beam(dz / SETL) + 0.36), SETC.z + dz, 90.0 if e < 0.0 else 270.0]


## one of the eight (part): it turns, and it has been sat in by three watches a day
static func _chair(k: Kit) -> String:
	if k.has_part("ra_chair"):
		return "ra_chair"
	var p := k.part("ra_chair", 40.0)
	p.lathe("ra.iron", PackedVector2Array([V(0.0, 0.0), V(0.032, 0.10), V(0.028, 0.22), V(0.045, 0.24), V(0.045, 0.30), V(0.022, 0.32), V(0.022, 0.42), V(0.10, 0.435), V(0.0, 0.44)]), 14)
	for j in 4:
		var a := TAU * j / 4.0 + PI * 0.25
		p.tube("ra.iron", pts([[0, 0.12, 0], [cos(a) * 0.14, 0.075, sin(a) * 0.14], [cos(a) * 0.25, 0.018, sin(a) * 0.25]]), PackedFloat32Array([0.018, 0.015, 0.013]), 7, true)
	p.lathe("ra.hull", PackedVector2Array([V(0.0, 0.436), V(0.185, 0.440), V(0.200, 0.452), V(0.196, 0.468)]), 24)
	p.lathe("ra.seat", PackedVector2Array([V(0.196, 0.464), V(0.190, 0.484), V(0.15, 0.492), V(0.07, 0.478), V(0.0, 0.474)]), 24)
	var arc := PackedVector3Array()
	for j in 13:
		var a := lerpf(-1.25, 1.25, j / 12.0)
		arc.append(Vector3(sin(a) * 0.225, 0.80 + 0.03 * cos(a), -cos(a) * 0.225))
	p.tube("ra.hull", arc, 0.020, 8, true)
	for a: float in [-1.05, -0.35, 0.35, 1.05]:
		p.tube("ra.hull", pts([[sin(a) * 0.17, 0.455, -cos(a) * 0.17], [sin(a) * 0.225, 0.81, -cos(a) * 0.225]]), 0.0085, 6)
	return "ra_chair"


static func _dress_radio(k: Kit, m: RefCounted, z: Variant) -> void:
	# eight chairs that turn, worn by three watches; the fourth has been left as it was
	var p: Kit
	_chair(k)
	for i in 8:
		var q := _seat_at(i)
		if i != 3:
			k.put("ra_chair", k.at(Vector3(q[0], 0, q[1]), P.face(q[2]) + 0.10 * sin(i * 3.0)))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.21, 0.80)
	# on the desk before each: a key on its slate, a pad, a lamp with a shade; and the phones on their hook
	p = k.part("ra_key", 14.0)
	p.bx("ra.slate", -0.045, 0.0, -0.075, 0.045, 0.014, 0.075, 0.003, "b")
	p.bx("ra.brass", -0.006, 0.020, -0.055, 0.006, 0.027, 0.050, 0.002)
	p.bx("ra.brass", -0.022, 0.014, -0.018, 0.022, 0.032, -0.006, 0.002)
	p.lathe("ra.brass", PackedVector2Array([V(0.0, 0.014), V(0.007, 0.014), V(0.007, 0.022), V(0.0, 0.022)]), 8)
	p.push(p.at(Vector3(0, 0.027, 0.052)))
	p.lathe("ra.black", PackedVector2Array([V(0.0, 0.0), V(0.008, 0.0), V(0.018, 0.010), V(0.017, 0.017), V(0.0, 0.019)]), 14)
	p.pop()
	p = k.part("ra_phones", 20.0)
	_phones(p)
	p = k.part("ra_lamp", 40.0)
	p.lathe("ra.brass", PackedVector2Array([V(0.0, 0.0), V(0.050, 0.0), V(0.050, 0.008), V(0.012, 0.020), V(0.006, 0.03)]), 18)
	p.tube("ra.brass", Kit.bend(pts([[0, 0.02, 0], [0, 0.34, 0], [0, 0.44, 0.12], [0, 0.415, 0.20]]), 0.07, 5), 0.0055, 7)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.30), Vector3(0, 0.415, 0.205)))
	p.lathe("ra.shade", PackedVector2Array([V(0.088, -0.045), V(0.085, -0.045), V(0.022, 0.030), V(0.014, 0.035)]), 22)
	p.lathe("g.oil", PackedVector2Array([V(0.083, -0.042), V(0.020, 0.022), V(0.0, 0.024)]), 22, 0.0, TAU, true)
	p.pop()
	for i in 8:
		var e := -1.0 if i < 4 else 1.0
		var c: float = POST[i % 4]
		var w := beam(c / SETL)
		var d := SETC + Vector3(e * (w - 0.16), 0.766, c)
		var to := func(x: float, zz: float) -> Vector3: return d + Vector3(zz * e, 0.0, x * -e)
		k.put("ra_key", k.at(to.call(0.18, 0.03), PI * 0.5 * e + 0.06 * sin(i * 2.0)))
		if i % 3 != 2:
			k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, PI * 0.5 * e + 0.08 * cos(i * 4.0)).scaled(Vector3.ONE * 0.62), to.call(-0.12, 0.02)))
		else:
			k.push(k.at(to.call(-0.10, 0.02), PI * 0.5 * e + 0.1))
			for g in 4:
				k.bx("si.card", -0.095 + 0.004 * g, 0.0025 * g, -0.075, 0.095 + 0.003 * g, 0.0022 + 0.0025 * g, 0.070)
			k.tube("ra.hull2", pts([[-0.06, 0.013, 0.03], [0.05, 0.013, 0.05]]), 0.0035, 6, true)
			k.pop()
		var lp: Vector3 = to.call(-0.40, -0.06)
		var aim: Vector3 = to.call(0.02, 0.06)
		var way := ((aim - lp) * Vector3(1, 0, 1)).normalized()
		k.put("ra_lamp", k.at(lp, atan2(way.x, way.z)))
		var head := lp + Vector3(0, 0.365, 0) + way * 0.225
		z.spot(head, aim + (aim - head) * Vector3(0.1, 0, 0.1), Color(1.0, 0.78, 0.50), 0.75, 1.7, 58.0, {"att": 1.0, "edge": 0.7, "gi": 0.0, "fog": 0.0})
		z.omni(head + Vector3(0, -0.05, 0) + way * 0.03, Color(1.0, 0.78, 0.50), 0.30, 1.5, {"att": 1.1, "gi": 0.0, "fog": 0.0, "spec": 0.4})      # (and what the shade lets go toward the board)
		if i != 3:
			if i % 2 == 0:
				k.put("ra_phones", Transform3D(Basis(Vector3.UP, 0.4 * i) * Basis(Vector3.RIGHT, -PI * 0.5), to.call(0.40, 0.0) + Vector3(0, 0.030, 0)))
			else:
				var t := board(e, c + 0.72, 0.62)
				k.put("ra_phones", Transform3D(Basis(Vector3.UP, PI * 0.5 * e), t.origin + Vector3(e * 0.05, -0.02, 0)))
		if i in [1, 4, 6]:
			k.push(k.at(to.call(0.33, 0.08)))
			_cup(k)
			k.pop()
	# chair four, the phones beside it, his cup, and porridge
	var f := _seat_at(3)
	var ch := Kit.new()
	ch.put(_chair(ch), Transform3D.IDENTITY)
	var four: Node3D = z.mover("ChairFour", ch, k.at(Vector3(float(f[0]) - 0.10, 0, float(f[1]) + 0.05), 0.4))
	var d4 := SETC + Vector3(-(beam(POST[3] / SETL) - 0.16), 0.766, POST[3])
	var ph := Kit.new()
	_phones(ph)
	var phones: Node3D = z.mover("PhonesFour", ph, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), d4 + Vector3(0.02, 0.030, -0.36)))
	k.push(k.at(d4 + Vector3(0.0, 0, 0.36)))
	k.put("si_bowl", Transform3D.IDENTITY)
	k.lathe("si.spoon", PackedVector2Array([V(0.066, 0.044), V(0.0, 0.047)]), 16)
	k.put("si_spoon", Transform3D(Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, 0.55), Vector3(0.03, 0.055, -0.02)))
	k.pop()
	k.push(k.at(d4 + Vector3(-0.06, 0, 0.20)))
	_cup(k)
	k.pop()
	var st := {"t": 99.0}
	z.snare(Vector3(-0.8, 0.5, 9.6), Vector3(3.2, 1.6, 2.2), func() -> void: st["t"] = 0.0, {"again": true})
	z.tick(func(dt: float) -> void:
		if float(st["t"]) > 14.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		four.rotation.y = 0.4 + 1.5 * exp(-t * 0.42) * cos(t * 0.95)
		phones.rotation.y = 0.35 * exp(-t * 0.7) * sin(t * 6.0))
	_clocks(k, m, z)
	_dial(k, z)
	_corners(k, z)
	_credit(k, z)
	_felts(k)
	_leads(k)


## (which way round: they lie on their back; the band goes over y)
static func _phones(p: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, -e * PI * 0.5), Vector3(e * 0.072, 0.0, 0)))
		p.lathe("ra.black", PackedVector2Array([V(0.0, -0.016), V(0.014, -0.020), V(0.034, -0.014), V(0.036, 0.0), V(0.033, 0.012), V(0.020, 0.022), V(0.0, 0.022)]), 18)
		p.pop()
	var arc := PackedVector3Array()
	for j in 13:
		var a := PI * j / 12.0
		arc.append(Vector3(-cos(a) * 0.080, 0.012 + sin(a) * 0.105, 0))
	p.tube("ra.brass", arc, 0.0040, 6)
	p.tube("ra.black", pts([[0.075, -0.030, 0.0], [0.09, -0.09, 0.03], [0.05, -0.15, 0.02], [0.08, -0.22, 0.0]]), 0.0032, 5)


static func _cup(k: Kit) -> void:
	k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.0), V(0.030, 0.012), V(0.036, 0.045), V(0.037, 0.062), V(0.034, 0.062), V(0.032, 0.046), V(0.0, 0.044)]), 16)


static func _clocks(k: Kit, m: RefCounted, z: Variant) -> void:
	var off := PackedFloat32Array()
	var base := k.pid
	for q: Array in CLOCKS:
		off.append(q[0])
		var r: float = q[3]
		var c := Vector3(RX1, q[2], q[1])
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), c))
		k.lathe_z("ra.hull" if r < 0.14 else "ra.brass", Vector3(0, 0, 0.0), r * 1.13, 0.045, 28)
		k.lathe_z("ra.black", Vector3(0, 0, 0.045), r * 1.02, 0.004, 28)
		var ring: Array = []
		for w: Array in [[1.13, 0.045], [1.08, 0.062], [1.00, 0.052]]:
			var row := PackedVector3Array()
			for j in 33:
				var a := TAU * j / 32.0
				row.append(Vector3(sin(a) * r * float(w[0]), cos(a) * r * float(w[0]), w[1]))
			ring.append(row)
		k.sheet("ra.hull" if r < 0.14 else "ra.brass", ring, true, 1.0, true)
		k.panel("ra.clock", Vector3(-r, -r, 0.0505), Vector3(r, -r, 0.0505), Vector3(r, r, 0.0505), Vector3(-r, r, 0.0505), Vector3.BACK)
		k.pop()
	off.resize(32)
	var mat: ShaderMaterial = m.call("mat", "ra.clock")
	if mat != null:
		mat.set_shader_parameter("off", off)
		mat.set_shader_parameter("base", float(base))
		mat.set_shader_parameter("hour", 21.4)
		var t := {"n": 0.0}
		z.tick(func(dt: float) -> void:
			t["n"] = float(t["n"]) - dt
			if float(t["n"]) < 0.0:
				t["n"] = 0.5
				mat.set_shader_parameter("hour", float((z.host as Node).get("sim_hour"))))
	for zz: float in [1.6, 6.5]:
		z.lit(z.spot(Vector3(RX1 - 1.35, 3.05, zz), Vector3(RX1, 1.95, zz + (-0.9 if zz < 4.0 else 0.4)), Color(1.0, 0.78, 0.50), 1.6, 3.6, 52.0, {"att": 1.1, "edge": 0.9, "gi": 0.6, "fog": 0.2}), "night", 0.7)
		k.push(k.at(Vector3(RX1 - 1.35, 3.09, zz)))
		k.tube("ra.brass", pts([[0, 0.02, 0], [0, ray(zz) - 3.11, 0]]), 0.004, 5)
		k.lathe("ra.shade", PackedVector2Array([V(0.108, -0.05), V(0.105, -0.05), V(0.030, 0.034), V(0.018, 0.04)]), 22)
		k.lathe("g.oil", PackedVector2Array([V(0.102, -0.046), V(0.028, 0.024), V(0.0, 0.026)]), 22, 0.0, TAU, true)
		k.pop()


const STATIONS := [
	["All houses", "A hand, very quick. It has called nineteen houses, and waits for as long as it takes each of them to press a key once.\n\nThen it says: *Eighteen.*"],
	["A hum", "Very low. After a while somebody clears their throat. *Dust until Tarsḍē. Keep the animals in.*\n\nThen it is the hum again. It has not stopped, says the clerk, and writes that down."],
	["A rope over a wheel", "*Barley forty-one. Yesterday thirty-nine.* Then a bump, and he has gone. He is sending from the cable car, and it has arrived."],
	["A saw", "It stops. *Nobody yet*, somebody says, some way off from the key.\n\nThe saw goes on."],
	["Wind", "And a spoon, going round in a cup. It goes round eleven times."],
	["Eight cracks in a rock", "One note, and one hears it with one's teeth.\n\nThe clerk had held up a hand, to say: not so quickly."],
	["A street", "Two people are shouting about a cart. A third has opened a window to shout about the two.\n\nOver it, quite calm: *Tin. Up again.*"],
	["A cock", "It is crowing. Behind it there is surf. Here it is not morning, and there it is not morning either."],
	["Numbers", "*Seven. Seven. Two.* It is a very tired voice. It draws breath, as one does at the foot of a stair.\n\n*Nine.*"],
	["Nobody", "Somebody has switched on, and gone away. There is only the tone, quite steady.\n\nIn the log it is there for the first time forty years ago, with a small question mark. The mark has not been written again since."],
	["A breath", "Somebody draws a breath, as one does before one begins to speak.\n\nThat is all. It is not her day."],
	["Nothing", "One hears one's own blood, and the valves, and somebody else's chair.\n\nNobody has told the clerk to sit up. The clerk is sitting up."],
]


## at the stern, toward whoever comes in: a fan of lit glass with a needle, and a wheel to turn it by
static func _dial(k: Kit, z: Variant) -> void:
	var c := SETC + Vector3(0, 0.93, SETL + 0.02)
	k.push(k.at(c))
	# the transom it is let into
	var tr := PackedVector2Array([V(-0.60, -0.20), V(0.60, -0.20)])
	for j in 17:
		var a := PI * j / 16.0
		tr.append(V(cos(a) * 0.66, 0.02 + pow(sin(a), 0.8) * 0.62))
	P.slab(k, "ra.hull", tr, -0.34, 0.0)
	var fan := func(r0: float, r1: float, a0: float, a1: float, key: String, d: float) -> void:
		var n := maxi(1, ceili((a1 - a0) / 0.16))
		for j in n:
			var a := lerpf(a0, a1, float(j) / n)
			var b := lerpf(a0, a1, float(j + 1) / n)
			k.face(key, PackedVector3Array([Vector3(sin(a) * r0, cos(a) * r0, d), Vector3(sin(b) * r0, cos(b) * r0, d), Vector3(sin(b) * r1, cos(b) * r1, d), Vector3(sin(a) * r1, cos(a) * r1, d)]), Vector3.BACK)
	fan.call(0.22, 0.52, -1.22, 1.22, "ra.dial", 0.008)
	var rim := PackedVector3Array()
	for j in 25:
		var a := lerpf(-1.24, 1.24, j / 24.0)
		rim.append(Vector3(sin(a) * 0.53, cos(a) * 0.53, 0.010))
	for j in 13:
		var a := lerpf(1.24, -1.24, j / 12.0)
		rim.append(Vector3(sin(a) * 0.21, cos(a) * 0.21, 0.010))
	rim.append(rim[0])
	k.tube("ra.brass", rim, 0.012, 7)
	for j in 12:
		var a := lerpf(-1.10, 1.10, j / 11.0)
		fan.call(0.40, 0.505, a - 0.008, a + 0.008, "ra.black", 0.0095)
		k.lathe_z("ra.black", Vector3(sin(a) * 0.37, cos(a) * 0.37, 0.0088), 0.011 if j != 11 else 0.004, 0.001, 12)
	for j in 56:
		var a := lerpf(-1.10, 1.10, j / 55.0)
		fan.call(0.47, 0.50, a - 0.0025, a + 0.0025, "ra.black", 0.0092)
	k.pop()
	z.omni(c + Vector3(0.0, 0.40, 0.42), Color(1.0, 0.66, 0.34), 1.1, 2.6, {"att": 1.2, "gi": 0.8, "fog": 0.3})
	var nd := Kit.new()
	nd.face("ra.black", pts([[-0.006, 0.0, 0.0], [0.006, 0.0, 0.0], [0.0022, 0.49, 0.0], [-0.0022, 0.49, 0.0]]), Vector3.BACK)
	nd.lathe_z("ra.brass", Vector3(0, 0, -0.004), 0.050, 0.020, 20)
	var needle: Node3D = z.mover("Needle", nd, k.at(c + Vector3(0, 0, 0.022)))
	var wh := Kit.new()
	P.wheel(wh, 0.17, {"key": "ra.brass", "d": 0.030, "glass": false, "lobes": false})
	var wheel: Node3D = z.mover("DialWheel", wh, k.at(c + Vector3(0, -0.08, 0.075)))
	k.tube("ra.brass", pts([[c.x, c.y - 0.08, c.z - 0.02], [c.x, c.y - 0.08, c.z + 0.10]]), 0.014, 8, true)
	var host: Node = z.host
	var voice: Node = z.get_node_or_null("Voice")
	var lamp: Light3D = z.omni(SETC + Vector3(0.0, 1.95, 3.45), Color(1.0, 0.50, 0.18), 1.2, 3.4, {"att": 1.2, "gi": 0.6, "fog": 0.5})
	var st := {"i": 11, "a": 1.10, "talk": 0.0}
	needle.rotation.z = -1.10
	z.use(c + Vector3(0, 0.05, 0.35), "Turn the dial", func(_c: Dictionary) -> bool:
		st["i"] = (int(st["i"]) + 1) % 12
		var q: Array = STATIONS[st["i"]]
		var text: String = q[1]
		var h := fposmod(float(host.get("sim_hour")), 24.0)
		host.call("sound", "clack", z.transform * c, 0.35)
		st["talk"] = 5.5 if int(st["i"]) < 9 else (0.0 if int(st["i"]) != 10 else 1.4)
		if int(st["i"]) == 11 and h > 1.95 and h < 2.35:
			host.call("deed", "nothing", "The hour for Voth", "Nothing.\n\nNothing.\n\nThen the nothing stops, for as long as it takes to look at the others; and all eight of them are looking at one.")
			st["talk"] = 1.0
		else:
			host.call("toast", q[0], text, 9.0)
		return true, {"id": "dial", "name": "The dial", "sub": "Twelve places on it have been rubbed by a thumb", "reach": 2.2, "toward": c + Vector3(0, 0.2, 0), "box": [c.x - 0.56, c.y - 0.26, c.z, c.x + 0.56, c.y + 0.56, c.z + 0.12]})
	z.tick(func(dt: float) -> void:
		var want := lerpf(-1.10, 1.10, int(st["i"]) / 11.0)
		var a: float = st["a"]
		if absf(a - want) > 1e-4:
			a = move_toward(a, want, dt * (0.5 if absf(want - a) < 0.6 else 2.4))
			st["a"] = a
			needle.rotation.z = -a
			wheel.rotation.z = -a * 5.0
		st["talk"] = maxf(0.0, float(st["talk"]) - dt)
		var t := Time.get_ticks_msec() * 0.001
		var on := 0.35 + (0.9 * absf(sin(t * 5.1) * sin(t * 3.3 + 0.7) * sin(t * 11.0 + 0.3)) + 0.5 if float(st["talk"]) > 0.0 else 0.06 * sin(t * 1.3))
		lamp.light_energy = 1.7 * on
		if voice != null:
			for g: Node in voice.get_children():
				if g is GeometryInstance3D:
					(g as GeometryInstance3D).set_instance_shader_parameter("dim", 0.25 + 1.3 * on))


static func _corners(k: Kit, z: Variant) -> void:
	# the set for Voth stands by itself: five little lamps along its front, and the second from the left is cracked
	var o := Vector3(6.4, 0, RZ1 - 0.62)
	k.put(P.table(k, 1.5, 0.74, {"key": "ra.hull2"}), k.at(o, PI))
	k.sol_box(o.x - 0.75, 0.0, o.z - 0.37, o.x + 0.75, 0.76, o.z + 0.37)
	k.push(k.at(o + Vector3(0.18, 0.76, 0.12), PI))
	k.bx("ra.hull", -0.38, 0.0, -0.20, 0.38, 0.36, 0.16, 0.014, "b")
	k.bx("ra.black", -0.35, 0.03, 0.156, 0.35, 0.33, 0.166, 0.004, "n")
	for j in 5:
		var x := -0.24 + 0.12 * j
		k.push(k.at(Vector3(x, 0.075, 0.166)))
		k.lathe_z("ra.brass", Vector3.ZERO, 0.020, 0.008, 14)
		k.ball("ra.pilot" if j != 1 else "ra.cold", Vector3(0, 0, 0.008), 0.015, 10)
		if j == 1:
			k.tube("ra.black", pts([[-0.008, 0.010, 0.019], [0.001, 0.002, 0.024], [0.004, -0.006, 0.0235], [0.010, -0.011, 0.019]]), 0.0008, 4)
		k.pop()
	k.put("ra_face", Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(-0.17, 0.225, 0.164)))
	k.put("ra_needle", Transform3D(Basis(Vector3.BACK, 1.0).scaled(Vector3.ONE * 1.5), Vector3(-0.17, 0.225, 0.164)))
	k.put("ra_knob", k.at(Vector3(0.06, 0.225, 0.166)))
	k.put("ra_knob", Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3(0.20, 0.215, 0.166)))
	for e: float in [-1.0, 1.0]:
		k.put(_valve(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.8), Vector3(0.12 * e, 0.41, -0.05)))
	k.put("ra_phones", Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.56, 0.030, 0.10)))
	k.pop()
	k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, PI + 0.1).scaled(Vector3.ONE * 0.8), o + Vector3(-0.48, 0.765, -0.10)))
	k.put(P.desk_lamp(k), k.at(o + Vector3(-0.62, 0.76, 0.20), 2.4))
	z.spot(o + Vector3(-0.54, 1.14, 0.12), o + Vector3(-0.42, 0.76, -0.12), Color(1.0, 0.76, 0.48), 0.80, 2.0, 60.0, {"att": 1.0, "edge": 0.8, "gi": 0.5, "fog": 0.0})
	z.omni(o + Vector3(0.18, 1.32, 0.10), Color(1.0, 0.56, 0.22), 0.6, 2.4, {"att": 1.2, "gi": 0.8, "fog": 0.3})
	k.put("ra_chair", k.at(o + Vector3(0.05, 0, -0.66), 0.05))
	k.sol_cyl(o + Vector3(0.05, 0, -0.66), 0.21, 0.80)
	# the log: on a slope of its own under the clocks, where whoever comes on goes by
	var lg := Vector3(RX1 - 0.42, 0, 7.55)
	k.push(k.at(lg, -PI * 0.5))
	k.bx("ra.hull2", -0.42, 0.0, -0.24, 0.42, 0.94, 0.20, 0.012, "b")
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.30), Vector3(0, 1.03, 0.0)))
	k.bx("ra.hull2", -0.45, -0.10, -0.30, 0.45, 0.0, 0.30, 0.010)
	k.bx("ra.brass", -0.45, 0.0, 0.27, 0.45, 0.022, 0.285, 0.003)
	k.put(P.open_book(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.15), Vector3(0, 0.004, 0.02)))
	k.pop()
	k.sol_box(-0.45, 0.0, -0.28, 0.45, 1.12, 0.28)
	k.pop()
	# by the door one comes in by: eight hooks, a kettle that is never cold, and what the watch lives on
	for j in 8:
		var zz := 1.35 + 0.42 * j
		k.tube("ra.brass", Kit.bend(pts([[RX0, 1.72, zz], [RX0 + 0.09, 1.70, zz], [RX0 + 0.10, 1.76, zz]]), 0.02, 3), 0.007, 6, true)
	k.bx("ra.hull2", RX0, 1.66, 1.10, RX0 + 0.025, 1.78, 4.55, 0.006, "w")
	for q: Array in [[1.35, "wa.robe"], [2.19, "wa.robe"], [2.61, "c.wool"], [3.87, "wa.robe"]]:
		k.put(garment(k, "shawl", q[1], "wa.g0", {"l": 0.95}), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(RX0 + 0.14, 1.69, q[0])))
	k.sol_box(RX0, 0.55, 1.10, RX0 + 0.25, 1.78, 4.30)
	var tb := Vector3(RX0 + 0.42, 0, 6.6)
	k.put(P.table(k, 1.7, 0.62, {"key": "ra.hull2"}), k.at(tb, PI * 0.5))
	k.sol_box(tb.x - 0.31, 0.0, tb.z - 0.85, tb.x + 0.31, 0.76, tb.z + 0.85)
	k.push(k.at(tb + Vector3(-0.02, 0.76, 0.42)))
	k.lathe("ra.copper", PackedVector2Array([V(0.0, 0.05), V(0.10, 0.05), V(0.14, 0.09), V(0.15, 0.20), V(0.13, 0.32), V(0.07, 0.37), V(0.045, 0.375), V(0.05, 0.39), V(0.02, 0.41), V(0.022, 0.43), V(0.0, 0.445)]), 26)
	k.lathe("ra.iron", PackedVector2Array([V(0.0, 0.0), V(0.11, 0.0), V(0.11, 0.045), V(0.09, 0.055)]), 20)
	k.lathe_z("ra.brass", Vector3(0, 0.115, 0.14), 0.012, 0.05, 10)
	k.pop()
	for j in 5:
		k.push(k.at(tb + Vector3(0.10 - 0.09 * (j % 2), 0.76, -0.60 + 0.10 * j)))
		_cup(k)
		k.pop()
	k.put(P.basket(k, 0.17, 0.14), k.at(tb + Vector3(-0.02, 0.76, 0.0)))
	k.put(P.jar(k, 0.17, 0.42), k.at(Vector3(RX0 + 0.24, 0, tb.z + 1.18)))
	k.sol_cyl(Vector3(RX0 + 0.24, 0, tb.z + 1.18), 0.18, 0.46)
	z.omni(tb + Vector3(0.18, 1.55, 0.1), AMBER, 1.0, 2.0, {"att": 1.3, "fog": 0.2, "gi": 0.6})
	k.push(k.at(Vector3(RX0, 1.62, tb.z + 0.1), PI * 0.5))
	k.put(P.sconce(k), Transform3D.IDENTITY)
	k.pop()
	_spare(k)
	# spares: shelves of valves in straw along the south wall, and a bench where somebody is always mending something
	k.push(k.at(Vector3(0.9, 0, RZ1 - 0.02), PI))
	for y: float in [0.34, 0.72, 1.10, 1.46]:
		k.bx("ra.hull2", -1.6, y - 0.028, 0.0, 1.6, y, 0.34, 0.004, "n")
	for x: float in [-1.6, -0.53, 0.53, 1.6]:
		k.bx("ra.hull2", x - 0.018, 0.0, 0.0, x + 0.018, 1.62, 0.345, 0.004, "bn")
	for i in 4:
		for j in 17:
			var y: float = [0.34, 0.72, 1.10, 1.46][i]
			var x := -1.48 + 0.186 * j
			if absf(fposmod(x + 1.6, 1.0667) - 0.0) < 0.05 or rnd(i, j) > 0.86 or i == 3 and j % 2 == 0:
				continue
			if (i + j) % 5 == 0:
				k.bx("m.pale", x - 0.07, y, 0.06, x + 0.07, y + 0.11 + 0.04 * rnd(j, i), 0.30, 0.004, "b")
			else:
				k.put("ra_valve0", Transform3D(Basis(Vector3.UP, j * 1.0).scaled(Vector3.ONE * (0.75 + 0.4 * rnd(i, j + 5.0))), Vector3(x, y + 0.052 + 0.02 * rnd(i, j + 5.0), 0.19)))
	k.sol_box(-1.62, 0.0, 0.0, 1.62, 1.62, 0.35)
	k.pop()
	z.omni(Vector3(0.9, 1.55, RZ1 - 1.35), AMBER, 0.9, 3.2, {"att": 1.3, "fog": 0.2, "gi": 0.7})


## HOW IT CAME. What is heard here has to have come from somewhere: a desk by itself, three trays, and what one wants so that nobody asks. (The third is empty: it has rained)
static func _credit(k: Kit, z: Variant) -> void:
	var o := Vector3(6.75, 0, RZ0 + 0.38)
	k.put(P.table(k, 1.8, 0.62, {"key": "ra.hull2"}), k.at(o))
	k.sol_box(o.x - 0.90, 0.0, o.z - 0.36, o.x + 0.90, 0.76, o.z + 0.31)
	k.push(k.at(o + Vector3(0, 0.76, 0)))
	k.bx("ra.hull2", -0.90, 0.0, -0.315, 0.90, 0.60, -0.290, 0.006, "b")
	k.bx("ra.brass", -0.90, 0.600, -0.318, 0.90, 0.606, -0.287, 0.0, "b")
	for j in 3:
		var x := -0.50 + 0.46 * j
		k.bx("ra.hull2", x - 0.17, 0.0, -0.26, x + 0.17, 0.012, 0.0, 0.0, "b")
		for e: float in [-1.0, 1.0]:
			k.bx("ra.hull2", x + e * 0.17 - 0.006, 0.0, -0.26, x + e * 0.17 + 0.006, 0.060, 0.0, 0.002, "b")
		k.bx("ra.hull2", x - 0.17, 0.0, -0.266, x + 0.17, 0.060, -0.254, 0.002, "b")
		k.bx("ra.hull2", x - 0.17, 0.0, -0.006, x + 0.17, 0.028, 0.006, 0.002, "b")
		for g in int([11, 5, 0][j]):
			k.push(k.at(Vector3(x + 0.012 * sin(g * 2.6 + j), 0.0125 + 0.0024 * g, -0.13 + 0.010 * cos(g * 1.9)), 0.09 * sin(g * 3.3 + j)))
			k.bx("si.card", -0.115, 0.0, -0.072, 0.115, 0.0019, 0.072, 0.0, "b")
			k.pop()
		# over each a plate of white enamel, and on it what it is said to have come by
		k.push(k.at(Vector3(x, 0.335, -0.290)))
		k.lathe_z("ra.china", Vector3.ZERO, 0.088, 0.008, 30)
		var rim := PackedVector3Array()
		for q in 31:
			rim.append(Vector3(cos(TAU * q / 30.0) * 0.088, sin(TAU * q / 30.0) * 0.088, 0.007))
		k.tube("ra.brass", rim, 0.0045, 6)
		match j:
			0:      # a wing
				for q in 6:
					var a := 0.15 + 0.27 * q
					var l := 0.092 - 0.007 * q
					k.tube("ra.black", Kit.bend(pts([[-0.044, -0.030 + 0.004 * q, 0.010], [-0.044 + l * 0.55 * cos(a + 0.5), -0.030 + l * 0.55 * sin(a + 0.5), 0.010], [-0.044 + l * cos(a), -0.030 + l * sin(a), 0.010]]), 0.02, 4), 0.0034, 5)
			1:      # a shoe, and its nails
				var shoe := PackedVector3Array()
				for q in 19:
					var a := deg_to_rad(-58.0 + 296.0 * q / 18.0)
					shoe.append(Vector3(cos(a) * 0.043, sin(a) * 0.050 + 0.004, 0.010))
				k.tube("ra.black", shoe, 0.0068, 6)
				for q in 6:
					var a := deg_to_rad(-20.0 + 44.0 * q)
					k.ball("ra.china", Vector3(cos(a) * 0.043, sin(a) * 0.050 + 0.004, 0.0165), 0.0022, 6)
			2:      # a glass with a star in it
				var eye := PackedVector3Array()
				for q in 25:
					eye.append(Vector3(cos(TAU * q / 24.0) * 0.050, sin(TAU * q / 24.0) * 0.050, 0.010))
				k.tube("ra.black", eye, 0.0040, 5)
				for q in 4:
					var a := PI * q / 4.0
					var l := 0.019 if q % 2 == 0 else 0.011
					k.tube("ra.black", pts([[0.010 - cos(a) * l, 0.008 - sin(a) * l, 0.010], [0.010 + cos(a) * l, 0.008 + sin(a) * l, 0.010]]), 0.0020, 4)
		k.pop()
	# the card. Road dust in a dish, with a brush to put it on with; rings for the legs of pigeons, on four sticks; a pad that is ruled as the watchers' are; a quill or two
	k.bx("si.card", 0.625, 0.27, -0.290, 0.855, 0.43, -0.287, 0.0, "n")
	k.panel("page.n", Vector3(0.640, 0.285, -0.2865), Vector3(0.840, 0.285, -0.2865), Vector3(0.840, 0.415, -0.2865), Vector3(0.640, 0.415, -0.2865), Vector3.BACK)
	k.push(k.at(Vector3(0.735, 0, -0.09)))
	k.lathe("ra.brass", PackedVector2Array([V(0.0, 0.004), V(0.060, 0.004), V(0.105, 0.026), V(0.110, 0.030), V(0.105, 0.033), V(0.095, 0.028)]), 26)
	k.lathe("ra.dust", PackedVector2Array([V(0.098, 0.027), V(0.060, 0.034), V(0.022, 0.028), V(0.0, 0.030)]), 22)
	k.pop()
	k.tube("ra.hull2", pts([[0.62, 0.012, 0.20], [0.74, 0.016, 0.14]]), 0.006, 8, true)
	k.tube("c.wool", pts([[0.735, 0.016, 0.1425], [0.775, 0.013, 0.1225]]), PackedFloat32Array([0.013, 0.021]), 9, true)
	k.push(k.at(Vector3(0.36, 0, 0.17), 0.12))
	k.bx("ra.hull2", -0.10, 0.0, -0.060, 0.10, 0.010, 0.060, 0.003, "b")
	for q in 4:
		var px := -0.072 + 0.048 * q
		k.lathe_at("ra.brass", V(px, 0.0), PackedVector2Array([V(0.005, 0.010), V(0.005, 0.090), V(0.0, 0.092)]), 8)
		for g in 9 - q:
			k.lathe_at("st.steel" if q % 2 == 0 else "ra.copper", V(px + 0.001 * sin(g * 3.0), 0.0), PackedVector2Array([V(0.0085, 0.0105 + 0.0062 * g), V(0.0125, 0.0105 + 0.0062 * g), V(0.0125, 0.0155 + 0.0062 * g), V(0.0085, 0.0155 + 0.0062 * g)]), 12)
	k.pop()
	k.push(k.at(Vector3(-0.07, 0, 0.17), -0.08))
	for g in 5:
		k.bx("si.card", -0.13, 0.003 * g, -0.10, 0.13, 0.0027 + 0.003 * g, 0.10, 0.0, "b")
	var sky := PackedVector3Array()
	for q in 37:
		sky.append(Vector3(cos(TAU * q / 36.0) * 0.078, 0.0156, sin(TAU * q / 36.0) * 0.078))
	k.tube("ra.black", sky, 0.0010, 4)
	k.tube("ra.black", pts([[-0.078, 0.0156, 0.0], [0.078, 0.0156, 0.0]]), 0.0006, 4)
	k.tube("ra.black", pts([[0.0, 0.0156, -0.078], [0.0, 0.0156, 0.078]]), 0.0006, 4)
	k.pop()
	k.push(k.at(Vector3(-0.52, 0, 0.17)))
	k.lathe("ra.black", PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.036, 0.004), V(0.030, 0.040), V(0.016, 0.050), V(0.016, 0.058), V(0.012, 0.058)]), 16)
	for e: float in [-1.0, 1.0]:      # (two of the same bird's)
		k.push(Transform3D(Basis(Vector3.BACK, -0.38 * e) * Basis(Vector3.UP, 0.8 * e), Vector3(0.0, 0.04, 0.0)))
		k.tube("si.card", pts([[0, 0, 0], [0, 0.10, 0.002], [0, 0.215, 0.016]]), PackedFloat32Array([0.0022, 0.0018, 0.0006]), 5)
		for s: float in [-1.0, 1.0]:
			k.quad("c.grey", Vector3(0, 0.060, 0.001), Vector3(0.017 * s, 0.090, 0.002), Vector3(0.013 * s, 0.190, 0.012), Vector3(0, 0.215, 0.016), Vector3.BACK)
			k.quad("c.grey", Vector3(0, 0.060, 0.0005), Vector3(0, 0.215, 0.0155), Vector3(0.013 * s, 0.190, 0.0115), Vector3(0.017 * s, 0.090, 0.0015), Vector3.FORWARD)
		k.pop()
	k.pop()
	k.put(P.desk_lamp(k), k.at(Vector3(-0.795, 0, 0.02)))
	k.pop()
	k.put(P.stool(k, "ra.hull2"), k.at(o + Vector3(-0.30, 0, 0.72), 0.3))
	k.sol_cyl(o + Vector3(-0.30, 0, 0.72), 0.17, 0.45)
	# and the way it goes down: a tube with a lid
	k.push(k.at(o + Vector3(1.22, 0, -0.10)))
	k.lathe("ra.hull2", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.13, 0.05), V(0.10, 0.08), V(0.066, 0.08)]), 20)
	k.lathe("ra.brass", PackedVector2Array([V(0.062, 0.06), V(0.062, 0.86), V(0.078, 0.90), V(0.080, 0.93), V(0.066, 0.93), V(0.056, 0.89)]), 24)
	k.lathe("ra.black", PackedVector2Array([V(0.057, 0.885), V(0.0, 0.87)]), 20)
	k.push(Transform3D(Basis(Vector3.RIGHT, -1.25), Vector3(0, 0.932, -0.080)))
	k.lathe_at("ra.brass", V(0.0, 0.080), PackedVector2Array([V(0.0, 0.0), V(0.080, 0.0), V(0.080, 0.007), V(0.055, 0.016), V(0.0, 0.020)]), 24)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.13, 0.95)
	k.pop()
	z.spot(o + Vector3(-0.72, 1.14, 0.04), o + Vector3(-0.05, 0.76, 0.02), Color(1.0, 0.78, 0.50), 1.5, 2.4, 62.0, {"att": 1.0, "edge": 0.85, "gi": 0.0, "fog": 0.0})
	z.omni(o + Vector3(-0.35, 1.30, 0.30), Color(1.0, 0.76, 0.48), 0.85, 3.6, {"att": 1.2, "gi": 0.8, "fog": 0.3})


## felt under the chairs, in three lengths a side: one is not to hear them. Where feet have been for three watches a day it has gone thin
static func _felts(k: Kit) -> void:
	var up: Array = [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]
	for e: float in [-1.0, 1.0]:
		var q := func(t: float, out: float, y: float) -> Vector3: return SETC + Vector3(e * (beam(t) + out), y, t * SETL)
		for g: Array in [[-0.80, -0.285], [-0.280, 0.262], [0.267, 0.80]]:
			var n := 10
			for j in n:
				var t0 := lerpf(g[0], g[1], float(j) / n)
				var t1 := lerpf(g[0], g[1], float(j + 1) / n)
				var a: Vector3 = q.call(t0, -0.30, 0.010)
				var b: Vector3 = q.call(t1, -0.30, 0.010)
				var c: Vector3 = q.call(t1, 1.06, 0.010)
				var d: Vector3 = q.call(t0, 1.06, 0.010)
				M.q4(k, "ra.felt", [a, b, c, d], up, [V(a.x, a.z), V(b.x, b.z), V(c.x, c.z), V(d.x, d.z)])
				var a2: Vector3 = q.call(t0, 1.02, 0.0125)
				var b2: Vector3 = q.call(t1, 1.02, 0.0125)
				var c2: Vector3 = q.call(t1, 1.066, 0.0125)
				var d2: Vector3 = q.call(t0, 1.066, 0.0125)
				M.q4(k, "ra.seat", [a2, b2, c2, d2], up, [V(0, a2.z), V(0, b2.z), V(0.046, c2.z), V(0.046, d2.z)])
				var out := (c2 - b2).normalized()
				M.q4(k, "ra.seat", [d2, c2, c2 - Vector3(0, 0.0125, 0), d2 - Vector3(0, 0.0125, 0)], [out, out, out, out], [V(0, d2.z), V(0, c2.z), V(0.012, c2.z), V(0.012, d2.z)])
	for i in 8:
		var s := _seat_at(i)
		var e := -1.0 if i < 4 else 1.0
		for h: float in [-1.0, 1.0]:      # (a heel each)
			var c := V(float(s[0]) - e * 0.21, float(s[1]) + h * (0.13 + 0.02 * rnd(i, h)))
			var o := PackedVector2Array()
			for j in 14:
				var a := TAU * j / 14.0
				var r := 1.0 + 0.16 * sin(a * 3.0 + i)
				o.append(c + V(cos(a) * 0.20 * r, sin(a) * 0.105 * r))
			k.flat("ra.feltw", o, 0.0115 + 0.0004 * float(h > 0.0))


## what it lives on comes up beside the stair: five leads in cloth, along the floor to its bow. Where one has to step over them there is a board
static func _leads(k: Kit) -> void:
	var w := Vector3(WELL.x, 0.0, WELL.y)
	var rim := func(r: float, y: float) -> Vector3: return w + S.pol(r, 320.0, y)
	var r1: Vector3 = rim.call(1.42, 0.0)
	var r2: Vector3 = rim.call(1.33, 0.034)
	var r3: Vector3 = rim.call(1.256, 0.0)
	var way := Kit.bend(pts([[SETC.x - 0.16, 0.36, -1.30], [SETC.x - 0.30, 0.0, -1.72], [1.35, 0.0, -2.20], [0.10, 0.0, -2.16], [-1.35, 0.0, -2.52], [-2.75, 0.0, -2.62], [r1.x, 0.0, r1.z], [r2.x, r2.y, r2.z], [r3.x, -0.05, r3.z], [r3.x, -0.90, r3.z]]), 0.22, 5)
	var rs: Array = [0.013, 0.011, 0.014, 0.010, 0.012]
	var ks: Array = ["ra.seat", "ra.baize", "c.dark", "ra.seat", "ra.copper"]
	for i in 5:
		var o := (i - 2.0) * 0.027
		var path := PackedVector3Array()
		for j in way.size():
			var d := way[mini(j + 1, way.size() - 1)] - way[maxi(j - 1, 0)]
			d.y = 0.0
			var side := Vector3(-d.z, 0.0, d.x).normalized() if d.length() > 0.01 else S.pol(1.0, 230.0)
			path.append(way[j] + side * (o + 0.006 * sin(j * 1.7 + i * 2.1)) + Vector3(0, float(rs[i]) + 0.001, 0))
		k.tube(ks[i], path, rs[i], 6, true)
		# ... and down, to the iron box from which they come
		var s := S.pol(1.0, 230.0) * o
		k.tube(ks[i], Kit.bend(pts([[r3.x + s.x, -0.88, r3.z + s.z], [r3.x + s.x, WY + 1.0, r3.z + s.z], [r3.x - 0.10 + s.x, WY + 0.26 + 0.02 * i, r3.z - 0.02 + o], [RX0 + 0.12, WY + 0.24 + 0.02 * i, -1.98 + o], [RX0 + 0.12, WY + 0.56, -1.98 + o]]), 0.10, 4), rs[i], 6)
	for q: Array in [[0.70, -2.18, 0.05], [-0.62, -2.34, -0.24], [-2.05, -2.57, -0.08]]:      # staples
		k.push(k.at(Vector3(q[0], 0.0, q[1]), q[2]))
		k.bx("ra.iron", -0.012, 0.0, -0.095, 0.012, 0.034, 0.095, 0.006, "b")
		k.pop()
	k.push(k.at(Vector3(1.62, 0.0, -2.10), -0.36))      # the board, and it has been trodden hollow
	var rows: Array = []
	for g: Array in [[-0.27, 0.002], [-0.16, 0.040], [-0.04, 0.043], [0.06, 0.043], [0.17, 0.040], [0.28, 0.002]]:
		var row := PackedVector3Array()
		for h in 9:
			var x := lerpf(-0.42, 0.42, h / 8.0)
			row.append(Vector3(x, float(g[1]) - (0.007 * exp(-pow(x / 0.20, 2.0)) if float(g[1]) > 0.01 else 0.0), g[0]))
		rows.append(row)
	k.sheet("ra.hull2", rows, false, -1.0, true)
	for e: float in [-1.0, 1.0]:
		k.face("ra.hull2", PackedVector3Array([Vector3(e * 0.42, 0.0, -0.27), Vector3(e * 0.42, 0.0, 0.28), Vector3(e * 0.42, 0.040, 0.17), Vector3(e * 0.42, 0.040, -0.16)]), Vector3(e, 0, 0))
	k.pop()
	# the box: on the west wall of the room under this one
	bx(k, "ra.hull2", Vector3(RX0, WY + 0.44, -2.36), Vector3(RX0 + 0.03, WY + 1.52, -1.60), 0.006, "w")
	bx(k, "ra.iron", Vector3(RX0 + 0.03, WY + 0.56, -2.24), Vector3(RX0 + 0.21, WY + 1.40, -1.72), 0.014, "w")
	bx(k, "ra.brass", Vector3(RX0 + 0.21, WY + 0.94, -1.80), Vector3(RX0 + 0.225, WY + 1.00, -1.76), 0.003, "w")
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(RX0 + 0.21, WY + 1.22, -1.98)))
	k.put("ra_face", Transform3D.IDENTITY)
	k.put("ra_needle", Transform3D(Basis(Vector3.BACK, -0.55), Vector3.ZERO))
	k.put("ra_pilot", k.at(Vector3(0.0, -0.13, 0.0)))
	k.pop()
	k.sol_box(RX0, WY, -2.36, RX0 + 0.24, WY + 1.5, -1.60)




# ------------------------------------------------------------------ THE MAP ROOM
const SPAN := 6.0                       # the field is a square, so far either way from the middle
const GN := 200                         # posts a side
const BOARDS := 0.105                   # how high the water stands


static func mvy(z: float) -> float:     # the net's height over z
	return MSP + MRISE * (1.0 - pow((z - MC.y) / 7.7, 2.0))


## how high the country stands over the table's top, in metres: a mountain with a mouth in the middle, a sea round it, a wall round that, the low country with its lakes, a wall round all.
## Not one of the rings is a circle. A hundred posts a side are reckoned, the rest is drawn between them
static func _country() -> PackedFloat32Array:
	var n := GN / 2
	var broad := FastNoiseLite.new()
	broad.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	broad.seed = 7
	broad.frequency = 0.22
	broad.fractal_octaves = 2
	var fine := FastNoiseLite.new()
	fine.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fine.seed = 61
	fine.frequency = 0.75
	fine.fractal_octaves = 4
	var edge := FastNoiseLite.new()
	edge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	edge.seed = 19
	edge.frequency = 1.1
	edge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	edge.fractal_octaves = 3
	var img := Image.create(n, n, false, Image.FORMAT_RF)
	for j in n:
		var z := -SPAN + 2.0 * SPAN * (j + 0.5) / n
		for i in n:
			var x := -SPAN + 2.0 * SPAN * (i + 0.5) / n
			var r := sqrt(x * x + z * z) / MR
			if r > 1.06:
				img.set_pixel(i, j, Color(0.2, 0, 0))
				continue
			var az := atan2(x, -z)
			var a := broad.get_noise_2d(x, z)
			var b := fine.get_noise_2d(x, z)
			var c := edge.get_noise_2d(x, z)
			var q := r + 0.050 * a + 0.014 * b
			var h := 0.205 + 0.045 * b + 0.030 * a
			var south := smoothstep(-0.2, 0.75, -cos(az))
			var east := smoothstep(-0.2, 0.8, sin(az))
			# the high country in the south-east, and the wet one in the west
			var out := smoothstep(0.50, 0.56, r) * (1.0 - smoothstep(0.74, 0.82, r))
			h += out * maxf(south * 0.5, east * 0.7) * 0.16 * maxf(c + 0.35, 0.0)
			h -= out * smoothstep(0.1, 0.8, -sin(az)) * 0.17 * smoothstep(0.02, 0.36, -b + 0.35 * a)
			# the walls
			var along := 0.5 + 0.5 * sin(az * 3.0 + 0.7) * sin(az * 5.0 + 2.1)
			var gap := 0.0
			for p: float in [0.62, 2.05, 3.62, 5.30]:
				gap = maxf(gap, exp(-pow(wrapf(az - p, -PI, PI) / 0.075, 2.0)))
			var d := q - 0.468
			h += 0.30 * exp(-pow(d / (0.017 if d < 0.0 else 0.032), 2.0)) * (0.62 + 0.42 * along + 0.25 * c) * (1.0 - 0.80 * gap)
			d = r + 0.030 * a + 0.010 * b - 0.852
			gap = exp(-pow(wrapf(az - 1.30, -PI, PI) / 0.06, 2.0))
			h += 0.42 * exp(-pow(d / (0.020 if d < 0.0 else 0.075), 2.0)) * (0.70 + 0.34 * (1.0 - along) + 0.22 * c) * (1.0 - 0.70 * gap)
			# the sea in the middle, its bays, its isles
			d = absf(q - 0.268 - 0.020 * sin(az * 2.0 + 0.6)) + 0.020 * a
			var sea := 1.0 - smoothstep(0.050, 0.112, d)
			h -= 0.245 * sea
			h += sea * 0.42 * maxf(b * 0.9 + 0.5 * c - 0.42, 0.0)
			# the basin in the east, as deep as anything on the map
			d = Vector2((x / MR - 0.655) / 0.115, (z / MR + 0.11) / 0.150).length() + 0.35 * b
			h -= 0.32 * (1.0 - smoothstep(0.35, 1.1, d))
			# the rift: a crack from west to east across the south, with three salt lakes in it
			var t := clampf((x / MR + 0.60) / 1.14, 0.0, 1.0)
			d = absf(z / MR - (0.505 + 0.085 * t + 0.030 * sin(t * 9.0) + 0.012 * b)) + maxf(absf(x / MR + 0.03) - 0.57, 0.0)
			var sill := 0.0
			for p: float in [0.05, 0.36, 0.66, 0.97]:
				sill = maxf(sill, exp(-pow((t - p) / 0.045, 2.0)))
			h = lerpf(h, 0.030 + 0.135 * sill, exp(-pow(d / 0.026, 2.0)))
			h += 0.045 * exp(-pow((d - 0.062) / 0.020, 2.0))
			# the mountain
			d = maxf(1.0 - (r + 0.010 * b) / 0.172, 0.0)
			h = maxf(h, 0.10 * minf(d * 6.0, 1.0) + 0.70 * pow(d, 1.45) + 0.035 * c * d)
			if r < 0.040:
				h -= 0.21 * (1.0 - smoothstep(0.014, 0.036, r + 0.004 * b))
			# and the other one, that the table is not large enough for
			d = maxf(1.0 - (Vector2(x / MR - 0.13, z / MR - 1.03).length() + 0.012 * b) / 0.330, 0.0)
			h = maxf(h, 0.74 * pow(d, 1.18) + 0.03 * c * minf(d * 3.0, 1.0))
			img.set_pixel(i, j, Color(maxf(h, 0.004), 0, 0))
	img.resize(GN, GN, Image.INTERPOLATE_CUBIC)
	return img.get_data().to_float32_array()


## how high it stands at a place (metres from the middle)
static func _stands(f: PackedFloat32Array, x: float, z: float) -> float:
	var i := clampi(roundi((x + SPAN) / (2.0 * SPAN) * GN - 0.5), 0, GN - 1)
	var j := clampi(roundi((z + SPAN) / (2.0 * SPAN) * GN - 0.5), 0, GN - 1)
	return MTOP + PLY * floorf(f[j * GN + i] / PLY)


## the boards. Of each board one sees as much as the next one leaves of it; what lies under the water is not sawn
static func _sawn(k: Kit, f: PackedFloat32Array) -> void:
	var b: Kit.Buf = k.buf("mp.relief")
	var lv := PackedInt32Array()
	lv.resize(GN * GN)
	for i in GN * GN:
		lv[i] = int(f[i] / PLY)
	var wet := int(BOARDS / PLY)      # (the last board the water covers)
	var st := 2.0 * SPAN / GN
	var o := -SPAN + st * 0.5
	var far := pow(MR + st, 2.0)
	var near := pow(MR - st, 2.0)
	var up := Vector3.UP
	for j in GN - 1:
		var z0 := o + st * j
		var zc := z0 + st * 0.5
		var run := -1
		var lev := 0
		for i in GN:
			var kind := 0      # 0: nothing here, 1: level, 2: a board ends here, or the table does
			var A := 0
			var e := j * GN + i
			if i < GN - 1:
				var xc := o + st * (i + 0.5)
				var rr := xc * xc + zc * zc
				if rr < far:
					A = lv[e]
					kind = 1 if rr < near and lv[e + 1] == A and lv[e + GN] == A and lv[e + GN + 1] == A else 2
			if run >= 0 and (kind != 1 or A != lev):
				if lev > wet:
					var x0 := MC.x + o + st * run
					var x1 := MC.x + o + st * i
					var y := MTOP + PLY * lev
					var s := b.v.size()
					b.v.append(Vector3(x0, y, MC.y + z0))
					b.v.append(Vector3(x1, y, MC.y + z0))
					b.v.append(Vector3(x1, y, MC.y + z0 + st))
					b.v.append(Vector3(x0, y, MC.y + z0 + st))
					for h in 4:
						b.n.append(up)
					b.i.append(s)
					b.i.append(s + 1)
					b.i.append(s + 2)
					b.i.append(s)
					b.i.append(s + 2)
					b.i.append(s + 3)
				run = -1
			if kind == 1 and run < 0:
				run = i
				lev = A
			elif kind == 2:
				_ends(b, f, lv, e, o + st * i, z0, st, wet)
	b.t.resize(b.v.size() * 4)
	b.t.fill(0.577)
	b.u.resize(b.v.size())


static func _ends(b: Kit.Buf, f: PackedFloat32Array, lv: PackedInt32Array, e: int, x0: float, z0: float, st: float, wet: int) -> void:
	var h: Array[float] = [f[e], f[e + 1], f[e + GN + 1], f[e + GN]]
	var P4: Array[Vector2] = [Vector2(x0, z0), Vector2(x0 + st, z0), Vector2(x0 + st, z0 + st), Vector2(x0, z0 + st)]
	var lo := mini(mini(lv[e], lv[e + 1]), mini(lv[e + GN], lv[e + GN + 1]))
	var hi := maxi(maxi(lv[e], lv[e + 1]), maxi(lv[e + GN], lv[e + GN + 1]))
	var mid := Vector2(x0 + st * 0.5, z0 + st * 0.5)
	var rim := mid.length() > MR - st
	var nr := mid.normalized()
	for L in range(wet + 1 if rim else maxi(lo, wet + 1), hi + 1):
		var want := L * PLY
		var poly: Array[Vector2] = []
		var cut: Array[bool] = []      # (is the side from this corner to the next a sawn one)
		for c in 4:
			var ha := h[c] - want
			var hb := h[(c + 1) % 4] - want
			if ha >= 0.0:
				poly.append(P4[c])
				cut.append(false)
				if hb < 0.0:
					poly.append(P4[c].lerp(P4[(c + 1) % 4], ha / (ha - hb)))
					cut.append(true)
			elif hb >= 0.0:
				poly.append(P4[c].lerp(P4[(c + 1) % 4], ha / (ha - hb)))
				cut.append(false)
		if rim and poly.size() > 2:      # (the table is round)
			var q: Array[Vector2] = []
			var t: Array[bool] = []
			for c in poly.size():
				var A := poly[c]
				var B := poly[(c + 1) % poly.size()]
				var da := MR - A.dot(nr)
				var db := MR - B.dot(nr)
				if da >= 0.0:
					q.append(A)
					t.append(cut[c])
					if db < 0.0:
						q.append(A.lerp(B, da / (da - db)))
						t.append(true)
				elif db >= 0.0:
					q.append(A.lerp(B, da / (da - db)))
					t.append(cut[c])
			poly = q
			cut = t
		var m := poly.size()
		if m < 3:
			continue
		var y := MTOP + want
		var s := b.v.size()
		for v: Vector2 in poly:
			b.v.append(Vector3(MC.x + v.x, y, MC.y + v.y))
			b.n.append(Vector3.UP)
		for c in range(1, m - 1):
			b.i.append(s)
			b.i.append(s + c)
			b.i.append(s + c + 1)
		for c in m:
			if not cut[c]:
				continue
			var A := poly[c]
			var B := poly[(c + 1) % m]
			if A.distance_squared_to(B) < 1e-8:
				continue
			var n := Vector3(B.y - A.y, 0, A.x - B.x).normalized()
			s = b.v.size()
			b.v.append(Vector3(MC.x + A.x, y, MC.y + A.y))
			b.v.append(Vector3(MC.x + A.x, y - PLY, MC.y + A.y))
			b.v.append(Vector3(MC.x + B.x, y - PLY, MC.y + B.y))
			b.v.append(Vector3(MC.x + B.x, y, MC.y + B.y))
			for g in 4:
				b.n.append(n)
			b.i.append(s)
			b.i.append(s + 1)
			b.i.append(s + 2)
			b.i.append(s)
			b.i.append(s + 2)
			b.i.append(s + 3)


static func _map(k: Kit, m: RefCounted, z: Variant) -> void:
	var x0 := 10.4
	var x1 := 30.0
	var c := MC
	k.flat("mp.floor", R(x0, RZ0, x1, RZ1), 0.0)
	k.sol_floor(R(x0 - 1.5, RZ0, x1 + 1.5, RZ1), 0.0, 0.5)
	# four walls. The boards go up to the gallery; over it the maps are kept
	var n := M.Flat.new(V(x0, RZ0), V(x1, RZ0), c)
	var s := M.Flat.new(V(x1, RZ1), V(x0, RZ1), c)
	var w := M.Flat.new(V(x0, RZ0), V(x0, RZ1), c)
	var e := M.Flat.new(V(x1, RZ0), V(x1, RZ1), c)
	for r: M.Flat in [n, s]:
		M.wall(k, "mp.wall", r, 0.4, 0.0, MSP + 0.02, [])
	M.wall(k, "mp.wall", w, 0.30, 0.0, 7.05, [{"s": 4.0 - RZ0, "w": 2.2, "h": 2.8, "rise": 1.7, "y": 0.0, "deep": 0.004, "nosill": true, "trim": ["mp.net", 0.18, 0.07]}])
	M.wall(k, "mp.wall", e, 1.40, 0.0, 7.05, [{"s": 4.0 - RZ0, "w": 1.6, "h": 2.6, "rise": 1.4, "y": 0.0, "trim": ["mp.net", 0.16, 0.07]}], {"revkey": "dr.wall", "sillkey": "mp.net"})
	for q: Array in [[n, []], [s, []], [w, [V(6.10, 8.70)]], [e, [V(6.42, 8.38)]]]:
		P.mould(k, "mp.net", q[0], 0.0, P.skirting(0.30, 0.05), q[1])
		P.mould(k, "mp.net", q[0], 1.02, P.rail(0.08, 0.05), q[1])
	# panels between posts, and a bracket on every post for the gallery
	for j in 9:
		var x := lerpf(x0 + 0.12, x1 - 0.12, j / 8.0)
		for g: float in [-1.0, 1.0]:
			var zz := RZ0 if g < 0.0 else RZ1
			bx(k, "mp.net", Vector3(x - 0.10, 0.0, zz), Vector3(x + 0.10, MSP, zz - g * 0.10), 0.012, "b")
			var arm := clampf(1.02 if j > 1 and j < 7 else 1.5, 0.0, 2.0)
			var q := PackedVector2Array([V(0.0, 0.0), V(0.0, -1.05), V(0.09, -0.98)])
			for i in 7:
				var a := PI * 0.5 * i / 6.0
				q.append(V(0.10 + (arm - 0.12) * (1.0 - cos(a)), -0.98 + 0.80 * sin(a)))
			q.append(V(arm, 0.0))
			k.push(k.at(Vector3(x, MGY - 0.16, zz - g * 0.10), PI * 0.5 if g > 0.0 else -PI * 0.5))
			P.slab(k, "mp.net", q, -0.065, 0.065)
			k.pop()
	# THE NET: rhombs, each side of each a plank no longer than a man can carry; a pale skin over them
	M.vault(k, "mp.vault", V(x0, c.y), V(x1, c.y), 15.4, MSP, MRISE, {"n": 32, "m": 4})
	for g: float in [-1.0, 1.0]:
		bx(k, "mp.net", Vector3(x0, MSP - 0.18, c.y + g * 7.7), Vector3(x1, MSP + 0.10, c.y + g * 7.44), 0.02, "ew")
	var ni := 10
	var step := (x1 - x0) / 8.0
	var node := func(i: int, h: float) -> Vector3:
		var v := -1.0 + 2.0 * i / ni
		v = signf(v) * (1.0 - pow(1.0 - absf(v), 0.93))
		return Vector3(x0 + step * h, MSP + (MRISE - 0.02) * (1.0 - v * v), c.y + v * 7.62)
	for i in ni:
		for j in 9:
			var from := j + 0.5 * (i % 2)
			for g: float in [-0.5, 0.5]:
				var to := from + g
				if from > 8.01 or to < -0.01 or to > 8.01:
					continue
				var A: Vector3 = node.call(i, from)
				var B: Vector3 = node.call(i + 1, to)
				var dir := (B - A).normalized()
				var mv := (A.z + B.z) * 0.5 - c.y
				var up := Vector3(0, 1.0, 2.0 * MRISE * mv / (7.7 * 7.7)).normalized()
				var side := up.cross(dir).normalized()
				up = dir.cross(side).normalized()
				k.push(Transform3D(Basis(side, up, dir), (A + B) * 0.5))
				var l := A.distance_to(B) * 0.5
				k.bx("mp.net", -0.042, -0.20, -l, 0.042, 0.015, l, 0.012, "ns")
				k.pop()
	for i in range(1, ni):
		for j in 9:
			var h := j + 0.5 * (i % 2)
			if h > 8.01:
				continue
			var A: Vector3 = node.call(i, h)
			var mv := A.z - c.y
			var up := Vector3(0, 1.0, 2.0 * MRISE * mv / (7.7 * 7.7)).normalized()
			k.put(_node(k), Transform3D(Basis(Quaternion(Vector3.UP, up)), A - up * 0.205))
	_gallery(k, z)
	_table(k, z)
	# light: under the water; over it a lamp on a boom, that somebody moves with the hour; small shades under the gallery's edge
	z.omni(Vector3(c.x, 1.55, c.y), Color(0.24, 0.80, 0.84), 1.5, 8.5, {"att": 1.0, "fog": 0.9, "gi": 0.6})
	z.spot(Vector3(c.x, 1.1, c.y), Vector3(c.x, 7.0, c.y), Color(0.26, 0.78, 0.86), 2.2, 8.0, 62.0, {"att": 0.8, "edge": 0.9, "fog": 1.2, "gi": 1.0})
	_lidded(k, z)
	for j in 10:
		var az := 18.0 + 36.0 * j
		var p := S.pol(MGR + 0.02, az, MGY - 0.30) + Vector3(c.x, 0, c.y)
		k.push(k.at(p))
		k.lathe("ra.shade", PackedVector2Array([V(0.113, -0.040), V(0.110, -0.040), V(0.030, 0.042), V(0.016, 0.05)]), 20)
		k.lathe("g.oil", PackedVector2Array([V(0.106, -0.036), V(0.028, 0.030), V(0.0, 0.032)]), 20, 0.0, TAU, true)
		k.tube("mp.brass", pts([[0, 0.05, 0], [0, 0.16, 0]]), 0.006, 6)
		k.pop()
		z.lit(z.spot(p + Vector3(0, -0.02, 0), S.pol(5.3, az, MTOP) + Vector3(c.x, 0, c.y), Color(1.0, 0.74, 0.44), 1.5, 3.8, 48.0, {"att": 1.0, "edge": 0.9, "gi": 0.5 if j % 2 == 0 else 0.0, "fog": 0.2}), "night", 0.55)
	for q: Array in [[11.9, -1.9], [28.6, -1.6], [28.6, 9.9], [13.2, 10.6]]:      # under the deep parts, where the shelves are
		z.omni(Vector3(q[0], 2.35, q[1]), AMBER, 1.5 if q[0] < 12.0 else 1.8, 4.6 if q[0] < 12.0 else 3.4, {"att": 1.25, "fog": 0.3, "gi": 0.9, "shadow": q[0] < 12.0, "size": 0.05})
		k.push(k.at(Vector3(q[0], 0, q[1])))
		k.put(P.lantern(k, MGY - 0.17 - 2.42, 0.075, 0.20, "m.brz2"), k.at(Vector3(0, MGY - 0.17, 0)))
		k.pop()
	z.bounce(Vector3(c.x, 3.5, c.y), Vector3(20.6, 7.8, 16.4), {"energy": 1.15, "prop": 0.58, "more": true, "without": ["m.brass", "m.brassl", "m.gilt", "mp.brass", "mp.iron", "m.iron", "m.parch", "si.bowl"]})
	z.probe(Vector3(c.x, 3.6, c.y), Vector3(19.6, 7.1, 15.4), {"off": Vector3(-6.0, -0.2, 6.2), "far": 34.0})
	z.dust(Vector3(c.x, 2.8, c.y), Vector3(11.0, 2.6, 11.0), 110, Color(0.62, 0.86, 0.84), 0.006)


## THE LAMP WITH A LID, on a stand by the gallery's rail: half a ball of tin that goes round on two pins under half a ball that stands still. Its edge
## runs through the lamp's middle, so what it throws on the country is one straight line: on this side of it, it is night. One turn of the crank
## and the Dark goes over, from the west, and lets go in the west first
static func _shell(k: Kit, key: String, r: float, f0: float, f1: float, out: float) -> PackedVector3Array:
	var rows: Array = []
	var n := maxi(3, ceili((f1 - f0) / 9.0))
	for i in n + 1:
		var f := deg_to_rad(lerpf(f0, f1, float(i) / n))      # (degrees below the level, toward the country)
		var row := PackedVector3Array()
		for j in 23:
			var t := lerpf(0.14, PI - 0.14, j / 22.0)
			row.append(Vector3(cos(t), -sin(f) * sin(t), cos(f) * sin(t)) * r)
		rows.append(row)
	k.sheet(key, rows, false, out)
	return rows[0]


static func _lidded(k: Kit, z: Variant) -> void:
	var at := Vector3(MC.x - 4.56, MGY + 1.29, MC.y - 4.56)
	var yaw := PI * 0.25
	var lamp: SpotLight3D = z.spot(at, Vector3(MC.x + 0.9, MTOP, MC.y + 0.9), Color(1.0, 0.86, 0.66), 11.0, 13.0, 52.0, {"att": 0.65, "edge": 0.5, "shadow": true, "size": 0.04, "fog": 0.7, "gi": 0.7, "blur": 0.8, "bias": 0.03, "name": "MapKey"})
	k.push(k.at(at, yaw))
	k.ball("g.oil", Vector3.ZERO, 0.046, 16)
	k.lathe("mp.brass", PackedVector2Array([V(0.0, 0.040), V(0.030, 0.044), V(0.034, 0.060), V(0.020, 0.074), V(0.0, 0.076)]), 14)
	for q: Array in [[0.214, 1.0, "mp.brass"], [0.210, -1.0, "ra.black"]]:
		var edge := _shell(k, q[2], q[0], -178.0, -7.0, q[1])
		if q[1] > 0.0:
			k.tube("mp.brass", edge, 0.0045, 6)
			var front := PackedVector3Array()
			for v: Vector3 in edge:
				front.append(Basis(Vector3.RIGHT, deg_to_rad(171.0)) * v)
			k.tube("mp.brass", front, 0.0045, 6)
	for g: float in [-1.0, 1.0]:
		k.tube("mp.brass", pts([[g * 0.20, 0, 0], [g * 0.258, 0, 0]]), 0.009, 8, true)
	# a fork to hold it, a stand with a disc for a foot, and a wire
	var fork := PackedVector3Array()
	for j in 19:
		var a := PI * j / 18.0
		fork.append(Vector3(cos(a) * 0.246, 0, -sin(a) * 0.246))
	k.tube("mp.iron", fork, 0.0095, 8, true)
	k.tube("mp.iron", Kit.bend(pts([[0, 0, -0.24], [0, -0.03, -0.44], [0, -0.16, -0.60], [0, -0.42, -0.645], [0, -1.27, -0.645]]), 0.10, 5), 0.015, 8, true)
	k.push(k.at(Vector3(0, -1.29, -0.645)))
	k.lathe("mp.iron", PackedVector2Array([V(0.170, 0.0), V(0.172, 0.014), V(0.150, 0.026), V(0.040, 0.044), V(0.026, 0.080), V(0.0, 0.082)]), 24)
	k.pop()
	k.tube("ra.black", Kit.bend(pts([[0, 0.01, -0.215], [0.012, 0.012, -0.36], [0.019, -0.15, -0.586], [0.021, -0.44, -0.648], [0.021, -1.235, -0.648]]), 0.08, 5), 0.0055, 6)      # (it goes down into the foot: every plate is a contact)
	k.sol_box(-0.11, -1.29, -0.76, 0.11, 0.0, -0.50)
	k.pop()
	# a plate in the floor for every hour, with a hole for the foot's pin
	for j in 24:
		var p := S.pol(4.56 * sqrt(2.0) + 0.645, 15.0 * j) + Vector3(MC.x, 0, MC.y)
		if j == 21:
			continue
		k.push(k.at(Vector3(p.x, MGY, p.z), -deg_to_rad(15.0 * j)))
		k.lathe("mp.brass", PackedVector2Array([V(0.046, 0.0), V(0.043, 0.0035), V(0.014, 0.0035), V(0.013, -0.002)]), 18)
		k.lathe("ra.black", PackedVector2Array([V(0.0145, 0.0012), V(0.0, 0.0012)]), 12)
		k.pop()
	# the lid, and the crank on the end of its pin
	var ld := Kit.new()
	for q: Array in [[0.188, 1.0, "ra.shade"], [0.184, -1.0, "ra.black"]]:
		var edge := _shell(ld, q[2], q[0], LIDF, LIDF + LIDW, q[1])
		if q[1] > 0.0:
			ld.tube("mp.brass", edge, 0.005, 6)
			var back := PackedVector3Array()
			for v: Vector3 in edge:
				back.append(Basis(Vector3.RIGHT, deg_to_rad(LIDW)) * v)
			ld.tube("mp.brass", back, 0.005, 6)
	for g: float in [-1.0, 1.0]:
		ld.push(Transform3D(Basis(Vector3.BACK, -g * PI * 0.5), Vector3(g * 0.176, 0, 0)))
		ld.lathe("mp.brass", PackedVector2Array([V(0.034, 0.0), V(0.034, 0.010), V(0.012, 0.014), V(0.012, 0.026)]), 16)
		ld.pop()
	var arm := Vector3(0, -sin(deg_to_rad(152.0)), cos(deg_to_rad(152.0)))
	ld.tube("mp.brass", PackedVector3Array([Vector3(-0.250, 0, 0), Vector3(-0.288, 0, 0)]), 0.009, 8, true)
	ld.tube("mp.brass", PackedVector3Array([Vector3(-0.284, 0, 0) - arm * 0.02, Vector3(-0.284, 0, 0) + arm * 0.150]), 0.0075, 8, true)
	ld.tube("mp.net", PackedVector3Array([Vector3(-0.284, 0, 0) + arm * 0.140, Vector3(-0.320, 0, 0) + arm * 0.140, Vector3(-0.365, 0, 0) + arm * 0.140]), PackedFloat32Array([0.011, 0.017, 0.013]), 10, true)
	var lid: Node3D = z.mover("Lid", ld, k.at(at, yaw))
	var host: Node = z.host
	var st := {"t": -1.0, "gi": 0.75, "said": false, "tick": 0, "ask": 0.0, "dark": false, "n": 0}
	var gi := lamp.light_indirect_energy
	var hand := k.at(at, yaw) * (Vector3(-0.32, 0, 0) + arm * 0.140)
	z.use(hand, "Turn the crank", func(_c: Dictionary) -> bool:
		st["t"] = 0.0
		st["said"] = false
		host.call("sound", "clack", z.transform * hand, 0.3)
		return true, {"id": "dark", "name": "A lamp with a lid", "sub": "The lid goes round by a crank", "reach": 2.0, "first": 0.25, "toward": at, "when": func() -> bool: return float(st["t"]) < 0.0,
			"box": [at.x - 0.26, at.y - 0.22, at.z - 0.26, at.x + 0.26, at.y + 0.22, at.z + 0.26]})
	var shut := (13.0 - 3.6 / tan(deg_to_rad(LIDF))) / 2.0 + 0.85      # (so long after the crank was turned nothing gets out)
	z.tick(func(dt: float) -> void:
		st["ask"] = float(st["ask"]) - dt
		if float(st["ask"]) < 0.0:      # when it is the Dark outside the lid is closed, and stays so
			st["ask"] = 0.8
			var now := bool(host.call("in_the_dark"))
			var cam: Node3D = host.get("cam")
			var there := cam != null and int(st["n"]) > 0 and AABB(Vector3(10.4, -0.5, RZ0), Vector3(19.6, 7.5, 15.4)).has_point((z.transform as Transform3D).affine_inverse() * cam.global_position)
			if now and float(st["t"]) < 0.0:      # (whoever is in the room sees it done)
				st["t"] = 0.0 if there else shut
				st["said"] = true
			elif not now and bool(st["dark"]) and float(st["t"]) >= 0.0 and not there:
				st["t"] = 60.0
			st["dark"] = now
			st["n"] = int(st["n"]) + 1
		if float(st["t"]) < 0.0:
			return
		var t := float(st["t"]) + minf(dt, 0.06)      # (a picture that takes long to draw does not make the day shorter)
		if bool(st["dark"]) and float(st["t"]) <= shut:
			t = minf(t, shut)
		st["t"] = t
		var q := lid_turn(t)
		if int(q.x / 24.0) != int(st["tick"]):
			st["tick"] = int(q.x / 24.0)
			host.call("sound", "tick", z.transform * at, 0.12)
		if q.y < 0.01 and not bool(st["said"]):
			st["said"] = true
			host.call("toast", "The Dark", "The low land goes first, from the west. The mountain keeps its top a little longer. The seas have a lamp of their own.\n\nIn its weeks this is done every morning, by the minutes that come in from the posts. They are compared.", 11.0)
		if q.x >= 360.0:
			st["t"] = -1.0
			q = Vector2(0.0, 0.75)
			host.call("sound", "wood", z.transform * hand, 0.2)
		lid.transform.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -deg_to_rad(q.x))
		var g := snappedf(q.y, 0.125)      # (what comes back from the country goes with it, in steps)
		if not is_equal_approx(g, float(st["gi"])):
			st["gi"] = g
			lamp.light_indirect_energy = gi * g / 0.75)


const LIDF := 38.0      # the lid's front edge as it stands, in degrees below the level
const LIDW := 88.0


## how far it has gone round after so many seconds (degrees), and how much of the country has light
static func lid_turn(t: float) -> Vector2:
	var h := 3.6                                                # (the lamp's height over the low land)
	var d0 := h / tan(deg_to_rad(LIDF))
	var t1 := (13.0 - d0) / 2.0                                 # its edge goes over the country at two metres a second
	if t < t1:
		return Vector2(LIDF - rad_to_deg(atan2(h, d0 + 2.0 * t)), 0.75 * (1.0 - t / t1))
	t -= t1
	var a := LIDF - rad_to_deg(atan2(h, 13.0))
	var b := LIDF + LIDW - rad_to_deg(atan2(h, 0.9))
	if t < 1.7:
		return Vector2(lerpf(a, b, smoothstep(0.0, 1.7, t)), 0.0)
	t -= 1.7
	var t3 := (13.0 - 0.9) / 2.0
	if t < t3:
		return Vector2(LIDF + LIDW - rad_to_deg(atan2(h, 0.9 + 2.0 * t)), t / t3)
	t -= t3
	a = LIDF + LIDW - rad_to_deg(atan2(h, 13.0))
	b = 360.0 + LIDF - rad_to_deg(atan2(h, 0.9))
	if t < 1.9:
		return Vector2(lerpf(a, b, smoothstep(0.0, 1.9, t)), 1.0)
	t -= 1.9
	var t5 := (d0 - 0.9) / 2.0
	if t < t5:
		return Vector2(360.0 + LIDF - rad_to_deg(atan2(h, 0.9 + 2.0 * t)), 1.0 - 0.25 * t / t5)
	return Vector2(360.0, 0.75)


static func _node(k: Kit) -> String:
	if not k.has_part("mp_node"):
		var p := k.part("mp_node", 0.0)
		p.lathe("mp.iron", PackedVector2Array([V(0.0, -0.028), V(0.020, -0.024), V(0.024, -0.010), V(0.095, -0.006), V(0.105, 0.004), V(0.105, 0.016)]), 14)
	return "mp_node"


## the gallery: a floor with a round hole in it, hung from the net
static func _gallery(k: Kit, z: Variant) -> void:
	var x0 := 10.4
	var x1 := 30.0
	var arc := func(a0: float, a1: float, n: int) -> PackedVector2Array:
		var p := PackedVector2Array()
		for q: Vector2 in S.ring(MGR, a0, a1, n):
			p.append(q + MC)
		return p
	var north := PackedVector2Array([V(x0, MC.y), V(x0, RZ0), V(x1, RZ0), V(x1, MC.y)])
	north.append_array(arc.call(90.0, -90.0, 48))
	var south := PackedVector2Array([V(x1, MC.y), V(x1, RZ1), V(x0, RZ1), V(x0, 10.20), V(11.66, 10.20), V(11.66, 6.60), V(x0, 6.60), V(x0, MC.y)])
	south.append_array(arc.call(270.0, 90.0, 48))
	for p: PackedVector2Array in [north, south]:
		k.flat("mp.deck", p, MGY)
		k.flat("mp.wall", p, MGY - 0.06, false)
		k.sol_floor(p, MGY, 0.16)
	k.push(k.at(Vector3(MC.x, 0, MC.y)))
	S.plate(k, "mp.net", S.fine([Vector2(0.0, MGY), Vector2(360.0, MGY)], 5.0), MGR - 0.03, MGR + 0.09, 0.02, 0.28, false)
	S.plate(k, "mp.brass", S.fine([Vector2(0.0, MGY), Vector2(360.0, MGY)], 5.0), MGR - 0.04, MGR - 0.02, -0.10, 0.035, false)
	S.rail(k, S.fine([Vector2(0.0, MGY), Vector2(360.0, MGY)], 5.0), MGR + 0.03, [], {"key": "mp.brass", "thin": "mp.iron", "h": 1.02, "lines": [0.26, 0.50, 0.76], "post": 15.0})
	# beams under it, like spokes that stop at the hole; and what it hangs by
	for j in 24:
		var az := 7.5 + 15.0 * j
		var d := S.pol(1.0, az)
		var far := minf((9.8 if d.x > 0.0 else 9.8) / maxf(absf(d.x), 1e-4), 7.7 / maxf(absf(d.z), 1e-4))
		if far - MGR < 0.25 or (az > 225.0 and az < 260.0):
			continue
		k.push(S.turn(az))
		k.bx("mp.net", -0.055, MGY - 0.24, -far, 0.055, MGY - 0.06, -MGR - 0.05, 0.01, "t")
		k.pop()
	for j in 12:
		var az := 15.0 + 30.0 * j
		var p := S.pol(MGR + 0.03, az)
		k.tube("mp.iron", pts([[p.x, MGY - 0.20, p.z], [p.x, mvy(p.z + MC.y) - 0.10, p.z]]), 0.012, 6)
		k.lathe_at("mp.iron", V(p.x, p.z), PackedVector2Array([V(0.0, MGY - 0.30), V(0.035, MGY - 0.29), V(0.035, MGY - 0.265), V(0.013, MGY - 0.255)]), 10)
	k.pop()
	# the hole for the stair, and its rails
	for q: Array in [[V(11.66, 6.60), V(11.66, 10.20)], [V(x0, 6.60), V(11.66, 6.60)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var along := absf(b.y - a.y) > 0.1
		bx(k, "mp.net", Vector3(a.x - (0.05 if along else 0.0), MGY - 0.26, a.y - (0.0 if along else 0.05)), Vector3(b.x + (0.05 if along else 0.0), MGY + 0.02, b.y + (0.0 if along else 0.05)), 0.01, "")
		for y: float in [1.02, 0.76, 0.50, 0.26]:
			k.tube("mp.brass" if y > 1.0 else "mp.iron", pts([[a.x, MGY + y, a.y], [b.x, MGY + y, b.y]]), 0.024 if y > 1.0 else 0.007, 8, true)
		var m := maxi(1, roundi(a.distance_to(b) / 0.9))
		for j in m + 1:
			var p := a.lerp(b, float(j) / m)
			k.tube("mp.brass", pts([[p.x, MGY, p.y], [p.x, MGY + 1.02, p.y]]), 0.013, 6)
		k.sol_box(minf(a.x, b.x) - 0.04, MGY, minf(a.y, b.y) - 0.04, maxf(a.x, b.x) + 0.04, MGY + 1.35, maxf(a.y, b.y) + 0.04)
	bx(k, "mp.net", Vector3(x0, MGY - 0.26, 10.17), Vector3(11.70, MGY - 0.0, 10.27), 0.01, "")
	# the stair: sixteen risers along the wall, on a cupboard
	k.push(k.at(Vector3(11.02, 0, 0), PI))
	k.stair("mp.deck", 0.0, 0.0, -6.15, 1.24, MGY / 16.0, 0.27, 16, {"nose": "mp.brass", "to_edge": true})
	k.pop()
	var side := PackedVector2Array([V(-10.20, 0.0), V(-6.15, 0.0), V(-6.15, 0.10), V(-10.20, MGY - 0.12)])
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(11.64, 0, 0)))
	P.slab(k, "mp.wall", side, 0.0, 0.035)
	P.slope(k, "mp.net", Vector3(-6.10, 0.16, 0.02), Vector3(-10.20, MGY + 0.05, 0.02), 0.07, 0.24, false)
	k.pop()
	k.sol_box(11.60, 0.0, 8.0, 11.70, 2.6, 10.25)
	for j in 6:
		var u := j / 5.0
		k.tube("mp.brass", pts([[11.62, lerpf(0.20, MGY, u), lerpf(6.20, 10.15, u)], [11.62, lerpf(1.10, MGY + 1.02, u), lerpf(6.20, 10.15, u)]]), 0.011, 6)
	k.tube("mp.brass", pts([[11.62, 1.10, 6.20], [11.62, MGY + 1.02, 10.15]]), 0.022, 8, true)


## the table: a lip as high as a hand, over a drum that stands back in its own shadow; in it the crater, and its seas
static func _table(k: Kit, z: Variant) -> void:
	var f := _country()
	_sawn(k, f)
	z.set_meta("country", f)
	var tex := ImageTexture.create_from_image(Image.create_from_data(GN, GN, false, Image.FORMAT_RF, f.to_byte_array()))
	var sea: ShaderMaterial = (z.get("mats") as RefCounted).call("mat", "mp.sea")
	if sea != null:
		sea.set_shader_parameter("field", tex)
		sea.set_shader_parameter("level", BOARDS)
		sea.set_shader_parameter("deep", BOARDS * 0.95)
		sea.set_shader_parameter("mid", V(MC.x + OX, MC.y + OZ))
		sea.set_shader_parameter("span", SPAN)
		sea.set_shader_parameter("salts", PackedVector4Array([Vector4(-0.38 * MR, 0.53 * MR, 0.80, 0.0), Vector4(-0.02 * MR, 0.555 * MR, 0.80, 1.0), Vector4(0.335 * MR, 0.575 * MR, 0.80, 2.0)]))
	k.push(k.at(Vector3(MC.x, 0, MC.y)))
	k.lathe("mp.sea", PackedVector2Array([V(MR, MTOP + BOARDS), V(0.0, MTOP + BOARDS)]), 96)
	k.lathe("mp.table", PackedVector2Array([V(5.30, MTOP - 0.13), V(MR - 0.10, MTOP - 0.12), V(MR + 0.06, MTOP - 0.05), V(MR + 0.19, MTOP - 0.03), V(MR + 0.19, MTOP - 0.03), V(MR + 0.21, MTOP + 0.02), V(MR + 0.20, MTOP + 0.130),
		V(MR + 0.20, MTOP + 0.130), V(MR + 0.16, MTOP + 0.150), V(MR + 0.03, MTOP + 0.145), V(MR + 0.01, MTOP + 0.125), V(MR + 0.01, MTOP + 0.125), V(MR + 0.01, MTOP - 0.02)]), 96)
	k.lathe("mp.brass", PackedVector2Array([V(MR + 0.212, MTOP + 0.035), V(MR + 0.220, MTOP + 0.045), V(MR + 0.220, MTOP + 0.065), V(MR + 0.210, MTOP + 0.075)]), 96)
	k.lathe("mp.net", PackedVector2Array([V(5.32, 0.0), V(5.32, 0.10), V(5.26, 0.13), V(5.26, MTOP - 0.12)]), 72)
	for j in 24:
		k.push(S.turn(15.0 * j + 7.5))
		var q := PackedVector2Array([V(5.24, 0.0), V(5.44, 0.0), V(5.46, 0.12), V(5.50, 0.26), V(5.68, 0.38), V(MR + 0.08, MTOP - 0.05), V(5.24, MTOP - 0.05)])
		k.push(k.at(Vector3.ZERO, PI * 0.5))
		P.slab(k, "mp.table", q, -0.05, 0.05)
		k.pop()
		k.pop()
	for j in 24:
		var a := 15.0 * j
		var pp := PackedVector3Array()
		for az: float in [a, a + 15.0]:
			for r: float in [4.6, MR + 0.24]:
				for y: float in [0.0, MTOP + 0.15]:
					pp.append(S.pol(r, az, y))
		k.sol_hull(pp)
	k.sol_cyl(Vector3.ZERO, 4.7, 0.66)
	# small lights along the shore: what lies under the water
	for j in 9:
		var p := S.pol(1.58 + 0.16 * sin(j * 2.2), 40.0 * j + 12.0, MTOP + BOARDS + 0.10)
		z.omni(p, Color(0.20, 0.82, 0.84), 0.42, 1.25, {"att": 1.1, "gi": 0.0, "fog": 0.0})
	k.pop()




## a peg one sets on the country, as high as a finger (part): eight colours of them, and one that is neither
static func peg(k: Kit, key: String, tall := false) -> String:
	var nm := "mp_peg_" + key + ("t" if tall else "")
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		var s := 1.45 if tall else 1.0
		p.push(Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([V(0.0, 0.0), V(0.026, 0.0), V(0.027, 0.006), V(0.020, 0.014), V(0.011, 0.034 * s), V(0.009, 0.056 * s), V(0.015, 0.060 * s), V(0.021, 0.070 * s), V(0.021, 0.080 * s), V(0.014, 0.090 * s), V(0.0, 0.093 * s)]), 14)
		p.pop()
	return nm


## a rake for reaching the middle: its head at the origin, its pole along -z
static func _rake(k: Kit) -> String:
	if not k.has_part("mp_rake"):
		var p := k.part("mp_rake", 40.0)
		p.tube("mp.net", pts([[0, 0, 0], [0, 0.0, -1.6], [0, 0.0, -4.4]]), PackedFloat32Array([0.011, 0.013, 0.016]), 8, true)
		p.bx("mp.brass", -0.16, -0.022, -0.012, 0.16, 0.022, 0.010, 0.004)
		p.bx("c.felt", -0.16, -0.026, 0.008, 0.16, 0.024, 0.016, 0.003)
		p.tube("mp.brass", pts([[-0.10, 0, 0], [0, 0, -0.14], [0.10, 0, 0]]), 0.005, 6)
	return "mp_rake"


## a map on its roll (part), lying along z
static func roll(k: Kit, j: int) -> String:
	var nm := "mp_roll%d" % j
	if not k.has_part(nm):
		var p := k.part(nm, 22.0)
		var r: float = [0.040, 0.052, 0.032][j]
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("m.parch", PackedVector2Array([V(r * 0.25, 0.012), V(r, 0.0), V(r, 0.30)]), 9)
		p.lathe(["mp.m0", "mp.m3", "mp.m6"][j], PackedVector2Array([V(0.0, -0.016), V(r * 0.30, -0.012), V(r * 0.26, 0.02)]), 7)
		p.pop()
	return nm


static func _dress_map(k: Kit, z: Variant) -> void:
	var f: PackedFloat32Array = z.get_meta("country")
	# pegs. They stand where something is going on, and most of it goes on by the water
	var n := 0
	var j := 0
	while n < 64 and j < 900:
		j += 1
		var az := 360.0 * rnd(j, 3.0)
		var rr: float = [0.42, 0.40, 0.58, 0.70, 0.76, 0.36, 0.64][j % 7] + 0.05 * (rnd(j, 5.0) - 0.5)
		var p := S.pol(rr * MR, az)
		var y := _stands(f, p.x, p.z)
		if y < MTOP + BOARDS + 0.01 or y > MTOP + 0.42:
			continue
		var some := rnd(floorf(az / 40.0), floorf(rr * 6.0))      # (some parts of it have been let alone)
		if some < 0.38:
			continue
		var key := "mp.m%d" % int(fposmod(some * 37.0 + float(j % 3) * float(some > 0.7), 8.0))
		k.put(peg(k, key, j % 11 == 0), Transform3D(Basis(Vector3.UP, j), Vector3(MC.x + p.x, y, MC.y + p.z)))
		n += 1
		if some > 0.8:      # two or three together, of one colour
			for g in 2:
				var q := p + Vector3(0.075 * cos(j + g * 2.0), 0, 0.075 * sin(j + g * 2.0))
				k.put(peg(k, key), k.at(Vector3(MC.x + q.x, _stands(f, q.x, q.z), MC.y + q.z)))
	# and one, of a ninth colour, where nobody has reached with a rake: it stands in the mouth of the mountain
	k.put(peg(k, "g.blue", true), k.at(Vector3(MC.x, _stands(f, 0.0, 0.0), MC.y)))
	# the rakes: three across the lip, the others on the wall
	for q: Array in [[212.0, 0.30, 9.0], [38.0, 0.60, -14.0], [118.0, 0.55, 10.0]]:
		var lip := S.pol(MR + 0.10, q[0], MTOP + 0.165)
		var h := S.pol(MR * float(q[1]), float(q[0]) + float(q[2]))
		h.y = _stands(f, h.x, h.z) + 0.028
		var out := Vector3(lip.x - h.x, 0, lip.z - h.z)
		var l := out.length()
		out /= l
		var up := (lip.y - h.y) / l      # (it lies over the highest of what it goes across)
		for g in range(3, 40):
			var d := l * g / 40.0
			up = maxf(up, (_stands(f, h.x + out.x * d, h.z + out.z * d) + 0.018 - h.y) / d)
		var dir := (out + Vector3(0, up, 0)).normalized()
		var side := Vector3.UP.cross(-dir).normalized()
		k.put(_rake(k), Transform3D(Basis(side, (-dir).cross(side).normalized(), -dir), Vector3(MC.x, 0, MC.y) + h))
		var pole := PackedVector3Array()      # (its end stands out over the way round: one walks round that)
		for t: float in [l + 0.10, 4.42]:
			for e: float in [-0.04, 0.04]:
				var w := Vector3(MC.x, 0, MC.y) + h + dir * t + side * e
				pole.append(w + Vector3(0, 0.03, 0))
				pole.append(w - Vector3(0, 0.55, 0))
		k.sol_hull(pole)
	for g in 5:      # the others lie on pegs along the south wall
		var y := 1.18 + 0.135 * g
		k.put(_rake(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, PI * 0.5), Vector3(27.35 - 0.22 * (g % 2), y, RZ1 - 0.19)))
		for x: float in [23.6, 26.4]:
			k.tube("mp.brass", Kit.bend(pts([[x, y - 0.03, RZ1 - 0.10], [x, y - 0.03, RZ1 - 0.235], [x, y + 0.02, RZ1 - 0.235]]), 0.02, 2), 0.006, 6, true)
	# at the lip: trays with eight hollows, slips, a glass
	for q: Array in [[270.0 - 26.0, 0], [62.0, 1], [152.0, 2], [330.0, 3]]:
		var p := S.pol(MR + 0.10, q[0], MTOP + 0.152)
		k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(float(q[0]))), Vector3(MC.x + p.x, p.y, MC.y + p.z)))
		k.bx("mp.net", -0.34, 0.0, -0.075, 0.34, 0.030, 0.075, 0.006, "b")
		for g in 8:
			var x := -0.29 + 0.083 * g
			k.bx("ra.slate", x - 0.032, 0.0302, -0.055, x + 0.032, 0.0312, 0.055, 0.0, "b")
			for h in 1 + (g * 3 + int(q[1])) % 4:
				k.put(peg(k, "mp.m%d" % g), Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, h * 1.0), Vector3(x + 0.028, 0.042 + 0.012 * (h % 2), -0.040 + 0.030 * h)).scaled_local(Vector3.ONE * 0.62))
		k.pop()
	# six stools with a low back round it, none opposite another
	for q: Array in [[238.0, 0.3], [262.0, -0.2], [40.0, 0.1], [77.0, -0.4], [131.0, 0.2], [172.0, 0.0]]:
		var p := S.pol(MR + 0.72, q[0])
		k.put(_chair(k), k.at(Vector3(MC.x + p.x, 0, MC.y + p.z), P.face(float(q[0]) + 180.0) + float(q[1])))
		k.sol_cyl(Vector3(MC.x + p.x, 0, MC.y + p.z), 0.21, 0.80)
	# BEASTS and PEOPLES: two shelves by the way in, and what has been put down between them
	for q: Array in [[-2.30, 2.0, 1, 0], [1.05, 2.1, 5, 1]]:
		k.push(k.at(Vector3(10.4, 0, q[0]), PI * 0.5))
		P.bookcase(k, q[1], 2.55, {"key": "mp.net", "d": 0.36, "seed": q[2], "books": "m.books" if int(q[3]) == 0 else "m.booksb"})
		k.push(k.at(Vector3(0, 2.49, 0.41)))
		k.lathe_z("mp.brass", Vector3(0, -0.02, 0.0), 0.10, 0.012, 24)
		k.put(P.sigil(k, 4 + 5 * int(q[3]), "ra.black", false), Transform3D(Basis.from_scale(Vector3.ONE * 0.075), Vector3(0, -0.02, 0.013)))
		k.pop()
		k.pop()
	k.bx("sb.sheet", 10.55, 0.0, -0.98, 11.15, 0.006, -0.30, 0.002, "b")
	k.bx("m.parch", 10.70, 0.006, -0.80, 10.99, 0.030, -0.44, 0.003, "b")
	k.bx("si.card", 10.705, 0.030, -0.795, 10.985, 0.0315, -0.445)
	for g in 5:
		k.bx("m.bark" if g % 2 == 0 else "m.parch", 10.755 + 0.030 * g, 0.032, -0.70, 10.785 + 0.030 * g, 0.0345, -0.54)
	# racks for the rolled ones, on the gallery: slats that cross as the vault's do
	for g: float in [-1.0, 1.0]:
		var zz := RZ0 if g < 0.0 else RZ1
		for q: Array in [[10.55, 15.05], [15.40, 20.05], [20.35, 25.00], [25.35, 29.85]]:
			_lattice(k, q[0], q[1], MGY + 0.10, MSP - 0.08, zz, -g, int(float(q[0])) + (50 if g > 0.0 else 0))
	# over the arch: what the country looks like from the side, sawn through eleven times
	for i in 11:
		var zf := -5.0 + 1.0 * i
		var hw := sqrt(maxf(MR * MR - zf * zf, 0.0)) * 0.98
		var poly := PackedVector2Array([V(-hw * 0.72, 0.0)])
		poly = PackedVector2Array([V(hw * 0.72, 0.0), V(-hw * 0.72, 0.0)])
		for g in 73:
			var x := lerpf(-hw, hw, g / 72.0)
			poly.append(V(x * 0.72, 0.030 + 0.52 * (_stands(f, x, zf) - MTOP)))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(10.4, 6.20 - 0.262 * i, MC.y)))
		P.slab(k, "mp.m2" if i == 5 else "dr.wood", poly, 0.03 + 0.012 * i, 0.055 + 0.012 * i)
		for e: float in [-0.55, 0.55]:
			k.lathe_z("mp.brass", Vector3(e * hw, 0.015, 0.02), 0.008, 0.055 + 0.012 * i, 8)
		k.pop()
	# across the room: shelves either side of the way to the makers
	for q: Array in [[-0.75, 2.9, 3], [9.0, 3.2, 8]]:
		k.push(k.at(Vector3(30.0, 0, q[0]), -PI * 0.5))
		P.bookcase(k, q[1], 2.60, {"key": "mp.net", "d": 0.40, "seed": q[2]})
		k.pop()
	# in the corner it is mended: a bench, a saw as fine as a hair, and a piece of coast that is out
	var bn := Vector3(28.55, 0, 11.35)
	k.put(P.table(k, 2.0, 0.72, {"key": "mp.net", "h": 0.88}), k.at(bn, PI))
	k.sol_box(bn.x - 1.0, 0.0, bn.z - 0.36, bn.x + 1.0, 0.88, bn.z + 0.36)
	for q: Array in [[0.30, 0.0, 0.46, 0.26, 2.0], [0.36, 0.030, 0.36, 0.20, 5.0], [0.33, 0.060, 0.24, 0.15, 9.0], [-0.62, 0.0, 0.30, 0.22, 14.0]]:
		var poly := PackedVector2Array()
		for h in 30:
			var a := TAU * h / 30.0
			var rr := 1.0 + 0.16 * sin(a * 3.0 + float(q[4])) + 0.09 * sin(a * 7.0 + float(q[4]) * 2.0) + 0.05 * sin(a * 13.0)
			poly.append(V(bn.x + float(q[0]) + cos(a) * float(q[2]) * rr, bn.z + 0.02 + sin(a) * float(q[3]) * rr))
		k.prism("dr.wood" if float(q[4]) > 1.0 else "mp.table", poly, 0.881 + float(q[1]), 0.910 + float(q[1]), {"bot": false})
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(bn.x - 0.58, 0.918, bn.z + 0.02)))
	k.tube("mp.iron", Kit.bend(pts([[-0.10, 0.0, 0], [-0.10, -0.42, 0], [0.10, -0.42, 0], [0.10, 0.0, 0]]), 0.03, 3), 0.005, 6)
	k.tube("st.steel", pts([[-0.10, 0.0, 0], [0.10, 0.0, 0]]), 0.0012, 4)
	k.tube("mp.net", pts([[0.10, 0.0, 0], [0.20, 0.0, 0]]), 0.012, 8, true)
	k.pop()
	var dust := PackedVector2Array()
	for h in 22:
		var a := TAU * h / 22.0
		dust.append(V(bn.x - 0.50 + cos(a) * (0.34 + 0.08 * sin(a * 3.0)), bn.z - 0.50 + sin(a) * (0.22 + 0.06 * sin(a * 5.0 + 1.0))))
	k.flat("sw.sand", dust, 0.004)
	k.put(P.desk_lamp(k), k.at(bn + Vector3(-0.86, 0.88, 0.12), PI + 0.7))
	z.spot(bn + Vector3(-0.78, 1.26, 0.04), bn + Vector3(-0.35, 0.88, 0.0), AMBER, 0.85, 2.2, 60.0, {"att": 1.0, "edge": 0.8, "gi": 0.5, "fog": 0.0})
	for g in 7:      # boards that have not been sawn yet
		k.bx("dr.wood", 29.72 - 0.035 * g, 0.0, 9.9 - 0.02 * g, 29.748 - 0.035 * g, 1.55 - 0.05 * (g % 3), 10.75 + 0.03 * (g % 2), 0.002, "b")
	k.sol_box(29.44, 0.0, 9.8, 29.8, 1.6, 10.85)
	# a cupboard under the stair, and a coat over the newel
	for g in 3:
		var zz := 8.35 + 0.62 * g
		k.bx("mp.net", 11.672, 0.12, zz - 0.27, 11.690, 1.02 + 0.42 * g, zz + 0.27, 0.006, "w")
		k.ball("mp.brass", Vector3(11.70, 0.72, zz - 0.20), 0.016, 8)
	# THE PEG ONE MAY MOVE
	var here := Vector2(-5.02, 0.92)
	var there := Vector2(-4.62, 1.55)
	var a := Vector3(MC.x + here.x, _stands(f, here.x, here.y), MC.y + here.y)
	var b := Vector3(MC.x + there.x, _stands(f, there.x, there.y), MC.y + there.y)
	var pk := Kit.new()
	pk.put(peg(pk, "mp.m1", true), Transform3D.IDENTITY)
	var mv: Node3D = z.mover("Peg", pk, k.at(a))
	var st := {"u": 0.0, "to": 0.0, "n": 0}
	var host: Node = z.host
	var at := Vector3(14.02, MTOP + 0.35, a.z + 0.15)
	z.use(at, "Move the peg", func(_c: Dictionary) -> bool:
		st["to"] = 1.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "wood", z.transform * a, 0.3)
		host.call("toast", "Yellow", ["*It was by the lake*, says a clerk, who has not looked up. *Since Manḍē.*", "*By the lake*, says the clerk.", "The clerk has stopped writing, and waits."][mini(int(st["n"]) - 1, 2)], 6.0)
		return true, {"id": "peg", "name": "A yellow peg", "sub": "It stands by a lake, within reach", "reach": 2.0, "toward": a, "when": func() -> bool: return float(st["to"]) < 0.5, "box": [a.x - 0.06, a.y, a.z - 0.06, a.x + 0.06, a.y + 0.16, a.z + 0.06]})
	z.use(at, "Put it back", func(_c: Dictionary) -> bool:
		st["to"] = 0.0
		host.call("sound", "wood", z.transform * a, 0.3)
		host.call("toast", "Yellow", ["*A little further north*, says the clerk.\n\nThen: *Thank you.*", "*North*, says the clerk."][mini(int(st["n"]) - 1, 1)], 6.0)
		return true, {"id": "peg2", "name": "A yellow peg", "sub": "It stood by the lake", "reach": 2.0, "toward": b, "when": func() -> bool: return float(st["to"]) > 0.5, "box": [b.x - 0.06, b.y, b.z - 0.06, b.x + 0.06, b.y + 0.16, b.z + 0.06]})
	z.tick(func(dt: float) -> void:
		if is_equal_approx(float(st["u"]), float(st["to"])):
			return
		st["u"] = move_toward(float(st["u"]), float(st["to"]), dt * 1.6)
		var u := smoothstep(0.0, 1.0, float(st["u"]))
		mv.position = a.lerp(b, u) + Vector3(0, 0.14 * sin(PI * u), 0))


## slats that cross, a hand deep, and rolls in what they leave
static func _lattice(k: Kit, x0: float, x1: float, y0: float, y1: float, zz: float, toward: float, seed_: int) -> void:
	var d := 0.27
	k.push(Transform3D(Basis(Vector3.UP, 0.0 if toward > 0.0 else PI), Vector3((x0 + x1) * 0.5, 0, zz)))
	var hw := (x1 - x0) * 0.5
	k.bx("mp.net", -hw, y0 - 0.05, 0.0, hw, y0, d + 0.02, 0.006, "n")
	k.bx("mp.net", -hw, y1, 0.0, hw, y1 + 0.05, d + 0.03, 0.006, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("mp.net", minf(e * hw, e * (hw - 0.04)), y0, 0.0, maxf(e * hw, e * (hw - 0.04)), y1, d + 0.01, 0.005, "n")
	var h := y1 - y0
	var c := h / 5.0      # (half a cell)
	var nx := roundi((hw * 2.0 - 0.08) / (2.0 * c))
	var cw := (hw * 2.0 - 0.08) / nx
	# every slat from edge to edge, as far as the frame lets it
	for g: float in [-1.0, 1.0]:
		for i in range(-4, nx + 5):
			var xa := -hw + 0.04 + cw * i
			var a := Vector2(xa, y0)
			var b := Vector2(xa + g * h * cw / (2.0 * c), y1)
			var lo := -hw + 0.04
			var hi := hw - 0.04
			for side in 2:      # (cut off at the sides)
				var p := a if side == 0 else b
				var q := b if side == 0 else a
				if p.x < lo:
					if q.x <= lo:
						p = Vector2.INF
					else:
						p = p.lerp(q, (lo - p.x) / (q.x - p.x))
				elif p.x > hi:
					if q.x >= hi:
						p = Vector2.INF
					else:
						p = p.lerp(q, (hi - p.x) / (q.x - p.x))
				if side == 0:
					a = p
				else:
					b = p
				if p == Vector2.INF:
					break
			if a == Vector2.INF or b == Vector2.INF or a.distance_to(b) < 0.06:
				continue
			var m := (a + b) * 0.5
			var ang := atan2(b.y - a.y, b.x - a.x)
			k.push(Transform3D(Basis(Vector3.BACK, ang), Vector3(m.x, m.y, 0)))
			var l := a.distance_to(b) * 0.5
			k.bx("mp.net", -l, -0.007, 0.0, l, 0.007, d - (0.0 if g > 0.0 else 0.006), 0.002, "new")
			k.pop()
	# (what is in them lies in the lower corner of each)
	for i in nx * 2 + 1:
		for j in 5:
			var cx := -hw + 0.04 + cw * 0.5 * i
			var cy := y0 + c * j
			if (i + j) % 2 == 1 or absf(cx) > hw - 0.16:
				continue
			var full := rnd(i + seed_, j)
			if full < 0.22:
				continue
			for q: Array in [[0.0, 0.075, 0], [-0.075, 0.150, 1], [0.072, 0.148, 2], [0.0, 0.225, 0], [-0.135, 0.222, 2], [0.13, 0.226, 1], [-0.07, 0.300, 0]].slice(0, 1 + int(full * 6.9) if j < 4 else 2):
				var w := (int(q[2]) + i + j) % 3
				k.put(roll(k, w), Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, i * 1.0), Vector3(cx + float(q[0]), cy + float(q[1]) + 0.01, d + 0.02 + 0.05 * rnd(i * 3.0 + j, seed_ + float(q[1]) * 10.0))))
	k.sol_box(-hw, y0 - 0.1, 0.0, hw, y1 + 0.1, d + 0.03)
	k.pop()




# ------------------------------------------------------------------ THE MAP MAKERS
const EASELS := [[34.3, -1.25, 0.14, 0, 1.05, 0.62], [38.7, -1.75, -0.22, 1, 0.84, 0.58], [42.35, 0.75, -1.38, 0, 1.0, 0.66], [33.75, 8.0, 0.95, 1, 0.80, 0.60], [36.4, 9.75, 0.10, 2, 1.30, 0.70], [40.9, 6.85, -0.42, 0, 1.10, 0.64]]      # x, z, how it is turned, which of three, its sheet


static func shed(t: float) -> float:      # the underside of a shell, from the glass (0) down to the next gutter (1)
	return 4.58 - 1.62 * pow(t, 1.75)


## a roof like a saw: four white shells, each open to the north
static func _draw(k: Kit, z: Variant) -> void:
	var x0 := DX0
	var x1 := DX1
	var c := V(37.7, RZM)
	k.flat("dr.floor", R(x0, RZ0, x1, RZ1), 0.0)
	k.sol_floor(R(x0 - 1.4, RZ0, x1, RZ1), 0.0, 0.5)
	var n := M.Flat.new(V(x0, RZ0), V(x1, RZ0), c)
	var s := M.Flat.new(V(x1, RZ1), V(x0, RZ1), c)
	var w := M.Flat.new(V(x0, RZ0), V(x0, RZ1), c)
	var e := M.Flat.new(V(x1, RZ0), V(x1, RZ1), c)
	M.wall(k, "dr.wall", n, 0.4, 0.0, 3.02, [])
	M.wall(k, "dr.wall", s, 0.4, 0.0, 3.02, [])
	M.wall(k, "dr.wall", w, 0.02, 0.0, 4.62, [{"s": 4.0 - RZ0, "w": 1.6, "h": 2.6, "rise": 1.4, "y": 0.0, "deep": 0.004, "nosill": true, "trim": ["dr.beam", 0.13, 0.05]}], {"solid": false})
	M.wall(k, "dr.wall", e, 0.4, 0.0, 4.62, [])
	for q: Array in [[n, []], [s, []], [e, []], [w, [V(6.42, 8.38)]]]:
		P.mould(k, "dr.wood", q[0], 0.0, P.skirting(0.22, 0.03), q[1])
		P.mould(k, "dr.beam", q[0], 2.30, P.rail(0.06, 0.035), q[1])
	for j in 4:
		var za := RZ0 + DBAY * j
		var zb := za + DBAY
		# the glass, and its bars
		k.quad("dr.sky", Vector3(x0, 3.0, za + 0.09), Vector3(x1, 3.0, za + 0.09), Vector3(x1, 4.56, za + 0.09), Vector3(x0, 4.56, za + 0.09), Vector3.BACK)
		for i in 15:
			var x := lerpf(x0 + 0.02, x1 - 0.02, i / 14.0)
			k.bx("dr.beam", x - (0.028 if i % 7 == 0 else 0.014), 3.0, za + 0.09, x + (0.028 if i % 7 == 0 else 0.014), 4.58, za + 0.15, 0.004, "n")
		if j == 0:      # (the first of them stands on the wall: on a sill)
			k.bx("dr.beam", x0, 2.95, za - 0.01, x1, 3.022, za + 0.18, 0.010, "new")
		k.bx("dr.beam", x0, 3.72, za + 0.09, x1, 3.75, za + 0.14, 0.0, "new")
		k.bx("dr.beam", x0, 4.50, za, x1, 4.62, za + 0.20, 0.01, "nwet")
		# the shell
		var acc := 0.0
		var m := 14
		for i in m:
			var t0 := float(i) / m
			var t1 := float(i + 1) / m
			var A := Vector2(lerpf(za + 0.16, zb, t0), shed(t0))
			var B := Vector2(lerpf(za + 0.16, zb, t1), shed(t1))
			var n0 := _down(t0)
			var n1 := _down(t1)
			var l := A.distance_to(B)
			for g in 4:
				var xa := lerpf(x0, x1, g / 4.0)
				var xb := lerpf(x0, x1, (g + 1) / 4.0)
				M.q4(k, "dr.shell", [Vector3(xa, A.y, A.x), Vector3(xb, A.y, A.x), Vector3(xb, B.y, B.x), Vector3(xa, B.y, B.x)], [n0, n0, n1, n1], [V(xa, acc), V(xb, acc), V(xb, acc + l), V(xa, acc + l)])
			acc += l
		for i in 5:      # its ribs, thin
			var x := lerpf(x0, x1, i / 4.0)
			var path := PackedVector3Array()
			for g in 13:
				var t := g / 12.0
				path.append(Vector3(clampf(x, x0 + 0.04, x1 - 0.04), shed(t) - 0.03, lerpf(za + 0.18, zb - 0.02, t)))
			k.tube("dr.beam", path, 0.042, 6)
		# the beam between two of them; what is under it is hung from it
		if j < 3:
			k.bx("dr.beam", x0, 2.58, zb - 0.16, x1, 3.02, zb + 0.10, 0.015, "ew")
			k.tube("mp.iron", pts([[x0 + 0.3, 2.58, zb - 0.03], [37.7 - 2.0, 2.36, zb - 0.03], [37.7 + 2.0, 2.36, zb - 0.03], [x1 - 0.3, 2.58, zb - 0.03]]), 0.011, 6)
			for x: float in [35.7, 39.7]:
				k.tube("mp.iron", pts([[x, 2.36, zb - 0.03], [x, 2.60, zb - 0.03]]), 0.016, 6)
			for x: float in [x0, x1]:      # corbels in the end walls
				var d := 1.0 if x < 35.0 else -1.0
				k.push(Transform3D(Basis(Vector3.UP, 0.0 if d > 0.0 else PI), Vector3(x, 2.58, zb - 0.03)))
				P.slab(k, "dr.beam", PackedVector2Array([V(0, 0), V(0, -0.46), V(0.06, -0.42), V(0.18, -0.20), V(0.42, -0.05), V(0.42, 0)]), -0.09, 0.09)
				k.pop()
		z.lit(z.area(Vector3(37.7, 3.78, za + 0.20), Vector3(0, -0.42, 1.0), 11.6, 1.3, DAYC, 0.62, 8.0, {"fog": 0.7, "gi": 1.0, "att": 1.0}), "day", 0.035)
	z.bounce(Vector3(37.7, 2.2, RZM), Vector3(13.4, 5.4, 16.2), {"energy": 1.05, "prop": 0.55, "more": true, "without": ["m.brass", "m.brassl", "m.gilt", "mp.brass", "mp.iron", "m.iron", "m.parch", "dr.sky"]})
	z.probe(Vector3(37.7, 2.3, RZM), Vector3(12.6, 4.6, 15.4), {"off": Vector3(-1.0, -0.4, 0.6), "far": 26.0})
	_makers(k, z)


static func _down(t: float) -> Vector3:
	return -Vector3(0, DBAY - 0.16, 1.62 * 1.75 * pow(maxf(t, 1e-4), 0.75)).normalized()


## a table whose top can be set at a slope (part): its foot at the origin, whoever works at it stands at +z
static func _easel(k: Kit, j: int) -> String:
	var nm := "dr_easel%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var w: float = [1.55, 1.25, 1.85][j]
	var tilt: float = [0.30, 0.62, 0.18][j]
	for e: float in [-1.0, 1.0]:
		p.bx("dr.wood", e * w * 0.36 - 0.035, 0.0, -0.36, e * w * 0.36 + 0.035, 0.07, 0.36, 0.01, "b")
		p.bx("dr.wood", e * w * 0.36 - 0.030, 0.07, -0.05, e * w * 0.36 + 0.030, 0.86, 0.05, 0.008, "bt")
		P.slope(p, "dr.wood", Vector3(e * w * 0.36, 0.07, 0.28), Vector3(e * w * 0.36, 0.62, 0.02), 0.045, 0.05, false)
	p.bx("dr.wood", -w * 0.36, 0.30, -0.025, w * 0.36, 0.38, 0.025, 0.006, "ew")
	p.push(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, 0.90, 0)))
	p.bx("dr.wood", -w * 0.5, -0.018, -0.46, w * 0.5, 0.018, 0.46, 0.005)
	p.bx("dr.beam", -w * 0.5, 0.018, 0.44, w * 0.5, 0.034, 0.46, 0.002)
	p.pop()
	p.lathe_z("mp.brass", Vector3(-w * 0.36 - 0.05, 0.86, 0.0), 0.03, 0.02, 12)
	p.sol_box(-w * 0.5, 0.0, -0.42, w * 0.5, 0.98, 0.42)
	return nm


## a round flask of water before a flame: it brings the light to a point (part). Its foot at the origin, the light falls toward +z
static func _flask(k: Kit) -> String:
	if k.has_part("dr_flask"):
		return "dr_flask"
	var p := k.part("dr_flask", 30.0)
	p.lathe("mp.brass", PackedVector2Array([V(0.0, 0.0), V(0.075, 0.0), V(0.075, 0.010), V(0.018, 0.022), V(0.009, 0.05), V(0.009, 0.30), V(0.0, 0.31)]), 18)
	p.tube("mp.brass", Kit.bend(pts([[0, 0.29, 0], [0, 0.29, 0.10], [0, 0.31, 0.12]]), 0.02, 3), 0.006, 6)
	p.tube("mp.brass", Kit.bend(pts([[0, 0.20, 0], [0, 0.20, -0.11], [0, 0.215, -0.12]]), 0.02, 3), 0.006, 6)
	p.push(p.at(Vector3(0, 0.215, -0.12)))
	p.lathe("mp.brass", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.004), V(0.036, 0.030), V(0.022, 0.040)]), 14)
	p.pop()
	p.push(p.at(Vector3(0, 0.315, 0.12)))
	p.lathe("ra.china", PackedVector2Array([V(0.024, 0.0), V(0.030, 0.012), V(0.024, 0.016)]), 14)
	p.lathe("dr.globe", PackedVector2Array([V(0.0, 0.004), V(0.030, 0.012), V(0.058, 0.036), V(0.071, 0.072), V(0.064, 0.108), V(0.040, 0.132), V(0.018, 0.142), V(0.014, 0.165), V(0.018, 0.168)]), 24)
	p.lathe("dr.wood", PackedVector2Array([V(0.0, 0.160), V(0.013, 0.160), V(0.015, 0.182), V(0.0, 0.184)]), 10)
	p.pop()
	return "dr_flask"


## a flask on a table: the flame, the glass, and where the light falls
static func _spark(k: Kit, z: Variant, at: Vector3, to: Vector3, e := 1.5) -> void:
	var d := to - at
	var yaw := atan2(d.x, d.z)
	k.put(_flask(k), k.at(at, yaw))
	var b := Basis(Vector3.UP, yaw)
	k.put(P.flame(k, 0.020, 0.056), k.at(at + b * Vector3(0, 0.25, -0.12), yaw))
	z.spot(at + b * Vector3(0, 0.39, 0.21), to, Color(1.0, 0.78, 0.50), e, 2.4, 17.0, {"att": 0.7, "edge": 0.5, "gi": 0.8, "fog": 0.3})
	z.omni(at + b * Vector3(0, 0.34, -0.14), Color(1.0, 0.68, 0.36), 0.40, 2.6, {"att": 1.3, "gi": 0.4, "fog": 0.2})


## strokes of ink on a sheet: from a to b on the plane of the frame (z up out of it)
static func _ink(k: Kit, a: Vector2, b: Vector2, w := 0.003) -> void:
	var d := (b - a).normalized() * w * 0.5
	var n := V(-d.y, d.x)
	k.face("m.lack", PackedVector3Array([Vector3(a.x - d.x + n.x, a.y - d.y + n.y, 0.0), Vector3(b.x + d.x + n.x, b.y + d.y + n.y, 0.0), Vector3(b.x + d.x - n.x, b.y + d.y - n.y, 0.0), Vector3(a.x - d.x - n.x, a.y - d.y - n.y, 0.0)]), Vector3.BACK)


static func _makers(k: Kit, z: Variant) -> void:
	# six tables that slope, and nobody has set his as another has
	var tilt: Array = [0.30, 0.62, 0.18]
	for q: Array in EASELS:
		var kind: int = q[3]
		var t := k.at(Vector3(q[0], 0, q[1]), q[2])
		k.put(_easel(k, kind), t)
		k.push(t)
		k.push(Transform3D(Basis(Vector3.RIGHT, tilt[kind]), Vector3(0, 0.90, 0)))
		var w: float = q[4]
		var h: float = q[5]
		k.panel("dr.map", Vector3(-w * 0.5, 0.0195, h * 0.5), Vector3(w * 0.5, 0.0195, h * 0.5), Vector3(w * 0.5, 0.0195, -h * 0.5), Vector3(-w * 0.5, 0.0195, -h * 0.5), Vector3.UP)
		k.tube("dr.wood", pts([[w * 0.24, 0.025, 0.20], [w * 0.24 + 0.16, 0.025, 0.12]]), 0.0036, 6, true)
		k.bx("mp.brass", -w * 0.20, 0.0195, 0.02, -w * 0.20 + 0.30, 0.0215, 0.035)
		k.pop()
		k.pop()
		var b := t.basis
		var o := t.origin
		k.put(P.stool(k, "dr.wood"), k.at(o + b * Vector3(0.05, 0, 0.86), float(q[2]) + 0.3))
		k.sol_cyl(o + b * Vector3(0.05, 0, 0.86), 0.17, 0.455)
		# a small stand of its own for the light
		var sd := o + b * Vector3(float([1.0, 0.86, 1.16][kind]), 0, -0.10)
		k.push(k.at(sd))
		k.lathe("dr.wood", PackedVector2Array([V(0.0, 0.0), V(0.17, 0.0), V(0.17, 0.03), V(0.03, 0.06), V(0.024, 0.98), V(0.15, 1.00), V(0.15, 1.02), V(0.0, 1.02)]), 18)
		k.pop()
		k.sol_cyl(sd, 0.15, 1.0)
		_spark(k, z, sd + Vector3(0, 1.02, 0), o + b * Vector3(0.05, 0.92, 0.06))
	# THE SHEET: a table for four, and on it one map; it is white in the middle
	var lt := Vector3(37.9, 0, 3.55)
	k.put(P.table(k, 4.3, 1.75, {"key": "dr.wood"}), k.at(lt))
	k.sol_box(lt.x - 2.15, 0.0, lt.z - 0.87, lt.x + 2.15, 0.76, lt.z + 0.87)
	k.push(k.at(lt + Vector3(-0.10, 0.764, 0.0), 0.02))
	k.panel("dr.mapb", Vector3(-1.32, 0, 0.75), Vector3(1.32, 0, 0.75), Vector3(1.32, 0, -0.75), Vector3(-1.32, 0, -0.75), Vector3.UP)
	for g: Array in [[-1.24, -0.68], [1.24, -0.66], [-1.22, 0.68], [1.23, 0.67], [0.30, 0.69]]:
		k.ball("ra.slate" if g[0] < 0.5 else "m.white", Vector3(g[0], 0.022, g[1]), 0.036, 12, 0.62)
	k.pop()
	_spark(k, z, lt + Vector3(-1.86, 0.76, -0.55), lt + Vector3(-0.55, 0.76, 0.0), 1.8)
	_spark(k, z, lt + Vector3(1.86, 0.76, 0.40), lt + Vector3(0.42, 0.76, -0.02), 1.8)
	k.push(k.at(lt + Vector3(1.62, 0.765, -0.42), 0.3))      # pens, and a pair of dividers that has been stood on its points
	k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.044, 0.09), V(0.040, 0.10), V(0.036, 0.09), V(0.0, 0.03)]), 14)
	for g in 6:
		var a := g * 1.05
		k.tube("dr.wood", pts([[cos(a) * 0.012, 0.03, sin(a) * 0.012], [cos(a) * 0.050, 0.20 + 0.02 * (g % 3), sin(a) * 0.050]]), 0.0034, 5, true)
	k.pop()
	k.push(k.at(lt + Vector3(0.10, 0.766, 0.10), 0.7))
	for e: float in [-1.0, 1.0]:
		k.tube("mp.brass", pts([[0, 0.17, 0], [e * 0.018, 0.10, 0], [e * 0.045, 0.0, 0]]), PackedFloat32Array([0.006, 0.005, 0.0012]), 6)
	k.ball("mp.brass", Vector3(0, 0.175, 0), 0.011, 8)
	k.pop()
	# the other light: a table of glass with a lamp in it, and a sheet that has been pricked with a pin
	var gt := Vector3(42.55, 0, 10.35)
	k.push(k.at(gt, -PI * 0.5))
	k.bx("dr.beam", -0.80, 0.0, -0.46, 0.80, 0.80, 0.46, 0.012, "bt")
	k.bx("dr.beam", -0.86, 0.80, -0.52, -0.74, 0.86, 0.52, 0.008, "")
	k.bx("dr.beam", 0.74, 0.80, -0.52, 0.86, 0.86, 0.52, 0.008, "")
	k.bx("dr.beam", -0.74, 0.80, -0.52, 0.74, 0.86, -0.42, 0.008, "")
	k.bx("dr.beam", -0.74, 0.80, 0.42, 0.74, 0.86, 0.52, 0.008, "")
	k.quad("ra.dial", Vector3(-0.74, 0.850, -0.42), Vector3(0.74, 0.850, -0.42), Vector3(0.74, 0.850, 0.42), Vector3(-0.74, 0.850, 0.42), Vector3.UP)
	k.panel("dr.mapp", Vector3(-0.60, 0.8535, 0.38), Vector3(0.52, 0.8535, 0.38), Vector3(0.52, 0.8535, -0.38), Vector3(-0.60, 0.8535, -0.38), Vector3.UP)
	k.sol_box(-0.86, 0.0, -0.52, 0.86, 0.86, 0.52)
	k.pop()
	z.omni(gt + Vector3(-0.1, 1.12, 0.0), Color(1.0, 0.76, 0.46), 0.8, 2.8, {"att": 1.2, "gi": 0.6, "fog": 0.3})
	# chests of shallow drawers along the south wall; and on them what is being bound
	for q: Array in [[38.5, 1.5, 0.92], [40.05, 1.5, 0.92], [35.0, 1.3, 1.20]]:
		var hw := float(q[1]) * 0.5
		k.push(k.at(Vector3(q[0], 0, RZ1 - 0.04), PI))
		var h: float = q[2]
		k.bx("dr.wood", -hw, 0.0, 0.0, hw, h, 0.94, 0.008, "bn")
		var m := roundi((h - 0.14) / 0.098)
		for g in m:
			var y := 0.10 + (h - 0.14) * g / m
			k.bx("dr.wood", -hw + 0.03, y + 0.005, 0.938, hw - 0.03, y + (h - 0.14) / m - 0.005, 0.952, 0.004, "n")
			for e: float in [-0.5, 0.5]:
				k.bx("mp.brass", e * hw - 0.05, y + 0.030, 0.950, e * hw + 0.05, y + 0.044, 0.966, 0.003, "n")
		k.sol_box(-hw, 0.0, 0.0, hw, h, 0.95)
		k.pop()
	for g in 5:
		k.push(k.at(Vector3(38.15 + 0.02 * g, 0.922 + 0.0025 * g, 11.45), 0.06 * sin(g * 2.0)))
		k.bx("si.card", -0.46, 0.0, -0.30, 0.46, 0.002, 0.30)
		k.pop()
	for g in 4:
		k.put(roll(k, g % 3), Transform3D(Basis(Vector3.UP, 1.4 + 0.1 * g), Vector3(39.9 + 0.02 * g, 0.965 + 0.0 * g, 11.28 + 0.11 * g)))
	# on the south wall two drawings that are not of any country: a stool with three legs, and a room somebody has dreamed. Its measures are beside it
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(42.55, 1.05, RZ1 - 0.012)))
	k.bx("si.card", -0.36, 0.0, -0.012, 0.36, 0.98, 0.004, 0.0, "n")
	k.push(k.at(Vector3(0, 0.30, 0.0052)))
	for v: Array in [[-0.17, 0.30, 0.17, 0.30], [-0.17, 0.27, 0.17, 0.27], [-0.17, 0.27, -0.17, 0.30], [0.17, 0.27, 0.17, 0.30], [-0.13, 0.27, -0.19, 0.0], [-0.11, 0.27, -0.165, 0.0], [0.13, 0.27, 0.19, 0.0], [0.11, 0.27, 0.165, 0.0], [-0.012, 0.27, -0.016, -0.02], [0.012, 0.27, 0.016, -0.02], [-0.155, 0.10, 0.155, 0.10]]:
		_ink(k, V(v[0], v[1]), V(v[2], v[3]), 0.0035)
	for g in 24:
		var a := TAU * g / 24.0
		var b := TAU * (g + 1) / 24.0
		_ink(k, V(cos(a) * 0.17, 0.50 + sin(a) * 0.085), V(cos(b) * 0.17, 0.50 + sin(b) * 0.085), 0.003)
	_ink(k, V(-0.24, 0.0), V(-0.24, 0.30), 0.0015)
	_ink(k, V(-0.26, 0.0), V(-0.22, 0.0), 0.0015)
	_ink(k, V(-0.26, 0.30), V(-0.22, 0.30), 0.0015)
	k.pop()
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(33.35, 1.0, RZ1 - 0.012)))
	k.bx("si.card", -0.34, 0.0, -0.012, 0.34, 1.02, 0.004, 0.0, "n")
	k.push(k.at(Vector3(0, 0.20, 0.0052)))
	for v: Array in [[-0.185, 0.0, 0.185, 0.0], [0.185, 0.0, 0.185, 0.52], [0.185, 0.52, 0.05, 0.52], [-0.05, 0.52, -0.185, 0.52], [-0.185, 0.52, -0.185, 0.0], [-0.17, 0.40, -0.05, 0.40], [-0.05, 0.40, -0.05, 0.505], [0.10, 0.02, 0.10, 0.10], [0.10, 0.10, 0.17, 0.10]]:
		_ink(k, V(v[0], v[1]), V(v[2], v[3]), 0.005 if absf(float(v[0]) - float(v[2])) > 0.3 or absf(float(v[1]) - float(v[3])) > 0.3 else 0.003)
	for v: Array in [[-0.185, -0.07, 0.185, -0.07], [-0.185, -0.09, -0.185, -0.05], [0.185, -0.09, 0.185, -0.05], [-0.25, 0.0, -0.25, 0.52], [-0.27, 0.0, -0.23, 0.0], [-0.27, 0.52, -0.23, 0.52]]:
		_ink(k, V(v[0], v[1]), V(v[2], v[3]), 0.0016)
	k.pop()
	k.pop()
	# maps on the other walls, and three that have been hung from the iron to dry
	for q: Array in [[44.0, 2.9, 1.9, 1.25, 0.92, -1.0], [44.0, 5.05, 1.5, 1.05, 1.02, -1.0], [44.0, -1.6, 1.4, 1.0, 1.05, -1.0], [31.4, -0.9, 2.3, 1.45, 0.78, 1.0]]:
		var o := Vector3(float(q[0]) + float(q[5]) * 0.02, q[4], q[1])
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * float(q[5])), o))
		var w := float(q[2]) * 0.5
		var h: float = q[3]
		k.panel("dr.map", Vector3(-w, 0, 0.006), Vector3(w, 0, 0.006), Vector3(w, h, 0.006), Vector3(-w, h, 0.006), Vector3.BACK)
		for y: float in [0.0, h]:
			k.tube("dr.beam", pts([[-w - 0.05, y, 0.006], [w + 0.05, y, 0.006]]), 0.013, 7, true)
		k.pop()
	for q: Array in [[41.6, 0.42, 0.70, 0.46], [42.55, 0.42, 0.62, 0.50], [34.4, 8.12, 0.74, 0.48]]:
		k.push(k.at(Vector3(q[0], 0, q[1]), 0.03))
		var w := float(q[2]) * 0.5
		for e: float in [-1.0, 1.0]:
			k.panel("dr.map", Vector3(-w * e, 2.40 - float(q[3]), 0.002 * e), Vector3(w * e, 2.40 - float(q[3]), 0.002 * e), Vector3(w * e, 2.40, 0.002 * e), Vector3(-w * e, 2.40, 0.002 * e), Vector3(0, 0, e))
		for e: float in [-0.7, 0.7]:
			k.bx("dr.wood", e * w - 0.008, 2.36, -0.010, e * w + 0.008, 2.43, 0.010, 0.002)
		k.pop()
	# colours in shells, on a sill along the north wall
	k.bx("dr.wood", 39.9, 0.94, RZ0, 43.7, 0.98, RZ0 + 0.26, 0.006, "n")
	k.sol_box(39.9, 0.55, RZ0, 43.7, 1.0, RZ0 + 0.26)
	for g in 17:
		var x := 40.08 + 0.21 * g
		k.lathe_at("m.pot", V(x, RZ0 + 0.13 + 0.02 * sin(g * 2.0)), PackedVector2Array([V(0.0, 0.98), V(0.022, 0.98), V(0.046, 1.006), V(0.044, 1.008), V(0.020, 0.992)]), 14)
		k.lathe_at(["mp.m0", "mp.m1", "mp.m3", "sw.sand", "mp.m5", "mp.m6", "ra.slate", "mp.m7"][(g * 3) % 8], V(x, RZ0 + 0.13 + 0.02 * sin(g * 2.0)), PackedVector2Array([V(0.034, 0.9985), V(0.0, 0.9995)]), 12)




# ------------------------------------------------------------------ OTHER PEOPLE'S CLOTHES
const CUTS := {      # half as wide, half as deep: at the shoulder, the chest, the waist, the hem; how deep its folds go; the sleeve: how far down, how wide at the elbow and at the cuff
	"coat": [0.205, 0.075, 0.215, 0.095, 0.195, 0.085, 0.250, 0.120, 0.010, 0.62, 0.062, 0.058],
	"greatcoat": [0.225, 0.085, 0.235, 0.110, 0.225, 0.100, 0.330, 0.150, 0.018, 0.64, 0.070, 0.076],
	"robe": [0.190, 0.060, 0.230, 0.085, 0.260, 0.095, 0.350, 0.130, 0.026, 0.60, 0.100, 0.165],
	"silk": [0.195, 0.065, 0.205, 0.085, 0.180, 0.075, 0.270, 0.120, 0.014, 0.66, 0.080, 0.130],
	"jacket": [0.210, 0.080, 0.225, 0.105, 0.205, 0.095, 0.215, 0.100, 0.006, 0.60, 0.064, 0.060],
	"smock": [0.200, 0.070, 0.240, 0.100, 0.260, 0.110, 0.290, 0.120, 0.016, 0.42, 0.080, 0.092],
	"wrap": [0.150, 0.045, 0.185, 0.070, 0.210, 0.085, 0.240, 0.095, 0.020, 0.0, 0.0, 0.0],
	"shawl": [0.050, 0.045, 0.105, 0.085, 0.140, 0.100, 0.175, 0.110, 0.034, 0.0, 0.0, 0.0],
}


## something to wear, on its hanger (part): the hook at the origin, its front toward +z. o: l how long
static func garment(k: Kit, cut: String, key: String, trim: String, o := {}) -> String:
	var l: float = o.get("l", 1.2)
	var nm := ("wa_%s_%s_%s_%d" % [cut, key, trim, roundi(l * 100.0)]).replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 32.0)
	var q: Array = CUTS[cut]
	var peg := cut == "shawl"
	if not peg:
		p.tube("m.iron", Kit.bend(pts([[0, -0.055, 0], [0, 0.0, 0], [0.022, 0.018, 0], [0.024, -0.008, 0]]), 0.012, 3), 0.0028, 5)
		p.tube("wa.wood", pts([[-float(q[0]) + 0.02, -0.100, 0], [0.0, -0.052, 0], [float(q[0]) - 0.02, -0.100, 0]]), 0.011, 6, true)
	var fold: float = q[8]
	var n := 26
	var hw := func(s: float) -> float:
		return lerpf(lerpf(q[0], q[2], clampf(s / 0.14, 0.0, 1.0)), lerpf(q[4], q[6], smoothstep(0.42, 1.0, s)), smoothstep(0.14, 0.42, s))
	var hd := func(s: float) -> float:
		return lerpf(lerpf(q[1], q[3], clampf(s / 0.14, 0.0, 1.0)), lerpf(q[5], q[7], smoothstep(0.42, 1.0, s)), smoothstep(0.14, 0.42, s))
	var top := 0.02 if peg else -0.075
	var pt := func(s: float, a: float, out := 0.0) -> Vector3:
		var w: float = hw.call(s)
		var d: float = hd.call(s)
		var c := cos(a)
		var e := sin(a)
		var f := 1.0 + fold / maxf(d, 0.03) * smoothstep(0.22, 1.0, s) * sin(a * (5.0 if cut != "robe" else 7.0) + 0.8 + s * 0.7)
		var y := top - l * s + 0.012 * sin(a * 3.0 + 1.0) * s
		if s < 0.14:      # (the shoulders fall away from the neck)
			y -= 0.055 * pow(absf(c), 1.6) * (1.0 - s / 0.14) if not peg else 0.0
		return Vector3(signf(c) * pow(absf(c), 0.82) * (w * f + out), y, signf(e) * pow(absf(e), 0.90) * (d * f + out))
	var rows: Array = []
	var neck := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		neck.append(Vector3(cos(a) * 0.062, top + (0.018 if not peg else 0.03), sin(a) * 0.050))
	rows.append(neck)
	for s: float in [0.0, 0.05, 0.14, 0.28, 0.42, 0.56, 0.70, 0.85, 1.0]:
		var row := PackedVector3Array()
		for j in n + 1:
			row.append(pt.call(s, TAU * j / n))
		rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	# the edge down its front; a hem; a collar
	var down := func(a0: float, a1: float, s0: float, s1: float, w: float, kk: String) -> void:
		var r: Array = []
		for e: float in [-1.0, 1.0]:
			var row := PackedVector3Array()
			for j in 11:
				var u := j / 10.0
				var a := lerpf(a0, a1, u) + e * w
				row.append(pt.call(lerpf(s0, s1, u), a, 0.0035))
			r.append(row)
		p.sheet(kk, r, false, 1.0, true)
	var girdle := func(s0: float, s1: float, out: float, kk: String) -> void:
		var r: Array = []
		for s: float in [s0, (s0 + s1) * 0.5, s1]:
			var row := PackedVector3Array()
			for j in n + 1:
				row.append(pt.call(s, TAU * j / n, out + (0.004 if s > s0 and s < s1 else 0.0)))
			r.append(row)
		p.sheet(kk, r, true, 1.0, true)
	match cut:
		"coat":
			down.call(PI * 0.5 - 0.10, PI * 0.5 - 0.10, 0.02, 0.99, 0.055, trim)
			girdle.call(0.955, 0.995, 0.0030, trim)
			girdle.call(0.0, 0.035, 0.004, trim)
			for j in 5:
				p.ball("m.brass", pt.call(0.10 + 0.105 * j, PI * 0.5 - 0.10, 0.007), 0.009, 7, 0.8)
		"greatcoat":
			down.call(PI * 0.5 - 0.30, PI * 0.5 - 0.22, 0.03, 0.99, 0.018, trim)
			girdle.call(0.0, 0.055, 0.010, trim)
			girdle.call(0.40, 0.445, 0.007, "wa.hide")
			for j in 5:
				for e: float in [-0.36, 0.20]:
					p.ball("m.brass", pt.call(0.10 + 0.075 * j, PI * 0.5 + e, 0.006), 0.012, 7, 0.7)
		"robe":
			down.call(PI * 0.5 - 0.32, PI * 0.5 + 0.10, 0.0, 0.16, 0.10, trim)
			girdle.call(0.96, 0.995, 0.003, trim)
		"silk":
			down.call(PI * 0.5 + 0.55, PI * 0.5 - 0.75, 0.0, 0.40, 0.12, trim)
			down.call(PI * 0.5 - 0.55, PI * 0.5 + 0.35, 0.0, 0.24, 0.10, trim)
			girdle.call(0.36, 0.47, 0.010, trim)
			girdle.call(0.93, 0.998, 0.003, trim)
		"jacket":
			down.call(PI * 0.5, PI * 0.5, 0.02, 0.98, 0.030, trim)
			girdle.call(0.93, 0.998, 0.004, trim)
			for e: float in [-1.0, 1.0]:      # pockets, that have been used
				var c: Vector3 = pt.call(0.66, PI * 0.5 + e * 0.62, 0.006)
				p.bx(trim, c.x - 0.045, c.y - 0.05, c.z - 0.012, c.x + 0.045, c.y + 0.045, c.z + 0.006, 0.004)
		"smock":
			girdle.call(0.03, 0.10, 0.004, trim)
			girdle.call(0.88, 0.93, 0.003, trim)
			down.call(PI * 0.5, PI * 0.5, 0.04, 0.30, 0.035, trim)
		"wrap":
			for s: float in [0.20, 0.38, 0.56, 0.74, 0.92]:
				girdle.call(s, s + 0.035, 0.002, trim)
	if float(q[9]) > 0.0:
		for e: float in [-1.0, 1.0]:
			var a := Vector3(e * (float(q[0]) - 0.025), top - 0.075, 0.0)
			var sl: float = q[9]
			var path := pts([[a.x, a.y, 0.0], [a.x + e * 0.030, a.y - 0.10, 0.004], [a.x + e * 0.052, a.y - sl * 0.52, 0.018], [a.x + e * 0.046, a.y - sl, 0.045]])
			p.tube(key, path, PackedFloat32Array([0.058, 0.064, q[10], q[11]]), 9)
			var c := path[3]
			p.tube(trim, PackedVector3Array([c + Vector3(0, 0.050, -0.004), c + Vector3(0, -0.003, 0.0)]), PackedFloat32Array([float(q[11]) + 0.004, float(q[11]) + 0.004]), 9)
			p.tube("st.cloth", PackedVector3Array([c + Vector3(0, 0.004, 0), c + Vector3(0, 0.02, 0)]), PackedFloat32Array([float(q[11]) * 0.96, 0.002]), 9)
	return nm


## what goes on one's head there (part)
static func hat(k: Kit, j: int, key: String, trim: String) -> String:
	var nm := ("wa_hat%d_%s" % [j, key]).replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 26.0)
	match j:
		0:      # a brim against the sun
			p.lathe(key, PackedVector2Array([V(0.185, 0.012), V(0.190, 0.018), V(0.115, 0.012), V(0.095, 0.020), V(0.088, 0.085), V(0.070, 0.108), V(0.0, 0.100)]), 26)
			p.lathe(trim, PackedVector2Array([V(0.0965, 0.020), V(0.0945, 0.046)]), 26)
		1:      # gilt, and tall, with nothing in it
			p.lathe(key, PackedVector2Array([V(0.092, 0.0), V(0.104, 0.040), V(0.090, 0.090), V(0.060, 0.150), V(0.026, 0.215), V(0.010, 0.240), V(0.0, 0.245)]), 22)
			p.lathe(trim, PackedVector2Array([V(0.095, 0.0), V(0.108, 0.012), V(0.108, 0.034), V(0.104, 0.040)]), 22)
			p.ball("m.gilt", Vector3(0, 0.255, 0), 0.015, 8)
		2:      # fur turned up round a crown of cloth
			p.lathe("sn.fur", PackedVector2Array([V(0.085, 0.0), V(0.118, 0.018), V(0.125, 0.055), V(0.108, 0.082), V(0.090, 0.085)]), 22)
			p.lathe(key, PackedVector2Array([V(0.100, 0.075), V(0.095, 0.115), V(0.060, 0.135), V(0.0, 0.138)]), 22)
		3:      # nine yards, wound
			for h in 5:
				var ring := PackedVector3Array()
				for g in 25:
					var a := TAU * g / 24.0
					ring.append(Vector3(cos(a) * (0.092 - 0.010 * h), 0.022 + 0.026 * h + 0.012 * sin(a + h * 1.3), sin(a) * (0.092 - 0.010 * h)))
				p.tube(key if h != 2 else trim, ring, 0.024, 7)
			p.ball(key, Vector3(0, 0.12, 0), 0.055, 12, 0.6)
		4:      # leaf, plaited
			p.lathe(key, PackedVector2Array([V(0.215, 0.0), V(0.218, 0.006), V(0.120, 0.070), V(0.040, 0.128), V(0.0, 0.140)]), 24)
			p.lathe(trim, PackedVector2Array([V(0.150, 0.0525), V(0.130, 0.066)]), 24)
		5:      # a cap one has under something else
			p.lathe(key, PackedVector2Array([V(0.088, 0.0), V(0.092, 0.030), V(0.080, 0.066), V(0.050, 0.092), V(0.0, 0.102)]), 20)
			p.lathe(trim, PackedVector2Array([V(0.090, 0.0), V(0.0955, 0.008), V(0.0955, 0.022), V(0.092, 0.030)]), 20)
		6:      # leather, and two glasses
			p.lathe(key, PackedVector2Array([V(0.090, 0.0), V(0.096, 0.035), V(0.084, 0.078), V(0.050, 0.108), V(0.0, 0.118)]), 20)
			for e: float in [-1.0, 1.0]:
				p.lathe_z("m.brass", Vector3(e * 0.036, 0.046, 0.088), 0.028, 0.020, 14)
				p.lathe_z("ra.slate", Vector3(e * 0.036, 0.046, 0.107), 0.022, 0.003, 14)
	return nm


## one boot (part), its toe along +z: 0 laced and low, 1 to the knee, 2 over the ankle, 3 a sole and two straps, 4 felt, the toe turned up, 5 a wooden one
static func boot(k: Kit, j: int, key: String) -> String:
	var nm := ("wa_boot%d_%s" % [j, key]).replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 24.0)
	match j:
		0:
			_last(p, key, 0.285, 0.100, 0.052, 0.085, 0.030, "m.lack", 0.92)
		1:
			_last(p, key, 0.295, 0.102, 0.056, 0.095, 0.330, "m.lack", 1.02)
		2:
			_last(p, key, 0.290, 0.104, 0.058, 0.095, 0.115, "m.lack", 0.95)
		3:
			var foot := PackedVector2Array()
			for g in 16:
				var a := TAU * g / 16.0
				foot.append(V(sin(a) * 0.046 * (1.0 + 0.10 * cos(a)), cos(a) * 0.140 + 0.03))
			p.prism(key, foot, 0.0, 0.016)
			for q: Array in [[0.095, 0.045], [-0.045, 0.060]]:
				p.tube(key, pts([[-0.044, 0.012, q[0]], [-0.030, q[1], q[0]], [0.030, q[1], q[0]], [0.044, 0.012, q[0]]]), 0.0055, 5)
		4:
			_last(p, key, 0.280, 0.104, 0.050, 0.090, 0.200, "wa.felt", 1.05)
			p.tube(key, pts([[0, 0.030, 0.150], [0, 0.044, 0.185], [0, 0.080, 0.198], [0, 0.098, 0.180]]), PackedFloat32Array([0.026, 0.017, 0.010, 0.004]), 8, true)
		5:
			_last(p, key, 0.270, 0.108, 0.066, 0.078, 0.0, "m.pale")
			p.bx("m.pale", -0.044, 0.0, 0.045, 0.044, 0.030, 0.085, 0.004, "b")
			p.bx("m.pale", -0.044, 0.0, -0.090, 0.044, 0.030, -0.050, 0.004, "b")
	return nm


## a country: a rail along x with its clothes on it, a shelf over it for the head, a board under it for the feet. The first thing on it looks at whoever goes by.
## who: [[cut, cloth, trim, length], ...] in the order in which they come round; toward: which end the way goes past (1 east, -1 west); gaps: hangers with nothing on them
static func _rail(k: Kit, x0: float, x1: float, zz: float, toward: float, who: Array, head: Array, foot: Array, gaps := []) -> void:
	var y := WY
	for x: float in [x0 + 0.05, x1 - 0.05]:
		k.bx("wa.wood", x - 0.030, y, zz - 0.30, x + 0.030, y + 0.055, zz + 0.30, 0.010, "b")
		k.bx("wa.wood", x - 0.022, y + 0.055, zz - 0.030, x + 0.022, y + 1.90, zz + 0.030, 0.006, "b")
		for e: float in [-1.0, 1.0]:
			P.slope(k, "wa.wood", Vector3(x, y + 0.055, zz + e * 0.26), Vector3(x, y + 0.42, zz + e * 0.03), 0.035, 0.04, false)
	k.tube("wa.brass", pts([[x0 - 0.02, y + 1.68, zz], [x1 + 0.02, y + 1.68, zz]]), 0.015, 9, true)
	for g in 4:
		k.bx("wa.wood", x0 - 0.02, y + 1.88, zz - 0.19 + 0.100 * g, x1 + 0.02, y + 1.90, zz - 0.115 + 0.100 * g, 0.003, "")
	for g in 3:
		k.bx("wa.wood", x0 + 0.08, y + 0.105, zz - 0.17 + 0.120 * g, x1 - 0.08, y + 0.122, zz - 0.075 + 0.120 * g, 0.003, "")
	var n := roundi((x1 - x0 - 0.24) / 0.165)
	var turn := toward * PI * 0.5
	for j in n:
		var u := float(j) / (n - 1)
		var x := lerpf(x1 - 0.14, x0 + 0.14, u) if toward > 0.0 else lerpf(x0 + 0.14, x1 - 0.14, u)
		var at := Transform3D(Basis(Vector3.UP, turn + 0.16 * (rnd(j, x0 + zz) - 0.5)), Vector3(x + 0.02 * (rnd(j, 7.0) - 0.5), y + 1.677, zz))
		if gaps.has(j):
			k.push(at)
			k.tube("m.iron", Kit.bend(pts([[0, -0.055, 0], [0, 0.0, 0], [0.022, 0.018, 0], [0.024, -0.008, 0]]), 0.012, 3), 0.0028, 5)
			k.tube("wa.wood", pts([[-0.19, -0.100, 0], [0.0, -0.052, 0], [0.19, -0.100, 0]]), 0.011, 6, true)
			k.pop()
			continue
		var w: Array = who[j % who.size()]
		k.put(garment(k, w[0], w[1], w[2], {"l": w[3]}), at)
	if not head.is_empty():
		var m := int((x1 - x0 - 0.2) / 0.47)
		for j in m:
			if rnd(j, zz + x0) > 0.86:
				continue
			var q: Array = head[j % head.size()]
			k.put(hat(k, q[0], q[1], q[2]), Transform3D(Basis(Vector3.UP, turn + 0.5 * (rnd(j, 3.0) - 0.5)), Vector3(x0 + 0.32 + 0.47 * j, y + 1.902, zz + 0.02 * sin(j * 2.0))))
	if not foot.is_empty():
		var m := int((x1 - x0 - 0.2) / 0.34)
		for j in m:
			if rnd(j + 9.0, zz + x0) > 0.88:
				continue
			var q: Array = foot[j % foot.size()]
			for e: float in [-1.0, 1.0]:
				k.put(boot(k, q[0], q[1]), k.at(Vector3(x0 + 0.27 + 0.34 * j + 0.060 * e, y + 0.123, zz - 0.01 + 0.015 * sin(j * 3.0 + e)), 0.08 * e + 0.06 * sin(j * 5.0) + (PI if (j * 7) % 5 == 0 else 0.0)))
	k.sol_box(x0 - 0.03, y, zz - 0.27, x1 + 0.03, y + 1.95, zz + 0.27)




## a floor or a ceiling with the stair's round hole in it, as two outlines (cut through the hole's middle)
static func _holed(x0: float, z0: float, x1: float, z1: float, r: float) -> Array:
	var ring := PackedVector2Array()
	for j in 33:
		var a := TAU * j / 32.0 - PI * 0.5
		ring.append(WELL + V(cos(a), sin(a)) * r)
	var a := PackedVector2Array([V(x0, z0), V(WELL.x, z0)])
	for j in 17:
		a.append(ring[32 - j])
	a.append_array(PackedVector2Array([V(WELL.x, z1), V(x0, z1)]))
	var b := PackedVector2Array([V(WELL.x, z0), V(x1, z0), V(x1, z1), V(WELL.x, z1)])
	for j in 17:
		b.append(ring[16 - j])
	return [a, b]


static func _wardrobe(k: Kit, m: RefCounted, z: Variant) -> void:
	var y := WY
	var x0 := RX0
	var x1 := RX1
	var c := V(2.3, RZM)
	k.flat("wa.floor", R(x0, RZ0, x1, RZ1), y)
	k.sol_floor(R(x0, RZ0, x1, RZ1 + 1.8), y, 0.5)
	var hi := y + 3.62                     # the arches' backs; the vaults spring there
	var arch := [1.00, 4.65, 8.30]
	var n := M.Flat.new(V(x0, RZ0), V(x1, RZ0), c)
	var s := M.Flat.new(V(x1, RZ1), V(x0, RZ1), c)
	var w := M.Flat.new(V(x0, RZ0), V(x0, RZ1), c)
	var e := M.Flat.new(V(x1, RZ0), V(x1, RZ1), c)
	M.wall(k, "wa.brick", n, 0.4, y, hi + 0.02, [])
	M.wall(k, "wa.brick", s, 1.88, y, hi + 0.02, [{"s": x1, "w": 0.95, "h": 2.1, "rise": 0.16, "y": y, "trim": ["wa.hone", 0.12, 0.05]}], {"revkey": "wa.brick", "sillkey": "wa.hone"})
	for r: M.Flat in [w, e]:
		M.wall(k, "wa.lime", r, 0.4, y, y + 4.24, [])
	for q: Array in [[n, []], [w, []], [e, []], [s, [V(x1 - 0.62, x1 + 0.62)]]]:
		P.mould(k, "wa.wood", q[0], y, P.skirting(0.18, 0.03), q[1])
	# three arches of brick from wall to wall, and four shallow vaults on them
	for zz: float in arch:
		var r := M.Flat.new(V(x0, zz + 0.22), V(x1, zz + 0.22), V(2.3, RZ1 + 9.0))
		M.wall(k, "wa.brick", r, 0.44, y, hi + 0.02, [{"s": (x1 - x0) * 0.5, "w": 12.7, "h": 3.36, "rise": 2.72, "y": y, "nosill": true}], {"back": true, "revkey": "wa.brick"})
		k.bx("wa.lime", x0, hi - 0.10, zz - 0.25, x1, hi + 0.04, zz + 0.25, 0.012, "ewt")
		for sg: float in [-1.0, 1.0]:      # (no head goes through its haunches)
			for i in 3:
				var pp := PackedVector3Array()
				for u: float in [0.70 + 0.10 * i, 0.80 + 0.10 * i]:
					for dz: float in [-0.22, 0.22]:
						pp.append(Vector3(2.3 + sg * 6.35 * u, y + 0.64 + 2.72 * (1.0 - u * u), zz + dz))
						pp.append(Vector3(2.3 + sg * 6.35 * u, hi, zz + dz))
				k.sol_hull(pp)
		for x: float in [x0, x1]:      # the stones they stand on
			var d := 1.0 if x < 0.0 else -1.0
			bx(k, "wa.hone", Vector3(x, y, zz - 0.27), Vector3(x + d * 0.40, y + 0.66, zz + 0.27), 0.015, "b")
	var edges := [RZ0, 0.78, 1.22, 4.43, 4.87, 8.08, 8.52, RZ1]
	for j in 4:
		var za: float = edges[2 * j]
		var zb: float = edges[2 * j + 1]
		var zc := (za + zb) * 0.5
		var from := -1.55 if j == 0 else x0
		M.vault(k, "wa.lime", V(from, zc), V(x1, zc), zb - za + 0.06, hi, 0.54, {"n": 14, "m": 3})
		if j == 0:      # (where the stair comes through there is no vault, but boards)
			for p: PackedVector2Array in _holed(x0, za, from, zb, WR + 0.06):
				k.flat("ra.hull2", p, -0.86, false)
			k.quad("wa.brick", Vector3(x0, hi + 0.02, za), Vector3(from, hi + 0.02, za), Vector3(from, -0.80, za), Vector3(x0, -0.80, za), Vector3.BACK)
			k.quad("wa.brick", Vector3(x0, hi, zb), Vector3(from, hi, zb), Vector3(from, -0.80, zb), Vector3(x0, -0.80, zb), Vector3.FORWARD)
			var hw := (zb - za) * 0.5 + 0.03
			for i in 14:
				var q0 := -1.0 + i / 7.0
				var q1 := -1.0 + (i + 1) / 7.0
				k.face("wa.lime", PackedVector3Array([Vector3(from, hi + 0.54 * (1.0 - q0 * q0), zc + q0 * hw), Vector3(from, hi + 0.54 * (1.0 - q1 * q1), zc + q1 * hw), Vector3(from, -0.80, zc + q1 * hw), Vector3(from, -0.80, zc + q0 * hw)]), Vector3.LEFT)
			k.bx("ra.hull2", from - 0.10, hi - 0.06, za, from + 0.03, hi + 0.12, zb, 0.012, "ns")
			for i in 4:
				var zz := lerpf(za + 0.10, zb - 0.10, i / 3.0)
				if absf(zz - WELL.y) > WR + 0.12:
					k.bx("ra.hull2", x0, -1.00, zz - 0.05, from, -0.86, zz + 0.05, 0.01, "ewt")
	# eight countries. West of the way one rail to a vault, east of it two
	_rail(k, -4.10, -1.05, 2.86, 1.0, [["coat", "wa.c0", "wa.g1", 1.05], ["coat", "wa.c0", "wa.g1", 1.18], ["jacket", "wa.c0", "wa.hide", 0.74], ["coat", "wa.c4", "wa.g1", 1.10]], [[0, "wa.c0", "wa.g1"], [0, "wa.c4", "wa.g1"]], [[0, "wa.boot"], [2, "wa.boot"], [0, "wa.hide"]])
	_rail(k, 1.45, 4.90, 2.72, -1.0, [["silk", "wa.c1", "wa.g0", 1.36], ["silk", "wa.g0", "wa.c1", 1.30], ["silk", "wa.c1", "wa.g0", 1.26], ["silk", "wa.c1", "wa.g2", 1.36]], [[1, "wa.g0", "wa.c1"], [1, "wa.c1", "wa.g0"]], [[4, "wa.c1"], [4, "wa.g0"]])
	_rail(k, 5.40, 8.70, 2.92, -1.0, [["robe", "wa.c3", "wa.c7", 1.34], ["robe", "wa.c3", "wa.g2", 1.40], ["robe", "wa.c7", "wa.c3", 1.30]], [[3, "wa.c3", "wa.c7"], [3, "wa.c3", "wa.c0"]], [[3, "wa.hide"], [3, "wa.boot"]])
	# (twelve hangers for Voth, and one with nothing on it)
	_rail(k, -3.30, -1.05, 6.52, 1.0, [["greatcoat", "wa.c6", "wa.g1", 1.12], ["coat", "wa.c6", "wa.c6", 1.24], ["robe", "wa.c6", "wa.g1", 1.30]], [[2, "wa.c6", "wa.g1"]], [[2, "wa.boot"], [1, "wa.boot"]], [4])
	_rail(k, 1.45, 4.90, 6.38, -1.0, [["greatcoat", "wa.c2", "wa.g1", 1.24], ["greatcoat", "wa.c2", "wa.g3", 1.16], ["jacket", "wa.c2", "wa.g1", 0.70]], [[2, "wa.c2", "wa.g3"], [5, "wa.c2", "wa.g3"]], [[1, "wa.boot"], [1, "wa.boot"], [2, "wa.hide"]])
	_rail(k, 5.40, 8.70, 6.60, -1.0, [["smock", "wa.c5", "wa.g2", 0.98], ["smock", "wa.c5", "wa.g0", 1.10], ["robe", "wa.c5", "wa.g2", 1.22]], [[5, "wa.c5", "wa.g3"], [5, "wa.g3", "wa.c5"]], [[4, "wa.c5"], [4, "wa.hide"]])
	_rail(k, 1.45, 4.90, 10.15, -1.0, [["wrap", "wa.c4", "wa.g2", 0.92], ["wrap", "wa.g2", "wa.c4", 1.02], ["wrap", "wa.c4", "wa.c0", 0.86]], [[4, "m.reed", "wa.c4"]], [[3, "m.reed"], [3, "wa.hide"]])
	_rail(k, 5.40, 8.70, 10.35, -1.0, [["jacket", "wa.c7", "wa.hide", 0.78], ["smock", "wa.c7", "wa.hide", 1.02], ["jacket", "wa.hide", "wa.g1", 0.74]], [[6, "wa.hide", "wa.g1"], [5, "wa.c7", "wa.hide"]], [[5, "wa.hide"], [2, "wa.hide"], [2, "wa.boot"]])
	_roads(k)
	_glass(k, z)
	_mending(k, z)
	_leaving(k)
	# lamps: one over the way in each vault, and what is by the glass and the needles
	for q: Array in [[0.15, -0.95, 1.7], [0.20, 2.85, 1.9], [0.10, 6.45, 1.9], [0.15, 10.1, 1.7]]:
		var p := Vector3(q[0], y + 2.66, q[1])
		k.push(k.at(Vector3(p.x, 0, p.z)))
		k.put(P.lantern(k, 0.96, 0.085, 0.24, "wa.brass"), k.at(Vector3(0, y + 4.12, 0)))
		k.pop()
		z.lit(z.omni(p + Vector3(0, 0.10, 0), Color(1.0, 0.82, 0.60), float(q[2]) * 1.15, 6.4, {"att": 1.15, "fog": 0.4, "shadow": true, "size": 0.05, "blur": 1.2}), "night", 0.75)
	for q: Array in [[5.15, 1.3, 2.2], [5.15, 4.95, 2.2], [5.15, 8.7, 2.2]]:
		z.spot(Vector3(q[0], y + 2.62, q[1]), Vector3(q[0], y, q[1]), Color(1.0, 0.80, 0.56), 2.0, 5.0, 74.0, {"att": 1.1, "edge": 0.8, "fog": 0.3, "gi": 0.9})      # (what its shade lets go is for the clothes)
		k.push(k.at(Vector3(q[0], y + 2.55, q[1])))
		k.tube("wa.brass", pts([[0, 0.12, 0], [0, 1.35, 0]]), 0.005, 5)
		k.lathe("ra.shade", PackedVector2Array([V(0.154, 0.02), V(0.150, 0.02), V(0.030, 0.12), V(0.018, 0.13)]), 24)
		k.lathe("g.oil", PackedVector2Array([V(0.146, 0.024), V(0.028, 0.105), V(0.0, 0.108)]), 24, 0.0, TAU, true)
		k.pop()
	z.bounce(Vector3(2.3, y + 2.1, RZM), Vector3(14.2, 5.0, 16.2), {"energy": 1.15, "prop": 0.6, "more": true, "without": ["m.brass", "wa.brass", "m.gilt", "m.iron", "wa.mirror", "ra.shade", "m.parch"]})
	z.probe(Vector3(2.3, y + 2.1, RZM), Vector3(13.4, 4.2, 15.4), {"off": Vector3(-1.9, -0.3, 1.7), "far": 26.0})


## boots by the kind of road: a long tray along the north wall, and in each part of it some of the road
static func _roads(k: Kit) -> void:
	var y := WY
	var o := RZ0
	var x0 := 0.55
	k.bx("wa.wood", x0 - 0.04, y, o, x0 + 8.04, y + 0.34, o + 0.62, 0.008, "nb")
	k.sol_box(x0 - 0.04, y, o, x0 + 8.04, y + 0.75, o + 0.62)
	var road: Array = [["sw.sand", 3, "wa.hide", 3, "m.reed"], ["m.gran", 2, "wa.boot", 0, "wa.hide"], ["c.white", 1, "wa.felt", 4, "wa.felt"], ["wa.grit", 0, "wa.boot", 0, "wa.boot"], ["m.moss", 1, "wa.hide", 2, "wa.hide"], ["m.brickr", 2, "wa.hide", 5, "wa.hide"], ["ra.hull2", 3, "wa.boot", 0, "wa.boot"], ["ra.slate", 5, "wa.boot", 1, "wa.boot"]]
	for j in 8:
		var q: Array = road[j]
		var a := x0 + 1.0 * j
		k.bx("wa.wood", a - 0.015, y + 0.34, o, a + 0.015, y + 0.385, o + 0.62, 0.004, "nb")
		if j in [0, 2, 4]:      # (soft: it has been walked on)
			var rows: Array = []
			for g in 7:
				var row := PackedVector3Array()
				for h in 13:
					row.append(Vector3(a + 0.015 + 0.97 * h / 12.0, y + 0.350 + 0.016 * rnd(h + j * 5.0, g) * float(h > 0 and h < 12 and g > 0 and g < 6), o + 0.02 + 0.58 * g / 6.0))
				rows.append(row)
			k.sheet(q[0], rows, false, -1.0)
		elif j in [1, 5]:
			for g in 3:
				for h in 5:
					k.bx(q[0], a + 0.03 + 0.19 * h + 0.006 * (g % 2), y + 0.335, o + 0.03 + 0.195 * g, a + 0.205 + 0.19 * h, y + 0.356 + 0.008 * rnd(g, h + j), o + 0.215 + 0.195 * g, 0.012, "b")
		else:
			k.bx(q[0], a + 0.015, y + 0.335, o + 0.01, a + 0.985, y + 0.352, o + 0.61, 0.003, "b")
		for g in 5:
			var kind: int = q[1] if g % 2 == 0 else q[3]
			var kk: String = q[2] if g % 2 == 0 else q[4]
			if rnd(j, g + 2.0) > 0.86:
				continue
			for e: float in [-1.0, 1.0]:
				k.put(boot(k, kind, kk), k.at(Vector3(a + 0.13 + 0.185 * g + 0.055 * e, y + 0.358, o + 0.24 + 0.16 * (g % 2)), 0.10 * e + 0.10 * sin(g * 3.0 + j)))
	k.bx("wa.wood", x0 + 7.96 + 0.025, y + 0.34, o, x0 + 8.04, y + 0.385, o + 0.62, 0.004, "nb")
	# over it, on hooks, what one carries: staves, bags, a cage, a coil
	k.bx("wa.wood", x0, y + 1.86, o, x0 + 8.0, y + 1.94, o + 0.03, 0.006, "n")
	for j in 14:
		var x := x0 + 0.30 + 0.57 * j
		k.tube("wa.brass", Kit.bend(pts([[x, y + 1.90, o], [x, y + 1.88, o + 0.10], [x, y + 1.94, o + 0.115]]), 0.02, 3), 0.007, 6, true)
		var at := Vector3(x, y + 1.87, o + 0.09)
		match j % 7:
			0, 4:
				k.push(k.at(at))
				k.tube("wa.hide", pts([[0, 0, 0], [-0.10, -0.34, 0.02], [-0.13, -0.50, 0.03]]), 0.008, 5)
				k.tube("wa.hide", pts([[0, 0, 0], [0.10, -0.34, 0.02], [0.13, -0.50, 0.03]]), 0.008, 5)
				k.bx(["wa.hide", "wa.felt", "wa.c0"][j % 3], -0.17, -0.80, -0.03, 0.17, -0.48, 0.11, 0.035)
				k.bx(["wa.boot", "wa.hide", "wa.g1"][j % 3], -0.175, -0.66, 0.105, 0.175, -0.475, 0.122, 0.01)
				k.pop()
			1, 6:
				k.push(k.at(at))
				var coil := PackedVector3Array()
				for g in 61:
					var a := TAU * g / 15.0
					coil.append(Vector3(sin(a) * 0.115, -0.13 + cos(a) * (0.13 + 0.004 * (g % 5)), 0.01 + 0.008 * (g / 15)))
				k.tube("m.rope", coil, 0.008, 5)
				k.pop()
			2:
				k.tube("wa.wood", pts([[x - 0.06, y + 0.40, o + 0.10], [x + 0.01, y + 1.70, o + 0.09], [x + 0.02, y + 1.98, o + 0.12]]), PackedFloat32Array([0.013, 0.016, 0.019]), 8, true)
			3:
				k.put(garment(k, "shawl", "wa.c7", "wa.g0", {"l": 0.95}), k.at(at + Vector3(0, 0, 0.02)))


## three leaves of polished metal, so that one sees one's own back; before it, worn into the brick, where one stands
static func _glass(k: Kit, z: Variant) -> void:
	var y := WY
	var o := Vector3(-3.92, y, 10.15)
	for q: Array in [[0.0, 0.0, 0.0, 1.0], [0.16, -0.86, 0.62, 0.80], [0.16, 0.86, -0.62, 0.80]]:
		k.push(k.at(o + Vector3(q[0], 0, q[1]), PI * 0.5 + float(q[2])))
		var w := float(q[3]) * 0.46
		k.bx("wa.wood", -w - 0.05, 0.06, -0.035, w + 0.05, 2.10, 0.0, 0.008, "")
		k.quad("wa.mirror", Vector3(-w, 0.14, 0.004), Vector3(w, 0.14, 0.004), Vector3(w, 2.02, 0.004), Vector3(-w, 2.02, 0.004), Vector3.BACK)
		for e: float in [-1.0, 1.0]:
			k.bx("wa.wood", minf(e * w, e * (w + 0.05)), 0.06, 0.0, maxf(e * w, e * (w + 0.05)), 2.10, 0.022, 0.006, "n")
		k.bx("wa.wood", -w - 0.05, 2.02, 0.0, w + 0.05, 2.10, 0.024, 0.006, "n")
		k.bx("wa.wood", -w - 0.05, 0.06, 0.0, w + 0.05, 0.14, 0.024, 0.006, "n")
		k.sol_box(-w - 0.05, 0.0, -0.05, w + 0.05, 2.1, 0.03)
		k.pop()
	k.bx("wa.hone", -3.12, y, 9.74, -2.28, y + 0.05, 10.56, 0.012, "b")      # a step to stand on
	k.sol_box(-3.12, y - 0.1, 9.74, -2.28, y + 0.05, 10.56)
	for e: float in [-1.0, 1.0]:
		k.push(k.at(o + Vector3(0.42, 1.52, e * 1.24)))
		k.lathe("wa.brass", PackedVector2Array([V(0.0, -1.52), V(0.13, -1.52), V(0.13, -1.50), V(0.014, -1.46), V(0.010, -0.06), V(0.040, -0.03), V(0.046, 0.0)]), 14)
		k.put(P.flame(k, 0.024, 0.070), k.at(Vector3(0, 0.0, 0)))
		k.sol_cyl(Vector3(0, -1.52, 0), 0.13, 1.64)
		k.pop()
		z.omni(o + Vector3(0.44, 1.60, e * 1.22), Color(1.0, 0.78, 0.52), 1.0, 3.6, {"att": 1.25, "fog": 0.3, "gi": 0.7})
	# a shelf of small things, each on its own square of felt
	var s0 := -4.10
	k.push(k.at(Vector3(0, y, RZ1)))
	k.bx("wa.wood", s0, 0.90, -0.36, s0 + 2.95, 0.94, 0.0, 0.006, "s")
	for x: float in [s0 + 0.10, s0 + 1.47, s0 + 2.85]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0.90, 0.0)))
		P.slab(k, "wa.wood", PackedVector2Array([V(0, 0), V(0, -0.34), V(0.05, -0.30), V(0.20, -0.08), V(0.32, 0)]), -0.02, 0.02)
		k.pop()
	k.sol_box(s0, 0.5, -0.36, s0 + 2.95, 1.0, 0.0)
	for j in 14:
		var x := s0 + 0.16 + 0.202 * j
		var f: String = ["ra.baize", "wa.c1", "wa.c6"][j % 3]
		k.push(k.at(Vector3(x, 0.941, -0.19 + 0.012 * sin(j * 2.0)), 0.05 * sin(j * 4.0)))
		k.bx(f, -0.075, 0.0, -0.085, 0.075, 0.004, 0.085, 0.001, "b")
		match j:
			0:      # a spoon that is held in the left hand
				k.put("si_spoon", k.at(Vector3(0, 0.004, 0), 0.4))
			1:      # a ring, and the pale place it leaves
				k.tube("m.gilt", _ring(0.011, 0.0065), 0.0022, 6)
			2:
				for g in 3:
					k.lathe_at("m.brass", V(-0.030 + 0.030 * g, 0.01 * (g % 2)), PackedVector2Array([V(0.0135, 0.004), V(0.0135, 0.0065), V(0.0, 0.0068)]), 12)
			3:      # a comb
				k.bx("wa.boot", -0.045, 0.004, -0.018, 0.045, 0.0075, -0.004, 0.001)
				for g in 15:
					k.bx("wa.boot", -0.043 + 0.0061 * g, 0.004, -0.004, -0.0405 + 0.0061 * g, 0.007, 0.022)
			4:      # a pipe
				k.lathe_at("ra.ivory", V(0.035, 0.0), PackedVector2Array([V(0.0, 0.004), V(0.012, 0.006), V(0.016, 0.022), V(0.013, 0.036), V(0.010, 0.034), V(0.0, 0.020)]), 12)
				k.tube("wa.boot", pts([[0.030, 0.012, 0.0], [-0.02, 0.012, 0.004], [-0.055, 0.016, 0.0]]), PackedFloat32Array([0.0055, 0.0042, 0.0035]), 6, true)
			5:      # buttons, cut off
				for g in 5:
					k.lathe_at("m.brass2", V(-0.040 + 0.020 * g, 0.012 * sin(g * 2.0)), PackedVector2Array([V(0.0085, 0.004), V(0.0085, 0.007), V(0.004, 0.0085), V(0.0, 0.0085)]), 9)
			6:      # a glove for one hand
				k.bx("wa.hide", -0.030, 0.004, -0.02, 0.026, 0.013, 0.05, 0.004)
				for g in 4:
					k.tube("wa.hide", pts([[-0.023 + 0.015 * g, 0.009, -0.018], [-0.026 + 0.017 * g, 0.008, -0.066 + 0.006 * absf(g - 1.5)]]), 0.0062, 6, true)
			7:      # a whistle
				k.tube("ra.ivory", pts([[-0.03, 0.013, 0], [0.03, 0.013, 0]]), 0.008, 8, true)
			8:      # three dice
				for g in 3:
					k.push(k.at(Vector3(-0.025 + 0.024 * g, 0.004, 0.012 * sin(g * 3.0)), g * 0.8))
					k.bx("ra.ivory", -0.007, 0.0, -0.007, 0.007, 0.014, 0.007, 0.0015, "b")
					k.pop()
			9:      # a tin with somebody's likeness of a moustache in it
				k.lathe("m.brass2", PackedVector2Array([V(0.034, 0.004), V(0.034, 0.018), V(0.032, 0.018), V(0.031, 0.009), V(0.0, 0.009)]), 18)
				k.bx("wa.g1", -0.020, 0.0095, -0.005, 0.020, 0.013, 0.005, 0.002)
			10:
				k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.008, 0)))
				k.put("ra_flick", Transform3D.IDENTITY)
				k.pop()
				k.tube("m.brass", _ring(0.022, 0.0065), 0.0018, 5)
			11:      # a handkerchief with a letter picked out of it
				k.bx("sb.sheet", -0.045, 0.004, -0.05, 0.045, 0.010, 0.05, 0.002)
				k.bx("sb.sheet", -0.045, 0.010, -0.05, 0.040, 0.015, 0.046, 0.002)
			12:
				k.bx("ra.black", -0.038, 0.004, -0.024, 0.038, 0.020, 0.024, 0.004)
			13:      # a square with nothing on it but its mark
				pass
		k.bx("si.card", -0.030, 0.0, 0.098, 0.030, 0.0012, 0.125)
		k.pop()
	k.pop()


static func _ring(r: float, y: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	for g in 17:
		p.append(Vector3(sin(TAU * g / 16.0) * r, y, cos(TAU * g / 16.0) * r))
	return p


## where it is let out and taken in: three places at one table, and a lamp
static func _mending(k: Kit, z: Variant) -> void:
	var y := WY
	var t := Vector3(5.5, y, -0.95)
	k.put(P.table(k, 2.5, 1.05, {"key": "wa.wood"}), k.at(t))
	k.sol_box(t.x - 1.25, y, t.z - 0.52, t.x + 1.25, y + 0.76, t.z + 0.52)
	for q: Array in [[t.x - 0.62, t.z + 0.92, PI + 0.2], [t.x + 0.70, t.z - 0.90, -0.25], [t.x + 1.62, t.z + 0.12, -PI * 0.5 + 0.2]]:
		k.put(P.stool(k, "wa.wood"), k.at(Vector3(q[0], y, q[1]), q[2]))
		k.sol_cyl(Vector3(q[0], y, q[1]), 0.17, 0.455)
	k.push(k.at(t + Vector3(0, 0.76, 0)))
	# a coat turned inside out, and what is being sewn into the seam of it
	var rows: Array = []
	for g in 9:
		var row := PackedVector3Array()
		for h in 15:
			var u := h / 14.0
			var v := g / 8.0
			var w := 0.34 + 0.10 * sin(PI * u) + (0.22 if u < 0.30 else 0.0)
			row.append(Vector3(-1.02 + 1.05 * u, 0.012 + 0.030 * rnd(g * 1.3, h * 0.7) * float(g > 0 and g < 8), (v - 0.5) * w * 1.15 + 0.10))
		rows.append(row)
	k.sheet("wa.c2", rows, false, -1.0, true)
	k.bx("wa.g3", -0.60, 0.040, 0.02, -0.18, 0.052, 0.20, 0.004)
	for g in 7:      # reels
		k.lathe_at(["wa.c0", "wa.c1", "wa.c5", "wa.c6", "wa.c3", "wa.g0", "wa.c2"][g], V(0.22 + 0.075 * g, -0.34 + 0.02 * sin(g * 2.0)), PackedVector2Array([V(0.022, 0.006), V(0.022, 0.044)]), 10)
		for h: float in [0.0, 0.044]:
			k.lathe_at("wa.wood", V(0.22 + 0.075 * g, -0.34 + 0.02 * sin(g * 2.0)), PackedVector2Array([V(0.0, h), V(0.026, h), V(0.026, h + 0.006), V(0.0, h + 0.006)]), 10)
	k.push(k.at(Vector3(0.36, 0.006, 0.12), 0.7))      # shears
	for e: float in [-1.0, 1.0]:
		k.tube("st.steel", pts([[e * 0.030, 0.004, 0.12], [0.0, 0.006, 0.0], [-e * 0.014, 0.004, -0.13]]), PackedFloat32Array([0.006, 0.008, 0.002]), 6)
		k.push(k.at(Vector3(e * 0.034, 0.0, 0.145)))
		k.tube("st.steel", _ring(0.024, 0.005), 0.005, 6)
		k.pop()
	k.pop()
	k.ball("wa.c1", Vector3(0.10, 0.030, 0.30), 0.030, 10, 0.9)
	for g in 5:
		k.tube("st.steel", pts([[0.10 + 0.012 * cos(g * 1.3), 0.050, 0.30 + 0.012 * sin(g * 1.3)], [0.10 + 0.030 * cos(g * 1.3), 0.085, 0.30 + 0.030 * sin(g * 1.3)]]), 0.0009, 4)
	k.pop()
	k.put(P.stand_lamp(k, 1.55, 0.15, "wa.brass"), k.at(Vector3(t.x - 1.62, y, t.z - 0.42)))
	k.sol_cyl(Vector3(t.x - 1.62, y, t.z - 0.42), 0.23, 1.56)
	z.omni(Vector3(t.x - 1.35, y + 1.62, t.z - 0.30), Color(1.0, 0.76, 0.48), 1.6, 3.8, {"att": 1.15, "fog": 0.3, "gi": 0.8, "shadow": true, "size": 0.06})
	# bolts, on a rack behind them
	k.push(k.at(Vector3(RX1, y, -1.2), -PI * 0.5))
	for yy: float in [0.30, 0.78, 1.26, 1.74]:
		k.bx("wa.wood", -1.55, yy - 0.025, 0.0, 1.55, yy, 0.42, 0.004, "n")
	for x: float in [-1.55, 0.0, 1.55]:
		k.bx("wa.wood", x - 0.020, 0.0, 0.0, x + 0.020, 2.05, 0.425, 0.004, "bn")
	for j in 4:
		for g in 13:
			var x := -1.40 + 0.232 * g
			if absf(x) < 0.09 or rnd(j, g * 1.7) > 0.86:
				continue
			var r := 0.062 + 0.024 * rnd(g, j + 1.0)
			var key: String = ["wa.c0", "wa.c1", "wa.c2", "wa.c3", "wa.c4", "wa.c5", "wa.c6", "wa.c7"][(g * 3 + j * 5) % 8]
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, [0.30, 0.78, 1.26, 1.74][j] + r + 0.002, 0.03)))
			k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(r, 0.0), V(r, 0.40), V(r * 0.7, 0.404), V(r * 0.7, 0.400), V(0.018, 0.400)]), 14)
			k.lathe("wa.wood", PackedVector2Array([V(0.018, 0.400), V(0.018, 0.415), V(0.0, 0.416)]), 8)
			k.pop()
	k.sol_box(-1.57, 0.0, 0.0, 1.57, 2.05, 0.43)
	k.pop()


## beside the way out, the house's own: what was taken off by whoever has gone. It hangs there until they are back
static func _leaving(k: Kit) -> void:
	var y := WY
	var o := RZ1
	k.bx("wa.wood", 0.95, y + 1.74, o - 0.03, 5.15, y + 1.84, o, 0.006, "s")
	for j in 12:
		var x := 1.15 + 0.35 * j
		k.tube("wa.wood", pts([[x, y + 1.79, o - 0.02], [x, y + 1.815, o - 0.12]]), 0.011, 7, true)
		if j in [2, 5, 6, 9, 11]:
			continue
		var old := j in [0, 3, 4]
		k.put(garment(k, "shawl", "wa.robe" if not old else "wa.old", "wa.g0", {"l": 1.12}), Transform3D(Basis(Vector3.UP, PI + 0.2 * (rnd(j) - 0.5)), Vector3(x, y + 1.79, o - 0.125)))
		for e: float in [-1.0, 1.0]:
			k.put(slipper(k, j % 3), Transform3D(Basis(Vector3.UP, PI + 0.10 * e), Vector3(x + 0.055 * e, y, o - 0.20 + 0.02 * sin(j * 2.0))))


# ------------------------------------------------------------------ THE WAY OUT
static func _way_out(k: Kit, z: Variant) -> void:
	var r := 1.60
	var c := V(SC.x, SC.z)
	var y0 := WY
	# the shaft: the rock as it was cut, in rings
	k.push(k.at(SC))
	var gate := func(y: float, az: float) -> bool:      # (a door's hole in it: the north one at the top, the south one at the foot)
		var d := absf(wrapf(az - 0.0, -180.0, 180.0))
		var s := absf(wrapf(az - 180.0, -180.0, 180.0))
		return (d < 17.3 and y > y0 - 0.01 and y < y0 + 2.12) or (s < 17.3 and y > SY - 0.01 and y < SY + 2.12)
	var ys: Array = [SY]
	var yy := SY
	while yy < y0 + 4.2:
		yy = minf(yy + 0.62, y0 + 4.2)
		ys.append(yy)
	for q: float in [SY + 2.1, y0, y0 + 2.1]:
		ys.append(q)
	ys.sort()
	var azs: Array = []
	for j in 25:
		azs.append(15.0 * j)
	for q: float in [17.25, 342.75, 162.75, 197.25]:
		azs.append(q)
	azs.sort()
	for i in ys.size() - 1:
		var ya: float = ys[i]
		var yb: float = ys[i + 1]
		if yb - ya < 0.01:
			continue
		for j in azs.size() - 1:
			var a0: float = azs[j]
			var a1: float = azs[j + 1]
			if a1 - a0 < 0.01 or bool(gate.call((ya + yb) * 0.5, (a0 + a1) * 0.5)):
				continue
			var rr := func(az: float, y: float) -> float:
				var edge := float(bool(gate.call(y, az + 0.5)) or bool(gate.call(y, az - 0.5)) or bool(gate.call(y - 0.05, az)) or bool(gate.call(y + 0.05, az)))
				return r + 0.045 * (rnd(roundf(az * 10.0) if az < 359.0 else 0.0, roundf(y * 50.0)) - 0.35) * (1.0 - edge)
			var P0 := S.pol(rr.call(a0, ya), a0, ya)
			var P1 := S.pol(rr.call(a1, ya), a1, ya)
			var P2 := S.pol(rr.call(a1, yb), a1, yb)
			var P3 := S.pol(rr.call(a0, yb), a0, yb)
			var u0 := deg_to_rad(a0) * r
			var u1 := deg_to_rad(a1) * r
			var n0 := -S.pol(1.0, a0)
			var n1 := -S.pol(1.0, a1)
			M.q4(k, "sp.rock", [P1, P0, P3, P2], [n1, n0, n0, n1], [V(-u1, -ya), V(-u0, -ya), V(-u0, -yb), V(-u1, -yb)])
	for j in 16:
		var a := 22.5 * j
		for q: Array in [[SY, y0], [y0, y0 + 4.2]]:
			var d := absf(wrapf(a + 11.25 - (180.0 if j > 3 and j < 12 else 0.0), -180.0, 180.0))
			var lo: float = q[0]
			if d < 24.0 and ((j > 3 and j < 12 and lo < y0 - 1.0) or (not (j > 3 and j < 12) and lo > y0 - 1.0)):
				lo += 2.12
			var pp := PackedVector3Array()
			for az: float in [a, a + 22.5]:
				for rad: float in [r + 0.03, r + 0.32]:
					pp.append(S.pol(rad, az, lo))
					pp.append(S.pol(rad, az, q[1]))
			k.sol_hull(pp)
	# its top and its foot
	var ring := PackedVector2Array()
	for j in 24:
		var p := S.pol(r + 0.05, 15.0 * j)
		ring.append(V(p.x, p.z))
	k.flat("sp.step", ring, SY)
	k.sol_floor(ring, SY, 0.4)
	var acc := 0.0
	for j in 8:      # a cap, corbelled
		var r0 := (r + 0.02) * (1.0 - pow(j / 8.0, 1.6))
		var r1 := (r + 0.02) * (1.0 - pow((j + 1) / 8.0, 1.6))
		k.lathe("sp.rock", PackedVector2Array([V(r0, y0 + 3.0 + 0.150 * j), V(r0, y0 + 3.0 + 0.150 * (j + 1)), V(maxf(r1, 0.0), y0 + 3.0 + 0.150 * (j + 1))]), 24, 0.0, TAU, true)
	# the stair: from a landing in the north down to the south, three turns and a half, sixty-eight risers
	S.landing(k, 0.10, r - 0.01, -34.0, 34.0, y0, "sp.step", "", 0.16)
	k.prism("sp.step", S.sector(0.10, r + 0.02, -39.0, -34.0, 2), y0 - 0.16, y0 + 1.02, {"bot": true})      # (where it ends a slab has been left standing)
	var slab := PackedVector3Array()
	for q: Vector2 in S.sector(0.10, r + 0.04, -39.0, -34.0, 2):
		slab.append(Vector3(q.x, y0 - 0.2, q.y))
		slab.append(Vector3(q.x, y0 + 1.10, q.y))
	k.sol_hull(slab)
	S.flight(k, "sp_tread", 0.10, r - 0.02, 34.0, 34.0 + 1192.0, y0, y0 - SY, 68, "sp.step", "", {"th": 0.19})
	k.tube("sp.rib", pts([[0, SY, 0], [0, y0 + 3.4, 0]]), 0.115, 14, true)
	var hold := PackedVector3Array()      # a rope to hold, on eyes in the rock
	var path := S.fine([Vector2(40.0, y0), Vector2(1222.0, SY + 0.10)], 11.0)
	for q: Vector2 in path:
		hold.append(S.pol(r - 0.075 + 0.018 * sin(q.x * 0.11), q.x, q.y + 0.92))
	k.tube("m.rope", hold, 0.013, 6)
	for j in 14:
		var az := 60.0 + 88.0 * j
		var yh := S.height(path, az) + 0.94
		k.tube("m.iron", pts([[S.pol(r + 0.02, az).x, yh, S.pol(r + 0.02, az).z], [S.pol(r - 0.09, az).x, yh, S.pol(r - 0.09, az).z]]), 0.008, 5, true)
	# lamps: at its head, half way, at its foot
	for q: Array in [[270.0, y0 + 1.72, 1.1, true], [430.0 + 180.0, -9.35, 1.3, true], [90.0, SY + 1.75, 1.1, false]]:
		var p := S.pol(r - 0.10, q[0], q[1])
		k.push(Transform3D(Basis(Vector3.UP, P.face(float(q[0]) + 180.0)), p))
		k.bx("sp.hone", -0.11, -0.05, -0.12, 0.11, -0.005, 0.10, 0.012, "n")
		k.pop()
		P.light_butter(k, p + Vector3(0, -0.005, 0))
		z.omni(SC + p + S.pol(-0.14, q[0], 0.18), Color(1.0, 0.66, 0.36), q[2], 5.4, {"att": 1.15, "shadow": q[3], "size": 0.02, "fog": 0.6, "blur": 1.2})
	k.pop()
	P.door(z, "sil.out", Transform3D(Basis(Vector3.UP, PI), Vector3(0, y0, 12.9)), 0.95, 2.1, {"one": true, "key": "si.door", "strap": "m.iron", "sound": 0.5, "speed": 0.7, "draw": func(p: Kit, lw: float, h: float) -> void: _leaf(p, lw, h)})
	# the way south is cut as far as the middle of the wall: the leaf there is another's
	k.flat("sp.hone", R(-0.475, 16.95, 0.475, 17.55), SY + 0.003)
	k.flat("sp.rock", R(-0.475, 16.925, 0.475, 17.55), SY + 2.1, false)
	# over the arch of the door at its head: what is left of the wall there
	k.flat("sp.rock", PackedVector2Array([V(-0.476, 13.87), V(0.0, 13.79), V(0.476, 13.87), V(0.476, 13.885), V(-0.476, 13.885)]), y0 + 2.1, false)
	for j in 10:
		var xa := -0.475 + 0.095 * j
		var xb := xa + 0.095
		k.quad("sp.rock", Vector3(xa, y0 + 2.1 - 0.16 * pow(xa / 0.475, 2.0), 13.878), Vector3(xb, y0 + 2.1 - 0.16 * pow(xb / 0.475, 2.0), 13.878), Vector3(xb, y0 + 2.11, 13.878), Vector3(xa, y0 + 2.11, 13.878), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		k.quad("sp.rock", Vector3(e * 0.475, SY, 16.925), Vector3(e * 0.475, SY, 17.55), Vector3(e * 0.475, SY + 2.1, 17.55), Vector3(e * 0.475, SY + 2.1, 16.925), Vector3(-e, 0, 0))
		k.sol_box(minf(e * 0.475, e * 1.3), SY, 16.95, maxf(e * 0.475, e * 1.3), SY + 2.3, 18.0)
	k.sol_box(-1.3, SY + 2.1, 16.95, 1.3, SY + 4.0, 18.0)
	k.sol_floor(R(-0.6, 16.6, 0.6, 18.0), SY, 0.4)
	z.bounce(Vector3(0, (SY + y0) * 0.5 + 2.0, SC.z), Vector3(3.8, 18.0, 3.8), {"energy": 1.0, "prop": 0.55, "more": true})
	z.probe(Vector3(0, y0 + 1.8, SC.z), Vector3(3.2, 4.0, 3.2), {"far": 14.0})
	z.probe(Vector3(0, SY + 2.0, SC.z), Vector3(3.2, 4.2, 3.2), {"far": 14.0})




# ------------------------------------------------------------------ WHAT IS LEFT
## a valve that is spare, lying in straw: its middle at the origin (part)
static func _spare(k: Kit) -> void:
	if k.has_part("ra_valve0"):
		return
	var p := k.part("ra_valve0", 16.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -0.075)))
	p.lathe("dr.globe", PackedVector2Array([V(0.0, 0.0), V(0.012, 0.002), V(0.030, 0.012), V(0.054, 0.040), V(0.062, 0.075), V(0.052, 0.110), V(0.034, 0.128)]), 18)
	p.lathe("ra.black", PackedVector2Array([V(0.0, 0.124), V(0.034, 0.124), V(0.040, 0.128), V(0.040, 0.158), V(0.030, 0.162), V(0.0, 0.162)]), 14)
	p.lathe("st.steel", PackedVector2Array([V(0.020, 0.050), V(0.020, 0.100), V(0.0, 0.101)]), 10)
	for j in 4:
		var a := TAU * j / 4.0
		p.tube("ra.brass", pts([[cos(a) * 0.020, 0.160, sin(a) * 0.020], [cos(a) * 0.020, 0.178, sin(a) * 0.020]]), 0.003, 5, true)
	p.pop()


static func _things(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	host.call("with_day", "dr.sky", "up", 1.0, 0.02)
	# beside the fifth door a card in a frame of brass; the number on it has been pasted over sixty times
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(CX + 1.3, 1.50, 9.50)))
	k.bx("m.brass", -0.125, -0.090, 0.0, 0.125, 0.090, 0.006, 0.002, "n")
	k.bx("si.card", -0.110, -0.075, 0.006, 0.110, 0.075, 0.009, 0.0, "n")
	k.panel("page.n", Vector3(-0.100, -0.012, 0.0095), Vector3(0.100, -0.012, 0.0095), Vector3(0.100, 0.070, 0.0095), Vector3(-0.100, 0.070, 0.0095), Vector3.BACK)
	for g in 9:
		k.push(Transform3D(Basis(Vector3.BACK, 0.05 * sin(g * 2.6)), Vector3(0.002 * sin(g * 4.0), -0.042, 0.009 + 0.0016 * g)))
		k.bx("si.card", -0.047, -0.021, 0.0, 0.047, 0.021, 0.0016, 0.0, "n")
		k.pop()
	k.panel("page.n", Vector3(-0.040, -0.060, 0.0238), Vector3(0.040, -0.060, 0.0238), Vector3(0.040, -0.026, 0.0238), Vector3(-0.040, -0.026, 0.0238), Vector3.BACK)
	k.pop()
	# on a shelf by the clocks: how one knows them by ear
	k.push(k.at(Vector3(RX1, 0, 6.15), -PI * 0.5))
	k.bx("ra.hull2", -0.32, 1.060, 0.0, 0.32, 1.092, 0.36, 0.006, "n")
	for e: float in [-0.24, 0.24]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(e, 1.06, 0.0)))
		P.slab(k, "ra.hull2", PackedVector2Array([V(0, 0), V(0, -0.26), V(0.05, -0.22), V(0.16, -0.06), V(0.30, 0)]), -0.014, 0.014)
		k.pop()
	k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, 0.08).scaled(Vector3.ONE * 0.80), Vector3(0, 1.093, 0.18)))
	k.sol_box(-0.32, 0.8, 0.0, 0.32, 1.12, 0.36)
	k.pop()
	# in the Map Makers' room, on the high chest: a book, and a leaf ruled in six
	k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, 0.10), Vector3(34.82, 1.204, 11.42)))
	k.panel("page.c", Vector3(35.08, 1.2035, 11.60), Vector3(35.36, 1.2035, 11.58), Vector3(35.33, 1.2035, 11.20), Vector3(35.06, 1.2035, 11.22), Vector3.UP)
	# under the bench: a leaf that comes out of a seam
	k.panel("page.l", Vector3(5.02, WY + 0.8135, -0.70), Vector3(5.20, WY + 0.8135, -0.68), Vector3(5.22, WY + 0.8135, -0.90), Vector3(5.04, WY + 0.8135, -0.92), Vector3.UP)
	# a block for a hat, and on its string a slip
	k.push(k.at(Vector3(5.15, WY, 10.35)))
	k.lathe("wa.wood", PackedVector2Array([V(0.0, 0.0), V(0.15, 0.0), V(0.15, 0.03), V(0.05, 0.06), V(0.022, 0.10), V(0.020, 0.70), V(0.032, 0.74), V(0.020, 0.78), V(0.018, 1.36), V(0.070, 1.38), V(0.088, 1.42), V(0.092, 1.50), V(0.078, 1.57), V(0.040, 1.61), V(0.0, 1.62)]), 20)
	k.tube("m.rope", pts([[0.0, 1.37, 0.0], [0.03, 1.37, -0.055], [0.034, 1.30, -0.062], [0.03, 1.24, -0.062]]), 0.0016, 4)
	k.bx("si.card", -0.030, 1.10, -0.066, 0.092, 1.245, -0.063)
	k.sol_cyl(Vector3.ZERO, 0.10, 1.6)
	k.pop()
	# the empty hanger has a slip of its own
	k.bx("si.card", -1.950, WY + 1.50, 6.518, -1.875, WY + 1.60, 6.5205)
	k.tube("m.rope", pts([[-1.906, WY + 1.60, 6.519], [-1.906, WY + 1.628, 6.52]]), 0.0014, 4)
	# the wall in the fifth cell is warm where somebody has leaned
	var ear := Vector3(-15.6, 0.88, 9.10)
	var st := {"n": -1, "t": 0.0}
	z.use(Vector3(-15.6, 0.9, 9.75), "Put an ear to the wall", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(-15.42, 0.92, 9.62), z.transform * Vector3(-15.75, 0.86, 9.02))):
			st["n"] = 0
			st["t"] = 0.6
			host.call("deed", "hum", "It is warm", "It hums, very low, like somebody who does not know that they are humming.\n\nAnd in the hum somebody is tapping, quickly, with one finger. It stops. Further off somebody else goes on from there.")
		return true, {"id": "hum", "name": "The wall before the mat", "sub": "A round place on it is as smooth as a bowl", "reach": 1.8, "toward": ear, "box": [ear.x - 0.17, ear.y - 0.12, 9.0, ear.x + 0.17, ear.y + 0.12, 9.16]})
	# keys. Seven people are never all quiet at once
	var words := [[1, 1, 3, 1, 0, 3], [3, 1, 3, 3, 0, 1, 1], [1, 3, 1, 0, 1, 0, 3, 3, 1], [3, 3, 1, 3, 0, 1, 3], [1, 0, 1, 1, 3], [1, 1, 1, 0, 3, 3, 3]]
	var on := {"i": 0, "w": 0, "who": 0, "t": 1.5}
	z.tick(func(dt: float) -> void:
		if int(st["n"]) >= 0:      # (through the rock)
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) < 0.0:
				var s: Array = [1, 1, 3, 1, 0, 3, 1, 3, 3, 0, 0, 1, 3]
				var n: int = st["n"]
				if n >= s.size():
					st["n"] = -1
				else:
					if int(s[n]) > 0:
						host.call("sound", "tick", z.transform * ear, 0.10 if n < 10 else 0.05)
					st["n"] = n + 1
					st["t"] = 0.10 + 0.09 * int(s[n]) + (0.25 if int(s[n]) == 0 else 0.0)
		on["t"] = float(on["t"]) - dt
		if float(on["t"]) > 0.0:
			return
		var w: Array = words[on["w"]]
		var i: int = on["i"]
		if i >= w.size():
			on["i"] = 0
			on["w"] = (int(on["w"]) + 5) % words.size()
			on["who"] = (int(on["who"]) + 3) % 8
			on["t"] = 1.2 + 3.5 * fposmod(Time.get_ticks_msec() * 0.00137, 1.0)
			return
		if int(w[i]) > 0:
			var q := _seat_at(int(on["who"]) if int(on["who"]) != 3 else 5)
			host.call("sound", "tick", z.transform * Vector3(lerpf(float(q[0]), SETC.x, 0.4), 0.8, q[1]), 0.12 if int(w[i]) == 3 else 0.08)
		on["i"] = i + 1
		on["t"] = 0.08 + 0.08 * int(w[i]) + (0.22 if int(w[i]) == 0 else 0.0))
	# before the glass
	z.use(Vector3(-2.70, WY + 1.2, 10.15), "Turn round", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(-2.72, WY + 1.60, 10.15), z.transform * Vector3(-3.92, WY + 1.45, 10.15))):
			host.call("sound", "cloth", z.transform * Vector3(-3.0, WY + 1.0, 10.15), 0.4)
			host.call("deed", "turn", "Slower", "*Slower*, says somebody with pins in their mouth.\n\n*There they walk as if the floor were dirty. Once more. And do not thank me when I let you go.*")
		return true, {"id": "turn", "name": "A glass in three leaves", "sub": "The step before it is hollow in two places", "reach": 1.9, "toward": Vector3(-3.85, WY + 1.2, 10.15), "box": [-3.96, WY + 0.06, 9.66, -3.86, WY + 2.1, 10.64]})
	# by the last door, on the rock, what one is asked last
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-0.74, SY + 1.46, SC.z + sqrt(1.6 * 1.6 - 0.74 * 0.74) - 0.05)) * Transform3D(Basis(Vector3.UP, -0.42), Vector3.ZERO))
	k.bx("si.rib", -0.10, -0.075, -0.03, 0.10, 0.075, 0.0, 0.004)
	k.bx("si.card", -0.085, -0.06, 0.0, 0.085, 0.06, 0.002)
	k.panel("page.n", Vector3(-0.078, -0.052, 0.0026), Vector3(0.078, -0.052, 0.0026), Vector3(0.078, 0.052, 0.0026), Vector3(-0.078, 0.052, 0.0026), Vector3.BACK)
	k.pop()
