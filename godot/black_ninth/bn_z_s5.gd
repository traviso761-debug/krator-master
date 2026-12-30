extends RefCounted
## IX. THE WARDROBE OF OTHER PEOPLE (PLAN.md, section 4; S5, Turquoise: the Iridescent mocked, who say that light takes a colour for the sake of whoever looks). Its one image: two
## hundred people on hooks, in eight rows that rise from front to back like the seats of a theatre, each under a white face, and all of them looking at the glasses. Its light:
## the candles round the glasses. Whatever they are outside, all of them are lined with turquoise.
## Axes: the tower's; +z is south, floor at world 33.5. One comes in out of the night by a door in the south wall (from S4's outside stair), goes north along the glasses with
## the rows to the left hand, round behind them by the west, and so comes back to the first glass, which everybody has walked past: it is the door to the stair.
## The glasses hang crooked: each of them is turned a little towards whoever comes in, as the scales of a fish are, so that one sees the room in them, and oneself; but the first,
## which is a door, shows the room a little askew, and nobody in it.
##   T8: the glasses. "Straighten your hat." Three are windows, with somebody else behind them; four turn round with whoever stands before them, into the place under the stair
##   where the watchers sit. There is a coat there in one's own size: whoever puts it on is seen in the glasses from then on, and he is not oneself

const Kit := preload("res://sanctum/sn_kit.gd")
const Things := preload("res://sanctum/sn_things.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const People := preload("res://black_ninth/bn_people.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Crooked := preload("res://black_ninth/bn_crooked.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const KEYS := ["flame", "g.oil", "g.ember", "p.bone", "p.dark", "p.oil", "p.blue", "k.turquoise", "c.turquoise", "l.turquoise", "h.turquoise", "h.black", "h.flag", "l.blue", "k.blue", "c.blue", "glass", "parch"]

const H := 4.9
const ZH := 9.2
const X0 := -9.2                         # the west wall
const X1 := 6.4                          # the glasses' wall, on the room's side
const X2 := 6.8                          # ... and behind
const X3 := 8.4                          # the far side of the stair
const IN := 5.5                          # the door one comes in by, in the south wall
const OUT := 12.3                        # the tower's own outside
const GZ := [4.35, 2.87, 1.39, -0.09, -1.57, -3.04, -4.52, -6.0]      # the glasses, in the order one passes them
const LW := 1.06                         # a leaf
const LH := 2.24
const PW := 0.92                         # its pane
const PH := 2.08
const TURNS := [4, 5, 6, 7]              # those that go round
const ASKEW := [0.300, 0.244, 0.262, 0.236, 0.253, 0.241, 0.266, 0.248]      # how far each is turned towards the way in (radians)
const FW := 0.705                        # half a frame, outside
const RISE := 5.5 / 33.0
const RUN := 0.27
const FOOT := 3.75                       # the stair: 16 steps, a landing, 17 more, and one stands in the storey above
const LANDY := 16.0 * RISE
const LANDZ := FOOT - 16.0 * RUN
const HEADZ := LANDZ - 1.0 - 17.0 * RUN
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.76, 0.48)
const HIM := 1 << 20                     # a render layer that only the glasses see

const SPOTS := {
	"tongue": [[-7.60, 0.0, 7.62, 0.0]],
	"tailor": [[-3.6, 0.0, 8.0, 0.0]],
	"glass": [[5.35, 0.0, 2.87, 90.0], [5.35, 0.0, -1.57, 90.0], [5.35, 0.0, -4.52, 90.0]],
	"beards": [[-3.4, 0.0, -8.15, 180.0], [0.8, 0.0, -8.15, 180.0]],
	"watch": [[7.25, 0.0, -3.4, -90.0], [7.25, 0.0, -5.2, -90.0]],
	"guests": [[-8.55, 0.0, -8.25, 90.0], [-6.45, 0.0, -8.25, -90.0]],
}

## those who stand by themselves along the west wall: [what he is, where]. (Nobody of any size stands between the way round and the face in the middle)
const ALONE := [["nobody", 6.24], ["sultan", 4.98], ["doctor", 3.72], ["clerk", 2.72], ["lord", -2.05], ["lady", -3.45], ["soldier", -4.85], ["monk", -6.25]]

const NOTES := [
	{"kind": "look", "id": "glasses", "name": "Eight looking-glasses", "say": "Look at the glasses", "sub": "Not one of them hangs straight", "p": Vector3(5.6, 1.9, 0.65), "toward": Vector3(6.4, 1.9, 0.65), "reach": 1.7, "view": true, "box": [5.95, 0.0, -6.72, 6.42, 2.7, 5.05],
		"text": "They are all hung a little crooked, so that one sees the whole room in them and never oneself.\n\nThat is meant kindly. Nobody who works in here is to be asked who he is."},
	{"kind": "look", "id": "coats", "name": "Two hundred people", "say": "Look at the first row", "sub": "On hooks", "p": Vector3(4.0, 1.6, 3.1), "toward": Vector3(3.2, 1.4, 3.1), "reach": 1.7, "view": true, "box": [2.9, 0.0, 1.0, 3.55, 2.0, 6.95],
		"text": "*Nos. 110 to 309.* Bought, or won at dice, or left on the bank of a river by somebody who had gone in for a swim.\n\nOnly the faces are made here. The Maskmaker does one a week. He goes down to the market on *Firaiḍē* and looks at people until they mind."},
	{"kind": "look", "id": "lining", "name": "The lining", "say": "Look up into the coats", "sub": "Turquoise, all of them", "p": Vector3(-2.2, 1.8, 0.45), "toward": Vector3(-2.8, 2.3, 1.5), "reach": 2.2, "view": true, "box": [-3.1, 1.72, 1.0, -2.5, 3.7, 6.95],
		"text": "Outside they may be anybody. Inside they are ours, and when the wind blows one of ours knows another by it.\n\nThere was once a great deal of wind at Kirstabal, and eleven people in the market bowed to one another."},
	{"kind": "look", "id": "sultan", "name": "The Sultan's", "say": "Look at the great coat", "sub": "It stands by itself. It has to", "p": Vector3(-7.75, 1.5, 4.98), "toward": Vector3(-8.5, 1.3, 4.98), "reach": 1.5, "box": [-8.80, 0.15, 4.15, -7.44, 2.3, 5.82],
		"text": "It takes four men to carry and two to fill. It has been out once, for an hour, in a village below the pass: he leaned out of the litter and gave them back their taxes.\n\nThey have put up a stone. He went to see it last year, and was moved."},
	{"kind": "look", "id": "vizier", "name": "The Grand Vizier's", "say": "Look at the brocade coat", "sub": "One of two", "p": Vector3(-7.75, 1.5, -2.05), "toward": Vector3(-8.5, 1.4, -2.05), "reach": 1.3, "box": [-8.95, 0.1, -2.5, -8.1, 2.2, -1.6],
		"text": "He has one like it. Ours has been to eleven councils and his to nine. He is thought to be at his best when he says nothing."},
	{"kind": "look", "id": "aunt", "name": "The Sultan's aunt", "say": "Look at the lady", "sub": "She writes a great many letters", "p": Vector3(-7.75, 1.5, -3.45), "toward": Vector3(-8.5, 1.4, -3.45), "reach": 1.2, "box": [-8.95, 0.1, -3.9, -8.1, 2.2, -3.0],
		"text": "She has been dead for six years. She still writes to him on feast days, and he is very good about answering. It is the best correspondence we have."},
	{"kind": "look", "id": "captain", "name": "A captain at Strongbow", "say": "Look at the captain", "sub": "The fifth", "p": Vector3(-7.75, 1.5, -4.85), "toward": Vector3(-8.5, 1.4, -4.85), "reach": 1.2, "box": [-8.95, 0.1, -5.3, -8.1, 2.2, -4.4],
		"text": "There are four captains at Strongbow. The pay-chest is made out for five, and so are the rations. He has been commended."},
	{"kind": "look", "id": "abbot5", "name": "An abbot of the History Monks", "say": "Look at the monk", "sub": "It is not very like", "p": Vector3(-7.75, 1.5, -6.25), "toward": Vector3(-8.5, 1.4, -6.25), "reach": 1.2, "box": [-8.95, 0.1, -6.7, -8.1, 2.2, -5.8],
		"text": "I knew him. He came up here himself about me, with money. He stood before this for some time, and then he asked whom it was meant to be."},
	{"kind": "look", "id": "mint", "name": "A man from the Mint", "say": "Look at the clerk", "sub": "With a pair of scales in the sleeve", "p": Vector3(-7.75, 1.5, 2.72), "toward": Vector3(-8.5, 1.4, 2.72), "reach": 1.2, "box": [-8.95, 0.1, 2.27, -8.1, 2.2, 3.17],
		"text": "He is the easiest of them all. People look at the scales."},
	{"kind": "look", "id": "doctor", "name": "A doctor of the White Lily", "say": "Look at the white coat", "sub": "There is a bag with it", "p": Vector3(-7.75, 1.5, 3.72), "toward": Vector3(-8.5, 1.4, 3.72), "reach": 1.2, "box": [-8.95, 0.1, 3.27, -8.1, 2.2, 4.17],
		"text": "With the bag one is let in at any door, at any hour, and is left alone with whoever is lying down."},
	{"kind": "look", "id": "eighth", "name": "The eighth stand", "say": "Look at the eighth stand", "sub": "There is something on it", "p": Vector3(-7.75, 1.5, 6.24), "toward": Vector3(-8.5, 1.4, 6.24), "reach": 1.2, "box": [-8.95, 0.1, 5.79, -8.1, 2.2, 6.69],
		"text": "This is the best of them. It took the Tongue two years.\n\nStand before it as long as you like. Then go out, and tell me what was on the eighth stand."},
	{"kind": "look", "id": "hook201", "name": "The two hundred and first hook", "say": "Look at the empty hook", "sub": "A paper is pinned to it", "p": Vector3(3.9, 1.7, 7.35), "toward": Vector3(3.2, 1.6, 7.35), "reach": 1.4, "box": [3.0, 1.1, 7.1, 3.4, 2.1, 7.6],
		"text": "So tall; so long in the arm; goes a little over on the left foot. The cloth has been ordered.\n\nThey begin it when one comes in at the gate."},
	{"kind": "look", "id": "beards", "name": "Beards, by length", "say": "Look at the beards", "sub": "From a week to a hermit", "p": Vector3(-3.0, 1.9, -8.25), "toward": Vector3(-3.0, 2.3, -9.1), "reach": 1.8, "box": [-5.3, 1.3, -9.2, -0.5, 2.9, -9.0],
		"text": "Every one of them belonged to somebody.\n\nOne is not to eat soup in the last three. There is a list, with names."},
	{"kind": "look", "id": "hats", "name": "Seven hats", "say": "Look at the hats", "sub": "On seven heads that are not used for anything else", "p": Vector3(-4.6, 1.2, -8.35), "toward": Vector3(-4.6, 1.05, -8.95), "reach": 1.3, "box": [-5.3, 0.87, -9.15, -0.6, 1.36, -8.76],
		"text": "A man is believed as far as his hat. After that he has to know something."},
	{"kind": "look", "id": "noses", "name": "Noses", "say": "Look at the noses", "sub": "Wax. One place is empty", "p": Vector3(0.72, 1.15, -8.35), "toward": Vector3(0.72, 0.95, -8.95), "reach": 1.4, "box": [-0.25, 0.86, -9.12, 1.70, 1.02, -8.80],
		"text": "Thirty-one. There were thirty-two.\n\nOne of ours went to be under-cook in the Vizier's kitchen, for a fortnight. That was three years ago. He has been made pastry-cook, and nobody likes to ask for it back."},
	{"kind": "look", "id": "moustaches", "name": "Moustaches, by rank", "say": "Look at the moustaches", "sub": "Yak, waxed", "p": Vector3(0.72, 1.95, -8.4), "toward": Vector3(0.72, 2.05, -9.1), "reach": 1.4, "box": [-0.30, 1.45, -9.2, 1.74, 2.62, -9.08],
		"text": "A sergeant's turns down, a captain's turns up, a colonel's does both. A general has none. Nobody can say why, but a man was once found out by it."},
	{"kind": "look", "id": "gaits", "name": "Eight ways of walking", "say": "Look at the floor", "sub": "They are let into it in bone", "p": Vector3(4.9, 0.6, 6.9), "toward": Vector3(4.7, 0.0, 6.2), "reach": 1.7, "view": true, "box": [4.0, 0.0, -8.4, 5.6, 0.01, 8.2],
		"text": "Anybody can put a coat on. It is the feet people know one by.\n\nA lord; a lady; a clerk; a soldier on leave; a porter; a pilgrim; a man with a bad conscience. The eighth is a man with a good one. It takes the longest to learn."},
	{"kind": "look", "id": "dust5", "name": "Footprints", "say": "Look at the footprints", "sub": "In the dust, not in the floor", "p": Vector3(5.95, 0.4, 4.95), "toward": Vector3(6.05, 0.0, 4.75), "reach": 1.5, "view": true, "box": [5.3, 0.0, 4.2, 6.42, 0.01, 6.3],
		"text": "Somebody goes up to the first glass, and nobody comes back from it.\n\nThe old man with the broom sweeps round them. I have never known him leave dust anywhere else."},
	{"kind": "look", "id": "flatterer5", "name": "The Flatterer", "say": "Look at the face", "sub": "One of the eight. There is another face under that one", "p": Vector3(-7.6, 1.8, 0.0), "toward": Vector3(-9.6, 1.9, 0.0), "reach": 2.4, "view": true, "box": [-10.1, 0.9, -1.1, -9.1, 3.05, 1.1],
		"text": "It agrees with whoever is before it. The one underneath agrees with the one on top.\n\nThe Iridescent teach that light is every colour, and takes one for the sake of whoever is looking. Here that is thought to be a very good description of a spy."},
	{"kind": "read", "id": "letters5", "name": "Letters, not yet sent", "say": "Read the letters", "sub": "Each in somebody else's hand", "p": Vector3(-7.25, 0.9, 8.05), "toward": Vector3(-7.25, 0.52, 8.45), "reach": 1.6, "box": [-7.55, 0.50, 8.25, -6.95, 0.56, 8.70], "title": "To be sent", "pages": [
		"*In the hand of a mother, at Gihon.* Come home. It is about the roof.\n\n*In the hand of the same mother, a week later.* It was not about the roof.\n\n*In the hand of a colonel.* Sir, I have the honour to ask for two hundred blankets.\n\n(They came on *Manḍē*. They are very good blankets.)",
		"*In the hand of the Sultan. Forty of these.*\n\nWe have thought about it, and you may.\n\nIt does not say what. One has only to wait until somebody asks.",
		"*In my hand.* To the Prior of the House of Annals. Reverend Father, I am well, and have no wish to leave.\n\nI did not write it. It is a better letter than mine. He has noticed how I cross my *ṭ*."], "note": "They go out on *Tarsḍē*. The answers come back here, addressed to people who have never written."},
	{"kind": "look", "id": "seals", "name": "Thirty seals", "say": "Look at the seals", "sub": "Soapstone, cut here", "p": Vector3(-8.35, 1.0, 8.0), "toward": Vector3(-8.35, 0.62, 8.5), "reach": 1.4, "box": [-8.72, 0.48, 8.22, -7.98, 0.86, 8.72],
		"text": "Nine of them are better than the real ones. The Mint's own came back to us last spring by way of a cousin, with a request that it be made more like."},
	{"kind": "look", "id": "horns", "name": "The school of voices", "say": "Look at the horns", "sub": "Eight of them, and somebody at the other end", "p": Vector3(4.05, 1.9, 8.35), "toward": Vector3(4.05, 1.75, 9.15), "reach": 1.4, "box": [3.64, 0.95, 8.98, 4.46, 2.80, 9.22],
		"text": "One speaks in, and is told what was wrong with it. There is a boy at the other end, who was a cadet of the Storm and has a very good ear.\n\nIt took me a month to say *good evening* like a butcher."},
	{"kind": "look", "id": "screen5", "name": "Two cushions and a screen", "say": "Look at the screen", "sub": "Neither can see the other", "p": Vector3(-7.5, 1.4, -7.35), "toward": Vector3(-7.5, 1.0, -8.3), "reach": 1.7, "box": [-7.6, 0.0, -9.15, -7.4, 1.95, -7.65],
		"text": "*Tarsḍē* nights. A lady of the court has the one cushion and a clerk of the Mint the other, and neither knows that there is another.\n\nEach of them has paid us to find out who the other is. It goes into the book as two entries."},
	{"kind": "look", "id": "pins", "name": "A rope for every row", "say": "Look at the ropes", "sub": "On pins, each with a tag", "p": Vector3(0.8, 1.6, 7.9), "toward": Vector3(0.8, 1.2, 8.7), "reach": 1.5, "box": [-5.55, 0.55, 8.50, 3.65, 1.75, 8.82],
		"text": "They are out of the theatre at Erewhon. We took the loft, and left the actors, who wrote to thank us."},
	{"kind": "look", "id": "tailor", "name": "A coat that is being made", "say": "Look at the unfinished coat", "sub": "A black pin through the sleeve", "p": Vector3(-1.9, 1.4, 7.45), "toward": Vector3(-1.9, 1.3, 7.95), "reach": 1.5, "box": [-2.3, 0.0, 7.75, -1.5, 1.6, 8.35],
		"text": "It is somebody's size. I have not been told whose.\n\nThe pin is not one of the tailor's. It was in the floor one morning. He does not care to take it out, and sews round it."},
	{"kind": "read", "id": "watch5", "name": "The watchers' book", "say": "Read the watchers' book", "sub": "On a string", "p": Vector3(8.0, 1.25, -5.95), "toward": Vector3(8.25, 1.02, -5.95), "reach": 1.6, "box": [8.02, 0.96, -6.25, 8.38, 1.08, -5.65], "title": "What people do before a glass", "pages": [
		"*Kept by whoever has the stool.*\n\nStraightened his hat. Straightened his hat. Put out his tongue. Straightened his hat.\n\nCounted his teeth, did not like the number, and counted them again.",
		"Told it something. It was about his brother.\n\nBowed, and waited for it to bow first.\n\nLooked behind it. (*This is the third this year. They ought to be hung lower.*)\n\nSaid: “Not today,” and went out.",
		"The old man with the broom. He stood a long while, and then he wiped it, and then he stood a while longer.\n\nI asked him afterwards what he had seen. He said that he had been looking for the place he had missed."], "note": "I copy it out once a month. It is the only book in the house in which nobody is robbed."},
]

const HINTS := {
	"Straighten your hat": {"name": "A looking-glass", "sub": "One's hat seems to be crooked in it"},
	"Push the first glass": {"name": "The first glass", "sub": "The flame beside it leans over"},
	"Push the glass": {"name": "The back of a glass", "sub": "One sees the whole room through it"},
	"Look in the pocket": {"name": "A pocket", "sub": "It is not empty"},
	"Let the last row down": {"name": "The last rope", "sub": "Its pin is worn"},
	"Speak into the horn": {"name": "A horn", "sub": "Somebody at the other end stops chewing"},
	"Put him on": {"name": "A coat in one's own size", "sub": "With a hat, and a face"},
}

const LIES := [
	["beard", 2.30, 0.862, -8.92, 20.0, "Spare. It has a crumb in it", 1],
	["kohl", 3.059, 0.862, -8.921, 0.0, "For eyes that are to look tired", 1],
	["face", 3.900, 0.862, -8.920, 100.0, "It has been put down on its back", 1],
	["ink", -7.80, 0.502, 8.62, 0.0, "", 1],
	["glass", -6.70, 0.502, 8.32, 40.0, "For looking at other people's handwriting", 1],
	["needles", -3.05, 0.452, 8.42, 0.0, "A tailor's. All of them steel", 1],
	["scarf", -6.547, 0.084, -8.198, 25.0, "Left on the cushion. It smells of the court", 1],
	["candle", 8.20, 0.962, -5.35, 0.0, "", 1],
]

const HOLDS := [
	{"is": "press", "id": "s5.press", "p": Vector3(6.14, 0.0, -7.72), "yaw": -90.0, "name": "A press of small things", "sub": "What people are found out by", "says": "*A man will remember the coat and the voice, and will be hanged by a ring.*", "w": 1.10, "d": 0.44, "h": 1.24, "n": 4, "of": "n.lac", "trim": "n.giltb",
		"in": [{"name": "Rings", "sub": "They leave a green mark, which is right for some people", "with": ["bell"]}, {"name": "Papers", "sub": "For whoever is asked", "with": [["pass", 1]]}, {"name": "Dirt, for the nails", "sub": "Four sorts, by district", "with": ["powder"]}, {"name": "Names", "sub": "One is not to take the same one twice", "with": ["tally"]}]},
	{"is": "coffer", "id": "s5.fee", "p": Vector3(-7.5, 0.0, -7.30), "yaw": 0.0, "name": "What the visitors bring", "sub": "It has two slots in the lid", "says": "Both of them pay in the same coin. It was struck by the one, and spent by the other.", "w": 0.52, "d": 0.34, "h": 0.34, "of": "n.lac", "trim": "n.giltb",
		"in": [{"name": "Inside", "sub": "Two purses, tied together", "with": [["qud", 6]]}]},
]


const CTOP := 3.84                         # the rail of the west wall's curtain


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func materials(m: Object) -> void:
	People.materials(m)
	# black boards, and the way that everybody goes over them, along the glasses, round behind the rows, and through the middle: there the black is gone
	var way: Array = []
	for q: Array in [[[5.5, 9.0], [5.30, 7.2], [5.22, 3.0], [5.16, -7.4], [4.3, -8.05], [-4.6, -8.0], [-6.35, -7.0], [-6.60, 0.0], [-6.45, 6.4], [-5.2, 7.35], [0.4, 7.50], [4.4, 7.35], [5.1, 6.6]], [[4.9, 0.0], [-6.5, 0.0]]]:
		for j in q.size():
			way.append(Vector4(q[j][0], q[j][1], 1.0 if j == q.size() - 1 else 0.0, 0.46))
	BnMats.variant(m, "n.ends", "n.ends5", {"dye": Vector3(0.030, 0.120, 0.108)})
	BnMats.variant(m, "f.boardk", "f.ward", {"slab": Vector2(0.34, 3.7), "tint": "50605c", "rough_mul": 0.54, "rough_add": 0.05, "worn": PackedVector4Array(way), "worn_n": way.size(), "worn_k": 0.8, "worn_rag": 0.22, "worn_to": Vector2(1.5, 0.22), "worn_c": Vector3(0.030, 0.030, 0.026)})
	BnMats.variant(m, "n.tar", "n.tar5", {"tile": 0.74, "nscale": 0.65, "loose": true})      # the closet's boards are a hand wide, not two
	BnMats.variant(m, "n.plank", "n.plank5", {"tile": 0.78, "nscale": 0.55, "loose": true})
	BnMats.variant(m, "n.lime", "n.dust5", {"tint": "6a6a62", "gain": 0.55})
	BnMats.variant(m, "c.fur", "w.grizzle", {"tint": "a8a69c", "gain": 1.7})
	BnMats.variant(m, "c.fur", "w.fox", {"tint": "7a5a3a", "gain": 1.3})
	BnMats.variant(m, "k.turquoise", "k.niche5", {"energy": 0.95, "fall": 4.4, "beads": 5.0})      # behind the lip five lamps, each with a tongue of light up the wall; at the face's height it is dark
	((m.get("added") as Dictionary)["k.niche5"] as Dictionary)["e"] = 0.21      # (what it gives to the room)
	BnMats.variant(m, "n.lac", "n.ninth5", {"tint": "0c0c0e", "rough_mul": 0.25})


## a person's place: row j (0 the front), side s (-1 north), i from the aisle outward
static func hook_at(j: int, s: float, i: int) -> Vector3:
	return W(3.2 - 1.2 * j, 0.34 * j, s * (1.12 + 0.5 * i + (0.25 if j % 2 == 1 else 0.0)))


## the i-th glass's frame: its south side is at the wall, its north side stands a forearm out of it; x along it (southward), z towards whoever looks
static func bay(i: int) -> Transform3D:
	var a: float = ASKEW[i]
	return Transform3D(Basis(Vector3.UP, -PI * 0.5 + a), W(X1 - FW * sin(a) - 0.004, 0, GZ[i]))


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -60.0, -9.65), Vector3(60.0, 60.0, 60.0)), Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(60.0, 60.0, -9.65))]      # (the wardrobe, and the stair inside its wall)
	z.set_meta("start", [Vector3(5.3, 0.1, 8.45), 14.0])
	z.set_meta("airs", [{"box": AABB(Vector3(1.5, -0.5, 5.0), Vector3(8.0, 6.5, 8.0)), "sky": true, "pane": true}])      # (the door from the stair outside)
	var st := {"busy": -1.0, "leaf": -1, "from": 0.0, "out": false}
	_shell(k)
	_order(k)
	_ceiling(k)
	_entry(z, k)
	_glasses(z, k, st)
	_crowd(z, k)
	_nails(k)
	_gaits(z, k)
	_alone(k)
	_shrine(k, z.get("mats"))
	_north(k)
	_south(z, k)
	_study(k)
	_guests(k)
	_voices(z, k)
	_behind(z, k, st)
	_light(z, k)
	_somebody(z)


# ------------------------------------------------------------------ the shell
static func _shell(k: Kit) -> void:
	k.flat("f.ward", rect(X0 - 0.05, -ZH - 0.05, X1 + 0.05, ZH + 0.05), 0.0)
	k.sol_floor(rect(X0 - 0.3, -ZH - 0.3, X1 + 0.1, ZH + 0.3), 0.0, 0.45)
	k.flat("f.boardk", rect(X1 + 0.02, -6.63, X3 + 0.05, 5.43), 0.002)
	k.sol_floor(rect(X1, -6.8, X3 + 0.2, 5.6), 0.0, 0.45)
	var o := {"at": V(0, 0), "revkey": "n.lac"}
	k.wall("n.wash", V(X0, -ZH), V(X0, ZH), 0.5, 0.0, H + 0.1, [{"s": ZH, "w": 2.30, "h": 3.10, "shut": true, "nosill": true}], o)
	k.wall("n.wash", V(X0, -ZH), V(X1 + 0.3, -ZH), 0.5, 0.0, H + 0.1, [{"s": float(Way.door(5)["c"]) - X0, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	k.wall("n.wash", V(X0, ZH), V(X1 + 0.3, ZH), 0.5, 0.0, H + 0.1, [{"s": IN - X0, "w": 1.30, "h": 2.40, "nosill": true}], o)
	var ops: Array = []
	for i in 8:
		ops.append({"s": float(GZ[i]) + ZH, "w": LW + 0.04, "h": LH + 0.02, "nosill": true, "shut": i in [1, 2, 3]})
	k.wall("n.lac", V(X1, -ZH), V(X1, ZH), X2 - X1, 0.0, H + 0.1, ops, {"at": V(0, 0), "revkey": "n.tar", "back": true, "backkey": "n.tar"})


## the walls' own order: a dado of black boards with a turquoise line, posts, a band of twigs under the ceiling; and cloth before the west wall
static func _order(k: Kit) -> void:
	for q: Array in [[Transform3D(Basis.IDENTITY, W(X0, 0, -ZH)), 14.02], [Transform3D(Basis(Vector3.UP, PI), W(4.62, 0, ZH)), 4.62 - X0], [Transform3D(Basis(Vector3.UP, PI * 0.5), W(X0, 0, ZH)), ZH - 1.40], [Transform3D(Basis(Vector3.UP, PI * 0.5), W(X0, 0, -1.40)), ZH - 1.40]]:
		var L: float = q[1]
		k.push(q[0])
		k.bx("n.lac", 0.0, 0.0, 0.0, L, 0.16, 0.055, 0.010, "nb")
		k.bx("n.lac", 0.0, 0.16, 0.0, L, 0.80, 0.030, 0.0, "nb")
		k.bx("n.giltb", 0.0, 0.752, 0.0, L, 0.764, 0.036, 0.0, "nb")
		k.bx("l.turquoise", 0.0, 0.764, 0.0, L, 0.792, 0.040, 0.0, "nb")
		k.bx("n.lac", 0.0, 0.80, 0.0, L, 0.865, 0.060, 0.010, "nb")
		var n := maxi(2, int(L / 1.55) + 1)
		for j in n:
			var x := lerpf(0.08, L - 0.08, float(j) / (n - 1))
			k.bx("n.lac", x - 0.065, 0.865, 0.0, x + 0.065, H - 0.86, 0.070, 0.012, "nb")
			k.bx("n.giltb", x - 0.010, 0.865, 0.070, x + 0.010, H - 0.86, 0.075, 0.0, "nb")
		k.bx("n.lac", 0.0, H - 0.98, 0.0, L, H - 0.82, 0.095, 0.012, "nb")
		k.pop()
	O.eave(k, PackedVector2Array([V(X1, -ZH), V(X0, -ZH), V(X0, ZH)]), H - 0.84, 0.82, {"at": V(0, 0), "boss": 1.6, "twig": "n.ends5", "tip": "l.turquoise"})
	k.bx("n.lac", X0, H - 0.40, ZH - 0.22, X1, H, ZH, 0.012, "ews")
	# before the west wall: turquoise, in pleats, on a rail close under the beam (with a hand of wall over it there was a black band the length of the room)
	for s: float in [-1.0, 1.0]:
		var z0 := s * 1.52
		var z1 := s * 7.05
		k.tube("n.iron", PackedVector3Array([W(X0 + 0.17, CTOP, z0), W(X0 + 0.17, CTOP, z1)]), 0.016, 6, true)
		var rows: Array = []
		var n := 150
		for r in 6:
			var t := r / 5.0
			var row := PackedVector3Array()
			for c in n + 1:
				var u := float(c) / n
				var a := u * 27.0 * TAU
				row.append(W(X0 + 0.17 + (0.030 + 0.032 * t) * sin(a + 0.5 * sin(u * 31.0) + t) + 0.02 * t * sin(u * 9.0), lerpf(CTOP, 0.03, t), lerpf(maxf(z0, z1), minf(z0, z1), u)))
			rows.append(row)
		k.sheet("c.turquoise", rows, false, -1.0)      # (its columns run north, rows down: outward is to +x)
		for j in 24:
			var zz := lerpf(z0, z1, (j + 0.5) / 24.0)
			k.tube("n.iron", PackedVector3Array([W(X0 + 0.17, CTOP + 0.022, zz), W(X0 + 0.198, CTOP, zz), W(X0 + 0.17, CTOP - 0.035, zz), W(X0 + 0.142, CTOP, zz), W(X0 + 0.17, CTOP + 0.022, zz)]), 0.0035, 4)


static func _ceiling(k: Kit) -> void:
	var a := 3.62      # the long coffer over the aisle
	var b := 6.14
	for q: PackedVector2Array in [rect(X0 - 0.05, -ZH - 0.05, a, ZH + 0.05), rect(b, -ZH - 0.05, X1 + 0.05, ZH + 0.05), rect(a, -ZH - 0.05, b, -8.7), rect(a, 8.7, b, ZH + 0.05)]:
		k.flat("n.plank", q, H, false)
	O.coffer(k, a, -8.7, b, 8.7, H, [[0.30, 0.15], [0.60, 0.29], [0.88, 0.41]], "k.turquoise", {"wheels": 7, "soffits": ["n.mgilt", "n.lac"]})
	# the rope loft: a beam over every row, with its blocks; two across
	for j in 8:
		var x := 3.2 - 1.2 * j
		k.bx("n.beam", x - 0.10, H - 0.24, -ZH, x + 0.10, H, ZH, 0.014, "tns")
	for zz: float in [-7.35, 7.35]:
		k.bx("n.beam", X0, H - 0.36, zz - 0.12, a - 0.02, H, zz + 0.12, 0.014, "tw")


static func _entry(z: Node3D, k: Kit) -> void:
	# out of the night, through three metres of wall
	for s: float in [-1.0, 1.0]:
		k.quad("n.tar", W(IN + s * 0.653, 0, ZH - 0.02), W(IN + s * 0.653, 0, OUT), W(IN + s * 0.653, 2.41, OUT), W(IN + s * 0.653, 2.41, ZH - 0.02), W(-s, 0, 0))      # (3 mm behind the reveals of the two walls it goes through)
		k.sol_box(IN + minf(s * 0.65, s * 1.0), 0.0, ZH, IN + maxf(s * 0.65, s * 1.0), 2.4, OUT)
		for zz: float in [10.30, 11.35]:
			k.bx("n.beam", IN + minf(s * 0.65, s * 0.58), 0.0, zz - 0.06, IN + maxf(s * 0.65, s * 0.58), 2.4, zz + 0.06, 0.008, "tb")
	k.quad("n.tar", W(IN - 0.66, 2.403, ZH - 0.02), W(IN + 0.66, 2.403, ZH - 0.02), W(IN + 0.66, 2.403, OUT), W(IN - 0.66, 2.403, OUT), Vector3.DOWN)
	k.flat("f.boardk", rect(IN - 0.66, ZH - 0.03, IN + 0.66, OUT + 0.02), 0.003)
	k.sol_floor(rect(IN - 0.8, ZH - 0.05, IN + 0.8, OUT + 0.05), 0.0, 0.4)
	k.push(k.at(W(IN, 0, OUT)))
	O.frame(k, 1.30, 2.40, {"hue": "turquoise", "out": 0.24, "hood": true, "cloth": false})
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI), W(IN, 0, ZH)))
	O.frame(k, 1.30, 2.40, {"hue": "turquoise", "out": 0.24, "hood": false, "cloth": false})
	var m: RefCounted = z.get("mats")
	k.panel(BnMats.sign(m, "wardrobe", V(1.10, 0.30), "wood"), W(-0.55, 2.94, 0.07), W(0.55, 2.94, 0.07), W(0.55, 3.24, 0.07), W(-0.55, 3.24, 0.07), Vector3.BACK)
	k.bx("n.lac", -0.63, 2.87, 0.0, 0.63, 3.31, 0.062, 0.012, "n")
	k.pop()
	P.gates(z, "NightDoor", Transform3D(Basis.IDENTITY, W(IN, 0.004, OUT - 0.42)), 1.29, 2.38, {"hue": "turquoise", "near": 2.2, "one": true})
	# whatever people have come in: wet cloaks, and a pair of boots that somebody has not come back for
	for q: Array in [[9.75, 1, "c.black"], [10.80, 0, "c.wool"], [11.72, 2, "c.black"]]:
		k.put(P.cloak(k, q[1], q[2]), k.at(W(IN - 0.63, 1.86, q[0]), PI * 0.5))
	k.put(P.pair(k, 3), k.at(W(IN - 0.42, 0.003, 10.82), PI * 0.5))
	O.light_butter(k, W(IN + 0.50, 1.46, 10.83), 0.0, 1.2)
	k.bx("n.beam", IN + 0.40, 1.40, 10.73, IN + 0.65, 1.46, 10.93, 0.006, "e")


# ------------------------------------------------------------------ the looking-glasses
## a candle on a frame: how much is left of it, and where its flame stands (s: which side; j: 0 the lowest)
static func _stub(s: float, j: int) -> float:
	return 0.020 + 0.046 * h1(j + (10 if s > 0.0 else 0), 91)


static func _wick(s: float, j: int) -> Vector3:
	return W(s * (LW * 0.5 + 0.118), 0.52 + 0.49 * j - 0.036 + _stub(s, j), 0.152)


## a glass's frame (part): turquoise lacquer, in steps, eight candles before eight plates of brass, and a ninth at the top that is not lit
static func _frame(k: Kit) -> String:
	if k.has_part("frame5"):
		return "frame5"
	var p := k.part("frame5", 0.0)
	var hw := LW * 0.5 + 0.02
	for s: float in [-1.0, 1.0]:
		p.bx("l.turquoise", minf(s * hw, s * (hw + 0.155)), 0.0, 0.0, maxf(s * hw, s * (hw + 0.155)), LH + 0.06, 0.075, 0.010, "nb")
		p.bx("n.giltb", minf(s * hw, s * (hw + 0.018)), 0.0, 0.075, maxf(s * hw, s * (hw + 0.018)), LH + 0.02, 0.085, 0.0, "nb")
		p.bx("n.giltb", minf(s * (hw + 0.143), s * (hw + 0.155)), 0.0, 0.075, maxf(s * (hw + 0.143), s * (hw + 0.155)), LH + 0.02, 0.082, 0.0, "nb")
		for j in 4:
			var x := s * (hw + 0.098)
			var y := 0.52 + 0.49 * j
			p.lathe_z("n.gilt2", W(x, y + 0.030, 0.075), 0.040, 0.007, 14)
			p.tube("n.iron", PackedVector3Array([W(x, y - 0.020, 0.076), W(x, y - 0.066, 0.110), W(x, y - 0.052, 0.152)]), 0.0055, 5)
			p.lathe_at("n.gilt2", V(x, 0.152), PackedVector2Array([V(0.0, y - 0.052), V(0.022, y - 0.050), V(0.031, y - 0.038), V(0.028, y - 0.034), V(0.0, y - 0.040)]), 10)
			var h := _stub(s, j)
			p.lathe_at("n.wax", V(x, 0.152), PackedVector2Array([V(0.0115, y - 0.042), V(0.0105, y - 0.040 + h), V(0.0105, y - 0.040 + h), V(0.0, y - 0.043 + h)]), 8)
	p.bx("n.lac", -hw - 0.155, LH + 0.02, 0.0, hw + 0.155, LH + 0.15, 0.085, 0.010, "n")
	p.bx("n.lac", -hw + 0.02, LH + 0.15, 0.0, hw - 0.02, LH + 0.25, 0.100, 0.010, "b")
	p.bx("n.lac", -0.26, LH + 0.25, 0.0, 0.26, LH + 0.35, 0.115, 0.010, "b")
	for q: Array in [[hw + 0.155, LH + 0.15, 0.090], [hw - 0.02, LH + 0.25, 0.105], [0.26, LH + 0.35, 0.120]]:
		p.bx("n.giltb", -float(q[0]), float(q[1]) - 0.020, 0.0, q[0], float(q[1]) - 0.006, q[2], 0.0, "ntb")
	for s: float in [-1.0, 1.0]:
		p.bx("l.turquoise", minf(s * 0.30, s * (hw - 0.05)), LH + 0.185, 0.0, maxf(s * 0.30, s * (hw - 0.05)), LH + 0.215, 0.106, 0.0, "n")
	p.lathe_at("n.gilt2", V(0, 0.060), PackedVector2Array([V(0.012, LH + 0.35), V(0.010, LH + 0.362), V(0.026, LH + 0.368), V(0.034, LH + 0.380), V(0.030, LH + 0.384), V(0.0, LH + 0.378)]), 12)
	p.lathe_at("n.wax", V(0, 0.060), PackedVector2Array([V(0.0125, LH + 0.376), V(0.0120, LH + 0.445), V(0.0120, LH + 0.445), V(0.0, LH + 0.442)]), 9)
	p.tube("n.tar", PackedVector3Array([W(0, LH + 0.440, 0.060), W(0.002, LH + 0.456, 0.061)]), 0.0016, 4)
	return "frame5"


## what closes the wedge between the i-th frame and the wall: a cheek on the side one sees going back, a lid, and a lining; and what stops whoever leans on it
static func _wedge(k: Kit, i: int) -> void:
	var b := bay(i)
	var c: float = GZ[i]
	var hw := LW * 0.5 + 0.02
	var y1 := LH + 0.02
	var top := LH + 0.15
	var n0 := b * W(-FW, 0, 0)
	var s0 := b * W(FW, 0, 0)
	var n1 := b * W(-hw, 0, 0)
	var s1 := b * W(hw, 0, 0)
	var up := W(0, y1, 0)
	k.bx("n.lac", n0.x + 0.002, 0.0, n0.z, X1, top, n0.z + 0.022, 0.0, "seb")
	for e: Array in [[0.030, 0.10, 0.042, top - 0.09], [X1 - n0.x - 0.052, 0.10, X1 - n0.x - 0.040, top - 0.09], [0.030, 0.10, X1 - n0.x - 0.040, 0.112], [0.030, top - 0.102, X1 - n0.x - 0.040, top - 0.09]]:
		k.bx("n.giltb", n0.x + float(e[0]), e[1], n0.z - 0.004, n0.x + float(e[2]), e[3], n0.z, 0.0, "s")
	k.face("n.lac", PackedVector3Array([n0 + W(0, top, 0), W(X1, top, n0.z), s0 + W(0, top, 0)]), Vector3.UP)
	k.quad("n.tar", n1, W(X1, 0, c - hw), W(X1, y1, c - hw), n1 + up, Vector3.BACK)
	k.quad("n.tar", s1, W(X1, 0, c + hw), W(X1, y1, c + hw), s1 + up, Vector3.FORWARD)
	k.quad("n.tar", n1 + up, s1 + up, W(X1, y1, c + hw), W(X1, y1, c - hw), Vector3.DOWN)
	var solid := func(at: Array, lo: float, hi: float) -> void:
		var q := PackedVector3Array()
		for v: Vector3 in at:
			q.append(v + W(0, lo, 0))
			q.append(v + W(0, hi, 0))
		k.sol_hull(q)
	var f := func(x: float) -> Vector3: return b * W(x, 0, 0.085)
	if i in [1, 2, 3]:
		solid.call([f.call(-FW), f.call(FW), W(X1, 0, s0.z), W(X1, 0, n0.z)], 0.0, LH + 0.35)
		return
	solid.call([f.call(-FW), f.call(-hw), W(X1, 0, c - hw), W(X1, 0, n0.z)], 0.0, y1)
	solid.call([f.call(hw), f.call(FW), W(X1, 0, s0.z), W(X1, 0, c + hw)], 0.0, y1)
	solid.call([f.call(-FW), f.call(FW), W(X1, 0, s0.z), W(X1, 0, n0.z)], y1, LH + 0.35)


static func _glasses(z: Node3D, k: Kit, st: Dictionary) -> void:
	var host: Node = z.get("host")
	var face_w := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(X1, 0, 0))
	var sizes: Array = []
	for i in 8:
		var fx := bay(i)
		k.put(_frame(k), fx)
		_wedge(k, i)
		for s: float in [-1.0, 1.0]:
			for j in 4:
				k.put(O.flame(k, 0.017, 0.060, "flame"), fx * Transform3D(Basis.IDENTITY, _wick(s, j)))
		sizes.append(V(PW, PH))
	# over them: a pelmet out of the same theatre, under a small eave; black panels with a gilt line above that
	k.push(face_w)
	O.eave(k, PackedVector2Array([V(-ZH, 0.0), V(ZH, 0.0)]), 2.98, 0.46, {"at": V(0, 9), "boss": 0.9, "twig": "n.ends5", "tip": "l.turquoise"})
	O.valance(k, "c.turquoise", -ZH, ZH, 2.985, 0.26, 0.20)
	for j in 12:
		var x := -ZH + 0.78 + 1.53 * j
		for e: Array in [[x - 0.66, 3.62, x + 0.66, 3.645], [x - 0.66, 4.66, x + 0.66, 4.685], [x - 0.66, 3.62, x - 0.635, 4.685], [x + 0.635, 3.62, x + 0.66, 4.685]]:
			k.bx("n.giltb", e[0], e[1], 0.0, e[2], e[3], 0.012, 0.0, "n")
	k.pop()
	# (whoever looks is in all of them but the first. That one is a window on this room from somewhere else: it leans, and there is nobody in it)
	var g := Crooked.hang(z, "Glass", sizes, {"far": 20.0, "from": 17.0, "clear": [1, 2, 3], "also": func(i: int) -> int: return 0 if i == 0 else HIM,
		"askew": func(i: int, t: float) -> Basis: return Basis(Vector3.UP, 0.055 + 0.010 * sin(t * 0.53)) * Basis(Vector3.BACK, 0.050 + 0.008 * sin(t * 0.37)) if i == 0 else Basis.IDENTITY})
	var pane: Callable = g["pane"]
	z.set_meta("glass", func() -> bool: return not bool(host.call("has", "as.other")))      # (black_ninth.gd: whoever looks; in somebody else's coat he is somebody else: `_somebody`)
	# the first: a door. It hangs in the wall as the others do, and everybody goes past it
	var leaf := func(q: Kit, side: int) -> void:
		for s: float in [-1.0, 1.0]:
			q.bx("n.lac", minf(s * LW * 0.5, s * PW * 0.5), 0.0, 0.0, maxf(s * LW * 0.5, s * PW * 0.5), LH, 0.014, 0.004, "n")
		for e: Array in [[0.0, 0.075], [0.075 + PH, LH]]:
			q.bx("n.lac", -PW * 0.5, e[0], 0.0, PW * 0.5, e[1], 0.014, 0.004, "n")
		q.quad("n.tar", W(-PW * 0.5, 0.075, 0.0), W(PW * 0.5, 0.075, 0.0), W(PW * 0.5, 0.075 + PH, 0.0), W(-PW * 0.5, 0.075 + PH, 0.0), Vector3.BACK)
		if side == 1:
			for y: float in [0.35, 1.15, 1.95]:
				q.bx("n.plank", -PW * 0.5, y - 0.07, 0.0, PW * 0.5, y + 0.07, 0.022, 0.004, "n")
			q.tube("n.ropek", Kit.bend(PackedVector3Array([W(0.30, 1.22, 0.02), W(0.30, 1.10, 0.09), W(0.30, 0.98, 0.02)]), 0.05, 3), 0.011, 6)
	var d := P.pivot(z, "FirstGlass", bay(0) * Transform3D(Basis.IDENTITY, W(0, 0.004, -0.040)), LW, LH, leaf, {"t": 0.05, "prompt": "Push the first glass", "back": "Push the glass", "name": "The first glass", "sub": "The flame beside it leans over", "hinge": 1.0, "turn": 1.0 + float(ASKEW[0]) / (PI * 0.5),
		"then": func() -> void: host.call("set_flag", "found.glass")})
	var p0: MeshInstance3D = pane.call(0)
	p0.position = W(0, 0.075, 0.029)
	(d["node"] as Node3D).add_child(p0)
	# a flame in the draught that comes from under it
	k.bx("n.iron", X1 - 0.115, 1.105, 5.10, X1, 1.117, 5.22, 0.002, "e")
	k.lathe_at("n.brz", V(X1 - 0.060, 5.16), PackedVector2Array([V(0.0, 1.117), V(0.030, 1.119), V(0.038, 1.150), V(0.030, 1.156)]), 12)
	k.put(O.flame(k, 0.026, 0.085, "flame"), Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, 0.75), W(X1 - 0.060, 1.158, 5.16)))
	# three that are windows: a closet behind each, a lamp in it, and somebody or nobody
	var win: Array = []
	for i in [1, 2, 3]:
		var c: float = GZ[i]
		var mi: MeshInstance3D = pane.call(i)
		mi.transform = bay(i) * Transform3D(Basis.IDENTITY, W(0, 0.075, -0.014))
		z.add_child(mi)
		k.push(bay(i) * Transform3D(Basis.IDENTITY, W(0, 0, -0.002)))
		for s: float in [-1.0, 1.0]:
			k.bx("n.lac", minf(s * (LW * 0.5 + 0.02), s * PW * 0.5), 0.0, -0.03, maxf(s * (LW * 0.5 + 0.02), s * PW * 0.5), LH + 0.02, 0.0, 0.003, "n")
		for e: Array in [[0.0, 0.078], [0.072 + PH, LH + 0.02]]:
			k.bx("n.lac", -PW * 0.5, e[0], -0.03, PW * 0.5, e[1], 0.0, 0.003, "n")
		k.pop()
		var l: OmniLight3D = z.call("omni", W(X1 + 0.18, 2.06, c + 0.30), Color(1.0, 0.88, 0.70), 0.0, 1.5, {"live": true, "nogi": true, "shadow": false, "fog": 0.0, "spec": 0.2, "att": 0.8})
		win.append({"pane": mi, "lamp": l, "i": i, "t": -1.0, "seen": false})
	People.person(k, 3, Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2), W(6.80, 0.0, float(GZ[1]) - 0.02)), {"kind": "clerk", "pal": 0, "fine": 1, "stand": true})
	People.person(k, 5, Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2), W(6.80, 0.0, float(GZ[2]) - 0.05)), {"kind": "lady", "pal": 1, "fine": 1, "stand": true})
	var said := {
		1: ["Somebody", "He straightens his hat as well. He does it a little late."],
		2: ["Somebody else", "She does not straighten anything. She looks at one for as long as is polite, and the lamp goes down."],
		3: ["Nobody", "One sees the whole of the room, and every one of them looking. One is not in it.\n\nThere is a stool behind the glass, and it is still turning."]}
	for w: Dictionary in win:
		var i: int = w["i"]
		z.call("use", bay(i) * W(0, 1.55, 0.09), "Straighten your hat", func(_c: Dictionary) -> bool:
			w["t"] = 0.0
			host.call("sound", "tick", z.transform * W(X1, 1.5, GZ[i]), 0.6)
			host.call("toast", said[i][0], said[i][1], 6.0)
			return true, {"kind": "use", "reach": 1.6, "wide": 0.06, "front": bay(i).basis * Vector3.BACK})      # (not through the glass from behind it, nor the other from in front)
	k.put(P.stool(k), k.at(W(6.88, 0.0, float(GZ[3]) + 0.05), 0.7))
	# ... and four that go round, with a pane on the one side and nothing at all on the other
	var turn: Array = []
	var swings := func() -> bool: return float(st["busy"]) >= 0.0      # (nobody can push a glass that is still going round)
	for i: int in TURNS:
		var q := Kit.new()
		for s: float in [-1.0, 1.0]:
			q.bx("n.lac", minf(s * LW * 0.5, s * PW * 0.5), 0.0, -0.025, maxf(s * LW * 0.5, s * PW * 0.5), LH, 0.025, 0.005)
		for e: Array in [[0.0, 0.075], [0.075 + PH, LH]]:
			q.bx("n.lac", -PW * 0.5, e[0], -0.025, PW * 0.5, e[1], 0.025, 0.005, "ew")
		q.quad("glass", W(PW * 0.5, 0.075, -0.004), W(-PW * 0.5, 0.075, -0.004), W(-PW * 0.5, 0.075 + PH, -0.004), W(PW * 0.5, 0.075 + PH, -0.004), Vector3.FORWARD)
		q.sol_box(-LW * 0.5, 0.0, -0.025, LW * 0.5, LH, 0.025)
		var fx := bay(i) * Transform3D(Basis.IDENTITY, W(0, 0.004, -0.045))
		var n: Node3D = z.call("mover", "Turn%d" % i, q, fx, true)
		var mi: MeshInstance3D = pane.call(i)
		mi.position = W(0, 0.075, 0.004)
		n.add_child(mi)
		turn.append({"node": n, "xf": fx, "i": i})
		z.call("use", bay(i) * W(0, 1.55, 0.09), "Straighten your hat", func(_c: Dictionary) -> bool:
			if bool(host.call("paid", "turquoise")):
				host.call("toast", "The glass", "It is quite straight, and so is the glass.", 4.0)
				return true
			_round(z, st, i, false)
			return true, {"kind": "use", "reach": 1.6, "wide": 0.06, "front": bay(i).basis * Vector3.BACK, "until": swings})
		z.call("use", W(X2 + 0.02, 1.30, GZ[i]), "Push the glass", func(_c: Dictionary) -> bool:
			_round(z, st, i, true)
			return true, {"kind": "use", "reach": 1.5, "name": "The back of a glass", "sub": "One sees the whole room through it", "wide": 0.06, "front": Vector3.RIGHT, "until": swings})
	z.call("tick", func(dt: float) -> void:
		var lp: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		for w: Dictionary in win:
			if not bool(w["seen"]) and int(w["i"]) == 2 and lp.y > -0.5 and lp.y < 1.0 and lp.x > 3.6 and lp.x < X1 and lp.z < float(GZ[2]) + 0.35 and lp.z > float(GZ[2]) - 0.6:
				w["seen"] = true      # (once, as one goes by)
				w["t"] = 1.6
			var t: float = w["t"]
			if t >= 0.0:
				t += dt
				w["t"] = t if t < 3.6 else -1.0
				var e := smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(2.6, 3.4, t)) if t < 3.6 else 0.0
				(w["pane"] as MeshInstance3D).set_instance_shader_parameter("gone", e)
				(w["lamp"] as Light3D).light_energy = 1.9 * e
		var b: float = st["busy"]
		if b < 0.0:
			return
		b += dt / 1.7
		var q: Dictionary = turn[TURNS.find(int(st["leaf"]))]
		if b < 1.0:      # (with whoever stands before it, half round ...)
			host.set("yaw", float(st["from"]) + PI * smoothstep(0.0, 1.0, b))
			host.set("pitch", move_toward(float(host.get("pitch")), 0.0, dt))
		var a := PI * smoothstep(0.0, 1.0, minf(b, 1.0)) + PI * smoothstep(1.05, 1.9, b)      # (... and on, by itself, until it hangs as it did)
		(q["node"] as Node3D).transform = (q["xf"] as Transform3D) * Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
		st["busy"] = b if b < 1.95 else -1.0)


## a glass goes round with whoever stands before it
static func _round(z: Node3D, st: Dictionary, i: int, back: bool) -> void:
	var host: Node = z.get("host")
	var a: float = ASKEW[i]
	var mid := bay(i) * W(0, 0.02, -0.045)      # (round the leaf's own middle, from the one face of it to the other)
	var s := -1.0 if not back else 1.0
	var path: Array = [mid + Basis(Vector3.UP, a) * W(s * 0.62, 0, 0)]
	for j in 9:
		path.append(mid + Basis(Vector3.UP, a + PI * j / 8.0) * W(s * 0.40, 0, 0))
	path.append(W(X1 + 0.995, 0.02, GZ[i]) if not back else W(X1 - 0.90, 0.02, GZ[i]))
	st["busy"] = 0.0
	st["leaf"] = i
	st["from"] = (PI * -0.5 if not back else PI * 0.5) + a
	host.set("yaw", st["from"])
	host.call("sound", "door", z.transform * (mid + W(0, 1.2, 0)), 0.9)
	if not back:
		host.call("set_flag", "fell.mirror")
	host.call("haul_in", "s5", path, 1.7, {"dark": 0.0, "then": func() -> void:
		if not back:
			host.call("toast", "The other side of the glass", "It goes round, and one goes round with it.\n\nIt is dark in here, and smells of wool and lamp oil. There are four windows, three stools, and a coat on a peg that would fit.", 8.0)
		elif bool(host.call("has", "as.other")):
			host.call("toast", "Somebody comes out of the glass", "Nobody looks round. There are two hundred of them, and one more makes no difference.", 7.0)
		else:
			host.call("toast", "Out again", "One's hat is straight.", 5.0)})


# ------------------------------------------------------------------ the two hundred
## one half of a row: its rail, and twelve people
static func _row(k: Kit, j: int, s: float, y0: float) -> void:
	var x := 3.2 - 1.2 * j
	var y := People.RAIL + y0
	var far := 7.62 if j == 0 and s > 0.0 else 7.0
	k.tube("n.iron2", PackedVector3Array([W(x, y, s * 0.80), W(x, y, s * far)]), 0.017, 7, true)
	for zz: float in [0.80, far]:
		k.ball("n.brz", W(x, y, s * zz), 0.028, 8)
	for i in 12:
		var n := j * 24 + (12 if s > 0.0 else 0) + i
		var p := hook_at(j, s, i)
		People.person(k, n, Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.30 * (h1(n, 11) - 0.5)), W(x, y0, p.z)), {"fine": 1 if j == 0 else 0, "hat": h1(n, 12) > 0.10})


## where they stand when they are let down: in the floor a line of brass for every row, and in it a nail of bone for each of them; and through the middle, up to the face, the same matting as before
## those who stand alone
static func _nails(k: Kit) -> void:
	for j in 8:
		var x := 3.2 - 1.2 * j
		for s: float in [-1.0, 1.0]:
			k.quad("n.gilt2", W(x - 0.006, 0.0025, s * 0.84), W(x + 0.006, 0.0025, s * 0.84), W(x + 0.006, 0.0025, s * 7.0), W(x - 0.006, 0.0025, s * 7.0), Vector3.UP)
			for i in 12:
				k.flat("n.bone", _round_at(8, 0.019, V(x, hook_at(j, s, i).z)), 0.0035)
	for j in 4:
		var x1 := 2.55 - 2.06 * j
		k.bx("n.reed", x1 - 2.04, 0.0, -0.47, x1, 0.012, 0.47, 0.0, "b")
		for s: float in [-1.0, 1.0]:
			k.bx("l.turquoise", x1 - 2.04, 0.0, minf(s * 0.47, s * 0.50), x1, 0.014, maxf(s * 0.47, s * 0.50), 0.0, "b")


static func _round_at(n: int, r: float, c: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		out.append(c + V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return out


static func _block(k: Kit) -> String:
	if not k.has_part("block5"):
		var p := k.part("block5", 24.0)
		for zz: float in [-0.026, 0.026]:
			p.bx("n.beam", -0.045, -0.13, zz - 0.007, 0.045, 0.02, zz + 0.007, 0.004)
		p.lathe_z("n.brz", W(0, -0.055, -0.015), 0.038, 0.030, 12, true)
		p.tube("n.iron", PackedVector3Array([W(0, 0.0, 0), W(0, 0.055, 0)]), 0.008, 5)
	return "block5"


static func _crowd(z: Node3D, k: Kit) -> void:
	for j in 8:
		for s: float in [-1.0, 1.0]:
			var x := 3.2 - 1.2 * j
			var lift := 0.34 * j
			if j == 7 and s > 0.0:
				continue
			_row(k, j, s, lift)
			for zz: float in [1.36, 6.76]:
				k.tube("n.rope", PackedVector3Array([W(x, People.RAIL + lift, s * zz), W(x, H - 0.40, s * zz)]), 0.0085, 5)
	# the blocks, and where the ropes go from them: along under the beams to the south wall, and down to their pins
	for j in 8:
		var x := 3.2 - 1.2 * j
		for s: float in [-1.0, 1.0]:
			for zz: float in [1.36, 6.76]:
				k.put(_block(k), k.at(W(x, H - 0.30, s * zz), PI * 0.5))
			var off := 0.035 * s
			k.tube("n.rope", PackedVector3Array([W(x + off, H - 0.318, -6.76 if s < 0.0 else 1.36), W(x + off, H - 0.322, 8.62), W(x + off * 3.0, H - 0.36, 8.655), W(x + off * 4.2, 1.42, 8.655)]), 0.0085, 5)
		k.put(_block(k), k.at(W(x, H - 0.30, 8.62), PI * 0.5))
	# nobody walks through them: the first five rows hang too low
	for s: float in [-1.0, 1.0]:
		k.sol_box(-3.10, 0.0, minf(s * 0.84, s * 6.98), 3.46, 3.2, maxf(s * 0.84, s * 6.98))
	# the empty hook at the end of the first row, with its paper
	var e := W(3.2, People.RAIL, 7.38)
	k.tube("n.iron", PackedVector3Array([e + W(0, 0.022, 0.012), e + W(0, -0.10, 0), e + W(0, -0.14, 0)]), 0.0055, 5)
	k.tube("n.pale", PackedVector3Array([e + W(0, -0.215, -0.19), e + W(0, -0.145, 0.0), e + W(0, -0.215, 0.19)]), 0.012, 6, true)
	var m: RefCounted = z.get("mats")
	var paper: Array = []
	for r in 6:
		var t := r / 5.0
		paper.append(PackedVector3Array([e + W(0.018 + 0.02 * sin(t * 3.0), -0.24 - 0.40 * t, 0.085), e + W(0.026 + 0.02 * sin(t * 3.0), -0.24 - 0.40 * t, 0.0), e + W(0.018 + 0.02 * sin(t * 3.0), -0.24 - 0.40 * t, -0.085)]))
	O.cloth(k, BnMats.page(m, "size5", V(0.17, 0.40), 9, 5, {}), paper)
	k.tube("n.iron", PackedVector3Array([e + W(0.03, -0.245, 0.0), e + W(-0.01, -0.235, 0.0)]), 0.003, 4)
	# (a tailor's tape over it, with a knot for every span)
	var tape := PackedVector3Array([e + W(0.02, -0.75, 0.15), e + W(0.02, -0.24, 0.145), e + W(-0.012, -0.195, 0.14), e + W(-0.03, -0.24, 0.142), e + W(-0.035, -1.02, 0.155)])
	k.tube("w.chalk", tape, 0.0035, 4)
	for y: float in [0.34, 0.48, 0.62, 0.76, 0.90]:
		k.ball("w.chalk", e + W(-0.032, -y, 0.147), 0.008, 5)
	_pockets(z)
	_last_row(z)


## what they have in their pockets
static func _pockets(z: Node3D) -> void:
	var host: Node = z.get("host")
	for q: Array in [
			[0, 1.0, 1, "letter", 1, "A letter, not sent", "It is addressed, and stamped, and has been carried about for some time. Whoever wore this meant to every day."],
			[0, 1.0, 5, "dice", 1, "A pair of dice", "They are honest. He was not, and lost."],
			[0, 1.0, 9, "apricots", 1, "Dried apricots", "In a twist of paper, with a child's drawing of a camel on it. It has six legs."],
			[0, -1.0, 2, "kohl", 1, "A pot of kohl", "And a note: *Less.*"],
			[0, -1.0, 6, "keys", 1, "Some keys", "None of them is for anything in this house. Somewhere people are still climbing in at their own window."],
			[0, -1.0, 10, "qud", 2, "Two quds", "Sewn into the hem, for getting home. He must have known the place."]]:
		var p := hook_at(q[0], q[1], q[2]) + W(0.30, 1.02, 0.0)
		var st := {"got": false}
		z.call("use", p, "Look in the pocket", func(_c: Dictionary) -> bool:
			st["got"] = true
			host.call("give", q[3], q[4])
			host.call("sound", "cloth", z.transform * p, 0.5)
			host.call("toast", q[5], q[6], 6.0)
			return true, {"kind": "take", "reach": 1.35, "only": true, "until": func() -> bool: return bool(st["got"])})


## the southern half of the last row, which can be let down: then one sees how they are made, and what a beggar has in his pocket
static func _last_row(z: Node3D) -> void:
	var host: Node = z.get("host")
	var x := 3.2 - 1.2 * 7
	var lift := 0.34 * 7
	var q := Kit.new()
	_row(q, 7, 1.0, 0.0)
	var row: Node3D = z.call("mover", "LastRow", q, Transform3D(Basis.IDENTITY, W(0, lift, 0)))
	var ropes: Array = []
	for zz: float in [1.36, 6.76]:
		var r := Kit.new()
		r.tube("n.rope", PackedVector3Array([W(0, 0, 0), W(0, -1.0, 0)]), 0.0085, 5)
		var n: Node3D = z.call("mover", "LastRope%d" % ropes.size(), r, Transform3D(Basis.IDENTITY, W(x, H - 0.40, zz)))
		ropes.append(n)
	var st := {"e": 0.0, "to": 0.0}
	var place := func() -> void:
		var y := lift * (1.0 - smoothstep(0.0, 1.0, float(st["e"])))
		row.position.y = y
		for n: Node3D in ropes:
			n.transform.basis = Basis.IDENTITY.scaled(W(1, maxf(0.05, H - 0.40 - People.RAIL - y), 1))
	place.call()
	z.call("tick", func(dt: float) -> void:
		if float(st["e"]) != float(st["to"]):
			st["e"] = move_toward(float(st["e"]), float(st["to"]), dt / 4.0)
			place.call())
	var pin := W(x, 1.20, 8.62)
	z.call("use", pin, "Let the last row down", func(_c: Dictionary) -> bool:
		st["to"] = 1.0
		host.call("sound", "rope", z.transform * W(x, 3.0, 5.0), 0.8)
		host.call("toast", "Twelve people come down", "Slowly, one hand's breadth at a time, and with their faces to the other side. They stop a finger above the floor.\n\nOne of them goes on swinging for longer than the others.", 6.0)
		return true, {"kind": "use", "reach": 1.7, "when": func() -> bool: return float(st["to"]) < 0.5, "until": func() -> bool: return float(st["to"]) > 0.5})
	var got := {"n": 0}
	var bp := hook_at(7, 1.0, 1)
	z.call("use", W(bp.x + 0.32, 1.0, bp.z), "Look in the pocket", func(_c: Dictionary) -> bool:
		got["n"] = 1
		host.call("give", "qud", 5)
		host.call("sound", "coin", z.transform * bp, 0.5)
		host.call("toast", "Five quds", "It is the beggar's. He has more in his pocket than anybody in the house, except the Purse.", 6.0)
		return true, {"kind": "take", "reach": 1.8, "box": [snappedf(bp.x - 0.2, 0.01), 0.9, snappedf(bp.z - 0.1, 0.01), snappedf(bp.x + 0.2, 0.01), 1.1, snappedf(bp.z + 0.1, 0.01)], "until": func() -> bool: return int(got["n"]) > 0 or float(st["e"]) < 0.98})
	# (his coat alone, out of a row that comes down in one)
	z.set_meta("lines", {Things.id_of({"prompt": "Look in the pocket", "p": W(bp.x + 0.32, 1.0, bp.z)}): func() -> Array: return [Things.piece_of(row, AABB(W(bp.x - 0.40, 0.0, bp.z - 0.28), W(0.80, 1.50, 0.56)))]})


# ------------------------------------------------------------------ eight ways of walking
## a sole, its middle at the origin, its toe to -z (part); s: which foot
static func _sole(k: Kit, key: String, s: float) -> String:
	var nm := "sole_%s_%s" % [key, "l" if s < 0.0 else "r"]
	if not k.has_part(nm):
		var p := k.part(nm, 14.0)
		var fore := PackedVector2Array()
		var heel := PackedVector2Array()
		for j in 16:
			var a := TAU * j / 16.0
			fore.append(V(cos(a) * (0.044 - 0.006 * sin(a)) + s * 0.006 * -sin(a), -0.052 + sin(a) * 0.082))
			heel.append(V(cos(a) * 0.029, 0.088 + sin(a) * 0.036))
		p.flat(key, fore, 0.0035)
		p.flat(key, heel, 0.0035)
	return nm


## [stride, how far apart, toes out (radians), how big]; the seventh looks behind him
const GAITS := [[0.62, 0.150, 0.46, 1.0], [0.34, 0.045, 0.04, 0.84], [0.52, 0.075, -0.16, 0.94], [0.80, 0.105, 0.14, 1.08], [0.46, 0.170, 0.34, 1.12], [0.42, 0.085, 0.05, 0.98], [0.60, 0.115, 0.02, 1.0], [0.66, 0.090, 0.10, 1.0]]
const VERDICT := {
	0: ["A lord", "“A tax-gatherer,” says the horn on the wall. “They all walk like that when they mean to be lords. Smaller steps. You have never had to be anywhere.”"],
	3: ["A soldier on leave", "“Better,” says the horn on the wall. “But he would not have looked at the floor.”"],
	6: ["A man with a bad conscience", "The horn on the wall says nothing for some time.\n\n“Very good,” it says."],
}


static func _gait_at(g: int, n: int) -> Vector3:
	return W(4.86 + 0.34 * sin(g * 2.1 + 0.6), 0.0, 8.05 - 2.04 * g - float(GAITS[g][0]) * (n + 0.4))


static func _gaits(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	for g in 8:
		var q: Array = GAITS[g]
		var n := maxi(3, int(1.72 / float(q[0])) + 1)
		for j in n:
			var s := -1.0 if j % 2 == 0 else 1.0
			var p := _gait_at(g, j)
			var yaw := -s * float(q[2])
			if g == 6 and j == n - 1:
				yaw += 2.6      # (he looks round)
			k.put(_sole(k, "n.bone", s), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * float(q[3])), W(p.x + s * float(q[1]), 0.0, p.z)))
		# whose it is: so many dots in a ring
		var c := W(_gait_at(g, 0).x - 0.52, 0.0, 7.62 - 2.04 * g)
		k.push(k.at(c))
		k.band("n.giltb", _ngon(20, 0.115), _ngon(20, 0.098), 0.0035, true)
		for j in g + 1:
			var a := TAU * j / (g + 1.0) - PI * 0.5
			var r := 0.0 if g == 0 else 0.058
			k.push(k.at(W(cos(a) * r, 0, sin(a) * r)))
			k.flat("n.bone", _ngon(10, 0.013), 0.0035)
			k.pop()
		k.pop()
		if not VERDICT.has(g):
			continue
		var mid := _gait_at(g, n / 2)
		z.call("use", W(_gait_at(g, 0).x, 0.05, _gait_at(g, 0).z), "Walk in somebody's steps", func(_c: Dictionary) -> bool:
			var path: Array = []
			for j in n + 1:
				var p := _gait_at(g, j)
				path.append(W(p.x + (float(q[1]) if j % 2 else -float(q[1])) * 0.5, 0.02, p.z))
			host.call("set_flag", "walked.%d" % g)
			host.call("haul_in", "s5", path, 0.62 * n, {"look": W(mid.x, 1.3, _gait_at(g, n + 4).z), "then": func() -> void:
				host.call("toast", VERDICT[g][0], VERDICT[g][1], 7.0)})
			host.call("sound", "tick", z.transform * mid, 0.4)
			return true, {"kind": "use", "reach": 2.4, "name": VERDICT[g][0], "sub": "One of eight, in bone"})
	# and a ninth, in the dust
	for q: Array in [[5.42, 6.15, 0.35], [5.70, 5.78, 0.30], [5.66, 5.38, 0.50], [5.96, 5.10, 0.62], [5.86, 4.78, 0.85], [6.05, 4.50, 1.22]]:
		var s := -1.0 if int(float(q[1]) * 100.0) % 2 == 0 else 1.0
		k.put(_sole(k, "n.dust5", s), Transform3D(Basis(Vector3.UP, -float(q[2])), W(q[0], 0.0, q[1])))


static func _ngon(n: int, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		out.append(V(cos(TAU * j / n) * r, sin(TAU * j / n) * r))
	return out


# ------------------------------------------------------------------ those who stand by themselves
static func _dais(k: Kit, r: float) -> String:
	var nm := "dais5_%d" % roundi(r * 100)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.lathe("n.lac", PackedVector2Array([V(r + 0.02, 0.0), V(r + 0.02, 0.05), V(r + 0.02, 0.05), V(r, 0.055), V(r, 0.115), V(r - 0.01, 0.122), V(0.0, 0.122)]), 32)
		p.lathe("l.turquoise", PackedVector2Array([V(r + 0.003, 0.070), V(r + 0.003, 0.098)]), 32)
		p.sol_cyl(W(0, 0, 0), r + 0.01, 0.122)
	return nm


static func _alone(k: Kit) -> void:
	for j in ALONE.size():
		var q: Array = ALONE[j]
		var kind: String = q[0]
		var big := kind == "sultan"
		var r := 0.74 if big else 0.46
		var x := X0 + 0.24 + r + 0.02
		k.put(_dais(k, r), k.at(W(x, 0, q[1])))
		# a stand for each, of new wood: a foot, a pole, a bar through both shoulders, and a block for the head
		k.lathe_at("n.pale", V(x, q[1]), PackedVector2Array([V(0.150, 0.122), V(0.146, 0.138), V(0.060, 0.156), V(0.030, 0.190), V(0.019, 0.260), V(0.017, 0.90), V(0.017, 1.52)]), 16)
		var yaw := PI * 0.5 + 0.10 * (h1(j, 31) - 0.5)
		if not big:
			var arm: float = float((People.CUT[kind] as Array)[1]) + 0.045
			k.push(k.at(W(x, 0.122, q[1]), yaw))
			k.tube("n.pale", PackedVector3Array([W(-arm, 1.352, 0.0), W(arm, 1.352, 0.0)]), 0.0125, 8, true)
			k.pop()
		People.person(k, 200 + j, Transform3D(Basis(Vector3.UP, yaw), W(x, 0.122, q[1])), {"kind": kind, "pal": 0 if kind != "clerk" else 1, "fine": 1, "hat": kind != "nobody", "stand": true, "tall": 1.0})
		k.sol_cyl(W(x, 0.12, q[1]), 0.30 if not big else 0.62, 1.9)
		# so many dots on a plate, for whoever keeps the book
		k.push(k.at(W(x + r + 0.024, 0.026, q[1]), PI * 0.5))
		var dots := 8 - j
		for n in dots:
			k.lathe_z("n.gilt2", W((n - (dots - 1) * 0.5) * 0.032, 0, 0), 0.009, 0.003, 8)
		k.pop()
	# the doctor's bag; the clerk's scales
	k.push(k.at(W(X0 + 1.02, 0.122, 4.00), 1.1))
	k.bx("n.hide", -0.16, 0.0, -0.075, 0.16, 0.17, 0.075, 0.035)
	k.bx("n.brz", -0.15, 0.165, -0.020, 0.15, 0.185, 0.020, 0.004)
	k.tube("n.hide", Kit.bend(PackedVector3Array([W(-0.08, 0.18, 0), W(-0.06, 0.28, 0), W(0.06, 0.28, 0), W(0.08, 0.18, 0)]), 0.04, 3), 0.010, 6)
	k.pop()
	k.push(k.at(W(X0 + 0.98, 0.66, 2.72), PI * 0.5))
	k.tube("n.brz", PackedVector3Array([W(-0.10, 0.20, 0), W(0.10, 0.20, 0)]), 0.004, 5)
	for s: float in [-1.0, 1.0]:
		k.lathe_at("n.brz", V(s * 0.10, 0.0), PackedVector2Array([V(0.0, -0.012), V(0.026, -0.006), V(0.034, 0.004)]), 10)
		for a: float in [0.4, 2.5, 4.6]:
			k.tube("n.brz", PackedVector3Array([W(s * 0.10 + cos(a) * 0.033, 0.004, sin(a) * 0.033), W(s * 0.10, 0.20, 0)]), 0.0012, 3)
	k.pop()


	# reed on the floor before them, two lengths to either side, bound in the house's turquoise: whoever comes to look has come in from the snow
	for s: float in [-1.0, 1.0]:
		for q: Array in [[1.55, 4.24], [4.26, 6.95]]:
			var z0 := minf(s * float(q[0]), s * float(q[1]))
			var z1 := maxf(s * float(q[0]), s * float(q[1]))
			k.bx("n.reed", -7.08, 0.0, z0, -6.14, 0.012, z1, 0.0, "b")
			for x: float in [-7.10, -6.17]:
				k.bx("c.turquoise", x, 0.0, z0, x + 0.05, 0.0145, z1, 0.0, "b")


## the storey's own of the eight faces, and what people have left it
static func _shrine(k: Kit, m: RefCounted) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(X0, 0, 0)))
	O.niche(k, 2.30, 3.10, 1.05, {"back": "n.lac", "steps": 4, "cove": "k.niche5"})
	k.push(k.at(W(0, 0, 0)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", minf(s * 1.15, s * 1.33), 0.0, 0.0, maxf(s * 1.15, s * 1.33), 3.10, 0.10, 0.012, "nb")
		k.bx("n.giltb", minf(s * 1.15, s * 1.175), 0.0, 0.10, maxf(s * 1.15, s * 1.175), 3.10, 0.112, 0.0, "nb")
	k.bx("n.lac", -1.45, 3.10, 0.0, 1.45, 3.26, 0.13, 0.012, "n")
	k.bx("n.giltb", -1.45, 3.14, 0.0, 1.45, 3.156, 0.138, 0.0, "ntb")
	k.pop()
	k.put(Masks.mask(k, m, "flatterer", 0.58, {}), k.at(W(0, 1.95, -0.62)))
	k.put(P.lowtable(k, 1.70, 0.46, 0.52), k.at(W(0, 0, -0.18)))
	# hand-glasses, face down, as they are given: nobody cares to see himself agreed with
	for j in 7:
		var x := -0.66 + 0.22 * j
		k.push(Transform3D(Basis(Vector3.UP, 0.7 * (h1(j, 41) - 0.5)) * Basis(Vector3.RIGHT, PI * 0.5), W(x, 0.532 + 0.004, -0.14 - 0.08 * (j % 2))))
		k.lathe_z("n.gilt2" if j % 3 else "n.brz", Vector3.ZERO, 0.066, 0.010, 18)
		k.bx("n.lac", -0.010, -0.185, 0.0, 0.010, -0.062, 0.010, 0.003, "")
		k.pop()
	for x: float in [-0.95, 0.95]:
		O.light_butter(k, W(x, 0.09, 0.02), 0.0, 1.5)
	k.pop()


# ------------------------------------------------------------------ the north wall: what a face is finished with
## a beard, by its tapes (part): so long, so full
static func _beard(k: Kit, key: String, l: float, v: int) -> String:
	var nm := "beard5_%s_%d_%d" % [key, roundi(l * 100), v]
	if not k.has_part(nm):
		var p := k.part(nm, 16.0)
		var rows: Array = []
		for r in 9:
			var t := r / 8.0
			var w := 0.082 * pow(1.0 - t, 0.55 + 0.25 * (v % 3)) + 0.006
			var dp := 0.040 * (1.0 - 0.75 * t)
			var row := PackedVector3Array()
			for c in 19:
				var a := TAU * c / 18.0
				var f := 1.0 + 0.10 * sin(a * 7.0 + v + t * 4.0) * (0.3 + t)
				row.append(W(cos(a) * w * f + 0.012 * sin(t * 5.0 + v) * t, -l * t - 0.030 * cos(a) * cos(a) * (1.0 - t) * -1.0, -sin(a) * dp * f + 0.012))
			rows.append(row)
		p.sheet(key, rows, true, -1.0, true)
		for s: float in [-1.0, 1.0]:
			p.tube(key, PackedVector3Array([W(s * 0.004, 0.030, 0.045), W(s * 0.045, 0.026, 0.040), W(s * 0.078, 0.004, 0.022), W(s * 0.088, 0.055, 0.004)]), [0.010, 0.013, 0.012, 0.006], 6, true)
			p.tube("w.chalk", PackedVector3Array([W(s * 0.088, 0.050, 0.004), W(s * 0.030, 0.115, 0.004), W(0, 0.128, 0.004)]), 0.0022, 4)
	return nm


static func _nose(k: Kit, v: int) -> String:
	var nm := "nose5_%d" % (v % 5)
	if not k.has_part(nm):
		var p := k.part(nm, 9.0)
		var w: float = [0.017, 0.021, 0.026, 0.018, 0.023][v % 5]
		var l: float = [0.052, 0.046, 0.044, 0.060, 0.050][v % 5]
		var hook: float = [0.0, 0.3, -0.35, 0.7, -0.6][v % 5]
		var rows: Array = []
		for r in 8:
			var t := r / 7.0      # (its bridge to its tip; it lies on its back)
			var row := PackedVector3Array()
			var hw := w * lerpf(0.42, 1.0, smoothstep(0.25, 0.85, t)) * (1.0 - 0.45 * smoothstep(0.88, 1.0, t))
			var hh := 0.024 * lerpf(0.30, 1.0, pow(t, 1.1)) * (1.0 + hook * 0.35 * sin(PI * t)) * (1.0 - 0.85 * smoothstep(0.86, 1.0, t))
			for c in 9:
				var a := PI * c / 8.0
				row.append(W(cos(a) * hw, sin(a) * hh, (t - 0.5) * l))
			rows.append(row)
		p.sheet("n.wax", rows, false, 1.0, true)
	return nm


static func _north(k: Kit) -> void:
	k.push(k.at(W(0, 0, -ZH)))
	# a long press under everything, on a shelf of shoes
	var a := -5.40
	var b := 4.40
	k.sb("n.lac", a, 0.34, 0.03, b, 0.82, 0.44, 0.010)
	k.sb("n.lac", a - 0.03, 0.82, 0.03, b + 0.03, 0.862, 0.48, 0.010)
	k.bx("n.lac", a, 0.0, 0.03, b, 0.07, 0.42, 0.008, "b")
	k.bx("n.giltb", a, 0.795, 0.03, b, 0.806, 0.446, 0.0, "ntb")
	var n := 14
	for j in n:
		var x0 := lerpf(a, b, float(j) / n) + 0.025
		var x1 := lerpf(a, b, float(j + 1) / n) - 0.025
		k.bx("n.lac2", x0, 0.39, 0.44, x1, 0.77, 0.452, 0.004, "n")
		k.bx("l.turquoise", x0 + 0.03, 0.735, 0.452, x1 - 0.03, 0.745, 0.456, 0.0, "n")
		k.lathe_z("n.gilt2", W((x0 + x1) * 0.5, 0.60, 0.452), 0.017, 0.018, 10)
		if j > 0:
			k.bx("n.lac", x0 - 0.045, 0.07, 0.05, x0 - 0.005, 0.34, 0.42, 0.004, "tb")
		for q in 2:
			if h1(j, 51 + q) > 0.12:
				k.put(P.pair(k, j * 2 + q * 5), k.at(W(lerpf(x0, x1, 0.27 + 0.46 * q), 0.071, 0.13), 0.12 * (h1(j, 53 + q) - 0.5)))
	# seven hats on seven heads
	for j in 7:
		var x := -5.0 + 0.68 * j
		k.push(k.at(W(x, 0.862, 0.24)))
		k.lathe("n.pale", PackedVector2Array([V(0.075, 0.0), V(0.070, 0.012), V(0.030, 0.022), V(0.026, 0.10), V(0.045, 0.14), V(0.076, 0.21), V(0.080, 0.27), V(0.062, 0.33), V(0.0, 0.355)]), 14)
		var kind: String = ["drover", "clerk", "soldier", "lord", "bride", "servant", "doctor"][j]
		k.put(People.hat(k, kind, j), k.at(W(0, 0.270 - 1.688, -0.028)))
		k.pop()
	# the beards over them, on a rail, from a week's to a hermit's
	k.tube("n.brz", PackedVector3Array([W(-5.30, 2.86, 0.10), W(-0.55, 2.86, 0.10)]), 0.012, 7, true)
	for j in 14:
		var t := j / 13.0
		var l := 0.05 + 1.18 * pow(t, 1.7)
		var x := lerpf(-5.12, -0.75, pow(t, 0.92))
		k.put(_beard(k, ["c.fur", "w.fox", "c.fur", "w.grizzle"][j % 4], snappedf(l, 0.01), j), k.at(W(x, 2.735, 0.075), 0.10 * (h1(j, 55) - 0.5)))
	# the noses, in a tray lined with felt; one place is empty
	k.bx("n.lac", -0.27, 0.862, 0.09, 1.71, 0.885, 0.42, 0.004, "b")
	k.quad("c.turquoise", W(-0.24, 0.890, 0.40), W(1.68, 0.890, 0.40), W(1.68, 0.890, 0.11), W(-0.24, 0.890, 0.11), Vector3.UP)
	for e: Array in [[-0.27, 0.40, 1.71, 0.42], [-0.27, 0.09, 1.71, 0.11], [-0.27, 0.09, -0.245, 0.42], [1.685, 0.09, 1.71, 0.42]]:
		k.bx("n.lac", e[0], 0.88, e[1], e[2], 0.905, e[3], 0.003, "b")
	for r in 4:
		for c in 8:
			if r == 2 and c == 5:
				continue
			k.put(_nose(k, r * 3 + c * 7), k.at(W(-0.10 + 0.235 * c, 0.887, 0.145 + 0.072 * r), 0.25 * (h1(r * 8 + c, 57) - 0.5)))
	# the moustaches, on a board of chalk-white cloth: down, up, both; and at the head of it a place with a pin and nothing on it
	k.bx("n.lac", -0.32, 1.42, 0.03, 1.76, 2.64, 0.055, 0.006, "n")
	k.quad("w.chalk", W(-0.26, 1.48, 0.057), W(1.70, 1.48, 0.057), W(1.70, 2.58, 0.057), W(-0.26, 2.58, 0.057), Vector3.BACK)
	for r in 4:
		var y := 1.66 + 0.24 * r
		var m: int = [6, 5, 4, 1][r]
		for c in m:
			var x := 0.72 + (c - (m - 1) * 0.5) * 0.31
			k.tube("n.iron", PackedVector3Array([W(x, y + 0.018, 0.057), W(x, y + 0.018, 0.078)]), 0.002, 4)
			if r == 3:
				continue
			var up: float = [-1.0, 1.0, 0.3][r]
			var len := 0.055 + 0.012 * c
			for s: float in [-1.0, 1.0]:
				k.tube(["c.fur", "w.fox", "w.grizzle"][(c + r) % 3], Kit.bend(PackedVector3Array([W(x + s * 0.003, y, 0.070), W(x + s * len * 0.6, y - 0.010 + 0.006 * up, 0.074), W(x + s * len, y + up * 0.018, 0.070), W(x + s * (len + (0.020 if r != 2 else 0.030)), y + (up if r != 2 else -1.0) * 0.050, 0.068)]), 0.02, 3), 0.0078, 6, true)
	# paints and brushes, and a small glass that is only a glass
	for j in 9:
		var x := 2.42 + 0.205 * j
		var r := 0.030 + 0.012 * h1(j, 61)
		var h := 0.05 + 0.06 * h1(j, 62)
		k.lathe_at(["n.white", "n.brz", "l.turquoise"][j % 3], V(x, 0.17 + 0.05 * (j % 2)), PackedVector2Array([V(r * 0.8, 0.862), V(r, 0.862 + h * 0.4), V(r * 0.85, 0.862 + h), V(r * 0.6, 0.862 + h), V(0.0, 0.862 + h * 0.9)]), 12)
	k.lathe_at("n.pale", V(4.20, 0.30), PackedVector2Array([V(0.045, 0.862), V(0.050, 0.95), V(0.043, 0.95), V(0.0, 0.93)]), 12)
	for j in 7:
		var q := TAU * j / 7.0
		k.tube("n.pale" if j % 2 else "n.tar", PackedVector3Array([W(4.20 + 0.018 * cos(q), 0.93, 0.30 + 0.018 * sin(q)), W(4.20 + 0.052 * cos(q), 1.10 + 0.03 * h1(j, 63), 0.30 + 0.052 * sin(q))]), 0.0035, 4)
	for x: float in [-5.32, 1.96, 4.33]:
		O.light_butter(k, W(x, 0.862, 0.14), 0.0, 1.1)
	k.pop()


# ------------------------------------------------------------------ the south wall: the ropes, and the tailor
static func _south(z: Node3D, k: Kit) -> void:
	# the rail, and a pin for every half of a row
	k.sb("n.lac", -5.62, 1.02, 8.56, 3.62, 1.10, 8.74, 0.010)
	k.bx("n.giltb", -5.62, 1.05, 8.552, 3.62, 1.064, 8.748, 0.0, "tb")
	for x: float in [-5.56, -3.40, -1.0, 1.4, 3.56]:
		k.sb("n.lac", x - 0.045, 0.0, 8.60, x + 0.045, 1.02, 8.70, 0.010)
		k.bx("n.lac", x - 0.03, 0.86, 8.70, x + 0.03, 0.94, ZH, 0.006, "s")
	for j in 8:
		for s: float in [-1.0, 1.0]:
			var x := 3.2 - 1.2 * j + 0.147 * s
			k.tube("n.pale", PackedVector3Array([W(x, 0.86, 8.65), W(x, 1.00, 8.65), W(x, 1.12, 8.65), W(x, 1.30, 8.65)]), [0.012, 0.015, 0.024, 0.017], 7, true)
			k.put(P.rope(k, 0.13, "n.rope"), Transform3D(Basis(Vector3.UP, PI), W(x, 1.13, 8.585)))
			k.push(k.at(W(x, 0.80, 8.548), PI))
			k.bx("l.turquoise" if s > 0.0 else "n.bone", -0.026, -0.045, 0.0, 0.026, 0.045, 0.006, 0.002)
			for n in j + 1:
				k.lathe_z("n.tar", W(-0.012 + 0.012 * (n % 3), 0.026 - 0.018 * (n / 3), 0.006), 0.0035, 0.001, 6)
			k.pop()
	# before it, the tailor: a low board to sit on cross-legged, bolts of cloth, and what he has in hand
	k.push(k.at(W(-3.55, 0, 8.05)))
	k.sb("n.plank", -1.05, 0.38, -0.42, 1.05, 0.45, 0.42, 0.010)
	for x: float in [-0.95, 0.95]:
		k.bx("n.beam", x - 0.05, 0.0, -0.36, x + 0.05, 0.38, 0.36, 0.008, "tb")
	k.push(k.at(W(-0.20, 0.45, -0.02)))
	k.put(P.seat(k, "c.black"), k.at(Vector3.ZERO, PI))
	k.pop()
	for j in 5:
		var key: String = ["w.slate", "c.turquoise", "w.dun", "w.broc", "w.brown"][j]
		var y := 0.505 + (0.105 if j > 2 else 0.0)
		var x := 0.62 + 0.115 * (j % 3) + (0.057 if j > 2 else 0.0)
		k.tube(key, PackedVector3Array([W(x, y, -0.34), W(x, y, 0.34)]), 0.054, 12, true)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.62, 0.458, 0.24), W(-0.50, 0.458, 0.10), W(-0.42, 0.458, 0.14), W(-0.45, 0.458, 0.22), W(-0.55, 0.458, 0.06)]), 0.02, 2), 0.005, 5)
	k.pop()
	# a coat on a body of straw: half of it is only tacked, and there is a black pin through the sleeve
	k.push(k.at(W(-1.90, 0, 8.05), PI + 0.25))
	k.lathe("n.beam", PackedVector2Array([V(0.20, 0.0), V(0.19, 0.03), V(0.04, 0.06), V(0.028, 0.10), V(0.028, 0.86)]), 14)
	k.lathe("c.sack", PackedVector2Array([V(0.10, 0.84), V(0.165, 0.90), V(0.150, 1.02), V(0.172, 1.22), V(0.165, 1.36), V(0.075, 1.45), V(0.055, 1.50), V(0.0, 1.51)]), 18)
	k.put(People.coat(k, "nobody", 0, 1), k.at(W(0, 0, 0.0)))
	k.tube("n.tar", PackedVector3Array([W(0.33, 1.02, 0.02), W(0.19, 1.075, 0.10)]), [0.0011, 0.0024], 5, true)
	k.sol_cyl(Vector3.ZERO, 0.26, 1.5)
	k.pop()
	assert(z != null)


# ------------------------------------------------------------------ the south-west corner: the Tongue's hands
static func _study(k: Kit) -> void:
	# pigeon-holes, forty, and in most of them somebody's letters
	k.push(Transform3D(Basis(Vector3.UP, PI), W(-7.60, 0, ZH)))
	var hw := 1.32
	k.sb("n.lac", -hw - 0.05, 0.90, 0.0, hw + 0.05, 0.95, 0.30, 0.006)
	k.bx("n.lac", -hw - 0.05, 2.95, 0.0, hw + 0.05, 3.02, 0.32, 0.008, "n")
	k.bx("n.giltb", -hw - 0.05, 2.975, 0.0, hw + 0.05, 2.99, 0.327, 0.0, "ntb")
	k.quad("n.tar", W(-hw, 0.95, 0.012), W(hw, 0.95, 0.012), W(hw, 2.95, 0.012), W(-hw, 2.95, 0.012), Vector3.BACK)
	for c in 9:
		var x := lerpf(-hw, hw, c / 8.0)
		k.bx("n.lac", x - 0.012, 0.95, 0.0, x + 0.012, 2.95, 0.29, 0.0, "ntb")
	for r in range(1, 5):
		var y := 0.95 + 0.40 * r
		k.bx("n.lac", -hw, y - 0.010, 0.0, hw, y + 0.010, 0.285, 0.0, "new")
	for r in 5:
		for c in 8:
			var i := r * 8 + c
			var f := h1(i, 71)
			if f < 0.16:
				continue
			var x := lerpf(-hw, hw, (c + 0.5) / 8.0)
			var y := 0.96 + 0.40 * r
			if f < 0.55:      # rolls
				for q in 3 + int(f * 8.0):
					var u := V(-0.10 + 0.05 * (q % 5), 0.028 + 0.046 * (q / 5))
					k.tube(["parch", "w.chalk", "parch"][q % 3], PackedVector3Array([W(x + u.x, y + u.y, 0.03), W(x + u.x, y + u.y, 0.20 + 0.06 * h1(i * 7 + q, 72))]), 0.021, 8, true)
			else:      # bundles, tied
				var h := 0.06 + 0.20 * h1(i, 73)
				k.bx("parch", x - 0.10, y, 0.03, x + 0.09, y + h, 0.24, 0.004, "nb")
				k.bx("c.turquoise" if i % 3 == 0 else "n.ropek", x - 0.015, y, 0.03, x - 0.004, y + h + 0.002, 0.243, 0.0, "nb")
	k.pop()
	# a low table before them; a lamp, a tray, the seals; and a glass no bigger than a hand, so that one sees who comes in
	k.put(P.lowtable(k, 2.10, 0.66, 0.50), k.at(W(-7.60, 0, 8.45)))
	k.put(P.seat(k, "c.turquoise"), k.at(W(-7.60, 0, 7.62)))
	for j in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.5 * (h1(j, 75) - 0.5)), W(-7.25 + 0.03 * j, 0.502 + 0.0022 * j, 8.45)))
		k.bx("parch", -0.13, 0.0, -0.10, 0.13, 0.0020, 0.10, 0.0, "b")
		k.pop()
	k.bx("n.lac", -8.62, 0.50, 8.26, -8.08, 0.535, 8.66, 0.005, "b")
	for r in 5:
		for c in 6:
			var p := V(-8.56 + 0.084 * c, 8.30 + 0.078 * r)
			var h := 0.055 + 0.05 * h1(r * 6 + c, 77)
			k.lathe_at(["n.bone", "l.turquoise", "n.bas", "n.white"][(r * 5 + c * 3) % 4], p, PackedVector2Array([V(0.020, 0.535), V(0.020, 0.535 + h * 0.55), V(0.011, 0.535 + h * 0.70), V(0.016, 0.535 + h * 0.9), V(0.0, 0.535 + h)]), 8)
	k.push(k.at(W(-7.05, 0.50, 8.62), PI + 0.35))
	k.bx("n.brz", -0.006, 0.0, -0.05, 0.006, 0.06, 0.0, 0.0)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.18), W(0, 0.15, 0)))
	k.lathe_z("n.brz", W(0, 0, -0.008), 0.092, 0.012, 20)
	k.lathe_z("n.ninth5", W(0, 0, 0.004), 0.080, 0.002, 20)
	k.pop()
	k.pop()
	k.put(O.hexlamp(k, 2.35, 0.17, 0.32, "p.oil"), k.at(W(-7.60, H - 0.10, 7.90)))


## the north-west corner: a screen, and a cushion on either side of it
static func _guests(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(-7.50, 0, -8.42)))
	O.screen(k, "x.step", -0.70, 0.42, 0.72, 1.86, 0.0, {"frame": 0.07, "solid": true})
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	k.quad("x.step", W(-0.72, 0.42, 0.012), W(0.70, 0.42, 0.012), W(0.70, 1.86, 0.012), W(-0.72, 1.86, 0.012), Vector3.BACK)
	k.pop()
	k.bx("n.lac", -0.77, 0.0, -0.05, 0.79, 0.35, 0.05, 0.010, "b")
	k.quad("h.black", W(-0.70, 0.42, 0.003), W(0.72, 0.42, 0.003), W(0.72, 1.86, 0.003), W(-0.70, 1.86, 0.003), Vector3.BACK)
	k.quad("h.black", W(0.72, 0.42, 0.006), W(-0.70, 0.42, 0.006), W(-0.70, 1.86, 0.006), W(0.72, 1.86, 0.006), Vector3.FORWARD)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(-7.50 + s * 0.98, 0, -8.25), -s * PI * 0.5))
		P.cushion(k, 0.62, 0.10, "c.turquoise" if s < 0.0 else "w.slate", "n.giltb")
		k.pop()
		k.put(P.lowtable(k, 0.42, 0.26, 0.24), k.at(W(-7.50 + s * 1.02, 0, -8.90)))
		O.light_butter(k, W(-7.50 + s * 1.02, 0.24, -8.90), 0.0, 1.1)


## eight horns in the wall beside the way in: a school of voices. And where they were, a curtain out of the same theatre as the ropes: nobody has asked what is behind it. It is a wall
static func _voices(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var at := Transform3D(Basis(Vector3.UP, PI), W(4.05, 0, ZH))
	k.push(at)
	k.bx("n.lac", -0.41, 0.93, 0.0, 0.41, 2.82, 0.045, 0.010, "n")
	k.sol_box(-0.40, 0.95, 0.0, 0.40, 2.80, 0.20)
	for e: Array in [[-0.38, 0.97, 0.38, 0.982], [-0.38, 2.768, 0.38, 2.78], [-0.38, 0.97, -0.368, 2.78], [0.368, 0.97, 0.38, 2.78]]:
		k.bx("n.giltb", e[0], e[1], 0.045, e[2], e[3], 0.050, 0.0, "n")
	for j in 8:
		var x := -0.19 + 0.38 * (j % 2)
		var y := 1.24 + 0.44 * (j / 2)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(x, y, 0.045)))      # (its axis out of the wall)
		k.lathe("n.gilt2" if j != 7 else "n.brz", PackedVector2Array([V(0.022, 0.0), V(0.018, 0.05), V(0.026, 0.10), V(0.052, 0.145), V(0.098, 0.172), V(0.104, 0.176)]), 20)
		k.lathe("n.tar", PackedVector2Array([V(0.104, 0.176), V(0.098, 0.172), V(0.052, 0.145), V(0.026, 0.10), V(0.018, 0.05), V(0.0, 0.05)]), 20)
		k.pop()
		for n in j + 1:
			k.lathe_z("n.bone", W(x + (n - j * 0.5) * 0.020, y - 0.150, 0.045), 0.0055, 0.002, 6)
	k.pop()
	# the curtain: from the pelmet to the floor, in pleats; its hem is brocade
	for q: Array in [["c.turquoise", 2.93, 0.03, 0.0, 6], ["w.broc", 0.30, 0.16, 0.005, 2]]:
		var rows: Array = []
		var n := 132
		for r in int(q[4]):
			var y := lerpf(q[1], q[2], r / (float(q[4]) - 1.0))
			var t := (2.93 - y) / 2.90
			var row := PackedVector3Array()
			for c in n + 1:
				var u := float(c) / n
				var a := u * 19.0 * TAU
				row.append(W(6.305 - float(q[3]) + (0.026 + 0.028 * t) * sin(a + 0.6 * sin(u * 23.0) + 0.8 * t) + 0.012 * t * sin(u * 7.0), y, lerpf(6.02, 8.88, u)))
			rows.append(row)
		k.sheet(q[0], rows, false, -1.0)      # (its columns run south, rows down: outward is to -x)
	var st := {"n": 0}
	var says := [
		["“Good evening,” one says", "The horn considers it.\n\n“No,” it says. “A clerk breathes in first.”"],
		["“Good evening,” one says", "“That was a priest,” says the horn. “We have enough priests.”"],
		["“Good evening,” one says", "“Lower,” says the horn. “You are asking me for something. A butcher is not asking.”"],
		["“Good evening,” one says", "There is a silence.\n\n“Who is that?” says the horn, in quite another voice. “That was very like somebody.”"]]
	z.call("use", at * W(0, 1.60, 0.14), "Speak into the horn", func(_c: Dictionary) -> bool:
		var q: Array = says[int(st["n"]) % 4]
		st["n"] = int(st["n"]) + 1
		host.call("sound", "horn", z.transform * at * W(0, 1.6, 0), 0.35)
		host.call("toast", q[0], q[1], 6.0)
		return true, {"kind": "use", "reach": 1.4})
	# the hook for the storey's thread, by the first glass
	P.hook(z, k, W(X1 - 0.002, 1.46, 5.72), -PI * 0.5, "turquoise", "The hook takes it. Behind four of the glasses something is let down into its place.")


# ------------------------------------------------------------------ behind the glasses
static func _behind(z: Node3D, k: Kit, st: Dictionary) -> void:
	var host: Node = z.get("host")
	var ab := {"at": V(7.6, 0)}
	k.wall("n.tar5", V(X3, -6.6), V(X3, 5.4), 0.4, 0.0, 5.52, [], ab)
	k.wall("n.tar5", V(X2, 5.4), V(X3, 5.4), 0.3, 0.0, H + 0.05, [], ab)
	k.wall("n.tar5", V(X2, -6.6), V(X3, -6.6), 0.3, 0.0, H + 0.05, [], ab)
	k.flat("n.plank5", rect(X2 - 0.02, -1.20, X3 + 0.02, 5.42), H, false)
	k.flat("n.plank5", rect(X2 - 0.02, -6.62, X3 + 0.02, HEADZ), H, false)
	# the edge of the floor above, round the hole one goes up through
	k.quad("n.lac", W(X2, H, -1.20), W(X3, H, -1.20), W(X3, 5.5, -1.20), W(X2, 5.5, -1.20), Vector3.FORWARD)
	k.quad("n.lac", W(X2, H, HEADZ), W(X3, H, HEADZ), W(X3, 5.48, HEADZ), W(X2, 5.48, HEADZ), Vector3.BACK)
	k.quad("n.lac", W(X2 + 0.003, H - 0.1, HEADZ), W(X2 + 0.003, H - 0.1, -1.20), W(X2 + 0.003, 5.5, -1.20), W(X2 + 0.003, 5.5, HEADZ), Vector3.RIGHT)
	# the boxes behind the three windows: a wall between them and the stair, and one between each
	var bx := 7.14
	k.wall("n.tar5", V(bx, 3.62), V(bx, -0.62), 0.05, 0.0, 2.44, [], {"at": V(6.9, 1.0), "back": true, "backkey": "n.tar5", "solid": true})
	k.quad("n.tar5", W(bx + 0.02, 0, 3.62), W(bx + 0.05, 0, 3.62), W(bx + 0.05, 2.44, 3.62), W(bx + 0.02, 2.44, 3.62), Vector3.BACK)      # (its end)
	k.wall("n.plank5", V(bx + 0.02, 3.62), V(bx + 0.02, LANDZ - 0.02), 0.03, 2.40, H + 0.05, [], {"at": V(8.0, 1.0)})
	k.wall("n.plank5", V(X2 - 0.004, 5.4), V(X2 - 0.004, -1.6), 0.02, 2.40, H + 0.05, [], {"at": V(8.0, 1.0)})
	k.flat("n.tar5", rect(X1 + 0.05, -0.62, bx + 0.02, 3.62), 2.42, false)
	k.flat("n.tar5", rect(X2 - 0.01, LANDZ, bx + 0.03, 3.62), 2.46, true)
	for zz: float in [3.60, 2.13, 0.65, -0.62]:
		k.sb("n.tar5", X1 + 0.10, 0.0, zz - 0.02, bx + 0.02, 2.44, zz + 0.02, 0.0, "b")
	# the stair: sixteen, a landing, seventeen; the risers are blue, for the storey they go to
	var w0 := X3 - bx - 0.03
	k.stair("n.plank5", X3 - w0 * 0.5, 0.0, FOOT, w0, RISE, RUN, 16, {"nose": "n.iron"})
	k.bx("n.plank5", X2 - 0.02, LANDY - 0.16, LANDZ - 1.0, X3 + 0.02, LANDY - 0.002, LANDZ + 0.03, 0.0, "t")
	k.flat("f.boardk", rect(X2 - 0.02, LANDZ - 1.03, X3 + 0.02, LANDZ + 0.02), LANDY)
	k.sol_box(X2 - 0.02, LANDY - 0.18, LANDZ - 1.03, X3 + 0.02, LANDY, LANDZ + 0.02)
	k.stair("n.plank5", (X2 + X3) * 0.5, LANDY, LANDZ - 1.0, X3 - X2, RISE, RUN, 17, {"nose": "n.iron", "open": true})
	for q: Array in [[16, FOOT, 0.0, X3 - w0, X3], [17, LANDZ - 1.0, LANDY, X2, X3]]:
		for j in int(q[0]):
			var zz := float(q[1]) - RUN * j + 0.004
			var y := float(q[2]) + RISE * j
			if int(q[0]) == 17 and j == 16:      # (the last: a slit under the floor of the storey above, and its light comes through: whoever sits here knows by it that somebody is awake)
				k.panel("k.blue", W(float(q[3]) + 0.04, y + 0.045, zz), W(float(q[4]) - 0.04, y + 0.045, zz), W(float(q[4]) - 0.04, y + 0.100, zz), W(float(q[3]) + 0.04, y + 0.100, zz), Vector3.BACK)
				continue
			k.quad("l.blue", W(float(q[3]) + 0.07, y + 0.030, zz), W(float(q[4]) - 0.07, y + 0.030, zz), W(float(q[4]) - 0.07, y + RISE - 0.056, zz), W(float(q[3]) + 0.07, y + RISE - 0.056, zz), Vector3.BACK)
	k.tube("n.ropek", PackedVector3Array([W(X3 - 0.06, 0.96, FOOT + 0.25), W(X3 - 0.06, LANDY + 0.96, LANDZ + 0.1), W(X3 - 0.06, LANDY + 0.96, LANDZ - 1.0), W(X3 - 0.06, 5.5 + 0.92, HEADZ + 0.12)]), 0.016, 7, true)
	for q: Array in [[FOOT + 0.2, 1.0], [1.6, 2.30], [LANDZ - 0.1, 3.60], [-3.0, 4.52], [-5.2, 5.88]]:
		k.tube("n.iron", PackedVector3Array([W(X3, float(q[1]) - 0.04, q[0]), W(X3 - 0.06, float(q[1]) - 0.04, q[0])]), 0.008, 5)
	# ---- under it: where the watchers sit
	k.wall("n.tar5", V(X2, -0.63), V(X3, -0.63), 0.05, 0.0, LANDY - 0.10, [], {"at": V(7.6, -3.0), "solid": true})
	var y0 := LANDY - 0.40
	k.quad("n.plank5", W(X2, y0, LANDZ - 0.98), W(X3, y0, LANDZ - 0.98), W(X3, y0 + 17.0 * RISE, HEADZ), W(X2, y0 + 17.0 * RISE, HEADZ), W(0, -0.85, -0.52).normalized())
	k.quad("n.plank5", W(X2, LANDY - 0.17, -0.60), W(X3, LANDY - 0.17, -0.60), W(X3, LANDY - 0.17, LANDZ - 1.0), W(X2, LANDY - 0.17, LANDZ - 1.0), Vector3.DOWN)
	for q: Array in [[7.22, -1.95, 0.4], [7.20, -3.40, 2.0], [7.26, -5.20, 1.1]]:
		k.put(P.stool(k), k.at(W(q[0], 0.0, q[1]), q[2]))
	# felt over the floor, so that nobody hears them; a shelf with the book, a lamp with a hood toward the glass
	k.flat("n.felt", rect(X2 + 0.08, -6.52, X3 - 0.08, -0.72), 0.012)
	k.sb("n.lac", X3 - 0.42, 0.92, -6.35, X3, 0.96, -5.20, 0.006)
	for zz: float in [-6.15, -5.40]:
		k.bx("n.lac", X3 - 0.36, 0.74, zz - 0.02, X3, 0.92, zz + 0.02, 0.0, "te")
	k.push(k.at(W(X3 - 0.20, 0.962, -5.95), -PI * 0.5 + 0.12))
	k.bx("n.hide", -0.15, 0.0, -0.11, 0.15, 0.012, 0.11, 0.003, "b")
	k.bx("parch", -0.143, 0.012, -0.104, -0.002, 0.036, 0.104, 0.004, "b")
	k.bx("parch", 0.002, 0.012, -0.104, 0.143, 0.030, 0.104, 0.004, "b")
	k.pop()
	k.tube("n.ropek", PackedVector3Array([W(X3 - 0.02, 1.30, -6.05), W(X3 - 0.08, 1.05, -6.05), W(X3 - 0.12, 0.985, -5.98)]), 0.0035, 4)
	O.light_butter(k, W(X3 - 0.20, 0.962, -5.62), 0.0, 1.0)
	k.bx("n.iron", X3 - 0.36, 0.962, -5.72, X3 - 0.352, 1.20, -5.52, 0.0, "")
	# three faces on the wall, that have been put off for the night
	for j in 3:
		k.put(People.face(k, [1, 0, 2][j], 1), Transform3D(Basis(Vector3.UP, -PI * 0.5), W(X3 - 0.05, 0.02 + 0.05 * (j % 2), -4.55 + 0.34 * j)))
	# and a coat, on a peg, that would fit
	var q := Kit.new()
	People.person(q, 77, Transform3D.IDENTITY, {"kind": "clerk", "pal": 1, "fine": 1})
	var peg := Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.25), W(X3 - 0.42, 0.05, -2.42))
	var him: Node3D = z.call("mover", "Somebody'sCoat", q, peg)
	k.tube("n.iron", PackedVector3Array([W(X3, People.RAIL + 0.06, -2.42), W(X3 - 0.36, People.RAIL + 0.06, -2.42), W(X3 - 0.42, People.RAIL + 0.055, -2.42), W(X3 - 0.42, People.RAIL + 0.10, -2.42)]), 0.010, 6)
	z.call("use", peg * W(0, 1.25, 0.26), "Put him on", func(_c: Dictionary) -> bool:
		him.visible = false
		host.call("set_flag", "as.other")
		host.call("sound", "cloth", z.transform * peg.origin, 0.9)
		host.call("give", "pass", 1)
		host.call("toast", "Somebody", "It fits. A paper is pinned in the sleeve, with one's height on it and the length of one's arm, and the date is last week's.\n\nOne sells tin spoons. One has a bad eye. There is a pass in the pocket that says so.", 9.0)
		return true, {"kind": "use", "reach": 1.7, "until": func() -> bool: return bool(host.call("has", "as.other"))})
	assert(st != null)
	# the house's own stair, behind a ninth glass at the end of the aisle, which shows nothing
	Way.build(z, k, 5, func(p: Kit, side: int) -> void:
		if side == 1:
			p.bx("n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")
			return
		p.quad("n.lac", W(-0.47, 0, 0), W(0.47, 0, 0), W(0.47, 2.088, 0), W(-0.47, 2.088, 0), Vector3.BACK)
		for s: float in [-1.0, 1.0]:
			p.bx("n.lac", minf(s * 0.36, s * 0.47), 0.0, 0.0, maxf(s * 0.36, s * 0.47), 2.088, 0.055, 0.008, "nb")
			p.bx("n.giltb", minf(s * 0.36, s * 0.373), 0.10, 0.055, maxf(s * 0.36, s * 0.373), 1.98, 0.062, 0.0, "n")
		p.bx("n.lac", -0.36, 0.0, 0.0, 0.36, 0.10, 0.055, 0.008, "nb")
		p.bx("n.lac", -0.36, 1.98, 0.0, 0.36, 2.088, 0.055, 0.008, "n")
		p.quad("n.ninth5", W(-0.36, 0.10, 0.018), W(0.36, 0.10, 0.018), W(0.36, 1.98, 0.018), W(-0.36, 1.98, 0.018), Vector3.BACK), {"prompt": "Push the ninth glass", "name": "A ninth glass", "sub": "It is black, and one is in it", "deep": 1.0, "t": 0.10,
			"dress": [["faces", 3.0, 1.0], ["shoes", 7.4, 1.0], ["cloaks", 9.2, 1.0]]})


# ------------------------------------------------------------------ the lamps
## a small paper lamp for the floor (part)
static func _low(k: Kit) -> String:
	if not k.has_part("low5"):
		var p := k.part("low5", 0.0)
		k.shadeless("low5")
		p.bx("n.lac", -0.11, 0.0, -0.11, 0.11, 0.035, 0.11, 0.006, "b")
		p.lathe("p.bone", PackedVector2Array([V(0.080, 0.035), V(0.092, 0.09), V(0.092, 0.20), V(0.080, 0.255)]), 16)
		p.lathe("n.lac", PackedVector2Array([V(0.086, 0.250), V(0.092, 0.262), V(0.060, 0.268), V(0.0, 0.270)]), 16)
	return "low5"


static func _light(z: Node3D, k: Kit) -> void:
	# the glasses' lamps, four and four together: they light two hundred faces
	for c: float in [3.61, 0.65, -2.31, -5.26]:
		z.call("area", W(X1 - 0.47, 1.35, c), W(-1, 0, 0), 2.5, 1.9, WARM, 1.35, 14.0, {"shadow": true, "spec": 0.0, "fog": 0.12, "att": 0.7, "blur": 1.3})
	# ... and the frames they stand on
	for j in 9:
		z.call("omni", bay(j) * W(0, 1.42, 0.46) if j < 8 else W(X1 - 0.46, 1.42, -7.1), WARM, 0.42, 3.0, {"shadow": false, "nogi": true, "spec": 0.05, "fog": 0.0, "att": 0.7, "name": "Rim%d" % j})
	# what the steps of the ceiling let down
	z.call("area", W(4.88, H + 0.34, 0), Vector3.DOWN, 1.4, 15.0, Color(0.50, 1.0, 0.92), 0.10, 7.0, {"spec": 0.0, "fog": 0.0, "att": 0.5})
	# ... and what comes through the panes into the closet behind them
	z.call("area", W(X2 + 0.03, 1.45, -0.6), W(1, 0, 0), 11.4, 1.9, WARM, 0.26, 3.4, {"spec": 0.0, "fog": 0.0, "att": 0.5})
	z.call("area", W(-6.75, H - 0.45, 0), Vector3.DOWN, 3.2, 17.0, Color(0.50, 1.0, 0.92), 0.075, 6.5, {"spec": 0.0, "fog": 0.0, "att": 0.4})
	# on the floor of the way through the middle: they stand under the coats, and one sees into them
	for q: Array in [[1.50, 1.02], [-0.90, -1.02], [-3.40, 1.02], [-3.95, -1.10], [-3.70, 4.40], [-3.70, -4.40]]:
		k.put(_low(k), k.at(W(q[0], 0.0, q[1]), h1(int(float(q[0]) * 10.0), 81)))
		z.call("omni", W(q[0], 0.36, q[1]), FIRE, 1.45, 4.4, {"shadow": false, "spec": 0.15, "fog": 0.10, "att": 0.9})
	# one more by the way in, at the foot of the curtain
	k.put(_low(k), k.at(W(5.98, 0.0, 7.12), 0.4))
	k.sol_cyl(W(5.98, 0.0, 7.12), 0.11, 0.27)
	z.call("omni", W(5.90, 0.42, 7.10), Color(1.0, 0.80, 0.54), 0.80, 4.6, {"shadow": false, "nogi": true, "spec": 0.06, "fog": 0.08, "att": 0.7})
	k.push(k.at(W(X1, 1.86, 5.60), -PI * 0.5))
	k.bx("n.lac", -0.15, -0.026, 0.0, 0.15, 0.0, 0.21, 0.004, "n")
	k.bx("n.giltb", -0.15, -0.018, 0.21, 0.15, -0.010, 0.2125, 0.0, "n")
	k.lathe_z("n.gilt2", W(0, 0.22, 0.0), 0.165, 0.014, 28)
	k.lathe_z("n.lac", W(0, 0.22, 0.0), 0.182, 0.008, 28)
	O.light_butter(k, W(0, 0.0, 0.115), 0.0, 1.25)
	k.pop()
	z.call("omni", W(X1 - 0.22, 2.03, 5.60), WARM, 1.45, 5.4, {"shadow": true, "spec": 0.06, "fog": 0.10, "att": 0.85, "casts": Kit.STANDS, "name": "WayIn"})
	# the face at the end of it, from below
	z.call("spot", W(-8.55, 0.60, 0.0), W(-9.70, 2.05, 0.0), Color(1.0, 0.84, 0.62), 4.2, 4.2, 48.0, {"shadow": true, "spec": 0.25, "fog": 0.10, "att": 0.8, "edge": 0.6})
	# those who stand alone: four lamps with hoods
	for zz: float in [3.05, 5.60, -2.75, -5.45]:
		k.put(_hood(k), k.at(W(-6.95, 3.05, zz)))
		z.call("spot", W(-6.95, 2.98, zz), W(-8.75, 1.05, zz), WARM, 4.6, 6.0, 46.0, {"shadow": absf(zz) < 3.1, "spec": 0.15, "fog": 0.10, "att": 0.7, "edge": 0.6})
	# ... what their hoods let out at the top: the head of the curtain, the beam, the planks over it, and from below the coats that have been drawn up
	for s: float in [-1.0, 1.0]:
		z.call("area", W(-7.95, 3.02, s * 4.3), W(-0.30, 1.0, 0.0).normalized(), 0.30, 5.4, WARM, 1.15, 4.4, {"shadow": false, "nogi": true, "spec": 0.0, "fog": 0.0, "att": 0.6, "name": "Head%d" % int(s + 1.0)})
	# the north wall
	for x: float in [-4.6, -1.5, 1.5, 3.9]:
		z.call("omni", W(x, 1.42, -8.42), FIRE, 0.72, 3.4, {"shadow": false, "spec": 0.20, "fog": 0.08, "att": 0.95})
	# the ropes and the tailor
	k.put(O.hexlamp(k, 2.30, 0.15, 0.28, "p.oil"), k.at(W(-2.75, H - 0.02, 7.98)))
	z.call("omni", W(-2.75, 2.28, 7.98), FIRE, 1.35, 4.6, {"shadow": true, "spec": 0.20, "fog": 0.10, "att": 0.95})
	k.put(O.hexlamp(k, 2.30, 0.15, 0.28, "p.oil"), k.at(W(1.9, H - 0.02, 7.98)))
	z.call("omni", W(1.9, 2.28, 7.98), FIRE, 0.95, 4.2, {"shadow": false, "spec": 0.20, "fog": 0.10, "att": 0.95})
	# the Tongue's table; the two cushions
	z.call("omni", W(-7.60, 2.05, 7.92), WARM, 1.5, 4.6, {"shadow": true, "spec": 0.25, "fog": 0.10, "att": 0.95})
	z.call("omni", W(-7.50, 2.24, -8.05), FIRE, 1.25, 4.8, {"shadow": true, "size": 0.16, "blur": 2.0, "spec": 0.15, "fog": 0.12, "att": 0.95})
	k.put(O.hexlamp(k, 2.55, 0.13, 0.24, "p.oil"), k.at(W(-7.50, H - 0.10, -8.05)))
	# the way in; the stair; the watchers
	z.call("omni", W(IN + 0.30, 1.74, 10.83), FIRE, 0.95, 3.8, {"shadow": false, "spec": 0.2, "fog": 0.12, "att": 1.0})
	for q: Array in [[X3 - 0.18, 1.62, 4.40, 1.1], [X3 - 0.18, LANDY + 1.55, LANDZ - 0.5, 0.75]]:
		k.push(k.at(W(X3, float(q[1]) - 0.11, q[2]), -PI * 0.5))
		k.bx("n.iron", -0.08, -0.012, 0.0, 0.08, 0.0, 0.18, 0.003, "n")
		k.pop()
		O.light_butter(k, W(X3 - 0.11, float(q[1]) - 0.11, q[2]), 0.0, 1.0)
		z.call("omni", W(X3 - 0.34, float(q[1]) + 0.18, q[2]), FIRE, q[3], 4.6, {"shadow": false, "spec": 0.2, "fog": 0.12, "att": 0.95})
	z.call("omni", W(X3 - 0.30, 1.24, -5.62), FIRE, 0.42, 3.6, {"shadow": false, "spec": 0.15, "fog": 0.15, "att": 1.0})
	# (the lamp on the landing has a plate behind it: what it has it gives to the steps; and at the top of them there is the blue from under the floor)
	k.push(k.at(W(X3 - 0.004, LANDY + 1.56, LANDZ - 0.5), -PI * 0.5))
	k.lathe_z("n.gilt2", Vector3.ZERO, 0.115, 0.012, 20)
	k.pop()
	z.call("spot", W(X3 - 0.34, LANDY + 1.80, LANDZ - 0.42), W(7.45, LANDY + 1.05, LANDZ - 3.0), FIRE, 4.2, 6.6, 44.0, {"shadow": true, "spec": 0.15, "fog": 0.08, "att": 0.7, "edge": 0.6, "name": "Steps5"})
	z.call("omni", W((X2 + X3) * 0.5, 5.60, HEADZ + 0.50), Color(0.24, 0.42, 1.0), 0.95, 3.2, {"shadow": false, "nogi": true, "spec": 0.10, "fog": 0.05, "att": 0.9, "name": "Blue5"})
	z.call("bounce", W(-0.9, 2.65, 1.45), W(22.0, 5.5, 22.0), {"energy": 0.14, "without": ["flame", "p.bone", "p.oil"]})      # (the room, and the stair behind its glass. At its full strength two hundred people stood in a lit shop: they are to come out of the dark)
	z.call("probe", W(-1.4, 2.45, 0), W(15.6, 5.0, 18.6), {"off": W(6.2, -0.9, 1.0), "interior": true})


## a hood of black iron on a rod, with its light inside (part): it hangs at the origin
static func _hood(k: Kit) -> String:
	if not k.has_part("hood5"):
		var p := k.part("hood5", 0.0)
		k.shadeless("hood5")
		p.lathe("n.lac", PackedVector2Array([V(0.20, -0.06), V(0.20, -0.05), V(0.13, 0.03), V(0.05, 0.08), V(0.03, 0.12), V(0.0, 0.125)]), 20)
		p.lathe("n.gilt", PackedVector2Array([V(0.0, 0.055), V(0.05, 0.05), V(0.12, 0.015), V(0.195, -0.06)]), 20)
		p.lathe("g.oil", PackedVector2Array([V(0.0, -0.045), V(0.030, -0.036), V(0.036, -0.005), V(0.0, 0.03)]), 10)
		p.tube("n.iron", PackedVector3Array([W(0, 0.12, 0), W(0, H - 3.05, 0)]), 0.007, 5)
	return "hood5"


## whoever has put the coat on is seen in the glasses, wherever he stands before them: there, and nowhere else (HIM: a layer that only their camera draws)
static func _somebody(z: Node3D) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	People.person(q, 77, Transform3D.IDENTITY, {"kind": "clerk", "pal": 1, "fine": 1, "stand": true})
	var n: Node3D = z.call("mover", "Somebody", q, Transform3D.IDENTITY)
	for c: Node in n.get_children():
		if c is VisualInstance3D:
			(c as VisualInstance3D).layers = HIM
	n.visible = false
	for l: Light3D in z.get("lamps"):
		l.light_cull_mask |= HIM
	var st := {"was": Vector3.ZERO, "far": 0.0}
	z.call("tick", func(_dt: float) -> void:
		var on: bool = host.call("has", "as.other")
		n.visible = on
		if not on:
			return
		var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		st["far"] = float(st["far"]) + V(p.x - (st["was"] as Vector3).x, p.z - (st["was"] as Vector3).z).length()
		st["was"] = p
		n.transform = Transform3D(Basis(Vector3.UP, float(host.get("yaw")) + PI) * Basis(Vector3.BACK, 0.035 * sin(float(st["far"]) * 4.2)), p + W(0, 0.018 * absf(sin(float(st["far"]) * 4.2)), 0)))
