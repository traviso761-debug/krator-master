extends RefCounted
## THE WORDS AND THE PLACES OF THE THINGS (sn_goods.gd draws them). Who speaks: sn_lore.gd. None of it is in LORE.md; what of it is ruled: PLAN.md 6.
## ITEMS   n name, kg, cat, mat, stack, say (what the visitor says of it), read (what is written on it: krator/interact/kreading.gd)
## HOLDS   by zone, what stands there to be opened: is (case, coffer, casket, press, basket), p (its foot, zone axes), yaw (its front, degrees), with
##         [[thing, how many], thing, ...]; a case has "in", a drawer each, from the top. sn_goods.gd has their sizes
## LIES    by zone, what lies about: [thing, x, y, z, yaw, what is said under "Take the ..."]. y is the top of what it lies on (the walk test asks)
## STORES  by place of the sim (or by one kind of thing in it: "near.dock.bales"): what the visitor says to the residents' own sacks and jars. They are
## looked into, and nothing is taken

const BROUGHT := ["sanctum_dispensation", "sanctum_tablet", "sanctum_petition"]

const HOLDS := {
	"gate": [
		{"id": "lost", "is": "case", "p": [-28.79, 0.0, 14.32], "yaw": -60.0, "w": 0.70, "d": 0.42, "in": [
			{"name": "Things left behind", "sub": "Nobody has asked for them", "says": "What is found in the pockets of a cloak that has hung here for a year is taken out and put in here, so that it shall not spoil the cloth.",
				"with": ["glasses", "thread", "tally"]},
			{"name": "The lower drawer", "sub": "Of the things left behind", "says": "Children's. They do not forget things. They put them down somewhere safe.", "with": ["doll"]}]}],
	"petitions": [
		{"id": "lamp", "is": "press", "p": [-21.22, 0.0, -59.69], "yaw": 180.0, "name": "The giant's cupboard", "sub": "Everything he lives on",
			"says": "Wick, oil, and a stick of wax to rub on the hinge of his neck. One could carry an Elder home under one arm.", "with": [["wick", 3], ["oil", 2], "wax"]},
		{"id": "ushers", "is": "case", "p": [14.93, 0.0, -61.42], "yaw": 90.0, "in": [
			{"name": "The ushers' drawer", "sub": "For the voice", "says": "“HEARD” has to come out kindly eleven thousand times, and it is one throat at a time.", "with": ["tin", ["tea", 2]]},
			{"name": "The drawer under it", "sub": "The ushers'", "says": "Two cups: for whoever has just been the voice, and for whoever is about to be.", "with": [["cup", 2]]}]}],
	"register": [
		{"id": "clerk", "is": "case", "p": [-3.62, 0.0, -35.67], "yaw": 0.0, "in": [
			{"name": "Stamps and seals", "sub": "The drawer is not locked", "says": "I had pictured an iron door, and two keys kept by two people who disliked one another.", "with": ["stamp", ["ink", 2], ["wax", 2]]},
			{"name": "Misfiled", "sub": "What was found where it should not be", "says": "Whatever turned up in the wrong drawer is put in here, so that at least it shall always be the same wrong drawer.", "with": ["letter", "form"]}]}],
	"undercroft": [
		{"id": "wardens", "is": "coffer", "p": [-3.78, 0.0, -64.60], "yaw": 90.0, "name": "The wardens' coffer", "sub": "For the nights",
			"says": "There is no window down here to tell them which those are. They go by the tea.", "with": ["blanket", "tea", "tile"]},
		{"id": "carriers", "is": "case", "p": [-3.79, 0.0, -83.02], "yaw": 90.0, "in": [
			{"name": "Carriers", "sub": "For the tubes", "says": "It is the felt that goes, and never the brass. What wears out in a message is the part that was put there to hold it gently.", "with": [["capsule", 2]]},
			{"name": "Fuses", "sub": "The Ancients'", "says": "Three. Nobody can make a fourth. It was put to me once that the lights of the lower floors are therefore a sum, and that somebody is doing it.", "with": [["fuse", 3]]}]}],
	"throat": [
		{"id": "pockets", "is": "coffer", "p": [12.755, 45.5, 11.736], "yaw": -135.0, "w": 0.52, "d": 0.32, "h": 0.20, "name": "What they came with", "sub": "It stands on the bench",
			"says": "What people have in their pockets on the day they give up their names. It is not thrown away. It is not given back.", "with": ["spoon", "thread", ["tally", 2]]}],
	"roll": [
		{"id": "engraver", "is": "case", "p": [-5.67, 0.0, 0.18], "yaw": 90.0, "in": [
			{"name": "The engraver's drawer", "sub": "Begun, and not begun", "says": "Two plates are laid ready under the graver. It is being kept in hand, like bread.", "with": ["graver", ["plate", 2]]},
			{"name": "The drawer under it", "sub": "The engraver's", "says": "Cut to size, drilled, and polished on both sides. It is somebody's work to have them ready.", "with": [["plate", 4]]}]}],
	"well": [
		{"id": "basket", "is": "basket", "p": [10.76, 135.48, 21.04], "yaw": 0.0, "name": "Somebody's basket", "sub": "They will be back for it",
			"says": "I have opened the basket of a person I do not know. There is an ordinance against that. I drafted it.", "with": [["pear", 2], "bun", "thread"]},
		{"id": "gardener", "is": "press", "p": [-25.23, 75.0, 3.73], "yaw": 120.0, "name": "The gardeners' cupboard", "sub": "By the wall of seeds",
			"says": "Everything in it was cleaned before it was put away. I have served under ministers of whom one could not say as much.", "with": ["shears", ["seeds", 3], ["thread", 2]]}],
	"refuge": [
		{"id": "surgeon", "is": "case", "p": [10.36, 0.0, -11.78], "yaw": 150.0, "in": [
			{"name": "The top drawer", "sub": "By the long bench", "says": "One finger. The other nine are, I hope, in use.", "with": ["finger"]},
			{"name": "The drawer under it", "sub": "By the long bench", "says": "So that is what a hand is, when one takes the glove off it: lamp-mending and needlework.", "with": [["fuse", 2], "thread", "wick"]}]}],
	"house": [
		{"id": "stewards", "is": "press", "p": [8.68, 0.0, -0.27], "yaw": 180.0, "name": "The stewards' cupboard", "sub": "Behind the gold",
			"says": "I had expected that the gold would go on inside.", "with": [["cup", 4], ["tea", 2], "thread"]}],
	"suite_kept": [
		{"id": "casket", "is": "casket", "p": [-16.66, 0.72, -9.88], "yaw": 180.0, "name": "A casket on the bed", "sub": "It is not locked",
			"says": "A box stands on a bed when somebody is about to go somewhere, or has just come in.", "with": ["comb", "ribbon"]}],
	"suite_held": [
		{"id": "years", "is": "coffer", "p": [4.66, 0.0, -1.36], "yaw": 270.0, "name": "A chest with no sheet over it", "sub": "It is not on the job sheet", "places": 12,
			"says": "Eleven things, one beside the other, and they grow up: a barge, a book of beasts, a wheel to spin, and so on as far as a key. Nobody has taken any of them out. Somebody goes on putting them in.",
			"with": ["boat", "pictures", "cog", "brush", "ink", "seeds", "cup", "tin", "mirror", "tea", "key"]}],
	"lastlight": [
		{"id": "attendants", "is": "coffer", "p": [8.66, 0.0, -16.96], "yaw": 270.0, "name": "The attendants' coffer", "sub": "For the lamps",
			"says": "There is oil here for a good deal longer than anybody has ever stayed.", "with": [["oil", 2], ["wick", 2]]}],
	"quiet": [
		{"id": "keeper", "is": "casket", "p": [-4.22, 0.48, -2.56], "yaw": 120.0, "name": "A box on the chest", "sub": "It belongs to whoever sleeps here",
			"says": "Of all that has come in forty years one bundle has been kept back. It is the dullest of them. I expect one has to live here to see why.", "with": ["letters"]}],
	"roof": [
		{"id": "tea", "is": "coffer", "p": [-33.66, 0.0, 11.04], "yaw": 240.0, "name": "The tea gardener's coffer", "sub": "Beside the hedges",
			"says": "Shears, two cups, and a bag of last spring. Whoever works here can say what it is for.", "with": ["shears", ["cup", 2], ["tea", 2]]}],
}

const LIES := {
	"gate": [
		["chip", 2.80, -0.5, 70.3, 20.0, "It has come away from the edge of the white way"],
		["brush", 14.96, 0.54, 58.02, 70.0, "It has rolled off its rest"],
		["tally", 9.50, 0.72, -18.56, 4.0, "For a load that has gone in"],
		["thread", -29.35, 1.03, 16.15, 0.0, "There was a button to be sewn on"]],
	"petitions": [
		["form", 9.45, 0.0, -46.45, -70.0, "It has slid down from its stand"],
		["begun", -9.50, 0.0, -8.25, 60.0, "Somebody had begun"],
		["cup", 20.42, 0.76, -62.10, 0.0, "It has been rinsed"]],
	"register": [
		["ink", 4.52, 0.773, -28.60, 20.0, "It has been rubbed down past the line"],
		["capsule", -4.932, 1.1032, -31.742, 10.0, "It has come down empty"]],
	"undercroft": [
		["tile", 3.72, 0.0, -91.45, 25.0, "It was never laid"]],
	"throat": [
		["pear", 12.98, 15.54, -12.80, 0.0, "It was put down by somebody who had both hands full"]],
	"well": [
		["mask", -19.60, 76.0, 14.30, 120.0, "Whoever it belongs to is about without it"],
		["bun", -19.35, 76.0, 14.72, 0.0, "It has gone cold"],
		["seeds", -23.81, 76.0, 7.0, 110.0, "It was left on the wall"],
		["leaf", 9.62, 135.48, 18.4, 0.0, "It has come down on the bench"]],
	"refuge": [
		["finger", -5.10, 0.60, -18.50, -20.0, "On the sheet, by itself"]],
	"house": [
		["cup", 11.70, 0.57, -3.75, 0.0, "Nobody has come back for it"]],
	"suite_kept": [
		["brush", 1.15, 0.79, -51.35, 75.0, "The tip is wet"],
		["ink", 0.004, 0.79, -51.381, 10.0, "Somebody here grinds their own"],
		["peg", -4.62, 0.0, -4.62, 35.0, "On the floor, under the others"]],
	"quiet": [
		["wax", 3.05, 0.77, -1.55, 30.0, "Black, for what has been decided"],
		["letter", 2.70, 0.0, 4.20, 35.0, "It has slid down from the heap"]],
}

const STORES := {
	"near.store": "I know to the sack what is in here. I had not known how little room it takes up.",
	"near.dock.bales": "Paper, in the bands of our own mill. I have written this delivery down every working morning of my life, and had never thought of it as a thing that somebody has to lift. The porters say that none of it has ever come out again. They took me for somebody from the mill.",
	"near.dock": "It has come in since this morning, and nobody has signed for it yet. It is a strange feeling, to let that be.",
	"shop.provisions": "The provisioner's own. One buys at the counter, and not off the wall.",
	"forum.tea": "Two jars. A whole square drinks out of them, with its back turned.",
	"farm": "Cut this morning, sixty metres under the square. They are wet still.",
	"far.store": "What the far side eats. I have it in a column, where it smells of nothing.",
	"far.dock": "It goes up the trunk in the night. I had always pictured somebody carrying it.",
}

const PAPER_1 := "BY WAY OF THE MINISTRY OF OFFICES,\nTO ITS SECOND SECRETARY.\n\nOn the requisition for paper, autumn quarter, sheet nine, in the column headed Remarks, which is left empty, there was found a remark. It is in the Elders' own letters, which no subject is taught. The sheet was carried up by a proxy and read aloud on the stair, once:\n\nLet the one who signs for this see where it goes.\n\nIt has been considered whether this is an instruction. It has been decided that it is."
const PAPER_2 := "The Second Secretary is therefore to enter the Sanctum once, from the Gate to the Garden, by the way that others go, and in the dress that others wear.\n\nThe Second Secretary will ask nothing there, and will not be asked anything.\n\nWhat is seen may be described to nobody. What is concluded is the Second Secretary's own affair.\n\nOn the third day the Second Secretary will be at the desk again. The work will not have been done.\n\nSealed by the Censorate, by the Rites, and by this Ministry."
const PLEA := "TO WHOM IT MAY STILL CONCERN.\n\nI ask to be told a name, or failing that a number, or failing that a floor.\n\nMy sister was given to the masks in the winter the small canals froze, in the same week I entered the service. The family was told once, by form. It said that she was well placed. It did not say who she was to speak for, and it said that we would know her by nothing.\n\nI do not ask for leave to see her. I ask which of them it is, so that when I bow I can mean it."


static func items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out["sanctum_" + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6]}
		if q.size() > 7:
			out["sanctum_" + str(q[0])]["read"] = q[7]
	return out


const LIST := [
	["dispensation", "dispensation", 0.02, "goods", "paper", 1, "Three seals, and the third is mine.", {"title": "The dispensation", "pages": [PAPER_1, PAPER_2],
		"note": "The third seal is mine. I put it on forty things that morning, and took this one for the quarter's lamp oil. I have sent for the sheet since. The remark is in a round hand, every letter standing by itself, as if it had been asked to wait."}],
	["tablet", "tablet of office", 0.12, "goods", "bone", 1, "My tablet of office. One holds it up before one's eyes in an Elder's presence, so that there is something to look at. In thirty-one years I have not had the occasion. I keep it polished."],
	["petition", "folded petition", 0.01, "goods", "paper", 1, "Small, and soft at the folds. I know by heart what is in it, and so I have not read it for some years.", {"title": "To be told a name", "hand": true, "pages": [PLEA],
		"note": "I wrote this in my sixth year and have carried it for twenty-five. I know which box it goes in, and what becomes of that box, because I ordered both."}],
	["check", "cloakroom check", 0.02, "goods", "brass", 1, "Number forty-one. A cloak is written on the other half of it. I own three cloaks, and have never before been asked to prove it."],
	["bun", "steamed bun", 0.12, "food", "food", 6, "Steamed, and a little sweet. There is nothing inside. One eats it to the end all the same, in case."],
	["cup", "celadon cup", 0.14, "goods", "ceramic", 4, "Celadon, thin as a shell at the lip. There is a small dent on one side, where a potter's thumb was, and mine fits."],
	["leaf", "fan-leaf", 0.001, "goods", "paper", 10, "A little fan with a stalk to it. The Ancients had the same tree. It has changed nothing about itself since, and has been asked to more than once."],
	["chip", "chip of white stone", 0.03, "goods", "stone", 5, "Nobody but the Elders may set foot on that stone. I have not walked on it. I have it in my pocket."],
	["form", "blank form", 0.01, "goods", "paper", 20, "Printed at the top: “For nothing”. It was brought in after a survey had shown that a third of all petitioners, when it was their turn, no longer wished for what they had come for."],
	["begun", "form, begun", 0.01, "goods", "paper", 1, "“I ask to be told whether”, and there it stops. Then I suppose they were called, or remembered that they knew."],
	["brush", "writing brush", 0.02, "goods", "wood", 4, "Goat, set in brass, with a black tip. Somebody has bitten the other end, thoughtfully, for years."],
	["ink", "ink stick", 0.03, "goods", "stone", 6, "Pine soot and glue, with a gilt line to say how far one may rub it down in a quarter. Nobody I have ever met has stopped at the line."],
	["stamp", "received stamp", 0.09, "goods", "wood", 1, "“Received.” I designed the set, in my seventh year. “Granted” and “Refused” wear out by spring. “Answered”, for what comes from above, was returned to me, as good as new. I have it at home."],
	["capsule", "tube carrier", 0.35, "goods", "brass", 2, "Brass ends, felt rings, and a sheet rolled up between. It wants to go up. One feels it tug, if one holds it near a slot."],
	["fuse", "glass fuse", 0.02, "goods", "glass", 8, "A thread of metal in a little glass. The thread burns through, so that nothing else shall. We had officials like that, once."],
	["tile", "white tile", 0.22, "goods", "ceramic", 4, "White, with a pale stripe. The Ancients laid them by the hundred thousand, in places where they waited for something to come out of a tunnel. Not one is out of true."],
	["mask", "porcelain mask", 0.31, "goods", "ceramic", 1, "Light, and cold until one puts it on. Inside, over the lip, the glaze has been left off, so that it can take up one's breath."],
	["plate", "blank name plate", 0.16, "goods", "silver", 4, "Silver, with two holes, and nothing on it. I turned it over, in case."],
	["graver", "graver", 0.04, "tool", "steel", 1, "The handle has been worn to one particular palm. A name takes the same pressure, whoever it is."],
	["bird", "paper bird", 0.003, "goods", "paper", 5, "Folded from one sheet, and the folds gone over with a fingernail. On the wing one can still read “to be returned within”, and no more."],
	["glasses", "reading glasses", 0.03, "goods", "horn", 1, "Horn, and strong. Somebody took them off to read a notice, put them down, and has been unable since to read the notice that they have been found."],
	["thread", "reel of green thread", 0.03, "goods", "cloth", 6, "Green, the State's own. It is forbidden to sew anything with it that is not the State's. There is not a button on me that has not been sewn on with it."],
	["pear", "pear", 0.16, "food", "food", 6, "Green still, and hard. It had half a sheet wrapped round it, to ripen: one of ours, with the margin. I have seen worse use made of them."],
	["spoon", "notched spoon", 0.03, "goods", "wood", 4, "Every family marks its spoons. Ours had notches, one for each child in the order in which they came: I had one, and my sister had two. This one has two. So, I suppose, do a great many."],
	["ribbon", "silk ribbon", 0.005, "goods", "cloth", 5, "Green silk, rolled up. The end has been cut at a slant, so that it shall not fray. It has been cut often: there is less on the roll than there was once."],
	["peg", "low coat peg", 0.08, "goods", "brass", 2, "A coat peg, of brass, to be fixed at the height of my hip. Four dozen were asked for, and forty-nine were sent. There is always one left over."],
	["comb", "silver comb", 0.07, "goods", "silver", 1, "Silver, with twenty-six teeth, and in the teeth one hair. I held it to the light. It is silver as well."],
	["pictures", "picture book", 0.24, "goods", "paper", 1, "“The Beasts of the World”, for small hands. Somebody has gone over it in pencil and added what the beasts are saying. Most of them are asking when dinner is."],
	["letter", "sealed letter", 0.02, "goods", "paper", 1, "Sealed in black, and addressed to nobody I know of. One may not open it. One may hold it against the lamp, and I have held it against the lamp. It is folded in three."],
	["letters", "bundle of letters", 0.16, "goods", "paper", 1, "Tied in green. The top one is to my own office: it had asked for a ruling on the width of margins. I remember waiting for the answer. I remember being glad of it."],
	["oil", "flask of lamp oil", 0.21, "goods", "ceramic", 3, "Lamp oil, about a cupful. That is the amount by which my books are out every quarter. I seem to have found it."],
	["wick", "coil of wick", 0.04, "goods", "cloth", 6, "Cotton, plaited flat. An arm's length of it is a winter evening. Nobody who orders it by the ell thinks of it as time."],
	["wax", "stick of black wax", 0.03, "goods", "wax", 6, "Black, with a gilt band. Black is for what has been decided, and green for what is under consideration. We get through forty times as much green."],
	["seeds", "twist of seeds", 0.01, "goods", "paper", 6, "A twist of paper, with something in it no larger than dust, and no label. I have never had trouble believing in what I could not see, as long as it had a label."],
	["shears", "hedge shears", 0.28, "tool", "iron", 1, "Sharp, and oiled this morning. They open by themselves in the hand, like something that has been waiting to be asked."],
	["tea", "bag of tea", 0.06, "food", "cloth", 4, "Smoked over larch, a handful, tied with green. It smells of a house to which somebody has just come home."],
	["key", "bronze key", 0.03, "goods", "bronze", 1, "Bronze, and the wards are bright: it has been tried in its lock, and it fits. There is no word with it to say which lock."],
	["mirror", "hand mirror", 0.22, "goods", "bronze", 1, "Polished bronze. I looked. It is not a good likeness, or else it is."],
	["doll", "cloth doll", 0.05, "goods", "cloth", 1, "Felt, with its eyes shut. It is asleep, I suppose. With us one can never be quite sure."],
	["boat", "toy barge", 0.09, "goods", "wood", 1, "A barge, as they go by under the Offices, with a sail. The sail has been cut out of a form. It is the one for leave of absence."],
	["cog", "clock wheel", 0.11, "goods", "bronze", 1, "A wheel out of a clock, twelve teeth, polished, with a hole for a stick. One can spin it on a table. It says nothing about the time."],
	["finger", "porcelain finger", 0.03, "goods", "ceramic", 1, "Porcelain, with a brass ring at each joint. It bends the way mine does. I put it down twice."],
	["tin", "tin of pastilles", 0.07, "food", "brass", 1, "Honey and sage, for the voice. On the lid, in a small hand: one before the word, and not two."],
	["blanket", "felt blanket", 1.3, "goods", "cloth", 1, "Grey felt, folded in four, with a number in the corner. It smells of smoke. It has been out in the forecourt, then, and has come a long way in."],
	["tally", "split tally", 0.02, "goods", "wood", 3, "One stick, split down the middle, with nine cuts across both halves: one half for whoever owes, and one for whoever is owed. Here both are together. Somebody has been let off, or nobody has."],
	["number", "brass tally", 0.03, "goods", "brass", 1, "4,511. It was warm when it dropped into the tray, and it is warm now. That will be my hand."],
]
