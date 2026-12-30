extends RefCounted
## THE GATE AND THE TWO COURTS (zone `court`; PLAN.md, sections 2, 3.1 and 4): six metres of dark between a wheel and a clerk's window, then eighty of open paving
## under red lanterns, a stair of forty-two steps, a second court with the wheel laid in its ground, and thirty steps to the temple. Its axes: x east, y from the
## lower court's paving up, z south, 0 the wall that holds the upper court (in the world: +12 and -84). What looks outward, the roofs and the eaves are the
## shell's (bn_z_shell.gd); what looks into a court, its floors, stairs, doors and the rooms round the lower one are drawn here:
##   bn_court_bits.gd   what stands there more than once, the paving's stuffs         bn_court_low.gd    the lower court
##   bn_court_gate.gd   the gate's passage, its wheel, its clerk                      bn_court_rooms.gd  the men who were not paid, the mules, the shelves
##   bn_court_up.gd     the upper court, the terrace, the thirty steps                bn_court_week.gd   what is there on one day and gone on the next
##   bn_court_does.gd   what one can do that is more than a look
## Here: its stuffs, what the Keeper has written of it (Nos. 481 to 540), what lies about and can be taken, where people stand, its rooms' air.

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Low := preload("res://black_ninth/bn_court_low.gd")
const Up := preload("res://black_ninth/bn_court_up.gd")
const Gate := preload("res://black_ninth/bn_court_gate.gd")
const Rooms := preload("res://black_ninth/bn_court_rooms.gd")
const Week := preload("res://black_ninth/bn_court_week.gd")
const Does := preload("res://black_ninth/bn_court_does.gd")
const Roof := preload("res://black_ninth/bn_roof.gd")

const KEYS := ["flame", "flame.b", "g.oil", "g.ember", "p.lant", "p.lant.out", "p.oil", "p.dark", "p.bone", "p.shade", "yd.low", "yd.up", "ct.bark", "ct.nich", "ct.pane", "ct.pool", "ct.pale", "ct.straw", "ct.needles", "ct.ghost", "lf.larch", "lf.larch.d",
	"l.crimson", "l.violet", "tab.black", "tab.crimson", "tab.violet", "col.ox", "c.violet", "h.black", "h.crimson", "h.violet", "h.flag", "h.bone", "x.step", "x.bars", "tw.crimson", "parch", "obs", "dip.0",
	"wet.crimson", "wet.saffron", "wet.gold", "wet.green", "wet.turquoise", "wet.blue", "wet.violet", "wet.white", "c.crimson", "c.saffron", "c.gold", "c.green", "c.turquoise", "c.blue", "leaf.ctout", "leaf.ctback", "leaf.ctwage", "leaf.ctbill", "leaf.ctanswer"]

const NOTES := [
	# the gate
	{"kind": "look", "id": "hands", "name": "No. 481", "say": "Look at the hands", "sub": "All of them are left ones", "p": Vector3(-0.9, 1.5, 43.1), "toward": Vector3(-2.6, 1.7, 43.25), "reach": 2.0, "box": [-2.62, 0.95, 42.65, -2.56, 2.45, 44.15], "tag": [-2.57, 2.56, 42.95, 90.0],
		"text": "*No. 481. Hands, left, sixty-odd, in lime.* Whoever means to stay puts his on the wall as he comes in. Nobody asks him to. There is a bucket.\n\nThe low ones are all of one evening. They were a carter's, and he had nine, and nobody had told me that one could simply ask for them back. One can. He did."},
	{"kind": "look", "id": "righthand", "name": "No. 482", "say": "Look at the pale one", "sub": "It has been whitened over nine times", "p": Vector3(1.0, 1.5, 44.55), "toward": Vector3(2.6, 1.62, 44.35), "reach": 1.7, "box": [2.5, 1.44, 44.18, 2.6, 1.80, 44.52], "tag": [2.57, 1.98, 44.62, -90.0],
		"text": "*No. 482. A hand, right.* It comes through again every spring. They have tried chalk, lime, milk and the Abbot.\n\nI know whose it is. I was asked at this gate which hand I wrote with."},
	{"kind": "look", "id": "wheel", "name": "No. 483", "say": "Look up at the wheel", "sub": "As high as two men, as at every gate", "p": Vector3(-3.3, 1.5, 40.0), "toward": Vector3(-6.0, 3.6, 40.0), "reach": 1.9, "view": true, "box": [-8.5, 1.4, 38.4, -5.35, 6.2, 41.6], "tag": [-3.55, 1.72, 42.36, 90.0],
		"text": "*No. 483. A wheel.* It is a very good one, from a gate in the south, and it has eight hundred and eleven thousand prayers in it. I have counted a quarter of them.\n\nIts eight handles are bright on the one side and dark on the other. Guests push where it is bright, because everybody has. I have given up standing here."},
	{"kind": "look", "id": "tallies", "name": "No. 484", "say": "Look at the wall", "sub": "Half of everybody", "p": Vector3(6.6, 1.5, 42.9), "toward": Vector3(7.0, 1.9, 44.8), "reach": 2.2, "box": [4.2, 0.9, 44.55, 9.8, 2.86, 44.8], "tag": [4.32, 0.86, 44.77, 180.0],
		"text": "*No. 484. Tallies, split.* One half hangs here, the other goes out on a string round somebody's neck. A tally that has both of its halves is somebody who has come home, and is burned.\n\nThe clerk has a draughty room, and has never once asked for a stove. He says that on *Ṭyūsḍē* it is quite warm enough."},
	{"kind": "look", "id": "nine", "name": "No. 485", "say": "Look at the small board", "sub": "Nine that nobody has come to fit", "p": Vector3(4.9, 1.5, 37.3), "toward": Vector3(3.44, 1.46, 37.3), "reach": 1.8, "box": [3.4, 1.2, 36.68, 3.5, 1.72, 37.92], "tag": [3.46, 1.14, 36.72, 90.0],
		"text": "*No. 485.* These are not dead. That would be another board.\n\nThey are out, that is all. The one on the left has been out for thirty-one years, and his soup is still counted."},
	{"kind": "read", "id": "gatebook", "name": "The clerk's book", "say": "Read the clerk's book", "sub": "Who goes out on the left, who came back on the right", "p": Vector3(4.75, 1.4, 42.0), "toward": Vector3(3.86, 1.09, 42.3), "reach": 1.7, "box": [3.52, 1.05, 41.92, 4.20, 1.17, 42.68], "title": "Out, and back", "hand": true,
		"note": "He writes with the right hand when he thinks that nobody is looking. I have not put that down anywhere.", "pages": ["*Sanḍē, 22.* Twelve and their mounts. Six, by the ropes, without. *Remark:* nobody saw the six.\n\n*Manḍē, 9.* One old man with a broom, to sweep before the gate.\n*Manḍē, 9 and a half.* The same, back.\n*Manḍē, 10.* The same, out. *Remark:* he was not out in between. I looked.",
			"*Ṭyūsḍē, before 1.* Six, by the ropes. *Remark:* seven, by the ropes. I have written six, as I was told that it was six.\n*Ṭyūsḍē, 4 and a half.* Twelve and their mounts, and nine mounts that were not theirs.\n\n*The same.* One rug merchant, carried. He asked for a receipt.",
			"*Whoever comes in as a guest* is written down on the left, because one supposes that he will go out.\n\nThere is a line here with one's own name on it. The ink is dry. On the right there is a small dot in pencil, where one would sign."]},
	{"kind": "look", "id": "holes", "name": "No. 486", "say": "Look into the pigeonholes", "sub": "What is taken off people at the gate", "p": Vector3(8.4, 1.5, 40.6), "toward": Vector3(10.1, 1.0, 40.4), "reach": 2.2, "box": [9.95, 0.40, 38.4, 10.42, 1.82, 42.0], "tag": [9.96, 2.42, 41.88, -90.0],
		"text": "*No. 486. What one cannot bring in.* Shoes that squeak. Wheels for the hand, if they turn the usual way. Bread from home. Letters to be sent on, which have not been. The face of a nurse, brought by a man who had heard about the house and wanted to please.\n\nIt is all given back when one leaves. I have asked to be shown an example."},
	{"kind": "look", "id": "gloves", "name": "No. 487", "say": "Look at the top row", "sub": "Gloves. Fifteen, and no two are a pair", "p": Vector3(8.6, 1.6, 39.2), "toward": Vector3(10.1, 2.2, 39.3), "reach": 2.2, "box": [9.95, 1.84, 38.4, 10.42, 2.34, 42.0],
		"text": "*No. 487. Gloves, right, fifteen.* One keeps the left one. It is not thought that one will miss the other."},
	{"kind": "look", "id": "bundle", "name": "No. 517", "say": "Look at the bundle", "sub": "It was to take an hour", "p": Vector3(7.0, 1.5, 41.0), "toward": Vector3(7.0, 0.4, 39.9), "reach": 1.7, "box": [6.26, 0.3, 39.46, 7.74, 0.52, 40.34], "tag": [6.62, 0.33, 40.33, 0.0],
		"text": "*No. 517. A pilgrim's.* A hat, a bowl, a loaf with one bite out of it, a wheel, beads, a letter to his wife. They lie in the order in which they go into the book.\n\nHe is inside, and is being shown round. The loaf was warm when I first wrote this. I have crossed out *warm*."},
	{"kind": "read", "id": "raids", "name": "The board of the week", "say": "Read the board", "sub": "A hand of bone points at today", "p": Vector3(0.7, 1.6, 37.05), "toward": Vector3(2.56, 1.95, 37.05), "reach": 2.2, "box": [2.5, 1.04, 35.5, 2.62, 2.90, 38.6], "title": "Who goes, and when",
		"note": "The hand of bone is moved at midnight by whoever is passing. Twice it was moved the wrong way, and for a whole day nobody mentioned it.", "pages": ["*Manḍē.* The undyed have the yard. After seven, *nobody*. (Nobody comes with mules.)\n\n*Ṭyūsḍē.* Before light: they are home. Weighing. At noon, the feast.\n\n*Vensḍē.* The vats. At nine, eight on foot, by the cliff.",
			"*Tarsḍē.* At five, they are home. At two, the course; whoever falls in the tea, dries his own clothes.\n\n*Firaiḍē.* Market. Leave what one has come with at the gate, and what one goes with, do not ask.\n\n*Sa'arḍē.* At half past five, two pilgrims. (*They are not pilgrims.*) At seven, the toll. Otherwise one is requested to be able to hear a leaf.",
			"*Sanḍē.* At half past seven, the Turning. At ten, twelve, and six by the ropes.\n\nRed tallies are men on horses. Pale ones are guests. The black ones are there so that one can see that there is something one does not see. The Sixth had it put up; he says that a secret kept from everybody is only a muddle."]},
	{"kind": "look", "id": "arms", "name": "No. 488", "say": "Look at the rack", "sub": "Eight, and a free peg", "p": Vector3(6.3, 1.5, 37.0), "toward": Vector3(6.3, 1.1, 35.4), "reach": 2.0, "box": [5.05, 0.0, 35.2, 7.55, 2.0, 35.75], "tag": [7.46, 1.30, 35.62, 0.0],
		"text": "*No. 488. What guests had on them, eight.* The clerk dusts them. He is particular about returning them clean.\n\nThe ninth peg is for whatever one has said that one is not carrying."},
	{"kind": "look", "id": "clerk", "name": "No. 489", "say": "Look at the bed", "sub": "It is within reach of the window", "p": Vector3(8.5, 1.5, 42.9), "toward": Vector3(9.75, 0.4, 43.45), "reach": 2.0, "box": [9.35, 0.0, 42.45, 10.15, 0.55, 44.45],
		"text": "*No. 489. The clerk's.* He took over for an hour, from a man who had to see somebody upstairs. That was in the year of the late snow.\n\nHe could go. The gate is open, and he is the one who writes down who goes through it. He says that that is exactly the difficulty."},
	# the lower court
	{"kind": "look", "id": "ninthlamp", "name": "No. 490", "say": "Look at the dark one", "sub": "It stands in the middle, and one has to go round it", "p": Vector3(-1.9, 1.5, 28.0), "toward": Vector3(0.0, 1.4, 24.25), "reach": 1.7, "wide": 1.0, "view": true, "box": [-0.8, 0.0, 23.45, 0.8, 2.3, 25.05], "tag": [0.33, 1.02, 24.62, 0.0],
		"text": "*No. 490. The ninth lantern.* Eight are lit at five by a boy with a long match. He walks past this one with his left hand to it and says good evening.\n\nI have seen people light it. I have never seen it lit."},
	{"kind": "look", "id": "strung", "name": "Washing", "say": "Look up", "sub": "Red paper, on lines, from the gate to the wall", "p": Vector3(-6.6, 1.6, 21.5), "toward": Vector3(-7.9, 5.6, 16.5), "reach": 3.0, "view": true, "box": [-8.6, 4.4, 4.0, -7.2, 6.6, 30.0],
		"text": "They are hung out like washing, and not over the way itself, so that one's face is dark and one's back is lit. It took them two winters to get it right.\n\nOne of them, over there, has been out since before I came. Somebody always means to see to it."},
	{"kind": "look", "id": "steelyard", "name": "No. 491", "say": "Look at the steelyard", "sub": "Nine notches to the stone", "p": Vector3(21.4, 1.5, 11.6), "toward": Vector3(25.2, 3.4, 8.4), "reach": 2.0, "view": true, "box": [22.5, 0.4, 5.9, 28.2, 5.1, 10.9], "tag": [23.02, 1.20, 9.62, -40.0],
		"text": "*No. 491. A steelyard,* from the customs house at the foot of the pass, with the customs house's seal on the beam. It took one night, eleven men and a mule, and the officer on duty held the lamp.\n\nWhat comes over the wall is weighed before it is counted, and counted before it is admired. They have had trouble with the order of these."},
	{"kind": "look", "id": "horn", "name": "No. 492", "say": "Look into the horn", "sub": "Somebody could sleep in it", "p": Vector3(-8.4, 1.4, 26.1), "toward": Vector3(-9.1, 0.7, 28.2), "reach": 1.7, "box": [-10.1, 0.2, 27.5, -8.6, 1.35, 29.2], "tag": [-9.02, 1.02, 28.15, 170.0],
		"text": "*No. 492. A horn,* copper, for calling the raids out. It is blown toward the house and not toward the road. The road, they say, will find out.\n\nEight breaths. The ninth is held; when they hear it not being blown, they ride."},
	{"kind": "look", "id": "bridles", "name": "No. 493", "say": "Look at the bridles", "sub": "Nine pegs, and eight of them are in use", "p": Vector3(-16.6, 1.5, 32.2), "toward": Vector3(-17.0, 1.8, 33.95), "reach": 2.2, "box": [-20.7, 1.1, 33.7, -12.5, 2.2, 34.05], "tag": [-12.72, 1.94, 33.90, 180.0],
		"text": "*No. 493. Bridles, eight.* A horse that comes home without anybody on it hangs its own up, they say here. It is their idea of a sad story.\n\nThe ninth peg is worn quite smooth."},
	{"kind": "look", "id": "kiln", "name": "No. 494", "say": "Look at the burner", "sub": "It smells of a library that has been left out in the rain", "p": Vector3(-9.0, 1.5, 12.2), "toward": Vector3(-11.6, 1.8, 13.6), "reach": 1.7, "box": [-12.6, 0.0, 12.6, -10.6, 2.7, 14.6], "tag": [-10.95, 1.50, 13.02, 130.0],
		"text": "*No. 494. For juniper.* Every house on this road burns it at dawn, so that whatever lives on the mountain knows that somebody is up. This one burns it at dusk.\n\nNothing has ever complained. It is one of the things they quote."},
	{"kind": "look", "id": "faces", "name": "Nos. 495 and 496", "say": "Look over the gate", "sub": "It is asleep, and it holds the lamp all the same", "p": Vector3(17.0, 1.6, 7.0), "toward": Vector3(17.0, 5.7, 0.2), "reach": 2.6, "view": true, "wide": 1.0, "box": [16.0, 4.8, 0.0, 18.0, 6.9, 0.7],
		"text": "*Nos. 495 and 496. Two faces, in iron.* The Creditor hangs over the forge and the Sleeper over the store.\n\nThe Purse, who has the keys, was asked whether a sleeping face over a storeroom did not send the wrong message. He said that it depended on whom one wanted to come."},
	{"kind": "look", "id": "stones", "name": "No. 497", "say": "Look at the stone", "sub": "There are twelve, each with a ring", "p": Vector3(-18.9, 1.5, 11.5), "toward": Vector3(-18.9, 0.4, 9.6), "reach": 2.0, "box": [-19.25, 0.0, 9.2, -18.55, 0.95, 10.0], "tag": [-18.70, 0.66, 9.86, 0.0],
		"text": "*No. 497. Stones for horses, twelve.* They ask for a horse that will stand. Any fool can get one that will go.\n\nThere are twelve, and it is a house that likes nine. I have asked. Twelve is what fits through the gate before somebody down there wakes up."},
	{"kind": "look", "id": "stair", "name": "Forty-two steps", "say": "Look up the stair", "sub": "They are a little too high, all of them", "p": Vector3(0.0, 1.6, 17.0), "toward": Vector3(0.0, 4.2, 5.0), "reach": 2.0, "view": true, "box": [-4.0, 0.4, 0.4, 4.0, 7.2, 12.9],
		"text": "Forty-two, and each of them two fingers higher than one's knee expects. Half way there is a landing, for thinking better of it. By the thirty-fifth one is looking at one's feet, which is where they like a guest to look when he comes up into the light.\n\nThe two at the top are lions. They were told to look welcoming and have been doing their best."},
	{"kind": "look", "id": "sticks", "name": "No. 518", "say": "Look at the sticks", "sub": "Whoever goes on leaves his here", "p": Vector3(2.7, 5.1, 6.9), "toward": Vector3(3.75, 4.6, 6.9), "reach": 1.9, "wide": 0.9, "box": [3.30, 3.52, 5.72, 4.25, 5.95, 7.98], "tag": [3.785, 4.44, 7.74, -90.0],
		"text": "*No. 518. Sticks, twenty-four, a parasol and an oar.* It is put to one that a guest should come up by himself. The fifth from the left had a sword in it, and so had the tenth. The parasol was put there open and has been left as it was, in case it is a sign.\n\nThree have been asked for again. I have spoken to everybody in this house about the oar."},
	{"kind": "look", "id": "grate", "name": "No. 519", "say": "Look at the grating", "sub": "The snow keeps a yard away from it", "p": Vector3(-15.5, 8.5, -12.4), "toward": Vector3(-17.0, 7.1, -13.0), "reach": 1.9, "box": [-18.06, 6.98, -14.06, -15.94, 7.34, -11.94],
		"text": "*No. 519. Grating, one.* The forge is under it, and it is the only warm place in the upper court. Whoever has the watch may not sit on it, may not stand on it, and may not hold his hands over it. That, they say, is what it is for.\n\nNothing was said about boots."},
	{"kind": "look", "id": "carts", "name": "No. 498", "say": "Look at the carts", "sub": "There is no way up here for a cart", "p": Vector3(28.5, 1.5, 4.7), "toward": Vector3(30.6, 0.8, 3.0), "reach": 2.0, "box": [29.0, 0.0, 1.6, 32.2, 1.7, 4.4], "tag": [29.55, 0.92, 3.62, 20.0],
		"text": "*No. 498. Carts, two.* They were taken apart at the foot of the stair, carried up on eight backs and put together again in the yard. Then somebody asked what for.\n\nThey are very good carts."},
	# what they are owed
	{"kind": "look", "id": "doors", "name": "What They Are Owed", "say": "Look at the doors", "sub": "Eight, side by side, under one roof", "p": Vector3(-35.6, 1.6, 17.0), "toward": Vector3(-40.0, 2.0, 15.6), "reach": 2.4, "view": true, "box": [-41.0, 0.0, 2.0, -38.0, 4.0, 32.0],
		"text": "The Sultan's road wardens, or what is left of a post of them. The pay was late, then very late, and in the fourth winter it was explained to them that it had been sent.\n\nThey have not joined anything, they say. They are waiting here. They do the gate toll, the horses, and the drill, and they keep an exact account of the hours, for when it is asked for."},
	{"kind": "look", "id": "months", "name": "No. 499", "say": "Look at the wall", "sub": "A stroke for a month, and one across for every nine", "p": Vector3(-48.1, 1.6, 17.9), "toward": Vector3(-52.0, 1.9, 17.4), "reach": 2.2, "wide": 1.3, "view": true, "box": [-52.0, 0.80, 12.6, -51.9, 3.02, 20.9], "tag": [-51.96, 3.32, 21.50, 90.0],
		"text": "*No. 499. An account.* Eight lines, seven hundred and seventy-four strokes. The shortest is a boy who joined them here; he was never the Sultan's at all, but he liked the sound of it, and they did not have the heart.\n\nThere is a ninth line ruled under the others."},
	{"kind": "look", "id": "badges", "name": "No. 500", "say": "Look at the badges", "sub": "They have been hung with their faces to the wall", "p": Vector3(-51.1, 1.6, 22.4), "toward": Vector3(-51.95, 2.1, 21.3), "reach": 1.6, "box": [-52.0, 0.78, 21.10, -51.92, 2.94, 21.42],
		"text": "*No. 500. Badges of the Road, brass, eight.* They cut them out of the coats themselves, and one sees that they did it carefully, with small scissors.\n\nThey are polished on *Sa'arḍē*. Both sides."},
	{"kind": "read", "id": "bill", "name": "The bill", "say": "Read the bill", "sub": "It lies at the right hand of an empty chair", "p": Vector3(-48.3, 1.4, 15.3), "toward": Vector3(-49.47, 0.77, 14.9), "reach": 1.6, "box": [-49.62, 0.74, 14.70, -49.34, 0.81, 15.08], "title": "What is owed", "hand": true,
		"note": "They asked me to look over the sums. The sums are right. I did not know what else to say, so I said that.", "pages": ["*To the Wages Office, by the hand of its Paymaster, on his arrival.*\n\nEight men, seven hundred and seventy-four months, at eleven *quḍ* the month.\n\nLess: eleven *quḍ*, received, in the second winter, in error. It was meant for another post, and we sent it on.",
			"Boots, resoled, not charged.\nOne milestone, brought in out of the weather, not charged.\nSoup, not charged, as it is not ours.\n\n*Eight thousand five hundred and three.* We would take half, and an apology.\n\n(In another hand:) We would take the apology."]},
	{"kind": "look", "id": "standard", "name": "No. 501", "say": "Look at the standard", "sub": "It hangs back to front", "p": Vector3(-50.4, 1.6, 24.3), "toward": Vector3(-51.9, 2.5, 24.3), "reach": 1.9, "box": [-51.96, 1.2, 23.5, -51.82, 3.7, 25.1], "tag": [-51.90, 1.16, 25.06, 90.0],
		"text": "*No. 501. The standard of the Road.* One sees the stitches, and where the wheel was sewn on from the other side. They would not have it burned, and they would not have it look at them.\n\nIt was their own idea. The house had offered a mask."},
	{"kind": "look", "id": "stone", "name": "No. 502", "say": "Look at the milestone", "sub": "It says nine", "p": Vector3(-48.7, 1.5, 23.7), "toward": Vector3(-47.45, 0.65, 23.67), "reach": 1.8, "box": [-47.72, 0.0, 23.32, -47.0, 1.16, 24.02], "tag": [-47.58, 0.98, 23.90, -84.0],
		"text": "*No. 502. The ninth milestone.* They had been ordered to stand by it until they were relieved. Nobody relieved them. In the fourth winter, when they went, they took it along, so as not to be in breach of an order.\n\nOn the road it is now eleven miles from the eighth stone to the tenth. Pilgrims have written about it."},
	{"kind": "read", "id": "letter", "name": "A letter to the Wages Office", "say": "Read the letter", "sub": "The ink is not quite dry", "p": Vector3(-42.9, 1.4, 13.9), "toward": Vector3(-41.57, 0.76, 14.38), "reach": 1.7, "box": [-41.78, 0.72, 14.18, -41.36, 0.78, 14.60], "title": "To the Wages Office, Erewhon", "hand": true,
		"note": "I offered to write it out fair for him. He said that it ought to look like what it is.", "pages": ["Sirs,\n\nI refer to mine of last month, and to the hundred and three before it.\n\nThe post at the ninth stone was kept from the day of the order until the fourth winter. I enclose the hours. I was a sergeant. There were eight of us then too, so you need not trouble about burials.",
			"We have a roof, and are fed. I would not have you think that we have gone over to anyone. We do the horses.\n\nIf it is a question of the address, we can be found by asking on the road for the people who took the stone.\n\nYour obedient servant,\n(it is signed with the left hand, badly)"]},
	{"kind": "read", "id": "letter2", "name": "Another letter", "say": "Read the letter", "sub": "It is the same letter", "p": Vector3(-42.9, 1.4, 7.2), "toward": Vector3(-41.57, 0.76, 7.72), "reach": 1.7, "box": [-41.78, 0.72, 7.50, -41.36, 0.78, 7.94], "title": "To the Wages Office, Erewhon", "hand": true,
		"note": "I have been in Kirstabal. There are two houses past the bridge. I have not told him.", "pages": ["Sirs,\n\nI refer to mine of last month, and to the sixty before it.\n\n(It is word for word the sergeant's. One of them can spell, and the others copy. Only at the end of this one there is something of his own.)\n\nIf the money is a difficulty, my mother is at the third house past the bridge at Kirstabal, and would like to know that I was *right* to wait."]},
	{"kind": "look", "id": "ninthroom", "name": "No. 503", "say": "Look at the bed", "sub": "Linen", "p": Vector3(-49.2, 1.5, 30.3), "toward": Vector3(-51.05, 0.6, 30.5), "reach": 2.1, "box": [-51.62, 0.0, 29.4, -50.42, 1.1, 31.75], "tag": [-50.46, 0.98, 31.66, 0.0],
		"text": "*No. 503. The Paymaster's room.* It is the best on this side of the yard. The bed is made up fresh on the first of the month, and they have bought him a pen.\n\nThe bolt is on the outside. They have thought about it for a long time, and they do not want him to be called away."},
	{"kind": "read", "id": "answer", "name": "The one answer", "say": "Read the answer", "sub": "It has been folded and unfolded until it is four pieces", "p": Vector3(-48.4, 1.4, 30.2), "toward": Vector3(-47.0, 0.77, 30.65), "reach": 1.9, "box": [-47.22, 0.74, 30.32, -46.78, 0.82, 30.98], "title": "From the Wages Office", "hand": true,
		"note": "They gave the man who brought it his supper, and asked him whether the Office was a large building. He said that it was very large.", "pages": ["*Your communication has been received, and will be dealt with in the order of its arrival.*\n\n*Kindly do not write again, as this delays the matter.*\n\n(Under it, eight signatures, to say that all of them have read it. After that they drew lots for who should write next.)"]},
	# the mules, and those over them
	{"kind": "look", "id": "mules", "name": "The mules", "say": "Look at the mules", "sub": "Eight, when all of them are in", "p": Vector3(46.5, 1.6, 15.4), "toward": Vector3(43.0, 1.3, 13.7), "reach": 2.0, "view": true, "box": [41.2, 0.0, 12.2, 44.4, 2.2, 15.2],
		"text": "Eight, black, and none of them was dyed. They are the only ones in the house who are exactly what they look like, and they are treated accordingly: nobody has ever lied to a mule here. It was tried, and he sat down.\n\nThe toll is at seven, and they know what day it is."},
	{"kind": "look", "id": "ninthstall", "name": "No. 504", "say": "Look at the ninth stall", "sub": "It is swept, and there is a light in it", "p": Vector3(47.4, 1.5, 17.0), "toward": Vector3(51.2, 1.3, 17.0), "reach": 1.9, "view": true, "box": [48.8, 0.0, 15.4, 52.0, 2.4, 18.6], "tag": [51.94, 1.92, 17.52, -90.0],
		"text": "*No. 504. A stall.* It is cleaned every morning with the others. The halter has been soaped.\n\nI asked for whom, and three of them began to tell me at the same time. It is a donkey, or a prince, or it was the first Abbot's sense of humour. They agree that he will be hungry."},
	{"kind": "look", "id": "tack", "name": "No. 505", "say": "Look at the saddles", "sub": "Eight, and none was made for the back it goes on", "p": Vector3(49.9, 1.5, 25.0), "toward": Vector3(51.7, 1.2, 24.6), "reach": 2.0, "box": [51.2, 0.84, 20.0, 52.0, 2.1, 29.4], "tag": [51.94, 1.52, 21.90, -90.0],
		"text": "*No. 505. Pack saddles.* From eight caravans. They are the one kind of loot that is used on the day it comes in, and the mules have learned to breathe in while the girth is done up, whichever faith it was."},
	{"kind": "look", "id": "shelves", "name": "The Shelves", "say": "Look at the shelves", "sub": "A hundred and fifty sleep here, like loaves", "p": Vector3(48.72, 5.6, 14.9), "toward": Vector3(48.72, 5.2, 24.0), "reach": 1.9, "view": true, "box": [45.6, 4.0, 13.5, 51.9, 6.7, 31.5],
		"text": "They have not been dyed. They wear what the yak wore. They carry, fetch, sweep and are laughed at, and after a year of it they are asked whether they would like to stay, and those who are still laughing are let go.\n\nIt is the warmest room in the house. The mules are under it. It was meant as an insult."},
	{"kind": "look", "id": "blanket", "name": "No. 506", "say": "Look at the blanket", "sub": "There is one", "p": Vector3(48.6, 5.5, 25.6), "toward": Vector3(50.6, 5.1, 25.6), "reach": 1.9, "box": [50.0, 4.98, 24.2, 51.9, 5.30, 27.0], "tag": [49.94, 5.00, 26.02, -90.0],
		"text": "*No. 506. A blanket, eighteen metres.* One to a shelf, and woven in one piece, so that nobody can pull it to himself without uncovering somebody he has to eat with.\n\nIt is supposed to teach them something. What they have learned is to turn over all at once, on a word. One can hear it in the yard at about two: it sounds like a wave."},
	{"kind": "look", "id": "home", "name": "No. 507", "say": "Look at the things on the board", "sub": "One each. Nobody has told them that they may", "p": Vector3(43.0, 5.5, 7.4), "toward": Vector3(41.45, 4.7, 7.2), "reach": 2.0, "box": [41.2, 4.62, 3.4, 41.62, 4.98, 11.3], "tag": [41.66, 4.62, 9.90, 90.0],
		"text": "*No. 507. A spoon. A pair of small shoes. A whistle. A letter that came back.* It is against the rule to have brought anything, so they are not here, and I have not seen them, and they are dusted.\n\nThe ninth place is wiped clean every day. That one is mine. I had a pen."},
	{"kind": "look", "id": "coat", "name": "No. 508", "say": "Look at the coat", "sub": "It hangs where all of them see it last", "p": Vector3(48.72, 5.6, 30.2), "toward": Vector3(48.72, 5.5, 31.95), "reach": 1.8, "box": [47.86, 4.3, 31.72, 49.58, 6.62, 32.0], "tag": [49.46, 6.40, 31.95, 180.0],
		"text": "*No. 508. A coat, black.* It has had its nine. It belongs to nobody, and it is an ordinary size.\n\nOne evening in every week a boy gets up and tries it on, and the others look at the ceiling. It is always too large. Then one evening it is not, and by the morning he has a place in the Comb."},
	{"kind": "look", "id": "brooms", "name": "No. 509", "say": "Look at the brooms", "sub": "Nine pegs", "p": Vector3(46.9, 5.5, 3.8), "toward": Vector3(47.4, 5.1, 2.1), "reach": 2.0, "box": [43.6, 4.0, 2.0, 49.2, 5.62, 2.40], "tag": [47.62, 5.40, 2.10, 0.0],
		"text": "*No. 509. Brooms, eight.* The ninth is always out. An old man has it: undyed, like the rest of them, patched, no name that anybody has caught. He has been here longer than the shelves.\n\nThey are fond of him. They tell him what they think of the Abbot."},
	# the upper court
	{"kind": "look", "id": "ground", "name": "No. 510", "say": "Look at the ground", "sub": "One is standing on it, nearly", "p": Vector3(0.0, 8.6, -12.4), "toward": Vector3(0.0, 7.0, -17.0), "reach": 2.2, "view": true, "box": [-4.6, 6.9, -23.7, 4.6, 7.08, -13.4],
		"text": "*No. 510. The wheel in the paving,* nine metres, eight spokes, laid by somebody who had been a paviour in Qiblai and could not leave it alone. The ninth is iron, and is not a spoke.\n\nThey go round it with the left hand to the middle. I walked across it in my first week. Nothing was said, but for a month I found my shoes side by side, turned round, every morning."},
	{"kind": "look", "id": "mast", "name": "No. 511", "say": "Look up at the flag", "sub": "There is nothing written on it", "p": Vector3(-8.6, 8.6, -5.9), "toward": Vector3(-9.75, 14.5, -3.0), "reach": 2.2, "view": true, "box": [-11.15, 7.8, -4.4, -8.35, 20.5, -1.6],
		"text": "*No. 511. A flag, black, nine metres.* Elsewhere they write a prayer on it, and the wind reads it as it goes by. Here it is the same prayer, in black, on black.\n\nThe wind, they say, has never been able to read. It was only ever being polite."},
	{"kind": "look", "id": "larch", "name": "No. 512", "say": "Look at the larch", "sub": "Gold, for about nine days", "p": Vector3(-13.6, 8.6, -25.2), "toward": Vector3(-16.6, 10.8, -22.8), "reach": 2.0, "view": true, "box": [-19.5, 8.2, -25.0, -14.5, 16.8, -20.0],
		"text": "*No. 512. Larches, two.* The only things in the yard that nobody has dyed, stolen or carved a face on. They were seedlings in the wheel of a cart.\n\nEvery evening the needles are swept into one arc. In the morning it is three-quarters of a wheel, and in the night the wind takes it, and he begins again. I asked him if it did not make him tired. He said that it was the wind's turn too."},
	{"kind": "look", "id": "dustpan", "name": "No. 513", "say": "Look into the dustpan", "sub": "Those are not off the tree", "p": Vector3(-14.1, 8.4, -20.3), "toward": Vector3(-15.38, 7.06, -21.32), "reach": 1.9, "box": [-15.72, 7.0, -21.68, -15.02, 7.10, -20.98],
		"text": "*No. 513. Needles, black, nine.* As long as a finger, and they were lying among the others. He picks them out by hand, every evening, and he has very good hands.\n\nThey come up through the ground. I have lifted a slab to see. There was only ground."},
	{"kind": "look", "id": "dark2", "name": "No. 514", "say": "Look at the dark one", "sub": "Here too", "p": Vector3(-6.4, 8.6, -15.6), "toward": Vector3(-6.4, 8.5, -18.0), "reach": 1.8, "box": [-7.0, 7.0, -18.6, -5.8, 9.2, -17.4], "tag": [-6.06, 8.02, -17.70, 0.0],
		"text": "*No. 514. The ninth lantern of the upper yard.* It is said that the two of them were lit once, at the same time, on the evening on which the first Abbot went out for bread.\n\nHe has not come back yet. His place at table is laid."},
	{"kind": "look", "id": "front", "name": "The quarters", "say": "Look at the windows", "sub": "Behind a few of them somebody has a light", "p": Vector3(-24.0, 8.6, -21.5), "toward": Vector3(-28.0, 11.6, -21.5), "reach": 2.4, "view": true, "box": [-28.2, 8.2, -36.0, -27.4, 14.2, -1.0],
		"text": "Every window is narrower at the top than at the bottom, as in all these mountains, so that the wall seems to lean back and take a look at one.\n\nThe small ones in rows are the Comb. Sixty-four sleep there, in seventy-two holes. A light in one of them means that somebody is writing home, and one is asked not to have noticed."},
	{"kind": "look", "id": "flatterer", "name": "No. 515", "say": "Look over the door", "sub": "It is so very pleased to see one", "p": Vector3(24.2, 8.6, -6.2), "toward": Vector3(28.0, 11.9, -6.2), "reach": 2.2, "view": true, "box": [27.5, 11.3, -7.1, 28.1, 12.9, -5.3],
		"text": "*No. 515. The Flatterer, in iron.* It hangs over the dojo's door, where a boy goes in who has been told at home that he is quick.\n\nThe windows are high, so that nobody can look in. What one hears is mostly somebody apologising."},
	{"kind": "look", "id": "niches", "name": "No. 516", "say": "Look into the niches", "sub": "There is a light in every third or so", "p": Vector3(12.0, 8.6, -34.3), "toward": Vector3(12.0, 9.2, -36.4), "reach": 2.0, "box": [9.1, 8.1, -36.6, 14.5, 11.3, -36.2], "tag": [9.12, 8.02, -36.24, 0.0],
		"text": "*No. 516. Niches, two hundred and sixteen.* Eight times twenty-seven, a hole for every man who has worn all nine. A light is for one who is alive.\n\nThere are more lights than the clerk has tallies. He and I do not speak about it."},
	{"kind": "look", "id": "steps", "name": "Thirty steps", "say": "Look up at the temple", "sub": "There is no door in the arch", "p": Vector3(0.0, 8.6, -33.4), "toward": Vector3(0.0, 12.6, -44.0), "reach": 2.0, "view": true, "box": [-6.0, 7.2, -45.0, 6.0, 12.2, -36.2],
		"text": "Thirty. These are quite easy: low, deep and even, and wide enough for twelve abreast. One finds that one is going up them rather quickly.\n\nThere is no door at the top. *Who would come in without being asked?* they say; and then they look at one, with real interest."},
	# what a day of the week puts there (bn_court_week.gd)
	{"kind": "look", "view": true, "id": "wk_snow", "after": "court.snow", "name": "Manḍē", "say": "Look at the abbot", "sub": "Snow, and somebody's turban", "p": Vector3(6.2, 1.5, 13.3), "toward": Vector3(7.8, 1.4, 11.9), "reach": 2.0, "box": [7.0, 0.1, 11.1, 8.8, 2.2, 12.8],
		"text": "On *Manḍē* the great ones are out, and the yard belongs to the undyed. They made him between the soup and the second soup. The teeth are coal from the forge, and there are eight.\n\nAn old man came by with a broom, looked at it for some time, and moved the left eye a little."},
	{"kind": "look", "view": true, "id": "wk_mules", "after": "court.mules", "name": "Nobody", "say": "Look at the bales", "sub": "Nothing is written on any of them", "p": Vector3(16.3, 1.5, 3.4), "toward": Vector3(14.0, 0.5, 1.8), "reach": 2.2, "box": [13.0, 0.0, 0.9, 15.0, 0.95, 2.7],
		"text": "Tea, in bricks, sewn into hide. Kegs that one does not smoke beside. Two long crates, and when I asked what was in them I was told *candles*, and when I asked for one I was told that they were all one candle.\n\nThey come after seven and are gone before light. The board at the gate says *nobody*, and the clerk writes it down: Nobody, with four mules."},
	{"kind": "look", "view": true, "id": "wk_loot", "after": "court.loot", "name": "Ṭyūsḍē", "say": "Look at what has come in", "sub": "On a cloth, waiting to be weighed", "p": Vector3(18.6, 1.5, 12.7), "toward": Vector3(20.2, 0.4, 9.8), "reach": 2.0, "wide": 1.0, "box": [17.6, 0.05, 7.5, 22.6, 1.2, 11.9],
		"text": "A sixth of it is somebody's already. I go along the cloth with the book while it is still cold, and put down what it is, and where it has been, if it says.\n\nThe cage was open when they found it. They have brought it because it was good work. I have put it down as *One bird, gone,* since I should like there to be a column for that."},
	{"kind": "look", "id": "wk_cloth", "after": "court.cloth", "name": "Vensḍē", "say": "Look at the cloth", "sub": "Eight colours, and it drips black", "p": Vector3(-23.0, 1.5, 15.2), "toward": Vector3(-24.4, 1.9, 12.9), "reach": 2.2, "view": true, "box": [-35.2, 0.6, 12.5, -14.8, 2.95, 13.3],
		"text": "The vats are open from six to six. What comes up on *Vensḍē* has had one more than it had last week, and somebody stands before each length and looks for the place where he is still what he was.\n\nIt dries by evening. In frost it can be carried in like a door."},
	{"kind": "look", "id": "wk_market", "after": "court.market", "name": "Firaiḍē", "say": "Look at the tables", "sub": "One may find something of one's own", "p": Vector3(5.9, 1.5, 21.6), "toward": Vector3(8.6, 1.0, 23.4), "reach": 2.2, "view": true, "box": [7.7, 0.0, 18.0, 9.6, 2.7, 28.7],
		"text": "The market of other people's things. The shoes are in pairs and the locks are not. A tax farmer comes every week to see whether his ledger has turned up. It has. He is waiting for the price to come down.\n\nIt is thought rude to say *That is mine.* One says *How charming*, and asks what it was before."},
	{"kind": "look", "view": true, "id": "wk_ninthtable", "after": "court.market", "name": "The ninth table", "say": "Look at the ninth table", "sub": "There is only a balance on it", "p": Vector3(-9.3, 1.5, 10.0), "toward": Vector3(-9.2, 0.9, 7.5), "reach": 1.8, "box": [-10.5, 0.0, 6.9, -7.9, 1.35, 8.75],
		"text": "Here one buys people back. The cushion is so that one can sit down when one hears.\n\nA caravan master came for his brother, and had brought all of it, and the man behind the table counted it twice and gave him a third back: *He has not been any trouble.* The brother was offended. He had thought that he was."},
	{"kind": "look", "view": true, "id": "wk_muster", "after": "court.muster", "name": "Sanḍē", "say": "Look at what is laid out", "sub": "Twelve times: a rope, two pots, a bag", "p": Vector3(-20.4, 1.5, 30.6), "toward": Vector3(-20.6, 0.2, 32.3), "reach": 2.0, "box": [-31.6, 0.0, 31.8, -13.6, 0.6, 33.0],
		"text": "A rope, to get in. Two pots of smoke, to get out. A bag, which is empty; it is weighed before they go, so that nobody can say later that it was the bag.\n\nThe six thin ropes by the gate are for those who go on foot. Nobody sees them take them. One looks at the six ropes, and by and by one is looking at five."},
	{"kind": "look", "view": true, "id": "wk_swept", "till": "court.clutter", "name": "Sa'arḍē", "say": "Look at the yard", "sub": "There is nothing on it", "p": Vector3(0.0, 1.5, 31.2), "toward": Vector3(3.0, 0.0, 28.0), "reach": 1.8, "box": [1.6, 0.0, 26.8, 4.0, 0.03, 29.4],
		"text": "On *Sa'arḍē* they are quiet. The stools are in, the brooms are in, the dice have been picked up. Two pilgrims went out at half past five, one of them with a limp that was in the other leg last week.\n\nOne hears the flag, and a mule, and somebody upstairs who has just decided not to cough."},
]

const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"wheel": ["ct_drum"],
	"lean on the mule": ["Mule4"],
}

const HINTS := {
	"Turn the wheel": {"name": "The bright side of a handle"},
}

## [what, x, y, z, yaw, what is under its name, how many]
const LIES := [
	["quill", -15.32, 7.016, -21.42, 40.0, "Among eight others", 1],
	["dice", -39.440, 0.460, 24.220, 20.0, "Somebody was winning", 1],
	["candle", 4.02, 1.066, 43.05, 70.0, "The clerk's, for the late book", 2],
	["scarf", -45.12, 0.375, 22.45, 30.0, "It has been folded very small, and it is not his", 1],
	["tea", 14.62, 0.0, 3.05, 20.0, "It has fallen off a bale. It says nothing on it", 1],
	["apricots", 41.42, 4.66, 11.18, 15.0, "Half of them. Somebody is making them last", 1],
	["salt", 51.42, 0.78, 3.72, 40.0, "For whoever has been good. It has been licked", 1],
	["weight", 26.32, 0.130, 9.72, 0.0, "It says a fifth", 1],
	["strip", -14.45, 7.0, -14.30, 35.0, "Torn off a line, and there is nothing on it", 1],
	["belt", 48.72, 4.0, 30.9, 25.0, "It lies under the black coat. It has been put down very quietly", 1],
	["bowl", 3.62, 1.066, 41.60, 0.0, "Taken off a pilgrim. He was given a larger one", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "gate.left", "p": Vector3(9.40, 0.0, 35.62), "yaw": 0.0, "w": 0.95, "d": 0.50, "h": 0.52, "name": "What was left at the gate", "sub": "It is not locked. The clerk looks up, that is all", "says": "People hand over what they are asked for, and then something else, to show good will. This is the something else.",
		"in": [{"name": "Under the lid", "sub": "Good will, in no order", "with": [["keys", 1], ["bell", 1], ["qud", 3]]}]},
	{"is": "coffer", "id": "owed.post", "p": Vector3(-51.62, 0.0, 26.60), "yaw": 90.0, "w": 1.05, "d": 0.50, "h": 0.52, "name": "The post's own chest", "sub": "Eight names on the lid, burned in", "says": "What a post of the Road is issued with, and it is all there. It has been counted every month.",
		"in": [{"name": "Under the lid", "sub": "Issued, and signed for", "with": [["badge", 1], ["cure", 1], ["salt", 1]]}]},
	{"is": "press", "id": "mule.physic", "p": Vector3(46.60, 0.0, 31.62), "yaw": 180.0, "w": 0.9, "d": 0.42, "h": 1.7, "name": "Physic, for mules", "sub": "The doses are for eight stone of temper", "says": "It is the same physic that they give upstairs. The mules are given the good half.",
		"in": [{"name": "In the cupboard", "sub": "For coughs, and for the vet", "with": [["cure", 1], ["sleep", 1], ["candle", 1]]}]},
	{"is": "basket", "id": "shelf.mend", "p": Vector3(43.10, 4.0, 12.30), "yaw": 70.0, "w": 0.5, "d": 0.36, "h": 0.30, "name": "Everybody's mending", "sub": "One needle, and a list of whose turn it is", "says": "A hundred and fifty of them, and one needle. They have a rota. I have seen worse governed cities.",
		"in": [{"name": "Under a sleeve", "sub": "Kept back, to be shared", "with": [["dumpling", 2], ["strip", 1]]}]},
	{"is": "casket", "id": "scale.purse", "p": Vector3(27.70, 0.46, 10.60), "yaw": -60.0, "name": "The weigher's box", "sub": "He has gone to see about something", "says": "The small weights, and what sticks to them. It is weighed too, at the end of the month.",
		"in": [{"name": "Under the lid", "sub": "Brass, and some of it is money", "with": [["weight", 2], ["qud", 2]]}]},
]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func materials(m: Object) -> void:
	Roof.materials(m)
	C.materials(m)
	Gate.materials(m)
	Rooms.materials(m)
	Week.materials(m)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(W(-40.45, -60.0, 33.47), W(40.45, 60.0, 80.0)), Kit.span(W(-80.0, -60.0, -80.0), W(-40.45, 60.0, 80.0)), Kit.span(W(40.45, -60.0, -80.0), W(80.0, 60.0, 80.0)), Kit.span(W(-40.45, -60.0, -0.05), W(40.45, 60.0, 33.47)),
		Kit.span(W(-40.45, -60.0, -36.05), W(40.45, 5.75, -0.05)), Kit.span(W(-40.45, 5.75, -36.05), W(40.45, 60.0, -0.05)), Kit.span(W(-40.45, -60.0, -80.0), W(40.45, 60.0, -36.05))]      # (the gatehouse, what they are owed, the stable, the lower yard, the doors of the store and the forge under the upper one, that, and the temple's steps)
	z.set_meta("start", [Vector3(0, 0.1, 33.0), 0.0])
	z.set_meta("airs", _airs())
	C.light(k)
	Low.build(z, k)
	Up.build(z, k)
	Gate.build(z, k)
	Rooms.build(z, k)
	Rooms.six(z)
	P.tags(k, NOTES)
	Does.build(z)
	z.set_meta("week", Week.week(z))
	_still(z)
	# what the rooms round the yard throw back: each has a door on the open, and what comes in there comes in ("interior" false)
	z.call("bounce", W(0.0, 0.2, 40.3), W(22.0, 11.0, 11.0), {"energy": 1.0, "prop": 0.6, "interior": false, "without": ["flame", "flame.b"]})      # the gatehouse (2:1:1 power-of-two ratio, strictly inside south wall z 34.8..45.8 so exterior facade never goes black)
	z.call("bounce", W(-49.9, 2.1, 18.3), W(18.0, 4.5, 36.0), {"energy": 1.0, "prop": 0.6, "interior": false, "more": true, "without": ["flame", "flame.b"]})      # what they are owed
	z.call("bounce", W(48.6, 3.55, 17.0), W(15.4, 7.7, 30.8), {"energy": 1.0, "prop": 0.6, "interior": false, "more": true, "without": ["flame", "flame.b"]})      # the stable, and the shelves over it
	for part: GDScript in [Low, Up, Gate, Rooms]:
		part.call("lamps", z)
	_for_the_shell(z)
	_looks(z)


## cloth that the wind moves throws no shadow: each of these is one mesh as wide as the yard, and every lamp with a shadow would draw everything again for it, at every frame
static func _still(z: Node3D) -> void:
	var st := {"done": false}
	z.call("tick", func(_dt: float) -> void:
		if st["done"]:
			return
		st["done"] = true
		for g: Node in z.find_children("*", "GeometryInstance3D", true, false):
			if str(g.name).begins_with("M_h_") or str(g.name).begins_with("P_hg_"):
				(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


## what lies under a roof has its own air: the sky is seen through a door, and does not light the room (bn's _set_air, "pane")
static func _airs() -> Array:
	var room := {"sky": true, "pane": true, "exp": 1.0, "eye": 1.15, "amb": 0.45, "ambc": Color(0.56, 0.50, 0.50)}
	return [
		{"box": AABB(W(-10.6, -0.4, 34.95), W(13.3, 7.3, 10.3)), "fog": 3.0, "amb": 0.32}.merged(room),
		{"box": AABB(W(3.0, -0.4, 35.0), W(7.6, 4.0, 10.0)), "fog": 2.6}.merged(room),
		{"box": AABB(W(-52.3, -0.4, 1.7), W(11.3, 5.0, 30.6)), "fog": 2.2}.merged(room),
		{"box": AABB(W(41.1, -0.4, 1.7), W(11.3, 4.0, 30.6)), "fog": 3.4}.merged(room),
		{"box": AABB(W(41.1, 3.7, 1.7), W(11.3, 3.6, 30.6)), "fog": 2.6}.merged(room),
	]


## (the shell stands round these courts and has no lamps of its own on this side: what burns here lights its walls and eaves too)
static func _shell(z: Node3D) -> int:
	var of: Variant = (z.get("host") as Node).get("its_layer")
	return 1 << int(of["shell"]) if of is Dictionary and (of as Dictionary).has("shell") else 0


static func _for_the_shell(z: Node3D) -> void:
	var bit := _shell(z)
	if bit == 0:
		return
	for l: Light3D in z.get("lamps"):
		if not is_instance_valid(l) or l.has_meta("indoors"):
			continue
		l.light_cull_mask |= bit
		if l.shadow_enabled:
			l.shadow_caster_mask |= bit


## what the wet paving and the lacquer show
static func _looks(z: Node3D) -> void:
	var all: int = int(z.call("layers")) | _shell(z)
	z.call("probe", W(0, 6.0, 17.0), W(81.0, 13.0, 35.0), {"off": W(0, -3.4, 3.0), "interior": false, "mask": all, "far": 90.0, "blend": 2.0})
	z.call("probe", W(0, 13.5, -18.0), W(57.0, 14.0, 36.4), {"off": W(0, -4.2, 2.0), "interior": false, "mask": all, "far": 90.0, "blend": 2.0})
	z.call("probe", W(-3.9, 3.3, 40.0), W(13.4, 7.0, 10.4), {"off": W(2.6, -1.4, 1.0), "far": 20.0})
	z.call("probe", W(7.0, 1.7, 40.0), W(7.2, 3.6, 9.9), {"far": 14.0})
	z.call("probe", W(-46.6, 2.1, 17.0), W(11.2, 4.4, 30.4), {"off": W(-2.2, -0.2, 3.4), "far": 30.0})
	z.call("probe", W(46.6, 1.7, 17.0), W(11.2, 3.6, 30.4), {"far": 30.0})


# ------------------------------------------------------------------ where people stand here, and what they do there: for the sim
## In the zone's axes; yaw in degrees, 0 looks north (-z), 90 west (-x), 180 south. "day" is a weekday's name (BnPlan.WEEK), "hours" from and to
static func marks() -> Array:
	var out: Array = []
	var put := func(id: String, does: String, p: Vector3, yaw: float, who: String, o := {}) -> void:
		out.append({"id": id, "do": does, "p": p, "yaw": yaw, "who": who}.merged(o))
	# the gate
	put.call("gatekeeper", "watch", W(-1.9, 0, 42.9), -90.0, "gatekeeper", {"say": "holds out the left hand for whatever one has in the right"})
	put.call("clerk", "write", W(4.78, 0, 42.5), 90.0, "clerk", {"sit": 0.72, "room": "gat.tally", "say": "writes down who comes in, and does not look up"})
	put.call("clerk.sleep", "lie", W(9.75, 0.34, 43.45), 0.0, "clerk", {"room": "gat.tally", "hours": [2.0, 4.0]})
	put.call("wheel.child", "laugh", W(6.0, 0, 41.2), 90.0, "novice", {"room": "gat.tally", "say": "has been waiting all afternoon for somebody to turn it the right way"})
	# the lower court
	put.call("horn", "blow", W(-9.9, 0, 32.0), 0.0, "ronin", {"sit": 0.45, "day": "sande", "hours": [21.9, 22.1]})
	for j in 12:
		var r := j % 2
		put.call("rider%d" % j, "saddle", W(-15.0 - 3.9 * floorf(j / 2.0) + 1.0, 0, 11.9 if r == 0 else 21.9), 90.0, "ronin" if j % 3 == 0 else "sworn", {"day": "sande", "hours": [20.0, 22.0]})
	for j in 6:
		put.call("shadow%d" % j, "wait", W(3.6 + 0.5 * j, 0, 33.2), 0.0, "shadow", {"day": "sande", "hours": [21.0, 22.0], "say": "is not there, if one looks straight at him"})
	put.call("weigher", "weigh", W(26.72, 0, 11.35), 31.0, "weigher", {"day": "tyusde", "hours": [4.5, 12.0], "say": "pushes the ring along the beam with a pole, and says a number"})
	put.call("weighed", "carry", W(22.4, 0, 9.2), -80.0, "undyed", {"day": "tyusde", "hours": [4.5, 12.0], "path": [W(20.2, 0, 11.6), W(22.4, 0, 9.2)]})
	put.call("book", "write", W(23.0, 0, 11.9), -35.0, "keeper", {"day": "tyusde", "hours": [5.0, 12.0]})
	put.call("purse", "watch", W(28.2, 0, 7.0), 110.0, "purse", {"day": "tyusde", "hours": [5.0, 12.0]})
	for j in 3:
		put.call("smuggler%d" % j, "unload", [W(11.6, 0, 3.2), W(16.0, 0, 3.0), W(20.2, 0, 3.4)][j], [-60.0, 80.0, 20.0][j], "smuggler", {"day": "mande", "hours": [19.0, 24.0]})
	put.call("nobody", "talk", W(17.0, 0, 4.6), 180.0, "purse", {"day": "mande", "hours": [19.0, 23.0], "say": "is speaking to nobody"})
	for n in Week.STALLS.size():
		var q: Array = Week.STALLS[n]
		var a := deg_to_rad(float(q[2]))
		var out_ := W(sin(a), 0, cos(a))
		put.call("seller%d" % n, "sell", W(q[0], 0, q[1]) - out_ * 0.98, rad_to_deg(wrapf(a + PI, -PI, PI)), ["fence", "locksmith", "caravaneer", "knife man", "fence", "undyed", "miner", "tax farmer", "sixth"][n], {"day": "phiraide", "hours": [8.0, 18.0]})
		put.call("buyer%d" % n, "haggle", W(q[0], 0, q[1]) + out_ * (1.45 if n < 8 else 1.05), rad_to_deg(wrapf(a, -PI, PI)), "guest", {"day": "phiraide", "hours": [8.5, 17.5], "sit": 0.10 if n == 8 else 0.0})
	for j in 2:
		put.call("dice%d" % j, "dice", W(-39.40, 0, 23.75 + 1.3 * j), -90.0, "ronin", {"sit": 0.46, "hours": [18.0, 22.5]})
	put.call("dice2", "dice", W(-38.75, 0, 24.50), 90.0, "ronin", {"sit": 0.26, "hours": [18.0, 22.5]})
	for j in 4:
		put.call("play%d" % j, "throw", W(5.6 + 0.9 * j, 0, 13.6 + 0.5 * (j % 2)), 180.0, "undyed", {"day": "mande", "hours": [9.0, 16.0]})
	put.call("juniper", "feed", W(-10.75, 0, 15.2), 28.0, "undyed", {"hours": [17.0, 19.5]})
	put.call("lamps", "light", W(-3.6, 0, 31.0), 60.0, "undyed", {"hours": [16.8, 17.6], "path": [W(-3.6, 0, 31.0), W(-3.6, 0, 17.5), W(3.6, 0, 17.5), W(3.6, 0, 31.0)]})
	put.call("yard", "sweep", W(-6.0, 0, 27.0), 90.0, "old man", {"hours": [6.5, 8.0], "path": [W(-6.0, 0, 27.0), W(-6.0, 0, 16.0), W(6.0, 0, 16.0), W(6.0, 0, 27.0)]})
	for s: float in [-1.0, 1.0]:
		put.call("head%d" % int(s), "watch", W(s * 3.3, 7.0, -0.9), 180.0, "sworn", {"say": "looks over one's head at the gate"})
	# the men who were not paid
	for n in 8:
		var c := Rooms.bay(Rooms.CELLS[n])
		put.call("cell%d" % n, "write", W(-42.22, 0, c + 0.86), -90.0, "ronin", {"sit": 0.45, "room": "cou.ronin", "hours": [19.0, 21.0]})
		put.call("bed%d" % n, "lie", W(-45.20, 0.44, c - 1.20), 90.0, "ronin", {"room": "cou.ronin", "hours": [22.5, 5.0]})
		put.call("table%d" % n, "eat", W(Rooms.TABLE.x + (-0.86 if n < 4 else 0.86), 0, Rooms.TABLE.y - 1.55 + 1.02 * (n % 4)), -90.0 if n < 4 else 90.0, "ronin", {"sit": 0.45, "room": "cou.ronin", "hours": [12.0, 13.0]})
	put.call("months", "scratch", W(-51.2, 0, 20.4), 90.0, "ronin", {"room": "cou.ronin", "say": "is making a stroke, and takes his time over it"})
	put.call("stove", "warm", W(-50.02, 0, 8.0), 90.0, "ronin", {"sit": 0.42, "room": "cou.ronin"})
	# the beasts, and those over them
	put.call("groom", "brush", W(44.9, 0, 21.4), 90.0, "ronin", {"room": "cou.mules", "hours": [16.0, 18.5]})
	put.call("feed", "fork", W(47.6, 0, 28.6), -90.0, "undyed", {"room": "cou.mules", "hours": [6.0, 7.0]})
	put.call("water", "carry", W(46.6, 0, 3.6), 0.0, "undyed", {"room": "cou.mules", "path": [W(46.6, 0, 3.6), W(46.6, 0, 16.6), W(42.6, 0, 17.0)]})
	for t in 3:
		for j in 25:
			for s in 2:
				if j + 25 * t + 75 * s == 87:
					continue
				put.call("shelf%d" % (j + 25 * t + 75 * s), "lie", W(50.95 if s == 0 else 46.55, Rooms.LOFT + [0.27, 1.07, 1.87][t], 13.5 + Rooms.PLACE * (j + 0.5)), 90.0 if s == 0 else -90.0, "undyed", {"room": "cou.loft", "hours": [21.5, 4.5]})
	put.call("mending", "mend", W(43.6, Rooms.LOFT, 11.4), 30.0, "undyed", {"room": "cou.loft", "sit": 0.10})
	# the upper court
	put.call("sweep", "sweep", W(-14.4, Up.Y, -18.9), 40.0, "old man", {"hours": [17.0, 19.0], "say": "sweeps from the left to the right", "path": [W(-12.1, Up.Y, -21.4), W(-13.0, Up.Y, -18.7), W(-15.2, Up.Y, -16.8)]})
	put.call("lean", "stand", W(-16.0, Up.Y, -21.3), -60.0, "old man", {"hours": [19.0, 19.4]})
	for j in 8:
		var a := TAU * j / 8.0
		put.call("turn%d" % j, "turn", W(C.WHEEL.x + 5.6 * cos(a), Up.Y, C.WHEEL.y + 5.6 * sin(a)), rad_to_deg(wrapf(-a, -PI, PI)), "novice", {"hours": [18.9, 19.3], "round": [C.WHEEL.x, C.WHEEL.y, 5.6], "sense": "left"})
	put.call("mast", "haul", W(-8.15, Up.Y, -2.0), 60.0, "undyed", {"hours": [5.8, 6.1]})
	put.call("waits", "sit", W(-27.55, Up.Y, -16.4), -90.0, "novice", {"sit": 0.46, "say": "has been told to wait to be called in, on Tarsḍē"})
	for s: float in [-1.0, 1.0]:
		put.call("steps%d" % int(s), "watch", W(s * 5.3, Up.Y, -34.9), 180.0, "shadow", {"hours": [18.0, 6.0]})
	return out
