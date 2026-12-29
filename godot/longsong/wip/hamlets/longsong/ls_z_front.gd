extends RefCounted
## THE FRONT: everything one goes through to come to the door (PLAN.md, section 3). What it is built of is in ls_avenue.gd (from the bridge to the forecourt) and ls_approach.gd (the cliff, the
## stair, the threshold, the roof over the Hall); what stands and moves along it in ls_wayside.gd; the house itself, the hill and the valley are the outside's (ls_out.gd).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const A := preload("res://longsong/ls_approach.gd")
const B := preload("res://longsong/ls_avenue.gd")
const W := preload("res://longsong/ls_wayside.gd")
const Roads := preload("res://longsong/ls_roads.gd")
const Marks := preload("res://longsong/ls_marks.gd")
const Land := preload("res://longsong/ls_land.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const NOTES := [
	# the bridge
	{"kind": "look", "id": "stones", "name": "Stones on the wall", "say": "Look at the stones", "sub": "No two of them alike", "p": Vector3(3.1, -5.9, -244.0), "reach": 2.4, "toward": Vector3(3.84, -6.5, -244.0), "box": [3.5, -6.552, -246.3, 4.2, -6.3, -241.4],
		"title": "From home", "text": "Flint, slate, sandstone, a corner of somebody's doorstep. Nobody is asked to bring one. One hears of it on the road, a day or two too late, and most people go back."},
	{"kind": "look", "id": "gap", "name": "A gap in the row", "say": "Look at the gap", "sub": "It is kept clear", "p": Vector3(3.1, -5.9, -235.2), "reach": 1.9, "toward": Vector3(3.84, -6.5, -235.2), "box": [3.70, -6.552, -235.50, 3.98, -6.40, -234.88],
		"title": "A gap", "text": "Between a red one and a grey one there is room for a third, and nobody has used it. A slip of paper lies under the red one. *Will be brought back.*"},
	{"kind": "look", "id": "brick", "name": "A piece of brick", "say": "Look at the brick", "sub": "One side of it is black", "p": Vector3(3.1, -5.9, -233.2), "reach": 1.7, "toward": Vector3(3.8, -6.5, -233.2), "box": [3.66, -6.552, -233.32, 3.90, -6.46, -233.06],
		"title": "A piece of brick", "text": "It is a brick as they burn them at Voth, and it has been in a second fire.\n\nA carter brought it. He had been asked to put it down here, and he had been asked not to say by whom."},
	{"kind": "look", "id": "pier", "name": "The third pier", "say": "Look at the wall", "sub": "It is polished here", "p": Vector3(-4.0, -5.9, -228.2), "reach": 2.0, "toward": Vector3(-4.95, -6.5, -228.2), "wide": 0.8,
		"title": "A place to stand aside", "text": "The bridge is wider here, so that whoever has changed their mind is not in anybody's way.\n\nThe wall has been polished by elbows. They were all looking back at the road."},
	# the gate
	{"kind": "look", "id": "over", "name": "Over the gate", "say": "Read what is over the gate", "sub": "It is quite short", "p": Vector3(0.0, -5.9, -206.0), "reach": 5.0, "toward": Vector3(0, 2.42, -198.1), "box": [-1.6, 1.6, -198.4, 1.6, 3.2, -197.8], "view": 60.0,
		"title": "Over the gate", "text": "*Longsong*, and under it a line in smaller letters, because the mason had been told that it was only a question.\n\n*What have you come to remember?*"},
	{"kind": "look", "id": "nest", "name": "A nest", "say": "Look up", "sub": "Between the leaf and the wall", "p": Vector3(4.6, -5.7, -190.9), "reach": 2.4, "toward": Vector3(5.7, -4.2, -190.8), "box": [5.40, -4.80, -190.95, 5.82, -4.12, -190.45], "view": 60.0,
		"title": "Why it is open", "text": "Swallows have built between the leaf and the wall, so the gate cannot be shut.\n\nIn winter, when they are away, it is the hinges."},
	{"kind": "look", "id": "other", "name": "The other drum", "say": "Look at the drum", "sub": "It looks new", "p": Vector3(4.4, -5.6, -188.2), "reach": 2.0, "toward": Vector3(5.5, -4.6, -188.7), "box": [5.2, -4.98, -190.2, 7.6, -3.4, -187.8], "only": ["DrumE"], "wide": 0.8,
		"title": "The one on the way out", "text": "They were hung in the same week. The other one has had four new skins of brass since then. This one has its first.\n\nPeople come out with something in both hands."},
	{"kind": "look", "id": "inside", "name": "Over the gate, inside", "say": "Read what is on this side", "sub": "One has walked under it", "p": Vector3(0.0, -5.9, -178.0), "reach": 3.4, "toward": Vector3(0, 2.42, -179.6), "box": [-1.6, 1.6, -180.2, 1.6, 3.2, -179.4], "view": 60.0,
		"title": "On this side", "text": "*And what are you taking with you?*\n\nOn the way in one has it at one's back. It was suggested that people should be told. They are told: it is on the back of the pass, in a small hand."},
	# the long water and what grows beside it
	{"kind": "read", "id": "letters", "name": "Letters under the water", "say": "Read what is under the water", "sub": "Brass, let into the black", "p": Vector3(0.0, -6.0, -59.6), "reach": 2.6, "toward": Vector3(0, -7.53, -58.4), "plate": [-2.3, -7.53, -58.95, 2.3, -57.85],
		"title": "Under the water", "text": "*Now turn round.*\n\nIt cannot be made out from the paving. It is for whoever has already got their feet wet."},
	{"kind": "look", "id": "pear", "name": "A tag of lead", "say": "Read the tag", "sub": "Every trunk has one", "tree": [1.0, 0, 2], "reach": 1.9,
		"title": "Number three", "text": "The pears are counted on the branch, and again in the basket. What is missing in between is entered as *Road*.\n\nThis tree stands near the walk, and gives the road two in three."},
	{"kind": "look", "id": "trial", "name": "An arch in the grass", "say": "Look at the arch", "sub": "It does not lead anywhere", "p": Vector3(36.2, -5.9, -145.2), "reach": 2.6, "toward": Vector3(36.0, -5.6, -143.0), "box": [34.0, -7.4, -144.2, 38.0, -4.0, -141.8], "wide": 1.2,
		"title": "The small gate", "text": "Before the gate was built it was built here, a third of the size, of stones that had been cut wrong, to see whether it would stand. Somebody was told to watch it for a year.\n\nNobody has written down that the year is over."},
	{"kind": "look", "id": "pace", "name": "The broad steps", "say": "Look at the steps", "sub": "Neither one stride nor two", "p": Vector3(6.0, -5.9, -51.6), "reach": 2.6, "toward": Vector3(6.0, -7.3, -49.4), "plate": [2.0, -7.34, -49.98, 10.0, -49.62], "wide": 1.4,
		"title": "Too long and too short", "text": "Each of them is too long for one stride and too short for two. This was pointed out to the builder, who said that it had been a great deal of trouble.\n\nNobody has ever come to the top of them out of breath."},
	# the forecourt
	{"kind": "look", "id": "fires", "name": "The two fires", "say": "Look at the oven", "sub": "There is another across the court", "p": Vector3(20.2, 1.3, -21.6), "reach": 2.0, "toward": Vector3(21.0, 1.7, -20.7), "box": [20.4, 1.75, -21.7, 23.6, 3.3, -18.3], "wide": 1.0,
		"title": "Two fires", "text": "When one of them burns low it is lit again from the other.\n\nIt has been asked which is the old one. Both sides of the court have been asked, and there is an answer from each."},
	{"kind": "look", "id": "ring", "name": "An iron ring", "say": "Look at the ring", "sub": "For a horse", "p": Vector3(10.6, 1.0, -24.45), "reach": 1.7, "toward": Vector3(9.93, 0.42, -24.45), "box": [9.895, 0.26, -24.60, 9.96, 0.56, -24.30],
		"title": "How long it takes", "text": "Round the ring there is a groove in the granite, as deep as a thumb.\n\nPeople say to their horses that they will not be long."},
	{"kind": "look", "id": "still", "name": "The still water", "say": "Look into the water", "sub": "The stair is in it", "p": Vector3(-24.0, 1.3, -15.8), "reach": 2.0, "toward": Vector3(-24.0, 0.42, -13.0), "plate": [-39.4, 0.42, -14.2, -4.7, -7.4], "wide": 1.0,
		"title": "Three benches", "text": "The benches do not look at the stair. They look at the water, and the stair is in that.\n\nThey are for people who have brought somebody. One can see them as far as the second turn."},
	# the yards
	{"kind": "look", "id": "signs", "name": "Fifteen signs", "say": "Look at the signs", "sub": "Over the door on the left hand", "p": Vector3(71.0, 1.6, 0.6), "reach": 4.0, "toward": Vector3(71.0, 5.1, 6.3), "box": [60.9, 4.7, 6.1, 81.2, 5.5, 6.45], "view": 60.0, "wide": 1.6,
		"title": "Who comes first", "text": "One for each of the hamlets, in the order in which they come in on Manḍē. Nobody has ever laid down an order.\n\nThe first is the one with the farthest to go. The last can see the door from its beds."},
	{"kind": "look", "id": "thumb", "name": "The beam scale", "say": "Look at the beam", "sub": "It shines in one place", "p": Vector3(64.6, 1.6, 0.2), "reach": 1.9, "toward": Vector3(65.05, 2.33, -1.10), "box": [64.90, 2.24, -1.18, 65.20, 2.42, -1.02], "view": 60.0,
		"title": "A thumb", "text": "Whoever weighs has a thumb on the beam. It has worn a hollow in the brass, and everybody can see it.\n\nIt is on the side of the board. It makes a sack heavier, and it always has."},
	{"kind": "look", "id": "hook", "name": "The seventeenth hook", "say": "Look at the heap", "sub": "Eighteen others are smaller", "p": Vector3(-81.0, 1.4, -1.7), "reach": 2.2, "toward": Vector3(-82.6, 0.9, -1.74), "box": [-83.8, 0.0, -2.7, -81.4, 2.05, -0.8], "wide": 0.9,
		"title": "The seventeenth", "text": "Nineteen hooks, one for each house of the Order, and under each what is to go there with the next carts.\n\nThe seventeenth has not been fetched for some time. It is added to every quarter. Nobody has said to stop."},
	{"kind": "look", "id": "grain", "name": "Barley, airing", "say": "Look at the barley", "sub": "Six cloths of it", "p": Vector3(74.2, 1.4, -17.4), "reach": 2.6, "toward": Vector3(76.4, 0.06, -20.0), "box": [74.8, 0.0, -22.3, 78.2, 0.2, -18.0], "wide": 1.4,
		"title": "Barley", "text": "Five of the cloths are raked up and down, as barley is.\n\nOn the sixth somebody has put a stone, and gone round it. It airs just as well. There has been a complaint from the garden all the same."},
	{"kind": "look", "id": "paper", "name": "Paper, drying", "say": "Look at the paper", "sub": "Forty-four sheets, and a frame", "p": Vector3(-74.8, 1.4, -29.0), "reach": 2.4, "toward": Vector3(-74.8, 0.5, -27.2), "only": ["Paper"], "wide": 1.6,
		"title": "In two halves", "text": "At evening they are carried in, and at this season they are carried in before the Dark as well, and out again after it.\n\nPaper that has dried in two halves is kept for letters that can wait."},
	# the drill ground
	{"kind": "look", "id": "circle", "name": "A ring in the paving", "say": "Look at the ring", "sub": "It shines in two places", "p": Vector3(-68.0, 0.3, -43.6), "reach": 2.0, "toward": Vector3(-68.0, 0.0, -45.0), "plate": [-68.45, 0.006, -45.45, -67.55, -44.55], "wide": 0.8,
		"title": "Two polished places", "text": "The stone is polished in the middle, where the master stands, and all along the edge, where one lands."},
	{"kind": "look", "id": "staves", "name": "A rack of staves", "say": "Look at the rack", "sub": "Twelve places", "p": Vector3(-47.6, 1.4, -44.0), "reach": 1.9, "toward": Vector3(-46.2, 1.2, -44.0), "box": [-46.7, 0.0, -45.7, -45.9, 1.95, -42.3],
		"title": "Eleven", "text": "Twelve places, and eleven staves. A slip of paper on the empty one asks for it back. It is the fourth slip, and each has been more polite than the one before."},
	{"kind": "look", "id": "fourth", "name": "The fourth post", "say": "Look at the post", "sub": "The other three are worn all over", "p": Vector3(-87.7, 1.2, -36.4), "reach": 1.8, "toward": Vector3(-88.6, 1.20, -37.0), "box": [-88.78, 1.04, -37.18, -88.42, 1.42, -36.82],
		"title": "In one place", "text": "It has been struck in one place, until the rope was through, and then the wood. The place is as high as a child's shoulder.\n\nWhoever began it has long since grown, and has not moved it."},
	# the Great Stair
	{"kind": "look", "id": "hand", "name": "Water in the wall", "say": "Look at the wall", "sub": "There is a channel in its head", "run": [0, 12], "reach": 2.0,
		"title": "A hand's breadth", "text": "The water comes down in the head of the wall, from the top to the bottom, and one can keep a hand in it all the way.\n\nThose who carry at night do. They say that it is quicker than a lamp, and it leaves the other one free."},
	{"kind": "look", "id": "red", "name": "A red step", "say": "Look at the step", "sub": "The others are grey", "run": [1, 57], "reach": 1.9,
		"title": "One of red stone", "text": "Sandstone, and one edge of it is black. There is none in the valley.\n\nIn the accounts for this stair a hundred and ninety-one steps are paid for. There are a hundred and ninety-two."},
	{"kind": "look", "id": "cup", "name": "A cup on a chain", "say": "Look at the cup", "sub": "It has a dent", "p": Vector3(-32.6, 24.5, -2.2), "reach": 1.8, "toward": Vector3(-32.69, 24.0, -2.43), "box": [-32.80, 23.90, -2.56, -32.56, 24.06, -2.30],
		"title": "All the way", "text": "From here it is a hundred and forty-two steps to the bottom. The cup has done it once, by itself, and could be heard as far as the kitchen.\n\nIt was given the chain afterwards. So were the others, who had done nothing."},
	# the threshold
	{"kind": "look", "id": "nail", "name": "A nail in the paving", "say": "Look at the nail", "sub": "There are others", "p": Vector3(3.4, 31.4, 8.0), "reach": 1.8, "toward": Vector3(3.4, 31.0, 8.6), "box": [3.35, 30.99, 8.55, 3.45, 31.02, 8.65],
		"title": "Eleven nails", "text": "The threshold is nine metres deep and a hundred and twenty-four long, and it is empty. It has been proposed eleven times to put something there.\n\nEach nail is where it was to have stood."},
	{"kind": "look", "id": "box", "name": "A box of stone", "say": "Listen to the box", "sub": "There is a good deal in it", "p": Vector3(38.4, 32.2, 0.2), "reach": 2.2, "toward": Vector3(39.4, 31.9, -0.6), "box": [39.2, 31.0, -2.15, 41.15, 32.8, -0.25],
		"title": "Off the roofs", "text": "What falls on the roofs goes into the dark for a day and a half, and comes out here. After that it has the wall, the steps, the long water and the gate, and then the valley has it.\n\nThe house has never asked for any of it back."},
	{"kind": "look", "id": "late", "name": "A lamp in the wall", "say": "Look up", "sub": "Between two windows of the east tower", "p": Vector3(8.1, 32.5, 7.6), "reach": 3.0, "toward": Vector3(8.15, 53.0, 12.9), "wide": 1.0, "view": 75.0,
		"title": "For whoever is late", "text": "It is lit at dusk, and it is put out when everybody is in.\n\nIt was last put out eleven years ago."},
	# over the Hall
	{"kind": "look", "id": "horns", "name": "Two long horns", "say": "Look at the horns", "sub": "There is a cushion behind each", "p": Vector3(0.0, 50.2, 31.0), "reach": 3.0, "toward": Vector3(2.5, 50.0, 31.4), "box": [2.55, 49.0, 28.2, 3.25, 50.4, 32.8], "wide": 0.9,
		"title": "One breath", "text": "At five and at seven two people blow them, and the one takes breath while the other does not.\n\nDown in the valley they are of the opinion that it is one person, and that they ought to be let off."},
	{"kind": "look", "id": "long", "name": "A long box", "say": "Look at the box", "sub": "It is locked with a wheel", "p": Vector3(-14.0, 50.2, 29.6), "reach": 2.4, "toward": Vector3(-14.0, 49.7, 28.4), "box": [-24.5, 49.0, 27.8, -10.9, 49.85, 28.8], "wide": 1.4,
		"title": "Thirteen metres and a half", "text": "What hangs from the threshold on Sanḍē lies in it for the rest of the week. It takes thirty people to carry it down.\n\nThey carry the cloth. The box has never been through any door. It was built round it."},
] + Roads.NOTES

const HOLDS := [
	{"is": "basket", "id": "fro.late", "p": Vector3(5.12, -7.08, -186.0), "yaw": 270.0, "w": 0.50, "d": 0.38, "h": 0.24, "name": "A basket on a line", "sub": "It has been let down", "says": "For whoever comes when the porter has gone up. What is still in it by daylight belongs to the swallows.",
		"in": [{"name": "In the basket", "sub": "The bread is today's", "with": [["bun", 1], ["cheese", 1]]}]},
	{"is": "basket", "id": "fro.twigs", "p": Vector3(24.45, 0.0, -20.9), "yaw": 180.0, "w": 0.62, "d": 0.50, "h": 0.42, "name": "Juniper", "sub": "Cut last autumn, and dry", "says": "A twig is enough. Those who put on an armful have usually something to say to somebody.",
		"in": [{"name": "In the basket", "sub": "Somebody has tied them in handfuls", "with": [["incense", 4], ["herbs", 1]]}]},
	{"is": "coffer", "id": "fro.weigher", "p": Vector3(63.1, 0.0, 0.03), "yaw": 180.0, "w": 0.90, "d": 0.50, "h": 0.52, "name": "The weigher's chest", "sub": "It serves as a seat", "says": "Slips, a pen, a cake of salt from somebody who was grateful, and a glass, for when they argue.",
		"in": [{"name": "On top", "sub": "What is wanted every time", "with": [["slip", 4], ["pen", 1], ["ink", 1]]}, {"name": "Under that", "sub": "What is not", "with": [["salt", 1], ["glasslet", 1]]}]},
	{"is": "coffer", "id": "fro.seventeen", "p": Vector3(-81.9, 0.0, 0.35), "yaw": 90.0, "w": 0.86, "d": 0.48, "h": 0.50, "name": "The seventeenth, this quarter's", "sub": "Nobody has fetched it", "says": "Paper, tea, something for a cough. There is a letter with every one, and every letter begins as though the last had been answered.",
		"in": [{"name": "On top", "sub": "It is what they had asked for", "with": [["quire", 1], ["herbs", 2]]}, {"name": "Under that", "sub": "It is what they had not", "with": [["tea", 1], ["honey", 1], ["scarf", 1]]}]},
	{"is": "coffer", "id": "fro.horns", "p": Vector3(4.7, 49.0, 32.3), "yaw": 270.0, "w": 0.80, "d": 0.44, "h": 0.46, "name": "The players' chest", "sub": "It smells of butter", "says": "Butter for the lips, a scarf against the wind, and beads, to count how long one can.",
		"in": [{"name": "In the chest", "sub": "For two", "with": [["butter", 1], ["scarf", 1], ["beads", 1]]}]},
]
const LIES := [
	["cheese", 4.70, -7.06, -227.6, 10.0, "Somebody sat here and did not finish it", 1],
	["apricots", -23.2, 0.44, -16.95, 80.0, "On the middle bench", 1],
	["beads", -34.0, 0.44, -16.95, 20.0, "Whoever it was got up in a hurry", 1],
	["glasslet", 19.4, 31.44, 12.82, 0.0, "It has run out", 1],
	["stave", -61.0, 1.38, -60.98, 14.0, "It has been put down, for once", 1],
	["flag", 27.0, 0.0, -25.6, 40.0, "It has come down off something", 1],
	["card", -63.52, 0.761, -0.04, 12.0, "It says *Nineteen*, and nothing else", 1],
]
const LINES := {"paper": ["Paper"], "other": ["DrumE"]}
const HINTS := {}


static func materials(m: RefCounted) -> void:
	A.materials(m)
	Flora.materials(m)
	W.materials(m)
	Roads.materials(m)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0, -7.5, -240), 180.0])
	Land.load_data()
	B.bridge(z, k)
	B.gate(z, k, m)
	B.pool(z, k)
	B.lawns(z, k)
	B.broad(z, k)
	B.foot(z, k)
	B.drill(z, k)
	A.stair(z, k)
	A.sides(z, k)
	A.terrace(z, k)
	A.over(z, k)
	B.plant(z, k)
	B.stones(k)
	B.lamps(z, k)
	W.build(z, k, m)
	Roads.build(z, k)
	# an arm's length of the channel in the wall's head, for whoever looks at it
	var at := A.step_at(0, 12)
	var a := Vector3(at.x - 0.9, A.level(0, at.x - 0.9) + 0.94, -13.755)
	var b := Vector3(at.x + 0.9, A.level(0, at.x + 0.9) + 0.94, -13.755)
	var run := BoxMesh.new()
	run.size = Vector3(a.distance_to(b), 0.02, 0.23)
	var e := (b - a).normalized()
	var stands := Transform3D(Basis(e, Vector3.BACK.cross(e), Vector3.BACK), (a + b) * 0.5)
	(z.get_meta("lines") as Dictionary)["hand"] = func() -> Array: return [[run, z.global_transform * stands]]


## the notes whose place is worked out: a tree's tag, a step of the stair
static func placed(row: Dictionary) -> Dictionary:
	if row.has("roads"):
		return Roads.placed(row)
	if row.has("tree"):
		var q: Array = row["tree"]
		var p := W.pear_at(q[0], q[1], q[2])
		var t := p + Vector3(-0.150 * float(q[0]), 1.02, 0.0)
		return {"p": t + Vector3(-0.5 * float(q[0]), 0.3, 0.0), "toward": t, "box": [t.x - 0.05, t.y - 0.05, t.z - 0.06, t.x + 0.05, t.y + 0.05, t.z + 0.06]}
	if row.has("run"):
		var r: Array = row["run"]
		var s := A.step_at(r[0], r[1])
		var z0: float = A.RUNS[r[0]][3]
		if row["id"] == "hand":
			return {"p": Vector3(s.x, s.y + 1.4, z0 + 1.2), "toward": Vector3(s.x, s.y + 1.0, z0 + 0.1), "wide": 0.8}
		return {"p": Vector3(s.x, s.y + 0.7, z0 + 2.8), "toward": Vector3(s.x, s.y, z0 + 2.8), "plate": [s.x - 0.28, s.y, z0 + 0.6, s.x + 0.28, z0 + 5.9], "wide": 0.6}
	return {}


# ------------------------------------------------------------------ WHO STANDS, SITS AND WORKS HERE
static func places() -> Array:
	var out: Array = []
	var add := func(id: String, room: String, name: String, acts: Array, pose: String, at: Array, o := {}) -> void:
		out.append({"id": id, "room": room, "name": name, "acts": acts, "pose": pose, "h": 0.45 if pose == "sit" else 0.0, "at": at}.merged(o))
	add.call("fro.gate", "fro.gate", "in the Great Gate", ["GUARD"], "stand", [[3.3, -7.5, -197.0, 0.0], [-3.3, -7.5, -197.0, 0.0], [4.6, -7.5, -184.6, 270.0], [-4.6, -7.5, -184.6, 90.0]])
	add.call("fro.drums", "fro.gate", "at the great wheels", ["PRAY", "PILGRIM"], "stand", [[-4.55, -7.5, -189.0, 270.0], [-4.9, -7.5, -190.3, 300.0], [4.55, -7.5, -189.0, 90.0]])
	var seats: Array = []
	for e: float in [-1.0, 1.0]:
		for zz: float in [-228.8, -228.2, -227.6]:
			seats.append([4.68 * e, -7.5, zz, 270.0 if e > 0.0 else 90.0])
	add.call("fro.bridge", "fro.road", "the seats on the bridge", ["REST", "PILGRIM"], "sit", seats)
	var rail: Array = []
	for j in 12:
		var e := 1.0 if j % 2 == 0 else -1.0
		rail.append([3.15 * e, -7.5, -258.0 + 2.6 * j, 90.0 if e > 0.0 else 270.0])
	add.call("fro.stones", "fro.road", "along the wall of the bridge", ["PILGRIM", "TALK"], "stand", rail)
	var side: Array = []
	for j in 26:
		var e := 1.0 if j % 2 == 0 else -1.0
		side.append([lerpf(8.6, 15.0, F.rnd(j, 5)) * e, -7.5, -170.0 + 4.3 * j, 180.0 if e > 0.0 else 0.0])
	add.call("fro.walk", "fro.avenue", "beside the long water", ["WALK", "PILGRIM", "TALK"], "stand", side)
	var under: Array = []
	for e: float in [-1.0, 1.0]:
		for j in 12:
			var p := W.pear_at(e, j % 2, j)
			under.append([p.x + 1.3 * e, -7.44, p.z + 0.8, 90.0 * e])
	add.call("fro.pears", "fro.avenue", "under the pears", ["REST", "WORK", "TALK"], "cushion", under, {"work": "garden"})
	var bench: Array = []
	for q: Array in [[-36.0, -31.0], [-26.5, -21.5], [-17.0, -12.0]]:
		for j in 5:
			bench.append([lerpf(float(q[0]) + 0.5, float(q[1]) - 0.5, j / 4.0), 0.0, -16.95, 180.0])
	add.call("fro.still", "fro.foot", "the benches by the still water", ["REST", "WATCH", "PILGRIM"], "sit", bench)
	add.call("fro.fires", "fro.foot", "at the juniper fires", ["PRAY", "PILGRIM", "WORK"], "stand", [[22.0, 0.0, -22.7, 180.0], [-22.0, 0.0, -22.7, 180.0], [24.6, 0.0, -21.9, 180.0], [-24.6, 0.0, -21.9, 180.0]], {"work": "fires"})
	var ring: Array = []
	for r in 4:
		for c in 8:
			ring.append([-77.0 + 2.6 * c, 0.0, -53.0 + 2.9 * r, 0.0])
	add.call("fro.drill", "fro.drill", "the drill ground", ["DRILL"], "stand", ring)
	add.call("fro.master", "fro.drill", "in the middle of the ring", ["DRILL"], "stand", [[-68.0, 0.0, -45.0, 180.0]], {"work": "master"})
	var steps: Array = []
	for r in 3:
		for c in 63:
			var x := -87.6 + 0.632 * c + 0.12 * (F.rnd(c, r + 21) - 0.5)
			var free := true
			for w: float in B.WAYS:
				free = free and absf(x - w) > B.WAYW + 0.28
			if free:
				steps.append([snappedf(x, 0.01), 0.46 * r, -58.84 - 0.95 * r, 180.0])
	add.call("fro.steps", "fro.drill", "the steps at the drill ground", ["WATCH", "REST"], "sit", steps, {"h": 0.46})
	var late: Array = []      # (and those who have come too late for a seat: two deep on the other three sides, and nobody between the ring and the drum)
	for r in 2:
		for c in 26:
			late.append([-85.0 + 1.3 * c + 0.65 * r, 0.0, -34.2 + 1.0 * r, 0.0])
		for c in 13:
			late.append([-51.4 + 1.0 * r, 0.0, -53.6 + 1.3 * c + 0.65 * r, 270.0])
			late.append([-84.6 - 1.0 * r, 0.0, -53.6 + 1.3 * c + 0.65 * r, 90.0])
	add.call("fro.round", "fro.drill", "round the drill ground", ["WATCH"], "stand", late)
	add.call("fro.posts", "fro.drill", "at the posts", ["DRILL"], "stand", [[-87.8, 0.0, -52.0, 270.0], [-87.8, 0.0, -47.0, 270.0], [-87.8, 0.0, -42.0, 270.0], [-87.8, 0.0, -37.0, 270.0]])
	add.call("fro.scale", "fro.east", "at the beam scale", ["WORK"], "stand", [[64.35, 0.0, -0.25, 120.0], [65.6, 0.0, -0.2, 0.0]], {"work": "weigh"})
	add.call("fro.sacks", "fro.east", "where the valley unloads", ["WORK"], "stand", [[63.0, 0.0, -7.9, 0.0], [64.0, 0.0, -10.2, 270.0], [78.4, 0.0, 2.4, 180.0], [70.2, 0.0, -8.5, 270.0], [80.2, 0.0, -7.0, 0.0]], {"work": "carry"})
	add.call("fro.lists", "fro.west", "where the carts are made up", ["WORK"], "stand", [[-63.2, 0.0, -0.98, 180.0], [-81.8, 0.0, -10.0, 270.0], [-81.8, 0.0, -18.0, 270.0], [-68.4, 0.0, -13.0, 120.0], [-77.4, 0.0, -6.2, 0.0]], {"work": "carry"})
	add.call("fro.step", "fro.stair", "on the turns of the stair", ["REST", "SICK", "PILGRIM"], "stand", [[37.0, 7.874, -5.0, 0.0], [38.2, 7.874, -8.0, 90.0], [-37.0, 23.24, 1.0, 0.0], [-38.2, 23.24, -3.0, 270.0]])
	var lng: Array = []
	for e: float in [-1.0, 1.0]:
		for j in 9:
			lng.append([lerpf(15.0, 24.4, j / 8.0) * e, 31.0, 12.72, 0.0])
	add.call("fro.sill", "fro.terrace", "the long seats before the house", ["REST", "TALK", "WATCH"], "sit", lng)
	add.call("fro.edge", "fro.terrace", "at the wall of the threshold", ["WATCH", "REST"], "stand", [[-18.0, 31.0, 5.0, 0.0], [-30.0, 31.0, 5.0, 0.0], [-52.0, 31.0, 5.0, 0.0], [12.0, 31.0, -1.0, 0.0], [30.0, 31.0, -1.0, 0.0], [55.0, 31.0, 5.0, 0.0]])
	add.call("fro.horns", "fro.roof", "at the long horns", ["RITE"], "stand", [[2.9, 49.0, 33.4, 0.0], [-2.9, 49.0, 33.4, 0.0]], {"work": "horns"})
	return out + Roads.places()


static func stores() -> Array:
	return [
		{"id": "fro.barley", "room": "fro.east", "kind": "sack", "good": "barley", "kg": 3300.0, "m3": 5.30, "p": [63.0, 0.0, -9.0], "n": 66},
		{"id": "fro.greens", "room": "fro.east", "kind": "basket", "good": "vegetables", "kg": 120.0, "m3": 0.62, "p": [80.3, 0.0, -8.8], "n": 5},
		{"id": "fro.butter", "room": "fro.east", "kind": "jar", "good": "butter", "kg": 260.0, "m3": 0.40, "p": [82.1, 0.0, -4.0], "n": 4},
		{"id": "fro.paper", "room": "fro.west", "kind": "crate", "good": "bark_paper", "kg": 2100.0, "m3": 6.60, "p": [-83.2, 0.0, -13.0], "n": 30},
		{"id": "fro.cloth", "room": "fro.west", "kind": "bale", "good": "yak_wool", "kg": 700.0, "m3": 1.90, "p": [-83.2, 0.0, -13.0], "n": 26},
		{"id": "fro.twigs", "room": "fro.foot", "kind": "basket", "good": "incense", "kg": 16.0, "m3": 0.15, "p": [24.4, 0.0, -20.9], "n": 2},
	]
