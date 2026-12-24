extends RefCounted
## WHAT IS LOOKED AT AND READ IN THE SANCTUM, and what the visitor makes of it (2026-12-24, the owner's note on the interface). All of it is one
## voice, and not the building's: the Second Secretary of the Ministry of Offices (*proposed*), thirty-one years in the service, of the favoured
## caste, who has signed for the paper, the tea, the bread, the lamp oil and the masks of this house, knows every number in it and has never been
## inside. A remark in the Elders' own letters on a requisition ("Let the one who signs for this see where it goes") has been held to be an
## instruction. So: first person, exact, dry, loyal, and by and by not only that. Rules for whoever adds to it:
##   what is described is there to be seen; what is told may be hearsay, and then the voice says whose;
##   no "you", nothing about keys or games, no word of our own world; numbers agree with sn_plan.gd and the builders;
##   what is new to the canon is *proposed* and stays here (PLAN.md 6). What LORE.md keeps as the State's secret is only ever brushed against.
## A note: kind look | read; id; say (the prompt); p, or at: several places; reach; sub; and `text`, or `page`/`pages` with `note` (what is thought of
## it) and `hand` (written, not printed). For its outline (tools/outline_boxes.gd): r, max, only, seek, box, flat; view: true has none.
## HINTS says the same of the builders' own uses, by their prompt. sn_touch.gd makes uses of the notes; the builders' uses speak in this voice too.
const WHO := "The Second Secretary"

const NOTES := {
	"gate": [
		{"kind": "look", "id": "wardens", "name": "The Wardens of the gate", "say": "Look at the Wardens", "sub": "The heads turn as one goes by", "at": [[-7.4, 1.6, 48.31], [7.4, 1.6, 48.31]], "reach": 3.4,
			"text": "Nobody made them for this. They were found upright in the silt the year the State was founded, and when an Elder spoke to them they woke, stepped to either side, and have kept the door since. The coats are ours, and the oil. No pay is entered for them, and no leave. The two heads turn after one at the same speed. I found that I had my papers out."},
		{"kind": "look", "id": "heads", "name": "The heads along the front", "say": "Look up at the heads", "sub": "One to a buttress, all the way down the street", "p": [-28.5, 1.8, 47.4], "reach": 4.0, "view": true,
			"text": "Metal is an Elder, and the metal says how high. Stone is one of ours. The eyes are shut, so they are all dead: a child of six can read this wall. The white one governed the lower river, and did it so well that he was put where he can see it. No account was ever asked of that district again, out of respect. I have had to go through the respect since, sheet by sheet."},
		{"kind": "look", "id": "windows", "name": "The lit windows", "say": "Look up at the windows", "sub": "They have been at work since six", "p": [28.5, 1.8, 47.4], "reach": 4.0, "view": true,
			"text": "That is Revenue. Nobody else lights so many lamps. The desks stand with their backs to the glass: it was found, before my time, that a clerk who can see the line begins to count it, and that a clerk who counts it writes faster, and makes mistakes in people's favour."},
		{"kind": "look", "id": "cloth", "name": "The State's cloth", "say": "Look at the cloth", "sub": "Seventeen metres, on either side of the gate", "at": [[-21.0, 1.8, 49.9], [21.0, 1.8, 49.9]], "reach": 3.6, "view": true,
			"text": "A crowned face with its eyes shut, in gold thread on black. The traders in Farport take it for sleep, and the Iron Republic for arrogance. The first lesson at school is that the dead close their eyes because they have seen enough. What it means when a State closes them was put off to the second lesson, and the second lesson was arithmetic."},
		{"kind": "look", "id": "onyx", "name": "The stone of the gate", "say": "Look at the stone", "sub": "It is lit from inside", "at": [[-6.6, 1.5, 37.9], [6.6, 1.5, 37.9]], "reach": 2.6, "view": true,
			"text": "Onyx, sawn so thin that a lamp comes through it. Behind it runs a passage one shoulder wide, and at four every afternoon somebody goes up there with a can and a ladder. In a winter this arch burns as much oil as a town of two thousand. I have written “excessive?” beside that figure nine times. Coming home by barge, in fog, it is the first thing one sees, and for an hour the only one. I withdraw the question mark."},
		{"kind": "look", "id": "tablets", "name": "The two with the tablets", "say": "Look at the statue", "sub": "One on either side of the door", "at": [[-4.4, 1.7, -25.3], [4.4, 1.7, -25.3]], "reach": 3.2, "seek": [0, 0, 0],
			"text": "Bronze, so Elders of the third rank. A tablet is held up before one's eyes in front of somebody who may not be looked at. I have the same in my sleeve. I was always told that these two stand before the ancestors. I have now stood where they stand, and turned round, and what is in front of them is the queue."},
		{"kind": "look", "id": "studs", "name": "The brass in the pavement", "say": "Look at the studs", "sub": "Eleven of them, up to the sill of the door", "p": [-3.35, 0.1, -12.0], "reach": 2.8, "flat": true, "box": [-3.62, -0.02, -24.5, -3.08, 0.03, -12.3],
			"text": "Whoever stands on brass is no longer waiting but “in attendance”, and that is a different form. The seventy behind them stand on stone, and shuffle. These do not. It was the idea of a colleague of mine. It cost eleven studs, and it has halved the noise."},
		{"kind": "read", "id": "over_the_door", "name": "Over the door", "say": "Read what is over the door", "sub": "Three signs, cut and gilt", "p": [0.0, 2.6, -26.6], "reach": 3.0, "box": [-1.76, 12.08, -26.42, 1.76, 13.22, -26.25],
			"title": "Over the door of the hall", "page": "WORD  ·  GATE  ·  OPEN",
			"note": "Every sign of ours is read twice: once for what it shows, and once for what it is for. A stranger therefore reads: speak, and the gate will open. A clerk reads: the gate is open to what is written. Both are good grammar. In my grandfather's day the Rites was asked which is meant. It has the matter under consideration."},
		{"kind": "read", "id": "wash_sign", "name": "Over the wash room", "say": "Read the sign", "sub": "On the lintel", "p": [-25.2, 2.3, -14.55], "reach": 2.8, "box": [-25.80, 3.90, -15.26, -25.12, 4.30, -14.14],
			"title": "Over the wash room", "page": "WATER  ·  PRIVY",
			"note": "The second sign is the oldest we have: a small figure with its arms held a little away from its sides. The Ancients put it on doors all over the world. For some centuries it was held to mark a shrine. We know better now, and have kept it. It is the one sign that every subject can read, examined or not."},
		{"kind": "read", "id": "letters_sign", "name": "Over the letter-writer", "say": "Read the board", "sub": "It hangs from the roof's beam", "p": [14.42, 1.95, 58.6], "reach": 2.4,
			"title": "Over the letter-writer", "page": "LETTER  ·  BRUSH",
			"note": "The brush is ours. The other sign shows a thing I have never held: a flat white packet, shut with a flap like a tent. The Ancients, it seems, put their letters into little sacks. The sign has outlived the sack by forty generations. We draw it a hundred times a day, and fold ours in three."},
		{"kind": "read", "id": "card", "name": "The card over the trough", "say": "Read the card", "sub": "It hangs where a glass would hang", "p": [-31.26, 1.44, -19.10], "reach": 2.4, "only": true,
			"title": "The card over the trough", "page": "YOU LOOK WELL.",
			"note": "There was to be a looking-glass. It was struck out of the estimate, and somebody asked what should go on the two screws. I had until noon. I remember that I was pleased with it."},
		{"kind": "look", "id": "rails", "name": "The farther rail", "say": "Look at the farther rail", "sub": "The cloaks on it hang very straight", "p": [-30.6, 1.5, 19.9], "reach": 3.6, "max": 1.4, "r": 1.4,
			"text": "On the nearer rail hang this morning's, wet. On the farther one hang the cloaks that nobody has come back for. They have been brushed. I passed the line for that every spring, as “sundry, textile”, and supposed it was curtains."},
		{"kind": "look", "id": "blankets", "name": "The State's blankets", "say": "Look at the blankets", "sub": "Folded as the State folds them", "at": [[16.5, 0.15, 81.4], [-16.5, 0.15, 68.6], [-16.5, 0.15, 96.3]], "reach": 2.4, "max": 0.9,
			"text": "Four hundred, grey felt, given out at the first frost and counted in at the thaw. They come back folded. Here and there lies one of figured silk. A bolt was misdelivered in my fourth year and entered under blankets, and an entry once made is renewed. I could have corrected it. I have corrected a good many things."},
		{"kind": "look", "id": "grille", "name": "The grille", "say": "Look at the grille", "sub": "It stands across the white way", "p": [0.0, 1.1, 120.9], "reach": 3.4, "max": 6.0,
			"text": "When an Elder comes in by this way the whole forecourt turns round and looks at the trees. I have seen it from my window: eight hundred backs, and something bright going by behind them. Then this is let down, so that nobody should follow without having noticed it. In thirty-one years it has come down five times. I order the grease."},
		{"kind": "look", "id": "city", "name": "The city", "say": "Look back at the city", "sub": "What there is of it, in this", "at": [[13.1, 1.1, 120.7], [-13.1, 1.1, 120.7]], "reach": 3.0, "view": true,
			"text": "Fulcrum: seventy-five thousand people on six-sided islands, so that nobody has fewer than three neighbours to complain of. Behind the court gate lies the first of the Waters, and then the Offices Close, and in it on the third floor a window with a lamp, which is mine. I left it burning, so that they should think me late and not gone. Three ring canals were decreed. Two are dug. The third has had its own clerks since before I was born, and the ducks on it do very well."},
	],
	"petitions": [
		{"kind": "look", "id": "elder", "name": "The Elder on the stone", "say": "Look at the one who hears", "sub": "Nobody looks for long", "p": [0.0, 1.5, -30.0], "reach": 5.0, "view": true,
			"text": "Eighteen metres of lit stone, and on it the shadow of somebody who does not move. The shoulders are nine metres across. When I was small we were told that the Elders never stop growing, because they never stop living. No schoolbook says so. No schoolbook has ever been asked to say that it is not the case."},
		{"kind": "look", "id": "lines", "name": "The two white lines", "say": "Look at the two lines", "sub": "The Heirs' way, or its edges", "p": [0.0, 0.2, -4.6], "reach": 2.8, "view": true,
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
		{"kind": "look", "id": "tube", "name": "The tube", "say": "Look at the tube", "sub": "One goes up from every desk", "p": [-11.55, 1.9, -7.4], "reach": 2.4, "max": 4.0,
			"text": "It takes the capsule out of one's fingers a moment before one has decided to let go. Everything that is written in the State goes by these: forty thousand capsules a day in this city, with a felt ring at either end of each, and I order the felt. When the shifts change and everybody sends at once, the pipes beside the screen sound a chord. The musicians of the Rites have been forbidden to use it."},
		{"kind": "read", "id": "no_man", "name": "On the small door", "say": "Read the sign", "sub": "A beam across the lintel", "at": [[-18.7, 2.5, -58.9], [18.7, 2.5, -58.9]], "reach": 2.8, "box": [0, 2.96, -59.10, 0, 3.54, -58.98], "wide_box": 1.24,
			"title": "On the small door", "page": "NO  ·  PERSON",
			"note": "The Ancients' small figure again, with a stroke through it. It can be read: nobody may go in. It can also be read: there is nobody in there. Petitioners are told that it is the first."},
		{"kind": "look", "id": "arc", "name": "The lamp", "say": "Look at the lamp", "sub": "It is as large as a pea", "p": [0.0, 2.55, -64.95], "reach": 2.2, "max": 1.2,
			"text": "All the light in that hall, and it is as large as a pea. Two people keep it, an hour each, and they are taught to breathe to the side. It is the only flame in the building whose going out would have to be explained."},
		{"kind": "read", "id": "answers", "name": "The answers", "say": "Read the answers", "sub": "A reading stand, by the wall", "p": [3.3, 2.8, -65.62], "reach": 2.2, "r": 0.5, "max": 1.4,
			"title": "To be spoken", "page": "WHEN THE BELL HAS GONE, AND NOT BEFORE:\n\nHEARD.\n\nWHERE THE PETITIONER DOES NOT RISE,\nTHE SAME AGAIN, LOWER.",
			"note": "I turned the leaf, and there is nothing on the back. As a young clerk one is told that the answers are few. One takes it for a remark about their quality."},
		{"kind": "look", "id": "horn", "name": "The voice", "say": "Look at the horn", "sub": "Brass, and turned to the wainscot", "p": [-3.4, 3.0, -65.4], "reach": 2.3, "r": 0.6, "max": 1.6,
			"text": "On the other side it is said to come from everywhere. It comes down that pipe, from a room on the third floor. Twelve jars of honey a year are entered “for the voice”. I took it to be the choir."},
		{"kind": "look", "id": "overshoes", "name": "The ushers' overshoes", "say": "Look at the overshoes", "sub": "Under the capes, a pair to a peg", "p": [22.55, 0.4, -62.0], "reach": 2.3, "r": 1.6, "max": 0.6,
			"text": "Felt, worn over the shoe, so that nobody hears an usher come. I had supposed that it was a matter of dignity. It was the ushers who asked for them. They had noticed that people stop crying when they hear steps, and did not want to be the reason."},
		{"kind": "look", "id": "visors", "name": "The visor cases", "say": "Look at the visors", "sub": "Smoked glass, on velvet", "at": [[20.25, 1.0, -65.5], [21.85, 1.0, -65.5]], "reach": 2.3, "max": 2.0,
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
		{"kind": "look", "id": "piers", "name": "The piers", "say": "Look at the piers", "sub": "Five metres through, and they go on into the dark", "p": [4.2, 1.1, -14.0], "reach": 3.0, "view": true,
			"text": "Thirty-six of them, and everything I have seen today and everything I have yet to see stands on these. The Ancients set them. We have no drawing. Each spring somebody from the Works is rowed round with a mallet, strikes every pier once, and listens. The report comes to my office on a sheet by itself. It is one word long, and has been the same word for two hundred years: “Still.”"},
		{"kind": "look", "id": "marks", "name": "How deep it is", "say": "Look at the marks", "sub": "Cut in the causeway's side", "p": [4.7, -0.45, -25.4], "reach": 2.4, "box": [4.49, -1.02, -25.42, 4.52, -0.06, -25.02],
			"text": "A mark for every hand of water, and a gilt one at five and at ten. A warden reads it at dusk and at dawn, goes up, and writes it down, and by noon I have the fair copy. In thirty-one years it has moved twice. Both times it was the handwriting."},
		{"kind": "look", "id": "punt", "name": "The wardens' punt", "say": "Look at the punt", "sub": "A pole, a lamp, and a pail for the measure", "p": [5.0, -0.1, -21.3], "reach": 2.8, "seek": [5.84, -0.8, -21.3], "only": true, "max": 5.2,
			"text": "Every evening the pail is dipped beside the Sleeper's crown and carried up to a carp. If the carp goes on eating, the city may drink. It is the nineteenth carp. It holds the lowest rank there is, so that it may be paid."},
		{"kind": "look", "id": "wheel", "name": "The wheel", "say": "Look at the wheel", "sub": "It turns, out there, by itself", "p": [8.3, 1.2, -42.0], "reach": 2.8, "view": true,
			"text": "What it turns has never been agreed on. The Works oils it. An Elder was asked, in my grandfather's time, and answered that it was not ours, and would stop when it had finished. That was taken down word for word, and is read out to every new engineer on the day of the appointment."},
		{"kind": "look", "id": "mains", "name": "The mains", "say": "Look up at the mains", "sub": "A spark goes by in them, and another", "p": [-3.9, 1.4, -56.0], "reach": 3.0, "view": true,
			"text": "Each spark is a sheet of paper on its way up. In my first year I sent off a private question by mistake, folded in with the quarter's return. It was not even a good question. I have watched for the answer ever since, as one watches for a guest one no longer expects: without hope, but with the good cups out."},
		{"kind": "read", "id": "letter_up", "name": "Over the rack", "say": "Read the sign", "sub": "It says what will happen", "p": [-3.75, 1.9, -85.1], "reach": 2.4, "box": [-3.95, 1.75, -85.50, -3.80, 2.16, -84.70],
			"title": "Over the rack", "page": "LETTER  ·  UP",
			"note": "Two signs, and nobody is told to do anything. The first lies in the rack, and the second is what becomes of it. In the Offices we work for years to write an order as short as that, and then somebody adds “where applicable”."},
		{"kind": "look", "id": "breech", "name": "The breech", "say": "Look at the breech", "sub": "Three throats, with a door of glass to each", "p": [-3.1, 1.1, -88.4], "reach": 2.2, "max": 4.4, "r": 2.2,
			"text": "Here writing leaves the ground. The glass is opened, the capsule laid in, the lever leaned on, and there is a sound like somebody drawing breath before a speech. Then there is no speech. Everything that led up to this moment I could recite. For what comes after it I have never had so much as a form."},
		{"kind": "look", "id": "cut", "name": "The way up", "say": "Look at the way ahead", "sub": "It climbs, and there is not a step in it", "p": [0.0, 1.9, -98.5], "reach": 3.2, "view": true,
			"text": "The Ancients moved something through here that was heavy, or had wheels, or did not care to be jolted. The Works has a school of thought for each. It grows narrow three times. Past the last frame I found that I was walking slower, and holding my sleeves in. The warden saw me see it, and nodded, as one does when a new machine runs."},
	],
	"throat": [
		{"kind": "look", "id": "mains", "name": "The mains, going up", "say": "Look up the mains", "sub": "Ninety metres of brass", "p": [0.0, 1.5, 3.7], "reach": 3.4, "view": true,
			"text": "Everything that was written in the State today goes up through here. I laid a hand on it. It is quite cold, and it trembles a little, all the time. At a desk one sees the sheets go by one at a time. I had not known that all of them together could be felt."},
		{"kind": "read", "id": "rest", "name": "On the fourth landing", "say": "Read the plate", "sub": "Cut in bronze, over the slab", "p": [1.16, 21.55, -18.01], "r": 0.6, "max": 1.1, "reach": 2.6,
			"title": "On the fourth landing", "page": "UP  ·  STOP  ·  UP",
			"note": "There is a landing every thirty treads, because that is as far as an Elder goes on one breath. The plate was put up after several people had tried it. The sign in the middle is a raised hand. I have seen it once already today, eighteen metres high, over the queue, and the handbook had it as “welcome”."},
		{"kind": "look", "id": "linen", "name": "Linen for the eyes", "say": "Look at the linen", "sub": "Three rows of pegs", "p": [-10.75, 26.50, -14.50], "r": 1.0, "max": 1.6, "reach": 2.6,
			"text": "The next door does not open to a face that looks at it, and there are people who do not trust themselves. Nobody is made to take one. I have signed for these as “bandage, narrow”. One hard winter I had the number halved, on the ground that nobody on this stair had reported an injury."},
		{"kind": "look", "id": "face", "name": "The face on the door", "say": "Look at the face", "sub": "One is not supposed to", "p": [-16.6, 32.6, -0.9], "reach": 4.6, "seek": [-17.5, 33.0, -0.9], "box": [-18.4, 31.2, -2.7, -16.9, 34.4, 1.3],
			"text": "A face as wide as the door, in two halves, with its eyes shut. It does not open to anybody who looks at it. I looked at it. It is very fine work."},
		{"kind": "look", "id": "saucers", "name": "Seven saucers of oil", "say": "Look at the little lamps", "sub": "One of them is not lit", "p": [-13.52, 35.62, 12.04], "r": 0.9, "reach": 2.6, "max": 0.3,
			"text": "The strip in the wall has gone out, and somebody has set seven saucers of oil under it. They stand in no return. Every quarter the oil for this stair has come out short by about a cupful, and every quarter I have written “evaporation”. I shall go on writing it."},
		{"kind": "look", "id": "masks", "name": "The wall of masks", "say": "Look at the masks", "sub": "Fifty and some, and it is one face", "p": [12.9, 47.2, 12.9], "reach": 3.4, "seek": [13.2, 47.0, 13.2], "like": "mask_mask", "r": 3.0,
			"text": "I order these by the gross: “face, white, one size”. The kiln has asked twice whether there might not be a second kind, since the people who make them have begun to meet it in their sleep. The question was sent up. What came back down the tube was a mask."},
		{"kind": "look", "id": "robes", "name": "The robes on the rail", "say": "Look at the robes", "sub": "Grey, and there is a number in each collar", "p": [15.2, 46.4, 8.75], "reach": 2.8, "seek": [15.85, 46.2, 9.14], "like": "cape_felt", "r": 2.2,
			"text": "A hundred and twenty of them serve above, and no robe is anybody's: one takes the next. My sister walks on the outside of her feet. As a child she wore every hem through on the left side, and was scolded for it. I went along the rail and looked at the hems. They have all been mended."},
		{"kind": "look", "id": "visor", "name": "The light that reads", "say": "Look at the light", "sub": "It stands across the way like a sheet of water", "p": [-4.74, 61.2, -16.14], "reach": 3.4, "view": true,
			"text": "It reads what is behind the mask. What it looks for we have not been told. The Censorate keeps a list of the people it has turned back, and I am one of the four who have seen it. It is short, and it is not the list one would have written oneself."},
		{"kind": "look", "id": "wakes", "name": "The wall that wakes", "say": "Look at the lines", "sub": "They were dark a moment ago", "p": [8.67, 56.60, -15.83], "r": 1.2, "max": 2.2, "reach": 2.4,
			"text": "They come up when somebody is near, and go down again when nobody is. I took three steps back, and they went out. I came forward, and there they were. For the sake of completeness I must state that I did this five times."},
		{"kind": "look", "id": "seat", "name": "The seat over the drop", "say": "Look at the seat", "sub": "The last but one before the top", "p": [-16.54, 65.62, -7.22], "r": 0.7, "reach": 2.4, "max": 2.2,
			"text": "Somebody has laid a felt pad on the slab, and it is worn at one end only. Whoever comes to sit here sits right at the edge, as one does when one is keeping a place for somebody."},
	],
	"roll": [
		{"kind": "look", "id": "names", "name": "The names", "say": "Look at the names", "sub": "A plate to each of them, by houses", "at": [[-5.3, 1.7, -13.2], [5.3, 1.7, -13.2], [-5.3, 1.7, -36.4], [5.3, 1.7, -36.4]], "reach": 3.0, "view": true,
			"text": "This is the one list in the State that has never crossed my desk. We do not know how many of them there are, and one does not ask. A plate is lit while its owner is at home. I have worked it out three times, from the tea, and made it thirteen hundred, and thirteen hundred is about what is lit. It had never come to me that there might also be those who are not."},
		{"kind": "look", "id": "barred", "name": "The plates with a bar", "say": "Look at the bars", "sub": "Here and there, one across a name", "at": [[-5.3, 1.7, -24.8], [5.3, 1.7, -24.8]], "reach": 3.0, "view": true,
			"text": "One does not say that they are dead, because they are not. They have withdrawn. They are carved, and mourned, and taken off the tea, and they live upstairs. When a subject dies, my office sends the family a sheet with a black edge. For these there is a sheet with a white one. It is a good stock, with no wording on it at all. I have sent eleven this winter."},
		{"kind": "look", "id": "blank", "name": "The blank plates", "say": "Look at the blank plates", "sub": "Cut, polished, screwed on, and empty", "at": [[-5.4, 1.7, -56.8], [5.4, 1.7, -56.8]], "reach": 3.0, "seek": [5.98, 2.4, 0], "like": "blank", "r": 1.6,
			"text": "There is room for some three hundred more. The Works dusts them. The youngest name on this wall was put up twenty years ago. I remember the quarter, because an order came down with it for two dozen coat pegs, to be fixed at the height of my hip, and I sent it back with a query. It was returned to me with the word “yes”."},
		{"kind": "look", "id": "between", "name": "Between the names", "say": "Look for a name", "sub": "Not one of theirs", "p": [-5.3, 1.7, -47.6], "reach": 3.0, "view": true,
			"text": "Between one plate and the next is a finger's breadth of black stone, and nothing is written on it. Those who serve here give up their names downstairs, with their shoes, and are given a receipt. I drafted the receipt. I looked all the same, from the rail up to as high as one can read."},
	],
}

## for the builders' own uses: [the beginning of the prompt, in small letters, {what it is called, how its outline is found, "near": which of several}]
const HINTS := {
	"gate": [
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
