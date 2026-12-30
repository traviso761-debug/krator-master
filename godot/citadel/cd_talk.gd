extends RefCounted
## WHAT PEOPLE SAY when they are spoken to (*proposed*, all of it). By office, not by person: seven clerks asked one after the other say seven things.
##
## SAY: the line of cd_sim_plan.gd (or "line:n" for one of them, or several lines with a space between) -> [[when, words], …]
##   when: words that must all hold, "" = always.   a leading - turns one round
##     !Feast        an affair with this word in its name is going on, and they belong to it
##     @bath         they are at a place whose name begins so (@bed = in bed or beside it)
##     +WORK +REST +EAT +CARRY +WAY   at work · at leisure · at table · carrying something · on their way
##     d5            the day (0 Manḍē … 6 Sanḍē)          h21-5  the hours from … to
##     f:lamp:home   a flag of the visitor's is set
##   words: what stands in “ ” is said; the rest is the Valuer's.   {he} {him} {his} {He} {His} by sex · {to} where they are going · {what} what they carry
## Among those that hold now the first that has not been said yet is said; then what all people may say (ALL); then whatever was said longest ago.
##
## HOW THEY TALK: plainly, of their work, their knees, their sister and what there is for dinner. The wit is not theirs: they know one thing that a visitor does
## not. No fourth wall, nothing explained. The Valuer says little. Two or three may break off in the middle.

const SAY := {
	# ------------------------------------------------------------------------------------------------- the Sultan and those about him
	"sultan": [
		["@chair", "“They always stand still when I come by,” he says from up there. “I should like to see them walk about. I am told that it is very lively.”"],
		["@chair", "“Is it far?” he asks the four of them. They say that it is not. “It never is,” he says to me."],
		["!Petitions", "“Granted,” he says, before I have got as far as my name."],
		["!Divan", "“I am not here,” he says through the lattice, quietly, so as not to put the others out."],
		["!Envoys", "“Thank them for me,” he says out of the side of his mouth. “I have forgotten the word.”"],
		["!Feast", "“Have you eaten?” he asks. He means it as a question. He waits for the answer, and so do forty other people."],
		["!Song", "He has his eyes shut, and is half a line ahead of the rest."],
		["@sultan.levee h5-10", "“Did I sleep?” he asks the room, and the room tells him that he did."],
		["@sultan.levee", "“Did I dine?” he asks. He is told that he did, and what it was. “That was good,” he says."],
		["@harem.night", "“These are from the south wall,” he says, and makes room on the bench, and gives me a handful to do."],
		["@upper", "“They are tired,” he says of the four men with him. “I tell them that I want to look at the pond.”"],
		["@sultan.bay", "“Seventy-eight,” he says, and points down there with his chin. “I was going to do eighty.”"],
		["@sultan.dice", "“Sit down at the small end,” he says. “One throws much better from there. I have had it tried.”"],
		["@sultan.ring", "“When I was a boy I thought that it was the sky, and that the other one had been painted afterwards.”"],
		["@night.kiosk", "“Listen,” he says. Water, and behind it more water. “That one is out by a little. I have never told them.”"],
		["@bath", "“In here I weigh no more than anybody,” he says, and lets go of the edge to show me."],
		["f:form:desk", "“He has had your paper since yesterday,” he says. “He looked like that when his daughter was married.”"],
		["", "“You are the one who is counting,” he says. “Good. Somebody ought to know.”"],
		["", "“It takes four to carry me. My father walked. He did not get any further.”"],
		["", "“Is it true that one is given a ticket?” he asks. I say that it is. “And then one comes back for it.” I say that some do."],
		["", "“Ask for something,” he says. “People feel better.”"],
	],
	"litterman": [
		["@chair", "“When they bow they look at our feet,” he says out of the corner of his mouth. “So we have had the boots done.”"],
		["@chair", "“{To},” he says from under the pole. “He thinks that we do not know yet.”"],
		["@chair", "“Not now,” he says, without moving his lips."],
		["!Feast", "“Midnight, downhill, in the wet, after nine dishes,” he says. “Put that on your paper.”"],
		["@temple", "“He goes in on his own feet,” he says. “We counted the steps, and we were told not to.”"],
		["+EAT", "“Eat with the left, carry with the right, and change over at the new year,” he says. “Or you end up like my uncle.” He shows me how his uncle goes."],
		["", "“Two hundred and eighty, with the chair. We are not supposed to know it, and we are the only ones who do.”"],
		["", "“Stairs are all right,” he says. “It is the standing still.”"],
		["", "“He says good morning to us by name, and gets the two at the back the wrong way round. We have changed places, to be polite.”"],
		["", "“My girl asks me what he talks about up there. He hums.”"],
	],
	"valet": [
		["@sultan.robes", "“This one was for the opening of the weir,” he says. “It has been let out since. There has not been a second weir.”"],
		["@sultan.bath", "“He gets in by himself,” he says. “We are here for the getting out.”"],
		["@sultan.levee", "“When he asks whether he has slept we all say yes together. On Ṭyūsḍē there was one voice too few, and he noticed.”"],
		["@cups", "“There are fourteen pairs of boots,” he says, “and he wears the slippers.”"],
		["!Feast", "“I have two clean napkins in this sleeve and one in that,” he says. “If you see me use the third, go home.”"],
		["h21-24", "“The ninth bell will ring twice, softly. It is not for us. We have agreed not to ask.”"],
		["", "“We lay the great bed every evening and air it every morning. It is the best kept bed in the valley.”"],
	],
	"guard.day guard.eve guard.night": [
		["@sultan.guards h21-5", "“At night the house talks,” {he} says. “It is mostly wood.”"],
		["@sultan.guards", "“In nineteen years there has not been anybody at this door,” {he} says. “I still try the handle every hour.”"],
		["@sultan.guards", "“Who goes there?” {he} says, and then, “I have to ask.” I give my name and my street. {He} knows the street."],
		["+EAT", "“Standing is the trade,” {he} says. “The spear is so that people can see that it is being done.”"],
		["", "“They weigh him, and they weigh the spears. I have put on four kilos in the service, and I had to find it out for myself.”"],
		["", "“My sister is with the morning watch, out in all weathers. She says that we up here are furniture. We are. We are dry.”"],
	],

	# ------------------------------------------------------------------------------------------------- the Grand Vizier's house
	"vizier": [
		["!Petitions", "“One moment,” he says, without moving his lips. “He is about to grant it.”"],
		["!Divan", "“We are at the second item,” he says. “We have been at the second item since the spring.”"],
		["!Envoys", "“Smile,” he says. “It is nine metres of the wrong silk, and they have been two months on the road with it.”"],
		["!ledger", "He does not look up from the page. With the hand that is free he shows me where to stand, and goes on: “Candles, forty-one. Candles, forty-one. Candles, forty.”"],
		["!Feast", "“What did the fruit cost?” he asks me. I tell him what I think: ninety quds. “I was afraid of that,” he says, and takes a plum."],
		["!Song", "He knows all forty lines. At the end of each he looks as if a sum had come out."],
		["@bath", "“I come here for two hours a week,” he says, “because people cannot hand me anything.”"],
		["f:lamp:home f:form:desk", "“There is a line here with nothing in it,” he says. “Four hundred and seventeen.” I say that it is correct. He looks at it a moment longer, and signs."],
		["f:form:desk", "“I have read it,” he says. “I read it again from the bottom. It does not improve.”"],
		["f:form:fire", "“There are always papers,” he says, and that is all he says about it."],
		["f:form:wall", "“A petition came in without a name,” he says. “A long one. He granted it.”"],
		["+EAT", "“I eat what I can justify,” he says. It is an egg."],
		["", "“Have you the long form?” he asks. “Good. Do not let anybody see which line you are on.”"],
		["", "“Write down what it would fetch,” he says. “What it is worth I know.”"],
		["", "“I have been asked four times today whether something is the matter. Nothing is the matter. That is what the paper is for.”"],
		["", "“It is not one debt,” he says. “It is a great many small ones that have been introduced to each other.”"],
	],
	"ledger": [
		["!ledger", "{He} shakes {his} head at me, and points upward with {his} pen."],
		["@vizier.ledgers", "“He reads it out on Firaiḍē,” {he} says. “One hears a mistake sooner than one sees it.”"],
		["@vizier.ledgers", "“Do you round up, in your trade, or down?” {he} asks. To the quarter, I say. {He} repeats it to the next desk, and it goes along the row."],
		["@vizier.ledgers", "“I do what comes in, and my neighbour does what goes out. We do not talk about it at table.”"],
		["@vizier.clerks h20-24", "“After nine it costs a candle to say a number,” {he} says. “I owe the house four.” {He} hears what {he} has said. “Five.”"],
		["!Feast", "“They put us in the outer ring,” {he} says. “One sees better from here, and the chickens come round twice.”"],
		["", "“Fifty-four quds a day, and my dinner,” {he} says. “I have worked out that I could buy the door in nine years. The hinges would be another two.”"],
		["", "“Somebody said that you had come about the chairs.” About everything, I say. {He} looks round once, at everything, and wishes me good health."],
		["", "“I count stairs,” {he} says. “I have asked how one stops.”"],
	],
	"secretary": [
		["!Divan", "“I put down who spoke, and for how long,” {he} whispers. “What they said they send me afterwards.”"],
		["@vizier.study", "“I came at five, to be here first,” {he} says. “He had put the window open, so that I should not smell the candles.”"],
		["@vizier.ante", "“A hand's breadth open, and one may knock,” {he} says of the door. “Shut, and one may knock. If it stands wide open, come back tomorrow.”"],
		["", "“He wants it in two copies, and he wants to know where the second one is.”"],
		["", "“I write what was said,” {he} says. “What was meant goes in the other book.”"],
	],
	"sealclerk": [
		["@seals.maps", "“It has moved a hand's breadth since his father's time,” {he} says of the province. “The people in it have been told.”"],
		["@seals.hall", "“The sheet goes in flat and comes out an order,” {he} says. “I do the folding. It is three folds for a yes.”"],
		["", "“It is always the small seals that come out crooked. With a big one everybody is afraid.”"],
		["", "“What do you people do with a seal?” {he} asks. We melt it down for the silver, I say. {He} puts {his} hand over it."],
	],
	"librarian": [
		["@divan.shelves", "“Take what you like, and bring it back,” {he} says. “A cousin of the fourth Sultan has had one for a hundred and fifty years. I write to the family at the new year. They answer very nicely.”"],
		["@divan.wheels", "“You turn the wheel and stay where you are,” {he} says. “It was built for a man who had fallen off the ladder.”"],
		["@divan.realm", "“You may walk round it,” {he} says. “Do not sit down. If you sit down you have a vote.”"],
		["", "“People ask me whether I have read them all. I have read the backs of them all. It gives one an idea.”"],
		["+EAT", "{He} has a book open against the bread, and turns the page with {his} elbow."],
	],
	"copyist": [
		["@divan.copy", "“Somebody says a thing, and it is put in a blue one,” {he} says. “When it has been asked for seven times, I put it in a red one. Then it is so.”"],
		["@divan.copy", "“I am not to read it,” {he} says. “One makes fewer mistakes.”"],
		["", "“My teacher made one mistake in forty years,” {he} says. “It is in the red ones. There is a village of that name now.”"],
	],
	"binder": [
		["@wheel.maps.mend", "“I paint it in every spring,” {he} says, “and by the autumn somebody has shown somebody where their mother lives.”"],
		["@wheel.maps.mend", "“The hills are ground hills,” {he} says. “I have only to see that each of them goes back to about the right height.”"],
		["@divan.bind", "“They all break at the same page,” {he} says. “I do not look. I mend it there, and turn over.”"],
		["@divan.bind", "“That one was here in the spring,” {he} says of the one in the frame, “and the spring before.”"],
		["", "“Paste is flour and water. The mice are readers too.”"],
		["+EAT", "{He} eats with the left hand. The right one has paste on it, and is held a little away from the rest of {him}, like a guest."],
	],
	"reader": [
		["@wheel.tea", "“The butter one gets used to,” {he} says. “It is the salt that one lies awake over.”"],
		["@divan.readers", "“I come up because of the window,” {he} says. “The book I have at home.”"],
		["@divan.readers", "“I have been on this page since the spring,” {he} says. “I understand it. I should only like to know whether I like it.”"],
		["", "“They let in anybody who wipes their feet,” {he} says. “I do not know of any other place where that is enough.”"],
		["+EAT", "“One may not eat in there,” {he} says. “One may not laugh either, but nobody has ever been caught at it.”"],
	],

	# ------------------------------------------------------------------------------------------------- the officers of state
	"treasurer": [
		["@mint.hall.pay", "“Fifty-four,” {he} says, and “fifty-four,” and “fifty-four,” and then, “A hundred and eight. He was ill last week.” {He} has it all by heart."],
		["@mint.strong", "“It is less than people think,” {he} says. “It always was. That is what the door is for.”"],
		["!Feast", "“The plates go back under lock tonight,” {he} says, “and I go with them.”"],
		["!Divan", "“They will want a figure,” {he} says to me. “If I say it first, it is mine.”"],
		["", "“You weigh with the thumb,” {he} says, and puts a coin in my hand. A shade under four grammes, I say. {He} takes it away again and lays it with some others."],
		["", "“Gold I have,” {he} says. “Ask me what there is to buy with it in the week before the harvest.”"],
		["", "“What does your house lend at?” {he} asks. I tell {him}. It is some time before {he} says anything. “We pay more,” {he} says."],
	],
	"sealkeeper": [
		["@seals.hall.wax", "“At six we draw something,” {he} says. “If nothing has happened we draw that.”"],
		["!Divan", "“Is it about money?” {he} asks me behind {his} hand. “I have been sitting here since ten, and I cannot make it out.”"],
		["", "“The great one wants two hands, and eight officers with scissors. I am the person who knows which cupboard it is in.”"],
		["", "“I have sealed a war,” {he} says. “It had got in between two leases.” I ask what became of it. “It was a hard winter. They sent it back in the spring, to be renewed.”"],
	],
	"waxclerk": [
		["@seals.wax", "“That is the red for yes, and that is the red for the army,” {he} says, “and that one has caught.” {He} takes it off."],
		["", "“I cannot smell my dinner any more,” {he} says. “I can smell from the other end of the garden which kettle wants me.”"],
		["", "“Lac, resin, and a little cinnabar. You do not want to lick your fingers afterwards.” {He} looks at mine."],
	],
	"chamberlain": [
		["@decree", "“Three steps, and stop at the stone,” {he} says to the next one, and to me: “It is the stopping that they find hard.”"],
		["!Envoys", "“They have brought another chair,” {he} says. “Where am I to put it?”"],
		["!Feast", "“The ambassador of Voth is sitting two places below the monk, and believes that it is two above. Please leave him there.”"],
		["@talar.book", "“Everybody is in the book,” {he} says, “with the hour at which they came and the hour at which they were seen. There is a good deal of white paper between the two.”"],
		["@waiting", "“You will be received presently,” {he} says. I say that I am only here to count. “Presently,” {he} says."],
		["", "“I have been bowed to for thirty years,” {he} says. “One gets to know the backs of their heads.”"],
	],
	"moneyer": [
		["@mint.press.screw", "“Fingers,” {he} says. It is all that {he} has breath for."],
		["@mint.press.furnace", "“It is ready when you can see your face in it,” {he} says. “Do not take long over it. You have no eyebrows after that.”"],
		["", "“I make them all day and go home with fifty-four,” {he} says. “One does not get fond of them.”"],
		["", "“They turn out our pockets at the gate, and they go through our hair. My brother-in-law had a beard when he began here.”"],
	],
	"petclerk": [
		["!Petitions", "“That is a bridge, and a wall, and a husband,” {he} says of the three ahead of me. “The husband will take longest.”"],
		["@court.clerks", "“Seen, or said?” {he} asks. “We write it down either way. It is a different ink.”"],
		["@court.clerks", "“More than half of them ask for something for somebody else,” {he} says. “I did not know that when I began.”"],
		["+EAT", "“I had one this morning that only said thank you,” {he} says. “There is no shelf for it.”"],
		["", "“We keep what people ask for,” {he} says. “What they were given is another building.”"],
	],
	"physician": [
		["@wheel.physic", "“Tongue,” {he} says. I put it out. “Thirty years indoors,” {he} says. “It is not dangerous.”"],
		["@upper", "“Four drops, in water, for the heart. He takes it for the sake of the cake that he is not given afterwards.”"],
		["@decree", "“I am here for whoever faints,” {he} says. “It is mostly the ones who are told yes.”"],
		["", "“It comes from Kirstabal, and we write down every grain of it,” {he} says. “I should like to see the Treasury do that.”"],
		["", "“He is as strong as a house,” {he} says. I have been over the house, I say. {He} asks me what I found."],
	],
	"waterkeeper": [
		["!Waters", "“Listen,” she says. The whole garden has been turned off. “That is how I like it. One can hear where it drips.”"],
		["@sea", "“As yesterday,” she says, and writes it down, and that is what she came down all those stairs for."],
		["@court.keeper", "“If I opened that one, and that one,” she says, and points, “it would rain in the Divan.” She has thought about it before."],
		["@rills", "“Somebody has moved a stone,” she says. “They think that it looks better so. Now the lower bed is dry.” She moves it back."],
		["", "“Water does what it is told,” she says. “You must only ever tell it to go down.”"],
		["", "“They thank him for the fountains. It is a hole in the hill, and a wall across it, and three women before me.”"],
	],

	# ------------------------------------------------------------------------------------------------- the barrack
	"captain": [
		["!muster", "“Twenty-three,” {he} says, “and one on the wall.” {He} writes twenty-four."],
		["!Divan", "“They ask me whether we are ready,” {he} says. “I ask for what. Then it is dinner.”"],
		["@guard.drill", "“Look at them,” {he} says. “Ten years ago I should have shouted.”"],
		["@guard.barrack", "“This year: none,” {he} says, before I have opened the book. “I have it ready.”"],
		["@guard.arms", "“They are oiled every week,” {he} says. “The last time they were out was at a wedding.”"],
		["@guard.gates", "“What comes in I can stop,” {he} says. “I have asked for orders about what goes out.”"],
		["", "“There are lizardmen on the east road again. We have had it said for a month. Yesterday it was seen.”"],
	],
	"guard.a guard.b guard.c guard.d": [
		["@court.guards", "“The ones with a petition walk on the left,” {he} says. “I could not tell you why. You are walking on the right.”"],
		["@dome.guards", "“The floor moves if you look at it,” {he} says. “We look at the door.”"],
		["@talar.guard", "“After sunset it is only cats,” {he} says."],
		["!Dinner", "“They feed us first,” {he} says. “There was a man once who looked at a roast.”"],
		["@decree.guards", "“I have stood here for two hundred petitions,” {he} says without moving. “I have three of my own ready. My sister's is the best.”"],
		["@guard.gates", "“Hay, hay, turnips, hay,” {he} says. “You are the first this week that can talk.”"],
		["@guard.drill", "“Left foot,” somebody calls, and {he} changes feet. “It is always the left,” {he} says to me."],
		["@guard", "“It was looking at the yard when we went in to supper,” {he} says of the stone. “We had a look at the wall afterwards, to see what there is about it.”"],
		["+EAT", "“The spoon is your own. If you lose it you eat with the lid.”"],
		["+REST", "“When I have done my years I shall have that bench against the south wall,” {he} says, “and a loud voice.”"],
		["", "“You want to see the arms?” {he} asks. “They are very clean. You will see how clean they are.”"],
		["", "“My mother wanted me to go to the mint. There they search you every evening, and here I only stand.”"],
	],
	"guard.e": [
		["@walls.tower", "“Biwer,” {he} says, not loudly, out over the roofs, and waits. After a while it comes back from the next tower. “All well,” {he} tells me."],
		["@guard.gates h20-7", "“Nothing comes in at night but the fuel,” {he} says, “and the fuel knows the way.”"],
		["+REST", "“I sleep in the daytime,” {he} says. “My sister's children think that I am ill.”"],
		["", "“In my father's day there was a dog with us. We still put out the dish.”"],
	],
	"stable": [
		["@guard.stable", "“Mind the calf,” {he} says. “It leans.”"],
		["@guard.stable", "“The old one went up to the Dome with the ninth Sultan, for the wedding,” {he} says. “They sent out word that he was to wait. Nobody has ever sent word again. In the evenings he looks that way.”"],
		["@guard.hay", "“What is it worth?” {he} asks me, of the cart. Ninety quds, I say. “In the spring you will say two hundred,” {he} says."],
		["", "“The one at the end does not go over bridges,” {he} says. “We go round by the lake with him. It is a nice walk.”"],
		["", "“They know when it is Sanḍē. I do not, always.”"],
	],
	"armourer": [
		["@guard.arms", "“This one I let out, and this one, and this one,” {he} says. “In thirty years I have closed two holes that were made by a sword.”"],
		["@guard.arms", "“In those crates is lamp oil,” {he} says. I had not asked about the crates."],
		["", "“You take the rust off with sand and an old stocking,” {he} says. “I ask my wife's sisters for theirs.”"],
	],

	# ------------------------------------------------------------------------------------------------- the household
	"valide": [
		["@harem.night", "“He may stay until the bowl is empty,” she says. “I buy the large bowl.”"],
		["!Feast", "“From here one sees what he eats,” she says behind the lattice, “and from down there he knows that one does.”"],
		["@harem.winter", "“They bring me the orchids when they are in flower, and when they are not they take them away. It was the same with us.”"],
		["@harem.valide", "“Stand where I can see you,” she says. She looks for some time. “What would you give for me?” I say that we do not take what we cannot keep well. “Good,” she says."],
		["@harem.valide", "“I know who came in this morning, and by which gate,” she says. “It is all on that table. One has only to have the patience.”"],
		["", "“He was a thin boy,” she says. “I still have the shirts.”"],
		["f:lamp:seen", "“You were a long time up in the tower,” she says. I say that there are a good many stairs. “Yes,” she says."],
	],
	"maid.night": [
		["", "“She sleeps for four hours,” she says. “I sleep when she lets me think that she does.”"],
		["", "“I know all the steps on the stair. When I do not know one, I cough.”"],
		["", "“Everything here has to look as if one lived on the salt,” she says. “I carry the water in at the back.”"],
	],
	"consort.first": [
		["!Feast", "“Tell me what they are laughing at,” she says. “One hears it so late in here.”"],
		["", "“I was asked for by letter,” she says. “It was a very good letter. I have met the man who wrote it since. He keeps the books for the mint.”"],
		["", "“You have been next door,” she says. “Which of us has the better light?” I say that it depends on the hour. “You could stay,” she says."],
		["", "“When people come in here they lower their voices. We are generally talking about the drains.”"],
	],
	"consort.second": [
		["!Feast", "“I like the third course,” she says. “By then they have stopped looking up here.”"],
		["", "“She has told you that hers was furnished first,” she says. I say that she told me so. “She is quite right. Do not tell her.”"],
		["", "“I brought a chest, and a horse, and a bird,” she says. “I have the bird, every other day.”"],
		["", "“Everybody asks whether we get on,” she says. “There are fifty-four doors, and it rains every fifth day. Of course we get on.”"],
	],
	"prince:0": [
		["@harem.princes", "“Do you have a sword?” he asks. I show him the pencil. He looks at it with respect, from the side."],
		["", "“When I am a soldier I shall live in the barrack,” he says. “They have a bed free. I have asked.”"],
	],
	"prince:1": [
		["@harem.princes", "“It goes over in a quarter of an hour,” he says. “You have to stand here and not talk.” We stand there and do not talk."],
		["", "“If one spoke of the wheel were mended,” he says, “would it go faster or would it stop?” I say that I should ask before I mended it."],
	],
	"prince:2": [
		["@harem.princes", "He holds out a closed hand. I hold out mine, and get a pebble. He writes something down."],
		["", "“This one is the heaviest for its size,” he says. I weigh it, and it is."],
	],
	"lodge": [
		["@harem.lodge", "“Whom did you wish to see?” {he} asks. The furniture, I say. {He} looks in the book. The furniture is at home."],
		["@harem.lodge", "“You may try the doors,” {he} says. “People enjoy it. If you find the hat, put it back.”"],
		["!Feast", "“We have all the ladies in here, and the doors stand open at home,” {he} says. “It is the only evening on which I can hear myself think.”"],
		["", "“The Sultan comes on foot, to his mother. It has to be written down. One would not believe it afterwards.”"],
	],
	"maid.lodge": [
		["", "“The one lady has her tea at three, and the other at a quarter past,” she says. “In between I run.”"],
		["", "“My mother thinks that it is all silk in here,” she says. “It is mostly mending.”"],
		["", "“There is a paper about how many lengths of muslin,” she says. “I hang them. I could tell you things about seven and eight.”"],
	],
	"mistress": [
		["@dome", "She shakes her head: not while she is playing."],
		["@feast", "She lifts one finger off the strings, to say that it can wait, and puts it back in time."],
		["@harem.school", "“There is a note missing in the ninth line,” she says. “We all know where. One plays round it.”"],
		["@harem.school", "“He had his tuned a hair flat,” she says of the fifth Samyu. “Then she would always be the better one, he said. It has gone flat by itself since, and one can no longer hear that he meant it.”"],
		["", "“Twenty pupils,” she says. “Two of them can hear. The others are punctual, and one can do a great deal with that.”"],
		["", "“You have good hands for it,” she says. “It is a pity about the thirty years.”"],
	],
	"damsel": [
		["!Feast", "“Through this one sees mostly hats,” she whispers."],
		["@harem.school.music", "“She says that I play as if I were being paid,” she says. “I am being paid.”"],
		["@feast.dance", "She goes on turning. “After it,” she says as she comes round, and as she comes round again: “After it.”"],
		["@harem.school.dance", "“It is forty lines, and there is a step to each. My feet know thirty-one.”"],
		["@bath", "“My fingers go soft,” she says, “and tomorrow it will hurt to play. I come all the same.”"],
		["", "“In two years I go home with a dulcimer and a hundred and twenty pieces, and open a school. There are four already in our street.”"],
		["", "“We hear every word from up there,” she says. “They think that it is a wall because it is pretty.”"],
		["", "“The gardener waved,” she says. “At all ten of us, I think.”"],
	],

	# ------------------------------------------------------------------------------------------------- the kitchens
	"headcook": [
		["@kitchen h5-8", "“His egg,” {he} says, and moves me out of the way with {his} elbow."],
		["!Feast", "“It goes up all those stairs by hand,” {he} says, “and then they talk while they eat it.”"],
		["", "“It is good when they say nothing,” {he} says. “When they send down to tell me that it was good, they want something.”"],
		["", "“You are the one with the long form. Do you do pots?” I do everything, I say. {He} shows me one, and says that it is not for sale."],
		["+EAT", "“I do not eat my own,” {he} says. {He} has an onion and a piece of bread."],
		["", "“At the wedding it was in the cup,” {he} says. “It was not in the food. I should like to have that written down somewhere, if you are writing.”"],
	],
	"cook.early": [
		["h4-7", "“One gets to like the hour,” {he} says. “It has not been used yet.”"],
		["@kitchen.fires", "“If she breathes in, it draws,” {he} says of the Chasm. “If she breathes out we all have red eyes, and they think up there that somebody has died.”"],
		["", "“Onions,” {he} says, so that I should not think anything else."],
		["", "“The knife in the wrong place?” {he} says. “I know. I put it there. I want to see how long it takes.”"],
	],
	"cook.late cook.f": [
		["@kitchen.oven", "“Seven, eight,” {he} says, with {his} arm in the oven."],
		["d2 @kitchen", "“Greens,” {he} says. “On Vensḍē it is greens. They would bathe on another day if it were anything else.”"],
		["", "“Take one,” {he} says. “Take two. We are told to count them, but we can only count what is there.”"],
		["", "“My sister cooks for a house in the lower town, and there they tell her what they would like. I do not know how she stands it.”"],
		["", "“When he had the fever I made the same soup for seven weeks,” {he} says. “Now he will not have it in the house. It is a good soup.”"],
	],
	"confectioner": [
		["d5 @kitchen", "“It goes up tonight,” {he} says of the palace, “and by ten o'clock they will have eaten the Divan. They always begin with the Divan.”"],
		["d6", "“This is my favourite day,” {he} says. “There is nothing there yet.”"],
		["!Feast", "“Do not lean on that wall,” {he} says. “That is the almond.”"],
		["", "“I put in what is on the plan,” {he} says. “If there is no door on the plan I do not make a door.”"],
		["", "“It is sugar, and egg, and holding your breath,” {he} says."],
	],
	"scullion.m scullion.f": [
		["@kitchen.pans", "“The big one you have to get into,” {he} says. “I was the only one who fitted, and now I am growing.”"],
		["@kitchen.wash", "“I have been on the third basin since the new year,” {he} says, and holds up a glass for me against the light."],
		["", "“One can tell from the plate who it was,” {he} says. “That one leaves the skin. That one leaves nothing, and he is thin as a rake.”"],
		["", "“I write to my mother that I am in the palace,” {he} says. “I have not said which part.”"],
	],
	"traybearer": [
		["+CARRY", "“Hot,” {he} says. “Hot, hot.” {He} is past."],
		["@kitchen.trays", "“Third from the left,” {he} says, and looks at me as if I ought to know. I nod."],
		["!Feast", "“We go down with the empty ones,” {he} says, “and what is on the empty ones is ours.”"],
		["", "“It is all stairs to the Tile Room,” {he} says, “and the soup must not find out.”"],
		["", "“You learn to open a door with your back. My wife says that I do it at home.”"],
	],
	"taster": [
		["@kitchen.taste", "“I have been poisoned twice,” he says. “Both times it was the mussels.” He turns a page."],
		["@kitchen.taste", "I ask what he is reading. He shows me the cover. It is about a man who eats at home."],
		["@kitchen.taste", "“For ten years I was afraid of every spoon,” he says. “Then I was afraid for the cook. Now I should only be annoyed. I have got as far as the wedding.”"],
		["", "“Salt,” he says, before I have said anything."],
	],
	"storekeeper": [
		["@kitchen.store", "“What goes out I write on the left,” {he} says. “What is missing I write on the left as well, but smaller.”"],
		["@mint", "“I am paid today,” {he} says, “and tomorrow I pay for the mustard. I could walk past here with my eyes shut.”"],
		["", "“Greens by the basket, rice by the sack, and the saffron I keep on me,” {he} says, and pats {his} chest. It would come to six hundred quds."],
		["", "“If you want to know how long we could hold out, it is until the onions are finished,” {he} says. “That is fourteen weeks.”"],
	],

	# ------------------------------------------------------------------------------------------------- the servants' floor
	"lampman": [
		["f:lamp:home", "“Nine hundred and ninety-nine I trimmed this morning,” {he} says, “and then one more.”"],
		["@under.lamps", "“You do not blow it out. You tell it.” {He} puts two fingers to the wick, and it is out."],
		["h16-20", "“Go in with the light behind you,” {he} says, “so that people see the wall before they see you.”"],
		["", "“A lamp burns fourteen quds of oil in a year, if it is trimmed,” {he} says, “and forty if it is not. I have told them that upstairs.”"],
		["", "“You smell of it for good,” {he} says. “My children find me in the dark.”"],
	],
	"lampman.night": [
		["@way", "“They are only hands,” {he} says, and lays {his} own on one of them in passing."],
		["h20-6", "“I know who cannot sleep,” {he} says. “I go by softly, so that they can think that it was the lamp.”"],
		["", "“There is a light in the small grey room until two, most nights,” {he} says. “I have only been told about it.”"],
	],
	"winder": [
		["@under.winch.shoulder", "“He is between two floors,” {he} says. “Talk to me when he is on one.”"],
		["@under.winch", "“In step,” {he} says. “If one of us thinks of something else he goes up crooked.”"],
		["", "“A clerk worked out for us how far we have gone in it since the new year,” {he} says. “We are in Voth.”"],
	],
	"sweeper.m sweeper.f": [
		["@gate.sweep", "“It all blows in here,” {he} says. “I have been sweeping the same leaf since the autumn. It has a hole in it.”"],
		["@court.sweep", "“From the middle outward,” {he} says. “If you do it the other way you have it all in the middle.”"],
		["@talar.sweep", "“The shoes stay outside,” {he} says, “and the dust comes in without them.”"],
		["", "“On the day after the petitions one finds buttons,” {he} says. “They turn them, while they wait.”"],
	],
	"domeman": [
		["@dome.servery", "“I wipe all forty,” {he} says, “and then I look at the cloth. One is not to look at the teeth.”"],
		["!Feast", "“They are told not to look up before they are sitting down,” he says. “We catch two or three every week.”"],
		["@dome.mop", "“The black shows the milk, and the white shows the wine,” he says. “If anybody had asked me it would be grey.”"],
		["@dome", "“It is at its best now, with no one in it,” he says. “I have told them so.”"],
		["+CARRY", "“Mind,” he says. “This is for upstairs, and upstairs is down there and then up again.”"],
		["", "“When you have been in there all day you see stripes on your dinner.”"],
	],
	"waterhand": [
		["!Waters", "“Up to the knees since seven,” {he} says. “A ring, a comb, a shoe. The ring goes to the lodge. The shoe I may keep.”"],
		["@tower", "“Turn what you like,” {he} says of the wheels, “but not the white. White is ours.”"],
		["@chasm", "“A quarter turn, and she roars,” {he} says. “I was sixteen when they let me do it, and they had not told me.”"],
		["", "“You see a fountain,” {he} says. “I see four joints and a bit of felt.”"],
	],
	"iceward": [
		["@ice", "“Keep your voice down,” he says. “It is not for the ghosts. It is because of the ceiling.”"],
		["d5", "“It goes up today,” he says of the Dome in ice, “and then they stand it next to the soup.”"],
		["@bath", "“I come up on Vensḍē to be warm. After an hour I want my coat.”"],
		["", "“There is something down there that keeps it cold,” he says. “It was there before the ice. I go as far as the rope.”"],
	],
	"headgardener": [
		["@upper", "“He asked for something that flowers in the winter,” {he} says. “I said that there was the frost. He had himself carried out to look at it.”"],
		["@bowl", "“Each ring is another country,” {he} says, “and they all want water on the same day.”"],
		["@night", "“I could draw you these beds with my eyes shut,” {he} says. “One smells where one is.”"],
		["", "“They wanted both sides alike,” {he} says. “I have told the left side so.”"],
		["", "“Danyu did all this himself,” {he} says, “on his knees, in the hat. He talked to them. I have the feeling sometimes that they are waiting for me to begin.”"],
	],
	"gardener.upper": [
		["", "“A cake at the far end, every morning,” {he} says. “In the evening I take the cover away. I have a daughter.”"],
		["", "“Rake away from the house,” {he} says. “If you rake towards it the stones all end up in the library.”"],
		["", "“People talk to me while I weed. They would not if I stood up.”"],
	],
	"gardener.court": [
		["", "“When this one is over that one begins,” {he} says. “I have been round it nineteen times.”"],
		["", "“They pick them while they wait. It is not the rude ones who do it. It is the ones who are frightened.”"],
	],
	"gardener.rills": [
		["!Waters", "“One starts at the top,” {he} says. “Whoever starts at the bottom does it twice.”"],
		["@rills", "“They sit there and say how quiet it is,” {he} says, “and I hold the rake still until they go.”"],
		["", "“That blue one came from the Rift in a wet stocking,” {he} says. “The stocking is still in there somewhere.”"],
	],
	"gardener.night": [
		["", "“The white ones open after dark,” {he} says. “I have a small child at home. It suits me.”"],
		["", "“Water them in the evening, and not on the leaves,” {he} says. “They are like people going to bed.”"],
	],
	"gardener.forest": [
		["", "“They were here before the wall,” {he} says of the trees. “It went round them. It went round us as well, if you like.”"],
		["", "“I have not been outside since I was nine. What is it like?” It is downhill, I say."],
		["", "“We do not cut,” {he} says. “When one comes down it was ready.”"],
	],
	"usher.hour": [
		["@decree.gong", "“Not yet,” {he} says. {He} has the stick in {his} hand, and is watching a line of sun on the floor."],
		["@talar.gong", "“When I was ill they had three noons,” {he} says."],
		["", "“I am never late,” {he} says. “It is always the others who were early.”"],
	],
	"usher.talar": [
		["@talar.usher", "“Good morning,” {he} says, to the water. “It is the left shoe.” I looked. It was the left shoe."],
		["@talar.usher", "“They think that I know the voices,” {he} says. “I know the knees. By the thirtieth step one has heard what somebody has come to say.”"],
		["@talar.usher", "“The one before me turned round once,” {he} says. “It was a goat.”"],
		["", "“I have never seen the stairs,” {he} says. “I am told that they are very fine.”"],
	],
	"porter.hall": [
		["", "“Whoever comes brings something,” {he} says. “We take it up. What comes down again is the cloth.”"],
		["", "“Thirty-six,” {he} says. “One of them is higher than the others. I have told them which. They say it is a different one.”"],
		["", "“One says good morning to all of them,” {he} says, and nods at the people on the wall. “But she is the only one who looks.”"],
		["+EAT", "“Eggs,” {he} says. “Everybody brings eggs. I should like to know what they think that he does with them.”"],
	],
	"woman.stair": [
		["@talar.bundle", "“He was sent for,” she says. “It would not take long, they told us. That was before the new moon.”"],
		["@talar.bundle", "“I sit on what we have,” she says. “Then I know where it is.”"],
		["@talar.bundle", "“When it rains there is room up there under the roof,” she says. “The usher does not see us. He does it very well.”"],
		["@talar.bundle", "“I have said that one does not wave at people one does not know,” she says. “And what do I hear? But we do know her. She is there every day.”"],
	],
	"child.stair": [
		["@talar.wave", "“She never blinks,” {he} says. “I have tried it. I got as far as forty.”"],
		["@talar.little", "“We are going home tomorrow,” {he} says. {He} says it like a word in another language."],
		["@talar.little", "“There is a dog on the wall round there,” {he} says. “They forgot it. I have given it a name.” I ask which. {He} thinks about it for some time. “It is not for the list,” {he} says."],
		["@court.hop", "“They have let me play,” {he} says. “I am the one who counts.”"],
	],
	"guard.porch": [
		["@talar.guard", "“Nobody has ever run up them,” {he} says of the stairs. “Down, yes.”"],
		["@talar.guard", "“The water comes out from under the door,” {he} says, “and we see to it that nothing goes in by the same way.”"],
		["+EAT", "“My feet are still up there,” {he} says."],
		["", "“We are here for the look of it,” {he} says. “We look all day.”"],
	],
	"usher.m usher.f": [
		["@decree", "“Stand on the line, please,” {he} says, “and when he looks at you, breathe.”"],
		["@decree", "“Three times I have to call for the king of Gihon,” {he} says. “My father did it before me. He had a better voice, and nobody came for him either.”"],
		["@feast", "“When he puts down his spoon everybody puts down theirs,” {he} says. “So he eats the first dish slowly, for the old ones.”"],
		["@dome.door", "“Shoes,” {he} says."],
		["@talar", "“The ambassador of Voth is early,” {he} says. “He is early every day. We set the glass by it.”"],
		["@waiting", "“I am told that you are to be let in everywhere,” {he} says, “and that I am not to ask why. So I am not asking.” {He} waits a little."],
		["@waiting", "“They all say that it will only take a moment,” {he} says. “I tell them that it is the same with the waiting.”"],
		["", "“Straight on,” {he} says. “It is always straight on. It is a matter of how far.”"],
	],
	"usher.night": [
		["@waiting", "“A hundred and ninety-four years,” {he} says of the fire. “I have had it for six. One does not want to be the one.”"],
		["", "“People tell me that they would love to sit up with it,” {he} says. “I have offered. They go at about ten.”"],
	],
	"housekeeper": [
		["f:lamp:home", "“The lamp master has been singing,” she says. “I asked him what there was to sing about. Housekeeping, he said.”"],
		["@under.linen", "“Which sheet is it about?” she asks. All of them, I say. She looks at me with something like respect."],
		["@spine", "“I go round once a day and look at the corners,” she says. “The middle does itself.”"],
		["", "“You sleep in the town?” she asks. “Then you have one pair of sheets, and turn them.” I say nothing. “It is no shame,” she says."],
	],
	"linen": [
		["@under.linen.fold", "“Take the other end,” she says, and I do, and walk up to her, and away again. “You have done this before.” With my mother, I say."],
		["@under.linen.lines", "“We know who has slept badly,” she says. “We iron it flat.”"],
		["@waiting.stair", "“The gold ones weigh the most,” she says. “Nobody has ever slept under one. They are for the pile.”"],
		["@under.linen.press", "“It is longer than my street,” she says of the table cloth, “and I have never sat at it.”"],
		["", "“Lavender for the guests, quince for the ladies, and for him nothing,” she says. “He sneezes.”"],
	],
	"seamstress": [
		["", "“Stand still,” she says, and has sewn on my button before I have noticed that it was loose."],
		["", "“I let him out, and I take the Vizier in,” she says. “Over the year it comes to about the same cloth.”"],
		["", "“Red thread is nine quds the reel, and they cut it off with a yard hanging,” she says. The yard is in her apron."],
	],
	"maid.wait": [
		["@decree", "“With a feather, and from the far end towards the door,” she says of the threads. “The other way about you get last year's.”"],
		["@waiting.silver", "“Four thousand two hundred and forty-three,” she says. “Do not ask me about it.”"],
		["", "“They leave things behind when they are called in. Gloves. A speech, once. I learned it by heart. It was a good one.”"],
		["", "“Whoever waits here longest is nicest to us,” she says. “In the end they help with the cups.”"],
	],
	"maid.wheel": [
		["@wheel.tea", "“The first water is for the pot, the second for the guest, and the third is for us,” she says. “The third is the best.”"],
		["@wheel.opal", "“Do not breathe on them,” she says. “They go blind. It comes back.”"],
		["@wheel.robes", "“It takes two of us to hang up that coat,” she says, “and one to stand behind it, in case.”"],
		["@cups", "“There are sixteen of them, and nobody has ever sat on one,” she says of the chairs. “I sit on a different one every Sanḍē.”"],
		["", "“I do eight rooms,” she says, “and in the blue one I always forget what I came in for.”"],
	],
	"server": [
		["!Feast", "“You go round and round,” {he} says. “After the third ring you serve the same man twice, and he never says a word.”"],
		["@feast.servery", "“In by the one door, and out by the other,” {he} says. “I met the fish once.”"],
		["@feast.serve", "“Sixty-four cups,” {he} says without moving {his} lips, “and all of them talk with their hands.”"],
		["@feast", "“From the left,” {he} says, “and one does not look at their hands.”"],
		["", "“I can carry nine plates,” {he} says. “It is no use to me anywhere else.”"],
	],

	# ------------------------------------------------------------------------------------------------- the yard: water, fire, cloth
	"furnace.day furnace.night": [
		["@bath.fire h20-6", "“A piece each time the sand runs through, all night,” {he} says, “so that they can say in the morning how warm the floor is.”"],
		["@bath.fire", "“They send down to say that it is tepid,” {he} says. {He} wipes {his} face, and puts on another."],
		["", "“Juniper for the ladies and oak for the men,” {he} says. “The water does not know the difference.”"],
	],
	"laundress": [
		["!wash", "“Stand back,” she says, “or take hold.” I take hold."],
		["@yard.laundry.blue", "“A thimble of blue, or it looks yellow,” she says. “What you call white is a blue that you have not noticed.”"],
		["@yard.laundry", "“I have had the whole council through my hands,” she says. “I could tell you something about every collar.”"],
		["@bath", "“This is the one day,” she says, “on which I put my hands into water that somebody else has heated.”"],
		["", "“Soap is ash and fat, and the ash is from the bath,” she says. “It all goes round.”"],
	],
	"bathman": [
		["@bath.dress", "“Rings in the box, please,” {he} says, “and whatever is on your mind on the peg.”"],
		["@bath.navel", "“You have a merchant's neck,” {he} says, and does something to it. For the length of a breath I owe nobody anything."],
		["@bath.rest", "“The sherbet is in the price,” {he} says. I ask what the price is. “I have never been asked,” {he} says."],
		["@bath.cold", "“One breath, and in,” {he} says. “If you stop to think about it you will still be standing there at supper.”"],
		["", "“Without their hats I do not know who anybody is,” {he} says. “I say Excellency to all of them.”"],
	],
	"glazier": [
		["", "“I can put in a pane while they are still finding out who broke it,” {he} says."],
		["", "“A red like that is gold,” {he} says. “Real gold, in the pot. A green is copper, and luck.”"],
	],
	"smith": [
		["", "“I make a ring for him every new year,” {he} says. “They tell me that this one will be small. They tell me that every year.”"],
		["", "“Hinges, hinges, a ring, hinges,” {he} says."],
	],
	"cooper": [
		["", "“You are from the Harbour Steps,” he says. From the bottom of them, I say. “I had my yard at the top. You people have my father's clock.” We have. It goes. “I mean to come for it,” he says."],
		["", "“It is all edges until the last hoop is on,” he says, “and then it is a barrel.”"],
	],
	"wheelwright": [
		["", "“They bring me the cart when it has stopped squeaking,” {he} says. “As long as it squeaks there is still some wheel there.”"],
		["", "“Ash for the rim, oak for the spokes, elm for the middle,” {he} says. “You cannot make it of people who are all alike either.”"],
	],
	"dyer": [
		["@yard", "“Better not shake hands,” {he} says. {His} are blue to the elbow."],
		["", "“Madder wants a week, and indigo wants two, and the Vizier wants to know why there are three vats.”"],
	],
	"fuelman": [
		["", "“Seven bays, and I fill them in one night,” {he} says. “If I were ill they would all find out what I do.”"],
		["", "“Dung and straw, dried on the wall,” {he} says. “It burns blue. They think upstairs that it is something rare.”"],
	],
	"porter": [
		["", "“Sixty kilos,” {he} says of the sack. “If you run it is fifty.”"],
		["", "“The mice have a sack of their own,” {he} says. “It is cheaper.”"],
	],
	"gatekeeper": [
		["!Market", "“In with the wheel locked and out with the sheet off,” {he} says. “My cousin is out there. I look under his sheet twice.”"],
		["", "“What are you taking out?” {he} asks. Nothing, I say. {He} writes it down, and has me sign for it."],
		["", "“The bell is for carts,” {he} says. “People just shout.”"],
	],
	"gardener.kitchen": [
		["", "“That row is Sanḍē's and that one is Manḍē's,” {he} says. “If you tread on Vensḍē there is no soup.”"],
		["", "“Up there it is roses,” {he} says. “They come down here when they want to eat something.”"],
	],
	"gardener.vizier": [
		["", "“He wants to know what a thing is without its flowers,” {he} says. “I put in one every spring. He has never mentioned it. It is always watered.”"],
		["", "“A whole garden, and all of it grey,” {he} says. “You have no idea how many greys there are to weed.”"],
	],
	"child.gate": [
		["", "“It goes down empty, and it comes up with something in it,” {he} says. “I am not allowed to say what.” It is a bun."],
		["", "“I have been here for two years,” {he} says. “Before that I was small.”"],
	],
	"child.lamp": [
		["h17-6", "“If I hold it still there are moths,” {he} says, “and if I swing it he says that he is at sea.”"],
		["", "“He cannot see the ladder, and I cannot reach the pears,” {he} says."],
	],

	# ------------------------------------------------------------------------------------------------- the temple in the forest
	"abbot": [
		["!Song", "He raises one finger, and the whole room stops breathing. Then he lets it down."],
		["", "“It has been sung whole every Sanḍē for a hundred and ninety-four years,” he says, “and the Wheel is still broken. It may be that one of us is flat.”"],
		["", "“I have worked out when the soot will reach the floor,” he says. “It is later than the young ones think, and sooner than I should like.”"],
		["", "“There are eight,” he says. I had not asked. I had only looked at the one that goes the other way."],
		["", "“You value things,” he says. “What do you do with one that people have only heard of?” I say that we wait until somebody brings it in."],
	],
	"monk": [
		["@feast.blow", "“They send for us because of the bellows,” {he} says. “Whoever has trodden those for ten years knows how to do two things at once with {his} breath.” {He} rubs {his} lips. “It is only one note.”"],
		["!Song", "{He} goes on singing, and moves over with {his} knees to make room for me."],
		["@temple.mill", "“The water turns it, so we pray while we are asleep,” {he} says. “The abbot says that it counts. I give it a push by hand now and then.”"],
		["@temple.altar", "“A hundred and eight,” {he} says. “When I have filled the last the first has gone out.”"],
		["@temple.kora", "“Three times round, with the eyes down,” {he} says. “I have never found out what it is that one would see.”"],
		["@forest", "“We may have what falls,” {he} says. “One learns to be glad of wind.”"],
		["", "“The one at the end has been about to leave for years,” {he} says. “He does the shopping.”"],
		["", "“I had a shop in Gihon,” {he} says. “Lamps. It was going well.”"],
	],
	"astronomer": [
		["@wheel.tea", "“Thirteen cups, from the palest to the darkest,” {he} says, “and I have never been able to say between which two of them it turns.”"],
		["@wheel.maps.look", "“At nine and at ten it is behind the giant, and they have put it in all the same,” {he} says. “Whoever that was should have been given more to do.”"],
		["@dome", "“It is the right number of stars,” {he} says, with {his} head back, “and two of them are in the wrong place. I have been coming every week to make sure.”"],
		["h18-6", "“In a little while it comes over that branch,” {he} says. “I was asked whether it can be mended. So far I know what it weighs.”"],
		["", "“Every morning the giant eats the sun,” {he} says, “and they do not even look up from their breakfast.”"],
		["+EAT", "“Is it morning?” {he} asks."],
	],

	# ------------------------------------------------------------------------------------------------- the guests, and who sees to them
	"envoy.iron": [
		["!Envoys", "“It is a plough,” {he} says. “It is a very good plough. They have asked me twice what it does when one winds it up.”"],
		["!Petitions", "“With us one would fill in a sheet,” {he} says. “It would take as long, and one would not be looked at.”"],
		["", "“We do not kneel,” {he} says. “It is in my instructions. Every time they ask me whether it is my knee.”"],
		["", "“At home we had a palace too,” {he} says. “It is a school for engineers now. They complain about the ceilings.”"],
	],
	"envoy.yuni": [
		["@wheel.tea", "“At home we drink it sweet, and three times, and it takes the whole afternoon,” {he} says. “Here they put butter in it. It takes the whole afternoon.”"],
		["", "“With us a guest who brings a skin of water has brought enough,” {he} says. “Here they wash the road with it.”"],
		["", "“The smallest of them gave me a stone,” {he} says, “with everybody looking on. I have put it with the treaty.”"],
		["!Feast", "“I was told that one may refuse the third time,” {he} says. “That was the fifth.”"],
	],
	"dreamer": [
		["@wheel.dreams h5-8", "“One has to come up slowly,” {he} says, and looks at {his} own hand until it is {his}."],
		["@wheel.dreams", "“We sleep here for the house,” {he} says. “There are three hundred people in it who have no time to.”"],
		["@wheel.dreams", "“Four of them sat in the chair, and he carried it,” {he} says. “I have put it more politely for the book.”"],
		["@upper", "“Blue is good for the breath,” {he} says, “and for what one sees with one's eyes shut. With them open I like the pears.”"],
		["+EAT", "“This is the soup,” {he} says after a while, and seems glad of it."],
		["h20-5", "“Is this one of yours or one of mine?” {he} asks, and does not mind which."],
		["", "“Nobody asks what it means,” {he} says. “They ask whether it was somebody from the kitchens.”"],
		["", "“I have been in rooms of this house that are not there,” {he} says. “They are very well kept.”"],
		["", "“You were in it last night,” {he} says. “You had a ticket in your hand, and it was for something large.”"],
	],
	"dreamscribe": [
		["@wheel.dreams h18-6", "“Softly,” {he} says. “The one by the door is nearly through another.”"],
		["@wheel.dreams", "“I write down what they say, and not what I think of it,” {he} says. “For that there is a second book. It is empty, and I am asked about it.”"],
		["+EAT", "“It is mostly stairs,” {he} says."],
		["", "“The sixth couch is made up every evening for whoever writes,” {he} says. “I lie down in one of the others.”"],
		["", "“I have not had one of my own since I came,” {he} says. “I have looked in the register, in case it was put down to somebody else.”"],
	],
	"historian": [
		["@wheel.maps.look", "“I have been looking for a mistake for an hour,” {he} says. “I do not know how I am to put it in the report.”"],
		["", "“You put a figure on it, and I put a date on it,” {he} says, “and neither of us could lift it.”"],
		["", "“I write down what people say has happened,” {he} says. “In a year I come back and write down what they say they said.”"],
		["", "“What was the first of them called?” {he} asks. Samyu, I say, of the house of Kolariji. {He} writes it down, looks at what {he} has written, and asks me to say it once more, slowly."],
		["", "“The bookshelves here are very full,” {he} says. “In Longsong one begins to trust them when there is a gap.”"],
	],
	"guest.dalab": [
		["h17-6", "“Good morning!” {he} says. It is dark. “Who is still up, and what is there to eat?”"],
		["", "“Out in the day, under that?” {he} says, and looks at the window, and pulls the blanket up. “You are a brave people.”"],
		["", "“May I look at your hand?” {he} asks, and turns it over, and gives it back. “It is a common one,” {he} says kindly."],
	],
	"guest.voth": [
		["", "“We found it among our own things,” {he} says. “I have now said so in three forms of words.”"],
		["", "“We are early. It is a custom of ours. One sees how the chairs are put out.”"],
		["", "“How many do they say there are?” {he} asks, of the spoons. I tell {him}. {He} counts something on {his} fingers. “Then it is not only us,” {he} says."],
	],
	"housefolk": [
		["@envoys.horns", "“Shh,” {he} says. “Chapter nine.”"],
		["@envoys.horns", "“They know,” {he} says, with an ear to the brass. “If I miss a day they ask at supper whether I am ill.”"],
		["@envoys.sand", "“From left to right, and then one goes out backward,” {he} says. “I have finished on the wrong side twice.”"],
		["d6", "“Today the door is locked, and it is our own pot,” {he} says. “We draw lots for who pretends not to be in.”"],
		["", "“The one wants it hot, and the one wants it cold, and the one wants it before the sun is up,” {he} says, “and they all sit at the same table.”"],
		["", "“When they leave they give us something from home,” {he} says. “I have a very good knife, and a hat that I am told is a saddle.”"],
	],

	# ------------------------------------------------------------------------------------------------- those who come up from the town
	"counter:0": [
		["@street", "“Black, or smoked,” {he} says. “Seventeen and a half the brick. One may bite the corner first.”"],
		["", "“People buy it for the paper,” {he} says. “It has the gate on it.”"],
	],
	"counter:1": [
		["@street", "“This one, if you hold it so,” {he} says. {He} holds it so. “Four thousand. If you hold it like that it is a pebble.”"],
		["", "“A fifth of them are his before they are out of the ground,” {he} says. “I sell the four fifths, and he gives them away.”"],
	],
	"counter:2": [
		["@street", "“An hour of the upper channel is forty quds,” {he} says. “On Vensḍē it can be had for nothing, and they will not take it.”"],
		["", "“I sell something that is gone when they come home with it,” {he} says. “They never complain.”"],
	],
	"counter:3": [
		["@street", "“It is weighed dry,” {he} says. “When it rains I lose money by talking.”"],
		["", "“White for the table, grey for the beasts, and the black is for people who have eaten everything else.”"],
	],
	"petitioner:0": [
		["!Petitions", "“I have it in four words,” she says. “My sister thinks that I shall need all day.”"],
		["d1 d2 d3 d4 d5 d6", "“Granted,” she says. “Now I have to build it.”"],
		["", "“It is only that she lives on the other side,” she says. “One has to go round by the harbour, and by then one has thought of something to say.”"],
	],
	"petitioner:1": [
		["", "“If there is a bridge she will come,” she says."],
		["", "“I do not say that I will not see her. I say that it should take an hour.”"],
	],
	"petitioner": [
		["!Petitions", "“My father stood on the same stone, and he was given a mill,” {he} says. “I only want to sleep. It is the mill.”"],
		["@court", "“He looked at me,” {he} says. “I had it all ready, and he looked at me, and I said that everything was well.”"],
		["", "“I have come about a goat,” {he} says."],
		["", "“My wife wrote it,” {he} says, and turns the paper round. “She says that I am not to read it out. I am to hold it up.”"],
		["", "“Is it true that he says yes to everybody?” {he} asks. “Then one ought to think it over first.”"],
	],
	"sitter": [
		["@vizier.divan", "“He is a great man,” {he} says. “He never stops writing. I have watched him for two years, and he has not turned a page.”"],
		["@vizier.divan", "“I am next but four,” {he} says. “I have been next but four since the pears.”"],
		["", "“It is about a wall,” {he} says. “It has fallen down by now.”"],
		["", "“It is the benches,” {he} says. “One gets used to them. My grandson says that I have grown shorter.”"],
		["", "“One ties a knot at the new month,” {he} says. “I have brought a cord of my own. Theirs are too short.”"],
		["+EAT", "“Egg?” {he} asks. “One brings enough for two. One never knows.”"],
		["+WAY", "“I have to be there at half past eight,” {he} says. “Otherwise there will be somebody in my place, with fewer knots.”"],
	],
	"stonesitter": [
		["", "“The stone was my grandfather's,” {he} says. “He bought it for the view. Then they planted the tree.”"],
		["", "“I come every day,” {he} says. “It is paid for.”"],
		["", "“That man over there has been about to go in since the spring,” {he} says. “I bring him an apple.”"],
	],
	"stander": [
		["@court.stones", "{He} does not turn round. “If I look behind me I shall see how many there are,” {he} says."],
		["@court.stones h12-13", "“One may eat,” {he} says. “One may not sit.”"],
		["@court.stones", "“I know that back better than my brother's,” {he} says, and nods ahead."],
		["", "“It has settled itself in the meantime,” {he} says. “But I have got so far.”"],
		["", "“Nine since the new year,” {he} says. {He} means stones."],
	],
	"visitor": [
		["@court.fountain", "“It breathes,” {he} says. “Stand here. No, here. Now.”"],
		["@court.iwan", "“I only came in to cool my feet,” {he} whispers. “Why am I whispering?”"],
		["d2 h7-11", "“They have turned it off,” {he} says. “We walked up for that.”"],
		["", "“We had our wedding breakfast on that bench,” {he} says. “It was another tree then.”"],
		["", "“So that is where it goes,” {he} says, and looks at the fountain as one looks at somebody else's horse."],
	],
	"caller": [
		["@waiting.loggia", "“It was on the third stripe when I sat down,” {he} says, and nods at the wall. “I try to look at my boots.”"],
		["@waiting.felt", "“They have put me where it is warm,” {he} says. “I think that means that it will take some time.”"],
		["@waiting.tile", "“I have found the one that is wrong,” {he} says. “I shall not say which. It is all I have.”"],
		["@waiting.cabinet", "“Tea,” {he} says, and looks into the cup. “My brother says that when they give one tea it is not for today.”"],
		["@waiting.glass", "“When the red gets to that door they will call,” {he} says. “It got to it yesterday, too.”"],
		["", "“It says that I am expected,” {he} says, and unfolds the paper once more. “It does not say by whom.”"],
		["", "“The coat is my neighbour's,” {he} says. “He needs it back for the feast days.”"],
		["", "“Is it now?” {he} asks, and has already got up. “No? I only thought. You have a list in your hand.”"],
		["", "“Everybody here has been told to come early,” {he} says."],
	],
	"buyer": [
		["@street.counters", "“I do not want to buy it,” {he} says. “I want to know what it would cost if I did.”"],
		["@street.counters", "“He has gone in to ask,” {he} says. “He went in to ask yesterday as well.”"],
		["@street.benches", "“One pays at the first window and is given it at the last,” {he} says. “In between one sits here and changes one's mind.”"],
		["!Market", "“They are cheaper here than in the house,” {he} says. “It is the same onions.”"],
		["", "“My aunt wants a pound of the black tea and to be told that it is dear,” {he} says."],
		["", "“I have it from the one with the opals,” {he} says, “that nobody has bought one since the spring. He sounded glad.”"],
	],
	"pilgrim": [
		["@gate.wheel.w", "“Take hold,” {he} says, and goes on walking. “It is not heavy. It only looks as if it were.”"],
		["@gate.wheel.e", "“This one goes harder,” {he} says. “One gets used to it. You have to put your shoulder down.”"],
		["+EAT", "“It goes round without us,” {he} says, and nods towards the towers. “There is a river under it. We know that.”"],
		["h15-17", "“Thirty today,” {he} says. “My mother did forty. She had better shoes.”"],
		["", "“I have no business here,” {he} says. “I come for the wheels, and then I go home and cook.”"],
	],
	"gazer": [
		["@gate.view", "“There,” {he} says, and points. “No, left of the smoke. The blue door. We have left the washing out.”"],
		["@gate.kiosk", "“From here it looks as if they were all getting on with one another,” {he} says of the town."],
		["@gate.sofa", "“One comes up for the view,” {he} says, with {his} shoes off. “Then one has a look at it. Then one sits down.”"],
		["h15-17", "“We must be down before the lamps,” {he} says. “One more boat.”"],
		["", "“My mother was up here once,” {he} says. “She told it all her life. She said that it was bigger.”"],
	],
	"weeder": [
		["+WORK", "“It is only a weed because it has come by itself,” she says. “I pull it up. I say nothing to it.”"],
		["+WORK", "“They have made it in the shape of a year,” she says. “I am in the spring. My sister had the autumn, and her back went.”"],
		["@bowl.benches", "“From up here one cannot see what one has done,” she says. “That is why we eat up here.”"],
		["", "“The orange ones are the worst,” she says. “They look so much as if they belonged.”"],
		["", "“At home I have two pots on a sill,” she says, “and they are full of weeds.”"],
	],
	"tuner": [
		["+WORK", "{He} holds up a hand, and hears something out to the end. “Now,” {he} says."],
		["+WORK", "“Nobody plays them,” {he} says. “They go out of tune from being looked at.”"],
		["+WORK", "“The swords ring too, if one coughs,” {he} says. “That one is a little flat.”"],
		["", "“There is one in the household that I am not to touch,” {he} says. “It is a hair flat. It has been a hair flat for a hundred years. I lie awake.”"],
		["", "“By the time I have done the last, the first has gone,” {he} says. “It is a living.”"],
	],
	"child.town": [
		["@court.hop", "“Seven is water,” {he} says. “One may not breathe in seven.” {He} takes a breath to show me, and keeps it, and looks at me, and keeps it."],
		["@court.hop", "“You can have a go,” {he} says. “But you have to take off the hat.”"],
		["", "“We are playing,” {he} says. “Whoever moves is dead.” {He} looks at the people on the stones. “They are very good.”"],
		["", "“There are a thousand,” {he} says. “I have counted them. One has no number.”"],
	],
	"merchant": [
		["@wheel.tea", "“In the town it is two quds the cup, without the vine,” {he} says. “I have asked what the vine would cost. They thought that I was joking.”"],
		["!Market", "“Never buy before you have eaten,” {he} says, “and never let them see you eat.”"],
		["", "“What does your paper say about the carpets?” {he} asks. I do not answer. “As much as that,” {he} says."],
		["", "“The Golden Tears do not lend to the palace,” {he} says. “We let it pay later.”"],
	],
	"messenger": [
		["+WAY", "“They have only the one word for how fast,” {he} says, going by."],
		["", "“I run down, and I walk up,” {he} says. “I have been asked to do it the other way about.”"],
		["", "“It is sealed, so I do not know what is in it,” {he} says. “It is about the drains.”"],
	],
	"namekeeper": [
		["@gate.names", "“In or out?” {he} says, with the pen in the air. I say that I only want to look. {He} writes: in."],
		["", "“A name is a line, a cart is a stick and a child is a knot,” {he} says. “One learns to see quickly which it is.”"],
		["", "“They spell it out for me,” {he} says. “I write what I hear. When they come again I hear it better.”"],
	],
	"namekeeper.night": [
		["h21-5", "“After ten nobody comes,” {he} says. “I write that down as well.”"],
		["", "“The one who has the day has the better hand,” {he} says. “I have the better stories.”"],
	],
	"company": [
		["@court.company", "“We are paid by the week, and we keep our own count,” {he} says, and shows me the notches. “It has agreed with theirs every time. We are waiting for the trick.”"],
		["@walls", "“One sees the town from here, and the town sees one,” {he} says. “That is what they pay for.”"],
		["@gate", "“In the evening it goes dark from the lake end,” {he} says. “You stop noticing the ribs after a week.”"],
		["@mint", "“They have us guard the money that they pay us with,” {he} says. “It saves a walk.”"],
		["", "“At home they think that I am at a war,” {he} says. “I write that it is quiet.”"],
		["", "“The last house we served had one gate, and people came to it with ladders,” {he} says. “Here they come with cheese.”"],
	],
	# ------------------------------------------------------------------ on the steps up from the town, and in nobody's book
	"steps.porter": [
		["", "“Up to the porch,” {he} says. “There one of theirs takes it. I have never been further.”"],
		["", "“Three times a day,” {he} says. “Four when somebody is being married.”"],
		["", "“It is the going down that gets into the knees,” {he} says."],
	],
	"steps.porter:1 steps.porter:3": [
		["", "“The first cup is free,” {he} says, “and I am a new person every time.”"],
		["", "“My mother carried on these steps,” {he} says. “She said that one should look at the wall going up and at the lake coming down.”"],
	],
	"steps.old": [
		["", "“We come up as far as this,” {he} says. “Last year it was one higher.”"],
		["", "“From here one sees both our houses,” {he} says. “Mine is the one with the washing.”"],
		["", "“I have been up there,” {he} says. “Once, with a petition. It was about a wall. The wall has fallen down since, by itself.”"],
	],
	"steps.old:2": [
		["", "“This is the side with the sun,” {he} says. “They sit over there in the shade and tell each other that it is the better one.”"],
		["", "“He has a cough,” {he} says of nobody I can see. “So today I came up alone.”"],
	],
	"steps.child": [
		["", "“One has to land on a scale,” {he} says, “and not on a line, or it does not count.”"],
		["", "“I am on an errand,” {he} says, and shows me a coin. It is quite hot. {He} has had it in {his} hand for some time."],
	],
	"steps.tea": [
		["", "“The tea is on the other side,” {he} says. “I am only here for the water. There is a saucer.”"],
		["", "“They let that basin run dry for my fruit,” {he} says. “I had not asked. One morning it was dry.”"],
		["", "“Nine cups,” {he} says. “I have never needed ten. I have often needed nine.”"],
	],
	"steps.idle": [
		["", "“It goes quicker if one does not hurry it,” {he} says, and looks at the jar, which has been full for some time."],
		["", "“Somebody has to stand here,” {he} says, “or one would not hear anything.”"],
	],
	"steps.idle:1": [
		["", "“He said the fourth hour,” {he} says. “He did not say of which day. I ought to have asked.”"],
		["", "“The one with the brown sail is not him,” {he} says. “The one behind it is not him either.”"],
	],
	"steps.jar": [
		["", "“This was the short one,” {he} says, “until I joined it.”"],
		["", "“Up there they drink it first,” {he} says. “We get it with the news.”"],
		["", "“My mother stood at this spout,” {he} says. “Not here, exactly. Two places further back.”"],
	],
	"steps.jar:2 steps.jar:6": [
		["", "“One can also carry it home,” {he} says. “But then one would be at home.”"],
		["", "“They say that he looks at it every morning, from the top,” {he} says. “I wash my face in it. We are nearly acquainted.”"],
	],
	"steps.jar:5": [
		["", "“The seventh is the quick one,” {he} says. “I have told nobody.” {He} has told me."],
		["", "“I am holding a place,” {he} says, and does not say whose."],
	],
	# ------------------------------------------------------------------ in the streets under the wall (cd_lanes.gd), and in nobody's book either
	"town.shop": [
		["", "“Everything that goes up there goes past here,” {he} says. “It goes past.”"],
		["", "“The cloth of the awning is the fourth,” {he} says. “The stripe is the first. We cut it out and sew it on again.”"],
		["", "“People come to me for the change,” {he} says. “They have a coin from up there and want something that one can spend.”"],
	],
	"town.shop:1 town.shop:4": [
		["", "“A taste costs nothing,” {he} says. “I have customers who have been tasting since the spring.”"],
		["", "“I paint the front when they paint theirs,” {he} says. “One does not care to be the difference.”"],
	],
	"town.bench": [
		["", "“The bench came with the house,” {he} says. “I have sometimes thought that it was the other way round.”"],
		["", "“From here one sees who goes up and who comes down,” {he} says. “It is not always the same people.”"],
		["", "“We are waiting for nothing in particular,” {he} says, and makes room. “It may be a while.”"],
	],
	"town.bench:2 town.bench:5": [
		["", "“My daughter works up there,” {he} says. “She says that there are rooms. I ask what is in them, and she says, other rooms.”"],
		["", "“When their gong goes, my dog sits down,” {he} says. “I have no gong and no dog. It is the neighbour who tells me.”"],
	],
	"town.goer": [
		["", "“Down with the goods and up with the money,” {he} says. “I should prefer it the other way.”"],
		["", "“I count the silks,” {he} says. “By the white one I have forgotten what I went for.”"],
		["", "“One keeps to the side,” {he} says. “The middle is his. He has not been down since I was married.”"],
	],
	"town.goer:3 town.goer:8 town.goer:13": [
		["", "“To my sister with the pot,” {he} says, “and back with the lid. We have never managed both.”"],
		["", "“It is quicker by the stair,” {he} says, “and shorter by the lane, and I go by the shops.”"],
	],
	"town.sweep": [
		["", "“From the steps to the white silk,” {he} says. “By then there are leaves on the steps.”"],
		["", "“One finds things,” {he} says, and shows me a glass bead, two apricot stones, and half of a button."],
	],
	"town.sweep:1": [
		["", "“I begin at the lake end,” {he} says. “Somebody else begins at the other. I have seen the strokes.”"],
		["", "“It is their road, and my broom,” {he} says. “They offered me one. It had a tassel.”"],
	],
	"town.met": [
		["", "They stop talking when I come near. “It was about the weather,” {he} says."],
		["", "“One of us says four, and one says five,” {he} says. “I was there, and I say nothing.”"],
		["", "“Somebody has bought the blue house,” {he} says. “With money.”"],
	],
	"town.met:3 town.met:6": [
		["", "“I only came out for a moment,” {he} says. “That was before the shadow got to the third stone.”"],
		["", "“We were just going,” {he} says, and they all stay."],
	],
	"town.child": [
		["", "“I am the Sultan,” {he} says, and points at the other one. “That is the chair.”"],
		["", "“A chair must not laugh,” {he} says. “That is why it always has to be changed.”"],
	],
	"town.child:1": [
		["", "“I am the chair,” {he} says. “Tomorrow I am the Sultan. It is always tomorrow.”"],
		["", "“Real chairs are four people,” {he} says. “I am the front two.”"],
	],
	"town.eight": [
		["", "“Up on the one side, and down on the other,” {he} says. “It is the same eight. I go to make sure of it.”"],
		["", "“I belong to one of them,” {he} says. “One stays no longer there than at the rest. That is the exercise.”"],
	],
	"town.dyer": [
		["", "“Do not give me your hand,” {he} says. “It is meant kindly. The last one was green until the Feast.”"],
		["", "“Blue comes out of the vat yellow,” {he} says, “and turns while one looks at it. I have done this for thirty years, and I still look.”"],
		["", "“The first dip is the colour,” {he} says. “The second is the price.”"],
	],
	"town.dyer:1 town.dyer:3": [
		["", "“The white ones pay the same as the others,” {he} says. “I told them that theirs had only been in the water. They asked me for how long.”"],
		["", "“When it rains the whole street is ours,” {he} says, “as far as the lake.”"],
	],
	"town.tea": [
		["", "“The first cup is for sitting down,” {he} says, “and the second for what one came to say. The third is for getting up again. I charge for the second.”"],
		["", "“Some of them bring their sugar from up there,” {he} says. “In the sleeve. I look the other way. It is good sugar.”"],
		["", "“I do not count the cups,” {he} says. “One does not count one's relations.”"],
	],
	"town.guest": [
		["", "“I come here for the quiet,” {he} says to me, across four conversations."],
		["", "“We have settled it about the bridge,” {he} says. “We settle it every day.”"],
		["", "“I am only here until it gets cooler,” {he} says, and turns up {his} collar."],
	],
	"town.guest:2 town.guest:6 town.guest:8": [
		["", "“You are the one from the Pledges,” {he} says, and draws in {his} feet, so that I shall not see the shoes."],
		["", "“Sit on this side,” {he} says. “On the other they are talking about you.”"],
	],
	"town.ware": [
		["", "“All of it grew above your head,” {he} says. “You have walked under it.”"],
		["", "“That one has a spot,” {he} says, before I have seen it. “The ones with a spot are the sweet ones. The others go up there.”"],
		["", "“Four for one,” {he} says, “and five if one does not ask.”"],
	],
	"town.ware:2": [
		["", "“My neighbour's are just as good,” {he} says. “She is my sister. She will tell you the same of mine, and in the evening we carry it all home again.”"],
		["", "“The orange ones are for looking at,” {he} says. “I put them in front, and people buy the onions.”"],
	],
	"town.garden": [
		["", "“The water comes past me before it gets to them,” {he} says. “I do not say anything by that. I mention it.”"],
		["", "“My father carried the earth up here in a basket,” {he} says. “Every winter a little of it goes down again, and every spring so do I.”"],
		["", "“This wall is ours, and that one is my uncle's,” {he} says. “One sees where he stopped.”"],
	],
	"town.garden:2": [
		["", "“Up there they have gardens in which nothing is ever pulled out,” {he} says. “I should like to see that. I should bring a sack.”"],
		["", "“One counts the steps only with a full can,” {he} says. “Empty, I have never noticed that there were any.”"],
	],
	"town.stroll": [
		["", "“We always go round by the left,” {he} says. “Once we went round by the right, and it was the same.”"],
		["", "“My mother was asked for her hand on that bridge,” {he} says. “Or on the one across from it. She says this one. He said the other. They were both sure of it for forty years.”"],
		["", "“One comes in here to get lost,” {he} says, “and there is nothing in the whole town in which it is harder.”"],
	],
	"town.stroll:2 town.stroll:3": [
		["", "“If one stands down there by the last pool one has the palace at one's feet,” {he} says. “It is very good for one, once a week.”"],
		["", "“The one with the four trees is our lotus,” {he} says. “Those in the gardens are only lotuses.”"],
	],
	"town.stroll:6 town.stroll:10 town.stroll:13": [
		["", "“I have got as far as the seventh chapter,” {he} says. “She has forgiven him twice, and he has not done it yet.”"],
		["", "“It is a sad book,” {he} says. “That is why I read it here, with the water making so much of itself.”"],
	],
	"town.lawn": [
		["", "“If I pull up a weed here I have to pull one up there, and there, and there,” {he} says. “And if I leave one standing it is the same.”"],
		["", "“The fourth quarter is always the best,” {he} says. “By then one knows how it goes. I say nothing about it.”"],
		["", "“Somebody has left a hat here,” {he} says. “I ought to take it away. Or find three more.”"],
	],
	"town.bower": [
		["", "“I have lost eleven games today,” {he} says. “The twelfth I shall win, because he has to go home.”"],
		["", "“Sit down where there is a cushion,” {he} says. “If there is none, sit down all the same, and somebody will give you theirs.”"],
	],
	"town.bower:2 town.bower:3 town.bower:4": [
		["", "“Whatever one says in here, the water has said something too,” {he} says. “So one can say it.”"],
		["", "“It has no walls because it was meant for a rainy day,” {he} says. “Somebody will be able to explain that to you.”"],
	],
	"town.story": [
		["", "“… and so the seventh door was shut as well,” {he} says, and looks round at them. “Do sit down. He does not find it out until the ninth.”"],
		["", "“I tell it a little differently every day,” {he} says. “The children notice at once. They never say so before the end.”"],
	],
	"town.hark": [
		["", "“Ssh,” {he} says."],
		["", "“He is at the door with the beetle,” {he} says. “Yesterday it was a dog.”"],
	],
	"town.hark:2 town.hark:3 town.hark:4": [
		["", "“I only sat down to tie my shoe,” {he} says. “That was in the spring.”"],
		["", "“He stops every evening at the eleventh door,” {he} says. “So everybody here knows what is behind eleven of them.”"],
	],
}

## what anybody may say, when there is nothing of their own left
const ALL := [
	["@steps h4-13", "“Left,” {he} says. “I always go left. On the way down as well, so that it comes out even.”"],
	["@steps", "“It used to go straight up,” {he} says. “People arrived in a temper. Then a Sultan had to come home on foot, once.”"],
	["@steps", "“One counts them for the first year,” {he} says. “It is another number going down.”"],
	["@steps h13-24", "“The third seat,” {he} says. “The first two are for people from out of town.”"],
	["@steps", "“There were two of us who met here every morning for eleven years,” {he} says. “I go right, and she goes left. We have been married for nine of them.”"],
	["@steps", "“If one of the mouths is dry, that is the fifth,” {he} says. “And if it is the fifth it is a pigeon.”"],
	["@spine", "“They are painted for the room behind them,” {he} says of the doors. “So one knows where one is going. Where one has been one is expected to remember.”"],
	["", "“You can tell by the door which of us it was,” {he} says. “I am the one who lets it go.”"],
	["+CARRY", "“{What},” {he} says. “Mind your coat.”"],
	["+WAY -+REST", "“I am wanted in {to},” {he} says, and goes round me on the right, as they all do."],
	["+WAY -+REST", "“{To},” {he} says. “If you are going there too, go ahead of me. Then we can both say that we were not late.”"],
	["!Song", "{He} is singing, and shakes {his} head at me kindly."],
	["d0 h6-10", "“Go and see the petitions,” {he} says. “It is the one day on which he does anything before noon.”"],
	["d1", "“Everything smells of soap today,” {he} says. “Tomorrow it is the people.”"],
	["d2 h7-12", "“They have turned off the water,” {he} says. “Now one hears everybody talking.”"],
	["d3 h6-17", "“There are presents this morning,” {he} says. “Last time it was a clock that played. It is in the sea now, I believe.”"],
	["d4 h6-17", "“Pay is called out today,” {he} says. “Everybody is very polite until about five.”"],
	["d5 h9-19", "“It is the Feast tonight,” {he} says. “If you do not see it you will hear it.”"],
	["d6 h7-12", "“They are singing it whole this morning,” {he} says. “There is room at the back, and one is not asked whether one knows the words.”"],
	["+EAT", "“Have you had yours?” {he} asks, and moves the bread nearer to me."],
	["+EAT", "“Sit down,” {he} says. “Standing people make the soup cold.”"],
	["", "“What am I down as?” {he} asks. I say that people are not on the form. {He} is not sure whether to be pleased."],
	["", "{He} asks me in a low voice what one would get for a ring. I look at it. I say that {he} should keep it on."],
	["", "“They say that you are writing it all down,” {he} says. “Is there something the matter?”"],
	["", "“You looked at my shoes,” {he} says. I say that it is a habit. “They were my brother's,” {he} says."],
	["", "“My aunt has been to your house,” {he} says, “with the blue bowls. She has them back.” I remember the bowls."],
	["", "“Is it true that you can tell with your teeth?” {he} asks, and feels in {his} pocket for something."],
	["", "“If you see the cat with one ear,” {he} says, “she has been fed.”"],
	["", "“The left eye of the gate goes round slower than the right one,” {he} says. “I have told three people.”"],
	["", "“I was going to say something to you yesterday,” {he} says, “and then I forgot what, and now you are here.”"],
	["", "“It is warmer on that side,” {he} says, and makes room."],
	["", "“You will want to know what the roof costs,” {he} says. “Everybody does. Ask when it is raining.”"],
]


# ------------------------------------------------------------------------------------------------- which of them
var _said := {}          # words -> the count of talks at which they were said
var _n := 0


static func lines_of(line: String, k: int) -> Array:
	var one := "%s:%d" % [line, k]
	if SAY.has(one):
		return SAY[one]
	if SAY.has(line):
		return SAY[line]
	for q: String in SAY:
		if q.contains(" ") and line in q.split(" "):
			return SAY[q]
	return []


## f: {place, act, way, carry, day, hour, affairs: [names], flags: Dictionary}
static func holds(when: String, f: Dictionary) -> bool:
	if when == "":
		return true
	var days: Array = []
	for t: String in when.split(" ", false):
		var no := t.begins_with("-")
		var w := t.trim_prefix("-")
		var yes := false
		match w[0]:
			"!":
				for a: String in f.get("affairs", []):
					yes = yes or a.contains(w.substr(1))
			"@":
				yes = str(f.get("place", "")).begins_with(w.substr(1))
			"+":
				yes = _doing(w.substr(1), f)
			"d":
				days.append(int(w.substr(1)))
				continue
			"h":
				var a := float(w.substr(1).get_slice("-", 0))
				var b := float(w.substr(1).get_slice("-", 1))
				var h: float = f.get("hour", 12.0)
				yes = h >= a and h < b if a <= b else h >= a or h < b
			"f":
				yes = bool((f.get("flags", {}) as Dictionary).get(w.substr(2), false))
		if yes == no:
			return false
	return days.is_empty() or int(f.get("day", 0)) in days


static func _doing(w: String, f: Dictionary) -> bool:
	var act := str(f.get("act", ""))
	match w:
		"WAY":
			return bool(f.get("way", false))
		"CARRY":
			return str(f.get("carry", "")) != ""
		"WORK":
			return act in ["WORK", "DUTY", "FETCH", "DELIVER"]
		"EAT":
			return act in ["EAT", "PACK", "SIT"] and not bool(f.get("way", false))
		"REST":
			return act in ["FREE", "REST", "HOME", "SLEEP"]
	return act == w


## what this one says now: c = {line, k, sex}, f as above, to = the name of the room they are going to
func say(c: Dictionary, f: Dictionary, to := "") -> String:
	_n += 1
	var best := ""
	for l: Array in [lines_of(str(c["line"]), int(c["k"])), ALL]:
		for q: Array in l:
			var when := str(q[0])
			if _said.has(q[1]) or not holds(when, f) or (to == "" and str(q[1]).contains("{to}")) or (to == "" and str(q[1]).contains("{To}")):
				continue
			best = str(q[1])
			break
		if best != "":
			break
	if best == "":      # (all of it said: what was said longest ago)
		var ago := 1 << 30
		for q: Array in lines_of(str(c["line"]), int(c["k"])) + ALL:
			if holds(str(q[0]), f) and not (to == "" and str(q[1]).to_lower().contains("{to}")) and int(_said.get(q[1], 0)) < ago:
				ago = int(_said.get(q[1], 0))
				best = str(q[1])
	_said[best] = _n
	return fill(best, str(c.get("sex", "f")), to, str(f.get("carry", "")))


static func fill(t: String, sex: String, to := "", what := "") -> String:
	var m := sex == "m"
	return t.format({"he": "he" if m else "she", "He": "He" if m else "She", "him": "him" if m else "her", "his": "his" if m else "her", "His": "His" if m else "Her",
		"to": to, "To": to.left(1).to_upper() + to.substr(1), "what": what, "What": what.left(1).to_upper() + what.substr(1)})
