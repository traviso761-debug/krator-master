extends RefCounted
## II. THE UNDERCROFT (PLAN.md, section 10): what the house stands in. Its one image: nine round vats in a black floor, eight discs of colour and one of nothing, robes
## hung to dry over them from white to black, a hole with the sky in it; and, two walls off, a square of red light on black water, where the temple's floor opens.
## The vats' eight colours are its only colour. What runs out of them runs down the lane, one dye into the next, and into the cistern: which is why that is black.
## Axes: the world's own (x east, z south), y from the lower house's floor. One goes round the vats against the hand.
##   und.water    the cistern: nine columns of nine buildings, a water wheel, the landing for whoever comes down by the cushion (T2: meta "receive")
##   und.lane     the dyers' lane: eight runnels, five hundred hands
##   und.vats     the Ninth Vat: eight and one; a stair up to the Comb
##   und.charity  the Charity, und.store the Sixth, und.forge the forge: bn_under_rooms.gd
##   flags        dye.first (one has let down the white robe), crawl.out (one has left by the crawl)

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const Rooms := preload("res://black_ninth/bn_under_rooms.gd")
const Vous := preload("res://black_ninth/bn_vous.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const WATER := -0.35
const BED := -1.2
const GO := 0.42      # (how deep a tread is of the steps before the quay)
const TRAP := Rect2(-0.90, 6.9, 1.80, 2.2)
const MID := Vector2(-37.5, 23.0)          # the ninth vat
const HOLE := 2.3
const RING := 6.4                          # the eight stand on it
const AT := [-22.5, -67.5, -112.5, -157.5, 157.5, 112.5, 67.5, 22.5]      # degrees, from +x toward +z: crimson first, and one goes north, against the hand
const GAL := 6.9                           # the gallery's floor
const COMB := 7.3                          # the Comb's
const POLE := 4.9                          # what the robes hang from
const ROOF := 9.9                          # the vats' ceiling; the lantern on it ends at 12.0, the world's 0
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.78, 0.52)
const PALE := Color(1.0, 0.92, 0.78)       # over the dye, or red and saffron are one
const MOON := Color(0.55, 0.70, 1.0)
const COLS := [[-1.6, 13.5], [3.4, 13.5], [8.4, 13.5], [-1.6, 5.0], [3.4, 5.0], [8.4, 5.0], [-1.6, -3.5], [3.4, -3.5], [8.4, -3.5]]

const KEYS := ["flame", "flame.b", "g.oil", "g.ember", "g.crimson", "p.oil", "p.lant", "p.shade", "p.gut", "obs", "parch", "x.bars", "water.well", "hands", "lead", "flag.wet", "lime.old", "tide", "soot.hand",
	"dye.crimson", "dye.saffron", "dye.gold", "dye.green", "dye.turquoise", "dye.blue", "dye.violet", "dye.white", "run.crimson", "run.saffron", "run.gold", "run.green", "run.turquoise", "run.blue", "run.violet", "run.white",
	"run.0", "run.1", "run.2", "run.3", "run.4", "run.5", "run.6", "run.7", "dip.0", "dip.1", "dip.2", "dip.3", "dip.4", "dip.5", "dip.6", "dip.7", "dip.8", "dip.9",
	"stain.crimson", "stain.saffron", "stain.gold", "stain.green", "stain.turquoise", "stain.blue", "stain.violet", "stain.white", "stain.black", "l.crimson", "l.gold",
	"x.cell0", "x.cell1", "x.cell2", "x.cell3", "x.cell4", "x.cell5", "x.cell6", "x.cell7", "x.cell8", "lentil", "salt", "wash.cell", "scratch.first", "wall.soot", "pier.black", "bell.old", "clay.map", "clay.dark", "leaf.first", "leaf.ran_l", "leaf.ran_r", "leaf.sur0", "leaf.sur1", "leaf.sur2", "leaf.dye_l", "leaf.dye_r"]

const NOTES := [
	# the cistern
	{"kind": "look", "id": "wheel", "name": "No. 401", "say": "Look at the wheel", "sub": "It has eight spokes, and it is for water", "at": [Vector3(4.9, 1.3, 9.9), Vector3(6.1, 0.2, -8.3)], "toward": Vector3(5.9, 1.0, -10.3), "reach": 2.4, "view": true,
		"text": "*No. 401. A wheel.* It lifted water, once, for somebody's barley. Half of it is under.\n\nIn the water it is the right way up. I have pointed this out, and was thanked."},
	{"kind": "look", "id": "nine", "name": "No. 402", "say": "Look at the columns", "sub": "No two of them have met before", "at": [Vector3(3.4, 1.3, 19.5), Vector3(8.0, 0.1, -1.6)], "toward": Vector3(3.4, 2.4, 13.5), "reach": 2.2, "view": true, "each": [[2.9, -1.0, 13.0, 3.9, 4.6, 14.0], [7.9, -1.0, -4.0, 8.9, 4.6, -3.0]],
		"text": "*No. 402. Nine columns, from nine buildings.* A temple, a well house, a monastery, a bath, a palace, a customs house, two that did not say, and one that was put in upside down to see what would happen.\n\nNothing has happened. It is eleven years that I have been looking at it."},
	{"kind": "look", "id": "square", "name": "No. 403", "say": "Look up", "sub": "There is a square in the vault, and one of red on the water under it", "at": [Vector3(4.5, 1.3, 10.9), Vector3(0.4, -0.2, 8.5)], "toward": Vector3(0.0, 9.5, 8.0), "reach": 2.0, "view": true, "tag": [6.148, 1.56, 11.50, -90.0],
		"text": "*No. 403.* It opens on average twice a week, and always on somebody with manners. It has never shut quite tight; and so there is always a square of red on the water, where the last one went in.\n\nThe plank is mine. I asked for it after the third."},
	{"kind": "look", "id": "piers", "name": "Not counted", "say": "Look at the pier", "sub": "It comes out of the vault and goes down past the water", "p": Vector3(5.5, 1.3, 10.1), "toward": Vector3(7.4, 1.5, 9.9), "reach": 2.1, "view": true, "box": [7.05, 0.2, 7.3, 7.6, 3.4, 12.5],
		"text": "The tower stands on four feet, and two of them had to come down through here. They are not of the nine: I asked, and was told that one does not count what one is standing on.\n\nThe other has been cut in by five feet over the wheel. The masons had said that it would have to go. The Abbot of that time told them to think again about which."},
	{"kind": "look", "id": "shoes9", "name": "No. 418", "say": "Look at the shoes", "sub": "Eight left ones", "p": Vector3(0.0, 1.2, 20.9), "toward": Vector3(0.0, 0.1, 21.8), "reach": 1.8, "box": [-1.2, 0.0, 21.6, 1.3, 0.32, 22.0], "tag": [1.12, 0.24, 21.998, 180.0],
		"text": "*No. 418. Shoes, left, eight.* What the water kept is always the right one. I have no theory.\n\nThere is room for a ninth. People look at their feet when they read this."},
	{"kind": "look", "id": "blankets", "name": "No. 419", "say": "Look at the blankets", "sub": "They are dry", "p": Vector3(6.9, 1.2, 20.7), "toward": Vector3(6.9, 0.5, 21.6), "reach": 1.8, "box": [5.2, 0.0, 21.35, 8.7, 0.72, 21.9], "tag": [8.30, 1.36, 21.478, 180.0],
		"text": "*No. 419. Blankets, eight, and the one that you have just stepped over.* They are changed every morning by an old man, whether they have been used or not.\n\nThe trap is his too. He says that the one goes with the other."},
	{"kind": "look", "id": "black", "name": "No. 404", "say": "Look at what runs in", "sub": "It was eight colours at the other end of the lane", "p": Vector3(-4.5, 1.2, 19.8), "toward": Vector3(-4.4, 0.0, 18.4), "reach": 1.8, "box": [-4.75, -0.40, 18.2, -4.05, 0.10, 19.1], "tag": [-3.80, 0.31, 18.672, 0.0],
		"text": "*No. 404.* All eight of them, mixed. It is what they mean by it, if one asks them, and they are always very pleased to be asked.\n\nThe water here was green when they came."},
	{"kind": "look", "id": "leave", "name": "No. 405", "say": "Read the tag", "sub": "Over a hole at the height of a knee", "p": Vector3(-1.9, 1.3, 21.2), "toward": Vector3(-2.9, 1.5, 22.0), "reach": 1.7, "box": [-3.2, 1.36, 21.88, -2.6, 1.62, 22.0], "tag": [-2.88, 1.52, 21.998, 180.0],
		"text": "*No. 405. The Abbot's leave.* It comes out at the foot of the road. It is given to people who have seen the house and been no trouble, and he goes out by it himself, for bread.\n\nHe says that nobody should leave a place the way he came in."},
	# the lane
	{"kind": "look", "id": "hands", "name": "No. 406", "say": "Look at the hands", "sub": "Left ones, mostly", "at": [Vector3(-22.0, 1.4, 19.8), Vector3(-15.0, 1.4, 19.8)], "toward": Vector3(-18.5, 1.45, 18.4), "reach": 1.9, "view": true, "tag": [-18.4, 1.62, 18.402, 0.0],
		"text": "*No. 406. Hands, 821.* Whoever has been dyed puts one here on the way to wash. One can follow a man along the wall, if one has the patience, from the red ones to about the green.\n\nMost of them stop at the green. It is when they first go out at night."},
	{"kind": "look", "id": "eight", "name": "No. 410", "say": "Look at the black ones", "sub": "There are eight", "p": Vector3(-8.9, 1.4, 19.6), "toward": Vector3(-8.8, 1.45, 18.4), "reach": 1.6, "view": true,
		"text": "*No. 410.* They cannot be washed off either.\n\nThey are all at the same height, though the eight are not all of one height. I have thought about it. I believe that they held each other's wrists."},
	{"kind": "look", "id": "clean", "name": "No. 409", "say": "Look at the clean one", "sub": "It is the size of the others", "p": Vector3(-9.1, 1.3, 20.0), "toward": Vector3(-9.0, 1.15, 21.0), "reach": 1.5, "view": true,
		"text": "*No. 409.* This one is not paint. The wall is black, and the hand is clean.\n\nIt is at the height of a broom."},
	# the vats
	{"kind": "look", "id": "vats", "name": "No. 411", "say": "Look at the vats", "sub": "One goes round them against the hand", "p": Vector3(-29.6, 1.3, 23.2), "toward": Vector3(-31.6, 0.4, 25.0), "reach": 2.2, "view": true, "box": [-33.1, 0.0, 23.9, -30.0, 0.58, 27.0], "tag": [-30.542, 0.52, 24.286, 139.0],
		"text": "*No. 411. Vats, nine.* Eight of them are what anybody has: red, two yellows, green, and so on to white, which is chalk and sour milk and takes the shine off.\n\nEight lights make white. They teach it to children where I come from. Eight dyes make this, and they teach that here, and the wall is the only thing between the two schools."},
	{"kind": "look", "id": "robes", "name": "No. 412", "say": "Look at the robes", "sub": "The same robe, nine times", "at": [Vector3(-33.6, 1.5, 21.7), Vector3(-41.0, 1.5, 25.2)], "toward": Vector3(-32.0, 4.0, 20.8), "reach": 2.0, "view": true, "each": [[-32.8, 3.3, 19.4, -30.4, 5.1, 21.7], [-44.4, 3.3, 24.2, -42.2, 5.1, 26.7]],
		"text": "*No. 412.* A novice weaves it himself, and it is white for about a week.\n\nThere are two or three dips a year, for those who have done what is asked. Eight take a man about four years. It is the same robe at the end of them. They set some store by that."},
	{"kind": "look", "id": "board", "name": "No. 413", "say": "Look at the board", "sub": "Nine names, eight nails to a name, and a nail more", "p": Vector3(-40.6, 1.4, 32.5), "toward": Vector3(-40.6, 2.0, 34.0), "reach": 2.2, "box": [-42.65, 0.95, 33.92, -38.55, 3.22, 34.0], "tag": [-38.35, 1.52, 33.998, 180.0],
		"text": "*No. 413.* Who has earned what. The first of them wants only the ninth, and nobody has told him that there is not a hank for it.\n\nThe bottom name is not written in yet. The ink is there, if you would like."},
	{"kind": "look", "id": "gloves", "name": "No. 414", "say": "Look at the gloves", "sub": "As long as an arm, eight pairs", "p": Vector3(-29.2, 1.4, 28.2), "toward": Vector3(-28.0, 1.6, 27.6), "reach": 2.0, "box": [-28.25, 1.25, 25.5, -28.0, 2.05, 29.8],
		"text": "*No. 414. Gloves, eight pairs, and a peg.* Nobody has ever worn gloves for the ninth. The dyer says that there would be no point, and shows one his hands.\n\nHe was asked once what he would have been otherwise. He looked at them, both sides, and said that he would have been clean."},
	{"kind": "look", "id": "sky", "name": "No. 415", "say": "Look up", "sub": "Four squares, each turned in the last, and the weather", "at": [Vector3(-35.6, 1.5, 26.4), Vector3(-39.4, 1.5, 19.6)], "toward": Vector3(-37.5, 11.5, 23.0), "reach": 1.9, "view": true,
		"text": "*No. 415. A roof.* It is my people's. In a house at home the smoke goes out there, and the light comes in, and one lies on one's back under it as a child.\n\nThey have put a skin over it, because of the rain in the dye. One can still tell when it is day."},
	{"kind": "look", "id": "ninth", "name": "No. 416", "say": "Look into the ninth", "sub": "There is something in it, up to the brim", "at": [Vector3(-37.5, 1.3, 26.1), Vector3(-40.6, 1.3, 23.0), Vector3(-37.5, 1.3, 19.9)], "toward": Vector3(-37.5, 0.0, 23.0), "reach": 1.6, "view": true, "each": [[-39.8, 0.0, 20.7, -35.2, 0.96, 25.3], [-39.8, 0.0, 20.7, -35.2, 0.96, 25.3], [-39.8, 0.0, 20.7, -35.2, 0.96, 25.3]],
		"text": "One sees the lamps in it, and the robes, and the roof. One looks for some time before one notices what is missing."},
	{"kind": "read", "id": "recipes", "name": "The dyer's book", "say": "Read the recipes", "sub": "Eight of them, and a page with a ring on it", "p": Vector3(-33.0, 1.3, 13.8), "toward": Vector3(-33.0, 1.1, 13.0), "reach": 1.8, "box": [-33.4, 0.95, 12.75, -32.6, 1.30, 13.3], "title": "What is in them",
		"pages": ["*Red.* Madder, three years in the ground. Alum. Do not let it boil. If it boils it is brown, and he has to be told.\n\n*Saffron.* He says saffron. It is onion skins.\n\n*Gold.* Weld, picked when it stinks. It goes on over the saffron, and nobody but us can tell.",
			"*Green.* The gold, and then the blue for as long as it takes to say *green*.\n\n*Turquoise.* A copper pan that nobody has cleaned.\n\n*Blue.* Indigo. It must be kept warm, and it must be kept sour. The novices supply it. One is glad to be old.",
			"*Violet.* Bilberries, for the smell, and what is left of all the others.\n\n*White.* Chalk and sour milk. It takes the shine off. A man should not shine.\n\n*The last.* Do not write this one down. It is not a dye. It comes up in a bucket."],
		"note": "The ring on the last page is from a cup. I asked."},
	# the Charity
	{"kind": "look", "id": "charity", "name": "No. 420", "say": "Read the tag", "sub": "It is by the arch, where a price would be", "p": Vector3(15.7, 1.4, 23.5), "toward": Vector3(14.6, 1.5, 23.6), "reach": 1.7, "box": [14.6, 1.36, 23.4, 14.74, 1.68, 23.8], "tag": [14.602, 1.56, 23.6, 90.0],
		"text": "*No. 420. The Charity.* It is what the house is known for abroad. Those who can pay go home when it has been paid, and those who cannot go home when it has been forgotten, which takes about a year.\n\nThey are fed. They are given a trade. Nobody in it has ever been sold, and nobody in it has ever been asked. Those are two sentences, and only the first is on the sign outside."},
	{"kind": "look", "id": "bed", "name": "No. 421", "say": "Read the tag", "sub": "It is where one's bag would be", "p": Vector3(13.0, 1.3, 27.9), "toward": Vector3(11.55, 1.6, 28.15), "reach": 1.9, "box": [11.43, 1.42, 27.95, 11.67, 1.74, 28.35],
		"text": "*No. 421.* It was got ready on the day you knocked. The blanket has been aired. You talk in your sleep, but not about anything.\n\nThe door is only shut. I should have said that first."},
	{"kind": "look", "id": "wheels", "name": "No. 440", "say": "Look at the wall", "sub": "Everybody has drawn the same thing", "p": Vector3(13.2, 1.4, 27.2), "toward": Vector3(11.45, 1.20, 27.3), "reach": 2.3, "view": true,
		"text": "*No. 440. Wheels, thirty-one, charcoal.* Whoever wakes in here draws it sooner or later, to see whether he still knows how it goes. They all do. They are all quite right.\n\nThe ninth spoke is always by the same hand. It is put in at night, when they are asleep again, and it is very straight."},
	{"kind": "look", "id": "mywheel", "name": "No. 429", "say": "Look at your wheel", "sub": "Somebody has been at it", "after": "wheel.ninth", "p": Vector3(12.9, 1.4, 26.7), "toward": Vector3(11.46, 1.40, 26.67), "reach": 2.0, "first": 0.3, "view": true,
		"text": "*No. 429. Wheel, one, charcoal.* Yours. It is rather good; most people forget the hub.\n\nThe ninth spoke is not yours. I only write down what there is."},
	{"kind": "look", "id": "bags", "name": "No. 422", "say": "Look along the shelves", "sub": "Everybody's", "p": Vector3(18.75, 1.3, 29.6), "toward": Vector3(20.0, 1.0, 29.6), "reach": 1.9, "box": [19.65, 0.0, 27.9, 20.2, 1.95, 32.9],
		"text": "*No. 422. Bags, twenty-three.* I write down what is in them when they come and again when they go. In eleven years the difference has been one comb.\n\nI know who has it. She looks very well."},
	{"kind": "look", "id": "chess", "name": "No. 423", "say": "Look at the board", "sub": "There is a hole in the wall beside it, as large as a hand", "p": Vector3(12.6, 1.4, 34.9), "toward": Vector3(11.60, 0.5, 35.3), "reach": 1.6, "box": [11.23, 0.48, 34.95, 12.0, 0.62, 35.72],
		"text": "*No. 423.* A caravan guard, and the man he was to guard. They have not seen each other since the pass. They say the moves through the wall, and each keeps a board, and at some time in the winter the two boards stopped being the same.\n\nEach believes that the other is losing."},
	{"kind": "look", "id": "eightlocks", "name": "No. 425", "say": "Read the tag", "sub": "Beside a door with eight keyholes", "p": Vector3(16.2, 1.4, 36.6), "toward": Vector3(17.4, 1.5, 36.55), "reach": 1.6, "box": [17.28, 1.36, 36.35, 17.4, 1.68, 36.75], "tag": [17.398, 1.56, 36.55, -90.0],
		"text": "*No. 425.* He was the best gunlock maker in Gihon, and he still is. He asked for the locks, and for a file, and made the locks, and put them on the inside.\n\nHe is afraid of the people upstairs. So he should be. But it is they who are standing in the passage with his supper."},
	{"kind": "look", "id": "lentils", "name": "No. 426", "say": "Read the tag", "sub": "There is a noise behind it like very small rain", "p": Vector3(15.8, 1.4, 43.8), "toward": Vector3(14.6, 1.5, 43.85), "reach": 1.6, "box": [14.6, 1.36, 43.65, 14.72, 1.68, 44.05], "tag": [14.602, 1.56, 43.85, 90.0],
		"text": "*No. 426. A tax farmer.* He may go when he has counted a sack of lentils. It is what he said to a village. They were a hundred and four, and it was their seed.\n\nHe is honest about it. That is the terrible part. When he loses his place he tells us."},
	{"kind": "look", "id": "brother", "name": "No. 427", "say": "Read the tag", "sub": "There is a smell of wine", "p": Vector3(16.2, 1.4, 42.2), "toward": Vector3(17.4, 1.5, 42.15), "reach": 1.6, "box": [17.28, 1.36, 41.95, 17.4, 1.68, 42.35], "tag": [17.398, 1.56, 42.15, -90.0],
		"text": "*No. 427.* His brother pays for him by the month, and has a caravan of forty mules, and could pay for all of it at once.\n\nThey both know that. He has had the picture turned round. On *Firaiḍē* the brother comes himself, and they talk about the weather in the pass."},
	{"kind": "look", "id": "survey", "name": "No. 428", "say": "Read the tag", "sub": "It has been written very small", "p": Vector3(16.2, 1.4, 47.8), "toward": Vector3(17.4, 1.5, 47.75), "reach": 1.6, "box": [17.28, 1.36, 47.55, 17.4, 1.68, 47.95], "tag": [17.398, 1.56, 47.75, -90.0],
		"text": "*No. 428.* It is this one's table that the Captain moves her little horses on. They drew every pass between here and Reed Lake, and it is the best map that there is of it, and there is one pass that is not on it.\n\nThey have told me which. I have put it in the book, under furniture."},
	{"kind": "look", "id": "night", "name": "No. 417", "say": "Look at the lamp", "sub": "The ninth of a row, at the height of a shin", "p": Vector3(16.0, 1.5, 50.0), "toward": Vector3(17.52, 0.40, 50.8), "reach": 1.9, "box": [17.38, 0.22, 50.64, 17.66, 0.66, 50.96], "tag": [17.398, 0.86, 50.80, -90.0],
		"text": "*No. 417. Lamps in the wall, nine, at the height of a shin.* Whoever walks here at night sees where he puts his feet. Nobody sees his face.\n\nThe ninth is across from what was my door. It is filled every evening. It has not been lit."},
	{"kind": "read", "id": "first", "name": "No. 1, as it was", "say": "Read what is on the wall", "sub": "Somebody has scratched it with a spoon", "p": Vector3(12.5, 1.4, 48.75), "toward": Vector3(11.0, 1.4, 48.65), "reach": 1.9, "box": [10.98, 0.98, 47.96, 11.08, 1.76, 49.30], "title": "The first page",
		"pages": ["*No. 1.* One bed.\n*No. 2.* One bowl.\n*No. 3.* One door.\n*No. 4.* One of me.\n\n*No. 5.* An old man who sweeps. He asked what I was doing. I said that I was keeping count. He came back with a book.\n\n*No. 6.*"],
		"note": "The sixth was going to be what I was called. The spoon is still where I put it down.\n\nIt was my cell for nine days. They nailed the door open afterwards, so that nobody could say that I had been kept. I took the numbers with me and began again upstairs.\n\nThere is a lamp on the floor under it, every night. I do not light it."},
	{"kind": "read", "id": "ransoms", "name": "The left hand page and the right", "say": "Read the ledger", "sub": "What came in, and who went out", "p": Vector3(19.35, 1.3, 53.3), "toward": Vector3(19.35, 1.1, 52.4), "reach": 1.8, "box": [18.95, 0.95, 52.1, 19.75, 1.34, 52.7], "title": "Went home",
		"pages": ["*A dealer in geese.* Forty quds and a goose. Went home on the goose, or so he said.\n\n*Two sisters, of a caravan.* Nothing. Forgotten after nine months. Asked whether they had to.\n\n*A judge.* Paid for by the other side.",
			"*A boy who had come to kill somebody.* Went upstairs.\n\n*The cook's cousin.* Paid for by the cook, in soup, over four years.\n\n*A judge.* The same one. His own side this time.\n\n*You.* It does not say yet."],
		"note": "The right hand page is what they paid. The left hand page is what they said when the door was opened. I know which one I would keep, if there were a fire."},
	# the Sixth
	{"kind": "look", "id": "scales", "name": "No. 430", "say": "Look at the scales", "sub": "One could weigh a mule on them", "p": Vector3(17.0, 1.4, 73.6), "toward": Vector3(17.0, 3.7, 71.6), "reach": 2.2, "view": true, "box": [14.8, 3.45, 71.4, 19.2, 3.95, 71.8], "tag": [20.238, 1.56, 71.62, -90.0],
		"text": "*No. 430. The Sixth.* Of everything that comes over the pass, five parts go out again on *Firaiḍē* and one part stays. It is weighed here, on *Ṭyūsḍē*, at daybreak, in front of whoever brought it.\n\nThey never take more. It is a point of pride, and also of trade."},
	{"kind": "look", "id": "heaps", "name": "No. 439", "say": "Look at the heaps", "sub": "Five, all alike, and a teapot", "at": [Vector3(17.0, 1.4, 79.7), Vector3(17.0, 1.4, 73.5)], "toward": Vector3(17.0, 0.4, 76.6), "reach": 2.0, "wide": 6.0,
		"each": [[17.48, -0.01, 77.18, 18.52, 0.86, 78.65], [17.43, -0.01, 74.14, 18.47, 0.86, 75.62]],
		"text": "*No. 439. Six heaps.* Whoever brings the goods makes the heaps, and then the Purse chooses his. It is the fairest thing in this house, and nobody has ever complained of it.\n\nThis one has been at it for eleven days. There was a tea service in the load: six cups, and the pot."},
	{"kind": "look", "id": "mule", "name": "No. 431", "say": "Read the tag", "sub": "It is on a saddle", "p": Vector3(23.6, 1.2, 77.9), "toward": Vector3(24.6, 0.7, 78.4), "reach": 1.8, "box": [24.2, 0.0, 78.0, 25.0, 1.0, 78.8], "tag": [24.372, 0.70, 78.24, -90.0],
		"text": "*No. 431.* One mule is a sixth of six. They had one. It was explained to them that they owed five.\n\nThey left the saddle, as a beginning. The mule is upstairs in the loft, and is better treated than the novices, and has been told so."},
	{"kind": "look", "id": "dark", "name": "No. 432", "say": "Read the tag", "sub": "There is no lamp in this bay", "p": Vector3(20.4, 1.4, 73.6), "toward": Vector3(21.5, 1.5, 73.4), "reach": 1.7, "box": [21.4, 1.36, 73.2, 21.56, 1.68, 73.6], "tag": [21.522, 1.56, 73.4, -90.0],
		"text": "*No. 432. Powder, fourteen kegs.* Come in slowly. Wool, felt, bare feet. No iron, no wick, and no jokes.\n\nThere is no jokes on it because of the last man. He was all right. The joke was not."},
	{"kind": "look", "id": "teamoney", "name": "No. 433", "say": "Look at the tea", "sub": "It is stacked like a wall, because it is money", "p": Vector3(7.9, 1.3, 70.4), "toward": Vector3(6.4, 0.8, 69.8), "reach": 1.9, "box": [6.1, 0.0, 67.7, 6.7, 1.55, 71.3],
		"text": "*No. 433. Tea, in bricks.* On the plateau one can buy a horse with it. Here one can buy silence, and a second cup.\n\nThe gap is the cook. She takes one on *Sanḍē* and one on *Vensḍē*, and enters both."},
	{"kind": "look", "id": "sixths", "name": "No. 434", "say": "Look at what is left", "sub": "A sixth of a carpet, and so on", "p": Vector3(25.7, 1.4, 79.9), "toward": Vector3(27.9, 1.7, 78.9), "reach": 2.4, "box": [27.75, 0.40, 78.0, 28.0, 3.05, 79.8],
		"text": "*No. 434. What does not come in sixths.* A carpet. A chandelier. A bell. Three pairs of shoes, which are six shoes; there was no arguing with him. A wheel of a cart with six.\n\nThere was a string quartet from the Vizier's. They were let go with an apology."},
	# the forge
	{"kind": "look", "id": "hood", "name": "No. 435", "say": "Look at the hood", "sub": "It was cast to be heard nine valleys off", "p": Vector3(-14.8, 1.4, 71.4), "toward": Vector3(-17.0, 3.2, 71.0), "reach": 2.0, "view": true, "box": [-18.3, 2.2, 69.7, -15.7, 4.3, 72.3],
		"text": "*No. 435. A bell, of a temple.* They took it on a sledge, in one night, with nine blankets round it, and it said nothing.\n\nThe hollow round the top is where it says who gave it. One can still read it when the fire is high: *May whoever hears this be glad.*"},
	{"kind": "look", "id": "grate", "name": "The way out for the smoke", "say": "Look up", "sub": "Somebody's boots, from below", "p": Vector3(-18.95, 1.4, 73.35), "toward": Vector3(-17.4, 6.0, 71.4), "reach": 1.9, "view": true,
		"text": "It comes out in the upper court, and is the one warm place there, and whoever has the watch stands his boots on it. Down here one sees the soles.\n\nHe walks on the outside of his left foot. Nobody has told him. I do not think that it is a thing for a tag."},
	{"kind": "look", "id": "iron", "name": "No. 436", "say": "Look at the masks", "sub": "Eight, in the order in which they are hammered", "p": Vector3(-17.0, 1.4, 63.7), "toward": Vector3(-17.0, 2.1, 62.0), "reach": 2.2, "box": [-21.4, 1.5, 62.0, -12.6, 2.65, 62.35], "tag": [-12.45, 1.70, 62.002, 0.0],
		"text": "*No. 436.* The ones upstairs are wood, for being looked at. These are for going out in. They weigh four pounds, and one breathes one's own breath.\n\nThe smith made the nurse first, because he had met her. The ninth peg is his apron. He says that he is still thinking."},
	{"kind": "look", "id": "thorns", "name": "No. 437", "say": "Look at the heaps", "sub": "Nine, and the ninth is of one", "p": Vector3(-26.4, 1.3, 71.6), "toward": Vector3(-27.6, 0.95, 71.6), "reach": 1.9, "box": [-28.0, 0.88, 67.9, -27.2, 1.06, 74.1],
		"text": "*No. 437. Caltrops.* He makes them out of horseshoes. He thinks that is funny.\n\nWhichever way one lets it fall it has a point up. They have a sermon about it."},
	{"kind": "look", "id": "nails", "name": "No. 438", "say": "Look at the nails", "sub": "Square, black, as long as a hand", "p": Vector3(-7.7, 1.3, 71.0), "toward": Vector3(-6.4, 0.9, 71.0), "reach": 1.8, "box": [-6.85, 0.87, 68.2, -6.0, 0.95, 73.0], "tag": [-6.002, 1.30, 72.4, -90.0],
		"text": "*No. 438. Nails, for the sword.* It hangs upstairs with eight through it and a hole for a ninth. Every smith has made one, on his last day, and every one of them has been a little too large.\n\nThe hole is measured every year. It is not the nails."},
	{"kind": "look", "id": "cracked", "name": "Eight of them", "say": "Look at the bells", "sub": "They stand on their lips, and there is room for one more", "p": Vector3(-26.68, 1.3, 77.9), "toward": Vector3(-27.5, 0.4, 78.3), "reach": 2.0, "box": [-27.92, 0.10, 75.36, -27.20, 0.74, 80.70],
		"text": "He has the hood over his head all day, and when the hammer is good it rings. So he has wanted to make one.\n\nEach of these has a crack, each in another place, and he can tell you what it was that he had done. He has asked me not to give them numbers until there is one that somebody could ring."},
]

const HINTS := {}

const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"pot": ["Pot"],
	"wheel": ["WaterWheel"], "push the wheel": ["WaterWheel"],
	"square": ["CushionLid"],
	"mywheel": ["MyWheel"],
}

const LIES := [
	["quill", -5.860, 0.000, -6.950, 25.0, "Swept up into the corner", 1],
	["dice", 17.180, 0.460, 21.750, 20.0, "Left on a bench, by somebody who was winning", 1],
	["dumpling", 20.100, 0.450, 54.520, 0.0, "One too many for nine", 2],
	["gunlock", 25.40, 0.372, 70.90, 40.0, "It has been tried, and it works", 1],
	["caltrop", -27.420, 0.880, 74.020, 0.0, "The tenth heap", 2],
	["nail", -6.620, 0.880, 72.550, 70.0, "A little too large", 1],
	["ink", -39.350, 0.000, 33.550, 0.0, "For the bottom name", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "und.purse", "p": Vector3(19.2, 0.0, 62.55), "yaw": 0.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "The Purse's own", "sub": "Weighed twice", "says": "What he has been given for looking the other way. It is all written down. He looked the other way while it was.",
		"in": [{"name": "Under the lid", "sub": "In sixes", "with": [["qud", 6], ["tally", 1], ["salt", 1]]}]},
	{"is": "casket", "id": "und.unclaimed", "p": Vector3(19.38, 0.0, 28.45), "yaw": -90.0, "name": "What nobody asked for", "sub": "Out of bags that went home without it", "says": "A thing that a man leaves behind in a place like this is a thing that he was afraid to ask for. I have never read the letters. I have counted the pages.",
		"in": [{"name": "Under the lid", "sub": "It smells of six different houses", "with": [["letter", 1], ["dice", 1], ["kohl", 1]]}]},
	{"is": "press", "id": "und.host", "p": Vector3(22.12, 0.0, 56.3), "yaw": -90.0, "w": 0.9, "d": 0.42, "h": 1.7, "name": "The host's cupboard", "sub": "It is not locked. He is very hurt if one asks", "says": "Tea, wicks, something for a cough. There is a green packet at the back, and a tag on it: *Not down here.*",
		"in": [{"name": "In the cupboard", "sub": "Tea, and what goes with it", "with": [["tea", 1], ["candle", 2], ["cure", 1]]}]},
	{"is": "basket", "id": "und.mend", "p": Vector3(-36.5, 0.0, 33.45), "yaw": 180.0, "w": 0.5, "d": 0.36, "h": 0.30, "name": "The dyer's mending", "sub": "A sleeve, and what it was mended with", "says": "He mends them before they are dyed, so that it does not show. He has told me that it always shows.",
		"in": [{"name": "Under the sleeve", "sub": "Black, and nine inches long", "with": [["needles", 1], ["cord", 1]]}]},
	{"is": "coffer", "id": "und.smith", "p": Vector3(-9.4, 0.0, 62.6), "yaw": 0.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "The smith's box", "sub": "It has a lock that he made, and he has lost the key that he made", "says": "It opens if one lifts it by the hinges. Everybody knows. He pretends to be surprised.",
		"in": [{"name": "Under the lid", "sub": "All points", "with": [["caltrop", 4], ["hook", 1], ["nail", 1]]}]},
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Beds.rect(x0, z0, x1, z1)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


## a place on the vats' ring: angle in degrees, r from the middle
static func pol(deg: float, r: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(deg)
	return W(MID.x + cos(a) * r, y, MID.y + sin(a) * r)


static func _own(m: Object, key: String, shader: String, par: Dictionary, gi := Color(0.02, 0.02, 0.02)) -> void:
	if (m.get("added") as Dictionary).has(key):
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/" + shader)
	for q: String in par:
		s.set_shader_parameter(q, par[q])
	m.call("add", key, {"mat": s, "cast": false, "gi": gi})


static func materials(m: Object) -> void:
	Beds.materials(m)
	_own(m, "water.well", "bn_well.gdshader", {"drop": Vector4(-4.4, 15.20, 5.0, 0.05), "stair": Vector4(-5.2, 4.8, 18.6 - 2.0 * GO, GO), "stair_by": Vector4(-1.6, -12.0 + 1.80, 18.36, 6.0), "hole": Vector4(-0.9, 0.9, 6.9, 9.1), "hole_y": 0.0, "film": Vector4(11.6, 15.0, 2.4, 0.42)})      # (the dust lies in the corner by the stair. Under the hole there is none, and nothing to be seen: it is deep)
	for h: String in BnPlan.EIGHT:
		var c := BnMats.hue(h)
		if h == "white":
			c = Vector3(0.44, 0.42, 0.38)
		Beds.stain(m, "stain." + h, {"foot": 1.0, "col": c * 0.34 + Vector3(0.004, 0.004, 0.004), "r0": 1.55, "r1": 2.45, "k": 0.78})
	Beds.stain(m, "stain.black", {"col": Vector3(0.0035, 0.003, 0.004), "r0": 2.6, "r1": 3.4, "k": 0.9, "rough": 0.12})
	Beds.stain(m, "tide", {"kind": 2, "col": Vector3(0.27, 0.245, 0.205), "k": 0.9, "rough": 0.86})
	Beds.stain(m, "soot.hand", {"kind": 1, "col": Vector3(0.0060, 0.0054, 0.0052), "r0": 0.62, "r1": 1.7, "k": 1.0, "rough": 0.9})
	if not (m.get("added") as Dictionary).has("hands"):
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_hand.gdshader")
		s.set_shader_parameter("prints", BnMats.sheet("hands"))
		m.call("add", "hands", {"mat": s, "cast": false, "gi": Color(0, 0, 0)})
	BnMats.page(m, "dye_l", V(0.23, 0.32), 11, 411.0)
	BnMats.page(m, "dye_r", V(0.23, 0.32), 8, 412.0)
	BnMats.variant(m, "n.iron2", "lead", {"tint": "8f959c", "gain": 1.0, "sat": 0.2, "rough_add": 0.08})
	BnMats.variant(m, "n.flag", "flag.wet", {"rough_mul": 0.42, "tint": "9c948c", "nscale": 0.6})
	BnMats.variant(m, "n.lime", "lime.old", {"tint": "bdb4a2", "gain": 0.92, "macro_k": 0.35})
	BnMats.variant(m, "n.bas", "pier.black", {"tint": "ddd2c8", "gain": 1.0, "rough_mul": 1.0, "rough_add": 0.16, "nscale": 0.7, "macro_k": 0.6})
	if not (m.get("added") as Dictionary).has("p.gut"):      # the hole in the roof has a skin of gut over it, and the sky behind that
		m.call("add", "p.gut", BnMats.paper(m, Vector3(0.55, 0.72, 1.0), 0.30, Vector3(0.30, 0.33, 0.38), {"lattice": 0.38}))
	Rooms.materials(m)


## where people are and what they do (yaw in degrees, 0 looks to -z)
static func marks() -> Array:
	var out: Array = []
	for j in 3:
		var a := pol(AT[[0, 3, 5][j]], RING - 2.05)
		out.append({"id": "dyer%d" % j, "do": "stir", "p": a, "yaw": rad_to_deg(atan2(-(pol(AT[[0, 3, 5][j]], RING).x - a.x), -(pol(AT[[0, 3, 5][j]], RING).z - a.z))), "who": "dyer" if j == 0 else "novice", "hours": [6.0, 18.0], "when": "vensde" if j > 0 else ""})
	out.append({"id": "rope", "do": "haul", "p": W(-28.78, 0.0, 17.2), "yaw": -90.0, "who": "novice", "when": "vensde", "node": "va.n1"})
	for j in 5:      # dyeing day: whoever has earned one waits along the south wall in the order of the board
		out.append({"id": "wait%d" % j, "do": "queue", "p": W(-36.8 + 0.95 * j, 0.0, 31.0), "yaw": 0.0, "who": "novice", "n": j, "when": "vensde 10"})
	out.append({"id": "board", "do": "write", "p": W(-40.6, 0.0, 33.0), "yaw": 180.0, "who": "dyer", "when": "vensde 15"})
	out.append({"id": "lane", "do": "carry", "p": W(-26.0, 0.0, 20.6), "yaw": -90.0, "who": "novice", "path": [W(-26.0, 0, 20.65), W(-9.0, 0, 20.65), W(-9.0, 0, 20.3), W(-26.0, 0, 20.3)], "what": "bucket", "hours": [6.0, 18.0]})
	out.append({"id": "quay", "do": "sweep", "p": W(2.0, 0.0, 20.2), "yaw": 90.0, "who": "old man", "path": [W(-5.9, 0, 20.0), W(1.5, 0, 20.4), W(11.5, 0, 20.2)], "hours": [4.5, 5.5]})
	for q: Array in [["locksmith", 3, W(-0.6, 0.0, -2.92), 180.0, "file"], ["chess.a", 2, W(-1.35, 0.0, -2.55), 90.0, "think"], ["chess.b", 4, W(1.35, 0.0, -2.55), -90.0, "think"], ["taxman", 6, W(1.38, 0.0, -2.9), 90.0, "count"], ["brother", 5, W(-0.9, 0.42, -3.98), 0.0, "recline"], ["surveyor", 7, W(-0.7, 0.0, -2.35), 0.0, "model"]]:
		var f: Transform3D = Rooms.frame(q[1])
		var p: Vector3 = f * (q[2] as Vector3)
		var to: Vector3 = f.basis * (Basis(Vector3.UP, deg_to_rad(q[3])) * Vector3.FORWARD)
		out.append({"id": "cell.%s" % q[0], "do": q[4], "p": p, "yaw": rad_to_deg(atan2(-to.x, -to.z)), "who": "guest", "sit": 0.43 if q[0] != "brother" else 0.0, "cell": q[1], "hours": [6.0, 23.0]})
	out.append({"id": "host", "do": "tea", "p": W(21.0, 0.0, 58.2), "yaw": -90.0, "who": "host", "hours": [5.0, 23.0], "say": "He asks everybody the same question, and it is whether they take salt."})
	out.append({"id": "supper", "do": "carry", "p": W(16.0, 0.0, 52.5), "yaw": 0.0, "who": "novice", "path": [W(16.4, 0, 54.0), W(16.4, 0, 26.0), W(15.6, 0, 26.0), W(15.6, 0, 54.0)], "what": "bowls", "hours": [18.0, 19.0]})
	out.append({"id": "purse", "do": "weigh", "p": W(17.0, 0.0, 73.4), "yaw": 0.0, "who": "purse", "when": "tyusde 5"})
	out.append({"id": "tally", "do": "write", "p": W(18.3, 0.0, 73.6), "yaw": 30.0, "who": "novice", "when": "tyusde 5"})
	for j in 2:
		out.append({"id": "porter%d" % j, "do": "load", "p": W(16.2 + 1.6 * j, 0.0, 80.0), "yaw": 0.0, "who": "ronin", "path": [W(17.0, 0, 88.0), W(17.0, 0, 80.0), W(15.0, 0, 73.4), W(17.0, 0, 80.0)], "when": "tyusde 5"})
	out.append({"id": "smith", "do": "hammer", "p": W(-17.0, 0.0, 74.58), "yaw": 0.0, "who": "smith", "hours": [6.0, 17.0], "node": "uf.a"})
	out.append({"id": "striker", "do": "hammer", "p": W(-13.85, 0.0, 72.7), "yaw": 40.0, "who": "novice", "hours": [6.0, 17.0], "node": "uf.c"})
	out.append({"id": "bellows", "do": "pump", "p": W(-20.2, 0.0, 72.1), "yaw": 0.0, "who": "novice", "hours": [6.0, 17.0]})
	return out


## what is kept down here, in what, and what each could hold: for the sim. Nothing is drawn that is not in it, and nothing in it is not drawn
static func stores() -> Array:
	var out: Array = []
	for q: Array in Rooms.STORES:
		if float(q[4]) > 0.0:      # (the ninth bay's things are nine things, and no kilograms of anything)
			out.append({"room": "und.store", "good": q[0], "in": q[1], "n": int(q[2]), "kg": float(q[3]), "cap_kg": float(q[4]), "cap_m3": float(q[5]), "kg_m3": float(q[6]), "p": W(q[7][0], 0.0, q[7][1])})
	out.append({"room": "und.forge", "good": "charcoal", "in": "bin", "n": 1, "kg": 1150.0, "cap_kg": 1900.0, "cap_m3": 7.6, "kg_m3": 250.0, "p": W(-25.9, 0.0, 64.0)})
	return out


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(W(-7.5, -60.0, -60.0), W(14.35, 60.0, 22.9)), Kit.span(W(-27.4, -60.0, -60.0), W(-7.5, 60.0, 40.0)), Kit.span(W(-80.0, -60.0, -60.0), W(-27.4, 60.0, 40.0)), Kit.span(W(2.0, -60.0, 60.7), W(60.0, 60.0, 120.0)), Kit.span(W(-60.0, -60.0, 40.0), W(2.0, 60.0, 120.0)), Kit.span(W(-27.4, -60.0, -60.0), W(60.0, 60.0, 61.9))]      # (the cistern, the lane, the vats, the store, the forge, and what is left is the Charity)
	var m: Object = z.get("mats")
	var host: Node = z.get("host")
	var sp: Dictionary = z.get("spec")
	sp["amb"] = 0.045
	sp["ambc"] = Color(0.42, 0.50, 0.72)
	_cistern(z, k, m, host)
	_lane(z, k, m)
	_vats(z, k, m, host)
	Rooms.charity(z, k, m, host)
	Rooms.store(z, k, m, host)
	Rooms.forge(z, k, m, host)
	P.tags(k, NOTES)
	Beds.bounced(z, [
		{"a": W(-26.0, -8.2, -17.5), "b": W(14.2, 11.9, 22.7), "energy": 1.7, "once": true},      # the cistern, and the lane as far as the vats
		{"a": W(-48.6, -0.9, 11.7), "b": W(-26.0, 10.4, 34.3), "energy": 1.7, "once": true},      # the vats
		{"a": W(8.9, -0.4, 18.4), "b": W(30.6, 5.025, 61.8), "sub": VoxelGI.SUBDIV_256, "energy": 1.7, "once": true},      # the Charity
		{"a": W(5.55, -0.1, 61.0), "b": W(28.45, 5.625, 83.9), "energy": 1.7, "once": true},      # the store
		{"a": W(-28.45, -0.1, 61.0), "b": W(-5.55, 5.625, 83.9), "energy": 1.7, "once": true},      # the forge
	])
	var cold := Color(0.40, 0.50, 0.74)
	z.set_meta("airs", [
		{"box": AABB(W(-7.8, -3.0, -13.0), W(22.3, 16.0, 36.2)), "amb": 0.16, "ambc": Color(0.34, 0.46, 0.74), "fog": 9.0},
		{"box": AABB(W(-29.0, -1.0, 17.0), W(21.2, 6.0, 5.0)), "amb": 0.10, "ambc": cold, "fog": 6.0},
		{"box": AABB(W(-48.0, -1.0, 11.0), W(19.0, 14.0, 24.0)), "amb": 0.085, "ambc": cold, "fog": 7.0},
		{"box": AABB(W(9.0, -1.0, 18.0), W(14.5, 6.0, 43.5)), "amb": 0.20, "ambc": cold, "fog": 7.0},
		{"box": AABB(W(5.0, -1.0, 61.5), W(24.0, 8.0, 23.0)), "amb": 0.16, "ambc": cold, "fog": 7.0},
		{"box": AABB(W(-29.0, -1.0, 61.0), W(24.0, 10.0, 23.5)), "amb": 0.09, "ambc": cold, "fog": 12.0},
	])
	z.set_meta("start", [W(4.7, 0.02, 11.2), 6.0])
	z.set_meta("shut", func() -> bool: return _neighbours(z, host))


## who is drawn from where: the pillar's inside from its passage, the ninth spoke from round the ninth vat, the Comb from the gallery, the court from its two gates
static func _neighbours(z: Node3D, host: Node) -> bool:
	var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
	var sees: Array = []
	if p.x < -5.0 and p.x > -13.0 and p.z < -3.0:
		sees.append("kora")
	if p.x < -27.0 and p.z < 35.0:
		sees.append("deep")
		if p.y > 4.5 or (p.z > 28.0 and p.y > 2.5):
			sees.append("quarters")
	if p.z > 73.0 or p.z > 66.0 and absf(absf(p.x) - 17.0) < 3.0:
		sees.append("court")
	(z.get("spec") as Dictionary)["sees"] = sees
	return sees.is_empty()


# ------------------------------------------------------------------ small tools
## a strip along a path on a floor, w wide at height y: UV.x metres along it, UV.y 0..1 across (for a liquid)
static func ribbon(k: Kit, key: String, pts: PackedVector2Array, w0: float, w1: float, y: float) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var n := pts.size()
	var L := 0.0
	for j in range(1, n):
		L += pts[j].distance_to(pts[j - 1])
	var s := 0.0
	for j in n:
		var d0 := (pts[j] - pts[j - 1]).normalized() if j > 0 else (pts[1] - pts[0]).normalized()
		var d1 := (pts[j + 1] - pts[j]).normalized() if j < n - 1 else d0
		if j > 0:
			s += pts[j].distance_to(pts[j - 1])
		var d := (d0 + d1).normalized()
		var c := V(-d.y, d.x) * lerpf(w0, w1, s / L) * 0.5 / maxf(0.5, d.dot(d0))
		for q in 2:
			var at := pts[j] + c * (float(q) * 2.0 - 1.0)
			b.v.append(k.xf * W(at.x, y, at.y))
			b.n.append((k.xf.basis * Vector3.UP).normalized())
			var T := (k.xf.basis * W(d.x, 0, d.y)).normalized()
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(V(s, float(q)))
	for j in n - 1:
		var i := base + j * 2
		b.i.append_array(PackedInt32Array([i, i + 2, i + 3, i, i + 3, i + 1]))


## a gutter of lead laid on the floor along a path, and what runs in it
static func gutter(k: Kit, pts: PackedVector2Array, w0: float, w1: float, key: String, ends := true) -> void:
	ribbon(k, key, pts, w0, w1, 0.012)
	var n := pts.size()
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		var L := 0.0
		for j in range(1, n):
			L += pts[j].distance_to(pts[j - 1])
		var at := 0.0
		for j in n:
			var d0 := (pts[j] - pts[j - 1]).normalized() if j > 0 else (pts[1] - pts[0]).normalized()
			var d1 := (pts[j + 1] - pts[j]).normalized() if j < n - 1 else d0
			if j > 0:
				at += pts[j].distance_to(pts[j - 1])
			var d := (d0 + d1).normalized()
			var c := V(-d.y, d.x) / maxf(0.5, d.dot(d0))
			var hw := lerpf(w0, w1, at / L) * 0.5
			var row := PackedVector3Array()
			for q: Array in ([[-0.024, 0.0], [-0.016, 0.020], [-0.006, 0.023], [0.002, 0.006]] if s < 0.0 else [[-0.002, 0.006], [0.006, 0.023], [0.016, 0.020], [0.024, 0.0]]):
				var o := c * (s * hw + float(q[0]))
				row.append(W(pts[j].x + o.x, float(q[1]), pts[j].y + o.y))
			rows.append(row)
		k.sheet("lead", rows, false, 1.0)


static func _round(pts: Array, rad: float, n := 4) -> PackedVector2Array:
	var a := PackedVector3Array()
	for p: Vector2 in pts:
		a.append(W(p.x, 0, p.y))
	var out := PackedVector2Array()
	for p: Vector3 in Kit.bend(a, rad, n):
		out.append(V(p.x, p.z))
	return out


## a card on a floor or a wall whose UV is in metres from its middle (a stain)
static func card(k: Kit, key: String, x: Transform3D, hw: float, y0: float, y1: float) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var f := k.xf * x
	for q: Array in [[-hw, y0], [hw, y0], [hw, y1], [-hw, y1]]:
		b.v.append(f * W(q[0], q[1], 0))
		b.n.append(f.basis.z.normalized())
		b.t.append_array(PackedFloat32Array([f.basis.x.x, f.basis.x.y, f.basis.x.z, 1.0]))
		b.u.append(V(q[0], q[1]))
	b.i.append_array(PackedInt32Array([base, base + 3, base + 2, base, base + 2, base + 1]))


static func flat_at(p: Vector3) -> Transform3D:      # (lying on a floor, its own y to the north)
	return Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), p)


## planks across a walk: from x0 to x1, z0 to z1, their tops at y
static func _deck(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float, key := "n.plank") -> void:
	var n := int((z1 - z0) / 0.205)
	var d := (z1 - z0) / n
	for j in n:
		var t := 0.045
		var dy := 0.008 * (h1(j, int(x0 * 7.0)) - 0.5)
		var ox := 0.05 * (h1(j, 3) - 0.5)
		k.bx(key if h1(j, 91) < 0.86 else "n.pale", x0 - 0.02 + ox, y - t + dy, z0 + d * j + 0.006, x1 + 0.02 + ox, y + dy, z0 + d * (j + 1) - 0.006, 0.004, "b")
	for x: float in [x0 + 0.16, x1 - 0.16]:
		k.bx("n.tar", x - 0.06, y - 0.19, z0, x + 0.06, y - 0.046, z1, 0.0, "t")


# ------------------------------------------------------------------ the cistern
static func _vy(x0: float, x1: float, x: float) -> float:
	return 8.3 + 2.2 * (1.0 - pow(clampf(absf((x - (x0 + x1) * 0.5) / ((x1 - x0) * 0.5)), 0.0, 1.0), 1.7))


static func _col(k: Kit, j: int) -> String:
	var nm := "cis_col%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var H := 5.8
	p.bx("n.cut", -0.475, H - 0.24, -0.475, 0.475, H, 0.475, 0.02)
	var oct := func(r: float) -> PackedVector2Array: return BnPlan.ngon(8, r / cos(PI / 8.0), PI / 8.0)
	match j:
		0, 8:      # a mosque's: a fluted shaft, a belt of leaves, a lotus for a head
			var key := "n.stone" if j == 0 else "n.bas.b"
			p.lathe(key, PackedVector2Array([V(0.47, 0.0), V(0.47, 0.30), V(0.40, 0.36), V(0.44, 0.44), V(0.36, 0.52)]), 28)
			var rows: Array = []
			for r in 7:
				var t := r / 6.0
				var row := PackedVector3Array()
				for c in 97:
					var a := TAU * c / 96.0
					var rr := lerpf(0.355, 0.29, t) - 0.022 * pow(absf(sin(a * 8.0)), 3.0)
					row.append(W(cos(a) * rr, lerpf(0.52, 4.72, t), sin(a) * rr))
				rows.append(row)
			p.sheet(key, rows, true, -1.0)
			p.lathe(key, PackedVector2Array([V(0.29, 4.70), V(0.35, 4.75), V(0.35, 4.82), V(0.29, 4.87), V(0.34, 5.0), V(0.47, 5.26), V(0.48, 5.42), V(0.42, 5.52), V(0.42, 5.57)]), 28)
			for c in 12:
				p.push(Kit.radial(TAU * c / 12.0))
				p.tube(key, PackedVector3Array([W(0.31, 4.92, 0), W(0.40, 5.08, 0), W(0.50, 5.28, 0), W(0.53, 5.42, 0), W(0.50, 5.50, 0)]), [0.030, 0.050, 0.060, 0.040, 0.016], 7, true)
				p.pop()
		1:      # a well house's: eight sides, banded
			p.taper("n.bas", oct.call(0.46), 0.0, oct.call(0.46), 0.42, {})
			p.taper("n.bas", oct.call(0.34), 0.42, oct.call(0.31), 5.10, {})
			for y: float in [1.35, 1.52, 3.05, 4.62]:
				p.taper("n.bas.b", oct.call(0.375), y, oct.call(0.375), y + 0.10, {"bot": true})
			p.taper("n.bas", oct.call(0.32), 5.10, oct.call(0.47), 5.56, {"bot": true})
		2:      # a hill monastery's: square, notched, with its two bows of wood in stone
			p.prism("n.stone", Kit.cruci(0.30, 0.30, 2, 0.05), 0.34, 4.86)
			p.bx("n.stone", -0.42, 0.0, -0.42, 0.42, 0.34, 0.42, 0.03)
			for q: Array in [[4.86, 0.46, 0.18], [5.04, 0.66, 0.22], [5.30, 0.92, 0.26]]:
				var y: float = q[0]
				var L: float = q[1]
				var h: float = q[2]
				O.slab(p, "n.stone", PackedVector2Array([V(-L, y + h), V(-L, y + h * 0.55), V(-L * 0.82, y + h * 0.18), V(-L * 0.55, y), V(L * 0.55, y), V(L * 0.82, y + h * 0.18), V(L, y + h * 0.55), V(L, y + h)]), -0.24, 0.24)
		3:      # a bath's: a rope of five strands
			p.lathe("n.cut", PackedVector2Array([V(0.46, 0.0), V(0.46, 0.22), V(0.38, 0.34), V(0.38, 0.42)]), 28)
			var rows: Array = []
			for r in 49:
				var y := lerpf(0.42, 5.02, r / 48.0)
				var row := PackedVector3Array()
				for c in 61:
					var a := TAU * c / 60.0
					var rr := 0.285 + 0.060 * pow(absf(cos(2.5 * (a - y * 1.25))), 0.6)
					row.append(W(cos(a) * rr, y, sin(a) * rr))
				rows.append(row)
			p.sheet("n.bas.b", rows, true, -1.0)
			p.lathe("n.cut", PackedVector2Array([V(0.36, 5.02), V(0.40, 5.08), V(0.36, 5.16), V(0.46, 5.40), V(0.46, 5.57)]), 28)
		4:      # two drums that never met before, and an iron collar where they had to
			p.lathe("n.stone", PackedVector2Array([V(0.45, 0.0), V(0.45, 0.18), V(0.38, 0.24), V(0.36, 2.94)]), 26)
			p.lathe("n.iron", PackedVector2Array([V(0.37, 2.78), V(0.40, 2.80), V(0.40, 3.02), V(0.31, 3.05)]), 26)
			p.lathe("n.cut", PackedVector2Array([V(0.285, 3.02), V(0.270, 5.06), V(0.33, 5.12), V(0.29, 5.20), V(0.45, 5.46), V(0.45, 5.57)]), 26)
		5:      # four thin ones in place of one
			for c in 4:
				var q := V(cos(PI * (0.25 + 0.5 * c)), sin(PI * (0.25 + 0.5 * c))) * 0.24
				p.lathe_at("n.bas.b", q, PackedVector2Array([V(0.20, 0.26), V(0.15, 0.34), V(0.15, 2.70), V(0.185, 2.76), V(0.15, 2.82), V(0.145, 5.04), V(0.21, 5.24), V(0.21, 5.30)]), 16)
			p.bx("n.stone", -0.44, 0.0, -0.44, 0.44, 0.27, 0.44, 0.03)
			p.bx("n.stone", -0.44, 5.28, -0.44, 0.44, 5.57, 0.44, 0.03)
		6:      # a palace's: a thin shaft and a head like a comb of bees
			p.taper("n.cut", oct.call(0.44), 0.0, oct.call(0.40), 0.30, {})
			p.lathe("n.stone", PackedVector2Array([V(0.27, 0.30), V(0.25, 4.56)]), 24)
			for r in 5:
				var s := 0.27 + 0.052 * r
				p.taper("n.stone", BnPlan.ngon(8, s, PI / 8.0 * (r % 2)), 4.54 + 0.205 * r, BnPlan.ngon(8, s + 0.050, PI / 8.0 * (r % 2)), 4.54 + 0.205 * (r + 1), {"bot": true})
		7:      # a pier of brick and stone in turn, out of somebody's customs house
			for r in 13:
				var a := r % 2 == 0
				var s := 0.40 if a else 0.385
				p.bx("n.ox" if a else "n.bas.b", -s, 0.43 * r, -s, s, 0.43 * (r + 1), s, 0.012, "b")
	return nm


static func _cistern(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	const X0 := -6.6
	const X1 := 13.4
	const Z0 := -12.0
	const Z1 := 22.0
	k.sol_floor(rect(X0, Z0, X1, Z1), BED)
	k.flat("water.well", rect(-5.4, Z0, X1, 18.8), WATER)
	k.flat("water.well", rect(X0, Z0, -5.4, -7.9), WATER)      # (round the end of the ledge)
	# the four walls
	k.wall("n.stone", V(X0, Z0), V(X0, Z1), 1.2, BED, 10.6, [{"s": 19.7 - Z0, "w": 1.4, "h": 2.3, "y": 0.0}, {"s": -6.85 - Z0, "w": 0.97, "h": 2.11, "y": 0.0}], {"at": V(3, 5), "revkey": "n.cut", "sillkey": "n.flag"})
	k.wall("n.stone", V(X1, Z0), V(X1, Z1), 1.2, BED, 10.6, [{"s": 20.4 - Z0, "w": 1.4, "h": 2.3, "y": 0.0}], {"at": V(3, 5), "revkey": "n.cut", "sillkey": "n.flag"})
	k.wall("n.stone", V(X0, Z1), V(X1, Z1), 1.2, BED, 10.6, [{"s": -3.0 - X0, "w": 0.95, "h": 1.12, "y": 0.0, "shut": true}], {"at": V(3, 5), "revkey": "n.cut", "sillkey": "n.flag"})
	if not k.has_part("blindquay"):      # (the quay's fire throws the shadows of the columns and of nothing else: a board inside each of the two walls beside it, or it lights the cells behind them)
		var bl := k.part("blindquay", 0.0)
		bl.bx("n.tar", X0 - 0.6, BED, Z1 + 1.05, X1 + 0.6, 10.4, Z1 + 1.11, 0.0)
		for q: Array in [[X1 + 0.6, 4.0, 19.68, BED], [X1 + 0.6, 19.68, 21.12, 2.33], [X1 + 0.6, 21.12, Z1 + 1.05, BED]]:
			bl.bx("n.tar", float(q[0]) - 0.03, q[3], q[1], float(q[0]) + 0.03, 10.4, q[2], 0.0)
		k.stands("blindquay")
		k.put("blindquay", Transform3D.IDENTITY)
	k.wall("n.stone", V(X0, Z0), V(X1, Z0), 1.2, BED, 10.6, [{"s": 5.9 - X0, "w": 6.4, "h": 5.6, "y": BED, "head": "lancet", "rise": 2.8, "n": 24, "even": true, "shut": true, "deep": 0.62, "fill": "lime.old", "fill_d": 0.60, "metres": true, "nosill": true}], {"at": V(3, 5), "revkey": "n.cut", "orders": 1, "od": 0.16, "os": 0.18})
	k.push(k.at(W(5.9, 0.0, Z0)))
	Vous.ring(k, "n.bas.b", 6.70, 1.72, 2.83, {"n": 13, "t": 0.42, "z0": -0.06, "z1": 0.05, "key": 0.10, "imposts": "n.bas.b", "seed": 3})
	k.pop()
	const TA := WATER - 0.03      # (where the water has stood)
	const TB := WATER + 1.12
	_tide(k, W(X0 + 0.004, TA, 18.6), W(X0 + 0.004, TA, Z0), W(X0 + 0.004, TB, Z0), W(X0 + 0.004, TB, 18.6), Vector3.RIGHT, 0.0)
	_tide(k, W(X1 - 0.004, TA, Z0), W(X1 - 0.004, TA, 18.6), W(X1 - 0.004, TB, 18.6), W(X1 - 0.004, TB, Z0), Vector3.LEFT, 40.0)
	_tide(k, W(X0, TA, Z0 + 0.004), W(2.50, TA, Z0 + 0.004), W(2.50, TB, Z0 + 0.004), W(X0, TB, Z0 + 0.004), Vector3.BACK, 80.0)
	# the nine, the arches on them, four vaults
	for j in COLS.size():
		var c: Array = COLS[j]
		if j == 8:
			k.put(_col(k, j), Transform3D(Basis(Vector3.BACK, PI), W(c[0], BED + 5.8, c[1])))
		else:
			k.put(_col(k, j), k.at(W(c[0], BED, c[1]), PI * 0.5 if j == 2 else 0.0))
		k.sol_cyl(W(c[0], BED, c[1]), 0.42, 5.8)
	for x: float in [-1.6, 3.4, 8.4]:
		for j in 4:
			var a: float = [Z0, -3.5, 5.0, 13.5][j]
			Vous.rib(k, "n.cut", V(x, a), V(x, a + 8.5), 0.72, 8.32, 7.46, 4.6, 3.30, {"n": 13, "t": 0.42, "ring": "n.bas.b", "mortar": "n.dry", "seed": j + int(x)})
		if x < 0.0:
			k.bx("n.cut", x - 0.45, BED, Z0, x + 0.45, 4.6, Z0 + 0.52, 0.03, "nb")
			k.sol_box(x - 0.45, BED, Z0, x + 0.45, 4.6, Z0 + 0.52)
		elif x < 8.0:      # (over the wheel it is carried; and the third stands on the tower's own foot)
			for q in 4:
				k.bx("n.cut", x - 0.45, 3.96 + 0.16 * q, Z0, x + 0.45, 4.12 + 0.16 * q, Z0 + 0.13 + 0.13 * q, 0.03, "n")
		k.bx("n.cut", x - 0.45, 0.0, Z1 - 0.52, x + 0.45, 4.6, Z1, 0.03, "sb")
		k.sol_box(x - 0.45, 0.0, Z1 - 0.52, x + 0.45, 4.6, Z1)
	_piers(z, k)
	for j in 4:
		var x0: float = X0 + 5.0 * j
		var x1 := x0 + 5.0
		var mid := x0 + 2.5
		for half in 2:
			var a := x0 if half == 0 else mid
			var b := mid if half == 0 else x1
			var pieces: Array = [[Z0, Z1, a, b]]
			if j == 1 and half == 0:      # (they cut their hole through it afterwards)
				pieces = [[Z0, TRAP.position.y, a, b], [TRAP.position.y, TRAP.end.y, a, TRAP.position.x], [TRAP.end.y, Z1, a, b]]
			for q: Array in pieces:
				var rows: Array = []
				var nz := maxi(2, int((float(q[1]) - float(q[0])) / 3.0) + 1)
				for r in nz:
					var row := PackedVector3Array()
					for c in 11:
						var x := lerpf(q[2], q[3], c / 10.0)
						row.append(W(x, _vy(x0, x1, x), lerpf(q[0], q[1], float(r) / (nz - 1))))
					rows.append(row)
				k.sheet("n.stone", rows, false, 1.0)
	# the well of the trap, from the vault up to the temple's floor
	var tx0 := TRAP.position.x
	var tx1 := TRAP.end.x
	for s: float in [-1.0, 1.0]:
		var zz := TRAP.position.y if s < 0.0 else TRAP.end.y
		var pts := PackedVector3Array()
		for c in 7:
			var x := lerpf(tx0, tx1, c / 6.0)
			pts.append(W(x, _vy(-1.6, 3.4, x), zz))
		pts.append(W(tx1, 12.0, zz))
		pts.append(W(tx0, 12.0, zz))
		if s > 0.0:
			pts.reverse()
		k.face("n.dry", pts, W(0, 0, -s))
	k.quad("n.dry", W(tx0, _vy(-1.6, 3.4, tx0), TRAP.position.y), W(tx0, _vy(-1.6, 3.4, tx0), TRAP.end.y), W(tx0, 12.0, TRAP.end.y), W(tx0, 12.0, TRAP.position.y), Vector3.RIGHT)
	k.quad("n.dry", W(tx1, _vy(-1.6, 3.4, tx1), TRAP.position.y), W(tx1, _vy(-1.6, 3.4, tx1), TRAP.end.y), W(tx1, 12.0, TRAP.end.y), W(tx1, 12.0, TRAP.position.y), Vector3.LEFT)
	for q: Array in [[tx0, TRAP.position.y, tx1, TRAP.position.y + 0.035], [tx0, TRAP.end.y - 0.035, tx1, TRAP.end.y], [tx0, TRAP.position.y, tx0 + 0.035, TRAP.end.y], [tx1 - 0.035, TRAP.position.y, tx1, TRAP.end.y]]:
		k.flat("g.crimson", rect(q[0], q[1], q[2], q[3]), 11.98, false)      # what comes round its edges when it is shut
	# where one stands: the quay, the ledge along the west wall
	k.flat("flag.wet", rect(X0, 18.6, X1, Z1), 0.0)
	k.flat("flag.wet", rect(X0, -8.0, -5.2, 18.6), 0.0)
	k.sol_box(X0, BED, 18.6, X1, 0.0, Z1)
	k.sol_box(X0, BED, -8.0, -5.2, 0.0, 18.6)
	k.bx("n.cut", -5.2, BED, 18.6, X1, -0.15, 18.9, 0.0, "tbs")
	k.bx("n.cut", -5.5, BED, -8.0, -5.2, -0.15, 18.6, 0.0, "tbw")
	k.bx("n.cut", X0, BED, -8.0, -5.2, -0.15, -7.7, 0.0, "tbs")
	k.bx("n.bas.b", -5.22, -0.16, 18.50, 9.40, 0.010, 18.86, 0.022, "b")
	k.bx("n.bas.b", 11.0, -0.16, 18.50, X1, 0.010, 18.86, 0.022, "b")
	k.bx("n.bas.b", -5.46, -0.16, -8.08, -5.10, 0.010, 18.52, 0.022, "b")
	k.bx("n.bas.b", X0, -0.16, -8.08, -5.44, 0.010, -7.74, 0.022, "b")
	# Eight steps go down into it before the quay, broad ones, as at a river. Two of them are dry, and on the lower one they stand to fill their buckets; three or four more one sees (bn_well.gdshader has them),
	# and after that one feels for the next with one's foot. They end under the pier, where nobody looks
	for i in 2:
		for j in 7:
			var a := -5.2 + 10.0 * j / 7.0
			k.bx("flag.wet", a + 0.004, BED, 18.6 - GO * (i + 1), a + 10.0 / 7.0 - 0.004, -0.15 * (i + 1) - 0.007 * h1(j * 3 + i, 151), 18.6 - GO * i, 0.022, "bs")
	k.sol_hull(PackedVector3Array([W(-5.2, BED, 18.6 - 7.5 * GO), W(4.8, BED, 18.6 - 7.5 * GO), W(-5.2, BED, 18.6 + GO), W(4.8, BED, 18.6 + GO), W(-5.2, 0.0, 18.6 + GO), W(4.8, 0.0, 18.6 + GO), W(-5.2, 0.0, 18.6), W(4.8, 0.0, 18.6)]))
	# and by them, on a crook, a lamp to fill one's bucket by
	k.tube("n.tar", Kit.bend(PackedVector3Array([W(-1.6, 0.0, 18.92), W(-1.6, 2.22, 18.92), W(-1.6, 2.22, 18.36)]), 0.12, 4), [0.030, 0.027, 0.025, 0.023, 0.021, 0.019, 0.016], 7, true)
	k.lathe_at("n.bas.b", V(-1.6, 18.92), PackedVector2Array([V(0.13, 0.0), V(0.12, 0.09), V(0.05, 0.12), V(0.0, 0.12)]), 14)
	k.sol_cyl(W(-1.6, 0.0, 18.92), 0.13, 2.2)
	k.put(O.lantern(k, 0.20, 0.14, 0.30, "p.oil"), k.at(W(-1.6, 2.21, 18.36)))
	z.call("omni", W(-1.6, 1.80, 18.36), WARM, 1.6, 6.0, {"fog": 0.25, "spec": 0.15, "att": 1.0, "nogi": true, "name": "Steps"})
	# the stair out of the water
	k.push(Transform3D(Basis(Vector3.UP, PI), W(10.2, 0, 16.5)))
	k.stair("n.cut", 0.0, BED, 0.0, 1.6, 1.2 / 7.0, 0.30, 7, {})
	k.pop()
	for x: float in [9.28, 11.12]:      # (its cheeks stand as high as a knee: nobody walks along them, and off)
		k.bx("n.cut", x - 0.12, BED, 16.2, x + 0.12, 0.42, 18.66, 0.02, "b")
		k.bx("n.bas.b", x - 0.15, 0.42, 16.17, x + 0.15, 0.49, 18.69, 0.016)
		k.sol_box(x - 0.15, BED, 16.2, x + 0.15, 0.49, 18.66)
	# the pier, the stage, the plank
	_deck(k, 4.1, 11.6, 5.5, 18.52, 0.0)
	_deck(k, 3.7, 9.2, 6.1, 11.6, 0.0)
	k.sol_box(4.1, -0.24, 11.6, 5.5, 0.0, 18.6)
	k.sol_box(3.7, -0.24, 9.2, 6.1, 0.0, 11.6)
	for q: Array in [[4.02, 12.6], [5.58, 12.6], [4.02, 15.0], [5.58, 15.0], [4.02, 17.4], [5.58, 17.4], [3.62, 9.3], [6.18, 9.3], [6.18, 11.5]]:
		k.lathe_at("n.tar", V(q[0], q[1]), PackedVector2Array([V(0.095, BED), V(0.085, 0.42), V(0.085, 0.42), V(0.07, 0.47), V(0.0, 0.48)]), 12)
		k.sol_cyl(W(q[0], BED, q[1]), 0.09, 1.66)
		k.lathe_at("n.rope", V(q[0], q[1]), PackedVector2Array([V(0.098, 0.20), V(0.112, 0.215), V(0.098, 0.23), V(0.112, 0.245), V(0.098, 0.26)]), 12)
	var foot := W(-0.3, BED, 7.95)
	var head := W(4.1, 0.0, 10.15)
	var run := (head - foot)
	var side := W(-run.z, 0, run.x).normalized() * 0.55
	var dn := W(0, -0.06, 0)
	k.quad("n.pale", foot - side, foot + side, head + side, head - side, run.cross(side).normalized() * signf(run.cross(side).y))
	for s: float in [-1.0, 1.0]:
		k.quad("n.pale", foot + side * s + dn, foot + side * s, head + side * s, head + side * s + dn, side.normalized() * s)
	k.sol_hull(PackedVector3Array([foot - side, foot + side, head - side, head + side, foot - side + W(0, -0.2, 0), foot + side + W(0, -0.2, 0), head - side + W(0, -0.2, 0), head + side + W(0, -0.2, 0)]))
	var up := (run.normalized().cross(side.normalized()) * -1.0) if run.cross(side).y < 0.0 else run.normalized().cross(side.normalized())
	for j in 11:
		var c := foot.lerp(head, (j + 0.7) / 11.6)
		k.push(Transform3D(Basis(side.normalized(), up, side.normalized().cross(up)), c))
		k.bx("n.beam", -0.50, 0.0, -0.022, 0.50, 0.030, 0.022, 0.006, "b")
		k.pop()
	k.put(P.tag(k), Transform3D(Basis(Vector3.UP, 1.1), head.lerp(foot, 0.10) + side * 1.02 + W(0, 0.02, 0)))
	_wheel(z, k, host)
	_quay(z, k, m, host)
	_behind(z, k, host)
	_trap(z, k, m, host)
	# lamps
	k.push(k.at(W(5.9, 0.0, -12.28)))      # a basket of fire behind the wheel: it is what one walks towards
	k.bx("n.bas", -0.34, BED, -0.24, 0.34, -0.10, 0.24, 0.02, "b")
	k.lathe("n.iron", PackedVector2Array([V(0.05, -0.10), V(0.05, 0.16), V(0.17, 0.22), V(0.20, 0.36), V(0.18, 0.36), V(0.155, 0.25), V(0.0, 0.22)]), 14)
	k.lathe("g.ember", PackedVector2Array([V(0.165, 0.30), V(0.08, 0.36), V(0.0, 0.37)]), 12)
	for q: Array in [[0.0, 0.0, 0.8], [0.06, 0.04, 0.6], [-0.07, 0.03, 0.55]]:
		k.put(O.flame(k, 0.17, 0.55, "flame.b"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2])), W(q[0], 0.30, q[1])))
	k.pop()
	z.call("omni", W(5.9, 0.95, -12.22), FIRE, 9.5, 30.0, {"shadow": true, "cube": true, "fog": 0.28, "spec": 0.16, "size": 0.05, "att": 1.0, "far": 30.0})
	k.put(O.lantern(k, 0.28, 0.17, 0.36, "p.oil"), k.at(W(6.02, 2.42, 11.5)))
	k.tube("n.tar", Kit.bend(PackedVector3Array([W(6.18, 0.40, 11.5), W(6.18, 2.44, 11.5), W(5.90, 2.44, 11.5)]), 0.10, 4), 0.028, 7, true)
	z.call("omni", W(6.02, 1.92, 11.5), WARM, 2.6, 10.0, {"fog": 0.3, "spec": 0.25, "att": 1.0})
	k.put(O.lantern(k, 0.20, 0.17, 0.36, "p.oil"), k.at(W(-5.9, 2.80, 21.55)))
	k.tube("n.iron", PackedVector3Array([W(-5.9, 2.80, 22.0), W(-5.9, 2.80, 21.50)]), 0.014, 6, true)
	z.call("omni", W(-5.9, 2.06, 21.36), WARM, 2.9, 10.5, {"fog": 0.3, "spec": 0.2, "att": 1.0, "shadow": true, "size": 0.02})
	k.put(O.lantern(k, 0.16, 0.14, 0.30, "p.oil"), k.at(W(-6.30, 2.30, -4.2)))
	k.tube("n.iron", PackedVector3Array([W(-6.6, 2.30, -4.2), W(-6.24, 2.30, -4.2)]), 0.012, 6, true)
	z.call("omni", W(-6.08, 1.70, -4.2), WARM, 2.0, 8.5, {"fog": 0.3, "spec": 0.2, "att": 1.0, "shadow": true, "size": 0.02})
	k.put(O.lantern(k, 0.10, 0.17, 0.36, "p.oil"), k.at(W(-4.05, 2.50, 9.25)))      # and one on eight metres of rope, which somebody comes and fills from the bowl
	k.tube("n.ropek", PackedVector3Array([W(-4.05, 10.50, 9.25), W(-4.05, 2.49, 9.25)]), 0.010, 6)
	# what the water throws back up into the vaults of the dark side: without it the arches end in nothing
	z.call("omni", W(-2.6, 3.3, 15.2), Color(1.0, 0.80, 0.56), 0.95, 9.5, {"fog": 0.0, "spec": 0.0, "att": 0.7})
	z.call("omni", W(-3.0, 3.3, 2.6), Color(1.0, 0.80, 0.56), 0.6, 8.5, {"fog": 0.0, "spec": 0.0, "att": 0.7})
	z.call("omni", W(-4.05, 1.86, 9.25), WARM, 2.6, 9.0, {"fog": 0.3, "spec": 0.15, "att": 1.0, "shadow": true, "size": 0.02, "nogi": true})
	z.call("probe", W(3.4, 4.2, 5.0), W(20.4, 13.0, 34.4), {"off": W(1.2, -2.0, 6.0), "k": 0.7})
	z.call("dust", W(3.4, 3.0, 8.0), W(18.0, 5.0, 24.0), 160)


# ------------------------------------------------------------------ what the tower stands on
## The tower's four piers (bn_plan.gd, PIER_AT) go down through everything; two of them come through here, after the cistern was built and after the wheel was. Black, in courses, a
## foot that spreads under the water; the southern one shuts the way along the east wall, and has an arch for it; the northern one stands in the corner, and is
## narrower at the foot by what the wheel needs, with five courses that lean out over that
const COURSE := 0.437
## where water has stood: a, b its foot from left to right as one looks at it, c, d the same above. (It is measured from the water up)
static func _tide(k: Kit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, u0: float) -> void:
	var f: Variant = k.buf("tide")
	var base: int = f.v.size()
	var t := W(b.x - a.x, 0, b.z - a.z).normalized()
	var tt := (k.xf.basis * t).normalized()
	for p: Vector3 in [a, b, c, d]:
		f.v.append(k.xf * p)
		f.n.append((k.xf.basis * n).normalized())
		f.t.append_array(PackedFloat32Array([tt.x, tt.y, tt.z, 1.0]))
		f.u.append(V((p - a).dot(t) + u0, p.y - WATER))
	f.i.append_array(PackedInt32Array([base, base + 3, base + 2, base, base + 2, base + 1]))


static func _foot(y: float) -> float:
	return 0.20 * clampf(1.0 - (y - BED) / 3.2, 0.0, 1.0)


static func _piers(z: Node3D, k: Kit) -> void:
	const TOP := 10.6
	var none := func(_y: float) -> float: return 0.0
	var foot := func(y: float) -> float: return _foot(y)
	# the southern one: x 7.4 to 12.4, z 7.4 to 12.4, and the arch to the wall
	const X := 7.4
	const Z0 := 7.4
	const Z1 := 12.4
	const AX := 12.6      # the arch's middle, its springing, its height over that
	const AS := 1.10
	const AR := 0.62
	const AT := 0.36
	var p := k.part(k.stands("pier_se"), 0.0)      # (it stands in the light of the quay's fire)
	var ln := Vous.line(1.2, AS, AR, "lancet", 32)
	var arch := func(mid: float) -> Callable:      # (what of a course is open, or is behind the ring of stones)
		return func(ya: float, yb: float) -> Array:
			var y := (ya + yb) * 0.5
			if yb <= AS + 0.06:
				return [Vector2(mid - 0.6, mid + 0.6)]
			if y > AS + AR + AT * 0.5:
				return []
			var hw := 0.0
			for q: Vector2 in ln:
				if q.y > y - AT * 0.45 and q.x > hw:
					hw = q.x
			hw += AT * 0.5 if y < AS + AR else 0.0
			return [Vector2(mid - hw, mid + hw)]
	p.push(Transform3D(Basis.IDENTITY, W(X, 0, Z1)))
	Vous.courses(p, "pier.black", 0.0, 6.0, BED, TOP, {"h": COURSE, "out": foot, "quoin0": 0, "cut": arch.call(AX - X), "seed": 100, "wet": "n.bas", "wet_y": 0.0})
	Vous.quoins(p, "pier.black", BED, TOP, {"h": COURSE, "out": foot, "wet": "n.bas", "wet_y": 0.0})
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(X, 0, Z0)))
	Vous.courses(p, "pier.black", 0.0, Z1 - Z0, BED, TOP, {"h": COURSE, "out": foot, "quoin0": 0, "quoin1": 1, "seed": 1100, "wet": "n.bas", "wet_y": 0.0})
	Vous.quoins(p, "pier.black", BED, TOP, {"h": COURSE, "out": foot, "wet": "n.bas", "wet_y": 0.0})
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, PI), W(13.4, 0, Z0)))
	Vous.courses(p, "pier.black", 0.0, 6.0, BED, TOP, {"h": COURSE, "out": foot, "quoin1": 1, "cut": arch.call(13.4 - AX), "seed": 2100, "wet": "n.bas", "wet_y": 0.0})
	p.pop()
	p.taper("n.bas", rect(X - 0.17, Z0 - 0.17, 11.97, Z1 + 0.17), BED, rect(X + 0.03, Z0 + 0.03, 11.97, Z1 - 0.03), BED + 3.2, {"top": false})      # (what is behind the joints)
	p.bx("n.bas", X + 0.03, BED + 3.2, Z0 + 0.03, 11.97, TOP, Z1 - 0.03, 0.0, "tbe")
	p.bx("n.bas", 11.97, AS + AR + 0.06, Z0 + 0.03, 13.4, TOP, Z1 - 0.03, 0.0, "tbew")
	for s: float in [0.0, 1.0]:      # the arch, at both its ends
		p.push(Transform3D(Basis(Vector3.UP, PI * s), W(AX, 0, Z1 if s < 0.5 else Z0)))
		Vous.ring(p, "n.bas.b", 1.2, AS, AR, {"n": 9, "t": AT, "z0": -0.30, "z1": 0.10, "key": 0.06, "seed": 60 + int(s)})
		p.pop()
	var za := Z0 - 0.08
	var zb := Z1 + 0.08
	p.quad("n.dry", W(12.0, BED, za), W(12.0, BED, zb), W(12.0, AS, zb), W(12.0, AS, za), Vector3.RIGHT)
	p.quad("n.dry", W(13.2, BED, za), W(13.2, BED, zb), W(13.2, AS, zb), W(13.2, AS, za), Vector3.LEFT)
	var rows: Array = []
	for r in 4:
		var row := PackedVector3Array()
		for q: Vector2 in ln:
			row.append(W(AX + q.x, q.y + 0.008, lerpf(za + 0.02, zb - 0.02, r / 3.0)))
		rows.append(row)
	p.sheet("n.dry", rows, false, 1.0)
	var hold := PackedVector3Array()      # an iron to tie a boat to
	for i in 21:
		hold.append(W(X - 0.155 - 0.02 * sin(TAU * i / 20.0), 0.62 + 0.085 * cos(TAU * i / 20.0), 10.9 + 0.085 * sin(TAU * i / 20.0)))
	p.tube("n.iron", hold, 0.011, 7)
	p.tube("n.iron", PackedVector3Array([W(X - 0.03, 0.71, 10.9), W(X - 0.17, 0.71, 10.9)]), 0.014, 7, true)
	k.put("pier_se", Transform3D.IDENTITY)
	var hull := PackedVector3Array()
	for q: Array in [[BED, 0.2], [BED + 3.2, 0.0]]:
		for c: Vector2 in rect(X - float(q[1]), Z0 - float(q[1]), 12.0, Z1 + float(q[1])):
			hull.append(W(c.x, q[0], c.y))
	k.sol_hull(hull)
	k.sol_box(X, BED + 3.2, Z0, 12.0, TOP, Z1)
	k.sol_box(12.0, AS + 0.12, Z0, 13.4, TOP, Z1)
	k.sol_box(13.2, BED, Z0 - 0.1, 13.4, AS + 0.2, Z1 + 0.1)
	# the northern one: its foot from x 9.1, over the wheel from 7.4
	const XF := 9.1
	const NZ0 := -12.0
	const NZ := -7.4
	const Y1 := BED + COURSE * 8.0
	const Y2 := BED + COURSE * 12.0
	p = k.part(k.stands("pier_ne"), 0.0)
	p.push(Transform3D(Basis.IDENTITY, W(XF, 0, NZ)))
	Vous.courses(p, "pier.black", 0.0, 13.4 - XF, BED, Y1, {"h": COURSE, "out": foot, "quoin0": 0, "seed": 3100, "wet": "n.bas", "wet_y": 0.0})
	Vous.quoins(p, "pier.black", BED, Y1, {"h": COURSE, "out": foot, "out1": none, "wet": "n.bas", "wet_y": 0.0})
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(XF, 0, NZ0)))
	Vous.courses(p, "pier.black", 0.0, NZ - NZ0, BED, Y1, {"h": COURSE, "quoin1": 1, "seed": 4100, "wet": "n.bas", "wet_y": 0.0})
	p.pop()
	for c in 4:      # the courses that lean out
		var xw := lerpf(XF, X, (c + 1) / 5.0)
		var ya := Y1 + COURSE * c
		p.push(Transform3D(Basis.IDENTITY, W(0, 0, NZ)))
		Vous.courses(p, "pier.black", xw + 0.95, 13.4, ya, ya + COURSE, {"h": COURSE, "out": foot, "seed": 5100 + 40 * c})
		p.pop()
		var zz := NZ
		for j in 4:
			var w := (NZ - NZ0) / 4.0 + 0.16 * (h1(c * 5 + j, 61) - 0.5) if j < 3 else zz - NZ0
			p.bx("pier.black", xw - 0.012 * h1(c * 5 + j, 62), ya + 0.005, zz - w + 0.005, xw + 0.95, ya + COURSE - 0.005, zz - 0.005 + (0.016 if j == 0 else 0.0), 0.035)
			zz -= w
	p.push(Transform3D(Basis.IDENTITY, W(X, 0, NZ)))
	Vous.courses(p, "pier.black", 0.0, 6.0, Y2, TOP, {"h": COURSE, "quoin0": 0, "seed": 6100})
	Vous.quoins(p, "pier.black", Y2, TOP, {"h": COURSE})
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(X, 0, NZ0)))
	Vous.courses(p, "pier.black", 0.0, NZ - NZ0, Y2, TOP, {"h": COURSE, "quoin1": 1, "seed": 7100, "deep": 0.5})
	p.pop()
	p.bx("n.bas", X + 0.04, Y2 + 0.012, NZ0, X + 0.5, Y2 + 0.03, NZ - 0.04, 0.0, "tnsew")      # (its underside)
	p.taper("n.bas", rect(XF + 0.03, NZ0, 13.4, NZ + 0.17), BED, rect(XF + 0.03, NZ0, 13.4, NZ - 0.03), BED + 3.2, {"top": false})
	p.bx("n.bas", XF + 0.03, BED + 3.2, NZ0, 13.4, TOP, NZ - 0.03, 0.0, "tbne")
	p.bx("n.bas", X + 0.03, Y2 + 0.03, NZ0, XF + 0.03, TOP, NZ - 0.03, 0.0, "tnbe")
	k.put("pier_ne", Transform3D.IDENTITY)
	hull = PackedVector3Array()
	for q: Array in [[BED, 0.2], [BED + 3.2, 0.0]]:
		for c: Vector2 in rect(XF, NZ0, 13.4, NZ + float(q[1])):
			hull.append(W(c.x, q[0], c.y))
	k.sol_hull(hull)
	k.sol_box(XF, BED + 3.2, NZ0, 13.4, TOP, NZ)
	k.sol_box(X, Y1 + 0.2, NZ0, XF, TOP, NZ)
	const TA := WATER - 0.03      # (the water has stood at them too)
	const TB := WATER + 1.12
	var a0 := _foot(TA) + 0.021
	var a1 := _foot(TB) + 0.021
	_tide(k, W(X - a0, TA, Z0 - a0), W(X - a0, TA, Z1 + a0), W(X - a1, TB, Z1 + a1), W(X - a1, TB, Z0 - a1), Vector3.LEFT, 120.0)
	_tide(k, W(X - a0, TA, Z1 + a0), W(11.99, TA, Z1 + a0), W(11.99, TB, Z1 + a1), W(X - a1, TB, Z1 + a1), Vector3.BACK, 130.0)
	_tide(k, W(11.99, TA, Z0 - a0), W(X - a0, TA, Z0 - a0), W(X - a1, TB, Z0 - a1), W(11.99, TB, Z0 - a1), Vector3.FORWARD, 140.0)
	_tide(k, W(XF - 0.021, TA, NZ0), W(XF - 0.021, TA, NZ + a0), W(XF - 0.021, TB, NZ + a1), W(XF - 0.021, TB, NZ0), Vector3.LEFT, 150.0)
	_tide(k, W(XF - 0.021, TA, NZ + a0), W(13.4, TA, NZ + a0), W(13.4, TB, NZ + a1), W(XF - 0.021, TB, NZ + a1), Vector3.BACK, 160.0)
	# somebody rows out to the northern one and fills this: it would else be a black thing in the dark, eight paces high
	k.tube("n.iron", PackedVector3Array([W(10.55, 2.30, NZ - 0.02), W(10.55, 2.33, NZ + 0.20), W(10.55, 2.27, NZ + 0.40)]), 0.011, 6, true)
	k.put(Rooms._saucer(k), k.at(W(10.55, 2.27, NZ + 0.40)))
	k.put(O.flame(k, 0.020, 0.062), k.at(W(10.55, 2.27 - 0.375, NZ + 0.40)))
	z.call("omni", W(10.55, 1.99, NZ + 0.46), WARM, 1.0, 5.5, {"fog": 0.3, "spec": 0.12, "att": 1.0, "nogi": true})
	# and a lantern on the east wall between the two of them: neither of the fires gets there
	k.put(O.lantern(k, 0.16, 0.14, 0.30, "p.oil"), k.at(W(13.10, 2.30, 4.2)))
	k.tube("n.iron", PackedVector3Array([W(13.4, 2.30, 4.2), W(13.04, 2.30, 4.2)]), 0.012, 6, true)
	z.call("omni", W(12.88, 1.70, 4.2), WARM, 1.9, 8.5, {"fog": 0.3, "spec": 0.2, "att": 1.0, "shadow": true, "size": 0.02})


## the water wheel: it stands in the north bay with a lamp behind it, half of it under; one can push it on by an eighth
static func _wheel(z: Node3D, k: Kit, host: Node) -> void:
	var c := W(5.9, WATER, -10.35)
	const R0 := 2.7
	for s: float in [-1.0, 1.0]:      # what it turns in
		k.bx("n.cut", c.x - 0.34, BED, c.z + s * 0.72 - 0.20, c.x + 0.34, WATER - 0.12, c.z + s * 0.72 + 0.20, 0.03, "b")
		k.bx("n.tar", c.x - 0.22, WATER - 0.12, c.z + s * 0.72 - 0.12, c.x + 0.22, WATER + 0.16, c.z + s * 0.72 + 0.12, 0.03, "b")
	k.sol_box(c.x - 0.9, BED, c.z - 0.6, c.x + 0.9, 1.0, c.z + 0.6)
	k.sol_box(c.x - 2.6, BED, c.z - 0.35, c.x + 2.6, 0.9, c.z + 0.35)
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (its axle is a lathe's axis)
	q.lathe("n.tar", PackedVector2Array([V(0.0, -0.92), V(0.12, -0.92), V(0.12, -0.36), V(0.26, -0.34), V(0.26, 0.34), V(0.12, 0.36), V(0.12, 0.92), V(0.0, 0.92)]), 16)
	q.pop()
	for s: float in [-1.0, 1.0]:
		for j in 8:
			var a := TAU * j / 8.0
			q.push(Transform3D(Basis(Vector3.BACK, a), W(0, 0, s * 0.27)))
			q.bx("n.tar", 0.20, -0.055, -0.035, R0 - 0.04, 0.055, 0.035, 0.008, "ew")
			q.pop()
		for j in 24:      # the rim, in short felloes
			var a := TAU * (j + 0.5) / 24.0
			q.push(Transform3D(Basis(Vector3.BACK, a), W(0, 0, s * 0.27)))
			var w := R0 * tan(PI / 24.0) + 0.012
			q.bx("n.tar", R0 - 0.11, -w, -0.045, R0 + 0.05, w, 0.045, 0.008, "tb")
			q.pop()
	for j in 16:      # paddles, and a pot on every other one; the ninth pot is gone
		var a := TAU * (j + 0.5) / 16.0
		q.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		q.bx("n.beam", R0 - 0.34, -0.014, -0.30, R0 + 0.20, 0.014, 0.30, 0.004)
		if j % 2 == 0:
			q.push(Transform3D(Basis(Vector3.BACK, 0.25), W(R0 + 0.02, 0.05, 0.40)))
			q.lathe("n.bas.b", PackedVector2Array([V(0.0, -0.02), V(0.05, 0.0), V(0.095, 0.08), V(0.10, 0.15), V(0.06, 0.22), V(0.055, 0.25), V(0.075, 0.28), V(0.05, 0.26), V(0.045, 0.2)]), 12)
			q.tube("n.rope", PackedVector3Array([W(-0.09, 0.17, -0.10), W(0.0, 0.20, 0.10), W(0.09, 0.17, -0.10)]), 0.008, 5)
			q.pop()
		q.pop()
	var n: Node3D = z.call("mover", "WaterWheel", q, Transform3D(Basis.IDENTITY, c))
	var st := {"a": 0.0, "to": 0.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		if absf(float(st["to"]) - float(st["a"])) < 0.0005:
			return
		st["a"] = lerpf(float(st["a"]), float(st["to"]), 1.0 - exp(-dt * 1.3))
		n.transform = Transform3D(Basis(Vector3.BACK, float(st["a"])), c))
	z.call("use", W(5.9, 0.2, -9.6), "Push the wheel", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		st["to"] = float(st["to"]) + TAU / 8.0
		host.call("sound", "beam", z.transform * c, 0.9)
		if int(st["n"]) == 3:
			host.call("sound", "coin", z.transform * c, 0.5)
			host.call("give", "qud", 1)
			host.call("toast", "The third pot", "There is water in it, and a qud in the water. Somebody has wished for something, and it has gone round a good many times since.", 6.0)
		else:
			host.call("toast", "The wheel", ["It goes round by an eighth, and thinks about it, and stops.", "A pot comes up full, and empties itself where it came from.", "It lifts, and nothing is lifted. One understands why they kept it."][int(st["n"]) % 3], 5.0)
		return true, {"kind": "use", "reach": 2.4, "name": "A water wheel", "sub": "Eight spokes, and nothing through it"})


## what stands about on the quay: something dry for whoever comes out of the water, what they came out without, a boat, the crawl
static func _quay(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	var w := 3.5
	k.push(k.at(W(6.95, 0, 21.62)))      # a bench, eight folded blankets and one that has been used
	k.bx("n.pale", -w * 0.5, 0.40, -0.22, w * 0.5, 0.455, 0.22, 0.01)
	for x: float in [-1.45, 0.0, 1.45]:
		k.bx("n.pale", x - 0.04, 0.0, -0.19, x + 0.04, 0.40, 0.19, 0.008, "tb")
	k.sol_box(-w * 0.5, 0.0, -0.22, w * 0.5, 0.455, 0.22)
	if not k.has_part("fold"):
		var p := k.part("fold", 0.0)
		for j in 3:
			p.bx("c.wool", -0.165 + 0.004 * j, 0.034 * j, -0.15 + 0.005 * (j % 2), 0.165 - 0.003 * j, 0.034 * (j + 1), 0.15 - 0.004 * j, 0.014, "")
	for j in 8:
		k.put("fold", k.at(W(-1.52 + 0.385 * j, 0.456, 0.02 * (h1(j, 7) - 0.5)), 0.10 * (h1(j, 8) - 0.5)))
	k.put(Beds.jar(k, 0.11, 0.24, "n.bas.b", 0), k.at(W(1.60, 0.456, 0.02)))
	k.pop()
	var wet: Array = []      # the ninth, where it was dropped
	for r in 9:
		var row := PackedVector3Array()
		for c in 13:
			var x := (c / 12.0 - 0.5) * 1.1
			var zz := (r / 8.0 - 0.5) * 0.7
			row.append(W(4.4 + x + 0.05 * sin(zz * 9.0), 0.018 + 0.055 * maxf(0.0, sin(x * 11.0 + zz * 5.0)) * (1.0 - absf(x) * 1.2) + 0.03 * maxf(0.0, sin(zz * 14.0 + x * 3.0)), 21.35 + zz + 0.05 * sin(x * 8.0)))
		wet.append(row)
	k.sheet("c.wool", wet, false, -1.0)
	O.brazier(k, W(9.2, 0, 21.1), 0.30, 0.52)
	z.call("omni", W(9.2, 1.25, 20.9), FIRE, 5.6, 16.0, {"shadow": true, "fog": 0.3, "spec": 0.3, "att": 1.0, "casts": Kit.STANDS})
	# what they came out of the water without: single shoes, set in a row by somebody who minds
	for j in 9:
		k.push(k.at(W(-1.05 + 0.27 * j, 0.0, 21.72), 0.12 * (h1(j, 31) - 0.5)))
		if j < 8:
			P.shoe(k, j % 3, ["n.hide", "c.wool", "l.crimson", "n.hide", "c.sack", "l.gold", "n.hide", "c.blue"][j], "c.black")
		k.pop()
	# a boat of one yak, and what it is poled with
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.03), W(2.9, WATER - 0.10, 15.2)))
	k.lathe("n.hide", PackedVector2Array([V(0.0, -0.02), V(0.36, 0.0), V(0.62, 0.12), V(0.74, 0.30), V(0.76, 0.43)]), 26)
	k.lathe("n.pale", PackedVector2Array([V(0.735, 0.43), V(0.60, 0.13), V(0.34, 0.02), V(0.0, 0.0)]), 26)
	k.lathe("n.beam", PackedVector2Array([V(0.725, 0.40), V(0.785, 0.405), V(0.79, 0.44), V(0.75, 0.455), V(0.72, 0.44)]), 26)
	k.bx("n.beam", -0.72, 0.27, -0.11, 0.72, 0.30, 0.11, 0.008)
	k.pop()
	k.sol_cyl(W(2.9, BED, 15.2), 0.74, 1.25)
	k.tube("n.pale", PackedVector3Array([W(3.86, 0.05, 14.1), W(3.84, 0.07, 17.0)]), 0.021, 7, true)
	k.tube("n.rope", Kit.bend(PackedVector3Array([W(3.95, 0.24, 15.0), W(3.78, -0.10, 15.08), W(3.62, 0.0, 15.15)]), 0.1, 4), 0.010, 5)
	# the crawl
	k.quad("n.felt", W(-3.475, 0.0, 23.18), W(-2.525, 0.0, 23.18), W(-2.525, 1.12, 23.18), W(-3.475, 1.12, 23.18), Vector3.FORWARD)
	k.push(k.at(W(-3.0, 0, 22.0), PI))
	for s: float in [-1.0, 1.0]:
		k.bx("n.bas.b", s * 0.585 - 0.10, 0.0, -0.02, s * 0.585 + 0.10, 1.13, 0.07, 0.012, "nb")
	k.bx("n.bas.b", -0.685, 1.13, -0.02, 0.685, 1.33, 0.09, 0.012, "n")
	k.pop()
	z.call("use", W(-3.0, 0.55, 21.95), "Crawl out", func(_c: Dictionary) -> bool:
		var g: Node3D = (host.get("zones") as Dictionary).get("gorge")
		if g == null or not g.has_meta("crawl"):      # (there is no foot of the road to come out at)
			host.call("toast", "A way out", "One lies down, and puts one's head in. A wind comes out of it that smells of snow. It goes on for longer than one likes, and one backs out again.", 6.0)
			return true
		host.call("set_flag", "crawl.out")
		host.call("sound", "cloth", z.transform * W(-3, 0.5, 22.4), 0.8)
		host.call("haul_in", "under", [W(-3.0, 0.02, 21.2), W(-3.0, 0.02, 22.0), W(-3.0, -0.75, 22.9)], 2.2, {"look": W(-3.0, 0.7, 26.0), "dark": 1.0, "then": func() -> void:
			var to: Array = g.get_meta("crawl")
			host.call("stand", "gorge", to[0], to[1])
			host.call("toast", "Behind the ninth", "One comes out on one's hands and knees, through a small door that shuts by itself, because somebody oils it. One is standing behind the empty plinth, just where a ninth would be.\n\n*Mind your head,* it said on the inside of the door, in the old man's hand, and then, lower down: *You have been no trouble.*", 9.0)})
		return true, {"kind": "use", "reach": 2.0, "name": "A way out", "sub": "The Abbot's leave. It opens one way", "box": [-3.74, -0.03, 21.86, -2.26, 1.38, 22.08]})


## behind the west wall: a panel that gives, a passage to the pillar (bn_z_kora.gd has the pillar)
static func _behind(z: Node3D, k: Kit, _host: Node) -> void:
	var face := func(q: Kit, side: int) -> void:
		if side == 0:
			q.bx("n.stone", -0.480, 0.0, -0.08, 0.480, 2.10, 0.0, 0.006, "n")
		else:
			q.bx("n.tar", -0.480, 0.0, -0.08, 0.480, 2.10, 0.0, 0.004, "n")
			for y: float in [0.30, 1.02, 1.74]:
				q.bx("n.iron", -0.46, y, 0.0, 0.46, y + 0.07, 0.012, 0.003, "n")
	P.pivot(z, "Course of Stone", Transform3D(Basis(Vector3.UP, PI * 0.5), W(-6.70, 0.004, -6.85)), 0.965, 2.105, face, {"prompt": "Push the wall", "name": "The end of the ledge", "sub": "It goes on to nothing, and it has been swept", "back": "Push the panel"})
	k.flat("n.flag", rect(-10.75, -7.6, -7.8, -6.1), 0.0)
	k.sol_floor(rect(-10.75, -7.6, -6.6, -6.1), 0.0)
	k.flat("n.dry", rect(-10.75, -7.6, -7.8, -6.1), 2.5, false)
	k.wall("n.dry", V(-10.75, -7.6), V(-7.8, -7.6), 0.10, 0.0, 2.5, [{"s": 0.85, "w": 0.95, "h": 2.1, "nosill": true}], {"at": V(-9, -6.8)})
	k.wall("n.dry", V(-10.75, -6.1), V(-7.8, -6.1), 0.4, 0.0, 2.5, [], {"at": V(-9, -6.8)})
	k.wall("n.dry", V(-10.75, -7.6), V(-10.75, -6.1), 0.4, 0.0, 2.5, [], {"at": V(-9, -6.8)})
	k.quad("n.dry", W(-7.8, 0.0, -7.6), W(-7.8, 0.0, -7.335), W(-7.8, 2.5, -7.335), W(-7.8, 2.5, -7.6), Vector3.LEFT)
	k.quad("n.dry", W(-7.8, 0.0, -6.365), W(-7.8, 0.0, -6.1), W(-7.8, 2.5, -6.1), W(-7.8, 2.5, -6.365), Vector3.LEFT)
	k.quad("n.dry", W(-7.8, 2.11, -7.335), W(-7.8, 2.11, -6.365), W(-7.8, 2.5, -6.365), W(-7.8, 2.5, -7.335), Vector3.LEFT)
	k.bx("n.cut", -10.75, 1.26, -6.62, -10.52, 1.33, -6.22, 0.012, "w")      # what they see by
	O.light_butter(k, W(-10.63, 1.33, -6.42), 0.0, 1.2)
	z.call("lights_too", z.call("omni", W(-10.40, 1.66, -6.46), FIRE, 1.7, 3.6, {"fog": 0.25, "spec": 0.12, "att": 1.0}), ["kora"])
	k.push(k.at(W(-8.6, 0, -6.22), PI))
	k.put(P.broom(k), Transform3D(Basis(Vector3.BACK, 0.10), W(0, 0, 0.0)))
	k.pop()


## the temple's cushion: its lid, its light, and the wet end of good manners (T2). The temple calls meta "receive" with "cushion" as one begins to fall
static func _trap(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	var q := Kit.new()
	for j in 7:
		var x := -0.885 + 1.77 * j / 7.0
		q.bx("n.tar", x + 0.004, -0.085, 0.045, x + 1.77 / 7.0 - 0.004, 0.0, 2.155, 0.004)
	for zz: float in [0.35, 1.10, 1.85]:
		q.bx("n.iron", -0.86, -0.105, zz - 0.045, 0.86, -0.084, zz + 0.045, 0.004)
	q.flat("g.crimson", rect(-0.88, 0.05, 0.88, 2.15), 0.006, false)      # (what is over it comes through between its boards)
	var at := W(0.0, 11.96, TRAP.position.y)
	var lid: Node3D = z.call("mover", "CushionLid", q, Transform3D(Basis.IDENTITY, at))
	for c: Node in lid.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	const RED := Color(1.0, 0.055, 0.028)
	const E := 6.0
	const REST := 0.34      # (it does not shut tight)
	for b: Array in [[-3.0, 3.0, -0.9, 13.0], [0.9, 3.0, 3.0, 13.0], [-0.9, 3.0, 0.9, 6.9], [-0.9, 9.1, 0.9, 13.0]]:      # (what the lamp cannot get past: the floor it stands over)
		(z.get("cast_only") as Array).append([Transform3D(Basis.IDENTITY, W((float(b[0]) + float(b[2])) * 0.5, 12.15, (float(b[1]) + float(b[3])) * 0.5)), W(float(b[2]) - float(b[0]), 0.3, float(b[3]) - float(b[1]))])
	var lamp: SpotLight3D = z.call("spot", W(0.4, 48.0, 8.0), W(0.0, WATER, 8.0), RED, E, 62.0, 4.4, {"shadow": true, "att": 0.0, "edge": 0.2, "fog": 0.0, "nogi": true, "name": "TrapLight"})
	var glow: OmniLight3D = z.call("omni", W(-0.14, 0.34, 8.0), RED, 0.9, 5.2, {"fog": 0.12, "spec": 0.0, "att": 1.0, "nogi": true, "name": "TrapGlow"})      # (what the water gives back of it)
	var beam: MeshInstance3D = z.call("shafts", "TrapBeam", Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), W(0, 12.0, 8.0)), [[0.0, 1.8, -1.1, 2.2, 0.0, 1.0]], lamp, W(-2.5, WATER, 5.5), W(2.5, 12.0, 10.5), {"k": 0.0038, "thick": 0.3, "grey": 0.05, "dust": 0.8})
	var beam_col := Vector3.ZERO
	if beam != null:
		beam_col = (beam.material_override as ShaderMaterial).get_shader_parameter("col")
	var water: ShaderMaterial = m.call("mat", "water.well")
	water.set_shader_parameter("hole_y", (z.transform * W(0, 12.0, 0)).y)
	water.set_shader_parameter("lit", Vector4(-0.137, 8.0, 1.21, 1.48))
	var st := {"t": -1.0, "open": 0.0, "fell": -1.0}
	var set_to := func(o: float) -> void:
		lid.transform = Transform3D(Basis(Vector3.RIGHT, 1.52 * o), at)
		var much := lerpf(REST, 1.0, o)
		lamp.light_energy = E * much
		glow.light_energy = 0.9 * much
		if beam != null:
			(beam.material_override as ShaderMaterial).set_shader_parameter("col", beam_col * much)
		water.set_shader_parameter("lit_k", 0.55 * much)
		water.set_shader_parameter("hole", Vector4(TRAP.position.x, TRAP.end.x, TRAP.position.y + 2.2 * cos(1.52 * o), TRAP.end.y))
		water.set_shader_parameter("hole_k", 2.6 * smoothstep(0.0, 0.10, o))
	set_to.call(0.0)
	z.call("tick", func(dt: float) -> void:
		if float(st["fell"]) >= 0.0:
			st["fell"] = float(st["fell"]) + dt
			water.set_shader_parameter("fell", Vector4(0.0, 8.0, 0.55, float(st["fell"]) if float(st["fell"]) < 14.0 else -1.0))
			if float(st["fell"]) > 14.0:
				st["fell"] = -1.0
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var to := 1.0 if float(st["t"]) < 5.0 else 0.0
		st["open"] = move_toward(float(st["open"]), to, dt * (3.2 if to > 0.5 else 0.28))
		set_to.call(float(st["open"]))
		if to < 0.5 and float(st["open"]) <= 0.0:
			st["t"] = -1.0
			host.call("sound", "door", z.transform * at, 0.7))
	z.set_meta("trap", st)
	z.set_meta("receive", func(how: String) -> void:
		if how == "cushion":
			st["t"] = 0.0
			var t := z.get_tree().create_timer(1.5)
			t.timeout.connect(func() -> void:
				st["fell"] = 0.0
				host.call("sound", "splash", z.transform * W(0, WATER, 8.0), 1.0))
		elif how == "tea":
			host.call("sound", "door", z.transform * W(14.4, 1.0, 28.9), 0.4))


# ------------------------------------------------------------------ the dyers' lane
## the runnels' line in the lane: j of the eight at x, before it has joined the others
const LANE_Z := 19.05
const STEP := 0.186
static func _trunk(x: float) -> float:
	return lerpf(LANE_Z, 19.50, smoothstep(-23.0, -9.5, x))


static func _lane(z: Node3D, k: Kit, _m: Object) -> void:
	const X0 := -26.8
	const X1 := -7.8
	k.flat("flag.wet", rect(X0 - 1.2, 18.4, X1 + 0.02, 21.0), 0.0)
	k.sol_floor(rect(X0 - 1.2, 18.4, X1 + 1.2, 21.0), 0.0)
	for s: float in [-1.0, 1.0]:      # limewashed to the height of a man, and bare over that
		var zz := 18.4 if s < 0.0 else 21.0
		k.wall("lime.old", V(X0, zz), V(X1, zz), 0.4, 0.0, 2.24, [], {"at": V(-17, 19.7)})
		k.wall("n.stone", V(X0, zz), V(X1, zz), 0.4, 2.24, 3.0, [], {"at": V(-17, 19.7), "solid": false})
		k.bx("n.bas.b", X0, 2.22, zz - 0.035 if s > 0.0 else zz, X1, 2.29, zz if s > 0.0 else zz + 0.035, 0.008, "ns")
	k.flat("n.dry", rect(X0, 18.4, X1, 21.0), 3.0, false)
	for j in 12:
		var x := X0 + 0.8 + 1.58 * j
		k.bx("n.tar", x - 0.08, 2.80, 18.4, x + 0.08, 3.0, 21.0, 0.01, "tns")
	k.wall("n.stone", V(X0, 18.4), V(X0, 21.0), 0.02, 0.0, 3.0, [{"s": 1.3, "w": 1.6, "h": 2.4, "nosill": true}], {"at": V(-17, 19.7), "solid": false})
	k.wall("n.stone", V(X1, 18.4), V(X1, 21.0), 0.02, 0.0, 3.0, [{"s": 1.3, "w": 1.4, "h": 2.3, "nosill": true}], {"at": V(-17, 19.7), "solid": false})
	# eight runnels, and how they become one
	for j in 8:
		var y := LANE_Z + STEP * j
		if j == 0:
			continue
		var xj := -24.6 + 2.2 * j
		var t := _trunk(xj)
		gutter(k, _round([V(-28.05, y), V(xj - (y - t), y), V(xj, t)], 0.12, 3), 0.085, 0.085, "run." + str(BnPlan.EIGHT[j]))
	var from := -28.05
	for j in 8:
		var to := -24.6 + 2.2 * (j + 1) if j < 7 else -8.6
		var pts := PackedVector2Array()
		for q in 7:
			var x := lerpf(from, to, q / 6.0)
			pts.append(V(x, _trunk(x)))
		gutter(k, pts, 0.085 + 0.018 * j, 0.085 + 0.018 * j + 0.010, "run.%d" % j)
		from = to
	gutter(k, _round([V(-8.6, _trunk(-8.6)), V(-5.6, 19.55), V(-4.4, 19.0), V(-4.4, 18.44)], 0.5, 5), 0.22, 0.24, "run.7")
	var fall: Array = []      # over the edge
	for r in 6:
		var t := r / 5.0
		var row := PackedVector3Array()
		for c in 7:
			var u := c / 6.0 * 2.0 - 1.0
			row.append(W(-4.4 + u * lerpf(0.115, 0.075, t), lerpf(0.014, WATER - 0.02, t * t), 18.44 - 0.10 * sin(t * PI * 0.5) + 0.012 * u * u))
		fall.append(row)
	k.sheet("run.7", fall, false, -1.0, true)
	k.tube("n.iron", PackedVector3Array([W(-3.80, 0.0, 18.66), W(-3.80, 0.33, 18.66)]), 0.0085, 7, true)      # (a pin in the quay's edge, with the Keeper's tag on it)
	k.ball("n.iron", W(-3.80, 0.335, 18.66), 0.015, 9)
	_hands(z, k)
	for q: Array in [[-20.6, 1.0], [-12.2, 1.0]]:      # two niches with a wick in each
		k.push(k.at(W(q[0], 1.42, 21.0), PI))
		k.bx("n.bas.b", -0.17, -0.05, 0.0, 0.17, 0.0, 0.14, 0.012, "n")
		k.put(O.butter(k), k.at(W(0, 0.0, 0.07)))
		k.pop()
		O.light_butter(k, W(q[0], 1.42, 20.93), 0.0, 1.0)
		z.call("omni", W(q[0], 1.72, 20.55), WARM, 1.55, 5.6, {"fog": 0.3, "spec": 0.15, "att": 1.0})


## five hundred of them: eight fields, one dye to a field, and at the black end eight that have finished; and one that is clean
static func _hands(z: Node3D, k: Kit) -> void:
	var xf: Array = []
	var col: Array = []
	var own: Array = []
	var i := 0
	for s in 2:
		for f in 8:
			var hue := BnMats.hue(BnPlan.EIGHT[f]) * 1.15
			if f == 7:
				hue = Vector3(0.80, 0.78, 0.72)
			for j in 54:
				i += 1
				var x := -26.3 + 2.02 * (f + 0.5 + (h1(i, 1) - 0.5) * 1.35)
				var y := 1.48 + (h1(i, 2) + h1(i, 3) - 1.0) * 0.78
				if x > -9.7 or x < -26.5 or (s == 1 and (absf(x + 20.6) < 0.32 or absf(x + 12.2) < 0.32) and y > 1.15):
					continue
				_hand(xf, col, own, s, x, y, i, hue, 1.0)
	z.set_meta("hands", xf.size())
	for j in 8:
		_hand(xf, col, own, 0, -9.45 + 0.19 * j + 0.03 * h1(j, 71), 1.34 + 0.20 * h1(j, 72), 900 + j, Vector3(0.0045, 0.004, 0.0045), 1.0)
	card(k, "soot.hand", Transform3D(Basis(Vector3.UP, PI), W(-9.0, 0.35, 20.994)), 0.95, -0.2, 1.8)
	_hand(xf, col, own, 1, -9.0, 1.14, 991, Vector3(0.62, 0.58, 0.50), 1.0, 0.0)
	var mesh := QuadMesh.new()
	mesh.size = V(0.205, 0.256)
	mesh.material = (z.get("mats") as Object).call("mat", "hands")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for j in xf.size():
		mm.set_instance_transform(j, xf[j])
		mm.set_instance_color(j, col[j])
		mm.set_instance_custom_data(j, own[j])
	var mi := MultiMeshInstance3D.new()
	mi.name = "FiveHundredHands"
	mi.multimesh = mm
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)


static func _hand(xf: Array, col: Array, own: Array, wall: int, x: float, y: float, i: int, hue: Vector3, wet: float, turn := 1.0) -> void:
	var b := Basis(Vector3.BACK, (h1(i, 4) - 0.5) * 0.95 * turn).scaled_local(W((-1.0 if h1(i, 5) < 0.22 else 1.0) * lerpf(0.86, 1.10, h1(i, 6)), lerpf(0.86, 1.10, h1(i, 6)), 1.0))
	var o := 0.004 + 0.0006 * (i % 7)
	xf.append(Transform3D(b, W(x, y, 18.4 + o)) if wall == 0 else Transform3D(Basis(Vector3.UP, PI) * b, W(x, y, 21.0 - o - (0.002 if turn == 0.0 else 0.0))))
	col.append(Color(hue.x, hue.y, hue.z) * lerpf(0.75, 1.15, h1(i, 7)))
	own.append(Color(h1(i, 8), lerpf(0.35, 1.0, h1(i, 9)) * wet, h1(i, 10), 0.0))


# ------------------------------------------------------------------ the nine vats
static func _vats(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	const X0 := -47.0
	const X1 := -28.0
	const Z0 := 12.0
	const Z1 := 34.0
	const H := ROOF
	# the floor, with a round hole in it (bn_z_deep.gd draws what goes down)
	var sq := PackedVector2Array()
	var ci := PackedVector2Array()
	for j in 48:
		var a := TAU * j / 48.0
		var c := V(cos(a), sin(a))
		ci.append(MID + c * HOLE)
		sq.append(MID + c * 2.7 / maxf(absf(c.x), absf(c.y)))
	k.band("flag.wet", sq, ci, 0.0)
	var q0 := MID - V(2.7, 2.7)
	var q1 := MID + V(2.7, 2.7)
	for r: Array in [[X0, Z0, X1, q0.y], [X0, q1.y, X1, Z1], [X0, q0.y, q0.x, q1.y], [q1.x, q0.y, X1, q1.y]]:
		k.flat("flag.wet", rect(r[0], r[1], r[2], r[3]), 0.0)
		k.sol_floor(rect(r[0], r[1], r[2], r[3]), 0.0)
	for j in 24:
		var a := j * 2
		var b := (j * 2 + 2) % 48
		k.sol_hull(PackedVector3Array([W(ci[a].x, 0, ci[a].y), W(ci[b].x, 0, ci[b].y), W(sq[a].x, 0, sq[a].y), W(sq[b].x, 0, sq[b].y), W(ci[a].x, -0.5, ci[a].y), W(ci[b].x, -0.5, ci[b].y), W(sq[a].x, -0.5, sq[a].y), W(sq[b].x, -0.5, sq[b].y),
			W(sq[a + 1].x, 0, sq[a + 1].y), W(sq[a + 1].x, -0.5, sq[a + 1].y)]))
	# the walls: rubble under soot, a lime band at the height of a hand
	k.wall("n.wall", V(X0, Z0), V(X1, Z0), 0.8, 0.0, H, [], {"at": MID})
	k.wall("n.wall", V(X0, Z0), V(X0, Z1), 0.8, 0.0, H, [], {"at": MID})
	k.wall("n.wall", V(X1, Z0), V(X1, Z1), 1.2, 0.0, H, [{"s": 19.7 - Z0, "w": 1.6, "h": 2.4, "nosill": true}], {"at": MID, "revkey": "n.cut"})
	k.wall("n.wall", V(X0, Z1), V(X1, Z1), 0.31, 0.0, H, [{"s": -39.0 - X0, "w": 1.4, "h": 2.3, "y": COMB}], {"at": MID, "revkey": "n.cut", "sillkey": "n.bas"})
	_lantern(z, k, H)
	_runs(k)
	for j in 8:
		var h: String = BnPlan.EIGHT[j]
		var c := pol(AT[j], RING)
		k.put(Beds.vat(k, h), k.at(c, -deg_to_rad(AT[j])))
		k.sol_cyl(c, 1.55, 0.56)
		card(k, "stain." + h, Transform3D(Basis(Vector3.UP, 0.9 * j) * Basis(Vector3.RIGHT, -PI * 0.5), c + W(0, 0.004 + 0.0007 * j, 0)), 3.2, -3.2, 3.2)
		# its lamp, over the rim that is farther from the middle
		var l := pol(AT[j], RING + 1.02, 2.42)
		Beds.hood(k, k.at(l + W(0, 5.86, 0)), 5.86, 0.30)
		k.tube("n.iron", PackedVector3Array([pol(AT[j], RING, 8.38), pol(AT[j], RING + 0.95, 8.38), l + W(0, 5.86, 0)]), 0.020, 6, true)
		z.call("spot", l + W(0, -0.10, 0), pol(AT[j], RING - 0.35, 0.40), PALE, float({"white": 0.75, "gold": 1.0, "saffron": 0.95, "turquoise": 1.5, "crimson": 1.7}.get(h, 2.3)), 5.4, 66.0, {"fog": 0.35, "spec": 0.35, "att": 1.0, "edge": 0.8})
	card(k, "stain.black", Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(MID.x, 0.0035, MID.y)), 4.4, -4.4, 4.4)
	_ninth(z, k)
	_robes(z, k, m, host)
	_stair(z, k)
	_dyer(z, k, m, host)
	z.call("probe", W(-37.5, 4.7, 23.0), W(19.4, 9.8, 22.4), {"off": W(0, -1.6, 0), "k": 0.7})
	z.call("dust", W(-37.5, 5.0, 23.0), W(12.0, 7.0, 12.0), 130)


## the roof: a square turned in a square, four times, and at the top a skin of gut with the sky behind it
static func _lantern(z: Node3D, k: Kit, H: float) -> void:
	var c := MID
	const HS := [4.6, 3.2527, 2.3, 1.6263, 1.15]
	const YS := [0.0, 0.38, 0.74, 1.08, 1.40, 2.10]
	k.band("n.plank", PackedVector2Array([V(-47.0, 12.0), V(-28.0, 12.0), V(-28.0, 34.0), V(-47.0, 34.0)]), PackedVector2Array([c + V(-HS[0], -HS[0]), c + V(HS[0], -HS[0]), c + V(HS[0], HS[0]), c + V(-HS[0], HS[0])]), H, false)
	for x: float in [-46.2, -44.4, -42.6, -32.4, -30.6, -28.8]:      # its joists
		k.bx("n.tar", x - 0.10, H - 0.24, 12.0, x + 0.10, H, 34.0, 0.012, "tns")
	for zz: float in [12.8, 14.8, 16.8, 29.2, 31.2, 33.2]:
		k.bx("n.tar", -42.1, H - 0.20, zz - 0.09, -32.9, H, zz + 0.09, 0.012, "tew")
	for j in 5:
		var hs: float = HS[j]
		var y0: float = H + float(YS[j])
		var y1: float = H + float(YS[j + 1])
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.25 * (j % 2)), W(c.x, 0, c.y)))
		for s in 4:      # the four faces of this square, a beam under each and a line of gilt along it
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3.ZERO))
			k.quad("n.ox" if j % 2 == 0 else "n.tar", W(-hs, y0, -hs), W(hs, y0, -hs), W(hs, y1, -hs), W(-hs, y1, -hs), Vector3.BACK)
			k.bx("n.lac", -hs, y0 - 0.16 if j == 0 else y0 - 0.02, -hs - 0.02, hs, y0 + 0.17, -hs + 0.13, 0.014, "ew")
			k.bx("n.giltb", -hs, y0 + 0.055, -hs + 0.13, hs, y0 + 0.085, -hs + 0.142, 0.0, "ewn")
			if j < 4:      # the corner over it: the next square's edge cuts it off
				k.face("n.plank", PackedVector3Array([W(-hs, y1, -hs), W(0, y1, -hs), W(-hs, y1, 0)]), Vector3.DOWN)
			k.pop()
		k.pop()
	var top: float = H + float(YS[5])
	k.panel("p.gut", W(c.x - 1.15, top - 0.02, c.y - 1.15), W(c.x + 1.15, top - 0.02, c.y - 1.15), W(c.x + 1.15, top - 0.02, c.y + 1.15), W(c.x - 1.15, top - 0.02, c.y + 1.15), Vector3.DOWN)
	for s: float in [-0.383, 0.383]:
		k.bx("n.iron", c.x + s - 0.022, top - 0.09, c.y - 1.15, c.x + s + 0.022, top - 0.04, c.y + 1.15, 0.0, "ns")
		k.bx("n.iron", c.x - 1.15, top - 0.09, c.y + s - 0.022, c.x + 1.15, top - 0.04, c.y + s + 0.022, 0.0, "ew")
	var gut: ShaderMaterial = (z.get("mats") as Object).call("mat", "p.gut")
	gut.set_shader_parameter("skin", Vector3.ONE * 0.004)      # (what shines in it is the sky, here and over the forge: no lamp under it makes it white)
	((z.get("host") as Node).get("by_sun") as Array).append([gut, "energy", 1.6, 0.10])
	var day: Light3D = z.call("spot", W(c.x, H + 2.45, c.y), W(c.x, 0.0, c.y), Color(0.80, 0.88, 1.0), 10.0, 17.0, 19.0, {"fog": 0.25, "spec": 0.25, "att": 0.5, "edge": 0.5})
	z.call("lit", day, "day")
	var night: Light3D = z.call("spot", W(c.x, H + 2.45, c.y), W(c.x, 0.0, c.y), MOON, 4.6, 17.0, 19.0, {"fog": 0.25, "spec": 0.25, "att": 0.5, "edge": 0.5})
	z.call("lit", night, "night")
	for l: Light3D in [day, night]:      # (it comes straight down, on the ninth: and as far into that as there is anything to shine on)
		z.call("lights_too", l, ["deep"])
	for q: Array in [["SkyDay", day, 0.0060], ["SkyNight", night, 0.0065]]:
		z.call("fall", q[0], W(c.x, 0.0, c.y), Vector2(0.0, 1.55), Vector2(top - 0.1, 1.05), q[1], {"k": q[2]})


## the eight runnels: each goes in from its vat, takes its own ring round the ninth, and leaves by the east with the rest. None crosses another
static func _runs(k: Kit) -> void:
	for j in 8:
		var h: String = BnPlan.EIGHT[j]
		var deg := fposmod(float(AT[j]), 360.0)
		var rho := 4.4 - STEP * j
		var zz := 22.35 + STEP * j
		var x := -29.90 + STEP * j
		var end := 360.0 - rad_to_deg(asin((MID.y - zz) / rho))
		var pts := PackedVector2Array()
		var p := pol(deg, RING - 1.52)
		pts.append(V(p.x, p.z))
		var n := maxi(3, int((end - deg - 6.0) / 5.0))
		for q in n + 1:
			var a := lerpf(deg + (4.0 if j > 0 else 3.0), end - 1.0, float(q) / n)
			var w := pol(a, rho)
			pts.append(V(w.x, w.z))
		var tail := _round([pts[pts.size() - 1], V(pts[pts.size() - 1].x + 0.10, zz), V(x, zz), V(x, LANE_Z + STEP * j), V(-28.0, LANE_Z + STEP * j)], 0.09, 3)
		for q in range(1, tail.size()):
			pts.append(tail[q])
		gutter(k, pts, 0.085, 0.085, "run." + h)


## the ninth: staves as black as pitch round a hole; nobody has leant on its rim, and there is no colour on it
static func _ninth(z: Node3D, k: Kit) -> void:
	var n := 44
	var gap := 0.45
	for j in n:
		var a := lerpf(gap, TAU - gap, (j + 0.5) / n)
		k.push(Kit.radial(a, 0.0, 0.0, MID))
		var w := 2.6 * (TAU - gap * 2.0) / n * 0.5 - 0.005
		k.bx("n.tar", 2.32, 0.0, -w, 2.58, 0.90 + 0.006 * sin(j * 2.7), w, 0.012, "b")
		k.pop()
	k.arc("n.lac", MID, 2.31, 2.64, gap, TAU - gap, 0.945, 0.045, 60, {"solid": false, "outer": true})
	for y: float in [0.20, 0.62]:
		k.arc("n.iron", MID, 2.57, 2.592, gap, TAU - gap, y + 0.07, 0.07, 60, {"solid": false, "outer": true})
	for s: float in [-1.0, 1.0]:      # its two posts, where one goes in
		var a := s * gap
		k.push(Kit.radial(a, 0.0, 2.47, MID))
		k.bx("n.tar", -0.19, 0.0, -0.11, 0.19, 1.16, 0.11, 0.02, "b")
		k.bx("n.lac", -0.23, 1.16, -0.15, 0.23, 1.22, 0.15, 0.02)
		k.sol_box(-0.19, 0.0, -0.11, 0.19, 1.2, 0.11)
		k.pop()
	var m := 16
	for j in m:
		var pts := PackedVector3Array()
		for e: float in [lerpf(gap, TAU - gap, float(j) / m), lerpf(gap, TAU - gap, float(j + 1) / m)]:
			for r: float in [2.31, 2.62]:
				pts.append(W(MID.x + cos(e) * r, 0.0, MID.y + sin(e) * r))
				pts.append(W(MID.x + cos(e) * r, 0.95, MID.y + sin(e) * r))
		k.sol_hull(pts)
	# where one goes in, a corner of red carpet lies out over the sill, and the tip of it is turned back
	k.push(Kit.radial(0.22, 0.0, 0.0, MID))
	var rows: Array = []
	for i in 7:
		var t := i / 6.0
		var hw := lerpf(0.42, 0.13, t)
		var row := PackedVector3Array()
		for c in 9:
			var u := c / 4.0 - 1.0
			var sill := sqrt(2.284 * 2.284 - 0.42 * 0.42 * u * u)
			row.append(W(lerpf(sill, 2.59, t), 0.008 + 0.006 * sin(t * 5.0 + u) * t + 0.016 * t * pow(absf(u), 3.0), u * hw))
		rows.append(row)
	k.sheet("c.rugn", rows, false, -1.0, true)
	var flap: Array = []
	for q: Array in [[2.590, 0.024, 0.130], [2.597, 0.031, 0.130], [2.588, 0.037, 0.126], [2.52, 0.034, 0.064], [2.462, 0.030, 0.006]]:
		var row := PackedVector3Array()
		for c in 5:
			row.append(W(q[0], q[1], float(q[2]) * (c / 2.0 - 1.0)))
		flap.append(row)
	k.sheet("c.wool", flap, false, 1.0, true)
	k.pop()
	k.bx("n.tar", MID.x - 0.11, ROOF - 0.18, MID.y - 4.7, MID.x + 0.11, ROOF + 0.08, MID.y + 4.7, 0.014, "ns")
	Beds.hood(k, k.at(W(MID.x, ROOF - 0.18, MID.y - 2.95)), 7.1, 0.30, false)      # it has a lamp like the others. Nobody has found that it helps


## what hangs over them: an eight-sided ring of beams, and nine robes on nine poles, let down and drawn up; the first is white and the ninth is nearly there
static func _robes(z: Node3D, k: Kit, _m: Object, host: Node) -> void:
	const Y := 8.3
	var R1 := RING / cos(PI / 8.0)
	for j in 8:
		var a0 := pol(45.0 * j, R1, Y)
		var a1 := pol(45.0 * (j + 1), R1, Y)
		var d := (a1 - a0)
		k.push(Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), a0))
		k.bx("n.beam", -0.10, -0.13, -0.10, d.length() + 0.10, 0.13, 0.10, 0.014)
		k.pop()
		k.tube("n.iron", PackedVector3Array([a0, W(a0.x, ROOF, a0.z)]), 0.022, 6)
		k.lathe_at("n.iron", V(a0.x, a0.z), PackedVector2Array([V(0.16, Y - 0.15), V(0.16, Y + 0.15)]), 10)
	for j in 9:
		var f := Kit.facing_in(deg_to_rad(AT[j % 8]), POLE, RING, MID) if j < 8 else Transform3D(Basis(Vector3.UP, PI * 0.5), W(MID.x, POLE + 0.35, MID.y))
		var o := {"kind": j, "sash": "c.black" if j > 5 else "c.sack"}
		if j == 2 or j == 5:      # half way down again
			o["low"] = "dip.%d" % (j + 1)
			o["line"] = 0.55 + 0.1 * (j % 2)
		if j > 0:
			k.put(Beds.robe(k, "dip.%d" % j, o), f)
			_ropes(k, f, Y if j < 8 else ROOF - 0.10)
	# the white one: it is let down, and comes up as the first thing it will be
	var f0 := Kit.facing_in(deg_to_rad(AT[0]), 0.0, RING, MID)
	var white := Kit.new()
	white.put(Beds.robe(white, "dip.0", {"kind": 0, "sash": "c.sack"}), Transform3D.IDENTITY)
	var red := Kit.new()
	red.put(Beds.robe(red, "dip.0", {"kind": 0, "sash": "c.sack", "low": "dip.1", "line": 0.86}), Transform3D.IDENTITY)
	var n0: Node3D = z.call("mover", "WhiteRobe", white, f0 * Transform3D(Basis.IDENTITY, W(0, POLE, 0)))
	var n1: Node3D = z.call("mover", "FirstDip", red, f0 * Transform3D(Basis.IDENTITY, W(0, POLE, 0)))
	n1.visible = false
	var line := Kit.new()      # (its two ropes are a metre long, and stretched)
	for s: float in [-1.0, 1.0]:
		line.tube("n.rope", PackedVector3Array([W(s * 1.02, 0, 0), W(s * 1.02, 1, 0)]), 0.012, 6)
	var ln: Node3D = z.call("mover", "RobeRopes", line, f0)
	for s: float in [-1.0, 1.0]:
		_pulley(k, f0 * W(s * 1.02, Y - 0.20, 0.0), f0.basis)
	var st := {"y": POLE, "to": POLE, "wait": 0.0, "done": bool(host.call("has", "dye.first"))}
	var set_to := func(y: float) -> void:
		n0.transform = f0 * Transform3D(Basis.IDENTITY, W(0, y, 0))
		n1.transform = n0.transform
		ln.transform = f0 * Transform3D(Basis.IDENTITY.scaled(W(1, Y - 0.20 - y, 1)), W(0, y, 0))
	set_to.call(POLE)
	if st["done"]:
		n0.visible = false
		n1.visible = true
	var vat0: Vector3 = pol(AT[0], RING, 0.42)
	z.call("tick", func(dt: float) -> void:
		if float(st["wait"]) > 0.0:
			st["wait"] = float(st["wait"]) - dt
			if float(st["wait"]) <= 0.0:
				st["to"] = POLE
				n0.visible = false
				n1.visible = true
				host.call("sound", "chain", z.transform * vat0, 0.6)
			return
		if absf(float(st["y"]) - float(st["to"])) < 0.001:
			return
		var down := float(st["to"]) < float(st["y"])
		st["y"] = move_toward(float(st["y"]), float(st["to"]), dt * (1.5 if down else 0.55))
		set_to.call(float(st["y"]))
		if down and float(st["y"]) <= float(st["to"]) + 0.001:
			st["wait"] = 3.2
			host.call("sound", "water", z.transform * vat0, 0.8))
	# where its rope is made fast: a cleat in the wall, by the door (a post for it stood before whoever came in)
	var post := W(-28.14, 0.0, 17.2)
	k.push(k.at(W(-28.0, 1.16, 17.2), -PI * 0.5))
	k.bx("n.tar", -0.11, -0.34, 0.0, 0.11, 0.34, 0.045, 0.010, "n")
	for y: float in [-0.10, 0.10]:
		k.tube("n.iron", PackedVector3Array([W(0.0, y * 0.4, 0.04), W(0.0, y * 0.4, 0.10)]), 0.012, 6)
	k.tube("n.iron", PackedVector3Array([W(-0.02, -0.17, 0.115), W(0.0, 0.0, 0.10), W(-0.02, 0.17, 0.115)]), 0.014, 7, true)
	for j in 5:
		k.tube("n.rope", PackedVector3Array([W(0.03, -0.12, 0.10 + 0.008 * j), W(-0.02 + 0.010 * j, 0.0, 0.130), W(0.03, 0.12, 0.10 + 0.008 * j), W(0.05 - 0.008 * j, 0.0, 0.140), W(0.03, -0.12, 0.108 + 0.008 * j)]), 0.010, 5)
	k.pop()
	k.tube("n.rope", PackedVector3Array([W(post.x, 1.28, post.z), f0 * W(1.02, Y - 0.14, 0.0)]), 0.010, 5)
	z.call("use", W(post.x, 1.16, post.z), "Let go of the rope", func(_c: Dictionary) -> bool:
		if bool(st["done"]):
			host.call("toast", "The rope", "It has had what it is getting today. The next one is on another day.", 4.0)
			return true
		st["done"] = true
		st["to"] = 1.12
		host.call("set_flag", "dye.first")
		host.call("sound", "rope", z.transform * post, 0.8)
		host.call("toast", "The first", "It goes down as if it had been waiting to. *That is one,* says a tag on the cleat. *Nobody has ever asked for his white one back. I have the list.*", 8.0)
		return true, {"kind": "use", "reach": 2.0, "name": "A cleat, and the rope on it", "sub": "It holds up the white one"})
	for j in 4:      # what they are seen by
		var at := pol(90.0 * j, 4.45, ROOF - 0.14)
		k.tube("n.iron", PackedVector3Array([at, W(at.x, 6.30, at.z)]), 0.009, 5)
		k.put(O.lantern(k, 0.16, 0.17, 0.36, "p.oil"), k.at(W(at.x, 6.30, at.z)))
		z.call("omni", W(at.x, 5.62, at.z), PALE, 4.2, 15.0, {"fog": 0.15, "spec": 0.10, "att": 0.9})
	# what has not been anything yet: nine lengths off the loom, over the way to the stair. The ninth of them has never been white
	var pole := [W(-43.8, 8.02, 12.0), W(-43.8, 8.02, 18.75)]
	k.tube("n.tar", PackedVector3Array(pole), 0.055, 8, true)
	k.tube("n.iron", PackedVector3Array([W(-43.8, 8.02, 18.6), W(-43.8, ROOF, 18.6)]), 0.018, 6)
	for j in 9:
		var zz := 12.72 + 0.68 * j
		var y0 := 2.62 + 0.34 * h1(j, 91)
		var rows: Array = []
		for r in 15:
			var row := PackedVector3Array()
			var y := lerpf(8.10, y0, r / 14.0)
			for q in 9:
				var u := q / 8.0 - 0.5
				row.append(W(-43.735 + 0.030 * (r / 14.0 + 0.35) * sin(u * 11.0 + j * 1.7 + 0.5 * sin(y * 1.3 + j)), y, zz - u * (0.54 - 0.05 * sin(PI * r / 14.0))))
			rows.append(row)
		O.cloth(k, "dip.0" if j < 8 else "c.black", rows)
	k.put(O.lantern(k, 5.25, 0.17, 0.36, "p.oil"), k.at(W(-41.9, ROOF - 0.10, 15.7)))
	z.call("omni", W(-41.9, 3.70, 15.7), PALE, 2.6, 8.5, {"fog": 0.20, "spec": 0.10, "att": 1.0})


static func _pulley(k: Kit, p: Vector3, b: Basis) -> void:
	k.push(Transform3D(b, p))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("n.beam", PackedVector2Array([V(0.0, -0.022), V(0.07, -0.022), V(0.055, 0.0), V(0.07, 0.022), V(0.0, 0.022)]), 14)
	k.pop()
	k.tube("n.iron", PackedVector3Array([W(0, 0, 0.03), W(0, 0.10, 0.03)]), 0.008, 5)
	k.pop()


static func _ropes(k: Kit, f: Transform3D, y: float) -> void:
	for s: float in [-1.0, 1.0]:
		var p := f * W(s * 1.02, 0, 0)
		k.tube("n.rope", PackedVector3Array([p, W(p.x, y - 0.12, p.z)]), 0.011, 5)
		if y < 8.0:
			_pulley(k, W(p.x, y - 0.20, p.z), f.basis)


## the stair on the west wall, the gallery, three steps and the way to the Comb
static func _stair(z: Node3D, k: Kit) -> void:
	const RISE := GAL / 42.0
	for f in 2:
		var z0: float = 17.8 if f == 0 else 25.3
		var y0: float = 0.0 if f == 0 else GAL * 0.5
		k.push(Transform3D(Basis(Vector3.UP, PI), W(-46.25, 0, z0)))
		k.stair("n.cut", 0.0, y0, 0.0, 1.5, RISE, 0.30, 21, {})
		k.pop()
		O.slope(k, W(-45.50, y0 + 0.05, z0 + 0.10), W(-45.50, y0 + GAL * 0.5 + 0.05, z0 + 6.3), {"no_first": f == 1, "fill": "x.bars", "key": "n.tar", "line": "n.iron", "bud": "n.iron"})
	k.sb("n.cut", -47.0, 0.0, 24.1, -45.5, GAL * 0.5, 25.3, 0.0, "bw")
	k.sb("n.cut", -47.0, 0.0, 25.3, -45.5, GAL * 0.5 - 0.004, 31.6, 0.0, "bwn")
	k.sb("n.cut", -47.0, 0.0, 31.6, -45.5, GAL - 0.003, 34.0, 0.0, "tbw")
	O.rail(k, V(-45.5, 24.1), V(-45.5, 25.3), GAL * 0.5, {"fill": "x.bars", "key": "n.tar", "line": "n.iron", "bud": "n.iron", "no_first": true})
	# the gallery
	k.flat("n.plank", rect(-47.0, 31.6, -45.5, 34.0), GAL)
	k.flat("n.plank", rect(-45.5, 32.2, -34.5, 34.0), GAL)
	k.flat("n.plank", rect(-45.5, 32.2, -34.5, 34.0), GAL - 0.06, false)
	k.sol_floor(rect(-47.0, 31.55, -45.5, 34.0), GAL, 0.24)
	k.sol_floor(rect(-45.5, 32.2, -34.5, 34.0), GAL, 0.24)
	k.bx("n.beam", -45.5, GAL - 0.30, 32.12, -34.42, GAL + 0.02, 32.32, 0.014, "")
	k.bx("n.giltb", -45.5, GAL - 0.10, 32.108, -34.42, GAL - 0.075, 32.122, 0.0, "s")
	k.bx("n.beam", -34.62, GAL - 0.30, 32.32, -34.42, GAL + 0.02, 34.0, 0.014, "ns")
	for j in 9:
		k.bx("n.tar", -44.9 + 1.25 * j, GAL - 0.26, 32.32, -44.76 + 1.25 * j, GAL - 0.062, 34.0, 0.008, "tns")
	for x: float in [-43.1, -38.1, -34.75]:
		k.bx("n.tar", x - 0.13, 0.0, 32.09, x + 0.13, GAL - 0.30, 32.35, 0.02, "tb")
		k.bx("n.cut", x - 0.21, 0.0, 32.01, x + 0.21, 0.22, 32.43, 0.02, "b")
		k.sol_box(x - 0.21, 0.0, 32.01, x + 0.21, GAL - 0.30, 32.43)
		O.slab(k, "n.beam", PackedVector2Array([V(x - 0.75, GAL - 0.30), V(x - 0.70, GAL - 0.42), V(x - 0.40, GAL - 0.52), V(x - 0.13, GAL - 0.78), V(x + 0.13, GAL - 0.78), V(x + 0.40, GAL - 0.52), V(x + 0.70, GAL - 0.42), V(x + 0.75, GAL - 0.30)]), 32.14, 32.30)
	var ro := {"fill": "x.bars", "key": "n.tar", "line": "n.iron", "bud": "n.iron"}
	O.rail(k, V(-45.5, 32.22), V(-34.52, 32.22), GAL, ro)
	O.rail(k, V(-34.52, 32.22), V(-34.52, 34.0), GAL, ro.merged({"no_first": true, "no_last": true}))
	O.rail(k, V(-45.5, 31.6), V(-45.5, 32.22), GAL, ro.merged({"no_last": true}))
	for j in 3:
		k.sb("n.cut", -39.95, GAL, 33.20 + 0.27 * j, -38.05, GAL + (COMB - GAL) * (j + 1) / 3.0, 34.0, 0.016, "bs")
	k.flat("n.cut", rect(-39.7, 34.0, -38.3, 34.31), COMB + 0.004)
	k.sol_box(-39.7, COMB - 0.3, 33.7, -38.3, COMB, 34.32)
	P.gates(z, "CombDoor", Transform3D(Basis.IDENTITY, W(-39.0, COMB + 0.004, 34.10)), 1.4, 2.3, {"hue": "none", "near": 2.5, "full": 1.35})      # (one pair here and one on the other side: it keeps the steam out)
	k.push(k.at(W(-39.0, 0, 34.0), PI))
	O.frame(k, 1.4, 2.3, {"y": COMB, "hue": "none", "cloth": false, "hood": false, "out": 0.30})
	k.pop()
	k.put(O.lantern(k, 0.22, 0.15, 0.32, "p.lant"), k.at(W(-37.3, GAL + 2.35, 33.55)))
	k.tube("n.iron", PackedVector3Array([W(-37.3, GAL + 2.35, 34.0), W(-37.3, GAL + 2.35, 33.5)]), 0.012, 6, true)
	z.call("omni", W(-37.3, GAL + 1.60, 33.10), Color(1.0, 0.45, 0.27), 3.0, 9.0, {"fog": 0.3, "spec": 0.15, "shadow": true})
	# and a plain one where the stair arrives: the red begins at the Comb's door
	k.put(O.lantern(k, 0.12, 0.15, 0.32, "p.oil"), k.at(W(-45.9, GAL + 2.80, 33.55)))
	k.tube("n.iron", PackedVector3Array([W(-45.9, GAL + 2.80, 34.0), W(-45.9, GAL + 2.80, 33.5)]), 0.012, 6, true)
	z.call("omni", W(-45.9, GAL + 2.05, 33.02), WARM, 1.7, 7.0, {"fog": 0.3, "spec": 0.15, "shadow": true})


## what they dye with, what they dye in, and who has earned what
static func _dyer(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	# the board: eight nails to a name and a ninth that stays empty
	k.push(k.at(W(-40.6, 0.0, 34.0), PI))
	k.bx("n.lac", -2.05, 0.95, 0.0, 2.05, 3.22, 0.05, 0.012, "n")
	for q: Array in [[-2.05, 3.17, 2.05, 3.22], [-2.05, 0.95, 2.05, 1.0]]:
		k.bx("n.giltb", q[0], q[1], 0.05, q[2], q[3], 0.062, 0.0, "n")
	const EARNED := [8, 7, 7, 5, 4, 3, 2, 1, 0]
	for r in 9:
		var y := 3.02 - 0.232 * r
		k.bx("parch", -1.96, y - 0.10, 0.05, -1.46, y + 0.02, 0.056, 0.0, "n")
		if r < 8:
			for q in 3:
				k.bx("n.lac", -1.90, y - 0.018 - 0.026 * q, 0.056, -1.58 - 0.10 * h1(r * 3 + q, 5), y - 0.010 - 0.026 * q, 0.0575, 0.0, "n")
		for c in 9:
			var x := -1.22 + 0.385 * c
			k.tube("n.iron", PackedVector3Array([W(x, y, 0.05), W(x, y + 0.004, 0.095)]), 0.006, 5, true)
			if c < int(EARNED[r]):
				k.put(_hank(k, BnPlan.EIGHT[c]), Transform3D(Basis(Vector3.UP, 0.25 * (h1(r * 9 + c, 2) - 0.5)), W(x, y, 0.078)))
	k.pop()
	Beds.hood(k, k.at(W(-40.6, 4.55, 32.75)), 0.5, 0.26)
	z.call("spot", W(-40.6, 3.92, 32.75), W(-40.6, 1.9, 34.0), PALE, 2.6, 4.6, 58.0, {"fog": 0.2, "spec": 0.12, "att": 0.9, "edge": 0.6})
	# eight pairs of gloves and a peg
	k.push(k.at(W(-28.0, 0, 27.6), -PI * 0.5))
	k.bx("n.beam", -2.2, 1.92, 0.0, 2.2, 2.02, 0.035, 0.008, "n")
	for j in 9:
		var x := -1.92 + 0.48 * j
		k.tube("n.pale", PackedVector3Array([W(x, 1.965, 0.03), W(x, 1.985, 0.13)]), 0.012, 6, true)
		if j < 8:
			for s: float in [-1.0, 1.0]:
				k.put(_glove(k, BnPlan.EIGHT[j]), Transform3D(Basis(Vector3.BACK, s * 0.10) * Basis(Vector3.UP, 0.5 * s), W(x + s * 0.055, 1.95, 0.10 + 0.012 * s)))
	k.pop()
	Beds.hood(k, k.at(W(-29.05, 4.55, 27.6)), 0.75, 0.26)
	k.tube("n.iron", PackedVector3Array([W(-28.0, 4.55, 27.6), W(-29.10, 4.55, 27.6)]), 0.014, 6, true)
	z.call("spot", W(-29.05, 3.68, 27.6), W(-28.0, 1.55, 27.6), PALE, 3.4, 5.6, 66.0, {"fog": 0.2, "spec": 0.12, "att": 0.9, "edge": 0.6})
	# the bench along the north wall: what the eight are made of
	k.push(k.at(W(-37.4, 0, 12.0)))
	for y: float in [0.86, 1.52, 2.02]:
		var d := 0.62 if y < 1.0 else 0.34
		k.bx("n.beam", -3.4, y - 0.05, 0.0, 3.4, y, d, 0.008, "n")
	for x: float in [-3.36, -1.12, 1.12, 3.36]:
		k.bx("n.tar", x - 0.05, 0.0, 0.0, x + 0.05, 2.30, 0.09, 0.008, "nb")
		k.bx("n.tar", x - 0.04, 0.0, 0.50, x + 0.04, 0.81, 0.58, 0.006, "tb")
	k.sol_box(-3.4, 0.0, 0.0, 3.4, 0.86, 0.62)
	const FILL := ["c.crimson", "n.reed", "c.gold", "c.green", "c.turquoise", "c.blue", "n.earth", "c.white"]      # (madder, onion skins, weld, walnut, copper scale, indigo, bilberries, chalk)
	for j in 8:
		var x := -3.0 + 0.84 * j
		k.put(Beds.basket(k, 0.23, 0.20, FILL[j]), k.at(W(x, 0.862, 0.32)))
		k.put(Beds.jar(k, 0.12, 0.27, "n.bas.b" if j % 2 == 0 else "n.cut", 1 if j % 3 == 0 else 0), k.at(W(x - 0.18, 1.522, 0.17)))
		k.put(Beds.jar(k, 0.09, 0.20, "n.cut", 0), k.at(W(x + 0.14, 1.522, 0.15)))
		k.put(_hank(k, BnPlan.EIGHT[j]), k.at(W(x + 0.02, 1.98, 0.36)))
	k.put(Beds.pot(k, 0.30, "n.iron2"), k.at(W(-2.4, 0.0, 0.95)))
	k.put(Beds.keg(k, 0.24, 0.52, "n.plank", "n.iron"), k.at(W(2.2, 0.0, 0.98)))
	k.put(Beds.keg(k, 0.24, 0.52, "n.plank", "n.iron"), k.at(W(2.78, 0.0, 1.05)))
	k.sol_cyl(W(-2.4, 0, 0.95), 0.32, 0.5)
	k.sol_cyl(W(2.2, 0, 0.98), 0.25, 0.52)
	k.sol_cyl(W(2.78, 0, 1.05), 0.25, 0.52)
	k.pop()
	k.push(k.at(W(-33.0, 0.0, 13.0)))
	k.push(R.lectern(k, 0.62, 0.46))
	R.open_book(k, 0.46, 0.32, "leaf.dye_l", "leaf.dye_r", "n.hide")
	k.pop()
	k.pop()
	k.put(O.lantern(k, 0.9, 0.17, 0.34, "p.oil"), k.at(W(-37.4, 3.7, 13.2)))
	k.tube("n.iron", PackedVector3Array([W(-37.4, 3.7, 12.0), W(-37.4, 3.7, 13.24)]), 0.014, 6, true)
	z.call("omni", W(-37.4, 2.55, 13.3), WARM, 2.8, 7.0, {"fog": 0.25, "spec": 0.15})
	z.call("use", W(-39.8, 0.7, 12.95), "Stir it", func(_c: Dictionary) -> bool:
		host.call("sound", "water", z.transform * W(-39.8, 0.5, 12.95), 0.5)
		host.call("toast", "The iron pot", "It is grey, and thick, and moves of its own accord a little after one has stopped. There is a list pegged up over it. The first word on the list is *Patience* and the second is *ash*.", 6.0)
		return true, {"kind": "use", "reach": 1.9, "name": "A pot of something", "sub": "It is what makes a dye stay"})


static func _hank(k: Kit, hue: String) -> String:
	var nm := "hank_" + hue
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		k.shadeless(nm)
		var key := "c." + hue
		for j in 5:
			var x := (j - 2) * 0.011
			p.tube(key, PackedVector3Array([W(x * 0.3, 0.006, 0.0), W(x, -0.05, 0.010 - 0.004 * (j % 2)), W(x * 1.7, -0.13, 0.012 - 0.008 * (j % 2)), W(x * 1.2, -0.185, 0.008), W(0, -0.196, 0.0)]), [0.006, 0.010, 0.011, 0.009, 0.005], 6, true)
		p.tube(key, PackedVector3Array([W(-0.024, -0.045, 0.012), W(0, -0.052, 0.022), W(0.024, -0.045, 0.012)]), 0.006, 5, true)
	return nm


## a glove as long as an arm, hung by its cuff (part), dyed as far as it went in: all the way
static func _glove(k: Kit, hue: String) -> String:
	var nm := "glove_" + hue
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var key := "c." + hue
		p.tube(key, PackedVector3Array([W(0, 0.0, 0), W(0.004, -0.10, 0.004), W(0.0, -0.26, 0.010), W(-0.004, -0.40, 0.008), W(-0.004, -0.47, 0.006), W(-0.004, -0.55, 0.004)]), [0.062, 0.058, 0.052, 0.040, 0.046, 0.040], 10, true)
		for j in 4:
			var x := -0.034 + 0.021 * j
			p.tube(key, PackedVector3Array([W(x, -0.53, 0.004), W(x * 1.15, -0.60, 0.010), W(x * 1.2, -0.65 - 0.012 * (1 if j == 1 or j == 2 else 0), 0.022)]), [0.013, 0.012, 0.009], 6, true)
		p.tube(key, PackedVector3Array([W(0.036, -0.47, 0.006), W(0.066, -0.52, 0.014), W(0.072, -0.57, 0.024)]), [0.016, 0.013, 0.010], 6, true)
	return nm
