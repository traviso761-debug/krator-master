extends RefCounted
## XIII. THE SHADOW ABBOT'S CHAMBERS (PLAN.md, section 4; S9, which has no colour, or all of them). Its one image: a white country under one lamp in a black room, with
## black needles in it. Its light: that lamp; and then, for whoever opens the shutter, the morning, which comes over the real mountains of the table from the real east.
## One comes in through a broom cupboard. Four rooms, each smaller than the last and each truer:
##   the table      the Sultanate in relief (tools/make_table.py: the scale model's own heights, rivers and roads); eight stools, a great chair with a coat in it, the
##                  seven boards of the week; a ceiling that turns against the hand through eight colours to a round hole
##   the great bed  the Sultan's own, stolen with fourteen mules; T12: whoever opens the chest at its foot finds the ceiling coming down (one should sit)
##   the room he uses   a novice's pallet, a mask on its stand, a broom
##   the morning    the lantern on the tower's top, with the prism of the Rainbow Temple in it. At dawn it throws eight colours down onto the table
## Axes: the tower's; +z is south, floor at world 58.5.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Abbot := preload("res://black_ninth/bn_abbot.gd")
const Ancient := preload("res://black_ninth/bn_ancient.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const KEYS := ["flame", "g.oil", "g.ember", "obs", "p.dark", "parch", "c.silk", "c.crimson", "c.white", "glass", "n.white", "l.crimson", "l.saffron", "l.gold", "l.green", "l.turquoise", "l.blue", "l.violet", "l.white",
	"c.saffron", "c.gold", "c.green", "c.turquoise", "c.blue", "c.violet", "dawn9", "dawn9w", "relief9"]

const HALF := 6.9
const H := 5.3
const TOP := 5.85                       # where the coloured steps of its ceiling end; from there a shaft goes up through the thickness of the roof
const Z0 := -1.6                        # the table room's north wall
const TABLE := Vector2(0.0, 2.65)
const TL := 4.70                        # the country's length and width on it
const TW := 3.626
const RIM := 0.26
const TY := 0.80                        # the rim's top
const LOW := 0.735                      # ... the deepest valley, and how much higher the highest mountain is
const TALL := 0.62
const EYE := Vector2(0.0, 0.35)         # the round hole in the ceiling, in the floor of the crown
const EYE_R := 0.80
const CROWN := 6.5
const HANG := Vector3(0.0, 8.68, 0.0)      # the crystal's middle, plumb under the pavilion's boss
const STAGE := 10.70                    # how far south the boards go (the eave under them is at 12.4), and half of how wide they are
const WIDE := 0.66
const LEDGE := -2.775                   # the face of the black board in the west side
const UP := 0.9                             # how much taller the crown is than a man needs: the banded planet hangs in its north-east at 25 degrees, and has to be seen whole
const BED := Vector2(-2.65, -5.45)
const LID0 := 4.6                       # the great bed's ceiling, up and down
const LID1 := 1.14
const LADDER := Vector2(2.92, -2.92)
const NIN := 0.96            # the ninth niche in the table's foot, before his knees (from the table's middle toward +z)
const SLIT := 0.042                     # half of how wide the old man's window is on the outside
const SEAT := Vector2(-3.84, 3.61)      # the great seat, off the table's near corner; whoever sits in it looks over the whole country to the north-east
const SEAT_YAW := 114.0
const SEAT_Y := 0.42                    # ... and how high its cushion lies
const WICK := Vector3(-2.50, 0.80, 3.02)      # the flame before him, on the table's rim
const FIRE := Color(1.0, 0.80, 0.55)
const EIGHT := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]

const NOTES := [
	{"kind": "look", "id": "brooms", "name": "Eight brooms and one more", "say": "Look at the brooms", "sub": "In the order they were worn out", "p": Vector3(-8.35, 1.0, 7.9), "toward": Vector3(-8.35, 0.9, 8.5), "reach": 1.7, "box": [-9.1, 0.0, 8.3, -7.6, 1.75, 8.6],
		"text": "He wears out one a year and keeps the handle. There are eight here. The ninth is in use.\n\nBy my book he has been eleven years in this house. He says he was slow to start."},
	{"kind": "look", "id": "relief", "name": "The Sultanate", "say": "Look at the table", "sub": "Lime, birch, and four kinds of sand. Four paces and a half by three and a half", "p": Vector3(-1.4, 1.0, 4.95), "toward": Vector3(0, 0.9, 2.65), "reach": 2.4, "view": true, "box": [-2.35, 0.70, 0.84, 2.35, 1.42, 4.46],
		"text": "*No. 1,406. The Sultanate, in relief.* The mountains are by a man who makes the birthday cakes at the Palace. He counted them twice, and he was paid.\n\nThe sand he laid himself, in one winter, a spoon at a time. His old Order makes such pictures, and on the last day they sweep them up. It is the only thing in this house that he does not sweep."},
	{"kind": "look", "id": "pins", "name": "Forty needles", "say": "Look at the pins", "sub": "Black. They have never needed sharpening", "p": Vector3(0.9, 1.05, 4.95), "toward": Vector3(0.65, 0.95, 3.6), "reach": 2.0, "view": true, "till": "guest.gone", "box": [0.2, 0.78, 3.0, 1.5, 1.60, 4.4],
		"text": "One to a person. A clerk, a cook, a captain, two priors and a boy who holds a horse. They do not know of one another. Eleven of them do not know of themselves.\n\nEight have a red thread to them, and it runs to the black one, which is us. Those have been paid. The others have only been understood."},
	{"kind": "look", "id": "dust", "name": "Forty heaps of dust", "say": "Look at the pins", "sub": "They were here an hour ago", "p": Vector3(0.9, 1.05, 4.95), "toward": Vector3(0.65, 0.95, 3.6), "reach": 2.0, "view": true, "after": "guest.gone", "box": [0.2, 0.78, 3.0, 1.5, 1.42, 4.4],
		"text": "I have not put it in the book. I do not know the column.\n\nForty people will get up this morning and not know what it is that they have not got to do."},
	{"kind": "look", "id": "burn", "name": "A burn", "say": "Look at the burn", "sub": "Off the edge of the Sultan's border", "p": Vector3(2.75, 1.0, 2.55), "toward": Vector3(1.81, 0.95, 2.55), "reach": 1.7, "box": [1.68, 0.82, 2.40, 1.95, 1.62, 2.70],
		"text": "This is where we are. He leaned over with a candle, the first week, to see where the valley was, and says that it is the best piece of map-making he ever did.\n\nThe needle in it is the end of a sword. He does not say whose. It is the only one with nothing written on its rag."},
	{"kind": "look", "id": "chair", "name": "The great seat", "say": "Look at him", "sub": "He has not turned round", "p": Vector3(-3.35, 1.3, 4.55), "toward": Vector3(-3.84, 1.3, 3.61), "reach": 2.2, "view": true, "till": "s9.sits", "box": [-5.25, 0.0, 2.35, -2.68, 2.85, 5.05],
		"text": "It is a coat on a lath, and his other turban. A lamp stands before it with a tin round it, so that he falls on the silk, and that is what one sees from the door.\n\nEight of them sit at this table on *Sanḍē* and speak to it, and in eleven years nobody has asked it to say something. They tell one another afterwards what it thought."},
	{"kind": "look", "id": "stool", "name": "A stool by the door", "say": "Look at the stool", "sub": "Behind the door, when it is open", "p": Vector3(-6.2, 0.7, 5.05), "reach": 1.6, "box": [-6.75, 0.0, 4.55, -6.25, 0.5, 5.1],
		"text": "From here one hears everything and can see eight pairs of hands.\n\nNobody has ever lowered his voice for a man with a dustpan."},
	{"kind": "look", "id": "worn", "name": "The edge of the table", "say": "Look at the lacquer", "sub": "Rubbed through, where somebody leans", "p": Vector3(-0.55, 0.95, 0.35), "toward": Vector3(-0.55, 0.80, 0.72), "reach": 1.6, "plate": [-0.80, 0.806, 0.60, -0.30, 0.82],
		"text": "White on the outside, then violet, blue, turquoise, green, gold, saffron, crimson. Eight coats, each let dry for a month. In the pot the last one was black, and so it is, until somebody has leaned on it for a few years.\n\nThey have a sermon on this that takes four hours. I like the table better."},
	{"kind": "look", "id": "floor", "name": "The floor", "say": "Look at the floor", "sub": "It is black where nobody goes", "p": Vector3(-5.55, 0.9, 1.35), "toward": Vector3(-5.70, 0.0, 2.10), "reach": 1.7, "plate": [-6.30, 0.012, 1.50, -5.20, 2.80],
		"text": "It was laid in the year he came: eight coats, and the black. Nobody has touched it since.\n\nSomebody goes from the pallet to the table, nine times round it, to the window, and then to the stool by the door. It goes behind the silk. Nobody has ever gone to the seat. It has been there for anybody to read for eleven years, and eight people walk on it every *Sanḍē*."},
	{"kind": "read", "id": "week", "name": "Seven boards", "say": "Read the week", "sub": "A bone counter to a man, a black one to a horse", "p": Vector3(0.0, 1.5, 6.0), "toward": Vector3(0, 1.5, 6.9), "reach": 2.2, "box": [-4.7, 0.55, 6.72, 4.7, 2.75, 6.9], "title": "The week", "hand": true,
		"pages": ["**Sanḍē.** The Turning, at the going down of the light. He sits, they look at him. Two hours after: *the great one* goes out. Twelve by the gate with their beasts, six by the ropes.\n\n**Manḍē.** The tea people, after dark, with mules. They may stay in the garden until late. They are to be counted when they leave.",
			"**Ṭyūsḍē.** The great one comes home before it is light. It is weighed in the lower court, then written down, and only then may anybody be pleased. Meat at noon. At night the man who buys.\n\n**Vensḍē.** Dyeing. Nobody is to wear anything he likes. After dark *the small one*, eight, on foot, by the rock.",
			"**Tarsḍē.** The small one comes home. In the afternoon the Kindnesses, before everybody. At night, by the other stair, whoever comes from the Palace. They are never here on the same night, and they are always told that they are the only one.\n\n**Firaiḍē.** Market in the lower court. Bring back what is asked for by name.",
			"**Sa'arḍē.** Those for the road go down as pilgrims before it is light, and take nothing with them but their manners. The Sixth is collected from seven to six. No bell, no talk.\n\nHe goes out by himself today, and sweeps the stair."],
		"note": "It is set on *Sanḍē* night and it has been kept, all but twice."},
	{"kind": "look", "id": "gap", "name": "A line of brass", "say": "Look at the line", "sub": "As wide as a finger, all round, a hand from the wall", "p": Vector3(-6.2, 1.0, 0.2), "toward": Vector3(-6.75, 0.0, 0.2), "reach": 1.7, "plate": [-6.80, 0.014, -0.8, -6.70, 1.2],
		"text": "There is a crack beside it as wide as a coin is thick, and under the crack is the white room. Everything that is said down there comes up with the warm air.\n\nHe says that a man who means to sit in the dark had better know what he is sitting on."},
	{"kind": "look", "id": "feet", "name": "A lamp at one's feet", "say": "Look under the table", "sub": "Eight of them, one to a place", "p": Vector3(-0.62, 0.9, 5.35), "toward": Vector3(-0.55, 0.30, 4.44), "reach": 1.9, "box": [-0.68, 0.10, 4.24, -0.42, 0.50, 4.48],
		"text": "He has told me what they are for, so I suppose that it is no secret. A man who lies looks one in the eyes. He cannot keep his toes still.\n\nThey think that it is for the draught.\n\nThere is a ninth, before the great seat. I have never been asked to fill it."},
	{"kind": "look", "id": "coats", "name": "A cut in the wall", "say": "Look at the wall", "sub": "Round every board, as broad as a hand", "p": Vector3(-6.15, 1.2, 3.93), "toward": Vector3(-6.87, 0.64, 3.93), "reach": 1.6, "box": [-6.9, 0.24, 3.38, -6.845, 1.04, 4.49],
		"text": "It goes down through the black, and the eight under the black, to the wood.\n\nThat was a kitchen knife, one winter, in the hands of somebody who had been told that it was black all the way through. He does not say who. The knife is back in the kitchen."},
	{"kind": "look", "id": "wheel", "name": "The wheel", "say": "Look at the wheel", "sub": "Iron. It took two of them to hang it", "p": Vector3(1.5, 1.7, -0.7), "toward": Vector3(1.5, 3.1, -1.6), "reach": 2.0, "view": true, "box": [0.35, 1.95, -1.6, 2.65, 4.25, -1.4],
		"text": "Eight spokes, and it goes round against the hand. The ninth is a sword, and does not go round.\n\nPeople see a threat in it. If one has been right down to the bottom of the house, one sees a drawing of a pump."},
	{"kind": "look", "id": "state", "name": "The state bed", "say": "Look at the bed", "sub": "From the Sultan's progress to Gihon", "p": Vector3(-2.65, 1.1, -3.2), "toward": Vector3(-2.65, 0.8, -5.4), "reach": 2.1, "box": [-4.25, 0.0, -6.8, -1.05, 1.1, -4.1],
		"text": "*No. 88. Bed, state.* It took fourteen mules, and the last of them has never been the same.\n\nIt had posts. The ceiling did not agree with them. Nobody has slept in it; it has been sat on twice, by people in a hurry."},
	{"kind": "look", "id": "racks", "name": "An iron rack", "say": "Look at the corner", "sub": "Toothed, and greased", "p": Vector3(-6.2, 1.3, -2.95), "reach": 1.6, "box": [-6.98, 0.0, -2.85, -6.45, 5.95, -2.05],
		"text": "One in each corner, from the floor to the ceiling, and at the height of my chest a stop with a leather on it.\n\nThe leather is worn. Somebody has cut a small notch beside it, and the word for *sitting*."},
	{"kind": "look", "id": "pallet", "name": "A novice's pallet", "say": "Look at the pallet", "sub": "Straw, and a coat for a blanket", "p": Vector3(4.55, 0.6, -5.2), "reach": 1.7, "box": [4.35, 0.0, -6.8, 5.35, 0.30, -4.9],
		"text": "It is the one he was given on his first night in his own Order, when he was nine. He took it with him when they put him out. It was the only thing they did not ask to have back.\n\nThere is a brick under one end, for his back."},
	{"kind": "look", "id": "mask", "name": "A mask on its stand", "say": "Look at the mask", "sub": "Black, broken once, and mended with gilt", "p": Vector3(3.55, 1.25, -5.9), "toward": Vector3(3.2, 1.25, -6.6), "reach": 1.7, "till": "mask.his", "box": [2.9, 0.95, -6.75, 3.5, 1.65, -6.3],
		"text": "There is no number.\n\nI asked him in my second winter whose it was, and he went on sweeping. In my third I asked him whether it should be in the book. He said that he left that to me. So I know, and he knows that I know, and it is the one false entry I have ever made: I have it down as *lost*."},
	{"kind": "look", "id": "broom9", "name": "A broom", "say": "Look at the broom", "sub": "It leans where the mask can see it", "p": Vector3(3.75, 1.0, -6.0), "reach": 1.5, "box": [3.48, 0.0, -6.75, 3.80, 1.65, -6.4],
		"text": "The ninth. He sharpens the ends, for the corners.\n\nSix days he is nobody, and on the seventh he is everybody's. I have asked him which is the disguise."},
	{"kind": "look", "id": "slit", "name": "A window", "say": "Look out", "sub": "The only one in the house without a shutter", "p": Vector3(3.85, 1.6, -6.2), "toward": Vector3(3.85, 1.6, -8.0), "reach": 1.6, "view": true, "box": [3.55, 1.05, -7.2, 4.15, 2.25, -6.85],
		"text": "One mountain, exactly in the middle.\n\nIt is the one that the monks of the Violet Storm look at when they are told to look at nothing."},
	{"kind": "look", "id": "prism", "name": "The prism", "say": "Look at the prism", "sub": "Glass, as long as a child, and older than glass", "p": Vector3(1.05, 8.35, -1.05), "toward": Vector3(0, 8.68, 0), "reach": 1.9, "view": true, "till": "prism.taken", "box": [-0.21, 8.50, -0.53, 0.21, 9.12, 0.53],
		"text": "*No. 2,311. Prism, from the lantern of the Rainbow Temple.* Six Shadows, one night without a moon. There is one of cut glass in its place, and the monks say that the colours have been rather tired this year.\n\nIt ought to weigh as much as two men. It weighs as much as the child. The Ancients made it, and not for monks: it is one of nine, and the other eight are at the bottom of this house."},
	{"kind": "look", "id": "board", "name": "A black board", "say": "Look at the board", "sub": "In the west, where the colours fall", "p": Vector3(-2.35, 8.0, -0.45), "toward": Vector3(-2.77, 7.8, 0.0), "reach": 1.7, "box": [-2.90, 6.94, -0.97, -2.70, 8.52, 0.97],
		"text": "They come soon after six, when the sun finds the notch in the hills, and they stay for half an hour. Crimson is on top.\n\nAbove the crimson there is nothing. He holds his hand there. He made me do it too, the first year. It is black, and it is warm. That is all they teach in this house, and it is the only part of it that I have tested."},
	{"kind": "look", "id": "cuts", "name": "The last rail", "say": "Look at the rail", "sub": "Somebody has cut into it, in eights", "p": Vector3(0.25, 7.42, 10.55), "toward": Vector3(0.1, 7.42, 10.7), "reach": 1.5, "box": [-0.60, 7.40, 10.63, 0.60, 7.462, 10.73],
		"text": "Eighty-six. There are as many empty places in the wall downstairs (my *No. 87*).\n\nI have never seen anybody cut one. There are never any chips under it, either."},
	{"kind": "look", "id": "bench", "name": "A bench", "say": "Look at the bench", "sub": "Two places are worn in it", "p": Vector3(-1.5, 7.6, -1.6), "reach": 1.7, "box": [-2.65, 6.49, -2.65, -0.95, 7.1, -0.95],
		"text": "He brings me up here once a year, on the day I came. We look at the morning. Neither of us says anything about it.\n\nIt is one hundred and four steps down to the gate from the yard, and it has never been locked. I should have liked to write that somewhere."},
]
const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"mask": ["Mask"],
	"put on the mask": ["Mask"],
	"take": ["Prism"],
	"turn": ["Prism", "Cradle"],
	"prism": ["Prism", "Cradle"],
	"hang": ["Cradle"],
	"open the shutters": ["EastL", "EastR"],
	"take out a pin": ["CookPin"],
}

const HINTS := {
	"Open the shutters": {"sub": "There is a line of light under them", "name": "The east window"},
	"Lift the lid": {"sub": "It is not locked. That should have told one something", "name": "The chest at its foot"},
	"Sit down on the bed": {"sub": "Quickly", "name": "The state bed"},
	"Put on the mask": {"name": "The Shadow Abbot's mask", "sub": "It is warm inside"},
	"Take down the prism": {"name": "The prism of the Rainbow Temple", "sub": "It weighs as much as a child"},
	"Turn the prism": {"name": "The prism of the Rainbow Temple", "sub": "The colours go round with it"},
	"Hold a hand above the crimson": {"name": "A black board", "sub": "There is nothing there"},
	"Take out a pin": {"name": "One of forty", "sub": "The under-cook at Gihon, by the thread on it"},
	"Read the last page": {"name": "The Left-hand Book", "sub": "The ink is wet"},
	"Look down": {"name": "The way you came", "sub": "Seventy metres. The rail has been tried", "view": true, "box": [-2.2, 1.5, 11.2, 1.4, 7.3, 14.0]},
}
const LIES := [
	["unworn", 2.620, 0.750, -5.020, 20.0, "On the shelf over his bed, by itself", 1],
	["cup", 2.600, 0.750, -5.300, 0.0, "The ninth. There is a hair in the glaze", 1],
	["cord", 2.480, 0.750, -4.840, 0.0, "His own, from when he had eight colours", 1],
	["qud", 0.300, 0.500, 6.830, 10.0, "Under Vensḍē. Somebody's stake", 3],
	["candle", -8.980, 1.310, 6.600, 0.0, "", 2],
	["scarf", -2.470, 0.801, 3.500, 104.0, "Folded, by his right hand. It smells of juniper", 1],
	["incense", 3.05, 0.815, -6.52, 0.0, "", 2],
	["splinter", -0.550, 6.500, 1.620, 0.0, "A chip of it", 1],
]


static func materials(m: Object) -> void:
	Abbot.materials(m)
	var land := ShaderMaterial.new()      # (four sands)
	land.shader = load("res://black_ninth/shaders/bn_relief.gdshader")
	m.call("add", "relief9", {"mat": land, "gi": Color(0.27, 0.21, 0.15)})
	BnMats.variant(m, "n.brz", "n.brass9", {"tint": "d9b169", "gain": 1.25, "metal": 0.8, "rough_mul": 0.45, "rough_add": 0.10})      # brass that somebody wipes
	BnMats.variant(m, "n.brz", "n.red9", {"tint": "ff2414", "gain": 1.5, "sat": 0.0, "metal": 0.0, "rough_mul": 1.0, "rough_add": 0.3})      # red thread, waxed
	BnMats.variant(m, "n.lac", "n.lac9", {"gain": 2.5, "rough_mul": 0.80})      # (the same black, where a lamp is meant to find it)
	BnMats.variant(m, "f.board", "f.scrub9", {"tint": "a8937a", "gain": 1.05, "rough_mul": 1.0, "rough_add": 0.18})      # the one pale floor in the house: whoever keeps his brooms in here also uses them here
	_coats(m)
	var dawn := ShaderMaterial.new()
	dawn.shader = load("res://black_ninth/shaders/bn_dawn.gdshader")
	m.call("add", "dawn9", {"mat": dawn, "cast": false, "lit": 1.0, "gi": Color(0, 0, 0)})
	var wide := dawn.duplicate() as ShaderMaterial
	m.call("add", "dawn9w", {"mat": wide, "cast": false, "lit": 1.0, "gi": Color(0, 0, 0)})
	var glass := ShaderMaterial.new()
	glass.shader = load("res://black_ninth/shaders/bn_crystal.gdshader")
	m.call("add", "crystal9", {"mat": glass, "cast": false, "lit": 1.0, "gi": Color(0.05, 0.05, 0.05)})
	var hue := PackedVector3Array()
	for h: String in EIGHT:
		var c: Color = BnPlan.HUES[h][1]
		hue.append(Vector3(c.r, c.g, c.b))
	for q: Array in [["fan9", 1.0], ["bands9", 0.0]]:      # (what the glass throws: through the air, and on the board)
		var f := ShaderMaterial.new()
		f.shader = load("res://black_ninth/shaders/bn_fan.gdshader")
		f.set_shader_parameter("air", q[1])
		f.set_shader_parameter("hue", hue)
		f.set_shader_parameter("lo", Vector3(LEDGE, -1.52, -0.75))
		f.set_shader_parameter("hi", Vector3(-0.07, 0.05, 0.75))
		f.set_shader_parameter("k", 0.0)
		m.call("add", q[0], {"mat": f, "cast": false, "lit": 1.0, "gi": Color(0, 0, 0)})


## the floor: black over eight coats of colour, and walked through where he goes (tools/make_coats.py, shaders/bn_coats.gdshader)
static func _coats(m: Object) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_coats.gdshader")
	for q: Array in [["lac", "wood.lacquer.black", "albedo"], ["lac_r", "wood.lacquer.black", "roughness"], ["wood", "wood.timber", "albedo"], ["wood_n", "wood.timber", "normal"]]:
		s.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	var b := FileAccess.get_file_as_bytes("res://black_ninth/tex/coats9.wear")
	var hd := b.slice(0, 8).to_float32_array()
	s.set_shader_parameter("wear", ImageTexture.create_from_image(Image.create_from_data(int(hd[0]), int(hd[1]), false, Image.FORMAT_RH, b.slice(8))))
	var c := PackedVector3Array()
	for j in 8:
		c.append(BnMats.hue(EIGHT[7 - j]) * 0.72)      # (trodden dirt)
	s.set_shader_parameter("coat", c)
	m.call("add", "f.black9", {"mat": s, "gi": Color(0.05, 0.045, 0.045)})
	var t := ShaderMaterial.new()
	t.shader = load("res://black_ninth/shaders/bn_cut.gdshader")
	t.set_shader_parameter("lac_r", m.call("tex", "wood.lacquer.black", "roughness"))
	var d := PackedVector3Array()
	for j in 8:
		d.append(BnMats.hue(EIGHT[7 - j]) * 1.15)
	t.set_shader_parameter("coat", d)
	m.call("add", "cut9", {"mat": t, "gi": Color(0.16, 0.12, 0.10)})


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, 6.41, -60.0), Vector3(60.0, 60.0, 60.0)), Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(-7.2, 6.41, 60.0)), Kit.span(Vector3(-7.2, -60.0, -60.0), Vector3(60.0, 6.41, 60.0))]      # (the crown, the broom cupboard, and the black room with the bed and the cell)
	z.set_meta("start", [Vector3(-6.0, 0.1, 6.35), -64.0])
	_cupboard(z, k)
	_hall(z, k)
	_table(z, k)
	_council(z, k)
	_week(z, k)
	_window(z, k)
	_ceiling(k)
	_bed(z, k)
	_cell(z, k)
	_crown(z, k)
	_light(z, k)


# ------------------------------------------------------------------ the way in: a cupboard
static func _cupboard(z: Node3D, k: Kit) -> void:
	var x0 := -9.2
	var x1 := -7.5
	k.flat("f.scrub9", rect(x0 - 0.1, 5.78, x1 + 0.1, 8.7), 0.0)
	k.sol_floor(rect(x0 - 0.2, 5.70, x1 + 0.1, 8.8), 0.0, 0.4)
	var o := {"at": V(-8.35, 7.2), "revkey": "n.beam"}
	k.wall("n.plank", V(x0, 5.8), V(x1, 5.8), 0.14, 0.0, 2.9, [{"s": 0.55, "w": 1.06, "h": 2.2, "nosill": true}], o)
	k.wall("n.plank", V(x0, 5.8), V(x0, 8.6), 0.2, 0.0, 2.9, [], o)
	k.wall("n.plank", V(x0, 8.6), V(x1, 8.6), 0.2, 0.0, 2.9, [], o)
	k.wall("n.plank", V(x1, 5.8), V(x1, 8.6), 0.3, 0.0, 2.9, [{"s": 0.55, "w": 1.0, "h": 2.2, "nosill": true, "deep": 0.004}], o)      # (the hall's wall lines the doorway)
	k.flat("n.plank", rect(x0 - 0.05, 5.75, x1 + 0.05, 8.65), 2.8, false)
	for zz: float in [6.95, 7.9]:
		k.bx("n.beam", x0, 2.62, zz - 0.07, x1, 2.80, zz + 0.07, 0.01, "t")
	# eight brooms, worn shorter and shorter, and a peg for the ninth
	k.bx("n.beam", x0 + 0.05, 1.44, 8.54, x1 - 0.05, 1.52, 8.6, 0.005, "s")
	for j in 8:
		var x := x0 + 0.20 + 0.165 * j
		var worn := 1.0 - 0.012 * (7 - j)
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.07) * Basis(Vector3.BACK, 0.03 * sin(j * 2.1)), W(x, 0.0, 8.44)))
		var top := 1.62 * worn
		k.lathe("n.pale", PackedVector2Array([V(0.0, 0.30), V(0.015, 0.30), V(0.0135, top - 0.05), V(0.015, top - 0.02), V(0.0, top)]), 8)
		var l := 0.34 - 0.036 * j      # what is left of the brush
		for e in 9:
			var a := TAU * e / 9.0
			var rr := 0.012 + 0.03 * l / 0.34
			k.tube("n.reed", PackedVector3Array([W(cos(a) * 0.012, 0.36, sin(a) * 0.012), W(cos(a) * rr * 0.8, 0.34 - l * 0.5, sin(a) * rr * 0.6), W(cos(a) * rr * 1.5, 0.34 - l, sin(a) * rr)]), PackedFloat32Array([0.006, 0.007, 0.003]), 4)
		k.lathe("n.ropek", PackedVector2Array([V(0.021, 0.30), V(0.026, 0.32), V(0.026, 0.37), V(0.018, 0.39)]), 9)
		k.pop()
		k.bx("n.iron", x - 0.004, 1.50, 8.49, x + 0.004, 1.512, 8.56, 0.0)
	# a shelf with what one needs for floors: rags, a crock of soap, oil, a bucket under it
	k.bx("n.plank", x0, 1.28, 6.30, x0 + 0.26, 1.31, 7.62, 0.005)
	k.sol_box(x0, 1.20, 6.28, x0 + 0.30, 1.62, 7.64)
	for j in 3:
		k.lathe_at("n.brz", V(x0 + 0.13, 6.86 + 0.24 * j), PackedVector2Array([V(0.0, 1.31), V(0.060 - 0.008 * j, 1.31), V(0.072 - 0.010 * j, 1.38), V(0.045, 1.45 + 0.03 * j), V(0.028, 1.48 + 0.03 * j), V(0.034, 1.50 + 0.03 * j)]), 14)
	for j in 4:
		k.bx("c.wool" if j % 2 else "c.sack", x0 + 0.03, 1.31 + 0.022 * j, 7.36, x0 + 0.22 - 0.012 * j, 1.331 + 0.022 * j, 7.58, 0.008, "b")
	k.lathe_at("n.pale", V(x0 + 0.24, 7.2), PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.165, 0.29), V(0.165, 0.29), V(0.150, 0.29), V(0.12, 0.02), V(0.0, 0.02)]), 18)
	k.lathe_at("water", V(x0 + 0.24, 7.2), PackedVector2Array([V(0.142, 0.20), V(0.0, 0.20)]), 18)
	for y: float in [0.07, 0.22]:
		k.lathe_at("n.iron", V(x0 + 0.24, 7.2), PackedVector2Array([V(0.139 + 0.09 * y, y), V(0.147 + 0.09 * y, y + 0.012), V(0.142 + 0.09 * y, y + 0.024)]), 18)
	k.sol_box(x0, 0.0, 7.0, x0 + 0.42, 0.3, 7.4)
	# his working coat, undyed, on a nail across from the lamp
	k.put(Beds.hung(k, "c.sack"), k.at(W(x1 - 0.035, 1.92, 7.62), -PI * 0.5))
	O.light_butter(k, W(x0 + 0.13, 1.31, 6.42), 0.0, 1.1)
	z.call("lights_too", z.call("omni", W(x0 + 0.34, 1.62, 6.46), FIRE, 1.3, 4.2, {"shadow": true, "cube": true, "casts": Kit.STANDS, "fog": 0.2, "spec": 0.12, "att": 1.0}), ["s8"])
	# (a board inside the wall to the black room, which only this lamp's shadow knows, and that of the one over the white room's stair: they shone into it through planks and lacquer)
	if not k.has_part("blindante"):
		var bl := k.part("blindante", 0.0)
		bl.bx("n.tar", -7.17, 0.0, -2.0, -6.93, 5.8, 5.83)
		bl.bx("n.tar", -7.17, 2.21, 5.83, -6.93, 5.8, 6.87)
		bl.bx("n.tar", -7.17, 0.0, 6.87, -6.93, 5.8, 7.6)
		k.stands("blindante")
		k.put("blindante", Transform3D.IDENTITY)
	# the door: planks on this side, lacquer on that
	k.flat("f.black9", rect(-7.62, 5.85, -6.88, 6.85), 0.004)
	k.sol_floor(rect(-7.7, 5.75, -6.8, 6.95), 0.0, 0.4)
	for s: float in [-1.0, 1.0]:
		k.sol_box(-7.5, 0.0, 6.35 + minf(s * 0.5, s * 0.8), -6.9, 2.2, 6.35 + maxf(s * 0.5, s * 0.8))
	P.pivot(z, "Cupboard", Transform3D(Basis(Vector3.UP, PI * 0.5), W(-6.98, 0.004, 6.35)), 0.99, 2.188, func(q: Kit, side: int) -> void:
		q.bx("n.lac" if side == 0 else "n.plank", -0.49, 0.0, -0.02, 0.49, 2.188, 0.0, 0.0, "n")
		if side == 1:
			for y: float in [0.45, 1.70]:
				q.bx("n.beam", -0.42, y - 0.05, 0.0, 0.42, y + 0.05, 0.028, 0.004, "n")
			q.bx("n.iron", 0.30, 1.02, 0.0, 0.34, 1.20, 0.035, 0.003, "n"), {"prompt": "Push the panel", "back": "Open the cupboard", "name": "A panel that gives", "sub": "There is a stool behind it. That is not for hiding things", "stands": true})


# ------------------------------------------------------------------ the hall: black, and eight coats deep
static func _hall(z: Node3D, k: Kit) -> void:
	k.flat("f.black9", rect(-7.15, -2.20, 7.15, 7.15), 0.0)
	k.sol_floor(rect(-7.2, -1.9, 7.2, 7.2), 0.0, 0.45)
	var o := {"at": V(0, 2.65), "revkey": "n.lac"}
	k.wall("n.lac", V(-HALF, Z0), V(-HALF, HALF), 0.6, 0.0, H + 0.1, [{"s": 6.35 - Z0, "w": 1.0, "h": 2.2, "nosill": true}], o)
	k.wall("n.lac", V(-HALF, HALF), V(HALF, HALF), 0.4, 0.0, H + 0.1, [], o)
	k.wall("n.lac", V(HALF, Z0), V(HALF, HALF), 0.5, 0.0, H + 0.1, [{"s": -1.0 - Z0, "w": 0.96, "h": 2.1, "nosill": true}, {"s": TABLE.y - Z0, "w": 2.2, "h": 2.5, "y": 0.95}], o)
	k.wall("n.lac", V(-HALF, Z0), V(HALF, Z0), 0.6, 0.0, H + 0.1, [{"s": HALF + BED.x, "w": 3.0, "h": 3.6, "nosill": true, "head": "step", "n": 4}, {"s": HALF + 4.6, "w": 0.95, "h": 2.1, "nosill": true}], {"at": V(0, 2.65), "revkey": "n.lac", "back": true, "backkey": "n.lac"})
	for s: float in [-1.0, 1.0]:      # (that way narrows in steps from above one's knee: its body too, or one's head goes into the wall)
		k.sol_box(BED.x + minf(s * 1.5, s * 1.2), 0.90, Z0 - 0.6, BED.x + maxf(s * 1.5, s * 1.2), 3.6, Z0)
		k.sol_box(BED.x + minf(s * 1.2, s * 0.9), 1.575, Z0 - 0.6, BED.x + maxf(s * 1.2, s * 0.9), 3.6, Z0)
	# panels: [from a, along b, breaks]; all of it lacquer, and a hair of gilt high up, where nobody can lean on it
	_panels(k, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF)), 8.5, [[0.0, 1.12]])
	_panels(k, Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), 13.8, [[1.9, 11.9]])
	_panels(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, Z0)), 8.5, [[0.05, 1.15], [2.85, 5.65]])
	_panels(k, Transform3D(Basis.IDENTITY, W(-HALF, 0, Z0)), 13.8, [[2.55, 5.95], [6.9, 9.9], [10.85, 12.15]])
	# a hand from the walls, all round, a line of brass as wide as a finger: it shows one the lamp, and with that where the floor is. Beside it is a crack
	_gap(k, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF)), 1.16, 8.40)
	_gap(k, Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), 0.20, 13.60)
	_gap(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, Z0)), 1.20, 8.30)
	_gap(k, Transform3D(Basis.IDENTITY, W(-HALF, 0, Z0)), 0.10, 2.50)
	_gap(k, Transform3D(Basis.IDENTITY, W(-HALF, 0, Z0)), 6.00, 10.80)
	# the wheel, on the north wall between the two doors
	k.push(k.at(W(1.5, 3.1, Z0 + 0.07)))
	O.wheel(k, 1.02, {"thick": 0.05, "rim": "n.iron", "spoke": "n.iron", "iron": "n.iron2"})
	k.pop()
	# the end of the house's own stair: a panel in the east wall
	var g := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, -1.0))
	k.push(g)
	for s: float in [-1.0, 1.0]:      # (boards with a back to them: from the stair one looks past their ends)
		k.bx("n.tar", minf(s * 0.475, s * 0.51), 0.0, -1.42, maxf(s * 0.475, s * 0.51), 2.135, -0.49, 0.0, "bs")
		k.sol_box(minf(s * 0.475, s * 0.8), 0.0, -1.42, maxf(s * 0.475, s * 0.8), 2.1, -0.1)
	k.bx("n.tar", -0.475, 2.1, -1.42, 0.475, 2.135, -0.49, 0.0, "ews")
	k.flat("f.boardk", PackedVector2Array([V(-0.475, -1.5), V(0.475, -1.5), V(0.475, 0.0), V(-0.475, 0.0)]), 0.004)
	k.sol_box(-0.8, -0.4, -1.6, 0.8, 0.0, 0.05)
	k.pop()
	P.pivot(z, "House", g * Transform3D(Basis.IDENTITY, W(0, 0.004, -0.08)), 0.94, 2.088, func(q: Kit, side: int) -> void:
		q.bx("n.lac" if side == 0 else "n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n"), {"prompt": "Push the wall", "back": "Push the panel", "name": "The wall gives", "sub": "It is the end of the other stair"})


## a line of brass along a wall, let into the floor; and beside it a crack as wide as a coin is thick, over the room below
static func _gap(k: Kit, xf: Transform3D, x0: float, x1: float) -> void:
	k.push(xf)
	k.bx("n.brass9", x0, 0.0, 0.150, x1, 0.0035, 0.161, 0.0, "b")
	k.quad("n.felt", W(x0, 0.003, 0.1495), W(x1, 0.003, 0.1495), W(x1, 0.003, 0.1420), W(x0, 0.003, 0.1420), Vector3.UP)
	k.pop()


static func _panels(k: Kit, xf: Transform3D, L: float, cut: Array) -> void:
	k.push(xf)
	var runs: Array = [V(0.0, L)]
	for c: Array in cut:
		var next: Array = []
		for r: Vector2 in runs:
			if c[1] <= r.x or c[0] >= r.y:
				next.append(r)
				continue
			if float(c[0]) - r.x > 0.12:
				next.append(V(r.x, c[0]))
			if r.y - float(c[1]) > 0.12:
				next.append(V(c[1], r.y))
		runs = next
	k.bx("n.lac", 0.0, H - 0.62, 0.0, L, H - 0.50, 0.10, 0.012, "n")
	k.bx("n.giltb", 0.0, H - 0.635, 0.0, L, H - 0.62, 0.07, 0.0, "n")
	for r: Vector2 in runs:
		k.bx("n.bas", r.x, 0.0, 0.0, r.y, 0.16, 0.06, 0.010, "nb")
		var n := maxi(1, int(roundf((r.y - r.x) / 1.25)))
		var w := (r.y - r.x) / n
		for j in n:
			var x := r.x + w * j
			for q: Array in [[x + 0.02, x + 0.10], [x + w - 0.10, x + w - 0.02]]:
				k.bx("n.lac", q[0], 0.16, 0.0, q[1], H - 0.62, 0.045, 0.010, "nb")
			for y: float in [0.16, 1.02, H - 0.74]:
				k.bx("n.lac", x + 0.10, y, 0.0, x + w - 0.10, y + 0.10, 0.040, 0.008, "n")
			for q: Array in [[0.26, 1.02], [1.12, H - 0.74]]:
				_cut(k, V(x + 0.10, q[0]), V(x + w - 0.10, q[1]), 0.0)
	k.pop()


## ONE FIELD OF BLACK LACQUER, an inch thick, and round it a groove as broad as a hand, cut at a slant from both sides, down to the wood: what black is made of
## (a: its lower left corner, b: its upper right one; z0: what it is laid on)
static func _cut(k: Kit, a: Vector2, b: Vector2, z0: float, g := 0.042, rim_too := false) -> void:
	var rim := [V(a.x, a.y), V(b.x, a.y), V(b.x, b.y), V(a.x, b.y)]
	var at := func(j: int, inset: float, h: float) -> Vector3:
		var c: Vector2 = rim[j % 4]
		var sx := 1.0 if j % 4 in [0, 3] else -1.0
		var sy := 1.0 if j % 4 in [0, 1] else -1.0
		return W(c.x + sx * inset, c.y + sy * inset, z0 + h)
	var into := [Vector3.UP, Vector3.LEFT, Vector3.DOWN, Vector3.RIGHT]
	for j in 4:
		var n: Vector3 = into[j]
		var p0: Vector3 = at.call(j, 0.0, 0.040)      # down ...
		var p1: Vector3 = at.call(j + 1, 0.0, 0.040)
		var q0: Vector3 = at.call(j, g, 0.006)
		var q1: Vector3 = at.call(j + 1, g, 0.006)
		k.panel("cut9", p0, p1, q1, q0, (n * 0.034 + Vector3.BACK * g).normalized())
		if rim_too:      # (it stands out by itself: its own four sides)
			k.quad("n.lac9", p0, p1, W(p1.x, p1.y, 0.0), W(p0.x, p0.y, 0.0), -n)
		p0 = at.call(j, g * 2.0, 0.038)      # ... and up again
		p1 = at.call(j + 1, g * 2.0, 0.038)
		k.panel("cut9", p1, p0, q0, q1, (n * -0.032 + Vector3.BACK * g).normalized())
	k.quad("n.lac9", at.call(0, g * 2.0, 0.038), at.call(1, g * 2.0, 0.038), at.call(2, g * 2.0, 0.038), at.call(3, g * 2.0, 0.038), Vector3.BACK)


## lacquer rubbed through by somebody's hand: seven rings of colour and the wood (flat, y up, on the kit's floor)
static func _worn(k: Kit, r: float, seed: int, squash := 0.55) -> void:
	var outline := func(t: float) -> PackedVector2Array:
		var p := PackedVector2Array()
		for j in 28:
			var a := TAU * j / 28.0
			var q := r * t * (1.0 + 0.10 * sin(a * 3.0 + seed) * t + 0.07 * sin(a * 5.0 + seed * 2.3))
			p.append(V(cos(a) * q, sin(a) * q * squash))
		return p
	var out: PackedVector2Array = outline.call(1.0)
	for j in 8:
		var inn: PackedVector2Array = outline.call(1.0 - 0.093 * (j + 1))
		k.band("l." + str(EIGHT[7 - j]), out, inn, 0.0012, true)
		out = inn
	k.flat("n.pale", out, 0.0012)


# ------------------------------------------------------------------ the country
static func _land() -> Dictionary:
	var b := FileAccess.get_file_as_bytes("res://black_ninth/tex/sultanate.rel")
	var hd := b.slice(0, 8).to_float32_array()
	var nx := int(hd[0])
	var ny := int(hd[1])
	var im := Image.create_from_data(nx, ny, false, Image.FORMAT_RGBH, b.slice(8))      # (as it is drawn: how high, its water's level or 0, how deep in a hollow)
	im.convert(Image.FORMAT_RGBF)
	var f := im.get_data().to_float32_array()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://black_ninth/tex/sultanate.json"))
	return {"nx": nx, "ny": ny, "f": f, "d": d}


## how high the country lies at a place on it (-0.5 to 0.5 both ways), over the table room's floor; its lakes count as land
static func _at(g: Dictionary, u: float, v: float) -> float:
	var nx: int = g["nx"]
	var ny: int = g["ny"]
	var f: PackedFloat32Array = g["f"]
	var x := clampf((u + 0.5) * (nx - 1), 0.0, nx - 1.001)
	var y := clampf((v + 0.5) * (ny - 1), 0.0, ny - 1.001)
	var i := int(x)
	var j := int(y)
	var q := func(a: int, b: int) -> float:
		var o := (b * nx + a) * 3
		return maxf(f[o], f[o + 1])
	return LOW + TALL * lerpf(lerpf(q.call(i, j), q.call(i + 1, j), x - i), lerpf(q.call(i, j + 1), q.call(i + 1, j + 1), x - i), y - j)


static func _table(z: Node3D, k: Kit) -> void:
	var g := _land()
	var nx: int = g["nx"]
	var ny: int = g["ny"]
	var f: PackedFloat32Array = g["f"]
	var d: Dictionary = g["d"]
	var hx := TL * 0.5
	var hz := TW * 0.5
	k.push(k.at(W(TABLE.x, 0, TABLE.y)))
	# its foot: a chest of black panels, set back, on a step; the rim a hand and a half wide
	k.bx("n.bas", -hx - 0.10, 0.0, -hz - 0.10, hx + 0.10, 0.09, hz + 0.10, 0.012, "b")
	_foot(z, k, hx, hz)
	var o0 := rect(-hx - RIM, -hz - RIM, hx + RIM, hz + RIM)
	var i0 := rect(-hx, -hz, hx, hz)
	k.band("n.lac", o0, i0, TY)
	k.sweep("n.lac", PackedVector2Array([V(-hx - RIM, -hz - RIM), V(-hx - RIM, hz + RIM), V(hx + RIM, hz + RIM), V(hx + RIM, -hz - RIM)]), PackedVector2Array([V(0.0, 0.0), V(-0.022, -0.012), V(-0.030, -0.035), V(-0.022, -0.058), V(0.0, -0.070), V(0.05, -0.090), V(0.24, -0.100)]), TY, {"closed": true})      # (out from the path is in under the table)
	k.band("n.giltb", rect(-hx - 0.022, -hz - 0.022, hx + 0.022, hz + 0.022), rect(-hx - 0.008, -hz - 0.008, hx + 0.008, hz + 0.008), TY + 0.0026)
	for q: Array in [[W(-hx, 0, 0), W(0, 0, 1), hz, W(1, 0, 0)], [W(hx, 0, 0), W(0, 0, 1), hz, W(-1, 0, 0)], [W(0, 0, -hz), W(1, 0, 0), hx, W(0, 0, 1)], [W(0, 0, hz), W(1, 0, 0), hx, W(0, 0, -1)]]:
		var a: Vector3 = q[0]
		var t: Vector3 = q[1]
		k.quad("n.lac", a - t * float(q[2]) + W(0, LOW - 0.02, 0), a + t * float(q[2]) + W(0, LOW - 0.02, 0), a + t * float(q[2]) + W(0, TY, 0), a - t * float(q[2]) + W(0, TY, 0), q[3])
	k.sol_box(-hx - RIM, 0.0, -hz - RIM, hx + RIM, TY, hz + RIM)
	k.sol_box(-hx, TY, -hz, hx, TY + 0.22, hz)
	# where eight people lean
	for j in 8:
		var s := -1.0 if j < 4 else 1.0
		var x := -1.65 + 1.10 * (j % 4) + 0.08 * sin(j * 2.7)
		k.push(k.at(W(x, TY, s * (hz + 0.135)), 0.15 * sin(j * 1.3)))
		_worn(k, 0.13 + 0.03 * sin(j * 1.9), j * 7 + 3)
		k.pop()
	k.push(k.at(W(-hx - 0.13, TY, 0.9), PI * 0.5))
	_worn(k, 0.17, 91)
	k.pop()
	# the land
	var rows: Array = []
	for j in ny:
		var row := PackedVector3Array()
		row.resize(nx)
		var zz := (j / float(ny - 1) - 0.5) * TW
		for i in nx:
			row[i] = W((i / float(nx - 1) - 0.5) * TL, LOW + TALL * f[(j * nx + i) * 3], zz)
		rows.append(row)
	var n0: int = k.buf("relief9").v.size()
	k.sheet("relief9", rows, false, -1.0)
	var uv: PackedVector2Array = k.buf("relief9").u
	for i in nx * ny:
		uv[n0 + i] = V(f[i * 3], f[i * 3 + 2])
	k.buf("relief9").u = uv
	# where its mountains go on past the table they are sawn through, and the cut is lacquered (without it one looked under the country, into the table)
	var saw := func(a: Vector3, b: Vector3, n: Vector3) -> void:
		if maxf(a.y, b.y) > TY - 0.012:
			k.quad("n.lac", W(a.x, TY - 0.02, a.z), W(b.x, TY - 0.02, b.z), W(b.x, maxf(b.y, TY - 0.02), b.z), W(a.x, maxf(a.y, TY - 0.02), a.z), n)
	for i in nx - 1:
		saw.call((rows[0] as PackedVector3Array)[i], (rows[0] as PackedVector3Array)[i + 1], Vector3.FORWARD)
		saw.call((rows[ny - 1] as PackedVector3Array)[i], (rows[ny - 1] as PackedVector3Array)[i + 1], Vector3.BACK)
	for j in ny - 1:
		saw.call((rows[j] as PackedVector3Array)[0], (rows[j + 1] as PackedVector3Array)[0], Vector3.LEFT)
		saw.call((rows[j] as PackedVector3Array)[nx - 1], (rows[j + 1] as PackedVector3Array)[nx - 1], Vector3.RIGHT)
	# its lakes, each at its own height: black glass
	for j in ny - 1:
		for i in nx - 1:
			var c := (j * nx + i) * 3 + 1
			var lv := maxf(maxf(f[c], f[c + 3]), maxf(f[c + nx * 3], f[c + nx * 3 + 3]))
			if lv > 0.0:
				var y := LOW + TALL * lv
				var x0 := (i / float(nx - 1) - 0.5) * TL
				var x1 := ((i + 1) / float(nx - 1) - 0.5) * TL
				var z0 := (j / float(ny - 1) - 0.5) * TW
				var z1 := ((j + 1) / float(ny - 1) - 0.5) * TW
				k.quad("obs", W(x0, y, z1), W(x1, y, z1), W(x1, y, z0), W(x0, y, z0), Vector3.UP)
	# rivers in black glass, roads in ivory, the border in brass, four millimetres thick
	for r: Dictionary in d["rivers"]:
		_line(k, g, r["pts"], "obs", 0.0052 + 0.0020 * minf(float(r["order"]), 4.0), 0.0016)
	for r: Array in d["roads"]:
		_line(k, g, r, "n.bone", 0.0042, 0.0024)
	var cord := PackedVector3Array()
	for q: Array in d["border"]:
		cord.append(W(clampf(q[0], -0.497, 0.497) * TL, _at(g, q[0], q[1]) + 0.006, clampf(q[1], -0.497, 0.497) * TW))
	cord.append(cord[0])
	k.tube("n.brass9", cord, 0.0040, 6)
	# the burn that is this valley
	var hol: Array = d["hollow"]
	var bh := _at(g, hol[0], hol[1]) + 0.004
	k.push(k.at(W(float(hol[0]) * TL, bh, float(hol[1]) * TW)))
	k.lathe("n.lac", PackedVector2Array([V(0.030, 0.0012), V(0.0, 0.0012)]), 20)
	k.lathe("n.ox", PackedVector2Array([V(0.047, 0.0002), V(0.030, 0.0010)]), 20)
	# ... and in it the ninth needle, which is this house: the end of a sword, and on it a rag with nothing on it
	k.tube("n.blade2", PackedVector3Array([W(0, -0.01, 0), W(0.001, 0.20, 0), W(0.0, HOUSE - 0.012, 0)]), PackedFloat32Array([0.0016, 0.0052, 0.0066]), 8, true)
	k.lathe("n.giltb", PackedVector2Array([V(0.0074, HOUSE - 0.050), V(0.0105, HOUSE - 0.046), V(0.0105, HOUSE - 0.034), V(0.0074, HOUSE - 0.030)]), 12)
	k.ball("n.iron", W(0, HOUSE, 0), 0.013, 10)
	_rag(k, "c.black", W(0, HOUSE - 0.052, 0), W(0.86, 0, 0.51), 0.120, 0.058)
	k.pop()
	_places(k, g, d)
	k.pop()
	_pins(z, g, d)
	_pointer(k)
	# the book, on a stand at the table's head
	var at := k.at(W(-3.35, 0, 1.15), 1.15)
	k.push(at)
	var top := R.lectern(k, 0.62, 0.46)
	k.push(top)
	var m: RefCounted = z.get("mats")
	R.open_book(k, 0.52, 0.35, BnMats.page(m, "left_l", V(0.26, 0.35), 15, 71, {}), BnMats.page(m, "left_r", V(0.26, 0.35), 9, 72, {}))
	k.pop()
	# a brass arm at its side, and a flame in a cup on the end of it
	k.tube("n.brz", PackedVector3Array([W(0.36, 0.98, -0.12), W(0.42, 1.12, -0.14), W(0.36, 1.33, -0.16), W(0.22, 1.40, -0.16), W(0.16, 1.385, -0.16)]), 0.008, 7, true)
	k.lathe_at("n.brz", V(0.16, -0.16), PackedVector2Array([V(0.0, 1.375), V(0.030, 1.378), V(0.040, 1.402), V(0.036, 1.404), V(0.026, 1.386), V(0.0, 1.384)]), 14)
	k.put(O.flame(k, 0.022, 0.060, "flame"), k.at(W(0.16, 1.398, -0.16)))
	k.pop()
	var host: Node = z.get("host")
	z.call("use", at * W(0, 1.18, 0.10), "Read the last page", func(_c: Dictionary) -> bool:
		(host.get("touch").get("rd") as Object).call("read", {"title": "The Left-hand Book", "pages": last_page(host), "note": "Everything that comes into the house is written on the left. I have never had to turn the book round.", "hand": true})
		return true, {"kind": "read", "id": "last", "reach": 1.8, "toward": at * W(0, 1.12, 0.0), "box": P.boxed(at, AABB(W(-0.34, 0.95, -0.26), W(0.68, 0.32, 0.52)))})


## a rag tied to a needle by its upper corner: it hangs along `side`
static func _rag(k: Kit, key: String, at: Vector3, side: Vector3, w: float, h: float) -> void:
	var rows: Array = []
	for r in 4:
		var t := r / 3.0
		var row := PackedVector3Array()
		for c in 6:
			var u := c / 5.0
			var out := W(-side.z, 0, side.x) * (0.10 * w * sin(u * 7.0 + t * 2.0) * u)
			row.append(at + side * (w * u * (1.0 - 0.16 * t)) + out + W(0, -h * t - 0.34 * w * u * u * (1.0 - 0.5 * t), 0))
		rows.append(row)
	O.cloth(k, key, rows)


## a ribbon on the land
static func _line(k: Kit, g: Dictionary, pts: Array, key: String, w: float, up: float) -> void:
	var l := PackedVector3Array()
	var r := PackedVector3Array()
	var fine: Array = []
	for i in pts.size() - 1:
		var a := V(pts[i][0], pts[i][1])
		var b := V(pts[i + 1][0], pts[i + 1][1])
		var n := maxi(1, int(a.distance_to(b) * TL / 0.022))
		for j in n:
			fine.append(a.lerp(b, j / float(n)))
	fine.append(V(pts[-1][0], pts[-1][1]))
	for i in fine.size():
		var p: Vector2 = fine[i]
		var a: Vector2 = fine[maxi(0, i - 1)]
		var b: Vector2 = fine[mini(fine.size() - 1, i + 1)]
		var t := V((b.x - a.x) * TL, (b.y - a.y) * TW).normalized()
		var c := V(p.x * TL, p.y * TW)
		for s: float in [-1.0, 1.0]:
			var q := c + V(-t.y, t.x) * s * w * 0.5
			var h := _at(g, q.x / TL, q.y / TW) + up
			if s < 0.0:
				l.append(W(q.x, h, q.y))
			else:
				r.append(W(q.x, h, q.y))
	k.strip(key, r, l, Vector3.UP)


## towns: a few houses of bone each, no larger than dice; a tower for an arcology, a gilt roof for a temple
static func _places(k: Kit, g: Dictionary, d: Dictionary) -> void:
	var i := 0
	for t: Dictionary in d["towns"]:
		i += 1
		var u: float = t["at"][0]
		var v: float = t["at"][1]
		var kind: String = t["kind"]
		k.push(k.at(W(u * TL, 0, v * TW), 0.4 * sin(i * 1.7)))
		var n: int = {"city": 15, "town": 8, "arcology": 4, "monastery": 4, "fort": 0, "lake-town": 3}.get(kind, 3)
		for j in n:
			var a := j * 2.4 + i
			var rr := 0.007 + 0.0085 * sqrt(float(j)) * (1.0 if kind != "arcology" else 1.6)
			var x := cos(a) * rr
			var zz := sin(a) * rr
			var y := _at(g, u + x / TL, v + zz / TW)
			var s := 0.0044 + 0.0016 * sin(j * 3.1 + i)
			k.bx("n.bone", x - s, y - 0.006, zz - s, x + s, y + 0.006 + 0.004 * absf(sin(j * 1.9 + i)), zz + s * 0.8, 0.0, "b")
		var y0 := _at(g, u, v)
		match kind:
			"city":
				k.lathe_at("n.gilt", V(0.0, 0.0), PackedVector2Array([V(0.0105, y0 - 0.004), V(0.0115, y0 + 0.008), V(0.012, y0 + 0.014), V(0.009, y0 + 0.021), V(0.003, y0 + 0.026), V(0.0008, y0 + 0.036), V(0.0, y0 + 0.037)]), 12)
			"arcology":
				k.lathe_at("n.bone", V(0.0, 0.0), PackedVector2Array([V(0.013, y0 - 0.01), V(0.009, y0 + 0.02), V(0.0075, y0 + 0.055), V(0.004, y0 + 0.085), V(0.0, y0 + 0.095)]), 10)
			"monastery":
				k.bx("n.bone", -0.010, y0 - 0.006, -0.008, 0.010, y0 + 0.014, 0.008, 0.0, "b")
				k.bx("n.gilt", -0.0115, y0 + 0.014, -0.0095, 0.0115, y0 + 0.0165, 0.0095, 0.0, "b")
			"fort":
				k.bx("n.bone", -0.009, y0 - 0.006, -0.009, 0.009, y0 + 0.010, 0.009, 0.0, "b")
				for s: float in [-1.0, 1.0]:
					for e: float in [-1.0, 1.0]:
						k.bx("n.bone", s * 0.009 - 0.003, y0 - 0.006, e * 0.009 - 0.003, s * 0.009 + 0.003, y0 + 0.017, e * 0.009 + 0.003, 0.0, "b")
		k.pop()


## forty of them: [town (its place in the list of towns, by name), how many]. Each a black thorn a quarter of a metre long, leaning as it was put in, with a rag at its head
## whose colour says whose affair it is. From eight of them a red thread runs to the ninth, which is this house. They are one body, so that they can all be gone
const NEEDLES := {"Erehwon": 6, "Qiblai": 4, "Gihon": 6, "Theodiga": 3, "Strongbow": 4, "Kirstabal": 2, "Lāitwāl": 1, "Thalaba": 1, "Phēr": 1, "Strongwall": 2, "The Beacon": 1, "Red Monastery": 1, "Mist-Gārdan": 1, "Rēnbō-Phāl": 1, "The House of the Tempest": 1,
	"The Landing": 1, "Plēzhar-Dōm": 1, "Sēkrid-Rībhar": 1, "The west watch fort": 1, "Dalsimar": 1}
const PAID := ["Erehwon", "Qiblai", "Gihon", "Theodiga", "Strongbow", "Thalaba", "Strongwall", "Rēnbō-Phāl"]
const HOUSE := 0.44                     # how long the ninth is


static func _pins(z: Node3D, g: Dictionary, d: Dictionary) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	var his := Kit.new()      # (the under-cook's, which somebody may take out)
	var ash := Kit.new()
	var n := 0
	var tied := 0
	var cook := Vector3.ZERO
	var hol: Array = d["hollow"]
	var home := W(float(hol[0]) * TL, _at(g, hol[0], hol[1]) + 0.004 + HOUSE - 0.022, float(hol[1]) * TW)
	q.tube("n.red9", PackedVector3Array([home - W(0, 0.010, 0), home + W(0, 0.008, 0)]), 0.0088, 9, true)
	for t: Dictionary in d["towns"]:
		for j in int(NEEDLES.get(t["name"], 0)):
			var a := n * 2.399 + j
			var rr := 0.016 + 0.017 * j
			var u := float(t["at"][0]) + cos(a) * rr / TL
			var v := float(t["at"][1]) + sin(a) * rr / TW
			var foot := W(u * TL, _at(g, u, v) - 0.004, v * TW)
			var l := 0.225 + 0.050 * absf(sin(n * 5.3))
			var lean := W(0.17 * sin(n * 1.7), 1.0, 0.17 * cos(n * 2.9)).normalized()
			var head := foot + lean * l
			var one: Kit = his if t["name"] == "Gihon" and j == 5 else q
			one.tube("n.lac", PackedVector3Array([foot, foot + lean * l * 0.5 + W(0.002, 0, 0), head]), PackedFloat32Array([0.0009, 0.0030, 0.0042]), 6, true)
			one.ball("n.lac", head, 0.0062, 6)
			var side := W(cos(a * 1.31 + 0.4), 0, sin(a * 1.31 + 0.4))
			_rag(one, "c." + str(EIGHT[(n * 3 + j) % 8]), head - lean * 0.012, side, 0.056 + 0.016 * absf(sin(n * 3.7)), 0.036 + 0.008 * absf(cos(n * 2.3)))
			if j == 0 and PAID.has(str(t["name"])):      # (a thread, tight but for its own weight, and tied twice round)
				var from := head - lean * 0.020
				var run := PackedVector3Array()
				for e in 9:
					var w := e / 8.0
					run.append(from.lerp(home, w) - W(0, 0.030 * from.distance_to(home) * w * (1.0 - w), 0))
				one.tube("n.red9", run, 0.0015, 5)
				one.tube("n.red9", PackedVector3Array([from - lean * 0.006, from + lean * 0.006]), 0.0058, 7, true)
				tied += 1
			ash.lathe_at("n.lac", V(foot.x, foot.z), PackedVector2Array([V(0.012, foot.y + 0.0045), V(0.005, foot.y + 0.008), V(0.0, foot.y + 0.010)]), 7)
			if t["name"] == "Gihon" and j == 5:
				cook = head
			n += 1
	if n != 40 or tied != 8:
		push_warning("the Abbot's table has %d needles, not forty, and %d of them are tied to the house, not eight" % [n, tied])
	var xf := Transform3D(Basis.IDENTITY, W(TABLE.x, 0, TABLE.y))
	var body: Node3D = z.call("mover", "Pins", q, xf)
	var single: Node3D = z.call("mover", "CookPin", his, xf)
	var dust: Node3D = z.call("mover", "PinDust", ash, xf)
	dust.visible = false
	z.call("tick", func(_dt: float) -> void:
		var gone: bool = host.call("has", "guest.gone")
		single.visible = not gone and not bool(host.call("has", "pin.out"))
		if body.visible == gone:
			body.visible = not gone
			dust.visible = gone)
	var c := xf * cook
	z.call("use", c, "Take out a pin", func(_c: Dictionary) -> bool:
		if not bool(host.call("give", "pin", 1)):
			return true
		host.call("set_flag", "pin.out")
		host.call("sound", "coin", z.transform * c, 0.2)
		host.call("toast", "The under-cook at Gihon", "It comes out of the land with a small sound.\n\nThree hundred kilometres from here a man stops with a spoon in his hand, and thinks of his mother.", 7.0)
		return true, {"kind": "use", "reach": 2.6, "first": 1.2, "until": func() -> bool: return bool(host.call("has", "pin.out")) or bool(host.call("has", "guest.gone")), "box": [c.x - 0.10, c.y - 0.27, c.z - 0.10, c.x + 0.10, c.y + 0.03, c.z + 0.05]})


## what one points with: a black reed, and at its end a hand of bone with one finger out; and the riders, black for the house and bone for everybody else
static func _pointer(k: Kit) -> void:
	k.push(k.at(W(0.3, TY + 0.010, TABLE.y + TW * 0.5 + 0.17), 0.06))
	k.tube("n.lac", PackedVector3Array([W(-0.62, 0, 0), W(0.0, 0.0, 0.004), W(0.62, 0, 0)]), 0.0065, 8, true)
	k.ball("n.gilt", W(-0.63, 0, 0), 0.010, 8)
	k.lathe_at("n.giltb", V(0.0, 0.0), PackedVector2Array([V(0.0, 0.0), V(0.001, 0.0)]), 4)
	k.bx("n.bone", 0.62, -0.006, -0.012, 0.665, 0.008, 0.012, 0.005)
	k.bx("n.bone", 0.660, -0.003, -0.010, 0.715, 0.005, -0.003, 0.003)
	for j in 3:
		k.bx("n.bone", 0.658, -0.006, -0.002 + 0.0055 * j, 0.680, 0.004, 0.003 + 0.0055 * j, 0.002)
	k.pop()
	if not k.has_part("rider"):
		for q: Array in [["rider", "n.lac"], ["ridern", "n.bone"]]:
			var p := k.part(q[0], 9.0)
			p.lathe(q[1], PackedVector2Array([V(0.0115, 0.0), V(0.0115, 0.004), V(0.007, 0.008), V(0.0045, 0.020), V(0.0060, 0.024), V(0.0035, 0.026)]), 10)
			p.ball(q[1], W(0, 0.031, 0), 0.0062, 8)
	for j in 18:      # on the rim, in their two rows, waiting for Sanḍē
		k.put("rider", k.at(W(-2.20 + 0.034 * (j % 9), TY, TABLE.y + TW * 0.5 + 0.10 + 0.036 * (j / 9))))
	for j in 7:
		k.put("ridern", k.at(W(2.36 + 0.10 + 0.03 * (j % 3), TY, TABLE.y - 0.5 + 0.041 * j)))


# ------------------------------------------------------------------ who sits at it
static func _council(z: Node3D, k: Kit) -> void:
	for j in 8:
		var s := -1.0 if j < 4 else 1.0
		var x := -1.65 + 1.10 * (j % 4)
		var at := k.at(W(x + 0.10 * sin(j * 3.3), 0, TABLE.y + s * (TW * 0.5 + RIM + 0.42 + 0.10 * absf(sin(j * 1.7)))), 0.35 * sin(j * 2.2))
		k.put(P.stool(k), at)
		var c := at.origin
		k.sol_box(c.x - 0.2, 0.0, c.z - 0.2, c.x + 0.2, 0.40, c.z + 0.2)
	_seat(z, k)
	# and by the door a sweeper's stool, with a dustpan
	k.put(P.stool(k), k.at(W(-6.5, 0, 4.82), 0.2))
	k.push(k.at(W(-6.62, 0.0, 5.22), 0.7))
	k.bx("n.iron", -0.13, 0.0, -0.10, 0.13, 0.012, 0.12, 0.003)
	k.bx("n.iron", -0.13, 0.012, -0.10, 0.13, 0.075, -0.088, 0.003)
	k.tube("n.pale", PackedVector3Array([W(0, 0.05, -0.10), W(0, 0.10, -0.32)]), 0.013, 7, true)
	k.pop()


static func seat9() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(SEAT_YAW)), W(SEAT.x, 0, SEAT.y))


## a throne as an abbot has it: a box as broad as a bed with a waist to it, cushions, a low back in steps; behind it a width of pale silk on two posts; before it, on the
## table's rim, one flame with a shield round it. So whoever comes in at the door sees on the silk the shadow of a man in a turban, who does not turn round; and whoever
## sits at the table sees a mask with its light under it, and not where the light comes from. By day it is a coat and a turban on a lath: they throw the same shadow
static func _seat(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var g := k.at(W(SEAT.x, 0, SEAT.y), deg_to_rad(SEAT_YAW))
	k.push(g)
	k.bx("n.bas", -0.90, 0.0, -0.72, 0.90, 0.10, 0.78, 0.012, "b")
	k.bx("n.lac", -0.80, 0.10, -0.64, 0.80, 0.150, 0.70, 0.010, "b")
	k.bx("n.lac", -0.75, 0.15, -0.59, 0.75, 0.300, 0.65, 0.0, "tb")
	k.bx("n.lac", -0.80, 0.30, -0.64, 0.80, 0.345, 0.70, 0.010, "")
	for y: float in [0.150, 0.288]:
		k.bx("n.gilt", -0.756, y, -0.596, 0.756, y + 0.012, 0.656, 0.0, "tb")
	for j in 8:      # it stands on all eight
		var x := -0.75 + 1.5 * (j + 0.5) / 8.0
		k.bx("l." + str(EIGHT[j]), x - 0.074, 0.172, 0.64, x + 0.074, 0.278, 0.654, 0.004, "n")
	k.push(k.at(W(0, 0.345, 0.03)))
	P.cushion(k, 1.24, 0.075, "c.black", "n.gilt")
	k.pop()
	# its back and its arms, in steps, with a gilt edge two fingers wide
	var back := PackedVector2Array([V(-0.80, 0.34), V(0.80, 0.34), V(0.80, 0.62), V(0.62, 0.62), V(0.62, 0.72), V(0.42, 0.72), V(0.42, 0.80), V(-0.42, 0.80), V(-0.42, 0.72), V(-0.62, 0.72), V(-0.62, 0.62), V(-0.80, 0.62)])
	O.slab(k, "n.lac", back, -0.70, -0.640)
	_edged(k, back.slice(2, 12), -0.70, -0.640)
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 0.77, 0, 0), PI * 0.5))      # (its own x runs toward the back)
		var arm := PackedVector2Array([V(-0.66, 0.34), V(0.64, 0.34), V(0.64, 0.62), V(0.34, 0.62), V(0.34, 0.54), V(-0.28, 0.54), V(-0.28, 0.46), V(-0.66, 0.46)])
		O.slab(k, "n.lac", arm, -0.030, 0.030)
		_edged(k, arm.slice(2, 8), -0.030, 0.030)
		k.pop()
	k.sol_box(-0.90, 0.0, -0.72, 0.90, 0.10, 0.78)
	k.sol_box(-0.80, 0.10, -0.70, 0.80, SEAT_Y - 0.02, 0.70)
	k.sol_box(-0.80, 0.30, -0.70, 0.80, 0.80, -0.62)
	# the silk: one width of what the Sultan's bed is hung with, bleached; two posts, two bars, nine loops
	var silk := BnMats.variant(m, "h.khal", "h.lord", {"size": V(1.64, 1.98), "figs": V(1.4, 3.4), "fig_k": 0.36, "fig_sat": 0.45, "tint": Vector3(0.72, 0.60, 0.40), "back": 0.95, "thrown": 0.10, "sway": 0.006, "sheen": 0.3, "edge_w": 0.020, "edge": Vector3(0.45, 0.28, 0.09)})
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.90 - 0.028, 0.0, -0.848, s * 0.90 + 0.028, 2.64, -0.792, 0.008, "b")
		k.bx("n.gilt", s * 0.90 - 0.010, 0.10, -0.852, s * 0.90 + 0.010, 2.56, -0.788, 0.0, "tb")
		k.lathe_at("n.gilt", V(s * 0.90, -0.82), PackedVector2Array([V(0.030, 2.638), V(0.036, 2.652), V(0.020, 2.668), V(0.040, 2.700), V(0.044, 2.728), V(0.026, 2.762), V(0.006, 2.790), V(0.0, 2.792)]), 14)
		k.bx("n.bas", s * 0.90 - 0.075, 0.0, -0.96, s * 0.90 + 0.075, 0.05, -0.68, 0.012, "b")
	for y: float in [0.46, 2.555]:
		k.bx("n.lac", -0.90, y, -0.838, 0.90, y + 0.036, -0.802, 0.006, "")
	k.bx("n.gilt", -0.872, 2.592, -0.836, 0.872, 2.604, -0.804, 0.0, "b")
	for j in 9:
		var x := -0.76 + 0.19 * j
		for zz: float in [-0.843, -0.797]:
			k.bx("c.black", x - 0.014, 2.47, zz - 0.002, x + 0.014, 2.592, zz + 0.002, 0.0, "")
	k.sol_box(-0.94, 0.0, -0.86, 0.94, 2.64, -0.78)
	k.pop()
	var p := k.part("lordsilk", 0.0)
	var rows: Array = []
	for r in 13:
		var row := PackedVector3Array()
		for c in 13:
			var u := c / 12.0 - 0.5
			row.append(W(1.64 * u, 2.48 - 1.98 * r / 12.0, -0.82 + 0.006 * sin(u * 31.0) * (1.0 - r / 12.0)))
		rows.append(row)
	O.cloth(p, silk, rows)
	k.shadeless("lordsilk")
	k.put("lordsilk", g)
	# a coat on a lath and a head of black wood, with his other turban: nobody, very well dressed
	var q := Kit.new()
	q.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.95), W(0, SEAT_Y, 0.02)))
	q.put(Abbot.robes(q, false), Transform3D.IDENTITY)
	q.put(Abbot.bones(q), Transform3D.IDENTITY)
	q.push(Transform3D(Basis.IDENTITY, Abbot.NECK))
	q.put(Abbot.turban(q, false), Transform3D.IDENTITY)
	q.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * Abbot.HEAD), W(0, -1.165, -0.004)))
	_blank(q)
	q.pop()
	q.pop()
	q.pop()
	z.set_meta("lord", z.call("mover", "NotHim", q, g))
	# the flame, and the shield that keeps it from everybody but him
	O.light_butter(k, WICK, 0.0, 1.2)
	var d := deg_to_rad(SEAT_YAW)
	var a := atan2(cos(d), sin(d))      # (which way the table lies from the flame)
	k.push(k.at(W(WICK.x, WICK.y, WICK.z)))
	k.lathe("n.brass9", PackedVector2Array([V(0.088, 0.0), V(0.094, 0.012), V(0.090, 0.10), V(0.074, 0.205)]), 20, a - 1.45, a + 1.45)
	k.lathe("n.brass9", PackedVector2Array([V(0.072, 0.205), V(0.088, 0.10), V(0.091, 0.012), V(0.085, 0.0)]), 20, a - 1.45, a + 1.45)
	k.pop()
	var to := g * W(0, 1.52, -0.82)
	z.call("spot", WICK + W(0, 0.115, 0), to, FIRE, 1.6, 3.6, 41.0, {"shadow": true, "att": 1.0, "fog": 0.30, "spec": 0.5, "edge": 0.35, "size": 0.012, "bias": 0.02, "nbias": 0.6, "name": "Lord"})


## a gilt edge along the upper side of a stepped board: pts run along it
static func _edged(k: Kit, pts: PackedVector2Array, z0: float, z1: float) -> void:
	for j in pts.size() - 1:
		var a := pts[j]
		var b := pts[j + 1]
		if absf(a.y - b.y) < 0.001:
			k.bx("n.gilt", minf(a.x, b.x) - 0.002, a.y - 0.020, z0 - 0.003, maxf(a.x, b.x) + 0.002, a.y + 0.003, z1 + 0.003, 0.0, "")
		else:
			var s := 1.0 if b.y > a.y else -1.0      # (which way that face of it looks)
			k.bx("n.gilt", minf(a.x + s * 0.003, a.x - s * 0.020), minf(a.y, b.y) - 0.020, z0 - 0.003, maxf(a.x + s * 0.003, a.x - s * 0.020), maxf(a.y, b.y) - 0.019, z1 + 0.003, 0.0, "tb")


## a head of black wood with nothing on it (its foot is where the mask's stand puts it: y 1.12)
static func _blank(k: Kit) -> void:
	k.lathe("n.lac", PackedVector2Array([V(0.0, 1.12), V(0.034, 1.12), V(0.036, 1.17), V(0.062, 1.20), V(0.080, 1.26), V(0.086, 1.33), V(0.076, 1.40), V(0.048, 1.45), V(0.0, 1.465)]), 24)


## THE TABLE'S FOOT: a chest of black panels. Before each of the eight places there is a little niche at the height of one's ankles, lined with that Order's colour, and a
## lamp in it: whoever lies, lies with his feet. The ninth, before the great seat, is there too, and black, and nobody has ever lit it
static func _foot(z: Node3D, k: Kit, hx: float, hz: float) -> void:
	var at := {"at": V(0, 0), "solid": false, "sillkey": "n.bas"}
	for s: float in [-1.0, 1.0]:
		for j in 4:
			var i := j if s < 0.0 else j + 4
			var x := -1.65 + 1.10 * j
			var o := at.duplicate()
			o["at"] = V(x, s * 100.0)
			o["revkey"] = "l." + str(EIGHT[i])
			var x0 := -hx + 0.02 if j == 0 else x - 0.55
			var x1 := hx - 0.02 if j == 3 else x + 0.55
			k.wall("n.lac9", V(x0, s * (hz - 0.02)), V(x1, s * (hz - 0.02)), 0.19, 0.09, 0.72, [{"s": x - x0, "w": 0.20, "h": 0.27, "y": 0.155, "head": "step", "n": 3, "fill": "l." + str(EIGHT[i]), "fill_d": 0.17}], o)
			for e: float in [-1.0, 1.0]:      # a cut field to either side of it
				var a := x + e * 0.145
				var b := x + e * 0.500
				if s > 0.0:
					k.push(Transform3D(Basis.IDENTITY, W(0, 0, hz - 0.02)))
					_cut(k, V(minf(a, b), 0.155), V(maxf(a, b), 0.62), -0.004, 0.026, true)
				else:
					k.push(Transform3D(Basis(Vector3.UP, PI), W(0, 0, -hz + 0.02)))
					_cut(k, V(minf(-a, -b), 0.155), V(maxf(-a, -b), 0.62), -0.004, 0.026, true)
				k.pop()
			var p := W(x, 0.157, s * (hz - 0.10))
			O.light_butter(k, p, 0.6 * i, 0.95)
			z.call("omni", W(TABLE.x + x, 0.30, TABLE.y + s * (hz + 0.09)), FIRE, 0.62, 2.7, {"fog": 0.05, "spec": 0.0, "att": 1.0})
		# the two ends
		var side := V(s * 100.0, 0.0)
		var ops: Array = []
		if s < 0.0:
			ops = [{"s": hz - 0.02 + NIN, "w": 0.24, "h": 0.32, "y": 0.155, "head": "step", "n": 3, "fill": "n.tar", "fill_d": 0.17}]
		k.wall("n.lac9", V(s * (hx - 0.02), -hz + 0.02), V(s * (hx - 0.02), hz - 0.02), 0.19, 0.09, 0.72, ops, {"at": side, "solid": false, "revkey": "n.lac9", "sillkey": "n.bas"})
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), W(s * (hx - 0.02), 0, 0)))
		var w := hz * 2.0 - 0.04
		for j in 4:      # (its own x runs toward -s z)
			var a := -w * 0.5 + w * j / 4.0 + 0.05
			var b := -w * 0.5 + w * (j + 1) / 4.0 - 0.05
			if s < 0.0 and a < NIN + 0.17 and b > NIN - 0.17:
				for q: Vector2 in [V(a, NIN - 0.17), V(NIN + 0.17, b)]:
					if q.y - q.x > 0.16:
						_cut(k, V(q.x, 0.155), V(q.y, 0.62), -0.004, 0.026, true)
			else:
				_cut(k, V(a, 0.155), V(b, 0.62), -0.004, 0.026, true)
		k.pop()


# ------------------------------------------------------------------ the seven boards
static func _week(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.push(k.at(W(0, 0, HALF), PI))
	k.bx("n.lac", -4.95, 0.42, 0.0, 4.95, 0.50, 0.16, 0.010, "n")
	k.bx("n.lac", -4.95, 2.82, 0.0, 4.95, 2.92, 0.12, 0.010, "n")
	k.bx("n.giltb", -4.95, 2.92, 0.0, 4.95, 2.932, 0.10, 0.0, "nb")
	var days := ["sande", "mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde"]
	# [man counters, horses, moons (how late), rope?, mules]: the week as its boards have it, one's left first
	var what := [[18, 12, 2, 1, 0], [5, 0, 1, 0, 6], [18, 12, 4, 0, 0], [8, 0, 1, 1, 0], [11, 0, 4, 1, 0], [9, 3, 0, 0, 2], [10, 0, 3, 0, 0]]
	for j in 7:
		var x := -4.08 + 1.36 * j
		k.bx("n.lac", x - 0.60, 0.56, 0.0, x + 0.60, 2.78, 0.045, 0.010, "n")
		k.bx("n.tar", x - 0.54, 0.62, 0.030, x + 0.54, 2.36, 0.049, 0.0, "n")
		var key := BnMats.sign(m, days[j], V(0.92, 0.26), "bone")
		k.panel(key, W(x - 0.46, 2.44, 0.050), W(x + 0.46, 2.44, 0.050), W(x + 0.46, 2.70, 0.050), W(x - 0.46, 2.70, 0.050), Vector3.BACK)
		for r in 6:
			k.bx("n.lac", x - 0.50, 0.80 + 0.26 * r, 0.049, x + 0.50, 0.815 + 0.26 * r, 0.078, 0.003, "n")
		var q: Array = what[j]
		for e in int(q[0]):
			k.put("token_man", k.at(W(x - 0.44 + 0.105 * (e % 9), 0.815 + 0.26 * (1 + e / 9), 0.064)))
		for e in int(q[1]):
			k.put("token_horse", k.at(W(x - 0.43 + 0.155 * (e % 6), 0.815 + 0.26 * (3 + e / 6), 0.064)))
		for e in int(q[4]):
			k.put("token_mule", k.at(W(x - 0.43 + 0.155 * (e % 6), 0.815 + 0.26 * 3, 0.064)))
		if int(q[3]) > 0:
			k.put(P.rope(k, 0.075), k.at(W(x + 0.30, 2.24, 0.052)))
		for e in 4:      # how much of the night is left: four small moons, the dark ones first
			k.lathe_z("n.bone" if e < int(q[2]) else "n.iron", W(x - 0.42 + 0.11 * e, 2.24, 0.049), 0.034, 0.010, 16)
	for q: Array in [["token_man", "n.bone", 0.05], ["token_horse", "n.lac2", 0.09], ["token_mule", "n.pale", 0.08]]:
		if k.has_part(q[0]):
			continue
		var p := k.part(q[0], 12.0)
		if q[0] == "token_man":
			p.lathe(q[1], PackedVector2Array([V(0.0, 0.0), V(0.015, 0.0), V(0.016, 0.006), V(0.009, 0.014), V(0.0075, 0.038), V(0.012, 0.046), V(0.012, 0.056), V(0.007, 0.064), V(0.0, 0.067)]), 10)
		else:
			var h: float = q[2]
			var ear := 1.30 if q[0] == "token_mule" else 1.0
			var prof := PackedVector2Array([V(-0.42, 0.0), V(-0.30, 0.0), V(-0.26, 0.38), V(0.16, 0.38), V(0.20, 0.0), V(0.32, 0.0), V(0.32, 0.52), V(0.52, 0.80), V(0.72, 0.72), V(0.74, 0.84), V(0.50, 1.06), V(0.44, 1.06 * ear), V(0.38, 1.02), V(0.20, 0.76), V(-0.36, 0.74), V(-0.46, 0.60)])
			O.slab(p, q[1], Kit.scaled(prof, h), -0.006, 0.006)
	k.pop()
	# one day is lit, whichever it is
	var days_x := PackedFloat32Array()
	for j in 7:
		days_x.append(4.08 - 1.36 * j)
	var l: SpotLight3D = z.call("spot", W(0, 4.1, 5.2), W(0, 1.6, HALF), FIRE, 3.4, 4.6, 24.0, {"shadow": false, "att": 0.6, "fog": 0.0, "spec": 0.3, "edge": 0.5, "live": true})
	var host: Node = z.get("host")
	var st := {"d": -1}
	z.call("tick", func(_dt: float) -> void:
		var day := posmod(int(host.get("sim_day")), 7)
		if day != int(st["d"]):
			st["d"] = day
			l.position = W(days_x[day] * 0.9, 4.1, 5.2)
			l.basis = Basis.looking_at((W(days_x[day], 1.6, HALF) - l.position).normalized(), Vector3.UP))


# ------------------------------------------------------------------ the east window
static func _window(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var w := 2.2
	var h := 2.5
	var y0 := 0.95
	var g := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, y0, TABLE.y))
	k.push(g)
	O.frame(k, w, h, {"hue": "none", "y": 0.0, "hood": true, "cloth": false})
	for s: float in [-1.0, 1.0]:
		k.quad("n.lime", W(s * w * 0.5, 0, -0.50), W(s * w * 0.5, 0, -3.08), W(s * w * 0.5, h, -3.08), W(s * w * 0.5, h, -0.50), W(-s, 0, 0))
	k.quad("n.lime", W(-w * 0.5, 0, -0.50), W(w * 0.5, 0, -0.50), W(w * 0.5, 0, -3.08), W(-w * 0.5, 0, -3.08), Vector3.UP)
	k.quad("n.lime", W(-w * 0.5, h, -0.50), W(w * 0.5, h, -0.50), W(w * 0.5, h, -3.08), W(-w * 0.5, h, -3.08), Vector3.DOWN)
	for j in 5:
		var x := w * ((j + 0.5) / 5.0 - 0.5)
		k.tube("n.iron", PackedVector3Array([W(x, -0.02, -2.5), W(x, h + 0.02, -2.5)]), 0.013, 7)
	k.sol_box(-w * 0.5, 0.0, -2.56, w * 0.5, h, -2.44)
	k.pop()
	# what keeps a sun out of the wall beside it
	var cast: Array = z.get("cast_only")
	for q: Array in [[W(HALF + 1.5, 0.45, TABLE.y), W(2.6, 0.9, 9.0)], [W(HALF + 1.5, 5.0, TABLE.y), W(2.6, 3.0, 9.0)], [W(HALF + 1.5, 2.2, TABLE.y - 2.9), W(2.6, 2.6, 3.5)], [W(HALF + 1.5, 2.2, TABLE.y + 2.9), W(2.6, 2.6, 3.5)]]:
		cast.append([Transform3D(Basis.IDENTITY, q[0]), q[1]])
	var leaves: Array = []
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		q.push(Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3.ZERO))
		q.bx("n.lac", 0.004, 0.012, -0.024, w * 0.5 - 0.006, h - 0.012, 0.024, 0.006)
		for r in 4:
			for f: float in [-1.0, 1.0]:
				q.bx("n.lac", 0.10, 0.10 + 0.60 * r, minf(f * 0.024, f * 0.034), w * 0.5 - 0.11, 0.60 + 0.60 * r, maxf(f * 0.024, f * 0.034), 0.004, "")
		q.pop()
		var hx := g * Transform3D(Basis.IDENTITY, W(s * w * 0.5, 0, -0.03))
		leaves.append([z.call("mover", "East%s" % ("L" if s < 0.0 else "R"), q, hx, true), hx, s])
	# the light that stands in the opening (bn_dawn.gdshader)
	var sky := Kit.new()
	sky.quad("dawn9w", W(-w * 0.5, 0, -2.95), W(w * 0.5, 0, -2.95), W(w * 0.5, h, -2.95), W(-w * 0.5, h, -2.95), Vector3.BACK)
	z.call("mover", "Morning", sky, g)
	var glow := (z.get("mats") as Object).call("mat", "dawn9") as ShaderMaterial      # (what stands in the old man's slit; in the great window there is a sky, and a third of it is enough)
	var wide := (z.get("mats") as Object).call("mat", "dawn9w") as ShaderMaterial
	var was := {"e": -1.0}
	z.call("tick", func(_dt: float) -> void:
		var a: float = host.call("dawn_k")
		var e := 0.12 * float(host.call("day_k")) + 0.50 * a
		if absf(e - float(was["e"])) > 0.004:
			was["e"] = e
			for q: Array in [[glow, 1.0], [wide, 0.28]]:
				(q[0] as ShaderMaterial).set_shader_parameter("energy", e * float(q[1]))
				(q[0] as ShaderMaterial).set_shader_parameter("col", Vector3(0.70, 0.80, 1.0).lerp(Vector3(1.0, 0.50, 0.26), a)))
	# the bar across them, and the line of day under it
	var bar := Kit.new()
	bar.bx("n.iron", -1.25, 1.16, 0.0, 1.25, 1.24, 0.045, 0.006)
	var b: Node3D = z.call("mover", "EastBar", bar, g)
	var st := {"e": 0.0}
	z.call("tick", func(dt: float) -> void:
		var want := 1.0 if bool(host.call("has", "s9.east")) else 0.0
		if float(st["e"]) == want:
			return
		st["e"] = move_toward(float(st["e"]), want, dt * 0.42)
		var e: float = st["e"]
		b.transform = g * Transform3D(Basis(Vector3.BACK, -1.5 * smoothstep(0.0, 0.22, e)), W(0, -0.25 * smoothstep(0.0, 0.22, e), 0.02))
		b.visible = e < 0.98
		var ray := z.get_node_or_null("EastSun") as MeshInstance3D
		if ray != null:
			(ray.material_override as ShaderMaterial).set_shader_parameter("open", smoothstep(0.2, 0.9, e))
		for q: Array in leaves:
			(q[0] as Node3D).transform = (q[1] as Transform3D) * Transform3D(Basis(Vector3.UP, float(q[2]) * 1.86 * smoothstep(0.18, 1.0, e)), Vector3.ZERO))
	z.call("use", g * W(0, 0.75, 0.10), "Open the shutters", func(_c: Dictionary) -> bool:
		host.call("set_flag", "s9.east")
		host.call("sound", "latch", g * W(0, 1.0, 0), 1.0)
		var hr: float = host.get("sim_hour")
		if hr > 5.6 and hr < 9.0:
			host.call("toast", "The east window", "The sun comes up over the Bright Sultanate, and then, a little later, over the Bright Sultanate.", 7.0)
		else:
			host.call("toast", "The east window", "Stars, and a cold wind over the table. One of the small bone towns falls down.", 6.0)
		return true, {"kind": "use", "reach": 2.2, "until": func() -> bool: return host.call("has", "s9.east"), "box": [HALF - 0.16, y0, TABLE.y - 1.1, HALF + 0.05, y0 + h, TABLE.y + 1.1]})


# ------------------------------------------------------------------ the ceiling: eight colours, turning against the hand, to a hole
static func _shape(t: float) -> PackedVector2Array:
	var a := O.ring("sq", 1.0, 1.0)
	var b := O.ring("circ", 1.0, 1.0)
	var half := lerpf(4.12, EYE_R, pow(t, 0.92))
	var turn := -0.95 * pow(t, 1.6)
	var c := V(lerpf(TABLE.x, EYE.x, t), lerpf(TABLE.y, EYE.y, t))
	var round_ := smoothstep(0.0, 0.55, t)
	var out := PackedVector2Array()
	for j in 16:
		out.append((a[j].lerp(b[j], round_) * half).rotated(turn) + c)
	return out


static func _ceiling(k: Kit) -> void:
	var r0 := _shape(0.0)
	for q: PackedVector2Array in [rect(-HALF - 0.05, Z0 - 0.05, -4.12, HALF + 0.05), rect(4.12, Z0 - 0.05, HALF + 0.05, HALF + 0.05), rect(-4.12, Z0 - 0.05, 4.12, TABLE.y - 4.12), rect(-4.12, TABLE.y + 4.12, 4.12, HALF + 0.05)]:
		k.flat("n.lac", q, H, false)
	for x: float in [-5.5, 5.5]:
		O.beam(k, V(x, Z0), V(x, HALF), H - 0.005, 0.34, 0.34, {"bay": 2.1})
	k.sweep("n.giltb", PackedVector2Array([V(-4.12, TABLE.y - 4.12), V(-4.12, TABLE.y + 4.12), V(4.12, TABLE.y + 4.12), V(4.12, TABLE.y - 4.12)]), PackedVector2Array([V(-0.02, 0.0), V(0.0, -0.07), V(0.05, -0.05), V(0.05, 0.0)]), H, {"closed": true})
	var out := r0
	var up := (TOP - H) / 8.0
	for j in 8:
		var y := H + up * j
		var mid := PackedVector2Array()
		var inn := _shape((j + 1) / 8.0)
		var a := _shape((j + 0.42) / 8.0)
		for q in 16:
			mid.append(a[q])
		k.band("n.lac", out, mid, y, false)
		var hue := "l." + str(EIGHT[j])
		for q in 16:      # the step's slope, in its colour; and a wire of gilt along its foot
			var p0 := mid[q]
			var p1 := mid[(q + 1) % 16]
			var q0 := inn[q]
			var q1 := inn[(q + 1) % 16]
			var n := (W(p1.x - p0.x, 0, p1.y - p0.y)).cross(W(q0.x - p0.x, up, q0.y - p0.y)).normalized()
			if n.y > 0.0:
				n = -n
			k.quad(hue, W(p0.x, y, p0.y), W(p1.x, y, p1.y), W(q1.x, y + up, q1.y), W(q0.x, y + up, q0.y), n)
		var wire := PackedVector3Array()
		for q in 17:
			wire.append(W(mid[q % 16].x, y - 0.004, mid[q % 16].y))
		k.tube("n.gilt", wire, 0.007, 5)
		out = inn
	k.push(k.at(W(EYE.x, 0, EYE.y)))
	k.lathe("n.gilt", PackedVector2Array([V(EYE_R + 0.03, TOP - 0.002), V(EYE_R - 0.012, TOP - 0.025), V(EYE_R - 0.03, TOP - 0.002), V(EYE_R - 0.02, TOP + 0.04)]), 48, 0.0, TAU, true)
	k.lathe("n.lacr", PackedVector2Array([V(EYE_R - 0.012, TOP + 0.01), V(EYE_R - 0.012, CROWN - 0.05)]), 48, 0.0, TAU, true)      # (through beams, boards, birch bark and earth)
	k.lathe("n.gilt", PackedVector2Array([V(EYE_R - 0.012, CROWN - 0.07), V(EYE_R - 0.035, CROWN - 0.045), V(EYE_R - 0.02, CROWN + 0.02)]), 48, 0.0, TAU, true)
	k.pop()


# ------------------------------------------------------------------ T12: the great bed
static func _bed(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0 := -HALF
	var x1 := 1.6
	var z0 := -HALF
	var z1 := -2.2
	k.flat("f.black9", rect(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.05), 0.0)
	k.sol_floor(rect(x0 - 0.3, z0 - 0.3, x1 + 0.35, z1 + 0.6), 0.0, 0.45)
	var o := {"at": V(-2.65, -4.5)}
	k.wall("n.lac9", V(x0, z0), V(x0, z1), 0.5, 0.0, 5.0, [], o)      # (flat, all three: the lid comes down with two centimetres to spare)
	k.wall("n.lac9", V(x0, z0), V(x1, z0), 0.5, 0.0, 5.0, [], o)
	k.wall("n.lac9", V(x1, z0), V(x1, z1), 0.35, 0.0, 5.0, [], o)
	k.flat("n.lac", rect(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.05), 5.9, false)
	# the walls: hangings of the Sultan's own weaving, looted with the bed, between the racks
	var m: RefCounted = z.get("mats")
	O.hanging(k, m, "h.khal", 1.35, 2.7, {"p": W(-5.55, 3.75, z0 + 0.03), "yaw": 0.0})
	O.hanging(k, m, "h.khal", 1.35, 2.7, {"p": W(0.25, 3.75, z0 + 0.03), "yaw": 0.0})
	# four racks with their stops
	for q: Array in [[x0, z0, 1.0, 1.0], [x1, z0, -1.0, 1.0], [x0, z1, 1.0, -1.0], [x1, z1, -1.0, -1.0]]:
		var a := W(float(q[0]) + float(q[2]) * 0.10, 0, float(q[1]) + float(q[3]) * 0.10)
		k.bx("n.iron", a.x - 0.05, 0.0, a.z - 0.05, a.x + 0.05, 5.9, a.z + 0.05, 0.004, "tb")
		for j in 40:
			k.bx("n.iron2", a.x - 0.035, 0.10 + 0.145 * j, a.z + float(q[3]) * 0.05 - 0.02, a.x + 0.035, 0.16 + 0.145 * j, a.z + float(q[3]) * 0.05 + 0.02, 0.004)
		k.sb("n.iron", a.x - 0.10, LID1 - 0.16, a.z - 0.10, a.x + 0.10, LID1 - 0.05, a.z + 0.10, 0.006)
		k.bx("n.hide", a.x - 0.085, LID1 - 0.05, a.z - 0.085, a.x + 0.085, LID1 - 0.012, a.z + 0.085, 0.010, "b")
		k.sol_box(a.x - 0.06, 0.0, a.z - 0.06, a.x + 0.06, 4.6, a.z + 0.06)
	_state_bed(k)
	# the lid
	var q := Kit.new()
	var lw := x1 - x0 - 0.04
	var ld := z1 - z0 - 0.04
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	q.bx("n.lac", -lw * 0.5, 0.0, -ld * 0.5, lw * 0.5, 0.34, ld * 0.5, 0.0, "")
	var nx := 7
	var nz := 4
	for i in nx + 1:
		var x := -lw * 0.5 + lw * i / nx
		q.bx("n.lac", maxf(x - 0.06, -lw * 0.5), -0.09, -ld * 0.5, minf(x + 0.06, lw * 0.5), 0.0, ld * 0.5, 0.010, "t")
	for j in nz + 1:
		var y := -ld * 0.5 + ld * j / nz
		q.bx("n.lac", -lw * 0.5, -0.085, maxf(y - 0.06, -ld * 0.5), lw * 0.5, 0.0, minf(y + 0.06, ld * 0.5), 0.010, "t")
	var bed_c := BED - V(cx, cz)
	for i in nx:
		for j in nz:
			var c := V(-lw * 0.5 + lw * (i + 0.5) / nx, -ld * 0.5 + ld * (j + 0.5) / nz)
			if absf(c.x - bed_c.x) < 1.7 and absf(c.y - bed_c.y) < 1.5:
				continue
			q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(c.x, 0.0, c.y)))      # (blunt: it was never meant for anybody to be hurt)
			q.lathe("n.iron2", PackedVector2Array([V(0.135, 0.0), V(0.13, 0.03), V(0.09, 0.075), V(0.035, 0.105), V(0.0, 0.11)]), 14)
			q.pop()
			q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(c.x, 0.0, c.y)))
			q.lathe("n.giltb", PackedVector2Array([V(0.165, 0.0), V(0.16, 0.012), V(0.14, 0.012)]), 14)
			q.pop()
	# the bed's own tester hangs from it: when the ceiling lies down, it lies down on the bed
	q.push(Transform3D(Basis.IDENTITY, W(bed_c.x, 0, bed_c.y)))
	q.bx("n.gilt", -1.55, -0.12, -1.38, 1.55, -0.02, 1.38, 0.012, "")
	for s: float in [-1.0, 1.0]:
		q.push(k.at(W(0, 0, s * 1.38), 0.0 if s > 0.0 else PI))
		O.valance(q, "c.crimson", -1.55, 1.55, -0.12, 0.34, 0.012)
		q.pop()
		q.push(k.at(W(s * 1.55, 0, 0), s * PI * 0.5))
		O.valance(q, "c.crimson", -1.38, 1.38, -0.12, 0.34, 0.012)
		q.pop()
	q.push(Transform3D(Basis(Vector3.RIGHT, PI), W(0, -0.12, 0)))
	O.wheel(q, 0.10, {"beads": false})
	q.pop()
	q.pop()
	# small, on its underside, where only somebody lying down reads it
	q.panel(BnMats.sign(m, "kindness", V(0.34, 0.085), "bone"), W(0.90 + 0.17, -0.0915, 1.02), W(0.90 - 0.17, -0.0915, 1.02), W(0.90 - 0.17, -0.0915, 1.105), W(0.90 + 0.17, -0.0915, 1.105), Vector3.DOWN)
	q.sol_box(-lw * 0.5, -0.09, -ld * 0.5, lw * 0.5, 0.34, ld * 0.5)
	var home := Transform3D(Basis.IDENTITY, W(cx, LID0, cz))
	var lid: Node3D = z.call("mover", "Lid", q, home, true)
	# the grille in the way out
	var gr := Kit.new()
	for j in 11:
		var x := -1.44 + 0.288 * j
		gr.tube("n.iron", PackedVector3Array([W(x, 0.0, 0), W(x, 3.6, 0)]), 0.018, 7, true)
		gr.lathe_at("n.iron", V(x, 0.0), PackedVector2Array([V(0.0, -0.04), V(0.028, 0.03), V(0.018, 0.09)]), 7)
	for j in 6:
		gr.bx("n.iron", -1.49, 0.30 + 0.62 * j, -0.014, 1.49, 0.35 + 0.62 * j, 0.014, 0.003)
	gr.sol_box(-1.5, 0.0, -0.05, 1.5, 3.6, 0.05)
	var gh := Transform3D(Basis.IDENTITY, W(BED.x, 3.68, -1.9))
	var gate: Node3D = z.call("mover", "Grille", gr, gh, true)
	gate.visible = false
	# the chest
	k.put(P.chest(k, 1.25, 0.52, 0.42, "n.lac"), k.at(W(BED.x, 0, -3.62)))
	k.sol_box(BED.x - 0.63, 0.0, -3.88, BED.x + 0.63, 0.52, -3.36)
	var st := {"go": 0, "y": 0.0, "g": 0.0, "wait": 0.0}      # go: 1 coming down, 2 down upon somebody, -1 going up
	var inside := func() -> bool:
		var p: Vector3 = z.global_transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		return p.x > x0 and p.x < x1 and p.z > z0 and p.z < z1 + 0.2 and p.y > -2.0 and p.y < 3.0
	var up_again := func() -> void:
		st["go"] = -1
		host.call("sound", "chain", W(cx, 60.0, cz), 0.6)
	z.call("tick", func(dt: float) -> void:
		var go: int = st["go"]
		if go == 0 and float(st["g"]) == 0.0:
			return
		if go == 1:
			st["y"] = minf(1.0, float(st["y"]) + dt / 15.0)
			var under := lerpf(LID0, LID1, float(st["y"])) - 0.09
			if not (inside.call() as bool):      # (nobody under it)
				up_again.call()
			elif under < 1.98:
				st["go"] = 2
				var p: Vector3 = z.global_transform.affine_inverse() * (host.get("walker") as Node3D).global_position
				var lie := W(clampf(p.x, x0 + 0.6, x1 - 0.6), -1.12, clampf(p.z, z0 + 0.8, z1 - 0.7))
				host.call("haul_in", "s9", [W(p.x, 0, p.z), lie], 4.6, {"look": lie + W(0.3, 3.4, -0.5), "then": func() -> void:
					host.call("sound", "slab", W(cx, 59.6, cz), 1.0)
					host.call("toast", "It has stopped", "A hand above my nose. Somebody has written on the underside, very small, where only a man lying down can read it.\n\nIt says *Are you comfortable?*", 8.0)
					host.call("haul_in", "s9", [lie, lie + W(0, 0.004, 0)], 6.5, {"then": func() -> void:
						host.call("set_flag", "fell.lid")
						up_again.call()
						host.call("haul_in", "s9", [lie, W(lie.x, 0.02, lie.z)], 3.4, {"look": W(BED.x, 1.4, 0.0)})})})
		elif go == 2:
			st["y"] = minf(1.0, float(st["y"]) + dt / 9.0)
		elif go == -1:
			st["y"] = maxf(0.0, float(st["y"]) - dt / 6.5)
			if float(st["y"]) == 0.0:
				st["go"] = 0
		st["g"] = move_toward(float(st["g"]), 1.0 if int(st["go"]) > 0 else 0.0, dt * (1.8 if int(st["go"]) > 0 else 0.5))
		gate.visible = float(st["g"]) > 0.0
		gate.transform = gh.translated(W(0, -3.62 * float(st["g"]), 0))
		lid.transform = home.translated(W(0, (LID1 - LID0) * float(st["y"]), 0)))
	z.set_meta("lid", st)
	z.call("use", W(BED.x, 0.50, -3.36), "Lift the lid", func(_c: Dictionary) -> bool:
		if int(st["go"]) != 0:
			return true
		st["go"] = 1
		host.call("sound", "chain", W(cx, 62.0, cz), 1.0)
		if not bool(host.call("has", "s9.chest")):
			host.call("set_flag", "s9.chest")
			host.call("give", "qud", 40)
			host.call("give", "die", 1)
			host.call("toast", "In the chest", "Forty quds, half a die from the Mint, and a nightcap that belongs to the Grand Vizier.\n\nBehind me a grille has come down. Above me something large is thinking.", 7.0)
		else:
			host.call("toast", "In the chest", "The nightcap.\n\nThe grille has come down again. It has a good memory.", 6.0)
		return true, {"kind": "use", "reach": 2.0, "id": "chest", "box": [BED.x - 0.63, 0.0, -3.88, BED.x + 0.63, 0.55, -3.36]})
	var seat := W(BED.x, -0.56, -4.42)
	z.call("use", W(BED.x + 0.9, 0.62, -4.2), "Sit down on the bed", func(_c: Dictionary) -> bool:
		var p: Vector3 = z.global_transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		host.call("haul_in", "s9", [p, seat], 0.9, {"look": W(BED.x, 1.2, 1.5), "then": func() -> void:
			up_again.call()
			host.call("set_flag", "sat.bed")
			host.call("toast", "It has stopped", "The bed sinks a finger's breadth. Somewhere in the wall a weight thinks better of it, and the ceiling goes back up.\n\nOne is told never to sit down on one's host's bed. It is good advice nearly everywhere.", 9.0)
			host.call("haul_in", "s9", [seat, seat + W(0, 0.004, 0)], 4.0, {"then": func() -> void:
				host.call("haul_in", "s9", [seat, W(BED.x + 1.3, 0.02, -3.35)], 1.1)})})
		return true, {"kind": "use", "reach": 2.8, "first": 2.5, "id": "sit", "until": func() -> bool: return int(st["go"]) != 1, "box": [-4.2, 0.0, -6.8, -1.1, 0.85, -4.1]})


static func _state_bed(k: Kit) -> void:
	k.push(k.at(W(BED.x, 0, BED.y)))
	k.bx("n.lac", -1.70, 0.0, -1.45, 1.70, 0.12, 1.42, 0.012, "b")
	k.bx("n.gilt", -1.55, 0.12, -1.40, 1.55, 0.40, 1.28, 0.016, "b")
	for j in 6:      # ivory and crimson along its foot
		var x := -1.55 + 3.10 * (j + 0.5) / 6.0
		k.bx("l.crimson", x - 0.22, 0.17, 1.28, x + 0.22, 0.35, 1.284, 0.0, "")
		var rose := PackedVector2Array()      # (a flower with eight leaves: as plain discs with a boss, six of them in a row were six eyes under the bed)
		for i in 64:
			var a := TAU * i / 64.0
			var rr := 0.030 + 0.036 * pow(absf(cos(a * 4.0)), 0.6)
			rose.append(V(x + cos(a) * rr, 0.26 + sin(a) * rr))
		O.slab(k, "n.gilt2", rose, 1.283, 1.289)
		k.lathe_z("l.crimson", W(x, 0.26, 1.288), 0.017, 0.006, 12)
	k.bx("c.crimson", -1.50, 0.40, -1.34, 1.50, 0.58, 1.24, 0.07, "b")
	# a cover thrown over the foot of it, heavy with gold
	var rows: Array = []
	for r in 13:
		var t := r / 12.0
		var row := PackedVector3Array()
		for c in 25:
			var u := c / 24.0 * 2.0 - 1.0
			var zz := lerpf(0.10, 1.26, minf(t * 1.35, 1.0))
			var yy := 0.592 + 0.012 * sin(u * 9.0 + t * 5.0) - 0.36 * smoothstep(0.74, 1.0, t)
			row.append(W(u * 1.54, yy + 0.02 * sin(u * 23.0) * smoothstep(0.7, 1.0, t), zz + 0.035 * smoothstep(0.74, 1.0, t) * (1.0 + 0.6 * sin(u * 23.0))))
		rows.append(row)
	O.cloth(k, "c.khal", rows)
	# more cushions than anybody has heads: the eight, and one
	for j in 9:
		var row := j / 4
		var x: float = [-1.08, -0.37, 0.36, 1.07, -0.90, -0.28, 0.40, 0.98, 0.06][j]
		var hh: float = [0.50, 0.42, 0.34][row]
		k.push(Transform3D(Basis(Vector3.UP, 0.14 * sin(j * 2.3)) * Basis(Vector3.RIGHT, -0.34 - 0.10 * row) * Basis(Vector3.BACK, 0.05 * sin(j * 4.1)), W(x, 0.565 + hh * 0.5, -1.13 + 0.25 * row)))
		_pillow(k, [0.74, 0.64, 0.46][row], hh, 0.18, "c." + str(EIGHT[j]) if j < 8 else "c.black")
		k.pop()
	# its head: a sun with a face in it, looking the other way
	var sun := PackedVector2Array()
	for j in 49:
		var a := PI * j / 48.0
		var rr := 1.02 + 0.10 * absf(sin(a * 12.0))
		sun.append(V(cos(a) * rr * 1.35, 0.52 + sin(a) * rr))
	sun.append(V(-1.50, 0.12))
	sun.append(V(1.50, 0.12))
	k.push(k.at(W(0, 0, -1.44)))
	O.slab(k, "n.gilt", sun, 0.0, 0.06)
	for j in 8:      # a lotus: eight petals of crimson with a gilt lip, and a ninth place in the middle that is only wood
		k.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), W(0, 0.92, 0.060)))
		for q: Array in [["n.gilt2", 1.0, 0.0, 0.020], ["l.crimson", 0.86, 0.020, 0.028]]:
			var pet := PackedVector2Array()
			for i in 19:
				var t := i / 18.0
				var a := lerpf(-1.0, 1.0, t)
				var y := 0.155 + 0.325 * (1.0 - pow(absf(a), 1.7))
				pet.append(V(a * 0.128 * float(q[1]) * (1.0 - 0.30 * pow(1.0 - absf(a), 3.0)) * lerpf(1.0, 0.62, pow(1.0 - absf(a), 2.0)) * 1.25, 0.155 + (y - 0.155) * float(q[1]) + 0.022 * (1.0 - float(q[1])) * 3.0))
			O.slab(k, q[0], pet, q[2], q[3])
		k.pop()
	k.lathe_z("n.gilt2", W(0, 0.92, 0.060), 0.150, 0.030, 40)
	k.lathe_z("n.beam", W(0, 0.92, 0.090), 0.118, 0.004, 40)
	k.pop()
	k.sol_box(-1.70, 0.0, -1.45, 1.70, 0.58, 1.42)
	# a low table and a lamp at either side
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 2.05, 0, -0.95)))
		k.sb("n.lac", -0.21, 0.0, -0.21, 0.21, 0.52, 0.21, 0.010, "b")
		k.bx("n.giltb", -0.215, 0.49, -0.215, 0.215, 0.503, 0.215, 0.0, "tb")
		k.pop()
		O.light_butter(k, W(s * 2.05, 0.52, -0.95), 0.0, 2.0)
	k.pop()


## a pillow, plump, its corners drawn out; it stands in the picture plane, its middle at the origin
static func _pillow(k: Kit, w: float, h: float, d: float, key: String) -> void:
	var n := 16
	for s: float in [1.0, -1.0]:
		var rows: Array = []
		for r in n + 1:
			var v := 1.0 - 2.0 * r / float(n)
			var row := PackedVector3Array()
			for c in n + 1:
				var u := 2.0 * c / float(n) - 1.0
				var full := pow(maxf((1.0 - pow(absf(u), 2.6)) * (1.0 - pow(absf(v), 2.6)), 0.0), 0.52)
				var x := u * w * 0.5 * (1.0 - 0.085 * (1.0 - v * v))
				var y := v * h * 0.5 * (1.0 - 0.085 * (1.0 - u * u))
				row.append(W(x, y, s * (0.004 + (d * 0.5 - 0.004) * full * (1.0 + 0.035 * sin(u * 11.0 + v * 5.0) * absf(u * v)))))
			rows.append(row)
		k.sheet(key, rows, false, s * -1.0)
	var cord := PackedVector3Array()
	for j in 65:
		var t := 4.0 * j / 64.0
		var e := int(t) % 4
		var f := (t - floorf(t)) * 2.0 - 1.0
		var q: Vector2 = [V(f, 1.0), V(1.0, -f), V(-f, -1.0), V(-1.0, f)][e]
		cord.append(W(q.x * w * 0.5 * (1.0 - 0.085 * (1.0 - q.y * q.y)), q.y * h * 0.5 * (1.0 - 0.085 * (1.0 - q.x * q.x)), 0.0))
	k.tube("n.gilt", cord, 0.0065, 6)


# ------------------------------------------------------------------ the room he uses
static func _cell(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	var x0 := 2.3
	var x1 := 5.4
	var z0 := -HALF
	var z1 := -2.2
	var o := {"at": V(3.85, -4.5), "revkey": "n.lime"}
	k.flat("f.board", rect(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.03), -0.003)      # (its last three centimetres lie under the hall's lacquer)
	k.sol_floor(rect(x0 - 0.35, z0 - 0.3, x1 + 0.3, z1 + 0.6), 0.0, 0.45)
	k.wall("n.lime", V(x0, z0), V(x0, z1), 0.35, 0.0, 2.7, [], o)
	k.wall("n.lime", V(x1, z0), V(x1, z1), 0.4, 0.0, 2.7, [], o)
	k.wall("n.lime", V(x0, z1 - 0.004), V(x1, z1 - 0.004), 0.05, 0.0, 2.7, [{"s": 4.6 - x0, "w": 0.95, "h": 2.1, "nosill": true}], o)
	k.wall("n.lime", V(x0, z0), V(x1, z0), 0.4, 0.0, 2.7, [{"s": 1.55, "w": 0.50, "h": 1.10, "y": 1.10}], o)
	# the window: half a metre wide on the inside, and three metres farther on, where the wall ends, as wide as a hand
	var zz0 := z0 - 0.38
	var zz1 := z0 - 3.00
	for s: float in [-1.0, 1.0]:
		k.quad("n.lime", W(3.85 + s * 0.25, 1.10, zz0), W(3.85 + s * SLIT, 1.10, zz1), W(3.85 + s * SLIT, 2.20, zz1), W(3.85 + s * 0.25, 2.20, zz0), W(-s, 0, -0.08).normalized())
		k.quad("n.cut", W(3.85 + s * 0.25, 1.10, zz1 - 0.06), W(3.85 + s * SLIT, 1.10, zz1 - 0.06), W(3.85 + s * SLIT, 2.20, zz1 - 0.06), W(3.85 + s * 0.25, 2.20, zz1 - 0.06), Vector3.FORWARD)
		k.quad("n.cut", W(3.85 + s * SLIT, 1.10, zz1), W(3.85 + s * SLIT, 1.10, zz1 - 0.06), W(3.85 + s * SLIT, 2.20, zz1 - 0.06), W(3.85 + s * SLIT, 2.20, zz1), W(-s, 0, 0))
	for q: Array in [[1.10, Vector3.UP], [2.20, Vector3.DOWN]]:
		k.quad("n.lime", W(3.60, q[0], zz0), W(4.10, q[0], zz0), W(3.85 + SLIT, q[0], zz1), W(3.85 - SLIT, q[0], zz1), q[1])
		k.quad("n.cut", W(3.85 - SLIT, q[0], zz1), W(3.85 + SLIT, q[0], zz1), W(3.85 + SLIT, q[0], zz1 - 0.06), W(3.85 - SLIT, q[0], zz1 - 0.06), q[1])
	k.quad("dawn9", W(3.85 - SLIT, 1.10, zz1 - 0.03), W(3.85 + SLIT, 1.10, zz1 - 0.03), W(3.85 + SLIT, 2.20, zz1 - 0.03), W(3.85 - SLIT, 2.20, zz1 - 0.03), Vector3.BACK)
	# a boarded ceiling with a square hole in it, out of the beams' line
	var hl := rect(LADDER.x - 0.46, LADDER.y - 0.42, LADDER.x + 0.46, LADDER.y + 0.42)
	for q: PackedVector2Array in [rect(x0 - 0.05, z0 - 0.05, x1 + 0.05, hl[0].y), rect(x0 - 0.05, hl[2].y, x1 + 0.05, z1 + 0.05), rect(x0 - 0.05, hl[0].y, hl[0].x, hl[2].y), rect(hl[2].x, hl[0].y, x1 + 0.05, hl[2].y)]:
		k.flat("n.plank", q, 2.6, false)
	for zz: float in [-6.1, -5.0, -3.9]:
		k.bx("n.beam", x0, 2.42, zz - 0.07, x1, 2.60, zz + 0.07, 0.012, "t")
	P.gates(z, "Cell", Transform3D(Basis(Vector3.UP, PI), W(4.6, 0, -1.95)), 0.93, 2.08, {"hue": "plain", "one": true, "near": 1.3, "sound": 0.3})      # (the only thing in the black room that nobody has lacquered)
	# the pallet: straw in a sack on six boards, a coat for a blanket, a brick
	k.bx("n.plank", 4.40, 0.10, -6.80, 5.34, 0.135, -4.92, 0.006, "")
	k.bx("n.cut", 4.44, 0.0, -6.76, 4.68, 0.10, -6.62, 0.006, "b")
	k.bx("n.cut", 5.06, 0.0, -6.76, 5.30, 0.10, -6.62, 0.006, "b")
	k.bx("n.beam", 4.40, 0.0, -5.02, 5.34, 0.10, -4.94, 0.006, "b")
	k.bx("c.sack", 4.43, 0.135, -6.77, 5.31, 0.225, -4.95, 0.045, "b")
	var rows: Array = []
	for r in 13:
		var t := r / 12.0
		var row := PackedVector3Array()
		for c in 13:
			var u := c / 12.0
			row.append(W(lerpf(4.42, 5.33, u), 0.238 + 0.022 * sin(u * 7.0 + t * 9.0) * sin(t * 11.0 + u * 3.0) + 0.030 * sin(PI * u) - 0.05 * smoothstep(0.9, 1.0, absf(u * 2.0 - 1.0)), lerpf(-6.05, -4.96, t)))
		rows.append(row)
	O.cloth(k, "c.wool", rows)
	k.push(k.at(W(4.87, 0.225, -6.56)))
	k.bx("c.sack", -0.24, 0.0, -0.13, 0.24, 0.085, 0.13, 0.038, "b")
	k.pop()
	k.sol_box(4.40, 0.0, -6.80, 5.36, 0.24, -4.92)
	# the shelf
	k.bx("n.plank", x0, 0.715, -5.75, x0 + 0.42, 0.750, -4.70, 0.006)
	for zz: float in [-5.60, -4.85]:
		k.bx("n.beam", x0, 0.52, zz - 0.03, x0 + 0.05, 0.715, zz + 0.03, 0.004, "")
		k.bx("n.beam", x0, 0.66, zz - 0.025, x0 + 0.34, 0.715, zz + 0.025, 0.004, "")
	O.light_butter(k, W(x0 + 0.14, 0.750, -5.60), 0.0, 1.4)
	k.sol_box(x0, 0.6, -5.75, x0 + 0.42, 0.75, -4.70)
	# the mask on its stand, and the broom that leans beside it
	var st := W(3.2, 0, -6.52)
	k.push(k.at(st, 0.28))
	k.bx("n.lac", -0.24, 0.0, -0.17, 0.24, 0.05, 0.17, 0.010, "b")
	k.lathe("n.lac", PackedVector2Array([V(0.06, 0.05), V(0.030, 0.10), V(0.022, 0.55), V(0.034, 0.60), V(0.022, 0.65), V(0.020, 1.05), V(0.036, 1.10), V(0.0, 1.13)]), 14)
	k.bx("n.lac", -0.20, 0.795, -0.13, 0.20, 0.815, 0.13, 0.006)
	# (a head of black wood with nothing on it: what the mask hangs on, and all there is when somebody has it on)
	_blank(k)
	k.pop()
	k.sol_box(2.95, 0.0, -6.72, 3.45, 1.2, -6.32)
	var hd := Kit.new()
	hd.put(Abbot.mask(hd), Transform3D.IDENTITY)
	var mask: Node3D = z.call("mover", "Mask", hd, k.at(st, 0.28) * Transform3D(Basis(Vector3.RIGHT, -0.05), W(0, 1.165, -0.004)))
	z.call("tick", func(_dt: float) -> void:
		var on := str(host.call("flag", "mask.whose", "")) == "his"
		if mask.visible == on:
			mask.visible = not on)
	k.put(P.broom(k), Transform3D(Basis(Vector3.BACK, 0.15) * Basis(Vector3.RIGHT, -0.13), W(3.72, 0.0, -6.62)))
	z.call("use", st + W(0.05, 1.22, 0.24), "Put on the mask", func(_c: Dictionary) -> bool:
		var had: bool = host.call("has", "mask")      # (the plain one, from the bench: one cannot wear two)
		host.call("wear_mask", true)
		host.call("toast", "The Shadow Abbot", ("One has to take the plain one off first, and there is nowhere to put it. A hand takes it. When one looks round there is only the broom.\n\n" if had else "") + "It is lighter than it looks. There is nothing written on the inside.\n\nIn the next room eight people stand up.", 9.5 if had else 7.0)
		return true, {"kind": "use", "reach": 1.6, "until": func() -> bool: return str(host.call("flag", "mask.whose", "")) == "his", "box": [2.95, 1.10, -6.72, 3.48, 1.66, -6.20]})
	z.call("use", st + W(0.05, 0.95, 0.24), "Hang up the mask", func(_c: Dictionary) -> bool:
		host.call("wear_mask", false)
		host.call("toast", "Nobody in particular", "In the next room eight people sit down again.", 4.0)
		return true, {"kind": "use", "reach": 1.6, "name": "A bare stand", "sub": "It is waiting", "until": func() -> bool: return str(host.call("flag", "mask.whose", "")) != "his", "box": [2.95, 0.0, -6.72, 3.48, 1.50, -6.25]})
	# pegs: a turban's length of cloth, a cord
	k.bx("n.beam", x1 - 0.03, 1.52, -4.75, x1, 1.60, -3.75, 0.004, "e")
	for j in 4:
		k.tube("n.pale", PackedVector3Array([W(x1 - 0.02, 1.56, -4.62 + 0.25 * j), W(x1 - 0.12, 1.585, -4.62 + 0.25 * j)]), 0.009, 7, true)
	k.put(P.cloak(k, 0, "c.wool"), k.at(W(x1 - 0.02, 1.60, -3.87), -PI * 0.5))
	z.call("omni", W(x0 + 0.40, 1.12, -5.45), FIRE, 1.55, 4.6, {"shadow": true, "fog": 0.2, "spec": 0.12, "att": 1.0})
	z.call("spot", W(x0 + 0.62, 1.55, -5.15), W(3.2, 1.36, -6.5), FIRE, 3.8, 2.8, 17.0, {"shadow": false, "fog": 0.0, "spec": 0.85, "att": 0.6, "edge": 1.6})      # (what of it finds the mask)
	z.call("lit", z.call("area", W(3.85, 1.65, z0 - 0.40), W(0, -0.12, 1), 0.48, 1.05, Color(0.62, 0.78, 1.0), 2.4, 4.5, {"spec": 0.2, "fog": 0.2}), "dawn", 0.05)
	_ladder(z, k)


## up through the ceiling of the cell, inside the partition's head, to a hatch in the roof beside the crown
static func _ladder(z: Node3D, k: Kit) -> void:
	var c := LADDER
	for q: Array in [[W(c.x - 0.46, 2.6, c.y - 0.42), W(c.x + 0.46, 2.6, c.y - 0.42), Vector3.BACK], [W(c.x + 0.46, 2.6, c.y - 0.42), W(c.x + 0.46, 2.6, c.y + 0.42), Vector3.LEFT], [W(c.x + 0.46, 2.6, c.y + 0.42), W(c.x - 0.46, 2.6, c.y + 0.42), Vector3.FORWARD], [W(c.x - 0.46, 2.6, c.y + 0.42), W(c.x - 0.46, 2.6, c.y - 0.42), Vector3.RIGHT]]:
		var p0: Vector3 = q[0]
		var p1: Vector3 = q[1]
		k.quad("n.tar", p0, p1, p1 + W(0, CROWN - 2.6, 0), p0 + W(0, CROWN - 2.6, 0), q[2])
	for s: float in [-1.0, 1.0]:
		k.tube("n.pale", PackedVector3Array([W(c.x + s * 0.21, 0.0, c.y + 0.30), W(c.x + s * 0.21, CROWN + 0.95, c.y + 0.36)]), 0.028, 8, true)
	for j in 24:
		var y := 0.28 + 0.29 * j
		k.tube("n.pale", PackedVector3Array([W(c.x - 0.21, y, c.y + 0.30 + 0.06 * y / CROWN), W(c.x + 0.21, y, c.y + 0.30 + 0.06 * y / CROWN)]), 0.017, 7)
	k.sol_box(c.x - 0.25, 0.0, c.y + 0.26, c.x + 0.25, 2.5, c.y + 0.40)
	var host: Node = z.get("host")
	z.call("use", W(c.x, 1.2, c.y + 0.24), "Climb the ladder", func(_c: Dictionary) -> bool:
		host.call("sound", "ladder", z.transform * W(c.x, 1.5, c.y), 0.8)
		host.call("haul_in", "s9", [W(c.x, 0.02, c.y - 0.05), W(c.x, CROWN + 0.06, c.y - 0.02), W(c.x - 0.55, CROWN + 0.05, c.y + 0.55), W(1.75, CROWN + 0.04, -1.75)], 5.2, {"look": W(0, CROWN + 1.9, 0.3)})
		return true, {"kind": "use", "reach": 1.8, "name": "A ladder", "sub": "The middles of the rungs are worn. One man, for years", "box": [c.x - 0.26, 0.0, c.y + 0.22, c.x + 0.26, 2.6, c.y + 0.42]})
	z.call("use", W(c.x - 0.30, CROWN + 0.75, c.y + 0.42), "Go down again", func(_c: Dictionary) -> bool:
		host.call("sound", "ladder", z.transform * W(c.x, CROWN, c.y), 0.8)
		host.call("haul_in", "s9", [W(1.95, CROWN + 0.04, -1.95), W(c.x - 0.35, CROWN + 0.05, c.y + 0.35), W(c.x, CROWN + 0.02, c.y - 0.02), W(c.x, 0.04, c.y - 0.10), W(c.x + 0.25, 0.03, c.y - 0.75)], 5.0, {"look": W(3.9, 1.3, -6.5)})
		return true, {"kind": "use", "reach": 1.7, "name": "A ladder", "box": [c.x - 0.30, CROWN, c.y - 0.42, c.x + 0.30, CROWN + 0.98, c.y + 0.42]})


# ------------------------------------------------------------------ the morning
static func _crown(z: Node3D, k: Kit) -> void:
	var ap := 3.1 * cos(PI / 8.0)      # how far its sides are from the middle
	var side := 2.0 * 3.1 * sin(PI / 8.0)
	var y := CROWN
	# the floor, with the eye in it: a ring of eight wedges, black boards, and a rail round the hole
	var rim := PackedVector2Array()
	var outer := PackedVector2Array()
	for j in 32:
		var a := TAU * j / 32.0
		rim.append(EYE + V(cos(a), sin(a)) * (EYE_R - 0.02))
		var d := V(cos(a), sin(a))
		var sec := wrapf(a, -PI / 8.0, PI * 2.0 - PI / 8.0)
		var mid := roundf(sec / (PI / 4.0)) * PI / 4.0
		outer.append(d * (3.42 * cos(PI / 8.0)) / cos(sec - mid))
	k.band("f.boardk", outer, rim, y)
	for q: Array in [[-3.3, -3.3, 3.3, EYE.y - EYE_R], [-3.3, EYE.y + EYE_R, 3.3, 3.3], [-3.3, EYE.y - EYE_R, EYE.x - EYE_R, EYE.y + EYE_R], [EYE.x + EYE_R, EYE.y - EYE_R, 3.3, EYE.y + EYE_R]]:
		k.sol_floor(rect(q[0], q[1], q[2], q[3]), y, 0.35)
	var ring := PackedVector2Array()
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		ring.append(EYE + V(cos(a), sin(a)) * (EYE_R + 0.14))
	for j in 8:
		O.rail(k, ring[j], ring[(j + 1) % 8], y, {"h": 0.80, "bay": 1.0, "no_last": true})
	# eight columns, eight arches, and out of each a different piece of the world
	var col := O.column(k, 2.55 + UP, 0.15, {"a": "tab.black", "b": "tab.black", "collar": "col.black", "span": 0.9})
	for j in 8:
		var a := TAU * j / 8.0
		var g := Transform3D(Basis(Vector3.UP, PI * 0.5 - a + PI), W(cos(a) * ap, y, sin(a) * ap))      # (+z looks inward)
		var open_ := j == 7 or j == 2      # (the ladder's side; and the south, where one walks out)
		k.push(g)
		O.cusped(k, "n.lac", side - 0.30, 2.62 + UP, {"spring": 1.75 + UP, "foils": 7, "depth": 0.16, "t": 0.12, "line": "n.gilt"})
		k.bx("n.lac", -side * 0.5, 2.62 + UP, -0.14, side * 0.5, 3.02 + UP, 0.06, 0.010, "")
		k.bx("n.giltb", -side * 0.5, 2.66 + UP, 0.06, side * 0.5, 2.675 + UP, 0.068, 0.0, "n")
		if not open_:
			if j != 4:      # (in the west there is the board)
				O.rail(k, V(-side * 0.5 + 0.10, 0.0), V(side * 0.5 - 0.10, 0.0), 0.0, {"h": 0.96, "bay": 1.0, "no_first": true, "no_last": true})
			k.sol_box(-side * 0.5, 0.0, -0.12, side * 0.5, 3.0, 0.04)
		k.pop()
		var c := TAU * (j + 0.5) / 8.0
		k.put(col, k.at(W(cos(c) * 3.08, y, sin(c) * 3.08), -c))
		k.sol_cyl(W(cos(c) * 3.08, y, sin(c) * 3.08), 0.20, 2.6 + UP)
	outside(k)
	# at its end one leans out over the last rail: the whole way one has come lies under one's chin, and nobody but a bird would see it over the rail
	z.call("lean", W(-0.30, 7.55, 10.45), W(0.0, y + 1.45, STAGE + 0.36), W(0.0, y + 1.45 - 40.0, STAGE + 0.36 + 40.0), "Look down", "Seventy metres. The rail has been tried", "The way you came",
		"The road, the stair between the eight, the gate, both courts.\n\nWhat the upper court is paved with is a wheel. Whoever crosses the yard goes over it twice a day and takes it for paving. Somebody sweeps it before anybody is up, from the left to the right, once for each of us. One would have to stand here to see what he is doing, and nobody has ever told me that he had.",
		{"reach": 1.2, "toward": W(-0.5, 6.3, 13.8)})
	# whoever is out on the boards stays on them, and whoever comes up the ladder does not go for a walk on the roof (one jumps higher than a rail)
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * WIDE, s * (WIDE + 0.12)), y, 2.86, maxf(s * WIDE, s * (WIDE + 0.12)), y + 2.6, STAGE + 0.1)
		k.sol_box(minf(s * WIDE, s * 1.2), y, 2.80, maxf(s * WIDE, s * 1.2), y + 2.6, 2.92)
	k.sol_box(-WIDE - 0.1, y, STAGE - 0.02, WIDE + 0.1, y + 2.6, STAGE + 0.12)
	k.sol_floor(rect(-WIDE - 0.1, 2.8, WIDE + 0.1, STAGE + 0.1), y, 0.35)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.25), W(0, y, 0)))
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * 0.98, s * 1.10), 0.0, -5.0, maxf(s * 0.98, s * 1.10), 2.6, -2.86)
	k.sol_box(-1.1, 0.0, -5.02, 1.1, 2.6, -4.90)
	k.sol_floor(PackedVector2Array([V(-1.0, -2.80), V(-1.0, -4.95), V(1.0, -4.95), V(1.0, -2.80)]), 0.0, 0.2)
	k.pop()
	# its roof from inside: eight ribs up to a ring; a night with stars in it
	y += UP
	for j in 8:
		var a := TAU * (j - 0.5) / 8.0
		var b := TAU * (j + 0.5) / 8.0
		var r0 := 3.25
		k.quad("n.night", W(cos(a) * r0, y + 3.0, sin(a) * r0), W(cos(b) * r0, y + 3.0, sin(b) * r0), W(cos(b) * 0.35, y + 4.75, sin(b) * 0.35), W(cos(a) * 0.35, y + 4.75, sin(a) * 0.35), W(-cos((a + b) * 0.5), -1.6, -sin((a + b) * 0.5)).normalized())
		k.tube("n.gilt", PackedVector3Array([W(cos(a) * 3.12, y + 3.0, sin(a) * 3.12), W(cos(a) * 0.33, y + 4.70, sin(a) * 0.33)]), 0.030, 7)
	k.push(k.at(W(0, y + 4.66, 0)))
	y -= UP
	k.lathe("n.gilt", PackedVector2Array([V(0.26, 0.04), V(0.28, -0.06), V(0.40, -0.02), V(0.40, 0.04)]), 24)
	k.lathe("n.lac", PackedVector2Array([V(0.0, 0.03), V(0.28, 0.0)]), 24)
	k.pop()
	# a bench for two, on the north-west side, where one has the mountains
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.25), W(-1.80, y, -1.80)))
	k.sb("n.lac", -0.85, 0.40, -0.17, 0.85, 0.46, 0.17, 0.010)
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.70 - 0.04, 0.0, -0.13, s * 0.70 + 0.04, 0.40, 0.13, 0.008, "b")
		k.push(k.at(W(s * 0.36, 0.4602, 0)))
		_worn(k, 0.17, 5 if s > 0.0 else 12, 0.62)
		k.pop()
	k.pop()
	_prism(z, k)


## what of the crown is seen from the courts and the roofs: the boards one walks out on, the black board in its west side, the hatch. The room draws it, and the shell as
## its blind while the room is away (bn_z_shell.gd, _openings). In the room's own axes: the pavilion's floor lies at CROWN
static func outside(k: Kit) -> void:
	var y := CROWN
	# to the south: over four metres of flat roof, through the gap in its parapet, and out over the tiles
	var n := 31
	var step := (STAGE - 3.12) / n
	for j in n:
		var q := 0.012 * sin(j * 7.3)
		k.bx("n.plank", -WIDE + q, y - 0.045, 3.12 + step * j + 0.004, WIDE + q, y, 3.12 + step * (j + 1) - 0.004, 0.005, "")
	for j in 4:
		k.bx("n.beam", -WIDE + 0.04, y - 0.080, 3.50 + 1.08 * j, WIDE - 0.04, y - 0.045, 3.62 + 1.08 * j, 0.0, "tb")
	for s: float in [-1.0, 1.0]:
		k.bx("n.beam", s * 0.46 - 0.075, y - 0.265, 7.28, s * 0.46 + 0.075, y - 0.045, STAGE + 0.06, 0.010, "tn")
		k.bx("n.giltb", s * 0.46 - 0.078, y - 0.268, STAGE + 0.045, s * 0.46 + 0.078, y - 0.042, STAGE + 0.066, 0.006, "")
		k.lathe_z("n.gilt2", W(s * 0.46, y - 0.155, STAGE + 0.066), 0.048, 0.016, 16)
		for zz: float in [8.55, 10.05]:      # (two pairs of legs on the slates, a shoe under each)
			var foot := y - (0.79 if zz < 9.0 else 1.55)
			k.bx("n.bas", s * 0.46 - 0.10, foot - 0.12, zz - 0.10, s * 0.46 + 0.10, foot + 0.055, zz + 0.10, 0.012, "b")
			k.taper("n.beam", PackedVector2Array([V(s * 0.46 - 0.055, zz - 0.055), V(s * 0.46 + 0.055, zz - 0.055), V(s * 0.46 + 0.055, zz + 0.055), V(s * 0.46 - 0.055, zz + 0.055)]), foot - 0.06,
				PackedVector2Array([V(s * 0.46 - 0.05, zz - 0.05), V(s * 0.46 + 0.05, zz - 0.05), V(s * 0.46 + 0.05, zz + 0.05), V(s * 0.46 - 0.05, zz + 0.05)]), y - 0.262, {"top": false, "bot": false})
	for zz: float in [8.55, 10.05]:
		k.bx("n.beam", -0.74, y - 0.35, zz - 0.06, 0.74, y - 0.262, zz + 0.06, 0.010, "")
	for s: float in [-1.0, 1.0]:
		O.rail(k, V(s * (WIDE + 0.02), 3.18), V(s * (WIDE + 0.02), STAGE), y, {"h": 0.96, "bay": 1.5})
	O.rail(k, V(-WIDE - 0.02, STAGE), V(WIDE + 0.02, STAGE), y, {"h": 0.96, "bay": 1.36, "no_first": true, "no_last": true})
	# on the last rail, in eights, eighty-six cuts
	for j in 86:
		var x := -0.555 + 0.0098 * j + 0.0265 * (j / 8)
		k.bx("n.pale", x - 0.0017, y + 0.936, STAGE - 0.045, x + 0.0017, y + 0.9412, STAGE + 0.006 + 0.004 * sin(j * 3.1), 0.0, "b")
	# two lines of flags from its end to the pavilion's eaves
	for s: float in [-1.0, 1.0]:
		O.flags(k, W(s * (WIDE + 0.02), y + 0.98, STAGE), W(s * 1.62, y + 3.85, 4.05), 0.42, {"gap": 0.56})
	# the board: it stands where the colours fall
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(LEDGE, y, 0)))
	k.bx("n.beam", -0.93, 0.50, -0.075, 0.93, 1.96, -0.030, 0.004, "")
	k.bx("n.tar", -0.86, 0.57, -0.040, 0.86, 1.89, 0.0, 0.0, "nb")
	for q: Array in [[-0.95, 0.46, 0.95, 0.57], [-0.95, 1.89, 0.95, 2.00], [-0.95, 0.57, -0.86, 1.89], [0.86, 0.57, 0.95, 1.89]]:
		k.bx("n.lac", q[0], q[1], -0.085, q[2], q[3], 0.022, 0.008, "")
	k.bx("n.gilt", -0.862, 0.568, 0.0, 0.862, 0.578, 0.012, 0.0, "nb")
	k.bx("n.gilt", -0.862, 1.882, 0.0, 0.862, 1.892, 0.012, 0.0, "nt")
	for s: float in [-1.0, 1.0]:
		k.bx("n.gilt", minf(s * 0.852, s * 0.862), 0.578, 0.0, maxf(s * 0.852, s * 0.862), 1.882, 0.012, 0.0, "ntb")
		k.bx("n.lac", s * 0.80 - 0.05, 0.0, -0.075, s * 0.80 + 0.05, 0.46, 0.012, 0.008, "tb")
	k.pop()
	# the hatch: a curb round the ladder's hole, its lid thrown back, and a rail round that
	var hx0 := LADDER.x - 0.46
	var hx1 := LADDER.x + 0.46
	var hz0 := LADDER.y - 0.42
	var hz1 := LADDER.y + 0.42
	var g := Transform3D(Basis(Vector3.UP, -PI * 0.25), W(0, y, 0))      # (-z is north-east)
	var far := PackedVector2Array()
	for q: Vector2 in [V(-1.0, -2.80), V(-1.0, -4.95), V(1.0, -4.95), V(1.0, -2.80)]:
		var p := g * W(q.x, 0, q.y)
		far.append(V(p.x, p.z))
	for q: PackedVector2Array in [rect(-9, -9, hx0, 9), rect(hx1, -9, 9, 9), rect(hx0, -9, hx1, hz0), rect(hx0, hz1, hx1, 9)]:
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(far, q):
			k.flat("f.boardk", piece, y - 0.004)
	for q: Array in [[hx0 - 0.06, hz0 - 0.06, hx1 + 0.06, hz0], [hx0 - 0.06, hz1, hx1 + 0.06, hz1 + 0.06], [hx0 - 0.06, hz0, hx0, hz1], [hx1, hz0, hx1 + 0.06, hz1]]:
		k.bx("n.beam", q[0], y - 0.02, q[1], q[2], y + 0.075, q[3], 0.006, "b")
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.20), W(LADDER.x, y + 0.08, hz0 - 0.065)))      # (it leans on the north side of its own frame)
	for j in 5:
		k.bx("n.plank", -0.50 + 0.2 * j + 0.003, 0.0, -0.035, -0.30 + 0.2 * j - 0.003, 0.88, 0.0, 0.004, "")
	for yy: float in [0.14, 0.66]:
		k.bx("n.beam", -0.46, yy, 0.0, 0.46, yy + 0.09, 0.028, 0.004, "n")
	k.tube("n.iron", PackedVector3Array([W(-0.05, 0.40, 0.002), W(-0.05, 0.36, 0.035), W(0.05, 0.36, 0.035), W(0.05, 0.40, 0.002)]), 0.006, 6, true)
	k.pop()
	k.push(g)
	for s: float in [-1.0, 1.0]:
		O.rail(k, V(s * 1.04, -3.02), V(s * 1.04, -4.96), 0.0, {"h": 0.96, "bay": 1.0})
	O.rail(k, V(-1.04, -4.96), V(1.04, -4.96), 0.0, {"h": 0.96, "bay": 1.04, "no_first": true, "no_last": true})
	for q: Array in [[-1.05, -4.98, 1.05, -4.92], [-1.05, -4.92, -0.99, -2.95], [0.99, -4.92, 1.05, -2.95]]:      # (the edge of its boards, on the flags)
		k.bx("n.beam", q[0], -0.09, q[1], q[2], 0.0, q[3], 0.004, "b")
	k.pop()


## the ninth lens: what the monks of the Rainbow Temple had for a relic, and the Ancients for a spare part. A bar of glass as long as a child, level, one end toward
## whoever comes up the ladder; the sun comes in at its long side, and out of the other go eight colours, down to the west, where there is a black board for them
static func _prism(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: Object = z.get("mats")
	var c := HANG
	var r: float = Ancient.PRISM.x
	var half: float = Ancient.PRISM.y
	# a chain from the boss, a yoke, two stirrups of black iron
	k.tube("n.iron", PackedVector3Array([W(0, CROWN + 4.66 + UP, 0), c + W(0, 0.62, 0)]), 0.010, 6)
	for j in 28:      # (its links, every other one across)
		var y := c.y + 0.64 + 0.092 * j
		if y < CROWN + 4.60 + UP:
			k.bx("n.iron2", -0.016 if j % 2 == 0 else -0.005, y - 0.038, -0.005 if j % 2 == 0 else -0.016, 0.016 if j % 2 == 0 else 0.005, y + 0.038, 0.005 if j % 2 == 0 else 0.016, 0.004, "")
	var q := Kit.new()
	q.lathe("n.iron2", PackedVector2Array([V(0.0, 0.42), V(0.030, 0.43), V(0.045, 0.48), V(0.028, 0.56), V(0.0, 0.64)]), 12)
	q.tube("n.iron2", PackedVector3Array([W(0, 0.40, -0.37), W(0, 0.445, -0.18), W(0, 0.46, 0.0), W(0, 0.445, 0.18), W(0, 0.40, 0.37)]), 0.013, 8, true)
	for s: float in [-1.0, 1.0]:      # (each goes round it like a strap: down its two sides and under)
		var zz := s * 0.33
		var a := r + 0.020
		var pts := PackedVector3Array([W(0, 0.41, zz), W(0, a + 0.05, zz), W(-a * 0.8660254, -a * 0.5, zz), W(a * 0.8660254, -a * 0.5, zz), W(0, a + 0.05, zz)])
		for j in 4:
			q.tube("n.iron2", PackedVector3Array([pts[j], pts[j + 1]]), 0.0075, 7, true)
		q.ball("n.iron2", pts[1], 0.017, 8)
		q.ball("n.giltb", W(0, 0.40, s * 0.385), 0.018, 8)
	var frame: Node3D = z.call("mover", "Cradle", q, Transform3D(Basis.IDENTITY, c))
	var g := Kit.new()
	var tri := PackedVector2Array()
	for j in 3:
		var a := PI * 0.5 + TAU * j / 3.0
		tri.append(V(cos(a), sin(a)) * r)
	O.slab(g, "crystal9", tri, -half, half)
	var glass: Node3D = z.call("mover", "Prism", g, Transform3D(Basis.IDENTITY, c))
	# what it does with the sun: through the air ...
	var f := Kit.new()
	f.bx("fan9", LEDGE, -1.52, -0.75, -0.07, 0.05, 0.75, 0.0, "")
	var fan: Node3D = z.call("mover", "Fan", f, Transform3D(Basis.IDENTITY, c))
	# ... and on the board, two millimetres before it (seen from the east only, by a shader that shows backs: so it is wound the other way)
	var b9 := Kit.new()
	b9.quad("bands9", W(LEDGE + 0.004, -1.60, -0.85), W(LEDGE + 0.004, -1.60, 0.85), W(LEDGE + 0.004, -0.30, 0.85), W(LEDGE + 0.004, -0.30, -0.85), Vector3.LEFT)
	var bands: Node3D = z.call("mover", "Bands", b9, Transform3D(Basis.IDENTITY, c))
	for nd: Node3D in [fan, bands]:
		for ch: Node in nd.find_children("*", "GeometryInstance3D", true, false):
			(ch as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var clear := m.call("mat", "crystal9") as ShaderMaterial
	var air := m.call("mat", "fan9") as ShaderMaterial
	var board := m.call("mat", "bands9") as ShaderMaterial
	# ... and what goes straight on, through the eye, falls on the table: one lamp with a picture before it
	var rays: SpotLight3D = z.call("spot", c + W(0, 0.1, 0), W(TABLE.x, 0.9, TABLE.y), Color(1, 1, 1), 12.0, 12.5, 15.0, {"shadow": true, "att": 0.25, "fog": 1.2, "spec": 0.1, "edge": 0.35, "live": true, "size": 0.0})
	rays.light_projector = _bands()
	z.call("lit", rays, "dawn", 0.0)
	var home := rays.transform
	var st := {"a": 0.0, "to": 0.0, "d": -1.0, "k": -1.0}
	z.call("tick", func(dt: float) -> void:
		var out: bool = host.call("has", "prism.taken")
		if glass.visible == out:
			glass.visible = not out
		rays.visible = not out and rays.light_energy > 0.01
		var dawn: float = host.call("dawn_k")
		var day: float = host.call("day_k")
		var there := 0.0 if out else dawn
		if absf(there - float(st["k"])) > 0.004:
			st["k"] = there
			air.set_shader_parameter("k", 0.55 * there)
			board.set_shader_parameter("k", 0.42 * there)
			fan.visible = there > 0.01
			bands.visible = there > 0.01
		if absf(day + 2.0 * dawn - float(st["d"])) > 0.01:
			st["d"] = day + 2.0 * dawn
			clear.set_shader_parameter("sun_col", Vector3(1.0, 0.55, 0.28) * dawn)
			clear.set_shader_parameter("low", Vector3(0.012, 0.015, 0.026).lerp(Vector3(0.42, 0.46, 0.52).lerp(Vector3(0.60, 0.42, 0.32), dawn), day))
			clear.set_shader_parameter("high", Vector3(0.004, 0.006, 0.014).lerp(Vector3(0.10, 0.17, 0.30), day))
		if absf(float(st["a"]) - float(st["to"])) > 0.0005:
			st["a"] = lerpf(float(st["a"]), float(st["to"]), clampf(dt * 1.6, 0.0, 1.0))
			var b := Basis(Vector3.UP, float(st["a"]))
			frame.transform = Transform3D(b, c)
			glass.transform = Transform3D(b, c)
			fan.transform = Transform3D(b, c)
			board.set_shader_parameter("turn", float(st["a"]))
			rays.transform = Transform3D(b, c) * Transform3D(Basis.IDENTITY, -c) * home)
	var gone := func() -> bool: return bool(host.call("has", "prism.taken"))
	z.call("use", c + W(0, -0.14, 0.44), "Turn the prism", func(_c: Dictionary) -> bool:
		st["to"] = float(st["to"]) - PI / 9.0
		host.call("sound", "glass", z.transform * c, 0.7)
		return true, {"kind": "use", "reach": 2.4, "id": "turn", "until": gone, "box": [c.x - 0.20, c.y - 0.16, 0.30, c.x + 0.20, c.y + 0.24, 0.56]})
	z.call("use", c + W(0, 0.06, 0.0), "Take down the prism", func(_c: Dictionary) -> bool:
		if not bool(host.call("give", "prism", 1)):
			host.call("toast", "The prism", "It is too much to carry with all the rest.", 4.0)
			return true
		host.call("set_flag", "prism.taken")
		host.call("sound", "glass", z.transform * c, 1.0)
		host.call("toast", "The ninth", "The colours go out, one after another, on the board and in the room below.\n\nIt hums. Very far down, something has noticed.", 8.0)
		return true, {"kind": "use", "reach": 2.4, "id": "take", "until": gone, "box": [c.x - 0.20, c.y - 0.12, -0.52, c.x + 0.20, c.y + 0.24, 0.29]})
	z.call("use", c + W(0, 0.10, 0.0), "Hang up the prism", func(_c: Dictionary) -> bool:
		if bool(host.call("hand_over", "prism")):
			host.call("set_flag", "prism.taken", false)
			host.call("sound", "glass", z.transform * c, 0.8)
		return true, {"kind": "use", "reach": 2.4, "id": "hang", "name": "An empty cradle", "until": func() -> bool: return not bool(host.call("has", "prism.taken")) or not bool(host.call("carries", "prism")), "box": [c.x - 0.20, c.y - 0.16, -0.45, c.x + 0.20, c.y + 0.66, 0.45]})
	# above the first colour there is nothing, and it is warm
	z.call("use", W(LEDGE + 0.05, c.y - 0.31, 0.18), "Hold a hand above the crimson", func(_c: Dictionary) -> bool:
		host.call("set_flag", "ninth.felt")
		host.call("toast", "The ninth", "Crimson is the first. Above it the board is black, and there is nothing to be seen on it.\n\nIt is warm.", 7.0)
		return true, {"kind": "use", "reach": 1.7, "until": func() -> bool: return float(host.call("dawn_k")) < 0.3 or bool(host.call("has", "prism.taken")) or bool(host.call("has", "ninth.felt")), "box": [-2.90, 6.94, -0.97, -2.70, 8.52, 0.97]})      # (the whole board: once one has felt it, one may read what is said of it)


static var _rainbow: ImageTexture = null
static func _bands() -> Texture2D:
	if _rainbow == null:
		var n := 256
		var im := Image.create_empty(n, n, false, Image.FORMAT_RGB8)
		var cols: Array = []
		for h: String in EIGHT:
			cols.append(BnPlan.HUES[h][1])
		for x in n:
			var t := (x + 0.5) / n * 9.4 - 0.7
			var j := int(floorf(t))
			var c := Color.BLACK
			if j >= 0 and j < 8:
				var u := t - j
				c = (cols[j] as Color) * (smoothstep(0.03, 0.20, u) * smoothstep(0.97, 0.80, u))
			for y in n:
				im.set_pixel(x, y, c.linear_to_srgb())
		_rainbow = ImageTexture.create_from_image(im)
	return _rainbow


# ------------------------------------------------------------------ light
## the one lamp's hood: a black wheel of eight gores, gilt underneath, so that nothing of it is wasted on whoever stands round the table
static func _shade(k: Kit) -> String:
	if not k.has_part("shade9"):
		var p := k.part("shade9", 0.0)
		p.lathe("n.lac", PackedVector2Array([V(0.62, -0.10), V(0.62, -0.085), V(0.40, 0.03), V(0.14, 0.11), V(0.05, 0.15), V(0.05, 0.22), V(0.0, 0.24)]), 32)
		p.lathe("n.gilt", PackedVector2Array([V(0.0, 0.09), V(0.12, 0.085), V(0.38, 0.012), V(0.615, -0.10)]), 32)
		p.lathe("n.brz", PackedVector2Array([V(0.0, -0.092), V(0.050, -0.088), V(0.082, -0.066), V(0.078, -0.060), V(0.0, -0.070)]), 16)      # (the bowl under its flame, for when it is out)
		for j in 8:
			var a := TAU * j / 8.0
			p.tube("n.giltb", PackedVector3Array([W(cos(a) * 0.63, -0.09, sin(a) * 0.63), W(cos(a) * 0.40, 0.042, sin(a) * 0.40), W(cos(a) * 0.12, 0.122, sin(a) * 0.12)]), 0.007, 5)
		for j in 4:
			var a := TAU * (j + 0.5) / 4.0
			p.tube("n.iron", PackedVector3Array([W(cos(a) * 0.05, 0.19, sin(a) * 0.05), W(cos(a) * 1.6, H - 2.62, sin(a) * 1.6)]), 0.006, 5)
	return "shade9"


static func _light(z: Node3D, k: Kit) -> void:
	# one lamp over the country
	k.put(_shade(k), k.at(W(TABLE.x, 2.62, TABLE.y)))
	var fl := Kit.new()
	fl.lathe("g.oil", PackedVector2Array([V(0.0, -0.068), V(0.050, -0.060), V(0.070, -0.035), V(0.056, 0.02), V(0.0, 0.03)]), 16)
	var flame: Node3D = z.call("mover", "Flame9", fl, Transform3D(Basis.IDENTITY, W(TABLE.x, 2.62, TABLE.y)))
	for c: Node in flame.find_children("*", "GeometryInstance3D", true, false):
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var table: Array = []
	table.append(z.call("spot", W(TABLE.x, 2.50, TABLE.y), W(TABLE.x, 0.0, TABLE.y + 0.0001), Color(1.0, 0.86, 0.66), 0.55, 5.0, 64.0, {"shadow": true, "att": 0.45, "fog": 0.18, "spec": 0.25, "edge": 0.45, "size": 0.03, "bias": 0.015, "nbias": 0.5, "live": true}))
	# the reader's lamp on the book's stand at the table's head: low, along the whole country, so that every mountain in it has its shadow
	z.call("spot", W(-3.40, 1.47, 0.96), W(1.4, 0.78, 3.2), Color(1.0, 0.78, 0.50), 2.6, 7.5, 46.0, {"shadow": true, "att": 0.35, "fog": 0.06, "spec": 0.2, "edge": 0.6, "size": 0.02, "bias": 0.012, "nbias": 0.4})
	# ... and what gets out level under its hood: the floor, the great chair's shadow on the wall by the door, and the walls up to where the hood stops it. (A black room is
	# seen by its floor and by a line of light at the height of a man's hat)
	table.append(z.call("omni", W(TABLE.x, 2.44, TABLE.y), Color(1.0, 0.86, 0.66), 3.0, 14.0, {"shadow": true, "cube": true, "att": 0.9, "fog": 0.14, "spec": 0.015, "size": 0.04, "live": true}))
	table.append(z.call("area", W(TABLE.x, 1.16, TABLE.y), Vector3.UP, TL - 0.6, TW - 0.6, Color(1.0, 0.85, 0.66), 0.80, 9.0, {"spec": 0.0, "fog": 0.0, "live": true}))
	# whoever opens the shutters by day lets the wind in, and the wind puts it out: the Sultanate has its light from where it has it out of doors
	var host: Node = z.get("host")
	var was := {"k": 1.0, "e": table.map(func(l: Light3D) -> float: return l.light_energy)}
	z.call("tick", func(dt: float) -> void:
		var h: float = host.get("sim_hour")
		var on := not (bool(host.call("has", "s9.east")) and h > 6.0 and h < 17.6)
		var to := 1.0 if on else 0.0
		if float(was["k"]) == to:
			return
		was["k"] = move_toward(float(was["k"]), to, dt * (0.9 if on else 0.55))
		var q: float = was["k"]
		for j in table.size():
			(table[j] as Light3D).light_energy = float(was["e"][j]) * q * q
			(table[j] as Light3D).visible = q > 0.0
		flame.visible = q > 0.02
		flame.transform = Transform3D(Basis.IDENTITY.scaled(W(1.0, 0.25 + 0.75 * q, 1.0)), W(TABLE.x, 2.62, TABLE.y)))
	# the sleeping lamps of the state bed, low, so that the ceiling can come down over them
	for s: float in [-1.0, 1.0]:
		z.call("omni", W(BED.x + s * 2.0, 1.02, BED.y - 0.62), FIRE, 2.8, 6.0, {"shadow": s > 0.0, "fog": 0.2, "spec": 0.0, "att": 0.9})
	z.call("spot", W(BED.x, 3.5, -2.35), W(BED.x, 0.6, BED.y), Color(1.0, 0.82, 0.58), 1.5, 7.0, 40.0, {"shadow": false, "fog": 0.0, "spec": 0.0, "att": 0.5, "edge": 0.7})
	# the sun, for whoever opens the shutter: low, from the true east, along the whole of the Sultanate
	var sun: SpotLight3D = z.call("spot", W(HALF + 17.0, 4.35, TABLE.y - 2.2), W(-1.2, 0.86, TABLE.y + 0.25), Color(1.0, 0.62, 0.34), 1.9, 40.0, 7.5, {"shadow": true, "att": 0.0, "fog": 0.0, "spec": 0.4, "soft": 0.03})
	z.call("lit", sun, "dawn", 0.0)
	z.call("shafts", "EastSun", Transform3D(Basis(Vector3.UP, PI * 0.5), W(HALF, 0, TABLE.y)), [[0.0, 2.2, 0.95, 2.5, 0.0, 0]], sun, W(-HALF, 0.0, Z0), W(HALF, H, HALF), {"k": 0.0034, "thick": 3.1, "grey": 0.25})
	# with the lamp blown out, the room has its morning from two things: the sky in the opening, and the country itself, which throws back what lies on it
	var pane: Light3D = z.call("area", W(HALF + 2.0, 2.2, TABLE.y), W(-1, 0, 0), 2.1, 2.4, Color(0.62, 0.76, 1.0), 2.6, 11.0, {"spec": 0.1, "fog": 0.05, "shadow": true, "live": true, "name": "EastPane"})
	var back: Light3D = z.call("area", W(TABLE.x + 0.5, 1.22, TABLE.y), Vector3.UP, TL - 1.0, TW - 0.8, Color(1.0, 0.74, 0.50), 1.0, 9.5, {"spec": 0.0, "fog": 0.0, "live": true, "name": "EastBack"})
	var open := {"k": -1.0}
	z.call("tick", func(dt: float) -> void:
		var dawn: float = host.call("dawn_k")
		var day: float = host.call("day_k")
		var to := (0.24 * day + 0.76 * dawn) if bool(host.call("has", "s9.east")) else 0.0
		if absf(float(open["k"]) - to) < 0.001:
			return
		open["k"] = to if float(open["k"]) < 0.0 else move_toward(float(open["k"]), to, dt * 0.42)
		var q: float = open["k"]
		pane.light_energy = 2.6 * q
		back.light_energy = 1.0 * q * q
		pane.visible = q > 0.0
		back.visible = q > 0.0)
	if z.has_node("EastSun"):
		((z.get_node("EastSun") as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("open", 0.0)
	# the crown: the sky does it; a grey hour's worth of help
	z.call("lit", z.call("omni", W(0.6, CROWN + 2.2, -0.9), Color(0.72, 0.80, 1.0), 0.55, 6.0, {"fog": 0.0, "spec": 0.1, "att": 0.8}), "dawn", 0.10)
	z.call("bounce", W(0.0, 2.83, 0.0), W(14.2, 7.1, 14.2), {"energy": 1.45})      # (all three rooms: the walls between them are thicker than its cells. It ends under the pavement of the crown)
	z.call("bounce", W(-8.8, 1.4, 7.2), W(3.0, 3.0, 3.0), {"energy": 1.0, "sub": VoxelGI.SUBDIV_64, "more": true})      # the broom cupboard
	z.call("probe", W(0, 2.65, 2.65), W(13.8, 5.3, 8.6), {"off": W(0, -0.9, 0), "interior": true})
	z.call("probe", W(3.85, 1.3, -4.55), W(3.2, 2.7, 4.8), {"interior": true})
	z.set_meta("airs", [{"box": AABB(W(-4.4, CROWN - 0.1, -5.6), W(10.0, 5.6 + UP, 17.6)), "sky": true, "fog": 1.5, "exp": 1.0, "amb": 0.10}, {"box": AABB(W(-9.6, -0.5, -7.4), W(19.2, 6.6, 16.4)), "sky": true, "pane": true}])      # (and behind his window it is getting light)


# ------------------------------------------------------------------ the last page
## what the Keeper has written down about whoever is reading it
static func last_page(host: Node) -> Array:
	var had := func(f: String) -> bool: return bool(host.call("has", f))
	var t := host.get("touch") as Object
	var inv := t.get("inv") as RefCounted
	var items: Dictionary = (t.get("wares") as GDScript).get("ITEMS")
	var got: Array = []
	for id: String in items:
		var full := id if id.begins_with("bn_") else "bn_" + id
		var n := int(inv.call("count", full))
		if n > 0 and not full in ["bn_strip", "bn_cord", "bn_bowl"]:
			got.append("*%s* %s" % [["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"][n] if n < 10 else str(n), str((items[id] as Dictionary).get("n", id))])
	var out: Array = []
	# (she does not say he, and does not say she: she has not been told)
	out.append("**Come in by the gate, on the evening of the day:** one pilgrim, uninitiated, polite. A strip of yak hair, a cord of eight threads, a bowl.\n\nWas met at the gate, at the wheels, at the edge of the practice floor, and once at the bottom of the house, by an old man with a broom, and did not ask him anything. Nobody does.")
	var s := ""
	for q: Array in [["fell.soot", "Turned the wheel to the right, for a blessing."], ["fell.cushion", "Knelt on the cushion."], ["alms.given", "Gave to the bowl."], ["fell.stones", "Trod where others had trodden."], ["fell.stair", "Took the stair by its middle, like a guest."],
			["fell.balance", "Weighed more than was said."], ["fell.tea", "Drank what was poured."], ["fell.mirror", "Took a looking-glass for a door, and the other way about."], ["fell.song", "Walked on the carpet that was laid for guests."], ["fell.floor", "Bowed to the Abbot. The Abbot was a stick."],
			["fell.honour", "Accepted the honour."], ["fell.lid", "Opened a man's chest, standing up."], ["deep.eyes", "Looked the Guest in the eyes, as one should."]]:
		if had.call(q[0]):
			s += "- " + str(q[1]) + "\n"
	out.append("**Manners:**\n\n" + (s if s != "" else "- None. I have never been able to write that before.\n") + ("\nSat down on the state bed without being asked. That makes three.\n" if had.call("sat.bed") else "") + ("\nPut on the mask. It was seen to fit.\n" if had.call("mask.once") or had.call("mask") else ""))
	# what nobody had laid out for one
	var d := ""
	for q: Array in [["stone.put", "Put a stone on the heap at the bend, for whoever comes next. It is the only one this year."], ["stood.all", "Stood where the ninth stood. The eight lamps went out. Nobody here saw it, everybody says."], ["swept", "Swept some of the yard, nine strokes at a time, from the left."],
			["broom.mended", "Put a new bundle on the broom, wound to the left. He has shown it to me twice."], ["ninth.lit", "Lit the ninth lantern. It burned to nine. I have not entered the oil."], ["shelf.slept", "Slept over the mules, under the eighteen metres. It has been pulled straight again."], ["comb.slept", "Lay down in the hole that is kept made up, and was tied in."], ["dojo.thrown", "Was thrown. Got up."],
			["course.done", "Rang the bell at the end of the Kindnesses. One hears it in this room."], ["let.go", "Let a flag go. There was a name on it."], ["ninth.felt", "Held a hand above the crimson. I asked what was there. Nothing, I was told, and it was warm."], ["wheel.drawn", "Drew the wheel on the wall of the first cell, from memory, and had eight ninths of it right."], ["pot.moved", "Moved a teapot from heap to heap, to be of help. The Purse chose the one that it was on."], ["as.other", "Went up from the fifth storey as somebody else. He has a bad eye and sells tin spoons."], ["hands.black", "Has black hands. It will be spring before that is over."],
			["crawl.out", "Has been out by the way that is not shown to anybody, on hands and knees, and came round and knocked at the front."]]:
		if had.call(q[0]):
			d += "- " + str(q[1]) + "\n"
	if d != "":
		out.append("**And without anybody's having laid it out:**\n\n" + d)
	var lines := "**Taken out, in the coat, in the sleeves and in the hat:**\n\n"
	if got.is_empty():
		lines += "Nothing at all. I have been through the coat twice."
	else:
		for j in mini(got.size(), 14):
			lines += "- " + str(got[j]) + "\n"
		if got.size() > 14:
			lines += "- and %d other things that had been stolen before\n" % (got.size() - 14)
		lines += "\nHe says that it is all right, and that I should put it down as *lent*."
	out.append(lines)
	if had.call("guest.gone"):
		out.append("**Let out:** No. 1.\n\nIt was here before the house. I had no column for it, and I have ruled one now, and there is nothing to put in it.\n\nLast night I had a dream. I had forgotten how they go. It was about a camel.")
	else:
		out.append("There is a line left at the foot of this page. He asks what you would like to be called.\n\nHe asks everybody. I said a number.")
	return out
