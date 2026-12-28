extends RefCounted
## WHAT IS LOOKED AT, READ, SAT ON AND TRIED IN THE CITADEL, and what the visitor makes of it (PLAN.md 9). The interface is the Sanctum's (sanctum/sn_touch.gd,
## sn_things.gd; krator/interact/); this file and its three neighbours have the words:
##   cd_words.gd         the way in, the palace, the head of the waters; and how a zone's things and its words are put together
##   cd_words_house.gd   the Dome, the household, everything under the floors
##   cd_words_state.gd   the ministries, the Vizier, the envoys, the guard, the baths, the yard, the street
##   cd_words_ground.gd  the gardens, the temple, the Chasm
## ONE VOICE *(p)*: THE VALUER of the House of Pledges, the pawn-house by the harbour steps: thirty years behind a counter, tells true from false by thumb, tooth and ring,
## and knows what people part with last. The Grand Vizier has sent them in with a seal to put a figure on every single thing, on the long form, which is the one that is
## used when a house means to be pledged whole. Dry, exact, no friend of adjectives. A pledge is not a sale: it is something one means to come back for.
## Rules for whoever adds to it:
##   begin with what is before one's eyes, from where the body stands; one thing, and the one that only this person would see
##   what is described is there to be seen; what is told may be hearsay, and then the voice says whose
##   no "you" but in what somebody else says; nothing about keys or games; no word of our own world
##   numbers agree with the builders (cd_plan.gd, cd_z_*.gd); a qud is four grams of gold, a working day's wage fifty-four of them: it is the hours that cost, not the gold
##   nothing is said here that sums the house up. What runs through it (the lamp, the bridge, the hum of the red ink) is told in things that do not mention one another
##   what a visitor has not done yet is not taken for done: the notes are read in any order
## The table: zone -> {thing's id (its zone's name before it, if it has not got it already): what is said}. By its kind (the builders say which, z.thing):
##   look, read  [name, text, {…}]                          "Look at " / "Read " and the name is the prompt
##   read        [name, [page, …], what is thought of it, {…}]
##   sit         [name, what one thinks there, "Sit down"]
##   take        [name, item (cd_wares.gd), how many, what one thinks of it]
##   use         [name, prompt ("" if the thing has an act and a prompt of its own), what is said]
##   open        [name, what is said, [[item, how many], …]]
## An id that ends in a number may be written with # for all of its fellows; several things with one id get numbers of their own, and one entry does for them all.
## In {…} anything a note may have (sanctum/sn_lore.gd): say, sub, title, hand, max, box, seek, view…; dark: what is said instead of it at night; sets: a flag that is up once it has been
## read; till: a flag that ends it; then: [a flag, the text or the pages, the text at night or the note] in its place when that flag is up; to: what one has before one in a seat, in the
## zone's axes (without it one looks back to where one came from)

const WHO := "The Valuer"
const CdShapes := preload("res://citadel/cd_shapes.gd")
const House := preload("res://citadel/cd_words_house.gd")
const State := preload("res://citadel/cd_words_state.gd")
const Ground := preload("res://citadel/cd_words_ground.gd")

const W := {
	# ------------------------------------------------------------------ the stairs up the cliff
	"walls": {
		"fore.drum.w": ["the drum at the turn", "Set it going", "Some eighty steps lie behind one here, and as many before. Everybody gives the drum a push, so as to have a reason for standing still. I have entered it under benches: eighty quds."],
		"fore.drum.e": ["the drum at the turn", "Set it going", "The same drum as in the other tower, and it goes round half as often. Whoever comes up takes the side with the river. This side is for coming down, and nobody needs a rest from that, or nobody says so."],
		"fore.grille": ["the mouth behind the bars", "A river's mouth without a river. In spring, when there is more of it than the palace has uses for, it is let out on this side as well, nine days long. The bars are for the rest of the year. I have known houses with a second purse. It was not always more money."],
		"fore.spring": ["the spring under the stairs", "Drink", "The first cup is free. Nothing says so. A porter told me, and watched me look for the box with the slot. There is none. It is very cold and tastes of iron, and for the next four days it was the last thing I understood at once."],
		"fore.boats": ["the boats under the vault", "Whoever has come over the lake in bad weather, and got out at the right end, hangs one up here. Thirty-eight: of reeds, of tin, one of half a nut. They all sail inward. The newest is folded out of a form of our house, and I should like to know who had the presence of mind."],
		"fore.blades": ["the visitors' blades", "What is worn at the belt is left here. Every blade has a tag of bone with notches in it, and the other half of the tag goes up the stairs in a pocket. I know the system. It is mine, but for the interest.", [["blade", 1], ["tally", 2]]],
		"fore.dry": ["the dry basin", "The twin of the one over there, tiled like it, and dry but for nine days in spring. It is warm in it, and out of the wind. Eight mats of apricots lie at the bottom, cut side up. They will have been given notice."],
		"fore.fall": ["the river", "It leaps out of the wall overhead and goes down past the stairs, and one walks up behind it. The Ālph is sacred from end to end; from here down it is also the town's water. I have drunk it for fifty years and had never seen its back."],
	},
	# ------------------------------------------------------------------ the north gate
	"gate": {
		"kiosk": ["a seat over the lake", "Cushions, and the whole of the lake. A good many people come as far as this, sit down, and find that now they have seen it. So they have. And the stairs down are easier.", "Sit down", {"to": [0.0, -14.0, -220.0]}],
		"beast.w": ["the western beast", "Elsewhere lions do this. Nobody here has ever met one, so they took the animal that had carried up the stone. Bronze, hollow, some four tonnes by the knock. It looks at the lake as it would look at any other hill."],
		"beast.e": ["the eastern beast", "What one pays for in a cast beast is not the bronze. It is somebody who knew when to stop filing. Thirty-six thousand for this one. For its fellow, thirty-four."],
		"lake": ["the lake and the town", "From up here one sees the whole town at once, and that every street in it runs downhill to the harbour. My house stands at the bottom. For thirty years I had put our trade down to hard times. It may only be the slope."],
		"tongue": ["the dark stone underfoot", "Porphyry, as dark as wine in a jug. It is laid down the whole of the gate and a little way out of it, and there it ends, round. I asked three people what it was meant to be. All three said: a carpet. All three said it quickly."],
		"face": ["the gate", "Brick and blue tile, twenty metres, and by day a gate. From the water, at night, it is another matter: two round lights that go slowly over the lake, something long and red open under them, and hair. “It is only so that one knows where one is,” said a boatman once, who was rowing with his back to it."],
		"sleeper": ["the gate from within", "The same front again, smaller, with the same blue, and the Song round the arch. What it has not got is the lights. Whoever is in is not looked at any more."],
		"throat": ["the vault", "Oxblood lime, nine coats of it, rubbed with a river stone until it shines. It draws in at every rib and lets go again behind it, so that one walks faster and slower without having meant to. Under forty paces; everybody I asked had thought it was longer. The lime comes to four hundred quds. The rubbing, to thirty thousand."],
		"hatch": ["the hatch", "Knock on the sill", "“In or out?” somebody said, and did not look up. I said that I had come to put a value on the building. That took some thinking about. “In,” and I heard a pen."],
		"walk.w": ["the people on the walls", "One line of small people goes in at the door, round all four walls and up, as often as it must, to where the stars are, and none of them looks back. The painter had thirty-six. I met the same cook again and again, and each time he was a little more golden."],
		"walk.e": ["the people coming down", "The same people, coming down out of the stars. They are blue in here, very pale at first, and darker with every time round. Down by the door it is night, and one can tell them apart only by their hats. They carry what they went up with."],
		"wheel.w": ["the wheel for going in", "Lean on the bar", "Fourteen metres high. Five lines of the Song go round it on the outside, and all forty are rolled up within, as often as there was paper. Whoever has leaned on the bar once has sung them. This is the wheel for going in. I have had less for more."],
		"wheel.e": ["the wheel for going out", "Lean on the bar", "This is the one for going out, and its bars are worn thinner than the other's. It is the same people. They must push harder."],
		"windlass": ["the windlass", "Try it", "It takes four, and a quarter of an hour. The grating has been let down in earnest once. Everybody was very calm about it until somebody noticed that the cook was outside."],
		"horns": ["the long horns", "Blow the lower one", "I have a good chest, from thirty years of saying no. What came out was a beast behind a door."],
		"names": ["the book of names", ["MANḌĒ.  IN\n\nNāijal Xop, cooper, of the Harbour Steps, and a boy.\nḌoris Garĩ, with a petition for a bridge.\nGwẽ Garĩ, her sister, with a petition about the same bridge.\nThe envoy of the Iron Republic, her secretary, and her secretary's secretary.\nA person from the House of Pledges, to value everything.",
			"MANḌĒ.  OUT\n\nThe boy.\nThe other sister.\nThe other sister again. (She had come back for her stick. This was not noticed at the time.)"],
			"“To value everything.” I had said: the building. It is a good round hand, and somebody has told it something.", {"hand": true}],
		"oldbooks": ["the earlier volumes", "Everybody who has ever gone in is in one of these, and by now the walls are made of them. I thought that I would look up one name, as I was here: sixty-one years back, second shelf. It is not in it. Children are not written down, says the keeper of the book. They are counted."],
		"cords": ["the cords", "They hang from the roof into the light: a cord for every year of the house, and in the cord a knot for every child that came in at the gate. A draught turns them. I had the keeper show me the one for sixty-one years back. It is the brown one, the longest, and comes down as far as the desk. It has a hundred and seventeen knots. I counted them twice."],
		"tallies": ["the loads", "A stick is notched for every cart and then split. Half of it goes home with the carter, and half goes up there. The ends are dipped in the colour of what was on the cart, blue for blue and white for salt. It is a whole wall of small round answers, and somebody has to hold the ladder."],
		"desk": ["the night desk", "Whoever writes at the hatch writes with one hand and talks with the other. At night it is copied here, fair. A spike for the slips, sand, ink, a blanket over the seat. The last line in the book begins like all the others, goes slowly downhill, leaves the page, and ends on the wood of the desk."],
	},
	# ------------------------------------------------------------------ the court of the thousand
	"court": {
		"stone": ["the numbered stones", "A thousand of them along the water, each with its number in brass nails, three lines of them. One moves up by standing still until somebody else does not. It is slow, and it is meant to be: by the time two neighbours have reached the stairs together there is often nothing left to ask."],
		"kept.#": ["what keeps a place", "On seven of the stones there is something and nobody: a basket, a coat with a pebble on it, a hat, a stool, a jug, a bundle, a pair of boots. They keep places. When the queue moves up, they move up. I have watched for it twice, and have not seen who does it."],
		"hop": ["the squares in chalk", "Nine squares on the Sultan's red stone, and in each as many dots as its number. There are children in the queue. In the seventh lay a flat pebble. I looked round, and there was nobody. In the ninth one turns about on one leg."],
		"blank": ["the last stone", "Three lines for the nails: hundreds, tens and ones. The thousandth has none in any of them. It is the last place in the queue, and by the look of the stone people would rather come again tomorrow. I stood on it for a while. It is a good place. One has not begun yet."],
		"fountain": ["the fountain", "For a minute nothing, and then for half a minute five jets as high as a house, which come down on the bronze like a threshing. Everybody stops in the middle of a word. I watched two families settle a dowry across it. Neither had heard the other's last figure, and both went away content."],
		"swallow": ["the Swallow", "Here goes the water that has been past a thousand people. It winds down over black stone and white, in two streams that never touch, and is gone. A boy told me that whatever is dropped into it comes out in the sea under the palace, and that a woman in a boat picks it up and asks no questions. So there are two of us."],
		"silks": ["the eight silks", "One to a pole, seven metres long, and each in the colour of an Order. The wind takes them all the same way, whatever is being argued below. They are changed every spring at Kirstabal. The old ones become cushions, said the man with the ladder; I must have sat on the year before last."],
		"tree.cr": ["the red tree", "An ironwood. One leaf is green, and the next has long been in autumn, and so it goes on all the year round; only what stands at its foot is red right through. The gardeners say that it is a habit. It stands where the queue comes past at about noon, and I am told that petitions about boundaries are best thought over somewhere else."],
		"tree.vi": ["the pink tree", "A maple that was brought up from the Rift in a basket, by a porter who shared the water with it and asked for the basket back. The basket is in the accounts, returned, with thanks. The tree is in them every year since, as a loan."],
		"tree.bl": ["the pale tree", "It has hardly more colour than milk with a drop of ink in it. It is from Oidong, where the air is thinner. They planted it at the height of a man. It has been going up ever since, as if it knew where the rest of it was."],
		"tree.gr": ["the white tree", "White, on black wood. It flowers when it likes, for about a week, and in that week the queue grows shorter. People look at it, and then they pick up their things and go home."],
		"portal.w": ["the western arch", "The arch is plain enough, for here. One has to stand under the small dome behind it and look up: cells, tier over tier, like the inside of something that bees would have built if they had had to pay for it by the hour. Before one lies a dark blue room, and evening in it. I looked back at the sky. It was eleven."],
		"portal.e": ["the eastern arch", "The same arch as over there, and daylight in it. This one goes to the Treasury. It is the finest ceiling in the court, and I have it from the sweepers that it is only ever admired on the way in."],
		"bluewall.w": ["the blue wall", "Forty kilos of lapis, says the account. I scraped a little into my palm. It is glass, powdered, and it holds the light better than lapis does. Somebody was paid for the one and had the wit to use the other. I have written: genuine."],
		"bluewall.e": ["what stands against the blue", "A cypress, a strawberry tree, a palm, and between them things with spines that flower once in their lives and are then carried out. None of them comes from the same weather as its neighbour. They are watered at different hours, so that each may think it is at home."],
		"tokens": ["a token from the tray", "token", 1, "Clay, with pips on it for a number. It is good for one place on the stones and may on no account be sold. The going rate is nine quds."],
		"petitions.answers": ["the answer on the shelf", ["TO WHOEVER ASKED BY THE SECOND MOUTH,\nin the thirteenth year of the twelfth reign, on a Firaiḍē, toward evening:\n\nYes."],
			"There are eight holes in the shelf, and this is the only answer. On the back are the stamps of eight ministries, one after the other, and the last of them is from this spring. It does not say what the question was. I folded it as it had been folded."],
		"sorter": ["the wheel of trays", "Eight trays on a wheel, and in them the petitions of a week. On Firaiḍē somebody gives it a push, and where it stops they have to answer. This has been compared with the years in which every petition was read first. It is not worse, and it is quicker."],
		"petitions.wall": ["the wall with the mouths", "Eight mouths at eight heights, so that there is one to suit everybody, and nobody is seen. Breath has darkened the lime round them, and foreheads have, and before them feet have worn themselves into the floor. Only the highest is as clean as on the first day. I do not know whom they had in mind."],
		"petitions.high": ["the highest mouth", "Two metres and thirty-four from the floor. It was made for whoever might come mounted. There is not a smear on the lime round it. It has been dusted every Manḍē for a hundred and ninety years, like the rest."],
		"petitions.low": ["the lowest mouth", "It is at the height of somebody on their knees, and the two hollows before it are round. I got down, to measure them. From here one sees that the stone is smoothest on the inside of the lip, where nobody polishes."],
		"petitions.ledger": ["the register of petitions", ["MANḌĒ\n\nFirst mouth: a man. Wants his neighbour's wall moved.\nFourth mouth: the neighbour. Wants it left.\nFifth mouth: a woman, about water.\nFifth mouth: a woman, about the same water, louder.\nSeventh mouth: nobody, as ever.\nEighth mouth: laughed, and went away.",
			"(An older volume, open beside it at a ribbon.)\n\nTWELFTH REIGN, THIRTEENTH YEAR.  FIRAIḌĒ\n\nThird mouth: a widow. Her pension.\nSecond mouth: a child, by the voice. Asks whether one may go back for something one has left behind. Was asked what. Would not say. Was asked where. Said: inside.\nSixth mouth: a soldier. Boots."],
			"They write what they hear, and no names, since they have not seen anybody. The ink of the older one has gone brown. The ribbon in it is new.", {"hand": true}],
		"company.wall": ["what they cry", "Whoever joins is given a piece of chalk and writes the cry on the wall, one time, as well as they can. Some of them could not write until that day, and one sees which. Nobody rubs one out. But at the height of a shoulder it has all been leaned to one white cloud."],
		"company.roof": ["the roof over the fire", "Sixteen trunks, each lying on the next and the last one on the first. None of them gets as far as the middle, and nothing holds them up but one another. For the first they had a forked stick. When the sixteenth lay, somebody had to go in and knock the stick away. They still know his name."],
		"company.beds": ["a bed by the wall", "Straw, felt, and the hollow of somebody who sleeps on the left side with the knees drawn up. I did not fit it. For as long as I lay there I kept to my edge.", "Lie down"],
		"company.cap": ["the peg without a cap", "Eight pegs and seven caps. The eighth is on a head, somewhere along the wall in the wind. One hears no names in here. They say “the cap is out”."],
		"company.pikes": ["the pikes", "Places for twenty-three, and twenty-two pikes. The last is at the smith's, said one of them. It is with his widow, said another, and after that nobody said anything, and somebody put wood on the fire."],
		"company.drum": ["the hour drum", "", "Calfskin, drawn over oak. When it is struck out of its hour nobody comes, and nobody is cross. I have rarely been so completely expected not to matter."],
		"company.cloaks": ["the eight cloaks", "They stand round the fire with nobody in them. The felt is as thick as a hand and can do it by itself. Seven look at the fire and one looks at the door, and that is the one on watch. New, ninety quds. With the sparks and the tallow in it, sixty."],
		"company.ring": ["the polished track", "Whoever goes on watch walks three times round the fire first and then out into the cold. It has put a shine on the flags. They could not tell me what it is for. “It gives one time,” said the youngest."],
		"valves": ["the eight valves", "Try the nearest", "It went round by a quarter, as lightly as a key in butter, and under my feet something drew a long breath. I turned it back by exactly as much. Then I stood there with my hands behind me until somebody should come. Nobody did."],
		"keeper.pen": ["the pen", "A float lies on the sea under the palace. From it a wire comes up the shaft, goes over two small wheels on an iron arm and down again, and at the end of the wire is a pen. It writes all day and all night and has only the one subject. I would know the hand anywhere now."],
		"keeper.sea": ["the paper on the walls", "She papers the room with what the sea writes. It is one strip, it goes round and round, and she has got as far as the dome with it, which was blue. Twice a day, at the same two hours, the line goes up by a hand and comes down again. But the giant hangs where it has always hung, and a tide wants something that moves. “Then something does,” she said, and pasted on the next piece."],
		"keeper.quiet": ["the four days", "Here the line runs level for four days, as if somebody had ruled it. Then it goes on as before. It has no date. It hangs beside the bed, where it is the first thing one sees on waking. I did not ask, and saw that she had noticed."],
		"keeper.eye": ["the hole in the roof", "It has no glass. When it rains it rains in here, past the rail and down into the sea, and she does not get up from her table for it. “It knows the way,” she said."],
		"keeper.shaft": ["the shaft in the floor", "There are steps in it, and eight metres down there is the sea that the Song says cannot be measured. She goes every morning, with a lamp and a line. I asked how much of it there was. She asked how much I had in my till."],
		"waterbook": ["the Keeper's day book", ["SANḌĒ. All open. Basin full at noon. Storks: two.\n\nMANḌĒ. The Vizier's clerk. Asks how much there is. Told him: enough.\n\nṬYŪSḌĒ. The laundry. Basin down to the fourth rod by three.\n\nVENSḌĒ. The Waters. Fountains off until noon, channels swept. Found: eleven coins, one shoe, one ring. Shoe returned.",
			"TARSḌĒ. The Vizier's clerk. Asks whether “enough” could be put in figures. Told him: no.\n\nFIRAIḌĒ. The Vizier. Asks politely. Gave him tea.\n\nSA'ARḌĒ. The Feast. All open. Basin down to the last rod but one at midnight. Nobody asked."],
			"She writes as she speaks. I have made a note of the ring.", {"hand": true}],
		"iwan.w": ["the room of night", "Dark blue, silver, and a floor laid like a river. It is night in here at every hour. Whoever sits down speaks lower, and one's own affairs look smaller. I had three figures to add up, and added them, and then stayed."],
		"iwan.e": ["the room of day", "Stone for stone the room across the court, with the sun out: clay for lapis, bronze for silver. Here everybody talks at once. One may choose in which of the two to wait. Those from over there are said to get the shorter answers and to be the better pleased with them."],
		"lung": ["the bellows", "Three bags of black hide, and on every lid a ring of six stones. For a minute they lift them, all three together, and then they let them down, and that is what the fountain breathes with. I stayed until I noticed that I was doing it in time with them."],
		"breath": ["the wheel on the pipe", "Close it", "Up in the yard the fountain missed a breath. Somebody laughed, as people do when a singer coughs. I opened it again, and it came in late, and they clapped."],
		"@Give it a turn": ["the wheel of trays"],
		"@Say something into it": ["a mouth in the wall", "I said my name, and that the counter would be shut until Firaiḍē. On the other side a pen began to write."],
		"@Put an ear to it": ["the small end of a mouth", "Somebody was breathing, close by, and had not begun yet. I took my ear away. It seemed to me that they should have the first word."],
		"@Step into it": ["a cloak nobody is in", "Twelve kilos of felt, and in it wood smoke, dog, and several winters. One does not have to hold oneself up in it. I stood and looked at the fire with the others. It had not needed me."],
		"@Strike the hour": ["the hour drum"],
	},
	# ------------------------------------------------------------------ the porch
	"talar": {
		"col.0": ["the first column", "Red stone and buff by turns, from the village that has the quarry. They had two colours and used them both. It is the only one of the eighteen that came with an invoice: six hundred and forty, carriage paid."],
		"col.1": ["the second column", "Six strands of green marble twisted into a rope, and no joint that a nail can find. The village has four hundred people in it and no other stone that is not a wall. I asked what it had cost them. The winter, I was told."],
		"col.2": ["the third column", "Tile in relief, sea green on a darker green, on twelve sides. The pattern goes round all twelve and meets itself again as if it had never been away. I once tried to have that done with a carpet. I still have the carpet."],
		"col.3": ["the fourth column", "White, fluted, and nothing else whatever. I had to go round it three times to be certain that nobody had told me so: it is the dearest of the eighteen. Nineteen thousand."],
		"col.4": ["the fifth column", "Alabaster, ten strands, and twisted the other way. Every other rope here goes with the sun. I asked in the kitchens, where they know such things. “They are left-handed up there,” was the answer. “The whole village.”"],
		"col.5": ["the sixth column", "Oxblood lacquer, with gilt at the foot and at the head and nowhere between. That is wood under forty coats, and it has stood out of doors for three generations. Whoever sent it sends a man with a cloth every spring. The village has gone; the man still comes."],
		"col.6": ["the seventh column", "Pale stone from a village by the masons' road, cut all over with stars of eight points, and leaves between them. There is not a thumb's breadth of it that has been left alone. They are said to talk a good deal there as well."],
		"col.7": ["the eighth column", "Carved mahogany and painted cedar by turns, and it smells of both when the sun is on it. I saw an envoy come up the stairs, look round, and lay a cheek against it. There is a place for that. It shines."],
		"col.8": ["the ninth column", "One trunk, twisted in four, and not cut but grown so: two people walked round it with a rope once a month for sixty years. The second pair were the first pair's children. It is not in my tables, and I have put down the rope."],
		"col.9": ["the tenth column", "Green feldspar, the colour of shallow water, on a white foot. It is thirty pieces with nothing between them but lead. It hums, very slightly, before rain. The usher moves his desk then."],
		"col.10": ["the eleventh column", "Dark stones with many corners, fitted without mortar: an old wall, taken from wherever it stood and made to go round. I tried a sheet of paper in the joints. Paper is too thick."],
		"col.11": ["the twelfth column", "Ram's-horn shells that have turned to stone, cut and polished and set in black. They come out of the ground above the opal workings, and the diggers throw them away, since they are only pretty. This village had nothing else to send."],
		"col.12": ["the thirteenth column", "Two sorts of tile by turns. Two villages, then, who could not agree and were told that there was room for one column. They have not spoken since. They come on different days to look at it."],
		"col.13": ["the fourteenth column", "Lapis, and this time it is lapis. I cut myself a splinter from the back, where it will not show, and put it back again. There are three months of the Miners' guild in this one, and they sent it without a word, on a cart with straw, between two loads of turnips."],
		"col.14": ["the fifteenth column", "Onyx, seven strands, against the sun again. The same left-handed village? They are said to have been asked for one, sent two, and refused to say which was meant."],
		"col.15": ["the sixteenth column", "Mud, ochre and white, laid on by hand. It is from the plain, where there is no stone. It has to be done again after every rain, and somebody does it, before anybody is up. It is the only one that has never been repaired."],
		"col.16": ["the seventeenth column", "Mirrors, in gilt. From close by there is nothing to be seen on it but the other seventeen, and somebody in a brown coat with a pencil."],
		"col.17": ["the eighteenth column", "White stone and opal, from Lāiṭwāl, where they dig it. It is next to the door, on the side the sun comes to. The opal in it would buy the porch. They chose the stones that have a crack, and have turned the crack to the wall, and I have said so on the form and then struck it out."],
		"wheel": ["the wheel by the door", "Set it going", "One gives it a push in passing, going in. I saw nobody do so coming out. Either it is enough once, or by then people have their hands full."],
		"oath": ["the stone with nine rounds", "Nine rounds in a ring, for the nine who came when they were called, and each with its sign. The ninth has been taken out with a chisel. Whoever did it took out the sign and left the ring. The porch was built round the stone, and so on this side there is one seat fewer."],
		"ninth": ["the ninth round", "Put a hand in it", "It is the only one of them that everybody puts a hand in. It is worn as smooth as a cup, and it was not cold. The usher looked up from his book, and down again."],
		"gong": ["the noon gong", "Let the ram go", "At noon it is struck because it is noon. I struck it at another hour. In the hall behind the door somebody began to put away their papers, stopped, and took them out again."],
		"ewers": ["the five spouts", "Wash one's hands", "Water with a little rose in it, and towels, which are counted. Everybody washes here before going in, and I have been told by a man who has gone in often that it is worth noticing who does it again afterwards."],
		"lip": ["the tray of water", "The water comes out from under the hall's door, down the middle of the porch, and lies here in a tray without an edge before it goes over. In it one sees who is coming up the stairs behind one. The usher never turns round. I had thought that he was good at voices."],
		"stair": ["the stairs", "Thirty-six risers, a maker to each. One is said to be a hair higher than the others. Nobody will tell one which, but everybody stumbles once on the way up, and arrives with the right expression."],
		"makers": ["the people along the stairs", "One to a step, left and right, cut into the wall and going up with whoever goes up: a cook, a lampman, somebody with a broom, two children. No Sultan. On the eighteenth step, to the right, is one in a cap who carries nothing and is looking at what the others carry. The cap shines. I am not the first whom that has pleased."],
		"nine": ["the day on the wall", "How there came to be a Sultan. Eight companies, an usher to each, with books, an ox, sheep, something with a great many feet. At the top stands a chair, and nobody sits in it yet. There was a ninth company, lowest down. It has been dressed off flat, very neatly. The dog was forgotten."],
		"eight": ["the same day, on this side", "The same chair and the same companies, the other way round. I counted twice. Here there are eight, and where the stone would have had room for a ninth there is a door. This side was cut later, says the usher, when it was known how many there had been."],
		"ceiling": ["the ceiling of mirrors", "Small mirrors, some thousands, a finger long, each set a little askew. The water throws the sun up there and they throw it on. I tried to find myself in it. One is in all of them, but nowhere more than a thumbnail."],
		"book": ["the usher's book", ["MANḌĒ.  TO BE LET IN\n\nThe ambassador of Voth. (He will say that he is early.)\nḌoris Garĩ, Upper Steps. A bridge.\nThe Goldsmiths. All of them.\nThe astronomer, if he comes. He will have forgotten.",
			"NOT TO BE LET IN\n\nThe other Garĩ.\nWhoever says that they are expected.\nThe duck."], "It is a small clear hand with no pity in it. I looked for myself in both lists. Under the second somebody has written in pencil: “Pledges? Ask.”", {"hand": true}],
		"rest": ["the two black stones", "The litter is set down on these when he is carried out this way. In the top of each there are two dips, for the poles, and they have been cut deeper twice. I took the measure of both cuttings. One should not be able to read such a thing in a stone, and I am sorry that I can."],
		"tree": ["the tree on the terrace", "The paving goes out from it in rings, red and pale, as if the tree had been dropped into the terrace from a height. The people who have been in come and stand here afterwards. They do not say anything. They look at the tree as if it had asked them something."],
	},
	# ------------------------------------------------------------------ the hall of the decree
	"decree": {
		"floor": ["the white lines", "Seventy-two strings let into black stone, white, and every sixth of brass, from the throne to the door. They part a little way ahead of me and close again behind, round a place where nobody is standing. I have seen water do that to a post."],
		"stone": ["the place without a line", "A round of honey-coloured stone, as wide as one person, and every line in the floor goes round it. One pair of feet a week stands on it. I have stood behind a pair of scales all my life and know what it is to be told to keep still. I stood beside it."],
		"thread": ["the end of the thread", "One petition is heard in a week. Whoever asks holds up this end of a red thread, and the Sultan has the other for as long as it takes. Between the two are some fifty metres of it, up to the vault and down again. I asked whether he feels anything. Two of his people said no. The third was one of the bearers, and looked at his shoes."],
		"scissors": ["the scissors", "They are the Vizier's. If the answer is no, the thread is cut, above the raised hand. They are oiled every Manḍē, and in this reign nobody has heard them close. Good steel, from Iziz. A hundred and forty quds, but for the edge, which has gone."],
		"window": ["the wheel window", "All day a wheel of coloured light goes over the floor from one side to the other. In the short days it stands so low that it climbs the throne, and then he has to receive in eight colours."],
		"vault": ["the painted vault", "Over the door it is early in the morning. Over the stone it is past noon, and then it is evening, and by the time one has got to the steps there are stars. Forty-four metres. I have known petitions that took longer to get there."],
		"net": ["the net overhead", "Twenty-four metres up, the lines of the floor begin again, drawn together. I looked for the place where they cross, lost it, and began again, and when I looked down the usher had been standing beside me for some time. “Everybody does,” he said. “We allow for it.”"],
		"ring": ["the ring of lamps", "Thirty-six dishes of oil on two hoops of bronze, straight over the stone. It is there so that whoever stands under it can be seen from both galleries. They will tell one that it is there so that one can see."],
		"steps": ["the steps to the throne", "Six, of white marble, with a hair of gold along each edge, and not one of them is hollowed. Nobody goes up them. He is brought in from behind, on the level."],
		"tails": ["the eight standards", "Eight poles, and black hair on them, one to an Order. An army carried them once, eight hundred years ago. They are older than the hall, and so is the stone they stand in. In all that time it has been the same family that gets the moth out of them."],
		"ninth": ["a round of lead", "The stone has nine holes, four and four, and one between. The one between has been stopped with lead. Every Manḍē the whole stone is polished, and the lead along with it, so that by now it shines more than all the rest. “There are eight,” said the usher. I had not asked."],
		"chair": ["the chair of Gihon", "A folding chair of bronze at the foot of the steps, its arms worn bright and two of its straps gone. It belonged to the kings of Gihon, of whom there are none since the Lizardmen. Every Manḍē, before the gong, the usher asks the hall three times whether anybody has come for it, and looks at the door. I found that I was looking at it too."],
		"kings": ["the kings of Gihon", "Gihon had six kings in one summer. This is what was found of them, along one road, and the niches are in the order of the road: upward on this side, and then upward on the other. Of the fifth there was only the helmet. Nobody here says armour. They say, the kings."],
		"kings.last": ["the sixth king", "The sixth is smaller than the rest, and there is not a scratch on it. That one was not lying on the road. It was found folded, they say, on a chair."],
		"record": ["the last book of the ninth reign", ["THE LAST MANḌĒ OF THE HARVEST.\nA ferryman, for his brother’s debt. Refused.\nThe weavers of Long Street, for light. Refused.\nA widow, that the well be opened. Refused.\nThe same, for the same. Refused.\nA man from the salt road, who had brought nothing in writing. Refused.\nThe same widow. Refused.", "THE DAY OF THE WEDDING, BEFORE NOON.\nA pilgrim out of the hills, who gave no name, and was asked to stop turning the wheel. That they be let pour, this once, at the Sultan’s table, for the joy of the day.\nGranted."]],
		"bays": ["the colours of the wall", "Every bay has a colour, and it goes with the sky over it: violet by the door, then yellow, green, and blue, and by the steps the blue of the night. In the whole of it there is no red. “It is taken,” said the usher."],
		"reign.tag": ["the seventeenth tag", "At the head of every reign hangs a tag of horn, with a nail in it for each that there has been. They were all cut in the first year, out of one horn, and all to one size. In the seventeenth there is no room for another nail."],
		"throne": ["the throne", "The strings of the floor go on, up behind the seat, in gold. There are seventy-two in the floor and seventy-three here. I counted both again."],
		"train": ["the gold behind the throne", "The train of a peacock, leaf on black lacquer, every barb by itself: nine years' work for two people. The gold in it would go into my purse. It is the nine years that one looks at. There is a door in it, cut straight across the feathers. Somebody had to do that, with a saw, and the two of them looking on."],
		"hair": ["on a nail behind the gold", "By the last of the studs that hold the gold there is a nail in the wall, and from it hangs a strip of black hair with nine knots in it. One would have to stand here to hang it there, and on the other side he would be sitting."],
		"back": ["the back of the gold", "Studs, rails, braces, bare lime. From the face of the gold to the back of the boards it is the breadth of a hand. I do not say that against it. I have known gold for thirty years, and have never yet met any that went further down."],
		"places": ["the western seats", "A cushion on black stone, one of a row. From this side one looks across at the present reign, which is red from the beam to the bar. The older officers sit on the other side.", "Sit down", {"to": [15.2, 2.4, -4.0]}],
		"places.e": ["the eastern seats", "From here one has the first nine reigns before one: red above, all of it, and further along, below the height of a raised hand, black. One draws in one's feet.", "Sit down", {"to": [-15.2, 2.4, -4.0]}],
		"screens": ["the screens upstairs", "Lattices, eleven metres up, and nobody behind them, says the usher. The nobody has cushions, and coughs."],
		"wager": ["the tray behind the screen", "A bowl of white beans for yes and a bowl of black ones for no, and in front what has been laid today. The black have not been paid out once in twenty-two years, and there are six of them on the tray. The bank is the Valide's. I should like to see her books."],
		"wager.e": ["the other tray", "The same two bowls on this side. Here one bets on how long it will take. That is the better game, I was told. On the first question there has been no news for twenty-two years."],
		"clerk": ["the record", ["THIRD MANḌĒ OF THE WINTER.\nXariyaṭ Phalem, lamp oil. That there be a lamp at the corner of her street.\nGranted.\n\nFOURTH MANḌĒ.\nThe street. That there be no lamp at the corner.\nGranted.",
			"FIFTH MANḌĒ.\nḌoris Garĩ. A bridge, since her sister lives on the other side.\nGranted.\n\nSIXTH MANḌĒ.\nThe sister.\nGranted before she had begun."],
			"The clerk writes a round hand, and after every “granted” there is a very small blot.", {"hand": true}],
		"tongues": ["the interpreter's sheet", ["THE SULTAN HAS HEARD YOU.\n\nTo Voth: add “with pleasure”.\nTo the Iron Republic: leave out “heard”.\nTo the Islanders: to be sung.\nTo the Beast Riders: say it to the animal.\nTo Yuni: say it twice. They will think that the first was a figure of speech.\nTo Longsong: they know. Bow."],
			"Seven years at the desk have gone into that, I should say, and one war that did not happen."],
		"hanks": ["a hank of red thread", "thread", 1, "Madder, nine baths of it. One is strung in a week, and what hangs here is enough for years and years. On the wall there is room for seven. The two departments cannot have spoken."],
		"first": ["the first thread", "It has a niche of black stone to itself. On the first day there was one petitioner, they say, an old woman, and she would not come any nearer, for she thought that a throne must be hot. So somebody gave her the end of a thread to hold. That is all there was to it. There are nine books on the subject."],
		"ladder": ["the ladder", "It stands where the last thread hangs. Once a week somebody goes up with the new one and ties it to the beam, and comes down, and looks at the wall that is left. I have seen people look at a purse like that."],
		"mirrors": ["the three mirrors", "Three glasses side by side, for one is not enough. He is dressed before them by four people and a stool. The one on the left has been turned out by a finger's breadth, so that from the middle he does not see all three at once."],
		"coats": ["the coats", "Two coats, and each of them hangs on four pegs. I have had tents through my hands with less in them. The linings have been mended by somebody who loved the work, or the man. From a lining one can never tell which."],
		"clock": ["the water clock", "It drips, and when the float is at the mark the gong is struck and the doors are opened. Sometimes at one o'clock the petition is not finished. Then somebody holds a finger under the drip. It is in the duties of the post."],
		"reign.one": ["the first reign", "Seventeen years, and not one thread cut. He had thrown the Lizardmen out of a fortress up in the cold by Kold-Lod, and under the fortress there was gold. It is easy to be open-handed with what one has only just got."],
		"reign.two": ["the second reign", "Not three years, and a thread here and a thread there. The second had nothing left to give. People notice that sooner than one would think. We see it in the shop: first they stop coming in, and then they stop greeting."],
		"reign.six": ["the sixth reign", "Fifteen years, and more than half of them cut. This was Danyu, whom they call the Gardener. Whoever went away with nothing was given a young tree at the door. There are whole valleys of refusals, I am told, and in spring one can hardly get through for the blossom."],
		"reign.seven": ["the seventh reign", "Nine years, and hardly one of them cut. This was the Samyu who played: second only to the Damsel, they say. He heard everybody out with his fingers going on his knee, and said yes where the tune ended. The ledgers of those years are red. Everybody here knows the tune."],
		"reign.nine": ["the ninth reign", "Twenty years, hung as close as they will go, and nearly every one of them cut off at the height of a raised hand. Nobody has ever listened to more people. It has been called the just reign, and also the long one. The last thread is from the morning of the wedding. It is whole."],
		"reign.ten": ["the tenth reign", "Three years and a half, and the threads far apart. The bridegroom would not take the chair, so it was his brother who was carried in, and he was seven, and heard whoever had brought a story. At the end there is a gap of some weeks. After it the knots are another person's."],
		"reign.twelve": ["the white thread", "Between the red ones hangs a white one. One Manḍē the twelfth Sultan, Davit, whom they call the philosopher, came down, took the end out of somebody's hand, and stood on the stone, for as long as a petition takes, before an empty throne. What was asked is not in the record. The thread is whole from top to bottom. I should like to know who decided that."],
		"reign.now": ["the present reign", "Twenty-two years. From across the hall it is a red wall. Close to, one sees what it is: every single thing that anybody has asked for. I have known three houses go that way. They were the nicest people."],
		"reign.chalk": ["the sums in chalk", "On the bare wall after the last thread somebody has worked out in chalk how much of it there is. It comes to seven years: a stroke for each, and dots beside it to count by, one, two, three, up to seven. And each is a little wider than the one before. That is not arithmetic. I have done it myself, for customers."],
		"@Draw a finger along the threads": ["the threads", "It goes along the wall like wind through barley, and it has a sound. I would not have thought that anything a state owes could be in tune."],
		"@Take the end of the thread": ["the end of the thread", "It weighs nothing. Somewhere up in the vault a small wheel turned, and at the other end somebody, or a chair, had noticed."],
		"@Put an ear to it": ["the small end of something"],
		"@Strike the gong": ["the gong of the hours", "One stroke, and it went round the hall twice and out by the door. I have entered it as one stroke too many."],
	},
	# ------------------------------------------------------------------ where one waits
	"waiting": {
		"dial": ["the dial", ["(Lines of black stone in the lime, one to an hour, and three as fine as a hair between every two. At the foot of each as many beads of brass as it is hours since noon. Across them, in brass, the days: the longest below, the shortest above, and the straight one between them.)\n\n(By the door, in pencil, very small:)\n\nWe came at one."],
			"A ball of brass hangs in the arch behind one, and its shadow goes over the wall by these. So everybody in the loggia is told, by the house itself, and with great exactness, how long they have been here."],
		"columns": ["the twisted columns", "Sixteen ropes of one pale stone, turned to the left and to the right by turns, so that no two neighbours lean the same way. One begins to follow them with the eye, and is at the end, and begins again. It passes a quarter of an hour. I believe that they were ordered by the quarter of an hour."],
		"hearth": ["the fire in the tent", "This is the tent that Samyu had in the war, and the house has been built round it. The fire in it has not been out since. That makes a hundred and ninety-four years, and one person sitting up with it on every night of them. I worked out the wages. Then I worked out the wood, to have something smaller to write down."],
		"saddle": ["the saddle", "The first Samyu sat on this when they proclaimed him. There was no other throne. Nobody sits there now; the leather has kept the shape of him, and it was not a large shape."],
		"ring": ["the ring of the roof", "Ninety-six poles, I had been told, meet in a ring of bent wood with the sky in it. I began to count them. “Whoever counts them lets the smoke out before the count is done,” an old woman told me. I had got to nineteen. My eyes were running."],
		"salsabil": ["the water on the scales", "It comes down a slab cut in scales, so that it chatters, and the merchants have their places on either side. One can agree on a price here two paces from one's rival. It was the Spicers who paid for the slab."],
		"tiles": ["the wall of stars", "Below the niches the wall is stars, twelve points to each, in blue and sea green and white and brick. One begins to look for the one that is wrong. It is the room for people who have come to sell. They have a long time to look at it, and it has been found that they come down by about a tenth."],
		"jars": ["the jars", "White with blue, blue with gilt, sea green, and a green like the shade under ice, one to a niche. Nobody has counted them twice and got the same. I did it once, and wrote it down, and I shall not do it again."],
		"visitors": ["the visitors' cards", ["XIYŪGO XĀI, of the Miners.  To speak about the lower gallery.\nXIYŪGO XĀI.  To speak about the lower gallery. The second time.\n\nTHE AMBASSADOR OF VOTH.  With compliments.\n(On the back, in another hand: He counted the spoons.)\n\nA lady.  No card. Left a glove.",
			"THE GOLDEN TEARS, merchants.  To ask after an account.\nTHE GOLDEN TEARS, merchants.  To ask after an account.\nTHE GOLDEN TEARS.  An account.\nTHE HOUSE OF PLEDGES, by the harbour steps.  To wait upon the Grand Vizier, at his wish."],
			"The last one is ours. It is dated from the spring before last. Nobody at home told me that anybody had been here before me."],
		"panes": ["the coloured light", "The room has no colour in it but what the sun brings in by the glass. From two o'clock it goes over the south wall, and by five it has come to the east one. It is the best room in the house. I have never been so well entertained by being kept waiting, and I have noticed that I am being entertained."],
		"fountain": ["the still fountain", "The water hardly moves, and whatever comes in by the window lies on it as well. A petal had come in, too. Three of us watched it go round. When it reached the edge, the man on my left let out his breath."],
		"bells": ["the board of bells", "Ring one", "Nine bells, and on each a tongue of its own stuff, felt, velvet, rope, leather, so that in the dark an usher knows by the hand which room it is. I pulled the leather one. Two rooms away somebody said “At once, Excellency,” to nobody."],
		"rules": ["what the ushers know", ["Whoever is angry gets the Tile Room. It is the water.\n\nWhoever is important gets the Glass Room, and is told that it is seldom opened.\n\nWhoever is really important is not told anything. They are given a chair.\n\nWhoever weeps gets the tent. Do not speak to them. See to the fire.",
			"Nobody is told how long.\n\nShould anybody ask, it is always “directly”.\n\nWhoever comes in a brown coat with a pencil may go everywhere. Count things afterwards."],
			"The coat was my father-in-law's. I had thought that it looked like nothing in particular."],
		"spoons": ["the spoons", "Twelve hundred and twelve of them, each on two pins, and each turned a hair further than the one beside it. That was done so that a gap would show from the door. It can be seen from the door that there is none; and also, when one has looked for long enough, that the wall is moving."],
		"spoon": ["the one too many", "It matches. One spoon had been missing, and was brought back, and the day after that it was brought back again, by somebody else. Every pin on the walls has its own. So this one lies under the lamp on a cloth by itself, and is counted last."],
		"silver": ["the silver book", ["Spoons, 1,212.\nSpoons, 1,212.\nSpoons, 1,211. (Voth.)\nSpoons, 1,212. (Returned by the ambassador's servant, who asked us to say nothing.)\nSpoons, 1,213."],
			"It is counted every night. I know plate, and the odd one is no trouble to find: a third heavier than the rest, and a sun on the handle. They had told me about the number. The sun they had not mentioned."],
	},
	# ------------------------------------------------------------------ the hall of the two horns
	"feast": {
		"niches": ["the treaty cups", "One cup to a niche, with a lamp on either side, and a great deal of gold round it in which there is nothing. Each was drunk from once, when something was sworn. Some are two bowls on one bar, so that neither side could drink without the other. Those treaties are still in force."],
		"columns": ["the red columns", "Ten, of one stone, from the high plain, with their corners cut back in steps. They sent for masons from there to set them. The masons looked at the ceiling when it was up, and took off their caps, and did not say what they thought."],
		"floor": ["the rings in the floor", "Something has fallen into the middle of the floor and the rings are still going out from it. They have corners. It is only gold, beaten into black stone. I walked round it all the same."],
		"horns": ["the two horns", "Beaten copper, nine metres, resting on the gallery's rail and pointing at the high table. Whoever sits there feels them before hearing them. It is held to be an honour. Speeches here are short, and nobody has ever had to say that they should be."],
		"cloth": ["the cloths on the rail", "Five cloths, from five valleys, hung out for the day. The weavers' marks are along the lower edge, where the guests do not see them and the servants do. One of the five is from Theodiga and very old, and hangs a little apart, as grandmothers do."],
		"sun": ["the sun that is out", "A disc of black glass with all its light behind it. It is the sun as one has it here on most mornings in the season, with the giant before it. The only one that can be looked at, and everybody at the table does. The gold of the crown is leaf. The black is worth more: there is no other piece of that size."],
		"chasm": ["the way down", "Beyond the arches there is nothing, and a good deal of it. The river goes down there with a noise like an audience. The rail is at the height of my belt. After the second toast the footmen stand in front of it, without being told, with their backs to the view."],
		"embers": ["the warming bench", "Sixteen small fires, and over each a lid with a ring to it. Every ring falls on another note, so that the cooks know without turning round which dish has been looked into. They are lit two hours before the first guest sits down and go out when the last has stopped talking. The charcoal is measured out by who has been invited."],
		"green": ["the green wall", "It was white once, up to where the vault begins. Whoever has carried a tray round in there, where all is red, sees green spots when they come out, wherever they look, and pours beside the cup. For a hundred years the wall was scrubbed on account of it. Then somebody painted it green, and the spots were gone."],
		"mirror": ["the bronze by the door", "A strip of bronze beside the way into the hall. Every carrier looks into it in passing, to see that there is nothing in the face. By the door they come out of there is none."],
		"feathers": ["the feathered wall", "Black, I would have said. Then somebody went by with a lamp, and a blue walked along beside it, and behind the blue a green, and behind the green it was black again. It is all feathers, tied to nets. Every one of them was dropped and none was plucked, they say here. It took four reigns."],
		"tracks": ["the two ways in the floor", "Two ways have been walked into the bricks: from the stairs to the one door, and from the other door to the hoist. They do not cross anywhere. The second is the narrower, though it is the same people, and as many. Going back there is nothing to spill."],
		"gong": ["the servery's gong", "Strike it", "One stroke, and it means: clear away. I heard the whole passage draw in its breath. Then a head came round the door, looked at the table, looked at me, and said very kindly that they would count that as a practice."],
		"count": ["the count of the table", ["TARSḌĒ.  FOR THE ENVOYS, 64 AT TABLE.\n\nOut: 64 pilaf. 64 birds. 64 sweets.\nBack: 31 pilaf. 2 birds. No sweets.\n\nOut: spoons, 128. Back: 127.\n(Voth.)"],
			"What a house sends out is on the left, and what comes back to it is on the right. I have kept books like that for thirty years, only the other way round."],
	},
	# ------------------------------------------------------------------ the long passage
	"spine": {
		"window": ["the pale window", "Alabaster, in one sheet, and the afternoon comes through it like milk. This is the bright end. I turned over the little glass that I use for customers. They say that it is two minutes to the other, for anybody in no hurry."],
		"sultans": ["the four portraits", "Four Sultans over four benches, and each has been hung a little further into the dark than the last. The painter was the same for all of them. By the fourth one goes by the frame. I am told it is a good likeness."],
		"crossing": ["the middle of the passage", "On one side the great hall, on the other the Sultan's own rooms, and the bricks under my feet are of so many glazes that nobody could say whether it is a light floor or a dark one. Here it is still light, I said to myself. I said it again some way further on, and then I noticed that I was holding my hand out in front of me."],
		"dark": ["the dark end", "Here the lamps burn by day. I walked back twice to find the place where it stops being light. Everybody has tried. A scholar from Voth did it for nine days, with a candle in a box, and has it in print that it is near the middle, or a little before that, according to what one has on one's mind."],
		"urn": ["the vessel in the hollow", "Alabaster, thin enough to see a hand through. Up to the middle they are empty, and beyond it each has a lamp inside. I looked into the last of the empty ones. Somebody has laid a wick ready."],
		"river": ["the painted river", "It comes out of a rock no higher than my eyes and no broader than a finger: silver leaf, and blue over it. I laid a thumb on it and followed it along the wall, and after the third door it took the whole hand. Everybody does, said a woman with a broom. That is why there is so little left of the blue."],
		"tiles": ["the tiles", "Twelve glazes, from ivory to black. The tiler had a sack for every ten paces, with a little more of the dark in each, and a boy to draw. So there is one black star here at the bright end, and at the other, low down by the last door, an ivory one. Nobody has ever taken them out."],
		"mason": ["the ladder and the bucket", "A ladder, a bucket of lime, and a trowel standing upright in the lime. I let go of the trowel, and it stood. One can lift the whole bucket by it. He has only gone to ask about the blue."],
		"town": ["the painted town", "Walls and towers, and all of it no broader than a cart is long. Outside the gate stands a caravan that has been waiting to be let in for as long as the paint has been dry. I looked for the harbour steps, and for a certain house beside them. There is a piece of the lime off, just there."],
		"woman": ["the woman under the moon", "She has her back to the passage and her cloak over her head. The lamp boy goes by here four times a night. He told me that he has never yet looked to that side, and that he can say exactly what is there."],
		"sea": ["the end of the river", "It runs into a sea, and over the sea there is no sun, only a red that comes from below. On the far shore stand riders. I held up my lamp, which was no use: the painter has put no light on them anywhere but on the points of their spears. I counted seven on this wall and six on the other. Whoever goes out by the last door goes out between them."],
	},
	# ------------------------------------------------------------------ the wheel house
	"wheel": {
		"water": ["the black water", "Eight rooms stand round it, and in it, a long way down, hangs the dome. It is kept so still that people walk round it on their toes. I dropped nothing, and touched nothing, and all the same it moved when I breathed out."],
		"felts": ["the felt overshoes", "Eleven pairs, all of one size, and that is the largest. One does not walk over this floor, one polishes it. The officials do it with their hands behind their backs, like people on ice."],
		"mirrors": ["the mirror walls", "Slivers of looking-glass, set in lime, in stars and crosses. One looks for oneself and finds a sleeve here and a hat there. It was ordered whole, in sheets as high as a man, and came over the passes on mules, twelve crates, and eleven of them rattled. This is what somebody made of it."],
		"plumb": ["the plumb on its cord", "Twenty-five metres of red cord, and a gilt weight a finger over the water. The masons left it to show that the house stands straight. It has not touched yet. It is a finger now, says the man with the lamps; it was a hand in his father's time. Cord stretches, I told him. He looked at the walls."],
		"tree": ["the tree of birds", "Wind it", "Twenty birds on a golden tree, and the tree on a block of black marble. When it is wound each of them sings its line, one after the other, and then all twenty at once, and that is the end. Outside in the court there are some that do it for nothing. Those get the crumbs."],
		"sewn": ["the thing in felt", "Higher than a man with his arms up, sewn into felt and roped, and on the rope a paper: FOR HIM TO OPEN HIMSELF. It came in the twelfth reign. Six Sultans have said tomorrow. The first of them was a philosopher, and is said to have meant it."],
		"cape": ["the cape", "Yellow feathers, with stepped crosses in blue and red, sewn on one at a time from the hem upward. It was made for somebody with wider shoulders than anybody I have seen here. The ledger of gifts says: worn once, in the eleventh reign, to a funeral."],
		"salt": ["the salt", "A block as it was sawn out of the mountain, six hundred and fifty kilos at my guess, with the compliments of somebody whose name has got wet. One corner is licked hollow. It came by cart, and there must have been a beast tied on behind."],
		"globe": ["the globe from Yuni", "A present from the Order at Yuni: the giant, in black iron, with its rings. In the sky the rings are a line, since we live level with them. Here one stands a little below, and they open. I saw a chamberlain of sixty bend his knees, and straighten them, and bend them again, when he thought that he was alone."],
		"egg": ["the eggs on the sand", "From the Lizardmen, whose raids are in the ledger two rooms away. Seven, on warm sand, and there is somebody to turn them. Nobody has been able to say whether they were meant as a present or left here to be looked after. It has been twelve years. The sand is changed on Tarsḍē."],
		"clock": ["the Ancients' clock", "It is right twice a day, like the others of its make, and there is a man who knows which two times they are and brings visitors in accordingly. I came at the wrong moment. He was very much embarrassed, on its behalf."],
		"maps": ["the maps on the table", ["THE VALE OF XANADU, FROM THE PASS TO THE OUTLET\n\n(Along the northern edge, in red:)\nTo here in the third reign.\nTo here in the eighth.\n\n(Along the same edge, in pencil:)\nand back to here."],
			"It is a good map. It has been folded so often in the same place that the river has come apart, and the ford with it. Whoever governs by this has had some trouble with that ford."],
		"rehal": ["the book on the stand", ["OF THE BROKEN WHEEL\n\nThe Ancients hung it up there, that the Khan might have his dome in air. It turned. It turns now only as a dead leaf does. One sees it go over, every two hours and a half, and one spoke catches the light.\n\nEvery wheel that is turned down here is turned for that one. When the Song has once been sung whole, it will go round again.",
			"(In the margin, in another hand:)\n\nHow is it to be known that it was whole?"],
			"The margins of a holy book are the best of it. Whoever wrote that was fined, I am told, and then promoted."],
		"tea": ["the tea copper", "Take a cup", "Green, from the scarp, with salt and butter in it, and hot enough to be offered to an enemy. They tell one that the Sultan does not drink tea. They tell one a great many things about what he does not eat and drink, unasked."],
		"vines": ["the vine", "One vine, out of one tub. The Green Order sent it to Danyu, whom they still call the Gardener, as a stick in a wet cloth. It has been up the wall and over the ceiling since, and behind it is old gold leaf for a sky. There are nine gardeners for the vine. There is one person for the sky, with a feather, and hers is the harder work."],
		"knife": ["the pruning knife", "On a nail of its own, ground so often that only half the blade is left. It was the sixth Sultan's. Nobody may use it, except on this vine, and so once a year somebody does, and cuts their thumb, since the handle is worn to a hand that nobody else has got."],
		"opal": ["the opals", "Eleven hundred and four niches, and in each a light, black velvet and a stone. In six of them there is the light, and the velvet, and a hollow in the velvet. A fifth of what the Glaziers find is the Sultan's; the great one is the fifth of the best year. I have held opals for thirty years and have a way of not looking at them for too long."],
		"fifth": ["the book of the Fifth", ["Weighed at Lāiṭwāl in the presence of both parties.\n\nThe Glaziers: that they have been fair.\nThe Sultan's man: that they have been fair.\nThe Glaziers: that he has been fair.\nThe Sultan's man: thanks.\n\nThat somebody should buy better scales: agreed by both."],
			"In a good trade both sides cheat by the same amount and it comes out even. Here for sixty pages nobody has. I had not met with it before. I read it twice, like a novel."],
		"dreams": ["the register of dreams", ["Brought from the Hall of Dreaming on the long isle, where the blue monks write them down at the bed's foot.\n\nThat he was a bowl, and was filled.\nThat she knew the end of the Song, and was asked for it, and had her mouth full.\nThat there was a room more than there had been.\nThat there was a room more.\nThat it was only water, and he was not wet."],
			"The physicians set some store by it. There is a column for what became of the people. In that one somebody has written “well”, every time, in the same ink and at one sitting."],
		"starlamp": ["the lamp of stars", "A ball of milky glass on three silver wires, with one flame in it. I went round it, and there is not a hole in it anywhere; and it throws stars over the couches, and among them the wheel, whole. In the sky it is broken. The people who lie here look at it on the ceiling for as long as it takes, and some of them turn on their side so as not to."],
		"echo": ["the wall of flasks", "Flasks and lutes, cut in the plaster a hand deep, row over row and up to the ceiling, and in them nothing but air and a small lamp. They drink the echo. I clapped my hands, and there was one clap. I waited a little for the rest of it."],
		"case": ["an open case", "Leather without, velvet within, and in the velvet the hollow of a lute with a longer neck than any of those in the presses. I compared. The clasps are bright. Somebody opens it, and shuts it."],
		"swords": ["the blades of the Violet Storm", "The order of the sword and the bow; they make no war, the Decree forbids it. They ride out and chase raids. The long ones are for when one of them has lost the horse. All twelve have been ground so lately that I kept my hands behind me. Nobody could show me the entry for the grinding. One of the monks said that it is what they do instead of singing."],
		"phials": ["the medicines", "They are arranged as a person is. What is for the head stands on top, and for what is good for the feet one has to stoop. Every morning somebody walks along them and smells at each. In the row that is for the heart one was missing. It stood on a table by itself, with a spoon in it, and the spoon had been used."],
		"body": ["the picture over the drawers", "Somebody cut open like a house; or a house that stands there like somebody. In the breast is a drum, and in the belly there are four cooks. Everything goes down, by the stairs and by the canal, and only one goes up, very small, with a lamp. Under the dome it is white. I asked whether that was still to be done. No, they said. That is how it was found."],
		"scales": ["the great scales", "A beam five metres long. At the turn of the year he sits down in the one pan, and coin is poured into the other until he rises, and it goes to the poor of the town. I have stood in that queue. We used to say to each other: eat well, Sultan."],
		"drawers": ["the drawers of the physicians", "The white lilies' own drawers, a label to each, and the labels turned in, so that nobody can learn what somebody has by watching which is opened.", [["lozenge", 3], ["linen", 1], ["bead", 1]]],
		"hoist": ["the litter's hoist", "Try the gate", "A floor of cedar on four chains, for the litter with somebody in it. It was at the other end. I stood at the shaft and listened. It breathes a little, warm, with tallow in it, and a long way below someone was counting steps under their breath.",
			{"then": ["hoist:down", "Three metres of plank on four chains. It is scrubbed every morning, and there are four places where that does not help, two before and two behind. I put my foot in one of them. It fitted. Between the four the wood is as good as new: whatever is carried there has never touched it."]}],
		"robes": ["the robes of state", "The room is all mirrors with doors, and in the presses hang the robes, crimson, by the metre. In a corner stands a red column that is much too fat. I put my hand on it, and whoever was going up inside it stopped, until I had taken it away."],
	},
	# ------------------------------------------------------------------ the sultan's own rooms
	"sultan": {
		"@Draw it aside": ["a sheet between the shelves", "The others lie folded. This one hangs on a rail between the shelves, as if to air. It is dry, and the rail over it has been greased."],
		"ring": ["the painted sky", "The passage round the well is a day long. It is dawn in the east and noon in the north, and here in the south it is night, all of it lime and pigment. He has himself carried round when he cannot sleep, always the same way about. The bearers call it a week's work."],
		"day": ["his day", ["Is woken.\nIs asked whether he has slept.\nIs dressed.\nHears a petition (Manḍē).\nHears nothing (Ṭyūsḍē, behind the lattice).\nDines.\nIs asked whether he has dined.\nRests.\nIs carried in the garden, if dry.\nThe Feast (Sa'arḍē).\nIs undressed.\nIs left."],
			"Twelve lines, and in seven of them something is done to him. He hears, he dines, he rests. I went down it again with the pencil, for one that he might have thought of himself."],
		"litter": ["the litter", "Walnut, black lacquer, undyed silk and a roof of leather, to be carried by four. It is lighter than it looks, and has been made lighter three times. The poles are two years old. There is a rack for the old ones behind the stable, and nobody goes near it with visitors."],
		"peacock": ["the bronze peacock", "Bronze, its tail let down, and its head up, as if somebody had called it by its name. It has no colours at all. It is the one creature in the house that seems to have been asked."],
		"hoist": ["the platform", "Try the gate", "This is the upper end of it. The chains go up over two wheels and down again into the dark. When it is let down with him the lamps in the passage underneath lean over a little. One of the winders told me that. He said that it was the draught, and then that it was not.",
			{"then": ["hoist:down", "The platform is away. The chains stand quite still in the shaft, and over seven metres of nothing there is a square of light with the corner of a carpet in it. It is further than I had thought. He does that several times a day, sitting down, looking straight ahead."]}],
		"dice": ["the low stool", "The floor, the beams, the holes in the walls, everything is laid closer and smaller toward his end, and the table is high here and low there. When he comes in and sits down over there he is a giant, and I had my chin on the cloth. He plays with ambassadors. It is a well-known fact that he always loses.", "Sit down at the small end", {"to": [17.6, 1.05, 5.0]}],
		"pair": ["the pair of dice", "Bone, two of them, and worn so round that they run on for a while after they have been thrown. The table is a hand higher at the guest's end than at his. I set one of them down over there and took my finger away, and it went to him by itself."],
		"cups": ["the cups in the wall", "White cups, turned down, each in a hole of its own. Whoever loses drinks the milk, and then the cup goes in the wall. Four hundred and fifty-five, and every one of them is the Sultan's. One stands the right way up. I asked who it had been, and they began to talk about the milk."],
		"quipu": ["the knotted wall", ["(Cords, more than two hundred, on a rail to either side of the door. A knot is a sum; red, that it is owed. Nothing here is not red.)\n\n(On a tag of bone at the end of the last one:)\n\nHe asked me to stop.\nI said that I could stop tying."],
			"I have the same thing at home, in a book, in ink. I had never thought what it would be to have it for curtains."],
		"form": ["the robe for no day", "A robe hangs ready for every day of the year but one. The press for that one is empty and has a lamp in it. I asked which day it was. “He chooses it,” they said. “Later in the year.” They have said it every year for eleven years."],
		"year": ["the coats", "They begin in raw silk and go down the wall, a shade browner for every day that is shorter, and the browner the cloth the more gold there is on it: on short days he is seen by lamplight. In the darkest of them there is gold for eighty quds, and a whole winter of four women's eyes. It is worn once, and changed at supper."],
		"calendar": ["the board of days", "Seven rings of fifty-two holes, and a peg of bone. It is moved on in the morning, before he is woken, and by the peg they know what he will be wearing. I asked what would happen if somebody forgot. Nobody had ever thought of it. A little later I saw one of them go back and look."],
		"boots": ["fourteen pairs", "Kid, from cream to black. One looks at the soles first. In every pair the left heel is worn down on the outside by the thickness of a coin, and in one of the seams there was grass. He is carried everywhere, so I asked whose they were. “His,” they said, and took the pair out of my hand."],
		"turbans": ["the turbans", "On their shelves, by weight. The great one is wound out of forty metres, on wire, and can be worn for an hour. The one at the end is grey, and is soft, and has been washed. It is at the height of his hand. All the others are at the height of somebody else's."],
		"bed": ["the barge", "It lies on a floor of black and white stone that parts before the bow and closes again behind. Silk, cushions, gauze the colour of smoke. The sheets are turned down every evening, along the same fold. They showed me the fold: it is fourteen years old. The bed is without price, and I should say it is as good as new."],
		"bay": ["the window", "Five arches, a pane of colour over each, and a seat that goes round under them. It has no glass and no shutters. I asked what is done about that in winter. “Nobody sleeps here,” said the valet. Then we both looked at the water for a time."],
		"bay.seat": ["the left-hand end of the seat", "All the way round the silk is like new, and at this end it has been sat through to the wool. The cushions are pushed to one side. From here one looks down on the path, and on the steps in the clay, as far as they go.", "Sit down", {"to": [34.0, -7.3, 28.0]}],
		"stars": ["the stars of one night", "Bits of glass let into the dome, one for each star that he had learnt the name of when he was a boy. There are not very many, and they are not the bright ones. I stood under them for a while and tried to think who had taught him, and whether that person is on any list that I have seen."],
		"bath": ["the bath", "Scales, each as broad as my hand, black at the floor and white at the crown, with all the colours of a deep place in between. Here and there is one with copper in it, which is grey until one walks past. I walked past, several times. Under “walls” I have written: tiles."],
		"crane": ["the chair on the crane", "Turn the winch", "The seat has been padded, and padded again, each time by a better upholsterer. The winch makes no sound whatever. That cost more than the crane."],
		"plain": ["the plain room", "Whitewash. A cot that has been slept in, a stool, a bowl with a little milk in the bottom, a grey coat, a pair of felt slippers side by side. The window looks down on the clay where he walked once. It is on no plan, and I have been asked to put a figure on everything. Cot, eleven quds. Stool, two. I have not written it down."],
	},
	# ------------------------------------------------------------------ the divan and the library
	"divan": {
		"cat": ["the cat on the lake", "It sleeps on the Lower Lake, which is the only level place in the country. At the last sitting they moved two villages so as not to wake it. The villages have been put back since. One of them, I should say, a little too far to the north."],
		"great": ["the great book", "The Song from its first word: two columns on the left, a picture on the right, and gold wherever there is no word. A spring throws stones into the air, and a dome stands over caves of ice. The sun in it shines among stars. I asked the reader what hour that would be. He said that the Song does not say."],
		"glasses": ["somebody's spectacles", "Horn, and folded, on the left-hand page, at the end of a line. The next line begins on the right-hand page, under the cat. He will have thought it over, and gone to lunch."],
		"cat.book": ["the cat on the book", "It lies on the right-hand page, in the one piece of sun that there is in the room. There is a mirror on the roof that is turned all day long, so that the sun shall stay on the book. The reader has written down where he had got to. He is allowed to turn the page, he said, but not the cat."],
		"realm": ["the realm in stone", "Every hill is where it is, and the lake is a piece of lapis. Eight officers sit round it, and half of them have the country before them upside down. One of those has asked for it to be turned. It has been put to the vote every spring since: four and four."],
		"eye": ["the eye in the dome", "There is a second dome over this one, with windows, and between the two a mirror that a weight turns after the sun. So one piece of the country is always in full daylight, and it moves on by about a valley an hour. The minutes never mention it. The roads have been built in that order."],
		"seat": ["the empty seat", "He is always present, so there is always a seat. It is dusted before each sitting and looked at during it. I have sat across a counter from people who were speaking to somebody who was not there. They were all much more honest than the ones who came with a friend."],
		"minutes": ["the minutes", ["ṬYŪSḌĒ\n\nPresent: eight. And His Majesty (seat).\n\nThe Treasury: that there is nothing.\nThe guard: that nothing will not do for the north road.\nThe Vizier: that nothing can be moved from the baths to the north road, but then there is nothing for the baths.\nThe Keeper of Waters: that there is enough.\nOn being asked of what: enough.\n\nResolved: a dinner."],
			"There is a mark in the margin by the last line, made with a thumb nail. I think that it was the Vizier's. It goes through to the next sheet, and the next."],
		"ear": ["the ear behind the lattice", "Listen", "A brass flower at the lattice, and a cushion before it, and one puts one's head in. Below in the empty room something ticked. It was my own pencil, which I had put down on the table an hour before and which was rolling, a little at a time, toward the lake."],
		"heard": ["what has been heard", ["That it will not do.\nThat it will have to do.\nThat it will not do. (The same.)\nThat somebody should tell him.\nThat somebody has told him.\nThat he knows.\nThat he does not know that they know.\n(Here nothing for a page.)\nThat it will have to do."],
			"There are four lattices with a lamp behind each, and the officers have never been told which is the one. Beside the couch lies a knitting needle. I do not think that the Sultan knits."],
		"abacus": ["the counting frame", "Push a bead across", "Six metres of it, and two people to work it. I pushed one bead, on the last rod, a unit. Somewhere upstairs a chair was moved back. I pushed it home again. It is only a unit; but I know the sound of somebody who has the whole sum in their head."],
		"wheelso": ["the wheel of what is so", "Lean on it", "Two wheels of books, higher than the gallery. This one is for what is so. It goes round by itself for a good while, once one has leaned on it. It has the same shelves as the other, and the same backs to the books. One has to know at which of the two one is standing."],
		"wheelsaid": ["the wheel of what is said", "Lean on it", "This one is for what is said. It is heavier by about a third, and somebody has oiled it."],
		"song": ["the Song on the ceiling", ["(One line of letters, wound inward, seven times round a dark blue sky, and as large at the end as at the beginning. It breaks off where the light comes in, in the middle of a word.)"],
			"They read it in the sounds, and what it means they have had to work out since. Some of it is quite certain: there was a dome, and a river, and a woman wailing. Then somebody came to the door, about some business, and after that there is no more. It is the only passage on which all the commentaries agree."],
		"held": ["a small blue book", ["HELD OVER.\n\nWhoever is never contradicted cannot know what he thinks.\n\nThe gate stands open all day so that it may be shut at night.\n\nI asked for an honest man, and eleven applied.\n\nIt is said of me that I am wise. I have asked that it be looked into.", "(The other pages are empty, and numbered. Inside the cover:)\n\nDAVIT,\nthe second of that name.\nTo be returned."]],
		"lizard": ["the chronicle", ["THE YEAR OF THE LIZARD.\n\nGihon had six kings in one summer. In the autumn it had none.\n\nThere came to Erewhon’s aid the Flashing Eye, the Monks, the Beacon, the Viridian Thought, the Iridescent, the Azure Dream, the Violet Storm, the White Lily, and\n\n(Here somebody has gone over half a line with ink, and then again.)\n\nwho came first."]],
		"returned": ["the case that came back", ["RETURNED FROM LONGSONG, WITH THANKS\n\nThe Brothers have compared it with their own. They do not wish to say in how many places it differs.\n\nThey do not wish to say from what."],
			"The case has been opened and shut again, and the seal set exactly on the place of the old one. In my trade that is done when something has been taken out. In theirs, says the librarian, it is done when something has been understood."],
	},
	# ------------------------------------------------------------------ the court of cups
	"cups": {
		"birds": ["the birds", "Two, green, in a cage each, and all day long they have the water to listen to. When it is turned off for the scouring they go on with the tune by themselves, a little flat, and somebody always comes running to see who has turned it on."],
		"bowl": ["a bowl on the stair", "Lay a finger on it", "Eighty-one bowls, each running over into the one below, and each with its note. I held my finger to one of them and it left the tune. It is astonishing how quickly one hears what is missing. I took the finger away, and it came in again as if nothing had been said."],
		"stair": ["the stair of bowls", "Blue at the foot and white at the head. The big notes are at the top, where nobody can reach, and the gardeners' boys do the others with a finger, for a new tune, each standing on his own step."],
		"bells": ["the bells on springs", "Nine, with a colour under each, for the rooms of the wheel and one for the bed. The six valets have learnt to hear in their sleep which one it is. The ninth rings every night at the same hour, twice, softly, and has done for years. It is not for anything. They ring back."],
		"halves": ["the line through the room", "Brass, along the floor, up the wall, over the ceiling and down again. On the yellow side sleep the four who carry him, and on the blue side the two who dress him. Each side says that the other has the easier half of him."],
		"boots": ["the boots", "Seven pairs along the wall, brushed. The golden ones are on the table. They have never been on the ground; one can see that by the soles, which are as black as on the day when they were cut. “He can't see it either,” said the valet. “But he knows.”"],
		"sheet": ["the chair under the sheet", "Somebody has put a sheet over this one, and has pinned it. By the shape there are horns. I lifted the corner far enough to see a tag: “Fellgangs. With thanks. Not to be shown until we know for what.”"],
		"chair.voth_court_sun_throne": ["the chair from Voth", "Eight-sided, gilt, with a sun on top of it and a roof over the sun. They had to leave off a part of it to get it in. The ambassador comes by now and then, looks at the one from Iziz beside it, which is a hand higher, and asks after the part."],
		"chair.iziz_vassal_governor_throne": ["the chair from Iziz", "It is a very good chair, and of a kind that the Izani give to governors. The letter with it said that it was a chair for a king. Somebody here can read furniture. It stands a little further back than its fellows."],
		"chair.br_court_quetzal_council_throne": ["the chair of the Beast Riders", "Mahogany and bone, and a crest of feathers as stiff as a fan. It came with a word of advice: not to put it where the wind can reach it, since it was made for people who are used to leaning."],
		"chair.kimr_court_hawrog_skull_throne": ["the chair of the Kimr", "Two tusks, and the skull of an ox that must have been as large as a shed. A king of theirs has to have eaten the heart of it. The accompanying letter hopes that he will enjoy the chair, and says nothing more. It was read aloud here twice."],
		"chair.korona_court_tepui_whistle_throne": ["the chair from Korona", "There are five pipes in the back, and no metal in it anywhere. Whoever leans back is played by the wind. They sent somebody with it to explain which way it has to face. He looked at the room, and at the windows, and went home without having unpacked."],
		"chair.tabisti_court_ahedman_throne_divan": ["the chair of the Tabisti", "Elm and glazed tile under a high canopy, and broad enough for a conversation. It is the only one of them that he sat in. He is said to have got up again by himself, and the valets have a word for that day."],
		"chair.ria_sovereign_throne": ["the chair from the crooked coast", "It has no legs. The coast that it comes from is all inlets, and nobody there has ever seen a floor that was level. So it is a block, gilt down to the ground, and brings two steps of its own to stand on. They had not asked about ours."],
		"chair.vrivolci_hero_council_throne": ["the chair of the Free Giants", "There are two seats in it, one for a giant and one, high up at the side, for whoever speaks to him. They did not know what size a Sultan is. They had heard, they wrote, and had taken care."],
		"chair.dv_throne_mepe": ["the chair from the seven gorges", "Seven kingdoms, and none of them is a day's walk long. This is the chair of one of the seven. The other six have asked, in six letters, whether it is the best of them."],
		"chair.coyote_court_runnerbird_throne_bench": ["the bench of the Coyote people", "Five feathers stand on the back of it, black and white, from a bird that hardly uses them. It is a bench: a chief of theirs sits with somebody next to him. Here one cushion has been laid on it, in the middle, so that the question does not arise."],
		"chair.guari_court_bench_throne": ["the bench of the Guari", "Stone under white lime, and five knobs along the back, of which the middle one is gilt. It took nine men and a sledge, and the floor under it has been shored up from below. I have seen it from below, too. It is just over the table where the valets play cards."],
		"chair.hykkousoi_court_nacre_throne": ["the chair of the Hykkousoi", "Mother of pearl, laid so fine that it seems wet. They were lords of a sea once, and one may sit in that chair and hear about it. There are nineteen pages. Nobody has thought of asking what became of the ships."],
		"chair.yuni_court_hyperboloid_throne": ["the chair from Yuni", "Round its foot stand eight rods, every one of them straight, and what one sees is a waist. The Order had a demonstration sent along, with a string and two hoops. I tried it for a quarter of an hour. The usher tells me that everybody does, and that nobody has yet sat down."],
		"chair.yonni_court_twin_throne": ["the double chair of the Yonni", "For two who rule together. The two seats are alike to a hair, and behind them two spears are crossed, so that neither of them can lean back without the other. It has been said here that this would be an improvement on eight officers. It was said quite low."],
		"chair.islander_buffalo_horn_chief_stool": ["the stool of an island chief", "The smallest of the lot: a stool like a drum, and a pair of horns to it, white from hands. He had it from his grandfather. The others were made to be given. He gave his own."],
		"stool": ["the milking stool", "Eighteen kings heard of a man who will not stand if he can sit, and had the same idea. Sixteen of the chairs are here; two would not go through the door. In the middle is a milking stool, for company, and the light falls on that. One sits very well on it, and is looked at from all sides by empty chairs.", "Sit down"],
	},
	# ------------------------------------------------------------------ the physicians' garden
	"upper": {
		"water": ["the black water", "It lies a hand's breadth under my hand, and it is level, all the way along. He said that the path went uphill. So they put this beside it, to show him. He looked at it for some time, I am told, and said that the water went uphill as well."],
		"bridge": ["the bridge", "Flat, and wide enough for eight people with something between them. For a garden where one man was meant to walk up and down by himself, somebody has thought a good way ahead."],
		"prints": ["the footprints", "He came once, when the clay was wet. There are seventy-eight of them, a long heavy foot, turned out. By the thirtieth they come closer together. Nobody is allowed to rake here. I walked beside them as far as they go, and was careful, I do not know why, to keep in step."],
		"chair": ["the marks of a chair", "Here the steps stop, and here are the four feet of a chair, pressed in deep. From this place one sees for the first time what lies at the end of the walk. He sat and looked at it. Then he was carried back."],
		"trees": ["the sixteen cypresses", "Planted one at a time, each in the week in which there was a new Sultan. The oldest have their heads in the sun and the youngest has not, and one reads off them how long everybody stayed. The gap that one notices is between the eighth and the ninth. Round the foot of each stands what he was fond of. Round the sixth it is cabbage. He had orchards planted all over Xanadu, and nobody had ever thought of asking him what he liked."],
		"line": ["the red line", "The gardener has laid out the next place with a string, as a good gardener does. It is red. He was given the end of it, he says, by somebody from the hall. He says it as he might tell one where he gets his dung."],
		"hole": ["the seventeenth place", "Seven cuts of the spade to a side, the earth beside it under a cloth, and the moss set aside in squares, to be put back. It was dug in the first year. It always is, so that nobody has to be seen digging. The gardener has been told that it is for a lemon tree."],
		"pot": ["the tree in the pot", "It stands behind the corner of the tower, where one does not see it from the path: a cypress, as high as my shoulder. It has been repotted lately. It is doing very well. He asked me not to put that down."],
		"fall": ["the wall of water", "It comes down a black stone without a sound. The stone has been leaned back a little further, and then a little further, until nothing more was to be heard. What he had asked for was to have it stopped. Everybody here is very proud of the stone."],
		"blue": ["the blue border", "Blue things, all along, since blue is good for the breath. In front of each stands a pin with beads on it, and they are not a price. I went by six of them before I understood that. I am not used to a row of things with little numbers that is not for sale."],
		"dose": ["the last pin", ["(On every pin in the border as many beads as one may take drops: three, six, two. On the last of them one, and that one is red.)"],
			"It has no name on it. I asked the gardener what the plant was. “That's not from the physicians,” he said. “It was here before.” There is a very low rail round it, of the kind that one puts round a child's bed."],
		"pears": ["the pear trees", "Trained flat, five arms to a tree, like candlesticks. Nothing ripens in this shade. The physicians think well of that: fruit on the bough is good for the eye, and off it, for him, it is not good."],
		"count": ["the rods of beads", ["(Ten rods with ten beads on each. A bead is one time up the path and down again, and all hundred are the cure. Ninety-nine beads are at the left. One is at the right.)"],
			"The one was moved on the day on which the frame was hung up, by the carpenter, to show how it is done."],
		"bronzes": ["the bronzes along the water", "On low stones along the walk, in bronze, half as large again as life: a grape. An almond. A date, a fig, an egg, a small honey cake. Each is what one has walked off by the time one gets to it. I have an idea that none of the physicians has ever been hungry."],
		"cake": ["the silver cover", "Lift it", "A honey cake, still warm. It is put here every morning, at the far end, so that there should be something to walk to. Every evening it is gone, and he has been nowhere near. It is good cake. I put the cover back as it had been."],
		"roar": ["the rail at the end", "Here the garden ends over the Chasm. She stands up out of it, as high as the tower, and has turned her back. The physicians had this end walled off, because it might upset him. Then they had it opened again. On the days on which he was carried here he had been asking for it."],
	},
	# ------------------------------------------------------------------ the head of the waters
	"tower": {
		"lamp": ["the lamp in the niche", "Lamps stand in niches like this all through the old walls, and all of them are lit. This one is not. It is one of the lamp room's: dark glass, a bronze foot, and on the foot, scratched with a nail, 417. The wick is new, and there is oil in it to the brim.", {"till": "lamp:seen", "sets": "lamp:seen"}],
		"gate": ["the two black doors", "Tarred, nailed, and they do not quite meet. The whole light in here is what comes in between them. The town calls it the back door and does not use the street. In here it is the Gate of Going Out. In a hundred and ninety-four years it has been opened sixteen times."],
		"seals": ["the seals on the doors", ["(Across the joint, one under the other, sixteen seals of wax as broad as a hand, the lowest nearly black, the highest red. Fifteen are broken down the middle. The last is whole.)"],
			"Each was laid over the joint when the doors had been shut behind somebody, and the next one to go out breaks them all. That is how it is known who it was. I put out my thumb, to try the wax, and took it back."],
		"sill": ["the threshold", "Every sill in this palace has a hollow in it, some as deep as a plate. This one has an edge that one could cut bread on. I have stepped over it in my mind several times since."],
		"pipes": ["the lead pipes", "Eight of them, as thick as a leg, wet with cold, and round each as many rings as it has a number. Everything that runs, falls or boils in the house goes past here. One has to stand still, in this room of all rooms, to hear how much of it there is."],
		"bier": ["what they are carried on", "I turned the blanket back. Oak, and it has been let out twice; the new wood is paler. The eight straps hang on the wall. I sat on the end of it, since there is nowhere else, and got up again. Somebody had aired the blanket.", "Sit down"],
		"shoes": ["the shoes along the wall", "Eight pairs, of felt, so that nothing is heard. They are of eight sizes. That is, they belong to somebody. There are eight men in this house who know that their shoes stand here, and who have their dinner with the others."],
		"stairs": ["the broad stairs", "Broad and low, for eight people and what they carry. Nobody could miss a step on them in the dark. On every other stair in the palace they have thought of who goes up."],
		"pipes.organ": ["the pipes", "Two hundred and fifty-six of them, lead, black, with gilt lips, in ranks to the ceiling. When the tank goes over they all breathe out together. It is not music, says the Keeper. It is what is left when one has taken away everything that people put in. I noticed that I had taken my hat off."],
		"stone": ["the walls of stone", "Marble, sawn a finger thick, so that the day comes through it. I put my hand against it from inside and saw the bones. From the town it is six pale windows and a good deal of brick. We had always taken it for a store room."],
		"tank": ["the tank", "It fills for a minute, goes over by itself, and is empty in half of one. Nobody does anything. Down in the court a fountain stands up. The Keeper was drinking tea. She had not looked round."],
		"wheels": ["the eight wheels", "One to a colour, and nothing written on any of them. Whoever turns one has done something to somebody a long way off, and it takes a minute before anybody cries out."],
		"book": ["the Keeper's book", ["(Hand after hand, back to the first, and every one of them a woman's. The newest:)\n\nIn from the river, 300. Out by the town pipe, 275. Down the drain, 25. It comes out even, and I have told nobody that it does.\n\nThe Vizier's clerk was here. He wished to know what it would cost to have less.",
			"(And an older one, further back:)\n\nThe gate was opened below at the second hour. I shut the violet one, so that there should be no noise. Afterwards a little girl sat out there on the step until it was dark. Let her down some bread on a string, through the slit. She called up to ask whether it opens from outside."],
			"It has a very long ribbon in it. I read on until somebody coughed.", {"hand": true}],
		"basin": ["the basin", "The upper half of the egg is lime and the lower is water, and one stands on the rim between, with a dome over one's head and another under one's feet. The Keeper says that the sky in it is a finger deeper than the other."],
		"noon": ["the wire in the wall", "The sun comes in by the eye in the crown and goes round the wall, and a wire of bronze marks how far down it gets. On the longest day it comes as far as the walk, and stands there for a moment. It has never yet touched the water. The Keeper goes up every year to see that it does not."],
		"rods": ["the eight rods", "Bronze, and they go down to eight mouths, each as deep as somebody has thought that it mattered. When the water sinks they fall dry one after the other."],
		"marks": ["the marks on the wall", ["(Eight rods, a ring on each at the height of its mouth. From the highest:)\n\nthe Roar\nthe Breath\nthe Still Water\nthe Turning\nthe first garden\nthe Dome's shadow\nthe Lamps\nours"],
			"So it has been settled in advance who is to go without first. Upstairs they have asked what the rings mean, and have been told: rings."],
		"@Turn the crimson wheel": ["the crimson wheel"],
		"@Turn the gold wheel": ["the gold wheel"],
		"@Turn the saffron wheel": ["the saffron wheel"],
		"@Turn the green wheel": ["the green wheel"],
		"@Turn the turquoise wheel": ["the turquoise wheel"],
		"@Turn the blue wheel": ["the blue wheel"],
		"@Turn the violet wheel": ["the violet wheel"],
		"@Turn the white wheel": ["the white wheel"],
	},
}


# ------------------------------------------------------------------ how a zone's things and its words come together
static var here := {}          # zone -> what its builder has put there (z.thing). cd_things.gd fills it before anybody asks


static func table(zone: String) -> Dictionary:
	for t: Dictionary in [W, House.W, State.W, Ground.W]:
		if t.has(zone):
			return t[zone]
	return {}


## what is said of one of a zone's things: by its id, with or without the zone's name before it, or by the id its whole family has
static func entry(zone: String, id: String) -> Array:
	var t := table(zone)
	for k: String in [id.trim_prefix(zone + "."), id]:
		if t.has(k):
			return t[k]
		var fam := k.rstrip("0123456789")
		if fam != k:                   # (one of several: by what all of them are called)
			for q: String in [fam + "#", fam.trim_suffix(".")]:
				if t.has(q):
					return t[q]
	return []


## the options at the end of an entry
static func more(q: Array) -> Dictionary:
	return q[-1] if not q.is_empty() and q[-1] is Dictionary else {}


## a kind of things that sounds right behind "Look at", "Take": the names have their articles with them already
static func of(zone: String) -> Array:
	var out: Array = []
	for t: Dictionary in here.get(zone, []):
		if not str(t["kind"]) in ["look", "read"]:
			continue
		var q := entry(zone, str(t["id"]))
		if q.is_empty():
			continue
		var o := {"zone": zone, "kind": t["kind"], "id": t["id"], "name": q[0], "p": t["p"], "reach": float(t.get("reach", 2.6)), "say": ("Read " if t["kind"] == "read" else "Look at ") + str(q[0])}
		if q[1] is Array:
			o["pages"] = q[1]
			if q.size() > 2 and q[2] is String:
				o["note"] = q[2]
		else:
			o["text"] = q[1]
		o.merge(CdShapes.of(zone, str(t["id"])), true)
		o.merge(_placed(more(q)), true)
		out.append(o)
	return out


## (a hint's places are written as three numbers, and wanted as a point)
static func _placed(m: Dictionary) -> Dictionary:
	var o := m.duplicate()
	for s: String in ["seek", "along", "mark", "toward"]:
		if o.has(s) and o[s] is Array:
			o[s] = Vector3(o[s][0], o[s][1], o[s][2])
	return o


## what one of the builders' own uses is called, and what is thought of it: by its prompt, or by the thing that stands where it is
static func hint(zone: String, prompt: String, at := Vector3.INF) -> Dictionary:
	var t := table(zone)
	var q: Array = t.get("@" + prompt, [])
	var out := {}
	var near := 0.75
	for th: Dictionary in here.get(zone, []):
		var d := at.distance_to(th["p"])
		if str(th["kind"]) in ["use", "sit"] and d < near and not th.get("act") is Callable:
			var e := entry(zone, str(th["id"]))
			if not e.is_empty() and str(th["kind"]) == "use":
				near = d
				out = {"id": th["id"], "name": e[0]}
				if e.size() > 2 and e[2] is String and e[2] != "":
					out["text"] = e[2]
				out.merge(CdShapes.of(zone, str(th["id"])))
				out.merge(more(e))
	if not q.is_empty():
		out["name"] = q[0]
		if q.size() > 1 and q[1] is String:
			out["text"] = q[1]
		out.merge(more(q), true)
	out.merge(CdShapes.of(zone, "@" + prompt), true)
	return out
