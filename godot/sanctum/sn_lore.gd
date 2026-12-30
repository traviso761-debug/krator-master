extends RefCounted
## WHAT IS LOOKED AT AND READ IN THE SANCTUM, and what the visitor makes of it (2026-12-24, the owner's note on the interface). All of it is one
## voice, and not the building's: the Second Secretary of the Ministry of Offices (the owner: fine), thirty-one years in the service, of the favoured
## caste, who has signed for the paper, the tea, the bread, the lamp oil and the masks of this house, knows every number in it and has never been
## inside. A remark in the Elders' own letters on a requisition ("Let the one who signs for this see where it goes") has been held to be an
## instruction. So: first person, exact, dry, loyal, and by and by not only that. Rules for whoever adds to it:
##   what is described is there to be seen; what is told may be hearsay, and then the voice says whose;
##   no "you", nothing about keys or games, no word of our own world; numbers agree with sn_plan.gd and the builders;
##   what is new to the canon is *proposed* and stays here (PLAN.md 6), but for the missing Heir and the Heir who answered petitions: the owner's since
##   2026-12-25 (LORE.md 6.19, which goes before anything said here). What LORE.md keeps as the State's secret is only ever brushed against;
##   the State works, up to a height: an office may be absurd, slow or wrong, a ministry grants or refuses, and only what waits for an Heir stops.
## A note: kind look | read; id; say (the prompt); p, or at: several places; reach; sub; and `text`, or `page`/`pages` with `note` (what is thought of
## it) and `hand` (written, not printed). For its outline (tools/outline_boxes.gd, which has them all): r, max, only, seek, box, flat; view: true has none;
## lift: [x, y, z], the line is drawn that much before the thing's place (a pane deep in its reveal).
## HINTS says the same of the builders' own uses, by their prompt. sn_touch.gd makes uses of the notes; the builders' uses speak in this voice too.
const WHO := "The Second Secretary"

const NOTES := {
	"gate": [
		{"kind": "look", "id": "wardens", "name": "The Wardens of the gate", "say": "Look at the Wardens", "sub": "The heads turn as one goes by", "at": [[-7.4, 1.6, 48.31], [7.4, 1.6, 48.31]], "reach": 3.4,
			"text": "Nobody made them for this. They were found upright in the silt the year the State was founded, and when an Elder spoke to them they woke, stepped to either side, and have kept the door since. The coats are ours, and the oil. No pay is entered for them, and no leave. The two heads turn after one at the same speed. I found that I had my papers out."},
		{"kind": "look", "id": "heads", "like": "bust_hd", "seek": [-21.0, 35.8, 46.0], "along": [-51.0, 35.8, 46.0], "r": 3.0, "name": "The heads along the front", "say": "Look up at the heads", "sub": "One to a buttress, all the way down the street", "p": [-15.0, 1.2, 76.0], "toward": [-36.0, 36.5, 46.0], "reach": 4.0, "view": true,
			"text": "Metal is an Elder, and the metal says how high. Stone is one of ours. The eyes are shut, so they are all dead: a child of six can read this wall. The white one governed the lower river, and did it so well that he was put where he can see it. No account was ever asked of that district again, out of respect. I have had to go through the respect since, sheet by sheet."},
		{"kind": "look", "id": "windows", "like": "bay_2", "seek": [28.5, 14.5, 45.1], "r": 1.0, "name": "The lit windows", "say": "Look up at the windows", "sub": "They have been at work since six", "p": [15.0, 1.2, 66.0], "toward": [28.5, 15.0, 46.0], "reach": 4.0, "view": true,
			"text": "That is Revenue. Nobody else lights so many lamps. The desks stand with their backs to the glass: it was found, before my time, that a clerk who can see the line begins to count it, and that a clerk who counts it writes faster, and makes mistakes in people's favour."},
		{"kind": "look", "id": "cloth", "each": [[-22.6, 8.8, 49.1, -19.3, 26.5, 49.8], [19.3, 8.8, 49.1, 22.6, 26.5, 49.8]], "name": "The State's cloth", "say": "Look at the cloth", "sub": "Seventeen metres, on either side of the gate", "at": [[-17.6, 1.2, 58.0], [17.6, 1.2, 58.0]], "toward": [-21.0, 17.0, 49.4], "reach": 3.6, "view": true,
			"text": "A crowned face with its eyes shut, in gold thread on black. The traders in Farport take it for sleep, and the Iron Republic for arrogance. The first lesson at school is that the dead close their eyes because they have seen enough. What it means when a State closes them was put off to the second lesson, and the second lesson was arithmetic."},
		{"kind": "look", "id": "onyx", "each": [[[-14.02, -0.01, 34.5, -6.98, 12.14, 37.4], [-14.02, -0.01, 38.46, -6.98, 12.14, 41.36]], [[6.98, -0.01, 34.5, 14.02, 12.14, 37.4], [6.98, -0.01, 38.46, 14.02, 12.14, 41.36]]], "name": "The stone of the gate", "say": "Look at the stone", "sub": "It is lit from inside", "at": [[-6.6, 1.5, 37.9], [6.6, 1.5, 37.9]], "toward": [-10.0, 5.0, 38.4], "reach": 2.6, "view": true,
			"text": "Onyx, sawn so thin that a lamp comes through it. Behind it runs a passage one shoulder wide, and at four every afternoon somebody goes up there with a can and a ladder. In a winter this arch burns as much oil as a town of two thousand. I have written “excessive?” beside that figure nine times. Coming home by barge, in fog, it is the first thing one sees, and for an hour the only one. I withdraw the question mark."},
		{"kind": "look", "id": "tablets", "name": "The two with the tablets", "say": "Look at the statue", "sub": "One on either side of the door", "at": [[-4.4, 1.7, -25.3], [4.4, 1.7, -25.3]], "reach": 3.2, "seek": [0, 0, 0],
			"text": "Bronze, so Elders of the third rank. A tablet is held up before one's eyes in front of somebody who may not be looked at. I have the same in my sleeve. I was always told that these two stand before the ancestors. I have now stood where they stand, and turned round, and what is in front of them is the queue."},
		{"kind": "look", "id": "studs", "name": "The brass in the pavement", "say": "Look at the studs", "sub": "Eleven of them, up to the sill of the door", "p": [-3.35, 0.1, -12.0], "reach": 2.8, "flat": true, "box": [-3.62, -0.02, -24.5, -3.08, 0.03, -12.3],
			"text": "Whoever stands on brass is no longer waiting but “in attendance”, and that is a different form. The seventy behind them stand on stone, and shuffle. These do not. It was the idea of a colleague of mine. It cost eleven studs, and it has halved the noise."},
		{"kind": "read", "id": "over_the_door", "name": "Over the door", "say": "Read what is over the door", "sub": "Three signs, cut and gilt", "p": [0.0, 2.6, -26.6], "reach": 3.0, "box": [-1.76, 12.08, -26.42, 1.76, 13.22, -26.25],
			"title": "Over the door of the hall", "page": "WORD  ·  GATE  ·  OPEN",
			"note": "Every sign of ours is read twice: once for what it shows, and once for what it is for. A stranger therefore reads: speak, and the gate will open. A clerk reads: the gate is open to what is written. Both are good grammar. In my grandfather's day the Rites was asked which is meant. It has the matter under consideration."},
		{"kind": "look", "id": "shut", "name": "The doors with no lamp", "say": "Look at the door", "sub": "Shut, and no lamp over it", "at": [[26.45, 1.4, 15.27], [26.45, 1.4, -15.27]], "reach": 3.0,
			"each": [[[26.55, -0.01, 14.34, 27.30, 2.72, 15.47], [25.98, -0.01, 15.29, 26.76, 2.72, 16.42]], [[26.55, -0.01, -15.47, 27.30, 2.72, -14.34], [25.98, -0.01, -16.42, 26.76, 2.72, -15.29]]],
			"text": "Four small doors give on this court, and a lamp hangs over two of them. Where there is a lamp one may go in, and where there is none one need not try: I drafted that myself, in my sixth year. These two are for those who carry up the tea and the paper, and are bolted on the other side. Before the lamps, people stood in front of them for days on end, because a door that does not open must surely lead to somebody."},
		{"kind": "read", "id": "wash_sign", "name": "Over the wash room", "say": "Read the sign", "sub": "On the lintel", "p": [-25.2, 2.3, -14.55], "reach": 2.8, "box": [-25.80, 3.90, -15.26, -25.12, 4.30, -14.14],
			"title": "Over the wash room", "page": "WATER  ·  PRIVY",
			"note": "The second sign is the oldest we have: a small figure with its arms held a little away from its sides. The Ancients put it on doors all over the world. For some centuries it was held to mark a shrine. We know better now, and have kept it. It is the one sign that every subject can read, examined or not."},
		{"kind": "read", "id": "letters_sign", "name": "Over the letter-writer", "say": "Read the board", "sub": "It hangs from the roof's beam", "p": [14.42, 1.95, 58.6], "reach": 2.4,
			"title": "Over the letter-writer", "page": "LETTER  ·  BRUSH",
			"note": "The brush is ours. The other sign shows a thing I have never held: a flat white packet, shut with a flap like a tent. The Ancients, it seems, put their letters into little sacks. The sign has outlived the sack by forty generations. We draw it a hundred times a day, and fold ours in three."},
		{"kind": "read", "id": "card", "name": "The card over the trough", "say": "Read the card", "sub": "It hangs where a glass would hang", "p": [-31.0, 1.42, -18.99], "reach": 2.4, "only": true,
			"title": "The card over the trough", "page": "YOU LOOK WELL.",
			"note": "There was to be a looking-glass. It was struck out of the estimate, and somebody asked what should go on the two screws. I had until noon. I remember that I was pleased with it."},
		{"kind": "look", "id": "rails", "name": "The farther rail", "say": "Look at the farther rail", "sub": "The cloaks on it hang very straight", "p": [-32.2, 1.45, 15.95], "reach": 3.2, "like": "cape", "seek": [-29.78, 1.0, 20.60], "along": [-32.35, 1.0, 16.14], "r": 0.35,
			"text": "On the nearer rail hang this morning's, wet. On the farther one hang the cloaks that nobody has come back for. They have been brushed. I passed the line for that every spring, as “sundry, textile”, and supposed it was curtains."},
		{"kind": "look", "id": "blankets", "name": "The State's blankets", "say": "Look at the blankets", "sub": "Folded as the State folds them", "at": [[16.5, 0.15, 81.4], [-16.5, 0.15, 68.6], [-16.5, 0.15, 96.3]], "reach": 2.4, "max": 0.9,
			"text": "Four hundred, grey felt, given out at the first frost and counted in at the thaw. They come back folded. Here and there lies one of figured silk. A bolt was misdelivered in my fourth year and entered under blankets, and an entry once made is renewed. I could have corrected it. I have corrected a good many things."},
		{"kind": "look", "id": "grille", "name": "The grille", "say": "Look at the grille", "sub": "It stands across the white way", "p": [0.0, 1.1, 120.9], "reach": 3.4, "max": 6.0,
			"text": "When an Elder comes in by this way the whole forecourt turns round and looks at the trees. I have seen it from my window: eight hundred backs, and something bright going by behind them. Then this is let down, so that nobody should follow without having noticed it. In thirty-one years it has come down five times. I order the grease."},
		{"kind": "look", "id": "city", "name": "The city", "say": "Look back at the city", "sub": "What there is of it, in this", "at": [[13.1, 1.1, 120.7], [-13.1, 1.1, 120.7]], "toward": [22.0, 7.0, 175.0], "reach": 3.0, "view": true,
			"text": "Fulcrum: seventy-five thousand people on six-sided islands, so that nobody has fewer than three neighbours to complain of. Behind the court gate lies the first of the Waters, and then the Offices Close, and in it on the third floor a window with a lamp, which is mine. I left it burning, so that they should think me late and not gone. Three ring canals were decreed. Two are dug. The third has had its own clerks since before I was born, and the ducks on it do very well."},
	],
	"petitions": [
		{"kind": "look", "id": "elder", "box": [-9.04, 2.88, -59.36, 9.04, 21.32, -59.2], "lift": [0.0, 0.0, 0.32], "name": "The Elder on the stone", "say": "Look at the one who hears", "sub": "Nobody looks for long", "p": [0.0, 1.5, -30.0], "toward": [0.0, 11.0, -58.0], "reach": 5.0, "view": true,
			"text": "Eighteen metres of lit stone, and on it the shadow of somebody who does not move. The shoulders are nine metres across. When I was small we were told that the Elders never stop growing, because they never stop living. No schoolbook says so. No schoolbook has ever been asked to say that it is not the case."},
		{"kind": "look", "id": "lines", "boxes": [[0.74, 0.008, -51.66, 0.86, 0.008, -0.15, 1], [-0.86, 0.008, -51.66, -0.74, 0.008, -0.15, 1]], "name": "The two white lines", "say": "Look at the two lines", "sub": "The Heirs' way, or its edges", "p": [0.0, 0.2, -4.6], "toward": [0.0, 0.0, -9.0], "reach": 2.8, "view": true,
			"text": "The Heirs' way goes on through the hall, but only its edges do. People have stood along it since six with bundles and children, and not a hem lies over. There is no rope, and no usher sees to it. I know what a wall costs by the metre. This is the cheapest we have ever built."},
		{"kind": "look", "id": "praying", "name": "Hands together", "say": "Look at the statue", "sub": "Bronze, praying", "p": [-22.4, 1.9, -12.4], "reach": 3.4, "seek": [-23.75, 2.4, -12.4], "max": 4.6,
			"text": "An Elder, praying. One is taught that they pray to the Ancients, whose heirs they are. The Code uses that word, and we do not use it in front of them. It makes one think of a will, and of who else may have been named in it."},
		{"kind": "look", "id": "granaries", "name": "The one who opened the granaries", "say": "Look at the statue", "sub": "Bronze, palms up", "p": [-22.4, 1.9, -22.4], "reach": 3.4, "seek": [-23.75, 2.4, -22.4], "max": 4.6,
			"text": "She governed here in the second winter of the State, and opened the granaries without a form. The hands are as one holds them when it rains after a dry year. It is the only case on record. I used to think that she was set up in this hall as an encouragement. I think now that it is to show what it takes: one has to be made of bronze."},
		{"kind": "look", "id": "celadon", "name": "The one in glazed clay", "say": "Look at the statue", "sub": "Neither metal nor stone", "p": [-22.4, 1.9, -32.4], "reach": 3.4, "seek": [-23.75, 2.4, -32.4], "max": 4.6,
			"text": "Metal is an Elder, stone is one of ours, and this is fired clay with a celadon glaze. The rank was under consideration when the workshop wanted an answer, and something had to be standing here by the feast. That was four hundred years ago. The question comes round to my office every spring. I pass it on with the others."},
		{"kind": "look", "id": "surveyor", "name": "The surveyor", "say": "Look at the statue", "sub": "White stone, arms crossed", "p": [-22.4, 1.9, -42.4], "reach": 3.4, "seek": [-23.75, 2.4, -42.4], "max": 4.6,
			"text": "Stone: one of ours. When the lakes broke, at the end of the Ancients, the water took every boundary in the lowlands with it. He measured them again, with a chain, in nineteen years. When people could not tell him where their village ended he wrote: where they stop knowing each other's dogs. The land register rests on that chain. It hangs in my Ministry, and it is four fingers short."},
		{"kind": "look", "id": "again", "name": "The same five", "say": "Look at the statue", "sub": "It seems familiar", "at": [[22.4, 1.9, -12.4], [22.4, 1.9, -22.4], [22.4, 1.9, -32.4], [22.4, 1.9, -42.4]], "reach": 3.4, "seek": [23.75, 2.4, 0], "max": 4.6,
			"text": "On this side stand the same five, in another order. The estimate was for ten great persons. On enquiry there had been five."},
		{"kind": "look", "id": "tube", "name": "The tubes", "say": "Look at the tubes", "sub": "Two go up from every desk", "p": [-11.55, 2.6, -7.4], "reach": 2.4, "box": [-11.66, 1.2, -7.95, -11.05, 11.0, -6.85],
			"text": "It takes the capsule out of one's fingers a moment before one has decided to let go. Everything that is written in the State goes by these: forty thousand capsules a day in this city, with a felt ring at either end of each, and I order the felt. When the shifts change and everybody sends at once, the pipes beside the screen sound a chord. The musicians of the Rites have been forbidden to use it."},
		{"kind": "read", "id": "no_man", "name": "On the small door", "say": "Read the sign", "sub": "A beam across the lintel", "at": [[-18.7, 2.5, -58.9], [18.7, 2.5, -58.9]], "reach": 2.8, "box": [0, 2.96, -59.10, 0, 3.54, -58.98], "wide_box": 1.24,
			"title": "On the small door", "page": "NO  ·  PERSON",
			"note": "The Ancients' small figure again, with a stroke through it. It can be read: nobody may go in. It can also be read: there is nobody in there. Petitioners are told that it is the first."},
		{"kind": "look", "id": "arc", "name": "The lamp", "say": "Look at the lamp", "sub": "It is as large as a pea", "p": [0.0, 2.55, -64.95], "reach": 2.2, "max": 1.2,
			"text": "All the light in that hall, and it is as large as a pea. Two people keep it, an hour each, and they are taught to breathe to the side. It is the only flame in the building whose going out would have to be explained."},
		{"kind": "read", "id": "answers", "name": "The answers", "say": "Read the answers", "sub": "A reading stand, by the wall", "p": [3.3, 2.8, -65.62], "reach": 2.2, "r": 0.5, "max": 1.4,
			"title": "To be spoken", "page": "WHILE THE ELDER SITS:\nWHAT THE ELDER SAYS.\n\nWHEN THE ELDER CANNOT SIT:\nHEARD.\n\nWHEN WHAT THE ELDER SAYS CANNOT BE SENT DOWN:\nHEARD.\n\nSINCE THE FIRST FROST, DAILY:\nHEARD.",
			"note": "Four hands, one below the other, and only the last of the inks is still black. As a young clerk one is told that the answers are few. One takes it for a remark about their quality."},
		{"kind": "look", "id": "horn", "name": "The voice", "say": "Look at the horn", "sub": "Brass, and turned to the wainscot", "p": [-3.4, 3.0, -65.4], "reach": 2.3, "r": 0.6, "max": 1.6,
			"text": "On the other side it is said to come from everywhere. It comes down that pipe, from a room on the third floor. Twelve jars of honey a year are entered “for the voice”. I took it to be the choir."},
		{"kind": "look", "id": "overshoes", "name": "The ushers' overshoes", "say": "Look at the overshoes", "sub": "Under the capes, a pair to a peg", "p": [22.55, 0.4, -62.0], "reach": 2.3, "r": 1.6, "max": 0.6,
			"text": "Felt, worn over the shoe, so that nobody hears an usher come. I had supposed that it was a matter of dignity. It was the ushers who asked for them. They had noticed that people stop crying when they hear steps, and did not want to be the reason."},
		{"kind": "look", "id": "visors", "name": "The visor cases", "say": "Look at the visors", "sub": "Smoked glass, on velvet", "at": [[20.25, 1.0, -65.5], [21.85, 1.0, -65.5]], "reach": 2.3, "each": [[19.79, 0.0, -65.98, 20.71, 1.81, -65.5], [21.39, 0.0, -65.98, 22.31, 1.81, -65.5]],
			"text": "For the ushers who go up. The glass is smoked, so that nobody can tell where they look. The Elders wear them too, and among themselves, one hears, it is not thought quite polite: it is as good as saying that there is something in one's eyes. I do not know what. I only know the order for smoked glass, and that it has gone up by a third since I took it over."},
	],
	"register": [
		{"kind": "look", "id": "clock", "name": "The Clock's small sister", "say": "Look up at the clock", "sub": "Over the Paper Gate, on the gallery", "at": [[0.0, 1.7, -32.6], [0.0, 6.4, -34.2]], "reach": 3.0, "seek": [0.0, 6.5, -35.2], "one": true, "only": true, "max": 5.0, "r": 3.0,
			"text": "The ancestors come out on the hour, one behind the other, and go in again by the other door. It is the small sister of the Clock that bridges the street under my window, and agrees with it to the second. The great one shows the sun, the giant, this world and its moons, and leaves out everything else. When the Republic's astronomers announced a new planet this autumn, we were asked what the Clock says about it. The Clock says nothing. We sent them that, under seal."},
		{"kind": "look", "id": "desks", "name": "Fifty-four desks", "say": "Look at the desks", "sub": "They all face the door", "p": [-4.0, 1.1, -6.6], "reach": 2.8, "only": true,
			"text": "Whoever comes in is seen by fifty-four people, and none of them looks up. I know how that is done: one looks at the shoes. I sat at one like these for nine years, third row, beside the stove. One gets there by three days in the examination cells, with one's own bread and water, writing from memory. Of the three hundred who went in with me, two sat down at a desk. The other is Censor for the lower river now, and we do not speak."},
		{"kind": "read", "id": "copies", "name": "What is being copied", "say": "Read what is being copied", "sub": "Three sheets, and the ink is wet", "p": [4.0, 1.1, -6.6], "reach": 2.4, "only": true, "hand": true,
			"title": "To be copied twice",
			"pages": ["TO WHOM IT MAY STILL CONCERN.\n\nIn the spring we were counted as four. We are three. Since then we have been asked for the salt of four, and have paid it, because the form does not go lower than last year.\n\nWe ask to be counted.",
				"TO WHOM IT MAY STILL CONCERN.\n\nMy son went out at Farport in the year of the great wave, and stands on the list as absent without leave. Every quarter he is fined.\n\nI do not ask for him. I ask that he be excused.",
				"TO WHOM IT MAY STILL CONCERN.\n\nI have petitioned nineteen times about our well. This is not about the well.\n\nI wish it to be known that we have dug one."],
			"note": "A fair hand, and in a hurry. The rule is that the spelling is left as it was. The rule says nothing about blotting, and the second sheet had been blotted twice."},
		{"kind": "look", "id": "boxes", "name": "The boxes", "say": "Look along the boxes", "sub": "Two floors of them, down both sides", "at": [[-14.3, 1.5, -17.44], [14.3, 1.5, -11.32]], "reach": 2.6, "only": true, "max": 4.3,
			"text": "One box is one district for one year, and nothing is ever thrown away. The newest are by the door. At the far end stand the first winters of the State, when there was no paper but what the Ancients had left lying about, and the clerks wrote on the backs. It is forbidden to read the other side. The one I had in my hand is about a sale of chairs."},
		{"kind": "look", "id": "shelver", "name": "The Shelver", "say": "Look up at the Shelver", "sub": "It has a ladder, and a lamp of its own", "p": [13.5, 1.7, -21.2], "reach": 3.0, "seek": [14.14, 2.9, -21.2], "only": true, "max": 3.4,
			"text": "It was a porter once, by the shoulders. It has been told that the boxes want putting back, and it puts them back, by an order of its own which nobody has ever been able to write down. The clerks no longer object. When something cannot be found they stand at the foot of the ladder and say what it is, and as a rule that is the box it brings down next. The return for last winter says: mislaid by system, two hundred and six; recovered by courtesy, two hundred and six."},
		{"kind": "read", "id": "door_list", "name": "The door-list", "say": "Read the door-list", "sub": "It hangs beside the Paper Gate", "p": [2.62, 1.5, -35.9], "reach": 2.3, "box": [2.38, 1.17, -36.01, 2.90, 1.80, -35.94],
			"title": "Through the Paper Gate, this day", "page": "BALES, BANDED: 22\nBOXES, RETURNED: 7\nCAPSULES: 611\nOTHER: 1 ITEM, UNFOLDED, TO BE RETURNED",
			"note": "Nothing goes through that door but paper, and so there is no column for persons. They considered me for some time. The last line is I."},
	],
	"undercroft": [
		{"kind": "look", "id": "piers", "like": "croft_pier", "seek": [10.5, 11.3, -21.0], "r": 1.0, "name": "The piers", "say": "Look at the piers", "sub": "Five metres through, and they go on into the dark", "p": [4.2, 1.1, -14.0], "toward": [10.5, 4.5, -21.0], "reach": 3.0, "view": true,
			"text": "Thirty-six of them, and everything I have seen today and everything I have yet to see stands on these. The Ancients set them. We have no drawing. Each spring somebody from the Works is rowed round with a mallet, strikes every pier once, and listens. The report comes to my office on a sheet by itself. It is one word long, and has been the same word for two hundred years: “Still.”"},
		{"kind": "look", "id": "marks", "name": "How deep it is", "say": "Look at the marks", "sub": "Cut in the causeway's side", "p": [4.7, -0.45, -25.4], "reach": 2.4, "box": [4.49, -1.02, -25.42, 4.52, -0.06, -25.02],
			"text": "A mark for every hand of water, and a gilt one at five and at ten. A warden reads it at dusk and at dawn, goes up, and writes it down, and by noon I have the fair copy. In thirty-one years it has moved twice. Both times it was the handwriting."},
		{"kind": "look", "id": "punt", "name": "The wardens' punt", "say": "Look at the punt", "sub": "A pole, a lamp, and a pail for the measure", "p": [5.0, -0.1, -21.3], "reach": 2.8, "seek": [5.84, -0.8, -21.3], "only": true, "max": 5.2,
			"text": "Every evening the pail is dipped beside the Sleeper's crown and carried up to a carp. If the carp goes on eating, the city may drink. It is the forty-third carp. It holds the lowest rank there is, so that it may be paid."},
		{"kind": "look", "id": "wheel", "like": "Wheel", "seek": [17.5, 3.1, -42.0], "r": 1.5, "name": "The wheel", "say": "Look at the wheel", "sub": "It turns, out there, by itself", "p": [8.3, 1.2, -42.0], "toward": [17.5, 3.1, -42.0], "reach": 2.8, "view": true,
			"text": "What it turns has never been agreed on. The Works oils it. An Elder was asked, in my grandfather's time, and answered that it was not ours, and would stop when it had finished. That was taken down word for word, and is read out to every new engineer on the day of the appointment."},
		{"kind": "look", "id": "mains", "box": [-7.74, 6.87, -92.02, -7.06, 8.39, 0.02], "name": "The mains", "say": "Look up at the mains", "sub": "A spark goes by in them, and another", "p": [-3.9, 1.4, -56.0], "toward": [-6.7, 6.6, -61.0], "reach": 3.0, "view": true,
			"text": "Each spark is a sheet of paper on its way up. In my first year I sent off a private question by mistake, folded in with the quarter's return. It was not even a good question. I have watched for the answer ever since, as one watches for a guest one no longer expects: without hope, but with the good cups out."},
		{"kind": "read", "id": "letter_up", "name": "Over the rack", "say": "Read the sign", "sub": "It says what will happen", "p": [-3.75, 1.9, -85.1], "reach": 2.4, "box": [-3.95, 1.75, -85.50, -3.80, 2.16, -84.70],
			"title": "Over the rack", "page": "LETTER  ·  UP",
			"note": "Two signs, and nobody is told to do anything. The first lies in the rack, and the second is what becomes of it. In the Offices we work for years to write an order as short as that, and then somebody adds “where applicable”."},
		{"kind": "look", "id": "breech", "name": "The breech", "say": "Look at the breech", "sub": "Three throats, with a door of glass to each", "p": [-3.1, 1.1, -88.4], "reach": 2.2, "max": 4.4, "r": 2.2,
			"text": "Here writing leaves the ground. The glass is opened, the capsule laid in, the lever leaned on, and there is a sound like somebody drawing breath before a speech. Then there is no speech. Everything that led up to this moment I could recite. For what comes after it I have never had so much as a form."},
		{"kind": "look", "id": "cut", "name": "The way up", "say": "Look at the way ahead", "sub": "It climbs, and there is not a step in it", "p": [0.0, 1.9, -98.5], "toward": [0.0, 5.0, -118.0], "reach": 3.2, "view": true,
			"text": "The Ancients moved something through here that was heavy, or had wheels, or did not care to be jolted. The Works has a school of thought for each. It grows narrow three times. Past the last frame I found that I was walking slower, and holding my sleeves in. The warden saw me see it, and nodded, as one does when a new machine runs."},
	],
	"throat": [
		{"kind": "look", "id": "mains", "box": [-2.72, 0.7, -3.12, 2.72, 90.03, 3.12], "name": "The mains, going up", "say": "Look up the mains", "sub": "Ninety metres of brass", "p": [0.0, 1.5, 13.4], "toward": [0.0, 34.0, 0.0], "reach": 3.4, "view": true,
			"text": "Everything that was written in the State today goes up through here. I laid a hand on it. It is quite cold, and it trembles a little, all the time. At a desk one sees the sheets go by one at a time. I had not known that all of them together could be felt."},
		{"kind": "read", "id": "rest", "name": "On the fourth landing", "say": "Read the plate", "sub": "Cut in bronze, over the slab", "p": [1.16, 21.55, -18.01], "r": 0.6, "max": 1.1, "reach": 2.6,
			"title": "On the fourth landing", "page": "UP  ·  STOP  ·  UP",
			"note": "There is a landing every thirty treads, because that is as far as an Elder goes on one breath. The plate was put up after several people had tried it. The sign in the middle is a raised hand. I have seen it once already today, eighteen metres high, over the queue, and the handbook had it as “welcome”."},
		{"kind": "look", "id": "linen", "name": "Linen for the eyes", "say": "Look at the linen", "sub": "Three rows of pegs", "p": [-10.75, 26.50, -14.50], "r": 1.0, "max": 1.6, "reach": 2.6,
			"text": "The next door does not open to a face that looks at it, and there are people who do not trust themselves. Nobody is made to take one. I have signed for these as “bandage, narrow”. One hard winter I had the number halved, on the ground that nobody on this stair had reported an injury."},
		{"kind": "look", "id": "face", "name": "The face on the door", "say": "Look at the face", "sub": "One is not supposed to", "p": [-16.6, 32.6, -0.9], "reach": 4.6, "seek": [-17.5, 33.0, -0.9], "like": "ClosedEye", "r": 2.5,
			"text": "A face as wide as the door, in two halves, with its eyes shut. It does not open to anybody who looks at it. I looked at it. It is very fine work."},
		{"kind": "look", "id": "saucers", "name": "Seven saucers of oil", "say": "Look at the little lamps", "sub": "One of them is not lit", "p": [-13.52, 35.62, 12.04], "box": [-14.25, 35.53, 11.50, -13.05, 35.68, 12.80], "reach": 2.6,
			"text": "The strip in the wall has gone out, and somebody has set seven saucers of oil under it. They stand in no return. Every quarter the oil for this stair has come out short by about a cupful, and every quarter I have written “evaporation”. I shall go on writing it."},
		{"kind": "look", "id": "masks", "name": "The wall of masks", "say": "Look at the masks", "sub": "Fifty and some, and it is one face", "p": [12.9, 47.2, 12.9], "reach": 3.4, "seek": [13.2, 47.0, 13.2], "like": "mask_mask", "r": 3.0,
			"text": "I order these by the gross: “face, white, one size”. The kiln has asked twice whether there might not be a second kind, since the people who make them have begun to meet it in their sleep. The question was sent up. What came back down the tube was a mask."},
		{"kind": "look", "id": "robes", "name": "The robes on the rail", "say": "Look at the robes", "sub": "Grey, and there is a number in each collar", "p": [15.2, 46.4, 8.75], "reach": 2.8, "seek": [15.85, 46.2, 9.14], "like": "cape_felt", "r": 2.2,
			"text": "A hundred and twenty of them serve above, and no robe is anybody's: one takes the next. My sister walks on the outside of her feet. As a child she wore every hem through on the left side, and was scolded for it. I went along the rail and looked at the hems. They have all been mended."},
		{"kind": "look", "id": "visor", "like": "Scan", "seek": [-4.74, 61.97, -16.14], "r": 1.5, "name": "The light that reads", "say": "Look at the light", "sub": "It stands across the way like a sheet of water", "p": [-4.74, 61.2, -16.14], "toward": [-4.74, 61.6, -16.14], "reach": 3.4, "view": true,
			"text": "It reads what is behind the mask. What it looks for we have not been told. The Censorate keeps a list of the people it has turned back, and I am one of the four who have seen it. It is short, and it is not the list one would have written oneself."},
		{"kind": "look", "id": "wakes", "name": "The wall that wakes", "say": "Look at the lines", "sub": "They were dark a moment ago", "p": [8.67, 56.60, -15.83], "r": 1.2, "max": 2.2, "reach": 2.4,
			"text": "They come up when somebody is near, and go down again when nobody is. I took three steps back, and they went out. I came forward, and there they were. For the sake of completeness I must state that I did this five times."},
		{"kind": "look", "id": "seat", "name": "The seat over the drop", "say": "Look at the seat", "sub": "The last but one before the top", "p": [-16.54, 65.62, -7.22], "r": 0.7, "reach": 2.4, "max": 2.2,
			"text": "Somebody has laid a felt pad on the slab, and it is worn at one end only. Whoever comes to sit here sits right at the edge, as one does when one is keeping a place for somebody."},
	],
	"roll": [
		{"kind": "look", "id": "names", "each": [[-6.44, 0.4, -19.23, -5.5, 8.0, -12.96], [5.5, 0.4, -19.23, 6.44, 8.0, -12.96], [-6.44, 0.4, -40.35, -5.5, 8.0, -34.08], [5.5, 0.4, -40.35, 6.44, 8.0, -34.08]], "name": "The names", "say": "Look at the names", "sub": "A plate to each of them, by houses", "at": [[-5.3, 1.7, -13.2], [5.3, 1.7, -13.2], [-5.3, 1.7, -36.4], [5.3, 1.7, -36.4]], "toward": [-6.0, 2.4, -14.0], "reach": 3.0, "view": true,
			"text": "This is the one list in the State that has never crossed my desk. We do not know how many of them there are, and one does not ask. A plate is lit while its owner is at home. I have worked it out three times, from the tea, and made it thirteen hundred, and thirteen hundred is about what is lit. It had never come to me that there might also be those who are not."},
		{"kind": "look", "id": "barred", "each": [[-6.44, 0.4, -29.79, -5.5, 8.0, -23.52], [5.5, 0.4, -29.79, 6.44, 8.0, -23.52]], "name": "The plates with a bar", "say": "Look at the bars", "sub": "Here and there, one across a name", "at": [[-5.3, 1.7, -24.8], [5.3, 1.7, -24.8]], "toward": [-6.0, 2.4, -25.6], "reach": 3.0, "view": true,
			"text": "One does not say that they are dead, because they are not. They have withdrawn. They are carved, and mourned, and taken off the tea, and they live upstairs. When a subject dies, my office sends the family a sheet with a black edge. For these there is a sheet with a white one. It is a good stock, with no wording on it at all. I have sent eleven this winter."},
		{"kind": "look", "id": "blank", "name": "The blank plates", "say": "Look at the blank plates", "sub": "Cut, polished, screwed on, and empty", "at": [[-5.4, 1.7, -56.8], [5.4, 1.7, -56.8]], "reach": 3.0, "seek": [5.98, 2.4, 0], "like": "blank", "r": 1.6,
			"text": "There is room for some three hundred more. The Works dusts them. The two youngest names on this wall were put up in one week, twenty years ago. I remember it, because an order came down with them for four dozen coat pegs, to be fixed at the height of my hip, and I sent it back with a query. It was returned to me with the word “yes”."},
		{"kind": "look", "id": "between", "box": [-6.44, 0.4, -51.39, -5.5, 8.0, -45.12], "name": "Between the names", "say": "Look for a name", "sub": "Not one of theirs", "p": [-5.3, 1.7, -47.6], "toward": [-6.0, 2.2, -48.2], "reach": 3.0, "view": true,
			"text": "Between one plate and the next is a finger's breadth of black stone, and nothing is written on it. Those who serve here give up their names downstairs, with their shoes, and are given a receipt. I drafted the receipt. I looked all the same, from the rail up to as high as one can read."},
	],
	"well": [
		{"kind": "look", "id": "light", "name": "The light in the Well", "say": "Look up", "sub": "Two hundred metres of it", "p": [0.0, 136.5, 17.4], "toward": [0.0, 200.0, 0.0], "reach": 3.0, "view": true,
			"text": "The roof throws the noon straight down, and six rings of leaves, cut from white stone, catch it on the way, so that it reaches everybody and dazzles nobody. At school we were taught that the State is like that. I had always taken it for a figure of speech."},
		{"kind": "look", "id": "exchange", "name": "The exchange", "say": "Watch the crowd", "sub": "Two by two, and it is one face", "p": [-6.4, 136.5, 16.6], "toward": [-14.0, 136.2, 9.0], "reach": 3.2, "view": true,
			"text": "Each of them speaks for somebody upstairs. They stand in pairs, and agree with one another on somebody's behalf, and bow, and take the next. Once, in my tenth year, a mask told me at the screen: “It has been considered.” I went home comforted. It had not occurred to me that it might have been considered here, standing up, between two cups of tea."},
		{"kind": "look", "id": "way", "name": "The green line", "say": "Look at the green line", "sub": "It is let into the floor", "p": [0.0, 135.6, 21.0], "reach": 2.6, "flat": true, "box": [-20.0, 135.007, -20.95, 0.42, 135.02, 24.2],
			"text": "It runs from the arch round two sides of the square to the lift, and whoever is here for the first time walks on it and looks at their shoes. The people who live here cut across. I tried to cut across. Four metres from the line I noticed that I was holding my tablet up before my eyes."},
		{"kind": "look", "id": "bead", "name": "The bead on the rod", "say": "Look at the bead", "sub": "It stands where the cage stands", "p": [-10.9, 136.6, -18.9], "reach": 2.8, "box": [-12.92, 138.15, -21.34, -11.08, 143.52, -20.22],
			"text": "One sees how far off the cage is, and so one sees how long one will be waiting. I have asked for one of these for the Offices four times. It was refused each time, on the ground that people would then be able to see how long they will be waiting."},
		{"kind": "look", "id": "game", "name": "The stones game", "say": "Look at the game", "sub": "Nobody has moved for some time", "p": [14.3, 136.0, 14.03], "reach": 2.8, "like": "game", "r": 1.4,
			"text": "These are old proxies, with nobody left to speak for. The two whose board this is spoke for twenty years for two Elders who did not agree. The Elders have withdrawn since. The disagreement was only just becoming interesting, and it would have been a pity."},
		{"kind": "look", "id": "tree", "name": "The trees in the square", "say": "Look at the tree", "sub": "Its leaves are little fans", "p": [10.0, 136.4, 17.3], "reach": 2.6, "seek": [11.1, 135.4, 19.23], "like": "tub_170", "r": 1.4,
			"text": "The Ancients planted them along their streets, and they stood there through everything that happened to the streets. This one drops its leaves all in one night, and nobody can say beforehand in which. There is a wager on it. It stands in the accounts as “forecasting”, and I have never asked who forecasts."},
		{"kind": "look", "id": "eye", "like": "rail_183_brz", "seek": [0.0, 135.6, 0.0], "r": 14.0, "top": 0.14, "name": "The hole in the floor", "say": "Look over the rail", "sub": "There are fields down there, under lamps", "p": [4.5, 136.2, 13.8], "toward": [2.0, 75.0, 4.0], "reach": 2.4, "view": true,
			"text": "This house grows everything it eats, sixty metres below its own square, so that it need ask nobody for anything. The villages on the lower river do not know that. Every autumn they send up a tenth, for the Elders' table, and we send down a receipt. I know what is done with it. It is put somewhere very dry, and counted."},
		{"kind": "read", "id": "mask_sign", "name": "Over the mask maker's door", "say": "Read the sign", "sub": "Over the mask maker's door", "p": [-11.2, 136.6, 33.6], "reach": 2.8, "box": [-12.74, 139.02, 34.90, -9.66, 140.18, 35.06],
			"title": "Over the mask maker's door", "page": "EYE  ·  PERSON",
			"note": "In the handbook these two together are “witness”. In the street they mean “careful, somebody is looking”. Over this door they are simply what he sells."},
		{"kind": "look", "id": "clocks", "name": "The clock man's window", "say": "Look in the window", "sub": "It is the same time on all of them", "p": [15.27, 136.6, 34.3], "reach": 2.4, "box": [14.53, 135.97, 34.86, 16.01, 138.74, 36.06],
			"text": "Every one of them has both its hands level, and there is no such hour. I stood there for quite a while before I saw that it is an eye, and shut. That is how he sells them. Whoever buys one has to wake it."},
		{"kind": "look", "id": "lamps", "name": "The lamp mender's window", "say": "Look in the window", "sub": "One of them is not lit", "p": [9.67, 136.6, 34.3], "reach": 2.4, "box": [8.93, 135.97, 34.86, 10.41, 138.74, 36.06],
			"text": "All of them are lit but one, and in front of that one another lies on a cloth, taken to pieces, with the tools beside it in their order, so that whoever goes by can see that mending is no secret. I can think of three ministries that would not dare to."},
		{"kind": "look", "id": "brushes", "name": "The brush maker's window", "say": "Look in the window", "sub": "From the greatest to the least", "p": [-32.08, 136.6, -13.82], "reach": 2.4, "box": [-33.63, 135.97, -15.14, -31.88, 138.74, -13.28],
			"text": "The greatest takes two hands, and writes the name of a gate. The least has nine hairs, and writes the number inside a customs seal. I own one like it. The First Secretary gave it to me on the day of my appointment, and said that I would know when to use it. I am still waiting to know."},
		{"kind": "look", "id": "robes", "name": "The robe house's window", "say": "Look in the window", "sub": "Green, on its bar, as one wears it", "p": [12.73, 136.6, -34.3], "reach": 2.4, "box": [11.99, 135.97, -36.06, 13.47, 138.74, -34.86],
			"text": "I have met that green before. It lay on my table one morning, a strip as long as a finger, gummed to a form, with the question: “This, or darker?” I wrote “this”, and went to lunch. I turned round, and there were two hundred of them walking about."},
		{"kind": "look", "id": "grain", "box": [-14.34, 74.99, -11.76, -6.96, 75.66, -0.54], "name": "The grain under the lamps", "say": "Look at the grain", "sub": "Four cuttings in the year", "p": [-15.4, 76.3, -8.9], "toward": [-13.0, 76.1, -7.5], "reach": 2.8, "view": true,
			"text": "I knew it as a line in a table: winter wheat, under lamps, four cuttings in the year. I had not known that it rustles. There is no wind down here. The gardeners say that it is the crowd in the square overhead, walking home."},
		{"kind": "look", "id": "caps", "boxes": [[-23.78, 79.9, -14.72, -20.73, 83.2, -10.98]], "name": "The shelves that want no light", "say": "Look at the shelves", "sub": "Pale caps, shelf over shelf", "p": [-6.6, 76.4, -3.8], "toward": [-22.4, 82.0, -12.9], "reach": 2.8, "view": true,
			"text": "They ask for no light and are given none, and every morning what was wanted of them has been done. It is the only department in the house without arrears. I looked round for somebody to congratulate, and there was nobody there but the mushrooms."},
		{"kind": "look", "id": "labels", "name": "The drawers of seed", "say": "Look along the drawers", "sub": "A label to each, in a small hand", "p": [-20.3, 76.5, 14.03], "reach": 2.6, "box": [-22.26, 75.70, 12.70, -20.85, 77.66, 14.96],
			"text": "Whatever was ever grown in the State has its drawer, and most are called after where it came from: Upper Ford, Three Willows, Ferryman's Acre. I know seven of the names from the land register. They stand in it under “water”."},
		{"kind": "look", "id": "washing", "like": "airing", "seek": [15.0, 161.0, 19.0], "r": 9.0, "name": "What people have hung out", "say": "Look at what hangs there", "sub": "Awnings, lamps, something to air", "p": [-20.2, 151.3, -11.7], "toward": [15.0, 161.0, 19.0], "reach": 2.4, "view": true,
			"text": "It is forbidden by the house rules, section nine. On four floors there is not a bay without something over the rail, and above that it thins, floor by floor, until at the tenth there is nothing at all. I drafted section nine. The balconies look a good deal better than the section."},
		{"kind": "look", "id": "paper", "name": "A paper window", "say": "Look at the window", "sub": "Somebody is at home behind it", "p": [-8.0, 151.6, -26.7], "reach": 2.4, "box": [-9.02, 150.55, -27.62, -6.98, 153.45, -26.98],
			"text": "Paper, where one might have had glass: it lets the light in and keeps the faces out. It is changed every autumn, and the old sheets come down to us for pulp. People write on them first. I have kept two of those, against the rules. One says “mind the third step”. The other is a recipe."},
		{"kind": "look", "id": "front", "name": "The front of the Gold House", "say": "Look across at the lit window", "sub": "There is a shadow in it", "at": [[-20.9, 256.4, -12.0], [0.0, 256.4, 25.2], [20.9, 256.4, -12.0]], "one": true, "toward": [0.0, 268.0, -26.3], "reach": 2.6, "view": true,
			"text": "From the square it is a lit window with a shadow in it, very high up, and people down there lower their voices when they notice it. From here one sees what throws the shadow. It is a face, and it is asleep. One could have talked quite normally all along."},
	],
	"refuge": [
		{"kind": "look", "id": "lock", "like": "LockIn", "seek": [0.0, 1.7, -6.63], "r": 1.5, "name": "The two doors", "say": "Look at the second door", "sub": "It does not open before the first is shut", "p": [0.0, 1.5, -4.6], "toward": [0.0, 1.8, -7.0], "reach": 2.6, "view": true,
			"text": "One door is always shut, so that there is a moment in between in which one is nowhere. The mist tastes of nothing at all. We have the same arrangement in the Offices. It is called the second interview."},
		{"kind": "look", "id": "lamp", "box": [-3.21, 6.8, -23.4, 3.21, 10.72, -16.6], "name": "The lamp", "say": "Look up at the lamp", "sub": "Six petals out, and the middle lit", "p": [3.4, 1.0, -15.4], "toward": [0.0, 7.4, -20.0], "reach": 2.8, "view": true,
			"text": "The Ancients left it, and most of it is dead. What still burns is as wide as a person is long. “Nobody planned that,” I was told, and a little later I was told it again."},
		{"kind": "look", "id": "empty", "name": "Bodies, waiting", "say": "Look at the rack", "sub": "Veiled, with their arms hanging", "at": [[12.2, 1.4, -12.9], [-12.2, 1.4, -12.9]], "reach": 2.4, "seek": [13.42, 1.3, -12.25], "only": true, "max": 3.0,
			"text": "In the return for the stores they stand as “persons, empty”. The wording came from the Refuge itself, and I remember thinking it cold. Now that I have stood in front of one, it seems to me if anything a little forward."},
		{"kind": "look", "id": "kept", "name": "Those who are kept", "say": "Look at those who are kept", "sub": "Three of them, and a line of light over each", "p": [0.0, 1.3, -33.0], "reach": 2.6, "like": "cryo_sarcophagus", "seek": [0.0, 0.5, -34.6], "r": 3.2,
			"text": "They are kept until something has been invented, and over each of them it is written what. The one in the middle has been waiting for so long that the word has gone out of use, and nobody can say any more what it is that he has."},
		{"kind": "look", "id": "between", "name": "The shelf in between", "say": "Look at the jar", "sub": "There is a small light in it", "p": [11.6, 1.4, -26.7], "reach": 2.4, "seek": [12.90, 1.0, -27.45], "only": true, "max": 2.6,
			"text": "What is to go over from the old body into the new one stands here in between. It takes about an hour, and for that hour it is on a shelf. I asked myself under what heading one would have to declare it. Not goods. Not persons. I am afraid that it has been going through my books as “sundries, fragile”."},
		{"kind": "look", "id": "faces", "name": "Five faces", "say": "Look at the faces", "sub": "They lie on their backs", "p": [5.3, 1.0, -18.4], "reach": 2.4, "seek": [5.6, 0.6, -18.8],
			"text": "One may choose. They differ by about the thickness of a sheet of paper, in the brow, and at the corners of the mouth. People ask for the one that is most like them. Then they are shown it in a glass, and take one of the others."},
		{"kind": "look", "id": "families", "name": "The families", "say": "Look up at the gallery", "sub": "There is lamplight behind the glass", "p": [-4.2, 1.2, -14.4], "toward": [-12.6, 7.0, -12.7], "reach": 2.8, "view": true,
			"text": "A family may watch, behind glass, by lamplight, with cushions. That was not always so. It was found, in the second century of the State, that those who had not been let in to watch went on for years laying one place too many at table. The cushions are cheaper."},
	],
	"house": [
		{"kind": "look", "id": "face", "box": [-2.26, 6.0, -1.2, 2.26, 12.7, 0.0], "name": "The gold face", "say": "Look at the face", "sub": "Seven metres, and asleep", "p": [0.0, 1.4, -11.2], "toward": [0.0, 9.6, -0.6], "reach": 3.2, "view": true,
			"text": "I took it for the founder of the house. It is nobody. When the gold had been bought and the wall built, the forty-two could not agree on whose face it should be, and so it was settled that each of them should add one line. Forty-one did. The last one closed the eyes."},
		{"kind": "read", "id": "sign", "name": "Over the way out", "say": "Read the sign", "sub": "On the lintel, under the face", "p": [0.0, 1.6, -2.4], "reach": 2.8, "box": [-2.14, 5.09, -0.40, 2.14, 5.59, -0.32],
			"title": "Over the door of the Gold House", "page": "HOME  ·  SUN  ·  WATER",
			"note": "One looks for “gold” in it somewhere, or for “high”. Somebody must have asked them what a house needs. The same three signs stand over the public bath in the fourth ward, in another order."},
		{"kind": "look", "id": "clock", "name": "The house's clock", "say": "Look at the clock", "sub": "It has a corner to itself", "p": [-9.0, 1.3, -21.7], "reach": 2.4, "seek": [-9.9, 1.2, -23.2], "only": true, "max": 3.2,
			"text": "By my reckoning it is four minutes behind the Clock that bridges the street under my window. A clerk of the Offices is fined for four minutes. Here I suppose that it is the city which is early."},
		{"kind": "look", "id": "niche", "name": "The niche", "say": "Look at the niche", "sub": "The dead of the house", "p": [9.0, 1.3, -21.8], "reach": 2.4, "seek": [9.9, 1.2, -23.35], "only": true, "max": 3.2,
			"text": "A common house has its dead over the door, all of them, and one bows on the way in and again on the way out. Here there is one niche, for forty-two suites, and it is very clean. These people do not have many dead. They have, I think, a great many whom they no longer visit."},
		{"kind": "look", "id": "ferns", "boxes": [[-4.35, 0.4, -15.8, -3.5, 4.0, -15.1], [3.5, 0.4, -15.8, 4.35, 4.0, -15.1]], "name": "The tree ferns", "say": "Look at the ferns", "sub": "They have come a long way", "p": [0.0, 1.3, -15.4], "toward": [-3.4, 3.0, -16.4], "reach": 2.6, "view": true,
			"text": "They came from Sheritu, in the second year after it had become ours, by barge, in their own earth, together with somebody to look after them, who was entered as “plant, accessories”. His granddaughter waters them now. I looked up her entry once. It says the same."},
	],
	"suite_kept": [
		{"kind": "look", "id": "low_pegs", "name": "The low pegs", "say": "Look at the low pegs", "sub": "Two dozen, as high as my hip", "p": [-4.5, 0.93, -5.45], "reach": 2.4, "box": [-5.02, 0.87, -5.66, -4.88, 1.00, -2.24],
			"text": "I know these. I sent the order back because of the height, and it was returned to me with the word “yes”. Twenty-four proxies come in by this door, all of them grown, and hang up their cloaks where a child can reach them. Somebody wished to be able to hand them down."},
		{"kind": "look", "id": "green", "name": "The green window", "say": "Look at the green window", "sub": "It has never been open", "p": [-4.2, 1.7, -10.9], "reach": 2.6, "box": [-5.45, 0.88, -11.62, -4.90, 12.3, -10.18],
			"text": "Across from every window stands the same window again, shut with green stone. Behind it is the servants' passage. So that one shall not ask, it has been given a gilt grille and a sleeping face. I know that composition. It is how we answer letters."},
		{"kind": "look", "id": "covered", "name": "The covered head", "say": "Look at the covered head", "sub": "There is a lamp in front of it", "p": [1.3, 1.5, -34.3], "reach": 2.2, "seek": [2.41, 1.4, -34.57], "only": true, "max": 2.2,
			"text": "Some heads are covered. The Elders know whose they are, and it is one of the questions that one learns not to have. The lamps of the other fifteen see to themselves. The one before this head has to be filled by hand, and has been."},
		{"kind": "look", "id": "gold", "name": "The one at the end", "say": "Look at the gold figure", "sub": "The whole suite ends in her", "p": [0.0, 1.7, -57.3], "reach": 3.0, "seek": [0.0, 2.4, -59.12], "only": true, "max": 5.6,
			"text": "Room lies behind room here, and one door behind the other, and at the end of them all there is somebody in gold with both hands up. It may mean “at last”. It may mean “no farther”. With the eyes shut one cannot tell, and I believe that it was ordered so."},
		{"kind": "read", "id": "page", "name": "What was being read", "say": "Read the open page", "sub": "It lies face up on the cushion", "p": [4.25, 1.25, -52.95], "reach": 2.2, "box": [5.30, 1.10, -53.06, 5.63, 1.146, -52.67],
			"title": "The open page", "hand": true, "page": "OF THE PEOPLE OF THE LAKES\n\nThey write on the leaves of palms, and tie them up like beans.\n\nThey keep a count of days which is so long that nobody lives from one end of it to the other. They call it a Round. Whoever says that they have seen two of them is held to be a wonder, or a liar, and in either case is given a chair.",
			"note": "Under that, in pencil, there is something in the letters that we are not taught. It is quite short, and it ends in a stroke with a dot below it, which I take to mean the same in every language. The pillows have been pushed up against the wall, as one does when one's legs have become longer than the seat."},
		{"kind": "look", "id": "night", "like": "star_g", "seek": [-12.4, 5.0, -20.5], "r": 1.9, "name": "The night over the bed", "say": "Look up at the ceiling", "sub": "Gold on dark lacquer", "p": [-12.6, 1.4, -19.6], "toward": [-12.0, 5.0, -21.0], "reach": 2.8, "view": true,
			"text": "A night, in gold, with the giant at one end of it and the ring going across. Somebody has taken the trouble to have the stars right. I know them from the roof of the Offices, where one goes to sleep in the hot weeks, and where it is forbidden to go."},
		{"kind": "look", "id": "shoes", "name": "The shoes", "say": "Look at the shoes", "sub": "Side by side, with their toes to the door", "p": [-15.2, 0.3, -11.25], "reach": 2.0, "box": [-15.45, -0.01, -10.93, -15.15, 0.09, -10.56],
			"text": "Felt, like all the proxies'. I turned one over. The sole is worn through, and has been mended with a folded sheet of paper. One could still read which form it was. It is the one for a new pair."},
		{"kind": "look", "id": "cradle", "name": "The one in the cradle", "say": "Look at the one in the cradle", "sub": "Three cradles, and one of them is taken", "p": [-7.15, 1.4, -27.95], "reach": 2.2, "seek": [-8.2, 1.1, -27.95], "only": true, "max": 2.6,
			"text": "The Elders say a word to a thing like that, and it gets up. That is what they are, if one leaves out the gold: people to whom such things listen. When I was six I said “get up” to our kettle for a whole winter. My mother let me. She must have thought that one never knows."},
	],
	"suite_held": [
		{"kind": "look", "id": "low_pegs", "name": "The low pegs", "say": "Look at the low pegs", "sub": "Two dozen, as high as my hip", "p": [4.5, 0.93, -5.0], "reach": 2.2, "box": [4.88, 0.87, -5.66, 5.02, 1.00, -2.24],
			"text": "Two dozen, of brass, as high as my hip. I had asked at the time whether the height was not an error. Each of them has a bright spot on its under side, where a cloak was lifted off from below."},
		{"kind": "look", "id": "steward", "name": "The one in the niche", "say": "Look at the steward", "sub": "Its head is down", "p": [4.4, 1.5, -6.7], "reach": 2.2, "seek": [5.55, 1.2, -6.72], "only": true, "max": 2.6, "till": "held_awake",
			"text": "It was told eleven years ago to wait, and is doing that. One would expect dust. I ran a finger along its shoulder, and there is none. Somebody comes and wipes it down."},
		{"kind": "look", "id": "sheets", "name": "The sheets", "say": "Look at the sheet", "sub": "A cord goes up from it into the dark", "p": [-2.5, 0.9, -6.2], "reach": 2.4, "seek": [-3.1, 0.5, -7.08], "only": true, "max": 2.6, "till": "held_awake",
			"text": "Every sheet in here hangs from a cord, and all the cords go up through the ceiling, so that they can be drawn up together. Nobody builds a thing like that for a house that is to stay shut."},
		{"kind": "look", "id": "mattress", "name": "The mattress", "say": "Look at the mattress", "sub": "Rolled round itself, and tied twice", "p": [12.6, 0.9, -14.7], "reach": 2.4, "seek": [12.7, 0.52, -13.55], "max": 2.0, "r": 0.8,
			"text": "That is our knot. The Offices were sent for, to put the room away. I remember the job sheet. It had a line for what was to remain, and on that line stood: one chair, by request."},
		{"kind": "look", "id": "tree", "like": "tree_ltea", "seek": [13.05, 2.1, -25.84], "r": 1.5, "name": "The tree", "say": "Look at the tree", "sub": "It has the court to itself", "p": [12.85, 1.4, -23.2], "toward": [12.9, 2.6, -25.8], "reach": 2.4, "view": true,
			"text": "Nobody has clipped it for eleven years. It has grown as far as the glass, and stands there now like somebody who has knocked, and is not sure whether it was heard."},
	],
	"gallery": [
		{"kind": "look", "id": "first", "name": "The first of them", "say": "Look at the first head", "sub": "The gallery begins with the oldest", "p": [3.1, 1.6, -2.1], "reach": 2.6, "seek": [4.5, 1.9, -1.9], "only": true, "max": 3.0,
			"text": "They stand in the order in which they went, and this one went before there was a State to go from. After it come all those whom I was ever made to learn by heart, with their dates. It took me two winters. I see that it takes eighty metres."},
		{"kind": "look", "id": "covered", "name": "The one under a cloth", "say": "Look at the covered one", "sub": "The cloth goes down to the shelf", "p": [-3.1, 1.6, -7.9], "reach": 2.4, "seek": [-4.5, 1.9, -7.9], "only": true, "max": 3.0,
			"text": "The lamp comes on for this one as it does for the others. Somebody must have been asked about that, and must have said yes."},
		{"kind": "look", "id": "servant", "name": "The one in black glaze", "say": "Look at the tall one", "sub": "It is not one of theirs, nor one of ours", "p": [3.1, 1.6, -10.9], "reach": 2.6, "seek": [4.62, 3.4, -10.9], "only": true, "max": 6.0,
			"text": "A servitor, among the ancestors of the State, twice as high as it ever was. It carried somebody's tea for four hundred years, and one morning it did not. As it had never been born, it could not be entered as having died, and the question was sent up. What came back was a plinth."},
		{"kind": "look", "id": "lamps", "like": "narm_g", "seek": [0.0, 4.3, -22.0], "along": [0.0, 4.3, -44.0], "r": 3.8, "name": "The lamps", "say": "Look along the lamps", "sub": "They come up as one walks", "p": [0.0, 1.5, -16.9], "toward": [0.0, 4.0, -29.0], "reach": 2.8, "view": true,
			"text": "One in ten burns always. The others come up as one walks and go down behind one, so that one has the dead to oneself, four at a time. In the estimate it stood as an economy, and I initialled it as one."},
		{"kind": "look", "id": "outlines", "name": "The outlines", "say": "Look at the outlines", "sub": "Here nobody has begun yet", "p": [-3.2, 1.5, -73.9], "reach": 2.6, "box": [-4.07, 0.95, -75.36, -3.94, 8.2, -72.44],
			"text": "From here on there are only outlines, in brass as fine as a hair. It has been worked out how many will be wanted, and the wall ends there."},
	],
	"lastlight": [
		{"kind": "look", "id": "days", "box": [-1.5, 2.88, -10.66, 1.5, 28.02, -10.55], "name": "The ladder of days", "say": "Look up the gilt bars", "sub": "They go up to an opening in the wall", "p": [0.0, 1.6, -7.6], "toward": [0.0, 9.0, -10.6], "reach": 2.8, "view": true,
			"text": "At noon the light climbs to a bar, and goes down again; a little higher every month; and on one day of the year it goes in. Nobody is sent for. The Offices have a department for dates, and I have never known one arrive so quietly."},
		{"kind": "look", "id": "lines", "name": "The two lines", "say": "Look at the two lines", "sub": "One of brass, one of green", "p": [0.7, 0.1, -2.9], "reach": 2.2, "flat": true, "box": [-0.20, -0.02, -9.0, 3.8, 0.03, -1.30],
			"text": "The brass one is the light's. It goes straight on, and under the wall. The green one is ours, and goes round. They set out from the same spot, and for the first two paces one might think that they were the same line."},
		{"kind": "look", "id": "robe", "name": "What was taken off", "say": "Look at the robe", "sub": "It stands by itself", "p": [4.1, 1.5, -23.8], "reach": 2.4, "box": [4.45, 0.10, -25.85, 6.75, 2.75, -23.45],
			"text": "Somebody has stepped out of it. It has kept its shape, with the sleeves out, as if it were being held up for them to come back into; and the crown hangs where the head was. One walks round it, and makes room."},
		{"kind": "look", "id": "stand", "name": "The bare stand", "say": "Look at the bare stand", "sub": "Under the light's way out", "p": [0.0, 1.5, -26.0], "reach": 2.2, "box": [-1.05, 0.15, -28.02, 1.05, 2.05, -27.15],
			"text": "Nobody's, so far. But it has been set to a height, and the screw is tight."},
		{"kind": "look", "id": "tools", "name": "The tools", "say": "Look at the tools", "sub": "Each has its hook", "p": [4.0, 1.6, -33.2], "reach": 2.0, "box": [3.75, 1.45, -34.45, 6.0, 3.65, -30.95],
			"text": "From a broad one down to one as fine as a hair, for eyelids. One hook is empty. I looked round to see who had it, and it was the thing beside the chair."},
		{"kind": "look", "id": "machine", "name": "The one that carves", "say": "Look at the machine", "sub": "Two arms, and a rod between them", "p": [-1.7, 1.5, -33.5], "reach": 2.0, "like": "Arm", "seek": [0.95, 2.1, -34.6], "r": 2.5,
			"text": "It has a ball of ivory at one end and a blade at the other, and between the two there is nothing but a rod. The ivory goes over the face, and the blade goes over the stone. It has never seen anybody. It only knows where they are."},
		{"kind": "look", "id": "heads", "name": "What has been made here", "say": "Look at the shelf", "sub": "Two heads, and a space", "p": [0.0, 1.5, -40.0], "reach": 2.2, "like": "bust", "seek": [-1.15, 1.3, -40.99], "along": [1.15, 1.3, -40.99], "r": 0.5,
			"text": "The one on the right is still white. The space between them has been dusted."},
		{"kind": "look", "id": "blankets", "name": "What is laid over one", "say": "Look at the blankets", "sub": "Grey felt, at the foot of the slab", "p": [0.0, 0.9, -46.4], "reach": 2.0, "seek": [0.0, 0.6, -46.95], "r": 0.5, "max": 1.0,
			"text": "Folded as the State folds them. Every spring, when the blankets from the forecourt are counted in, a few are missing. I have always put that down to the poor."},
	],
	"quiet": [
		{"kind": "look", "id": "walls", "name": "The walls", "say": "Look at the wall", "sub": "Silk, with something soft behind it", "p": [-2.2, 1.5, 8.7], "reach": 2.2, "seek": [-2.2, 2.0, 9.59], "like": "quilt", "along": [-2.2, 2.1, 9.59], "r": 0.9,
			"text": "Padded, up to the ceiling, so that nothing shall be heard in here. When there is nothing to be heard, what one hears is one's own collar."},
		{"kind": "look", "id": "answers", "name": "The wall of answers", "say": "Look at the pigeonholes", "sub": "A quarter to a hole, each tied in green", "p": [2.9, 1.5, -4.7], "reach": 2.2, "box": [2.60, -0.01, -6.66, 4.66, 3.48, -3.58],
			"text": "Forty years of answers. They were carried up here after the one who gave them. The oldest have gone brown, and are as thick as a loaf: somebody had a great deal to say, and somebody wrote it down. Then they get thinner. The last is one sheet. The other half of this wall is in the cellar of the Offices, tied in white. So at some point the two of us began to write to one another, and each took the other for somebody higher up."},
		{"kind": "look", "id": "bed", "name": "The bed", "say": "Look at the bed", "sub": "It is no wider than whoever sleeps in it", "p": [-2.3, 0.8, -2.0], "reach": 2.0, "seek": [-2.73, 0.5, -1.06], "only": true, "max": 2.6,
			"text": "It is made. The pillow has been turned over, so that the cool side will be uppermost tonight."},
		{"kind": "look", "id": "robe", "name": "The robe of state", "say": "Look at the robe", "sub": "It belongs to the one next door", "p": [0.0, 1.5, -6.4], "reach": 2.2, "box": [-1.1, 0.10, -9.2, 1.1, 2.8, -7.2],
			"text": "It is worn on the four feasts, on the high gallery, by whoever lives in this room, with a board across the shoulders. I have stood in the court below and been moved by it, thirty times four."},
		{"kind": "look", "id": "lamps", "like": "life_", "seek": [-30.3, 3.5, -20.5], "along": [-14.0, 3.5, -11.0], "r": 3.0, "name": "The lamps over the doors", "say": "Look along the lamps", "sub": "One to a door, no larger than a plum", "p": [-14.1, 1.5, -11.5], "toward": [-30.3, 3.2, -20.5], "reach": 2.6, "view": true,
			"text": "While it burns, whoever lives behind the door is alive. It is all that is ever reported from in there, and it is the only return in the State to which nobody has yet had a query. One of them is out."},
		{"kind": "look", "id": "post", "name": "The post", "say": "Look at the heap", "sub": "It lies as it fell", "p": [-17.5, 0.6, -14.7], "reach": 2.0, "seek": [-17.9, 0.2, -15.0], "like": "packet", "along": [-17.9, 0.2, -14.9], "r": 1.2,
			"text": "The lamp over this door is out, and the letters for it go on coming. There are more of them here than at any other. People write more when there is no answer."},
	],
	"roof": [
		{"kind": "look", "id": "choir", "like": "Choir", "seek": [32.59, 5.02, 42.59], "r": 14.0, "name": "The choir", "say": "Look at the mirrors", "sub": "Twenty-four of them, in two rows", "p": [17.6, 1.5, 24.4], "toward": [30.0, 5.0, 40.0], "reach": 3.0, "view": true,
			"text": "They stand like a choir, and what they hold is one note. They are trimmed every morning by hand. In the first estimates I ever drew up there was a line, “mirrors, hand, 24”, and I thought of dressing tables."},
		{"kind": "look", "id": "crown", "like": "crown", "seek": [0.0, 29.6, 0.0], "r": 2.0, "name": "The crown", "say": "Look up at the crown", "sub": "Six ribs, and a cone of mirrors held over the hole", "p": [-17.0, 1.5, -21.0], "toward": [0.0, 12.0, 0.0], "reach": 3.0, "view": true,
			"text": "The light is thrown from the choir into this, and from this into the well, and so it has been through two pairs of hands before it comes to anybody. The same could be said of every order that I ever passed on. This is better polished."},
		{"kind": "look", "id": "giant", "name": "The giant", "say": "Look at the giant", "sub": "And the ring, going across it", "p": [9.6, 1.5, -47.0], "toward": [44.0, 30.0, -96.0], "reach": 3.0, "view": true,
			"text": "By day it is as pale as a thumb's print on a cup, and the ring goes across it like a line through an entry. The Republic's astronomers say that there is one thing more out there, which nobody had entered. I looked for it. I shall say that I did not."},
		{"kind": "look", "id": "fleece", "name": "The steps on wheels", "say": "Look at the steps", "sub": "A pail, two cloths, a fleece on a pole", "p": [13.4, 1.4, 44.0], "reach": 2.8, "seek": [12.45, 1.2, 46.46], "only": true, "max": 6.0,
			"text": "With these the sun's face is washed, twenty-four times each morning. That is the whole of the department. I have to say that it reads otherwise in the estimates."},
	],
}

## for the builders' own uses: [the beginning of the prompt, in small letters, {what it is called, how its outline is found, "near": which of several}]
const HINTS := {
	"gate": [
		["step off", {"name": "The white stone", "plate": [-2.0, -0.484, 54.0, 2.0, 61.0]}],
		["bow", {"name": "The Gatekeeper", "box": [-6.2, 1.85, -4.3, 6.2, 18.8, 4.3]}],
		["give up", {"name": "The cloakroom counter", "box": [-29.45, 1.034, 16.10, -28.0, 1.30, 18.45]}],
		["wash", {"name": "The trough", "seek": [-30.784, 0.5, -18.87], "r": 2.3, "max": 4.2}],
		["take a cup", {"name": "Tea for the line", "like": ["teacup", "et_common_tea_brazier"], "seek": [-15.4, 0.6, 59.0], "r": 1.2}],
		["take a bun", {"name": "Bread for the line"}],
		["look at the stone", {"name": "The porters' stone", "box": [9.15, -0.004, -18.75, 12.05, 0.73, -13.65]}],
	],
	"petitions": [
		["give it up", {"name": "The tray for petitions", "box": [-1.301, 2.599, -54.701, -0.699, 2.631, -54.5]}],
		["lay my own", {"name": "The middle tray", "box": [-0.301, 2.599, -54.701, 0.301, 2.631, -54.5]}],
	],
	"undercroft": [
		["look at the sleeper", {"name": "The Sleeper", "box": [-4.7, -0.9, -48.4, 4.7, 7.6, -36.6]}],
	],
	"throat": [
		["look down", {"name": "Over the rail", "view": true}],
		["lower the eyes", {"name": "The closed eye", "like": "ClosedEye", "r": 3.5}],
		["call the trunk", {"name": "The trunk's car", "like": "Trunk", "r": 3.5}],
	],
	"roll": [
		["call the trunk", {"name": "The trunk's car", "like": "Trunk", "r": 3.5}],
	],
	"well": [
		["look at the masks", {"name": "The mask maker's window", "box": [-10.39, 135.97, 34.9, -8.95, 138.73, 36.04]}],
		["take a bowl", {"name": "Tea", "box": [-1.62, 136.036, -19.6, 1.62, 136.45, -18.9]}],
		["look in the open drawer", {"name": "The drawer with no label", "box": [-26.21, 76.08, 5.62, -25.34, 76.5, 6.59]}],
		["call the lift", {"name": "The lift", "like": "Landing", "r": 2.6}],
		["fold one", {"name": "Petition forms", "round": [0.31, 1.01, 0.06]}],
	],
	"refuge": [
		["look up", {"name": "Behind the glass", "like": "Watcher", "seek": [-4.5, 6.9, -33.4], "along": [4.5, 6.9, -33.4], "r": 1.6}],
	],
	"house": [
		["put a hand", {"name": "The basin", "box": [-2.79, 0.0, -9.6, 2.79, 0.95, -3.2]}],
		["look out", {"name": "The window", "view": true, "mark": [0.0, 3.4, -23.9]}],
	],
	"suite_kept": [
		["push the screen", {"name": "The screen", "like": "Leaf", "seek": [-2.1, 4.4, -16.5], "r": 0.9}],
		["look at the giant", {"name": "What casts the giant"}],
		["look along the stands", {"name": "One for every birthday", "boxes": [[-2.352, -0.004, -39.72, -1.952, 0.82, -39.32], [-3.077, -0.004, -40.976, -2.677, 0.89, -40.576], [-3.077, -0.004, -42.624, -2.677, 0.96, -42.224], [-2.352, -0.004, -43.88, -1.952, 1.04, -43.48], [1.952, -0.004, -43.88, 2.352, 1.11, -43.48], [2.677, -0.004, -42.624, 3.077, 1.19, -42.224], [2.677, -0.004, -40.976, 3.077, 1.26, -40.576], [1.952, -0.004, -39.72, 2.352, 1.34, -39.32]]}],
		["run a hand", {"name": "The books", "boxes": [[-4.92, 0.12, -51.72, -4.585, 1.42, -48.78], [-4.92, 0.12, -54.77, -4.585, 1.42, -51.83]]}],
		["read the letter", {"name": "A letter", "seek": [0.70, 0.796, -51.55], "only": true, "flat": true, "r": 0.3}],
		["lay a hand on it", {"name": "The bed", "boxes": [[-17.0, 0.0, -10.42, -14.74, 1.72, -9.34], [-16.21, 1.6, -9.48, -15.97, 1.85, -9.29]]}],
	],
	"suite_held": [
		["push the screen", {"name": "The screen", "like": "Leaf", "seek": [2.1, 4.4, -16.5], "r": 0.9}],
	],
	"gallery": [
		["bow", {"name": "The next Elder", "like": "statue_", "seek": [-4.62, 3.6, -28.9], "r": 1.6}],
	],
	"lastlight": [
		["look out", {"name": "The last window", "view": true, "mark": [0.0, 3.6, 10.6]}],
		["look behind", {"name": "The hanging", "box": [-5.87, 0.16, -20.02, -3.97, 5.53, -17.08]}],
		["lie down", {"name": "The slab", "box": [-0.46, 0.30, -48.96, 0.46, 0.77, -46.64]}],
		["look into the slot", {"name": "The slot", "box": [-5.0, 1.40, -28.82, -4.90, 1.70, -28.38]}],
		["sit in", {"name": "The carver's chair", "box": [-0.82, -0.002, -35.45, 0.82, 1.44, -33.60]}],
		["look at the stone", {"name": "The stone", "box": [1.32, -0.002, -34.94, 2.60, 2.0, -33.66]}],
	],
	"quiet": [
		["lay my own", {"name": "The heap", "seek": [4.2, 0.7, 5.9]}],
		["listen at the door", {"name": "A door", "box": [-19.53, -0.02, -17.42, -17.70, 3.13, -16.17], "near": [-19.07, 1.3, -16.01]}],
		["listen at the door", {"name": "A door", "box": [-13.46, -0.02, -7.94, -11.62, 3.13, -6.69], "near": [-12.11, 1.3, -8.06]}],
		["listen", {"name": "The Sleeper of the Quiet", "box": [-3.76, 0.44, 4.55, -2.92, 0.78, 6.80], "near": [-2.6, 0.9, 5.8]}],
		["push", {"name": "The last door", "like": "Inward", "r": 3.0}],
	],
	"roof": [
		["leave mine", {"name": "Beside the bird", "seek": [-31.84, 0.45, 11.45]}],
		["look into the mirrors", {"name": "One of the choir", "like": "Choir", "seek": [31.96, 5.5, 41.61], "r": 2.6}],
		["look into the mirror", {"name": "A mirror, taken down", "box": [-1.47, -0.01, 32.15, 1.47, 1.03, 35.05]}],
		["stand where", {"name": "The end of the way", "box": [-0.28, 0.0145, -66.2, 0.28, 0.024, -65.56]}],
		["lay a hand", {"name": "One of the choir", "like": "Choir", "seek": [31.01, 6.9, 53.69], "r": 2.6}],
	],
}


static func of(zone: String) -> Array:
	var out: Array = []
	for q: Dictionary in NOTES.get(zone, []):
		var ps: Array = q["at"] if q.has("at") else [q["p"]]
		for i in ps.size():
			var o := q.duplicate()
			var p := v3(ps[i])
			o["p"] = p
			o["id"] = str(q["id"]) if ps.size() == 1 else "%s#%d" % [q["id"], i]
			if q.has("seek"):
				var s := v3(q["seek"])
				# (of several places: the place itself, or as far to its side of the axis and as high as this says, or for all of them the "one")
				o["seek"] = s if ps.size() == 1 or q.has("one") else (p if s == Vector3.ZERO else Vector3(absf(s.x) * signf(p.x), s.y, p.z))
			if q.has("along"):
				o["along"] = v3(q["along"])
			if q.has("toward"):      # (given for the first of its places: from the others it lies as far off, to their own side)
				var to := v3(q["toward"])
				var p0 := v3(ps[0])
				o["toward"] = to if ps.size() == 1 or q.has("one") else Vector3(p.x + (to.x - p0.x) * (signf(p.x * p0.x) if p.x * p0.x != 0.0 else 1.0), to.y, p.z + to.z - p0.z)
			if q.has("each"):        # (a box, or several, for each of its places)
				var e: Array = (q["each"] as Array)[i]
				o["boxes"] = e if e[0] is Array else [e]
			if q.has("wide_box"):
				var b: Array = (q["box"] as Array).duplicate()
				b[0] = p.x - float(q["wide_box"])
				b[3] = p.x + float(q["wide_box"])
				o["box"] = b
			out.append(o)
	return out


static func v3(q: Array) -> Vector3:
	return Vector3(q[0], q[1], q[2])


## what HINTS has for a use of a zone, by its prompt (and of several alike, by the one it stands "near")
static func hint(zone: String, prompt: String, at := Vector3.INF) -> Dictionary:
	var p := prompt.to_lower()
	for q: Array in HINTS.get(zone, []):
		if p.begins_with(str(q[0])) and (not (q[1] as Dictionary).has("near") or at.distance_to(v3(q[1]["near"])) < 1.5):
			return q[1]
	return {}
