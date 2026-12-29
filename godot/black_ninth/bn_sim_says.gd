extends RefCounted
## WHO THEY ARE WHEN ONE SPEAKS TO THEM (PLAN.md, sections 6 and 7): each rank and each kind of visitor, by what they are doing, by the hour and by the day of the
## week; and what they say instead once they know something about whoever is asking (`known`: the flags of the host). The house's voice: short, dry, nothing is
## explained, and nobody is cruel. Nobody who lives here says who the old man with the broom is. On Sa'arḍē nobody says anything.
##
## describe(sim, c) -> [who, what]; known(sim, c, host) -> what they say now that they know, or "" ; ask(sim, c) -> what they say when one stands in their way.
## {He} {he} {his} {him} are the speaker's. All of it is *proposed*.

const Deal := preload("res://black_ninth/bn_sim_deal.gd")
const DIPS := {"bf11_novice_two": "two dips", "bf11_novice": "four dips", "bf11_novice_six": "six dips"}
const NTH := ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth"]

const TITLES := {
	"purse": "The Purse · in silk", "tongue": "The Tongue · in silk", "hand": "The Hand · in silk", "keeper": "The Keeper of the Left-hand Book · in ink to the wrist", "maskmaker": "%s · who makes the faces", "dyer": "%s · the dyer",
	"cook": "%s · the cook", "cooksman": "%s · the cook's man", "smith": "%s · the smith", "smithsman": "%s · the smith's man", "host": "%s · the host of the Charity", "drover": "%s · with six mules of barley", "pilgrim": "%s · a pilgrim"}
const CAPTIVE := ["a locksmith, of Gihon", "waiting for a move", "thinking about a move", "a farmer of taxes", "the master of a caravan of forty", "a surveyor of the passes"]
const STRANGER := ["who digs where the Ancients were", "a camel driver, without a camel", "who sells edges", "a broker", "lately of a mine", "a farmer of taxes, on his day off", "who burns charcoal", "who changes money"]
const UNDYED := ["with the mules", "with the mules", "with the mules", "at the water", "at the water", "at the fire", "at the fire", "with a broom", "awake", "awake", "who hums", "who hums"]

## [role, or role and where (the beginning of a spot's name), or role and what is done] -> what is said. The first that fits is taken: day, spot, act, role
const LINES := {
	# ---- the undyed
	"undyed.feed": ["“They are mules,” {he} says. “They do not mind who wins.”", "“The grey one bites,” {he} says. “Only people who have been told.”"],
	"undyed.dung": ["“It is eighty cakes to a stack,” {he} says. “I have been asked to think about it. I think about it.”"],
	"undyed.groom": ["“He came with a caravan,” {he} says, and goes on brushing. “He is the only one of them who stayed on.”"],
	"undyed.tack": ["“This one has a name in it,” {he} says, and turns the strap over so that one does not have to read it."],
	"undyed.sweep": ["“There are nine brooms,” {he} says. “This is the eighth.”", "“It was clean before I came,” {he} says. “It is a matter of who has done it.”"],
	"undyed.up.sweep": ["“It snows,” {he} says. “I sweep. We have been at it since the autumn.”"],
	"undyed.q.stoker": ["“It wants another cake,” {he} says to the fire, and does not look round."],
	"undyed.q.fold": ["“Sixty-four blankets,” {he} says. “Nobody has ever told me which is mine. I fold them all as if.”"],
	"undyed.lamps": ["“Eight,” {he} says, and shows me the match. “I do not do the other one.”"],
	"undyed.juniper": ["{He} waves the smoke at the gate, then at the road, and then, after thinking about it, at me."],
	"undyed.larch": ["“One does not cut it,” {he} says. “One stands here, and it knows.”"],
	"undyed.mast": ["“The rope is new,” {he} says. “The flag is not. Nobody has said what it was the flag of.”"],
	"undyed.trough": ["“It freezes every night,” {he} says, “and every morning I am surprised.”"],
	"undyed.wheel.oil": ["“It has to be quiet enough to creak properly,” {he} says."],
	"undyed.q.watch": ["“I am awake,” {he} says. “If anybody asks: I was awake.”", "“Fifty-seven, fifty-eight,” {he} says, and I have cost {him} the row."],
	"undyed.hum": ["{He} hums. {He} holds up one finger: when this breath is over {he} will answer. It is a very long breath.", "“You can feel it in the stool,” {he} says, between two hums. “That is how one knows that it has turned over.”"],
	"undyed.play": ["“They are out,” {he} says. “Until it is light on *Ṭyūsḍē* it is our yard. Do you throw?”", "“You are standing on the river,” {he} says."],
	"undyed.HAUL": ["“It is water,” {he} says. “It was down there, and it is wanted up here. That is all that is wrong with it.”", "“Two hands,” {he} says, over the top of it. “They told me that it would be a sword.”"],
	"undyed.TALK": ["“We sleep over the mules,” {he} says. “It is warm, and they do not snore. Two of us do.”", "“Eight months,” {he} says. “I have been laughed at by everybody. They are very thorough here.”"],
	"undyed.MARCH": ["“They are only horses,” {he} says. “Whose horses is another matter.”"],
	"undyed.EAT": ["{He} points to the pot with {his} chin. It is the whole of the conversation."],
	"undyed.WASH": ["“It does not come off,” {he} says. “I have not got any on yet. I am practising.”"],
	"undyed": ["“I came for the winter,” {he} says. “I did not ask which.”", "{He} moves {his} bucket to the other side, to be polite."],
	# ---- the novices
	"novice.clerk": ["“Name,” {he} says, and does not look up. “Or any name.”", "“In,” {he} says, and writes it. “They all go in. It is the other page that is short.”", "“I am only here for an hour,” {he} says. There is a cushion, and a shelf, and a bed within reach."],
	"novice.u.dyer": ["{He} holds up both arms. They are black to the elbow, and {he} is very pleased with them."],
	"novice.u.wait": ["“It is my third,” {he} says. “They say that one does not feel it until the fourth.”", "“I was told not to wear anything that I like,” {he} says."],
	"novice.u.rope": ["“When he shouts I pull,” {he} says. “He has never told me what it is that he shouts.”"],
	"novice.u.striker": ["“Again,” says the smith. {He} hits it again."],
	"novice.u.tally": ["“It is not a lesson,” {he} says. “It only looks like one, because nobody is allowed to talk.”"],
	"novice.u.lane": ["“This lane goes nowhere,” {he} says. “I have to keep it clear.”"],
	"novice.u.supper": ["“They get what we get,” {he} says. “They complain more. I think that it is good for them.”"],
	"novice.wheel": ["“It goes against the hand,” {he} says. “One gets used to it. Then one goes home, and everything is the wrong way round.”"],
	"novice.turn": ["Eight of them go round with their left hands to it, and nobody treads on anybody."],
	"novice.read": ["“It is a very good forgery,” {he} says. “I have been told to find out what is wrong with it. I think that it is the date. I hope so.”"],
	"novice.c.windlass": ["“Eight turns up,” {he} says, “and then one lets go. I like the second part.”"],
	"novice.lamps": ["“A thousand and eight,” {he} says. “I make it a thousand and seven. One is told to go round again.”"],
	"novice.kora.oil": ["“One spoon to a lamp,” {he} says. “The faces like it. They look more awake.”"],
	"novice.s4": ["“That one is for sleeping,” {he} says, “and that one is for tea. I have been asked to be careful about the difference.”"],
	"novice.s5": ["“It is the sleeve that gives one away,” {he} says, with {his} mouth full of pins."],
	"novice.d.form": ["{He} is copying the shadow in front of {him}, a beat late, and does not stop for me."],
	"novice.d.post": ["“It hits back,” {he} says. “One gets to know it.”", "“This one is called the tax farmer,” {he} says, and does it again."],
	"novice.d.rope": ["{He} is halfway up a rope. {He} has been halfway up for some time."],
	"novice.d.sand": ["“One jumps,” {he} says. “The sand does the rest. The sand is very experienced.”"],
	"novice.d.spar": ["“It is only a stick,” {he} says. “I have been told that it is only a stick by everybody who has ever hit me with one.”"],
	"novice.c.queue": ["“One does not look down,” {he} says. {He} is looking down.", "“I have been through it four times,” {he} says. “Not all the way.”", "“They say that the bell is the worst,” {he} says. “They say it at every one of them.”"],
	"novice.drum": ["“Eight,” {he} says. “I count them out loud, inside.”"],
	"novice.sell": ["“It was somebody's,” {he} says. “It is a good one. Try it on.”"],
	"novice.PAGE": ["“It is barley,” {he} says. “It is always barley. In silk they have another word for it.”", "“If I spill it I have to go back,” {he} says. “It is a hundred and forty steps. Please.”"],
	"novice.HAUL": ["“It is tea,” {he} says, “and I have not seen it, and neither have you.”", "“Down there, on the left,” {he} says, from under it. “And then up again for the next one. They say that it is for the legs.”"],
	"novice.SING": ["The whole row breathes in at once. It is not the moment."],
	"novice.TRAIN": ["“Again,” somebody says from behind {him}, and {he} does it again."],
	"novice.WATCH": ["“He will go off at the ones that turn,” {he} says. “Everybody goes off at the ones that turn.”", "“I have put a belt on him,” {he} says. “It is not my belt.”"],
	"novice.TALK": ["“They count us lying down,” {he} says. “One holds still for it. It seems only fair.”", "“I told my mother that it was the other one,” {he} says. “The one with the eight colours. In a way it is.”", "“It is not that it is hard,” {he} says. “It is that they are all so *polite*.”"],
	"novice.BUY": ["“I had one just like it,” {he} says. “It is mine,” {he} says."],
	"novice.EAT": ["“If one leaves the bowl for a moment,” {he} says, with an arm round it, “somebody finishes it. It is a lesson. I forget in what.”"],
	"novice.RATION": ["{He} holds out a bowl, and a small bag, and looks at neither."],
	"novice.WASH": ["“It is snow until about a minute ago,” {he} says."],
	"novice": ["“I am not supposed to know,” {he} says. “And I do not.” {He} thinks about it. “I really do not.”", "“Ask me next year,” {he} says. “I shall be a different colour.”"],
	# ---- the wardens nobody paid
	"ronin.bar": ["“The Sixth,” {he} says. “It is not a toll. A toll goes to somebody.”", "“A pilgrim pays in bread,” {he} says. “We round it down. We are not animals.”"],
	"ronin.gate": ["“Hands,” {he} says. I show them. “The other side.” I show it. “Thank you,” {he} says, as if I had given {him} something."],
	"ronin.fore": ["“They all look up at the eight,” {he} says. “Then they look for the ninth. Then they look at me.”"],
	"ronin.st.": ["“That way is down,” {he} says. “This way is up. I have not been asked anything harder since the thaw.”"],
	"ronin.up.": ["“From here one can see whoever is coming,” {he} says. “And whoever is coming can see that one can.”"],
	"ronin.porch": ["“Bow, if you like,” {he} says. “It is not for the god. It is a low door.”"],
	"ronin.drill": ["“Strongbow taught me this,” {he} says. “Strongbow has not paid me for it yet.”"],
	"ronin.tack": ["“It is a captain's bridle,” {he} says. “It is instead of a month.”"],
	"ronin.mend": ["“Uniform,” {he} says, and bites the thread. “One more dip, and nobody can say of what.”"],
	"ronin.groom": ["“He knows eleven words,” {he} says, about the horse. “Ten of them are *wait*.”"],
	"ronin.d.bay": ["“They are only borrowed,” {he} says, about the hooks. “I mean the arms. The hooks are ours.”"],
	"ronin.d.grind": ["“It was sharp already,” {he} says. “I like the noise.”"],
	"ronin.horse": ["“Stand,” {he} says, to one of us."],
	"ronin.DICE": ["“Sit,” they say. “We play for what we are owed.”", "“I won eight months on *Vensḍē*,” {he} says. “I have nineteen now. I am the richest man on this side.”"],
	"ronin.TALK": ["“I was on the gate at Strongbow,” {he} says. “I let in four tax farmers and a goat. The goat had papers.”", "“We have kept a room for the paymaster,” {he} says. “He has only to come.”", "“They sent the uniforms,” {he} says. “Every spring. They have never once missed the uniforms.”"],
	"ronin.REST": ["“It is out of the paymaster's office,” {he} says, about the stove. “It was the only warm thing in it.”"],
	"ronin.BUY": ["“He wants forty for it,” {he} says. “I stood next to him when he got it for nothing.”"],
	"ronin.WATCH": ["“I went over it once,” {he} says. “I had been told that it was a bridge.”"],
	"ronin.EAT": ["“It is hot,” {he} says. “I was a warden eleven years, and it was never hot.”"],
	"ronin.WASH": ["“Mind the stove,” {he} says. “It has a temper. It used to belong to a colonel.”"],
	"ronin.night": ["“Whoever comes now is known here, or lost,” {he} says, and holds the lamp up to see which.", "“It is quiet,” {he} says. “I do not mean that anything is wrong. I only like to say it.”"],
	"ronin": ["“I keep the road,” {he} says. “I kept it before, too. The road has not noticed.”", "“Do I look as if I had been paid?” {he} says."],
	# ---- the sworn
	"sworn.s3.guard": ["“You are standing on a board that knows me,” {he} says. “It does not know you.”"],
	"sworn.count": ["“Four hundred and six,” {he} says. “Now I have said it, and I can begin again.”", "“If it comes out right the first time,” {he} says, “one counts it a third time.”"],
	"sworn.forge": ["“It is his signature,” {he} says. “He has not written it yet.”", "“One has to spell it as badly as he does,” {he} says. “That is what takes the years.”"],
	"sworn.read": ["“There are two of these,” {he} says. “The other one is at Erewhon. It is a very good copy of ours.”"],
	"sworn.poles": ["{He} is under the stair with a pole across {his} knees, and lays a finger on {his} mouth, and points up, at somebody's feet."],
	"sworn.pledge": ["“Whoever leaves something comes back for it,” {he} says. “We have eleven years of somethings.”"],
	"sworn.kora": ["“Round to the left,” {he} says. “If you meet somebody who goes round to the right, it is a pilgrim. Let him.”"],
	"sworn.s5": ["“That one is me,” {he} says, about the third glass. “The others are only very good.”"],
	"sworn.d.": ["“He hit me first,” {he} says. “It was his turn.”"],
	"sworn.scale.pole": ["{He} pushes the ring along with a pole, and says a number, and the number is written down. Nobody has said what of."],
	"sworn.scale.book": ["“Five parts go out again,” {he} says, writing. “One stays. It is a small part. It adds up.”"],
	"sworn.c.book": ["“Nobody has ever bet on all of them,” {he} says, and holds the pencil ready."],
	"sworn.TALK": ["“We share the beds, the night and the day of us,” {he} says. “I have never met the man who has mine. He is tidy.”", "“There were nine of us who started,” {he} says. “The ninth is a very good baker.”"],
	"sworn.EAT": ["“The ink gets into it,” {he} says. “One stops noticing at about the fifth dip.”"],
	"sworn.WATCH": ["“I hold the record,” {he} says. “I do not say for what.”"],
	"sworn.BUY": ["“It is a fair price,” {he} says, “for a thing with my own seal on it.”"],
	"sworn": ["“Eight,” {he} says, and turns up the hem to show me. There is a thread of each.", "“One gives up the name,” {he} says. “It is a relief. It was very long.”"],
	# ---- the twelve
	"shadow.d.bow": ["The string has gone already. {He} is listening for where."],
	"shadow.d.rope": ["{He} is at the top of a rope with {his} hands folded. There does not seem to be anything holding {him}."],
	"shadow.steps": ["There is nobody on the steps. There are only the steps, and a place on them that one goes round."],
	"shadow.kora": ["Somebody goes round in front of me, the whole way. When I stop, there is one more face on the wall."],
	"shadow.s6": ["“You looked up,” somebody says. “They never look up.”", "A finger goes to a veil. Then there is no finger, and there may not have been a veil."],
	"shadow.mat": ["Twelve heads go down at once. I had counted ten."],
	"shadow.WATCH": ["“That one breathes,” says somebody at my shoulder, about whoever is on the beam. It is not meant as praise."],
	"shadow": ["There is nobody there. {He} is very good at it.", "“No,” {he} says. It is not clear to what."],
	# ---- in silk
	"purse.u.purse": ["“Five parts go out again,” says the Purse. “One stays. We are not greedy. We are exact.”"],
	"purse.scale": ["“It is heavier than he said,” says the Purse. “It is always heavier. They do not like to seem proud.”"],
	"purse.nobody": ["“I am not here,” says the Purse. “They are not here either. We have agreed on a price.”"],
	"purse.sell": ["“It is a very small piece of wood,” says the Purse. “It is the other half that is expensive.”"],
	"purse": ["“People think that it is about gold,” says the Purse. “It is about who knows how much.”", "“Stand still,” says the Purse. The abacus goes twice. “Thank you. You may move.”"],
	"tongue.s5.glass": ["“Walk to me,” says the Tongue. I do. “No,” says the Tongue. “That was *you*.”"],
	"tongue.s4": ["“He is telling the truth,” says the Tongue, about somebody behind the paper. “It is the first time. He does it rather well.”"],
	"tongue": ["“And who are you today?” asks the Tongue, and seems disappointed that I am the same.", "“One listens to the hands,” says the Tongue. “The mouth has had lessons.”"],
	"hand.WORK": ["“People bring me names,” she says. “I ask them to sleep on it. Most of them do. It is the cheapest thing I sell.”"],
	"hand": ["She looks at my hands first, and then at me, and does not say which it was that she had expected.", "“It is hardly ever necessary,” she says. “That is why it costs so much.”"],
	# ---- the old man with the broom. Nobody says who he is, and neither does he
	"abbot.fore": ["“Mind the wet step,” he says. “Somebody has been sweeping.”", "“It is a long way up,” he says, “and then it is a long way down. People only ever ask me about the first one.”"],
	"abbot.yard": ["“From the left to the right,” he says. “In this house.”"],
	"abbot.kora": ["“It blows back,” he says. “One should not blame the wind. It has only the one job.”"],
	"abbot.wheel": ["“One sees it better from farther away,” he says. “It is the same with most people.”"],
	"abbot.larch": ["“It drops them when it likes,” he says, about the needles. “I have asked.”"],
	"abbot.sweep": ["“They walk on it all day,” he says. “I should be out of work if they flew. They are getting better at it, too.”"],
	"abbot.d.": ["“They will be sore tomorrow,” he says, and sweeps the sand level. “It is how one knows that it was them.”"],
	"abbot.u.": ["“It is quieter down here,” he says. “It listens better than they do upstairs.”"],
	"abbot.q.": ["He goes along the holes with the broom under his arm, and pulls up a blanket here and there with one finger."],
	"abbot.s8": ["“It is only white,” he says. “People see all sorts of things in it.”"],
	"abbot.c.": ["“I never bet,” he says. “It would not be fair to somebody.”"],
	"abbot.eat": ["“She is generous with the salt,” he says. “One eats it all the same. She counts the bowls.”"],
	"abbot.masked": ["“Go on,” says the mask. “You were about to say something.”", "The mask looks at me. It has been looking for some time. It is a great deal more patient than a face."],
	"abbot.round": ["He goes round the table with his left hand on the edge of it, and does not look up. That is the {nth} time. I find that I am counting."],
	"abbot.s9.win": ["“It is too far to see who it is,” says the old man, at the window. “One gets to know them by the walk.”"],
	"abbot.SLEEP": ["An old man, asleep on a novice's pallet, with one hand on a broom. The window is open."],
	"abbot": ["“They ask me the way,” he says. “I tell them. It makes no difference; they all come out in the same place.”", "“I have been here longer than the door,” he says. He thinks about it. “It is a newer door.”"],
	# ---- the one who writes it down
	"keeper.READ": ["“They have been asked to improve it,” she says, about the page. “I have been asked to remember what was there.”"],
	"keeper.EAT": ["“It is entered as a bowl,” she says. “It is a cup with a wide opinion of itself.”"],
	"keeper": ["“The chain is not locked,” she says. “I looked, in the third year.”", "“I write down what I am told,” she says, “and underneath I write down what happened. It is a thick book.”", "“I have been asked who he is,” she says. “I wrote down who asked.”"],
	# ---- those with a trade
	"maskmaker.PRAY": ["“I visit them,” {he} says. “They do not remember me.”"],
	"maskmaker": ["“They all want to look like somebody who is not afraid,” {he} says. “I put it in the eyebrows.”", "“Hold still,” {he} says, and looks at me along a thumb. “No. It has been done.”"],
	"dyer.u.board": ["{He} runs a finger down a list of names. “Two dips a year,” {he} says. “Nobody believes me. They think that it comes off.”"],
	"dyer": ["“Eight colours,” {he} says, and shows me one pair of hands. “It is all they come to.”", "“Do not lean over it,” {he} says. “I have to write to somebody every time.”"],
	"cook.feast": ["“There is meat in it,” she says. “Do not tell them. I want to see who notices.”"],
	"cook": ["“Do you think that I have two hands?” she says. She has four spoons in them.", "“A hundred and eighteen,” she says, “and whoever you are.”", "“A brick on *Sanḍē* and a brick on *Vensḍē*,” she says. “I enter both. Somebody in this house has to steal honestly.”"],
	"cooksman": ["“She has two,” {he} says. “I have counted. Do not tell her.”", "“I was a poisoner,” {he} says. “I could not stand the hours.”"],
	"smith": ["“Whichever way it falls, that is how it is meant to fall,” {he} says, and throws one down to show me. We both step round it.", "“It was a plough,” {he} says. “It has not been told yet.”"],
	"smithsman": ["“He talks to the iron,” {he} says. “I am the one who gets the answers.”"],
	"host.WORK": ["“Do you take salt?” he asks. It goes into the book, what one says."],
	"host": ["“They are all paid for but one,” he says. “He is the only one who says thank you.”", "“Nobody has ever run away,” he says. “One did, and came back. He had left his cushion.”"],
	# ---- those who are waiting for somebody to pay
	"captive0": ["“It is the fourth one,” he says, and blows the dust out of it. “I made the first three too easy.”"],
	"captive1": ["“It is his move,” he says, with his eyes on the wall."],
	"captive2": ["“It is my move,” he says, through the wall. “Tell him that I know.”"],
	"captive3": ["“Four thousand and twelve,” he says. Then he looks at me, and it is no longer four thousand and anything."],
	"captive4": ["“They write that they are saving up,” he says. “I have told them that there is no hurry. Is it still snowing in the pass?”"],
	"captive4.gate": ["“It has snowed in the pass,” he says. “It always has,” says his brother. They are both very much moved."],
	"captive5": ["“Where did you come in?” they ask, and draw it. “And how many steps?” They draw those as well."],
	# ---- the ones with the mules, on Manḍē night
	"smuggler0.s4": ["“There is a guard on every bridge on the pilgrims' road,” {he} says, and holds out the cup. “I know the names of all their children.”"],
	"smuggler0": ["“We are not here,” {he} says. “Have you seen a light? No. There, you see. There was no light.”"],
	"smuggler.HAUL": ["“It says soap on it,” {he} says. “It is not very good soap.”"],
	"smuggler.up": ["“If anybody asks, it is tea,” {he} says. “If nobody asks it is also tea.”", "“She has felt on her feet,” {he} says, about the mule. “So have I. It is very warm. I recommend it.”"],
	"smuggler.down": ["“We have never seen this house,” {he} says. “It is a fine house.”"],
	"smuggler": ["“Gone before it is light,” {he} says, and throws a four. “That is the whole of the trade. The rest is feeding mules.”", "“What is under the cloth is not under the cloth,” {he} says."],
	"fence0": ["“I do not buy stolen goods,” {he} says. “I buy goods. It is quite a different price.”"],
	"fence": ["“He will say that it is worth nothing,” {he} says. “Then he will want all of it.”"],
	"spy0": ["“I was never here,” she says, behind the veil, “and I have never been so cold.”", "Somebody has taught her to walk like somebody else. She does it so well that one wonders who."],
	"spy1": ["“They weigh the coins twice a day,” {he} says. “They have never once weighed the clerks.”"],
	# ---- the market
	"stranger0": ["“It is out of the ground,” {he} says. “It was the Ancients'. It does not do anything any more, and that is why you can afford it.”"],
	"stranger1": ["“I set out with six camels,” {he} says. “I say six. You will hear seven.”"],
	"stranger2": ["“For bread,” {he} says. {He} has sold nine this morning, and I have not seen any bread."],
	"stranger3": ["{He} holds up three fingers, and folds one of them down. It is the price. It is also the conversation."],
	"stranger4": ["“Four years,” {he} says. “This is what was stuck to my boots when I left. I left quite quickly.”"],
	"stranger5": ["“I am only looking,” {he} says. {He} has brought {his} own scales."],
	"stranger6": ["“It is black when it comes out,” {he} says. “They like that, here.”"],
	"stranger7": ["“Quds,” {he} says, “or talents, or promises? For promises I give a third.”"],
	"drover": ["“It was going to Strongwall,” {he} says, about the barley. “Strongwall was going to pay in the spring.”"],
	"bashi0.ch.": ["“You are thinner,” he says, through the bars. “I am not,” says his brother. They go on like this until it is time."],
	"bashi0.gate": ["“The first of the month,” he says to his brother. “The first of the month,” says his brother. Neither of them goes."],
	"bashi0": ["“I have not been late once,” he says. “My brother has never been so well fed. I am thinking of leaving my wife's here as well.”"],
	"bashi": ["“We are guarding him,” {he} says, and looks round the yard. “From all this.”"],
	"pilgrim.land": ["“I have knelt to all eight of them,” {he} says, “and then there is a niche with nobody in it. One kneels to be on the safe side.”"],
	"pilgrim.kneel": ["“It is very beautiful,” {he} whispers. “I have not found the exit.”"],
	"pilgrim.kora": ["“I turned the wheel,” {he} says, “and it went the other way. I have apologised to it.”"],
	"pilgrim": ["“The man at the bar took a sixth of my bread,” {he} says. “He gave me a receipt.”", "“Is it far?” {he} asks. It is not. “I was afraid of that,” {he} says."],
	# ---- the raids, by where they are in it
	"out.sworn": ["“Somewhere,” {he} says, “there is a man who thinks that he has locked the door.”"],
	"out.ronin": ["“I know the road,” {he} says. “I used to be paid to keep people like me off it. I used to be *supposed* to be paid.”"],
	"out.novice": ["“She does not like the dark,” {he} says, about the mule. “I have told her that it is nearly all like this.”"],
	"out.shadow": ["A rope goes over a sill. There is a hand on it, and then there is the rope."],
	"home.sworn": ["“It is cold,” {he} says. “It was colder there. They had left the door open when they went out to look for us.”"],
	"home.ronin": ["“They said that they would send for the wardens,” {he} says. “One did not like to interrupt.”"],
	"home.novice": ["“It is heavier than it was going,” {he} says. {He} has not stopped smiling since the river."],
	"home.shadow": ["Somebody comes in at the window, and shuts it behind {him}, and is asleep before it has stopped swinging."],
	"home.poor": ["“They had moved,” {he} says. “All of it. They had left a note.”"],
	"toll": ["“Eleven hours at the bar,” {he} says, “and a man gave me a sixth of a cheese. It is in the book.”"],
	"scouts": ["“We are only pilgrims,” {he} says. {He} has said it so often that {he} limps.", "“Blessings on this house,” {he} says, and winks with the eye that is not blind."],
	"hurt": ["“It is nothing,” {he} says. “It is in the book as nothing.”", "“I fell off a wall,” {he} says. “It was a very good wall.”"],
	"feast": ["“There is meat in it,” {he} says. “Look. There.”", "“It is a wedding,” {he} says. “I mean that it was. It is still quite warm.”"],
	"turning": ["Nobody turns round. The wheel comes over, and a hundred heads go down, and one feels extremely tall."],
	"sleep": ["{He} is asleep, head inward. There is a thread round one toe, and it goes away under the door.", "Asleep. {He} has taken off {his} boots, and put them where {he} will be able to find them in the dark."],
}

## Sa'arḍē: nobody speaks
const HUSH := ["{He} lays a finger along {his} mouth, and then, because I am a guest, along mine.", "{He} points at the sky, at the floor, and at the kettle. It is *Sa'arḍē*. There will be tea.", "{He} bows, and goes on, and one hears {his} sleeves.",
	"{He} opens {his} mouth, and thinks better of it, and one can see that it was going to be good.", "{He} nods. It is the longest talk that anybody has had today.", "{He} holds up seven fingers, and then two. I nod, as if I had understood."]

## what else they say once they know something: [the host's flag, who, what]. Each is said once by each of them
const KNOW := [
	["guest.gone", "undyed.hum", "“There is nobody to hum to,” {he} says. {He} hums all the same."],
	["guest.gone", "undyed", "“I had a dream,” {he} says. “There was a mule in it. It was only a mule.” {He} is not sure that one is allowed to have them."],
	["guest.gone", "novice", "“Everybody was somewhere last night,” {he} says. “I was at home. It was all the right way round.”"],
	["guest.gone", "ronin", "“I dreamed that they had paid us,” {he} says. “I woke up, and was angry all over again. It was like being young.”"],
	["guest.gone", "sworn", "“Four of us saw the same door,” {he} says. “Nobody has said so. I am not saying so.”"],
	["guest.gone", "shadow", "Twelve people are not breathing together. It is the loudest thing I have heard in this house."],
	["guest.gone", "abbot", "“Somebody has left a door open,” says the old man. He does not say it as if he minded the draught."],
	["guest.gone", "keeper", "“I have turned the page,” she says. “You are on it.” And after a while: “I have left room.”"],
	["guest.gone", "cook", "“They are all late,” she says. “They tell me that they were *somewhere*. I have asked them whether there was breakfast.”"],
	["guest.gone", "hand", "“It was a very old arrangement,” she says. “I am told that it did not say goodbye.”"],
	["sat.throne", "abbot", "“Is it a good chair?” he asks. “I have only ever dusted it.”"],
	["mask", "abbot", "“It suits nobody,” he says, and straightens it for me. “That is what it is for.”"],
	["mask", "keeper", "“You have it on the wrong way up,” she says, and writes it down, whatever it is."],
	["mask", "undyed", "{He} bows, and goes on bowing until there is nobody there to bow to."],
	["mask", "novice", "{He} bows so low that {he} says it to {his} own feet: “We were just going to.”"],
	["mask", "ronin", "“Sir,” {he} says. Then {he} looks at my boots. Then {he} says it again, a good deal more carefully."],
	["mask", "sworn", "{He} bows, exactly as far as one bows, and looks at my hands on the way up."],
	["mask", "smuggler", "“We were just leaving,” {he} says. {He} has not unloaded yet."],
	["mask", "stranger", "“For you,” {he} says, “nothing. Nothing at all. Take two.”"],
	["mask", "pilgrim", "{He} shuts {his} eyes, and prays a good deal faster."],
	["mask", "cook", "“You will want that off for the soup,” she says."],
	["swept", "abbot", "“You have done this before,” he says. “You went round the ants.”"],
	["swept", "undyed.sweep", "“You missed a corner,” {he} says. “He never does.” {He} does not say who."],
	["drum", "novice", "“It was you who struck it once too often,” {he} says. “Sixty-four of us sat up. It was the most frightening thing that has ever happened here, and it was lovely.”"],
	["course.done", "novice", "“You are the one who got to the end,” {he} says, and makes room."],
	["course.done", "ronin", "“You owe me a belt,” {he} says. “I bet on the balance.”"],
	["wheel.sunwise", "sworn", "“Somebody has turned it with the sun,” {he} says. “It took us the whole morning to get the days back in.”"],
	["wheel.sunwise", "undyed.wheel.oil", "“It is dizzy,” {he} says, about the wheel, and does not look at me."],
	["stood.ninth", "pilgrim", "“There *was* somebody in the ninth one,” {he} says. “This morning. I knelt to it.”"],
	["stood.ninth", "ronin", "“They said that somebody was standing up there,” {he} says. “I said, let him. It is the only one with a view.”"],
	["deep.eyes", "undyed.hum", "“You looked at it,” {he} says. “It is all right. It looks at everybody.”"],
	["bones.slept", "novice", "“You slept in the bones,” {he} says, with respect. “I only ever got as far as lying down.”"],
	["comb.slept", "novice", "“Number twenty-eight,” {he} says. “We wondered who that was. You talk.”"],
	["gave.idol", "maskmaker", "“It is kind of you,” {he} says. “He has nowhere to put things. He has only the hands.”"],
	["paid.sixth", "ronin.bar", "“You are paid up,” {he} says. “It is good until somebody asks you again.”"],
	["alms.given", "host", "“Somebody put something in the bowl,” he says. “We have all been to look at it.”"],
	["alms.taken", "host", "“Somebody took something out of the bowl,” he says. “It is what it is there for. They usually leave the bowl.”"],
]
const FELL := ["“Which one was it?” {he} asks. “I was the cushions.”", "“Everybody goes down that one,” {he} says. “It is how one meets people.”", "“You bend the knees,” {he} says. “Next time.” {He} seems to think that there will be one."]
const BLACK := {"novice": "{He} looks at my hands, and holds up {his} own beside them, and is quiet for a moment. “How long did it take you?” {he} asks.", "undyed": "“You have got some on,” {he} says, with something like envy.", "novice.clerk": "“Ah,” {he} says, and turns back a page.",
	"ronin.gate": "“Hands,” {he} says. I show them. “Good evening,” {he} says, in quite another voice.", "pilgrim": "“You live here,” {he} says, and takes a step back, and then is ashamed of it, and takes half of it forward again.", "dyer": "“Not bad,” {he} says, and turns them over. “You left them in while you were thinking of something.”"}
const HELD := {"host": "“Your bed is made,” he says. “In case.”", "ronin": "“You walk very well,” {he} says, “for somebody who was carried.”", "novice.u.supper": "“You had the one by the draught,” {he} says. “I gave you the big spoon. I do not know whether you noticed.”", "captive": "“You went out by the door?” he asks. He is not being rude. He had not thought of it."}
const HOT := {"novice.clerk": "“Out?” {he} asks, and dips the pen. “And with how much?”", "purse": "“You are heavier than you were,” says the Purse, and does not say by what.", "sworn.s3.guard": "“It knows you now,” {he} says, about the board. “You have put on a pound or two since *Manḍē*.”",
	"abbot": "“It is heavier than it looks,” he says, to the broom. “They all put it down in the end. One finds them, sweeping.”"}

const WAY := {"undyed": ["“It is heavy,” {he} says. “I only mention it.”", "“If it were mine I would wait,” {he} says. “It is water.”"], "novice": ["“I am late,” {he} says. “I am sorry. I am always late, and it is never your fault.”", "“May I,” {he} says, to my left shoulder."],
	"ronin": ["“It is a narrow road,” {he} says. “I say that professionally.”"], "sworn": ["{He} waits. {He} seems to be counting."], "shadow": ["There is somebody behind me, and there has been for some time."], "abbot": ["“I can sweep round most things,” he says."],
	"smuggler": ["“She does not go backwards,” {he} says, about the mule."], "stranger": ["“If you are not buying,” {he} says."], "pilgrim": ["“After you,” {he} says. We both wait. “After you,” {he} says."], "cook": ["“Hot,” she says, and does not say it twice."],
	"": ["“If one might,” {he} says."]}


static func describe(sim: Object, c: Dictionary) -> Array:
	return [_title(c), _fill(c, _line(sim, c))]


static func _title(c: Dictionary) -> String:
	var role := str(c["role"])
	var k := int(c["k"])
	var name := str(c.get("person_name", ""))
	if c.has("masked"):
		return "The Shadow Abbot · he has not turned round"
	if c.has("as"):
		return "Two pilgrims · this is one of them"
	match role:
		"undyed":
			return "%s · undyed, %s" % [["Dust", "Other Dust"][k - 10] if k >= 10 else name, UNDYED[k]]
		"novice":
			return "%s · %s" % [name, "keeps the gate's book, and has two dips" if k == 0 else DIPS.get(str(c["tier"]), "a novice")]
		"ronin":
			return "%s · of the Strongbow road; owed %d months" % [name, 7 + (k * 5) % 23]
		"sworn":
			return "%s · eight dips" % name
		"shadow":
			return "Nobody · the %s of twelve" % NTH[k]
		"abbot":
			return "An old man · undyed, with a broom" if str(c["act"]) != "SLEEP" else "An old man · it seems to be his bed"
		"captive":
			return "%s · %s" % [name, CAPTIVE[k]]
		"smuggler":
			return "%s · %s" % [name, "whose mules they are" if k == 0 else "from the far side of the pass"]
		"fence":
			return "%s · %s" % ["Somebody" if k == 0 else name, "he gives no name, and buys" if k == 0 else "who carries for him"]
		"spy":
			return "Nobody that one has seen · %s" % ["a lady, veiled", "a clerk, by the ink"][k]
		"stranger":
			return "%s · %s" % [name, STRANGER[k]]
		"bashi":
			return "%s · %s" % [name, "a caravan master" if k == 0 else "who guards him"]
	var t := str(TITLES.get(role, "%s"))
	return t % name if t.contains("%s") else t


## which list, out of the first of these names that has one; which of its lines, by who is asked, the day, and how late it is
static func _of(c: Dictionary, sim: Object, keys: Array) -> String:
	for q: String in keys:
		if LINES.has(q):
			var L: Array = LINES[q]
			var t := float(sim.get("clock_min"))
			return L[posmod(int(c["i"]) * 5 + int(floorf(t / 1440.0)) * 3 + int(floorf(t / 47.0)), L.size())]
	return ""


static func _line(sim: Object, c: Dictionary) -> String:
	var role := str(c["role"])
	var k := int(c["k"])
	var act := str(c["act"])
	var on := str(c["on"])
	var t := float(sim.get("clock_min"))
	var wd := posmod(int(floorf(t / 1440.0)), 7)
	var h := fposmod(t / 60.0, 24.0)
	var o: Dictionary = (c.get("row", {}) as Dictionary).get("o", {})
	var goes := bool((c.get("cp", {}) as Dictionary).get("moving", false))
	if c.has("masked"):
		if on == "s9.round" and goes:
			var n := int((t - float(c["t1"])) * float(sim.get("walk_m_min")) / 34.0)      # (34 m once round)
			return _of(c, sim, ["abbot.round"]).replace("{nth}", ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth"][clampi(n, 0, 8)])
		return _of(c, sim, ["turning"] if act == "PRESIDE" and on == "before" and h > 19.4 else ["abbot.masked"])
	if c.has("as"):
		return _of(c, sim, ["scouts"])
	if str(o.get("raid", "")) != "" and (act == "MARCH" or act == "ROPE"):
		var r := str(o["raid"])
		if r == "toll":
			return _of(c, sim, ["ronin.bar" if o.has("leave") else "toll"])
		if o.has("come") and _poor(sim, r, t):
			return _of(c, sim, ["home.poor"])
		return _of(c, sim, [("home." if o.has("come") else "out.") + role])
	if float(c.get("hurt", -INF)) > t and on.begins_with("d.cot"):
		return _of(c, sim, ["hurt"])
	if act == "SLEEP" and not goes:
		return _of(c, sim, [role + ".SLEEP", "sleep"])
	if wd == 5 and bool(c["resident"]) and not role in ["captive", "keeper", "abbot"] and not on.begins_with("bar"):      # (whoever is out on the road may talk to it)
		return HUSH[posmod(int(c["i"]) * 5 + int(t / 47.0), HUSH.size())]
	if act == "EAT" and bool(o.get("feast", false)) and not goes:
		return _of(c, sim, [role + ".feast", "feast"])
	if (act == "PRAY" or act == "DRUM") and on.begins_with("mat") and not goes:
		return _of(c, sim, [role + ".mat", "turning"])
	var keys: Array = []
	if act == "MARCH" and role == "smuggler" and goes:
		keys.append("smuggler0" if k == 0 else ("smuggler.down" if o.has("leave") else "smuggler.up"))
	if role in ["captive", "smuggler", "fence", "spy", "stranger", "bashi"]:
		var me := "%s%d" % [role, k]
		for n in [4, 3]:
			keys.append("%s.%s" % [me, on.left(n)])
		if role != "smuggler" or k == 0:
			keys.append(me)
	if role == "ronin" and act == "WORK" and (h > 21.0 or h < 5.0):
		keys.append("ronin.night")
	if not goes or act == "WORK":      # (what stands beside a place goes for all whose names begin alike: "sworn.count" for count0 to count4)
		for q: String in LINES:
			if q.begins_with(role + ".") and q.length() > role.length() + 1 and on.begins_with(q.substr(role.length() + 1)) and act != "EAT":
				keys.append(q)
	if role == "abbot" and act == "EAT":
		keys.append("abbot.eat")
	keys.append_array([role + "." + act, role])
	var l := _of(c, sim, keys)
	return l if l != "" else "{He} bows. It is a complete reply."


static func _poor(sim: Object, r: String, t: float) -> bool:
	var W: GDScript = load("res://black_ninth/bn_sim_week.gd")
	return r in ["great", "small"] and str((W.call("raid", r, W.call("week_of", int(floorf(t / 1440.0)))) as Dictionary)["how"]) == "nothing"


static func _fill(c: Dictionary, l: String) -> String:
	var f := str(c.get("sex", "m")) == "f"
	return l.format({"He": "She" if f else "He", "he": "she" if f else "he", "his": "her" if f else "his", "him": "her" if f else "him"})


## what they say now that they know: a price, if they have something to sell; or what everybody has heard about whoever is asking. Each of them says each thing once
static func known(sim: Object, c: Dictionary, host: Node) -> String:
	var deal := Deal.word(sim, c, host, _fill(c, _line(sim, c)))
	if deal != "":
		return _fill(c, deal)
	if str(c["act"]) == "SLEEP" and not bool((c["cp"] as Dictionary)["moving"]) or c.has("masked") or c.has("as"):
		return ""
	var t := float(sim.get("clock_min"))
	if posmod(int(floorf(t / 1440.0)), 7) == 5 and bool(c["resident"]) and not str(c["role"]) in ["abbot", "keeper"]:
		return ""
	var told: Dictionary = sim.get("told")
	for q: Array in KNOW:
		if _is(c, str(q[1])) and bool(host.call("has", q[0])):
			var key := "%s|%s" % [c["id"], q[0]]
			if not told.has(key):
				told[key] = true
				return _fill(c, str(q[2]))
	for q: Array in [["hot", HOT], ["black", BLACK], ["held", HELD]]:
		var key := "%s|%s" % [c["id"], q[0]]
		if told.has(key) or not _true(host, str(q[0])):
			continue
		for w: String in (q[1] as Dictionary):
			if _is(c, w):
				told[key] = true
				return _fill(c, str(q[1][w]))
	if str(c["role"]) in ["novice", "undyed"]:      # (and whoever has gone down through something: they all have)
		var key := "%s|fell" % c["id"]
		if not told.has(key) and int(c["i"]) % 3 == 0:
			for f: String in ["cushion", "stones", "stair", "balance", "honour", "floor", "lid", "soot"]:
				if bool(host.call("has", "fell." + f)):
					told[key] = true
					return _fill(c, FELL[posmod(int(c["i"]) / 3, FELL.size())])
	return ""


## `who`: a role, or a role and the beginning of the name of the place where one stands
static func _is(c: Dictionary, who: String) -> bool:
	var role := str(c["role"])
	return who == role or who.begins_with(role + ".") and str(c["on"]).begins_with(who.substr(role.length() + 1))


static func _true(host: Node, what: String) -> bool:
	match what:
		"hot":
			var tch: Variant = host.get("touch")
			return tch != null and (tch as Object).get("inv") != null and int((load("res://black_ninth/bn_wares.gd") as GDScript).call("hot", (tch as Object).get("inv"))) >= 3
		"black":
			return bool(host.call("has", "hands.black"))
		"held":
			return bool(host.call("has", "cells"))
	return false


## one stands in somebody's way, and they have waited
static func ask(c: Dictionary) -> Array:
	var L: Array = WAY.get(str(c["role"]), WAY[""])
	return [_title(c), _fill(c, L[posmod(int(c["i"]), L.size())])]
