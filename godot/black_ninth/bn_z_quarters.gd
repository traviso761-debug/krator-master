extends RefCounted
## c. THE COMB (PLAN.md, section 4): where they sleep, eat, wash and sing. Its one image: a nave between two walls of six-sided holes, four high, as bees build; a line
## of red lamps down the middle; over some of the mouths a cap of felt with a light behind it and somebody's shadow on that; and from every mouth a black thread,
## straight down, through the floor. Black, charcoal, bone, undyed wool: there is no colour here. They are given theirs one at a time (bn_z_under.gd).
## Axes: x east, z south, the zone's own nought is the upper court's floor; its rooms lie F over that (every kit here is pushed up by F, and Q() does it to a point).
##   qua.chant    the Hall of Sitting Scripts: eight falls of the Song that end as what one sits on, and a ninth with nothing on it
##   qua.comb     the Comb: 9 columns of holes, 4 high, 2 sides: 72; the ninth column of either side has no sleepers. Its way to the court goes through the ninth
##   qua.kitchen, qua.wash, the lobby, and what people keep: bn_quarters_rooms.gd
##   flags        comb.slept (one has lain in the hole that is made up), guest.gone (bn_z_deep.gd: the threads are slack, the ninth lamp burns)

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const Rooms := preload("res://black_ninth/bn_quarters_rooms.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const Ancient := preload("res://black_ninth/bn_ancient.gd")

const F := 0.3
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.76, 0.48)
const RED := Color(1.0, 0.060, 0.032)

# the comb: a mouth is a hexagon lying on its flat; every other column stands half a tier higher
const CX := 3.0                  # the two faces
const CZ0 := -47.4
const CZ1 := -23.4
const CTOP := 8.6
const PITCH := 8.0 / 3.0
const TIER := 1.70
const HF := 0.975                # half its flat, half its width, half its height
const TIP := 1.552
const HH := 0.77
const RIM := 0.08                # half of what is left standing between two
const DEEP := 2.6
const END := PITCH * 0.5 - RIM   # where the outermost ones are cut off by the end walls
## tier 3 to tier 0, north to south. c capped; o open and nobody home; t open, and a light in it; s open, and somebody's feet; g lined with felt (they snore); x bricked
## up; n without so much as a curtain; v made up, for whoever asks; d the way out
const WEST := ["ccccccccx", "ccocccccn", "ctcocsccx", "gctcsctov"]
const EAST := ["ccccccccn", "cccoccccx", "ccoctccod", "gtcsccstd"]

const KEYS := ["flame", "flame.b", "g.ember", "p.lant", "p.oil", "p.shade", "p.dark", "p.bone", "obs", "parch", "water", "h.bone", "h.mute", "tab.black", "tab.char", "col.raw", "cap", "s.skin", "s.wool", "s.net",
	"comb.lime", "comb.floor", "comb.in", "comb.wall", "chant.wall", "chant.lime", "wool.raw", "wool.trod", "worn", "wet9", "wrap.0", "wrap.1", "wrap.2", "wrap.3", "wrap.4", "wrap.5", "wrap.6", "wrap.7", "clay", "clay.soot", "copper", "comb.smoke", "comb.pale", "flour", "bath", "c.violet", "c.green", "l.crimson", "leaf.roll", "cloak.blk", "trough.0", "trough.1", "trough.2", "trough.3", "trough.4", "trough.5", "trough.6", "trough.7", "trough.8", "wash.0", "wash.1", "wash.2", "wash.3", "wash.4", "wash.5", "wash.6", "wash.7", "wash.8"]


const NOTES := [
	# the Hall of Sitting Scripts
	{"kind": "look", "id": "verses", "name": "No. 441", "say": "Look at the scripts", "sub": "Eight of them, let down from the roof until they are a floor", "p": Vector3(-3.3, 1.6, -8.9), "toward": Vector3(-6.6, 3.4, -7.8), "reach": 2.1, "view": true, "box": [-6.7, 0.3, -8.4, -6.5, 7.8, -6.4], "tag": [-4.320, 1.74, -9.1, 90.0],
		"text": "*No. 441. The Song.* They begin at the end, and go down, so it is the opening verse that is under them, and it is worn through.\n\nNone of them can tell me how it starts. I know how it starts. I have not been asked."},
	{"kind": "look", "id": "mute", "name": "No. 442", "say": "Look at the ninth", "sub": "It is the right length, and it is quite black", "p": Vector3(0.9, 1.6, -19.95), "toward": Vector3(0.0, 3.2, -20.9), "reach": 1.9, "view": true, "box": [-1.35, 0.4, -20.95, 1.35, 8.15, -20.80], "tag": [1.12, 1.72, -20.857, 0.0],
		"text": "*No. 442. The ninth part.* There is nothing on it. They stop when they come to it for as long as a verse takes, and look at it.\n\nIt is the only verse they do not get wrong."},
	{"kind": "look", "id": "mat9", "name": "No. 478", "say": "Look at the mat", "sub": "It is turned the other way", "p": Vector3(-1.05, 1.5, -19.45), "toward": Vector3(-0.1, 0.35, -20.1), "reach": 1.7, "plate": [-0.46, 0.336, -20.60, 0.46, -19.68],
		"text": "*No. 478. A mat, black.* Whoever sits on it has the eight of them before him, and the ninth part at his back, and is the only one in the hall who cannot see that there is nothing on it.\n\nI brush it up with my hand, in the evening. In the morning somebody has sat on it."},
	{"kind": "look", "id": "gong", "name": "No. 443", "say": "Read the tag", "sub": "It is tied to the frame", "p": Vector3(-5.6, 1.6, -12.4), "toward": Vector3(-6.35, 1.7, -12.3), "reach": 1.7, "box": [-6.32, 1.4, -12.45, -6.2, 1.9, -12.15], "tag": [-6.308, 1.72, -12.30, 90.0],
		"text": "*No. 443. A gong.* It hung in a customs house on the Gihon, and was struck when somebody was found to have something under his hat.\n\nHere it is struck for supper. It still makes everybody look at everybody else."},
	{"kind": "look", "id": "drum", "name": "No. 444", "say": "Read the tag", "sub": "Somebody has written *eight* on it, and underlined it", "p": Vector3(1.55, 1.6, -1.75), "toward": Vector3(0.9, 1.6, -0.75), "reach": 1.7, "box": [0.72, 1.4, -0.86, 1.0, 1.95, -0.73], "tag": [0.86, 1.74, -0.742, 180.0],
		"text": "*No. 444. The great drum.* It is beaten eight times.\n\nI asked what happens if it is beaten nine times. I was told that it is a good question, and who else had I put it to?"},
	{"kind": "look", "id": "lamps", "name": "No. 445", "say": "Count the lamps", "sub": "Nine to a row, and one in each that is not lit", "p": Vector3(0.95, 1.4, -13.2), "toward": Vector3(0.0, 0.75, -13.65), "reach": 1.7, "view": true, "box": [-0.24, 0.3, -15.2, 0.24, 0.98, -12.1], "tag": [0.202, 0.70, -12.45, 90.0],
		"text": "*No. 445. Lamps, seventy-two.* Sixty-four of them are lit by the one whose it is, when he has sat down. The other eight are for whoever has gone upstairs.\n\nOne can see in this way who is out, and for how long. It is not forbidden to count. It is only not mentioned."},
	{"kind": "look", "id": "horns", "name": "No. 446", "say": "Look at the horns", "sub": "One for each side", "p": Vector3(-3.85, 1.5, -1.65), "toward": Vector3(-4.05, 1.1, -0.65), "reach": 1.7, "view": true, "box": [-5.75, 0.3, -0.95, -2.15, 1.45, -0.35],
		"text": "*No. 446. Two horns.* They are a hand apart in pitch, on purpose. If one stands between them one can feel one's teeth.\n\nThe one who made them was asked to make a pair. He says that he did."},
	# the Comb
	{"kind": "look", "id": "holes", "name": "No. 447", "say": "Read the tag", "sub": "It is at the end of a very long room", "p": Vector3(-1.4, 1.6, -24.35), "toward": Vector3(-1.35, 1.8, -23.4), "reach": 1.6, "box": [-1.5, 1.5, -23.5, -1.2, 2.0, -23.38], "tag": [-1.35, 1.86, -23.402, 180.0],
		"text": "*No. 447. The Comb.* Seventy-two holes, and sixty-four people. A novice has one from the day he is given his first dye. It is as long as he will ever be, and he is told so.\n\nThey are laid head inward. It is so that they are easy to count."},
	{"kind": "look", "id": "bricks", "name": "No. 448", "say": "Read the tag", "sub": "It hangs from the third brick", "p": Vector3(-2.1, 1.8, -25.2), "toward": Vector3(-2.95, 2.75, -24.9), "reach": 1.9, "box": [-3.05, 2.2, -25.75, -2.85, 3.8, -23.5], "tag": [-3.000, 2.98, -25.02, 90.0],
		"text": "*No. 448. Walled up, three.* When one of them takes the ninth dye his bed is put on the fire, and what he had hung at the mouth goes in, and it is bricked up. He watches.\n\nThe same night somebody always takes the bricks out again, and looks, and puts them back. It is always the same man. He is never good at it."},
	{"kind": "look", "id": "slept", "name": "No. 449", "say": "Look up there", "sub": "It has no curtain, and nothing hangs by it", "p": Vector3(-1.4, 1.7, -25.9), "toward": Vector3(-3.0, 4.75, -24.9), "reach": 1.7, "view": true, "box": [-3.1, 3.9, -25.8, -2.9, 5.5, -23.5],
		"text": "*No. 449.* It belonged to a boy who said at breakfast that he had slept well.\n\nHe was asked to say it again. He had dreamt of a boat. He was gone by noon, with a mule, and money, and nobody was at all unkind to him. They have never let anybody into it since."},
	{"kind": "look", "id": "kept", "name": "No. 451", "say": "Look at what hangs there", "sub": "There is one at every mouth", "p": Vector3(-2.15, 1.7, -35.4), "toward": Vector3(-2.95, 1.95, -35.4), "reach": 1.7, "view": true, "box": [-3.02, 1.55, -36.4, -2.85, 2.2, -34.4],
		"text": "*No. 451. What they came with, sixty-four.* One may keep one thing, if it is of no use. A bell, a shoe, a key to something that has been burnt down.\n\nThey do not talk about them. If a thing is taken down for one night, to be cleaned, its owner cannot find his own hole in the dark."},
	{"kind": "look", "id": "threads", "name": "No. 452", "say": "Look at the threads", "sub": "One from every sill, and through the floor", "p": Vector3(2.0, 1.4, -33.3), "toward": Vector3(2.95, 1.0, -32.73), "reach": 1.6, "view": true, "box": [2.88, 0.3, -33.4, 2.98, 1.4, -32.1], "tag": [2.997, 1.36, -33.42, -90.0],
		"text": "*No. 452. Thread, black, sixty-four lengths.* It is tied to the great toe when he lies down. The novices are told that it is so that they do not roll out.\n\nI measured one. I had let out four hundred paces of it when something at the other end asked for it back."},
	{"kind": "look", "id": "felt", "name": "No. 466", "say": "Look at the felt", "sub": "It is worn through in one place", "p": Vector3(0.45, 1.5, -25.9), "toward": Vector3(-0.34, 0.30, -25.02), "reach": 1.7, "plate": [-0.54, 0.318, -25.32, -0.14, -24.72],
		"text": "*No. 466.* Felt, nine lengths, so that nobody hears who goes out. It is turned every spring.\n\nIt wears through in one place, before the bricks. I sat up a winter to see who it is. Nobody stops there. Some of them walk a little round it."},
	{"kind": "look", "id": "ninthlamp", "name": "No. 453", "say": "Look up", "sub": "The last of nine lamps", "p": Vector3(0.0, 1.8, -25.9), "toward": Vector3(0.0, 6.0, -24.73), "reach": 1.7, "view": true,
		"text": "*No. 453. The ninth lamp.* It is lit when somebody in here dreams.\n\nIt has oil in it. I trim the wick on *Sa'arḍē*. In eleven years I have not had to do it twice."},
	{"kind": "look", "id": "stools", "name": "No. 454", "say": "Look at the stool", "sub": "There are two, and they have one leg each", "p": Vector3(1.35, 1.2, -45.6), "toward": Vector3(1.95, 0.6, -46.45), "reach": 1.6, "box": [1.75, 0.3, -46.65, 2.15, 0.84, -46.25],
		"text": "*No. 454. Two stools.* For the two who snore. Whoever snores keeps the watch, since he would be the one to keep everybody awake; and if he goes to sleep at it, he falls over, and is awake.\n\nIt is thought very humane. I have heard them fall every night for eleven years."},
	{"kind": "look", "id": "ladder", "name": "No. 455", "say": "Read the tag", "sub": "It is on a ladder with wheels", "p": Vector3(1.45, 1.6, -28.0), "toward": Vector3(2.1, 1.7, -28.55), "reach": 1.6, "box": [2.0, 1.45, -28.68, 2.25, 1.95, -28.35], "tag": [2.112, 1.80, -28.52, -90.0],
		"text": "*No. 455. Two ladders.* Nobody who lives here uses the ladder. They go up by the edges, in the dark, in their socks.\n\nIt is oiled every week. It is for the cook."},
	{"kind": "look", "id": "shoes", "name": "No. 456", "say": "Look at the shoes", "sub": "Eight pairs to a bay, all with their toes to the wall", "p": Vector3(-2.0, 1.1, -38.6), "toward": Vector3(-2.95, 0.7, -38.07), "reach": 1.7, "box": [-3.05, 0.3, -39.35, -2.85, 1.25, -36.8],
		"text": "*No. 456. Shoes, sixty-four pairs.* Toes to the wall, so that one cannot get into them in a hurry.\n\nThere is one pair that turns round. I have put it back fourteen times. I do not mind. But I should like to know whose they are, since everybody else has his on."},
	{"kind": "look", "id": "tallow", "name": "No. 457", "say": "Read the tag", "sub": "It has been singed at one corner", "p": Vector3(-2.1, 1.7, -30.4), "toward": Vector3(-2.95, 2.0, -30.4), "reach": 1.6, "box": [-3.0, 1.85, -30.6, -2.88, 2.35, -30.2], "tag": [-2.997, 2.20, -30.42, 90.0],
		"text": "*No. 457. Tallow, a hand to a man a week.* It is enough to read by if one does not read much.\n\nThe caps are of felt, so that one cannot see in. It has not occurred to anybody that one can see him on the inside of it, as large as a horse, reading a letter."},
	{"kind": "look", "id": "yours", "name": "No. 458", "say": "Read the tag", "sub": "There is nothing on it yet", "p": Vector3(-2.0, 1.4, -24.35), "toward": Vector3(-2.95, 1.6, -24.05), "reach": 1.6, "box": [-3.02, 1.95, -24.12, -2.94, 2.16, -24.0], "tag": [-2.997, 2.13, -24.06, 90.0],
		"text": "*No. 458.* It is made up on *Firaiḍē*, for whoever asks.\n\nI put the number on, and I leave the rest. It is not for me to say what somebody is before he has slept."},
	# the lobby
	{"kind": "look", "id": "broom", "name": "No. 459", "say": "Look at the broom", "sub": "It leans in the corner, and is warm", "p": Vector3(8.4, 1.4, -29.7), "toward": Vector3(9.1, 1.1, -30.2), "reach": 1.5, "box": [8.80, 0.27, -30.42, 9.32, 2.3, -29.85],
		"text": "*No. 459. A broom.* There are nine in the house and one old man. I have numbered all nine, and when I have finished with the last one the first is not where I left it, and he is leaning on it.\n\nHe asked me whether brooms count. I said that everything counts. He was delighted."},
	{"kind": "look", "id": "cloaks", "name": "No. 460", "say": "Read the tag", "sub": "Nine pegs, eight black cloaks", "p": Vector3(6.9, 1.7, -28.3), "toward": Vector3(5.95, 2.1, -28.3), "reach": 1.7, "box": [5.88, 0.8, -30.1, 6.15, 2.3, -26.3], "tag": [5.902, 2.23, -26.29, 90.0],
		"text": "*No. 460. Cloaks, eight; and one.* The eight are for the weather, and are nobody's: whoever goes out puts on the one that is dry.\n\nThe ninth was cut on the day that you were seen at the last bend of the road. The tailor has good eyes."},
	{"kind": "read", "id": "roll", "name": "The list by the door", "say": "Read the list", "sub": "In several hands", "p": Vector3(7.35, 1.7, -24.3), "toward": Vector3(7.35, 1.85, -23.46), "reach": 1.6, "box": [7.12, 1.5, -23.49, 7.58, 2.2, -23.44],
		"pages": ["*West, by the floor.* Snores. Has been given the felt.\n\n*West, second.* Talks. It is about horses.\n\n*West, third.* Walks. Has been tied.\n\n*West, by the roof.* Nothing has ever been heard from him. He is asked about it every week.",
			"*East, by the floor.* Snores. The other felt.\n\n*East, second.* Laughed, once. It was written down, and sent upstairs.\n\n*East, third.* Says that he is not asleep.\n\n*East, by the roof.* Is not asleep."],
		"note": "They have had this list since before I came. *Walks* was crossed out once, and has been written in again."},
	# the kitchen
	{"kind": "look", "id": "pots", "name": "No. 461", "say": "Read the tag", "sub": "It hangs where a ladle would", "p": Vector3(-14.7, 1.75, -4.45), "toward": Vector3(-14.77, 2.3, -5.0), "reach": 1.6, "box": [-14.9, 2.1, -5.1, -14.64, 2.72, -4.9], "tag": [-14.77, 2.63, -5.057, 0.0],
		"text": "*No. 461. Two pots.* The guests' and the house's. It is the same soup in both, and the cook will tell you so, and it is true.\n\nThe difference is the ladle, and the ladle is kept in the green room."},
	{"kind": "look", "id": "churn", "name": "No. 462", "say": "Read the tag", "sub": "It is stiff with butter", "p": Vector3(-15.05, 1.6, -1.35), "toward": Vector3(-14.8, 1.9, -0.05), "reach": 1.7, "box": [-14.92, 1.68, -0.06, -14.68, 2.1, 0.0], "tag": [-14.8, 2.0, -0.002, 180.0],
		"text": "*No. 462. Three churns.* It is three hundred strokes, and one is not to stop. It was meant for a punishment.\n\nThey ask for it now. It is the only place in the house where one can be warm and is not expected to be thinking about anything."},
	{"kind": "look", "id": "buttons", "name": "No. 463", "say": "Read the tag", "sub": "There is flour on it", "p": Vector3(-13.5, 1.5, -9.75), "toward": Vector3(-13.6, 1.1, -10.25), "reach": 1.6, "box": [-13.75, 0.85, -10.30, -13.45, 1.2, -10.22], "tag": [-13.6, 1.115, -10.278, 0.0],
		"text": "*No. 463. Dumplings, eighty-one.* There is a button in one of each nine, and whoever has it washes up. It is all quite fair, and one is not told in advance.\n\nI have had the button eleven years running. I have begun to think about it."},
	{"kind": "look", "id": "barley", "name": "No. 464", "say": "Read the tag", "sub": "Fourteen sacks, with a merchant's knot on each", "p": Vector3(-11.0, 1.3, -1.5), "toward": Vector3(-10.3, 0.7, -1.3), "reach": 1.6, "box": [-10.26, 0.31, -1.33, -10.18, 0.49, -1.23], "tag": [-10.212, 0.47, -1.28, -90.0],
		"text": "*No. 464. Barley, fourteen sacks.* It has been paid for.\n\nI put it down because it is the only thing in the house of which one can say that. The man who sells it to them has asked them more than once whether they would not rather rob him. It would look better."},
	{"kind": "look", "id": "knives", "name": "No. 465", "say": "Look at the knives", "sub": "Eight, and a pale place", "p": Vector3(-11.1, 1.75, -9.75), "toward": Vector3(-11.1, 2.0, -11.36), "reach": 1.8, "view": true, "box": [-12.96, 1.70, -11.4, -10.84, 2.35, -11.3],
		"text": "*No. 465. Knives, eight.* The ninth is lent. The cook will not say to whom, or for what, but it always comes back clean, and with something for her: a comb, a packet of sugar.\n\nOnce it was a lemon. Nobody up here had seen one. We passed it round."},
	{"kind": "look", "id": "flour", "name": "No. 473", "say": "Look at the wall", "sub": "It is black, and somebody has drawn on it with flour", "p": Vector3(-13.6, 1.7, -1.42), "toward": Vector3(-13.6, 2.6, -0.02), "reach": 2.0, "view": true, "box": [-14.5, 1.75, -0.09, -12.6, 3.8, -0.0075],
		"text": "*No. 473. A wall, black.* Nobody painted it. At the turn of the year they draw on it with flour: a scorpion, so that nobody chokes, and a jar, so that there will be something in it.\n\nThe wheel they draw as they were taught to draw it when they were five. In the morning somebody has always put in the ninth."},
	{"kind": "look", "id": "ash", "name": "No. 477", "say": "Look at the flap", "sub": "It is of iron, and warm", "p": Vector3(-17.75, 1.3, -3.45), "toward": Vector3(-18.95, 0.8, -3.35), "reach": 1.7, "box": [-19.1, 0.5, -3.68, -18.9, 1.14, -3.02],
		"text": "*No. 477. Ash, and where it goes.* It goes down the hill. There is a chute, and under the chute there is by now a second hill.\n\nOne may throw into it whatever one likes, and nobody asks. I look it through on *Vensḍē*. That is how I come to have No. 340 to No. 361."},
	{"kind": "look", "id": "leaf", "name": "No. 474", "say": "Look at the leaf", "sub": "It came down from upstairs, tied with a green thread", "p": Vector3(-13.65, 1.6, -3.35), "toward": Vector3(-13.6, 1.2, -2.45), "reach": 1.6, "box": [-14.03, 1.13, -2.62, -13.245, 1.30, -2.18],
		"text": "*No. 474. A leaf.* Everybody asks, and the cook says that it is sorrel.\n\nIt is sorrel. I have been told a great many things in this house in eleven years, and I put it down because it was so."},
	# the wash house
	{"kind": "look", "id": "bath", "name": "No. 475", "say": "Look at what is on the lid", "sub": "It has been folded by somebody who was taught how", "p": Vector3(-13.0, 1.6, -18.55), "toward": Vector3(-11.8, 0.95, -18.15), "reach": 1.7, "box": [-12.05, 1.12, -18.36, -11.55, 1.50, -17.98],
		"text": "*No. 475. A bath, for one.* They go in one after another, the new ones first, and nobody changes the water. When I was small I was told that the best is kept for last.\n\nThe last is the old man who sweeps. He has a great many scars, for a sweeper, and they are all in front."},
	{"kind": "look", "id": "places", "name": "No. 476", "say": "Look at the nine nails", "sub": "The wall is paler under each of them", "p": Vector3(-17.7, 1.7, -18.6), "toward": Vector3(-18.98, 2.05, -18.6), "reach": 2.0, "view": true, "box": [-19.0, 1.75, -20.65, -18.9, 2.50, -13.75],
		"text": "*No. 476. Nine places on a wall.* There were mirrors here. They have gone up to the fifth floor, where there is a use for them.\n\nSo the new ones shave one another. One learns soon which of them is gentle, and it is never the one that one would have thought."},
	{"kind": "look", "id": "basins", "name": "No. 467", "say": "Look along the wall", "sub": "Nine basins, each a hand lower than the last", "p": Vector3(-14.3, 1.5, -20.4), "toward": Vector3(-13.2, 1.1, -21.7), "reach": 1.9, "view": true, "box": [-18.65, 0.3, -21.96, -8.75, 1.3, -21.36],
		"text": "*No. 467. One wash.* It is the same water. It goes in at the first and comes out at the last, and what comes off the one goes to the next.\n\nThe new ones wash first, while it is clean. One moves down a place with every dye. There are those who say that they have never been so warm."},
	{"kind": "look", "id": "towels", "name": "No. 468", "say": "Look at the towels", "sub": "Eight black, one white", "p": Vector3(-12.6, 1.5, -13.75), "toward": Vector3(-11.2, 1.45, -12.75), "reach": 2.0, "box": [-15.5, 1.0, -12.85, -10.7, 1.78, -12.6],
		"text": "*No. 468. Towels, nine.* The black ones do not show it. That is what they are for.\n\nThe white one is for guests. It is hung there clean every morning. They like to see how one leaves it."},
	{"kind": "look", "id": "mirror", "name": "No. 469", "say": "Read the tag", "sub": "By the thing on the pin", "p": Vector3(-9.35, 1.7, -15.1), "toward": Vector3(-8.45, 1.9, -15.05), "reach": 1.6, "box": [-8.46, 1.65, -15.2, -8.4075, 2.1, -14.9], "tag": [-8.402, 1.99, -15.05, -90.0],
		"text": "*No. 469. A mirror.* They may turn it round on the day of the ninth dye, and look once, and turn it back.\n\nI asked one of them what he had seen. He said that it was a very good likeness of the wall."},
	{"kind": "look", "id": "hair", "name": "No. 470", "say": "Look in the basket", "sub": "It is what they have taken off", "p": Vector3(-9.45, 1.2, -15.85), "toward": Vector3(-8.75, 0.6, -15.72), "reach": 1.6, "box": [-9.0, 0.3, -16.0, -8.44, 0.75, -15.45],
		"text": "*No. 470. Hair, by the basket.* It goes upstairs, to the fifth, and comes back down as somebody.\n\nI have seen a tax collector go out of the gate in the beard of the boy who does the lamps. The boy was very proud."},
	{"kind": "look", "id": "drain", "name": "No. 471", "say": "Look down the drain", "sub": "One can hear it for some time", "p": Vector3(-9.35, 1.5, -20.25), "toward": Vector3(-8.92, 0.3, -21.0), "reach": 1.6, "box": [-9.15, 0.29, -21.25, -8.70, 0.34, -20.80], "tag": [-8.402, 1.30, -20.55, -90.0],
		"text": "*No. 471. A drain.* It goes to the vats. Then it goes to the cistern. Then it goes down.\n\nNothing is thrown away here. I found that a comfort, the first year."},
	{"kind": "look", "id": "wraps", "name": "No. 472", "say": "Look at the pole", "sub": "There is room on it for three more", "p": Vector3(-10.9, 1.85, -20.2), "toward": Vector3(-10.4, 2.55, -21.12), "reach": 1.9, "box": [-18.6, 2.26, -21.22, -9.90, 2.90, -21.02],
		"text": "*No. 472. Footwraps, twenty-four.* Each hangs over the basin it was washed in, three to a man. One can tell from the door who has been walking on what.\n\nThere is room on the pole for three more. Nothing is ever hung there, and it drips."},
]

const HINTS := {}

const LINES := {      # what is outlined for these, by the names of what hangs here (no box finds it)
	"touch the thread": ["ThreadOne"],
	"ninthlamp": ["NinthDark"],
	"mirror": ["Mirror"],
	"turn it round": ["Mirror"],
}

const LIES := [
	["quill", 2.565, 0.300, -46.880, 40.0, "Swept into the corner, and left there", 1],
	["incense", 0.060, 0.720, -16.300, 8.0, "Laid down at the end of the row", 1],
	["candle", 6.120, 0.745, -28.620, 70.0, "For whoever comes in last", 1],
	["dice", 6.160, 0.745, -26.720, 0.0, "They have been told", 1],
	["apricots", -18.80, 1.222, -7.55, 0.0, "Hidden behind the guests' bowls", 2],
	["salt", -12.160, 1.160, -10.980, 0.0, "By the boards", 1],
	["kohl", -8.597, 1.130, -15.011, 0.0, "For the eyes. It is also for the hands, before a wall", 1],
]

const HOLDS := [
	{"is": "press", "id": "qua.press", "p": Vector3(6.70, 0.3, -1.45), "yaw": -90.0, "w": 1.0, "d": 0.42, "h": 1.75, "name": "The singers' press", "sub": "It smells of all the evenings there have been", "says": "Incense, wicks, a cough remedy. There is a book of the Song in it, bound the right way round. It has a cloth over it, as one puts a cloth over a parrot.",
		"in": [{"name": "Behind the doors", "sub": "For the evening", "with": [["incense", 2], ["candle", 2], ["cure", 1]]}]},
	{"is": "coffer", "id": "qua.left", "p": Vector3(8.98, 0.3, -26.1), "yaw": -90.0, "w": 0.95, "d": 0.45, "h": 0.5, "name": "What was left on the pegs", "sub": "By people who went out and came back as somebody else", "says": "They may have it back whenever they like. All they have to do is to say whose it is.",
		"in": [{"name": "Under the lid", "sub": "Eight people's, more or less", "with": [["scarf", 1], ["shoe", 1], ["camel", 1], ["letter", 1]]}]},
	{"is": "press", "id": "qua.cook", "p": Vector3(-8.64, 0.3, -7.05), "yaw": -90.0, "w": 1.3, "d": 0.46, "h": 1.9, "name": "The cook's cupboard", "sub": "She knows how much there is in it", "says": "Tea, honey, a jar with a skull on it that has raisins in it. *It keeps them off,* says the cook. *I had one with raisins on it. That was the other cook.*",
		"in": [{"name": "On the shelf", "sub": "Counted this morning", "with": [["tea", 1], ["apricots", 2], ["salt", 1]]}, {"name": "Behind the jar with the skull", "sub": "It is not a raisin", "with": [["bane", 1]]}]},
	{"is": "basket", "id": "qua.mend", "p": Vector3(-9.75, 0.3, -12.92), "yaw": 0.0, "w": 0.55, "d": 0.40, "h": 0.32, "name": "The washing", "sub": "Eight pockets, and what was in them", "says": "They are told to turn them out first. Nobody has ever come to ask for anything that I found in one. They look at me at supper, one after another.",
		"in": [{"name": "Out of the pockets", "sub": "Wet", "with": [["qud", 2], ["pin", 1], ["leaf", 1]]}]},
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


## a point over the rooms' floor
static func Q(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, F + y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Beds.rect(x0, z0, x1, z1)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func materials(m: Object) -> void:
	Beds.materials(m)
	BnMats.variant(m, "f.boardk", "comb.floor", {"rough_mul": 0.20, "rough_add": 0.012, "tint": "6e5a4c"})      # (sixty-four pairs of socks: the holes go on under it)
	BnMats.variant(m, "n.lime", "comb.lime", {"tint": "d9ccb6", "gain": 1.0, "macro_k": 0.55, "nscale": 0.7})
	BnMats.variant(m, "n.lime", "comb.in", {"tint": "9a8a74", "gain": 0.9, "macro_k": 0.7})
	BnMats.variant(m, "n.lime", "comb.wall", {"tint": "6a5e52", "gain": 0.75, "macro_k": 0.6})
	BnMats.variant(m, "n.lime", "chant.wall", {"tint": "544b43", "gain": 0.65, "macro_k": 0.6})
	BnMats.variant(m, "n.lime", "chant.lime", {"tint": "d8c49c", "gain": 1.0, "calm": 0.45, "macro_k": 0.25})      # (the one pale piece of wall, behind the ninth)
	BnMats.variant(m, "c.wool", "wool.raw", {"tint": Vector3(0.44, 0.375, 0.285), "gain": 1.0, "sat": 0.0})
	BnMats.variant(m, "tab.black", "tab.char", {"tint": Vector3(0.072, 0.065, 0.060)})
	BnMats.variant(m, "col.black", "col.raw", {"tint": Vector3(0.27, 0.23, 0.17)})
	Beds.calm(m, "tab.char")
	Beds.calm(m, "col.raw")
	if not (m.get("added") as Dictionary).has("cap"):
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_cap.gdshader")
		m.call("add", "cap", {"mat": s, "cast": false, "gi": Color(0.30, 0.26, 0.20), "emit": Color(1.0, 0.50, 0.17), "e": 0.05})
		m.call("add", "h.mute", BnMats.hang(m, "cloth.silk.slub", Vector3(0.0125, 0.0110, 0.0125), {"strip": -1.0, "edge_w": 0.045, "edge": Vector3(0.40, 0.34, 0.25), "hem_all": true, "size": Vector2(2.6, 7.6), "sway": 0.025, "sheen": 1.1}))
	BnMats.variant(m, "c.wool", "wool.trod", {"tint": Vector3(0.335, 0.285, 0.215), "gain": 1.0, "sat": 0.0})
	Beds.stain(m, "worn", {"col": Vector3(0.40, 0.345, 0.255), "r0": 0.0, "r1": 0.30, "k": 0.80, "rough": 0.9})
	Rooms.materials(m)


# ------------------------------------------------------------------ the holes
## the middle of a mouth over the floor: column i from the north, tier t from the floor (z, y)
static func middle(i: int, t: int) -> Vector2:
	return V(CZ0 + PITCH * (i + 0.5), 0.25 + HH + TIER * t + (0.85 if i % 2 == 1 else 0.0))


## a mouth's own axes: x along its wall, y up, z out of it, the origin its middle on the face. side: -1 the west wall, 1 the east
static func mouth(side: int, i: int, t: int) -> Transform3D:
	var c := middle(i, t)
	return Transform3D(Basis(Vector3.UP, -PI * 0.5 * side), W(side * CX, c.y, c.x))


## which of its two points the end wall takes off: 0 neither
static func cut(side: int, i: int) -> int:
	return -side if i == 0 else (side if i == 8 else 0)


static func hexa(clip: int, lo := -9.0, hi := 9.0) -> PackedVector2Array:
	var p := PackedVector2Array([V(-HF, -HH), V(HF, -HH), V(TIP, 0), V(HF, HH), V(-HF, HH), V(-TIP, 0)])
	var got := Geometry2D.intersect_polygons(p, rect(-END if clip < 0 else -9.0, lo, END if clip > 0 else 9.0, hi))
	if got.is_empty():
		return PackedVector2Array()
	return ccw(got[0])


static func ccw(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in p.size():
		if p[j].distance_to(p[(j + 1) % p.size()]) > 0.004:
			out.append(p[j])
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out


static func grow(q: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := q.size()
	for j in n:
		var a := (q[j] - q[(j + n - 1) % n]).normalized()
		var b := (q[(j + 1) % n] - q[j]).normalized()
		var na := V(a.y, -a.x)
		var mm := (na + V(b.y, -b.x)).normalized()
		out.append(q[j] + mm * d / maxf(0.2, mm.dot(na)))
	return out


## what stands round a mouth: half the width of a wall on every side of it, its arris worn, and as far in as a cap hangs
static func rim(k: Kit, q: PackedVector2Array, deep := 0.15) -> void:
	var a := grow(q, RIM)
	var b := grow(q, 0.030)
	var n := q.size()
	for j in n:
		var l := (j + 1) % n
		var e := (q[l] - q[j]).normalized()
		var out := W(e.y, -e.x, 0)
		k.quad("comb.lime", W(a[j].x, a[j].y, 0), W(a[l].x, a[l].y, 0), W(b[l].x, b[l].y, 0), W(b[j].x, b[j].y, 0), Vector3.BACK)
		k.quad("comb.lime", W(b[j].x, b[j].y, 0), W(b[l].x, b[l].y, 0), W(q[l].x, q[l].y, -0.036), W(q[j].x, q[j].y, -0.036), (Vector3.BACK - out).normalized())
		k.quad("comb.lime", W(q[j].x, q[j].y, -0.036), W(q[l].x, q[l].y, -0.036), W(q[l].x, q[l].y, -deep), W(q[j].x, q[j].y, -deep), -out)


## the hole behind it
static func hole(k: Kit, q: PackedVector2Array, z0: float, z1: float, key: String, back := true, sill := -99.0) -> void:      # (sill: the height of a side that is a floor already)
	var n := q.size()
	for j in n:
		var l := (j + 1) % n
		var e := (q[l] - q[j]).normalized()
		if absf(q[j].y - sill) < 0.001 and absf(q[l].y - sill) < 0.001:
			continue
		k.quad(key, W(q[j].x, q[j].y, z0), W(q[l].x, q[l].y, z0), W(q[l].x, q[l].y, z1), W(q[j].x, q[j].y, z1), -W(e.y, -e.x, 0))
	if back:
		var f := PackedVector3Array()
		for p: Vector2 in q:
			f.append(W(p.x, p.y, z1))
		k.face(key, f, Vector3.BACK)


## A CAP (part): felt laced over a mouth, two halves of it that meet in the middle and are done up from inside
static func _cap(k: Kit, clip: int) -> String:
	var nm := "cap%d" % clip
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var lo := -END if clip < 0 else -9.0
	var hi := END if clip > 0 else 9.0
	for half in 2:
		var rows: Array = []
		for r in 17:
			var y := lerpf(HH + 0.015, -HH - 0.015, r / 16.0)
			var hw := HF + (TIP - HF) * (1.0 - minf(1.0, absf(y) / HH)) + 0.015
			var x0 := maxf(-hw, lo - 0.015) if half == 0 else -0.055 + 0.012 * sin(y * 9.0)
			var x1 := 0.045 + 0.014 * sin(y * 7.0 + 1.0) if half == 0 else minf(hw, hi + 0.015)
			var row := PackedVector3Array()
			for c in 15:
				var x := lerpf(x0, x1, c / 14.0)
				var inn := minf(hw - absf(x), HH + 0.015 - absf(y))      # how far it is from where it is laced
				var a := atan2(y, x)
				var pull := exp(-inn / 0.16)
				var z := -0.100 + 0.055 * (1.0 - pow(x / TIP, 2.0)) * (1.0 - pow(y / HH, 2.0)) + 0.017 * sin(a * 26.0) * pull * smoothstep(0.0, 0.05, inn) - 0.014 * sin(y * 5.0 + x * 2.0) * (1.0 - pull)
				var edge := absf(x) < 0.12
				if edge:      # (it gapes a little between one toggle and the next)
					z += (0.016 if half == 0 else -0.004) + (0.020 if half == 0 else 0.0) * absf(sin(y * 7.6)) * (1.0 - absf(x) / 0.12)
				row.append(W(x, y, z))
			rows.append(row)
		p.sheet("cap", rows, false, -1.0, true)
	for y: float in [-0.41, 0.0, 0.41]:
		p.tube("n.bone", PackedVector3Array([W(-0.045, y - 0.012, -0.018), W(0.045, y + 0.012, -0.018)]), 0.0085, 6, true)
		p.tube("n.rope", PackedVector3Array([W(0.0, y, -0.014), W(0.05, y + 0.004, -0.030), W(0.085, y, -0.050)]), 0.0045, 4)
	var q := hexa(clip)
	var n := q.size()
	for j in n:      # the lace
		var a := q[j]
		var b := q[(j + 1) % n]
		var m := maxi(1, roundi(a.distance_to(b) / 0.24))
		var e := (b - a).normalized()
		for i in m:
			var c := a.lerp(b, (i + 0.5) / m)
			var o := V(e.y, -e.x)
			p.tube("n.rope", PackedVector3Array([W(c.x - o.x * 0.055 - e.x * 0.03, c.y - o.y * 0.055 - e.y * 0.03, -0.074), W(c.x + o.x * 0.004, c.y + o.y * 0.004, -0.040), W(c.x - o.x * 0.055 + e.x * 0.03, c.y - o.y * 0.055 + e.y * 0.03, -0.074)]), 0.0042, 4)
	return nm


## the same, thrown back: its two halves in one, tied to the side it was drawn to (part). s: which
static func _back(k: Kit, s: int) -> String:
	var nm := "capback%d" % s
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var tie := exp(-pow((t - 0.52) / 0.16, 2.0))
		var x0 := lerpf(-0.955, -1.13, smoothstep(0.0, 0.52, t)) if t < 0.52 else lerpf(-1.13, -0.93, smoothstep(0.52, 1.0, t))
		var x1 := lerpf(-0.34, -0.93, smoothstep(0.0, 0.50, t)) if t < 0.52 else lerpf(-0.93, -0.62, smoothstep(0.52, 1.0, t))
		x0 -= 0.33 * sin(PI * t) * (1.0 - 0.3 * tie)
		x1 -= 0.20 * sin(PI * t)
		var row := PackedVector3Array()
		for c in 29:
			var u := c / 28.0
			row.append(W(lerpf(x0, x1, u) * s, lerpf(HH - 0.02, -HH + 0.10, t), -0.085 + (0.034 + 0.03 * tie) * sin(u * TAU * 4.0 + t * 1.5) + 0.03 * tie))
		if s < 0:
			row.reverse()
		rows.append(row)
	O.cloth(p, "wool.raw", rows)
	p.tube("n.rope", PackedVector3Array([W(-1.46 * s, 0.0, -0.10), W(-1.30 * s, -0.012, -0.005), W(-1.12 * s, -0.012, 0.0), W(-1.08 * s, 0.0, -0.10)]), 0.009, 5)
	p.tube("n.iron", PackedVector3Array([W(-0.98 * s, HH - 0.012, -0.085), W(0.98 * s, HH - 0.012, -0.085)]), 0.008, 5)
	return nm


# ------------------------------------------------------------------ the Comb
## felt down the middle, nine lengths of it sewn end to end, so that nobody hears who goes out. It is worn through before the bricks, where nobody stops
static func _felt(k: Kit) -> void:
	const Z0 := CZ0 + 0.50
	const Z1 := CZ1 - 0.42
	var edge := func(u: float, zz: float) -> float: return 0.64 * u + 0.012 * sin(zz * 1.7) + 0.007 * sin(zz * 4.1 + 1.0)
	var up := func(u: float, zz: float) -> float:
		var ruck := 0.016 * exp(-pow((zz + 38.35 - 0.30 * u) / 0.065, 2.0)) + 0.011 * exp(-pow((zz + 31.9 + 0.22 * u) / 0.055, 2.0))
		return (0.0095 + 0.003 * sin(zz * 2.3 + u * 2.0) * sin(zz * 5.9) + ruck) * (1.0 - 0.75 * pow(absf(u), 8.0))
	var rows: Array = []
	var trod: Array = []
	for r in 145:
		var zz := lerpf(Z0, Z1, r / 144.0)
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for c in 11:
			var u := c / 5.0 - 1.0
			a.append(W(edge.call(u, zz), up.call(u, zz), zz))
		for c in 5:      # where they walk
			var u := (0.40 + 0.03 * sin(zz * 1.9) + 0.02 * sin(zz * 5.3)) * (c / 2.0 - 1.0) + 0.03 * sin(zz * 0.6)
			b.append(W(edge.call(u, zz), float(up.call(u, zz)) + 0.0022, zz))
		rows.append(a)
		trod.append(b)
	k.sheet("wool.raw", rows, false, -1.0)
	k.sheet("wool.trod", trod, false, -1.0)
	for j in range(1, 9):      # the seams
		var zz := lerpf(Z0, Z1, j / 9.0)
		for c in 15:
			var u := -0.93 + 0.133 * c
			var x: float = edge.call(u, zz)
			k.bx("n.lac", x - 0.004, 0.0, zz - 0.022, x + 0.004, float(up.call(u, zz)) + 0.0045, zz + 0.022, 0.0, "b")
	var hole := PackedVector2Array()
	var frayed := PackedVector3Array()
	for j in 26:
		var a := TAU * j / 26.0
		var q := V(-0.34, -25.02) + V(cos(a) * 0.150, sin(a) * 0.255) * (0.82 + 0.30 * h1(j, 77))
		hole.append(q)
		frayed.append(W(q.x, 0.0145, q.y))
	frayed.append(frayed[0])
	k.flat("comb.floor", hole, 0.0140)
	k.tube("wool.raw", frayed, 0.0045, 4)


static func _comb(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	k.push(k.at(W(0, F, 0)))
	k.flat("comb.floor", rect(-CX, CZ0 - 0.3, CX, CZ1), 0.0)
	k.sol_floor(rect(-CX - 0.3, CZ0 - 0.32, CX + 0.3, CZ1), 0.0)
	k.flat("n.plank", rect(-CX, CZ0, CX, CZ1), CTOP, false)
	var at := {"at": V(0, -35), "revkey": "n.beam"}
	k.wall("comb.wall", V(-CX, CZ0), V(CX, CZ0), 0.3, 0.0, CTOP, [{"s": CX, "w": 1.4, "h": 2.3, "nosill": true}], at)
	k.wall("comb.wall", V(-CX, CZ1), V(CX, CZ1), 0.7, 0.0, CTOP, [{"s": CX, "w": 1.6, "h": 2.6, "nosill": true}], at)
	_felt(k)
	var ends: Array = []
	var toes: Array = []
	for side: int in [-1, 1]:
		_side(z, k, m, host, side, ends, toes)
	# what holds the roof, and what is painted on it
	for j in range(1, 9):
		O.beam(k, V(-CX, CZ0 + PITCH * j), V(CX, CZ0 + PITCH * j), CTOP, 0.56, 0.30, {"hue": "none", "bay": 2.0})
	for zz: float in [CZ0 + 0.10, CZ1 - 0.10]:
		k.bx("n.lac", -CX, CTOP - 0.40, zz - 0.10, CX, CTOP, zz + 0.10, 0.01, "tew")
	# one line of lamps: eight, and one that is not lit
	for i in 9:
		var c := W(0, CTOP, middle(i, 0).x)
		if i < 8:
			k.put(O.lantern(k, 2.55, 0.27, 0.62, "p.lant"), k.at(c))
			z.call("omni", W(0, F + 5.10, c.z), RED, 1.7, 7.6, {"att": 1.15, "fog": 0.7, "spec": 0.35, "size": 0.12})
	var dark := Kit.new()
	dark.put(O.lantern(dark, 2.55, 0.27, 0.62, "p.dark"), Transform3D.IDENTITY)
	var burning := Kit.new()
	burning.put(O.lantern(burning, 2.55, 0.27, 0.62, "p.bone"), Transform3D.IDENTITY)
	var n0: Node3D = z.call("mover", "NinthDark", dark, Transform3D(Basis.IDENTITY, Q(0, CTOP, middle(8, 0).x)))
	var n1: Node3D = z.call("mover", "NinthLit", burning, Transform3D(Basis.IDENTITY, Q(0, CTOP, middle(8, 0).x)))
	var ninth: OmniLight3D = z.call("omni", Q(0, 5.02, middle(8, 0).x), Color(1.0, 0.92, 0.80), 3.2, 8.4, {"att": 1.0, "fog": 0.4, "spec": 0.3, "nogi": true, "shadow": true, "size": 0.03})
	_threads(z, ends)
	_ladders(z, k, host)
	# the end one comes to: who is in, who is out
	_tags(z, k)
	for s: float in [-1.0, 1.0]:      # the two who snore, and may not lie down till it is light
		k.put(Rooms.oneleg(k), k.at(W(s * 1.95, 0, CZ0 + 0.95)))
		k.sol_cyl(W(s * 1.95, 0, CZ0 + 0.95), 0.15, 0.43)
		k.put(P.bowl(k, "n.brz", 0.07), k.at(W(s * 2.45, 0.0, CZ0 + 0.55)))
	z.set_meta("watch", [[Q(-1.95, 0, CZ0 + 0.95), 180.0], [Q(1.95, 0, CZ0 + 0.95), 180.0]])
	k.pop()
	z.call("use", Q(-1.95, 0.45, CZ0 + 0.95), "Sit down", func(_c: Dictionary) -> bool:
		host.call("sound", "wood", z.transform * Q(-1.95, 0.2, CZ0 + 0.95), 0.7)
		host.call("toast", "One leg", "One can sit on it for as long as one does nothing else. The other three legs are oneself.", 5.0)
		return true, {"kind": "use", "reach": 1.7, "name": "A stool", "sub": "It has one leg"})
	_board(z, k, host)
	z.call("probe", W(0, F + 4.3, (CZ0 + CZ1) * 0.5), W(6.6, 8.8, CZ1 - CZ0 + 0.6), {"off": W(0, -1.9, 0), "k": 0.8})
	# the hours: whose lamp burns, and who lies there with his feet out
	var cap: ShaderMaterial = m.call("mat", "cap")
	var st := {"a": -1.0, "stir": 0.0, "g": -1}
	z.set_meta("comb_stir", st)
	z.call("tick", func(dt: float) -> void:
		var hr: float = host.get("sim_hour")
		var want := 0.0
		if hr > 17.5:
			want = 0.52 * (1.0 - smoothstep(20.0, 23.6, hr)) + 0.03
		elif hr < 5.5:
			want = 0.03 + 0.50 * smoothstep(4.0, 4.6, hr) * (1.0 - smoothstep(5.0, 5.5, hr))
		st["stir"] = maxf(0.0, float(st["stir"]) - dt)
		if float(st["stir"]) > 0.0:
			want = maxf(want, 0.97)
		st["a"] = want if float(st["a"]) < 0.0 else move_toward(float(st["a"]), want, dt * (0.35 if float(st["stir"]) > 0.0 else 0.06))
		cap.set_shader_parameter("awake", st["a"])
		cap.set_shader_parameter("night", floorf(float(host.get("sim_day")) - 0.5))
		var gone := 1 if bool(host.call("has", "guest.gone")) else 0
		if gone != int(st["g"]):
			st["g"] = gone
			n0.visible = gone == 0
			n1.visible = gone == 1
			ninth.visible = gone == 1
		_breathe(z, host, dt)
		for q: Array in toes:
			(q[0] as Node3D).visible = hr > 20.0 or hr < 4.75)


## one wall of it
static func _side(z: Node3D, k: Kit, _m: Object, host: Node, side: int, ends: Array, toes: Array) -> void:
	var table: Array = WEST if side < 0 else EAST
	for i in 9:
		var clip := cut(side, i)
		if clip != 0:      # (where the next column would come in between two mouths there is the end wall, and a corner to fill)
			var y := (0.8 * HF + 0.6 * HH + RIM - 0.8 * PITCH * 0.5) / 0.6
			for t in range(-2, 6):
				_lime(k, side, i, t, PackedVector2Array([V(clip * (HF + 0.5 * RIM), HH + RIM), V(clip * PITCH * 0.5, y), V(clip * PITCH * 0.5, TIER - y)]))
		for t in range(-1, 6):
			var c := middle(i, t)
			var lo := 0.08 - c.y
			var hi := CTOP - 0.08 - c.y
			var q := hexa(clip, lo, hi)
			var xf := mouth(side, i, t)
			var kind := "b"                       # a blind one: what the lattice leaves over at the floor and under the roof
			if t >= 0 and t <= 3:
				kind = str(table[3 - t])[i]
			if kind == "d":
				continue
			if q.size() < 3 or _area(q) < 0.10:
				_lime(k, side, i, t, grow(hexa(clip), RIM))     # (a sliver: only its rim)
				continue
			k.push(xf)
			if t < 0:
				rim(k, q, 0.05)
				hole(k, q, -0.05, -0.62, "comb.in")
				_shoes(k, side, i, lo)
			elif t > 3:
				rim(k, q, 0.05)
				var f := PackedVector3Array()
				for p: Vector2 in q:
					f.append(W(p.x, p.y, -0.05))
				k.face("comb.in", f, Vector3.BACK)
			else:
				rim(k, q)
				_cell(z, k, host, side, i, t, kind, clip, q, toes)
				if i < 8:
					var x := (-0.90 if t % 2 == 0 else 0.90) + (0.04 if t >= 2 else -0.04)
					ends.append([xf * W(x, -HH - 0.030, 0.050) + W(0, F, 0), W(side * (CX - 0.050), F + 0.003, 0) + W(0, 0, (xf * W(x, 0, 0)).z)])
					k.tube("n.iron", PackedVector3Array([W(x, -HH - 0.045, -0.01), W(x, -HH - 0.045, 0.052), W(x, -HH - 0.022, 0.056)]), 0.0045, 5, true)
					k.put(Rooms.eye(k), Transform3D(Basis.IDENTITY, W(x, -c.y + 0.001, 0.050)))
					for s: float in [0.30, 0.62]:      # a rung or two, for whoever has no ladder
						var a := V(-HF, -HH).lerp(V(-TIP, 0), s)
						if clip == 0 or i == 0 and clip > 0:
							k.put(Rooms.rung(k), k.at(W(a.x - 0.032, a.y - 0.024, 0)))
			k.pop()
	# the way out, through two that have been knocked into one and into the floor
	if side > 0:
		var cz := middle(8, 0).x
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(CX, 0, cz)))
		var q := way()
		rim(k, q)
		hole(k, q, -0.15, -2.90, "comb.in", false, 0.0)
		k.flat("f.boardk", rect(-HF - 0.02, -2.90, HF + 0.02, 0.0), 0.003)
		k.sol_floor(rect(-HF - 0.4, -2.92, HF + 0.4, 0.05), 0.0)
		for s: float in [-1.0, 1.0]:
			k.sol_box(minf(s * HF, s * 1.8), 0.0, -2.9, maxf(s * HF, s * 1.8), 1.10, 0.0)
			k.sol_box(minf(s * 1.30, s * 1.8), 1.10, -2.9, maxf(s * 1.30, s * 1.8), 3.6, 0.0)
		k.sol_box(-1.8, 3.49, -2.9, 1.8, 3.8, 0.0)
		k.pop()
	# one does not walk through people
	if side < 0:
		k.sol_box(-CX - 0.25, 0.0, CZ0, -CX, CTOP, CZ1)
	else:
		k.sol_box(CX, 0.0, CZ0, CX + 0.25, CTOP, middle(8, 0).x - HF)
		k.sol_box(CX, 0.0, middle(8, 0).x + HF, CX + 0.25, CTOP, CZ1)
		k.sol_box(CX, 3.49, middle(8, 0).x - HF, CX + 0.25, CTOP, middle(8, 0).x + HF)


## a piece of the wall itself, in the axes of the mouth it is beside: cut to the hall's height, and to what the way out leaves of it
static func _lime(k: Kit, side: int, i: int, t: int, poly: PackedVector2Array) -> void:
	var c := middle(i, t)
	var got: Array = Geometry2D.intersect_polygons(ccw(poly), rect(-9.0, -c.y, 9.0, CTOP - c.y))
	if side > 0 and i == 8:
		var gone := PackedVector2Array()
		for p: Vector2 in grow(way(), RIM):
			gone.append(p - V(0.0, c.y))
		var left: Array = []
		for q: PackedVector2Array in got:
			left.append_array(Geometry2D.clip_polygons(q, gone))
		got = left
	k.push(mouth(side, i, t))
	for q: PackedVector2Array in got:
		var f := PackedVector3Array()
		for p: Vector2 in ccw(q):
			f.append(W(p.x, p.y, 0.0))
		if f.size() > 2:
			k.face("comb.lime", f, Vector3.BACK)
	k.pop()


static func _area(q: PackedVector2Array) -> float:
	var a := 0.0
	for j in q.size():
		a += q[j].cross(q[(j + 1) % q.size()])
	return absf(a) * 0.5


## the two lowest of the ninth column on the east, and what was between them: over the floor, about the passage's middle
static func way() -> PackedVector2Array:
	var y0 := 0.25 + HH
	var y1 := y0 + TIER
	var p := PackedVector2Array([V(-HF, 0.0), V(HF, 0.0), V(HF, y0 - HH), V(TIP, y0), V(HF, y0 + HH), V(HF, y1 - HH), V(TIP, y1), V(HF, y1 + HH), V(-HF, y1 + HH), V(-TIP, y1), V(-HF, y1 - HH), V(-HF, y0 + HH), V(-TIP, y0), V(-HF, y0 - HH)])
	return ccw(Geometry2D.intersect_polygons(p, rect(-9.0, -1.0, END, 9.0))[0])


## what is in one, as far as one sees it from the floor
static func _cell(z: Node3D, k: Kit, host: Node, side: int, i: int, t: int, kind: String, clip: int, q: PackedVector2Array, toes: Array) -> void:
	var id := i * 4 + t + (36 if side > 0 else 0)
	var s := 1 if h1(id, 2) < 0.5 else -1
	if clip != 0:
		s = -clip                                 # (its things stand where there is room)
	if kind in ["c", "o", "t", "s", "g"]:
		_kept(k, id, s)
	if kind == "c":
		k.put(_cap(k, clip), Transform3D.IDENTITY)
		return
	if kind == "x":                               # bricks, and what the trowel left; the mason closes it from outside
		Rooms.bricked(k, q, id)
		return
	hole(k, q, -0.15, -DEEP, "comb.in" if kind != "g" else "n.felt")
	var bed := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(0.34 * s, -HH, -1.32))
	var side_x := -0.52 * s
	match kind:
		"n":
			k.put(Beds.pallet(k, 2), bed)
			return
		"o":
			k.put(Beds.pallet(k, 0, "wool.raw"), bed)
		"t":
			k.put(Beds.pallet(k, 1, "wool.raw"), bed)
		"g":
			k.put(Beds.pallet(k, 1, "wool.raw"), bed)
		"v":
			k.put(Beds.pallet(k, 0, "wool.raw"), bed)
		"s":
			k.put(Beds.pallet(k, 0 if t < 0 else 1, "wool.raw"), bed)
	k.put(_back(k, -s), Transform3D.IDENTITY)
	# a box for what one has, and something on it
	k.push(k.at(W(side_x - 0.14 * s, -HH, -1.05 - 0.35 * h1(id, 4)), 0.3 * (h1(id, 5) - 0.5)))
	k.put(Beds.crate(k, 0.44, 0.30, 0.24), Transform3D.IDENTITY)
	k.put(P.bowl(k, "n.beam" if id % 2 == 0 else "n.brz", 0.065), k.at(W(-0.11, 0.24, 0.02)))
	if id % 3 != 1:
		k.bx("n.hide", 0.02, 0.24, -0.09, 0.17, 0.275, 0.11, 0.004, "b")
	k.pop()
	if kind == "s":      # somebody's feet
		var f := Kit.new()
		f.put(Beds.pallet(f, 3, "wool.raw"), bed)
		for e: float in [-1.0, 1.0]:
			f.put(S.part(f, "shank", {"skin": "s.skin", "sleeve": "s.wool"}), Transform3D(Basis(Vector3.BACK, -e * 0.24) * Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), W(0.34 * s + e * 0.085, -HH + 0.155, -0.66)))
		var toe := W(0.34 * s - 0.085, -HH + 0.27, -0.10)
		var sill := W((t - 1.5) * 0.26, -HH - 0.030, 0.050)
		f.tube("n.tar", PackedVector3Array([toe, toe.lerp(sill, 0.5) + W(0, -0.03, 0), W(sill.x, -HH + 0.012, -0.02), sill]), 0.0018, 4)
		var n: Node3D = z.call("mover", "Feet%d" % id, f, Transform3D(Basis.IDENTITY, W(0, F, 0)) * mouth(side, i, t))
		toes.append([n])
	elif kind in ["t", "v"]:
		var at := W(side_x + 0.10 * s, -HH, -0.52)
		k.lathe_at("n.brz", V(at.x, at.z), PackedVector2Array([V(0.0, -HH + 0.006), V(0.055, -HH + 0.008), V(0.072, -HH + 0.026), V(0.066, -HH + 0.026), V(0.05, -HH + 0.016), V(0.0, -HH + 0.014)]), 14)
		var tall := 0.075 + 0.05 * h1(id, 7) if kind == "t" else 0.19
		k.lathe_at("n.wax", V(at.x, at.z), PackedVector2Array([V(0.024, -HH + 0.012), V(0.021, -HH + tall - 0.006), V(0.012, -HH + tall), V(0.0, -HH + tall - 0.004)]), 12)
		if kind == "t":
			_candle(z, host, Transform3D(Basis.IDENTITY, W(0, F, 0)) * mouth(side, i, t), at + W(0, tall, 0), id, t < 2, 3.2 if side < 0 or i < 7 else 1.6)      # (the lobby is behind the last two)


## a tallow light somebody has left burning. One can blow it out, and one can light it
static func _candle(z: Node3D, host: Node, xf: Transform3D, at: Vector3, id: int, at_eye: bool, far := 3.2) -> void:
	var f := Kit.new()
	f.put(O.flame(f, 0.018, 0.058), Transform3D.IDENTITY)
	var p := xf * at
	var n: Node3D = z.call("mover", "Tallow%d" % id, f, Transform3D(Basis.IDENTITY, p))
	var l: OmniLight3D = z.call("omni", xf * (at + W(0.0, 0.10, 0.02)), WARM, 1.25, far, {"att": 1.0, "fog": 0.5, "spec": 0.15, "size": 0.02, "nogi": true})
	if not at_eye:      # (nobody can blow that far)
		return
	var st := {"on": true}
	st["u"] = z.call("use", p, "Blow it out", func(_c: Dictionary) -> bool:
		st["on"] = not bool(st["on"])
		n.visible = st["on"]
		l.visible = st["on"]
		(st["u"] as Dictionary)["prompt"] = "Blow it out" if bool(st["on"]) else "Light it"
		host.call("sound", "wind" if not bool(st["on"]) else "flame", z.transform * p, 0.25)
		return true, {"kind": "use", "reach": 2.0, "name": "A tallow light", "sub": "A hand's length has to last him a week"})


## sixty-four pairs, eight to a niche under every other column, all with their toes to the wall
static func _shoes(k: Kit, side: int, i: int, lo: float) -> void:
	for j in 8:
		var id := j + i * 8 + (64 if side > 0 else 0)
		if side < 0 and i == 3 and j == 5:      # (the pair the Keeper turns round: a mover's)
			continue
		k.put(P.pair(k, [1, 3, 7, 9, 6, 0, 0, 1, 3, 9, 6][id * 7 % 11]), Transform3D(Basis(Vector3.UP, PI + 0.14 * (h1(id, 3) - 0.5)), W(-1.19 + 0.34 * j, lo + 0.002, -0.12 - 0.03 * h1(id, 4))))


## what hangs at a mouth, from a peg in its brow
static func _kept(k: Kit, id: int, s: int) -> void:
	var nm := Rooms.kept(k, (id * 11 + id / 16) % Rooms.KEPT)
	k.put(nm, Transform3D(Basis(Vector3.UP, 0.5 * (h1(id, 8) - 0.5)), W(-0.74 * s, HH + 0.035, 0.0)))


## two ladders on iron wheels, one to a wall, on a rail under the beams. (Nobody who lives here uses them)
static func _ladders(z: Node3D, k: Kit, _host: Node) -> void:
	for s: float in [-1.0, 1.0]:
		k.tube("n.iron", PackedVector3Array([W(s * 2.80, 7.86, CZ0 + 0.14), W(s * 2.80, 7.86, CZ1 - 0.14)]), 0.021, 8)
		for i in 10:
			var zz := clampf(CZ0 + PITCH * i, CZ0 + 0.2, CZ1 - 0.2)
			k.tube("n.iron", Kit.bend(PackedVector3Array([W(s * 3.02, 7.74, zz), W(s * 2.86, 7.72, zz), W(s * 2.80, 7.85, zz)]), 0.04, 3), 0.012, 6)
		var at: float = -39.35 if s < 0.0 else -28.75
		k.put(Rooms.ladder(k), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), W(s * 2.80, 7.86, at)))
		var pts := PackedVector3Array()
		for e: float in [-0.28, 0.28]:
			for q: Array in [[2.90, 7.86], [2.76, 7.86], [2.10, 0.0], [1.93, 0.0]]:
				pts.append(W(s * float(q[0]), q[1], at + e))
		k.sol_hull(pts)
	z.call("lean", Q(-1.95, 1.35, -39.35), Q(-2.20, 4.98, -40.35), Q(-4.55, 3.70, -40.85), "Go up the ladder", "Three holes up, the first with its cap off", "Somebody's",
		"It is as long as two men are thick through. There is a bed, folded so that it could be counted. There is a box, and a bowl on it, upside down, and dry.\n\nAt the far end, where only he can see it, somebody has drawn a window.", {"kind": "look", "name": "A ladder on wheels", "reach": 1.8, "box": [-3.10, 0.28, -39.68, -1.85, 8.30, -39.02]})


# ------------------------------------------------------------------ who is in, who is out
## how many are out on a raid, by the clock of the week: the great one from Sande 22:00 to Tyusde 04:30, the small one from Vensde 21:00 to Tarsde 05:00
static func out_on(wd: int, hr: float) -> int:
	if wd == 6 and hr >= 22.0 or wd == 0 or wd == 1 and hr < 4.5:
		return 24
	if wd == 2 and hr >= 21.0 or wd == 3 and hr < 5.0:
		return 8
	return 0


## eight rows of eight tags of bone over the door to the vats, and under them nine nails with nothing on them. White side out, he is in
static func _tags(z: Node3D, k: Kit) -> void:
	k.push(k.at(W(0, 3.02, CZ0)))
	k.bx("tab.char", -1.36, 0.0, 0.0, 1.36, 2.62, 0.045, 0.012, "n")
	for y: float in [0.0, 2.57]:
		k.bx("n.giltb", -1.36, y, 0.045, 1.36, y + 0.05, 0.056, 0.0, "n")
	for r in 9:
		for c in 8 if r < 8 else 9:
			k.tube("n.iron", PackedVector3Array([W(-1.12 + 0.32 * c if r < 8 else -1.12 + 0.28 * c, 2.42 - 0.268 * r, 0.04), W(-1.12 + 0.32 * c if r < 8 else -1.12 + 0.28 * c, 2.425 - 0.268 * r, 0.085)]), 0.005, 5, true)
	for r in range(4, 8):
		for c in 8:
			k.put(_tag64(k, true), k.at(_at_tag(r, c)))
	k.pop()
	var f := Transform3D(Basis.IDENTITY, Q(0, 3.02, CZ0))
	var set: Array = []
	for g in 2:      # the great raid's three rows, the small one's one
		var pair: Array = []
		for w in 2:
			var q := Kit.new()
			for r in range(0, 3) if g == 0 else range(3, 4):
				for c in 8:
					q.put(_tag64(q, w == 0), Transform3D(Basis(Vector3.BACK, 0.05 * (h1(r * 8 + c, 21) - 0.5)), _at_tag(r, c)))
			pair.append(z.call("mover", "Tags%d%s" % [g, "wb"[w]], q, f))
		set.append(pair)
	z.set_meta("tags", set)


static func _at_tag(r: int, c: int) -> Vector3:
	return W(-1.12 + 0.32 * c, 2.425 - 0.268 * r, 0.074)


static func _tag64(k: Kit, white: bool) -> String:
	var nm := "tag64%s" % ("w" if white else "b")
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		O.slab(p, "n.bone" if white else "n.lac", PackedVector2Array([V(-0.052, -0.205), V(0.052, -0.205), V(0.052, -0.022), V(0.030, 0.006), V(-0.030, 0.006), V(-0.052, -0.022)]), -0.005, 0.005)
		p.lathe_z("n.iron", W(0, -0.008, 0.0062), 0.009, 0.003, 8)
		for j in 3:      # a name
			p.bx("n.lac" if white else "n.bone", -0.030, -0.062 - 0.040 * j, 0.005, 0.030 - 0.012 * (j % 2), -0.054 - 0.040 * j, 0.0062, 0.0, "n")
	return nm


static func _count(z: Node3D, host: Node) -> int:
	var wd := posmod(int(floorf(float(host.get("sim_day")))), 7)
	return int(z.get_meta("out", out_on(wd, host.get("sim_hour"))))


static func _board(z: Node3D, _k: Kit, host: Node) -> void:
	z.set_meta("week", func(wd: int, hr: float) -> void:
		var n: int = z.get_meta("out", out_on(wd, hr))      # (the sim may say it itself: meta "out")
		var set: Array = z.get_meta("tags")
		(set[0][0] as Node3D).visible = n < 24
		(set[0][1] as Node3D).visible = n >= 24
		(set[1][0] as Node3D).visible = n < 8 or n == 24
		(set[1][1] as Node3D).visible = n >= 8 and n != 24)
	z.call("use", Q(0.0, 2.75, CZ0 + 0.10), "Count them", func(_c: Dictionary) -> bool:
		match _count(z, host):
			0: host.call("toast", "Sixty-four", "All of them white: everybody is in. There are nine nails in the last row, and nothing on them.", 6.0)
			24: host.call("toast", "Twenty-four", "Three rows have been turned, and are black. They went on *Sanḍē*, two hours before midnight, and it was quite a cheerful evening.\n\nThey are looked for on *Ṭyūsḍē*, before it is light.", 8.0)
			_: host.call("toast", "Eight", "One row has been turned. It is the small one: over the south pass, in soft shoes, and home for breakfast.", 7.0)
		return true, {"kind": "look", "reach": 3.4, "name": "Sixty-four tags", "sub": "White when he is in, black when he is out", "view": true, "toward": Q(0, 4.3, CZ0), "box": [-1.36, F + 3.02, CZ0, 1.36, F + 5.64, CZ0 + 0.06]})


# ------------------------------------------------------------------ the threads
## from every sill straight down and through the floor. When the Guest has gone they hang, and somebody up there laughs in his sleep
static func _threads(z: Node3D, ends: Array) -> void:
	var n := ends.size()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Ancient.ribbon(10)
	mm.instance_count = n
	var loose := Kit.new()
	for j in n:
		var a: Vector3 = ends[j][0]
		var b: Vector3 = ends[j][1]
		var y := b - a
		var side := y.cross(Vector3.RIGHT).normalized()
		mm.set_instance_transform(j, Transform3D(Basis(side, y, side.cross(y).normalized()), a))
		mm.set_instance_custom_data(j, Color(0.0, 0.30, 0.0, 0.6))
		mm.set_instance_color(j, Color((j + 0.5) / n, h1(j, 61), h1(j, 62), 1.0))
		var pts := PackedVector3Array()
		for i in 12:
			var t := i / 11.0
			pts.append(a.lerp(b, t) + W(0.03 * sin(t * 5.0 + j) * t * signf(-a.x), 0, 0.05 * sin(t * 4.1 + j * 2.0) * t))
		for i in 14:
			var an := i * 0.93 + j
			pts.append(b + W(cos(an) * (0.05 + 0.04 * h1(i, j)) - signf(a.x) * 0.05, 0.004 + 0.0012 * i, sin(an) * (0.05 + 0.04 * h1(i, j + 40))))
		loose.tube("s.net", pts, 0.0016, 4)
	var mi := MultiMeshInstance3D.new()
	mi.name = "ThreadsComb"
	mi.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_thread.gdshader")
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(W(-CX, 0, CZ0), W(2.0 * CX, CTOP, CZ1 - CZ0))
	z.add_child(mi)
	z.set_meta("threads", m)
	z.set_meta("pluck", -1.0)
	var l: Node3D = z.call("mover", "LooseComb", loose, Transform3D.IDENTITY)
	l.visible = false
	z.set_meta("comb_threads", [mi, l, n])
	var host: Node = z.get("host")
	# one of them, at the height of a hand
	var pick := 0
	for j in n:
		var a: Vector3 = ends[j][0]
		if a.x < 0.0 and absf(a.z - (middle(4, 0).x)) < 0.6 and a.y > F + 3.5 and a.y < F + 5.0:
			pick = j
	var at: Vector3 = ends[pick][1]
	var one := Kit.new()      # (never seen: it is what the outline is drawn round)
	one.tube("s.net", PackedVector3Array([ends[pick][0], at]), 0.004, 5)
	(z.call("mover", "ThreadOne", one, Transform3D.IDENTITY) as Node3D).visible = false
	z.call("use", at + W(0.0, 1.30, 0.0), "Touch the thread", func(_c: Dictionary) -> bool:
		if bool(host.call("has", "guest.gone")):
			host.call("toast", "A black thread", "It comes down in one's hand.", 5.0)
			return true
		m.set_shader_parameter("plucked", Vector4((pick + 0.5) / n, 0.0, 4.0, 0.0))
		z.set_meta("pluck", 0.0)
		z.set_meta("picked", pick)
		host.call("sound", "deep.thread", z.transform * (at + W(0, 1.3, 0)), 0.8)
		(z.get_meta("comb_stir") as Dictionary)["stir"] = 5.0
		host.call("toast", "A black thread", "It is tight, and cold, and it goes into the floor.\n\nAll the way up the wall people turn over, one after another, away from it. Then, all at once, they lie still.", 9.0)
		return true, {"kind": "use", "reach": 1.4, "name": "A black thread", "sub": "One end is somebody's toe", "box": [at.x - 0.05, F + 0.9, at.z - 0.05, at.x + 0.05, F + 1.9, at.z + 0.05]})


static func _breathe(z: Node3D, host: Node, dt: float) -> void:
	var q: Array = z.get_meta("comb_threads")
	var m: ShaderMaterial = z.get_meta("threads")
	var st: Dictionary = z.get_meta("comb_stir")
	st["t"] = float(st.get("t", 0.0)) + dt
	m.set_shader_parameter("t", st["t"])
	var pk: float = z.get_meta("pluck", -1.0)
	if pk >= 0.0:
		pk += dt
		m.set_shader_parameter("plucked", Vector4((float(z.get_meta("picked", 0)) + 0.5) / int(q[2]), pk, 4.0, 0.0) if pk < 6.0 else Vector4(-1, 0, 0, 0))
		z.set_meta("pluck", pk if pk < 6.0 else -1.0)
	var gone := bool(host.call("has", "guest.gone"))
	(q[0] as Node3D).visible = not gone
	(q[1] as Node3D).visible = gone
	if gone:
		var hr: float = host.get("sim_hour")
		st["laugh"] = float(st.get("laugh", 6.0)) - dt
		if float(st["laugh"]) <= 0.0:
			st["laugh"] = 24.0 + 30.0 * h1(int(float(st["t"])), 3)
			if hr > 21.5 or hr < 4.5:
				host.call("sound", "laugh.sleep", z.transform * Q(3.0 if h1(int(float(st["t"])), 5) < 0.5 else -3.0, 4.0, lerpf(CZ0, CZ1, h1(int(float(st["t"])), 9))), 0.35)


# ------------------------------------------------------------------ the Hall of Sitting Scripts
const FALLS := [-3.0, -7.4, -14.6, -19.0]
const POSTS := [-5.2, -9.1, -12.9, -16.8]
const TABLES := [-3.45, -8.35, -13.65, -17.75]
const HX := 7.0
const HZ := -22.0
const HTOP := 8.6


## where a singer sits: which fall (0..3 from the south), side, row (0 at the wall), place (-1, 1)
static func sits(side: int, f: int, row: int, s: float) -> Vector3:
	return Q(side * (6.6 - (0.90 + 0.62 * row)), 0.03, float(FALLS[f]) + 0.42 * s)


static func _chant(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	# in from the court: two steps, inside the wall
	k.push(k.at(W(10.65, 0, -11), PI * 0.5))
	k.stair("n.cut", 0.0, 0.0, 0.0, 2.2, 0.15, 0.30, 2, {})
	k.pop()
	k.flat("n.cut", rect(HX - 0.02, -12.1, 10.06, -9.9), F)
	k.sol_floor(rect(HX - 0.1, -12.2, 10.06, -9.8), F)
	k.sol_floor(rect(10.0, -12.2, 10.7, -9.8), 0.0)
	k.push(k.at(W(0, F, 0)))
	for q: Array in [[-12.1, -11.0], [-9.9, -11.0]]:
		k.wall("chant.wall", V(HX + 0.7, q[0]), V(10.65, q[0]), 0.3, -F, 3.2, [], {"at": V(9.0, q[1])})
	k.flat("n.plank", rect(HX + 0.68, -12.1, 10.65, -9.9), 3.2, false)
	k.quad("n.lac", W(10.645, 2.89, -12.1), W(10.645, 2.89, -9.9), W(10.645, 3.21, -9.9), W(10.645, 3.21, -12.1), Vector3.LEFT)      # (over the door: one saw past the end of the ceiling to the back of the court's wall)
	k.flat("n.lac", rect(10.645, -12.1, 11.0, -9.9), 2.894, false)
	k.flat("f.boardk", rect(-HX, HZ, HX, 0.0), 0.0)
	k.sol_floor(rect(-HX - 0.3, HZ - 0.3, HX + 0.3, 0.3), 0.0)
	var at := {"at": V(0, -11), "revkey": "n.cut"}
	k.wall("chant.wall", V(HX, 0), V(HX, HZ), 0.7, 0.0, HTOP, [{"s": 11.0, "w": 2.2, "h": 3.2, "nosill": true}], at)
	k.wall("chant.wall", V(-HX, 0), V(-HX, HZ), 0.7, 0.0, HTOP, [{"s": 5.2, "w": 1.4, "h": 2.3, "nosill": true}, {"s": -float(Rooms.HATCH[0]), "w": Rooms.HATCH[1], "h": Rooms.HATCH[3], "y": Rooms.HATCH[2]}, {"s": -Rooms.DRY, "w": 1.2, "h": 2.2, "nosill": true}], at)
	k.wall("chant.wall", V(-HX, HZ), V(HX, HZ), 0.7, 0.0, HTOP, [{"s": HX, "w": 1.6, "h": 2.6, "nosill": true}], at)
	k.wall("chant.wall", V(-HX, 0), V(HX, 0), 0.7, 0.0, HTOP, [], at)
	# (the five lamps' shadows know only the cloaks and who sits in them: boards inside the walls, or they light the Comb, the nine pegs and the wash house too)
	if not k.has_part("blindchant"):
		var bl := k.part("blindchant", 0.0)
		for q: Array in [[HX + 0.35, HZ - 0.40, -12.13, -0.2], [HX + 0.35, -12.13, -9.87, 3.23], [HX + 0.35, -9.87, 0.4, -0.2], [-HX - 0.35, HZ - 0.40, -17.43, -0.2], [-HX - 0.35, -17.43, -16.17, 2.23], [-HX - 0.35, -16.17, -9.53, -0.2], [-HX - 0.35, -9.53, -8.42, 2.17], [-HX - 0.35, -9.53, -8.42, -0.2, 1.06], [-HX - 0.35, -8.42, -5.93, -0.2], [-HX - 0.35, -5.93, -4.47, 2.33], [-HX - 0.35, -4.47, 0.4, -0.2]]:
			bl.bx("n.tar", float(q[0]) - 0.04, q[3], q[1], float(q[0]) + 0.04, q[4] if q.size() > 4 else HTOP - 0.05, q[2], 0.0)
		for q: Array in [[-HX - 0.35, -0.83, -0.2], [-0.83, 0.83, 2.63], [0.83, HX + 0.35, -0.2]]:
			bl.bx("n.tar", q[0], q[2], HZ - 0.40, q[1], HTOP - 0.05, HZ - 0.32, 0.0)
		k.stands("blindchant")
		k.put("blindchant", Transform3D.IDENTITY)
	k.flat("f.boardk", rect(-0.8, CZ1 - 0.02, 0.8, HZ + 0.02), 0.0)      # (to the Comb)
	k.sol_floor(rect(-1.0, CZ1 - 0.1, 1.0, HZ + 0.1), 0.0)
	k.flat("f.boardk", rect(-8.42, -5.9, -HX + 0.02, -4.5), 0.0)          # (to the kitchen)
	k.sol_floor(rect(-8.5, -6.0, -HX + 0.1, -4.4), 0.0)
	for q: Array in [[HX, -11.0, -PI * 0.5, 2.2, 3.2], [-HX, -5.2, PI * 0.5, 1.4, 2.3], [-HX, Rooms.DRY, PI * 0.5, 1.2, 2.2]]:
		k.push(k.at(W(q[0], 0, q[1]), q[2]))
		O.frame(k, q[3], q[4], {"hue": "none", "cloth": false, "hood": false, "out": 0.26})
		k.pop()
	# a dado of boards, so that nobody leans on the wall
	for q: Array in [[-HX, 0.0, -HX, -4.3], [-HX, -6.1, -HX, Rooms.DRY + 0.80], [-HX, Rooms.DRY - 0.80, -HX, HZ], [HX, 0.0, HX, -9.7], [HX, -12.3, HX, HZ]]:
		var x: float = q[0]
		var s := signf(x)
		k.bx("n.tar", minf(x, x - s * 0.05), 0.0, q[3], maxf(x, x - s * 0.05), 1.05, q[1], 0.008, "b" + ("e" if s > 0.0 else "w"))
		k.bx("n.giltb", minf(x, x - s * 0.065), 1.05, q[3], maxf(x, x - s * 0.065), 1.085, q[1], 0.0, "b" + ("e" if s > 0.0 else "w"))
	for q: Array in [[-HX, 0.0, HX], [-HX, HZ, -1.14], [1.14, HZ, HX]]:
		var zz: float = q[1]
		var s := 1.0 if zz < -1.0 else -1.0
		k.bx("n.tar", q[0], 0.0, minf(zz, zz + s * 0.05), q[2], 1.05, maxf(zz, zz + s * 0.05), 0.008, "b" + ("n" if s > 0.0 else "s"))
		k.bx("n.giltb", q[0], 1.05, minf(zz, zz + s * 0.065), q[2], 1.085, maxf(zz, zz + s * 0.065), 0.0, "b" + ("n" if s > 0.0 else "s"))
	# eight posts, what lies on them, boards
	var post := O.column(k, 7.0, 0.22, {"a": "tab.char", "b": "tab.black", "collar": "col.raw", "span": 2.0})
	k.stands(post)
	for x: float in [-4.6, 4.6]:
		for zz: float in POSTS:
			k.put(post, k.at(W(x, 0, zz), PI * 0.5))
			k.sol_cyl(W(x, 0.0, zz), 0.36, 3.0)
		O.beam(k, V(x, 0.0), V(x, HZ), 7.62, 0.62, 0.36, {"hue": "none", "bay": 3.9})
	for zz: float in POSTS:
		O.beam(k, V(-HX, zz), V(HX, zz), 8.20, 0.58, 0.30, {"hue": "none", "bay": 2.3})
	for j in 12:
		k.bx("n.tar", -HX + 0.58 + 1.166 * j - 0.07, 8.20, HZ, -HX + 0.58 + 1.166 * j + 0.07, 8.44, 0.0, 0.01, "tns")
	k.flat("n.plank", rect(-HX, HZ, HX, 0.0), 8.44, false)
	# eight falls of the Song. Its end hangs under the roof, and its beginning is on the floor, and is what they sit on
	var fall := O.scriptfall(k, m, 1.9, 7.4, 3.0, "h.bone")
	Beds.calm(m, fall)
	(m.call("mat", fall) as ShaderMaterial).shader = load("res://black_ninth/shaders/bn_song.gdshader")      # (one sits on it)
	for side: float in [-1.0, 1.0]:
		for f in 4:
			var zz: float = FALLS[f]
			k.put(fall, k.at(W(side * 6.6, 0, zz), -side * PI * 0.5))
			k.sol_box(minf(side * 6.40, side * HX), 0.0, zz - 0.98, maxf(side * 6.40, side * HX), 2.6, zz + 0.98)      # (nobody goes in behind the words)
			for e: float in [-0.7, 0.7]:
				k.tube("n.rope", PackedVector3Array([W(side * 6.6, 7.42, zz + e), W(side * 6.6, 8.22, zz + e * 0.9)]), 0.008, 5)
			for row in 4:
				for s: float in [-1.0, 1.0]:
					var c := V(side * (6.6 - (0.90 + 0.62 * row)), zz + 0.42 * s)
					k.push(k.at(W(c.x, 0.0, c.y), h1(row * 2 + f * 9 + int(side * 40.0 + s * 3.0), 3) * TAU))
					Beds.spill(k, "worn", rect(-0.34, -0.34, 0.34, 0.34), 0.0265)
					k.pop()
	# and the ninth
	O.hanging(k, m, "h.mute", 2.6, 7.5, {"p": W(0, 7.86, -20.9), "n": 10})
	Beds.calm(m, "hg_h.mute_260_750")
	for e: float in [-1.0, 1.0]:
		k.tube("n.rope", PackedVector3Array([W(e, 7.88, -20.87), W(e, 8.44, -20.87)]), 0.008, 5)
	k.sol_box(-1.3, 0.30, -20.93, 1.3, 2.6, -20.81)
	# It is quite black, and at the end of a dark hall nobody saw it: so the wall behind it is the one pale wall there is here, and is lit, by four lamps that one sees only from there.
	# (It has no light of its own. One sees it because of what it is in the way of)
	k.wall("chant.lime", V(-HX, HZ + 0.014), V(HX, HZ + 0.014), 0.01, 0.0, HTOP - 0.16, [{"s": HX, "w": 1.6, "h": 2.6, "nosill": true}], {"at": V(0, -11), "solid": false})
	for q: Array in [[-0.72, 1.55], [0.72, 1.55], [-0.72, 3.60], [0.72, 3.60]]:
		k.put(O.lantern(k, q[1], 0.17, 0.40, "p.oil"), k.at(W(q[0], 8.42, -21.42)))
	z.call("area", W(0, F + 4.6, -21.02), Vector3.FORWARD, 2.3, 6.0, WARM, 4.0, 2.36, {"spec": 0.0, "fog": 0.25, "name": "Behind"})      # (its reach ends before the Comb begins)
	# and a mat before it, the other way round
	k.bx("c.black", -0.46, 0.0, -20.60, 0.46, 0.034, -19.68, 0.010, "b")
	k.band("c.sack", rect(-0.445, -20.585, 0.445, -19.695), rect(-0.405, -20.545, 0.405, -19.735), 0.0385)
	k.put(O.butter(k), k.at(W(0.70, 0.0, -19.86)))
	k.push(k.at(W(-0.68, 0.0, -19.88), 0.5))      # (the bell with which it would be ended)
	k.lathe("n.brz", PackedVector2Array([V(0.070, 0.0), V(0.062, 0.020), V(0.048, 0.055), V(0.036, 0.085), V(0.012, 0.100), V(0.014, 0.108)]), 20)
	k.lathe("n.giltb", PackedVector2Array([V(0.013, 0.106), V(0.018, 0.125), V(0.010, 0.150), V(0.019, 0.172), V(0.0, 0.186)]), 14)
	k.pop()
	# nine lamps to a row, and eight of them burn
	var table := P.lowtable(k, 3.1, 0.40, 0.42, "n.lac")
	k.stands(table)
	for t in 4:
		var zz: float = TABLES[t]
		k.put(table, k.at(W(0, 0, zz), PI * 0.5))
		k.sol_box(-0.24, 0.0, zz - 1.56, 0.24, 0.46, zz + 1.56)
		for row in 2:
			for j in 9:
				var p := W(-0.10 + 0.20 * row, 0.42, zz + 1.36 - 0.34 * j)
				if j == 8:
					k.put(O.butter(k), k.at(p))
				else:
					O.light_butter(k, p)
		z.call("omni", W(0, F + 1.25, zz), WARM, 3.6, 12.0, {"att": 0.9, "shadow": true, "fog": 0.22, "spec": 0.0, "size": 0.05, "casts": Kit.STANDS})
	_drum(z, k, host)
	_gong(z, k, host)
	for q: Array in [[HX - 0.45, -13.0], [HX - 0.45, -9.0], [-HX + 0.45, -13.2], [-HX + 0.45, -8.8]]:      # the red ones, by the two ways across
		k.tube("n.iron", PackedVector3Array([W(signf(q[0]) * HX, 3.62, q[1]), W(q[0], 3.66, q[1])]), 0.014, 6)
		k.put(O.lantern(k, 0.30, 0.17, 0.40, "p.lant"), k.at(W(q[0], 3.64, q[1])))
	for x: float in [-1.0, 1.0]:
		z.call("omni", W(x * (HX - 0.8), F + 2.85, -11.0), RED, 2.0, 5.5, {"att": 1.0, "fog": 0.5, "spec": 0.25, "shadow": true})
	k.pop()
	z.call("probe", W(0, F + 4.2, -11.0), W(14.4, 8.8, 22.4), {"off": W(0, -1.6, 0.6), "k": 0.7})
	z.call("use", Q(-5.7, 0.35, FALLS[2] + 0.1), "Sit down on the verse", func(_c: Dictionary) -> bool:
		host.call("pass_time", 1.0, "An hour of it", "One sits down on the opening words. They are quite soft.\n\nSomebody hums the end, and the rest of them go on from there, down the wall, toward the floor. Nobody sings loudly. When they come to the line that one is sitting on, they stop, and look at one, and wait.", Callable())
		return true, {"kind": "use", "reach": 2.0, "name": "The Song, let down from the roof", "sub": "It ends as a mat", "box": [-6.0, 0.28, FALLS[2] - 0.98, -3.2, 0.40, FALLS[2] + 0.98]})
	z.call("use", Q(0.0, 0.62, TABLES[1] - 1.36), "Light it", func(_c: Dictionary) -> bool:
		host.call("toast", "The ninth in the row", "It has oil, and it has a wick, and it does not take.\n\nSomebody has put a drop of water in it. One would have to, to be sure.", 6.0)
		return true, {"kind": "use", "reach": 1.7, "name": "A lamp that is out", "sub": "There is one in every row"})


## the great drum, and a horn to each side of it
static func _drum(z: Node3D, k: Kit, host: Node) -> void:
	k.stands(P.drum(k))
	k.put(P.drum(k), k.at(W(0, 0, -0.66)))
	k.sol_box(-1.02, 0.0, -1.14, 1.02, 2.5, -0.18)
	for s: float in [-1.0, 1.0]:
		k.put(P.horn(k), k.at(W(s * 2.20, 0, -0.62), s * PI * 0.5))
		k.sol_box(minf(s * 2.20, s * 5.70), 0.0, -0.86, maxf(s * 2.20, s * 5.70), 0.95, -0.36)
	for q: Array in [[0.56, 0.46, -1.84, -1.22], [0.50, 0.23, -2.16, -1.84]]:      # what one stands on to reach the middle of it
		k.bx("n.lac", -q[0], 0.0, q[2], q[0], float(q[1]) - 0.03, q[3], 0.012, "b")
		k.bx("n.lacr", -float(q[0]) - 0.02, float(q[1]) - 0.03, float(q[2]) - 0.02, float(q[0]) + 0.02, q[1], q[3], 0.008)
		k.sol_box(-q[0], 0.0, q[2], q[0], q[1], q[3])
	k.push(k.at(W(0.72, 0.14, -1.06), 0.5))      # what it is beaten with
	k.tube("n.pale", PackedVector3Array([W(-0.30, 0.03, 0), W(0.24, 0.05, 0)]), 0.016, 7, true)
	k.ball("n.felt", W(0.30, 0.06, 0), 0.062, 12, 0.9)
	k.pop()
	# over it the wheel, and what the fire makes of the wheel on the wall
	if not k.has_part("songwheel"):
		O.wheel(k.part("songwheel", 0.0), 1.25, {"rim": "n.iron2", "spoke": "n.iron2", "iron": "n.gilt2", "grip": "n.gilt2", "beads": false, "thick": 0.055})
	k.stands("songwheel")
	k.put("songwheel", k.at(W(0, 5.25, -0.62), PI))
	for e: float in [-1.0, 1.0]:
		k.tube("n.iron", PackedVector3Array([W(e * 1.10, 5.25, 0.02), W(e * 1.10, 5.25, -0.62)]), 0.014, 6)
		O.brazier(k, W(e * 2.70, 0.0, -1.95), 0.27, 0.62)
	z.call("spot", W(0, F + 2.75, -2.05), W(0, F + 5.5, 0), FIRE, 6.0, 7.5, 58.0, {"att": 0.8, "edge": 0.7, "fog": 0.25, "spec": 0.0, "shadow": true, "size": 0.03, "casts": Kit.STANDS})
	var st := {"n": 0, "t": 0.0}
	z.call("tick", func(dt: float) -> void: st["t"] = float(st["t"]) + dt)
	z.call("use", Q(0.0, 1.42, -1.10), "Beat the drum", func(_c: Dictionary) -> bool:
		if float(st["t"]) > 9.0:
			st["n"] = 0
		st["t"] = 0.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "drum", z.transform * Q(0, 1.42, -0.7), 1.0)
		if int(st["n"]) == 8:
			host.call("toast", "Eight", "That is all of them. It goes on in the floor for some time.", 4.0)
		elif int(st["n"]) >= 9:
			st["n"] = 0
			(z.get_meta("comb_stir") as Dictionary)["stir"] = 20.0
			host.call("toast", "Nine", "Nobody has ever heard that one. On the other side of the wall sixty-four people have put their hands over their ears.", 7.0)
		return true, {"kind": "use", "reach": 2.0, "name": "The great drum", "sub": "It is beaten eight times"})


## what they are called to supper with
static func _gong(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(-HX + 0.62, 0, -11.0), PI * 0.5))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 1.30 - 0.07, 0.0, -0.07, s * 1.30 + 0.07, 3.02, 0.07, 0.014)
		k.bx("n.lac", s * 1.30 - 0.11, 0.0, -0.40, s * 1.30 + 0.11, 0.16, 0.40, 0.02, "b")
		k.bx("n.giltb", s * 1.30 - 0.075, 2.78, -0.075, s * 1.30 + 0.075, 2.83, 0.075)
	O.slab(k, "n.lac", PackedVector2Array([V(-1.62, 2.98), V(1.62, 2.98), V(1.72, 3.20), V(1.50, 3.14), V(-1.50, 3.14), V(-1.72, 3.20)]), -0.10, 0.10)
	k.sol_box(-1.42, 0.0, -0.40, 1.42, 3.1, 0.40)
	k.pop()
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, -1.22, 0)))      # (its face to +z)
	var pr := PackedVector2Array([V(0.0, 0.050), V(0.16, 0.046), V(0.22, 0.020), V(0.62, 0.012), V(0.82, 0.004), V(0.93, -0.02), V(0.95, -0.09)])
	pr.reverse()
	q.lathe("n.brz", pr, 48)
	q.lathe("n.brz", PackedVector2Array([V(0.0, -0.004), V(0.80, -0.016), V(0.92, -0.04), V(0.93, -0.09)]), 48)
	q.pop()
	for r: float in [0.30, 0.46, 0.60, 0.74]:      # what the hammer left
		var ring := PackedVector3Array()
		for c in 41:
			ring.append(W(cos(TAU * c / 40.0) * r, -1.22 + sin(TAU * c / 40.0) * r, 0.0165 - 0.010 * r))
		q.tube("n.giltb", ring, 0.0035, 4)
	for s: float in [-1.0, 1.0]:
		q.tube("n.rope", PackedVector3Array([W(s * 0.52, 0.0, 0.0), W(s * 0.50, -0.42, -0.04)]), 0.013, 6)
	var xf := Transform3D(Basis(Vector3.UP, PI * 0.5), Q(-HX + 0.62, 3.0, -11.0))
	var n: Node3D = z.call("mover", "Gong", q, xf)
	for g: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (it swings)
	var st := {"t": 99.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 14.0:
			return
		st["t"] = float(st["t"]) + dt
		var a := 0.16 * exp(-0.30 * float(st["t"])) * sin(3.0 * float(st["t"]))
		n.transform = xf * Transform3D(Basis(Vector3.RIGHT, -a), Vector3.ZERO))
	z.call("use", Q(-HX + 0.80, 1.75, -11.0), "Strike the gong", func(_c: Dictionary) -> bool:
		st["t"] = 0.0
		host.call("sound", "gong", z.transform * Q(-HX + 0.6, 1.8, -11.0), 1.0)
		var hr: float = host.get("sim_hour")
		host.call("toast", "The gong", "Doors open, a long way off. There is a noise of sandals, and then of people who have been told that it is not supper." if hr < 16.5 or hr > 19.5 else "It was about to be done anyway. Somebody in the kitchen says a word, and drops a lid.", 6.0)
		return true, {"kind": "use", "reach": 2.1, "name": "A gong", "sub": "Out of a customs house"})


# ------------------------------------------------------------------ the one that is made up
## the pair of shoes that turns round; and the hole for whoever asks. Whoever sleeps in it wakes with a thread on his toe
static func _visitor(z: Node3D, host: Node) -> void:
	var xf := Transform3D(Basis.IDENTITY, W(0, F, 0)) * mouth(-1, 3, -1)
	var lo := 0.08 - middle(3, -1).y
	var q := Kit.new()
	q.put(P.pair(q, 7), Transform3D.IDENTITY)
	var st := {"turned": -99.0}
	var at := xf * Transform3D(Basis.IDENTITY, W(-1.19 + 0.34 * 5, lo + 0.002, -0.13))
	var n: Node3D = z.call("mover", "PairNine", q, at)
	z.call("use", at.origin + W(0.12, 0.14, 0), "Turn the shoes round", func(_c: Dictionary) -> bool:
		var now := float(host.get("sim_day")) * 24.0 + float(host.get("sim_hour"))
		var back := now - float(st["turned"]) > 0.5
		st["turned"] = now if back else -99.0
		n.transform = at * Transform3D(Basis(Vector3.UP, PI if back else 0.0), Vector3.ZERO)
		host.call("sound", "wood", z.transform * at.origin, 0.3)
		host.call("toast", "One pair", "Toes to the wall, like the others. They are warm." if back else "Toes out, as they were. It seems to be what they want.", 4.0)
		return true, {"kind": "use", "reach": 1.8, "name": "A pair of shoes", "sub": "The only one that looks at one"})
	z.call("tick", func(_dt: float) -> void:
		if float(st["turned"]) > -90.0 and float(host.get("sim_day")) * 24.0 + float(host.get("sim_hour")) - float(st["turned"]) > 0.5:
			st["turned"] = -99.0      # (and nobody has been by)
			n.transform = at)
	# the bed
	var c := middle(8, 0)
	var th := Kit.new()
	th.tube("n.tar", PackedVector3Array([W(-2.950, c.y - HH - 0.03, c.x + 0.13), W(-2.948, 0.5, c.x + 0.13), W(-2.950, 0.0, c.x + 0.13)]), 0.0018, 4)
	th.put(Rooms.eye(th), Transform3D(Basis.IDENTITY, W(-2.95, 0.0, c.x + 0.13)))
	var own: Node3D = z.call("mover", "ThreadOwn", th, Transform3D(Basis.IDENTITY, W(0, F, 0)))
	own.visible = false
	z.call("tick", func(_dt: float) -> void:
		var tied := bool(host.call("has", "thread.tied")) and not bool(host.call("has", "guest.gone"))
		if own.visible != tied:
			own.visible = tied)
	z.call("use", Q(-3.05, c.y - 0.20, c.x - 0.35), "Lie down", func(_c: Dictionary) -> bool:
		var h: float = host.get("sim_hour")
		var first := not bool(host.call("has", "thread.tied"))
		var free := bool(host.call("has", "guest.gone"))
		var said := "One lies on one's back. It is exactly as long as one is.\n\nOne does not dream. It is like the step that one takes at the bottom of a stair when there is not another. In the morning there is a black thread on one's great toe, and it goes out over the sill, and down, and through the floor, and is tight."
		if free:
			said = "One dreams of a boat, and of somebody who is rowing it, and does not turn round. All night, on both sides, people talk in their sleep, and laugh, and one of them sings.\n\nIn the morning nobody says anything. They are all looking at the ninth lamp."
		elif not first:
			said = "One knows now what it is like. It is no worse. Something down there shifts a little, to make room."
		host.call("pass_time", fposmod(5.0 - h, 24.0), "A night in the Comb", said, func() -> void:
			if not free:
				host.call("set_flag", "thread.tied")
			host.call("set_flag", "comb.slept"))
		return true, {"kind": "use", "reach": 1.9, "name": "A hole that is made up", "sub": "Nobody has said whose it is", "box": [-5.70, F + c.y - HH - 0.06, c.x - 1.12, -2.84, F + c.y + HH + 0.06, c.x + 1.12]})


# ------------------------------------------------------------------ all of it
static func marks() -> Array:
	var out: Array = []
	for side in [-1, 1]:      # the Song, backwards: eight to a fall
		for f in 4:
			for row in 4:
				for s: float in [-1.0, 1.0]:
					out.append({"id": "sing%d" % out.size(), "do": "chant", "p": sits(side, f, row, s), "yaw": -90.0 if side < 0 else 90.0, "who": "novice", "sit": 0.0, "room": "qua.chant", "hours": [19.4, 20.3]})
	for side in [-1, 1]:      # and the beds they have, in the same order
		for i in 8:
			for t in 4:
				var kind := str((WEST if side < 0 else EAST)[3 - t])[i]
				var id := i * 4 + t + (36 if side > 0 else 0)
				var s := 1.0 if h1(id, 2) < 0.5 else -1.0
				if i == 0:
					s = float(-cut(side, i))
				var o := {"id": "bed%d" % ((0 if side < 0 else 32) + i * 4 + t), "do": "sleep", "p": Transform3D(Basis.IDENTITY, W(0, F, 0)) * mouth(side, i, t) * W(0.34 * s, -HH + 0.09, -1.32), "yaw": -90.0 if side < 0 else 90.0, "who": "novice",
					"side": side, "column": i, "tier": t, "room": "qua.comb", "hours": [21.0, 4.7], "seen": kind != "c"}
				if kind == "g":
					o["who"] = "undyed"
				if kind == "s":      # (his feet are drawn by the zone: mover "Feet<id>", 20:00 to 4:45)
					o["drawn"] = "Feet%d" % id
				out.append(o)
	for s: float in [-1.0, 1.0]:
		out.append({"id": "watch%d" % (0 if s < 0.0 else 1), "do": "watch", "p": Q(s * 1.95, 0, CZ0 + 0.95), "yaw": 180.0, "who": "undyed", "sit": 0.5, "room": "qua.comb", "hours": [20.5, 5.0], "say": "He is awake. He is very nearly awake."})
		out.append({"id": "horn%d" % (0 if s < 0.0 else 1), "do": "blow", "p": Q(s * 1.62, 0, -0.64), "yaw": -90.0 * s, "who": "novice", "room": "qua.chant", "hours": [19.25, 19.4]})
	out.append({"id": "drum", "do": "drum", "p": Q(0, 0.46, -1.53), "yaw": 180.0, "who": "novice", "room": "qua.chant", "hours": [19.25, 19.4]})
	out.append({"id": "gong", "do": "strike", "p": Q(-5.3, 0, -11.0), "yaw": 90.0, "who": "novice", "room": "qua.chant", "hours": [17.9, 18.0]})
	out.append({"id": "wicks", "do": "light", "p": Q(0.7, 0, -1.6), "yaw": 90.0, "who": "novice", "room": "qua.chant", "path": [Q(0.75, 0, -1.6), Q(0.75, 0, -19.2), Q(-0.75, 0, -19.2), Q(-0.75, 0, -1.6)], "hours": [18.9, 19.25]})
	out.append({"id": "sweep", "do": "sweep", "p": Q(0, 0, -44.0), "yaw": 180.0, "who": "old man", "room": "qua.comb", "path": [Q(-0.8, 0, -46.0), Q(0.8, 0, -36.0), Q(-0.8, 0, -30.0), Q(0.6, 0, -24.4)], "hours": [3.4, 4.3], "say": "He sweeps toward the middle, and then he looks up, at all of them, for rather a long time."})
	out.append({"id": "cook", "do": "stir", "p": Q(Rooms.RX - 0.10, 0, Rooms.RZ + 1.42), "yaw": 0.0, "who": "cook", "room": "qua.kitchen", "hours": [3.5, 20.0], "say": "Do you take salt?"})
	out.append({"id": "stoker", "do": "feed", "p": Q(-15.98, 0, -4.22), "yaw": -25.0, "who": "undyed", "room": "qua.kitchen", "node": "qk.s", "path": [Q(-16.45, 0, -1.0), Q(-15.98, 0, -4.22)], "hours": [3.5, 19.0]})
	for j in 3:
		out.append({"id": "fold%d" % j, "do": "fold", "p": Q(-13.6 + 1.7 * j, 0, -9.85), "yaw": 0.0, "who": "undyed", "room": "qua.kitchen", "hours": [9.0, 11.5]})
	out.append({"id": "churn", "do": "churn", "p": Q(-14.80, 0, -1.25), "yaw": 180.0, "who": "novice", "room": "qua.kitchen", "node": "qk.s", "hours": [4.0, 5.0]})
	for j in 9:
		out.append({"id": "wash%d" % j, "do": "wash", "p": Q(Rooms.BX + Rooms.BW * (j + 0.5), 0.05, -20.84), "yaw": 0.0, "who": "novice" if j < 8 else "ronin", "n": j, "room": "qua.wash", "hours": [4.7, 5.4]})
	out.append({"id": "shave.a", "do": "shave", "p": Q(-9.75, 0, -13.8), "yaw": -90.0, "who": "novice", "room": "qua.wash", "when": "phiraide 6"})
	out.append({"id": "shave.b", "do": "sit", "p": Q(-9.35, 0, -14.4), "yaw": -90.0, "who": "novice", "sit": 0.43, "room": "qua.wash", "when": "phiraide 6"})
	return out


static func stores() -> Array:
	var out: Array = []
	for q: Array in Rooms.STORES:
		out.append({"room": "qua.kitchen", "good": q[0], "in": q[1], "n": int(q[2]), "kg": float(q[3]), "cap_kg": float(q[4]), "cap_m3": float(q[5]), "kg_m3": float(q[6]), "p": Q(q[7][0], 0.0, q[7][1])})
	return out


static func _neighbours(z: Node3D, host: Node) -> bool:
	var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
	var sees: Array = []
	if p.z < -38.0 and absf(p.x) < 3.4:      # (what shows between the leaves of the vats' door)
		sees.append("under")
	(z.get("spec") as Dictionary)["sees"] = sees
	return sees.is_empty()


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: Object = z.get("mats")
	var host: Node = z.get("host")
	var sp: Dictionary = z.get("spec")
	var cold := Color(0.42, 0.50, 0.72)
	sp["amb"] = 0.05
	sp["ambc"] = cold
	_chant(z, k, m, host)
	_comb(z, k, m, host)
	_visitor(z, host)
	k.flat("n.cut", rect(-0.7, CZ0 - 0.32, 0.7, CZ0 + 0.02), F + 0.003)
	P.gates(z, "VatsDoor", Transform3D(Basis(Vector3.UP, PI), Q(0, 0.004, CZ0 - 0.10)), 1.4, 2.3, {"hue": "none", "near": 2.5, "full": 1.40})
	Rooms.lobby(z, k, m, host, way(), middle(8, 0).x)
	Rooms.kitchen(z, k, m, host)
	Rooms.wash(z, k, m, host)
	P.tags(k, NOTES)
	k.tube("n.iron", PackedVector3Array([W(-3.074, 2.984, -25.02), W(-2.992, 2.982, -25.02)]), 0.0022, 5, true)      # (a nail, in the joint between two of the bricks)
	Beds.bounced(z, [
		{"a": W(-19.6, -4.55, -26.55), "b": W(7.45, 8.975, 0.5), "energy": 1.7, "once": true},      # chant hall, kitchen, wash
		{"a": W(-15.4, -3.45, -47.9), "b": W(9.5, 9.0, -23.0), "energy": 1.7, "once": true},      # the Comb and its lobby
	])
	z.set_meta("airs", [
		{"box": AABB(W(-7.8, -1.0, -22.8), W(18.6, 11.0, 24.0)), "amb": 0.07, "ambc": cold, "fog": 2.4},
		{"box": AABB(W(-6.0, -1.0, -48.0), W(11.8, 11.0, 25.2)), "amb": 0.055, "ambc": cold, "fog": 5.0},
		{"box": AABB(W(5.8, -1.0, -31.0), W(5.0, 6.0, 8.0)), "amb": 0.06, "ambc": cold, "fog": 4.0},
		{"box": AABB(W(-19.5, -1.0, -12.0), W(11.6, 6.5, 13.0)), "amb": 0.075, "ambc": cold, "fog": 9.0},
		{"box": AABB(W(-19.5, -1.0, -22.6), W(11.6, 6.0, 10.6)), "amb": 0.075, "ambc": cold, "fog": 9.0},
	])
	z.set_meta("start", [Q(0, 0.02, -26.2), 0.0])
	z.set_meta("shut", func() -> bool: return _neighbours(z, host))
