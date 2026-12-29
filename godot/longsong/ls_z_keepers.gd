extends RefCounted
## THE KEEPERS' ROUND: where the people live who are there when the others sleep.
##   THE WARDEN'S GATE, nine metres above the rest, is a round room about the shaft whose outer wall is one cabinet of oiled boards, sixty-nine metres long, with a hook in it at every hand's
##     breadth: 7,413 of them. On the first 2,011, in the order in which they came, hang the keepers' watches, all wound, and all saying what the Gate says. There the row stops, in the
##     middle of a board, and the hooks go on.
##   THE ROUND is a ring of rock with eight ways out of it, and behind each, sunwise from the north, one round room with one thing in it: a balance, a table, what can be looked at, a carpet,
##     an oath, some books, some water, and four doors that lock from the inside.
## Heights are the zone's own: 0 is the Round's floor. A room is built in axes of its own (`room`): its middle the origin, +z toward the shaft and its door, +x sunwise.
const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Cat := preload("res://longsong/ls_z_catalogue.gd")

const UP := 9.0                        # the Gate's floor
const HUB := 5.3                       # the shaft's own wall, as these rooms see it
const RG := 11.0                       # the wall of watches
const RR := 9.0                        # the ring below
const RC := 16.5                       # how far out a room's middle lies
const RM := 5.3                        # ... and how far from it its wall
const WARM := Color(1.0, 0.68, 0.37)
const LOW := Color(1.0, 0.66, 0.36)
const PALE := Color(1.0, 0.86, 0.66)

## the wall of watches: how many hooks to a board, how many boards, what they are apart, where the first is (degrees), and how many of them are taken
const ROWS := 21
const BOARDS := 353
const ROW := 0.19
const HIGH := 4.35                     # the top row
const FROM := -60.0
const TAKEN := 2011
const ALONE := [250, 15]               # and one that hangs by itself, a long way on: which board, which hook

## the ways out of the Round: [width, height, rise, what its stones are of]
const DOORS := [
	[2.2, 3.0, 1.5, "m.kee_oak"], [1.8, 2.6, 1.35, "m.kee_brick"], [2.0, 2.8, 1.5, "m.kee_white"], [1.24, 2.75, 1.15, "m.kee_clay"],
	[1.6, 2.6, 1.3, "m.dry"], [1.24, 2.75, 1.15, "m.kee_sheet"], [1.8, 2.6, 1.35, "m.kee_wet"], [1.24, 2.75, 1.15, "m.kee_felt"],
]

const NOTES := [
	# the Warden's Gate
	{"kind": "look", "id": "hooks", "name": "Hooks, and nothing on them", "say": "Look at the hooks", "sub": "They go on", "f": ["gate", 150.0, 10.97, 0.0], "lp": Vector3(0.0, 1.60, 1.30), "lt": Vector3(0.0, 1.60, 0.0), "lb": [-0.70, 0.62, -0.06, 0.70, 2.40, 0.10], "wide": 1.2, "reach": 2.6,
		"title": "Seven thousand four hundred and thirteen", "text": "Hooks, one to a hand's breadth, to the end of the wall and round behind the shaft.\n\nThe first two thousand and eleven have a watch each. Whoever put up the others had done the sum."},
	{"kind": "look", "id": "lone", "name": "One, by itself", "say": "Look at the watch", "sub": "A long way after the last", "f": ["hook", 250, 15], "lp": Vector3(0.0, 0.05, 1.05), "lt": Vector3(0.0, -0.08, 0.0), "lb": [-0.06, -0.15, 0.0, 0.06, 0.02, 0.06], "reach": 2.2,
		"title": "Number five thousand two hundred and sixty-six", "text": "One watch, silver, at a number that has not been reached. It was brought by somebody who said that it was for then.\n\nIt is wound with the others."},
	{"kind": "look", "id": "bell", "name": "One that does not agree", "say": "Look at the watch", "sub": "It says something else", "f": ["hook", 70, 14], "lp": Vector3(0.0, 0.0, 1.0), "lt": Vector3(0.0, -0.08, 0.0), "lb": [-0.06, -0.15, 0.0, 0.06, 0.02, 0.06], "reach": 2.0,
		"title": "It goes by the bell upstairs", "text": "This one does not agree with the rest. It agrees with the bell upstairs, to the minute.\n\nWhoever it belonged to had asked for that. They had asked for nothing else."},
	{"kind": "look", "id": "shell", "name": "One in a shell", "say": "Look at the watch", "sub": "It is worn quite smooth", "f": ["hook", 41, 15], "lp": Vector3(0.0, 0.10, 1.0), "lt": Vector3(0.0, -0.08, 0.0), "lb": [-0.07, -0.16, 0.0, 0.07, 0.02, 0.06], "reach": 2.0,
		"title": "In a shell", "text": "A watch in a case made out of a shell, with a lid that does not shut any more.\n\nHeld to the ear, it is a watch."},
	{"kind": "read", "id": "wind", "name": "A sheet on a board", "say": "Read the sheet", "sub": "To the left of the first", "f": ["gate", -65.6, 10.97, 1.52], "lp": Vector3(0.0, 0.10, 0.95), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-0.14, -0.20, 0.0, 0.14, 0.20, 0.02], "reach": 2.0,
		"title": "Winding", "text": "All of them, every day. Four of us, from the Hearing to the Closing.\n\nEleven turns, or until it pushes back. The wooden ones nine. The one in the shell by ear.\n\nIf one has stopped: write down the hour, wind it, put it right. It is not looked up whose it was.\n\n*In another hand:* It may be looked up."},
	{"kind": "read", "id": "left", "name": "The Warden's book", "say": "Read what has been left", "sub": "This week", "f": ["gate", 56.0, 9.55, 0.764], "lp": Vector3(-0.08, 0.46, 0.95), "lt": Vector3(-0.08, 0.03, 0.0), "lb": [-0.32, -0.005, -0.20, 0.16, 0.07, 0.20], "reach": 2.1,
		"title": "Left at the Gate", "text": "*Manḍē.* One watch, steel, four minutes before the bell. Given back on Ṭyūsḍē. Its owner says that it has been slow since.\n\n*Vensḍē.* A sandglass. Asked whether that counts. Hung up.\n\n*Tarsḍē.* Nothing. Asked for the time instead: *about the Halving*. It was a quarter past. Slip.\n\n*Firaiḍē.* Somebody with nothing at all, not even an opinion. Counted their pulse for a minute. Seventy-one. Slip."},
	# the ring
	{"kind": "look", "id": "pegs", "name": "Twelve pegs", "say": "Look at the pegs", "sub": "Between the water and the quiet doors", "f": ["ring", 301.65, 9.0, 0.0], "lp": Vector3(0.0, 1.50, 1.15), "lt": Vector3(0.0, 1.55, 0.05), "lb": [-1.22, 0.42, -0.08, 1.22, 1.90, 0.25], "wide": 1.1, "reach": 2.4,
		"title": "Five of them are empty", "text": "Seven cloaks on twelve pegs. Under the other five the slats are wet, and so is the floor as far as the next door.\n\nThe seven are dry to the hem."},
	{"kind": "read", "id": "week", "name": "A slate by the clock", "say": "Read who is down", "sub": "This week, by this clock", "f": ["hub", 54.5, 5.3, 1.46], "lp": Vector3(0.0, 0.12, 0.95), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-0.27, -0.20, 0.0, 0.27, 0.20, 0.03], "reach": 2.0,
		"title": "Down", "text": "*Balance:* Mencius of Longsong, Sister Ban Zhao of Longsong.\n*Loom:* Froissart of Longsong; the other place is free.\n*Glass:* Sister Anna of Longsong, evenings.\n*Water:* it is known who.\n\n*Tarsḍē* Laozi of Longsong goes up, after nineteen days. Tell the kitchen: soup.\n\nWhoever goes up says goodbye to those who are asleep as well."},
	# the Weigh-House
	{"kind": "read", "id": "nights", "name": "The book of the nights", "say": "Read the nights", "sub": "What it weighed", "f": ["room", 0, -0.08, 0.764, -3.64, 0.0], "lp": Vector3(0.0, 0.46, 0.92), "lt": Vector3(0.0, 0.03, 0.0), "lb": [-0.24, -0.005, -0.20, 0.24, 0.07, 0.20], "reach": 2.1, "book": "kee.nights",
		"title": "What it weighed", "text": "A line for every night, a date and a weight. The weight ought to be four hundred and thirty-two.\n\nLast night there were nine hundred and ten grams too few. Beside it stands *scale checked*."},
	{"kind": "look", "id": "grains", "name": "A cup of sand", "say": "Look at the strokes", "sub": "On a ledge of its own", "f": ["wall", 0, 252.0, 5.3, 1.17], "lp": Vector3(0.0, 0.32, 0.95), "lt": Vector3(-0.02, 0.16, 0.05), "lb": [-0.30, -0.02, 0.0, 0.30, 0.40, 0.24], "reach": 2.0,
		"title": "One cup", "text": "One cup of sand, a pen, and eleven strokes in the lime.\n\nOnce a year somebody counts what is in the cup. It takes four days. There are as many as there were."},
	# the Keepers' Table
	{"kind": "look", "id": "nothere", "name": "Something scratched in the board", "say": "Look at the board", "sub": "Between two places", "f": ["wall", 1, 0.0, 1.70, 0.755], "lp": Vector3(0.0, 0.62, -0.98), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-0.17, -0.004, -0.07, 0.17, 0.012, 0.07], "reach": 2.0,
		"title": "Not here", "text": "Two words, scratched in the board where everybody can see them: *not here*.\n\nFour people have gone over them since, so that they can be read."},
	{"kind": "look", "id": "twelfth", "name": "A bowl with a lid on it", "say": "Look at the bowl", "sub": "The others have been turned over", "f": ["wall", 1, 66.82, 1.78, 0.755], "lp": Vector3(0.0, 0.55, -0.95), "lt": Vector3(0.0, 0.05, 0.0), "lb": [-0.13, 0.0, -0.11, 0.13, 0.12, 0.11], "reach": 2.0,
		"title": "The twelfth", "text": "Eleven bowls have been washed and turned over. The twelfth stands the right way up on a folded cloth, with a lid on it.\n\nIt is warm."},
	# the Open Vault
	{"kind": "read", "id": "register", "name": "The register", "say": "Read what can be looked at", "sub": "It is known by heart here", "f": ["wall", 2, 201.0, 4.90, 0.764], "lp": Vector3(0.28, 0.46, 0.92), "lt": Vector3(0.28, 0.03, 0.0), "lb": [0.04, -0.005, -0.20, 0.52, 0.07, 0.20], "reach": 2.0, "book": "kee.register",
		"title": "What can be looked at", "text": "A list of ten things, what each of them does, and how one has to behave.\n\nThe corners of the page are clean. Whoever works here does not need to look."},
	{"kind": "look", "id": "ls011", "name": "LS-011", "say": "Look at the clock", "sub": "It is going", "f": ["wall", 2, 200.0, 3.55, 1.0], "lp": Vector3(0.0, 0.40, 0.85), "lt": Vector3(0.0, 0.12, 0.0), "lb": [-0.09, 0.0, -0.06, 0.09, 0.23, 0.06], "reach": 1.8,
		"title": "LS-011", "text": "A travelling clock in a case of oak. It goes while one is walking round it.\n\nWhen one stands still to read it, it waits."},
	{"kind": "look", "id": "ls014", "name": "LS-014", "say": "Look at the abacus", "sub": "One bead is down", "f": ["wall", 2, 240.0, 3.55, 1.0], "lp": Vector3(0.0, 0.40, 0.85), "lt": Vector3(0.0, 0.12, 0.0), "lb": [-0.17, 0.0, -0.08, 0.17, 0.26, 0.08], "reach": 1.8,
		"title": "LS-014", "text": "An abacus of seven rods. One bead is down.\n\nNobody has touched it. It is looked at every morning, before anything else is."},
	{"kind": "look", "id": "ls019", "name": "LS-019", "say": "Look at the glass", "sub": "With a stopper in it", "f": ["wall", 2, 280.0, 3.55, 1.0], "lp": Vector3(0.0, 0.40, 0.85), "lt": Vector3(0.0, 0.10, 0.0), "lb": [-0.09, 0.0, -0.09, 0.09, 0.25, 0.09], "reach": 1.8,
		"title": "LS-019", "text": "A glass, a stopper, wax over the stopper. There is nothing in it that one could see.\n\nThe wax has been broken once, and put back."},
	{"kind": "look", "id": "ls023", "name": "LS-023", "say": "Look at the lamp", "sub": "It is filled", "f": ["wall", 2, 320.0, 3.55, 1.0], "lp": Vector3(0.0, 0.40, 0.85), "lt": Vector3(0.0, 0.14, 0.0), "lb": [-0.07, 0.0, -0.07, 0.11, 0.30, 0.07], "reach": 1.8,
		"title": "LS-023", "text": "A small lamp of brass, filled, with a new wick. Nobody has forbidden anybody to light it.\n\nWhere one stands to do that the floor is hardly worn."},
	{"kind": "look", "id": "ls031", "name": "LS-031", "say": "Look at the map", "sub": "The ink is dry", "f": ["wall", 2, 0.0, 3.55, 1.0], "lp": Vector3(0.0, 0.42, 0.85), "lt": Vector3(0.0, 0.10, 0.0), "lb": [-0.24, 0.0, -0.18, 0.24, 0.16, 0.18], "reach": 1.8,
		"title": "LS-031", "text": "The valley under the house from above: the slopes, the river, one bridge.\n\nThere is no bridge there today."},
	{"kind": "look", "id": "ls037", "name": "LS-037", "say": "Look at the cloth", "sub": "Under the cup, on a hook", "f": ["wall", 2, 40.0, 3.55, 1.0], "lp": Vector3(0.0, 0.22, 0.88), "lt": Vector3(0.0, -0.36, 0.20), "lb": [-0.085, -0.52, 0.16, 0.085, -0.19, 0.235], "reach": 1.8,
		"title": "LS-037", "text": "A cup of tea, and a saucer. Somebody has been expected.\n\nThe stand is wiped every evening. Every morning there is a ring on it."},
	{"kind": "look", "id": "ls042", "name": "LS-042", "say": "Look at the mask", "sub": "From behind", "f": ["wall", 2, 80.0, 3.55, 1.0], "lp": Vector3(0.0, 0.45, 0.85), "lt": Vector3(0.0, 0.20, 0.0), "lb": [-0.10, 0.0, -0.11, 0.10, 0.34, 0.07], "reach": 1.8,
		"title": "LS-042", "text": "A mask, seen from the side one puts one's face in: the marks of the gouge, a strap that has been renewed.\n\nIt has its face to the wall. That is where it is swept last, and best."},
	{"kind": "look", "id": "ls047", "name": "LS-047", "say": "Look at the canister", "sub": "Eight bolts", "f": ["wall", 2, 120.0, 3.55, 0.0], "lp": Vector3(0.0, 1.30, 0.90), "lt": Vector3(0.0, 0.40, 0.0), "lb": [-0.21, 0.0, -0.21, 0.21, 0.65, 0.21], "reach": 1.9,
		"title": "LS-047", "text": "A canister of lead, eight bolts, a cord through the handle with nothing on the end of it. It stands on the floor. There used to be something for it to stand on.\n\nThe floor has gone down by the breadth of a thumb."},
	{"kind": "look", "id": "ls055", "name": "LS-055", "say": "Look at the stand", "sub": "There is a card on it", "f": ["room", 2, 0.0, 1.0, 0.0, 0.0], "lp": Vector3(0.0, 0.40, 0.88), "lt": Vector3(0.0, 0.02, 0.0), "lb": [-0.24, -0.01, -0.24, 0.24, 0.02, 0.24], "reach": 1.8,
		"title": "LS-055", "text": "A stand, a card with a number, and in front of the card a darker place, as long as a letter.\n\nThe floor round this one is worn deeper than round any of the others."},
	{"kind": "look", "id": "ls061", "name": "LS-061", "say": "Look at the sandals", "sub": "By the door", "f": ["wall", 2, 160.0, 5.06, 0.17], "lp": Vector3(0.0, 1.05, 0.85), "lt": Vector3(0.0, 0.03, 0.0), "lb": [-0.16, 0.0, -0.17, 0.16, 0.07, 0.16], "reach": 1.9,
		"title": "LS-061", "text": "A pair of sandals, side by side, the toes to the room, as one leaves them when one will be wanting them.\n\nThe soles are worn through at the ball of the foot, and warm."},
	# the Unmaking Room
	{"kind": "look", "id": "loom", "name": "A carpet, half of it", "say": "Look at the carpet", "sub": "It is getting shorter", "f": ["room", 3, -0.75, 1.40, -1.10, 0.0], "lp": Vector3(0.0, 0.10, 1.42), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-1.15, -0.90, 0.0, 1.05, 0.55, 0.07], "wide": 1.0, "reach": 2.6,
		"title": "Sixteen years, so far", "text": "Half a carpet on a loom. The knots are being undone in the order in which they were tied, beginning with the last.\n\nThat takes as long as it took."},
	{"kind": "read", "id": "undo", "name": "A sheet on the loom", "say": "Read the sheet", "sub": "For whoever sits down here", "f": ["room", 3, 2.36, 1.45, -1.09, 0.0], "lp": Vector3(0.0, 0.10, 1.05), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-0.075, -0.12, 0.0, 0.075, 0.12, 0.012], "reach": 2.1,
		"title": "For whoever sits down here", "text": "One knot at a time. Not with a knife.\n\nOne does not step back to look at the whole of it.\n\nWhoever dreams the pattern says so in the morning, and works in the kitchen for a week.\n\n*Added, in the eleventh year:* The corner on the left has to be done twice."},
	# the Oath Room
	{"kind": "read", "id": "oath", "name": "A copybook", "say": "Read the oath", "sub": "To be learned before one goes in", "f": ["ring", 202.5, 8.65, 0.448], "lp": Vector3(-0.16, 0.72, 0.80), "lt": Vector3(-0.16, 0.02, 0.0), "lb": [-0.28, -0.002, -0.15, -0.04, 0.03, 0.15], "reach": 2.0, "book": "kee.oath",
		"title": "The oath, copied out", "text": "Copied out by whoever was going to say it next, for whoever will be next after that.\n\nIt goes nine times round. The last page has three words on it."},
	{"kind": "look", "id": "plate", "name": "A plate with holes in it", "say": "Look up", "sub": "A long way up", "f": ["room", 4, 0.0, 0.0, 0.0, 0.0], "lp": Vector3(0.0, 1.95, 0.0), "lt": Vector3(0.0, 7.30, 0.0), "lb": [-0.82, 7.20, -0.82, 0.82, 7.36, 0.82], "reach": 1.1,
		"title": "Two thousand and eleven", "text": "A plate of brass, seven metres up, and light behind it: a hole for everybody who has stood here.\n\nThey have no names, and are in no order. One can see from below where the next will be."},
	# the Sealed Library
	{"kind": "look", "id": "seals", "name": "Eight seals", "say": "Look at the seals", "sub": "Four on either side", "f": ["room", 5, 0.0, 1.20, -0.84, 0.0], "lp": Vector3(0.0, 0.30, 1.10), "lt": Vector3(0.0, 0.05, 0.0), "lb": [-0.66, -1.05, -0.03, 0.66, 1.20, 0.07], "wide": 0.5, "reach": 2.2,
		"title": "Behind glass", "text": "Glass in lead, a door in it, and on the door eight seals. Behind it some eleven hundred books stand with their backs to the wall.\n\nOne lies on the floor. Nobody has gone in to pick it up."},
	{"kind": "read", "id": "sits", "name": "A card beside a cup", "say": "Read the card", "sub": "For whoever sits with them", "f": ["room", 5, -0.15, 0.575, 1.275, 14.0], "lp": Vector3(-0.35, 0.62, 0.90), "lt": Vector3(0.0, 0.0, 0.0), "lb": [-0.06, -0.002, -0.09, 0.06, 0.014, 0.09], "reach": 2.0,
		"title": "For whoever sits with them", "text": "An hour every evening, aloud. Anything but verse. Last week it was the almanac, and they were quiet.\n\nThey are not read to about themselves.\n\nIf one of them has moved, write down which. Do not write down where to.\n\nOne does not knock on the glass."},
	# the Cistern
	{"kind": "look", "id": "eleven", "name": "Lamps over the water", "say": "Look at the lamps", "sub": "They hang in a ring", "f": ["wall", 6, 195.0, 3.85, 2.16], "lp": Vector3(0.05, -0.55, -0.90), "lt": Vector3(0.0, -0.05, 0.0), "lb": [-0.09, -0.13, -0.09, 0.09, 0.10, 0.09], "reach": 1.9,
		"title": "Eleven", "text": "Eleven lamps in a ring over black water. They are filled every evening, and it has never taken more oil than eleven need.\n\nThere are twelve in the water."},
	# the Quiet Cells
	{"kind": "look", "id": "bolt", "name": "A bolt", "say": "Look at the bolt", "sub": "On the inside", "f": ["fan", 0, 9.3, 4.622, 1.12], "lp": Vector3(-0.10, 0.35, 1.0), "lt": Vector3(0.03, 0.0, 0.0), "lb": [-0.14, -0.07, 0.0, 0.22, 0.05, 0.07], "reach": 2.0,
		"title": "On this side", "text": "A bolt as thick as a thumb, greased, on this side of the door.\n\nThere is none on the other, and no mark of there ever having been one."},
	{"kind": "read", "id": "ask", "name": "A card by the cups", "say": "Read the card", "sub": "Before the four doors", "f": ["wall", 7, 209.0, 5.04, 0.80], "lp": Vector3(0.45, 0.45, 0.85), "lt": Vector3(0.45, 0.0, 0.02), "lb": [0.37, -0.002, -0.09, 0.53, 0.012, 0.13], "reach": 2.0,
		"title": "What one may ask for", "text": "A blanket. A second blanket.\nTea.\nSomebody who sits outside and says nothing.\nSomebody who sits outside and talks about something else.\nTo have the light left on. So far nobody has asked for the other thing.\n\nOne need not say what it was. One may."},
]

const LIES := [
	["gear", -10.020, 9.760, -2.109, 24.0, "For one that runs fast", 1],
	["lens", -10.251, 9.760, -2.854, 50.0, "For whoever has to look closer", 1],
	["slip", 7.363, 9.760, -5.859, -30.0, "No name on it, and no hour", 1],
	["salt", 15.288, 0.895, -15.061, 20.0, "For the tea", 1],
	["bun", 14.962, 0.895, -15.358, 60.0, "This morning's, and the last", 1],
]

const HOLDS := [
	{"is": "casket", "id": "kee.asked", "p": Vector3(8.303, 9.760, -4.804), "yaw": -56.0, "w": 0.34, "d": 0.24, "h": 0.17, "name": "A box on the Warden's table", "sub": "Not asked for again", "says": "Whatever was left here, and never fetched. Each has a slip on it with a day, and no year.",
		"in": [{"name": "In the box", "sub": "Some of it is still going", "with": [["watch", 1], ["beads", 1], ["glasslet", 1]]}]},
	{"is": "coffer", "id": "kee.up", "p": Vector3(-3.329, 0.0, -8.038), "yaw": 22.5, "w": 1.10, "d": 0.48, "h": 0.50, "name": "A chest by the last door", "sub": "For whoever goes up", "says": "It is given to whoever goes up again, so that they have something in their hands when the door opens.",
		"in": [{"name": "In the chest", "sub": "One of each, as a rule", "with": [["honey", 1], ["soap", 1], ["scarf", 1], ["apricots", 1]]}]},
]

const HINTS := {
	"Hang up one's watch": {"kind": "use", "id": "watch", "name": "An empty hook", "sub": "At the height of one's hand"},
	"Leave the time": {"kind": "use", "id": "slip", "name": "An empty hook", "sub": "At the height of one's hand"},
	"Push the ladder along": {"kind": "use", "id": "ladder", "name": "A ladder on a rail", "sub": "It runs from the first to the last"},
	"Weigh the day": {"kind": "use", "id": "weigh", "name": "The balance", "sub": "It never quite stands still"},
	"Light it": {"kind": "use", "id": "past", "name": "LS-023", "sub": "It is filled"},
	"Push the bead up": {"kind": "use", "id": "bead", "name": "LS-014", "sub": "One bead is down"},
	"Drink it": {"kind": "use", "id": "cup", "name": "LS-037", "sub": "It steams"},
	"Undo a knot": {"kind": "use", "id": "knot", "name": "A carpet, half of it", "sub": "Beginning with the last"},
	"Sit with them for an hour": {"kind": "use", "id": "sit", "name": "A chair before the glass", "sub": "Somebody has just got up from it"},
	"Lie down for an hour": {"kind": "use", "id": "lie", "name": "A mattress, and felt to the ceiling", "sub": "It has been made up"},
	"Put a hand in": {"kind": "use", "id": "hand", "name": "Black water", "sub": "There is no smell to it"},
}

const LINES := {}


## what a row of NOTES stands at: +z to whoever reads it
static func frame(f: Array) -> Transform3D:
	match str(f[0]):
		"gate": return at_wall(f[1], f[2], UP + float(f[3]))
		"hook": return hook(f[1], f[2])
		"hub": return at_wall(f[1], f[2], f[3]) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		"room": return room(f[1]) * Transform3D(Basis(Vector3.UP, deg_to_rad(f[5])), Vector3(f[2], f[3], f[4]))
		"wall": return room(f[1]) * at_wall(f[2], f[3], f[4])
		"fan": return room(7) * Transform3D(S.turn(CELLS[f[1]]).basis * Basis(Vector3.UP, PI), fan(f[3], float(CELLS[f[1]]) + float(f[2]), f[4]))
	return at_wall(f[1], f[2], f[3])


static func placed(q: Dictionary) -> Dictionary:
	if not q.has("f"):
		return {}
	var f := frame(q["f"])
	var a: Array = q["lb"]
	var b: AABB = (f * AABB(Vector3(a[0], a[1], a[2]), Vector3(a[3] - a[0], a[4] - a[1], a[5] - a[2]))).abs()
	return {"p": f * (q["lp"] as Vector3), "toward": f * (q["lt"] as Vector3), "box": [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.tuff", "m.kee_tuff", {"tint": Vector3(0.92, 0.80, 0.64), "sat": 0.7, "macro_k": 0.6})
	LsMats.variant(m, "m.lime", "m.kee_lime", {"tint": Vector3(1.02, 0.92, 0.74), "macro_k": 0.5})
	LsMats.variant(m, "m.lime", "m.kee_smoke", {"tint": Vector3(0.34, 0.27, 0.20), "macro_k": 0.9})
	LsMats.variant(m, "m.brick", "m.kee_brick", {"tint": Vector3(0.88, 0.70, 0.52), "sat": 0.62, "macro_k": 0.5})
	LsMats.variant(m, "m.brick", "m.kee_web", {"tint": Vector3(1.02, 0.86, 0.66), "sat": 0.55, "macro_k": 0.5})
	LsMats.variant(m, "m.brickr", "m.kee_wet", {"tint": Vector3(0.60, 0.52, 0.44), "sat": 0.26, "macro_k": 0.7, "rough_mul": 0.72})
	LsMats.variant(m, "m.white", "m.kee_white", {"tint": Vector3(1.02, 1.00, 0.95), "macro_k": 0.2, "nscale": 0.25})
	LsMats.variant(m, "m.mold", "m.kee_plain", {"tint": Vector3(0.94, 0.92, 0.88), "macro_k": 0.15})
	LsMats.variant(m, "m.mold", "m.kee_bell", {"tint": Vector3(0.94, 0.92, 0.88), "macro_k": 0.15})      # (the same, where a light stands in it)
	LsMats.variant(m, "m.terra", "m.kee_clay", {"tint": Vector3(0.80, 0.61, 0.46), "sat": 0.45, "macro_k": 0.5})
	LsMats.variant(m, "m.pot", "m.kee_pot", {"tint": Vector3(0.62, 0.52, 0.42), "sat": 0.42, "macro_k": 0.6})
	LsMats.variant(m, "m.bas", "m.kee_black", {"tint": Vector3(0.62, 0.62, 0.64)})
	LsMats.variant(m, "m.dry", "m.kee_dry", {"tint": Vector3(0.50, 0.49, 0.48), "macro_k": 0.6})
	LsMats.variant(m, "m.lead", "m.kee_lead", {"tint": Vector3(0.34, 0.37, 0.41), "metal": 0.35})
	LsMats.variant(m, "m.lead", "m.kee_sheet", {"tint": Vector3(2.50, 2.48, 2.44), "metal": 0.22})      # (lead beaten flat, on a door)
	LsMats.variant(m, "m.gran", "m.kee_rib", {"tint": Vector3(0.90, 0.86, 0.78), "macro_k": 0.4})
	LsMats.variant(m, "m.timb", "m.kee_oak", {"tint": Vector3(0.82, 0.65, 0.46), "sat": 0.52, "nscale": 0.4})
	LsMats.variant(m, "m.timb", "m.kee_oakd", {"tint": Vector3(0.38, 0.29, 0.21), "sat": 0.46, "nscale": 0.35, "rough_mul": 0.6, "rough_add": 0.14})
	LsMats.variant(m, "m.pale", "m.kee_ash", {"tint": Vector3(1.0, 0.90, 0.74), "sat": 0.65})
	LsMats.variant(m, "f.gran", "f.kee_gate", {"tint": Vector3(0.62, 0.56, 0.48)})
	LsMats.variant(m, "m.flag", "f.kee_round", {"tint": Vector3(1.42, 1.32, 1.17)})
	LsMats.variant(m, "m.flag", "f.kee_weigh", {"tint": Vector3(1.06, 0.98, 0.84), "tile": 2.0})
	LsMats.variant(m, "f.brick", "f.kee_table", {"tint": Vector3(0.98, 0.88, 0.76), "sat": 0.38})
	LsMats.variant(m, "m.shell", "f.kee_open", {"tint": Vector3(0.70, 0.69, 0.66), "sat": 0.4})
	LsMats.variant(m, "m.shell", "f.kee_track", {"tint": Vector3(0.46, 0.44, 0.40), "sat": 0.4, "rough_mul": 0.35})
	LsMats.variant(m, "f.honey", "f.kee_loom", {"tint": Vector3(0.90, 0.80, 0.66), "sat": 0.42})
	LsMats.variant(m, "f.wood", "f.kee_seal", {"tint": Vector3(0.88, 0.72, 0.54), "sat": 0.7})
	LsMats.variant(m, "c.wool", "c.kee_run", {"tint": Vector3(0.30, 0.275, 0.24)})
	LsMats.variant(m, "c.wool", "c.kee_felt", {"tint": Vector3(0.40, 0.42, 0.36), "tile": 0.7})
	LsMats.variant(m, "c.wool", "c.kee_feltd", {"tint": Vector3(0.22, 0.235, 0.20), "tile": 0.7})
	LsMats.variant(m, "c.wool", "c.kee_rust", {"tint": Vector3(0.40, 0.20, 0.125)})
	LsMats.variant(m, "c.wool", "m.kee_felt", {"tint": Vector3(0.44, 0.45, 0.39), "tile": 0.7})
	LsMats.variant(m, "c.felt", "m.kee_green", {"tint": Vector3(0.11, 0.23, 0.16)})
	LsMats.variant(m, "m.lead", "m.kee_silver", {"tint": Vector3(1.05, 1.04, 0.99), "metal": 0.95, "rough_mul": 0.45, "cast": false})
	LsMats.variant(m, "m.lead", "m.kee_tin", {"tint": Vector3(0.62, 0.63, 0.62), "metal": 0.7, "rough_mul": 0.8, "cast": false})
	LsMats.variant(m, "m.iron", "m.kee_iron", {"tint": Vector3(0.55, 0.53, 0.50), "rough_mul": 0.8})
	LsMats.variant(m, "m.brzd", "m.kee_copper", {"tint": Vector3(0.62, 0.36, 0.24), "metal": 0.8})
	LsMats.variant(m, "m.lead", "m.kee_dark", {"tint": Vector3(0.05, 0.055, 0.055), "metal": 0.0, "rough_mul": 0.25})
	LsMats.variant(m, "m.mold", "m.kee_shell", {"tint": Vector3(1.05, 0.96, 0.86), "rough_mul": 0.4})
	LsMats.variant(m, "m.lack", "m.kee_wax", {"tint": Vector3(2.4, 0.16, 0.10), "rough_mul": 0.9})
	LsMats.variant(m, "m.parch", "m.kee_slip", {"tint": Vector3(0.90, 0.84, 0.70)})
	LsMats.variant(m, "c.wool", "c.kee_rope", {"tint": Vector3(0.62, 0.56, 0.42), "tile": 0.16, "nscale": 1.6})
	m.call("add", "m.kee_calf", {"lib": "leather.polished", "tile": 0.5, "tint": "5a3a2a", "gain": 0.9, "nscale": 0.6, "macro_k": 0.3, "both": true})
	m.call("add", "m.kee_vell", {"lib": "paper.parchment", "tile": 0.6, "tint": "d8c49c", "gain": 0.9, "nscale": 0.4, "macro_k": 0.4, "both": true})
	LsMats.variant(m, "c.wool", "m.kee_yarn", {"tint": Vector3(0.74, 0.66, 0.52), "tile": 0.3, "cast": false})
	LsMats.variant(m, "m.brick", "m.kee_web2", {"tint": Vector3(0.74, 0.62, 0.50), "sat": 0.34, "macro_k": 0.7, "rough_mul": 0.85})
	LsMats.variant(m, "m.flag", "f.kee_wet", {"tint": Vector3(0.46, 0.43, 0.38), "rough_mul": 0.45})
	LsMats.variant(m, "c.wool", "f.kee_quiet", {"tint": Vector3(0.27, 0.28, 0.24), "tile": 0.8})
	LsMats.variant(m, "m.lead", "m.kee_dye0", {"tint": Vector3(0.30, 0.018, 0.014), "metal": 0.0, "rough_mul": 0.2})
	LsMats.variant(m, "m.lead", "m.kee_dye1", {"tint": Vector3(0.42, 0.15, 0.11), "metal": 0.0, "rough_mul": 0.2})
	LsMats.variant(m, "m.lead", "m.kee_dye2", {"tint": Vector3(0.13, 0.12, 0.105), "metal": 0.0, "rough_mul": 0.2})
	LsMats.variant(m, "m.lead", "m.kee_tea", {"tint": Vector3(0.36, 0.20, 0.10), "metal": 0.0, "rough_mul": 0.25})
	# nine wools, from what was dyed deepest to what never was
	for i in 9:
		var t := i / 8.0
		LsMats.variant(m, "c.wool", ["c.kee_w0", "c.kee_w1", "c.kee_w2", "c.kee_w3", "c.kee_w4", "c.kee_w5", "c.kee_w6", "c.kee_w7", "c.kee_w8"][i], {"tint": Vector3(0.40, 0.045, 0.030).lerp(Vector3(0.80, 0.72, 0.58), pow(t, 0.8)), "tile": 0.35})
	_own(m, "m.kee_dial", "ls_keepers_dial", {}, {"gi": Color(0.42, 0.40, 0.36), "cast": false})
	_own(m, "m.kee_dialb", "ls_keepers_dial", {}, {"gi": Color(0.42, 0.40, 0.36), "cast": false})
	_own(m, "m.kee_dialx", "ls_keepers_dial", {}, {"gi": Color(0.42, 0.40, 0.36), "cast": false})
	_own(m, "m.kee_board", "ls_keepers_board", {"alb": ["wood.timber", "albedo"], "nrm": ["wood.timber", "normal"], "cell": V(TAU * (RG - 0.03) / BOARDS, ROW), "taken": float(TAKEN), "alone": V(ALONE[0], ALONE[1])}, {"gi": Color(0.105, 0.072, 0.046)})
	_own(m, "f.kee_oath", "ls_keepers_oath", {"alb": ["stone.basalt.polished", "albedo"], "nrm": ["stone.basalt.polished", "normal"], "rgh": ["stone.basalt.polished", "roughness"], "from": OATH_R, "pitch": OATH_P}, {"gi": Color(0.035, 0.035, 0.036)})
	_own(m, "m.kee_stars", "ls_keepers_plate", {"pic": holes(), "next": next_hole()}, {"gi": Color(0.20, 0.14, 0.07), "lit": 1.0, "cast": false})
	_own(m, "m.kee_warp", "ls_keepers_warp", {"pic": ["../patterns/order/rug", "albedo"], "wool": ["cloth.wool.fulled", "albedo"]}, {"gi": Color(0.20, 0.09, 0.06), "cast": false})
	_own(m, "m.kee_water", "ls_keepers_water", {}, {"gi": Color(0.01, 0.012, 0.012), "cast": false})
	_own(m, "m.kee_wets", "ls_keepers_wet", {}, {"gi": Color(0.05, 0.045, 0.035), "cast": false})
	_own(m, "m.kee_pane", "ls_keepers_pane", {}, {"gi": Color(0.02, 0.022, 0.022), "cast": false})
	_own(m, "m.kee_backs", "ls_deep_spines", {"pic": ["../patterns/order/mural-cataclysm", "albedo"], "nrm": ["cloth.wool.fulled", "normal"], "kind": 1, "cell": 0.42, "room": 0.385}, {"gi": Color(0.20, 0.16, 0.10)})


static func _own(m: RefCounted, key: String, shader: String, set_: Dictionary, o: Dictionary) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/%s.gdshader" % shader)
	for q: String in set_:
		s.set_shader_parameter(q, m.call("tex", set_[q][0], set_[q][1]) if set_[q] is Array else set_[q])
	m.call("add", key, {"mat": s}.merged(o))


## the plate over the Oath: a hole for everybody who has said it, laid out as seeds lie in a flower. As a picture, for the plate and for the lamp that shines through it
static var _holes: ImageTexture = null

static func holes() -> ImageTexture:
	if _holes != null:
		return _holes
	var n := 1024
	var im := Image.create(n, n, true, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 1))
	var g := PI * (3.0 - sqrt(5.0))
	for i in TAKEN:
		var r := 0.47 * sqrt((i + 1.5) / (TAKEN + 2.0)) * n
		var c := V(n * 0.5 + cos(i * g) * r, n * 0.5 + sin(i * g) * r)
		for y in range(int(c.y) - 5, int(c.y) + 6):
			for x in range(int(c.x) - 5, int(c.x) + 6):
				var f := clampf(3.9 - c.distance_to(V(x + 0.5, y + 0.5)), 0.0, 1.0)
				if f > 0.0:
					im.set_pixel(x, y, Color(f, f, f, 1).lerp(im.get_pixel(x, y), 0.0 if f >= im.get_pixel(x, y).r else 1.0))
	im.generate_mipmaps()
	_holes = ImageTexture.create_from_image(im)
	return _holes


static func next_hole() -> Vector2:
	var g := PI * (3.0 - sqrt(5.0))
	var r := 0.47 * sqrt((TAKEN + 1.5) / (TAKEN + 2.0))
	return V(0.5 + cos(TAKEN * g) * r, 0.5 + sin(TAKEN * g) * r)


# ------------------------------------------------------------------ where things are
## a room of the eight, in its own axes: its middle the origin, +z toward the shaft and the door, +x sunwise
static func room(i: int) -> Transform3D:
	return S.turn(45.0 * i) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -RC))


## a place on a round wall round the origin, at an azimuth of these axes: +z to the middle, +x sunwise, `out` before the wall
static func at_wall(az: float, r: float, y := 0.0) -> Transform3D:
	return S.turn(az, y) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -r))


## a hook's place in the wall of watches, by its board and its row: the wall's face, +z into the room
static func hook(b: int, q: int) -> Transform3D:
	return at_wall(FROM + (b + 0.5) * 360.0 / BOARDS, RG - 0.03, UP + HIGH - ROW * q)


static func _ring(r: float, n: int, c := Vector2.ZERO) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n:
		p.append(c + V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return p


## a ring of one stuff between two radii and two heights, the four sides of it (i its inner, o its outer, b, t)
static func _hoop(k: Kit, key: String, r0: float, r1: float, y0: float, y1: float, a0 := 0.0, a1 := 360.0, skip := "") -> void:
	var f := deg_to_rad(a0 - 90.0)
	var t := deg_to_rad(a1 - 90.0)
	var n := maxi(3, ceili((a1 - a0) / 5.0))
	for q: Array in [["i", V(r0, y1), V(r0, y0)], ["b", V(r0, y0), V(r1, y0)], ["o", V(r1, y0), V(r1, y1)], ["t", V(r1, y1), V(r0, y1)]]:
		if not skip.contains(q[0]):
			k.lathe(key, PackedVector2Array([q[1], q[2]]), n, f, t)


static func _seat(xf: Transform3D, to: float) -> Array:
	return [snappedf(xf.origin.x, 0.001), snappedf(xf.origin.y, 0.001), snappedf(xf.origin.z, 0.001), fposmod(to, 360.0)]


# ------------------------------------------------------------------ the lamp that burns low and long
## a glass of oil with a wick afloat in it, in a ring of brass on three chains (part); hung from the origin, its flame 0.40 under it
static func _lamp(k: Kit) -> String:
	if k.has_part("kee_lamp"):
		return "kee_lamp"
	var p := k.part("kee_lamp", 0.0)
	k.shadeless("kee_lamp")
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		p.tube("m.brass", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(cos(a) * 0.068, -0.40, sin(a) * 0.068)]), 0.0022, 4)
		p.ball("m.brass", Vector3(cos(a) * 0.069, -0.405, sin(a) * 0.069), 0.008, 6)
	p.lathe("m.brass", PackedVector2Array([V(0.0, -0.045), V(0.016, -0.030), V(0.014, -0.010), V(0.0, 0.0)]), 10)
	p.lathe("m.brass", PackedVector2Array([V(0.058, -0.418), V(0.072, -0.416), V(0.072, -0.396), V(0.062, -0.392)]), 22)
	p.lathe("g.oil", PackedVector2Array([V(0.0, -0.500), V(0.022, -0.496), V(0.046, -0.470), V(0.056, -0.436), V(0.058, -0.414), V(0.0, -0.412)]), 20)
	p.lathe("m.brass", PackedVector2Array([V(0.0, -0.530), V(0.008, -0.522), V(0.004, -0.506), V(0.020, -0.498)]), 10)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.412, 0)))
	P.flame(p, 0.030, 0.075)
	p.pop()
	return "kee_lamp"


## ... let down from `top` so that its flame is at p. (All of them are in a kit of their own, which the bounce bake does not see: a lamp that casts shadows and stands in a cell of its
## own brass gives a room nothing back)
static func _hang_lamp(k: Kit, z: Variant, p: Vector3, top: float, nm: String, col := WARM, e := 1.2, far := 6.5, o := {}) -> OmniLight3D:
	var l: Kit = z.get_meta("lampkit")
	l.push(k.xf)
	l.put(_lamp(l), l.at(p + Vector3(0, 0.40, 0)))
	if top > p.y + 0.42:
		l.tube("m.kee_iron", PackedVector3Array([p + Vector3(0, 0.38, 0), Vector3(p.x, top, p.z)]), 0.0045, 5)
	l.pop()
	return z.omni(k.xf * (p + Vector3(0, 0.02, 0)), col, e, far, {"att": 1.15, "name": nm, "size": 0.03}.merged(o, true))


## a shadow that is only drawn for whoever is within d metres of its lamp; the light is always there. (From the ring one has fifteen such lamps before one, through two metres of
## rock, and with all of their shadows on, every one was drawn anew in every frame although nothing moved: 990 draw calls. With the near ones only they are drawn once and kept)
static func _shade(l: Light3D, d: float) -> void:
	l.distance_fade_enabled = true
	l.distance_fade_begin = 90.0
	l.distance_fade_length = 2.0
	l.distance_fade_shadow = d - 2.0


# ------------------------------------------------------------------ THE WARDEN'S GATE
static func gate_y(r: float) -> float:
	return 5.32 - 2.36 * pow((11.0 - r) / 5.7, 2.0)


static func _gate(k: Kit, z: Variant) -> void:
	k.push(k.at(Vector3(0, UP, 0)))
	# the shaft's wall, and the two ways out of it
	var hub := M.Bow.new(V(0, 0), HUB, -20.0, 340.0, false, 2.5)
	var ops: Array = []
	for a: float in [0.0, 180.0]:
		ops.append({"az": a, "w": 1.5, "h": 2.5, "rise": 1.45, "n": 12, "deep": 0.5, "trim": ["m.kee_rib", 0.17, 0.05]})
	M.wall(k, "m.kee_tuff", hub, 0.5, 0.0, gate_y(HUB) + 0.06, ops, {"revkey": "m.kee_rib", "sillkey": "m.kee_rib", "back": true, "backkey": "m.black"})
	var gaps: Array = []
	for a: float in [0.0, 180.0]:
		gaps.append(V(hub.at(a) - 0.93, hub.at(a) + 0.93))
	P.mould(k, "m.kee_rib", hub, 0.0, P.skirting(0.28, 0.06), gaps)
	# the floor: flags, a runner of felt where one walks along the wall, a brass stud for every hundred
	for j in 36:
		k.flat("f.kee_gate", S.sector(4.7, RG + 0.02, 10.0 * j, 10.0 * j + 10.0, 3), 0.0)
	Cat.block(k, 4.6, RG + 0.7, 0.0, 360.0, -0.5, 0.0, 11.25)
	Cat.block(k, RG - 0.03, RG + 0.6, 0.0, 360.0, 0.0, 5.3, 11.25)
	var r0 := 9.05
	var r1 := 10.12
	var e0 := FROM - 3.0
	for j in 26:
		var a := e0 + 4.0 * j
		k.flat("c.kee_run", S.sector(r0, r1, a, a + 4.0, 2), 0.007)
		for r: float in [r0 + 0.05, r1 - 0.09]:
			k.flat("c.maro", S.sector(r, r + 0.04, a, a + 4.0, 2), 0.0085)
	for i in range(1, TAKEN / 100 + 1):
		var b := int(floorf((100.0 * i - 1.0) / ROWS))
		k.push(at_wall(FROM + (b + 0.5) * 360.0 / BOARDS, 10.40))
		k.lathe("m.brass", PackedVector2Array([V(0.034, 0.0), V(0.032, 0.004), V(0.020, 0.009), V(0.0, 0.0105)]), 14)
		if i % 10 == 0:
			k.band("m.brass", _ring(0.058, 20), _ring(0.050, 20), 0.003)
		k.pop()
	# the wall: a plinth, boards from floor to cornice, and over them lime up to the vault
	_hoop(k, "m.kee_rib", RG - 0.10, RG, 0.0, 0.26, 0.0, 360.0, "ob")
	var top := 4.66
	for b in BOARDS:
		var a0 := FROM + b * 360.0 / BOARDS
		var a1 := FROM + (b + 1) * 360.0 / BOARDS
		var n0 := S.pol(-1.0, a0)
		var n1 := S.pol(-1.0, a1)
		var r := RG - 0.03
		M.q4(k, "m.kee_board", [S.pol(r, a0, 0.25), S.pol(r, a1, 0.25), S.pol(r, a1, top), S.pol(r, a0, top)], [n0, n1, n1, n0], [V(b, (HIGH - 0.25) / ROW), V(b + 1, (HIGH - 0.25) / ROW), V(b + 1, (HIGH - top) / ROW), V(b, (HIGH - top) / ROW)])
	var wall := M.Bow.new(V(0, 0), RG - 0.03, FROM, FROM + 360.0, true, 5.0)
	P.mould(k, "m.kee_oakd", wall, top - 0.03, PackedVector2Array([V(0.0, 0.0), V(0.045, 0.02), V(0.055, 0.06), V(0.10, 0.10), V(0.115, 0.15), V(0.0, 0.16)]))
	_hoop(k, "m.kee_lime", RG - 0.03, RG, top + 0.10, 5.40, 0.0, 360.0, "obt")
	# (the rail the ladder runs on)
	var rail := PackedVector3Array()
	for j in 73:
		rail.append(S.pol(RG - 0.22, FROM - 4.0 + (104.0 * j / 72.0), 4.60))
	k.tube("m.brass", rail, 0.014, 8, true)
	for j in 14:
		var a := FROM - 3.0 + 102.0 * j / 13.0
		k.tube("m.brass", PackedVector3Array([S.pol(RG - 0.02, a, 4.66), S.pol(RG - 0.22, a, 4.60)]), 0.008, 6)
	# the vault: thin brick, half of a parabola, from the shaft up to the wall; and twenty-four ribs, as an umbrella has them
	var prof := PackedVector2Array()
	for j in 17:
		var r := lerpf(HUB - 0.02, RG + 0.02, j / 16.0)
		prof.append(V(r, gate_y(r)))
	k.lathe("m.kee_web", prof, 96)
	for i in 24:
		_gate_rib(k, 7.5 + 15.0 * i)
	_hooks(k)
	_watches(k)
	k.pop()


static func _gate_rib(k: Kit, az: float) -> void:
	k.push(S.turn(az))
	var w := 0.052
	var n := 12
	var was: Array = []
	var acc := 0.0
	for j in n + 1:
		var r := lerpf(HUB, RG - 0.03, float(j) / n)
		var s := 2.0 * 2.36 * (11.0 - r) / (5.7 * 5.7)      # (its slope)
		var nn := Vector3(0, -1.0, -s).normalized()      # down, and away from the shaft: the vault falls toward it
		var hi := Vector3(0, gate_y(r) + 0.01, -r)
		var lo := hi + nn * lerpf(0.21, 0.13, float(j) / n)
		if j > 0:
			var l := (hi - (was[0] as Vector3)).length()
			M.q4(k, "m.kee_oakd", [was[1] + Vector3(-w, 0, 0), was[1] + Vector3(w, 0, 0), lo + Vector3(w, 0, 0), lo + Vector3(-w, 0, 0)], [was[2], was[2], nn, nn], [V(acc, -w), V(acc, w), V(acc + l, w), V(acc + l, -w)])
			for e: float in [-1.0, 1.0]:
				M.q4(k, "m.kee_oakd", [was[1] + Vector3(e * w, 0, 0), lo + Vector3(e * w, 0, 0), hi + Vector3(e * w, 0, 0), was[0] + Vector3(e * w, 0, 0)], [Vector3(e, 0, 0), Vector3(e, 0, 0), Vector3(e, 0, 0), Vector3(e, 0, 0)], [V(acc, 0), V(acc + l, 0), V(acc + l, 0.2), V(acc, 0.2)])
			acc += l
		was = [hi, lo, nn]
	# what it stands on, at the shaft: a stone that has been let into the wall for it
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, gate_y(HUB) - 0.20, -HUB)))
	k.prism("m.kee_rib", PackedVector2Array([V(-0.10, -0.02), V(0.10, -0.02), V(0.10, 0.20), V(-0.10, 0.20)]), -0.02, 0.05)
	k.taper("m.kee_rib", PackedVector2Array([V(-0.035, -0.02), V(0.035, -0.02), V(0.035, 0.03), V(-0.035, 0.03)]), -0.30, PackedVector2Array([V(-0.10, -0.02), V(0.10, -0.02), V(0.10, 0.20), V(-0.10, 0.20)]), -0.02)
	k.pop()
	k.pop()


## the hooks: every one, whether anything hangs on it or not
static func _hooks(k: Kit) -> void:
	var a := k.part("kee_hook", 0.0)
	k.shadeless("kee_hook")
	k.set_meta("watches", (k.get_meta("watches", []) as Array) + ["P_kee_hook"])      # (both kinds: they are drawn when the watches are)
	a.tube("m.brassl", PackedVector3Array([Vector3(0, 0, -0.004), Vector3(0, -0.004, 0.026), Vector3(0, 0.014, 0.034)]), 0.0034, 3)
	var c := k.part("kee_hook0", 0.0)
	k.shadeless("kee_hook0")
	c.tube("m.brassl", PackedVector3Array([Vector3(0, 0, -0.004), Vector3(0, 0.002, 0.030)]), 0.0034, 3)
	var inv := Transform3D(Basis.IDENTITY, Vector3(0, -UP, 0))
	for b in BOARDS:
		for q in ROWS:
			k.put("kee_hook0" if b * ROWS + q < TAKEN else "kee_hook", inv * hook(b, q))


## a watch's face: a disc of UV 0..1, twelve o'clock up
static func _dial(k: Kit, c: Vector3, r: float, n := 10, key := "m.kee_dial") -> void:
	for j in range(0, n, 2):
		var q: Array = [c]
		var u: Array = [V(0.5, 0.5)]
		for i in 3:
			var a := TAU * (j + i) / n
			q.append(c + Vector3(sin(a) * r, cos(a) * r, 0))
			u.append(V(0.5 + 0.5 * sin(a), 0.5 - 0.5 * cos(a)))
		M.q4(k, key, q, [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], u)


## (a lathe that stands out of the wall: its profile's y is how far)
static func _out(k: Kit, key: String, c: Vector3, prof: PackedVector2Array, seg: int) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
	k.lathe(key, prof, seg)
	k.pop()


static func _bow(p: Kit, key: String) -> void:
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.008, 0.018)))
	p.band(key, _ring(0.0165, 8), _ring(0.0110, 8), 0.0)
	p.pop()
	p.bx(key, -0.0065, -0.040, 0.008, 0.0065, -0.022, 0.022, 0.0, "nt")


## one kind of watch (part), hung from the origin on the wall's face, +z into the room. what: open lid clock wrist lever wood tin
static func _watch(k: Kit, what: String, key: String, r := 0.043) -> String:
	var nm := "kee_%s_%d_%s" % [what, roundi(r * 1000.0), key.get_slice("_", key.count("_"))]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)
	k.set_meta("watches", (k.get_meta("watches", []) as Array) + ["P_" + nm])
	var c := Vector3(0, -r - 0.036, 0.004)
	match what:
		"open", "lid":
			_bow(p, key)
			_out(p, key, c, PackedVector2Array([V(r, 0.0), V(r, r * 0.30), V(r * 0.87, r * 0.44)]), 12)
			_dial(p, c + Vector3(0, 0, r * 0.42), r * 0.88)
			if what == "lid":
				p.push(Transform3D(Basis(Vector3.UP, 0.75), c + Vector3(-r * 0.98, 0, r * 0.3)) * Transform3D(Basis.IDENTITY, Vector3(-r * 0.97, 0, 0)))
				_out(p, key, Vector3.ZERO, PackedVector2Array([V(r * 0.97, 0.0), V(r * 0.93, 0.004), V(r * 0.80, 0.001), V(0.0, -0.002)]), 12)
				p.pop()
		"clock":
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.020, 0.020)))
			p.band(key, _ring(0.027, 8), _ring(0.021, 8), 0.0)
			p.pop()
			p.bx(key, -0.046, -0.142, 0.0, 0.046, -0.036, 0.042, 0.0, "n")
			p.bx("m.kee_wax", -0.040, -0.136, 0.042, 0.040, -0.042, 0.0425, 0.0, "nsewtb")
			_dial(p, Vector3(0, -0.089, 0.0432), 0.040)
		"wrist":
			for q: Array in [[-0.002, -0.052, 0.010, 0.016], [-0.098, -0.150, 0.016, 0.008]]:
				p.quad("m.kee_calf", Vector3(-0.0105, q[1], q[3]), Vector3(0.0105, q[1], q[3]), Vector3(0.0105, q[0], q[2]), Vector3(-0.0105, q[0], q[2]), Vector3.BACK)
			_out(p, key, Vector3(0, -0.075, 0.006), PackedVector2Array([V(r, 0.0), V(r, 0.009), V(r * 0.86, 0.013)]), 10)
			_dial(p, Vector3(0, -0.075, 0.0186), r * 0.88, 8)
		"lever":
			p.bx(key, -0.008, -0.030, 0.0, 0.008, 0.004, 0.012, 0.0, "n")
			c = Vector3(0, -r - 0.020, 0.0)
			_out(p, key, c, PackedVector2Array([V(r, 0.0), V(r, 0.022), V(r * 0.93, 0.032), V(r * 0.82, 0.027)]), 14)
			_dial(p, c + Vector3(0, 0, 0.0268), r * 0.83, 12)
		"wood":
			p.bx("m.brassl", -0.006, -0.030, 0.0, 0.006, 0.004, 0.008, 0.0, "n")
			c = Vector3(0, -r - 0.022, 0.0)
			_out(p, key, c, PackedVector2Array([V(r, 0.0), V(r, 0.030), V(r, 0.030), V(r * 0.76, 0.036)]), 8)
			_dial(p, c + Vector3(0, 0, 0.0364), r * 0.77)
		"tin":
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.012, 0.018)))
			p.band(key, _ring(0.022, 8), _ring(0.0165, 8), 0.0)
			p.pop()
			c = Vector3(0, -r - 0.046, 0.0)
			_out(p, key, c, PackedVector2Array([V(r, 0.0), V(r, 0.034), V(r * 0.88, 0.040)]), 12)
			_dial(p, c + Vector3(0, 0, 0.0385), r * 0.89)
			for e: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis(Vector3.BACK, -e * 0.6), c + Vector3(e * r * 0.62, r * 0.92, 0.018)))
				p.lathe(key, PackedVector2Array([V(0.021, 0.0), V(0.017, 0.010), V(0.0, 0.016)]), 8)
				p.pop()
	return nm


static func _watches(k: Kit) -> void:
	var RN := RandomNumberGenerator.new()
	RN.seed = 2011
	var inv := Transform3D(Basis.IDENTITY, Vector3(0, -UP, 0))
	# [what, of what, how large], and how much of each there is of it at the beginning, a third on, two thirds on, and at the end
	var kinds := [
		["wood", "m.kee_oak", 0.050, [5.0, 0.6, 0.1, 0.1]], ["wood", "m.kee_oakd", 0.056, [3.0, 0.4, 0.0, 0.0]], ["lever", "m.kee_iron", 0.060, [4.0, 0.5, 0.1, 0.0]], ["lever", "m.brassl", 0.058, [2.5, 1.6, 0.6, 0.3]],
		["open", "m.brassl", 0.050, [1.5, 5.0, 2.0, 0.8]], ["open", "m.kee_copper", 0.048, [1.0, 2.0, 0.4, 0.1]], ["open", "m.giltm", 0.044, [0.0, 2.6, 3.0, 1.0]], ["lid", "m.giltm", 0.042, [0.0, 0.7, 1.6, 0.5]],
		["open", "m.kee_silver", 0.043, [0.0, 0.8, 4.0, 2.0]], ["lid", "m.kee_silver", 0.041, [0.0, 0.2, 1.5, 0.6]], ["clock", "m.brassl", 0.045, [0.0, 0.7, 1.0, 0.7]], ["clock", "m.kee_calf", 0.045, [0.0, 0.0, 0.7, 0.8]],
		["open", "m.kee_tin", 0.044, [0.0, 0.3, 1.6, 4.5]], ["tin", "m.kee_tin", 0.044, [0.0, 0.0, 0.4, 2.6]], ["wrist", "m.kee_silver", 0.021, [0.0, 0.0, 0.2, 3.6]], ["wrist", "m.brassl", 0.020, [0.0, 0.0, 0.1, 1.8]],
	]
	var odd := {2 * ROWS + 15: "glass", ROWS + 13: "ring", 41 * ROWS + 15: "shell", 70 * ROWS + 14: "bell"}
	for b in 96:
		for q in ROWS:
			var i := b * ROWS + q
			if i >= TAKEN:
				break
			var xf := inv * hook(b, q)
			if odd.has(i):
				_odd(k, str(odd[i]), xf)
				continue
			var t := clampf(b / 96.0 * 3.0, 0.0, 2.999)
			var sum := 0.0
			var ws := PackedFloat32Array()
			for w: Array in kinds:
				var l: Array = w[3]
				sum += lerpf(l[int(t)], l[int(t) + 1], fposmod(t, 1.0))
				ws.append(sum)
			var g := RN.randf() * sum
			var j := 0
			while ws[j] < g and j < kinds.size() - 1:
				j += 1
			var s := RN.randf_range(0.92, 1.08)
			var turn := RN.randf_range(-1.0, 1.0)
			k.put(_watch(k, kinds[j][0], kinds[j][1], kinds[j][2]), xf * Transform3D(Basis(Vector3.BACK, 0.075 * turn * absf(turn)).scaled(Vector3.ONE * s), Vector3(0, -0.004, 0.0)))
	k.put(_watch(k, "open", "m.kee_silver", 0.043), inv * hook(ALONE[0], ALONE[1]))


## four of them that are not like any other
static func _odd(k: Kit, what: String, xf: Transform3D) -> void:
	k.push(xf)
	match what:
		"glass":      # one that is as long as a thumb, and has to be turned
			k.push(k.at(Vector3(0, -0.135, 0.026)))
			P.hourglass(k, 0.098, 0.026, {"frame": "m.kee_oak", "seg": 14, "posts": 3, "full": 0.5})
			k.pop()
			k.tube("m.thread", PackedVector3Array([Vector3(-0.02, -0.042, 0.026), Vector3(0, 0.0, 0.026), Vector3(0.02, -0.042, 0.026)]), 0.0012, 4)
		"ring":      # one that has to be held up to the sun
			var pts := PackedVector3Array()
			for j in 25:
				pts.append(Vector3(sin(TAU * j / 24.0) * 0.040, -0.058 + cos(TAU * j / 24.0) * 0.040, 0.014))
			k.tube("m.brassl", pts, 0.0055, 6)
			k.lathe_z("m.black", Vector3(0.030, -0.034, 0.0185), 0.0022, 0.0012, 6)
		"shell":      # one made of a shell
			var n := 22
			for j in n:
				var a0 := TAU * j / n
				var a1 := TAU * (j + 1) / n
				var R := func(a: float) -> float: return 0.056 * (1.0 + 0.10 * cos(a)) * (1.0 + 0.045 * cos(a * 11.0))
				var o0 := Vector3(sin(a0), cos(a0), 0)
				var o1 := Vector3(sin(a1), cos(a1), 0)
				var c := Vector3(0, -0.086, 0.004)
				M.q4(k, "m.kee_shell", [c + o0 * float(R.call(a0)), c + o1 * float(R.call(a1)), c + o1 * 0.033 + Vector3(0, 0, 0.020), c + o0 * 0.033 + Vector3(0, 0, 0.020)],
					[(o0 + Vector3.BACK * 1.4).normalized(), (o1 + Vector3.BACK * 1.4).normalized(), (o1 + Vector3.BACK * 1.4).normalized(), (o0 + Vector3.BACK * 1.4).normalized()], [V(a0 * 0.05, 0), V(a1 * 0.05, 0), V(a1 * 0.05, 0.04), V(a0 * 0.05, 0.04)])
			_dial(k, Vector3(0, -0.086, 0.0238), 0.034, 12)
			_bow(k, "m.brassl")
		"bell":      # and one that goes by the bell upstairs
			_bow(k, "m.giltm")
			_out(k, "m.giltm", Vector3(0, -0.082, 0.004), PackedVector2Array([V(0.046, 0.0), V(0.046, 0.014), V(0.040, 0.020)]), 18)
			_dial(k, Vector3(0, -0.082, 0.0236), 0.0405, 12, "m.kee_dialb")
	k.pop()


# ------------------------------------------------------------------ THE ROUND
static func _round(k: Kit, z: Variant) -> void:
	var hub := M.Bow.new(V(0, 0), HUB, -20.0, 340.0, false, 2.5)
	var ops: Array = []
	for a: float in [0.0, 180.0]:
		ops.append({"az": a, "w": 1.5, "h": 2.5, "rise": 1.45, "n": 12, "deep": 0.5, "trim": ["m.kee_rib", 0.17, 0.05]})
	M.wall(k, "m.kee_tuff", hub, 0.5, 0.0, 3.40, ops, {"revkey": "m.kee_rib", "sillkey": "m.kee_rib", "back": true, "backkey": "m.black"})
	# the outer wall, and its eight ways out, each in the stuff of what is behind it
	var out := M.Bow.new(V(0, 0), RR, -22.5, 337.5, true, 2.5)
	var ways: Array = []
	for i in 8:
		var d: Array = DOORS[i]
		ways.append({"az": 45.0 * i, "w": d[0], "h": d[1], "rise": d[2], "n": 14, "deep": 0.30, "rev": d[3], "trim": [d[3], 0.17, 0.06]})
	M.wall(k, "m.kee_tuff", out, 0.30, 0.0, 3.40, ways, {"sillkey": "f.kee_round"})
	# a barrel of rough brick that goes all the way round, and eight ribs under it, one between every two doors
	var prof := PackedVector2Array()
	for j in 19:
		var r := lerpf(HUB - 0.02, RR + 0.02, j / 18.0)
		prof.append(V(r, 3.36 + 1.62 * (1.0 - pow((r - 7.15) / 1.87, 2.0))))
	k.lathe("m.kee_brick", prof, 96)
	for i in 8:
		var a := 22.5 + 45.0 * i
		M.rib(k, "m.kee_rib", S.pol(7.15, a, 3.36), S.pol(1.0, a), 3.70 - 0.34, 1.62 - 0.17, 0.34, 0.20, {"feet": 3.36, "n": 16})
	for j in 36:
		k.flat("f.kee_round", S.sector(4.7, RR + 0.02, 10.0 * j, 10.0 * j + 10.0, 3), 0.0)
	Cat.block(k, 4.6, RR + 0.5, 0.0, 360.0, -0.5, 0.0, 11.25)
	# which is which: a ring with eight seats beside every door
	for i in 8:
		var d: Array = DOORS[i]
		k.push(at_wall(45.0 * i + rad_to_deg((float(d[0]) * 0.5 + 0.46) / RR), RR, 1.58))
		_out(k, "m.kee_rib", Vector3.ZERO, PackedVector2Array([V(0.158, 0.0), V(0.158, 0.012), V(0.146, 0.018), V(0.146, 0.018), V(0.140, 0.014), V(0.0, 0.014)]), 28)
		for j in 8:
			var a := TAU * j / 8.0
			var c := Vector3(sin(a) * 0.100, cos(a) * 0.100, 0.014)
			if j <= i:
				_out(k, "m.giltm", c, PackedVector2Array([V(0.027, 0.0), V(0.025, 0.008), V(0.014, 0.015), V(0.0, 0.0165)]), 14)
			else:
				k.lathe_z("m.black", c, 0.022, 0.0012, 14)
		k.pop()
	for i in 8:      # (one under every rib; every other one is a small one, and hangs higher)
		var a := 22.5 + 45.0 * i
		_hang_lamp(k, z, S.pol(7.15, a, 2.42 if i % 2 == 0 else 2.78), 4.60, "Round%d" % i, LOW, 1.10 if i % 2 == 0 else 0.55, 5.8 if i % 2 == 0 else 5.2, {"nogi": i % 2 != 0})      # (the Neck's bounce takes in thirty-two lamps, and these four give it least)
	_pegs(k)
	_things_of_the_round(k)
	_clock(k, z, "RoundClock", at_wall(45.0, HUB, 2.0) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), 18000.0, 2.6)


## a cloak on a peg (part): it hangs from the origin, its back to -z
static func _cloak(k: Kit, key: String) -> String:
	var nm := "kee_cloak_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	# (it hangs by a loop at its neck: gathered there, then the breadth of two shoulders, and from them straight down in five folds. Its hem is not level: one side is longer)
	var rows: Array = []
	for i in 19:
		var t := i / 18.0
		var row := PackedVector3Array()
		var sh := smoothstep(0.0, 0.20, t)
		var w := 0.026 + 0.142 * sh + 0.018 * t
		var d := 0.022 + 0.034 * sh + 0.016 * t
		for j in 49:
			var a := TAU * (j % 48) / 48.0
			var deep := smoothstep(0.03, 0.55, t)
			var f := sin(a * 5.0 + 0.9 * sin(a) + 0.5 * t) * 0.62 + sin(a * 8.0 + 1.7 + 0.8 * t) * 0.38
			var g := 1.0 + deep * 0.17 * f
			row.append(Vector3(cos(a) * w * g + 0.018 * t * t, 0.02 - (1.18 + 0.055 * cos(a) + 0.020 * f) * t, sin(a) * d * (1.0 + deep * 0.62 * f) + 0.030))
		rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	# its hood, which falls over the front of it
	rows = []
	for i in 11:
		var t := i / 10.0
		var row := PackedVector3Array()
		var w := 0.030 + 0.098 * sin(PI * clampf(t * 0.86 + 0.07, 0.0, 1.0)) * (1.0 - 0.25 * t)
		for j in 21:
			var u := j / 20.0 * 2.0 - 1.0
			var out := sqrt(maxf(0.0, 1.0 - u * u))
			row.append(Vector3(u * w, 0.005 - 0.36 * t - 0.035 * out * t, 0.040 + (0.030 + 0.052 * sin(PI * t)) * out + 0.006 * sin(u * 7.0 + t * 5.0) * out))
		rows.append(row)
	p.sheet(key, rows, false, -1.0, true)
	p.tube("m.kee_oakd", Kit.bend(PackedVector3Array([Vector3(-0.012, -0.012, 0.03), Vector3(0.0, 0.040, 0.012), Vector3(0.012, -0.012, 0.03)]), 0.02, 4), 0.0045, 5)
	return nm


## twelve pegs between the water and the quiet doors, and cloaks on seven of them. Under the five others the floor is wet, and from the water to them somebody has walked
const PEGS := [1, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1]
const PEG1 := 2.25                     # (a pier of the vault comes down at 292.5: five on this side of it, seven on that)

static func peg(j: int) -> float:
	return (280.95 if j < 5 else 283.65) + PEG1 * j


static func _pegs(k: Kit) -> void:
	var keys := ["c.maro", "c.kee_felt", "c.maro", "c.wool", "c.kee_rust", "c.maro", "c.kee_felt"]
	var n := 0
	for j in 12:
		k.push(at_wall(peg(j), RR))
		var hw := RR * deg_to_rad(PEG1) * 0.5 + 0.003
		k.bx("m.kee_oak", -hw, 1.66, -0.02, hw, 1.84, 0.028, 0.0, "n" + ("" if j in [0, 5] else "w") + ("" if j in [4, 11] else "e"))
		k.tube("m.kee_oak", PackedVector3Array([Vector3(0, 1.735, 0.02), Vector3(0, 1.765, 0.115)]), PackedFloat32Array([0.013, 0.017]), 8, true)
		if PEGS[j] == 1:
			k.put(_cloak(k, keys[n]), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.7)), Vector3(0, 1.745, 0.092)))
			n += 1
		k.pop()
	for j in 12:      # (and under each a board of slats)
		k.push(S.turn(peg(j)))
		for q in 4:
			k.bx("m.kee_oak", -0.155, 0.022, -RR + 0.11 + 0.085 * q, 0.155, 0.040, -RR + 0.175 + 0.085 * q, 0.004, "b")
		for x: float in [-0.12, 0.12]:
			k.bx("m.kee_oakd", x - 0.018, 0.0, -RR + 0.11, x + 0.018, 0.022, -RR + 0.43, 0.0, "b")
		k.pop()
	for q: Array in [[1, 0.36, 0.20], [4, 0.44, 0.26], [5, 0.40, 0.24], [8, 0.32, 0.22], [10, 0.38, 0.20]]:
		var poly := PackedVector2Array()
		var c := S.pol(RR - 0.62, peg(int(q[0])))
		for i in 20:
			var a := TAU * i / 20.0
			var g := float(q[1]) * (1.0 + 0.22 * sin(a * 2.0 + int(q[0])) + 0.10 * sin(a * 5.0 + 1.0)) * 0.62
			poly.append(V(c.x + cos(a) * g, c.z + sin(a) * g))
		_wet(k, poly, V(c.x, c.z), 0.0025)
	# five have come out of the water; one sees the last of them best
	_prints(k, [S.pol(RR - 0.4, 270.4), S.pol(7.9, 273.0), S.pol(7.72, 281.0), S.pol(7.86, 289.0), S.pol(8.2, 294.6)], 0.0)


## a wet place: darkest in its middle; `fresh`: how much of it is left
static func _wet(k: Kit, poly: PackedVector2Array, c: Vector2, y: float, fresh := 1.0) -> void:
	var up := [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		M.q4(k, "m.kee_wets", [Vector3(c.x, y, c.y), Vector3(c.x, y, c.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y)], up, [V(0, fresh), V(0, fresh), V(1, fresh), V(1, fresh)])


## where wet feet have gone: along a line of points, left and right. The farther they went the less there is of them
static func _prints(k: Kit, line: Array, y: float, left := true) -> void:
	var foot := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		foot.append(V(0.044 * sin(a) * (1.0 + 0.22 * cos(a)), 0.128 * cos(a)))
	var gone := 0.0
	var n := 0
	var side := 1.0 if left else -1.0
	for i in line.size() - 1:
		var a: Vector3 = line[i]
		var b: Vector3 = line[i + 1]
		var L := a.distance_to(b)
		var d := (b - a) / L
		while gone < L:
			var p := a + d * gone
			k.push(Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), Vector3(p.x, y, p.z)))
			var poly := PackedVector2Array()
			for v: Vector2 in foot:
				poly.append(V(v.x + side * 0.092, -v.y))
			_wet(k, poly, V(side * 0.092, -0.02), 0.003, maxf(0.25, 1.0 - 0.07 * n))
			n += 1
			k.pop()
			side = -side
			gone += 0.36
		gone -= L


## between the other doors: what one takes, puts off or leaves before one goes in
static func _things_of_the_round(k: Kit) -> void:
	# a bench by the Table, for who is too early
	k.put(P.bench(k, 2.2, "m.kee_oak", 0.36), at_wall(67.5, RR - 0.37))
	k.push(at_wall(67.5, RR - 0.37))
	k.sol_box(-1.1, 0.0, -0.22, 1.1, 0.46, 0.2)
	k.sol_box(-0.65, 0.46, -0.18, -0.19, 0.54, 0.18)
	k.put(P.cushion(k, "c.kee_felt", false), k.at(Vector3(-0.42, 0.455, 0.0), 0.06) * Transform3D(Basis.from_scale(Vector3(0.66, 1.0, 0.54)), Vector3.ZERO))
	k.pop()
	# by the Oath one goes barefoot
	for a: float in [157.5, 202.5]:
		k.push(at_wall(a, RR - 0.35))
		for y: float in [0.16, 0.42]:
			k.bx("m.kee_oak", -0.92, y, -0.16, 0.92, y + 0.028, 0.16, 0.004)
		for x: float in [-0.92, 0.89]:
			k.bx("m.kee_oak", x, 0.0, -0.16, x + 0.03, 0.448, 0.16, 0.004, "b")
		k.sol_box(-0.95, 0.0, -0.18, 0.95, 0.46, 0.18)
		k.pop()
	k.push(at_wall(202.5, RR - 0.35))
	for q: Array in [[-0.70, 0.188, "c.kee_felt"], [-0.36, 0.188, "c.dark"], [0.34, 0.448, "c.maro"], [0.68, 0.188, "c.kee_felt"]]:
		for e: float in [-0.055, 0.055]:
			k.put(P.overshoe(k, q[2]), k.at(Vector3(float(q[0]) + e, q[1], -0.12), 0.10 * e * 18.0))
	k.pop()
	# oil, and a barrow to take it round on
	k.push(at_wall(112.5, RR - 0.47))
	for q: Array in [[-0.62, 0.0, 0.23, 0.56], [-0.10, -0.06, 0.20, 0.48], [0.36, 0.03, 0.23, 0.60]]:
		k.put(P.jar(k, q[2], q[3], "m.kee_pot", true), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), float(q[2]), float(q[3]))
	k.put(_lamp(k), Transform3D(Basis.IDENTITY, Vector3(0.80, 1.62, -0.24)))
	k.tube("m.kee_iron", PackedVector3Array([Vector3(0.80, 1.60, -0.50), Vector3(0.80, 1.62, -0.24)]), 0.006, 5, true)
	k.pop()
	# blankets, for the Quiet Cells
	k.push(at_wall(328.4, RR - 0.30))
	k.put(P.stool(k, "m.kee_oak"), Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 0.20, 0.72)
	for j in 4:
		k.bx(["c.kee_felt", "c.wool", "c.kee_rust", "c.kee_felt"][j], -0.24 + 0.008 * j, 0.460 + 0.062 * j, -0.17, 0.24 - 0.010 * j, 0.518 + 0.062 * j, 0.17, 0.020)
	k.pop()
	# and a map of nothing: the eight, as rings on a ring, by whoever had to explain it to somebody new
	k.push(at_wall(239.6, RR, 1.60))
	k.bx("m.kee_ash", -0.42, -0.42, 0.0, 0.42, 0.42, 0.022, 0.006, "n")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.0235)))
	k.band("m.black", _ring(0.115, 40), _ring(0.110, 40), 0.0)
	k.band("m.black", _ring(0.062, 30), _ring(0.058, 30), 0.0)
	for j in 8:
		var a := TAU * j / 8.0
		k.band("m.black", _ring(0.078, 30, V(sin(a) * 0.225, -cos(a) * 0.225)), _ring(0.074, 30, V(sin(a) * 0.225, -cos(a) * 0.225)), 0.0)
	k.flat("m.kee_wax", _ring(0.010, 10, V(-0.225, 0.0)), 0.001)
	k.pop()
	k.pop()


# ------------------------------------------------------------------ the ways through
## the soffit and the jambs of a way through a wall, between two depths
static func _sleeve(k: Kit, key: String, op: Dictionary, z0: float, z1: float) -> void:
	var l := M.line(op, 0.0)
	var acc := 0.0
	for j in l.size() - 1:
		var p0: Vector2 = l[j][0]
		var p1: Vector2 = l[j + 1][0]
		var e0: Vector2 = l[j][1]
		var e1: Vector2 = l[j + 1][1]
		if is_equal_approx(p0.x, p1.x):
			e0 = V(signf(p0.x), 0.0)
			e1 = e0
		var n0 := Vector3(-e0.x, -e0.y, 0)
		var n1 := Vector3(-e1.x, -e1.y, 0)
		var ln := p0.distance_to(p1)
		M.q4(k, key, [Vector3(p0.x, p0.y, z0), Vector3(p1.x, p1.y, z0), Vector3(p1.x, p1.y, z1), Vector3(p0.x, p0.y, z1)], [n0, n1, n1, n0], [V(z0, -acc), V(z0, -acc - ln), V(z1, -acc - ln), V(z1, -acc)])
		acc += ln


## a rib round a way through: it stands g0 into the opening and g1 out of it, between two depths
static func _collar(k: Kit, key: String, op: Dictionary, g0: float, g1: float, z0: float, z1: float) -> void:
	var a := M.line(op, 0.0, -g0)
	var b := M.line(op, 0.0, g1)
	var acc := 0.0
	for j in a.size() - 1:
		var p0: Vector2 = a[j][0]
		var p1: Vector2 = a[j + 1][0]
		var q0: Vector2 = b[j][0]
		var q1: Vector2 = b[j + 1][0]
		var e0: Vector2 = a[j][1]
		var e1: Vector2 = a[j + 1][1]
		if is_equal_approx(p0.x, p1.x):
			e0 = V(signf(p0.x), 0.0)
			e1 = e0
		var n0 := Vector3(-e0.x, -e0.y, 0)
		var n1 := Vector3(-e1.x, -e1.y, 0)
		var ln := q0.distance_to(q1)
		M.q4(k, key, [Vector3(p0.x, p0.y, z0), Vector3(p1.x, p1.y, z0), Vector3(p1.x, p1.y, z1), Vector3(p0.x, p0.y, z1)], [n0, n1, n1, n0], [V(z0, -acc), V(z0, -acc - ln), V(z1, -acc - ln), V(z1, -acc)])
		for f: Array in [[z0, -1.0], [z1, 1.0]]:
			var nn := Vector3(0, 0, f[1])
			M.q4(k, key, [Vector3(p0.x, p0.y, f[0]), Vector3(p1.x, p1.y, f[0]), Vector3(q1.x, q1.y, f[0]), Vector3(q0.x, q0.y, f[0])], [nn, nn, nn, nn], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -(g0 + g1)), V(acc, -(g0 + g1))])
		acc += ln


## from the ring into the i-th room, in that room's axes: two metres of rock, a rib at either end, and a door in the middle of it if it has one
static func _way(k: Kit, z: Variant, i: int, leaf := "") -> void:
	var d: Array = DOORS[i]
	var w: float = d[0]
	var h: float = d[1]
	var op := {"w": w, "h": h, "rise": d[2], "n": 14}
	var a := RM + 0.10
	var b := RC - RR - 0.16
	_sleeve(k, d[3], op, a, b)
	_collar(k, "m.kee_rib" if i != 4 else "m.kee_black", op, 0.045, 0.10, a - 0.04, a + 0.10)
	_collar(k, "m.kee_rib" if i != 4 else "m.kee_black", op, 0.045, 0.10, b - 0.10, b + 0.05)
	k.flat("f.kee_round", PackedVector2Array([V(-w * 0.5 - 0.02, a - 0.32), V(w * 0.5 + 0.02, a - 0.32), V(w * 0.5 + 0.02, b + 0.24), V(-w * 0.5 - 0.02, b + 0.24)]), 0.0015)
	k.sol_box(-w * 0.5 - 0.3, -0.5, RM - 0.5, w * 0.5 + 0.3, 0.0, RC - RR + 0.5)
	for e: float in [-1.0, 1.0]:
		k.sol_box(minf(e * (w * 0.5 - 0.02), e * (w * 0.5 + 0.7)), 0.0, a, maxf(e * (w * 0.5 - 0.02), e * (w * 0.5 + 0.7)), h + 0.4, b)
	k.sol_box(-w * 0.5, h - 0.12, a, w * 0.5, h + 0.4, b)
	if leaf == "":
		return
	var mid := maxf((a + b) * 0.5, b - maxf(0.55, 0.5 * w))      # (as near to the ring's lamps as its leaves allow: they open to either side)
	_collar(k, leaf, op, 0.05, 0.04, mid - 0.09, mid + 0.02)
	P.door(z, "Door%d" % i, room(i) * Transform3D(Basis.IDENTITY, Vector3(0, 0, mid + 0.02)), w - 0.10, h - 0.05, {"rise": float(d[2]) - 0.02, "key": leaf, "strap": "m.brass" if i == 4 else "m.kee_iron", "near": 1.5, "sound": 0.45, "back": 0.055, "open": 1.50})


## a room's round wall, with the way in at its south
static func _shell(k: Kit, i: int, key: String, y1: float, o := {}) -> void:
	var d: Array = DOORS[i]
	var run := M.Bow.new(V(0, 0), RM, 0.0, 360.0, true, 2.4)
	M.wall(k, key, run, 0.34, float(o.get("y0", 0.0)), y1, [{"az": 180.0, "w": d[0], "h": d[1], "rise": d[2], "n": 14, "deep": 0.30, "rev": d[3], "trim": [d[3], 0.15, 0.05]}] + (o.get("ops", []) as Array), {"sillkey": "f.kee_round"})
	if o.get("floor", "") != "":
		for j in 8:
			k.flat(o["floor"], S.sector(0.0, RM + 0.03, 45.0 * j, 45.0 * j + 45.0, 8), 0.0)
		k.sol_cyl(Vector3(0, -0.5, 0), RM + 0.4, 0.5)


## a straight beam from a to b, w broad and h deep
static func _beam(k: Kit, key: String, a: Vector3, b: Vector3, w: float, h: float, up := Vector3.UP) -> void:
	var d := b - a
	k.push(Transform3D(Basis.looking_at(d.normalized(), up), a))
	k.bx(key, -w * 0.5, -h * 0.5, -d.length(), w * 0.5, h * 0.5, 0.0, 0.0)
	k.pop()


## a vault over a round room: f(x, z) is how high it hangs, uv(x, z) how its stuff lies on it. Seen from below
static func _over(k: Kit, key: String, R: float, f: Callable, uv: Callable, nr := 12, na := 72) -> void:
	var H := func(q: Vector2) -> Vector3: return Vector3(q.x, f.call(q), q.y)
	var N := func(q: Vector2) -> Vector3:
		var e := 0.01
		return Vector3((float(f.call(q + V(e, 0))) - float(f.call(q - V(e, 0)))) / (2.0 * e), -1.0, (float(f.call(q + V(0, e))) - float(f.call(q - V(0, e)))) / (2.0 * e)).normalized()
	for i in nr:
		var r0 := maxf(R * i / nr, 0.002)
		var r1 := R * (i + 1) / nr
		for j in na:
			var a0 := TAU * j / na
			var a1 := TAU * (j + 1) / na
			var c := [V(sin(a0), -cos(a0)) * r0, V(sin(a1), -cos(a1)) * r0, V(sin(a1), -cos(a1)) * r1, V(sin(a0), -cos(a0)) * r1]
			M.q4(k, key, [H.call(c[0]), H.call(c[1]), H.call(c[2]), H.call(c[3])], [N.call(c[0]), N.call(c[1]), N.call(c[2]), N.call(c[3])], [uv.call(c[0]), uv.call(c[1]), uv.call(c[2]), uv.call(c[3])])


# ------------------------------------------------------------------ clocks
## The shaft's clocks lose more the deeper they hang (ls_z_neck.gd), and so do these: a ring of iron with twelve holes in it, two hands, and what swings. `lost`: seconds a day;
## `beat`: how long it takes to come back
static func told(host: Node, lost: float) -> float:
	var h: float = host.get("sim_hour")
	return 5.0 + fposmod(h - 5.0, 24.0) * (1.0 - lost / 86400.0)


static func _clock(k: Kit, z: Variant, nm: String, xf: Transform3D, lost: float, beat: float) -> void:
	k.push(xf)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.050)))
	k.lathe("m.kee_iron", PackedVector2Array([V(0.170, -0.008), V(0.232, -0.008), V(0.232, -0.008), V(0.232, 0.006), V(0.228, 0.010), V(0.174, 0.010), V(0.170, 0.006), V(0.170, -0.008)]), 48)
	k.pop()
	for i in 12:
		var a := TAU * i / 12.0
		var c := Vector3(sin(a) * 0.201, cos(a) * 0.201, 0.0585)
		k.lathe_z("m.brassl" if i % 3 == 0 else "m.black", c, 0.0135 if i % 3 == 0 else 0.0085, 0.0045, 14)
	for i in 3:
		var a := TAU * (i + 0.25) / 3.0
		k.tube("m.kee_iron", PackedVector3Array([Vector3(sin(a) * 0.20, cos(a) * 0.20, -0.06), Vector3(sin(a) * 0.20, cos(a) * 0.20, 0.045)]), 0.007, 6)
	k.tube("m.kee_iron", PackedVector3Array([Vector3(0, -0.172, 0.045), Vector3(0, 0.0, 0.045), Vector3(0, 0.172, 0.045)]), 0.008, 6)
	k.lathe_z("m.brassd", Vector3(0, 0, 0.040), 0.046, 0.020, 20)
	k.lathe_z("m.black", Vector3(0, 0, 0.060), 0.007, 0.016, 10)
	k.pop()
	var two: Array = []
	for q: Array in [[0.105, 0.0075, 0.064], [0.166, 0.0052, 0.069]]:
		var h := Kit.new()
		h.prism("m.brassl", PackedVector2Array([V(-float(q[1]), 0.035), V(float(q[1]), 0.035), V(float(q[1]) * 0.45, -float(q[0])), V(-float(q[1]) * 0.45, -float(q[0]))]), 0.0, 0.0022)
		two.append([z.mover("%sHand%d" % [nm, two.size()], h), xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, q[2]))])
	var pe := Kit.new()
	pe.tube("m.kee_iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.46, 0)]), 0.0032, 5)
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
	z.tick(func(dt: float) -> void:
		var feet: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(xf.origin.y - feet.y) > 5.0:
			return
		was["t"] = float(was["t"]) + dt * (1.0 - lost / 86400.0)
		var a := float(was["t"]) * TAU / beat
		swing.transform = o * Transform3D(Basis(Vector3.BACK, 0.11 * sin(a)), Vector3.ZERO)
		var sd := signf(cos(a))
		if sd != float(was["side"]):
			was["side"] = sd
			if xf.origin.distance_to(feet) < 5.5:
				host.call("sound", "tick", (z.transform as Transform3D) * xf.origin, 0.30)
		var t := told(host, lost)
		if absf(t - float(was["h"])) < 0.004:
			return
		was["h"] = t
		for i in 2:
			var g := TAU * (fposmod(t, 12.0) / 12.0 if i == 0 else fposmod(t, 1.0))
			(two[i][0] as Node3D).transform = (two[i][1] as Transform3D) * Transform3D(Basis(Vector3.BACK, -g) * Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))


# ------------------------------------------------------------------ 1. THE WEIGH-HOUSE: the room is what the balance hangs from
const PIVOT := Vector3(0, 4.30, 0)
const ARM := 2.52
const DROP := 3.82                     # from the beam's end to the pan

static func _weigh(k: Kit, z: Variant) -> void:
	_way(k, z, 0)
	_shell(k, 0, "m.kee_tuff", 3.36, {"floor": "f.kee_weigh"})
	# sixteen rafters lean from the wall to one ring, and between them it is lath and lime
	_hoop(k, "m.kee_oak", RM - 0.16, RM, 3.17, 3.37, 0.0, 360.0, "o")
	var lo := V(RM + 0.02, 3.30)
	var hi := V(0.50, 6.62)
	for j in 16:
		var a0 := 22.5 * j
		var a1 := a0 + 22.5
		var am := a0 + 11.25
		var n := (S.pol(1.0, am) * -(hi.y - lo.y) + Vector3(0, -(lo.x - hi.x), 0)).normalized()
		for q in 4:      # (in four, or the light on it would be a line's)
			var u0 := V(lerpf(lo.x, hi.x, q / 4.0), lerpf(lo.y, hi.y, q / 4.0))
			var u1 := V(lerpf(lo.x, hi.x, (q + 1) / 4.0), lerpf(lo.y, hi.y, (q + 1) / 4.0))
			k.quad("m.kee_lime", S.pol(u0.x, a0, u0.y), S.pol(u0.x, a1, u0.y), S.pol(u1.x, a1, u1.y), S.pol(u1.x, a0, u1.y), n)
		_beam(k, "m.kee_oak", S.pol(lo.x - 0.05, a0, lo.y - 0.02), S.pol(hi.x - 0.04, a0, hi.y - 0.02), 0.15, 0.24)
		for q: float in [0.30, 0.60]:      # (two rings of purlins)
			var u := V(lerpf(lo.x, hi.x, q), lerpf(lo.y, hi.y, q))
			_beam(k, "m.kee_oak", S.pol(u.x - 0.03, a0, u.y - 0.03), S.pol(u.x - 0.03, a1, u.y - 0.03), 0.09, 0.12)
	_hoop(k, "m.kee_iron", 0.38, 0.56, 6.38, 6.62, 0.0, 360.0, "t")
	k.flat("m.kee_oakd", _ring(0.42, 24), 6.60, false)
	# what the beam hangs in: two rods from the ring, and a fork
	for e: float in [-1.0, 1.0]:
		k.tube("m.kee_iron", Kit.bend(PackedVector3Array([Vector3(0, 6.42, e * 0.47), Vector3(0, 4.72, e * 0.10), Vector3(0, 4.30, e * 0.10)]), 0.2, 5), 0.020, 8, true)
		k.bx("m.brass", -0.05, 4.21, e * 0.10 - 0.014, 0.05, 4.36, e * 0.10 + 0.014, 0.006)
	k.tube("m.kee_iron", PackedVector3Array([Vector3(0, 4.74, -0.10), Vector3(0, 4.74, 0.10)]), 0.016, 8, true)
	# a ledge of stone at the height of the bottom of a pack, round the whole of the sunrise side, and eighteen packs on it
	_hoop(k, "m.kee_rib", RM - 0.44, RM, 0.66, 0.76, 34.0, 142.0, "o")
	for a: float in [34.0, 142.0]:
		k.push(S.turn(a))
		k.bx("m.kee_rib", -0.01, 0.66, -RM, 0.01, 0.76, -RM + 0.44)
		k.pop()
	for j in 7:
		k.push(at_wall(38.0 + 100.0 * j / 6.0, RM))
		k.prism("m.kee_rib", PackedVector2Array([V(-0.10, 0.0), V(0.10, 0.0), V(0.10, 0.34), V(-0.10, 0.34)]), 0.0, 0.66, {"bot": false})
		k.pop()
	Cat.block(k, RM - 0.44, RM, 34.0, 142.0, 0.0, 0.76, 12.0)
	for j in 18:
		k.put(P.pack(k, ["c.wool", "c.kee_felt", "c.kee_rust"][[0, 0, 1, 0, 2, 0, 1, 0, 0, 0, 1, 0, 0, 2, 0, 0, 1, 0][j]], "c.maro" if j % 5 != 3 else "c.kee_felt"), at_wall(37.4 + 5.95 * j, RM - 0.22, 0.76) * Transform3D(Basis(Vector3.UP, 0.10 * sin(j * 2.3)), Vector3.ZERO))
	# the bins: what has been weighed waits in them to be carried up
	for a: float in [312.0, 330.0]:
		k.push(at_wall(a, RM - 0.42))
		_bin(k, a > 320.0)
		k.pop()
	# the second one that was made. They agree
	k.push(at_wall(283.0, RM - 0.42))
	k.put(P.table(k, 1.5, 0.62, {"key": "m.kee_oak"}), Transform3D.IDENTITY)
	k.sol_box(-0.75, 0.0, -0.31, 0.75, 0.80, 0.31)
	_small_balance(k)
	k.pop()
	# one cup of it, counted once a year: eleven strokes in the lime over it
	k.push(at_wall(252.0, RM))
	k.bx("m.kee_rib", -0.34, 1.12, 0.0, 0.34, 1.17, 0.24, 0.008, "n")
	k.prism("m.kee_rib", PackedVector2Array([V(-0.05, 0.0), V(0.05, 0.0), V(0.05, 0.18), V(-0.05, 0.18)]), 0.98, 1.12)
	k.push(k.at(Vector3(-0.06, 1.17, 0.12)))
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.0), V(0.026, 0.0), V(0.040, 0.012), V(0.046, 0.060), V(0.044, 0.060), V(0.036, 0.030)]), 20)
	k.lathe("m.days", PackedVector2Array([V(0.043, 0.052), V(0.020, 0.060), V(0.0, 0.066)]), 16)
	k.pop()
	k.put(_pen(k), k.at(Vector3(0.13, 1.172, 0.12), 0.7))
	k.pop()
	for j in 11:
		var x := -0.24 + 0.044 * j + (0.022 if j > 4 else 0.0)
		k.push(at_wall(252.0 + rad_to_deg(x / RM), RM))      # (the wall is round: each stands on its own piece of it)
		k.bx("m.black", -0.0038, 1.40 + 0.004 * sin(j * 3.0), 0.0, 0.0038, 1.51 + 0.006 * sin(j * 5.0), 0.0030, 0.0, "n")
		k.pop()
	# the desk, across from the door, behind the beam: whoever writes it down has all of it before them
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -3.62)))
	k.put(P.table(k, 1.7, 0.72, {"key": "m.kee_oak"}), Transform3D.IDENTITY)
	k.sol_box(-0.85, 0.0, -0.36, 0.85, 0.78, 0.36)
	k.put(P.open_book(k), k.at(Vector3(-0.08, 0.764, -0.02), PI))
	k.put(P.chair(k, "m.kee_oak", "c.kee_felt"), k.at(Vector3(0.02, 0, -0.74), 0.0))
	k.sol_cyl(Vector3(0.02, 0, -0.74), 0.22, 0.90)
	k.put(_pen(k), k.at(Vector3(-0.42, 0.764, 0.06), 0.4))
	for j in 3:
		k.bx("m.kee_calf", 0.48, 0.764 + 0.050 * j, -0.20 + 0.01 * j, 0.74 - 0.01 * j, 0.812 + 0.050 * j, 0.16 - 0.01 * j, 0.004)
	k.pop()
	_hang_lamp(k, z, Vector3(0.52, 1.72, -3.70), 4.3, "WeighDesk", WARM, 0.55, 4.0)
	_shade(_hang_lamp(k, z, Vector3(0, 2.62, 0), 4.24, "Weigh", WARM, 1.9, 9.5, {"shadow": true, "cube": true, "size": 0.05}), 12.5)
	_balance(k, z)


static func _pen(k: Kit) -> String:
	if k.has_part("kee_pen"):
		return "kee_pen"
	var p := k.part("kee_pen", 20.0)
	p.tube("m.kee_oakd", PackedVector3Array([Vector3(-0.09, 0.005, 0), Vector3(0.06, 0.005, 0)]), 0.0045, 6, true)
	p.tube("m.brassl", PackedVector3Array([Vector3(0.06, 0.005, 0), Vector3(0.10, 0.002, 0)]), PackedFloat32Array([0.0045, 0.0008]), 6)
	return "kee_pen"


static func _bin(k: Kit, open: bool) -> void:
	for q: Array in [[-0.48, -0.30, 0.48, -0.26], [-0.48, 0.26, 0.48, 0.30], [-0.48, -0.26, -0.44, 0.26], [0.44, -0.26, 0.48, 0.26]]:
		k.bx("m.kee_oak", q[0], 0.05, q[1], q[2], 0.62, q[3], 0.004)
	k.bx("m.kee_oak", -0.44, 0.06, -0.26, 0.44, 0.09, 0.26, 0.0, "b")
	for x: float in [-0.40, 0.36]:
		k.bx("m.kee_oakd", x, 0.0, -0.28, x + 0.05, 0.05, 0.28, 0.0, "b")
		k.bx("m.kee_iron", x, 0.05, 0.30, x + 0.05, 0.62, 0.306, 0.0, "n")
	k.sol_box(-0.49, 0.0, -0.31, 0.49, 0.66, 0.31)
	if open:
		var rows: Array = []
		for i in 7:
			var row := PackedVector3Array()
			for j in 11:
				var x := -0.44 + 0.088 * j
				var y := -0.26 + 0.52 * i / 6.0
				row.append(Vector3(x, 0.34 + 0.10 * exp(-(x * x + y * y) * 9.0) + 0.010 * sin(x * 23.0 + y * 11.0), y))
			rows.append(row)
		k.sheet("m.days", rows, false, 1.0 if _up(rows) else -1.0)
		k.push(Transform3D(Basis(Vector3.RIGHT, -1.92), Vector3(0, 0.64, -0.30)))
		k.bx("m.kee_oak", -0.50, 0.0, -0.02, 0.50, 0.035, 0.62, 0.006)
		k.pop()
		# (a scoop, standing in it)
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.BACK, 0.3), Vector3(0.18, 0.46, 0.06)))
		k.lathe("m.brass2", PackedVector2Array([V(0.0, -0.10), V(0.05, -0.095), V(0.066, 0.03)]), 14)
		k.tube("m.kee_oak", PackedVector3Array([Vector3(0.066, 0.0, 0), Vector3(0.24, 0.05, 0)]), 0.012, 7, true)
		k.pop()
	else:
		k.bx("m.kee_oak", -0.50, 0.62, -0.32, 0.50, 0.655, 0.32, 0.006)
		k.bx("m.kee_iron", -0.03, 0.55, 0.306, 0.03, 0.66, 0.325, 0.004)


## (does a sheet of these rows look up?)
static func _up(rows: Array) -> bool:
	var a: PackedVector3Array = rows[0]
	var b: PackedVector3Array = rows[1]
	return (a[1] - a[0]).cross(b[0] - a[0]).y > 0.0


static func _small_balance(k: Kit) -> void:
	k.push(k.at(Vector3(-0.10, 0.764, 0.0)))
	k.bx("m.kee_oakd", -0.34, 0.0, -0.14, 0.34, 0.045, 0.14, 0.008, "b")
	k.lathe("m.brass", PackedVector2Array([V(0.045, 0.045), V(0.040, 0.06), V(0.014, 0.08), V(0.011, 0.44), V(0.020, 0.45), V(0.0, 0.47)]), 14)
	k.push(Transform3D(Basis(Vector3.BACK, 0.012), Vector3(0, 0.445, 0.016)))
	P.slab(k, "m.brass", PackedVector2Array([V(-0.29, -0.006), V(0.0, -0.022), V(0.29, -0.006), V(0.29, 0.006), V(0.0, 0.016), V(-0.29, 0.006)]), -0.004, 0.004)
	k.pop()
	for e: float in [-1.0, 1.0]:
		var top := Vector3(e * 0.285, 0.445 + e * 0.0034, 0.016)
		for j in 3:
			var a := TAU * j / 3.0
			k.tube("m.brass", PackedVector3Array([top, top + Vector3(cos(a) * 0.085, -0.30, sin(a) * 0.085)]), 0.0014, 4)
		k.lathe_at("m.brass2", V(top.x, top.z), PackedVector2Array([V(0.0, top.y - 0.316), V(0.06, top.y - 0.314), V(0.092, top.y - 0.300)]), 20)
		if e < 0.0:
			k.lathe_at("m.days", V(top.x, top.z), PackedVector2Array([V(0.066, top.y - 0.311), V(0.03, top.y - 0.290), V(0.0, top.y - 0.282)]), 14)
		else:
			k.lathe_at("m.kee_iron", V(top.x, top.z), PackedVector2Array([V(0.026, top.y - 0.314), V(0.026, top.y - 0.274), V(0.010, top.y - 0.268), V(0.0, top.y - 0.262)]), 12)
	k.pop()
	for j in 5:
		k.lathe_at("m.kee_iron", V(0.40 + 0.055 * j, 0.10), PackedVector2Array([V(0.025 - 0.0035 * j, 0.764), V(0.025 - 0.0035 * j, 0.806 - 0.006 * j), V(0.0, 0.812 - 0.006 * j)]), 12)


## the balance itself: a beam of ash bound in brass on one edge, and two pans on four chains. It never quite stands still. Weighing the day sets it going
static func _balance(k: Kit, z: Variant) -> void:
	var fr := room(0)
	var b := Kit.new()
	P.slab(b, "m.kee_ash", PackedVector2Array([V(-ARM - 0.12, -0.060), V(-0.5, -0.155), V(0.5, -0.155), V(ARM + 0.12, -0.060), V(ARM + 0.12, 0.055), V(0.30, 0.115), V(-0.30, 0.115), V(-ARM - 0.12, 0.055)]), -0.055, 0.055)
	for x: float in [-ARM, -1.35, 0.0, 1.35, ARM]:
		var hh := lerpf(0.150, 0.066, absf(x) / ARM)
		b.bx("m.brass", x - 0.045, -hh - 0.014, -0.064, x + 0.045, hh * 0.80 + 0.012, 0.064, 0.006)
	b.tube("m.brass", PackedVector3Array([Vector3(0, 0, -0.14), Vector3(0, 0, 0.14)]), 0.018, 8, true)
	# (its needle, straight down: whoever stands under it sees what the pans do, eight times as large)
	b.tube("m.brass", PackedVector3Array([Vector3(0, -0.15, 0.09), Vector3(0, -1.22, 0.09)]), PackedFloat32Array([0.012, 0.003]), 7, true)
	var beam: Node3D = z.mover("Beam", b, fr * Transform3D(Basis.IDENTITY, PIVOT))
	var pans: Array = []
	for e: float in [-1.0, 1.0]:
		var q := Kit.new()
		for j in 4:
			var a := TAU * (j + 0.5) / 4.0
			q.tube("m.kee_iron", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(cos(a) * 0.90, -DROP + 0.10, sin(a) * 0.90)]), 0.0085, 6)
		q.ball("m.brass", Vector3(0, -0.10, 0), 0.040, 12)
		q.tube("m.kee_iron", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, -0.10, 0)]), 0.012, 6)
		q.lathe("m.kee_copper", PackedVector2Array([V(0.0, -DROP - 0.06), V(0.55, -DROP - 0.055), V(0.86, -DROP + 0.02), V(0.94, -DROP + 0.10), V(0.955, -DROP + 0.115), V(0.94, -DROP + 0.120)]), 44)
		q.lathe("m.kee_copper", PackedVector2Array([V(0.94, -DROP + 0.120), V(0.85, -DROP + 0.035), V(0.55, -DROP - 0.040), V(0.0, -DROP - 0.045)]), 44)
		if e < 0.0:      # (as much as falls in a day: it is less than one thinks)
			q.lathe("m.days", PackedVector2Array([V(0.83, -DROP + 0.024), V(0.62, -DROP + 0.115), V(0.34, -DROP + 0.265), V(0.12, -DROP + 0.365), V(0.0, -DROP + 0.385)]), 40)
		else:
			for j in 18:
				var up := j >= 11
				var a := TAU * (j if not up else j - 11) / (8.0 if j < 8 else (3.0 if not up else 7.0)) + (0.3 if up else 0.0)
				var g := 0.56 if j < 8 else (0.20 if not up else 0.42)
				q.push(Transform3D(Basis(Vector3.UP, a), Vector3(cos(a) * g, -DROP - 0.042 + (0.166 if up else (0.018 if j < 8 else 0.0)), sin(a) * g)))
				q.lathe("m.brass", PackedVector2Array([V(0.078, 0.0), V(0.081, 0.006), V(0.081, 0.150), V(0.074, 0.160), V(0.022, 0.163), V(0.018, 0.185), V(0.026, 0.196), V(0.0, 0.205)]), 16)
				q.pop()
		pans.append(z.mover("PanW" if e < 0.0 else "PanE", q, fr * Transform3D(Basis.IDENTITY, PIVOT + Vector3(e * ARM, 0, 0))))
		k.sol_cyl(Vector3(e * ARM, 0, 0), 0.96, 0.62)
	var host: Node = z.host
	var st := {"t": 0.0, "push": 0.0, "say": -1.0}
	z.tick(func(dt: float) -> void:
		var feet: Vector3 = fr.affine_inverse() * ((z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3))
		if feet.length() > 12.6 or absf(feet.y) > 3.0:      # (nobody can see it)
			return
		st["t"] = float(st["t"]) + dt
		st["push"] = float(st["push"]) * exp(-dt * 0.42)
		var t: float = st["t"]
		var a := -0.0022 + 0.0052 * sin(t * TAU / 9.4) + 0.0021 * sin(t * TAU / 23.0) + float(st["push"]) * cos(t * TAU / 4.6)      # (the sand's side a very little higher)
		beam.transform = fr * Transform3D(Basis(Vector3.BACK, a), PIVOT)
		for i in 2:
			var e := -1.0 + 2.0 * i
			(pans[i] as Node3D).transform = fr * Transform3D(Basis(Vector3.BACK, a * 0.6), PIVOT + Vector3(e * ARM * cos(a), e * ARM * sin(a), 0))
		if float(st["say"]) > 0.0:
			st["say"] = float(st["say"]) - dt
			if float(st["say"]) <= 0.0:
				st["say"] = -1.0
				host.call("sound", "tick", z.transform * (fr * PIVOT), 0.5)
				host.call("toast", "431.09", "Eighteen weights on the one side, of twenty-four kilograms each, and on the other what fell since yesterday. The beam comes to rest with the sand a finger's breadth too high.\n\nWhoever is on duty writes it down, and under it *scale checked*, and then does check the scale.", 12.0))
	var at := fr * Vector3(0, 1.35, -3.1)
	z.use(fr * Vector3(0, 1.30, 0.62), "Weigh the day", func(_c: Dictionary) -> bool:
		if float(st["say"]) > 0.0:
			return false
		st["push"] = 0.050
		st["say"] = 6.5
		host.call("sound", "chain", z.transform * (fr * PIVOT), 0.6)
		host.call("sound", "wood", z.transform * at, 0.4)
		return true, {"id": "weigh", "reach": 2.6, "name": "The balance", "sub": "It never quite stands still", "toward": fr * Vector3(0, 2.6, 0), "shapes": [beam, pans[0], pans[1]]})


# ------------------------------------------------------------------ 2. THE KEEPERS' TABLE: a ring, with a fire in it
static func table_y(r: float) -> float:
	return 4.40 - 1.98 * pow((3.0 - r) / 2.32, 2.0) if r < 3.0 else 4.40 - 1.62 * pow((r - 3.0) / 2.3, 2.0)


static func _table(k: Kit, z: Variant) -> void:
	_way(k, z, 1)
	# (behind every place there is a niche in the wall, as large as one needs for one thing)
	var cut: Array = []
	for j in 12:
		cut.append({"az": fposmod(seat_az(j), 360.0), "y": 1.30, "w": 0.40, "h": 0.52, "rise": 0.30, "n": 10, "deep": 0.21, "fill": "m.kee_smoke", "rev": "m.kee_lime", "sillkey": "m.kee_oak", "shut": true})
	_shell(k, 1, "m.kee_lime", 2.82, {"floor": "f.kee_table", "ops": cut})
	_pockets(k)
	# the vault comes down in the middle to a mouth no wider than a cart's wheel, and the smoke goes up it
	var prof := PackedVector2Array()
	for j in 9:
		var r := lerpf(0.68, 3.0, j / 8.0)
		prof.append(V(r, table_y(r)))
	for j in range(1, 9):
		var r := lerpf(3.0, RM + 0.03, j / 8.0)
		prof.append(V(r, table_y(r)))
	k.lathe("m.kee_lime", prof, 72)
	k.lathe("m.kee_smoke", PackedVector2Array([V(0.64, 2.42), V(0.52, 2.84), V(0.40, 3.5), V(0.32, 4.9)]), 36, 0.0, TAU, true)
	k.flat("m.black", _ring(0.34, 20), 4.88, false)
	_hoop(k, "m.kee_copper", 0.625, 0.705, 2.36, 2.46, 0.0, 360.0)
	for j in 3:      # (what the pot hangs from, and the ladle)
		var a := TAU * j / 3.0 + 0.2
		k.tube("m.kee_iron", PackedVector3Array([Vector3(cos(a) * 0.60, 2.42, sin(a) * 0.60), Vector3(cos(a) * 0.17, 1.12, sin(a) * 0.17)]), 0.006, 5)
	k.lathe("m.kee_copper", PackedVector2Array([V(0.0, 0.78), V(0.13, 0.80), V(0.205, 0.88), V(0.215, 0.98), V(0.19, 1.06), V(0.20, 1.09)]), 28)
	k.lathe("m.kee_copper", PackedVector2Array([V(0.198, 1.092), V(0.12, 1.135), V(0.03, 1.15), V(0.03, 1.165), V(0.0, 1.18)]), 28)
	P.brazier(k, Vector3.ZERO, 0.34, 0.52, true)
	# the ring itself, five hands broad, open toward the door for whoever fetches
	var g := 17.0
	var top := 0.755
	k.lathe("m.kee_oak", PackedVector2Array([V(1.38, top - 0.055), V(1.965, top - 0.055), V(1.98, top - 0.03), V(1.965, top), V(1.965, top), V(1.38, top), V(1.38, top), V(1.365, top - 0.03), V(1.38, top - 0.055)]), 72, deg_to_rad(90.0 + g), deg_to_rad(450.0 - g))
	for e: float in [-1.0, 1.0]:
		k.push(S.turn(180.0 + e * g))
		k.bx("m.kee_oak", -0.012, top - 0.055, -1.975, 0.012, top, -1.37)
		k.pop()
	for j in 8:
		var a := 180.0 + 30.0 + 300.0 * j / 7.0
		k.push(at_wall(a, 1.67))
		k.taper("m.kee_oak", PackedVector2Array([V(-0.045, -0.21), V(0.045, -0.21), V(0.045, 0.21), V(-0.045, 0.21)]), 0.0, PackedVector2Array([V(-0.035, -0.15), V(0.035, -0.15), V(0.035, 0.15), V(-0.035, 0.15)]), top - 0.055)
		k.pop()
	Cat.block(k, 1.37, 1.97, 180.0 + g, 540.0 - g, 0.0, 0.78, 23.0)
	# twelve stools, twelve bowls. Eleven have been turned over. The twelfth stands on a folded cloth, with a lid on it
	for j in 12:
		var a := seat_az(j)
		k.put(P.stool(k, "m.kee_oak"), S.turn(a + 1.2 * sin(j * 2.9)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.40 - 0.05 * sin(j * 1.7))))
		k.sol_cyl(S.pol(2.40, a), 0.18, 0.46)
		k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, top, -1.78)))
		if j == 8:
			k.bx("c.kee_rust", -0.13, 0.0, -0.11, 0.13, 0.008, 0.11, 0.003, "b")
			k.lathe("m.kee_clay", PackedVector2Array([V(0.036, 0.008), V(0.060, 0.022), V(0.078, 0.066), V(0.080, 0.074)]), 22)
			k.lathe("m.kee_oak", PackedVector2Array([V(0.086, 0.074), V(0.086, 0.086), V(0.030, 0.096), V(0.016, 0.110), V(0.0, 0.112)]), 22)
		else:
			k.lathe("m.kee_clay", PackedVector2Array([V(0.079, 0.0), V(0.076, 0.012), V(0.058, 0.052), V(0.036, 0.064), V(0.034, 0.072), V(0.030, 0.072), V(0.028, 0.062), V(0.0, 0.062)]), 22)
		k.pop()
	# what has been scratched in the board, between two places, in four hands
	k.push(S.turn((seat_az(5) + seat_az(6)) * 0.5) * Transform3D(Basis.IDENTITY, Vector3(0, top + 0.0012, -1.70)))
	_word(k, "m.black", V(-0.075, 0.0), 0.052, [4, 11, 2], 0.0016)
	_word(k, "m.black", V(0.085, 0.004), 0.054, [7, 0, 9], 0.0016)
	k.pop()
	# along the wall: a dresser, the meal, the tea
	_dresser(k)
	for q: Array in [[118.0, 0.27, 0.66], [130.0, 0.24, 0.56]]:
		k.put(P.jar(k, q[1], q[2], "m.kee_pot", true), at_wall(q[0], RM - 0.38))
		k.sol_cyl(S.pol(RM - 0.38, q[0]), q[1], q[2])
	k.push(at_wall(232.0, RM - 0.40))      # (the tea: a churn as high as one's hip)
	k.lathe("m.kee_oak", PackedVector2Array([V(0.17, 0.0), V(0.15, 0.40), V(0.135, 0.86), V(0.12, 0.87)]), 22)
	for y: float in [0.06, 0.42, 0.80]:
		k.lathe("m.brass", PackedVector2Array([V(0.176 - 0.042 * y, y - 0.02), V(0.180 - 0.042 * y, y), V(0.176 - 0.042 * y, y + 0.02)]), 22)
	k.lathe("m.kee_oak", PackedVector2Array([V(0.12, 0.87), V(0.0, 0.875)]), 22)
	k.tube("m.kee_oak", PackedVector3Array([Vector3(0, 0.86, 0), Vector3(0, 1.22, 0)]), 0.015, 8, true)
	k.sol_cyl(Vector3.ZERO, 0.18, 0.9)
	k.pop()
	k.push(at_wall(252.0, RM - 0.24))
	k.put(P.bench(k, 1.6, "m.kee_oak", 0.34), Transform3D.IDENTITY)
	k.sol_box(-0.8, 0.0, -0.2, 0.8, 0.46, 0.2)
	k.pop()
	# the one lamp: under the mouth, over the pot
	_shade(_hang_lamp(k, z, Vector3(0.0, 1.58, 0.0), 2.9, "Table", LOW, 1.7, 8.5, {"shadow": true, "cube": true, "size": 0.05}), 12.5)
	z.omni(k.xf * Vector3(0, 0.66, 0), Color(1.0, 0.36, 0.10), 0.5, 2.6, {"att": 1.3, "name": "Coals"})


static func seat_az(j: int) -> float:
	return 180.0 + 33.0 + 294.0 * j / 11.0


## what was in a pocket when they came down: one thing behind each of the twelve. The niche behind the lidded bowl is empty
static func _pockets(k: Kit) -> void:
	for j in 12:
		k.push(at_wall(seat_az(j), RM + 0.09, 1.302))
		match j:
			0:      # a flute, of reed
				k.push(Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.BACK, 0.0), Vector3(0, 0.013, 0.01)))
				k.tube("m.reed", PackedVector3Array([Vector3(-0.155, 0, 0), Vector3(0.155, 0, 0)]), 0.0115, 10, true)
				for i in 6:
					k.lathe_at("m.black", V(-0.02 + 0.026 * i, 0.0), PackedVector2Array([V(0.0042, 0.0113), V(0.0, 0.0117)]), 8)
				for x: float in [-0.12, -0.05, 0.135]:
					k.tube("m.thread", PackedVector3Array([Vector3(x, 0, 0), Vector3(x + 0.010, 0, 0)]), 0.0125, 10)
				k.pop()
			1:      # a pebble, with a white ring round it
				k.push(Transform3D(Basis.from_scale(Vector3(1.25, 0.62, 1.0)), Vector3(0.01, 0.026, 0.01)))
				k.ball("m.bas", Vector3.ZERO, 0.042, 16)
				k.pop()
				k.push(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0.01, 0.026, 0.01)))
				var ring := PackedVector3Array()
				for i in 21:
					ring.append(Vector3(0.008, cos(TAU * i / 20.0) * 0.0262, sin(TAU * i / 20.0) * 0.0423))
				k.tube("m.white", ring, 0.0014, 5)
				k.pop()
			2:      # a tin, dented
				k.lathe("m.kee_tin", PackedVector2Array([V(0.045, 0.0), V(0.046, 0.004), V(0.044, 0.05), V(0.046, 0.074), V(0.048, 0.076), V(0.048, 0.094), V(0.044, 0.098), V(0.0, 0.099)]), 20)
				k.lathe("c.kee_rust", PackedVector2Array([V(0.0464, 0.022), V(0.0464, 0.060)]), 20)
			3:      # a nest, and nothing in it
				for i in 9:
					var hoop := PackedVector3Array()
					for q in 15:
						var a := TAU * q / 14.0 + i
						var r := 0.052 + 0.012 * sin(i * 2.1) + 0.004 * sin(a * 3.0 + i)
						hoop.append(Vector3(cos(a) * r, 0.012 + 0.005 * i + 0.006 * sin(a * 2.0 + i * 1.3), sin(a) * r))
					k.tube(["m.reed", "m.trenc", "m.rope"][i % 3], hoop, 0.0042, 5)
				k.lathe("m.kee_dry", PackedVector2Array([V(0.050, 0.030), V(0.030, 0.014), V(0.0, 0.010)]), 16, 0.0, TAU, true)
			4:      # a pair of spectacles on a folded handkerchief
				k.bx("c.white", -0.075, 0.0, -0.055, 0.075, 0.012, 0.055, 0.004, "b")
				k.bx("c.white", -0.072, 0.012, -0.052, 0.070, 0.020, 0.050, 0.003, "b")
				for e: float in [-1.0, 1.0]:
					k.push(Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(e * 0.027, 0.040, 0.022)))
					k.lathe_z("m.kee_iron", Vector3(0, 0, -0.001), 0.0215, 0.0022, 20, true)
					k.lathe_z("glass", Vector3(0, 0, 0.0012), 0.0190, 0.0008, 20)
					k.pop()
					k.tube("m.kee_iron", PackedVector3Array([Vector3(e * 0.048, 0.044, 0.020), Vector3(e * 0.046, 0.030, -0.050)]), 0.0011, 5)
				k.tube("m.kee_iron", PackedVector3Array([Vector3(-0.007, 0.046, 0.024), Vector3(0.0, 0.049, 0.025), Vector3(0.007, 0.046, 0.024)]), 0.0012, 5)
			5:      # a small box with a lid that slides
				k.push(Transform3D(Basis(Vector3.UP, -0.2), Vector3.ZERO))
				k.bx("m.kee_oakd", -0.085, 0.0, -0.045, 0.085, 0.052, 0.045, 0.003, "b")
				k.bx("m.kee_ash", -0.060, 0.052, -0.040, 0.112, 0.060, 0.040, 0.002)
				k.pop()
			6:      # a brush, stiff with white, and what is left of the paint
				k.tube("m.kee_ash", PackedVector3Array([Vector3(-0.10, 0.012, 0.03), Vector3(0.05, 0.012, 0.0)]), PackedFloat32Array([0.004, 0.007]), 8, true)
				k.tube("m.white", PackedVector3Array([Vector3(0.05, 0.012, 0.0), Vector3(0.075, 0.013, -0.005), Vector3(0.112, 0.010, -0.012)]), PackedFloat32Array([0.008, 0.012, 0.002]), 8)
				k.lathe_at("m.kee_clay", V(-0.03, -0.05), PackedVector2Array([V(0.026, 0.0), V(0.034, 0.030), V(0.031, 0.030), V(0.027, 0.016), V(0.0, 0.014)]), 16)
			7:      # three books, not of this house's binding
				k.bx("m.kee_calf", -0.080, 0.0, -0.055, 0.075, 0.026, 0.055, 0.003, "b")
				k.push(Transform3D(Basis(Vector3.UP, 0.14), Vector3(0, 0.026, 0)))
				k.bx("m.kee_green", -0.070, 0.0, -0.050, 0.070, 0.019, 0.050, 0.003, "b")
				k.pop()
				k.push(Transform3D(Basis(Vector3.UP, -0.10), Vector3(0.004, 0.045, 0)))
				k.bx("m.kee_vell", -0.064, 0.0, -0.046, 0.062, 0.014, 0.046, 0.002, "b")
				k.pop()
			8:      # (nothing: it has been dusted)
				pass
			9:      # a ball of red wool
				_ball(k, 1, Transform3D(Basis(Vector3.BACK, 0.7), Vector3(-0.02, 0.066, 0.0)))
			10:      # a bell without a clapper, on its side
				k.push(Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.BACK, 1.32), Vector3(0.05, 0.034, 0.0)))
				k.lathe("m.brass2", PackedVector2Array([V(0.036, 0.0), V(0.037, 0.004), V(0.029, 0.030), V(0.023, 0.062), V(0.012, 0.076), V(0.0, 0.080)]), 20)
				k.lathe("m.black", PackedVector2Array([V(0.034, 0.002), V(0.026, 0.030), V(0.0, 0.055)]), 16, 0.0, TAU, true)
				k.pop()
			11:      # a child's shoe
				var toe := PackedVector2Array([V(-0.024, 0.055), V(0.024, 0.055), V(0.030, 0.0), V(0.026, -0.055), V(0.0, -0.072), V(-0.026, -0.055), V(-0.028, 0.0)])
				k.prism("m.kee_calf", toe, 0.0, 0.007)
				k.taper("m.kee_calf", toe, 0.007, PackedVector2Array([V(-0.022, 0.053), V(0.022, 0.053), V(0.020, 0.010), V(0.012, -0.020), V(0.0, -0.028), V(-0.012, -0.020), V(-0.020, 0.010)]), 0.046)
				k.flat("m.black", PackedVector2Array([V(-0.017, 0.047), V(0.017, 0.047), V(0.015, 0.012), V(0.0, -0.006), V(-0.015, 0.012)]), 0.0465)
		k.pop()


static func _dresser(k: Kit) -> void:
	k.push(at_wall(0.0, RM - 0.30))
	k.bx("m.kee_oak", -1.10, 0.0, -0.20, 1.10, 0.86, 0.22, 0.008, "b")
	for j in 4:
		k.bx("m.kee_oakd", -1.04 + 0.53 * j, 0.10, 0.22, -0.55 + 0.53 * j, 0.78, 0.232, 0.010, "n")
		k.lathe_z("m.brass", Vector3(-0.62 + 0.53 * j, 0.46, 0.232), 0.016, 0.020, 12)
	k.bx("m.kee_oak", -1.14, 0.86, -0.22, 1.14, 0.895, 0.26, 0.006)
	k.sol_box(-1.14, 0.0, -0.24, 1.14, 0.90, 0.26)
	for y: float in [1.42, 1.78]:
		k.bx("m.kee_oak", -1.05, y, -0.20, 1.05, y + 0.026, 0.02, 0.004)
	for x: float in [-1.05, 0.0, 1.02]:
		k.bx("m.kee_oak", x, 0.895, -0.20, x + 0.028, 1.806, 0.0, 0.004)
	for i in 14:      # (whoever washes up puts the good ones on top)
		var x := -0.92 + 0.142 * i + (0.02 if i > 6 else 0.0)
		k.push(k.at(Vector3(x, 1.446 if i % 2 == 0 else 1.806, -0.09)))
		k.lathe("m.kee_clay" if i % 3 != 0 else "m.kee_copper", PackedVector2Array([V(0.060, 0.0), V(0.058, 0.010), V(0.044, 0.044), V(0.026, 0.054), V(0.0, 0.055)]), 16)
		k.pop()
	k.push(k.at(Vector3(-0.66, 0.895, 0.02)))      # (a round loaf, begun; a cheese under a cloth)
	k.lathe("m.kee_oakd", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.20, 0.018), V(0.0, 0.018)]), 24)
	k.lathe("m.kee_clay", PackedVector2Array([V(0.13, 0.018), V(0.15, 0.045), V(0.12, 0.092), V(0.05, 0.108), V(0.0, 0.110)]), 20, 0.5, 5.4)
	for q: Array in [[0.5, 1.0], [5.4, -1.0]]:
		var d := Vector3(cos(q[0]), 0, sin(q[0]))
		var cutp := PackedVector3Array()
		for e: Vector2 in [V(0.0, 0.018), V(0.13, 0.018), V(0.15, 0.045), V(0.12, 0.092), V(0.05, 0.108), V(0.0, 0.110)]:
			cutp.append(d * e.x + Vector3(0, e.y, 0))
		k.face("m.kee_yarn", cutp, Vector3(sin(q[0]), 0, -cos(q[0])) * float(q[1]))
	k.pop()
	k.push(k.at(Vector3(0.55, 0.895, 0.02)))
	k.lathe("c.white", PackedVector2Array([V(0.21, 0.0), V(0.17, 0.02), V(0.135, 0.10), V(0.09, 0.125), V(0.0, 0.130)]), 20)
	k.pop()
	k.pop()


# ------------------------------------------------------------------ 3. THE OPEN VAULT: what can be looked at
## where they stand, sunwise from the door: which, and at what azimuth of the room's. The last of them stands in the middle, and there is nothing on it
const STANDS := {"clock": 200.0, "abacus": 240.0, "air": 280.0, "lamp": 320.0, "map": 0.0, "cup": 40.0, "mask": 80.0, "lead": 120.0}
const STAND_R := 3.55

static func stand(id: String) -> Vector3:
	return Vector3.ZERO if id == "letter" else S.pol(STAND_R, float(STANDS[id]))


static func _open(k: Kit, z: Variant) -> void:
	_way(k, z, 2, "m.kee_ash")
	_shell(k, 2, "m.kee_plain", 5.60, {"floor": "f.kee_open"})
	_hoop(k, "m.kee_white", RM - 0.03, RM, 0.0, 0.10, 191.5, 528.5, "ob")
	# the ceiling comes down to each of them as cloth would if it were taken hold of from below
	var spots: Array = [Vector3.ZERO]
	for id: String in STANDS:
		spots.append(stand(id))
	k.flat("m.kee_plain", _ring(RM + 0.03, 64), 5.58, false)
	var bells: Array = []
	for i in spots.size():
		var c: Vector3 = spots[i]
		k.push(Transform3D(Basis.IDENTITY, c))
		var out := PackedVector2Array()
		var in_ := PackedVector2Array()
		for j in 13:
			var t := j / 12.0
			var y := lerpf(3.62, 5.585, t)
			out.append(V(0.34 + 0.98 * t * t * t, y))
		for j in 9:
			var t := j / 8.0
			in_.append(V(lerpf(0.335, 0.11, t * t), lerpf(3.62, 4.62, t)))
		k.lathe("m.kee_plain", out, 40)
		k.lathe("m.kee_bell", in_, 30, 0.0, TAU, true)
		k.lathe("m.kee_white", PackedVector2Array([V(0.334, 3.622), V(0.334, 3.606), V(0.346, 3.600), V(0.352, 3.612), V(0.345, 3.625)]), 40)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 4.60, 0)))
		k.lathe("g.wax", PackedVector2Array([V(0.0, -0.10), V(0.045, -0.085), V(0.075, -0.04), V(0.080, 0.0)]), 16)
		k.pop()
		k.pop()
		var l: SpotLight3D = z.spot(k.xf * (c + Vector3(0, 4.40, 0)), k.xf * c, PALE, 2.3 if i > 0 else 3.4, 6.0, 19.0 if i > 0 else 21.0, {"att": 0.8, "edge": 0.7, "spec": 0.4, "name": "Bell%d" % i, "gi": 1.0, "shadow": i in [0, 4, 5, 7, 8], "size": 0.04})
		_shade(l, 13.5)
		l.set_meta("e", l.light_energy)
		bells.append(l)
	z.set_meta("bells", bells)
	# (what nine white circles in a floor give back, which is more than the bounce has cells for)
	for e: float in [-1.0, 1.0]:
		var back: OmniLight3D = z.omni(k.xf * Vector3(e * 1.75, 0.80, e * 0.3), PALE, 0.085, 8.5, {"att": 0.5, "name": "Back%d" % int(e + 1.0), "spec": 0.0, "nogi": true, "stands": "what nine white rounds in a floor give back"})
		back.set_meta("e", back.light_energy)
		bells.append(back)
	# a circle for each of them in the floor, and round it a track. Round the empty one it has been walked deepest
	for i in spots.size():
		var c: Vector3 = spots[i]
		var cc := V(c.x, c.z)
		k.band("m.brass", _ring(0.425, 48, cc), _ring(0.415, 48, cc), 0.002)
		k.band("f.kee_track", _ring(1.06 if i > 0 else 1.32, 56, cc), _ring(0.70 if i > 0 else 0.62, 56, cc), 0.0022 if i > 0 else 0.0030)
		k.push(Transform3D(Basis.IDENTITY, c))
		if i != 8:      # (lead: its slab has gone down by a thumb's breadth, and it stands on the floor)
			k.lathe("m.kee_white", PackedVector2Array([V(0.250, 0.0), V(0.250, 0.05), V(0.215, 0.07), V(0.190, 0.10), V(0.175, 0.90), V(0.190, 0.94), V(0.235, 0.965), V(0.235, 0.965), V(0.235, 1.0), V(0.235, 1.0), V(0.0, 1.0)]), 32)
			k.sol_cyl(Vector3.ZERO, 0.25, 1.02)
		k.pop()
	_things(k, z)
	# by the door: a shelf no higher than a step, for a pair of sandals; and a desk with the register
	k.push(at_wall(160.0, RM - 0.24))
	k.bx("m.kee_white", -0.36, 0.0, -0.20, 0.36, 0.17, 0.20, 0.012, "b")
	k.sol_box(-0.36, 0.0, -0.22, 0.36, 0.18, 0.2)
	for e: float in [-0.075, 0.075]:
		k.push(k.at(Vector3(e, 0.17, -0.02), 0.03 * signf(e)))
		var sole := PackedVector2Array()
		for i in 18:
			var a := TAU * i / 18.0
			sole.append(V(0.046 * sin(a) * (1.0 + 0.24 * cos(a)), 0.132 * cos(a)))
		k.prism("m.kee_calf", sole, 0.0, 0.014)
		k.tube("m.kee_calf", Kit.bend(PackedVector3Array([Vector3(-0.046, 0.010, 0.02), Vector3(-0.030, 0.052, 0.045), Vector3(0.0, 0.050, 0.075), Vector3(0.030, 0.052, 0.045), Vector3(0.046, 0.010, 0.02)]), 0.02, 3), 0.0055, 5)
		k.tube("m.kee_calf", PackedVector3Array([Vector3(0.0, 0.050, 0.075), Vector3(0.0, 0.012, 0.108)]), 0.004, 5)
		k.pop()
	k.pop()
	k.push(at_wall(201.0, RM - 0.40) * Transform3D(Basis.IDENTITY, Vector3(0.28, 0, 0)))
	k.put(P.table(k, 0.95, 0.52, {"key": "m.kee_ash"}), Transform3D.IDENTITY)
	k.sol_box(-0.48, 0.0, -0.27, 0.48, 0.79, 0.27)
	k.put(P.open_book(k), k.at(Vector3(0.0, 0.764, 0.0)))
	k.put(_pen(k), k.at(Vector3(0.36, 0.764, 0.10), -0.5))
	k.pop()


## the nine of them. Nothing of what they are said to be is to be seen, but for one or two
static func _things(k: Kit, z: Variant) -> void:
	var fr := room(2)
	var host: Node = z.host
	# LS-011: it goes when whoever is looking at it does
	k.push(at_wall(STANDS["clock"], STAND_R, 1.0))
	k.bx("m.kee_oakd", -0.085, 0.0, -0.055, 0.085, 0.022, 0.055, 0.004, "b")
	k.bx("m.kee_oak", -0.070, 0.022, -0.042, 0.070, 0.205, 0.042, 0.006, "b")
	k.bx("m.kee_oakd", -0.080, 0.205, -0.050, 0.080, 0.222, 0.050, 0.004)
	_out(k, "m.brass", Vector3(0, 0.122, 0.042), PackedVector2Array([V(0.060, 0.0), V(0.060, 0.008), V(0.053, 0.010)]), 28)
	_dial(k, Vector3(0, 0.122, 0.0505), 0.054, 24, "m.kee_dialx")
	k.pop()
	# LS-014: seven rods of beads. One bead is down
	k.push(at_wall(STANDS["abacus"], STAND_R, 1.0) * Transform3D(Basis(Vector3.RIGHT, -0.30), Vector3(0, 0.012, 0.02)))
	for q: Array in [[-0.17, 0.0, 0.17, 0.016], [-0.17, 0.224, 0.17, 0.24], [-0.17, 0.016, -0.155, 0.224], [0.155, 0.016, 0.17, 0.224], [-0.155, 0.150, 0.155, 0.158]]:
		k.bx("m.kee_oakd", q[0], q[1], -0.012, q[2], q[3], 0.012, 0.003)
	for i in 7:
		var x := -0.132 + 0.044 * i
		k.tube("m.brassl", PackedVector3Array([Vector3(x, 0.014, 0), Vector3(x, 0.226, 0)]), 0.0016, 4)
		for j in 7:
			var y := 0.026 + 0.0165 * j if j < 5 else 0.181 + 0.0165 * (j - 5)
			if j >= 5:
				y += 0.012
			if i == 4 and j == 4:
				y = 0.140
			k.push(k.at(Vector3(x, y, 0)))
			k.lathe("m.kee_shell" if i != 4 or j != 4 else "m.kee_wax", PackedVector2Array([V(0.003, -0.0078), V(0.0165, 0.0), V(0.003, 0.0078)]), 12)
			k.pop()
	k.pop()
	# LS-019: a glass with a stopper waxed into it
	k.push(at_wall(STANDS["air"], STAND_R, 1.0))
	k.lathe("glass", PackedVector2Array([V(0.0, 0.004), V(0.055, 0.004), V(0.078, 0.030), V(0.086, 0.075), V(0.070, 0.125), V(0.032, 0.160), V(0.024, 0.180), V(0.024, 0.215), V(0.032, 0.220)]), 30)
	k.lathe("m.kee_oak", PackedVector2Array([V(0.022, 0.205), V(0.023, 0.238), V(0.0, 0.242)]), 14)
	k.lathe("m.kee_wax", PackedVector2Array([V(0.026, 0.200), V(0.036, 0.214), V(0.036, 0.226), V(0.024, 0.234)]), 18)
	k.tube("m.thread", PackedVector3Array([Vector3(0.026, 0.195, 0.0), Vector3(0.060, 0.14, 0.05), Vector3(0.085, 0.02, 0.075)]), 0.0012, 4)
	k.pop()
	# LS-023: a lamp, out
	k.push(at_wall(STANDS["lamp"], STAND_R, 1.0))
	k.lathe("m.brass", PackedVector2Array([V(0.062, 0.0), V(0.066, 0.012), V(0.030, 0.026), V(0.020, 0.060), V(0.050, 0.085), V(0.060, 0.110), V(0.050, 0.132), V(0.022, 0.140), V(0.0, 0.142)]), 24)
	k.lathe("m.black", PackedVector2Array([V(0.0055, 0.140), V(0.005, 0.156), V(0.0, 0.158)]), 8)
	k.lathe("glass", PackedVector2Array([V(0.034, 0.140), V(0.044, 0.180), V(0.036, 0.235), V(0.024, 0.300)]), 24)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0.050, 0.118, 0), Vector3(0.098, 0.118, 0), Vector3(0.098, 0.050, 0), Vector3(0.030, 0.034, 0)]), 0.02, 3), 0.0045, 6)
	k.pop()
	# LS-031: a map
	k.push(at_wall(STANDS["map"], STAND_R, 1.0))
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.060, 0.0)))
	k.bx("m.kee_ash", -0.23, -0.010, -0.165, 0.23, 0.0, 0.165, 0.003)
	k.bx("m.kee_vell", -0.215, 0.0, -0.150, 0.215, 0.0012, 0.150, 0.0, "b")
	for j in 9:      # (hills, a river, one bridge)
		var pts := PackedVector2Array()
		var r := 0.020 + 0.0135 * j
		for i in 30:
			var a := TAU * i / 30.0
			pts.append(V(-0.070 + cos(a) * r * 1.15 * (1.0 + 0.16 * sin(a * 3.0 + 0.3 * j)), -0.018 + sin(a) * r * 0.86 * (1.0 + 0.12 * cos(a * 2.0 + 0.2 * j))))
		_line(k, "m.black", pts, 0.0008, 0.0016, true)
	var riv := PackedVector2Array()
	for i in 26:
		var t := i / 25.0
		riv.append(V(0.095 + 0.028 * sin(t * 7.0) + 0.02 * t, -0.146 + 0.292 * t))
	_line(k, "m.kee_lead", riv, 0.0032, 0.0017)
	_line(k, "m.black", PackedVector2Array([V(0.080, 0.036), V(0.142, 0.050)]), 0.0014, 0.0021)
	_line(k, "m.black", PackedVector2Array([V(0.078, 0.044), V(0.140, 0.058)]), 0.0014, 0.0021)
	k.pop()
	k.bx("m.kee_ash", -0.20, 0.0, -0.13, 0.20, 0.028, 0.13, 0.004, "b")
	k.bx("m.kee_ash", -0.16, 0.028, -0.13, 0.16, 0.118, -0.115, 0.0)
	k.pop()
	# LS-037: a cup
	k.push(at_wall(STANDS["cup"], STAND_R, 1.0))
	k.lathe("m.kee_oakd", PackedVector2Array([V(0.0, 0.0), V(0.080, 0.0), V(0.086, 0.010), V(0.078, 0.012), V(0.0, 0.012)]), 24)
	k.lathe("m.kee_shell", PackedVector2Array([V(0.024, 0.012), V(0.026, 0.020), V(0.042, 0.034), V(0.050, 0.066), V(0.051, 0.074), V(0.048, 0.074)]), 26)
	k.lathe("m.kee_shell", PackedVector2Array([V(0.048, 0.074), V(0.046, 0.060)]), 26)
	k.lathe("m.kee_tea", PackedVector2Array([V(0.0470, 0.0640), V(0.0, 0.0640)]), 24)
	k.push(k.at(Vector3(-0.135, 0, 0.095)))      # (this morning's)
	k.band("m.kee_tea", _ring(0.0385, 28), _ring(0.0335, 28), 0.0012)
	k.pop()
	# (and the cloth it will be wiped away with)
	k.tube("m.brassl", PackedVector3Array([Vector3(0, -0.215, 0.17), Vector3(0, -0.215, 0.205), Vector3(0, -0.200, 0.214)]), 0.0035, 6)
	var hung: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		for j in 13:
			var u := j / 12.0 * 2.0 - 1.0
			var w := lerpf(0.010, 0.066, pow(t, 0.45))
			row.append(Vector3(u * w, -0.205 - 0.27 * t - 0.018 * absf(u) * t - 0.010 * u * t, 0.205 + 0.007 * sin(u * 7.0 + 1.0) * smoothstep(0.0, 0.4, t)))
		hung.append(row)
	k.sheet("c.white", hung, false, 1.0, true)
	k.pop()
	z.tick(_steam(z, fr * (stand("cup") + Vector3(0, 1.10, 0))))
	# LS-042: a mask, with its face to the wall
	k.push(at_wall(STANDS["mask"], STAND_R, 1.0))
	k.lathe("m.kee_oakd", PackedVector2Array([V(0.0, 0.0), V(0.075, 0.0), V(0.075, 0.014), V(0.012, 0.020), V(0.010, 0.10), V(0.0, 0.10)]), 20)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, 0.215, -0.02)))
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		for j in 29:
			var a := TAU * (j % 28) / 28.0
			var g := sin(t * PI * 0.5)
			row.append(Vector3(cos(a) * 0.088 * g * (1.0 - 0.10 * maxf(0.0, -sin(a))), sin(a) * 0.122 * g, -0.070 * cos(t * PI * 0.5)))
		rows.append(row)
	k.sheet("m.kee_oak", rows, false, 1.0, true)
	k.tube("m.kee_calf", PackedVector3Array([Vector3(-0.084, 0.03, 0.0), Vector3(-0.04, 0.012, 0.030), Vector3(0.03, 0.0, 0.034), Vector3(0.084, 0.03, 0.0)]), 0.0045, 5)
	k.pop()
	k.pop()
	# LS-047: a canister of lead, on the floor. The slab under it has gone down
	k.push(Transform3D(Basis.IDENTITY, stand("lead")))
	k.flat("m.black", _ring(0.262, 36), 0.0028)
	k.flat("f.kee_track", _ring(0.250, 36), 0.0034)
	k.lathe("m.kee_sheet", PackedVector2Array([V(0.170, 0.0), V(0.176, 0.02), V(0.176, 0.46), V(0.176, 0.46), V(0.200, 0.47), V(0.204, 0.50), V(0.200, 0.53), V(0.176, 0.54), V(0.150, 0.565), V(0.0, 0.575)]), 34)
	for j in 8:
		var a := TAU * j / 8.0
		k.lathe_at("m.kee_iron", V(cos(a) * 0.186, sin(a) * 0.186), PackedVector2Array([V(0.012, 0.53), V(0.012, 0.548), V(0.0, 0.552)]), 6)
	k.tube("m.kee_iron", Kit.bend(PackedVector3Array([Vector3(-0.09, 0.565, 0), Vector3(-0.09, 0.64, 0), Vector3(0.09, 0.64, 0), Vector3(0.09, 0.565, 0)]), 0.03, 3), 0.010, 6)
	k.tube("c.kee_rope", PackedVector3Array([Vector3(0.06, 0.64, 0.0), Vector3(0.10, 0.52, 0.17), Vector3(0.12, 0.36, 0.182), Vector3(0.13, 0.28, 0.184)]), 0.0075, 6, true)
	k.sol_cyl(Vector3.ZERO, 0.20, 0.62)
	k.pop()
	# LS-055: a stand, a small card, and where something used to lie
	k.bx("m.kee_slip", -0.052, 1.0, 0.135, 0.052, 1.0016, 0.195, 0.0, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.0018, 0.165)))
	for i in 4:
		k.band("m.black", _ring(0.0085, 12, V(-0.033 + 0.022 * i, 0.0)), _ring(0.0072, 12, V(-0.033 + 0.022 * i, 0.0)), 0.0)
	k.pop()
	k.bx("f.kee_track", -0.085, 1.0, -0.075, 0.085, 1.0006, 0.045, 0.0, "nsewb")
	# (what the lamp shows, for as long as it burns)
	var lq := Kit.new()
	lq.bx("m.kee_vell", -0.080, 0.0, -0.055, 0.080, 0.004, 0.055, 0.0, "b")
	lq.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.004, 0)))
	lq.lathe("m.kee_wax", PackedVector2Array([V(0.0145, 0.0), V(0.013, 0.003), V(0.0, 0.004)]), 14)
	lq.pop()
	var letter: Node3D = z.mover("Letter", lq, fr * Transform3D(Basis(Vector3.UP, 0.12), Vector3(0, 1.001, -0.015)))
	letter.visible = false
	var fq := Kit.new()
	P.flame(fq, 0.020, 0.062)
	var fl: Node3D = z.mover("PastFlame", fq, fr * Transform3D(Basis.IDENTITY, stand("lamp") + Vector3(0, 1.158, 0)))
	fl.visible = false
	var past: OmniLight3D = z.omni(fr * (stand("lamp") + Vector3(0, 1.24, 0)), Color(0.72, 0.80, 1.0), 0.0, 9.0, {"att": 0.9, "nogi": true, "shadow": true, "cube": true, "size": 0.02, "name": "Past"})
	_shade(past, 9.0)
	var st := {"t": -1.0, "walk": 0.0, "at": Vector3.INF, "steps": 0.0}
	z.use(fr * (stand("lamp") + Vector3(0, 1.20, 0)), "Light it", func(_c: Dictionary) -> bool:
		if float(st["t"]) > 0.0:
			return false
		st["t"] = 11.0
		host.call("sound", "tick", z.transform * (fr * stand("lamp")), 0.5)
		return true, {"id": "past", "reach": 1.9, "name": "LS-023", "sub": "Not in bedrooms", "boxes": [_lamp_box(fr, stand("lamp"))]})
	z.tick(func(dt: float) -> void:
		var feet: Vector3 = fr.affine_inverse() * ((z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3))
		var t: float = st["t"]
		if t > 0.0:
			t -= dt
			st["t"] = t
			var e := smoothstep(0.0, 1.6, t) * smoothstep(11.0, 9.6, t)
			for l: Light3D in z.get_meta("bells", []):
				l.light_energy = float(l.get_meta("e")) * (1.0 - 0.93 * e)
			past.light_energy = 2.4 * e * (0.92 + 0.08 * sin(t * 13.0))
			fl.visible = e > 0.05
			letter.visible = e > 0.35
			if t <= 0.0:
				st["t"] = -1.0
				past.light_energy = 0.0
				fl.visible = false
				letter.visible = false
		if feet.length() > 7.5 or absf(feet.y) > 2.5:
			st["at"] = Vector3.INF
			return
		if st["at"] != Vector3.INF:      # (LS-011 goes as far as one walks, and stops when one does)
			st["walk"] = float(st["walk"]) + minf((feet - (st["at"] as Vector3)).length(), 0.5) / 42.0
		st["at"] = feet
		var dx := z.mats.call("mat", "m.kee_dialx") as ShaderMaterial
		dx.set_shader_parameter("hour", 4.2 + float(st["walk"]) * 1.0)
		dx.set_shader_parameter("beat", 0.0)
		dx.set_shader_parameter("own_sec", float(st["walk"]) * 60.0))


static func _lamp_box(fr: Transform3D, p: Vector3) -> Array:
	var c := fr * p
	return [c.x - 0.13, c.y + 0.99, c.z - 0.13, c.x + 0.13, c.y + 1.32, c.z + 0.13]


## a line of ink on a sheet
static func _line(k: Kit, key: String, pts: PackedVector2Array, hw: float, y: float, shut := false) -> void:
	var n := pts.size()
	for i in (n if shut else n - 1):
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var t := (b - a).normalized().orthogonal() * hw
		var d := (b - a).normalized() * hw * 0.6
		k.quad(key, Vector3(a.x - t.x - d.x, y, a.y - t.y - d.y), Vector3(b.x - t.x + d.x, y, b.y - t.y + d.y), Vector3(b.x + t.x + d.x, y, b.y + t.y + d.y), Vector3(a.x + t.x - d.x, y, a.y + t.y - d.y), Vector3.UP)


## what rises from a cup: two sheets of nothing much
static func _steam(z: Variant, at: Vector3) -> Callable:
	var gp := GPUParticles3D.new()
	gp.name = "Steam"
	gp.amount = 9
	gp.lifetime = 2.6
	gp.position = at
	gp.visibility_aabb = AABB(Vector3(-0.3, -0.1, -0.3), Vector3(0.6, 0.8, 0.6))
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 8.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.09
	pm.gravity = Vector3(0, 0.02, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.018
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	pm.color_ramp = gt
	gp.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.10)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	var rt := GradientTexture2D.new()
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(0.5, 0.0)
	var g2 := Gradient.new()
	g2.offsets = PackedFloat32Array([0.0, 1.0])
	g2.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.0)])
	rt.gradient = g2
	sm.albedo_texture = rt
	q.material = sm
	gp.draw_pass_1 = q
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gp.layers = z.layers()
	z.add_child(gp)
	return func(_dt: float) -> void: pass


# ------------------------------------------------------------------ the Order's letters, by hand (they are the ones on the Catalogue's south wall): lines that hang from a line
static func _letter(k: Kit, key: String, c: Vector2, h: float, id: int, vowel: int, hw: float, y := 0.0) -> void:
	var s := h * 0.5
	var RN := RandomNumberGenerator.new()
	RN.seed = 400 + id * 7
	var L := func(a: Vector2, b: Vector2) -> void: _line(k, key, PackedVector2Array([c + V(a.x, -a.y) * s, c + V(b.x, -b.y) * s]), hw, y)
	var O := func(m: Vector2, r: float) -> void:
		var p := PackedVector2Array()
		for i in 14:
			p.append(c + V(m.x + cos(TAU * i / 14.0) * r, -m.y + sin(TAU * i / 14.0) * r) * s)
		_line(k, key, p, hw, y, true)
	L.call(V(-0.58, 0.46), V(0.55, 0.47))
	var x: float = [-0.45, 0.45, 0.0][id % 3]
	var low := -0.62 if id % 2 == 0 else -0.30
	L.call(V(x, 0.46), V(x, low))
	var side := -1.0 if x > 0.0 or (x == 0.0 and id % 4 < 2) else 1.0
	var at := V(x + side * (0.42 if x == 0.0 else 0.80), -0.05 if id % 5 < 3 else -0.46)
	L.call(V(x, low * 0.5), at)
	match id % 4:
		0: L.call(at, at + V(0.0, 0.50))
		1: O.call(at + V(0.0, -0.17), 0.17)
		2: L.call(at, V(-at.x * 0.6, -0.62))
	if id % 7 < 3:
		L.call(V(-0.45, 0.10), V(0.40, 0.18))
	match vowel:
		1:
			L.call(V(-0.05, 0.62), V(0.18, 0.80))
			L.call(V(0.18, 0.80), V(0.42, 0.62))
		2: L.call(V(-0.30, -0.80), V(0.20, -0.78))
		3: O.call(V(0.0, 0.76), 0.12)


## a line of them, its middle at c
static func _word(k: Kit, key: String, c: Vector2, h: float, ids: Array, hw: float, y := 0.0) -> void:
	for i in ids.size():
		if int(ids[i]) >= 0:
			_letter(k, key, c + V((i - (ids.size() - 1) * 0.5) * h * 0.74, 0.0), h, ids[i], (int(ids[i]) * 5 + i) % 4, hw, y)


# ------------------------------------------------------------------ 3. THE UNMAKING ROOM: a carpet, half of it gone
const LOOM := -1.20
const EDGE := 1.86                     # how high it still is

static func _unmake(k: Kit, z: Variant) -> void:
	_way(k, z, 3, "m.kee_oak")
	_shell(k, 3, "m.kee_lime", 5.06, {"floor": "f.kee_loom"})
	_over(k, "m.kee_web", RM + 0.04, func(q: Vector2) -> float: return 5.02 - 2.1 * pow(q.y / RM, 2.0), func(q: Vector2) -> Vector2: return V(q.x, q.y * 1.12), 12, 72)
	for x: float in [-2.30, 2.30]:
		var half := sqrt(RM * RM - x * x)
		var foot := 5.02 - 2.1 * pow(half / RM, 2.0)
		M.rib(k, "m.kee_clay", Vector3(x, foot, 0), Vector3(0, 0, 1), 2.0 * half - 0.30, 5.02 - foot - 0.15, 0.30, 0.17, {"n": 22, "solid": false})
		for e: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, 0.0 if e < 0.0 else PI), Vector3(x, foot, e * (half - 0.02))))
			k.taper("m.kee_rib", PackedVector2Array([V(-0.08, -0.05), V(0.08, -0.05), V(0.08, 0.05), V(-0.08, 0.05)]), -0.40, PackedVector2Array([V(-0.19, -0.05), V(0.19, -0.05), V(0.19, 0.22), V(-0.19, 0.22)]), -0.08)
			k.prism("m.kee_rib", PackedVector2Array([V(-0.19, -0.05), V(0.19, -0.05), V(0.19, 0.22), V(-0.19, 0.22)]), -0.08, 0.02)
			k.pop()
	_loom(k, z)
	# where the two sit who undo it: a board across two trestles, as wide as the loom
	k.bx("m.kee_oak", -1.75, 0.46, LOOM + 0.62, 1.75, 0.505, LOOM + 0.94, 0.006)
	for x: float in [-1.45, 1.45]:
		k.bx("m.kee_oak", x - 0.05, 0.0, LOOM + 0.64, x + 0.05, 0.46, LOOM + 0.92, 0.006, "b")
	k.sol_box(-1.75, 0.0, LOOM + 0.60, 1.75, 0.51, LOOM + 0.96)
	for x: float in [-0.70, 0.62]:
		k.put(P.cushion(k, "c.kee_felt" if x < 0.0 else "c.kee_rust", false), Transform3D(Basis(Vector3.UP, 0.05 * x) * Basis.from_scale(Vector3(0.66, 1.0, 0.47)), Vector3(x, 0.505, LOOM + 0.78)))
		k.sol_box(x - 0.23, 0.50, LOOM + 0.60, x + 0.23, 0.59, LOOM + 0.96)
	# in front of them the baskets: what one evening gives
	for q: Array in [[-1.20, 0.36, 0], [-0.32, 0.50, 1], [1.12, 0.34, 2]]:
		k.put(P.basket(k, 0.23, 0.27), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.23, 0.32)
		for j in 7:
			var a := TAU * j / 6.0 + float(q[0])
			var g := 0.0 if j == 6 else 0.125
			_ball(k, clampi(int(q[2]) * 2 + (1 if j % 3 == 0 else 0), 0, 8), Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, a), Vector3(float(q[0]) + cos(a) * g, 0.235 + (0.07 if j == 6 else 0.0), float(q[1]) + sin(a) * g)))
	# one end of it, all the way down
	k.tube("c.kee_w0", Kit.bend(PackedVector3Array([Vector3(-0.44, EDGE - 0.07, LOOM + 0.10), Vector3(-0.40, 0.95, LOOM + 0.32), Vector3(-0.36, 0.56, LOOM + 0.98), Vector3(-0.33, 0.62, LOOM + 1.42), Vector3(-0.32, 0.36, 0.44)]), 0.25, 6), 0.0035, 5)
	_dyeing(k)
	_wool_wall(k)
	_shade(_hang_lamp(k, z, Vector3(0.0, 2.30, -3.35), 4.15, "Loom", WARM, 2.6, 12.0, {"shadow": true, "cube": true, "size": 0.045}), 13.5)
	z.omni(k.xf * Vector3(-0.8, 2.9, 1.9), WARM, 0.30, 7.0, {"att": 0.6, "name": "LoomBack", "spec": 0.0, "nogi": true, "stands": "what the two long walls give back"})
	_hang_lamp(k, z, Vector3(1.86, 1.72, 0.30), 5.0, "Mend", LOW, 0.55, 3.8)


static func _loom(k: Kit, z: Variant) -> void:
	for e: float in [-1.0, 1.0]:
		var x := e * 2.36
		k.bx("m.kee_oak", x - 0.085, 0.0, LOOM - 0.11, x + 0.085, 4.12, LOOM + 0.11, 0.014, "b")
		k.bx("m.kee_oak", x - 0.10, 0.0, LOOM - 0.66, x + 0.10, 0.15, LOOM + 0.66, 0.014, "b")
		for s: float in [-1.0, 1.0]:
			_beam(k, "m.kee_oak", Vector3(x, 0.10, LOOM + s * 0.58), Vector3(x, 1.10, LOOM + s * 0.07), 0.08, 0.08, Vector3.RIGHT)
		k.sol_box(x - 0.11, 0.0, LOOM - 0.66, x + 0.11, 0.9, LOOM + 0.66)
		k.sol_box(x - 0.09, 0.0, LOOM - 0.12, x + 0.09, 4.1, LOOM + 0.12)
		for y: float in [0.42, 3.62]:      # (what the two beams are turned with)
			k.tube("m.kee_iron", PackedVector3Array([Vector3(x + e * 0.13, y - 0.24, LOOM - 0.10), Vector3(x + e * 0.13, y + 0.24, LOOM + 0.10)]), 0.012, 6, true)
			_out_x(k, "m.kee_oakd", Vector3(x + e * 0.085, y, LOOM), 0.105, 0.075, e)
	k.bx("m.kee_oak", -2.275, 3.98, LOOM - 0.07, 2.275, 4.12, LOOM + 0.07, 0.012)
	k.tube("m.kee_oak", PackedVector3Array([Vector3(-2.28, 3.62, LOOM), Vector3(2.28, 3.62, LOOM)]), 0.085, 16)
	k.tube("m.kee_oak", PackedVector3Array([Vector3(-2.28, 0.42, LOOM), Vector3(2.28, 0.42, LOOM)]), 0.085, 16)
	k.tube("c.kee_w1", PackedVector3Array([Vector3(-2.02, 0.42, LOOM), Vector3(2.02, 0.42, LOOM)]), 0.155, 18, true)
	k.sol_box(-2.3, 0.0, LOOM - 0.16, 2.3, 4.0, LOOM + 0.16)
	# what there is of the carpet, and the threads it was knotted on: two hundred of them are drawn
	var f := LOOM + 0.105
	k.panel("m.kee_warp", Vector3(-2.0, 0.45, f + 0.03), Vector3(2.0, 0.45, f + 0.03), Vector3(2.0, EDGE + 0.12, f - 0.01), Vector3(-2.0, EDGE + 0.12, f - 0.01), Vector3.BACK)
	k.panel("m.kee_warp", Vector3(2.0, 0.45, f + 0.018), Vector3(-2.0, 0.45, f + 0.018), Vector3(-2.0, EDGE + 0.12, f - 0.022), Vector3(2.0, EDGE + 0.12, f - 0.022), Vector3.FORWARD)
	for j in 201:
		var x := -1.99 + 0.0199 * j
		k.tube("m.kee_yarn", PackedVector3Array([Vector3(x, 1.40, f), Vector3(x, 2.36 + 0.02 * sin(x * 2.0), f - 0.012 + (0.022 if j % 2 == 0 else -0.012)), Vector3(x, 3.62, LOOM + 0.086)]), 0.0021, 3)
	for y: float in [2.36, 2.58]:      # (two rods that keep the odd ones from the even)
		k.tube("m.kee_ash", PackedVector3Array([Vector3(-2.14, y, f - 0.006), Vector3(2.14, y, f - 0.006)]), 0.014, 8, true)
	# loose ends, where it was left last night
	var RN := RandomNumberGenerator.new()
	RN.seed = 16
	for j in 46:
		var x := RN.randf_range(-1.95, 1.95)
		var y := EDGE - 0.05 + 0.05 * sin(x * 2.1) + RN.randf_range(-0.05, 0.03)
		var l := RN.randf_range(0.05, 0.22)
		k.tube(["c.kee_w0", "c.kee_w0", "c.kee_w1", "c.kee_w4", "m.kee_yarn"][RN.randi() % 5], PackedVector3Array([Vector3(x, y, f + 0.02), Vector3(x + RN.randf_range(-0.02, 0.02), y - 0.01, f + 0.05), Vector3(x + RN.randf_range(-0.03, 0.03), y - l, f + 0.042)]), 0.0028, 4)
	# (one casts for six: the lamp behind it throws what is left of the threads over the floor, the walls and whoever comes in)
	for j in 33:
		z.cast_only.append([k.xf * Transform3D(Basis.IDENTITY, Vector3(-1.98 + 0.12375 * j, 2.74, LOOM + 0.09)), Vector3(0.016, 1.76, 0.010)])
	z.cast_only.append([k.xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.16, LOOM + 0.10)), Vector3(4.0, 1.40, 0.02)])


## a drum that stands out sidewise
static func _out_x(k: Kit, key: String, c: Vector3, r: float, d: float, e: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, e * PI * 0.5), c))
	k.lathe_z(key, Vector3.ZERO, r, d, 18)
	k.pop()


## a ball of wool, the i-th of nine: as it was dyed, and as it was before. What is wound round it is a part of its own, and is only drawn for whoever is near enough to see threads:
## there are two hundred and sixty of them, and with their threads on they were two fifths of all there is on this floor
static func _ball(k: Kit, i: int, xf: Transform3D) -> void:
	var key: String = ["c.kee_w0", "c.kee_w1", "c.kee_w2", "c.kee_w3", "c.kee_w4", "c.kee_w5", "c.kee_w6", "c.kee_w7", "c.kee_w8"][i]
	var nm := "kee_ball_%d" % i
	var yn := "kee_yarn_%d" % i
	if not k.has_part(nm):
		k.part(nm, 24.0).ball(key, Vector3.ZERO, 0.066, 12)
		var p := k.part(yn, 4.5)
		k.shadeless(yn)
		for q: Array in [[0.0, 0.0], [1.1, 0.4], [-0.8, 0.9], [0.5, -1.0], [2.2, 0.2]]:
			p.push(Transform3D(Basis(Vector3.RIGHT, q[0]) * Basis(Vector3.BACK, q[1]), Vector3.ZERO))
			for s: float in [-0.016, 0.0, 0.016]:
				var pts := PackedVector3Array()
				var r := sqrt(0.0675 * 0.0675 - s * s)
				for j in 13:
					pts.append(Vector3(cos(TAU * j / 12.0) * r, s + 0.004 * sin(TAU * j / 12.0), sin(TAU * j / 12.0) * r))
				p.tube(key, pts, 0.0042, 3)
			p.pop()
	k.put(nm, xf)
	k.put(yn, xf)


## a skein hung over a cord (part), the i-th of nine: it hangs from the origin, seen along z
static func _skein(k: Kit, i: int) -> String:
	var nm := "kee_skein_%d" % i
	if k.has_part(nm):
		return nm
	var key: String = ["c.kee_w0", "c.kee_w1", "c.kee_w2", "c.kee_w3", "c.kee_w4", "c.kee_w5", "c.kee_w6", "c.kee_w7", "c.kee_w8"][i]
	var p := k.part(nm, 40.0)
	for j in 9:
		var a := TAU * j / 9.0
		var pts := PackedVector3Array()
		for s in 13:
			var t := TAU * s / 12.0
			var w := 0.028 + 0.020 * (0.5 - 0.5 * cos(t)) + 0.010 * cos(a)
			pts.append(Vector3(sin(t) * w, -0.33 + 0.335 * cos(t) - 0.012 * cos(a) * (1.0 - cos(t)), sin(a) * 0.020 * (1.0 + 0.6 * (0.5 - 0.5 * cos(t)))))
		p.tube(key, pts, 0.0085, 5)
	return nm


## on the sunset side it is wet: three tubs, a cord across, and on the cord the wool of one month, from red to what it was
static func _dyeing(k: Kit) -> void:
	for q: Array in [[-3.55, -0.10, "m.kee_dye0"], [-3.75, 1.02, "m.kee_dye1"], [-3.25, 2.08, "m.kee_dye2"]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0], 0, q[1])))
		k.lathe("m.kee_oak", PackedVector2Array([V(0.37, 0.0), V(0.43, 0.56), V(0.43, 0.56), V(0.395, 0.56), V(0.395, 0.56), V(0.385, 0.40)]), 30)
		for y: float in [0.10, 0.44]:
			k.lathe("m.kee_iron", PackedVector2Array([V(0.374 + 0.107 * y, y - 0.018), V(0.379 + 0.107 * y, y), V(0.376 + 0.107 * y, y + 0.018)]), 30)
		k.lathe(q[2], PackedVector2Array([V(0.392, 0.47), V(0.0, 0.47)]), 30)
		k.tube("m.kee_ash", PackedVector3Array([Vector3(-0.30, 0.42, 0.10), Vector3(0.46, 0.62, 0.02)]), 0.015, 7, true)
		k.pop()
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.43, 0.6)
	var a := S.pol(RM - 0.03, 291.0, 2.62)
	var b := S.pol(RM - 0.03, 217.0, 2.62)
	var pts := PackedVector3Array()
	for j in 17:
		var t := j / 16.0
		pts.append(a.lerp(b, t) - Vector3(0, 0.30 * (4.0 * t * (1.0 - t)), 0))
	k.tube("c.kee_rope", pts, 0.0055, 5)
	var d := (b - a).normalized()
	for j in 15:
		var t := 0.10 + 0.056 * j
		var p := a.lerp(b, t) - Vector3(0, 0.30 * (4.0 * t * (1.0 - t)), 0)
		k.put(_skein(k, clampi(roundi((14 - j) * 8.0 / 14.0), 0, 8)), Transform3D(Basis(Vector3.UP, atan2(d.x, d.z) + 0.12 * sin(j * 2.1)), p))
	for q: Array in [[-3.0, 0.45, 0.62], [-3.1, 1.60, 0.70], [-2.7, 2.70, 0.40]]:
		var poly := PackedVector2Array()
		for i in 22:
			var g := TAU * i / 22.0
			var r := float(q[2]) * (1.0 + 0.20 * sin(g * 2.0 + float(q[1])) + 0.09 * sin(g * 5.0))
			poly.append(V(float(q[0]) + cos(g) * r * 0.8, float(q[1]) + sin(g) * r))
		_wet(k, poly, V(float(q[0]), float(q[1])), 0.0024)
	k.band("m.kee_iron", _ring(0.11, 22, V(-2.35, 1.50)), _ring(0.095, 22, V(-2.35, 1.50)), 0.006)
	k.flat("m.black", _ring(0.095, 22, V(-2.35, 1.50)), 0.0045)
	for j in 5:
		var x := -2.35 - 0.064 + 0.032 * j
		k.bx("m.kee_iron", x - 0.004, 0.0, 1.50 - 0.085, x + 0.004, 0.0065, 1.50 + 0.085, 0.0, "b")


## on the sunrise side it is dry: what has been undone so far, on the wall, in the order in which it was undone; a cord with sixteen knots
static func _wool_wall(k: Kit) -> void:
	for i in 9:
		var a := 58.0 + 8.2 * i
		k.push(at_wall(a, RM))
		for s: float in [-0.362, 0.340]:
			k.bx("m.kee_oak", s, 0.20, 0.0, s + 0.022, 2.44, 0.20, 0.0, "nb")
		for j in 9:
			k.bx("m.kee_oak", -0.34, 0.20 + 0.28 * j, 0.0, 0.34, 0.222 + 0.28 * j, 0.20, 0.0, "nwe")
		for j in 8:
			var n := 4 if (i * 5 + j * 3) % 7 != 0 else 2
			if i > 6 and j > 4:
				n = 0      # (there is room for as much again)
			for q in n:
				_ball(k, i, Transform3D(Basis(Vector3.UP, q * 1.7 + j) * Basis(Vector3.RIGHT, j * 0.9 + i), Vector3(-0.255 + 0.168 * q, 0.222 + 0.28 * j + 0.068, 0.10)))
		k.pop()
	Cat.block(k, RM - 0.22, RM, 54.0, 128.0, 0.0, 2.44, 9.3)
	k.push(at_wall(141.0, RM, 1.95))
	k.lathe_z("m.kee_iron", Vector3.ZERO, 0.010, 0.05, 8)
	k.tube("c.kee_rope", PackedVector3Array([Vector3(0, 0, 0.03), Vector3(0.004, -0.6, 0.022), Vector3(-0.002, -1.12, 0.020)]), 0.006, 6, true)
	for j in 16:
		k.ball("c.kee_rope", Vector3(0.002, -0.08 - 0.052 * j, 0.024), 0.0125, 7, 0.8)
	k.pop()


# ------------------------------------------------------------------ 4. THE OATH ROOM: one line, nine times round
const OATH_R := 4.95                   # where it begins, a pace inside the door
const OATH_P := 0.51                   # ... and how much nearer it comes each time
const OATH := [
	["The first time round", "*I was asked, and I said yes.*"],
	["The second", "*I will turn it when it is my turn. I will not turn it faster.*"],
	["The third", "*What I hear down here I have heard. What I am asked up there, I will say that it is being looked after.*"],
	["The fourth", "*I will not say the name of the seventh. I will not look at the sixth for longer than a breath.*"],
	["The fifth", "*When I am afraid I will say so, and somebody will stand next to me, and that will not be written down.*"],
	["The sixth", "*I know that it does not hate me. I know that it would be here in an instant.*"],
	["The seventh", "*I will be missed at table. I will come up into mornings that I have not earned, and somebody will have kept the soup warm.*"],
	["The eighth", "*There have been two thousand and eleven, and there is a watch on the wall for each.*"],
	["The ninth", "*I am not the lock. I am not the wall. I am whoever is here now.*"],
]

static func _oath(k: Kit, z: Variant) -> void:
	_way(k, z, 4, "m.kee_oakd")
	_shell(k, 4, "m.kee_dry", 3.02)
	_disc(k, "f.kee_oath", RM + 0.03, 0.0, 14, 96)
	k.sol_cyl(Vector3(0, -0.5, 0), RM + 0.4, 0.5)
	# nine rings of dark stone, each let in half a metre over the last: as often as the line goes round
	for i in 9:
		var r0 := RM + 0.02 - 0.5 * i
		var r1 := RM + 0.02 - 0.5 * (i + 1)
		var y := 2.98 + 0.375 * i
		_hoop(k, "m.kee_dry", r1, r0, y, y + 0.375, 0.0, 360.0, "ot")
	_hoop(k, "m.kee_smoke", 0.80, 0.83, 6.35, 7.40, 0.0, 360.0, "ot")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 7.32, 0)))
	_dial(k, Vector3.ZERO, 0.81, 40, "m.kee_stars")
	k.pop()
	_hoop(k, "m.brass", 0.770, 0.815, 7.27, 7.33, 0.0, 360.0, "ot")
	var l: SpotLight3D = z.spot(k.xf * Vector3(0, 7.24, 0), k.xf * Vector3(0, 0, 0.002), WARM, 60.0, 9.0, 12.4, {"att": 0.35, "edge": 0.25, "spec": 0.5, "name": "Oath", "shadow": true, "size": 0.0, "soft": 0.0})
	_shade(l, 14.0)
	l.light_projector = holes()
	z.omni(k.xf * Vector3(0, 5.2, 0), WARM, 1.15, 9.5, {"att": 0.9, "name": "OathAll", "spec": 0.9, "nogi": true})
	var fr := room(4)
	var host: Node = z.host
	var mat := z.mats.call("mat", "f.kee_oath") as ShaderMaterial
	var st := {"th": 0.0, "said": -1, "up": false}
	z.tick(func(_dt: float) -> void:
		var p: Vector3 = fr.affine_inverse() * ((z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3))
		var r := V(p.x, p.z).length()
		if r > 7.4 or absf(p.y) > 1.6:
			if float(st["th"]) > 0.0 and r > 11.0:      # (whoever goes away begins again)
				st["th"] = 0.0
				st["said"] = -1
				st["up"] = false
				mat.set_shader_parameter("walked", 0.0)
			return
		if r > RM:
			return
		var a := fposmod(atan2(p.x, -p.z) - PI, TAU)
		var turn := (OATH_R - r) / OATH_P - a / TAU
		var n := clampf(roundf(turn), 0.0, 9.0)
		var th := TAU * n + a
		var was: float = st["th"]
		if r < 0.52 and was > TAU * 8.0:
			th = TAU * 9.0
		elif absf(turn - n) > 0.40 or th > TAU * 9.0:
			return
		if th > was and (th - was < 1.1 or r < 0.52):
			st["th"] = th
			mat.set_shader_parameter("walked", th)
			var line := clampi(int((th - 0.35) / TAU), 0, 8)
			if th > 0.35 and line > int(st["said"]):
				st["said"] = line
				host.call("toast", OATH[line][0], OATH[line][1], 9.0)
			if th >= TAU * 9.0 - 0.2 and not bool(st["up"]):
				st["up"] = true
				host.call("sound", "bowl", (z.transform as Transform3D) * (fr * Vector3(0, 7.0, 0)), 0.5)
				host.call("toast", "", "*Now look up.*", 9.0))


## a level disc whose UV is metres from its middle, +y toward +z
static func _disc(k: Kit, key: String, R: float, y: float, nr: int, na: int) -> void:
	for i in nr:
		var r0 := maxf(R * i / nr, 0.001)
		var r1 := R * (i + 1) / nr
		for j in na:
			var p: Array = []
			var u: Array = []
			for q: Array in [[r0, j], [r0, j + 1], [r1, j + 1], [r1, j]]:
				var v := V(sin(TAU * float(q[1]) / na), -cos(TAU * float(q[1]) / na)) * float(q[0])
				p.append(Vector3(v.x, y, v.y))
				u.append(v)
			M.q4(k, key, p, [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], u)


# ------------------------------------------------------------------ 5. THE SEALED LIBRARY: somebody sits with them
const PANE := -0.90

static func saddle(q: Vector2) -> float:
	return 3.95 + 0.043 * q.x * q.x - 0.038 * q.y * q.y


static func _sealed(k: Kit, z: Variant) -> void:
	_way(k, z, 5, "m.kee_sheet")
	_shell(k, 5, "m.kee_lime", 5.30, {"floor": "f.kee_seal"})
	# a roof of boards that goes up to both sides, and comes down to the door and to the books
	_over(k, "m.kee_oak", RM + 0.04, saddle, func(q: Vector2) -> Vector2: return V(q.y, q.x), 12, 72)
	for i in 7:
		var x := -3.9 + 1.3 * i
		var half := sqrt(RM * RM - x * x) - 0.01
		var was := Vector3.INF
		for j in 13:
			var zz := lerpf(-half, half, j / 12.0)
			var p := Vector3(x, saddle(V(x, zz)) - 0.05, zz)
			if j > 0:
				_beam(k, "m.kee_oakd", was, p, 0.10, 0.16)
			was = p
	# the glass: nine lights and a rail, in lead, from wall to wall
	var X := sqrt(RM * RM - PANE * PANE)
	var w := 2.0 * X / 9.0
	for i in 10:
		var x := -X + w * i
		k.bx("m.kee_lead", x - 0.032, 0.0, PANE - 0.05, x + 0.032, saddle(V(x, PANE)) + 0.02, PANE + 0.05, 0.008, "tb")
	k.bx("m.kee_lead", -X, 2.52, PANE - 0.045, X, 2.585, PANE + 0.045, 0.008)
	for i in 9:
		var x0 := -X + w * i + 0.032
		var x1 := x0 + w - 0.064
		if i != 4:
			k.bx("m.kee_rib", x0 - 0.032, 0.0, PANE - 0.09, x1 + 0.032, 0.34, PANE + 0.09, 0.012, "b")
		for q: Array in [[0.34 if i != 4 else 0.10, 2.52, 2.52], [2.585, saddle(V(x0, PANE)), saddle(V(x1, PANE))]]:
			var ps := [Vector3(x0, q[0], PANE), Vector3(x1, q[0], PANE), Vector3(x1, q[2], PANE), Vector3(x0, q[1], PANE)]
			M.q4(k, "m.kee_pane", ps, [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(x0, -float(q[0])), V(x1, -float(q[0])), V(x1, -float(q[2])), V(x0, -float(q[1]))])
	k.sol_box(-X, 0.0, PANE - 0.09, X, 4.6, PANE + 0.09)
	_seals(k, w)
	# behind it: six shelves, on them the edges of books that stand with their backs to the wall; one has come down, and nobody has gone in to pick it up
	for j in 7:
		_hoop(k, "m.kee_oakd", RM - 0.40, RM - 0.02, 0.24 + 0.42 * j, 0.27 + 0.42 * j, -75.0, 75.0, "o")
	for i in 13:
		k.push(at_wall(-75.0 + 12.5 * i, RM))
		k.bx("m.kee_oakd", -0.016, 0.0, 0.0, 0.016, 2.79, 0.405, 0.0, "nb")
		k.pop()
	var acc := 0.0
	for i in 48:
		var a0 := -75.0 + 3.125 * i
		var a1 := a0 + 3.125
		var r := RM - 0.10
		var l := r * deg_to_rad(3.125)
		M.q4(k, "m.kee_backs", [S.pol(r, a0, 0.24), S.pol(r, a1, 0.24), S.pol(r, a1, 2.76), S.pol(r, a0, 2.76)], [S.pol(-1.0, a0), S.pol(-1.0, a1), S.pol(-1.0, a1), S.pol(-1.0, a0)], [V(acc, 2.52), V(acc + l, 2.52), V(acc + l, 0.0), V(acc, 0.0)])
		acc += l
	k.push(Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, 0.05), Vector3(1.25, 0.0, -3.9)))
	k.bx("m.kee_calf", -0.12, 0.0, -0.17, 0.12, 0.012, 0.17, 0.0)
	k.bx("m.kee_vell", -0.112, 0.012, -0.16, 0.108, 0.056, 0.16, 0.0)
	k.bx("m.kee_calf", -0.12, 0.056, -0.17, 0.12, 0.068, 0.17, 0.0)
	k.pop()
	# and before it, for whoever sits with them: a rug, a chair, a lamp, a table for one cup
	P.rug(k, Vector3(0.55, 0.004, 1.25), 2.3, 1.7, 0.0, "m.rug")
	k.put(P.chair(k, "m.kee_oak", "c.kee_rust"), Transform3D(Basis(Vector3.UP, PI - 0.16), Vector3(0.75, 0.012, 1.35)))
	k.sol_cyl(Vector3(0.75, 0, 1.35), 0.22, 0.90)
	var lk: Kit = z.get_meta("lampkit")
	lk.push(k.xf)
	lk.put(P.stand_lamp(lk, 1.30, 0.16, "p.oil"), lk.at(Vector3(1.55, 0.0, 1.55)))
	lk.pop()
	k.sol_cyl(Vector3(1.55, 0, 1.55), 0.20, 1.3)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.05, 0, 1.30)))
	k.lathe("m.kee_oakd", PackedVector2Array([V(0.17, 0.0), V(0.16, 0.02), V(0.03, 0.05), V(0.022, 0.50), V(0.05, 0.545), V(0.21, 0.550), V(0.21, 0.575), V(0.21, 0.575), V(0.0, 0.575)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.21, 0.58)
	k.lathe_at("m.kee_shell", V(0.05, 0.03), PackedVector2Array([V(0.022, 0.575), V(0.040, 0.60), V(0.046, 0.645), V(0.043, 0.645)]), 18)
	k.lathe_at("m.kee_tea", V(0.05, 0.03), PackedVector2Array([V(0.0425, 0.632), V(0.0, 0.632)]), 16)
	k.pop()
	# (a blanket over the chair's back)
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		for j in 9:
			var x := -0.24 + 0.06 * j
			var s := -0.42 + 0.84 * t
			row.append(Vector3(x + 0.01 * sin(i * 1.3), 0.955 - absf(s) * 0.98 + 0.006 * sin(j * 1.7 + i), signf(s) * minf(absf(s), 0.05) * 0.62 + 0.008 * sin(j * 1.2)))
		rows.append(row)
	k.push(Transform3D(Basis(Vector3.UP, PI - 0.16), Vector3(0.75, 0.012, 1.35)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.215)))
	k.sheet("c.kee_felt", rows, false, 1.0, true)
	k.pop()
	_shade(z.omni(k.xf * Vector3(1.55, 0.98, 1.55), WARM, 1.25, 11.0, {"att": 1.0, "name": "SitsWith", "shadow": true, "cube": true, "size": 0.09}), 26.0)      # (it would reach out into the ring, as far as the copybook on the bench)
	z.omni(k.xf * Vector3(-0.6, 2.0, -2.6), LOW, 0.10, 4.5, {"att": 0.8, "name": "Behind", "spec": 0.2})


## eight seals: four cords on either side of the door's leaf, from it to the frame, and a lump of wax on each
static func _seals(k: Kit, w: float) -> void:
	var hw := w * 0.5 - 0.036
	for e: float in [-1.0, 1.0]:
		k.bx("m.kee_lead", minf(e * (hw - 0.075), e * hw), 0.02, PANE - 0.03, maxf(e * (hw - 0.075), e * hw), 2.50, PANE + 0.035, 0.006, "b")
	for q: Array in [[0.02, 0.11], [1.06, 1.12], [2.42, 2.50]]:
		k.bx("m.kee_lead", -hw + 0.07, q[0], PANE - 0.03, hw - 0.07, q[1], PANE + 0.035, 0.006)
	_out(k, "m.brass", Vector3(hw - 0.038, 1.09, PANE + 0.035), PackedVector2Array([V(0.030, 0.0), V(0.030, 0.006), V(0.012, 0.010), V(0.010, 0.040), V(0.018, 0.050), V(0.0, 0.056)]), 16)
	for e: float in [-1.0, 1.0]:
		for j in 4:
			var y := 0.42 + 0.56 * j
			var x := e * (hw + 0.004)
			k.tube("c.kee_rope", Kit.bend(PackedVector3Array([Vector3(x - e * 0.075, y + 0.060, PANE + 0.040), Vector3(x, y, PANE + 0.060), Vector3(x + e * 0.050, y + 0.052, PANE + 0.056)]), 0.03, 3), 0.0055, 6)
			k.tube("c.kee_rope", PackedVector3Array([Vector3(x, y, PANE + 0.058), Vector3(x + 0.012, y - 0.11, PANE + 0.060), Vector3(x - 0.004, y - 0.21 - 0.03 * (j % 2), PANE + 0.058)]), 0.0050, 5)
			_out(k, "m.kee_wax", Vector3(x, y, PANE + 0.052), PackedVector2Array([V(0.050, 0.0), V(0.056, 0.010), V(0.048, 0.019), V(0.036, 0.016), V(0.033, 0.0115), V(0.0, 0.0115)]), 16)
			for i in 8:      # (the Warden's: a ring with eight seats)
				_out(k, "m.kee_wax", Vector3(x + 0.021 * sin(TAU * i / 8.0), y + 0.021 * cos(TAU * i / 8.0), PANE + 0.0635), PackedVector2Array([V(0.0058, 0.0), V(0.0045, 0.0030), V(0.0, 0.0038)]), 6)


# ------------------------------------------------------------------ 6. THE CISTERN: eleven lamps, and what is in the water
const WATER := -0.30
const BAY := 1.80                      # half of one
const SPRING := 2.86
const LAMPR := 3.85
const LAMPY := 2.16
const MISSING := 11

static func lamp_at(j: int) -> Vector3:
	return S.pol(LAMPR, 15.0 + 30.0 * j, LAMPY)


static func _cistern(k: Kit, z: Variant) -> void:
	_way(k, z, 6)
	_shell(k, 6, "m.kee_wet", 5.45, {"y0": WATER - 0.05})
	_undercroft(k)
	# ... and once more, upside down, under the water
	k.push(Transform3D(Basis(Vector3.BACK, PI), Vector3(0, 2.0 * WATER, 0)))
	_undercroft(k)
	M.wall(k, "m.kee_wet", M.Bow.new(V(0, 0), RM, 0.0, 360.0, true, 2.4), 0.2, WATER, 5.45, [], {"solid": false})
	k.pop()
	_disc(k, "m.kee_water", RM + 0.01, WATER, 6, 64)
	# a landing of flags by the door, two steps that go on down, and stones across to a ledge where somebody measures
	var land := PackedVector2Array()
	var zz := 3.36
	var half := rad_to_deg(acos(zz / (RM + 0.02)))
	for i in 17:
		var p := S.pol(RM + 0.02, 180.0 - half + 2.0 * half * i / 16.0)
		land.append(V(p.x, p.z))
	k.flat("f.kee_wet", land, 0.0)
	k.sol_floor(land, 0.0, 1.2)
	var hx := sqrt(pow(RM + 0.02, 2.0) - zz * zz)
	k.quad("m.kee_rib", Vector3(-hx, WATER - 0.02, zz), Vector3(hx, WATER - 0.02, zz), Vector3(hx, 0.0, zz), Vector3(-hx, 0.0, zz), Vector3.FORWARD)
	k.sol_box(-hx - 0.3, -1.2, zz - 0.42, hx + 0.3, -0.26, zz + 0.1)
	k.sol_box(-hx - 0.7, -1.2, zz - 0.84, hx + 0.7, -0.51, zz)
	k.bx("m.kee_rib", -2.75, WATER - 0.05, zz - 0.40, -1.25, -0.255, zz, 0.010, "b")
	k.sol_cyl(Vector3(0, -1.25, 0), RM + 0.4, 0.5)
	for q: Array in [[2.74, 0.27], [2.02, 0.26], [1.30, 0.27], [0.0, 0.86], [-1.32, 0.26], [-2.03, 0.27], [-2.75, 0.25], [-3.46, 0.27]]:
		var c := V(0.05 * sin(float(q[0]) * 5.0) if float(q[1]) < 0.5 else 0.0, q[0])
		var r: float = q[1]
		k.lathe_at("m.kee_rib", c, PackedVector2Array([V(r - 0.02, WATER - 0.05), V(r, WATER + 0.02), V(r, -0.05), V(r - 0.012, -0.014), V(r - 0.045, 0.0), V(0.0, 0.004)]), 26 if r < 0.5 else 44)
		k.sol_cyl(Vector3(c.x, -0.8, c.y), r, 0.8)
		k.sol_cyl(Vector3(c.x, -0.8, c.y), r + 0.34, 0.54)
		k.sol_cyl(Vector3(c.x, -0.8, c.y), r + 0.68, 0.29)
	k.flat("m.kee_rib", S.sector(RM - 0.78, RM + 0.02, -24.0, 24.0, 8), 0.0)
	_hoop(k, "m.kee_rib", RM - 0.78, RM, WATER - 0.05, 0.0, -24.0, 24.0, "obt")
	for a: float in [-24.0, 24.0]:
		k.push(S.turn(a))
		k.bx("m.kee_rib", -0.006, WATER - 0.05, -RM, 0.006, 0.0, -RM + 0.78, 0.0, "tb")
		k.pop()
	Cat.block(k, RM - 0.78, RM, -24.0, 24.0, -1.0, 0.0, 12.0)
	Cat.block(k, RM - 1.12, RM, -30.0, 30.0, -1.0, -0.26, 12.0)
	Cat.block(k, RM - 1.46, RM, -34.0, 34.0, -1.0, -0.51, 12.0)
	# (a staff with marks on it, white and black, standing in the water by the ledge, and a slate)
	k.push(Transform3D(Basis.IDENTITY, S.pol(RM - 0.92, 14.0)))
	for j in 9:
		k.lathe("m.kee_white" if j % 2 == 0 else "m.black", PackedVector2Array([V(0.026, WATER - 0.1 + 0.16 * j), V(0.026, WATER + 0.06 + 0.16 * j)]), 12)
	k.lathe("m.kee_white", PackedVector2Array([V(0.026, WATER - 0.1 + 1.44), V(0.0, WATER - 0.08 + 1.44)]), 12)
	k.pop()
	k.push(at_wall(-10.0, RM, 1.20))
	k.bx("m.kee_black", -0.17, 0.0, 0.004, 0.17, 0.46, 0.022, 0.004)
	for j in 11:
		var x := -0.12 + 0.024 * j
		k.bx("m.kee_white", x - 0.0022, 0.30 + 0.004 * sin(j * 2.0), 0.0222, x + 0.0022, 0.40 + 0.006 * sin(j * 3.1), 0.0228, 0.0, "nb")
	k.pop()
	# a pail on a cord, a ladle, a cloth nobody has wrung out
	k.push(at_wall(152.0, RM - 0.34))
	k.lathe("m.kee_oak", PackedVector2Array([V(0.13, 0.0), V(0.155, 0.27), V(0.155, 0.27), V(0.140, 0.27), V(0.140, 0.27), V(0.132, 0.12)]), 22)
	k.lathe("m.kee_dark", PackedVector2Array([V(0.138, 0.19), V(0.0, 0.19)]), 20)
	k.tube("m.kee_iron", Kit.bend(PackedVector3Array([Vector3(-0.153, 0.25, 0), Vector3(-0.13, 0.42, 0.06), Vector3(0.13, 0.42, 0.06), Vector3(0.153, 0.25, 0)]), 0.06, 4), 0.006, 6)
	k.sol_cyl(Vector3.ZERO, 0.16, 0.30)
	k.pop()
	_prints(k, [Vector3(-1.95, 0, zz + 0.12), Vector3(-1.45, 0, 4.0), Vector3(-0.35, 0, 4.85), Vector3(0.0, 0, 6.0), Vector3(0.05, 0, 7.4)], 0.0)
	for q: Array in [[-1.95, 3.62, 0.34], [-1.25, 4.15, 0.22]]:
		_wet(k, _ring(float(q[2]) * 1.15, 22, V(q[0], q[1])), V(q[0], q[1]), 0.002)
	# eleven lamps over it
	for j in 12:
		var p := lamp_at(j)
		if j != MISSING:
			k.put(_lamp(k), Transform3D(Basis(Vector3.UP, j * 1.3), p + Vector3(0, 0.40, 0)))
			k.tube("m.kee_iron", PackedVector3Array([p + Vector3(0, 0.38, 0), Vector3(p.x, _under(V(p.x, p.z)) + 0.02, p.z)]), 0.0045, 5)
		k.push(Transform3D(Basis(Vector3.UP, j * 1.3) * Basis(Vector3.BACK, PI), Vector3(p.x, 2.0 * WATER - p.y - 0.40, p.z)))
		_lamp_in(k)
		k.pop()
	for j in 4:
		_shade(z.omni(k.xf * S.pol(3.35, 45.0 + 90.0 * j, LAMPY + 0.02), LOW, 0.72, 7.0, {"att": 1.0, "name": "Water%d" % j, "size": 0.03, "shadow": j == 1, "cube": true}), 12.0)
	for j in 2:
		z.omni(k.xf * Vector3(-1.9 + 3.8 * j, 2.0 * WATER - LAMPY, -1.2), LOW, 0.62, 7.5, {"att": 0.8, "name": "InTheWater%d" % j, "spec": 0.0, "nogi": true, "stands": "the lamps in the water"})
	_wading(z)


## how high the brick is over a point of the room
static func _under(q: Vector2) -> float:
	var u := q - V(roundf(q.x / (2.0 * BAY)), roundf(q.y / (2.0 * BAY))) * 2.0 * BAY
	var t := minf(absf(u.x), absf(u.y)) / BAY
	return SPRING + 2.35 * (1.0 - t * t)


## four pillars of brick, and nine bays of thin brick on them, each of two parabolas that cross
static func _undercroft(k: Kit) -> void:
	var h := 2.35
	for cx: float in [-1.0, 0.0, 1.0]:
		for cz: float in [-1.0, 0.0, 1.0]:
			var c := V(cx, cz) * 2.0 * BAY
			var n := 7
			for s in 4:      # (north, east, south, west: each a quarter of the bay, and in it the height changes along the edge only)
				var d: Vector2 = [V(0, -1), V(1, 0), V(0, 1), V(-1, 0)][s]
				var e := V(-d.y, d.x)
				for i in n:
					for j in 2 * n:
						var g0 := float(i) / n
						var g1 := float(i + 1) / n
						var t0 := (float(j) / n - 1.0)
						var t1 := (float(j + 1) / n - 1.0)
						var ps: Array = []
						var ns: Array = []
						var us: Array = []
						var least := 99.0
						for q: Array in [[g0, t0], [g0, t1], [g1, t1], [g1, t0]]:
							var a: float = float(q[0]) * float(q[1]) * BAY
							var o: float = float(q[0]) * BAY
							var v := c + d * o + e * a
							least = minf(least, v.length())
							var y := SPRING + h * (1.0 - pow(a / BAY, 2.0))
							var sl := 2.0 * h * a / (BAY * BAY)
							ps.append(Vector3(v.x, y, v.y))
							ns.append(Vector3(-e.x * sl, -1.0, -e.y * sl).normalized())
							us.append(V(o + 0.13 * s, a * (1.0 + 0.55 * absf(a) / BAY)))
						if least < RM + 0.06:
							M.q4(k, "m.kee_web2", ps, ns, us)
	# an arch of stone between every two bays, where it is heaviest
	for e: float in [-1.0, 1.0]:
		for i in 3:
			var o := (i - 1) * 2.0 * BAY
			var w := 2.0 * BAY - 0.46
			for q: Array in [[Vector3(o, SPRING, e * BAY), Vector3.RIGHT], [Vector3(e * BAY, SPRING, o), Vector3.BACK]]:
				if i == 1:
					M.rib(k, "m.kee_wet", q[0], q[1], w, h - 0.17, 0.42, 0.19, {"n": 16, "solid": false})
				else:
					_half_rib(k, q[0], q[1] * signf(o), w, h - 0.17)
	for x: float in [-BAY, BAY]:
		for zz: float in [-BAY, BAY]:
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, zz)))
			k.bx("m.kee_wet", -0.23, WATER - 0.02, -0.23, 0.23, SPRING - 0.14, 0.23, 0.05, "tb")
			k.taper("m.kee_rib", PackedVector2Array([V(-0.23, -0.23), V(0.23, -0.23), V(0.23, 0.23), V(-0.23, 0.23)]), SPRING - 0.16, PackedVector2Array([V(-0.31, -0.31), V(0.31, -0.31), V(0.31, 0.31), V(-0.31, 0.31)]), SPRING - 0.04)
			k.prism("m.kee_rib", PackedVector2Array([V(-0.31, -0.31), V(0.31, -0.31), V(0.31, 0.31), V(-0.31, 0.31)]), SPRING - 0.04, SPRING + 0.03)
			if k.xf.basis.y.y > 0.0:
				k.sol_box(-0.24, -1.0, -0.24, 0.24, SPRING, 0.24)
			k.pop()


## ... and from the outer pillars to the round wall, which comes before the arch is done
static func _half_rib(k: Kit, p: Vector3, out: Vector3, w: float, h: float) -> void:
	var hw := w * 0.5
	var side := Vector3(out.z, 0, -out.x)
	var was: Array = []
	for j in 13:
		var q := -1.0 + 2.0 * j / 12.0
		var a := p + out * (q * hw) + Vector3(0, h * (1.0 - q * q), 0)
		var dir := V(2.0 * h * q / hw, 1.0).normalized()
		var n := out * dir.x + Vector3(0, dir.y, 0)
		if j > 0 and V((was[0] as Vector3).x, (was[0] as Vector3).z).length() < RM + 0.1:
			var A: Vector3 = was[0]
			var nA: Vector3 = was[1]
			for s: float in [-0.21, 0.21]:
				var sn := side * signf(s)
				M.q4(k, "m.kee_wet", [A + side * s, a + side * s, a + n * 0.19 + side * s, A + nA * 0.19 + side * s], [sn, sn, sn, sn], [V(j * 0.3, 0), V(j * 0.3 + 0.3, 0), V(j * 0.3 + 0.3, 0.19), V(j * 0.3, 0.19)])
			M.q4(k, "m.kee_wet", [A - side * 0.21, a - side * 0.21, a + side * 0.21, A + side * 0.21], [-nA, -n, -n, -nA], [V(j * 0.3, 0), V(j * 0.3 + 0.3, 0), V(j * 0.3 + 0.3, 0.42), V(j * 0.3, 0.42)])
		was = [a, n]


## a lamp as the water has it: the same, with a flame one can see through water
static func _lamp_in(p: Kit) -> void:
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		p.tube("m.brass", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(cos(a) * 0.068, -0.40, sin(a) * 0.068)]), 0.0022, 4)
	p.tube("m.kee_iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 2.3, 0)]), 0.0045, 4)
	p.lathe("m.brass", PackedVector2Array([V(0.058, -0.418), V(0.072, -0.416), V(0.072, -0.396), V(0.062, -0.392)]), 18)
	p.lathe("g.oil", PackedVector2Array([V(0.0, -0.500), V(0.022, -0.496), V(0.046, -0.470), V(0.056, -0.436), V(0.058, -0.414), V(0.0, -0.412)]), 16)
	p.lathe("g.wax", PackedVector2Array([V(0.0, -0.412), V(0.012, -0.396), V(0.013, -0.380), V(0.006, -0.355), V(0.0, -0.338)]), 10)


## whoever goes into it gets wet to the knee, and the water says where they are
static func _wading(z: Variant) -> void:
	var fr := room(6)
	var host: Node = z.host
	var mat := z.mats.call("mat", "m.kee_water") as ShaderMaterial
	var drops := PackedVector4Array()
	drops.resize(8)
	var st := {"now": 0.0, "i": 0, "at": Vector3.INF, "next": 5.0}
	var fall := func(p: Vector2, how: float) -> void:
		drops[int(st["i"])] = Vector4(p.x, p.y, float(st["now"]), how)
		st["i"] = (int(st["i"]) + 1) % 8
		mat.set_shader_parameter("drops", drops)
	z.set_meta("fall", fall)
	z.tick(func(dt: float) -> void:
		var w: Vector3 = host.call("eye_feet")
		var p: Vector3 = fr.affine_inverse() * ((z.transform as Transform3D).affine_inverse() * w)
		if p.length() > 14.0:
			return
		st["now"] = float(st["now"]) + dt
		mat.set_shader_parameter("now", st["now"])
		if p.y < WATER and p.y > -2.0 and V(p.x, p.z).length() < RM:
			if st["at"] == Vector3.INF or (st["at"] as Vector3).distance_to(p) > 0.55:
				st["at"] = p
				fall.call(V(w.x, w.z), 0.9)
				host.call("sound", "splash", w, 0.25)
		st["next"] = float(st["next"]) - dt
		if float(st["next"]) < 0.0:      # (and now and then one drop, from the brick)
			var a := float(st["now"]) * 2.399
			var q: Vector3 = (z.transform as Transform3D) * (fr * S.pol(1.2 + 2.6 * absf(sin(a * 1.7)), rad_to_deg(a), WATER))
			fall.call(V(q.x, q.z), 0.7)
			host.call("sound", "drop", q, 0.35)
			st["next"] = 4.0 + 3.5 * absf(sin(a)))


# ------------------------------------------------------------------ 7. THE QUIET CELLS: four doors that lock from the inside
const FAN := 4.40                      # how far the four doors are from the one
const CELLS := [-39.0, -13.0, 13.0, 39.0]
const SHUT := 2

## a point by how far it is from the way in, and in which direction (degrees from straight on, + sunwise)
static func fan(d: float, a: float, y := 0.0) -> Vector3:
	return Vector3(sin(deg_to_rad(a)) * d, y, RM - cos(deg_to_rad(a)) * d)


static func _quiet(k: Kit, z: Variant) -> void:
	_way(k, z, 7, "m.kee_oak")
	var d: Array = DOORS[7]
	var end := 131.5
	M.wall(k, "m.kee_lime", M.Bow.new(V(0, 0), RM, end - 1.5, 361.5 - end, true, 2.4), 0.34, 0.0, 4.0, [{"az": 180.0, "w": d[0], "h": d[1], "rise": d[2], "n": 14, "deep": 0.30, "rev": d[3], "trim": [d[3], 0.15, 0.05]}], {"sillkey": "f.kee_round"})
	var flo := PackedVector2Array()      # (the two outer cells reach farther out than the room's own circle)
	for j in 72:
		var c := S.pol(RM + (0.02 if absf(5.0 * j - 180.0) < 42.0 else 0.95), 5.0 * j)
		flo.append(V(c.x, c.z))
	k.flat("f.kee_quiet", flo, 0.0)
	k.sol_cyl(Vector3(0, -0.5, 0), RM + 1.0, 0.5)
	# the wall with the four doors is part of a circle round whoever stands in the way in: all four are as far
	var run := M.Bow.new(V(0, RM), FAN, -67.0, 67.0, true, 2.4)
	var ops: Array = []
	for i in 4:
		ops.append({"az": CELLS[i], "w": 1.1, "h": 2.7, "rise": 1.1, "n": 14, "deep": 0.22, "rev": "m.kee_oak", "trim": ["m.kee_oak", 0.11, 0.035]})
	M.wall(k, "m.kee_lime", run, 0.22, 0.0, 4.05, ops, {"back": true, "backkey": "m.kee_felt", "sillkey": "f.kee_quiet"})
	# its roof falls toward them
	for i in 8:
		for j in 30:
			var p: Array = []
			var n: Array = []
			var u: Array = []
			for q: Array in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
				var g := maxf((FAN + 0.10) * float(q[0]) / 8.0, 0.002)
				var a := -90.0 + 6.0 * float(q[1])
				var c := fan(g, a, 3.92 - 0.047 * g * g)
				p.append(c)
				n.append(Vector3(-sin(deg_to_rad(a)) * 0.094 * g, -1.0, cos(deg_to_rad(a)) * 0.094 * g).normalized())
				u.append(V(c.x, c.z))
			M.q4(k, "m.kee_lime", p, n, u)
	for i in 4:
		_cell(k, z, i)
	# before them: a bench, a jug and four cups turned over, a shelf of blankets
	k.push(at_wall(151.0, RM - 0.27))
	k.put(P.bench(k, 1.7, "m.kee_oak", 0.36), Transform3D.IDENTITY)
	k.sol_box(-0.85, 0.0, -0.2, 0.85, 0.46, 0.2)
	k.put(P.cushion(k, "c.kee_felt", false), Transform3D(Basis(Vector3.UP, 0.1) * Basis.from_scale(Vector3(0.66, 1.0, 0.54)), Vector3(0.35, 0.455, 0.0)))
	k.sol_box(0.12, 0.46, -0.18, 0.58, 0.54, 0.18)
	k.pop()
	k.push(at_wall(209.0, RM - 0.26))
	k.bx("m.kee_oak", -0.62, 0.0, -0.22, 0.62, 0.80, 0.20, 0.010, "b")
	for x: float in [-0.30, 0.30]:
		k.bx("m.kee_oakd", x - 0.27, 0.08, 0.20, x + 0.27, 0.72, 0.21, 0.008, "n")
		k.lathe_z("m.brass", Vector3(x + (0.22 if x < 0.0 else -0.22), 0.42, 0.21), 0.012, 0.018, 10)
	k.sol_box(-0.62, 0.0, -0.24, 0.62, 0.82, 0.2)
	k.lathe_at("m.kee_clay", V(-0.36, 0.0), PackedVector2Array([V(0.055, 0.80), V(0.098, 0.88), V(0.094, 0.97), V(0.048, 1.05), V(0.052, 1.10), V(0.046, 1.10)]), 22)
	k.lathe_at("m.black", V(-0.36, 0.0), PackedVector2Array([V(0.0465, 1.096), V(0.0, 1.060)]), 22)
	for j in 4:
		k.lathe_at("m.kee_clay", V(-0.08 + 0.13 * j, 0.03 * (1.0 if j % 2 == 0 else -1.0)), PackedVector2Array([V(0.040, 0.80), V(0.038, 0.812), V(0.028, 0.870), V(0.0, 0.872)]), 16)
	k.pop()
	_hang_lamp(k, z, fan(1.75, 0.0, 2.25), 3.76, "Quiet", LOW, 0.62, 5.2)


## one of them: felt from the floor to the ceiling, in cushions as large as a pillow
static func _cell(k: Kit, z: Variant, i: int) -> void:
	var a := float(CELLS[i])
	var far := 8.75 if absf(a) < 20.0 else 7.75
	var near := FAN + 0.22
	var hi := 2.98
	var a0 := a - 13.0
	var a1 := a + 13.0
	# two walls and a back
	for q: Array in [[a0, 1.0], [a1, -1.0]]:
		var s := S.turn(q[0]).basis.x * float(q[1]) * 0.09      # (half of what is between two cells)
		_felted(k, fan(near - 0.05, q[0]) + s, fan(far, q[0]) + s, hi, fan((near + far) * 0.5, a))
	var b0 := fan(far, a0)
	var b1 := fan(far, a1)
	_felted(k, b0, b1, hi, fan(near, a))
	# the ceiling
	k.push(Transform3D(S.turn(a).basis, fan(near, a, hi)))      # (x sunwise, -z on)
	var w0 := near * tan(deg_to_rad(13.0))
	var w1 := far * tan(deg_to_rad(13.0))
	var L := far * cos(deg_to_rad(13.0)) - near
	k.quad("m.kee_felt", Vector3(-w0 - 0.2, 0.05, 0.16), Vector3(w0 + 0.2, 0.05, 0.16), Vector3(w1 + 0.2, 0.05, -L - 0.3), Vector3(-w1 - 0.2, 0.05, -L - 0.3), Vector3.DOWN)
	var nz := roundi(L / 0.44)
	for iz in nz:
		var zz := -L * (iz + 0.5) / nz
		var hw := lerpf(w0, w1, (iz + 0.5) / nz) - 0.10
		var nx := maxi(1, roundi(2.0 * hw / 0.44))
		for ix in nx:
			k.put(_pad(k), Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled_local(Vector3(2.0 * hw / nx, L / nz, 1.0)), Vector3(-hw + 2.0 * hw * (ix + 0.5) / nx, 0.045, zz)))
	k.pop()
	# what there is in it: a mattress, a blanket, a light in a cage by the door, a cord to pull
	k.push(Transform3D(S.turn(a).basis, fan(near, a)))
	var side := -1.0 if i % 2 == 0 else 1.0
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(side * 0.62, 0, -2.75 if far > 8.0 else -1.95)))
	_bed(k, ["c.kee_felt", "c.kee_rust", "c.wool", "c.kee_felt"][i], i)
	k.sol_box(-0.44, 0.0, -0.98, 0.44, 0.24, 0.98)
	k.pop()
	k.pop()
	var li := fan(near + 0.42, a - side * 6.5, 1.90)
	k.put(P.sconce(k, "g.wax"), Transform3D(S.turn(a).basis * Basis(Vector3.UP, PI), fan(near + 0.03, a - side * 9.6, 1.78)))
	z.omni(k.xf * li, LOW, 1.0 if i != SHUT else 0.15, 5.2, {"att": 1.0, "name": "Cell%d" % i, "spec": 0.1})
	# the door, its frame, and its bolt, which is on the inside
	k.push(Transform3D(S.turn(a).basis, fan(FAN, a)))
	_collar(k, "m.kee_oakd", {"w": 1.1, "h": 2.7, "rise": 1.1, "n": 14}, 0.042, 0.02, -0.205, -0.085)
	k.pop()
	var df := room(7) * Transform3D(S.turn(a).basis, fan(FAN + 0.02, a))
	var o := {"rise": 1.08, "key": "m.kee_oak", "strap": "m.kee_iron", "near": 1.35, "one": true, "back": 0.09, "sound": 0.3, "open": 1.45}
	if i == SHUT:
		o["when"] = func() -> bool: return false
		o["no"] = ["", "It is bolted, from the inside. There is a light under it."]
		var f := Transform3D(S.turn(a).basis, fan(FAN - 0.42, a))
		for e: float in [-0.07, 0.07]:
			k.put(P.overshoe(k, "c.dark"), f * Transform3D(Basis(Vector3.UP, PI + e * 0.6), Vector3(e, 0, 0.10)))
		k.push(Transform3D(S.turn(a).basis, fan(FAN - 0.02, a)))
		k.quad("g.oil", Vector3(-0.42, 0.004, 0.012), Vector3(0.42, 0.004, 0.012), Vector3(0.42, 0.012, 0.010), Vector3(-0.42, 0.012, 0.010), Vector3.BACK)
		k.pop()
	P.door(z, "Quiet%d" % i, df, 1.02, 2.66, o)


## a mattress on the floor, a sheet, a cushion with somebody's head still in it, a blanket that has been spread and not measured. The head is at -z
static func _bed(k: Kit, key: String, seed_: int) -> void:
	k.bx("c.kee_feltd", -0.44, 0.0, -0.98, 0.44, 0.17, 0.98, 0.045, "b")
	var top := func(s: float, z: float) -> Vector3:
		var out := maxf(0.0, absf(s) - 0.425)
		return Vector3(signf(s) * (minf(absf(s), 0.425) + 0.030 * sin(minf(out * 30.0, 1.57)) + 0.010 * sin(z * 11.0 + s * 3.0 + seed_) * minf(out * 9.0, 1.0)), out, z)
	for q: Array in [["c.white", -0.93, 0.95, 0.176, 0.0020, 0.505, 14, 0.0], [key, -0.40, 0.99, 0.200, 0.0065, 0.605, 18, 0.016]]:
		var rows: Array = []
		for j in int(q[6]) + 1:
			var z := lerpf(q[1], q[2], float(j) / int(q[6]))
			var row := PackedVector3Array()
			for i in 23:
				var s: float = lerpf(-float(q[5]), q[5], i / 22.0)
				var p: Vector3 = top.call(s, z)
				var w := float(q[4]) * (sin(z * 8.0 + s * 6.0 + seed_ * 1.7) + 0.6 * sin(z * 19.0 - s * 11.0 + seed_)) * smoothstep(0.0, 0.08, 0.50 - absf(s) * 0.8)
				row.append(Vector3(p.x + signf(s) * float(q[7]) * smoothstep(0.40, 0.45, absf(s)), float(q[3]) - p.y + w + (0.014 * exp(-pow((z - float(q[1])) / 0.045, 2.0)) if q[0] == key else 0.0), z))
			rows.append(row)
		k.sheet(q[0], rows, false, -1.0, true)
	# (the end of the blanket, turned back a hand's breadth)
	k.bx(key, -0.45, 0.206, -0.45, 0.45, 0.224, -0.28, 0.008)
	var pil: Array = []
	for j in 11:
		var v := j / 10.0 * 2.0 - 1.0
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			var c := V(signf(cos(a)) * pow(absf(cos(a)), 0.55), signf(sin(a)) * pow(absf(sin(a)), 0.55)) * sqrt(maxf(0.0, 1.0 - pow(absf(v), 2.6)))
			var dent := 0.030 * exp(-(c.x * c.x * 6.0 + c.y * c.y * 5.0)) * maxf(v, 0.0)
			row.append(Vector3(c.x * 0.255, 0.236 + v * 0.052 - dent, -0.725 + c.y * 0.165))
		pil.append(row)
	k.sheet("c.white", pil, true, -1.0)


## a wall from a to b, hi high, that looks toward `to`: felt, buttoned
static func _felted(k: Kit, a: Vector3, b: Vector3, hi: float, to: Vector3) -> void:
	var L := a.distance_to(b)
	var x := (b - a) / L
	var n := x.cross(Vector3.UP).normalized()
	if n.dot(to - a) < 0.0:
		n = -n
	if x.cross(Vector3.UP).dot(n) < 0.0:      # (as seen from inside, x to the right)
		var c := a
		a = b
		b = c
		x = -x
	k.push(Transform3D(Basis(x, Vector3.UP, n), a))
	k.quad("m.kee_felt", Vector3(0, 0, 0), Vector3(L, 0, 0), Vector3(L, hi + 0.1, 0), Vector3(0, hi + 0.1, 0), Vector3.BACK)
	var nx := maxi(1, roundi(L / 0.44))
	var ny := roundi((hi - 0.10) / 0.44)
	for i in nx:
		for j in ny:
			k.put(_pad(k), Transform3D(Basis.from_scale(Vector3(L / nx, (hi - 0.10) / ny, 1.0)), Vector3(L * (i + 0.5) / nx, 0.10 + (hi - 0.10) * (j + 0.5) / ny, 0.006)))
	k.bx("m.kee_oakd", 0.0, 0.0, 0.0, L, 0.10, 0.075, 0.008, "nb")
	k.sol_box(-0.05, 0.0, -0.16, L + 0.05, hi + 0.1, 0.05)
	k.pop()


## a cushion of felt with a button in its middle and one at each corner (part): one metre by one, to be scaled; it stands out to +z
static func _pad(k: Kit) -> String:
	if k.has_part("kee_pad"):
		return "kee_pad"
	var p := k.part("kee_pad", 9.0)      # (nine hundred of them, and nobody sees one but in the cells)
	k.shadeless("kee_pad")
	var n := 8
	var H := func(u: float, v: float) -> float:
		var e := pow(maxf(0.0, 1.0 - pow(absf(u) * 2.0, 4.0)), 0.6) * pow(maxf(0.0, 1.0 - pow(absf(v) * 2.0, 4.0)), 0.6)
		var m := 1.0 - 0.72 * exp(-(u * u + v * v) * 60.0)
		return 0.062 * e * m
	for i in n:
		for j in n:
			var ps: Array = []
			var ns: Array = []
			var us: Array = []
			for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var u := float(q[0]) / n - 0.5
				var v := float(q[1]) / n - 0.5
				var e := 0.02
				ps.append(Vector3(u, v, H.call(u, v)))
				ns.append(Vector3(-(float(H.call(u + e, v)) - float(H.call(u - e, v))) / (2.0 * e) * 2.2, -(float(H.call(u, v + e)) - float(H.call(u, v - e))) / (2.0 * e) * 2.2, 1.0).normalized())
				us.append(V(u * 0.44, -v * 0.44))
			M.q4(p, "m.kee_felt", ps, ns, us)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.018)))
	p.lathe("m.kee_oakd", PackedVector2Array([V(0.034, 0.0), V(0.028, 0.010), V(0.0, 0.013)]), 10)
	p.pop()
	return "kee_pad"


# ------------------------------------------------------------------ what stands about at the Gate
const LADDER := [-20.0, -46.0]
const DESK := 56.0

static func _gate_things(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	k.push(k.at(Vector3(0, UP, 0)))
	# the lamps along the row; five that are nearly out, over the hooks that wait; and one for the watch that hangs alone
	var i := 0
	for a: float in [-50.0, -30.0, -10.0, 10.0, 30.0]:
		_shade(_hang_lamp(k, z, S.pol(8.75, a, 2.42), gate_y(8.75) + 0.02, "Row%d" % i, WARM, 1.25, 6.2, {"shadow": i % 2 == 0, "size": 0.03}), 8.5)
		i += 1
	for a: float in [76.0, 114.0, 154.0, 238.0, 274.0]:
		_hang_lamp(k, z, S.pol(8.75, a, 2.30), gate_y(8.75) + 0.02, "Wait%d" % int(a), LOW, 0.50, 6.5)
	_hang_lamp(k, z, S.pol(9.75, FROM + (ALONE[0] + 0.5) * 360.0 / BOARDS + 3.0, 2.02), gate_y(9.75) + 0.02, "Lone", WARM, 0.42, 3.4)
	# where they are mended: a bench under a lamp of its own, before the first of them
	k.push(at_wall(-78.0, RG - 0.52))
	k.put(P.table(k, 1.6, 0.70, {"key": "m.kee_oak"}), Transform3D.IDENTITY)
	k.sol_box(-0.80, 0.0, -0.35, 0.80, 0.79, 0.35)
	k.put(P.stool(k, "m.kee_oak"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0, 0.62)))
	k.sol_cyl(Vector3(0.0, 0, 0.62), 0.18, 0.46)
	k.bx("m.kee_oakd", -0.62, 0.764, -0.18, -0.10, 0.782, 0.18, 0.004, "b")
	for q in 15:
		var c := V(-0.57 + 0.105 * (q % 5), -0.12 + 0.12 * (q / 5))
		k.lathe_at("m.black", c, PackedVector2Array([V(0.040, 0.7822), V(0.0, 0.7826)]), 14)
		k.lathe_at("m.brassl" if q % 3 != 1 else "m.kee_silver", c, PackedVector2Array([V(0.012 + 0.0045 * (q % 5), 0.783), V(0.012 + 0.0045 * (q % 5), 0.7865), V(0.004, 0.7872), V(0.0, 0.791)]), 14)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.14, 0.766, 0.10)))
	_out(k, "m.kee_silver", Vector3.ZERO, PackedVector2Array([V(0.043, 0.0), V(0.043, 0.012), V(0.037, 0.018)]), 24)
	_dial(k, Vector3(0, 0, 0.0165), 0.038, 18)
	k.pop()
	k.lathe_at("glass", V(0.36, 0.02), PackedVector2Array([V(0.085, 0.985), V(0.05, 0.994), V(0.0, 0.997)]), 24)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.36, 0.985, 0.02)))
	k.lathe("m.brass", PackedVector2Array([V(0.084, -0.006), V(0.091, 0.0), V(0.084, 0.006)]), 26)
	k.pop()
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0.36, 0.985, -0.07), Vector3(0.36, 1.12, -0.16), Vector3(0.36, 1.02, -0.27), Vector3(0.36, 0.766, -0.27)]), 0.05, 4), 0.006, 6)
	k.lathe_at("m.brass", V(0.36, -0.27), PackedVector2Array([V(0.045, 0.764), V(0.040, 0.778), V(0.0, 0.782)]), 16)
	for q in 7:
		k.tube("m.kee_oakd", PackedVector3Array([Vector3(0.52 + 0.032 * q, 0.772, 0.22), Vector3(0.53 + 0.032 * q, 0.772, 0.11)]), 0.0055, 5, true)
		k.tube("m.kee_iron", PackedVector3Array([Vector3(0.53 + 0.032 * q, 0.772, 0.11), Vector3(0.535 + 0.032 * q, 0.770, 0.055)]), 0.0018, 4)
	k.pop()
	_hang_lamp(k, z, S.pol(RG - 0.62, -76.5, 1.46), gate_y(RG - 0.62), "Mender", WARM, 0.40, 2.6)
	# the Warden: a table across the end of the row, a book, a box of slips, the clock over against it
	k.push(at_wall(DESK, 9.55))
	k.put(P.table(k, 1.9, 0.78, {"key": "m.kee_oakd"}), Transform3D.IDENTITY)
	k.sol_box(-0.95, 0.0, -0.39, 0.95, 0.79, 0.39)
	k.put(P.chair(k, "m.kee_oakd", "c.maro"), Transform3D(Basis(Vector3.UP, 0.10), Vector3(-0.05, 0, -0.80)))
	k.sol_cyl(Vector3(-0.05, 0, -0.80), 0.22, 0.90)
	k.put(P.open_book(k), Transform3D(Basis(Vector3.UP, PI), Vector3(-0.08, 0.764, 0.0)))
	k.put(_pen(k), Transform3D(Basis(Vector3.UP, 2.3), Vector3(-0.44, 0.764, 0.04)))
	k.lathe_at("m.kee_black", V(-0.52, -0.12), PackedVector2Array([V(0.036, 0.764), V(0.038, 0.80), V(0.022, 0.812), V(0.020, 0.812)]), 16)
	k.lathe_at("m.brass2", V(0.30, 0.16), PackedVector2Array([V(0.05, 0.764), V(0.09, 0.780), V(0.105, 0.800), V(0.101, 0.800)]), 24)
	for q in 9:
		k.push(Transform3D(Basis(Vector3.UP, 0.7 * q) * Basis(Vector3.RIGHT, 0.08 * sin(q * 2.0)), Vector3(0.30, 0.788 + 0.0022 * q, 0.16)))
		k.bx("m.kee_slip", -0.055, 0.0, -0.020, 0.055, 0.0012, 0.020, 0.0)
		k.pop()
	k.pop()
	_hang_lamp(k, z, S.pol(9.42, DESK - 3.4, 1.62), gate_y(9.42), "Warden", WARM, 0.62, 3.6)
	# whoever waits for somebody waits here
	for a: float in [100.0, 118.0]:
		k.push(at_wall(a, RG - 0.42))
		k.put(P.bench(k, 2.4, "m.kee_oak", 0.38), Transform3D.IDENTITY)
		k.sol_box(-1.2, 0.0, -0.22, 1.2, 0.46, 0.22)
		for x: float in [-0.72, 0.05, 0.78]:
			if a < 110.0 or x < 0.5:
				k.put(P.cushion(k, "c.kee_felt", false), Transform3D(Basis(Vector3.UP, 0.07 * x) * Basis.from_scale(Vector3(0.66, 1.0, 0.54)), Vector3(x, 0.455, 0.0)))
				k.sol_box(x - 0.23, 0.46, -0.18, x + 0.23, 0.54, 0.18)
		k.pop()
	# a stool on either side for whoever is on watch
	for a: float in [15.5, 195.5]:
		k.put(P.stool(k, "m.kee_oak"), Transform3D(Basis.IDENTITY, S.pol(HUB + 0.42, a)))
		k.sol_cyl(S.pol(HUB + 0.42, a), 0.18, 0.46)
	# how it is done, on a board, to the left of the first
	k.push(at_wall(-65.6, RG - 0.03, 1.52))
	k.bx("m.kee_ash", -0.14, -0.20, 0.0, 0.14, 0.20, 0.016, 0.004, "n")
	k.bx("m.kee_vell", -0.115, -0.170, 0.016, 0.115, 0.170, 0.0172, 0.0, "n")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.0176)))
	for j in 9:
		_word(k, "m.black", V(-0.012 * (j % 3), -0.138 + 0.034 * j), 0.021, [j + 3, j * 2 + 1, 11 - j, j + 7, 2 * j + 4, j + 1, 9] if j % 4 != 3 else [j, 5, 12, 2], 0.0009)
	k.pop()
	for q: Array in [[-0.125, 0.185], [0.125, 0.185], [-0.125, -0.185], [0.125, -0.185]]:
		k.lathe_z("m.brass", Vector3(q[0], q[1], 0.016), 0.006, 0.004, 8)
	k.pop()
	k.pop()
	_clock(k, z, "GateClock", at_wall(DESK, HUB, UP + 2.05) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO), 6600.0, 2.2)
	_ladder(k, z)
	_leave_a_watch(k, z)
	# what they all say
	var a_ := z.mats.call("mat", "m.kee_dial") as ShaderMaterial
	var b_ := z.mats.call("mat", "m.kee_dialb") as ShaderMaterial
	var st := {"n": 0.0}
	z.tick(func(dt: float) -> void:
		st["n"] = float(st["n"]) - dt
		if float(st["n"]) > 0.0:
			return
		st["n"] = 0.25
		a_.set_shader_parameter("hour", told(host, 6600.0))
		b_.set_shader_parameter("hour", float(host.get("sim_hour"))))
	# (ticking like rain: a few of the nearest at a time)
	var rain := {"t": 0.0, "i": 0}
	z.tick(func(dt: float) -> void:
		rain["t"] = float(rain["t"]) + dt
		if float(rain["t"]) < 0.11:
			return
		rain["t"] = 0.0
		var feet: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(feet.y - UP) > 2.5 or V(feet.x, feet.z).length() > RG + 1.0:
			return
		rain["i"] = int(rain["i"]) + 1
		var az := rad_to_deg(atan2(feet.x, -feet.z))
		var g := clampf(az + 17.0 * sin(int(rain["i"]) * 2.39), FROM, 37.0)
		if absf(wrapf(az - g, -180.0, 180.0)) < 40.0:
			host.call("sound", "tick", (z.transform as Transform3D) * S.pol(RG, g, UP + 1.0 + 2.6 * absf(sin(int(rain["i"]) * 1.31))), 0.05 + 0.05 * absf(sin(int(rain["i"]) * 0.77))))


## the winder's ladder: it leans on the rail and runs along it, from the first of them to the last
static func _ladder(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var l := Kit.new()
	var foot := Vector3(0, 0.05, 1.12)
	var head := Vector3(0, 4.63, 0.235)
	for e: float in [-1.0, 1.0]:
		l.tube("m.kee_oak", PackedVector3Array([foot + Vector3(e * 0.225, 0, 0), head + Vector3(e * 0.195, 0, 0)]), 0.020, 8, true)
		l.tube("m.brass", Kit.bend(PackedVector3Array([head + Vector3(e * 0.195, -0.02, 0), head + Vector3(e * 0.195, 0.07, -0.01), head + Vector3(e * 0.195, 0.045, -0.07), head + Vector3(e * 0.195, -0.03, -0.06)]), 0.02, 3), 0.007, 6)
		l.push(Transform3D(Basis(Vector3.UP, PI * 0.5), foot + Vector3(e * 0.225, -0.005, 0)))
		l.lathe_z("m.brass", Vector3(0, 0, -0.012), 0.045, 0.024, 18, true)
		l.pop()
	for j in 15:
		var t := (j + 0.7) / 15.4
		var p := foot.lerp(head, t)
		l.tube("m.kee_oak", PackedVector3Array([p + Vector3(-0.22 + 0.03 * t, 0, 0), p + Vector3(0.22 - 0.03 * t, 0, 0)]), 0.0135, 7)
	# (a basket on a hook, with keys in it: no two watches are wound with the same)
	var c := foot.lerp(head, 0.36) + Vector3(0.30, -0.24, 0.02)
	l.push(Transform3D(Basis.IDENTITY, c))
	l.lathe("m.reed", PackedVector2Array([V(0.0, -0.075), V(0.075, -0.07), V(0.10, 0.0), V(0.105, 0.055), V(0.098, 0.055)]), 18)
	l.lathe("m.brass2", PackedVector2Array([V(0.098, 0.018), V(0.06, 0.036), V(0.0, 0.040)]), 12)
	l.tube("m.kee_oak", Kit.bend(PackedVector3Array([Vector3(-0.10, 0.05, 0), Vector3(-0.08, 0.22, 0), Vector3(0.08, 0.22, 0), Vector3(0.10, 0.05, 0)]), 0.05, 4), 0.005, 5)
	for j in 6:
		l.tube("m.brass", PackedVector3Array([Vector3(-0.05 + 0.02 * j, 0.03, 0.03 * sin(j * 2.0)), Vector3(-0.06 + 0.026 * j, 0.085 + 0.01 * (j % 3), 0.045 * sin(j * 2.0))]), 0.003, 4)
	l.pop()
	l.sol_box(-0.25, 0.0, 0.62, 0.25, 2.1, 1.16)
	var n: Node3D = z.mover("Ladder", l, at_wall(LADDER[0], RG, UP), true)
	var st := {"a": float(LADDER[0]), "to": float(LADDER[0]), "w": 0.0}
	var u: Dictionary = z.use(at_wall(LADDER[0], RG, UP) * Vector3(0.0, 1.30, 1.45), "Push the ladder along", func(_c: Dictionary) -> bool:
		if absf(float(st["to"]) - float(st["a"])) > 0.5:
			return false
		st["to"] = LADDER[1] if float(st["a"]) > -33.0 else LADDER[0]
		return true, {"id": "ladder", "reach": 2.1, "name": "A ladder on a rail", "sub": "It runs from the first to the last", "toward": at_wall(LADDER[0], RG, UP) * Vector3(0, 1.4, 0.9), "shapes": [n]})
	z.tick(func(dt: float) -> void:
		var d := float(st["to"]) - float(st["a"])
		if absf(d) < 0.01:
			return
		var v := clampf(absf(d) * 1.6, 0.6, 7.0)
		st["a"] = move_toward(float(st["a"]), st["to"], v * dt)
		n.transform = at_wall(st["a"], RG, UP)
		u["p"] = at_wall(st["a"], RG, UP) * Vector3(0.0, 1.30, 1.45)
		u["toward"] = at_wall(st["a"], RG, UP) * Vector3(0, 1.4, 0.9)
		st["w"] = float(st["w"]) - dt
		if float(st["w"]) < 0.0:
			st["w"] = 0.42
			host.call("sound", "wheel", z.transform * (n.transform * Vector3(0, 0.1, 1.1)), 0.35))


## the first hook that is free. Whoever has a watch hangs it up; whoever has none leaves what they think the time is
static func _leave_a_watch(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var xf := hook(TAKEN / ROWS, TAKEN % ROWS)
	var w := Kit.new()
	var c := Vector3(0, -0.079, 0.006)
	_bow(w, "m.brassl")
	_out(w, "m.brassl", c, PackedVector2Array([V(0.043, 0.0), V(0.043, 0.013), V(0.037, 0.019)]), 24)
	_dial(w, c + Vector3(0, 0, 0.0182), 0.038, 18)
	var mine: Node3D = z.mover("Mine", w, xf)
	mine.visible = bool(host.call("has", "kee.watch"))
	var s := Kit.new()
	s.tube("m.thread", PackedVector3Array([Vector3(0, -0.004, 0.024), Vector3(0, -0.05, 0.014)]), 0.0011, 4)
	s.push(Transform3D(Basis(Vector3.BACK, 0.06), Vector3(0, -0.05, 0.010)))
	s.bx("m.kee_slip", -0.026, -0.105, 0.0, 0.026, 0.0, 0.0012, 0.0)
	s.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.045, 0.0017)))
	s.band("m.black", _ring(0.017, 18), _ring(0.0158, 18), 0.0)
	s.flat("m.black", PackedVector2Array([V(-0.0008, 0.0), V(0.0008, 0.0), V(0.0008, -0.012), V(-0.0008, -0.012)]), 0.0002)
	s.flat("m.black", PackedVector2Array([V(0.0, -0.0008), V(0.009, 0.0045), V(0.0084, 0.0058), V(0.0, 0.0008)]), 0.0002)
	s.pop()
	s.pop()
	var slip: Node3D = z.mover("MySlip", s, xf)
	slip.visible = bool(host.call("has", "kee.slip"))
	var p := xf * Vector3(0, 0.02, 1.00)
	var free := func() -> bool: return not mine.visible and not slip.visible
	var speak := func() -> void:
		if bool(host.call("carrying_day")):
			host.call("deed", "vouched", "The Gate", "Whoever is on duty has seen what one is carrying, and has said to the others that one is with them. That is enough, here.")
		else:
			host.call("deed", "vouched", "The Gate", "Whoever is on duty has written down that one was here, and at what time. The keepers below go by that. One may come and go.")
	var bx := _box_of(xf, Vector3(-0.045, -0.13, 0.0), Vector3(0.045, 0.02, 0.045))
	z.use(p, "Hang up one's watch", func(_c: Dictionary) -> bool:
		host.call("hand_over", "watch")
		mine.visible = true
		host.call("set_flag", "kee.watch")
		host.call("sound", "tick", z.transform * xf.origin, 0.7)
		host.call("toast", "Number two thousand and twelve", "It is put right, and wound. It will be wound tomorrow as well.\n\nOne goes on without it. For a while the wrist, or the pocket, is lighter than it should be.", 10.0)
		speak.call()
		return true, {"id": "watch", "reach": 2.0, "name": "An empty hook", "sub": "At the height of one's hand", "toward": xf.origin, "box": bx, "when": func() -> bool: return bool(free.call()) and bool(host.call("carries", "watch"))})
	z.use(p, "Leave the time", func(_c: Dictionary) -> bool:
		slip.visible = true
		host.call("set_flag", "kee.slip")
		host.call("sound", "paper", z.transform * xf.origin, 0.6)
		host.call("toast", "No watch", "Then one is asked what time one thinks it is. It is written on a slip, without a word about it, and the slip is hung on the hook.\n\nIt can be had back.", 10.0)
		speak.call()
		return true, {"id": "slip", "reach": 2.0, "name": "An empty hook", "sub": "At the height of one's hand", "toward": xf.origin, "box": bx, "when": func() -> bool: return bool(free.call()) and not bool(host.call("carries", "watch"))})


## a box in the zone's axes round one in a frame
static func _box_of(f: Transform3D, a: Vector3, b: Vector3) -> Array:
	var q: AABB = (f * AABB(a, b - a)).abs()
	return [q.position.x, q.position.y, q.position.z, q.end.x, q.end.y, q.end.z]


# ------------------------------------------------------------------ what else there is to do
static func _deeds(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	# LS-014: the bead that is down goes up if one pushes it, and comes down again
	var ab := room(2) * at_wall(STANDS["abacus"], STAND_R, 1.0) * Transform3D(Basis(Vector3.RIGHT, -0.30), Vector3(0, 0.012, 0.02))
	var bq := Kit.new()
	bq.lathe("m.kee_wax", PackedVector2Array([V(0.003, -0.0078), V(0.0165, 0.0), V(0.003, 0.0078)]), 12)
	var bead: Node3D = z.mover("Bead", bq, ab * Transform3D(Basis.IDENTITY, Vector3(0.044, 0.125, 0)))
	var b := {"t": -1.0}
	z.use(ab * Vector3(0.0, 0.30, 0.85), "Push the bead up", func(_c: Dictionary) -> bool:
		if float(b["t"]) >= 0.0:
			return false
		b["t"] = 0.0
		host.call("sound", "tick", z.transform * ab.origin, 0.5)
		return true, {"id": "bead", "reach": 1.8, "name": "LS-014", "sub": "One bead is down", "toward": ab.origin, "shapes": [bead]})
	z.tick(func(dt: float) -> void:
		if float(b["t"]) < 0.0:
			return
		b["t"] = float(b["t"]) + dt
		var t: float = b["t"]
		var y := lerpf(0.125, 0.141, smoothstep(0.0, 0.25, t)) - 0.016 * smoothstep(3.2, 3.32, t)
		bead.transform = ab * Transform3D(Basis.IDENTITY, Vector3(0.044, y, 0))
		if t > 3.32:
			b["t"] = -1.0
			host.call("sound", "tick", z.transform * ab.origin, 0.4))
	# LS-037
	var cp := room(2) * at_wall(STANDS["cup"], STAND_R, 1.0)
	var cups := [0]
	z.use(cp * Vector3(0.0, 0.40, 0.85), "Drink it", func(_c: Dictionary) -> bool:
		cups[0] += 1
		host.call("sound", "bowl", z.transform * cp.origin, 0.25)
		host.call("toast", "LS-037", ["It is tea, with butter, a little too hot. When one puts it down it is as full as it was.", "The same tea. It has not got any cooler.", "The same. Whoever made it was thinking of somebody."][mini(cups[0] - 1, 2)], 7.0)
		return true, {"id": "cup", "reach": 1.8, "name": "LS-037", "sub": "It steams", "toward": cp.origin, "box": _box_of(cp, Vector3(-0.09, 0.0, -0.09), Vector3(0.09, 0.09, 0.09))})
	# one knot of the carpet
	var lm := room(3)
	var knots := [0]
	var fluff := Kit.new()
	fluff.ball("c.kee_w0", Vector3.ZERO, 0.075, 14)
	var ball: Node3D = z.mover("Undone", fluff, lm * Transform3D(Basis.IDENTITY, Vector3(-0.32, 0.345, 0.50)))
	z.use(lm * Vector3(0.62, 1.40, 0.28), "Undo a knot", func(_c: Dictionary) -> bool:
		knots[0] += 1
		ball.transform = lm * Transform3D(Basis(Vector3.RIGHT, -0.9 * knots[0]), Vector3(-0.32, 0.345, 0.50))
		host.call("sound", "cloth", z.transform * (lm * Vector3(0.3, 1.8, LOOM)), 0.5)
		host.call("toast", ["One knot", "Two knots", "Three knots", "%d knots" % knots[0]][mini(knots[0] - 1, 3)], ["It gives more easily than one would think. What is left in one's fingers is red wool, as long as a hand.", "The second is harder. It was tied by the same person, on the same day, and they were tired.", "There are about two million to go."][mini(knots[0] - 1, 2)], 7.0)
		return true, {"id": "knot", "reach": 2.4, "name": "A carpet, half of it", "sub": "Beginning with the last", "wide": 0.6, "toward": lm * Vector3(0.62, 1.70, LOOM), "box": _box_of(lm, Vector3(0.40, 1.60, LOOM + 0.05), Vector3(0.90, 1.99, LOOM + 0.17))})
	# an hour with the books that are behind the glass
	var se := room(5)
	var sat := [0]
	z.use(se * Vector3(0.72, 0.95, 1.95), "Sit with them for an hour", func(_c: Dictionary) -> bool:
		sat[0] += 1
		host.call("pass_time", 1.0, "An hour", ["One reads to them out of whatever is lying there. It is the almanac. Somewhere about the barley one notices that it has become quieter.", "The almanac again, from where one had stopped. The place had been marked, though not by oneself."][mini(sat[0] - 1, 1)], Callable())
		return true, {"id": "sit", "reach": 1.9, "name": "A chair before the glass", "sub": "Somebody has just got up from it", "wide": 0.5, "toward": se * Vector3(0.75, 0.6, 1.35), "box": _box_of(se, Vector3(0.45, 0.0, 1.05), Vector3(1.05, 0.98, 1.68))})
	# an hour behind felt
	var q := room(7)
	var bed := fan(FAN + 0.22, CELLS[1]) + S.turn(CELLS[1]).basis * Vector3(0.62, 0.0, -2.75)
	z.use(q * (bed + S.turn(CELLS[1]).basis * Vector3(-0.85, 0.75, 0.55)), "Lie down for an hour", func(_c: Dictionary) -> bool:
		host.call("pass_time", 1.0, "An hour", "One hears one's own blood for a while, and then not even that. When one sits up again the blanket has been put straight.", Callable())
		return true, {"id": "lie", "reach": 2.0, "name": "A mattress, and felt to the ceiling", "sub": "It has been made up", "wide": 0.7, "toward": q * (bed + Vector3(0, 0.2, 0)), "box": _box_of(q * Transform3D(S.turn(CELLS[1]).basis, bed), Vector3(-0.45, 0.0, -0.98), Vector3(0.45, 0.30, 0.98))})
	# a hand in the water
	var ci := room(6)
	var hand := ci * Vector3(1.2, WATER, 2.95)
	z.use(ci * Vector3(1.2, 0.75, 3.70), "Put a hand in", func(_c: Dictionary) -> bool:
		z.get_meta("fall").call(V((z.transform * hand).x, (z.transform * hand).z), 1.6)
		host.call("sound", "water", z.transform * hand, 0.5)
		host.call("toast", "", "It is very cold, and it takes a while to be still again. The twelve lamps come back one by one.", 7.0)
		return true, {"id": "hand", "reach": 2.0, "name": "Black water", "sub": "There is no smell to it", "wide": 1.0, "toward": hand, "plate": _flatbox(ci, Vector3(0.55, WATER, 2.45), Vector3(1.9, WATER, 2.92))})


static func _flatbox(f: Transform3D, a: Vector3, b: Vector3) -> Array:
	var q: AABB = (f * AABB(a, b - a)).abs()
	return [q.position.x, q.end.y, q.position.z, q.end.x, q.end.z]


# ------------------------------------------------------------------ what is written, and what lies about
static func _papers(k: Kit) -> void:
	# the oath, copied out, on the shelf by its door
	k.push(at_wall(202.5, RR - 0.35))
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.16, 0.448, 0.0)))
	k.bx("m.kee_calf", -0.095, 0.0, -0.130, 0.095, 0.003, 0.130, 0.0, "b")
	k.bx("m.kee_vell", -0.090, 0.003, -0.125, 0.092, 0.013, 0.125, 0.0, "b")
	k.bx("m.kee_calf", -0.095, 0.013, -0.130, 0.095, 0.016, 0.130, 0.0)
	k.bx("m.kee_slip", -0.045, 0.016, -0.050, 0.045, 0.0168, 0.020, 0.0, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0172, 0)))
	_word(k, "m.black", V(0.0, -0.018), 0.018, [4, 9, 2, 6], 0.0008)
	k.pop()
	k.pop()
	k.pop()
	# who is down this week: a slate by the clock
	k.push(at_wall(54.5, HUB, 1.46) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	k.bx("m.kee_oak", -0.27, -0.20, 0.0, 0.27, 0.20, 0.026, 0.006, "n")
	k.bx("m.kee_black", -0.24, -0.17, 0.026, 0.24, 0.17, 0.0275, 0.0, "n")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.0282)))
	for j in 7:
		_word(k, "m.kee_white", V(-0.165, -0.138 + 0.045 * j), 0.026, [j + 1, (j * 3) % 11], 0.0010)
		_word(k, "m.kee_white", V(0.055 - 0.018 * (j % 3), -0.138 + 0.045 * j), 0.026, [j * 2 + 3, 7, j + 5, 2, 13 - j] if j % 3 != 1 else [8, j + 2, 4], 0.0010)
	k.pop()
	k.pop()
	# what is said to whoever sits down at the loom
	k.push(room(3) * Transform3D(Basis.IDENTITY, Vector3(2.36, 1.45, LOOM + 0.111)))
	k.bx("m.kee_vell", -0.070, -0.115, 0.0, 0.070, 0.115, 0.0014, 0.0, "n")
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.0018)))
	for j in 7:
		_word(k, "m.black", V(0.0, -0.088 + 0.029 * j), 0.017, [j + 2, 2 * j + 1, 9 - j, j + 6, 3] if j % 3 != 2 else [7, 1, j], 0.0008)
	k.pop()
	k.lathe_z("m.kee_iron", Vector3(0, 0.102, 0.0014), 0.005, 0.004, 8)
	k.pop()
	# ... at the glass
	k.push(room(5) * Transform3D(Basis(Vector3.UP, 0.25), Vector3(-0.150, 0.5752, 1.275)))
	k.bx("m.kee_slip", -0.048, 0.0, -0.075, 0.048, 0.0016, 0.075, 0.0, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0020, 0)))
	for j in 5:
		_word(k, "m.black", V(0.0, -0.052 + 0.026 * j), 0.015, [j + 5, 3, 2 * j, 8], 0.0007)
	k.pop()
	k.pop()
	# ... and before the four doors
	k.push(room(7) * at_wall(209.0, RM - 0.26) * Transform3D(Basis(Vector3.UP, -0.10), Vector3(0.45, 0.8002, 0.02)))
	k.bx("m.kee_slip", -0.070, 0.0, -0.095, 0.070, 0.0016, 0.095, 0.0, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0020, 0)))
	for j in 6:
		_word(k, "m.black", V(-0.006 * (j % 2), -0.068 + 0.027 * j), 0.017, [2 * j + 1, 6, j + 3, 10, 4] if j % 4 != 3 else [5, 12], 0.0008)
	k.pop()
	k.pop()
	# a bolt, on the inside
	k.push(room(7) * Transform3D(S.turn(CELLS[0]).basis * Basis(Vector3.UP, PI), fan(FAN + 0.222, CELLS[0] + 9.3, 1.12)))
	k.bx("m.kee_oakd", -0.13, -0.045, 0.0, 0.17, 0.045, 0.018, 0.004, "n")
	k.tube("m.kee_iron", PackedVector3Array([Vector3(-0.10, 0, 0.040), Vector3(0.21, 0, 0.040)]), 0.013, 10, true)
	for x: float in [-0.06, 0.11]:
		k.bx("m.kee_iron", x - 0.012, -0.030, 0.018, x + 0.012, 0.030, 0.026, 0.0, "n")
		k.tube("m.kee_iron", Kit.bend(PackedVector3Array([Vector3(x, -0.026, 0.024), Vector3(x, -0.022, 0.060), Vector3(x, 0.022, 0.060), Vector3(x, 0.026, 0.024)]), 0.012, 3), 0.005, 5)
	k.tube("m.kee_iron", PackedVector3Array([Vector3(-0.085, 0, 0.040), Vector3(-0.085, -0.055, 0.052)]), 0.006, 6, true)
	k.pop()


# ------------------------------------------------------------------ the light
static func _light(z: Variant) -> void:
	# (the cells hold eight bits of red, green and blue: with the range of a lit hall a dim room's bounce was rounded down to nothing but red)
	# (what a lamp is made of is left out, or it stands in a cell of its own brass and gives nothing back)
	var thin := ["m.brass", "m.brassl", "m.brass2", "m.kee_iron", "m.kee_silver", "m.kee_tin", "m.giltm", "g.oil", "g.wax", "flame", "m.thread", "c.kee_rope", "m.kee_stars", "m.kee_water", "m.kee_pane", "m.kee_bell", "glass"]
	z.bounce(Vector3(0, UP + 2.6, 0), Vector3(23.4, 6.4, 23.4), {"energy": 0.70, "prop": 0.60, "range": 0.8, "without": thin})
	z.bounce(Vector3(0, 2.7, 0), Vector3(46.0, 9.8, 46.0), {"energy": 0.95, "prop": 0.55, "more": true, "sub": VoxelGI.SUBDIV_256, "range": 0.4, "without": thin})
	for e: float in [-1.0, 1.0]:
		z.probe(Vector3(0, UP + 2.7, e * 5.6), Vector3(22.4, 5.8, 11.2), {"off": Vector3(0, -0.8, e * 2.2), "far": 26.0, "blend": 0.5})
	z.probe(Vector3(0, 2.4, 0), Vector3(18.4, 5.2, 18.4), {"off": Vector3(5.0, -0.7, 5.0), "far": 20.0, "blend": 0.4})
	for i in 8:
		var c := room(i).origin
		var h: float = [6.8, 4.6, 5.8, 5.2, 7.4, 5.3, 6.4, 4.2][i]
		z.probe(c + Vector3(0, h * 0.5 - 0.1, 0), Vector3(11.0, h + 0.4, 11.0), {"off": Vector3(0, 1.75 - h * 0.5, 0) + (S.pol(1.0, 45.0 * i + 180.0) * (2.6 if i == 5 else 1.2)), "far": 14.0, "blend": 0.3})


# ------------------------------------------------------------------ who is here, and what they have
static func places() -> Array:
	var g := func(az: float, x: float, r: float, y: float, to: float) -> Array:
		return _seat(at_wall(az, r, y) * Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)), to)
	var i_ := func(i: int, p: Vector3, to: float) -> Array:      # (a place in one of the eight; `to` in the room's own azimuth)
		return _seat(room(i) * Transform3D(Basis.IDENTITY, p), 45.0 * i + to)
	var eat: Array = []
	for j in 12:
		var a := seat_az(j)
		eat.append(i_.call(1, S.pol(2.40, a), a + 180.0))
	var beds: Array = []
	for i: int in [0, 1, 3]:      # (the third is bolted from the inside)
		var far := absf(float(CELLS[i])) < 20.0
		var p := fan(FAN + 0.22, CELLS[i]) + S.turn(CELLS[i]).basis * Vector3(0.62 if i % 2 == 1 else -0.62, 0.0, -2.75 if far else -1.95)
		beds.append(i_.call(7, p, float(CELLS[i])))
	return [
		{"id": "kee.warden", "room": "kee.gate", "name": "The Warden's chair", "acts": ["KEEP"], "pose": "sit", "h": 0.47, "at": [g.call(DESK, -0.05, 10.32, UP, DESK + 180.0)]},
		{"id": "kee.wind", "room": "kee.gate", "name": "Before the watches", "acts": ["KEEP"], "pose": "stand", "at": [g.call(-34.0, 0.0, 10.2, UP, -34.0), g.call(4.0, 0.0, 10.2, UP, 4.0)]},
		{"id": "kee.mender", "room": "kee.gate", "name": "The mender's stool", "acts": ["KEEP"], "pose": "sit", "h": 0.46, "at": [g.call(-78.0, 0.0, 9.86, UP, -78.0)]},
		{"id": "kee.guard", "room": "kee.gate", "name": "The stools by the two doors", "acts": ["GUARD"], "pose": "sit", "h": 0.46, "at": [g.call(15.5, 0.0, 5.72, UP, 15.5), g.call(195.5, 0.0, 5.72, UP, 195.5)]},
		{"id": "kee.waits", "room": "kee.gate", "name": "The benches for whoever waits", "acts": ["KEEP"], "pose": "sit", "h": 0.50, "at": [g.call(100.0, -0.72, 10.58, UP, 280.0), g.call(118.0, 0.05, 10.58, UP, 298.0)]},
		{"id": "kee.early", "room": "kee.round", "name": "The bench by the Table", "acts": ["KEEP"], "pose": "sit", "h": 0.50, "at": [g.call(67.5, -0.42, 8.63, 0.0, 247.5)]},
		{"id": "kee.lamps", "room": "kee.round", "name": "At the oil, and at the pegs", "acts": ["KEEP"], "pose": "stand", "at": [g.call(112.5, 0.0, 7.95, 0.0, 112.5), g.call(300.0, 0.0, 8.0, 0.0, 300.0)]},
		{"id": "kee.scale", "room": "kee.weigh", "name": "At the balance", "acts": ["WORK"], "work": "weigh", "pose": "stand", "at": [i_.call(0, Vector3(-ARM, 0, 1.40), 0.0), i_.call(0, Vector3(ARM, 0, 1.40), 0.0), i_.call(0, Vector3(-2.75, 0, -2.95), 318.0)]},
		{"id": "kee.nights", "room": "kee.weigh", "name": "At the book of the nights", "acts": ["WORK"], "work": "weigh", "pose": "sit", "h": 0.47, "at": [i_.call(0, Vector3(0.02, 0, -4.36), 180.0)]},
		{"id": "kee.table", "room": "kee.table", "name": "The Keepers' Table", "acts": ["EAT"], "pose": "sit", "h": 0.46, "at": eat},
		{"id": "kee.register", "room": "kee.open", "name": "By the register", "acts": ["KEEP"], "pose": "stand", "at": [i_.call(2, Vector3(-1.05, 0, 3.55), 200.0)]},
		{"id": "kee.loom", "room": "kee.unmake", "name": "At the loom", "acts": ["WORK"], "work": "mend", "pose": "sit", "h": 0.54, "at": [i_.call(3, Vector3(-0.70, 0, LOOM + 0.78), 0.0), i_.call(3, Vector3(0.62, 0, LOOM + 0.78), 0.0)]},
		{"id": "kee.word", "room": "kee.oath", "name": "Where the line ends", "acts": ["RITE"], "pose": "stand", "at": [i_.call(4, Vector3.ZERO, 180.0)]},
		{"id": "kee.sits", "room": "kee.sealed", "name": "The chair before the glass", "acts": ["KEEP"], "pose": "sit", "h": 0.48, "at": [i_.call(5, Vector3(0.75, 0.012, 1.35), 9.0)]},
		{"id": "kee.measure", "room": "kee.cistern", "name": "On the ledge", "acts": ["KEEP"], "pose": "stand", "at": [i_.call(6, S.pol(4.86, 4.0), 184.0)]},
		{"id": "kee.still", "room": "kee.quiet", "name": "The mattresses", "acts": ["REST"], "pose": "lie", "h": 0.24, "at": beds},
	]


static func stores() -> Array:
	var at := func(f: Transform3D) -> Array: return [snappedf(f.origin.x, 0.01), snappedf(f.origin.y, 0.01), snappedf(f.origin.z, 0.01)]
	return [
		{"id": "kee.sand", "room": "kee.weigh", "kind": "bin", "good": "sand", "kg": 432.0, "m3": 0.90, "p": at.call(room(0) * at_wall(321.0, RM - 0.42)), "n": 2},
		{"id": "kee.tsampa", "room": "kee.table", "kind": "jar", "good": "tsampa", "kg": 60.0, "m3": 0.16, "p": at.call(room(1) * at_wall(124.0, RM - 0.38)), "n": 2},
		{"id": "kee.tea", "room": "kee.table", "kind": "churn", "good": "butter_tea", "kg": 60.0, "m3": 0.08, "p": at.call(room(1) * at_wall(232.0, RM - 0.40)), "n": 1},
	]


# ------------------------------------------------------------------ the whole of it
## Nobody sees a watch or a hook from the ring or the eight rooms, nor from the stair but where it passes the door: so they are only drawn for whoever is about as high as they are
static func _out_of_sight(z: Node3D) -> void:
	var names: Array = (z.get("k") as Kit).get_meta("watches", [])
	var rows: Array = []
	var st := {"on": true}
	z.tick(func(_dt: float) -> void:
		if rows.is_empty():
			for c: Node in z.get_children():
				if c is MultiMeshInstance3D and names.any(func(q: String) -> bool: return str(c.name).begins_with(q)):
					rows.append(c)
		var cam := z.get_viewport().get_camera_3d()
		if cam == null:
			return
		var y := z.to_local(cam.global_position).y
		var on := y > UP - 2.0 and y < UP + 7.0
		if on != bool(st["on"]):
			st["on"] = on
			for c: Node3D in rows:
				c.visible = on)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0.0, UP + 0.1, -6.2), 0.0])
	z.set_meta("lampkit", Kit.new())
	_gate(k, z)
	_gate_things(k, z)
	_round(k, z)
	var each := [_weigh, _table, _open, _unmake, _oath, _sealed, _cistern, _quiet]
	for i in 8:
		k.push(room(i))
		(each[i] as Callable).call(k, z)
		k.pop()
	_papers(k)
	_deeds(k, z)
	var lamps: Node3D = z.mover("Lamps", z.get_meta("lampkit"))
	for c: Node in lamps.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_out_of_sight(z)
	_light(z)
