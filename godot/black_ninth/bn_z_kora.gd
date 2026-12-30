extends RefCounted
## IV. THE KORA OF MASKS (PLAN.md, section 4): the way round, seven metres wide, walked with the left hand to the wheels. Its one image: eight faces in eight
## deep niches, lit from below, each throwing its horns up the wall behind it. Its one light: a table of butter lamps under each; between them the dark, and
## in the dark whatever is worth stealing. The way begins at the east door and goes north: what was TAKEN (from the Sultan); then west, past the Mouth: what
## was PAID (by the caravans); then south: what was MADE. Axes: the house's.
##   the wheels turn for whoever passes the right way; they have a pawl in them for the other sort
##   a white woman stands at the end of the first aisle, and one walks towards her for forty metres
##   in the west aisle a bowl asks for alms (T3); the small face behind it is a door for whoever takes some out
##   behind the south ends: the strong room of the pledges, with the Keeper's book; and the maskmaker
##   and the hollow pillar, which is the way the house itself goes up

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Rooms := preload("res://black_ninth/bn_kora_rooms.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const KEYS := ["parch", "g.oil", "g.ember", "flame", "p.lant", "p.oil", "h.black", "h.red", "h.poet", "h.pens", "h.dome", "l.crimson", "l.green", "x.bars", "x.starg"]

const A := 15.4               # the inner wall
const B := 22.4               # the outer one
const Z1 := 28.0              # the south ends
const H := 7.4
const DOOR := 25.5
const WARM := Color(1.0, 0.76, 0.48)
const JARS := 689             # in the wall over the wheels (_jars counts them)

## the outer wall, bay by bay in the order of the walk: what stands in it. [the aisle, where along it, what]
const MASKS := [["e", 19.75, "unblinking"], ["e", 8.75, "reader"], ["e", -2.25, "creditor"], ["n", 10.6, "host"], ["n", -10.6, "flatterer"], ["w", -4.4, "sleeper"], ["w", 6.6, "master"], ["w", 17.6, "nurse"]]

## the letters by the east door: width, height, lines, and what paper. The last is the one that asks for nothing
const ASK := [[0.17, 0.25, 10, Vector3(1.0, 1.0, 1.0)], [0.18, 0.21, 7, Vector3(0.62, 0.47, 0.32)], [0.155, 0.26, 12, Vector3(0.55, 0.63, 0.72)], [0.20, 0.17, 5, Vector3(0.95, 0.76, 0.44)], [0.17, 0.21, 3, Vector3(1.0, 0.97, 0.90)]]

const NOTES := [
	{"kind": "look", "id": "brushes", "name": "The wall on his left", "say": "Look at the wall", "sub": "It is where he wipes his brushes", "p": Vector3(-20.6, 1.65, 34.7), "toward": Vector3(-22.3, 1.65, 34.7), "reach": 1.9, "view": true, "box": [-22.42, 0.88, 33.0, -22.3, 2.5, 36.5],
		"text": "*No. 91. A wall.* Eight colours, from the day he came, which was to have been for a winter.\n\nI counted nine. He says that there are eight, and that the other one is only where he was tired."},
	{"kind": "look", "id": "unblinking", "name": "The Unblinking", "say": "Look at the mask", "sub": "Three eyes and no lids", "p": Vector3(21.9, 1.9, 19.75), "reach": 2.8, "box": [21.9, 1.22, 18.73, 24.2, 3.97, 20.77],
		"text": "*No. 101.* The Unblinking. For the Order of the Flashing Eye, who see everything and report it upstairs.\n\nThe three eyes are glass. There is a fourth behind the left one, and it belongs to whoever has the watch."},
	{"kind": "look", "id": "reader", "name": "The Reader", "say": "Look at the mask", "sub": "The mouth is sewn", "p": Vector3(21.9, 1.9, 8.75), "reach": 2.8, "box": [21.9, 1.22, 7.73, 24.2, 3.97, 9.77],
		"text": "*No. 102.* The Reader. For the History Monks. The beak is to turn the pages with; the mouth was sewn because of what it had read.\n\nIt is my own Order. I was asked whether I was offended. I said that the stitches were very even."},
	{"kind": "look", "id": "creditor", "name": "The Creditor", "say": "Look at the mask", "sub": "Coins for eyes", "p": Vector3(21.9, 1.9, -2.25), "reach": 2.8, "box": [21.9, 1.22, -3.27, 24.2, 3.97, -1.23],
		"text": "*No. 103.* The Creditor. For the Beacon, who give light and send the bill.\n\nThe eyes are Gihon money of the year of the drought. They were taken off the eyes of somebody who had no more use for them. It is in the other book under *income*."},
	{"kind": "look", "id": "host", "name": "The Host", "say": "Look at the mask", "sub": "Its tongue is a ladle", "p": Vector3(10.6, 1.9, -21.9), "reach": 2.8, "box": [9.58, 1.22, -24.2, 11.62, 3.97, -21.9],
		"text": "*No. 104.* The Host. For the Viridian Thought, who pour the tea and ask how you are. The ladle holds a cup and a half.\n\nDo not drink what you are offered upstairs. I am not to write that in the book, so I have written it here, where people only look at the horns."},
	{"kind": "look", "id": "flatterer", "name": "The Flatterer", "say": "Look at the mask", "sub": "There is another one under it", "p": Vector3(-10.6, 1.9, -21.9), "reach": 2.8, "box": [-11.62, 1.22, -24.2, -9.58, 3.97, -21.9],
		"text": "*No. 105.* The Flatterer. For the Iridescent, who make beautiful things. Look at the chin first and then at the brow, and it stops smiling.\n\nHe made it in one night, after a letter from his master at Xanadu. I have not seen the letter. The mask is thought to be an answer."},
	{"kind": "look", "id": "sleeper", "name": "The Sleeper", "say": "Look at the mask", "sub": "Its eyes are shut", "p": Vector3(-21.9, 1.9, -4.4), "reach": 2.8, "box": [-24.2, 1.22, -5.42, -21.9, 3.97, -3.38],
		"text": "*No. 106.* The Sleeper. For the Azure Dream. The eyes are shut.\n\nUpstairs, on the blue floor, they are not. If you must cross it, walk where the beams are."},
	{"kind": "look", "id": "master", "name": "The Master", "say": "Look at the mask", "sub": "One horn is broken", "p": Vector3(-21.9, 1.9, 6.6), "reach": 2.8, "box": [-24.2, 1.22, 5.58, -21.9, 3.97, 7.62],
		"text": "*No. 107.* The Master. For the Violet Storm, sword and bow. The left horn was broken on a door-frame by the man who wore it first, on his way out of that Order for good.\n\nIt has been offered to him to have it mended. He said that it was the only part he had made himself."},
	{"kind": "look", "id": "nurse", "name": "The Nurse", "say": "Look at the mask", "sub": "A white fox", "p": Vector3(-21.9, 1.9, 17.6), "reach": 2.8, "box": [-24.2, 1.22, 16.58, -21.9, 3.97, 18.62],
		"text": "*No. 108.* The Nurse. For the White Lily, who do no harm. It is the kindest face in the house.\n\nIt is also the only one the novices ask to have turned to the wall."},
	{"kind": "look", "id": "sultan", "name": "The Sultan, by the poet's brother", "say": "Look at the portrait", "sub": "It is the wrong way up", "p": Vector3(21.6, 1.7, 25.25), "toward": Vector3(22.35, 3.1, 25.25), "reach": 3.0, "box": [22.2, 1.3, 24.1, 22.6, 5.0, 26.4],
		"text": "*No. 41.* The Sultan at a poem. It is hung as he found it, he says, after he had turned it over.\n\nOne gets used to it. When I was next taken to Qiblai to have my teeth seen to, everybody there seemed to be standing on their heads."},
	{"kind": "read", "id": "asked", "name": "Forty letters", "say": "Read the letters", "sub": "All of them would like something back", "p": Vector3(16.1, 1.3, 23.1), "toward": Vector3(15.42, 1.2, 23.1), "reach": 2.0, "box": [15.39, 0.36, 21.90, 15.52, 1.92, 24.27],
		"title": "Forty letters",
		"pages": ["*From the office of the Grand Vizier, on the good paper.*\n\n*Concerning the chair.* His Majesty has found himself on foot. He has been told that this is by order of his physicians, and he believes it, and walks. He has been as far as the river.\n\nWe beg you most urgently to send it back before he gets any farther.",
			"*From the garrison at Strongwall, on the back of a ration list.*\n\n*Concerning the bell.* It is very quiet.",
			"*From a family in the salt trade.*\n\n*Concerning the camel.* We are not asking to have it back, as it was given to pay with. We hope that it finds you well.\n\n(And under that, in another hand, and very large:)\n\n*HAS IT GOT STRAW*"],
		"note": "*No. 86.* They hang across from the things, so that the two can look at one another. None of them has been answered. But there was straw under the camel the next morning, and I had not put it there."},
	{"kind": "look", "id": "widths", "name": "Nine widths off one bolt", "say": "Look at the cloth", "sub": "It is all the same cloth", "p": Vector3(-21.3, 1.6, -10.4), "toward": Vector3(-22.2, 2.5, -10.4), "reach": 3.0, "box": [-22.39, 1.0, -13.30, -22.0, 4.36, -7.50],
		"text": "*No. 3 of the third part.* Nine widths off one bolt. The first has not been in a vat, the second once, and so on up to the last.\n\nThey hang here for the novices, who all ask the same thing. It can be washed out up to the third. I have seen three of them try it at the fourth."},
	{"kind": "look", "id": "jars", "name": "The jars", "say": "Look up at the jars", "sub": "Every ninth place is open", "p": Vector3(-16.9, 1.6, 11.13), "toward": Vector3(-15.6, 2.35, 11.13), "reach": 2.4, "box": [-15.66, 2.10, 10.92, -15.36, 2.62, 11.34],
		"text": "*No. 87.* Jars, six hundred and eighty-nine. Whoever belongs here is burnt when he is dead, and swept up, and has one.\n\nEvery ninth place is for those who went out and were not brought home. There is a lamp in it for a year, and after that there is nothing in it.\n\nOne of them came back in the fourth. He did not want it filled up. He keeps his cup there."},
	{"kind": "look", "id": "litter", "name": "His chair", "say": "Look at the chair", "sub": "One seat, two people wide", "p": Vector3(20.9, 1.3, 14.25), "reach": 2.6, "box": [21.0, 0.0, 11.9, 23.2, 3.9, 16.7],
		"text": "*No. 46.* One carrying-chair, for four men, or for six with him in it. He had said that he would have it from under the Sultan without touching anybody.\n\nThe two at the front left were asked to stand back first. That is their pole, on the cushion. Then it came down on the Vizier."},
	{"kind": "look", "id": "bell", "name": "The bell of Strongwall", "say": "Look at the bell", "sub": "It is very quiet for a bell", "p": Vector3(21.1, 1.3, 3.25), "reach": 2.4, "box": [21.4, 0.0, 2.0, 22.9, 2.6, 4.5],
		"text": "*No. 47.* One bell. It hung in the pass to give warning, and it had been given so little to do that nobody looked at it from one year to the next.\n\nThe clapper went first, to the forge. It made eleven good knives. The bell was fetched later, on a night when somebody had pulled the rope very hard."},
	{"kind": "look", "id": "die", "name": "A die of the Gihon Mint", "say": "Look into the cage", "sub": "This year's", "p": Vector3(21.3, 1.4, -6.7), "reach": 2.4, "box": [21.7, 0.9, -7.1, 22.5, 1.7, -6.3],
		"text": "*No. 48.* One die, upper and lower, of this year. The Mint has given its word that it has not lost one. That is so. It was sold, by a clerk, for a sum in money he will presently find is his own work.\n\nHe is coming on *Tarsḍē* to ask for it back."},
	{"kind": "look", "id": "dome", "name": "The Pleasure Dome", "say": "Look at the tapestry", "sub": "What there is of it", "p": Vector3(21.5, 1.7, -13.25), "toward": Vector3(22.3, 3.6, -13.25), "reach": 3.0, "box": [22.1, 2.0, -15.4, 22.7, 5.4, -11.1],
		"text": "*No. 50.* The Dome of the Sultan, wool and gold, ninety ells before the fire. That was ours, and an accident; a smoke-pot.\n\nHe had it hung up as it is. The river and the gardens are gone, he says, and what they left is the door."},
	{"kind": "look", "id": "damsel", "name": "The Damsel", "say": "Look at the statue", "sub": "She was holding something", "p": Vector3(18.9, 1.5, -19.6), "reach": 2.8, "box": [18.1, 0.3, -21.7, 19.7, 2.9, -20.2],
		"text": "*No. 51.* The Damsel, marble, from the Prophet's own stair. The dulcimer has been sawn out of her arms.\n\nHe was not there when that was done. The two who did it carried stone for a year. Then he had them put her here, so that everyone who goes round has to walk towards her."},
	{"kind": "look", "id": "bells", "name": "Twenty-four camel bells", "say": "Look at the bells", "sub": "Each from another caravan", "p": Vector3(14.0, 1.6, -21.6), "toward": Vector3(14.0, 2.4, -22.2), "reach": 2.6, "box": [13.1, 1.5, -22.6, 14.9, 2.9, -21.9],
		"text": "*Nos. 60 to 83.* Twenty-four bells. When our own people go out by night they take these along and ring them, so that it sounds like somebody coming home."},
	{"kind": "look", "id": "tea", "name": "The wall of tea", "say": "Look at the bricks", "sub": "Third pressing", "p": Vector3(6.9, 1.2, -21.2), "reach": 2.4, "box": [5.9, 0.0, -22.6, 7.9, 1.9, -21.8],
		"text": "*No. 85.* Tea in bricks, first counted at nine hundred. A thing is *paid* when its owner has handed it over himself. Nobody looks at his hands while he does it.\n\nThe hollow at the top is the kitchen's. I count them again every month."},
	{"kind": "look", "id": "keys", "name": "Two hundred and three keys", "say": "Look at the keys", "sub": "None of them is to anything here", "p": Vector3(-6.4, 1.6, -21.7), "reach": 2.2, "box": [-6.8, 1.2, -22.5, -6.0, 2.0, -22.1],
		"text": "*No. 84.* Keys, two hundred and three. The drivers hand over the chest and swallow the key, or throw it in the river, or give up the wrong one, and think that they have been clever.\n\nHe has them kept. Somewhere, he says, there are two hundred and three doors, and people on the wrong side of each."},
	{"kind": "look", "id": "camel", "name": "A camel", "say": "Look at the little one", "sub": "On wheels", "p": Vector3(-14.0, 1.3, -21.2), "reach": 2.4, "box": [-14.3, 0.9, -22.2, -13.7, 1.4, -21.6],
		"text": "*No. 90.* One camel, wood, four wheels, one ear. Paid at the second milestone by a person of about five years, who had seen that everybody was giving something.\n\nNobody has come for it. It is dusted on *Manḍē*. The straw is not in the book."},
	{"kind": "look", "id": "robe", "name": "The Founder's robe", "say": "Look at the robe", "sub": "Eight dyes", "p": Vector3(-21.4, 1.6, -18.9), "toward": Vector3(-22.2, 3.2, -18.9), "reach": 3.2, "box": [-22.6, 1.9, -20.9, -22.0, 4.5, -16.9],
		"text": "*No. 1 of the third part.* One robe. It has been in all eight vats, one after another, each time till the cloth would take no more. It was crimson first; one sees it still at the seams.\n\nEight lights together make white, say the Orders. That is so. He told them what eight dyes make, and showed them his hands."},
	{"kind": "look", "id": "spade", "name": "The first mask", "say": "Look at the spade", "sub": "It has two holes in it", "p": Vector3(-21.7, 1.6, 1.1), "reach": 2.4, "box": [-23.24, 1.24, 0.88, -22.88, 2.20, 1.32],
		"text": "*No. 2 of the third part.* The first mask. It is a spade. He had been set to dig a grave, and it was going to be his. He needed to see, so there are two holes. He did not need to say anything."},
	{"kind": "look", "id": "tallies", "name": "The left halves", "say": "Look at the tallies", "sub": "The other halves are with whoever paid", "p": Vector3(-21.6, 1.6, 12.1), "reach": 2.6, "box": [-23.18, 0.70, 10.90, -23.02, 2.70, 13.30],
		"text": "*Nos. 4,200 to 4,611.* Split tallies. We keep the left half. Whoever has the right half goes through the pass and is not touched, he and his beasts and whatever they carry, until it is used up.\n\nIt has never been broken. They speak of it in Strongbow as if it were a kind of weather."},
	{"kind": "look", "id": "wheelback", "name": "A novice's wheel", "say": "Look at the small wheel", "sub": "Black, with a gilt sword in it", "p": Vector3(-21.2, 1.3, 23.1), "reach": 2.4, "box": [-22.4, 0.0, 22.3, -21.6, 1.9, 23.9],
		"text": "*No. 19.* What the forge gives each of them to hang over his hole when he has been in eight vats. Straight spokes, all the way to the rim; there was a man who bent them, and he was asked to leave.\n\nThis one was not called for."},
	{"kind": "look", "id": "hook", "name": "A hook", "say": "Look at the empty hook", "sub": "There is a tag on it", "p": Vector3(-16.6, 1.7, 27.6), "reach": 2.0, "box": [-16.9, 1.5, 27.75, -16.3, 2.1, 28.1],
		"text": "*No.* —\n\nHe put it up himself, last week, and told me to leave the line open. When I asked for whom, he looked at the size of the hook."},
	{"kind": "look", "id": "bowl", "name": "A bowl for the poor", "say": "Look at the bowl", "sub": "It says so", "p": Vector3(-14.3, 1.2, -9.4), "reach": 1.8, "box": [-14.35, 0.85, -9.1, -13.95, 1.15, -8.75],
		"text": "*No. 29.* One bowl, *for the poor*. It does not say who they are.\n\nThere is a rule about it, and I like it better than most of ours. Whoever gives has something to give, and is kept to talk it over. Whoever takes is let out by the back."},
	{"kind": "read", "id": "book", "name": "The Left-hand Book", "say": "Read the book", "sub": "It is the wrong way up for you", "p": Vector3(18.95, 1.0, 32.95), "toward": Vector3(18.95, 0.8, 33.65), "reach": 2.0, "box": [18.4, 0.76, 33.3, 19.5, 0.92, 34.05], "hand": true,
		"title": "The Left-hand Book, third volume",
		"pages": ["*This book is kept with the left hand because the right one is watched.*\n\nIt has three parts. What was TAKEN is entered in crimson. What was PAID is entered in black. What was MADE is entered in pencil, because he changes his mind.\n\nWhoever finds that something is missing is asked to look again before he tells me.",
			"*The Pledges.* Somebody has not got the Sixth. He leaves a thing and gets a number, and goes home, and comes back with the money or does not. We do not sell them. I had thought that was a kindness until he explained it.\n\n*A man who has lost a thing buys another. A man whose thing is being kept for him comes by here for the rest of his life.*",
			"*From the household.* Three hundred and six bricks of tea. Forty kilos of butter a month, and he asks what we do with it, and it is lamps. One bell that nobody here has heard. One broom a year; I had put down two, and was corrected by the person who uses them.\n\n*He sweeps the yard himself, before it is light. I have entered him under tools.*",
			"*On leaving.* The door behind you is not locked. It has not been locked for eleven years; they told me on the first evening. It is a hundred and sixty-four steps to the gate, and nobody would lift a hand.\n\nI have a page and a half of this volume left."],
		"note": "You may read it. Everybody does. They look for their own name, and then for the price."},
	{"kind": "look", "id": "holes", "name": "Nine hundred holes", "say": "Look into the holes", "sub": "One to a person", "p": Vector3(21.3, 1.4, 32.6), "reach": 2.0, "box": [21.9, 0.34, 32.0, 22.4, 2.2, 33.3],
		"text": "Twenty by fifteen, and three walls of it. A purse, a letter, somebody's shoes. A bit without its horse. Where there is nothing they have come back.\n\nThe bottom row on the left is before my time. It has been dusted, too."},
	{"kind": "look", "id": "week", "name": "The week", "say": "Look at the board", "sub": "Seven days, and things on hooks", "p": Vector3(16.8, 1.6, 30.3), "toward": Vector3(16.8, 1.7, 29.6), "reach": 2.2, "box": [15.8, 1.0, 29.55, 17.8, 2.3, 29.7],
		"text": "A horse is ours, going out. A mule is somebody who buys. A white face is a guest who was never here.\n\n*Sanḍē* the great party, at ten at night. *Manḍē* mules. *Ṭyūsḍē* the great party home before light, and in the evening the one who prices it. *Vensḍē* the small party, on foot. *Tarsḍē* they are back; at two o'clock the course, before the whole house; at night, faces. *Firaiḍē* the market of other people's things. *Sa'arḍē* pilgrims, and those are ours as well.\n\n*Ṭyūsḍē is painted red because of the washing-up.*"},
	{"kind": "look", "id": "eyes", "name": "Twenty-two eyes", "say": "Look at the tray", "sub": "Two are missing", "p": Vector3(-19.85, 1.1, 33.2), "toward": Vector3(-19.88, 0.8, 33.95), "reach": 2.0, "box": [-20.1, 0.8, 33.8, -19.65, 0.9, 34.15],
		"text": "*No. 18.* Glass, blown at Erewhon for dolls. He turns them so that they look at the door. It is only that he likes to know, he says, whether somebody has come in."},
	{"kind": "look", "id": "faces", "name": "Everybody he has made", "say": "Look at the wall", "sub": "Forty of them", "p": Vector3(-18.6, 1.7, 35.6), "toward": Vector3(-18.6, 2.2, 36.6), "reach": 2.8, "box": [-22.2, 0.9, 36.3, -15.6, 3.8, 36.7],
		"text": "The first thing one is given here is black cloth and the last is a face. The white ones are for going to town in. The wooden ones are for boys who are still growing.\n\nThere is one peg empty, in the second row. *I asked him who it was. He said: that is the good one.*"},
	{"kind": "look", "id": "blackglass", "name": "A black glass", "say": "Look into the glass", "sub": "Obsidian, as large as a tray", "p": Vector3(-21.6, 1.6, 32.2), "toward": Vector3(-22.4, 1.62, 32.2), "reach": 2.0, "box": [-22.4, 0.98, 31.72, -22.2, 2.28, 32.68],
		"text": "*No. 17.* There is no other looking-glass on this floor. One sees that there is a person, and how he holds himself. He says that this is what other people see."},
]

const HINTS := {
	"Turn the wheels": {"sub": "Left hand, and walk", "name": "The wheels", "wide": 3.0},
	"Put something in the bowl": {"sub": "For the poor", "name": "The bowl", "box": [-14.35, 0.85, -9.1, -13.95, 1.15, -8.75]},
	"Take a coin out of the bowl": {"sub": "It is for the poor", "name": "The bowl", "box": [-14.35, 0.85, -9.1, -13.95, 1.15, -8.75]},
	"Push the small face": {"sub": "It is hung very low for a mask", "name": "The small face"},
}

const HOLDS := [
	{"is": "coffer", "id": "vizier", "p": Vector3(16.35, 0.0, 34.3), "yaw": 90.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "The Grand Vizier's chest", "sub": "Eleven days on two mules, upright", "says": "*No. 49.* It was brought up shut, by six people, with the greatest care.",
		"in": [{"name": "Inside", "sub": "A paper, folded once", "with": [["qud", 3], "pass"]}]},
	{"is": "case", "id": "desk", "p": Vector3(20.55, 0.0, 34.0), "yaw": 180.0, "w": 0.62, "d": 0.44, "h": 0.68, "n": 3, "name": "The Keeper's drawers", "sub": "They are not locked either", "says": "Everything in them is square to the edge.",
		"in": [{"name": "The upper drawer", "sub": "Ink, and what one looks through", "with": [["ink", 2], "glass"]}, {"name": "The middle drawer", "sub": "Strings of numbers", "with": ["cellkey", ["tally", 2]]}, {"name": "The bottom drawer", "sub": "It sticks. It has a reason to", "with": ["letter", "camel"]}]},
	{"is": "basket", "id": "horsehair", "p": Vector3(-21.7, 0.0, 34.9), "yaw": 70.0, "w": 0.5, "d": 0.36, "h": 0.30, "name": "A basket under the wall", "sub": "Hair, and what is stuck on with it", "says": "Yak, horse, and one that is neither.",
		"in": [{"name": "In the basket", "sub": "", "with": ["beard", ["needles", 1]]}]},
]

const LIES := [
	["face", -18.050, 0.820, 33.720, 200.0, "Not dry", 1],
	["bell", 15.660, 0.350, 32.068, 0.0, "In the lowest row", 1],
	["tea", 7.225, 1.318, -22.200, 12.0, "Off the top of the wall", 2],
	["candle", 22.835, 0.920, 9.520, 40.0, "Left under the Reader", 2],
	["incense", -22.835, 0.920, 18.590, 80.0, "Left under the Nurse", 5],
	["caltrop", -22.530, 0.920, 1.100, 0.0, "One bead is loose", 1],
	["quill", -18.420, 0.820, 33.620, 15.0, "What he sews them with", 1],
]


static func materials(m: Object) -> void:
	for h: String in Masks.HUE_OF.values():
		BnMats.sign(m, h, Vector2(0.62, 0.20), "wood")
	BnMats.sign(m, "lepht", Vector2(1.5, 0.26), "wood")
	for d: String in Rooms.DAYS:
		BnMats.sign(m, d, Vector2(0.22, 0.16), "wood")
	Beds.materials(m)
	for j in ASK.size():
		var tint: Vector3 = BnMats.SIGN_ON["paper"]["tint"]
		BnMats.page(m, "ask%d" % j, Vector2(ASK[j][0], ASK[j][1]), int(ASK[j][2]), 91.0 + 7.0 * j, {"tint": tint * (ASK[j][3] as Vector3), "edge": [0.009, 0.0, 0.0, 0.0, 0.0][j]})
	BnMats.page(m, "left", Vector2(0.51, 0.66), 22, 3.0)
	BnMats.page(m, "left2", Vector2(0.51, 0.66), 13, 6.0)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(minf(x0, x1), minf(z0, z1)), Vector2(maxf(x0, x1), minf(z0, z1)), Vector2(maxf(x0, x1), maxf(z0, z1)), Vector2(minf(x0, x1), maxf(z0, z1))])


## axes on the face of the outer wall of an aisle, looking into it
static func wall_at(aisle: String, t: float) -> Transform3D:
	match aisle:
		"e": return Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(B, 0, t))
		"w": return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-B, 0, t))
	return Transform3D(Basis.IDENTITY, Vector3(t, 0, -B))


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-12.9, -20.0, -12.9), Vector3(-7.0, 40.0, -7.0)), Kit.span(Vector3(13.9, -5.0, -15.1), Vector3(60.0, 40.0, 29.15)), Kit.span(Vector3(-60.0, -5.0, -15.1), Vector3(-13.9, 40.0, 29.15)),
		Kit.span(Vector3(13.9, -5.0, 29.15), Vector3(60.0, 40.0, 60.0)), Kit.span(Vector3(-60.0, -5.0, 29.15), Vector3(-13.9, 40.0, 60.0)), Kit.span(Vector3(0.0, -5.0, -60.0), Vector3(60.0, 40.0, -13.9)), Kit.span(Vector3(-60.0, -5.0, -60.0), Vector3(0.0, 40.0, -13.9)),
		Kit.span(Vector3(-13.9, -20.0, -13.9), Vector3(13.9, 40.0, 60.0))]      # (the pillar, the two long galleries, the pledges, the Maskmaker, the two halves of the short gallery, and what stands in the doors to the hall: no piece of a wall touches more than two of the boxes below)
	z.set_meta("glass", true)      # (one goes past the back of the idol, and his glass sees as far as here: whoever looks into it is lit by the lamps of this zone too)
	z.set_meta("start", [Vector3(18.9, 0.1, 25.5), 0.0])
	z.set_meta("airs", [{"box": AABB(Vector3(18.0, -1.0, -24.5), Vector3(13.0, 9.0, 11.0)), "sky": true, "pane": true}])      # (the course beyond its door is open to the sky)
	_shell(z, k)
	_overhead(z, k)
	_coves(z, k)
	_wheels(z, k)
	for q: Array in MASKS:
		_mask(z, k, wall_at(q[0], q[1]), q[2])
	_taken(z, k)
	_letters(z, k)
	_paid(z, k)
	_made(z, k)
	_widths(z, k)
	_alms(z, k)
	_pillar(z, k)
	_vault(z, k)
	_bench(z, k)
	_light(z)


# ------------------------------------------------------------------ floor and walls
static func _shell(z: Node3D, k: Kit) -> void:
	for q: Array in [[A, -B, B, Z1], [-B, -B, -A, Z1], [-A, -B, A, -A]]:
		k.sol_floor(rect(q[0], q[1], q[2], q[3]), 0.0, 0.6)
		k.flat("f.temple", rect(q[0], q[1], q[2], q[3]), 0.0)
	for q: Array in [[12.6, DOOR - 0.86, A, DOOR + 0.86], [-A, DOOR - 0.86, -12.6, DOOR + 0.86], [-3.56, -A, 3.56, -13.8], [-4.56, -23.943, 4.56, -B], [18.2, Z1, 19.6, Z1 + 0.86], [-19.6, Z1, -18.2, Z1 + 0.86], [B, -19.75, B + 2.6, -18.25]]:
		k.sol_floor(rect(q[0], q[1], q[2], q[3]), 0.0, 0.4)
		k.flat("f.temple", rect(q[0], q[1], q[2], q[3]), 0.0)
	for q: Array in [[B, 14.25, 2.45], [B, 3.25, 2.45], [-B - 0.77, 1.1, 1.7], [-B - 0.77, 12.1, 1.7]]:      # (and in the bays between the masks)
		k.sol_floor(rect(q[0], float(q[1]) - float(q[2]), float(q[0]) + 0.77, float(q[1]) + float(q[2])), 0.0, 0.4)
		k.flat("n.bas", rect(q[0], float(q[1]) - float(q[2]), float(q[0]) + 0.77, float(q[1]) + float(q[2])), 0.0)
	for q: Array in [[-B, -B - 0.35, B, -B], [B, -B, B + 0.35, Z1], [-B - 0.35, -B, -B, Z1]]:      # (and under the stepped feet of every niche)
		k.flat("n.bas", rect(q[0], q[1], q[2], q[3]), -0.003)
	# the path worn by nine hundred years of feet, or by eleven of ours: along the wheels
	for q: Array in [[A + 0.75, -14.4, A + 2.05, 27.6], [-A - 2.05, -14.4, -A - 0.75, 27.6]]:
		k.flat("n.bas", rect(q[0], q[1], q[2], q[3]), 0.004)
	k.flat("n.bas", rect(-A - 0.7, -A - 2.05, A + 0.7, -A - 0.75), 0.004)
	var mask := {"w": 3.0, "h": 5.3, "y": 0.0, "head": "step", "n": 5, "rise": 1.5, "fill": "n.ox", "fill_d": 1.8, "metres": true, "shut": true, "nosill": true}
	var bay := {"w": 4.9, "h": 5.0, "y": 0.0, "head": "step", "n": 6, "rise": 1.1, "fill": "n.nich", "fill_d": 0.75, "metres": true, "shut": true, "nosill": true}
	var o := {"orders": 2, "od": 0.13, "os": 0.17, "revkey": "n.lac", "sillkey": "n.bas"}
	# the outer walls
	var e: Array = [{"s": B - 19.0, "w": 1.4, "h": 2.3}]
	for q: Array in MASKS:
		if q[0] == "e":
			e.append(mask.merged({"s": float(q[1]) + B}))
	for t: float in [14.25, 3.25]:
		e.append(bay.merged({"s": t + B}))
	k.wall("n.wash", Vector2(B, -B), Vector2(B, Z1), 1.9, 0.0, H, e, o.merged({"at": Vector2(18.9, 0)}))
	var w: Array = []
	for q: Array in MASKS:
		if q[0] == "w":
			w.append(mask.merged({"s": float(q[1]) + B}))
	for t: float in [1.1, 12.1]:
		w.append(bay.merged({"s": t + B, "w": 3.4}, true))
	k.wall("n.wash", Vector2(-B, -B), Vector2(-B, Z1), 1.9, 0.0, H, w, o.merged({"at": Vector2(-18.9, 0)}))
	for s: float in [-1.0, 1.0]:
		k.wall("n.wash", Vector2(s * B, -B), Vector2(s * 5.4, -B), 1.9, 0.0, H, [mask.merged({"s": B - 10.6})], o.merged({"at": Vector2(s * 12.0, -18.9)}))
	k.wall("n.wash", Vector2(-5.4, -B), Vector2(5.4, -B), 1.55, 0.0, H, [{"s": 5.4, "w": 9.0, "h": 7.0}], {"at": Vector2(0, -18.9), "orders": 1, "od": 0.24, "os": 0.18, "revkey": "n.lac"})
	for s: float in [-1.0, 1.0]:      # (a gilt line round each side of the way in: seven metres of black lacquer and nothing to say where it ends)
		for q: Array in [[0.42, 6.62, -B - 0.42, -B - 0.40], [0.42, 6.62, -B - 1.36, -B - 1.34], [0.42, 0.44, -B - 1.36, -B - 0.40], [6.60, 6.62, -B - 1.36, -B - 0.40], [3.51, 3.53, -B - 1.36, -B - 0.40]]:
			k.bx("n.gilt", minf(s * 4.5, s * 4.494), q[0], q[2], maxf(s * 4.5, s * 4.494), q[1], q[3], 0.0, "e" if s > 0.0 else "w")
	# the inner ones
	k.wall("n.wash", Vector2(A, -A), Vector2(A, Z1), 1.5, 0.0, H, [{"s": DOOR + A, "w": 1.6, "h": 2.8, "deep": 1.5}], o.merged({"at": Vector2(18.9, 0), "orders": 1}, true))
	k.wall("n.wash", Vector2(-A, -A), Vector2(-A, Z1), 1.5, 0.0, H, [{"s": DOOR + A, "w": 1.6, "h": 2.8, "deep": 1.5}, {"s": A - 9.9, "w": 2.2, "h": 3.2, "deep": 0.5, "head": "step", "n": 3, "rise": 0.5}], o.merged({"at": Vector2(-18.9, 0), "orders": 1}, true))
	k.wall("n.wash", Vector2(-A, -A), Vector2(A, -A), 1.5, 0.0, H, [{"s": A, "w": 7.0, "h": 7.0, "deep": 1.5}], {"at": Vector2(0, -18.9), "orders": 1, "od": 0.16, "os": 0.18, "revkey": "n.lac"})
	for s: float in [-1.0, 1.0]:
		k.wall("n.wash", Vector2(s * A, Z1), Vector2(s * B, Z1), 0.8, 0.0, H, [{"s": 3.5, "w": 1.3, "h": 2.4, "deep": 0.8}], o.merged({"at": Vector2(s * 18.9, 20), "orders": 1}, true))
		k.push(k.at(Vector3(s * 18.9, 0, Z1), PI))
		O.frame(k, 1.3, 2.4, {"hue": "none", "out": 0.40, "thru": 0.15})
		k.pop()
		k.push(k.at(Vector3(s * A, 0, DOOR), s * PI * 0.5))
		O.frame(k, 1.6, 2.8, {"hue": "crimson", "out": 0.36, "thru": 0.15})
		k.pop()
	k.push(k.at(Vector3(B, 0, -19.0), -PI * 0.5))
	O.frame(k, 1.4, 2.3, {"hue": "none", "out": 0.36, "thru": 0.28})
	k.pop()
	for s: float in [-1.0, 1.0]:      # (on through the other's wall as far as the leaves of its last door, which hang 2.6 m in)
		k.quad("n.lac", Vector3(24.298, 0, -19.0 + s * 0.7), Vector3(25.003, 0, -19.0 + s * 0.7), Vector3(25.003, 2.3, -19.0 + s * 0.7), Vector3(24.298, 2.3, -19.0 + s * 0.7), Vector3(0, 0, -s))
	k.quad("n.lac", Vector3(24.298, 2.3, -19.7), Vector3(25.003, 2.3, -19.7), Vector3(25.003, 2.3, -18.3), Vector3(24.298, 2.3, -18.3), Vector3.DOWN)
	P.gates(z, "Winners", k.at(Vector3(24.95, 0, -19.0), PI * 0.5), 1.4, 2.3, {"hue": "none", "near": 2.2})
	_jars(z, k)
	# a foot of black stone to both sides
	var foot := PackedVector2Array([Vector2(0, 0), Vector2(0.10, 0), Vector2(0.10, 0.26), Vector2(0.04, 0.32), Vector2(0, 0.32)])
	for q: Array in [[Vector2(A, 24.5), Vector2(A, -A), Vector2(18.9, 0)], [Vector2(A, -A), Vector2(3.7, -A), Vector2(9, -18.9)], [Vector2(-3.7, -A), Vector2(-A, -A), Vector2(-9, -18.9)], [Vector2(-A, -A), Vector2(-A, -11.2), Vector2(-18.9, 0)], [Vector2(-A, -8.6), Vector2(-A, 24.5), Vector2(-18.9, 0)]]:
		k.sweep("n.bas", PackedVector2Array([q[0], q[1]]), foot, 0.0, {"at": q[2]})


# ------------------------------------------------------------------ those who belong here
## Over the wheels, a band of small niches five high, with a jar in each: the scan has them. Every ninth, counted as one walks, is open, and those are cut in earnest.
## The band stands out from the wall by as much as they are deep
const JAR_X := [0.300, 0.919, 1.530, 2.140]              # where the scan's niches have their middles (metres, in its 2.4)
const JAR_TOP := [5.000, 4.390, 3.769, 3.158, 2.600]     # and their heads, as the scan is laid here: moved up by JAR_UP, so that five of them fit
const JAR_UP := 0.242
const BAND := 0.225
const LAMPS_KEPT := [[0, 11.03], [0, 28.44], [1, 5.16], [2, 3.60], [3, 4.62], [3, 26.22]]      # [which wall, how far along it]: the year is not over
const CUP := [3, 19.63]                                   # and one who came home
static func _jars(z: Node3D, k: Kit) -> void:
	var uo := Vector2(0, JAR_UP)
	var i := 0
	var full := 0
	var w := -1
	for q: Array in [[Vector3(A, 0, 23.9), Vector3(A, 0, -A - BAND), Vector3.RIGHT], [Vector3(A + BAND, 0, -A), Vector3(3.9, 0, -A), Vector3.FORWARD], [Vector3(-3.9, 0, -A), Vector3(-A, 0, -A), Vector3.FORWARD],
			[Vector3(-A, 0, -8.5), Vector3(-A, 0, 23.9), Vector3.LEFT]]:
		w += 1
		var a: Vector3 = q[0]
		var n: Vector3 = q[2]
		var ua := Vector3.UP.cross(n)      # (along the wall as one walks: the wheels on one's left)
		var L := a.distance_to(q[1])
		var u0 := a.dot(ua)
		var cols: Array = []
		for m in range(-12, 12):
			for c: float in JAR_X:
				var x := 2.4 * m + c - u0
				if x > 0.20 and x < L - 0.20:
					cols.append(x)
		cols.sort()
		var open: Array = [[], [], [], [], []]
		for x: float in cols:
			for r in 5:
				if i % 9 == 8:
					(open[r] as Array).append(x)
				else:
					full += 1
				i += 1
		k.push(Transform3D(Basis(ua, Vector3.UP, n), a))
		var plain := func(x0: float, y0: float, x1: float, y1: float) -> void:
			k.quad("n.nich", Vector3(x0, y0, BAND), Vector3(x1, y0, BAND), Vector3(x1, y1, BAND), Vector3(x0, y1, BAND), Vector3.BACK, uo)
		var over := 5.050
		for r in 5:
			var top: float = JAR_TOP[r]
			var y0 := top - 0.490
			var y1 := top + 0.012
			plain.call(0.0, y1, L, over)
			var x0 := 0.0
			for x: float in open[r]:
				plain.call(x0, y0, x - 0.215, y1)
				x0 = x + 0.215
				_open_one(k, plain, x, top)
				var at := Vector3(x, top - 0.478, 0.115)
				for l: Array in LAMPS_KEPT:
					if int(l[0]) == w and absf(float(l[1]) - x) < 0.25:
						O.light_butter(k, at, 0.0, 1.5)
						z.call("omni", k.xf * (at + Vector3(0, 0.21, 0.0)), Color(1.0, 0.68, 0.36), 0.62, 1.5, {"att": 0.9, "fog": 0.0, "spec": 0.1, "nogi": true, "far": 40.0})
				if int(CUP[0]) == w and absf(float(CUP[1]) - x) < 0.25:
					k.put(P.bowl(k, "n.lacr", 0.052), k.at(at + Vector3(0.03, 0, -0.01), 0.4))
			plain.call(x0, y0, L, y1)
			over = y0
		plain.call(0.0, 2.0, L, over)
		k.bx("n.lac", 0.0, 1.900, 0.0, L, 2.0, BAND + 0.018, 0.0, "ewn")
		k.bx("n.giltb", 0.0, 1.985, BAND, L, 2.030, BAND + 0.034, 0.0, "ewn")
		k.bx("n.lac", 0.0, 5.046, 0.0, L, 5.072, BAND + 0.018, 0.0, "ewn")
		for e: Array in [[0.0, -1.0], [L, 1.0]]:      # (what one sees where it ends; at the corner the two of them close one another)
			if (w == 0 and float(e[1]) > 0.0) or (w == 1 and float(e[1]) < 0.0):
				continue
			var x: float = e[0]
			var s: float = e[1]
			k.bx("n.lac", minf(x, x + s * 0.030), 1.900, 0.0, maxf(x, x + s * 0.030), 5.072, BAND + 0.040, 0.006, "n")
			k.bx("n.giltb", minf(x + s * 0.008, x + s * 0.022), 2.05, BAND + 0.0402, maxf(x + s * 0.008, x + s * 0.022), 5.0, BAND + 0.0445, 0.0, "n")
		k.pop()
	assert(full == JARS, "the Keeper has counted %d jars, and there are %d" % [JARS, full])


## an open niche where the scan has a full one: what is left of the stone round it, and a hollow as deep as the band
static func _open_one(k: Kit, plain: Callable, x: float, top: float) -> void:
	const HW := 0.186
	const BACK := 0.012
	var sill := top - 0.478
	var rim := PackedVector2Array([Vector2(x - HW, sill)])
	for j in 11:
		var a := PI - PI * j / 10.0
		rim.append(Vector2(x + cos(a) * HW, top - 0.171 + sin(a) * 0.171))
	rim.append(Vector2(x + HW, sill))
	var y1 := top + 0.012
	plain.call(x - 0.215, sill - 0.012, x + 0.215, sill)
	plain.call(x - 0.215, sill, x - HW, y1)
	plain.call(x + HW, sill, x + 0.215, y1)
	var back := PackedVector3Array()
	for j in rim.size():
		back.append(Vector3(rim[j].x, rim[j].y, BACK))
		if j + 1 == rim.size():
			break
		var a := rim[j]
		var b := rim[j + 1]
		var d := (b - a).normalized()
		k.quad("n.cut", Vector3(a.x, a.y, BAND), Vector3(b.x, b.y, BAND), Vector3(b.x, b.y, BACK), Vector3(a.x, a.y, BACK), Vector3(d.y, -d.x, 0))
		if j > 0 and j < 11:
			k.quad("n.nich", Vector3(a.x, a.y, BAND), Vector3(b.x, b.y, BAND), Vector3(b.x, y1, BAND), Vector3(a.x, y1, BAND), Vector3.BACK, Vector2(0, JAR_UP))
	k.face("n.cut", back, Vector3.BACK)
	k.quad("n.cut", Vector3(x - HW, sill, BACK), Vector3(x + HW, sill, BACK), Vector3(x + HW, sill, BAND), Vector3(x - HW, sill, BAND), Vector3.UP)


# ------------------------------------------------------------------ the eight colours
## over the niches of the inner wall, across from every face, a trough with its own colour in it: one goes round through all eight in their order, and there is
## a piece of dark between each and the next. It is all the light the ceiling has
static func _coves(z: Node3D, k: Kit) -> void:
	for q: Array in MASKS:
		var hue: String = Masks.HUE_OF[q[2]]
		var t := float(q[1])
		var L := 2.8 if q[0] == "n" else 4.3      # (the two on the north wall stop behind the Mouth's jambs: longer, the Host's green shone through the right eye like an exit sign)
		var xf := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(A, 0, clampf(t, -A + L + 0.6, 22.6 - L + 1.2)))
		if q[0] == "w":
			xf = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-A, 0, clampf(t, -A + L + 0.6, 22.6 - L + 1.2)))
		elif q[0] == "n":
			xf = Transform3D(Basis(Vector3.UP, PI), Vector3(t, 0, -A))
		k.push(xf)
		k.bx("n.lac", -L, 5.075, 0.0, L, 5.105, 0.225, 0.0, "n")
		k.bx("n.lac", -L, 5.075, 0.190, L, 5.270, 0.225, 0.006)
		k.bx("n.giltb", -L, 5.235, 0.2252, L, 5.255, 0.2300, 0.0, "n")
		for s: float in [-1.0, 1.0]:
			k.bx("n.lac", s * L - 0.05, 5.03, 0.0, s * L + 0.05, 5.86, 0.250, 0.008, "n")
			k.ball("n.gilt", Vector3(s * L, 5.16, 0.262), 0.030, 10)
		k.panel("k." + hue, Vector3(-L + 0.05, 5.11, 0.014), Vector3(L - 0.05, 5.11, 0.014), Vector3(L - 0.05, 5.87, 0.014), Vector3(-L + 0.05, 5.87, 0.014), Vector3.BACK)
		k.pop()
		for s: float in [-1.0, 1.0]:
			z.call("omni", xf * Vector3(s * L * 0.52, 5.44, 0.34), BnMats.lamp(hue), 1.9, 7.2, {"att": 0.95, "fog": 0.18, "spec": 0.12, "far": 44.0})


# ------------------------------------------------------------------ over one's head
static func _overhead(z: Node3D, k: Kit) -> void:
	for q: Array in [[A, -B, B, Z1], [-B, -B, -A, Z1], [-A, -B, A, -A]]:
		k.flat("n.coff", rect(q[0], q[1], q[2], q[3]), H, false)
	for t: float in [25.6, 22.5, 17.0, 11.5, 6.0, 0.5, -5.0, -10.5]:
		O.beam(k, Vector2(A, t), Vector2(B, t), H + 0.01, 0.62, 0.46, {"bay": 3.5})
	for t: float in [-12.65, -7.15, -1.65, 3.85, 9.35, 14.85, 20.35, 25.85]:
		O.beam(k, Vector2(-B, t), Vector2(-A, t), H + 0.01, 0.62, 0.46, {"bay": 3.5})
	for t: float in [A - 0.3, 5.6, -5.6, -A + 0.3]:
		O.beam(k, Vector2(t, -B), Vector2(t, -A), H + 0.01, 0.62, 0.46, {"bay": 3.5})
	for s: float in [-1.0, 1.0]:
		O.beam(k, Vector2(minf(s * A, s * B), -A), Vector2(maxf(s * A, s * B), -A), H + 0.012, 0.62, 0.46, {"bay": 3.5})
	for q: Array in [[PackedVector2Array([Vector2(B, Z1), Vector2(B, -B), Vector2(5.0, -B)]), Vector2(18.9, -18.9)], [PackedVector2Array([Vector2(-5.0, -B), Vector2(-B, -B), Vector2(-B, Z1)]), Vector2(-18.9, -18.9)],
			[PackedVector2Array([Vector2(A, Z1), Vector2(A, -A), Vector2(3.8, -A)]), Vector2(30, -30)], [PackedVector2Array([Vector2(-3.8, -A), Vector2(-A, -A), Vector2(-A, Z1)]), Vector2(-30, -30)]]:
		O.eave(k, q[0], H - 1.5, 0.78, {"at": q[1], "deep": 0.36, "boss": 0.0})
	# teeth over the way to the water
	for j in 15:
		var x := lerpf(-4.2, 4.2, j / 14.0)
		var l := 0.62 + 0.28 * absf(sin(j * 1.9))
		k.push(k.at(Vector3(x, 7.02, -B - 0.55)))
		k.lathe("n.iron", PackedVector2Array([Vector2(0.0, -l), Vector2(0.055, -l * 0.45), Vector2(0.075, -0.10), Vector2(0.11, -0.05), Vector2(0.11, 0.0)]), 9)
		k.pop()
	z.get("cast_only").append([Transform3D(Basis.IDENTITY, Vector3(0, H + 0.6, 3)), Vector3(50.0, 0.3, 52.0)])
	k.push(k.at(Vector3(A + 0.03, 0, 21.0), PI * 0.5))      # how one goes round here, for whoever can read it
	k.panel("sign.lepht.wood.150.26", Vector3(-0.75, 1.42, 0.03), Vector3(0.75, 1.42, 0.03), Vector3(0.75, 1.68, 0.03), Vector3(-0.75, 1.68, 0.03), Vector3.BACK)
	k.bx("n.lac", -0.76, 1.41, -0.02, 0.76, 1.69, 0.028, 0.0, "n")
	k.pop()


# ------------------------------------------------------------------ the wheels
static func _wheels(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var kit: Kit = null
	for q: Array in [["E", Vector3(A + 0.24, 0, 20.0), Vector3(A + 0.24, 0, -14.9), Vector3.FORWARD, PI * 0.5], ["N1", Vector3(14.9, 0, -A - 0.24), Vector3(4.3, 0, -A - 0.24), Vector3.LEFT, PI], ["N2", Vector3(-4.3, 0, -A - 0.24), Vector3(-14.9, 0, -A - 0.24), Vector3.LEFT, PI], ["W", Vector3(-A - 0.24, 0, -8.2), Vector3(-A - 0.24, 0, 23.8), Vector3.BACK, -PI * 0.5]]:
		var a: Vector3 = q[1]
		var b: Vector3 = q[2]
		var L := a.distance_to(b)
		var n := int(L / 0.44)
		var at: Array = []
		for j in n:
			at.append(Transform3D(Basis.IDENTITY, a.lerp(b, (j + 0.5) / n) + Vector3(0, 0.66, 0)))
		kit = R.mani(0.150, 0.56)
		var st: Dictionary = P.spinners(z, "Wheels" + str(q[0]), kit, at, {"way": q[3], "near": 1.15})
		# what they stand in
		k.push(k.at((a + b) * 0.5, q[4]))
		var hl := L * 0.5
		k.bx("n.lac", -hl, 0.56, -0.25, hl, 0.645, 0.20, 0.010, "n")
		k.bx("n.giltb", -hl, 0.585, 0.20, hl, 0.612, 0.206, 0.0, "n")
		k.bx("n.lac", -hl, 1.235, -0.25, hl, 1.31, 0.22, 0.010, "n")
		k.bx("n.giltb", -hl, 1.26, 0.22, hl, 1.285, 0.226, 0.0, "n")
		k.bx("n.lac", -hl, 0.32, -0.20, hl, 0.56, -0.14, 0.0, "nbt")
		var m := int(L / 2.75) + 1
		for j in m + 1:
			var x := lerpf(-hl, hl, float(j) / m)
			k.bx("n.lac", x - 0.045, 0.0, -0.10, x + 0.045, 0.56, 0.16, 0.008, "b")
			k.lathe_at("n.lac", Vector2(x, 0.185), PackedVector2Array([Vector2(0.022, 0.645), Vector2(0.030, 0.70), Vector2(0.018, 0.78), Vector2(0.018, 1.10), Vector2(0.030, 1.18), Vector2(0.022, 1.235)]), 10)
		k.sol_box(-hl, 0.0, -0.24, hl, 1.31, 0.20)
		k.pop()
		# an oil lamp on an iron arm over them, every five metres and a half, between two rows of jars: it lies along the band and finds the edge of every small niche
		var nl := maxi(1, int(roundf(L / 5.5)))
		var out := Basis(Vector3.UP, q[4]) * Vector3.BACK
		var ua := Vector3.UP.cross(out)
		for j in nl:
			var p := a.lerp(b, (j + 0.5) / nl)
			var u := p.dot(ua)
			var to := 9.0
			for r in range(int(floorf(u / 2.4)) - 1, int(floorf(u / 2.4)) + 2):
				for c in 4:
					var d := 2.4 * r + 0.5 * (float(JAR_X[c]) + (float(JAR_X[c + 1]) if c < 3 else 2.4 + float(JAR_X[0]))) - u
					if absf(d) < absf(to):
						to = d
			p += ua * to + out * (BAND - 0.24) + Vector3(0, 2.68, 0)
			k.push(k.at(p, q[4]))
			R.arm_lamp(k, Vector3.ZERO, 0.46)
			k.pop()
			z.call("omni", p + out * 0.46 + Vector3(0, -0.14, 0), WARM, 2.1, 5.8, {"fog": 0.18, "spec": 0.10, "att": 1.05, "far": 34.0})
		for u: float in ([0.12, 0.5, 0.88] if L > 20.0 else [0.5]):
			var p := a.lerp(b, u) + Vector3(0, 1.0, 0)
			var from := int(u * n)
			z.call("use", p + Basis(Vector3.UP, q[4]) * Vector3(0, 0, 0.22), "Turn the wheels", func(_c: Dictionary) -> bool:
				(st["run"] as Callable).call(from)
				host.call("sound", "wheel", z.transform * p, 1.0)
				if not bool(host.call("has", "wheels.turned")):
					host.call("set_flag", "wheels.turned")
					host.call("toast", "They run ahead", "One after another, all the way to the corner, and round it. They will not go the other way: there is a pawl in each of them. *He tried it with his right hand, a very pious man,* says a tag. *It took the nail off.*", 9.0)
				return true, {"reach": 1.8, "wide": 2.2})


# ------------------------------------------------------------------ a face
static func _mask(z: Node3D, k: Kit, xf: Transform3D, name: String) -> void:
	var m: RefCounted = z.get("mats")
	var hue: String = Masks.HUE_OF[name]
	k.push(xf)
	# a step of black stone, a table on it with its Order's silk down the front
	k.sb("n.bas", -1.44, 0.0, -1.78, 1.44, 0.17, 0.16, 0.014, "n")
	k.bx("n.giltb", -1.45, 0.120, -0.1, 1.45, 0.138, 0.168, 0.0, "n")
	k.panel("sign.%s.wood.62.20" % hue, Vector3(-0.31, 0.012, 0.166), Vector3(0.31, 0.012, 0.166), Vector3(0.31, 0.112, 0.166), Vector3(-0.31, 0.112, 0.166), Vector3.BACK)
	k.sb("n.lac", -1.05, 0.17, -1.12, 1.05, 0.86, -0.46, 0.010)
	k.bx("n.lac", -1.16, 0.86, -1.18, 1.16, 0.92, -0.36, 0.012)
	k.bx("n.giltb", -1.166, 0.878, -1.17, 1.166, 0.898, -0.354, 0.0, "n")
	var rows: Array = []
	for r in 9:
		var t := r / 8.0
		var row := PackedVector3Array()
		for c in 41:
			var u := c / 40.0 * 2.0 - 1.0
			var y := 0.925 - 0.06 * minf(1.0, t * 8.0) - 0.60 * t * (1.0 - 0.10 * absf(sin(u * 9.5)))
			row.append(Vector3(u * 0.86, y, -0.352 + 0.014 * sin(u * 31.0) * t + 0.010 + (0.0 if r > 0 else -0.20)))
		rows.append(row)
	k.sheet("c." + hue, rows, false, 1.0, true)
	k.tube("n.gilt", rows[8] as PackedVector3Array, 0.007, 4)
	for j in 9:
		if j != 3 or name != "creditor":
			O.light_butter(k, Vector3(-0.88 + 0.22 * j, 0.92, -0.52 - 0.05 * cos(j * 1.6)), 0.0, 1.15)
	for s: float in [-1.0, 1.0]:
		k.put(P.torma(k, int(s * 2.0) + 3), k.at(Vector3(s * 0.92, 0.92, -0.92)))
		k.put(P.bowl(k, "n.brz", 0.075), k.at(Vector3(s * 0.60, 0.92, -0.84)))
	# it hangs on an iron: one can see the wall behind it, and what it throws there
	k.tube("n.iron", Kit.bend(PackedVector3Array([Vector3(0, 0.92, -1.10), Vector3(0, 2.35, -1.12), Vector3(0, 2.62, -0.86)]), 0.22, 6), 0.026, 8)
	k.lathe_at("n.iron", Vector2(0, -1.10), PackedVector2Array([Vector2(0.10, 0.92), Vector2(0.10, 0.94), Vector2(0.034, 0.98), Vector2(0.030, 1.06)]), 14)
	k.put(k.stands(Masks.mask(k, m, name, 0.62)), Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, 2.52, -0.72)))
	k.pop()
	z.call("omni", xf * Vector3(0, 1.30, -0.10), WARM, 4.6, 8.0, {"shadow": true, "cube": true, "att": 1.05, "fog": 0.45, "spec": 0.025, "bias": 0.03, "blur": 1.4, "name": "L_" + name, "casts": Kit.STANDS, "far": 40.0})


# ------------------------------------------------------------------ taken
static func _taken(z: Node3D, k: Kit) -> void:
	k.push(wall_at("e", 25.25))      # opposite the door: himself
	k.push(k.at(Vector3(0, 3.15, 0.01)))
	R.portrait(k, "h.poet", 1.9, 2.85)
	k.pop()
	k.put(P.tag(k), k.at(Vector3(0.95, 1.34, 0.05)))
	var l0 := R.arm_lamp(k, Vector3(-1.68, 3.65, 0.02), 0.65)      # (somebody wishes him to be looked at)
	k.pop()
	_glim(z, wall_at("e", 25.25) * l0, 1.0)
	k.push(k.at(Vector3(-A, 0.0, -12.45), -PI * 0.5))      # ... and at the corner by the alms bowl, on the inner wall, one more, for the bowl's sake
	var l1 := R.arm_lamp(k, Vector3(0.0, 2.75, 0.02), 0.6)
	k.pop()
	_glim(z, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-A, 0.0, -12.45)) * l1, 0.8)
	k.push(wall_at("e", 14.25))      # his chair
	k.push(k.at(Vector3(0, 0, 0.42), PI * 0.5))
	R.litter(k)
	k.pop()
	k.push(k.at(Vector3(-1.75, 0, 0.62), 0.2))
	R.plinth(k, 0.52, 0.52, 0.62)
	k.push(k.at(Vector3(0, 0.62, 0)))
	R.pole_end(k)
	k.pop()
	k.pop()
	var l := R.arm_lamp(k, Vector3(1.55, 3.0, 0.02), 0.7)
	k.pop()
	_glim(z, wall_at("e", 14.25) * l, 1.0)
	k.push(wall_at("e", 3.25))      # the bell
	k.push(k.at(Vector3(0, 0, 0.42)))
	R.bell(k)
	k.pop()
	l = R.arm_lamp(k, Vector3(-1.5, 2.7, 0.02), 0.8)
	k.pop()
	_glim(z, wall_at("e", 3.25) * l, 0.9)
	k.push(wall_at("e", -6.7))      # the die in its cage, and his slippers
	k.push(k.at(Vector3(0, 0, 0.36)))
	R.plinth(k, 0.86, 0.60, 0.98)
	k.push(k.at(Vector3(0, 0.98, 0)))
	R.die(k)
	k.pop()
	R.cage(k, 0.82, 0.56, 0.98, 1.56)
	k.pop()
	l = R.arm_lamp(k, Vector3(0.0, 2.6, 0.02), 0.62)
	k.push(k.at(Vector3(-2.1, 0, 0.42), 0.1))
	R.plinth(k, 0.72, 0.66, 0.74)
	k.push(k.at(Vector3(0, 0.74, 0)))
	R.slippers(k)
	k.pop()
	k.pop()
	k.pop()
	_glim(z, wall_at("e", -6.7) * l, 0.95)
	k.push(wall_at("e", -13.25))      # the Dome, what there is of it
	k.push(k.at(Vector3(0, 5.35, 0.02)))
	R.burnt(k, "h.dome", 4.3, 2.95)
	k.pop()
	l = R.arm_lamp(k, Vector3(-1.9, 2.0, 0.02), 1.0)
	k.pop()
	_glim(z, wall_at("e", -13.25) * l, 1.1)
	# she stands at the end of it all
	k.push(k.at(Vector3(18.9, 0, -20.95)))
	R.plinth(k, 1.30, 1.20, 0.52, "n.bas")
	k.put(k.stands(S.damsel(k)), S.at(Vector3(0, 0.52, 0), 0.0, 1.32))
	for j in 7:
		if j != 4:
			O.light_butter(k, Vector3(-0.54 + 0.18 * j, 0.0, 0.86 + 0.05 * sin(j * 2.0)))
	k.pop()


## THE LETTERS. Everybody from whom something has been taken writes, and what he writes is nailed up by the door, across from the thing: paper on paper, the
## newest on top, from the knee to the eye. It is the first pale thing in the aisle, and the lamp on the floor has it to land on
static func _letters(z: Node3D, k: Kit) -> void:
	k.push(k.at(Vector3(A, 0, 23.1), PI * 0.5))
	_sheets(k)
	O.light_butter(k, Vector3(-0.05, 0.0, 0.36), 0.7, 1.5)
	k.pop()
	z.call("omni", Vector3(A + 0.62, 0.36, 23.15), WARM, 1.55, 4.0, {"fog": 0.12, "spec": 0.0, "att": 0.9, "far": 30.0})


## five rows of eight: whoever came with one put it beside the last
static func _sheets(k: Kit) -> void:
	for j in 39:
		var c := j % 8
		var r := j / 8
		var kind := [0, 1, 3, 2, 0, 1, 2, 3, 1, 0, 2, 1, 3, 0, 1, 2, 0, 3, 1, 0, 2, 1, 0][j % 23] as int
		var x := -0.895 + 0.245 * c + 0.085 * (P.h1(j, 912) - 0.5)
		var y := 1.885 - 0.285 * r - 0.095 * P.h1(j, 913)
		_nailed(k, "leaf.ask%d" % kind, Vector3(x, y, 0.004 + 0.003 * ((c + r * 2) % 4)), float(ASK[kind][0]), float(ASK[kind][1]), 0.20 * (P.h1(j, 914) - 0.5), j % 3 != 1)
	_nailed(k, "leaf.ask4", Vector3(0.80, 0.655, 0.008), ASK[4][0], ASK[4][1], -0.03, false)
	# what somebody has stuck behind its nail: one straw
	k.tube("n.straw", PackedVector3Array([Vector3(0.69, 0.668, 0.011), Vector3(0.93, 0.634, 0.015)]), 0.0022, 4)


## one sheet on the wall by a nail at the middle of its head, its foot standing off a little; sealed or not
static func _nailed(k: Kit, key: String, p: Vector3, w: float, h: float, turn: float, sealed: bool) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, turn), p))
	k.panel(key, Vector3(-w * 0.5, 0.015 - h, 0.013), Vector3(w * 0.5, 0.015 - h, 0.013), Vector3(w * 0.5, 0.015, 0.0), Vector3(-w * 0.5, 0.015, 0.0), Vector3.BACK)
	k.lathe_z("n.iron", Vector3(0, 0, 0.0005), 0.0065, 0.007, 6)
	if sealed:
		k.lathe_z("l.crimson", Vector3(w * 0.22, 0.045 - h, 0.0125), 0.0145, 0.004, 11)
	k.pop()


## a small lamp's light
static func _glim(z: Node3D, p: Vector3, e: float) -> void:
	z.call("omni", p, WARM, e * 2.0, 6.4, {"fog": 0.30, "spec": 0.25, "att": 1.2, "far": 34.0})


# ------------------------------------------------------------------ paid
static func _paid(z: Node3D, k: Kit) -> void:
	k.push(wall_at("n", 14.0))
	k.push(k.at(Vector3(0, 2.75, 0.30)))
	R.camel_bells(k)
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", s * 0.70 - 0.012, -0.012, -0.34, s * 0.70 + 0.012, 0.012, 0.02)
	k.pop()
	for j in 3:
		k.push(k.at(Vector3(-0.55 + 0.55 * j, 0, 0.30), 0.0))
		k.pop()
	var l := R.arm_lamp(k, Vector3(1.15, 2.75, 0.02), 0.65)
	k.pop()
	_glim(z, wall_at("n", 14.0) * l, 0.8)
	k.push(wall_at("n", 6.9))
	k.push(k.at(Vector3(0, 0, 0.26)))
	R.tea_wall(k, 1.75, 1.82)
	k.pop()
	l = R.arm_lamp(k, Vector3(1.2, 2.6, 0.02), 0.8)
	k.pop()
	_glim(z, wall_at("n", 6.9) * l, 0.8)
	k.push(wall_at("n", -6.4))
	k.push(k.at(Vector3(0, 1.98, 0.02)))
	R.keys(k)
	k.pop()
	for j in 2:      # saddles on a rail under them
		k.put(R.saddle(k, j), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.52 + 1.04 * j, 0.78, 0.34)))
	k.tube("n.beam", PackedVector3Array([Vector3(-1.1, 0.82, 0.34), Vector3(1.1, 0.82, 0.34)]), 0.045, 8, true)
	for s: float in [-1.0, 1.0]:
		k.bx("n.beam", s * 0.98 - 0.04, 0.0, 0.28, s * 0.98 + 0.04, 0.82, 0.40, 0.008, "b")
	k.sol_box(-1.1, 0.0, 0.05, 1.1, 1.1, 0.66)
	l = R.arm_lamp(k, Vector3(0.95, 2.6, 0.02), 0.8)
	k.pop()
	_glim(z, wall_at("n", -6.4) * l, 0.8)
	k.push(wall_at("n", -14.0))
	k.push(k.at(Vector3(0, 0, 0.5)))
	R.plinth(k, 0.46, 0.46, 0.98)
	k.push(k.at(Vector3(0, 0.98, 0), -0.7))
	R.toy_camel(k)
	k.pop()
	for j in 34:      # (somebody has given it straw)
		var a := TAU * P.h1(j, 901)
		var r := 0.185 * sqrt(P.h1(j, 902))
		var d := TAU * P.h1(j, 903)
		var l2 := 0.030 + 0.035 * P.h1(j, 904)
		var c := Vector3(cos(a) * r, 0.982 + 0.0035 * (j % 4), sin(a) * r)
		k.tube("n.straw", PackedVector3Array([c - Vector3(cos(d), 0, sin(d)) * l2, c + Vector3(cos(d), 0.05 * (P.h1(j, 905) - 0.3), sin(d)) * l2]), 0.0019, 4)
	k.pop()
	l = R.arm_lamp(k, Vector3(0.0, 2.05, 0.02), 0.62)
	k.pop()
	_glim(z, wall_at("n", -14.0) * l, 0.75)


# ------------------------------------------------------------------ made
static func _made(z: Node3D, k: Kit) -> void:
	k.push(wall_at("w", -18.9))      # the robe: it is what one sees from the other end of the north aisle
	k.push(k.at(Vector3(0, 4.35, 0.10)))
	R.robe8(k)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", s * 1.6 - 0.014, 4.33, 0.0, s * 1.6 + 0.014, 4.36, 0.10)
	k.sb("n.bas", -1.7, 0.0, 0.0, 1.7, 0.24, 0.9, 0.014, "n")
	for j in 11:
		if j != 7:
			O.light_butter(k, Vector3(-1.5 + 0.3 * j, 0.24, 0.66), 0.0, 1.2)
	k.pop()
	k.push(wall_at("w", 1.1))      # the spade, the beads, the smoke
	k.put(R.spade_mask(k), k.at(Vector3(0, 1.72, -0.66)))
	k.push(k.at(Vector3(0, 0, -0.30)))
	R.plinth(k, 1.9, 0.60, 0.92)
	k.push(k.at(Vector3(-0.45, 0.92, 0)))
	R.caltrop_beads(k)
	k.pop()
	k.push(k.at(Vector3(0.45, 0.92, 0)))
	R.smoke_pots(k, 4, 0.23)
	k.pop()
	k.pop()
	var l := R.arm_lamp(k, Vector3(1.25, 2.7, -0.6), 0.75)
	k.pop()
	_glim(z, wall_at("w", 1.1) * l, 0.85)
	k.push(wall_at("w", 12.1))      # the left halves
	k.push(k.at(Vector3(0, 0.72, -0.74)))
	R.tallies(k, 2.3, 1.95)
	k.pop()
	k.sb("n.lac", -1.2, 0.0, -0.74, 1.2, 0.70, -0.42, 0.010)
	l = R.arm_lamp(k, Vector3(0.0, 3.1, -0.70), 0.70)
	k.pop()
	_glim(z, wall_at("w", 12.1) * l, 0.95)
	k.push(wall_at("w", 23.1))
	k.push(k.at(Vector3(0, 0, 0.40)))
	R.small_wheel(k)
	k.sol_box(-0.7, 0.0, -0.25, 0.7, 1.9, 0.25)
	k.pop()
	l = R.arm_lamp(k, Vector3(0.95, 2.4, 0.02), 0.72)
	k.pop()
	_glim(z, wall_at("w", 23.1) * l, 0.8)
	# an iron hook with nothing on it, and a tag
	k.push(k.at(Vector3(-16.6, 1.78, Z1 - 0.01), PI))
	k.tube("n.iron", Kit.bend(PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 0.05, 0.16), Vector3(0, -0.06, 0.20), Vector3(0, -0.02, 0.27)]), 0.05, 5), 0.013, 7)
	k.lathe_z("n.iron", Vector3(0, 0.05, 0.0), 0.05, 0.02, 12)
	k.put(P.tag(k), k.at(Vector3(0.02, -0.10, 0.20)))
	k.pop()


## NINE WIDTHS OFF ONE BOLT, on a pole along the wall: the first has not been in a vat, and the ninth in all of them. One walks past them in that order
static func _widths(z: Node3D, k: Kit) -> void:
	var xf := wall_at("w", -10.4)
	k.push(xf)
	k.tube("n.iron", PackedVector3Array([Vector3(-2.86, 4.25, 0.17), Vector3(2.86, 4.25, 0.17)]), 0.017, 8, true)
	for j in 4:
		var x := -2.80 + 5.6 * j / 3.0
		k.tube("n.iron", PackedVector3Array([Vector3(x, 4.25, 0.0), Vector3(x, 4.25, 0.17)]), 0.012, 6)
		k.lathe_z("n.iron", Vector3(x, 4.25, 0.0), 0.05, 0.014, 12)
	for j in 9:
		var x := 2.40 - 0.60 * j
		k.put(P.width(k, "kw_%d" % j, "dip.%d" % j, 0.50, 3.10, 2.0, 0.85), k.at(Vector3(x, 4.236, 0.17)))
		k.tube("dip.%d" % j, PackedVector3Array([Vector3(x - 0.25, 4.25, 0.17), Vector3(x + 0.25, 4.25, 0.17)]), 0.0215, 8)
	k.put(P.tag(k), k.at(Vector3(2.76, 4.10, 0.10)))
	k.sol_box(-2.75, 1.0, 0.0, 2.75, 4.3, 0.24)
	for x: float in [1.55, -1.35]:
		O.light_butter(k, Vector3(x, 0.0, 0.66), x, 1.5)
		z.call("omni", xf * Vector3(x, 0.36, 0.86), WARM, 0.9, 4.4, {"fog": 0.12, "spec": 0.0, "att": 0.85, "far": 32.0})
	for x: float in [1.45, -1.45]:      # (and one from above to each half of them: from the floor alone, everything after the second dye was the same black)
		z.call("omni", xf * (R.arm_lamp(k, Vector3(x, 4.62, 0.02), 0.95) + Vector3(0, 0.02, 0.06)), WARM, 3.2, 6.5, {"fog": 0.12, "spec": 0.0, "att": 1.0, "far": 34.0})
	k.pop()


# ------------------------------------------------------------------ T3, the bowl for the poor
static func _alms(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	var x0 := -14.90
	var x1 := -12.78
	var at := Vector2(-13.8, -9.9)
	k.sol_floor(rect(x0 - 0.5, -11.0, -11.6, -8.8), 0.0, 0.4)
	k.flat("n.bas", rect(x0 - 0.48, -11.0, -11.6, -8.8), 0.002)
	for q: Array in [[Vector2(x0, -8.8), Vector2(x1, -8.8)], [Vector2(x0, -11.0), Vector2(x1, -11.0)]]:
		k.wall("n.ox", q[0], q[1], 0.5, 0.0, 3.3, [], {"at": at})
	k.wall("n.ox", Vector2(x1, -11.0), Vector2(x1, -8.8), 0.9, 0.0, 3.3, [{"s": 1.1, "w": 0.95, "h": 2.1, "deep": 0.9}], {"at": at, "revkey": "n.tar"})
	k.flat("n.plank", rect(x0 - 0.1, -11.0, x1, -8.8), 3.3, false)
	for q: Array in [[0.0, 0.275, 3.198], [0.275, 0.55, 3.031], [0.55, 0.825, 2.865], [0.825, 1.1, 2.698]]:      # (the inner side of the wall, over its stepped head: one looked up behind it, to the back of the aisle's own face)
		for s: float in [-1.0, 1.0]:
			k.quad("n.ox", Vector3(-14.9, q[2], -9.9 + s * float(q[0])), Vector3(-14.9, q[2], -9.9 + s * float(q[1])), Vector3(-14.9, 3.302, -9.9 + s * float(q[1])), Vector3(-14.9, 3.302, -9.9 + s * float(q[0])), Vector3.RIGHT)
	# the bowl, on a hand of stone out of the south wall
	k.push(k.at(Vector3(-14.15, 0, -8.8), PI))
	k.sb("n.bas", -0.24, 0.0, 0.0, 0.24, 0.10, 0.34, 0.012, "n")
	k.lathe_at("n.bas", Vector2(0, 0.16), PackedVector2Array([Vector2(0.11, 0.10), Vector2(0.07, 0.20), Vector2(0.06, 0.62), Vector2(0.14, 0.78), Vector2(0.17, 0.86), Vector2(0.17, 0.86), Vector2(0.0, 0.86)]), 16)
	k.push(k.at(Vector3(0, 0.86, 0.16)))
	k.lathe("n.brz", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.06, 0.0), Vector2(0.13, 0.05), Vector2(0.17, 0.13), Vector2(0.175, 0.15), Vector2(0.165, 0.15), Vector2(0.12, 0.065), Vector2(0.0, 0.03)]), 26)
	k.put(P.coins(k, 0.115, 0.03), k.at(Vector3(0, 0.055, 0)))
	k.pop()
	k.sol_box(-0.2, 0.0, 0.0, 0.2, 1.0, 0.34)
	k.pop()
	O.light_butter(k, Vector3(-13.05, 0.0, -10.75), 0.0, 1.3)
	O.light_butter(k, Vector3(-13.05, 0.0, -9.05), 0.0, 1.3)
	z.call("omni", Vector3(-13.75, 0.80, -9.9), WARM, 1.7, 4.2, {"fog": 0.3, "spec": 0.08, "shadow": true, "casts": Kit.STANDS})
	# the back of it is a face, and the face is a door
	var st := {"free": false}
	var face := func(q: Kit, side: int) -> void:
		q.bx("n.lac" if side == 0 else "n.tar", -0.47, 0.0, -0.08, 0.47, 2.09, 0.0, 0.0, "n")
		if side == 0:
			q.bx("n.giltb", -0.40, 0.10, 0.0, 0.40, 0.125, 0.008, 0.0, "n")
			q.bx("n.giltb", -0.40, 1.96, 0.0, 0.40, 1.985, 0.008, 0.0, "n")
			q.put(Masks.mask(q, m, "mouth", 0.30, {"lod": 2}), q.at(Vector3(0, 1.22, 0.10)))
		else:
			for y: float in [0.35, 1.55]:
				q.bx("n.plank", -0.42, y, 0.0, 0.42, y + 0.12, 0.03, 0.004, "n")
	P.pivot(z, "Small Face", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x1 + 0.10, 0, -9.9)), 0.95, 2.1, face, {"prompt": "Push the small face", "when": func() -> bool: return bool(st["free"]) or bool(host.call("has", "alms.taken")),
		"no": ["The small face", "It gives a finger's breadth, and grins, and comes back."], "tried": func() -> void: st["tried"] = true, "name": "The small face", "back": "Push the panel", "hidden": false, "stands": true})
	# what comes down behind whoever has something to give
	var g := Kit.new()
	for j in 12:
		g.tube("n.iron", PackedVector3Array([Vector3(0, 0.0, -1.02 + 2.04 * j / 11.0), Vector3(0, 3.1, -1.02 + 2.04 * j / 11.0)]), 0.017, 7)
		g.push(g.at(Vector3(0, -0.09, -1.02 + 2.04 * j / 11.0)))
		g.lathe("n.iron", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.022, 0.09)]), 7)
		g.pop()
	for y: float in [0.35, 1.45, 2.6]:
		g.bx("n.iron", -0.016, y, -1.08, 0.016, y + 0.05, 1.08, 0.004)
	g.sol_box(-0.03, -0.05, -1.09, 0.03, 3.1, 1.09)
	var up := Vector3(-15.12, 3.34, -9.9)
	var gn: Node3D = z.call("mover", "Grille", g, Transform3D(Basis.IDENTITY, up), true)
	var gs := {"d": 0.0, "to": 0.0, "t": 0.0}
	z.set_meta("grille", gs)
	z.call("tick", func(dt: float) -> void:
		if float(gs["t"]) > 0.0:
			gs["t"] = float(gs["t"]) - dt
			if float(gs["t"]) <= 0.0:
				gs["to"] = 0.0
				host.call("sound", "chain", z.transform * up, 0.8)
				if not bool(host.call("has", "alms.taken")):
					host.call("toast", "Somebody with a broom", "He goes by on the other side, and leans on something, and the bars go up. He does not look in. It would embarrass you both.", 9.0)
		var was: float = gs["d"]
		gs["d"] = move_toward(was, float(gs["to"]), dt * (3.4 if float(gs["to"]) > 0.5 else 0.35))
		if float(gs["d"]) != was:
			gn.position = up - Vector3(0, 3.24 * float(gs["d"]), 0))
	var bowl := Vector3(-14.15, 1.02, -9.02)
	z.call("use", bowl, "Put something in the bowl", func(_c: Dictionary) -> bool:
		if not bool(host.call("hand_over", "qud")):
			host.call("sound", "coin", z.transform * bowl, 0.3)
		else:
			host.call("sound", "coin", z.transform * bowl, 1.0)
		gs["to"] = 1.0
		gs["t"] = 42.0
		host.call("sound", "gate", z.transform * up, 1.0)
		host.call("set_flag", "alms.given")
		host.call("toast", "Something to give", "The bars are down before the coin has stopped turning. It is very quiet. On the back wall a small white face goes on grinning, at the height of one's knees when one is standing and of one's eyes when one has sat down.\n\nThere is still the bowl.", 11.0)
		return true, {"reach": 1.7, "until": func() -> bool: return bool(host.call("has", "alms.given"))})
	z.call("use", bowl + Vector3(-0.02, 0.0, -0.06), "Take a coin out of the bowl", func(_c: Dictionary) -> bool:
		host.call("give", "qud", 1)
		st["free"] = true
		host.call("sound", "coin", z.transform * bowl, 0.8)
		host.call("sound", "latch", z.transform * Vector3(x1, 1.2, -9.9), 0.9)
		host.call("set_flag", "alms.taken")
		host.call("toast", "For the poor", "It is lighter than it looked. Behind the small face something lets go.", 7.0)
		return true, {"reach": 1.7, "until": func() -> bool: return bool(host.call("has", "alms.taken")),
			"when": func() -> bool: return bool(host.call("has", "alms.given")) or bool(st.get("tried", false))})      # (nobody thinks of it before he has given, or has tried the face)


# ------------------------------------------------------------------ the way the house goes up
static func _pillar(z: Node3D, k: Kit) -> void:
	var c := Vector2(-9.9, -9.9)
	var r := 1.95
	# its wall, seen from inside, with three doors in it
	var n := 32
	var doors := [[PI, 0.0, -0.22, 0.15], [PI * 0.5, -12.0, -0.33, 0.15], [PI, 15.0, 0.19, 0.42]]      # [which way, from what height, its frame from .. to (inward from the wall's face)]: the kora; the cistern (south); the second storey's wall
	for j in n:      # (each door in the middle of three stones left out: 1.05 m between the two beside them)
		var a0 := TAU * (j - 0.5) / n
		var a1 := TAU * (j + 0.5) / n
		var am := (a0 + a1) * 0.5
		var holes: Array = []
		for d: Array in doors:
			if absf(wrapf(am - float(d[0]), -PI, PI)) < 0.29:
				holes.append(Vector2(float(d[1]), float(d[1]) + 2.15))
		holes.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
		var y := -12.0
		var N := Vector3(-cos(am), 0, -sin(am))
		var pa := Vector3(c.x + cos(a0) * r, 0, c.y + sin(a0) * r)
		var pb := Vector3(c.x + cos(a1) * r, 0, c.y + sin(a1) * r)
		for q: Vector2 in holes + [Vector2(17.6, 17.6)]:
			if q.x > y + 0.01:
				k.quad("n.dry", pa + Vector3(0, y, 0), pb + Vector3(0, y, 0), pb + Vector3(0, q.x, 0), pa + Vector3(0, q.x, 0), N)
				var mid := (pa + pb) * 0.5
				k.push(Transform3D(Basis(Vector3.UP, atan2(N.x, N.z)), mid))
				var top := minf(q.x, 14.9) if absf(wrapf(am - PI, -PI, PI)) < 0.65 else q.x      # (up there the second storey's own lane goes by, and its boards are the wall)
				if top > y + 0.01:
					k.sol_box(-0.24, y, -0.35, 0.24, top, 0.0)
				k.pop()
			y = q.y
	for d: Array in doors:      # each door in a frame of black beams, proud of the stone
		var o := Vector2(cos(float(d[0])), sin(float(d[0])))
		k.push(k.at(Vector3(c.x + o.x * r, float(d[1]), c.y + o.y * r), atan2(-o.x, -o.y)))
		for s: float in [-1.0, 1.0]:
			k.sb("n.beam", minf(s * 0.47, s * 0.70), 0.0, d[2], maxf(s * 0.47, s * 0.70), 2.30, d[3], 0.012, "b")
		k.bx("n.beam", -0.47, 2.095, d[2], 0.47, 2.30, float(d[3]) - 0.02, 0.010, "ew")
		k.sb("n.beam", -0.47, -0.10, d[2], 0.47, 0.012, float(d[3]) - 0.01, 0.006, "bew")      # (and a sill, over the joint of two floors)
		k.pop()
	k.flat("n.dry", circle(r + 0.1, 24, c), -12.0)
	k.sol_floor(circle(r + 0.1, 16, c), -12.0, 0.4)
	k.flat("n.dry", circle(r + 0.1, 24, c), 17.6, false)
	# two flights (bn_plan.gd, pillar): one ends at the kora's door, one at the second storey's. A landing before each door
	var l0: float = BnPlan.LANDING[0]
	var l1: float = BnPlan.LANDING[1]
	for f: Array in BnPlan.pillar():
		var steps: int = f[4]
		var rr := (float(f[1]) - float(f[0])) / steps
		k.helix("n.cut", c, 0.34, r - 0.02, f[0], f[2], f[3], rr, steps, {"thick": 0.10, "nose": "n.pale", "per": 1})      # (a strip of pale wood along each edge: whoever uses this carries no lamp)
		k.helix_guard(c, 0.36, 1.0, f[0], f[2], f[3], rr, 4, steps)
		var land := PackedVector2Array()
		for j in 9:
			var a := lerpf(l0, l1, j / 8.0)
			land.append(c + Vector2(cos(a), sin(a)) * (r + 0.02))
		for j in range(8, -1, -1):
			var a := lerpf(l0, l1, j / 8.0)
			land.append(c + Vector2(cos(a), sin(a)) * 0.36)
		if float(f[1]) > 1.0:      # (as far as the lane's own floor)
			land = Geometry2D.intersect_polygons(land, rect(-11.62, c.y - 3.0, c.x + 3.0, c.y + 3.0))[0]
		k.prism("n.cut", land, float(f[1]) - 0.12, f[1], {"top": true, "bot": true})
		for j in 8:
			var a0 := lerpf(l0, l1, j / 8.0)
			var a1 := lerpf(l0, l1, (j + 1) / 8.0)
			k.sol_floor(PackedVector2Array([c + Vector2(cos(a0), sin(a0)) * 0.36, c + Vector2(cos(a0), sin(a0)) * r, c + Vector2(cos(a1), sin(a1)) * r, c + Vector2(cos(a1), sin(a1)) * 0.36]), f[1], 0.14)
	# the upper landing ends over the last turn of the flight that came up to it: a board across
	k.push(k.at(Vector3(c.x, 15.0, c.y), -(l1 - 0.02)))
	k.sb("n.plank", 0.34, 0.02, -0.03, 1.94, 0.96, 0.02, 0.006, "")
	k.bx("n.beam", 0.34, 0.96, -0.055, 1.94, 1.06, 0.045, 0.012, "")
	k.pop()
	# the rope: his own way out
	var rope := PackedVector3Array()
	for j in 40:
		rope.append(Vector3(c.x + 0.02 * sin(j * 1.3), -11.9 + 29.0 * j / 39.0, c.y + 0.02 * cos(j * 1.1)))
	k.tube("n.rope", rope, 0.022, 7)
	k.bx("n.tar", c.x - r - 0.1, 17.1, c.y - 0.10, c.x + r + 0.1, 17.3, c.y + 0.10, 0.01)
	for j in 7:
		var y := -9.6 + 4.2 * j
		var a := 0.6 + j * 2.3
		var p := Vector3(c.x + cos(a) * (r - 0.04), y, c.y + sin(a) * (r - 0.04))
		if not k.has_part("pilshelf"):      # (the shelf stands between its lamp and the wall below: it throws no shadow)
			k.part("pilshelf", 30.0).bx("n.bas", -0.09, -0.04, -0.06, 0.09, 0.0, 0.12, 0.006)
			k.shadeless("pilshelf")
		k.put("pilshelf", k.at(p, atan2(-cos(a), -sin(a))))
		O.light_butter(k, p + Vector3(-cos(a), 0, -sin(a)) * 0.06, 0.0, 1.3)
		z.call("omni", p + Vector3(-cos(a) * 0.3, 0.28, -sin(a) * 0.3), WARM, 1.7, 5.6, {"shadow": true, "fog": 0.25, "spec": 0.12, "att": 1.0, "far": 26.0})
	z.call("lights_too", z.call("omni", Vector3(c.x + 0.5, -11.2, c.y + 0.9), Color(1.0, 0.055, 0.030), 1.3, 5.2, {"spec": 0.0, "fog": 0.3, "far": 30.0, "att": 0.9}), ["under"])      # (the water's door is down there)


static func circle(r: float, n := 48, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		out.append(c + Vector2(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return out


# ------------------------------------------------------------------ the strong room, and the book
static func _vault(z: Node3D, k: Kit) -> void:
	var xf := Transform3D(Basis.IDENTITY, Vector3(18.9, 0, 33.1))
	k.push(xf)
	Rooms.vault(z, k, xf)
	k.pop()
	z.call("bounce", xf.origin + Vector3(0, 3.6, 0), Vector3(7.4, 7.4, 7.4), {"energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_64, "once": true})


static func _bench(z: Node3D, k: Kit) -> void:
	var xf := Transform3D(Basis.IDENTITY, Vector3(-18.9, 0, 33.1))
	k.push(xf)
	Rooms.bench(z, k, xf)
	k.pop()
	z.call("bounce", xf.origin + Vector3(0, 3.6, 0), Vector3(7.4, 7.4, 7.4), {"energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_64, "once": true})
	for s: float in [-1.0, 1.0]:
		P.gates(z, "Small%s" % ("E" if s > 0.0 else "W"), Transform3D(Basis.IDENTITY, Vector3(s * 18.9, 0, 28.95)), 1.3, 2.4, {"one": true, "near": 1.7, "hue": "crimson"})


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	# she has the only white light on this floor: a hole in the ceiling somewhere
	z.call("spot", Vector3(18.9, 7.2, -17.0), Vector3(18.9, 1.7, -20.95), Color(1.0, 0.93, 0.82), 7.5, 9.0, 17.0, {"shadow": true, "att": 0.6, "fog": 1.6, "spec": 0.6, "bias": 0.03, "casts": Kit.STANDS})
	z.call("spot", Vector3(-19.0, 6.6, -18.9), Vector3(-22.3, 3.2, -18.9), Color(1.0, 0.82, 0.60), 5.0, 7.5, 34.0, {"att": 0.7, "fog": 0.7, "spec": 0.5, "shadow": true})
	z.call("omni", Vector3(-21.3, 0.9, -18.9), WARM, 1.1, 5.0, {"fog": 0.4, "spec": 0.10})
	z.call("omni", Vector3(18.9, 0.7, -19.6), WARM, 0.8, 4.0, {"fog": 0.4, "spec": 0.10})
	# at the foot of the longest darks of the outer wall somebody has put a lamp on the floor: black needs an edge to stand on
	var k: Kit = z.get("k")
	for q: Array in [["e", 23.05], ["e", -7.6], ["w", 21.4]]:
		var at := wall_at(q[0], q[1])
		O.light_butter(k, at * Vector3(0, 0.0, 0.42), float(q[1]), 1.5)
		z.call("omni", at * Vector3(0, 0.34, 0.50), WARM, 0.95, 4.4, {"fog": 0.12, "spec": 0.0, "att": 0.9, "far": 30.0})
	# the portrait opposite the door
	z.call("spot", Vector3(20.2, 5.6, 25.25), Vector3(22.35, 3.0, 25.25), Color(1.0, 0.80, 0.56), 3.2, 6.0, 34.0, {"att": 0.7, "fog": 0.3, "spec": 0.15})
	# what comes in from the water: red (as long as nobody has built the water)
	if not ((z.get("host") as Node).get("its_builders") as Dictionary).has("mouth"):
		z.call("area", Vector3(0, 3.4, -23.6), Vector3(0, 0, 1), 8.6, 6.4, Color(1.0, 0.16, 0.07), 0.9, 12.0, {"fog": 0.6, "spec": 0.0})
	# (each as large as the engine makes it, 9.4 m being an eighth of 75.2: out beyond the walls there is nothing but rock. The last is the hollow pillar's)
	z.call("bounce", Vector3(19.7, 4.1, -8.7), Vector3(9.4, 9.4, 75.2), {"energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "sub": VoxelGI.SUBDIV_256, "once": true})
	z.call("bounce", Vector3(-19.7, 4.1, -8.7), Vector3(9.4, 9.4, 75.2), {"energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_256, "once": true})
	z.call("bounce", Vector3(-12.8, 4.1, -19.6), Vector3(75.2, 9.4, 9.4), {"energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_256, "once": true})
	z.call("bounce", Vector3(-9.9, -1.1, -9.9), Vector3(4.0, 32.0, 4.0), {"alone": true, "energy": 1.5, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_128, "once": true})
	for q: Array in [[Vector3(18.9, 3.7, 15.3), Vector3(7.0, 7.4, 25.4)], [Vector3(18.9, 3.7, -9.9), Vector3(7.0, 7.4, 25.0)], [Vector3(-18.9, 3.7, 15.3), Vector3(7.0, 7.4, 25.4)], [Vector3(-18.9, 3.7, -9.9), Vector3(7.0, 7.4, 25.0)], [Vector3(0, 3.7, -18.9), Vector3(30.8, 7.4, 7.0)]]:
		z.call("probe", q[0], q[1], {"off": Vector3(0, -1.6, 0), "far": 45.0})
	z.call("dust", Vector3(18.9, 3.4, 3.0), Vector3(6.4, 6.0, 48.0), 260, Color(1.0, 0.72, 0.42), 0.010)
	z.call("dust", Vector3(-18.9, 3.4, 3.0), Vector3(6.4, 6.0, 48.0), 260, Color(1.0, 0.72, 0.42), 0.010)
