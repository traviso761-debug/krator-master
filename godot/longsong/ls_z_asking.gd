extends RefCounted
## THE ASKING: twelve metres of dark passage through the front of the house, and everybody who comes in goes through it (PLAN.md, section 3).
##   THE WAY IN IS AN ECLIPSE. Across the passage stands a black stone of the same line as the arch behind it, and behind that arch is day. From the door there is a rim of light
##   all round the stone. Where one is asked it is dark. As one goes on, the light breaks out at one side.
##   At the stone lies a book, and over it hangs the one lamp. Whatever is said is written down by a pen on two brass arms that come out of the stone; the hand that moves it
##   is in the next room, behind a half door, and does not look up. After dark there is nobody at that desk.
##   From the hall the same stone is gold.
##   EAST, the porter: a round room with a white table, and on the table is the bridge, with everybody who is on it. WEST, what is left at the door. South-west, forty brooms.
## Axes: x east, z south; one comes in at z 0 and goes toward +z. So the left of whoever reads is +x. `desk()` is the stone's own frame: x to the reader's right, z toward them.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")

const HW := 2.4                        # the passage
const SP := 3.10
const RISE := 1.20
const IN := 12.09                      # ... as far as the back of the hall's wall
const BOX := Vector3(1.63, 3.66, 1.0)  # the chamber the gate's leaves stand in by day
const ST0 := 8.10                      # the stone: its face, its back
const ST1 := 8.60
const SW := 1.15
const SH := 3.0
const SR := 1.9
const DARK := 8.0                      # from here on the walls are white
const PORTER := Vector2(7.5, 6.0)
const ARMS := Vector2(-7.5, 6.0)
const RR := 3.9
const WALL := 3.15
const TOP := 4.6
# the page
const PAGE := Vector2(0.56, 0.74)
const EDGE := Vector4(0.055, 0.075, 0.040, 0.055)
const PITCH := 0.043
const HIGH := 0.0285
const SAID := [8, 10, 5, 8, 9, 5, 5, 7, 8, 4]      # how many signs each of today's ten answers took
const FIRST := 31
const ARM := 0.58                      # either half of the pen's arm
const SHOULDER := Vector3(0.66, 1.62, 0.05)

const NOTES := [
	{"kind": "read", "id": "book", "name": "The Register", "say": "Read what was said today", "sub": "Ten answers so far", "p": Vector3(0.0, 1.1, 7.2), "reach": 1.7, "toward": Vector3(0.30, 1.15, 7.56), "box": [0.02, 0.98, 7.16, 0.60, 1.40, 7.98], "till": "signed",
		"title": "The Register", "pages": [
			"*What it was called before.*\n*Nothing. I am only carrying this.*\n*My mother's soup.*\n*Whether I shut the gate.*\n*A name. It began with an R.*\n*The third verse.*\n*How she laughed.*\n*Nothing. (Said twice.)*\n*I would sooner not say.*\n*The way down.*\n\nThen a number, with nothing after it.",
			"Yesterday.\n\n*The name of the dog.*\n*I was told that there would be soup.*\n*What my brother did with the money.*\n*It is written on my hand.*\n*Everything, please.*\n*That I was here before.*\n*Which of us was supposed to come.*",
			"The first leaf of every volume, in another hand.\n\nWrite down what is said. Do not improve it. If nothing is said, write that. If they ask what you have come to remember, there is a second book."]},
	{"kind": "read", "id": "book2", "name": "The Register", "say": "Read one's own line", "sub": "It is eleventh", "p": Vector3(0.0, 1.1, 7.2), "reach": 1.7, "toward": Vector3(0.30, 1.15, 7.56), "box": [0.02, 0.98, 7.16, 0.60, 1.40, 7.98], "after": "signed",
		"title": "The Register", "pages": [
			"*What it was called before.*\n*Nothing. I am only carrying this.*\n*My mother's soup.*\n*Whether I shut the gate.*\n*A name. It began with an R.*\n*The third verse.*\n*How she laughed.*\n*Nothing. (Said twice.)*\n*I would sooner not say.*\n*The way down.*\n\nAnd under that one's own. It looks shorter than it was.",
			"The first leaf of every volume, in another hand.\n\nWrite down what is said. Do not improve it. If nothing is said, write that. If they ask what you have come to remember, there is a second book."]},
	{"kind": "look", "id": "stone", "name": "The stone", "say": "Look into the stone", "sub": "It is very well polished", "p": Vector3(0.62, 1.5, 7.2), "reach": 2.4, "toward": Vector3(0.7, 2.3, 8.1), "box": [-1.15, 1.4, 8.09, 1.15, 3.0, 8.2],
		"title": "The stone", "text": "Black, and polished until one can see the door in it, and somebody standing in the door.\n\nThey look as though they had been asked something."},
	{"kind": "look", "id": "arms", "name": "A brass arm", "say": "Look at the arm", "sub": "It comes out of the stone", "p": Vector3(-0.85, 1.4, 7.4), "reach": 1.9, "toward": Vector3(-0.60, 1.72, 7.90), "box": [-0.75, 1.53, 7.70, -0.45, 1.95, 8.11],
		"title": "A brass arm", "text": "The porter writes in the next room, and this does what the porter does. There is a third pen, a long way further in, and it does the same.\n\nIt has been known to finish first."},
	{"kind": "look", "id": "feet", "name": "Two hollows in the floor", "say": "Look at the floor", "sub": "They are not large", "p": Vector3(0.0, 0.2, 6.5), "reach": 1.8, "toward": Vector3(0, 0.0, 6.6), "plate": [-0.32, 0.004, 6.36, 0.32, 6.94],
		"title": "Two hollows", "text": "Where one stands to answer, two hollows, as deep as a finger is thick.\n\nNearer to the stone are two smaller ones. Those had to come closer, to see over the edge."},
	{"kind": "look", "id": "left", "name": "The floor beside the stone", "say": "Look at the floor", "sub": "On this side it has been used", "p": Vector3(1.75, 0.3, 8.2), "reach": 1.8, "toward": Vector3(1.75, 0.0, 8.5), "plate": [1.22, 0.004, 7.5, 2.2, 9.4],
		"title": "By the left", "text": "The flags on this side are worn into a trough. On the other one can still make out the mason's chalk.\n\nEverybody goes round by the left. The porter was once asked why, and wrote the question down."},
	{"kind": "look", "id": "stars", "name": "Nails in the vault", "say": "Look up", "sub": "They catch the lamp", "p": Vector3(0.0, 1.7, 5.2), "reach": 2.2, "toward": Vector3(0.3, 4.2, 5.4), "wide": 0.9, "view": 60.0,
		"title": "The sky at noon", "text": "Gilded nails, a hundred and forty-nine: the stars that stood over this place at noon, on the day of the first Dark after the house was begun.\n\nThere is a hundred and fiftieth. Its gilding has not had time to go dull. Somebody has done the sum backwards, and put it where it must have been."},
	{"kind": "look", "id": "bar", "name": "Brackets for a bar", "say": "Look at the brackets", "sub": "There is no bar in them", "p": Vector3(1.0, 1.35, 0.35), "reach": 1.9, "toward": Vector3(1.44, 1.42, 0.3),
		"title": "Brackets", "text": "Four iron hooks, for a bar as thick as a thigh. They are on the outside of the door."},
	{"kind": "look", "id": "bar2", "name": "A bar", "say": "Look at the beam", "sub": "Oak, and heavy", "p": Vector3(7.5, 1.6, 8.7), "reach": 2.0, "toward": Vector3(7.5, 1.62, 9.4),
		"title": "The bar", "text": "It goes across the great door, on the outside, and it is kept in here.\n\nIt has been oiled this year."},
	{"kind": "look", "id": "hats", "name": "Hats", "say": "Look at the hats", "sub": "Nine, and no two from one country", "p": Vector3(1.75, 1.5, 2.7), "reach": 2.2, "toward": Vector3(2.3, 1.85, 2.7),
		"title": "Nine hats", "text": "Nobody is asked to take off a hat. They do it themselves, in the hall, looking up, and go home without it.\n\nThe porter hangs them here for a year. Then the kitchen garden has them."},
	{"kind": "look", "id": "back", "name": "The other side", "say": "Look at the stone", "sub": "On this side it is gilded", "p": Vector3(0.6, 1.6, 9.3), "reach": 2.4, "toward": Vector3(0.6, 2.2, 8.6), "box": [-1.16, 0.05, 8.596, 1.16, 3.01, 8.612],
		"title": "Leaf", "text": "Black for whoever comes and gold for whoever goes. It is one stone.\n\nLow down, at the edge, the leaf has been rubbed off. That is where people hold on, the first time."},
	{"kind": "read", "id": "second", "name": "The second book", "say": "Read the second book", "sub": "It is much thinner", "p": Vector3(0.0, 1.2, 9.1), "reach": 1.7, "toward": Vector3(0.0, 1.18, 8.78), "like": "obook",
		"title": "What one takes away", "pages": [
			"Here they are asked what they are taking with them, and nobody is made to answer.\n\n*I have forgotten what I said.*\n*I have forgotten what I said.*\n*A stone. I will bring it back.*\n*The same as I came with. It is heavier.*\n*I have forgotten what I said.*",
			"*That somebody asked.*\n*The soup.*\n*It began with an R.*\n*I shut it. I am nearly sure.*\n*Nothing. (Said once.)*"]},
	{"kind": "look", "id": "desk", "name": "The porter's desk", "say": "Look at the desk", "sub": "There is a pen, and nothing to write on", "p": Vector3(4.4, 1.0, 5.5), "reach": 1.8, "toward": Vector3(4.3, 0.85, 4.95),
		"title": "The first pen", "text": "It writes on a slate, and the slate is wiped with a sleeve. The paper is elsewhere, and so, twice, is the pen."},
	{"kind": "look", "id": "chair", "name": "The porter's chair", "say": "Look at the chair", "sub": "It leans", "p": Vector3(5.0, 0.7, 5.2), "reach": 1.7, "toward": Vector3(4.86, 0.6, 4.72),
		"title": "The chair", "text": "Worn on one side only. They lean over, to hear.\n\nThere has always been one porter at a time, and all of them have leaned to the same side."},
	{"kind": "look", "id": "table", "name": "The white table", "say": "Look at the table", "sub": "The bridge is on it", "p": Vector3(6.6, 1.1, 6.9), "reach": 2.0, "toward": Vector3(7.5, 0.83, 6.0),
		"title": "The bridge", "text": "The bridge lies on it, a hand wide, with everybody who is on the bridge.\n\nThere are crosses on the white, in pencil. That is where people stop and look back. It is nearly always at the third pier. Most of them come on."},
	{"kind": "look", "id": "rings", "name": "Rings on the table", "say": "Look at the rings", "sub": "Six of them", "p": Vector3(8.3, 1.1, 5.1), "reach": 1.9, "toward": Vector3(7.95, 0.83, 5.55),
		"title": "Six bowls", "text": "Six people have their dinner here, and in fine weather there is an avenue under their soup.\n\nNobody puts a bowl down on the gate."},
	{"kind": "look", "id": "newest", "name": "The newest peg", "say": "Read the tag", "sub": "This morning's", "p": Vector3(-4.4, 1.5, 7.4), "reach": 1.9, "peg": 0,
		"title": "This morning", "text": "*A sabre. To be had back at any time, by whoever asks for it, without giving a reason.*\n\nThey all say that. About half have been asked for."},
	{"kind": "look", "id": "temper", "name": "An empty peg", "say": "Read the tag", "sub": "There is nothing on the peg", "p": Vector3(-6.2, 1.5, 9.0), "reach": 1.9, "peg": 8,
		"title": "One temper", "text": "*One temper*, in the porter's hand, and the day.\n\nIt has not been collected."},
	{"kind": "look", "id": "thing", "name": "Something of the Ancients", "say": "Read the tag", "sub": "It hangs a little away from the wall", "p": Vector3(-9.4, 1.5, 8.6), "reach": 1.9, "peg": 15,
		"title": "For opening things", "text": "The tag has a question mark, and under it: *for opening things*. It was not said what things.\n\nThe nail behind it has been replaced twice. It leans toward the hall."},
	{"kind": "look", "id": "child", "name": "A small sword", "say": "Read the tag", "sub": "Wood, with a cord for the wrist", "p": Vector3(-10.6, 1.4, 6.2), "reach": 1.9, "peg": 21,
		"title": "To be given back at supper", "text": "*To be given back at supper.*\n\nThat was sixty-one years ago."},
	{"kind": "look", "id": "stone0", "name": "The oldest peg", "say": "Look at the last one", "sub": "Or the first", "p": Vector3(-4.4, 1.5, 4.6), "reach": 1.9, "peg": 43,
		"title": "The first", "text": "A stone, of the size one throws.\n\nSomebody stood outside with it for some time, and then knocked."},
	{"kind": "look", "id": "spears", "name": "Thirty-four spears", "say": "Look at the spears", "sub": "They came together", "p": Vector3(-8.6, 1.6, 4.6), "reach": 3.0, "toward": Vector3(-9.7, 2.75, 3.6), "wide": 0.8, "view": 60.0,
		"title": "Thirty-four", "text": "They came in one body, two hundred and six years ago, to burn the house down, and at the door they were asked what everybody is asked.\n\nIt took until the evening. Nobody had ever asked them before."},
	{"kind": "look", "id": "opinions", "name": "A bowl of slips", "say": "Look into the bowl", "sub": "Folded, each in its own way", "p": Vector3(-7.0, 1.2, 6.6), "reach": 1.8, "toward": Vector3(-7.5, 1.0, 6.0),
		"title": "Opinions", "text": "One may leave one's opinion here, and have it back on the way out. Nobody is obliged to.\n\nThe bowl has been made larger once. It is emptied into the Archive, where they are kept under the names of the people they were about."},
	{"kind": "look", "id": "brooms", "name": "Forty brooms", "say": "Look at the brooms", "sub": "From the newest to the oldest", "p": Vector3(-5.2, 1.4, 11.5), "reach": 2.4, "toward": Vector3(-6.4, 1.3, 10.9), "wide": 0.8, "view": 60.0,
		"title": "Forty", "text": "Each is a little shorter than the one before. Whoever has worn one out brings it back here, and is told that they may stop now.\n\nIt has not been taken up yet."},
	{"kind": "look", "id": "new29", "name": "The twenty-ninth", "say": "Look at this one", "sub": "Its binding is still green", "p": Vector3(-11.0, 1.3, 11.4), "reach": 1.6, "broom": 28,
		"title": "The twenty-ninth", "text": "It is newer than the twenty-eighth, and a good deal newer than the thirtieth.\n\nThe one that stood here is thought to have been borrowed."},
	{"kind": "look", "id": "handle", "name": "The fortieth", "say": "Look at the last one", "sub": "A handle", "p": Vector3(-13.4, 1.3, 11.4), "reach": 1.6, "broom": 39,
		"title": "The fortieth", "text": "A handle, and it shines.\n\nThis is a broom of which all has been used."},
]

const HOLDS := [
	{"is": "coffer", "id": "ask.coffer", "p": Vector3(10.55, 0.0, 5.0), "yaw": 252.0, "w": 0.86, "d": 0.46, "h": 0.48, "name": "The porter's chest", "sub": "It is not locked. It sticks", "says": "What a porter wants in the course of a day, and four odd gloves, all left ones.",
		"in": [{"name": "On top", "sub": "Bread is at noon", "with": [["bun", 2], ["apricots", 1], ["butter", 1]]}, {"name": "Under that", "sub": "For the other pen", "with": [["ink", 1], ["slip", 3], ["pen", 1]]}]},
	{"is": "basket", "id": "ask.lost", "p": Vector3(-2.15, 0.46, 3.90), "yaw": 90.0, "w": 0.50, "d": 0.38, "h": 0.24, "name": "Left on the bench", "sub": "By people who were called in", "says": "A pass, some beads, half of something sweet. It is all kept till they come out.",
		"in": [{"name": "In the basket", "sub": "One is not looking for anything", "with": [["pass", 1], ["beads", 1], ["honey", 1]]}]},
]
const LIES := [
	["scarf", 2.16, 0.46, 3.91, 90.0, "For whoever has come without one", 3],
	["tea", 9.80, 0.78, 3.20, 20.0, "The porter's. It is offered", 1],
]
const LINES := {"arms": ["Upper", "Lower", "Pen"], "answer": ["Pen"]}
const HINTS := {
	"Answer": {"kind": "use", "id": "answer", "name": "The Register", "sub": "What have you come to remember?"},
	"Turn the glass": {"kind": "use", "id": "glass", "name": "Two handles on a tube", "sub": "The picture goes round with them"},
	"Leave an opinion": {"kind": "use", "id": "leave", "name": "A bowl of slips", "sub": "It can be had back"},
	"Ask for it back": {"kind": "use", "id": "back_", "name": "A bowl of slips", "sub": "Yours is on top"},
	"Take a broom": {"kind": "use", "id": "broom", "name": "The newest broom", "sub": "Nobody asks who takes one"},
	"Hang it back": {"kind": "use", "id": "hang", "name": "An empty place", "sub": "Between the door and the second"},
}


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


## the stone's own frame: on its face, at the floor, x to the right of whoever reads, z toward them
static func desk() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, ST0))


## the book's: in the middle of the slab, z down the page
static func book() -> Transform3D:
	var d := Vector3(0, -0.36, 0.80).normalized()
	return desk() * Transform3D(Basis(Vector3.RIGHT, d.cross(Vector3.RIGHT), d), Vector3(0, 1.168, 0.55))


## how high a page stands, u from its spine
static func page_h(u: float) -> float:
	return 0.016 + 0.058 * (1.0 - exp(-maxf(u, 0.0) / 0.045)) * (1.0 - 0.52 * pow(clampf(u / PAGE.x, 0.0, 1.0), 1.4))


## where a sign stands on the page that is being written: line, column, and how far over the paper
static func on_page(line: float, col: float, up := 0.0) -> Vector3:
	var u := EDGE.x + (col + 0.5) * HIGH * 1.07
	return book() * Vector3(0.012 + u, page_h(u) + up, -PAGE.y * 0.5 + EDGE.y + (line + 0.62) * PITCH)


static func pegs() -> Array:
	var out: Array = []
	for j in 44:
		out.append(102.0 + 336.0 * j / 43.0)
	return out


static func peg_at(j: int) -> Transform3D:
	return Transform3D(Basis.IDENTITY, Vector3(ARMS.x, 0, ARMS.y)) * Transform3D(Basis(Vector3.UP, -deg_to_rad(float(pegs()[j]))), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(0, 1.95, -RR + 0.09))


static func broom_x(j: int) -> float:
	return -3.68 - 0.2585 * j


## the notes that lie where something hangs
static func placed(row: Dictionary) -> Dictionary:
	if row.has("peg"):
		var f := peg_at(row["peg"])
		var c := f * Vector3(0, -0.35, 0)
		return {"p": f * Vector3(0, -0.45, 0.95), "toward": c, "box": [c.x - 0.26, 0.9, c.z - 0.26, c.x + 0.26, 2.02, c.z + 0.26]}
	if row.has("broom"):
		var x := broom_x(row["broom"])
		return {"p": Vector3(x, 1.40, 11.4), "toward": Vector3(x, 1.35, 10.87), "box": [x - 0.125, 0.0, 10.84, x + 0.125, 1.86, 11.0]}
	return {}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.fort", "ak.dark", {"tint": "8f857c", "gain": 0.78, "sat": 0.45, "rough_mul": 1.0, "rough_add": 0.16, "nscale": 0.55, "spec": 0.25})
	LsMats.variant(m, "m.lime", "ak.sky", {"tint": "2c2a2e", "gain": 0.42, "sat": 0.3, "calm": 0.4, "nscale": 0.5, "rough_add": 0.05})
	LsMats.variant(m, "m.bas", "ak.black", {"gain": 0.17, "sat": 0.15, "rough_mul": 0.20, "rough_add": 0.04, "nscale": 0.03, "macro_k": 0.1, "spec": 0.30})
	LsMats.variant(m, "m.grand", "ak.rib", {"tint": "a39a90", "gain": 0.62, "sat": 0.5})
	LsMats.variant(m, "m.lime", "ak.lime", {"nscale": 0.14, "calm": 0.5})
	LsMats.variant(m, "m.brick", "ak.brick", {"tint": "e2d6ca", "gain": 0.62, "sat": 0.55})
	LsMats.variant(m, "m.limes", "ak.por", {"tint": "c2ae94", "gain": 0.80, "macro_k": 0.8})
	LsMats.variant(m, "m.timb", "ak.old", {"tint": "a89c90", "gain": 0.42, "sat": 0.35, "nscale": 1.0})
	LsMats.variant(m, "m.iron", "ak.rust", {"tint": "8a6a54", "gain": 0.5, "metal": 0.15, "rough_add": 0.3})
	m.call("add", "ak.dust", {"lib": "leather.cuir_bouilli", "tile": 0.5, "tint": "9a9084", "gain": 0.55, "sat": 0.35, "macro_k": 0.5, "rough_add": 0.25, "nscale": 0.6})
	m.call("add", "ak.hide", {"lib": "leather.cuir_bouilli", "tile": 0.5, "tint": "7a4630", "gain": 0.7, "macro_k": 0.4, "nscale": 0.5})
	LsMats.variant(m, "m.reed", "ak.straw", {"tile": 5.0, "tint": "ecd59c", "sat": 0.9, "gain": 1.0, "nscale": 0.0, "macro_k": 0.7, "rough_add": 0.1, "both": true, "spec": 0.15})
	LsMats.variant(m, "m.reed", "ak.straw2", {"tile": 5.0, "tint": "b8935a", "sat": 0.9, "gain": 0.62, "nscale": 0.0, "macro_k": 0.7, "rough_add": 0.1, "both": true, "spec": 0.15})
	LsMats.variant(m, "m.gilt", "ak.leaf", {"rough_mul": 0.95, "rough_add": 0.20, "macro_k": 0.9, "tile": 0.62, "nscale": 0.6, "gain": 0.62, "tint": "ffd894", "sat": 1.0})
	# where they walk: in to the book, and round by the left. (the other way is hardly there)
	var w := PackedVector4Array()
	for line: Array in [
			[[0.0, -0.4, 0.95], [0.0, 3.0, 0.72], [0.0, 5.9, 0.60], [0.35, 6.7, 0.52], [1.28, 7.55, 0.46], [1.74, 8.35, 0.46], [1.62, 9.3, 0.55], [0.70, 11.0, 0.90], [0.3, 12.6, 1.1]],
			[[0.6, 6.0, 0.40], [2.0, 6.0, 0.40], [3.8, 6.0, 0.40]],
			[[-0.6, 6.0, 0.28], [-2.0, 6.0, 0.30], [-3.8, 6.0, 0.30]],
			[[0.115, 6.42, 0.085], [0.115, 6.60, 0.085]], [[-0.115, 6.42, 0.085], [-0.115, 6.60, 0.085]]]:
		for j in line.size():
			w.append(Vector4(line[j][0], float(line[j][1]) + 14.0, 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	w.resize(36)
	LsMats.variant(m, "f.flag", "f.ask", {"worn": w, "worn_n": 19, "worn_k": 0.9, "worn_to": Vector2(1.35, -0.42), "worn_rag": 0.45, "gain": 1.05, "tint": m.call("lin", "a89c8c"), "slab": Vector2(1.2, 0.8), "org": Vector2(0.0, 14.0)})
	for q: Array in [["ak.page", 3.0, 1.0], ["ak.page0", 8.0, 0.0]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_asking_page.gdshader")
		s.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
		s.set_shader_parameter("signs", m.call("signs"))
		s.set_shader_parameter("digits", m.call("digits"))
		s.set_shader_parameter("size", PAGE)
		s.set_shader_parameter("edge", EDGE)
		s.set_shader_parameter("pitch", PITCH)
		s.set_shader_parameter("high", HIGH)
		s.set_shader_parameter("seed", q[1])
		s.set_shader_parameter("tint", m.call("lin", "efe6d2"))
		s.set_shader_parameter("first", float(FIRST) if q[0] == "ak.page" else float(FIRST - 14))
		s.set_shader_parameter("upto", 10.0 if q[0] == "ak.page" else 14.0)
		s.set_shader_parameter("nums", 11.0 if q[0] == "ak.page" else 14.0)
		var ln := PackedInt32Array(SAID if q[0] == "ak.page" else [6, 11, 9, 7, 4, 10, 8, 8, 5, 11, 3, 9, 7, 6])
		ln.resize(14)
		s.set_shader_parameter("lens", ln)
		m.call("add", q[0], {"mat": s, "gi": Color(0.62, 0.56, 0.44), "cast": false})
	var b := ShaderMaterial.new()
	b.shader = load("res://longsong/shaders/ls_asking_brass.gdshader")
	b.set_shader_parameter("signs", m.call("signs"))
	b.set_shader_parameter("ids", PackedInt32Array([0, 4, -1, 14, 15, 63, -1, 6, 38, 0, 0, 0, 0, 0, 0, 0]))
	b.set_shader_parameter("many", 9.0)
	m.call("add", "ak.ask", {"mat": b, "gi": Color(0.3, 0.2, 0.08), "cast": false})
	var v := ShaderMaterial.new()
	v.shader = load("res://longsong/shaders/ls_obscura.gdshader")
	m.call("add", "ak.view", {"mat": v, "gi": Color(0.7, 0.68, 0.62), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0, 0.1, 1.5), 180.0])
	_gate(k, z)
	_way(k)
	_stars(k)
	_stone(k)
	_book(k, m, z)
	_benches(k)
	_porter(k, m, z)
	_arms(k, m, z)
	_brooms(k, m, z)
	_light(k, m, z)


# ------------------------------------------------------------------ the great door, and the chamber its leaves stand in
static func _gate(k: Kit, z: Variant) -> void:
	var run := M.Flat.new(Vector2(-BOX.x, -0.42), Vector2(BOX.x, -0.42), Vector2(0, 5))
	M.wall(k, "m.gran", run, 0.18, 0.0, BOX.y, [{"s": BOX.x, "w": 3.0, "h": 3.6, "rise": 2.1, "n": 22}], {"revkey": "m.gran", "sillkey": "m.hone"})
	# old boards on the three sides of it, and what holds them
	for e: float in [-1.0, 1.0]:
		for j in 5:
			var z0 := lerpf(-0.42, BOX.z, j / 5.0)
			var z1 := lerpf(-0.42, BOX.z, (j + 1) / 5.0)
			k.bx("m.beamd", minf(e * (BOX.x - 0.03), e * (BOX.x + 0.05)), 0.0, z0 + 0.004, maxf(e * (BOX.x - 0.03), e * (BOX.x + 0.05)), BOX.y, z1 - 0.004, 0.006, "b")
		k.quad("m.black", Vector3(e * (BOX.x + 0.02), 0, -0.42), Vector3(e * (BOX.x + 0.02), 0, BOX.z), Vector3(e * (BOX.x + 0.02), BOX.y, BOX.z), Vector3(e * (BOX.x + 0.02), BOX.y, -0.42), Vector3(-e, 0, 0))
		k.sol_box(minf(e * (BOX.x - 0.02), e * 3.0), 0.0, -0.6, maxf(e * (BOX.x - 0.02), e * 3.0), SP, BOX.z)
	k.quad("m.beamd", Vector3(-BOX.x - 0.02, BOX.y, -0.42), Vector3(BOX.x + 0.02, BOX.y, -0.42), Vector3(BOX.x + 0.02, BOX.y, BOX.z), Vector3(-BOX.x - 0.02, BOX.y, BOX.z), Vector3.DOWN)
	k.flat("f.ask", rect(-BOX.x, -0.42, BOX.x, BOX.z), 0.0)
	k.sol_floor(rect(-HW - 1.3, -0.62, HW + 1.3, IN), 0.0, 0.5)
	# the wall one comes through, from inside
	M.tympanum(k, "ak.dark", Vector2(0, BOX.z), Vector2(1, 0), Vector2(0, 6), HW * 2.0, SP, RISE, 0.0, [{"s": HW, "w": BOX.x * 2.0, "h": BOX.y, "head": "flat", "nosill": true}], {"t": 0.02, "solid": false, "revkey": "m.beamd"})
	for e: float in [-1.0, 1.0]:
		k.bx("m.beamd", minf(e * (BOX.x - 0.03), e * (BOX.x + 0.13)), 0.0, BOX.z - 0.02, maxf(e * (BOX.x - 0.03), e * (BOX.x + 0.13)), BOX.y + 0.02, BOX.z + 0.06, 0.010, "b")
	k.bx("m.beamd", -BOX.x - 0.13, BOX.y - 0.02, BOX.z - 0.02, BOX.x + 0.13, BOX.y + 0.12, BOX.z + 0.07, 0.010)
	# the leaves. The hooks for the bar are on the outer side: with the door open that is the side one walks past
	var n := [0]
	var draw := func(q: Kit, lw: float, h: float) -> void:
		var out := 1.0 if int(n[0]) == 0 else -1.0
		n[0] = int(n[0]) + 1
		P.leaf(q, lw, h, {"full": 3.0, "rise": 2.1, "t": 0.10, "key": "m.beamd", "strap": "m.iron", "rails": [0.20, 0.58, 0.93]})
		for x: float in [0.34, 1.18]:
			q.push(Transform3D(Basis(Vector3.UP, 0.0 if out > 0.0 else PI), Vector3(x, 1.42, out * 0.05)))
			q.bx("m.iron", -0.05, -0.17, 0.0, 0.05, 0.13, 0.018, 0.004)
			q.bx("m.iron", -0.035, -0.13, 0.0, 0.035, -0.085, 0.20, 0.006)
			q.bx("m.iron", -0.035, -0.13, 0.165, 0.035, 0.05, 0.20, 0.006)
			q.pop()
	var d: Dictionary = P.door(z, "Gate", k.at(Vector3(0, 0.012, -0.355), PI), 3.0, 3.588, {"rise": 2.1, "t": 0.10, "draw": draw, "way": 1.0, "open": 1.545, "speed": 0.55, "near": 2.6, "sound": 1.0, "name": "the great door"})
	var host: Node = z.host
	z.tick(func(_dt: float) -> void:      # (by day it stands open. After dark it is shut, and opens to anybody)
		if float(host.get("day_now")) > 0.2 or bool(host.call("in_the_dark")):
			d["force"] = true
		else:
			d.erase("force"))


# ------------------------------------------------------------------ the passage
static func _way(k: Kit) -> void:
	k.flat("f.ask", rect(-HW, BOX.z, HW, 8.35), 0.0)
	k.flat("f.shell", rect(-HW, 8.35, HW, IN + 0.02), 0.0)
	for e: float in [-1.0, 1.0]:
		var ops: Array = []
		if e > 0.0:
			ops = [{"s": 6.0 - BOX.z, "w": 1.2, "h": 2.76, "rise": 1.15, "n": 14}]
		else:
			ops = [{"s": 6.0 - BOX.z, "w": 1.4, "h": 2.80, "rise": 1.30, "n": 14}]
		var a := M.Flat.new(Vector2(e * HW, BOX.z), Vector2(e * HW, DARK), Vector2(0, 5))
		M.wall(k, "ak.dark", a, 1.2, 0.0, SP + 0.01, ops, {"revkey": "ak.dark", "sillkey": "m.hone"})
		M.band(k, "ak.rib", a, ops[0], 0.0, 0.16, -0.045, 0.0)
		var b := M.Flat.new(Vector2(e * HW, DARK), Vector2(e * HW, IN), Vector2(0, 5))
		var bo: Array = [] if e > 0.0 else [{"s": 11.4 - DARK, "w": 0.95, "h": 2.12, "head": "flat"}]
		M.wall(k, "m.lime", b, 0.8, 0.0, SP + 0.01, bo, {"revkey": "m.lime", "sillkey": "m.hone"})
		var ga: Array = [Vector2(float(ops[0]["s"]) - float(ops[0]["w"]) * 0.5 - 0.16, float(ops[0]["s"]) + float(ops[0]["w"]) * 0.5 + 0.16)]
		var gb: Array = [] if e > 0.0 else [Vector2(11.4 - DARK - 0.475 - 0.10, 11.4 - DARK + 0.475 + 0.10)]
		P.mould(k, "ak.rib", a, 0.0, P.skirting(0.34, 0.05), ga)
		P.mould(k, "m.hone", b, 0.0, P.skirting(0.26, 0.04), gb)
		P.mould(k, "ak.rib", a, SP - 0.10, P.rail(0.12, 0.05))
		if e < 0.0:      # (a plain frame: it is a cupboard)
			for s: float in [-1.0, 1.0]:
				k.bx("m.timb", -HW - 0.01, 0.0, 11.4 + s * 0.475 + minf(0.0, s * 0.10), -HW + 0.035, 2.12, 11.4 + s * 0.475 + maxf(0.0, s * 0.10), 0.006, "b")
			k.bx("m.timb", -HW - 0.01, 2.12, 11.4 - 0.60, -HW + 0.045, 2.24, 11.4 + 0.60, 0.006)
	M.vault(k, "ak.sky", Vector2(0, BOX.z), Vector2(0, DARK), HW * 2.0, SP, RISE, {"n": 30, "m": 4})
	M.vault(k, "m.lime", Vector2(0, DARK), Vector2(0, IN), HW * 2.0, SP, RISE, {"n": 30, "m": 3})
	for q: Array in [[4.4, 0.40], [DARK, 0.52]]:
		M.rib(k, "ak.rib", Vector3(0, SP - 0.06, q[0]), Vector3.RIGHT, 4.50, 1.12, q[1], 0.30, {"feet": SP - 0.06, "n": 24})
	# the end of it: the hall's arch, from behind
	M.tympanum(k, "m.lime", Vector2(0, IN), Vector2(1, 0), Vector2(0, 6), HW * 2.0, SP, RISE, 0.0, [{"s": HW, "w": 4.4, "h": 4.2, "rise": 2.5, "n": 24, "nosill": true}], {"t": 0.02, "solid": false})
	k.sol_box(-HW - 0.4, SP + 0.2, BOX.z, HW + 0.4, TOP, IN)


# ------------------------------------------------------------------ the sky at noon
static func _stars(k: Kit) -> void:
	for q: Array in [["nail", "m.gilt", 0.030], ["nail_s", "m.gilt", 0.019], ["nail_n", "m.brassl", 0.032]]:
		var p := k.part(q[0], 0.0)
		var r: float = q[2]
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(q[1], PackedVector2Array([Vector2(r, 0.0), Vector2(r * 0.92, r * 0.30), Vector2(r * 0.55, r * 0.62), Vector2(0.0, r * 0.75)]), 8)
		p.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1741
	var got: Array = []
	while got.size() < 149:
		var c := Vector2(rng.randf_range(-0.93, 0.93), rng.randf_range(1.35, 7.55))
		# (a river of them goes across, from the door's right to the stone's left)
		var off := absf(c.x - lerpf(0.75, -0.7, (c.y - 1.35) / 6.2) - 0.12 * sin(c.y * 2.1))
		if rng.randf() > 0.20 + 0.80 * exp(-off * off * 11.0) or absf(c.y - 4.4) < 0.24:
			continue
		var ok := true
		for g: Vector2 in got:
			ok = ok and Vector2((g.x - c.x) * HW, g.y - c.y).length() > 0.13
		if ok:
			got.append(c)
	got.append(Vector2(0.16, 5.42))
	for j in got.size():
		var c: Vector2 = got[j]
		var e := Vector3(2.0 * RISE * c.x / HW, 1.0, 0.0).normalized()
		var at := Vector3(c.x * HW, SP + RISE * (1.0 - c.x * c.x), c.y)
		k.put("nail_n" if j == 149 else ("nail" if rng.randf() < 0.45 else "nail_s"), Transform3D(Basis.looking_at(e, Vector3.BACK), at))


# ------------------------------------------------------------------ the stone
static func para(w: float, h: float, r: float, n := 26, foot := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(-w, foot)])
	for j in n + 1:
		var q := -1.0 + 2.0 * j / n
		out.append(Vector2(q * w, h - r * q * q))
	out.append(Vector2(w, foot))
	return out


static func _slab(k: Kit, key: String, w: float, h: float, r: float, z0: float, z1: float, front := "", back := "") -> void:
	var l := para(w, h, r)
	var acc := 0.0
	for j in l.size() - 1:
		var a := l[j]
		var b := l[j + 1]
		var na := _out(l, j)
		var nb := _out(l, j + 1)
		if j == 0 or j == l.size() - 2:
			na = Vector2(signf(a.x), 0)
			nb = na
		var d := a.distance_to(b)
		M.q4(k, key, [Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1)], [Vector3(na.x, na.y, 0), Vector3(nb.x, nb.y, 0), Vector3(nb.x, nb.y, 0), Vector3(na.x, na.y, 0)],
			[Vector2(acc, 0), Vector2(acc + d, 0), Vector2(acc + d, z1 - z0), Vector2(acc, z1 - z0)])
		acc += d
	for q: Array in [[front, z0, -1.0], [back, z1, 1.0]]:
		if str(q[0]) != "":
			var pts := PackedVector3Array()
			for v: Vector2 in l:
				pts.append(Vector3(v.x, v.y, q[1]))
			k.face(q[0], pts, Vector3(0, 0, q[2]))


static func _out(l: PackedVector2Array, j: int) -> Vector2:
	var a := l[clampi(j - 1, 1, l.size() - 2)]
	var b := l[clampi(j + 1, 1, l.size() - 2)]
	var t := (b - a).normalized()
	return Vector2(-t.y, t.x)


static func _stone(k: Kit) -> void:
	_slab(k, "ak.black", SW, SH, SR, ST0, ST0 + 0.10, "ak.black", "ak.black")
	_slab(k, "ak.leaf", SW - 0.022, SH - 0.022, SR - 0.01, ST0 + 0.10, ST1 - 0.07)
	_slab(k, "ak.black", SW, SH, SR, ST1 - 0.07, ST1, "ak.black", "ak.black")
	# its back: leaf, let in a finger's breadth from the edge
	var l := para(SW - 0.05, SH - 0.05, SR - 0.02)
	var pts := PackedVector3Array()
	for v: Vector2 in l:
		pts.append(Vector3(v.x, maxf(v.y, 0.10), ST1 + 0.003))
	k.face("ak.leaf", pts, Vector3.BACK)
	for y: Array in [[0.0, 1.0], [1.0, 1.9], [1.9, 2.5], [2.5, 2.99]]:      # (as it narrows, so does what one runs into)
		var hw := SW if float(y[0]) < 1.1 else SW * sqrt((SH - float(y[0])) / SR)
		k.sol_box(-hw, y[0], ST0, hw, y[1], ST1)
	k.panel("ak.ask", Vector3(0.585, 1.90, ST0 - 0.002), Vector3(-0.585, 1.90, ST0 - 0.002), Vector3(-0.585, 2.03, ST0 - 0.002), Vector3(0.585, 2.03, ST0 - 0.002), Vector3.FORWARD)
	# a shelf on the gold side, and the thin book
	k.sb("ak.black", -0.34, 1.00, ST1, 0.34, 1.05, ST1 + 0.36, 0.008, "n")
	for e: float in [-1.0, 1.0]:
		k.bx("ak.black", e * 0.24 - 0.03, 0.80, ST1, e * 0.24 + 0.03, 1.0, ST1 + 0.22, 0.008, "nt")
	k.put(P.open_book(k), k.at(Vector3(0, 1.05, ST1 + 0.185)))


# ------------------------------------------------------------------ the book, the lamp and the pen
static func _book(k: Kit, m: RefCounted, z: Variant) -> void:
	k.push(desk())
	# the desk grows out of the stone
	var rows: Array = []
	for i in 13:
		var t := i / 12.0
		var hw := lerpf(0.26, 0.61, pow(t, 0.75))
		var d := 0.02 + 0.84 * pow(t, 1.7)
		var y := lerpf(0.30, 0.90, t)
		var row := PackedVector3Array()
		for j in 25:
			var a := PI * j / 24.0
			var e := pow(pow(absf(cos(a)), 5.0) + pow(absf(sin(a)), 5.0), -0.2)
			var s := -cos(a) * e
			var q := sin(a) * e
			row.append(Vector3(s * hw, y + (1.0 - clampf(q * d / 0.86, 0.0, 1.0)) * 0.33 * t, q * d))
		rows.append(row)
	k.sheet("ak.black", rows, false, 1.0)
	k.pop()
	var b := book()
	k.push(b)
	k.bx("ak.black", -0.68, -0.075, -0.47, 0.68, 0.0, 0.455, 0.012)
	k.bx("m.brass", -0.66, 0.0, 0.425, 0.66, 0.035, 0.445, 0.004)      # (a ledge, or it would be in one's lap)
	for e: float in [-1.0, 1.0]:
		k.bx("m.maho", minf(e * 0.01, e * 0.605), 0.0, -PAGE.y * 0.5 - 0.022, maxf(e * 0.01, e * 0.605), 0.012, PAGE.y * 0.5 + 0.022, 0.004)
		for q: float in [-1.0, 1.0]:
			k.bx("m.brass", minf(e * 0.54, e * 0.612), -0.003 + 0.004, minf(q * 0.33, q * 0.398), maxf(e * 0.54, e * 0.612), 0.017, maxf(q * 0.33, q * 0.398), 0.003)
		var hd := PackedVector3Array()
		var ft := PackedVector3Array()
		var hd0 := PackedVector3Array()
		var ft0 := PackedVector3Array()
		var n := 18
		for j in n + 1:
			var u := PAGE.x * pow(float(j) / n, 1.6)
			var x := e * (0.012 + u)
			hd.append(Vector3(x, page_h(u), -PAGE.y * 0.5))
			ft.append(Vector3(x, page_h(u), PAGE.y * 0.5))
			hd0.append(Vector3(x, 0.012, -PAGE.y * 0.5))
			ft0.append(Vector3(x, 0.012, PAGE.y * 0.5))
		k.sheet("m.parch", [hd0, hd], false, e)
		k.sheet("m.parch", [ft, ft0], false, e)
		k.sheet("m.parch", [PackedVector3Array([hd[n], ft[n]]), PackedVector3Array([hd0[n], ft0[n]])], false, e)
		if e > 0.0:      # (along the lines v goes from nought to one: from the spine on this side, to it on the other)
			hd.reverse()
			ft.reverse()
		_leaf(k, "ak.page" if e > 0.0 else "ak.page0", hd, ft)
	k.sheet("m.red", [PackedVector3Array([Vector3(-0.004, 0.030, -0.36), Vector3(0.012, 0.030, -0.36)]), PackedVector3Array([Vector3(-0.004, 0.030, 0.36), Vector3(0.012, 0.030, 0.36)]),
		PackedVector3Array([Vector3(0.004, 0.036, 0.452), Vector3(0.020, 0.036, 0.452)]), PackedVector3Array([Vector3(0.010, -0.16, 0.468), Vector3(0.026, -0.16, 0.468)])], false, 1.0, true)
	k.pop()
	k.push(desk())
	k.sol_box(-0.66, 0.0, 0.0, 0.66, 1.05, 0.86)
	k.pop()
	# the lamp: a bronze shade on a chain, and what it lights is the page
	var at := Vector3(0, 2.36, 7.42)
	var sh := k.part("ak_shade", 0.0)
	sh.lathe("m.brzd", PackedVector2Array([Vector2(0.345, 0.0), Vector2(0.330, 0.045), Vector2(0.235, 0.135), Vector2(0.110, 0.205), Vector2(0.055, 0.225), Vector2(0.050, 0.27), Vector2(0.022, 0.285), Vector2(0.0, 0.29)]), 40)
	sh.lathe("m.gilt", PackedVector2Array([Vector2(0.338, 0.0), Vector2(0.322, 0.045), Vector2(0.228, 0.130), Vector2(0.105, 0.198), Vector2(0.0, 0.205)]), 40, 0.0, TAU, true)
	sh.lathe("m.brass", PackedVector2Array([Vector2(0.336, 0.004), Vector2(0.336, -0.012), Vector2(0.352, -0.012), Vector2(0.352, 0.010), Vector2(0.342, 0.012)]), 40)
	sh.lathe("m.brass2", PackedVector2Array([Vector2(0.0, 0.050), Vector2(0.046, 0.052), Vector2(0.056, 0.075), Vector2(0.040, 0.092), Vector2(0.0, 0.094)]), 18)
	for j in 3:
		var a := TAU * j / 3.0
		sh.tube("m.brass2", PackedVector3Array([Vector3(cos(a) * 0.05, 0.07, sin(a) * 0.05), Vector3(cos(a) * 0.20, 0.10, sin(a) * 0.20), Vector3(cos(a) * 0.29, 0.075, sin(a) * 0.29)]), 0.004, 5)
	k.put("ak_shade", k.at(at))
	k.put(P.flame(k, 0.022, 0.075), k.at(at + Vector3(0, 0.088, 0)))
	k.tube("m.brass2", PackedVector3Array([at + Vector3(0, 0.28, 0), Vector3(at.x, SP + RISE - 0.02, at.z)]), 0.006, 6)
	_pen(k, m, z)


## a page: strips across the lines, so that it can bend along them
static func _leaf(k: Kit, key: String, hd: PackedVector3Array, ft: PackedVector3Array) -> void:
	k.strip(key, hd, ft)


static func _pen(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	# the shoulder: a rosette, and a slot in the stone
	k.push(desk())
	k.lathe_z("m.brass", Vector3(SHOULDER.x, SHOULDER.y, 0.0), 0.075, 0.022, 28)
	k.lathe_z("m.brass2", Vector3(SHOULDER.x, SHOULDER.y, 0.0), 0.030, 0.062, 18)
	k.pop()
	var nodes: Array = []
	for nm: String in ["Upper", "Lower"]:
		var q := Kit.new()
		for e: float in [-1.0, 1.0]:
			q.tube("m.brassl", PackedVector3Array([Vector3(0, e * 0.013, 0), Vector3(0, e * 0.013, -ARM)]), 0.0042, 7)
		q.tube("m.brass2", PackedVector3Array([Vector3(0, 0.013, -0.10), Vector3(0, -0.013, -0.30), Vector3(0, 0.013, -0.50)]), 0.0018, 5)
		for y: float in [0.0, -ARM]:
			q.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0, y)))
			q.lathe("m.brass", PackedVector2Array([Vector2(0.0, -0.013), Vector2(0.021, -0.013), Vector2(0.023, -0.010), Vector2(0.023, 0.010), Vector2(0.021, 0.013), Vector2(0.0, 0.013)]), 16)
			q.pop()
		nodes.append(z.mover(nm, q, Transform3D.IDENTITY))
	var pn := Kit.new()
	pn.lathe("m.iron2", PackedVector2Array([Vector2(0.0002, 0.0), Vector2(0.0028, 0.018), Vector2(0.0042, 0.036)]), 8)
	pn.lathe("m.brass", PackedVector2Array([Vector2(0.0042, 0.034), Vector2(0.0075, 0.044), Vector2(0.0075, 0.075), Vector2(0.0058, 0.082)]), 10)
	pn.lathe("m.lack", PackedVector2Array([Vector2(0.0055, 0.080), Vector2(0.0068, 0.12), Vector2(0.0050, 0.215), Vector2(0.0, 0.222)]), 10)
	pn.lathe("m.brass2", PackedVector2Array([Vector2(0.0, 0.164), Vector2(0.015, 0.166), Vector2(0.015, 0.186), Vector2(0.0, 0.188)]), 12)
	nodes.append(z.mover("Pen", pn, Transform3D.IDENTITY))
	var page := m.call("mat", "ak.page") as ShaderMaterial
	var lens := PackedInt32Array(SAID)
	var full := SAID.size()
	for f: String in ["unsaid", "signed", "night_line"]:      # (what has been written down before stands there)
		if bool(host.call("has", f)):
			lens.append({"unsaid": 3, "signed": 7, "night_line": 6}[f])
			full += 1
	var st := {"t": -1.0, "line": full, "n": 0, "tip": on_page(full, 1.2, 0.03), "then": Callable(), "dry": 9.0, "nib": 0.0}
	var tell := func(upto: float, nums: float) -> void:
		var l := lens.duplicate()
		l.resize(14)
		page.set_shader_parameter("lens", l)
		page.set_shader_parameter("upto", upto)
		page.set_shader_parameter("nums", nums)
	tell.call(float(full), float(full) + 1.0)
	var lean := (desk().basis * Vector3(0.30, 0.90, 0.30)).normalized()
	var up := (book().basis * Vector3.UP).normalized()
	var set_ := func(tip: Vector3) -> void:
		var y := lean
		var x := y.cross(desk().basis.z).normalized()
		(nodes[2] as Node3D).transform = Transform3D(Basis(x, y, x.cross(y)), tip)
		var a := desk() * (SHOULDER + Vector3(0, 0, 0.055))
		var w := tip + lean * 0.176
		var ab := w - a
		var d := minf(ab.length(), ARM * 1.98)
		var h := sqrt(maxf(ARM * ARM - d * d * 0.25, 0.0))
		var dir := ab.normalized()
		var side := (Vector3.UP - dir * dir.y).normalized()
		var el := a + dir * d * 0.5 + side * h
		(nodes[0] as Node3D).transform = Transform3D(Basis.looking_at(el - a, dir.cross(side)), a)
		(nodes[1] as Node3D).transform = Transform3D(Basis.looking_at(w - el, dir.cross(side)), el)
	set_.call(st["tip"])
	# the first pen, on the porter's own desk
	var fp := Kit.new()
	fp.lathe("m.iron2", PackedVector2Array([Vector2(0.0002, 0.0), Vector2(0.0042, 0.036)]), 8)
	fp.lathe("m.lack", PackedVector2Array([Vector2(0.0055, 0.034), Vector2(0.0068, 0.10), Vector2(0.0048, 0.20), Vector2(0.0, 0.206)]), 10)
	var home := porter_desk() * Transform3D(Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.BACK, -0.30), Vector3(0.02, 0.800, 0.06))
	var first: Node3D = z.mover("First", fp, home)
	var rod := Kit.new()
	rod.tube("m.brassl", PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1.0)]), 0.0035, 6)
	var rn: Node3D = z.mover("Rod", rod, Transform3D.IDENTITY)
	var ros := porter_desk() * Vector3(-0.46, 1.32, -0.30)
	var rods := func(p: Vector3) -> void:
		var hd := p + home.basis.y.normalized() * 0.19
		rn.transform = Transform3D(Basis.looking_at(ros - hd, Vector3.UP).scaled_local(Vector3(1, 1, hd.distance_to(ros))), hd)
	rods.call(home.origin)
	k.push(Transform3D(Basis.looking_at(Vector3(PORTER.x - ros.x, 0, PORTER.y - ros.z).normalized(), Vector3.UP), ros))
	k.lathe_z("m.brass", Vector3(0, 0, -0.02), 0.055, 0.04, 20, true)
	k.pop()
	var write := func(n: int, then: Callable) -> bool:
		if float(st["t"]) >= 0.0 or int(st["line"]) > 12:
			return false
		st["t"] = 0.0
		st["n"] = n
		st["then"] = then
		lens.append(n)
		return true
	z.set_meta("write", write)
	z.tick(func(dt: float) -> void:
		var ln := float(st["line"])
		var tip: Vector3
		if float(st["t"]) < 0.0:
			if float(st["dry"]) < 9.0:
				st["dry"] = float(st["dry"]) + dt
				page.set_shader_parameter("wet", clampf(1.0 - float(st["dry"]) / 9.0, 0.0, 1.0))
			tip = on_page(ln, 1.2, 0.03)
			if (st["tip"] as Vector3).distance_to(tip) < 0.0004:
				return
		else:
			var t := float(st["t"]) + dt
			st["t"] = t
			var n := float(st["n"])
			var each := 0.48
			if t < 0.6:      # down, to where the line begins
				tip = on_page(ln, lerpf(1.2, 3.0, t / 0.6), 0.03 * (1.0 - smoothstep(0.35, 0.6, t)))
			elif t < 0.6 + n * each:
				var c := (t - 0.6) / each
				tip = on_page(ln + 0.10 * sin(c * TAU * 2.0), 3.0 + c + 0.16 * sin(c * TAU * 3.0), 0.004 * maxf(0.0, sin(c * TAU) - 0.6))
				tell.call(ln + c / n * 0.999, ln + 1.0)
				page.set_shader_parameter("wet", 1.0)
				st["nib"] = float(st["nib"]) - dt
				if float(st["nib"]) <= 0.0:
					st["nib"] = 0.62
					host.call("sound", "paper", (z as Node3D).transform * tip, 0.30)
			elif t < 1.9 + n * each:      # up again, and it waits a little
				var c := t - 0.6 - n * each
				tip = on_page(ln, 3.0 + n, 0.03 * smoothstep(0.0, 0.3, c))
				tell.call(ln + 1.0, ln + 1.0)
				if (st["then"] as Callable).is_valid() and c > 0.5:
					var th: Callable = st["then"]
					st["then"] = Callable()
					th.call()
			elif t < 3.2 + n * each:      # ... and puts the next number
				var c := t - 1.9 - n * each
				tip = on_page(ln + 1.0, lerpf(0.0, 1.6, smoothstep(0.45, 1.2, c)), 0.03 * (1.0 - smoothstep(0.2, 0.45, c)))
				if c > 0.75:
					tell.call(ln + 1.0, ln + 2.0)
			else:
				st["line"] = int(st["line"]) + 1
				st["t"] = -1.0
				st["dry"] = 0.0
				tip = on_page(ln + 1.0, 1.2, 0.03)
		st["tip"] = (st["tip"] as Vector3).lerp(tip, 1.0 - exp(-dt * 16.0))
		set_.call(st["tip"])
		var off: Vector3 = desk().basis.inverse() * ((st["tip"] as Vector3) - on_page(ln, 3.0, 0.0))
		var p := home.origin + home.basis.orthonormalized() * Vector3(clampf(off.x, -0.1, 0.4) * 0.28, clampf(up.dot(off) * 0.3, 0.0, 0.02), 0.0)
		first.position = p
		rods.call(p))
	# what one does here
	var late := func() -> bool: return float(host.get("day_now")) < 0.05 and not bool(host.call("in_the_dark"))
	z.use(Vector3(0, 1.12, 7.2), "Answer", func() -> void:
		if not bool(host.call("has", "signed")):
			write.call(7, func() -> void:
				host.call("set_flag", "signed")
				if late.call():
					host.call("deed", "answered", "It is written down", "There is nobody at the desk. The line is as straight as the ones before it.")
				else:
					host.call("deed", "answered", "It is written down", "The porter has not looked up. Half way to the hall one thinks of a better answer."))
		else:
			host.call("toast", "It has been answered", "There is no rule against answering twice. There is no room on the line, that is all.", 6.0)
		, {"sub": "What have you come to remember?", "reach": 1.75, "toward": Vector3(-0.27, 1.15, 7.52), "box": [-0.60, 0.98, 7.16, -0.02, 1.40, 7.98], "wide": 0.9, "id": "answer", "name": "The Register", "until": func() -> bool: return float(st["t"]) >= 0.0})
	# whoever goes by without a word: that is written down as well
	z.snare(Vector3(0, 0.5, 9.4), Vector3(HW, 1.5, 0.5), func() -> void:
		if bool(host.call("has", "signed")) or bool(host.call("has", "unsaid")) or not bool(z.get_meta("asked", false)):
			return
		write.call(3, func() -> void:
			host.call("set_flag", "unsaid")
			host.call("toast", "Nothing", "One has not said anything. Behind one a pen has written it down.", 6.0)), {"again": true})
	z.snare(Vector3(0, 0.5, 5.9), Vector3(HW, 1.5, 0.8), func() -> void: z.set_meta("asked", true), {"again": true})
	# ... and at night it writes without being told anything
	var wait := [0.0]
	z.tick(func(dt: float) -> void:
		if bool(host.call("has", "night_line")) or not bool(host.get("walk_mode")) or not late.call():
			return
		var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		wait[0] = float(wait[0]) + dt if absf(p.x) < 2.2 and p.z > 4.6 and p.z < 8.0 and float(st["t"]) < 0.0 else 0.0
		if float(wait[0]) > 6.0:
			write.call(6, func() -> void: host.call("set_flag", "night_line")))
	z.lean(Vector3(-0.45, 1.1, 7.1), Vector3(-0.30, 1.62, 6.98), Vector3(-0.30, 1.08, 7.42), "Look at the last line", "The ink is wet", "The last line",
		"It is in the porter's hand. The porter has been asleep since nine.", {"reach": 1.7, "toward": Vector3(-0.30, 1.1, 7.45), "id": "night", "name": "The last line", "when": func() -> bool: return bool(host.call("has", "night_line"))})


# ------------------------------------------------------------------ benches, and hats
static func _benches(k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		var x0 := e * HW
		var x1 := e * (HW - 0.46)
		k.sb("m.hone", minf(x0, x1), 0.38, 1.55, maxf(x0, x1), 0.46, 4.16, 0.018)
		for q: float in [1.75, 2.86, 3.80]:
			k.sb("ak.dark", minf(x0, e * (HW - 0.38)), 0.0, q, maxf(x0, e * (HW - 0.38)), 0.39, q + 0.22, 0.012, "tb")
		k.bx("c.dark", minf(e * (HW - 0.05), e * (HW - 0.43)), 0.46, 1.70, maxf(e * (HW - 0.05), e * (HW - 0.43)), 0.474, 3.66, 0.005, "b")
		k.bx("m.timb", minf(x0, e * (HW - 0.03)), 1.86, 1.50, maxf(x0, e * (HW - 0.03)), 1.98, 4.15, 0.008)
		for j in 10:
			var z := 1.66 + 0.262 * j
			k.tube("m.timb", PackedVector3Array([Vector3(e * (HW - 0.02), 1.92, z), Vector3(e * (HW - 0.135), 1.955, z)]), PackedFloat32Array([0.013, 0.010]), 7, true)
	# nine hats, on the left
	var on := [0, 1, 2, 4, 5, 6, 7, 8, 9]
	for j in 9:
		var z := 1.66 + 0.262 * int(on[j])
		k.put(_hat(k, j), Transform3D(Basis(Vector3.BACK, 1.16) * Basis(Vector3.UP, 0.7 * j), Vector3(HW - 0.105, 1.94, z)))


## a hat (part): its crown up, hung by its inside: the origin is under the crown
static func _hat(k: Kit, j: int) -> String:
	var nm := "ak_hat%d" % j
	var p := k.part(nm, 0.0)
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	match j:
		0: p.sheet("m.reed", _turned([[0.24, -0.095], [0.16, -0.045], [0.08, 0.010], [0.012, 0.055]]), true, 1.0, true)      # a cone of reed
		1:
			p.sheet("c.dark", _turned([[0.20, -0.055], [0.17, -0.062], [0.095, -0.058], [0.088, 0.02], [0.070, 0.055], [0.012, 0.062]]), true, 1.0, true)
		2: p.sheet("c.maro", _turned([[0.105, -0.075], [0.112, -0.03], [0.098, 0.02], [0.060, 0.052], [0.010, 0.060]]), true, 1.0, true)
		3:      # one with ears
			p.sheet("c.grey", _turned([[0.100, -0.06], [0.108, -0.01], [0.085, 0.045], [0.010, 0.068]]), true, 1.0, true)
			for e: float in [-1.0, 1.0]:
				p.sheet("c.grey", [PackedVector3Array([Vector3(e * 0.10, -0.05, -0.06), Vector3(e * 0.10, -0.05, 0.06)]), PackedVector3Array([Vector3(e * 0.112, -0.15, -0.045), Vector3(e * 0.112, -0.15, 0.045)]), PackedVector3Array([Vector3(e * 0.105, -0.20, -0.012), Vector3(e * 0.105, -0.20, 0.012)])], false, 1.0, true)
		4: p.sheet("ak.hide", _turned([[0.185, -0.030], [0.150, -0.062], [0.092, -0.060], [0.090, 0.03], [0.068, 0.050], [0.010, 0.046]]), true, 1.0, true)
		5:      # a cloth, wound
			for i in 5:
				p.tube("c.saff", PackedVector3Array(_turned([[0.085 + 0.012 * sin(i * 2.1), -0.05 + 0.026 * i]])[0]), 0.026 - 0.002 * i, 8)
			p.sheet("c.saff", _turned([[0.085, 0.03], [0.05, 0.075], [0.008, 0.085]]), true, 1.0, true)
		6: p.sheet("c.white", _turned([[0.098, -0.060], [0.102, 0.0], [0.088, 0.035], [0.010, 0.040]]), true, 1.0, true)
		7:
			p.sheet("c.wool", _turned([[0.104, -0.080], [0.112, -0.05], [0.104, -0.02], [0.092, 0.03], [0.050, 0.075], [0.008, 0.090]]), true, 1.0, true)
			p.ball("c.maro", Vector3(0, 0.105, 0), 0.026, 10)
		_: p.sheet("m.reed", _turned([[0.27, -0.030], [0.20, -0.052], [0.105, -0.050], [0.095, 0.035], [0.010, 0.050]]), true, 1.0, true)
	return nm


static func _turned(prof: Array, n := 22) -> Array:
	var out: Array = []
	for q: Array in prof:
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * i / n
			row.append(Vector3(cos(a) * float(q[0]), float(q[1]) + 0.004 * sin(a * 3.0 + float(q[0]) * 40.0), sin(a) * float(q[0])))
		out.append(row)
	return out


# ------------------------------------------------------------------ a round room: its wall, its floor, and courses that close over it
static func _drum(k: Kit, c: Vector2, from: float, ops: Array, o: Dictionary) -> M.Bow:
	k.push(k.at(Vector3(c.x, 0, c.y)))
	var run := M.Bow.new(Vector2.ZERO, RR, from, from + 360.0, true, 7.5)
	M.wall(k, o["key"], run, 0.12, 0.0, WALL, ops, {"revkey": o["key"], "sillkey": "m.hone"})
	k.flat(o["floor"], P._disc(RR + 0.06, 48), 0.0)
	k.sol_floor(P._disc(RR + 0.1, 24), 0.0, 0.5)
	# courses laid out over one another: sixteen rings, each a hand further in
	var prof := PackedVector2Array([Vector2(RR + 0.02, WALL)])
	var eye: float = o.get("eye", 0.0)
	var n := 13
	for j in n:
		var r0 := lerpf(RR - 0.05, eye, pow(float(j) / n, 0.92))
		var r1 := lerpf(RR - 0.05, eye, pow(float(j + 1) / n, 0.92))
		var y0 := lerpf(WALL, TOP, pow(float(j) / n, 0.86))
		var y1 := lerpf(WALL, TOP, pow(float(j + 1) / n, 0.86))
		prof.append(Vector2(r0, y0))
		prof.append(Vector2(r0, y0))
		prof.append(Vector2(r0, y1))
		prof.append(Vector2(r0, y1))
		if j == n - 1 and eye > 0.0:
			prof.append(Vector2(r1, y1))
	if eye <= 0.0:
		prof.append(Vector2(0.0, TOP))
	k.lathe(o["roof"], prof, 48, 0.0, TAU, true)
	k.pop()
	return run


## the arch from the passage, where it comes out in a round wall
static func _mouth(k: Kit, c: Vector2, run: M.Run, op: Dictionary, key: String) -> void:
	k.push(k.at(Vector3(c.x, 0, c.y)))
	M.band(k, key, run, op, -0.006, 0.14, -0.05, 0.06)
	k.pop()


# ------------------------------------------------------------------ the porter
static func porter_desk() -> Transform3D:      # (its front, +z, looks out through the half door at whoever stands before the book)
	return Transform3D(Basis(Vector3.UP, deg_to_rad(-60.0)), Vector3(4.46, 0, 4.98))


static func _porter(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var op := {"az": 270.0, "w": 1.2, "h": 2.76, "rise": 1.15, "n": 14, "nosill": true}
	var run := _drum(k, PORTER, 90.0, [op], {"key": "ak.por", "roof": "ak.brick", "floor": "f.wood", "eye": 0.24})
	_mouth(k, PORTER, run, op, "m.beamd")
	k.push(k.at(Vector3(PORTER.x, 0, PORTER.y)))
	P.mould(k, "m.beamd", run, 0.0, P.skirting(0.24, 0.035), [Vector2(run.at(270.0) - 0.76, run.at(270.0) + 0.76)])
	k.pop()
	# the half door
	P.door(z, "Half", k.at(Vector3(3.02, 0.012, PORTER.y), -PI * 0.5), 1.2, 1.06, {"one": true, "ring": 2, "key": "m.timb", "strap": "m.iron2", "t": 0.05, "near": 1.4, "sound": 0.4, "name": "the porter's half door",
		"no": ["The porter's door", "It is half a door. One is looked at over the top of it, and asked, kindly, whether one has answered yet."]})
	# desk, slate, lamp, chair
	var f := porter_desk()
	k.push(f)
	var tb := P.table(k, 0.92, 0.52, {"key": "m.beam"})
	k.put(tb, Transform3D.IDENTITY)
	k.bx("m.timb", -0.20, 0.762, -0.13, 0.24, 0.772, 0.17, 0.003)
	k.bx("m.bas", -0.175, 0.768, -0.105, 0.215, 0.777, 0.145, 0.002)
	k.put(P.desk_lamp(k), k.at(Vector3(-0.33, 0.762, -0.04)))
	k.put(P.jar(k, 0.028, 0.055, "m.brass", false), k.at(Vector3(0.33, 0.762, 0.02)))
	k.sol_box(-0.46, 0.0, -0.26, 0.46, 0.78, 0.26)
	k.put(P.chair(k, "m.beam", "c.dark"), k.at(Vector3(0.05, 0.0, -0.52)))
	k.sol_box(-0.18, 0.0, -0.74, 0.28, 0.9, -0.36)
	k.pop()
	# the table, white, and the glass over it
	var c := Vector3(PORTER.x, 0, PORTER.y)
	k.push(k.at(c))
	k.lathe("m.chisd", PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.52, 0.05), Vector2(0.52, 0.05), Vector2(0.30, 0.12), Vector2(0.24, 0.40), Vector2(0.34, 0.66), Vector2(0.62, 0.745), Vector2(1.04, 0.765)]), 40)
	k.lathe("m.brass", PackedVector2Array([Vector2(1.04, 0.762), Vector2(1.13, 0.762), Vector2(1.14, 0.775), Vector2(1.14, 0.815), Vector2(1.13, 0.828), Vector2(1.08, 0.828), Vector2(1.075, 0.818)]), 56)
	k.sol_cyl(Vector3.ZERO, 0.56, 0.6)
	k.sol_cyl(Vector3(0, 0.6, 0), 1.13, 0.22)
	for j in 6:
		k.put(P.stool(k), k.at(S(j)))
		k.sol_cyl(S(j), 0.17, 0.45)
	var tube := PackedVector2Array([Vector2(0.185, 4.42), Vector2(0.185, 3.42), Vector2(0.20, 3.41), Vector2(0.20, 3.34), Vector2(0.160, 3.33), Vector2(0.160, 2.62), Vector2(0.175, 2.61), Vector2(0.175, 2.54), Vector2(0.150, 2.52), Vector2(0.150, 2.44), Vector2(0.12, 2.43)])
	tube.reverse()
	k.lathe("m.brass", tube, 28)
	k.lathe("m.brzd", PackedVector2Array([Vector2(0.185, 4.30), Vector2(0.30, 4.36), Vector2(0.31, 4.50), Vector2(0.23, 4.60)]), 28)
	k.lathe("m.bulb", PackedVector2Array([Vector2(0.0, 2.405), Vector2(0.07, 2.415), Vector2(0.122, 2.44)]), 24)
	k.pop()
	var hd := Kit.new()
	for e: float in [-1.0, 1.0]:
		hd.tube("m.brass2", Kit.bend(PackedVector3Array([Vector3(e * 0.155, 0.0, 0), Vector3(e * 0.36, 0.0, 0), Vector3(e * 0.36, -0.52, 0)]), 0.08, 6), 0.011, 8, true)
		hd.lathe_at("m.lack", Vector2(e * 0.36, 0.0), PackedVector2Array([Vector2(0.0, -0.66), Vector2(0.018, -0.65), Vector2(0.022, -0.58), Vector2(0.017, -0.51), Vector2(0.0, -0.50)]), 12)
	hd.lathe("m.brass2", PackedVector2Array([Vector2(0.162, -0.04), Vector2(0.178, -0.035), Vector2(0.178, 0.035), Vector2(0.162, 0.04)]), 28)
	var handles: Node3D = z.mover("Handles", hd, k.at(c + Vector3(0, 2.90, 0)))
	_picture(k, m, z, c, handles)
	# pencil on the white: crosses where people stop, and the rings of six bowls
	for j in 6:
		var p := S(j) * 0.52
		k.push(k.at(c + Vector3(p.x, 0.8215, p.z)))
		k.band("m.limeg", P._disc(0.062, 24), P._disc(0.056, 24), 0.0)
		k.pop()
	for q: Array in [[0.02, 0.11], [0.05, 0.14], [-0.01, 0.16], [0.03, 0.09], [0.07, 0.12], [-0.30, -0.42], [0.46, 0.02]]:
		k.push(k.at(c + Vector3(q[0], 0.8212, q[1]), float(q[0]) * 9.0))
		for a: float in [-0.7, 0.8]:
			k.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
			k.flat("m.lead", rect(-0.011, -0.0008, 0.011, 0.0008), 0.0)
			k.pop()
		k.pop()
	# round the wall: the bar on its two hooks, a stove, a shelf of bowls, umbrellas
	k.bx("m.beam", 5.92, 1.54, 9.20, 9.08, 1.74, 9.40, 0.018)
	for x: float in [6.35, 8.65]:
		k.bx("m.iron", x - 0.04, 1.40, 9.16, x + 0.04, 1.54, 9.72, 0.006)
		k.bx("m.iron", x - 0.04, 1.40, 9.13, x + 0.04, 1.62, 9.18, 0.006)
	k.sol_box(5.9, 1.38, 9.12, 9.1, 1.76, 9.6)
	P.brazier(k, Vector3(10.25, 0, 7.55), 0.27, 0.52)
	k.push(k.at(Vector3(10.25, 0.56, 7.55)))
	k.lathe("m.brz", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.10, 0.004), Vector2(0.135, 0.06), Vector2(0.125, 0.13), Vector2(0.060, 0.17), Vector2(0.058, 0.18), Vector2(0.0, 0.20)]), 24)
	k.tube("m.brz", PackedVector3Array([Vector3(0.12, 0.07, 0), Vector3(0.19, 0.11, 0), Vector3(0.215, 0.165, 0)]), PackedFloat32Array([0.022, 0.015, 0.011]), 8, true)
	k.tube("m.iron", PackedVector3Array([Vector3(-0.09, 0.15, 0), Vector3(-0.07, 0.27, 0), Vector3(0.07, 0.27, 0), Vector3(0.09, 0.15, 0)]), 0.006, 6)
	k.pop()
	var sf := Transform3D(Basis(Vector3.UP, -deg_to_rad(38.0)), c) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -3.62))
	k.push(sf)
	k.put(P.table(k, 1.3, 0.42, {"key": "m.timb", "h": 0.78}), Transform3D.IDENTITY)
	k.sol_box(-0.65, 0.0, -0.21, 0.65, 0.8, 0.21)
	k.bx("m.timb", -0.72, 1.30, -0.16, 0.72, 1.334, 0.10, 0.006)
	for e: float in [-0.6, 0.6]:
		k.bx("m.timb", e - 0.02, 1.12, -0.16, e + 0.02, 1.30, 0.06, 0.004)
	for j in 6:
		k.lathe_at("m.maho", Vector2(-0.56 + 0.225 * j, -0.02), PackedVector2Array([Vector2(0.030, 1.334), Vector2(0.034, 1.345), Vector2(0.066, 1.385), Vector2(0.072, 1.40), Vector2(0.072, 1.40), Vector2(0.064, 1.395), Vector2(0.030, 1.352), Vector2(0.0, 1.35)]), 18)
	k.put(P.jar(k, 0.11, 0.24, "m.pot"), k.at(Vector3(-0.45, 0.78, 0)))
	k.put(P.jar(k, 0.085, 0.19, "m.tile"), k.at(Vector3(-0.20, 0.78, -0.04)))
	k.pop()
	k.put(P.jar(k, 0.17, 0.52, "m.pot", false), k.at(Vector3(4.92, 0, 8.55)))
	for j in 5:
		var a := 1.3 * j
		k.put(_weapon(k, "umbrella", 1), Transform3D(Basis(Vector3(sin(a), 0, cos(a)).normalized(), 0.13) * Basis(Vector3.UP, a), Vector3(4.92 + cos(a) * 0.05, 1.04 + 0.02 * (j % 2), 8.55 + sin(a) * 0.05)))
	k.sol_cyl(Vector3(4.92, 0, 8.55), 0.2, 0.9)


## where the six sit (from the table's middle)
static func S(j: int) -> Vector3:
	var a := deg_to_rad(30.0 + 60.0 * j)
	return Vector3(sin(a) * 1.58, 0, -cos(a) * 1.58)


## what the lens in the roof sees, on the table: another pair of eyes, that is open only while somebody is in the room
const VIEWS := [
	["The bridge", "Everybody who will be here in a quarter of an hour.", Vector3(0, -7.0, -226.0), 13.0],
	["The ward", "The market, and round it people who are not buying anything.", Vector3(-20.0, -7.5, -150.0), 24.0],
	["The drill ground", "From above one sees what the masters of arms see: feet.", Vector3(-68.0, 0.0, -46.0), 26.0],
	["The Great Stair", "Nobody stops where the seats are. They stop one flight before.", Vector3(0, 12.0, -6.0), 42.0],
	["The sky", "It is brought in here on most days, to see whether it has changed.", Vector3(0, 400.0, -900.0), 40.0],
]

static func _picture(k: Kit, m: RefCounted, z: Variant, c: Vector3, handles: Node3D) -> void:
	var host: Node = z.host
	var q := Kit.new()
	q.flat("ak.view", P._disc(1.078, 64), 0.0)
	z.mover("Picture", q, k.at(c + Vector3(0, 0.820, 0)))
	var mat := m.call("mat", "ak.view") as ShaderMaterial
	var vp := SubViewport.new()
	vp.name = "Glass"
	vp.size = Vector2i(576, 576)
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.positional_shadow_atlas_size = 0
	var cam := Camera3D.new()
	cam.cull_mask = 0xFFFFF
	cam.near = 0.5
	cam.far = 6000.0
	vp.add_child(cam)
	(z as Node).add_child(vp)
	mat.set_shader_parameter("view", vp.get_texture())
	var eye := Vector3(0.0, 58.0, 24.0) - (z as Node3D).position      # (under a little roof of its own, over the hall)
	var now := {"i": 0, "turn": 0.0, "at": 0.0, "wait": 0.0}
	var look := func(i: int) -> void:
		var v: Array = VIEWS[i]
		var to := (v[2] as Vector3) - (z as Node3D).position
		cam.transform = Transform3D(Basis.looking_at(to - eye, Vector3.UP), eye)
		cam.fov = v[3]
	look.call(0)
	z.set_meta("glass", {"cam": cam, "vp": vp, "look": look})
	z.tick(func(dt: float) -> void:
		var p: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var here := Vector2(p.x - PORTER.x, p.z - PORTER.y).length() < RR + 0.8 and absf(p.y) < 2.0
		now["wait"] = float(now["wait"]) - dt
		if here and float(now["wait"]) <= 0.0:      # (a dozen times a second: it is a picture of people walking)
			now["wait"] = 0.08
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var t := float(now["turn"])
		now["at"] = move_toward(float(now["at"]), t, dt * 1.1)
		handles.rotation.y = float(now["at"])
		mat.set_shader_parameter("energy", 1.15))
	z.use(c + Vector3(0, 1.6, 0), "Turn the glass", func() -> void:
		now["i"] = (int(now["i"]) + 1) % VIEWS.size()
		now["turn"] = float(now["turn"]) + TAU / 5.0
		host.call("sound", "wheel", (z as Node3D).transform * (c + Vector3(0, 2.6, 0)), 0.4)
		look.call(now["i"])
		host.call("toast", VIEWS[now["i"]][0], VIEWS[now["i"]][1], 5.0), {"sub": "Two handles, worn bright", "reach": 2.3, "toward": c + Vector3(0, 2.3, 0), "wide": 0.8, "id": "glass", "name": "Two handles on a tube"})


# ------------------------------------------------------------------ what is left at the door
static func _arms(k: Kit, m: RefCounted, z: Variant) -> void:
	var op := {"az": 90.0, "w": 1.4, "h": 2.80, "rise": 1.30, "n": 14, "nosill": true}
	var win := {"az": 0.0, "w": 0.42, "h": 1.02, "y": 2.06, "rise": 0.40, "n": 8, "shut": true, "deep": 0.12}
	var run := _drum(k, ARMS, -90.0, [op, win], {"key": "ak.brick", "roof": "ak.brick", "floor": "f.flag"})
	_mouth(k, ARMS, run, op, "m.gran")
	var c := Vector3(ARMS.x, 0, ARMS.y)
	k.push(k.at(c))
	P.mould(k, "m.gran", run, 0.0, P.skirting(0.24, 0.035), [Vector2(run.at(90.0) - 0.86, run.at(90.0) + 0.86)])
	# the slot goes through the whole front of the house: it is a long way to the day
	var w := 0.21
	for e: float in [-1.0, 1.0]:
		k.quad("m.lime", Vector3(e * w, 2.06, -RR + 0.0), Vector3(e * (w + 0.10), 2.90, -8.0), Vector3(e * (w + 0.10), 4.4, -8.0), Vector3(e * w, 3.08, -RR + 0.0), Vector3(-e, 0, 0.0))
	k.quad("m.lime", Vector3(-w, 2.06, -RR), Vector3(w, 2.06, -RR), Vector3(w + 0.10, 2.90, -8.0), Vector3(-w - 0.10, 2.90, -8.0), Vector3(0, 1, 0.2))
	k.quad("m.lime", Vector3(-w, 3.08, -RR), Vector3(w, 3.08, -RR), Vector3(w + 0.10, 4.4, -8.0), Vector3(-w - 0.10, 4.4, -8.0), Vector3(0, -1, 0.2))
	k.quad("p.sky", Vector3(-w - 0.10, 2.90, -7.99), Vector3(w + 0.10, 2.90, -7.99), Vector3(w + 0.10, 4.4, -7.99), Vector3(-w - 0.10, 4.4, -7.99), Vector3.BACK)
	# the rail
	var ga := 90.0
	P.mould(k, "m.timb", run, 1.88, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.034, 0.008), Vector2(0.034, 0.132), Vector2(0.0, 0.14)]), [Vector2(run.at(ga) - 0.84, run.at(ga) + 0.84)])
	k.pop()
	var pg := k.part("ak_peg", 0.0)
	pg.tube("m.timb", PackedVector3Array([Vector3(0, 0, -0.07), Vector3(0, 0.012, 0.028)]), PackedFloat32Array([0.013, 0.011]), 8, true)
	pg.ball("m.timb", Vector3(0, 0.012, 0.030), 0.016, 8)
	var tg := k.part("ak_tag", 0.0)
	tg.tube("m.rope", PackedVector3Array([Vector3(0, 0.01, 0.016), Vector3(0.012, -0.07, 0.030), Vector3(0.012, -0.13, 0.034)]), 0.0016, 4)
	tg.bx("m.parch", -0.014, -0.235, 0.030, 0.040, -0.125, 0.0325, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	var kinds := ["sabre", "dagger", "sword", "umbrella", "bow", "stick", "axe", "sword", "", "staff", "sabre", "quiver", "club", "crossbow", "sword", "thing", "sabre", "bow", "dagger", "axe", "sword", "child",
		"staff", "sabre", "stick", "club", "sword", "bow", "sabre", "axe", "dagger", "sword", "quiver", "sabre", "staff", "club", "sword", "bow", "axe", "sabre", "dagger", "sword", "club", "stone"]
	for j in 44:
		var f := peg_at(j)
		k.put("ak_peg", f)
		var look := 0 if j < 14 else (1 if j < 28 else 2)
		if str(kinds[j]) != "":
			var tilt := rng.randf_range(-0.05, 0.05)
			k.put(_weapon(k, kinds[j], 0 if str(kinds[j]) in ["thing", "child", "stone"] else look), f * Transform3D(Basis(Vector3.BACK, tilt) * Basis(Vector3.UP, rng.randf_range(-0.25, 0.25)), Vector3(0, 0.0, 0.022 if str(kinds[j]) != "thing" else 0.03)))
		if j < 18 or str(kinds[j]) in ["child", "stone"] or rng.randf() < 0.35:
			k.put("ak_tag", f * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.12, 0.12)), Vector3(0, 0, 0.02)))
	# thirty-four spears: a wreath of four rows on forked irons
	var fk := k.part("ak_fork", 0.0)
	fk.tube("m.iron", PackedVector3Array([Vector3(0, 0, -0.03), Vector3(0, -0.01, 0.16)]), 0.007, 6)
	fk.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, 0.055, 0.13), Vector3(0, -0.012, 0.145), Vector3(0, -0.012, 0.185), Vector3(0, 0.055, 0.20)]), 0.02, 4), 0.006, 6, true)
	var count := 0
	for r in 4:
		var y := 2.44 + 0.185 * r
		for i in 9:
			var az := 20.0 + 40.0 * i
			if r < 2 and i == 2:      # (over the way in there are only the two upper rows)
				continue
			var a := Transform3D(Basis(Vector3.UP, -deg_to_rad(az)), c)
			var s := 1.0 if r % 2 == 0 else -1.0
			k.put(_spear(k, r % 2), a * Transform3D(Basis(Vector3.BACK, 0.055 * s) * Basis(Vector3.UP, 0.02 * s), Vector3(0, y, -RR + 0.33 + 0.02 * (r % 2))) * Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
			count += 1
			for e: float in [-0.62, 0.62]:
				var da := rad_to_deg(asin(e / (RR - 0.33)))
				k.put("ak_fork", Transform3D(Basis(Vector3.UP, -deg_to_rad(az + da)), c) * Transform3D(Basis.IDENTITY, Vector3(0, y - 0.004 + 0.055 * s * e, -RR)))
	assert(count == 34)
	_opinions(k, z, c)


static func _spear(k: Kit, j: int) -> String:
	var nm := "ak_spear%d" % j
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.tube("ak.old", PackedVector3Array([Vector3(-1.06, 0, 0), Vector3(0, 0.004, 0), Vector3(0.90, 0, 0)]), 0.0125, 8, true)
		p.tube("ak.rust", PackedVector3Array([Vector3(0.80, 0, 0), Vector3(0.93, 0, 0)]), PackedFloat32Array([0.015, 0.011]), 8, true)
		var w := 0.034 if j == 0 else 0.022
		var l := 0.24 if j == 0 else 0.30
		for s: float in [-1.0, 1.0]:
			for e: float in [-1.0, 1.0]:
				var pts := PackedVector3Array([Vector3(0.92, 0, s * 0.006), Vector3(0.92 + l * 0.28, e * w, 0), Vector3(0.92 + l, 0, 0)])
				p.face("ak.rust", pts, Vector3(0, e * 0.2, s).normalized())
	return nm


## what hangs on a peg (a part; its origin is the peg, it hangs down). look: 0 as it was brought, 1 a while ago, 2 it has been dust for longer than it was anything else
static func _weapon(k: Kit, what: String, look: int) -> String:
	var nm := "ak_%s%d" % [what, look]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var wood: String = ["m.maho", "m.timb", "ak.old"][look]
	var skin: String = ["ak.hide", "m.lack", "ak.dust"][look]
	var steel: String = ["m.iron2", "m.iron2", "ak.rust"][look]
	var fit: String = ["m.brass", "m.brz", "ak.rust"][look]
	var V := func(q: Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in q.size() / 2:
			o.append(Vector2(q[i * 2], q[i * 2 + 1]))
		return o
	var loop := func(y: float) -> void: p.tube(skin, PackedVector3Array([Vector3(-0.012, y, 0.012), Vector3(-0.010, 0.022, 0.006), Vector3(0.010, 0.022, 0.006), Vector3(0.012, y, 0.012)]), 0.0032, 5)
	match what:
		"sabre", "sword":
			loop.call(-0.20)
			var bend := 0.11 if what == "sabre" else 0.0
			var rows: Array = []
			for i in 15:      # the scabbard
				var t := i / 14.0
				var row := PackedVector3Array()
				var w := lerpf(0.026, 0.017, t) * (1.0 if t < 0.97 else 0.55)
				for q in 13:
					var a := TAU * q / 12.0
					row.append(Vector3(cos(a) * w + bend * t * t, -0.21 - 0.74 * t, 0.028 + sin(a) * 0.0095))
				rows.append(row)
			p.sheet(skin, rows, false, -1.0, true)
			for t: float in [0.02, 0.36, 0.95]:
				p.bx(fit, bend * t * t - 0.029 + 0.008 * t, -0.235 - 0.74 * t, 0.016, bend * t * t + 0.029 - 0.008 * t, -0.20 - 0.74 * t, 0.040, 0.003)
			p.tube(wood, PackedVector3Array([Vector3(-0.004, -0.19, 0.028), Vector3(0, -0.12, 0.028), Vector3(-bend * 0.25, -0.055, 0.028)]), PackedFloat32Array([0.014, 0.0155, 0.013]), 9, true)
			p.ball(fit, Vector3(-bend * 0.25, -0.045, 0.028), 0.018, 10)
			if what == "sabre":
				p.tube(fit, PackedVector3Array([Vector3(-0.06, -0.186, 0.028), Vector3(0, -0.196, 0.028), Vector3(0.062, -0.182, 0.028), Vector3(0.060, -0.10, 0.028), Vector3(-0.01, -0.048, 0.028)]), 0.0052, 7, true)
			else:
				p.bx(fit, -0.082, -0.206, 0.020, 0.082, -0.188, 0.036, 0.004)
		"dagger":
			loop.call(-0.08)
			p.bx(skin, -0.022, -0.40, 0.014, 0.022, -0.135, 0.034, 0.008)
			p.bx(fit, -0.024, -0.42, 0.013, 0.024, -0.385, 0.035, 0.004)
			p.bx(fit, -0.040, -0.138, 0.015, 0.040, -0.125, 0.033, 0.003)
			p.tube(wood, PackedVector3Array([Vector3(0, -0.125, 0.024), Vector3(0, -0.03, 0.024)]), PackedFloat32Array([0.012, 0.015]), 8, true)
		"bow":
			var pts := PackedVector3Array()
			var rad := PackedFloat32Array()
			for i in 25:
				var t := i / 24.0
				var u := absf(t - 0.5) * 2.0
				pts.append(Vector3(-0.17 * (1.0 - u * u) + (0.05 * smoothstep(0.85, 1.0, u)), 0.20 - 1.34 * t, 0.030))
				rad.append(lerpf(0.0155, 0.006, u))
			p.tube(wood, pts, rad, 9, true)
			p.tube("m.rope", PackedVector3Array([pts[1], Vector3(0.0, -0.47, 0.030), pts[23]]), 0.0014, 4)
			p.tube(skin, PackedVector3Array([Vector3(-0.170, -0.41, 0.030), Vector3(-0.170, -0.53, 0.030)]), 0.019, 9, true)
			p.tube("m.rope", PackedVector3Array([Vector3(0.0, -0.02, 0.030), Vector3(0.0, 0.016, 0.010)]), 0.003, 4)
		"crossbow":
			loop.call(-0.10)
			p.bx(wood, -0.022, -0.78, 0.012, 0.022, -0.10, 0.052, 0.008)
			p.tube(steel, PackedVector3Array([Vector3(-0.31, -0.24, 0.034), Vector3(-0.17, -0.165, 0.034), Vector3(0, -0.14, 0.034), Vector3(0.17, -0.165, 0.034), Vector3(0.31, -0.24, 0.034)]), PackedFloat32Array([0.008, 0.013, 0.017, 0.013, 0.008]), 8, true)
			p.tube("m.rope", PackedVector3Array([Vector3(-0.31, -0.24, 0.036), Vector3(0, -0.34, 0.056), Vector3(0.31, -0.24, 0.036)]), 0.0022, 4)
			p.tube(steel, PackedVector3Array([Vector3(0, -0.44, 0.012), Vector3(0, -0.60, -0.012)]), 0.005, 6, true)
		"staff":
			loop.call(-0.06)
			p.tube(wood, PackedVector3Array([Vector3(0, 0.02, 0.028), Vector3(0.006, -0.85, 0.028), Vector3(0, -1.74, 0.028)]), PackedFloat32Array([0.014, 0.0155, 0.0145]), 9, true)
			p.lathe_at(fit, Vector2(0, 0.028), V.call([0.0, -1.79, 0.015, -1.785, 0.017, -1.70, 0.0145, -1.695]), 10)
		"stick":
			p.tube(wood, Kit.bend(PackedVector3Array([Vector3(-0.085, -0.055, 0.028), Vector3(-0.085, 0.024, 0.028), Vector3(0.0, 0.024, 0.028), Vector3(0.006, -0.45, 0.028), Vector3(0, -0.90, 0.028)]), 0.045, 5), 0.0115, 8, true)
			p.lathe_at(fit, Vector2(0, 0.028), V.call([0.0, -0.925, 0.012, -0.92, 0.013, -0.87, 0.0115, -0.865]), 10)
		"umbrella":
			p.tube(wood, Kit.bend(PackedVector3Array([Vector3(-0.060, -0.045, 0.030), Vector3(-0.060, 0.022, 0.030), Vector3(0.0, 0.022, 0.030), Vector3(0, -0.86, 0.030)]), 0.028, 5), 0.0085, 8, true)
			var rows: Array = []
			for q: Array in [[-0.80, 0.012], [-0.74, 0.030], [-0.50, 0.046], [-0.26, 0.036], [-0.20, 0.050]]:
				var row := PackedVector3Array()
				for i in 41:
					var a := TAU * i / 40.0
					var r := float(q[1]) * (1.0 + 0.16 * sin(a * 8.0))
					row.append(Vector3(cos(a) * r, q[0], 0.030 + sin(a) * r))
				rows.append(row)
			p.sheet(["h.saff", "c.maro", "ak.dust"][look] if look != 0 else "c.saff", rows, false, 1.0, true)
		"axe":
			loop.call(-0.05)
			p.tube(wood, PackedVector3Array([Vector3(0, -0.02, 0.028), Vector3(0.012, -0.40, 0.028), Vector3(0, -0.74, 0.028)]), PackedFloat32Array([0.0125, 0.0145, 0.017]), 9, true)
			for s: float in [-1.0, 1.0]:
				p.face(steel, PackedVector3Array([Vector3(-0.026, -0.085, 0.028 + s * 0.013), Vector3(0.030, -0.080, 0.028 + s * 0.013), Vector3(0.150, -0.030, 0.028 + s * 0.001), Vector3(0.166, -0.115, 0.028 + s * 0.001), Vector3(0.138, -0.200, 0.028 + s * 0.001), Vector3(0.030, -0.140, 0.028 + s * 0.013), Vector3(-0.026, -0.135, 0.028 + s * 0.013)]), Vector3(0.06, 0, s).normalized())
			p.bx(steel, -0.028, -0.137, 0.012, 0.031, -0.083, 0.044, 0.003)
		"club":
			loop.call(-0.05)
			p.lathe_at(wood, Vector2(0, 0.036), V.call([0.0, -0.82, 0.020, -0.818, 0.042, -0.79, 0.046, -0.70, 0.036, -0.55, 0.020, -0.36, 0.014, -0.12, 0.019, -0.05, 0.0, -0.04]), 12)
			for i in 5:
				for y: float in [-0.76, -0.69, -0.62]:
					var a := TAU * i / 5.0 + y * 9.0
					var r := 0.044 if y < -0.65 else 0.040
					p.tube(steel, PackedVector3Array([Vector3(cos(a) * r, y, 0.036 + sin(a) * r), Vector3(cos(a) * (r + 0.022), y, 0.036 + sin(a) * (r + 0.022))]), PackedFloat32Array([0.007, 0.001]), 6, true)
		"quiver":
			loop.call(-0.10)
			p.lathe_at(skin, Vector2(0, 0.050), V.call([0.0, -0.70, 0.030, -0.698, 0.034, -0.66, 0.046, -0.16, 0.050, -0.12, 0.050, -0.12, 0.042, -0.125]), 14)
			for i in 7:
				var a := TAU * i / 7.0
				var q := Vector3(cos(a) * 0.026, 0, 0.050 + sin(a) * 0.026)
				p.tube(wood, PackedVector3Array([q + Vector3(0, -0.20, 0), q * Vector3(1.4, 1, 1) + Vector3(0, 0.02 + 0.02 * (i % 3), 0)]), 0.003, 5, true)
				p.bx("c.white" if look < 2 else "ak.dust", q.x * 1.35 - 0.001, -0.07 + 0.02 * (i % 3), q.z - 0.012, q.x * 1.35 + 0.001, 0.0 + 0.02 * (i % 3), q.z + 0.012, 0.0)
		"child":
			loop.call(-0.10)
			p.bx("m.pale", -0.015, -0.52, 0.018, 0.015, -0.155, 0.030, 0.004)
			p.bx("m.pale", -0.055, -0.160, 0.016, 0.055, -0.140, 0.032, 0.004)
			p.bx("c.maro", -0.012, -0.142, 0.017, 0.012, -0.055, 0.031, 0.004)
			p.tube("c.saff", PackedVector3Array([Vector3(0.0, -0.06, 0.030), Vector3(0.045, -0.12, 0.034), Vector3(0.030, -0.21, 0.034), Vector3(-0.010, -0.13, 0.034)]), 0.0028, 5)
		"stone":
			for i in 7:
				var a := TAU * i / 7.0
				p.tube("m.rope", PackedVector3Array([Vector3(0, 0.02, 0.012), Vector3(cos(a) * 0.045, -0.085, 0.052 + sin(a) * 0.045), Vector3(cos(a + 0.5) * 0.052, -0.135, 0.052 + sin(a + 0.5) * 0.052), Vector3(0, -0.195, 0.052)]), 0.0022, 4)
			var rows: Array = []
			for i in 9:
				var row := PackedVector3Array()
				var b := PI * i / 8.0
				for q in 17:
					var a := TAU * q / 16.0
					var r := 0.050 * (1.0 + 0.10 * sin(a * 2.0 + b * 3.0) + 0.06 * cos(a * 3.0))
					row.append(Vector3(cos(a) * sin(b) * r, -0.137 - cos(b) * 0.045, 0.052 + sin(a) * sin(b) * r))
				rows.append(row)
			p.sheet("m.gran", rows, false, 1.0, true)
		"thing":      # (the only thing in the house nobody has drawn a picture of: it is never the same way round)
			for y: float in [-0.13, -0.42]:
				p.push(Transform3D(Basis.IDENTITY, Vector3(0, y, 0.075)))
				p.tube("m.iron", PackedVector3Array(_turned([[0.062, 0.0]], 24)[0]), 0.004, 6)
				p.pop()
			for i in 6:
				var a := TAU * i / 6.0
				p.tube("m.iron", PackedVector3Array([Vector3(cos(a) * 0.062, -0.13, 0.075 + sin(a) * 0.062), Vector3(cos(a) * 0.062, -0.42, 0.075 + sin(a) * 0.062)]), 0.003, 5)
			p.tube("m.iron", PackedVector3Array([Vector3(0, 0.014, 0.0), Vector3(0, -0.06, 0.075), Vector3(0, -0.13, 0.075)]), 0.004, 6)
			p.lathe_at("m.neph", Vector2(0, 0.075), V.call([0.0, -0.385, 0.020, -0.38, 0.026, -0.345, 0.026, -0.345, 0.017, -0.335, 0.017, -0.245, 0.017, -0.245, 0.030, -0.235, 0.034, -0.20, 0.022, -0.17, 0.0, -0.165]), 6)
			p.lathe_at("m.brassl", Vector2(0, 0.075), V.call([0.0185, -0.32, 0.0205, -0.315, 0.0205, -0.30, 0.0185, -0.295]), 12)
	return nm


static func _opinions(k: Kit, z: Variant, c: Vector3) -> void:
	var host: Node = z.host
	k.push(k.at(c))
	k.lathe("m.gran", PackedVector2Array([Vector2(0.50, 0.0), Vector2(0.50, 0.06), Vector2(0.50, 0.06), Vector2(0.44, 0.10), Vector2(0.38, 0.40), Vector2(0.42, 0.66), Vector2(0.46, 0.70), Vector2(0.46, 0.70), Vector2(0.0, 0.70)]), 36)
	k.lathe("m.brz", PackedVector2Array([Vector2(0.20, 0.70), Vector2(0.24, 0.72), Vector2(0.44, 0.82), Vector2(0.56, 0.955), Vector2(0.585, 0.985), Vector2(0.585, 0.985), Vector2(0.565, 0.985), Vector2(0.54, 0.955), Vector2(0.42, 0.845), Vector2(0.0, 0.76)]), 44)
	k.sol_cyl(Vector3.ZERO, 0.56, 0.98)
	k.pop()
	var sl := k.part("ak_slip", 0.0)
	sl.sheet("m.parch", [PackedVector3Array([Vector3(-0.030, 0.0, -0.022), Vector3(0.030, 0.004, -0.022)]), PackedVector3Array([Vector3(-0.030, 0.013, 0.0), Vector3(0.030, 0.015, 0.0)]), PackedVector3Array([Vector3(-0.030, 0.0, 0.022), Vector3(0.030, 0.002, 0.022)])], false, 1.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 34
	for j in 210:      # (they lie in a heap that has slid to one side, where people reach in)
		var a := rng.randf() * TAU
		var r := 0.50 * sqrt(rng.randf())
		var y := lerpf(0.90, 0.935, 1.0 - r / 0.5) + 0.03 * cos(a - 0.6) * r / 0.5 + rng.randf_range(-0.012, 0.012)
		k.put("ak_slip", Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5)), c + Vector3(cos(a) * r, y, sin(a) * r)))
	k.push(k.at(c))
	k.lathe("m.parch", PackedVector2Array([Vector2(0.49, 0.892), Vector2(0.30, 0.890), Vector2(0.0, 0.894)]), 30)
	k.pop()
	var one := Kit.new()
	one.sheet("m.days", [PackedVector3Array([Vector3(-0.036, 0.0, -0.026), Vector3(0.036, 0.004, -0.026)]), PackedVector3Array([Vector3(-0.036, 0.016, 0.0), Vector3(0.036, 0.018, 0.0)]), PackedVector3Array([Vector3(-0.036, 0.0, 0.026), Vector3(0.036, 0.002, 0.026)])], false, 1.0, true)
	var mine: Node3D = z.mover("Mine", one, k.at(c + Vector3(0.26, 0.975, 0.20), 0.5))
	mine.visible = bool(host.call("has", "opinion"))
	z.use(c + Vector3(0, 1.0, 0), "Leave an opinion", func() -> void:
		mine.visible = true
		host.call("set_flag", "opinion")
		host.call("sound", "paper", (z as Node3D).transform * c, 0.5)
		host.call("toast", "It is in the bowl", "One goes on without it. It is surprising what that does to a staircase.", 6.0), {"sub": "It can be had back", "reach": 1.9, "toward": c + Vector3(0, 0.95, 0), "wide": 0.9, "id": "leave", "name": "A bowl of slips", "when": func() -> bool: return not bool(host.call("has", "opinion"))})
	z.use(c + Vector3(0, 1.0, 0), "Ask for it back", func() -> void:
		mine.visible = false
		host.call("set_flag", "opinion", false)
		host.call("sound", "paper", (z as Node3D).transform * c, 0.5)
		host.call("toast", "One's own opinion", "It has been kept dry. It looks smaller.", 6.0), {"sub": "Yours is on top", "reach": 1.9, "toward": c + Vector3(0, 0.95, 0), "wide": 0.9, "id": "back_", "name": "A bowl of slips", "when": func() -> bool: return bool(host.call("has", "opinion"))})


# ------------------------------------------------------------------ forty brooms
static func _brooms(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var x0 := -15.4
	var x1 := -3.2
	k.flat("f.ask", rect(x0, 10.8, x1, 12.0), 0.0)
	k.sol_floor(rect(x0 - 0.2, 10.6, x1, 12.2), 0.0, 0.5)
	k.flat("m.plank", rect(x0, 10.8, x1, 12.0), 2.6, false)
	for j in 13:
		k.bx("m.beam", x0 + 0.55 + 0.94 * j, 2.46, 10.8, x0 + 0.66 + 0.94 * j, 2.6, 12.0, 0.006, "ns")
	var n := M.Flat.new(Vector2(x0, 10.8), Vector2(x1, 10.8), Vector2(-9, 12))
	M.wall(k, "ak.lime", n, 0.2, 0.0, 2.6, [{"s": -14.4 - x0, "w": 0.95, "h": 2.12, "head": "flat"}], {"revkey": "ak.lime", "sillkey": "m.hone"})
	M.wall(k, "ak.lime", M.Flat.new(Vector2(x0, 12.0), Vector2(x1, 12.0), Vector2(-9, 11)), 0.08, 0.0, 2.6, [])
	M.wall(k, "ak.lime", M.Flat.new(Vector2(x0, 10.8), Vector2(x0, 12.0), Vector2(-9, 11)), 0.2, 0.0, 2.6, [])
	M.wall(k, "ak.lime", M.Flat.new(Vector2(x1, 10.8), Vector2(x1, 12.0), Vector2(-9, 11)), 0.02, 0.0, 2.6, [{"s": 0.6, "w": 0.95, "h": 2.12, "head": "flat", "nosill": true}], {"solid": false})
	# they stand on a ledge with their heads up, each between two pegs
	k.bx("m.timb", broom_x(39) - 0.16, 1.10, 10.8, broom_x(0) + 0.16, 1.20, 10.832, 0.006)
	k.bx("m.timb", broom_x(39) - 0.16, 0.0, 10.8, broom_x(0) + 0.16, 0.05, 10.93, 0.006, "b")
	var pg := k.part("ak_pair", 0.0)
	for e: float in [-1.0, 1.0]:
		pg.tube("m.timb", PackedVector3Array([Vector3(e * 0.027, 0, -0.01), Vector3(e * 0.027, 0.008, 0.075)]), PackedFloat32Array([0.009, 0.008]), 7, true)
	for j in 40:
		var at := Vector3(broom_x(j), 0.05, 10.868)
		k.put("ak_pair", k.at(Vector3(broom_x(j), 1.15, 10.832)))
		if j > 0:
			k.put(_broom(k, j), Transform3D(Basis(Vector3.UP, 1.9 * j) * Basis(Vector3.BACK, 0.004 * sin(j * 2.3)), at))
	var q := Kit.new()
	_broom_in(q, 0)
	var first: Node3D = z.mover("Newest", q, k.at(Vector3(broom_x(0), 0.05, 10.868)))
	first.visible = not bool(host.call("carries", "broom"))
	z.tick(func(_dt: float) -> void: first.visible = not bool(host.call("carries", "broom")))
	var p := Vector3(broom_x(0), 1.3, 11.3)
	z.use(p, "Take a broom", func() -> void:
		host.call("give", "broom")
		host.call("sound", "wood", (z as Node3D).transform * p, 0.4)
		host.call("toast", "A broom", "It does not weigh much. Two people have already stepped aside.", 6.0), {"sub": "Nobody asks who takes one", "reach": 1.6, "toward": Vector3(broom_x(0), 1.2, 10.87), "id": "broom", "name": "The newest broom", "when": func() -> bool: return not bool(host.call("carries", "broom"))})
	z.use(p, "Hang it back", func() -> void:
		host.call("hand_over", "broom")
		host.call("sound", "wood", (z as Node3D).transform * p, 0.4), {"sub": "First from the door", "reach": 1.6, "toward": Vector3(broom_x(0), 1.6, 10.87), "id": "hang", "name": "An empty place", "when": func() -> bool: return bool(host.call("carries", "broom"))})


static func _broom(k: Kit, j: int) -> String:
	var nm := "ak_broom%d" % j
	if not k.has_part(nm):
		_broom_in(k.part(nm, 0.0), j)
	return nm


## the j-th of forty, on its handle's end: the first has all its reed and the last has none
static func _broom_in(p: Kit, j: int) -> void:
	var worn := j / 39.0
	var is_new := j == 28
	if is_new:
		worn = 0.02
	var wood := "m.pale" if worn < 0.18 else ("m.timb" if worn < 0.6 else "m.maho")
	var top := 1.32
	p.tube(wood, PackedVector3Array([Vector3(0, 0, 0), Vector3(0.004 * sin(j), 0.70, 0.0), Vector3(0, top + 0.04, 0)]), PackedFloat32Array([0.0125, 0.0145 - 0.0035 * worn, 0.0130]), 10, true)
	if j == 39:
		return
	var l := 0.46 * (1.0 - pow(worn, 0.85)) + 0.012      # (what is left over the binding)
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + j
	var straw := "ak.straw" if worn < 0.30 else "ak.straw2"
	# (every straw is drawn: a used broom leans to the side it was used on, and the floor has cut it off slantwise)
	for i in int(lerpf(230.0, 120.0, worn)):
		var a := rng.randf() * TAU
		var q := sqrt(rng.randf())
		var f := Vector2(cos(a), sin(a)) * q
		var len := (l + 0.05) * (1.0 - 0.08 * rng.randf() * rng.randf()) + rng.randf_range(-0.004, 0.004)
		len -= (f.x * 0.10) * worn
		var w := rng.randf_range(0.0016, 0.0030)
		var out := Vector3(-sin(a), 0, cos(a)) * w
		var row0 := PackedVector3Array()
		var row1 := PackedVector3Array()
		var wob := rng.randf_range(-0.012, 0.012)
		for h: float in [0.0, 0.10, 0.10 + (len - 0.10) * 0.5, len]:
			if h > len + 0.0001 and h > 0.0:
				continue
			var t := clampf(h / 0.10, 0.0, 1.0)
			var g := clampf((h - 0.10) / 0.40, 0.0, 1.1)
			var c := Vector3(f.x * (lerpf(0.018, 0.050, t) + 0.115 * g) + 0.30 * worn * h + wob * g, top - 0.05 + h, f.y * (lerpf(0.016, 0.028, t) + 0.012 * g))
			row0.append(c - out)
			row1.append(c + out)
		if row0.size() > 1:
			p.sheet(straw, [row0, row1], false, 1.0, true)
	var tie := "c.felt" if is_new else ("c.maro" if j % 3 == 0 else "m.rope")
	for i in 4:
		var y := 0.012 + 0.024 * i
		if y < l + 0.03:
			var ring := PackedVector3Array()
			var t := clampf(y / 0.10, 0.0, 1.0)
			for s in 17:
				var a := TAU * s / 16.0
				ring.append(Vector3(cos(a) * lerpf(0.022, 0.056, t) * 1.04, top - 0.05 + y, sin(a) * lerpf(0.020, 0.032, t) * 1.04))
			p.tube(tie, ring, 0.0045, 5)


# ------------------------------------------------------------------ light
static func _light(k: Kit, m: RefCounted, z: Variant) -> void:
	var day := Color(1.0, 0.965, 0.90)
	var cool := Color(0.90, 0.95, 1.0)
	var amber := Color(1.0, 0.70, 0.40)
	# the day behind the stone. One lamp is the arch, and fills the white end; the other stands far back in the hall, and what it throws is the stone's own shadow, to the door
	z.lit(z.area(Vector3(0, 2.0, IN - 0.06), Vector3.FORWARD, 4.0, 3.7, day, 0.80, 6.5, {"att": 1.0, "shadow": true, "spec": 0.3, "fog": 0.4, "name": "Arch"}), "day")
	z.lit(z.spot(Vector3(0, 2.9, 24.0), Vector3(0, 1.45, 4.0), day, 3.0, 26.0, 13.0, {"att": 0.0, "edge": 0.5, "shadow": true, "size": 0.3, "spec": 0.4, "fog": 2.2, "nogi": true, "name": "Corona"}), "day")
	k.put(P.lantern(k, SP + RISE - 3.36, 0.13, 0.32, "p.bone"), k.at(Vector3(0, SP + RISE - 0.03, 11.1)))      # (from the door it hangs behind the stone, and one does not see it)
	z.lit(z.omni(Vector3(0, 3.10, 11.1), Color(1.0, 0.74, 0.46), 1.35, 9.0, {"att": 0.95, "shadow": true, "spec": 0.4, "fog": 1.4, "size": 0.08, "name": "ArchLate"}), "night")
	# the day in front of it
	z.lit(z.area(Vector3(0, 1.75, -0.30), Vector3.BACK, 2.8, 3.2, cool, 0.55, 10.0, {"att": 1.15, "shadow": true, "spec": 0.5, "fog": 0.12, "name": "Door"}), "day")
	z.sun("Noon", Vector3(0, 1.8, -0.5), 2.3, 11.5, {"az": Vector2(-32, 32), "reach": 40.0})
	# the lamp over the page
	var at := Vector3(0, 2.36, 7.42)
	z.spot(at + Vector3(0, 0.13, 0), Vector3(at.x, 0, at.z + 0.05), Color(1.0, 0.80, 0.55), 9.0, 3.4, 57.0, {"att": 1.0, "edge": 0.7, "shadow": true, "size": 0.03, "spec": 0.5, "fog": 2.5, "bias": 0.02, "nbias": 0.5, "stands": "ak_shade", "name": "Lamp"})
	z.omni(Vector3(0, 1.55, 7.30), Color(1.0, 0.84, 0.64), 0.42, 3.6, {"att": 1.1, "spec": 0.1, "fog": 0.3, "stands": "what the page gives back", "name": "Page"})
	# the porter's: a green lamp on the desk, the coals, and by day the table
	z.omni(porter_desk() * Vector3(-0.33, 1.12, 0.06), Color(1.0, 0.80, 0.54), 1.45, 6.0, {"att": 1.05, "spec": 0.4, "name": "Desk"})
	z.omni(Vector3(10.25, 0.70, 7.55), Color(1.0, 0.56, 0.26), 0.55, 3.2, {"att": 1.2, "spec": 0.2, "name": "Coals"})
	z.lit(z.area(Vector3(PORTER.x, 0.86, PORTER.y), Vector3.UP, 1.7, 1.7, Color(0.96, 0.98, 1.0), 1.5, 6.0, {"att": 1.0, "spec": 0.1, "name": "White"}), "day", 0.05)
	# the slot in the arms room, and a lamp by its door for the evening
	z.lit(z.area(Vector3(ARMS.x, 3.0, ARMS.y - RR - 0.10), Vector3(0, -0.45, 1.0), 0.42, 1.0, Color(0.94, 0.97, 1.0), 9.0, 9.0, {"att": 1.0, "shadow": true, "spec": 0.6, "fog": 1.5, "name": "Slot"}), "day")
	z.sun("SlotSun", Vector3(ARMS.x, 2.75, ARMS.y - RR), 0.9, 11.5, {"az": Vector2(-20, 20), "reach": 14.0})
	k.put(P.lantern(k, 0.30, 0.13, 0.30), k.at(Vector3(ARMS.x, TOP - 0.02, ARMS.y)))
	z.lit(z.omni(Vector3(ARMS.x, TOP - 0.62, ARMS.y), Color(1.0, 0.76, 0.48), 1.7, 7.0, {"att": 0.95, "spec": 0.4, "name": "Wreath"}), "night", 0.22)
	# along the brooms: one at the door, and one by the last of them
	var ln := P.lantern(k, 0.16, 0.10, 0.24)
	for q: Array in [[-5.6, 0.7, 4.6], [-13.0, 1.5, 6.5]]:
		k.put(ln, k.at(Vector3(q[0], 2.46, 11.55)))
		z.omni(Vector3(q[0], 2.10, 11.52), amber, q[1], q[2], {"att": 1.0, "spec": 0.35, "shadow": true, "size": 0.05, "name": "Broom%d" % int(-float(q[0]))})
	# at night a lantern hangs inside the great door
	k.put(P.lantern(k, 0.34, 0.15, 0.36, "p.bone"), k.at(Vector3(0, SP + RISE - 0.03, 2.6)))
	z.lit(z.omni(Vector3(0, SP + RISE - 0.60, 2.6), amber, 1.25, 7.0, {"att": 1.0, "spec": 0.4, "name": "Late"}), "night")
	z.bounce(Vector3(-2.0, 2.2, 6.0), Vector3(27.6, 5.0, 13.6), {"energy": 1.1, "prop": 0.6, "without": ["m.brass", "m.brassl", "m.gilt", "ak.view", "ak.ask"]})
	z.set_meta("airs", [{"box": AABB(Vector3(PORTER.x - 3.95, -0.5, PORTER.y - 4.0), Vector3(8.0, 5.4, 8.0)), "exp": 1.45, "fog": 2.0}])      # (it is kept dark, for the table. One gets used to it)
	z.probe(Vector3(0, 1.9, 4.4), Vector3(4.9, 4.9, 7.6), {"off": Vector3(0, -0.2, 1.4), "far": 14.0, "blend": 0.6})
	z.probe(Vector3(0, 1.9, 10.2), Vector3(4.9, 4.9, 4.2), {"off": Vector3(0, -0.2, 0.4), "far": 14.0, "blend": 0.6})
	z.probe(Vector3(PORTER.x, 2.1, PORTER.y), Vector3(8.0, 4.9, 8.0), {"off": Vector3(0.6, -0.4, 1.4), "far": 12.0})
	z.probe(Vector3(ARMS.x, 2.1, ARMS.y), Vector3(8.0, 4.9, 8.0), {"off": Vector3(0.6, -0.4, 1.4), "far": 12.0})


# ------------------------------------------------------------------ for whoever lives here
static func places() -> Array:
	var st: Array = []
	for j in 6:
		var p := S(j)
		st.append([PORTER.x + p.x, 0.0, PORTER.y + p.z, fposmod(30.0 + 60.0 * j + 180.0, 360.0)])
	var bn: Array = []
	for e: float in [-1.0, 1.0]:
		for q: float in [2.05, 2.75, 3.4]:
			bn.append([e * (HW - 0.26), 0.0, q, 270.0 if e > 0.0 else 90.0])
	var ch := porter_desk() * Vector3(0.05, 0, -0.52)
	return [
		{"id": "ask.desk", "room": "ask.porter", "name": "the porter's desk", "acts": ["WORK"], "work": "porter", "pose": "sit", "h": 0.45, "at": [[ch.x, 0.0, ch.z, 240.0]]},
		{"id": "ask.table", "room": "ask.porter", "name": "the white table", "acts": ["EAT", "REST", "WATCH"], "pose": "sit", "h": 0.45, "at": st},
		{"id": "ask.bench", "room": "ask.way", "name": "the benches at the gate", "acts": ["REST", "PILGRIM"], "pose": "sit", "h": 0.47, "at": bn},
		{"id": "ask.book", "room": "ask.way", "name": "before the Register", "acts": ["PILGRIM", "AUDIENCE"], "pose": "stand", "h": 0.0, "at": [[0.0, 0.0, 6.52, 180.0]]},
		{"id": "ask.gate", "room": "ask.way", "name": "inside the great door", "acts": ["GUARD"], "pose": "stand", "h": 0.0, "at": [[1.95, 0.0, 1.32, 270.0], [-1.95, 0.0, 1.32, 90.0]]},
		{"id": "ask.rail", "room": "ask.arms", "name": "the rail in the arms room", "acts": ["WORK"], "work": "arms", "pose": "stand", "h": 0.0, "at": [[-5.6, 0.0, 8.35, 155.0], [-9.7, 0.0, 7.7, 235.0]]},
		{"id": "ask.brooms", "room": "ask.brooms", "name": "the brooms", "acts": ["WORK"], "work": "sweep", "pose": "stand", "h": 0.0, "at": [[-4.6, 0.0, 11.45, 0.0], [-7.4, 0.0, 11.45, 0.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "ask.tin", "room": "ask.porter", "kind": "jar", "good": "tsampa", "kg": 5.0, "m3": 0.009, "p": [9.4, 0.78, 3.4], "n": 1},
		{"id": "ask.wood", "room": "ask.porter", "kind": "basket", "good": "fuelwood", "kg": 18.0, "m3": 0.045, "p": [10.5, 0.0, 6.7], "n": 1},
		{"id": "ask.oil", "room": "ask.brooms", "kind": "jar", "good": "lamp_oil", "kg": 14.0, "m3": 0.016, "p": [-15.1, 0.0, 11.75], "n": 1},
	]
