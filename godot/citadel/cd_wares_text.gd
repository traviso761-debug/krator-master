extends RefCounted
## WHAT CAN BE CARRIED IN THE CITADEL, WHAT STANDS OPEN TO WHOEVER LOOKS, AND WHAT THE VALUER HAS TO SAY OF IT (PLAN.md 9). The hands that draw these are in
## cd_wares.gd (the small things) and cd_holds.gd (the chests); the voice and its rules are in cd_words.gd. *(p)*: all of it is proposed.
##   LIST     a thing one can carry: [id, name, kg, category, what it is made of, how many to a place, what is said of it, (a page to be read)]
##   HOLDS    by zone, a chest that opens: where it stands ("at": x and z of the catalogue's piece that it replaces, or "p" and "yaw" for one of its own),
##            whose it is, what is said over it, and what is in it
##   FORM     the long form: a place, what it would cost in days of work, and a remark. A line is entered when one has looked at enough of the place

const PRE := "citadel_"
const BROUGHT := ["citadel_warrant", "citadel_long_form", "citadel_pencil"]

const WARRANT := "To LEK, of the House of Pledges, at the harbour steps.\n\nYou will put a figure on everything that stands, lies, hangs or runs within the wall, on the long form.\n\nYou will be let in everywhere. You will not be told why.\n\nThe Grand Vizier.\n\n(And under it, by hand:)\n\nCount the spoons."
const BILL := "THE HOUSE OF PLEDGES, by the harbour steps, to the Household\n\nFor one candlestick, silver, without its fellow, as supplied: 400 quds.\n\nSecond reminder."
const BILL_SAND := "Sand, washed and sieved. Forty sacks. To be delivered by night, at the small door.\n\nPaid.\n\n(In another hand:)\n\nHe asked whether it was for a garden. I said yes."
const ACCOUNT := "THE DOME, WEEK OF THE FEAST\n\nRoses, 4,000.\nMen to throw them, 12.\nMen to pick them up, 40.\nHoney for the bees, the roses having been cut.\nA poet, for the bees.\n\nCarried forward."
const SEWN := "…and the soup is good on Ṭyūsḍē. On Vensḍē it is the same soup. There is one here from Lāiṭwāl who can do the noise of a door. We are on the wall by night, and it is quite quiet, one sees your roof if one knows where. Do not send the blue ones, send the thick ones…"

const LIST := [
	# ------------------------------------------------------------------ what the Valuer came with
	["warrant", "warrant", 0.02, "goods", "paper", 1, "They have spelt my name right. The tax has never managed that.", {"title": "The warrant", "pages": [WARRANT],
		"note": "The seal is real. I had my thumb on it before I had read a word. It was brought by a boy who had been told to wait for an answer, and I could see that nobody had told him what he should do if there was none."}],
	["long_form", "long form", 0.30, "goods", "paper", 1, "The long one. It is for a house that means to be pledged whole."],
	["pencil", "pencil", 0.005, "goods", "wood", 1, "It was a new one on Manḍē."],
	["lamp_417", "lamp 417", 0.80, "goods", "bronze", 1, "Four hundred and seventeen. It is smaller than I had been told."],
	# ------------------------------------------------------------------ what lies about
	["blade", "belt knife", 0.42, "tool", "steel", 2, "Handed in at the gate against a tally. It has a better brother, I should think, and that one is still in the boot."],
	["tally", "half of a tally", 0.02, "goods", "horn", 6, "Split down the middle, with five notches across the split. The other half is in somebody's pocket, and only the two of them together are worth a knife."],
	["token", "place-token", 0.03, "goods", "ceramic", 6, "Clay, with pips on it for a number. The price has gone up since this morning."],
	["thread", "hank of red thread", 0.06, "goods", "wool", 6, "We had a shawl in once of just this red. She came back for it."],
	["lozenge", "lozenge", 0.004, "goods", "food", 12, "Liquorice, and something that is not. For a cough, or for sleeping through one."],
	["linen", "roll of linen", 0.30, "goods", "linen", 4, "Boiled so often that it weighs half of what it did."],
	["bead", "blue bead", 0.003, "goods", "ceramic", 20, "Blue glaze, drilled by hand. The hole is not quite in the middle. With the real ones it never is."],
	["syrup", "flask of syrup", 0.40, "food", "glass", 4, "Boiled down until it hardly moves. Held up to a window it lays a small red one on one's hand."],
	["key", "iron key", 0.08, "goods", "iron", 6, "Four wards. It fits nothing that I have tried so far. That is how most of them come to us."],
	["quill", "peacock's quill", 0.01, "goods", "feather", 6, "Blue, from the side that one is meant to stand on."],
	["pistachio", "pistachio", 0.002, "food", "food", 50, "Split, and salted. They are gone, as a rule, before one has settled what they are worth."],
	["bean", "bean pod", 0.01, "food", "food", 50, "Four in it, and a fifth that has not been told."],
	["cup", "small cup", 0.09, "goods", "ceramic", 6, "I flicked the rim with a nail. It is whole. One need not look; one need only be quiet for a moment afterwards."],
	["marble", "stone marble", 0.01, "goods", "stone", 20, "Agate, turned true. Somebody was a week about it, so that it could be lost under a bed."],
	["biscuit", "hard biscuit", 0.04, "food", "food", 12, "Baked against a siege. It is still waiting, and so is the siege."],
	["paper", "folded paper", 0.004, "goods", "paper", 12, "Folded very small. One does not open such a thing at the counter."],
	["pebble", "pebble", 0.03, "goods", "stone", 20, "From the lake. It was a better colour when it was wet. They all are."],
	["stick", "ash sword", 0.55, "goods", "wood", 1, "Ash, as long as an arm, and rounded at the point, by order."],
	["oil_lamp", "oil lamp", 0.80, "goods", "bronze", 2, "Bronze foot, dark glass, the number scratched underneath, and full to the brim. They are strict about that."],
	["wick", "coil of wick", 0.02, "goods", "cotton", 10, "Plaited cotton. A night and a half of it, if nobody opens a door."],
	["bread", "loaf", 0.35, "food", "food", 4, "Flat, seeded, and pricked in rings from the middle outward, so that it stays flat."],
	["egg", "egg", 0.055, "food", "food", 12, "One of the fifty-nine."],
	["herbs", "bunch of herbs", 0.04, "food", "food", 6, "It has got into my papers. I smell like a petition from the country."],
	["sugared_violet", "sugared violet", 0.002, "food", "food", 20, "A violet that has been at court."],
	["qud", "qud", 0.004, "goods", "gold", 500, "Four grams, true. I have had some millions of them through my hands, and I still look at both sides."],
	["old_note", "old bank-note", 0.002, "goods", "paper", 20, "“Good for one day's work.” It does not say whose."],
	["cut_ribbon", "cut ribbon", 0.003, "goods", "silk", 20, "It held something shut. Cut, not untied. They were in a hurry, or else they were sure."],
	["silk_ribbon", "length of silk ribbon", 0.01, "goods", "silk", 10, "An arm's length. I held it against my own arm, and have been done out of two fingers."],
	["stick_of_wax", "stick of wax", 0.05, "goods", "wax", 10, "It smells like a letter that one has not opened yet."],
	["chart", "rolled map", 0.15, "goods", "paper", 3, "The lake, second state, and on it an island that is not there. I should like to have a house on it."],
	["plan", "map of proposed roads", 0.15, "goods", "paper", 3, "All of the roads in it are straight. One sees at once that nobody lives there."],
	["ink", "pot of black ink", 0.18, "goods", "ceramic", 4, "Oak gall and iron. It goes on pale and is black by the morning, like most agreements."],
	["red_ink", "pot of red ink", 0.18, "goods", "ceramic", 4, "For what is owing. It never quite washes off the second finger. I have shown people mine."],
	["bill", "bill for a candlestick", 0.004, "goods", "paper", 1, "In my own hand. I had thought it rather firm at the time.", {"title": "The bill", "hand": true, "pages": [BILL],
		"note": "It was a good one, plain, and heavy in the foot. The other of the pair is on my second shelf. I have never cared to sell a thing like that by halves; but they wished for one, and had not asked whether there were two."}],
	["bill_sand", "bill for sand", 0.004, "goods", "paper", 1, "Forty sacks, washed and sieved. It has been folded and unfolded a good deal.", {"title": "The bill for the sand", "hand": true, "pages": [BILL_SAND],
		"note": "It is dated three days before the auditors came."}],
	["account_roll", "rolled account", 0.12, "goods", "paper", 4, "It has been wet and has been dried again, slowly, by somebody who thought it mattered.", {"title": "A rolled account", "hand": true, "pages": [ACCOUNT],
		"note": "Everything in this house is carried forward. I have kept an eye out for the place that it is being carried to."}],
	["die", "clerk's die", 0.004, "goods", "bone", 4, "Bone, and two ones on it. Against the light one sees where the six was."],
	["bone_die", "bone die", 0.004, "goods", "bone", 6, "It is true. I rolled it a score of times, to be certain. It takes a while to stop."],
	["felt_slippers", "pair of grey slippers", 0.35, "goods", "felt", 2, "I have tried them on. It is quite right: nobody."],
	["dates", "date", 0.01, "food", "food", 50, "Dry, and sweet, and a stone to think about afterwards."],
	["almond", "almond", 0.003, "food", "food", 50, "In the shell. One in forty is bitter, and that is the one that one remembers."],
	["rice", "bag of rice", 1.0, "food", "grain", 4, "Somebody's mother has sewn it up. The stitches are smaller than they need to be."],
	["dried_chili", "dried chili", 0.003, "food", "food", 30, "Red, and hollow, and it rattles. One does for six people."],
	["salt", "cake of salt", 0.50, "food", "salt", 4, "From the high plain. Stamped on one side, and licked on the other; by a mule, they assure me."],
	["cartridge", "paper cartridge", 0.03, "goods", "paper", 20, "Paper, powder, ball. It says Lamp Oil."],
	["barley", "handful of barley", 0.15, "food", "grain", 6, "One bites a grain across. Glassy all the way through, and good for six years."],
	["cut_flower", "cut flower", 0.02, "goods", "flower", 6, "Cut on the slant, by somebody who knew how. No figure. I might be asked tomorrow."],
	["honey", "pot of honey", 0.70, "food", "ceramic", 3, "We take honey. It is the one thing that has never been the worse for waiting."],
	["clogs", "pair of bath clogs", 0.70, "goods", "wood", 1, "Willow, and a strap. One hears oneself coming, and gets out of the way."],
	["ham", "small smoked ham", 2.20, "food", "meat", 2, "It is somebody's wedding. I shall have to find out whose, and bring it along."],
	["soap", "piece of soap", 0.20, "goods", "soap", 6, "Ash, lye, kitchen fat and rosemary. It has a year to go before it is sure."],
	["orange", "orange", 0.18, "food", "food", 10, "With two leaves on it, so that one can show where one has been."],
	# ------------------------------------------------------------------ what is in the chests
	["phial", "phial of water", 0.12, "goods", "glass", 6, "Corked, waxed over, and dated. It is a little heavier than one expects of a thing that is so clear."],
	["comb", "wooden comb", 0.03, "goods", "wood", 2, "Box. Two teeth are gone, side by side."],
	["hem_weight", "lead for a hem", 0.12, "goods", "lead", 10, "Two of these, and a curtain looks like a decision."],
	["handkerchief", "clean handkerchief", 0.02, "goods", "linen", 10, "Ironed in four. It is not expected back."],
	["papers", "bundle of papers", 0.35, "goods", "paper", 3, "Tied with a ribbon. The ribbon has been renewed more often than the matter."],
	["black_pebble", "black pebble", 0.02, "goods", "stone", 20, "A No. It has hardly been out."],
	["white_pebble", "white pebble", 0.008, "goods", "stone", 20, "A Yes, and nearly worn away."],
	["slip", "slip of stiff paper", 0.002, "goods", "paper", 10, "A slip out of its place. One can see in the drawer where it is missing."],
	["card", "visiting card", 0.003, "goods", "paper", 20, "One corner has been turned down. It means that they came themselves."],
	["glove", "white glove", 0.04, "goods", "leather", 6, "Kid, never worn, and for the left. I know a man who could use it."],
	["child_shoe", "child's shoe", 0.08, "goods", "leather", 4, "Hardly longer than my finger, and worn down along the outer edge. At that age they turn their feet in."],
	["spectacles", "pair of spectacles", 0.03, "goods", "glass", 1, "I looked through them. It was somebody else's afternoon, and rather softer than mine."],
	["coin_die", "coin die", 0.45, "tool", "steel", 2, "The face is cut backwards, and there is a stroke of the chisel across it. Somebody has been over the stroke since, with a file."],
	["letter", "sealed letter", 0.02, "goods", "paper", 6, "I do not break a seal. I hold it against the light."],
	["sewn_letter", "letter, sewn", 0.01, "goods", "paper", 1, "Red thread, along both of the folds.", {"title": "The letter", "hand": true, "pages": [SEWN],
		"note": "It is very neat work, and it goes round the words. Where it could not go round one, it has been let go over it, and the word written again above."}],
	["coat", "folded coat", 1.60, "goods", "wool", 1, "Good cloth, turned once. The elbows know more about it than I ever shall."],
	["shirt", "old shirt", 0.35, "goods", "linen", 2, "Washed until there is hardly any of it. Where it was darned, the darning has been darned."],
	["spoon", "silver spoon", 0.06, "goods", "silver", 24, "I have a spoon in my bag. So this is how it begins."],
	["voth_spoon", "spoon with a sun on it", 0.08, "goods", "silver", 12, "Heavier than the Sultan's. It was meant to be noticed."],
	["collar", "fur collar", 0.50, "goods", "fur", 1, "Fox, and something smaller has been at it. One lends on the fox."],
	["brick", "brick of tea", 1.0, "food", "tea", 4, "Black, and pressed so hard that it would do for building. The paper has the gate on it. I bit a corner off, before I paid, as one does."],
	["tea", "cake of tea", 0.36, "food", "tea", 4, "Pressed, wrapped, and dated. They say that it is at its best in twenty years, and they can only know it because somebody has waited."],
	["opal", "clouded opal", 0.008, "goods", "stone", 4, "Milk. Then I breathed on it, and under the milk, for a moment, it was green."],
	["small_shirt", "very small shirt", 0.03, "goods", "linen", 2, "As long as my hand. Every seam has been sewn twice."],
	["ticket", "pledge ticket", 0.002, "goods", "paper", 20, "One of ours. The number is still good. They are all still good."],
	["flute", "pearwood flute", 0.12, "goods", "wood", 1, "Six holes, and two of them worn. There is one tune."],
	["cushion", "small cushion", 0.30, "goods", "cotton", 1, "Feathers. It takes the edge off, they say. They say it through the wall."],
	["candlestick", "candlestick", 0.50, "goods", "pewter", 1, "Pewter, and dented on the side where the other one used to stand."],
	["seeds", "twist of seeds", 0.01, "goods", "paper", 12, "It rattles. There is no name on it. I was told that I would see."],
	["mirror", "hand mirror", 0.35, "goods", "bronze", 1, "A good back. I did not go into the front."],
	["tooth", "milk tooth", 0.002, "goods", "bone", 1, "On a bit of red flannel. No figure."],
	["foreign_coin", "square coin", 0.006, "goods", "bronze", 50, "From over the pass. There it is a supper. Here it is a curiosity, which is less."],
	["button", "gilt button", 0.004, "goods", "brass", 20, "With a crest that nobody has been able to place. It was given with a nod."],
	["candle", "candle end", 0.05, "goods", "wax", 12, "Pinched out, not blown. Somebody had a reason, and wet fingers."],
	["tuning_key", "tuning key", 0.06, "tool", "iron", 1, "With this one could make a whole court homesick, by a quarter of a turn."],
	["ring", "plain ring", 0.003, "goods", "gold", 10, "Thin on one side, from a neighbour that is not here."],
	["saffron", "twist of saffron", 0.002, "food", "food", 6, "It used to be weighed against gold. One took care not to breathe, for the sake of the saffron."],
]


static func items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out[PRE + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6]}
		if q.size() > 7:
			out[PRE + str(q[0])]["read"] = q[7]
	return out


# ------------------------------------------------------------------ the chests
## "at": the catalogue's piece it stands for (cd_wares.gd, SWAP: which of ours is drawn for which of those); "real": of a wall of drawers the ones that come out,
## [column, row from the top], and then "in": one after another. "words": what is said and what is in it come from the zone's own table (kind "open")
const HOLDS := {
	"court": [
		{"at": [-66.92, 20.19], "name": "the Keeper's chest", "says": "Phials, corked and waxed, with a year on each: the water as it came in at the tower, on the first day of it. She held up two of them for me, side by side, and waited. I said the left one. She wrote it down.",
			"with": [["phial", 5], ["linen", 1]]},
	],
	"cups": [
		{"at": [-3.4, 3.25], "name": "the valets' chest", "says": "Whatever sixteen kings have given to the people who carried their bags. It is four coins and a button. The button is the best of it.",
			"with": [["foreign_coin", 4], ["button", 1], ["comb", 1]]},
	],
	"decree": [
		{"at": [-9.7, 24.55], "name": "the robing-room press", "says": "The hems of the robes of audience are weighted, so that they shall hang as if it were nothing. The spare leads are kept here, each in its own flannel. When he sits down there is a sound, they say, like a small boat being tied up.",
			"with": [["hem_weight", 6], ["silk_ribbon", 2]]},
		{"at": [-12.7, 24.55], "name": "what was in the sleeves", "says": "Whatever is found in the sleeves of the robes when they come back from an audience. A biscuit. A marble. A petition, folded very small; and on the outside of it somebody has written, in a large hand, and without unfolding it: Yes.",
			"with": [["biscuit", 1], ["marble", 1], ["paper", 1]]},
		{"at": [-9.35, 8.75], "name": "the usher's press", "says": "For whoever has been heard: a clean handkerchief. It is one a week, and they have laid in for forty years. Nobody has ever proposed to save on it.",
			"with": [["handkerchief", 8]]},
	],
	"divan": [
		{"at": [-5.0, -21.3], "name": "the press for what was put off", "says": "Matters held over, tied up by reigns. I looked for the bridge. It is at the bottom, and it is at the top.", "with": [["papers", 3]]},
		{"at": [-3.1, -21.3], "name": "the voting box", "says": "They vote with pebbles, a white one for yes and a black one for no. The white ones are worn down to the size of a tooth. The black ones are as good as new.",
			"with": [["white_pebble", 8], ["black_pebble", 8]]},
		{"at": [15.95, -5.0], "name": "the officers' press", "says": "Speeches. Everybody who has ever waited in this room came with one, and there was never the time. They leave them in here on the way out. Some are very fine, and nearly all of them begin with the word However.",
			"with": [["papers", 1], ["paper", 5]]},
		{"at": [0.7, 4.6], "real": [[1, 3], [3, 2]], "in": [
			{"name": "the catalogue: a book that is lent", "says": "A slip for every book, and on the slip what became of it. This one is lent, to the ninth Sultan. It is eighty-nine years overdue. Nobody has liked to bring it up.", "with": [["slip", 1]]},
			{"name": "the catalogue: of bridges", "says": "Fourteen works on bridges. Twelve of them are for, and two against, and those are the better written.", "with": [["slip", 3]]}]},
	],
	"gate": [
		{"at": [-5.7, 11.5], "name": "the watch's chest", "says": "Dice, which are forbidden, and the order that forbids them. The order is nearly through at the folds. It has been consulted a good deal more often than the dice.",
			"with": [["bone_die", 3], ["paper", 1]]},
		{"p": [5.46, 1.0, 6.575], "yaw": 90.0, "is": "casket", "o": {"w": 0.31, "d": 0.24, "h": 0.20, "of": "oak", "trim": "brass"}, "name": "what was left at the lodge", "says": "Things left behind, with the day on each. The spectacles have been here for nineteen years. Whoever it was must have gone home by the sound of the water.",
			"with": [["spectacles", 1], ["glove", 1], ["child_shoe", 1], ["key", 2]]},
	],
	"guard": [
		{"at": [16.4, -20.2], "name": "the armourer's chest", "says": "Rags, a comb for the horsetails, and at the bottom a sword of ash, for somebody of about seven. The armourer is sixty. He shut the lid before I could put a figure on it.",
			"with": [["linen", 2], ["comb", 1], ["stick", 1]]},
	],
	"harem": [
		{"at": [-1.75, 30.68], "real": [[2, 3]], "name": "Rubī Ḍe's girl's second", "says": "A ribbon, a milk tooth, and a slip. On the slip: Asked for an orange. That is the whole of the entry.",
			"with": [["silk_ribbon", 1], ["tooth", 1], ["slip", 1]]},
		{"at": [-0.25, 30.68], "real": [[2, 2]], "name": "a drawer with a new name", "says": "It is empty. It has been lined afresh, in white, and there is a name on it already.", "with": []},
	],
	"mint": [
		{"at": [-19.5, -8.6], "name": "the Treasurer's press", "says": "He keeps the bill for the sand in here. It is from the sixth reign, and it is the only account in the house, he says, in which the thing that was paid for is all still there.",
			"with": [["bill_sand", 1], ["old_note", 3]]},
		{"at": [-2.7, -8.3], "name": "the Treasurer's own box", "says": "What he has put by. It is nineteen quds, in a handkerchief. One sees so much of it in a day, he said, that one forgets to take any home.",
			"with": [["qud", 19], ["handkerchief", 1]]},
		{"at": [0.6, 8.9], "name": "last year's dies", "says": "A die that is worn gets a stroke of the chisel across its face, so that nobody shall go on with it at home. There are beds in here for a dozen. In the last of them lies a slip of paper, and on it is written: On loan.",
			"with": [["coin_die", 2], ["slip", 1]]},
		{"at": [-19.55, 10.9], "name": "the trial of the coin", "says": "One coin in a thousand is put by in here, and at new year all of them are melted, before witnesses, to see whether everybody has been honest. It has been acquitted a hundred and ninety-three times.",
			"with": [["qud", 12]]},
	],
	"seals": [
		{"at": [-14.55, 10.35], "name": "the wax boilers' chest", "says": "Ends, by the kind: good news, bad news, and neither. The third heap is the largest. The other two belong to it as well, for the most part, they say, once a little time has gone by.",
			"with": [["stick_of_wax", 4], ["candle", 2]]},
		{"at": [0.5, -16.7], "real": [[2, 2]], "name": "To a king, since dead", "says": "It was ready, and then it was read through once more, to be quite certain; and in the meantime he had died. They have never been so sorry about a letter. It is the best that they ever wrote.", "with": [["letter", 1]]},
		{"at": [-12.5, 5.7], "real": [[3, 3]], "name": "Answered before it was asked", "says": "From the fourth reign. The question came nine years later, and by then nobody remembered the drawer.", "with": [["letter", 1], ["cut_ribbon", 1]]},
		{"at": [2.7, -2.4], "real": [[1, 2]], "name": "Verbal", "says": "There is nothing in it. I found that I had bent down to listen.", "with": []},
		{"at": [-14.7, -0.5], "real": [[2, 3]], "name": "Under the influence of music", "says": "Three treaties, and on each of them the ring from the foot of a glass. They have all been kept.", "with": [["papers", 1]]},
	],
	"street": [
		{"at": [-13.7, -8.46], "name": "the strongbox behind the counter", "says": "Three locks, and three partners with a key each, who have not been on speaking terms since the winter. It stands open. They could not agree on a day to shut it.",
			"with": [["qud", 6], ["foreign_coin", 4], ["ticket", 1]]},
	],
	"sultan": [
		{"at": [-17.6, -1.4], "name": "the chest in the wardrobe", "says": "What he had on when he first came up these stairs, twenty-two years ago. It is cut for a thin young man. Somebody takes it out twice a year, and airs it, and has never been told to stop.",
			"with": [["coat", 1], ["shirt", 1]]},
		{"at": [-9.8, 20.3], "name": "the chest beside the barge", "says": "The nightshirt of state weighs nine kilos, and he goes to bed in it before forty people. This is the other one. The candle beside it is nearly down.",
			"with": [["shirt", 1], ["candle", 1]]},
	],
	"temple": [
		{"at": [-21.1, 27.2], "name": "what he has packed", "says": "For heat, for snow and for rain; and two of everything.", "with": [["felt_slippers", 2], ["cup", 2], ["biscuit", 6]]},
	],
	"waiting": [
		{"at": [-6.3, 6.7], "real": [[3, 4]], "name": "the cards of whoever has waited", "says": "They are kept by the length of the wait. The long ones are at the bottom. Two of those have streets named after them by now.", "with": [["card", 4]]},
		{"p": [20.02, 0.0, 4.90], "yaw": -90.0, "is": "chest", "o": {"w": 1.30, "d": 0.56, "h": 0.60, "of": "blkw", "trim": "iron", "lined": "fl.#2c4234"}, "name": "the silver chest", "says": "By the dozen, in green flannel; and in the last cloth there are thirteen. The one too many lies at the end, with its handle turned down.", "with": [["spoon", 13]]},
	],
	"wheel": [
		{"at": [-15.75, -6.6], "real": [[2, 4]], "words": "drawers"},
		{"at": [-9.85, -21.55], "name": "the gloves of state", "says": "White kid, four dozen, and all of them for the left hand. The right one is kept bare, for giving to people. The maker sells by the pair.", "with": [["glove", 6]]},
		{"at": [-13.05, -12.25], "name": "the winter collars", "says": "There was moth in it, and nobody had told them. We all stood and looked. One flew up, very small, and of better gold than anything else in the room.", "with": [["collar", 1]]},
		{"at": [12.05, -6.55], "real": [[1, 3]], "name": "tea, by the hill", "says": "A drawer to a hill, and to the side of it, and to the hour at which it was picked. The hill that this one is from has come down since, into the river. There are four cups of it left.", "with": [["tea", 1]]},
		{"at": [18.35, -6.55], "real": [[3, 3]], "name": "tea, by the guest", "says": "“For guests.” “For guests who stay.” They are not the same tea. I was given something out of the first, and have been here for two days.", "with": [["tea", 2]]},
		{"is": "drawers", "p": [9.2, 0.0, 21.3], "yaw": 135.0, "o": {"w": 0.78, "d": 0.42, "h": 0.74, "cols": 3, "rows": 4, "of": "blkw", "trim": "silv", "lined": "wo.#cfc6b2"}, "real": [[2, 1]], "name": "those that have gone blind", "says": "An opal may, from one day to the next, if it is let get dry. They lie in the dark here, in wet wool, and are looked at every new year. Some of them come back.", "with": [["opal", 3]]},
	],
	"yard": [
		{"at": [-22.75, 10.5], "name": "the sawyers' chest", "says": "Her wedding cloth, with one corner cut out of it. I looked about for the corner. It was in the same chest, and had sleeves.", "with": [["linen", 1], ["small_shirt", 1]]},
		{"at": [-17.25, 14.83], "name": "the pastry-cook's chest", "says": "Bread, and salt. There is nothing sweet in the whole of the house. He has asked me not to talk about it.", "with": [["bread", 1], ["salt", 1]]},
		{"at": [-17.25, 15.83], "name": "the next one along", "says": "A flute; and a cushion, which the neighbours gave him at new year. One plays into it.", "with": [["flute", 1], ["cushion", 1]]},
		{"at": [-22.75, 20.83], "name": "the ironer's chest", "says": "Everything in it is folded to one size, and the edges lie true all the way down. He no longer notices that he does it, says his wife. The children, too, she says, if they would let him.", "with": [["handkerchief", 4], ["linen", 2], ["paper", 1]]},
		{"at": [-22.75, 21.83], "name": "the stoker's chest", "says": "Tickets of ours, for a kettle: in at the thaw, and out again at the first frost, seven years running. I had always wondered who that was. He was at home. We talked about the weather.", "with": [["ticket", 7]]},
		{"at": [-17.25, 25.5], "name": "the chest under the window", "says": "A letter from a son who is on the wall, all about the food. It has been read until it came apart, and then it was sewn.", "with": [["sewn_letter", 1]]},
		{"at": [-17.25, 28.5], "name": "the under-gardener's chest", "says": "Seeds, in twists of paper, and not a name on one of them. He is offended if one asks; and in the spring he is as surprised as everybody.", "with": [["seeds", 8]]},
		{"at": [-22.75, 32.17], "name": "half of a household", "says": "One glove, one cup, one candlestick. There was a brother, and they divided it fairly. He has the other ones, on the south shore.", "with": [["glove", 1], ["cup", 1], ["candlestick", 1]]},
		{"at": [-22.75, 33.17], "name": "the laundress's chest", "says": "A mirror, with its face to the wood. She has seen it, she says.", "with": [["mirror", 1], ["comb", 1]]},
		{"at": [-17.25, 38.17], "name": "the carter's chest", "says": "The coat that he was married in, and that he means to be buried in. In between it goes to other people's weddings, at two quds, and has been to more of them than he has.", "with": [["coat", 1]]},
		{"at": [-17.25, 39.17], "name": "the lamplighter's chest", "says": "What is left over from the feasts. There is a whole winter of light in here. They go to bed at dusk, and save it.", "with": [["candle", 8]]},
		{"at": [-22.75, 43.5], "name": "a new chest", "says": "It was empty. They had moved in the day before. They were so pleased with it that they asked me whether I would not like to open it again.", "with": []},
	],
	# ------------------------------------------------------------------ and where nothing had stood
	"vizier": [
		{"p": [14.80, 0.7930, -14.36], "yaw": 90.0, "is": "casket", "o": {"w": 0.26, "d": 0.17, "h": 0.12}, "name": "the box on his desk", "says": "Nine tickets of ours. A clock; a ring; a winter coat; a pair of candlesticks. They are made out to somebody from the country. I know the hand now. I had it before me the whole morning, on the warrant.",
			"with": [["ticket", 9]]},
	],
	"envoys": [
		{"p": [8.62, 0.0, 16.3], "yaw": 90.0, "is": "chest", "o": {"w": 0.74, "d": 0.42, "h": 0.40, "of": "blkw", "trim": "brass", "lined": "fl.#5a2a22"}, "name": "the ambassador's case", "says": "Eleven spoons, with his sun on the handle, and in the lining a bed for a twelfth. So that is where their thirteenth comes from. He has given back more than he took.",
			"with": [["voth_spoon", 11]]},
	],
	"dome": [
		{"p": [0.40, -1.16, 0.66], "yaw": 25.0, "is": "casket", "o": {"w": 0.24, "d": 0.16, "h": 0.11}, "name": "the box beside the dulcimer", "says": "The key that it is tuned with, and a handkerchief. She tunes it before every feast, to herself, for as long as an hour, and there are people who come for that.",
			"with": [["tuning_key", 1], ["handkerchief", 1]]},
	],
	"kitchen": [
		{"p": [-2.20, 0.86, -7.97], "yaw": 180.0, "is": "casket", "o": {"w": 0.23, "d": 0.16, "h": 0.105}, "name": "the last of the spices", "says": "Twenty-eight stand open on the table. This one has a box to itself, with a lock, and the key is always in the lock, since they need it every quarter of an hour.",
			"with": [["saffron", 6]]},
	],
	"feast": [
		{"p": [-9.92, 0.909, 28.62], "yaw": 0.0, "is": "casket", "o": {"w": 0.34, "d": 0.22, "h": 0.17, "of": "oak", "trim": "iron"}, "name": "the box for the ends", "says": "A candle is lit once in this house. What is over goes in here, and on Firaiḍē it is weighed, and sold in the lower town. I have done my accounts by the Sultan's dinners for years, then.",
			"with": [["candle", 12]]},
	],
	"bath": [
		{"p": [-14.22, 0.42, 5.30], "yaw": -90.0, "is": "casket", "o": {"w": 0.32, "d": 0.21, "h": 0.17, "of": "oak", "trim": "brass"}, "name": "what was left behind", "says": "A year of it, by the look of things. One takes everything off here, and some of it is not put on again. The rings I understand. It is the one shoe that I should like to have explained.",
			"with": [["ring", 5], ["comb", 1], ["child_shoe", 1], ["spectacles", 1]]},
	],
	"under": [
		{"p": [36.22, 0.0, 4.873], "yaw": 180.0, "is": "chest", "o": {"w": 0.84, "d": 0.46, "h": 0.42, "of": "wal", "trim": "iron", "lined": "mu.#8a7c66"}, "name": "a trunk in the loft", "says": "Two shirts, a comb, and at the bottom one of our tickets. I looked at the number, and shut the lid again. One meets them in the street for years, and never learns where they keep it.",
			"with": [["shirt", 2], ["comb", 1], ["ticket", 1]]},
	],
}


# ------------------------------------------------------------------ the long form
## where, what it would cost, and a remark. All of it is work: gold is dug by the kilo, and a day is a day
const FORM_HEAD := "THE LONG FORM\nfor a house that is to be pledged whole\n\nA place is entered when three things in it have been looked at.\nAll sums in days of work, as the form requires, and rounded in favour of the house."
const FORM := {
	"walls": ["The wall, and whatever is leaning against it", "2,900,000", ""],
	"gate": ["The North Gate, with a wheel", "410,000", "The wheel is the better half of it."],
	"court": ["The Court of the Thousand", "365,000", "Of waiting: ten million. The form has no line for waiting."],
	"talar": ["The Talar, eighteen columns", "162,000", "Nine thousand to a column. Every village says that it was more."],
	"decree": ["The Hall of the Decree", "730,000", "Thread: ten thousand and eighty-eight weeks."],
	"waiting": ["The Waiting, four rooms", "220,000", "Most of it in the fourth, so that nobody should mind."],
	"feast": ["The Hall of the Two Horns", "300,000", "Spoons: 4,243."],
	"spine": ["The Long Passage", "96,000", "Not a room. One pays for the distance."],
	"wheel": ["The Wheel House, eight rooms", "540,000", "Colours: eight. I have put them down one by one."],
	"sultan": ["The Sultan's rooms", "380,000", "There is a room that is not on the plan. It is not on this, either."],
	"divan": ["The Divan and the Library", "260,000", "What was said there: by weight."],
	"cups": ["The Court of Cups", "44,000", "Sixteen thrones. They are presents. One does not lend on presents."],
	"upper": ["The Upper Garden", "70,000", "It has been raked since I wrote this."],
	"tower": ["The Water Tower", "450,000", "The water: nothing. It comes by itself."],
	"kitchen": ["The Kitchens, six fires", "130,000", "To be done again every morning."],
	"under": ["The Household Below", "210,000", "A hundred and twenty people. Not in pledge."],
	"way": ["The Under-Way", "88,000", "Nobody had asked for one of them."],
	"dome": ["The Pleasure Dome", "1,900,000", "It has never been of any use. There is nothing dearer than that."],
	"ice": ["The Caves of Ice", "0", "They were here. A railing: nine days."],
	"harem": ["The Household of the Dome", "340,000", "They told me the sum before I had begun. I came to the same."],
	"sea": ["The Sunless Sea", "0", "Stairs, and lamps: 1,400."],
	"temple": ["The Temple of the Turning", "280,000", "I gave it a push. That is not in the sum."],
	"envoys": ["The Envoys' House", "150,000", "Front doors: six. Kitchens: one."],
	"guard": ["The Guard and the Stable", "120,000", "The polishing, so far: 212,000."],
	"mint": ["The Treasury", "175,000", "The gold is not in the sum. One can always dig for gold."],
	"seals": ["The Chancellery of Seals", "160,000", "Promises: not in my line. We only take things."],
	"vizier": ["The Grand Vizier's House", "90,000", "He asked me to leave out the chair."],
	"bath": ["The Grand Bath", "390,000", "Steam: nothing. It would not stay."],
	"yard": ["The Yard, and twelve houses", "55,000", "The houses belong to whoever is asleep in them, as far as I am concerned."],
	"night": ["The Night Garden", "140,000", "I did it by day. I was told that this does not count."],
	"rills": ["The Garden of the Rills", "240,000", "The scent has been put down under air."],
	"forest": ["The Old Forest", "0", "Somebody has planted nothing here, every day, for a hundred and ninety years."],
	"chasm": ["The Chasm", "0", "One could not give it away."],
	"bowl": ["The Bowl of Climates", "310,000", "A coat to a step. I was carrying three when I got down."],
	"street": ["Counting Street", "110,000", "They are competitors. I have been quite fair."],
}
## what can be done with a thing one has brought with one, or found (cd_things.gd `bring`): where, in the zone's own axes; what it is called and how one is asked; `needs` a thing in the bag;
## `after` a flag; `form` so many places entered on the long form; `gives` a thing; `sets` a flag, and it is offered once. `without`: what is said if this other thing is not in the bag
const BURNT := "It took longer to burn than I had thought. Linen paper does. The figures went brown first and stood out very clearly, as if somebody were reading them aloud. I shall tell him that it could not be done. He will be so relieved."
const BRING := {
	"tower": [
		{"id": "tower.lamp.take", "p": [-4.2, 1.6, 2.7], "name": "lamp 417", "say": "Take the lamp down", "kind": "take", "after": "lamp:seen", "gives": "lamp_417", "sets": "lamp:taken",
			"text": "I had it in my hand before I had thought what to put down for it. The dust had kept its place: there is a ring on the stone."},
	],
	"under": [
		{"id": "under.lamps.gap", "p": [-39.896, 0.85, -47.42], "name": "the place in the second row", "say": "Put the lamp back", "needs": "lamp_417", "sets": "lamp:home", "reach": 2.4,
			"text": "It went in as if it had been lifted out this morning. A thousand. I have entered it on the form, as one has to.",
			"without": ["long_form", "It went in as if it had been lifted out this morning. A thousand. It is not on the form. The form had gone by then, and I do not think that it would have known what to do with it."]},
	],
	"vizier": [
		{"id": "vizier.viz.study.form", "p": [14.21, 0.86, -14.94], "name": "the Vizier's desk", "say": "Leave the long form here", "sub": "The last line is empty", "needs": "long_form", "form": 12, "sets": "form:desk",
			"text": "I put it on his desk, under the glass weight, with the last line empty. When I looked back from the door, the top sheet had turned over by itself, as paper does in that room. %s, and not one of them wrong, and I would not lend on any. He will see it when he looks up."},
	],
	"court": [
		{"id": "court.petitions.post", "p": [-62.80, 0.56, -28.95], "name": "the lowest mouth", "say": "Post the long form", "sub": "The last line is empty", "needs": "long_form", "form": 12, "sets": "form:wall",
			"text": "I folded it small and posted it through the lowest one, which is for whoever kneels. For a while nothing. Then a pen, on the other side: one word. It will be granted, I suppose. Everything is. I only asked them to keep it."},
	],
	"guard": [{"id": "guard.fire.form", "p": [-10.6, 0.35, -18.0], "name": "the fire in the trench", "say": "Put the long form on it", "sub": "The last line is empty", "needs": "long_form", "form": 12, "sets": "form:fire", "reach": 2.6, "text": BURNT}],
	"waiting": [{"id": "waiting.hearth.form", "p": [-9.3, 0.5, -17.0], "name": "the hearth in the tent", "say": "Put the long form on it", "sub": "The last line is empty", "needs": "long_form", "form": 12, "sets": "form:fire", "reach": 2.6, "text": BURNT}],
	"bath": [{"id": "bath.fire.form", "p": [19.6, -0.5, 0.2], "name": "the furnace", "say": "Put the long form in", "sub": "The last line is empty", "needs": "long_form", "form": 12, "sets": "form:fire", "reach": 2.6, "text": BURNT}],
}
const FORM_LAMP := "One lamp, bronze foot, dark glass, 417:"
const FORM_NOTE := "It is the one that we use when a house means to be pledged whole. In thirty years I have had it out of the drawer twice."
const FORM_LAST := "I have left the column empty, and I do not think it is for want of a figure."
