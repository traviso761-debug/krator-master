extends RefCounted
## VI. THE LIBRARY OF ERRORS (PLAN.md, section 4; S2, Saffron: the History Monks mocked). Its one image: a black room walled with stolen books to the ceiling, and one
## table ten metres long with one lamp the length of it, so low that nobody who sits there has a face. Its light: that lamp; and at the far end a stair whose steps are
## lanterns. The Order of History at Erewhon keeps one copy of every book, corrected, and burns what it was corrected from. The house buys the cart before it gets to the
## fire: this is the only library in the Sultanate that has all the mistakes in it. Out of them eight men write whatever is wanted.
## Axes: the tower's; +z is south, floor at world 15. One comes in from the bridge, in the north-west, by a passage with a bend in it, and goes round with the left hand
## to the table: down the west side, past the Keeper's desk, round the book-wheel, up the east side to the paper stair.
##   T5: the stair shows one's feet to the two men who sit inside it. Whoever has paid the storey its thread, or keeps to the wall, is nobody

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const KEYS := ["flame", "g.oil", "g.ember", "p.gold", "p.oil", "p.saffron", "k.saffron", "l.saffron", "c.saffron", "tab.saffron", "tab.black", "col.saffron", "parch", "water", "h.black"]

const HALF := 10.7
const H := 5.4
const NICHE := -7.4                      # the block of the hollow pillar's head stands in the north-west corner, to here both ways
const DOOR := -6.4                       # the way in, in the north wall
const COLX := 4.6
const COLZ := [-5.6, 0.0, 5.6]
const TX := 0.80                         # the table: half its width, its ends, its top
const TZ := [-6.3, 3.7]
const TY := 0.34
const LAMP := 1.20                       # the underside of the lamp over it
const WHEEL := Vector3(0.0, 1.38, 7.05)  # the book-wheel's axle
const WR := 1.02
const SX := 9.15                         # the paper stair: its middle, width, foot, rise, tread, steps to the landing
const SW := 1.80
const SZ := 6.20
const RISE := 6.0 / 37.0
const RUN := 0.29
const FIRST := 18
const LAND := 1.20
const TOP := SZ - 37 * RUN - LAND        # where it arrives in the storey above
const WARM := Color(1.0, 0.80, 0.54)
const KEEP := Vector3(-8.9, 0.5, 8.9)    # the Keeper's platform: its middle, its floor

## who is where (bn_sim_plan.gd): [x, y, z, which way (0 looks to +z)]
const SPOTS := {
	"forge": [[-1.32, 0.0, -5.1, 90.0], [-1.32, 0.0, -2.5, 90.0], [-1.32, 0.0, 0.1, 90.0], [-1.32, 0.0, 2.7, 90.0], [1.32, 0.0, -5.1, -90.0], [1.32, 0.0, -2.5, -90.0], [1.32, 0.0, 0.1, -90.0], [1.32, 0.0, 2.7, -90.0]],
	"keeper": [[-9.15, 0.5, 9.05, 135.0]],
	"read": [[0.0, 0.0, 5.55, 0.0], [-9.6, 0.0, 2.0, -90.0], [-9.6, 0.0, -2.4, -90.0], [-3.4, 0.0, -9.9, 180.0]],
	"smoke": [[5.6, 0.0, -7.0, 180.0]],
	"poles": [[8.75, 0.0, -3.9, 0.0], [9.55, 0.0, -2.9, 180.0]],
	"beds": [[-5.45, 0.40, 10.75, 90.0], [-3.05, 0.40, 10.75, 90.0], [-5.45, 1.80, 10.75, 90.0], [-3.05, 1.80, 10.75, 90.0], [3.05, 0.40, 10.75, 90.0], [5.45, 0.40, 10.75, 90.0], [3.05, 1.80, 10.75, 90.0], [5.45, 1.80, 10.75, 90.0]],
}

const NOTES := [
	{"kind": "look", "id": "books", "name": "Seven thousand books", "say": "Look at the books", "sub": "Loose leaves, two boards, a cloth, a strap", "p": Vector3(-9.4, 1.5, -1.2), "toward": Vector3(-10.4, 1.5, -1.2), "reach": 1.9, "view": true, "box": [-10.7, 0.3, -3.2, -10.28, 5.0, 0.8],
		"text": "The Order of History keeps one copy of every book, corrected, and burns the one that it was corrected from.\n\nWe buy the cart before it gets to the fire. So this is the only library in the Sultanate that has all the mistakes in it, and it is much the larger of the two."},
	{"kind": "look", "id": "table", "name": "The long table", "say": "Look at the table", "sub": "Eight places, and one that is never used", "p": Vector3(-2.5, 1.2, -1.2), "toward": Vector3(-0.7, 0.4, -1.2), "reach": 2.4, "view": true, "box": [-0.85, 0.0, -6.35, 0.85, 0.52, 3.75],
		"text": "Nobody does a whole letter. One does the capitals, one the paper, one the folds. The man at the end does the hesitations: he was a clerk of the Mint, and it is all in the wrist.\n\nThe ninth place is for whoever signs. He does that upstairs."},
	{"kind": "look", "id": "trough", "name": "One lamp for eight", "say": "Look at the lamp", "sub": "Thirty-six wicks in a trough", "p": Vector3(2.5, 1.35, 1.6), "toward": Vector3(0.4, 1.3, 1.6), "reach": 2.2, "box": [-0.42, 1.18, -6.0, 0.42, 1.52, 3.4],
		"text": "It hangs so low that they see their hands and nobody sees them.\n\nIf one of them gets up in a hurry it swings, and they all look up. In eleven years I have seen all eight faces, but never when I was ready."},
	{"kind": "read", "id": "forty", "name": "The Sultan's signature, forty times", "say": "Read the sheet", "sub": "Thirty-nine of them are good", "p": Vector3(1.75, 0.8, -2.5), "toward": Vector3(0.45, 0.42, -2.5), "reach": 1.8, "box": [0.05, 0.30, -2.95, 0.92, 0.60, -2.05], "title": "Practice",
		"pages": ["*Bāyāzin, by the Decree.*\n\n*Bāyāzin, by the Decree.*\n\n*Bāyāzin, by the Decree.*\n\n(And so on, to the foot. The last but one has been struck out, and a hand in the margin has written:)\n\n**This one is his.**"], "note": "He had been asked for one to work from. The Sultan was in a hurry that day. It would not have passed here."},
	{"kind": "look", "id": "smoke", "name": "Pages on a line", "say": "Look at the pages", "sub": "Over juniper and dung", "p": Vector3(5.6, 1.5, -6.5), "toward": Vector3(5.6, 1.9, -8.4), "reach": 2.2, "view": true, "box": [3.7, 1.35, -9.9, 7.7, 2.45, -7.2],
		"text": "A letter grows a year older in a quarter of an hour. After eleven years it smells like my father's coat, and one has to go and stand somewhere else.\n\nThere is a will here that was signed next week."},
	{"kind": "look", "id": "bunks", "name": "Eight beds", "say": "Look at the beds", "sub": "Two and two, where there ought to be books", "at": [Vector3(-4.25, 1.4, 9.6), Vector3(4.25, 1.4, 9.6)], "reach": 1.8, "each": [[-6.6, 0.0, 10.4, -1.9, 2.95, 11.9], [1.9, 0.0, 10.4, 6.6, 2.95, 11.9]],
		"text": "The sworn sleep where they work. Each is allowed to read whatever is over his own head.\n\nOne of them has had the same book there for six winters. He says that he does not want to know."},
	{"kind": "look", "id": "reader", "name": "The Reader", "say": "Look at the Reader", "sub": "His mouth is sewn, out of kindness", "p": Vector3(0.0, 1.6, 9.35), "toward": Vector3(0, 2.4, 11.0), "reach": 2.0, "view": true, "box": [-1.3, 0.0, 10.5, 1.3, 3.7, 11.9],
		"text": "He has read everything, and he will not tell anybody how it ends.\n\nThe book with the chain round it is the only one in this room that has never been opened. They bow to it. I had to dust it once, and I was cold, and I looked. It is a list of candles."},
	{"kind": "look", "id": "chain", "name": "A chain", "say": "Look at the chain", "sub": "Eleven ells, and an iron ring at the end", "p": Vector3(-8.0, 0.75, 7.45), "toward": Vector3(-8.6, 0.55, 8.3), "reach": 1.7, "box": [-10.24, 0.40, 8.15, -8.30, 0.90, 9.62],
		"text": "It reaches everything in the room but the door.\n\nThe ring has not been locked since my second winter. I put my foot in it when there are visitors. They have come a long way."},
	{"kind": "read", "id": "today", "name": "The Left-hand Book", "say": "Read today", "sub": "Open, and the pen is still wet", "p": Vector3(-7.45, 1.4, 7.55), "toward": Vector3(-8.1, 1.45, 8.1), "reach": 1.9, "box": [-8.80, 1.22, 7.50, -7.50, 1.82, 8.72], "title": "The Left-hand Book, day 231", "hand": true,
		"pages": ["**In, before light**\n\nNos. 9,902 to 9,911. *Histories, ten.* Off the Erewhon cart. The driver was given tea and his Sixth back.\n\nNo. 9,912. *Hat.* From the net.\n\n**In, forenoon**\n\nNo. 9,913. *Reading glass.* It was mine. I had forgotten that it was. I have entered it all the same.",
			"**In, evening**\n\n*Pilgrim, one.* No number yet.\n\nTurned the wheel the usual way and was sooted. Or did not, and was not; I shall ask. Has a cord with him. He was sold it at the gate by a man who has never been seen to sell anything.\n\nIs reading this."],
		"note": "It is called that because it is written with the left hand. The right-hand one is in Erewhon, and says that nothing has been stolen."},
	{"kind": "look", "id": "stair", "name": "A stair of paper", "say": "Look at the stair", "sub": "Every step is a lantern", "p": Vector3(8.6, 1.3, 7.5), "toward": Vector3(9.15, 1.0, 5.6), "reach": 2.2, "view": true, "box": [8.25, 0.0, 2.0, 10.05, 2.3, 6.25],
		"text": "One sees feet from in there, and not whose they are. The two of them say that it is very restful.\n\nThere is a pole to every step, with a boot on the end of it. They have never touched anybody who kept close to the wall. They say that there was nobody there."},
	{"kind": "look", "id": "slate", "name": "A slate", "say": "Look at the slate", "sub": "Two columns", "p": Vector3(9.3, 1.4, -4.6), "toward": Vector3(10.0, 1.45, -4.2), "reach": 1.7, "box": [9.94, 1.15, -4.55, 10.05, 1.75, -3.85],
		"text": "*Left feet, 211. Right feet, 209.*\n\nThere is a bet on it. Neither of them can think how it has come about, and both of them have been up at night over it."},
]
const HINTS := {
	"Turn the book-wheel": {"sub": "Eight desks, and each stays level", "name": "A book-wheel"},
	"Read what has come up": {"name": "The Lives of the Eight", "sub": "Uncorrected"},
	"Dip the page": {"sub": "Strong, and cold, and it has been used before", "name": "A tray of tea"},
	"Press the seal": {"sub": "The handle is polished with use", "name": "A seal press"},
	"Look behind the paper": {"name": "The stair, from within"},
}
const LIES := [
	["ink", -0.520, 0.340, -4.535, 20.0, "It has been rubbed down on one corner only", 1],
	["ink", 0.520, 0.340, 0.620, -50.0, "", 1],
	["glass", 0.420, 0.340, 2.350, 10.0, "He has gone to look for it", 1],
	["letter", -8.620, 0.500, 9.750, 15.0, "Under the stool, folded very small", 1],
	["candle", -6.450, 1.262, -12.950, 0.0, "", 2],
	["pass", 2.603, 0.860, -10.069, -8.0, "Drying", 1],
	["dice", 9.120, 0.440, -3.420, 0.0, "Two sixes. Nobody has dared to pick them up", 1],
	["apricots", 9.720, 0.000, -2.350, 0.0, "", 1],
	["quill", 2.330, 0.860, -10.080, 5.0, "It holds the pass down while that dries", 1],
]
const HOLDS := [
	{"is": "case", "id": "s2.seals", "p": Vector3(2.35, 0.0, -10.25), "yaw": 0.0, "name": "A case of seals", "sub": "Arranged by how much trouble they are", "says": "Every one of them is better cut than the one it was cut from.", "w": 1.5, "d": 0.5, "h": 0.86, "n": 6, "of": "n.lac", "trim": "n.giltb",
		"in": [{"name": "Guilds", "sub": "Boxwood. Forty of them, and a mouse", "with": ["dumpling"]}, {"name": "Strongbow", "says": "The Kahn's, his wardens', and one that says only *late*.", "with": ["tally"]}, {"name": "The Mint", "sub": "It is locked, and the key is in it", "with": ["die", ["qud", 9]]}, {"name": "The Palace", "says": "A felt bed with a hollow in it, the size of an egg.", "with": ["pass"]}, {"name": "Orders, eight", "sub": "Seven, and a hollow. The Shadows took the white one down to Reed Lake and somebody was cured", "with": ["leaf"]}, {"name": "Ours", "sub": "There is nothing in it. We do not sign", "with": []}]},
	{"is": "coffer", "id": "s2.keeper", "p": Vector3(-10.0, 0.5, 9.85), "yaw": 135.0, "name": "The Keeper's box", "sub": "It holds what a man of nineteen had in his pockets", "says": "Everything in it has its own number, in a very small hand.", "w": 0.6, "d": 0.36, "h": 0.32, "n": 1,
		"in": [{"name": "Inside", "with": ["camel", "candle", ["apricots", 1]]}]},
]

## the eight books on the wheel: [hue, title, page, note]
const LIVES := [
	["crimson", "The Life of the First, who had Eyes", "…and he stood upon the tower three days and three nights, and he saw the host of the Republic come up the valley with its banners, and he went down and told the Sultan so.\n\n~~*It was goats.*~~", "Struck out in the reign of the grandfather. It was a very good parade that they gave him for it."],
	["saffron", "The Life of the Second, who Wrote", "He was the first who set down what had happened, and he set down all of it.\n\n~~*He was asked not to.*~~\n\n~~*He was asked again.*~~\n\nHe died full of years, in a cell with a good light.", "They have left in the cell. I expect that nobody noticed."],
	["gold", "The Life of the Third, who Kept the Lamp", "And there was gold in the Beacon for a thousand poor, and she gave it to the thousand poor.\n\n~~*And there was then none in the Beacon, and she was replaced.*~~", "She is a saint now. One can buy her in gilt."],
	["green", "The Life of the Fourth, who Drank", "He sat down under the tree and looked into his cup, and saw that the cup, the tea and he were one.\n\n~~*He had been unwell since the morning.*~~", "There is a hand in the margin, very old: *do not take this one out, please.*"],
	["turquoise", "The Life of the Fifth, who Changed", "She came before the Sultan as a beggar, and as a bird, and as his mother.\n\n~~*He had her put out all three times.*~~\n\nAnd he wept, and knew her.", "Page nine is upstairs. They wanted it for the hat."],
	["blue", "The Life of the Sixth, who Slept", "He slept for forty years, and in his sleep he governed the province of Theodiga.\n\n~~*Nobody could find any difference.*~~", "Theodiga paid to have it struck out, and then paid us to have it back."],
	["violet", "The Life of the Seventh, who did not Strike", "And he stood with the sword over the man's neck from noon until the evening, and then he put it up, and the man was his servant for thirty years.\n\n~~*He had been asked to strike. He said that he would not. He was put out by the other door.*~~", "This is a later hand than the rest, and I know it. It is about eleven years old."],
	["white", "The Life of the Eighth, who Healed", "She laid her hand on him, and he got up.\n\n~~*He had been told that he would have to pay for the bed.*~~", "It is still the best medicine there is."],
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func materials(m: Object) -> void:
	BnMats.variant(m, "c.rug", "c.rug2", {"tint": Vector3(0.52, 0.30, 0.10)})
	BnMats.variant(m, "p.gold", "p.gold2", {"energy": 0.80, "low": 0.5, "flick": 1.4})
	BnMats.variant(m, "p.gold", "p.gold2s", {"energy": 0.10, "skin": Vector3(0.05, 0.03, 0.01)})      # somebody's shadow on it
	m.call("add", "tea2", {"s": "sn_stone", "lib": "stone.obsidian", "tile": 1.0, "tint": "2c1408", "rough_mul": 0.4, "calm": 0.9, "nscale": 0.05})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(DOOR, 0.1, -9.9), 180.0 - 28.0])
	z.set_meta("airs", [{"box": AABB(Vector3(-13.2, -0.5, -14.2), Vector3(12.0, 6.5, 8.0)), "sky": true, "pane": true}])      # (the door from the bridge)
	_shell(z, k)
	_ceiling(k)
	_shelves(k)
	_entry(z, k)
	_table(z, k)
	_lamp(k)
	_wheel(z, k)
	_shrine(z, k)
	_bunks(z, k)
	_keeper(z, k)
	_smoke(z, k)
	_seals(z, k)
	_stair(z, k)
	_light(z)


# ------------------------------------------------------------------ the room
static func _shell(z: Node3D, k: Kit) -> void:
	var room := PackedVector2Array([V(NICHE, -HALF - 0.05), V(HALF + 0.05, -HALF - 0.05), V(HALF + 0.05, HALF + 0.05), V(-HALF - 0.05, HALF + 0.05), V(-HALF - 0.05, NICHE), V(NICHE, NICHE)])
	k.flat("f.boardk", room, 0.0)
	k.sol_floor(room, 0.0, 0.5)
	k.flat("c.rug2", rect(-2.35, -6.9, 2.35, 4.3), 0.012)
	k.band("n.felt", rect(-2.41, -6.96, 2.41, 4.36), rect(-2.35, -6.9, 2.35, 4.3), 0.010)
	var o := {"at": V(0, 0), "revkey": "n.tar"}
	var d2: Dictionary = Way.door(2)
	# north, with the way in; the block of the pillar's head; west, with the house's own panel; south, with the Reader and the beds; east
	k.wall("n.tar", V(NICHE, -HALF), V(HALF, -HALF), 0.9, 0.0, H, [{"s": DOOR - NICHE, "w": 1.6, "h": 2.6, "nosill": true}], o)
	k.wall("n.tar", V(NICHE, -HALF), V(NICHE, NICHE), 0.3, 0.0, H, [], o)
	k.wall("n.tar", V(-HALF, NICHE), V(NICHE, NICHE), 0.3, 0.0, H, [], o)
	k.wall("n.tar", V(-HALF, NICHE), V(-HALF, HALF), 0.5, 0.0, H, [{"s": float(d2["c"]) - NICHE, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	k.wall("n.tar", V(-HALF, HALF), V(HALF, HALF), 0.5, 0.0, H, [{"s": HALF - 4.25, "w": 4.6, "h": 2.9, "fill": "n.tar", "fill_d": 1.25, "shut": true, "nosill": true}, {"s": HALF, "w": 2.6, "h": 3.9, "shut": true, "nosill": true},
		{"s": HALF + 4.25, "w": 4.6, "h": 2.9, "fill": "n.tar", "fill_d": 1.25, "shut": true, "nosill": true}], o)
	k.wall("n.tar", V(HALF, -HALF), V(HALF, HALF), 0.5, 0.0, H, [], o)


static func _ceiling(k: Kit) -> void:
	var rm := 2.62      # the long coffer over the table: half its width, its ends
	var za := -7.3
	var zb := 4.7
	for q: PackedVector2Array in [rect(-HALF, zb, HALF, HALF), rect(-HALF, -HALF, HALF, za), rect(-HALF, za, -rm, zb), rect(rm, za, 8.25, zb), rect(10.05, za, HALF, zb), rect(8.25, za, 10.05, TOP - 0.02), rect(8.25, -0.45, 10.05, zb)]:
		k.flat("n.plank", q, H, false)
	# three steps of it, black and gilt, each lit from the one before
	var steps: Array = [[rm, za, zb, H], [rm - 0.36, za + 0.36, zb - 0.36, H + 0.17], [rm - 0.72, za + 0.72, zb - 0.72, H + 0.34], [rm - 1.10, za + 1.10, zb - 1.10, H + 0.49]]
	for j in 3:
		var a: Array = steps[j]
		var b: Array = steps[j + 1]
		var y0: float = a[3]
		var y1: float = b[3]
		for s: float in [-1.0, 1.0]:
			k.panel("k.saffron", W(s * float(a[0]), y0, float(a[1]) if s < 0.0 else float(a[2])), W(s * float(a[0]), y0, float(a[2]) if s < 0.0 else float(a[1])), W(s * float(a[0]), y1, float(a[2]) if s < 0.0 else float(a[1])), W(s * float(a[0]), y1, float(a[1]) if s < 0.0 else float(a[2])), W(-s, 0, 0))
			var zz: float = a[1] if s < 0.0 else a[2]
			k.panel("k.saffron", W(-s * float(a[0]), y0, zz), W(s * float(a[0]), y0, zz), W(s * float(a[0]), y1, zz), W(-s * float(a[0]), y1, zz), W(0, 0, -s))
		k.band("n.mgilt" if j != 1 else "n.lac", rect(-float(a[0]), a[1], a[0], a[2]), rect(-float(b[0]), b[1], b[0], b[2]), y1, false)
		var e := PackedVector2Array([V(-float(a[0]), a[1]), V(-float(a[0]), a[2]), V(float(a[0]), a[2]), V(a[0], a[1])])
		k.sweep("n.giltb", e, PackedVector2Array([V(0.0, -0.04), V(0.03, -0.03), V(0.03, 0.055), V(0.0, 0.075), V(-0.045, 0.055), V(-0.045, 0.0), V(0.0, -0.04)]), y0, {"closed": true})
	var last: Array = steps[3]
	k.flat("n.lac", rect(-float(last[0]), last[1], last[0], last[2]), float(last[3]) + 0.001, false)
	for zz: float in [-4.4, -1.3, 1.8]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, float(last[3]) - 0.03, zz)))
		O.wheel(k, 0.62, {"thick": 0.03, "beads": false, "sword": false})
		k.pop()
	# beams, and six columns in saffron
	for x: float in [-COLX, COLX]:
		O.beam(k, V(x, -HALF), V(x, HALF), H - 0.012, 0.50, 0.46, {"hue": "saffron", "bay": 2.14})
	for zz: float in [-HALF + 0.24, HALF - 0.24]:
		k.bx("n.lac", -HALF, H - 0.42, zz - 0.24, HALF, H, zz + 0.24, 0.012, "ew")
	for x: float in [-1.0, 1.0]:
		var n := 6
		for j in n:      # (the bays beside it: joists of plain wood)
			var zz := -9.4 + 18.8 * j / (n - 1)
			k.bx("n.beam", minf(x * (COLX + 0.23), x * HALF), H - 0.20, zz - 0.09, maxf(x * (COLX + 0.23), x * HALF) if x < 0.0 or absf(zz + 3.0) > 3.6 else 8.20, H, zz + 0.09, 0.010, "t")
	var col := O.column(k, H - 0.52, 0.27, {"a": "tab.saffron", "b": "tab.black", "collar": "col.saffron", "span": 1.9})
	for x: float in [-COLX, COLX]:
		for zz: float in COLZ:
			k.put(col, k.at(W(x, 0, zz)))
			k.sol_cyl(W(x, 0, zz), 0.38, 5.0)


# ------------------------------------------------------------------ the books
## one end of a book: loose leaves between two boards, in a cloth, with a strap and a tongue that says which (its face at z, looking to +z)
static func _end(p: Kit, x0: float, y0: float, x1: float, y1: float, z: float, kind: int) -> void:
	var e := 0.013
	var key: String = ["c.saffron", "c.black", "n.pale", "c.sack"][kind]
	if kind == 2:      # (no cloth: boards, and the leaves' edges between them)
		p.bx("n.lac", x0, y0, z - 0.16, x1, y0 + 0.016, z, 0.0, "nb")
		p.bx("n.lac", x0, y1 - 0.016, z - 0.16, x1, y1, z, 0.0, "nb")
		p.bx("n.pale", x0 + 0.008, y0 + 0.016, z - 0.14, x1 - 0.008, y1 - 0.016, z - 0.010, 0.0, "ntb")
	else:
		p.quad(key, W(x0 + e, y0 + e, z), W(x1 - e, y0 + e, z), W(x1 - e, y1 - e, z), W(x0 + e, y1 - e, z), Vector3.BACK)
		p.quad(key, W(x0, y1, z - 0.15), W(x0 + e, y1 - e, z), W(x1 - e, y1 - e, z), W(x1, y1, z - 0.15), W(0, 0.9, 0.4).normalized())
		p.quad(key, W(x0, y0, z - 0.15), W(x1, y0, z - 0.15), W(x1 - e, y0 + e, z), W(x0 + e, y0 + e, z), W(0, -0.9, 0.4).normalized())
		p.quad(key, W(x0, y0, z - 0.15), W(x0 + e, y0 + e, z), W(x0 + e, y1 - e, z), W(x0, y1, z - 0.15), W(-0.9, 0, 0.4).normalized())
		p.quad(key, W(x1, y0, z - 0.15), W(x1, y1, z - 0.15), W(x1 - e, y1 - e, z), W(x1 - e, y0 + e, z), W(0.9, 0, 0.4).normalized())
	var c := (x0 + x1) * 0.5
	p.quad("n.ropek" if kind != 1 else "n.rope", W(c - 0.045, y0 + e, z + 0.0015), W(c - 0.034, y0 + e, z + 0.0015), W(c - 0.034, y1 - e, z + 0.0015), W(c - 0.045, y1 - e, z + 0.0015), Vector3.BACK)
	if kind != 2:
		p.quad("n.bone" if kind == 0 else "c.saffron", W(c + 0.020, y0 - 0.028, z + 0.006), W(c + 0.062, y0 - 0.028, z + 0.006), W(c + 0.062, y1 - 0.030, z + 0.003), W(c + 0.020, y1 - 0.030, z + 0.003), Vector3.BACK)


## a hole in the wall of books, 0.62 wide and 0.325 high, its foot in the middle of its front edge's back: eight ways to be full
static func _hole(k: Kit, v: int) -> String:
	var nm := "pecha2_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var rows: Array = [
		[[-0.30, 0.0, -0.010, 0.118, 0], [0.005, 0.0, 0.295, 0.124, 0], [-0.295, 0.124, -0.005, 0.252, 0], [0.010, 0.128, 0.300, 0.246, 0]],
		[[-0.30, 0.0, -0.015, 0.140, 0], [0.000, 0.0, 0.300, 0.112, 1], [0.005, 0.114, 0.290, 0.236, 0], [-0.29, 0.142, -0.02, 0.262, 0]],
		[[-0.30, 0.0, -0.005, 0.120, 0], [0.010, 0.0, 0.300, 0.150, 0], [-0.29, 0.122, 0.0, 0.250, 3], [0.015, 0.152, 0.295, 0.262, 0]],
		[[-0.30, 0.0, 0.000, 0.090, 2], [0.012, 0.0, 0.300, 0.122, 0], [-0.295, 0.092, -0.01, 0.178, 2], [0.012, 0.124, 0.292, 0.250, 0], [-0.30, 0.180, -0.005, 0.258, 2]],
		[[-0.30, 0.0, -0.010, 0.126, 0], [-0.295, 0.128, -0.015, 0.244, 0], [0.010, 0.0, 0.300, 0.118, 3]],
		[[-0.30, 0.0, 0.0, 0.130, 1], [0.008, 0.0, 0.300, 0.128, 0], [0.012, 0.130, 0.296, 0.258, 0], [-0.292, 0.132, -0.004, 0.250, 0]],
		[[0.004, 0.0, 0.296, 0.120, 0]],
		[[-0.28, 0.0, 0.012, 0.128, 0], [-0.274, 0.130, 0.018, 0.246, 0]],
	]
	var j := 0
	for q: Array in rows[v]:
		_end(p, q[0], q[1], q[2], q[3], 0.345 + 0.022 * sin(j * 2.7 + v * 1.9), q[4])
		j += 1
	return nm


## a wall of them along the kit's x from 0 to L, its back on z 0, looking to +z. cut: [x0, x1, y0, y1] where there is none. ladder: where one leans
static func _stacks(k: Kit, xf: Transform3D, L: float, seed: int, cut: Array = [], o := {}) -> void:
	k.push(xf)
	var n := maxi(1, int(roundf(L / 0.67)))
	var w := L / n
	var rows := 14
	var y0 := 0.30
	var h := 0.353
	var D := 0.40
	var has: Array = []
	for c in n:
		var col: Array = []
		for r in rows:
			var x := w * (c + 0.5)
			var y := y0 + h * (r + 0.5)
			var ok := true
			for q: Array in cut:
				if x > float(q[0]) - 0.1 and x < float(q[1]) + 0.1 and y > float(q[2]) and y < float(q[3]) + 0.12:
					ok = false
			col.append(ok)
		has.append(col)
	var at := func(c: int, r: int) -> bool: return c >= 0 and c < n and r >= 0 and r < rows and bool(has[c][r])
	for c in n + 1:      # uprights
		var r := 0
		while r < rows:
			if not (at.call(c - 1, r) or at.call(c, r)):
				r += 1
				continue
			var a := r
			while r < rows and (at.call(c - 1, r) or at.call(c, r)):
				r += 1
			k.bx("n.lac", w * c - 0.016, y0 + h * a, 0.0, w * c + 0.016, y0 + h * r, D, 0.0, "nb")
	for r in rows + 1:      # boards
		var c := 0
		while c < n:
			if not (at.call(c, r - 1) or at.call(c, r)):
				c += 1
				continue
			var a := c
			while c < n and (at.call(c, r - 1) or at.call(c, r)):
				c += 1
			k.bx("n.lac", w * a, y0 + h * r - 0.011, 0.0, w * c, y0 + h * r + 0.011, D - 0.006, 0.0, "nt" if r > 6 else ("nb" if r < 3 else "n"))      # (over one's head one sees them from below)
	for c in n:
		for r in rows:
			if not bool(has[c][r]):
				continue
			var v := int(P.h1(c * 37 + r * 11, seed) * 6.0)
			var g := P.h1(c * 13 + r * 71, seed + 5)
			if g > 0.955:
				v = 6
			elif g > 0.90:
				v = 7
			elif g > 0.88 and r < 8:
				continue
			k.put(_hole(k, v), k.at(W(w * (c + 0.5), y0 + h * r + 0.012, 0.0)))
	# a plinth of cupboards, and a cornice with a valance
	var runs: Array = [V(0.0, L)]
	for q: Array in cut:
		if float(q[2]) > 0.2:
			continue
		var next: Array = []
		for r2: Vector2 in runs:
			if float(q[1]) <= r2.x or float(q[0]) >= r2.y:
				next.append(r2)
				continue
			if float(q[0]) - r2.x > 0.1:
				next.append(V(r2.x, q[0]))
			if r2.y - float(q[1]) > 0.1:
				next.append(V(q[1], r2.y))
		runs = next
	for r2: Vector2 in runs:
		k.bx("n.lac", r2.x, 0.0, 0.0, r2.y, y0, D + 0.03, 0.010, "nb")
		k.bx("n.giltb", r2.x, y0 - 0.035, 0.0, r2.y, y0 - 0.022, D + 0.034, 0.0, "nb")
		k.sol_box(r2.x, 0.0, 0.0, r2.y, 2.4, D)
	k.bx("n.lac", 0.0, H - 0.17, 0.0, L, H, D + 0.06, 0.014, "nt")
	k.bx("n.giltb", 0.0, H - 0.18, 0.0, L, H - 0.165, D + 0.03, 0.0, "n")
	if o.has("ladder"):
		var x: float = o["ladder"]
		k.tube("n.iron", PackedVector3Array([W(0.1, 3.72, D + 0.05), W(L - 0.1, 3.72, D + 0.05)]), 0.016, 7)
		for s: float in [-0.21, 0.21]:
			k.tube("n.beam", PackedVector3Array([W(x + s, 0.0, D + 0.86), W(x + s, 3.95, D + 0.06)]), 0.026, 7, true)
			k.lathe_z("n.iron", W(x + s, 0.05, D + 0.84), 0.05, 0.03, 14)
		for j in 11:
			var t := (j + 0.8) / 12.0
			k.tube("n.beam", PackedVector3Array([W(x - 0.21, 3.95 * t, lerpf(D + 0.86, D + 0.06, t)), W(x + 0.21, 3.95 * t, lerpf(D + 0.86, D + 0.06, t))]), 0.016, 6)
		k.sol_box(x - 0.24, 0.0, D + 0.40, x + 0.24, 1.9, D + 0.90)
	k.pop()


static func _shelves(k: Kit) -> void:
	var c2: float = Way.door(2)["c"]
	# west: along its x from the south end to the north
	_stacks(k, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF - 0.42)), HALF - 0.42 - NICHE, 3, [[HALF - 0.42 - c2 - 0.50, HALF - 0.42 - c2 + 0.50, 0.0, 2.15]], {"ladder": 6.6})
	# the pillar's block, its two sides
	_stacks(k, Transform3D(Basis.IDENTITY, W(-HALF + 0.42, 0, NICHE)), HALF - 0.42 + NICHE + 0.42, 17)
	k.quad("n.lac", W(NICHE + 0.445, 0.0, NICHE - 0.004), W(NICHE - 0.02, 0.0, NICHE - 0.004), W(NICHE - 0.02, H, NICHE - 0.004), W(NICHE + 0.445, H, NICHE - 0.004), Vector3.FORWARD)
	k.quad("n.lac", W(NICHE - 0.02, 0.0, NICHE + 0.004), W(NICHE + 0.445, 0.0, NICHE + 0.004), W(NICHE + 0.445, H, NICHE + 0.004), W(NICHE - 0.02, H, NICHE + 0.004), Vector3.BACK)      # (its last board stands out past the corner: this is its back)
	# north
	_stacks(k, Transform3D(Basis.IDENTITY, W(DOOR + 0.98, 0, -HALF)), 7.0, 29, [], {"ladder": 4.1})
	_stacks(k, Transform3D(Basis.IDENTITY, W(3.3, 0, -HALF)), HALF - 3.3 - 0.42, 31)
	# east: beside the stair's two ends
	_stacks(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, -HALF)), HALF - 6.1, 41)
	_stacks(k, Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, 6.9)), HALF - 6.9 - 0.42, 43)
	# south: over the beds and round the Reader
	_stacks(k, Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), 2.0 * HALF, 53, [[HALF - 6.62, HALF - 1.88, 0.0, 2.98], [HALF - 1.55, HALF + 1.55, 0.0, 4.55], [HALF + 1.88, HALF + 6.62, 0.0, 2.98]])


# ------------------------------------------------------------------ the way in: a passage with a bend in it
static func _entry(z: Node3D, k: Kit) -> void:
	# from the bridge (x -8.6..-7.0) a little lobby lies in the wall's thickness, and from its other end one comes into the room
	var y1 := 2.75
	var o := {"at": V(-7.4, -12.35), "revkey": "n.tar"}
	k.flat("f.boardk", rect(-8.65, -13.85, -6.95, -13.0), 0.0)
	k.flat("f.boardk", rect(-8.65, -13.1, -5.5, -11.55), 0.0005)
	k.flat("f.boardk", rect(-7.25, -11.6, -5.55, -10.6), 0.0)
	k.sol_floor(rect(-8.8, -14.0, -5.4, -11.5), 0.0, 0.4)      # (as far as the boards go and no farther: one slab under all of it stood in the hollow pillar, at the height of a head)
	k.sol_floor(rect(-7.35, -11.6, -5.4, -10.5), 0.0, 0.4)
	k.wall("n.wall", V(-8.75, -13.1), V(-5.6, -13.1), 0.72, 0.0, y1 + 0.1, [{"s": 0.95, "w": 1.6, "h": 2.6, "nosill": true}], o)      # (begun where the lobby begins, its opening ran out over its end, and had no west jamb)
	k.quad("n.wall", W(-8.60, 0.0, -13.1), W(-8.55, 0.0, -13.1), W(-8.55, y1 + 0.1, -13.1), W(-8.60, y1 + 0.1, -13.1), Vector3.FORWARD)
	k.wall("n.wall", V(-8.55, -13.1), V(-8.55, -11.6), 0.3, 0.0, y1 + 0.1, [], o)
	k.wall("n.wall", V(-5.6, -13.1), V(-5.6, -11.6), 0.3, 0.0, y1 + 0.1, [], o)
	k.wall("n.wall", V(-8.55, -11.6), V(-5.6, -11.6), 0.02, 0.0, y1 + 0.1, [{"s": 2.15, "w": 1.6, "h": 2.6, "nosill": true}], o)
	k.flat("n.plank", rect(-8.6, -13.15, -5.55, -11.55), y1, false)
	for x: float in [-7.9, -6.3]:
		k.bx("n.beam", x - 0.09, y1 - 0.20, -13.1, x + 0.09, y1, -11.6, 0.012, "t")
	# a bench for whoever has to wait, the house's cloaks, one lamp on a shelf; and a line of small feet painted on the floor, going the wrong way
	k.sb("n.lac", -8.50, 0.36, -12.95, -8.10, 0.42, -11.75, 0.010)
	for zz: float in [-12.8, -11.9]:
		k.bx("n.lac", -8.48, 0.0, zz - 0.04, -8.14, 0.36, zz + 0.04, 0.006, "b")
	k.bx("n.plank", -6.65, 1.235, -13.1, -5.75, 1.262, -12.84, 0.005, "n")
	k.put(P.cloak(k, 1, "c.black"), k.at(W(-5.62, 1.78, -12.35), -PI * 0.5))
	O.light_butter(k, W(-6.15, 1.262, -12.96), 0.0, 1.3)
	z.call("omni", W(-6.15, 1.70, -12.72), WARM, 1.25, 4.4, {"shadow": true, "fog": 0.2, "spec": 0.3, "att": 1.0})
	# its doors: the wind's, and the room's
	P.gates(z, "Bridge", Transform3D(Basis(Vector3.UP, PI), W(-7.8, 0, -13.62)), 1.58, 2.58, {"hue": "saffron", "near": 2.2, "sound": 0.7})
	# a frame of black steps round the way into the room, and over it the sign
	k.push(k.at(W(DOOR, 0, -HALF)))
	O.frame(k, 1.6, 2.6, {"hue": "saffron", "y": 0.0, "hood": false, "cloth": false})
	var m: RefCounted = z.get("mats")
	k.panel(BnMats.sign(m, "library", V(1.30, 0.34), "wood"), W(-0.65, 3.20, 0.07), W(0.65, 3.20, 0.07), W(0.65, 3.54, 0.07), W(-0.65, 3.54, 0.07), Vector3.BACK)
	k.bx("n.lac", -0.75, 3.12, 0.0, 0.75, 3.62, 0.062, 0.012, "n")
	k.pop()


# ------------------------------------------------------------------ the long table
static func _table(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.bx("n.lac", -TX, TY - 0.055, TZ[0], TX, TY, TZ[1], 0.012, "")
	k.bx("n.giltb", -TX - 0.002, TY - 0.036, float(TZ[0]) - 0.002, TX + 0.002, TY - 0.026, float(TZ[1]) + 0.002, 0.0, "tb")
	for j in 6:
		var zz := lerpf(float(TZ[0]) + 0.25, float(TZ[1]) - 0.25, j / 5.0)
		k.bx("n.lac", -TX + 0.06, 0.0, zz - 0.06, TX - 0.06, TY - 0.055, zz + 0.06, 0.012, "b")
	k.sol_box(-TX, 0.0, TZ[0], TX, TY + 0.06, TZ[1])
	# eight places: a seat, a slope or a sheet, and each man's own tools; the ninth at the north end has only the seat, and it is new
	for j in 8:
		var s := -1.0 if j < 4 else 1.0
		var zz := -5.1 + 2.6 * (j % 4)
		k.put(P.seat(k, "c.black"), k.at(W(s * 1.32, 0, zz), -s * PI * 0.5))
		k.sol_box(s * 1.32 - 0.24, 0.0, zz - 0.24, s * 1.32 + 0.24, 0.10, zz + 0.24)
		k.push(k.at(W(s * TX, TY, zz), s * PI * 0.5))      # (his own axes: he looks to -z, the table's edge at z 0)
		_place(k, m, j)
		k.pop()
	k.put(P.seat(k, "c.saffron"), k.at(W(0, 0, float(TZ[0]) - 0.55)))
	k.push(k.at(W(0, TY, TZ[0]), PI))
	k.panel(BnMats.page(m, "blank2", V(0.30, 0.42), 0, 5.0, {}), W(-0.15, 0.003, -0.08), W(0.15, 0.003, -0.08), W(0.15, 0.003, -0.50), W(-0.15, 0.003, -0.50), Vector3.UP)
	k.pop()


## what lies before the j-th of them (the kit stands at the table's edge, he looks to -z)
static func _place(k: Kit, m: RefCounted, j: int) -> void:
	var sheet := func(name: String, w: float, h: float, x: float, zz: float, yaw: float, lines: int, sd: float, o := {}, y := 0.003) -> void:
		k.push(k.at(W(x, y, zz), yaw))
		k.panel(BnMats.page(m, name, V(w, h), lines, sd, o), W(-w * 0.5, 0, h * 0.5), W(w * 0.5, 0, h * 0.5), W(w * 0.5, 0, -h * 0.5), W(-w * 0.5, 0, -h * 0.5), Vector3.UP)
		k.pop()
	# an ink-stone, a pot of brushes, a pad for the wrist: everybody has those
	k.bx("n.bas", 0.42, 0.0, -0.34, 0.54, 0.024, -0.18, 0.006, "b")
	k.bx("obs", 0.435, 0.024, -0.32, 0.525, 0.0245, -0.21, 0.0, "nsewb")
	k.lathe_at("n.brz" if j % 2 == 0 else "n.pale", V(0.60, -0.42), PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.038, 0.05), V(0.034, 0.10), V(0.030, 0.10), V(0.032, 0.04), V(0.0, 0.01)]), 14)
	for e in 5:
		var a := e * 1.3 + j
		k.tube("n.pale" if e % 2 else "n.lac", PackedVector3Array([W(0.60, 0.03, -0.42), W(0.60 + 0.035 * cos(a), 0.19 + 0.02 * e, -0.42 + 0.035 * sin(a))]), 0.0036, 5, true)
	match j:
		0:      # capitals: a gilt initial to a sheet
			for e in 3:
				sheet.call("cap%d" % e, 0.24, 0.33, -0.28 + 0.28 * e, -0.32 - 0.02 * e, 0.06 * sin(e * 2.0), 3, 11.0 + e, {})
				k.lathe_at("n.gilt", V(-0.33 + 0.28 * e, -0.43 - 0.02 * e), PackedVector2Array([V(0.030, 0.0045), V(0.0, 0.0050)]), 12)
			k.lathe_at("n.gilt", V(-0.52, -0.25), PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.040, 0.018), V(0.030, 0.014), V(0.0, 0.010)]), 14)
		1:      # paper: a pile of new, a pile of old, a knife
			for e in 9:
				sheet.call("old%d" % (e % 3), 0.30, 0.42, -0.30 + 0.006 * sin(e * 3.0), -0.34, 0.05 * sin(e * 1.7), 9, 31.0 + e % 3, {}, 0.003 + 0.0032 * e)
			for e in 12:
				sheet.call("blank2", 0.30, 0.42, 0.10 + 0.004 * sin(e * 2.0), -0.34, 0.025 * sin(e * 2.3), 0, 5.0, {}, 0.003 + 0.0030 * e)
			k.bx("n.blade2", -0.10, 0.004, -0.13, 0.05, 0.0065, -0.112, 0.0)
			k.bx("n.lac", 0.05, 0.002, -0.133, 0.16, 0.014, -0.109, 0.004)
		2:      # folds: a letter that has been carried in a shoe
			sheet.call("fold", 0.34, 0.26, -0.12, -0.30, 0.12, 8, 41.0, {})
			for e in 4:
				k.push(k.at(W(-0.42 + 0.05 * e, 0.001, -0.52 + 0.03 * e), 0.3 * e))
				k.bx("n.pale", -0.055, 0.0, -0.035, 0.055, 0.010, 0.035, 0.002, "b")
				k.pop()
			k.bx("n.bone", 0.12, 0.0, -0.20, 0.30, 0.010, -0.17, 0.004)
		3:      # a seal being cut, under a lens on a stalk
			k.bx("n.beam", -0.20, 0.0, -0.42, 0.06, 0.05, -0.20, 0.006, "b")
			k.lathe_at("n.ox", V(-0.07, -0.31), PackedVector2Array([V(0.0, 0.05), V(0.028, 0.05), V(0.028, 0.085), V(0.0, 0.085)]), 16)
			k.tube("n.brz", PackedVector3Array([W(-0.30, 0.0, -0.40), W(-0.30, 0.24, -0.40), W(-0.08, 0.26, -0.31)]), 0.005, 6)
			k.lathe_at("n.brz", V(-0.07, -0.31), PackedVector2Array([V(0.050, 0.252), V(0.056, 0.252), V(0.056, 0.264), V(0.050, 0.264)]), 20)
			for e in 5:
				k.tube("n.iron", PackedVector3Array([W(0.14 + 0.03 * e, 0.006, -0.40), W(0.14 + 0.03 * e, 0.006, -0.24)]), 0.004, 5, true)
			sheet.call("rub", 0.20, 0.20, 0.24, -0.62, 0.1, 2, 51.0, {})
		4:      # hesitations: the same line, forty times, from firm to doubtful
			sheet.call("hes", 0.34, 0.46, -0.10, -0.32, -0.05, 14, 61.0, {})
			sheet.call("hes2", 0.34, 0.46, -0.46, -0.36, 0.10, 14, 62.0, {})
		5:      # the Sultan's name
			sheet.call("forty", 0.50, 0.44, -0.02, -0.34, 0.02, 10, 71.0, {})
		6:      # maps of roads that are nearly right
			sheet.call("map2", 0.62, 0.46, -0.10, -0.34, 0.04, 0, 81.0, {})
			for e in 4:
				k.tube("n.ox", PackedVector3Array([W(-0.36 + 0.15 * e, 0.0055, -0.18), W(-0.32 + 0.14 * e, 0.0055, -0.30 - 0.03 * e), W(-0.22 + 0.12 * e, 0.0055, -0.50)]), 0.0022, 4)
			k.push(k.at(W(0.26, 0.0, -0.58), 0.5))
			for e: float in [-0.12, 0.12]:
				k.push(Transform3D(Basis(Vector3.UP, e), Vector3.ZERO))
				k.tube("n.brz", PackedVector3Array([W(0, 0.006, 0), W(0, 0.006, 0.17)]), 0.003, 5, true)
				k.pop()
			k.pop()
		7:      # a page of scripture with one word scraped out
			sheet.call("song2", 0.52, 0.22, -0.06, -0.30, 0.0, 6, 91.0, {})
			sheet.call("song3", 0.52, 0.22, -0.10, -0.56, -0.06, 6, 92.0, {})
			k.bx("n.lime", 0.06, 0.0045, -0.305, 0.13, 0.0052, -0.285, 0.0, "nsewb")
			k.bx("n.blade2", 0.20, 0.004, -0.20, 0.33, 0.0066, -0.18, 0.0)


# ------------------------------------------------------------------ the lamp, the length of it
static func _lamp(k: Kit) -> void:
	var z0 := float(TZ[0]) + 0.30
	var z1 := float(TZ[1]) - 0.30
	var p := k.part("trough2", 0.0)
	k.shadeless("trough2")
	# a black roof over a tray of wicks; paper under it, so that the flames do not show
	var prof := PackedVector2Array([V(-0.40, LAMP), V(-0.42, LAMP + 0.02), V(-0.42, LAMP + 0.07), V(-0.10, LAMP + 0.27), V(-0.06, LAMP + 0.33), V(0.06, LAMP + 0.33), V(0.10, LAMP + 0.27), V(0.42, LAMP + 0.07), V(0.42, LAMP + 0.02), V(0.40, LAMP)])
	for j in prof.size() - 1:
		var a := prof[j]
		var b := prof[j + 1]
		var n := V(b.y - a.y, a.x - b.x).normalized()
		if n.dot((a + b) * 0.5 - V(0, LAMP + 0.05)) < 0.0:
			n = -n
		p.quad("n.lac", W(a.x, a.y, z0), W(a.x, a.y, z1), W(b.x, b.y, z1), W(b.x, b.y, z0), W(n.x, n.y, 0))
	for q: Array in [[z0, -1.0], [z1, 1.0]]:
		p.face("n.lac", _lift(prof, q[0]), W(0, 0, q[1]))
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if float(q[1]) > 0.0 else PI), W(0, LAMP + 0.115, float(q[0]) + float(q[1]) * 0.004)))
		p.lathe_z("n.gilt", Vector3.ZERO, 0.075, 0.012, 20)
		p.lathe_z("n.lac", W(0, 0, 0.006), 0.050, 0.012, 20)
		p.lathe_z("n.gilt", W(0, 0, 0.012), 0.018, 0.012, 12)
		p.pop()
	p.quad("p.oil", W(-0.34, LAMP + 0.012, z1), W(0.34, LAMP + 0.012, z1), W(0.34, LAMP + 0.012, z0), W(-0.34, LAMP + 0.012, z0), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		p.bx("n.giltb", minf(s * 0.34, s * 0.40), LAMP - 0.006, z0, maxf(s * 0.34, s * 0.40), LAMP + 0.012, z1, 0.004, "t")
		p.bx("n.giltb", minf(s * 0.415, s * 0.427), LAMP + 0.030, z0 - 0.004, maxf(s * 0.415, s * 0.427), LAMP + 0.044, z1 + 0.004, 0.0, "")
	var n2 := 9
	for j in n2:      # battens under the paper, and over the ridge iron saddles with the chains
		var zz := lerpf(z0 + 0.1, z1 - 0.1, j / float(n2 - 1))
		p.bx("n.lac", -0.36, LAMP - 0.004, zz - 0.012, 0.36, LAMP + 0.011, zz + 0.012, 0.0, "t")
		if j % 2 == 0:
			p.bx("n.iron", -0.07, LAMP + 0.32, zz - 0.03, 0.07, LAMP + 0.35, zz + 0.03, 0.004, "b")
			for s: float in [-1.0, 1.0]:
				p.tube("n.iron", PackedVector3Array([W(s * 0.05, LAMP + 0.34, zz), W(s * 0.42, H + 0.30, zz)]), 0.007, 5)
	k.put("trough2", Transform3D.IDENTITY)


static func _lift(p: PackedVector2Array, z: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q: Vector2 in p:
		out.append(W(q.x, q.y, z))
	return out


# ------------------------------------------------------------------ the book-wheel
static func _wheel(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	# two cheeks on a sledge
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(s * 0.86, 0, WHEEL.z)))
		O.slab(k, "n.lac", PackedVector2Array([V(-0.78, 0.0), V(0.78, 0.0), V(0.70, 0.12), V(0.16, 0.40), V(0.13, 1.30), V(0.20, 1.46), V(0.0, 1.62), V(-0.20, 1.46), V(-0.13, 1.30), V(-0.16, 0.40), V(-0.70, 0.12)]), -0.045, 0.045)
		k.lathe_z("n.gilt", W(0, WHEEL.y, s * 0.045 - (0.0 if s > 0.0 else 0.02)), 0.10, 0.02, 20)
		k.pop()
		k.sol_box(s * 0.86 - 0.06, 0.0, WHEEL.z - 0.7, s * 0.86 + 0.06, 1.6, WHEEL.z + 0.7)
	k.sb("n.lac", -0.90, 0.0, WHEEL.z - 0.17, 0.90, 0.17, WHEEL.z + 0.17, 0.012, "b")
	k.sol_box(-0.8, 0.0, WHEEL.z - WR - 0.16, 0.8, 2.2, WHEEL.z + WR + 0.1)
	# the wheel itself: two rims of eight spokes and an axle
	var w := Kit.new()
	for s: float in [-1.0, 1.0]:
		w.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(s * 0.70, 0, 0)))
		O.wheel(w, WR, {"thick": 0.05, "beads": false, "sword": false})
		w.pop()
	w.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(0.88, 0, 0)))
	w.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.045, 1.76), V(0.0, 1.76)]), 14)
	w.pop()
	var body: Node3D = z.call("mover", "BookWheel", w, Transform3D(Basis.IDENTITY, WHEEL))
	# eight desks that stay level, each with a book open on it
	var desks: Array = []
	for j in 8:
		var q := Kit.new()
		var tilt := Transform3D(Basis(Vector3.RIGHT, 0.62), W(0, -0.05, 0.02))      # (the reader stands to the north: the slope looks to -z)
		q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * tilt)
		q.bx("n.lac", -0.64, -0.018, -0.19, 0.64, 0.0, 0.19, 0.005)
		q.bx("n.lac", -0.64, 0.0, 0.17, 0.64, 0.035, 0.19, 0.004, "b")
		q.bx("n.giltb", -0.60, 0.0, -0.186, 0.60, 0.0015, -0.180, 0.0, "nsewb")
		q.push(k.at(W(0, 0.0, -0.01)))
		R.open_book(q, 0.56, 0.31, BnMats.page(m, "life%d" % j, V(0.27, 0.31), 11, 200.0 + j, {}), BnMats.page(m, "lifr%d" % j, V(0.27, 0.31), 9, 220.0 + j, {}), "l." + str(LIVES[j][0]), 0.030)
		q.pop()
		q.bx("c." + str(LIVES[j][0]), -0.012, 0.028, 0.10, 0.012, 0.030, 0.24, 0.0)      # (a ribbon)
		q.pop()
		desks.append(z.call("mover", "Desk2_%d" % j, q, Transform3D.IDENTITY))
	var st := {"a": 0.0, "to": 0.0, "n": 0}
	var lay := func() -> void:
		var a: float = st["a"]
		body.transform = Transform3D(Basis(Vector3.RIGHT, a), WHEEL)
		for j in 8:
			var b := a + PI * 0.5 + TAU * j / 8.0 - 0.42      # (0: straight up; the reader's is a little on his side of the top)
			(desks[j] as Node3D).transform = Transform3D(Basis.IDENTITY, WHEEL + W(0, sin(b), -cos(b)) * Vector3(1, 1, -1) * (WR - 0.20))
	lay.call()
	z.call("tick", func(dt: float) -> void:
		if is_equal_approx(float(st["a"]), float(st["to"])):
			return
		st["a"] = move_toward(float(st["a"]), float(st["to"]), dt * maxf(0.12, minf(1.1, absf(float(st["to"]) - float(st["a"])) * 2.2)))
		lay.call())
	var front := func() -> int:
		# the desk that is nearest to the reader's eye: up and to the north
		var best := 0
		var d := -9.0
		for j in 8:
			var p := (desks[j] as Node3D).position - WHEEL
			var v := p.y * 0.80 - p.z * 0.60
			if v > d:
				d = v
				best = j
		return best
	z.call("use", WHEEL + W(0.0, 0.10, -WR - 0.05), "Turn the book-wheel", func(_c: Dictionary) -> bool:
		st["to"] = float(st["to"]) + TAU / 8.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "wheel", z.transform * WHEEL, 0.7)
		if int(st["n"]) == 8:
			host.call("give", "glass", 1)
			host.call("toast", "Once round", "Something in the foot of it clicks, and a drawer comes out as long as a finger. There is a reading glass in it.\n\nWhoever turns it all the way round, against the hand, is supposed to have learnt to look.", 8.0)
		return true, {"kind": "use", "reach": 2.0, "id": "wheel2", "box": [-0.75, 0.45, WHEEL.z - WR - 0.05, 0.75, 1.55, WHEEL.z - 0.35]})
	z.call("use", WHEEL + W(0.0, WR * 0.72, -WR * 0.55), "Read what has come up", func(_c: Dictionary) -> bool:
		var q: Array = LIVES[front.call()]
		(host.get("touch").get("rd") as Object).call("read", {"title": q[1], "pages": [q[2]], "note": q[3], "hand": false})
		return true, {"kind": "read", "reach": 2.1, "id": "lives", "box": [-0.66, 1.66, WHEEL.z - WR, 0.66, 2.46, WHEEL.z + 0.2]})
	k.put(P.seat(k, "c.black"), k.at(W(1.35, 0, 5.25), 0.5))


# ------------------------------------------------------------------ the Reader
static func _shrine(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.push(k.at(W(0, 0, HALF), PI))
	O.niche(k, 2.6, 3.9, 1.20, {"back": "l.saffron", "side": "n.lac", "steps": 5, "rise": 1.0})
	k.sb("n.bas", -1.30, 0.0, -1.20, 1.30, 0.28, 0.42, 0.02, "nb")
	k.push(k.at(W(0, 0.28, -0.22)))
	k.sb("n.lac", -0.92, 0.0, -0.30, 0.92, 0.72, 0.30, 0.012, "b")
	k.bx("n.giltb", -0.95, 0.72, -0.33, 0.95, 0.755, 0.33, 0.005)
	O.valance(k, "c.saffron", -0.92, 0.92, 0.71, 0.36, 0.315)
	k.pop()
	# the book that has never been opened, with a chain round it
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.10), W(0, 1.035, 0.02)))
	k.bx("n.hide", -0.36, 0.0, -0.13, 0.36, 0.13, 0.13, 0.014, "b")
	for x: float in [-0.355, 0.32]:
		k.bx("n.gilt", x, -0.002, -0.135, x + 0.035, 0.134, 0.135, 0.003, "b")
	k.tube("n.iron", PackedVector3Array([W(-0.12, 0.138, -0.14), W(0.06, 0.140, 0.0), W(-0.10, 0.138, 0.14), W(-0.10, 0.02, 0.145)]), 0.009, 6)
	k.tube("n.iron", PackedVector3Array([W(0.16, 0.138, -0.14), W(-0.02, 0.142, 0.0), W(0.14, 0.138, 0.14), W(0.14, 0.02, 0.145)]), 0.009, 6)
	k.bx("n.brz", -0.045, 0.02, 0.135, 0.045, 0.11, 0.165, 0.008)
	k.pop()
	for j in 8:
		if absf(j - 3.5) > 1.6:
			O.light_butter(k, W(-0.80 + 1.60 * j / 7.0, 1.035, -0.06), 0.0, 1.05)
	k.tube("n.iron", PackedVector3Array([W(0, 1.03, -0.62), W(0, 2.3, -0.66)]), 0.020, 8)
	k.put(Masks.mask(k, m, "reader", 0.44), k.at(W(0, 2.42, -0.52)))
	k.pop()
	z.call("spot", W(1.25, 1.25, 9.35), W(0, 2.50, HALF + 0.55), Color(1.0, 0.80, 0.54), 5.2, 4.8, 38.0, {"shadow": true, "att": 0.7, "fog": 0.25, "spec": 0.15, "edge": 0.7})
	z.call("omni", W(0, 1.45, HALF + 0.05), WARM, 0.9, 2.8, {"fog": 0.2, "spec": 0.1, "att": 1.0})


# ------------------------------------------------------------------ the sworn: eight beds among the books
static func _bunks(z: Node3D, k: Kit) -> void:
	for c: float in [-4.25, 4.25]:
		k.push(k.at(W(c, 0, HALF), PI))      # (the opening's middle; the wall behind it at z -1.25)
		for x: float in [-2.30, 0.0, 2.30]:
			k.bx("n.lac", x - 0.05, 0.0, -1.25, x + 0.05, 2.9, 0.40, 0.008, "bn")
		for y: float in [0.34, 1.74]:
			k.bx("n.lac", -2.28, y - 0.10, -1.25, 2.28, y, 0.02, 0.008, "n")
			k.bx("n.giltb", -2.28, y - 0.075, 0.02, 2.28, y - 0.062, 0.024, 0.0, "nb")
		k.bx("n.lac", -2.35, 2.80, -1.25, 2.35, 2.98, 0.42, 0.012, "n")
		k.bx("n.lac", -2.28, 0.0, -0.06, 2.28, 0.24, 0.0, 0.0, "nb")
		k.sol_box(-2.35, 0.0, -1.25, 2.35, 2.95, 0.05)
		for j in 4:
			var x := -1.15 + 2.30 * (j % 2)
			var y := 0.34 if j < 2 else 1.74
			var sd := j + (4 if c > 0.0 else 0)
			# straw in a sack, a black blanket either folded or slept in, a wooden pillow; and pegs, a cup, a lamp in one of them
			k.bx("c.sack", x - 1.05, y, -1.16, x + 1.05, y + 0.09, -0.16, 0.035, "b")
			if sd % 3 == 0:
				for e in 4:
					k.bx("c.wool" if e % 2 else "c.black", x + 0.42 - 0.01 * e, y + 0.09 + 0.045 * e, -0.98, x + 0.98, y + 0.134 + 0.045 * e, -0.40, 0.018, "b")
			else:
				var rows: Array = []
				for r in 10:
					var t := r / 9.0
					var row := PackedVector3Array()
					for e in 15:
						var u := e / 14.0
						var body := exp(-pow((t - 0.5) / 0.26, 2.0)) * (0.10 + 0.04 * sin(u * 4.0 + sd)) * smoothstep(0.0, 0.2, u) if sd % 3 == 1 else 0.02
						row.append(W(lerpf(x - 0.50, x + 1.06, u), y + 0.10 + body + 0.012 * sin(u * 11.0 + t * 7.0 + sd), lerpf(-1.18, -0.14, t)))
					rows.append(row)
				O.cloth(k, "c.black", rows)
			k.bx("n.beam", x - 1.00, y + 0.09, -0.92, x - 0.78, y + 0.18, -0.42, 0.02, "b")
			# a curtain, more or less drawn
			var w: float = [0.42, 0.80, 0.55, 1.30, 0.36, 0.95, 0.60, 0.45][sd]
			var nm := "bunk2_%d" % sd
			var p := k.part(nm, 0.0)
			var cr: Array = []
			var hh := 1.24 if j < 2 else 1.02
			for r in 9:
				var t := r / 8.0
				var row := PackedVector3Array()
				for e in 25:
					var u := e / 24.0
					row.append(W(w * u, -hh * t, (0.030 + 0.012 * t) * sin(u * TAU * 5.0) + 0.012 * sin(u * 9.0 + t * 3.0)))
				cr.append(row)
			O.cloth(p, "c.saffron", cr)
			k.put(nm, k.at(W(x - 1.08, y + hh + 0.06, 0.06)))
			k.tube("n.giltb", PackedVector3Array([W(x - 1.10, y + hh + 0.07, 0.06), W(x + 1.10, y + hh + 0.07, 0.06)]), 0.010, 6)
		# two pegs to climb by
		for y: float in [0.72, 1.18]:
			k.tube("n.iron", PackedVector3Array([W(0.0, y, 0.40), W(0.0, y, 0.52)]), 0.014, 7, true)
		k.pop()
	O.light_butter(k, W(5.95, 1.83, HALF + 0.42), 0.0, 1.0)
	z.call("omni", W(5.85, 2.10, HALF + 0.42), WARM, 1.0, 3.4, {"shadow": true, "fog": 0.1, "spec": 0.2, "att": 1.0})


# ------------------------------------------------------------------ the Keeper
static func _keeper(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var y: float = KEEP.y
	# a platform in the corner, with its outer corner cut off; three steps on that side
	var poly := PackedVector2Array([V(-10.30, 7.20), V(-8.55, 7.20), V(-7.20, 8.55), V(-7.20, 10.30), V(-10.30, 10.30)])
	k.prism("n.lac", poly, 0.0, y, {"top": false})
	k.flat("f.boardk", poly, y)
	k.sol_floor(poly, y, 0.5)
	k.sweep("n.giltb", PackedVector2Array([V(-10.28, 7.19), V(-8.55, 7.19), V(-7.19, 8.55), V(-7.19, 10.28)]), PackedVector2Array([V(0.0, -0.05), V(0.012, -0.05), V(0.012, -0.03), V(0.0, -0.03)]), y, {})
	k.push(Transform3D(Basis(Vector3.UP, PI), W(-9.62, 0, 6.70)))      # (steps on its north side, at the wall)
	k.stair("n.lac", 0.0, 0.0, 0.0, 1.05, y / 3.0, 0.27, 2, {})
	k.pop()
	k.sol_hull(PackedVector3Array([W(-10.14, 0, 6.35), W(-9.10, 0, 6.35), W(-10.14, y, 7.22), W(-9.10, y, 7.22), W(-10.14, 0, 7.22), W(-9.10, 0, 7.22)]))
	# a rail of short posts along the cut corner, with the desk built on it: he looks over it at the whole room
	var g := k.at(W(-8.05, y, 8.05), PI * 0.75)      # (+z looks to him, in the corner; -z to the room)
	k.push(g)
	k.sb("n.lac", -0.62, 0.0, -0.24, 0.62, 0.66, 0.20, 0.012, "b")
	k.bx("n.giltb", -0.625, 0.58, -0.245, 0.625, 0.594, 0.205, 0.0, "tb")
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), W(0, 0.80, 0.0)))
	k.bx("n.lac", -0.66, -0.03, -0.32, 0.66, 0.0, 0.30, 0.008)
	k.bx("n.lac", -0.66, 0.0, 0.275, 0.66, 0.030, 0.30, 0.004, "b")
	R.open_book(k, 0.66, 0.44, BnMats.page(m, "today_l", V(0.32, 0.44), 17, 301.0, {}), BnMats.page(m, "today_r", V(0.32, 0.44), 8, 302.0, {}), "n.lac", 0.05)
	k.pop()
	for s: float in [-1.0, 1.0]:      # (what holds the slope)
		k.bx("n.lac", s * 0.60 - 0.02, 0.60, -0.24, s * 0.60 + 0.02, 0.84, 0.20, 0.004, "b")
	k.lathe_at("n.bas", V(0.52, -0.30), PackedVector2Array([V(0.0, 0.93), V(0.035, 0.93), V(0.040, 0.965), V(0.022, 0.98), V(0.018, 0.96), V(0.0, 0.95)]), 14)
	k.bx("n.lac", 0.40, 0.90, -0.40, 0.66, 0.93, -0.20, 0.004)
	k.bx("n.lac", -0.68, 0.90, -0.40, -0.42, 0.93, -0.20, 0.004)
	k.tube("n.bone", PackedVector3Array([W(0.52, 0.96, -0.30), W(0.58, 1.16, -0.34)]), 0.004, 5)
	O.light_butter(k, W(-0.55, 0.93, -0.30), 0.0, 1.5)
	k.pop()
	k.sol_box(-8.55, 0.0, 7.55, -7.55, y + 1.0, 8.55)
	z.call("omni", g * W(-0.50, 1.32, -0.12), WARM, 1.9, 6.0, {"shadow": true, "fog": 0.25, "spec": 0.3, "att": 1.0})
	k.put(P.stool(k), k.at(W(-9.15, y, 9.05), 0.4))
	# the chain, and its open ring
	var pts := PackedVector3Array()
	for j in 26:
		var t := j / 25.0
		pts.append(W(lerpf(-10.22, -8.55, t) + 0.16 * sin(t * 9.0), y + 0.016 + 0.35 * pow(maxf(0.0, 1.0 - t * 8.0), 2.0), lerpf(9.4, 8.45, t) + 0.20 * sin(t * 6.0 + 1.0)))
	for j in pts.size() - 1:
		var d := pts[j + 1] - pts[j]
		k.push(Transform3D(Basis.looking_at(d.normalized(), Vector3.UP) * Basis(Vector3.BACK, PI * 0.5 * (j % 2)), pts[j].lerp(pts[j + 1], 0.5)))
		k.tube("n.iron", PackedVector3Array([W(-0.016, 0, -0.045), W(0.016, 0, -0.045), W(0.020, 0, 0), W(0.016, 0, 0.045), W(-0.016, 0, 0.045), W(-0.020, 0, 0), W(-0.016, 0, -0.045)]), 0.0050, 5)
		k.pop()
	k.push(k.at(W(-8.50, y + 0.014, 8.38), 0.4))
	var ring := PackedVector3Array()
	for j in 15:
		var a := lerpf(0.5, TAU - 0.5, j / 14.0)
		ring.append(W(cos(a) * 0.062, 0, sin(a) * 0.062))
	k.tube("n.iron", ring, 0.012, 7, true)
	k.pop()
	# his bed is a roll under the shelf
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, 0.0), W(-7.45, y + 0.14, 10.05)))
	k.lathe("c.wool", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.14, 0.05), V(0.14, 0.75), V(0.13, 0.80), V(0.0, 0.80)]), 16)
	for q: float in [0.18, 0.62]:
		k.lathe("n.rope", PackedVector2Array([V(0.141, q), V(0.147, q + 0.01), V(0.141, q + 0.02)]), 16)
	k.pop()


# ------------------------------------------------------------------ where a letter grows old
static func _smoke(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	var x0 := 3.75
	var x1 := 7.65
	for x: float in [x0, x1]:
		for zz: float in [-9.75, -7.25]:
			k.tube("n.beam", PackedVector3Array([W(x, 0, zz), W(x, 2.55, zz)]), 0.035, 8, true)
			k.bx("n.beam", x - 0.14, 0.0, zz - 0.14, x + 0.14, 0.05, zz + 0.14, 0.008, "b")
		k.bx("n.beam", x - 0.03, 2.47, -9.85, x + 0.03, 2.53, -7.15, 0.006)
		k.sol_box(x - 0.08, 0.0, -9.85, x + 0.08, 2.4, -7.15)
	# four lines of them, each page by two pegs; the light comes from under them
	for r in 4:
		var zz := -9.55 + 0.72 * r
		var line := PackedVector3Array()
		for j in 13:
			var t := j / 12.0
			line.append(W(lerpf(x0, x1, t), 2.42 - 0.09 * sin(PI * t), zz))
		k.tube("n.rope", line, 0.004, 4)
		var n := 9
		for j in n:
			if P.h1(j + r * 17, 9) > 0.86:
				continue
			var t := (j + 0.5) / n
			var w := 0.26 + 0.05 * P.h1(j, r)
			var h := 0.36 + 0.14 * P.h1(j + 5, r)
			var nm := "hung2_%d" % ((j * 5 + r * 3) % 7)
			if not k.has_part(nm):
				var v := (j * 5 + r * 3) % 7
				var p := k.part(nm, 0.0)
				var key := BnMats.page(m, "hung%d" % v, V(0.28, 0.42), [9, 12, 6, 0, 10, 8, 11][v], 400.0 + v, {})
				var rows: Array = []
				for e in 7:
					var row := PackedVector3Array()
					for c in 5:
						var u := c / 4.0 - 0.5
						row.append(W(u * 0.28, -0.42 * e / 6.0, 0.020 * sin(e * 0.8 + v) * (e / 6.0) + 0.03 * (u * u - 0.1) * (e / 6.0) * (1.0 if v % 2 == 0 else -1.0)))
					rows.append(row)
				O.cloth(p, key, rows)
				O.cloth(p, key, rows.map(func(q: PackedVector3Array) -> PackedVector3Array: q.reverse(); return q))      # (he uses both sides)
				for s: float in [-0.09, 0.09]:
					p.bx("n.pale", s - 0.006, -0.03, -0.008, s + 0.006, 0.035, 0.008, 0.0)
			k.put(nm, Transform3D(Basis(Vector3.UP, 0.25 * (P.h1(j * 3, r) - 0.5)).scaled(W(w / 0.28, h / 0.42, 1.0)), W(lerpf(x0, x1, t), 2.41 - 0.09 * sin(PI * t), zz)))
	# three pans of embers on the floor, with a wet fleece beside them
	for j in 3:
		var c := W(4.6 + 1.1 * j, 0, -8.55 + 0.12 * (j % 2))
		k.lathe_at("n.iron2", V(c.x, c.z), PackedVector2Array([V(0.0, 0.05), V(0.20, 0.05), V(0.27, 0.14), V(0.29, 0.14), V(0.29, 0.155), V(0.265, 0.15), V(0.19, 0.075), V(0.0, 0.07)]), 20)
		k.lathe_at("g.ember", V(c.x, c.z), PackedVector2Array([V(0.215, 0.10), V(0.12, 0.125), V(0.0, 0.13)]), 14)
		for e in 3:
			var a := TAU * e / 3.0
			k.tube("n.iron", PackedVector3Array([c + W(cos(a) * 0.19, 0.06, sin(a) * 0.19), c + W(cos(a) * 0.25, 0.0, sin(a) * 0.25)]), 0.012, 6, true)
		k.sol_cyl(c, 0.30, 0.3)
	z.call("omni", W(5.7, 0.46, -8.5), Color(1.0, 0.44, 0.15), 1.9, 5.0, {"shadow": true, "fog": 0.5, "spec": 0.2, "att": 0.9})
	# the tray of tea, on a low table before it
	k.put(P.lowtable(k, 1.30, 0.62, 0.48, "n.lac"), k.at(W(5.65, 0, -6.30)))
	k.sol_box(5.0, 0.0, -6.62, 6.3, 0.48, -5.98)
	k.push(k.at(W(5.45, 0.48, -6.30)))
	k.bx("n.brz", -0.30, 0.0, -0.21, 0.30, 0.012, 0.21, 0.004, "b")
	for q: Array in [[-0.30, -0.21, 0.30, -0.198], [-0.30, 0.198, 0.30, 0.21], [-0.30, -0.198, -0.288, 0.198], [0.288, -0.198, 0.30, 0.198]]:
		k.bx("n.brz", q[0], 0.012, q[1], q[2], 0.055, q[3], 0.003, "b")
	k.flat("tea2", rect(-0.288, -0.198, 0.288, 0.198), 0.040)
	k.pop()
	k.lathe_at("n.brz", V(6.12, -6.32), PackedVector2Array([V(0.0, 0.48), V(0.07, 0.48), V(0.095, 0.55), V(0.085, 0.63), V(0.035, 0.67), V(0.04, 0.69), V(0.0, 0.71)]), 16)
	var fresh := Kit.new()
	var old := Kit.new()
	for q: Array in [[fresh, "dip_n", {}], [old, "dip_o", {"age": 1.0}]]:
		(q[0] as Kit).panel(BnMats.page(m, q[1], V(0.24, 0.34), 9, 500.0, q[2]), W(-0.17, 0, 0.12), W(0.17, 0, 0.12), W(0.17, 0, -0.12), W(-0.17, 0, -0.12), Vector3.UP)
	var over := Transform3D(Basis(Vector3.RIGHT, -0.05), W(5.45, 0.565, -6.30))
	var a: Node3D = z.call("mover", "PageNew", fresh, over)
	var b: Node3D = z.call("mover", "PageOld", old, over)
	b.visible = false
	var st := {"t": -1.0, "old": false}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var down := smoothstep(0.0, 0.7, t) - smoothstep(1.6, 2.6, t)
		var g := over.translated(W(0, -0.052 * down, 0))
		a.transform = g
		b.transform = g
		a.visible = t < 1.2
		b.visible = not a.visible
		if t > 2.7:
			st["t"] = -1.0
			st["old"] = true)
	z.call("use", W(5.45, 0.60, -6.10), "Dip the page", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return true
		host.call("sound", "water", z.transform * W(5.45, 0.5, -6.3), 0.4)
		if bool(st["old"]):
			st["old"] = false
			a.visible = true
			b.visible = false
			host.call("toast", "Another page", "There is a pile of them. This one was a laundry list, and will be a dowry.", 4.5)
		else:
			host.call("toast", "Dipped", "It goes in as last week and comes out as somebody's grandmother.", 4.5)
		st["t"] = 0.0
		return true, {"kind": "use", "reach": 1.9, "box": [5.14, 0.46, -6.52, 5.76, 0.62, -6.08]})


# ------------------------------------------------------------------ the seals
static func _seals(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# over the case a board with what was cut lately, in rows, red with wax
	k.push(k.at(W(2.35, 0, -HALF)))
	k.bx("n.tar", -0.86, 1.30, 0.0, 0.86, 3.05, 0.05, 0.010, "n")
	for r in 5:
		for j in 9:
			if r == 4 and j > 5:
				continue
			var c := W(-0.72 + 0.18 * j, 2.84 - 0.32 * r, 0.05)
			k.lathe_z("n.ox" if (j + r) % 9 != 8 else "n.lac", c, 0.055 + 0.010 * sin(j * 2.0 + r), 0.014, 16)
			k.lathe_z("n.ox", c + W(0, 0, 0.007), 0.036, 0.006, 6 + (j + r) % 4)
			k.tube("c.saffron" if (j + r) % 3 == 0 else "n.rope", PackedVector3Array([c + W(0.0, 0.05, 0.004), c + W(0.0, 0.10, 0.006)]), 0.004, 4)
	k.bx("n.lac", -0.90, 3.05, 0.0, 0.90, 3.14, 0.09, 0.010, "n")
	k.pop()
	# a press: a screw, a cross-bar with two balls, a bed with a bit of felt
	k.push(k.at(W(2.0, 0.86, -10.28)))
	k.bx("n.iron", -0.15, 0.0, -0.13, 0.15, 0.05, 0.13, 0.008, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", s * 0.115 - 0.02, 0.05, -0.03, s * 0.115 + 0.02, 0.36, 0.03, 0.004, "b")
	k.bx("n.iron", -0.14, 0.34, -0.045, 0.14, 0.41, 0.045, 0.010)
	k.bx("n.felt", -0.07, 0.05, -0.07, 0.07, 0.06, 0.07, 0.002, "b")
	k.pop()
	var q := Kit.new()
	q.lathe("n.iron", PackedVector2Array([V(0.0, -0.20), V(0.034, -0.20), V(0.034, -0.16), V(0.014, -0.15), V(0.014, 0.16), V(0.022, 0.17), V(0.022, 0.20), V(0.0, 0.205)]), 14)
	q.tube("n.iron", PackedVector3Array([W(-0.21, 0.18, 0), W(0.21, 0.18, 0)]), 0.009, 7)
	for s: float in [-1.0, 1.0]:
		q.ball("n.gilt", W(s * 0.215, 0.18, 0), 0.030, 12)
	var home := Transform3D(Basis.IDENTITY, W(2.0, 0.86 + 0.30, -10.28))
	var n: Node3D = z.call("mover", "Press", q, home)
	var st := {"t": -1.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var d := smoothstep(0.0, 0.5, t) - smoothstep(0.75, 1.6, t)
		n.transform = home * Transform3D(Basis(Vector3.UP, -d * 5.6), W(0, -0.038 * d, 0))
		if t > 1.65:
			st["t"] = -1.0)
	z.call("use", W(2.0, 1.32, -10.12), "Press the seal", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return true
		st["t"] = 0.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "slab", z.transform * W(2.0, 1.0, -10.2), 0.25)
		if int(st["n"]) == 1:
			host.call("give", "pass", 1)
			host.call("toast", "Sealed", "It is a pass now. It will take the bearer through any gate in the Sultanate.\n\nIt says that he is a dealer in geese.", 6.0)
		else:
			host.call("toast", "Sealed", ["The case has a dent in it now, with the Sultan's name on it.", "It is a very satisfactory noise. One of the eight has stopped to listen.", "There is nothing under it. It is being sealed all the same."][mini(int(st["n"]) - 2, 2)], 4.0)
		return true, {"kind": "use", "reach": 1.9, "box": [1.76, 0.86, -10.44, 2.24, 1.40, -10.10]})


# ------------------------------------------------------------------ T5: the paper stair
static func _step_z(j: int) -> float:      # where the j-th riser stands (0 the first)
	return SZ - RUN * j - (LAND if j >= FIRST else 0.0)


static func _stair(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0 := SX - SW * 0.5
	var x1 := SX + SW * 0.5
	var yl := RISE * FIRST
	k.stair("n.lac", SX, 0.0, SZ, SW, RISE, RUN, FIRST)
	var zl := SZ - RUN * FIRST
	k.sb("n.lac", x0, yl - 0.10, zl - LAND - 0.03, x1, yl, zl, 0.012)
	k.stair("n.lac", SX, yl, zl - LAND, SW, RISE, RUN, 37 - FIRST, {"open": true})
	for j in 37:      # a lit riser to each step, in a black frame
		var y := RISE * j
		var zz := _step_z(j) + 0.004
		k.quad("p.gold2", W(x0 + 0.06, y + 0.014, zz), W(x1 - 0.06, y + 0.014, zz), W(x1 - 0.06, y + RISE - 0.038, zz), W(x0 + 0.06, y + RISE - 0.038, zz), Vector3.BACK)
		for e in 5:
			var x := lerpf(x0 + 0.06, x1 - 0.06, (e + 1) / 6.0)
			k.quad("n.lac", W(x - 0.006, y + 0.012, zz + 0.003), W(x + 0.006, y + 0.012, zz + 0.003), W(x + 0.006, y + RISE - 0.036, zz + 0.003), W(x - 0.006, y + RISE - 0.036, zz + 0.003), Vector3.BACK)
	# its side: paper from the treads to the floor in a black frame, and two men behind it
	var under := func(zz: float) -> float:      # the underside of the steps
		if zz > zl:
			return maxf(0.0, (SZ - zz) / RUN * RISE - 0.10)
		if zz > zl - LAND:
			return yl - 0.10
		return yl + (zl - LAND - zz) / RUN * RISE - 0.36
	var za := SZ - 0.9
	var n := 11
	for s: float in [-1.0]:
		var xs := x0 if s < 0.0 else x1
		for j in n:
			var a := lerpf(za, TOP + 0.05, j / float(n))
			var b := lerpf(za, TOP + 0.05, (j + 1) / float(n))
			var ya: float = under.call(a)
			var yb: float = under.call(b)
			k.quad("p.gold2", W(xs + 0.02, 0.10, b), W(xs + 0.02, 0.10, a), W(xs + 0.02, ya, a), W(xs + 0.02, yb, b), W(s, 0, 0))
			k.bx("n.lac", xs - 0.012, 0.0, b - 0.022, xs + 0.045, yb + 0.02, b + 0.022, 0.0, "b")
			for r in 5:      # rails across it
				var y := 0.78 * (r + 1)
				if y < minf(ya, yb):
					k.bx("n.lac", xs - 0.004, y - 0.010, b, xs + 0.030, y + 0.010, a, 0.0, "")
		k.bx("n.lac", xs - 0.012, 0.0, TOP, xs + 0.045, 0.10, SZ, 0.0, "b")
		k.sol_box(xs - 0.02, 0.0, TOP, xs + 0.05, 2.3, 1.6)
	_two(k, x0)
	# strings and rails
	var rail := {"h": 0.98, "bay": 1.45, "line": "n.giltb"}
	O.slope(k, W(x0 + 0.03, RISE, SZ - 0.02), W(x0 + 0.03, yl, zl), rail)
	O.rail(k, V(x0 + 0.03, zl), V(x0 + 0.03, zl - LAND), yl, {"h": 0.98, "bay": 1.2, "no_first": true, "no_last": true})
	O.slope(k, W(x0 + 0.03, yl + RISE, zl - LAND), W(x0 + 0.03, 6.0, TOP + 0.1), rail)
	k.wall("n.tar", V(x1 + 0.02, SZ + 0.2), V(x1 + 0.02, TOP - 0.02), 0.62, 0.0, H, [], {"at": V(SX, 0), "revkey": "n.lac"})
	k.bx("n.lac", x1 - 0.06, 0.0, SZ - 0.02, HALF, H, SZ + 0.20, 0.012, "b")
	# the sides of the well in the ceiling
	var y1 := 6.0
	for q: Array in [[W(x0, H, TOP - 0.02), W(x0, H, -0.45), W(1, 0, 0)], [W(x1, H, TOP - 0.02), W(x1, H, -0.45), W(-1, 0, 0)], [W(x0, H, -0.45), W(x1, H, -0.45), W(0, 0, -1)]]:
		k.quad("n.lac", q[0], q[1], (q[1] as Vector3) + W(0, y1 - H, 0), (q[0] as Vector3) + W(0, y1 - H, 0), q[2])
	k.bx("n.lac", x0, 5.52, TOP - 0.14, x1, 6.0, TOP - 0.02, 0.0, "t")
	# the north end of it: a black curtain, and behind it the two men's place
	k.push(k.at(W(SX, 0, TOP - 0.02), PI))
	k.wall("n.tar", V(-0.9, 0), V(0.9, 0), 0.05, 0.0, H, [{"s": 0.9, "w": 0.95, "h": 2.1, "nosill": true}], {"at": V(0, 3), "revkey": "n.tar", "back": true, "backkey": "n.tar"})
	k.pop()
	k.quad("n.tar", W(x0, 0.0, TOP - 0.02), W(x0, 0.0, TOP + 0.03), W(x0, H, TOP + 0.03), W(x0, H, TOP - 0.02), Vector3.LEFT)
	var cu := k.part("curtain2", 0.0)
	var cr: Array = []
	for r in 9:
		var row := PackedVector3Array()
		for e in 21:
			var u := e / 20.0
			row.append(W(0.50 * u, -2.08 * r / 8.0, (0.032 + 0.02 * r / 8.0) * sin(u * TAU * 4.0)))
		cr.append(row)
	O.cloth(cu, "c.black", cr)
	k.put("curtain2", k.at(W(SX + 0.50, 2.12, TOP - 0.10), PI))
	z.call("use", W(SX, 1.3, TOP - 0.15), "Look behind the paper", func(_c: Dictionary) -> bool:
		host.call("toast", "Inside the stair", "Two stools, eight poles with a boot on each, a dice game, and on the inside of every step a chalk mark where a shin would be.", 6.0)
		return true, {"kind": "use", "reach": 1.7, "box": [SX - 0.48, 0.0, TOP - 0.2, SX + 0.48, 2.1, TOP + 0.05], "sub": "A curtain, and the sound of somebody not breathing"})
	_inside(z, k, x0, x1)
	# the poles: a boot on each. They come out through the risers over the landing, all at once
	var q := Kit.new()
	for j in 6:
		var y := yl + RISE * (3.5 + j) - 0.012
		var zz := zl - LAND - RUN * (3 + j)
		var x := SX - 0.42 + 0.84 * ((j * 3) % 6) / 5.0
		q.tube("n.pale", PackedVector3Array([W(x, y, zz - 0.55), W(x, y, zz - 0.02)]), 0.022, 8, true)
		q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(x, y - 0.02, zz - 0.02)))
		q.bx("n.hide", -0.05, -0.01, -0.09, 0.05, 0.075, 0.05, 0.022)
		q.pop()
	var poles: Node3D = z.call("mover", "Poles", q, Transform3D.IDENTITY)
	poles.visible = false
	var st := {"t": -1.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		poles.visible = t < 1.7
		poles.position = W(0, 0, 0.62 * (smoothstep(0.0, 0.10, t) - smoothstep(0.7, 1.5, t)))
		if t > 1.75:
			st["t"] = -1.0)
	z.call("snare", W(SX, yl + RISE * 6.0, zl - LAND - RUN * 4.5), W(0.46, 1.3, 0.75), func() -> void:
		st["t"] = 0.0
		host.call("sound", "clack", z.transform * W(SX, 4.0, -1.5), 1.0)
		host.call("set_flag", "fell.stair")
		var p: Vector3 = z.global_transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		host.call("haul_in", "s2", [p, W(SX, yl + 0.02, zl - 0.5), W(SX - 0.2, yl * 0.5, SZ - RUN * 9.0), W(SX - 0.3, 0.02, SZ + 1.0)], 2.1, {"look": W(SX, 3.6, 0.0), "then": func() -> void:
			host.call("toast", "“Left,” says the stair", "“Right,” says the stair. “I had right.”\n\nSix boots go back through the paper, one after another. It has been mended there before.", 8.0)})
		, {"when": func() -> bool: return not bool(host.call("paid", "saffron")), "again": true})
	P.hook(z, k, W(x0 - 0.40, 1.42, SZ + 0.195), 0.0, "saffron", "Inside the stair somebody puts down a pole, and then somebody else does. “Nobody,” says one of them. “Pass, nobody.”")
	k.bx("n.lac", x0 - 0.62, 0.0, SZ + 0.02, x0 - 0.18, 1.86, SZ + 0.19, 0.012, "b")
	k.sol_box(x0 - 0.62, 0.0, SZ + 0.02, x0 - 0.18, 1.86, SZ + 0.19)
	# one's own feet, on the step that one stands on
	var f := Kit.new()
	for s: float in [-1.0, 1.0]:
		f.quad("p.gold2s", W(s * 0.11 - 0.055, 0.016, 0.0), W(s * 0.11 + 0.055, 0.016, 0.0), W(s * 0.10 + 0.045, RISE - 0.040, 0.0), W(s * 0.10 - 0.045, RISE - 0.040, 0.0), Vector3.BACK)
	var feet: Node3D = z.call("mover", "Feet", f, Transform3D.IDENTITY)
	feet.visible = false
	z.call("tick", func(_dt: float) -> void:
		var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var on := p.x > x0 and p.x < x1 and p.z < SZ and p.z > TOP and p.y > 0.05 and p.y < 6.1
		feet.visible = on
		if on:
			var j := 0
			while j < 36 and _step_z(j + 1) > p.z:
				j += 1
			feet.position = W(clampf(p.x, x0 + 0.3, x1 - 0.3), RISE * j, _step_z(j) + 0.0055))


## the shadows of the two who sit inside, on the paper of its side
static func _two(k: Kit, xs: float) -> void:
	var man := PackedVector2Array([V(-0.30, 0.10), V(0.36, 0.10), V(0.40, 0.18), V(0.30, 0.44), V(0.10, 0.50), V(0.16, 0.80), V(0.20, 0.98), V(0.12, 1.06), V(0.13, 1.14), V(0.17, 1.24), V(0.12, 1.36), V(0.0, 1.40), V(-0.12, 1.36), V(-0.17, 1.24), V(-0.12, 1.12), V(-0.10, 1.05), V(-0.24, 0.95), V(-0.28, 0.62), V(-0.20, 0.46), V(-0.32, 0.30)])
	for q: Array in [[-3.9, 1.0], [-2.8, -1.0]]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(xs + 0.018, 0.0, q[0])))      # (its +z looks out of the stair, into the room)
		O.slab(k, "p.gold2s", Kit.scaled(man, 1.05) if float(q[1]) > 0.0 else _flip(Kit.scaled(man, 1.0)), 0.0, 0.002)
		O.slab(k, "p.gold2s", PackedVector2Array([V(-0.52 * float(q[1]) - 0.02, 0.12), V(-0.52 * float(q[1]) + 0.02, 0.12), V(-0.36 * float(q[1]) + 0.02, 2.30), V(-0.36 * float(q[1]) - 0.02, 2.30)]), 0.0, 0.002)
		k.pop()


static func _flip(p: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in range(p.size() - 1, -1, -1):
		out.append(V(-p[j].x, p[j].y))
	return out


static func _inside(z: Node3D, k: Kit, x0: float, x1: float) -> void:
	for q: Array in [[8.75, -3.9], [9.55, -2.9]]:
		k.put(P.stool(k), k.at(W(q[0], 0, q[1])))
	k.sb("n.beam", 8.92, 0.0, -3.62, 9.32, 0.44, -3.22, 0.012, "b")      # a box, with their game on it
	# eight poles in a rack at the wall, and the slate
	for j in 8:
		k.tube("n.pale", PackedVector3Array([W(x1 - 0.10, 0.02, -2.0 + 0.16 * j), W(x1 - 0.03, 2.05 - 0.03 * j, -2.0 + 0.16 * j)]), 0.016, 7, true)
	k.bx("n.beam", x1 - 0.10, 1.15, -2.15, x1, 1.21, -0.75, 0.006, "")
	k.bx("n.beam", x1 - 0.04, 1.15, -4.55, x1, 1.75, -3.85, 0.008, "e")
	k.bx("n.slate", x1 - 0.05, 1.20, -4.50, x1 - 0.03, 1.70, -3.90, 0.0, "e")
	for j in 22:
		var yy := 1.62 - 0.075 * (j / 4 % 6)
		var zz := -4.44 + 0.11 * (j % 4) / 4.0 + (0.28 if j > 10 else 0.0)
		k.bx("n.lime", x1 - 0.0515, yy, zz, x1 - 0.050, yy + 0.05, zz + 0.006, 0.0, "e")
	k.sol_box(x0, 0.0, 0.7, x1, 2.4, 1.8)      # (where one would have to go on all fours)
	k.quad("n.tar", W(x1, 0.0, 0.8), W(x0, 0.0, 0.8), W(x0, 2.4, 0.8), W(x1, 2.4, 0.8), Vector3.FORWARD)
	O.light_butter(k, W(9.05, 0.44, -3.30), 0.0, 1.4)
	O.light_butter(k, W(9.75, 0.02, -1.20), 0.0, 1.2)
	z.call("omni", W(9.05, 0.95, -3.0), WARM, 1.5, 4.5, {"shadow": true, "fog": 0.2, "spec": 0.2, "att": 1.0})


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	var c := (float(TZ[0]) + float(TZ[1])) * 0.5
	var l := float(TZ[1]) - float(TZ[0]) - 0.8
	z.call("area", W(0, LAMP - 0.012, c), Vector3.DOWN, 0.58, l, Color(1.0, 0.80, 0.52), 3.0, 7.0, {"spec": 0.1, "fog": 0.25, "shadow": true, "att": 0.7})
	# what the coffer's three steps let down: hardly a light, but it has the floor in it, and the heads of the columns
	z.call("area", W(0, H - 0.05, -1.3), Vector3.DOWN, 5.0, 11.6, Color(1.0, 0.70, 0.34), 0.085, 11.0, {"spec": 0.0, "fog": 0.0, "shadow": true, "att": 0.35})
	# the stair's own light, out of its paper: on the floor before it, and along the wall of books opposite
	z.call("area", W(SX - SW * 0.5 - 0.05, 1.5, -1.6), W(-1, 0, 0), 7.0, 2.4, Color(1.0, 0.74, 0.34), 0.16, 8.0, {"spec": 0.0, "fog": 0.2})
	z.call("omni", W(SX, 1.3, SZ + 0.7), Color(1.0, 0.74, 0.34), 0.9, 4.2, {"spec": 0.2, "fog": 0.2, "att": 0.9})
	# over the book-wheel
	z.call("spot", W(0.0, 4.55, 5.0), WHEEL + W(0, 0.3, -0.5), Color(1.0, 0.82, 0.58), 5.2, 6.0, 24.0, {"shadow": true, "att": 0.5, "fog": 0.25, "spec": 0.3, "edge": 0.6})
	# a lamp on a bracket half way down each long wall of books, so that black has an edge
	for q: Array in [[-HALF + 0.75, 2.55, 2.6, true], [-HALF + 0.75, 2.55, -2.9, true], [-1.4, 2.55, -HALF + 0.75, false]]:
		z.call("omni", W(q[0], q[1], q[2]), WARM, 2.1, 7.5, {"shadow": q[3], "spec": 0.2, "fog": 0.15, "att": 0.75, "casts": Kit.STANDS})
	var k: Kit = z.get("k")
	# (what the first two may not shine through: behind the long wall the house has its own stair. A board inside the wall, that only their shadows see)
	var bd := k.part("blind2", 0.0)
	var pn: float = Way.door(2)["c"]
	for q: Array in [[-7.4, 0.0, pn - 0.55, 7.0], [pn + 0.55, 0.0, HALF, 7.0], [pn - 0.55, 2.16, pn + 0.55, 7.0]]:
		bd.bx("n.tar", -HALF - 0.20, q[1], q[0], -HALF - 0.14, q[3], q[2], 0.0)
	k.put(k.stands("blind2"), Transform3D.IDENTITY)
	for q: Array in [[W(-HALF + 0.42, 2.36, 2.6), PI * 0.5], [W(-HALF + 0.42, 2.36, -2.9), PI * 0.5], [W(-1.4, 2.36, -HALF + 0.42), 0.0]]:
		k.push(k.at(q[0], q[1]))
		k.bx("n.iron", -0.05, -0.16, 0.0, 0.05, 0.08, 0.014, 0.004, "n")
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(0, -0.10, 0.01), W(0, -0.10, 0.28), W(0, 0.0, 0.30)]), 0.08, 5), 0.010, 6)
		k.lathe_at("n.iron2", V(0.0, 0.30), PackedVector2Array([V(0.0, 0.0), V(0.07, 0.005), V(0.085, 0.03), V(0.07, 0.015), V(0.0, 0.010)]), 14)
		k.pop()
		O.light_butter(k, (q[0] as Vector3) + Basis(Vector3.UP, float(q[1])) * W(0, 0.01, 0.30), 0.0, 1.5)
	# ... and one at the outer foot of every column: they light nothing but a black floor, a yard of saffron cloth and the lowest shelf, and that is what shows where the walls are
	for x: float in [-COLX, COLX]:
		for cz: float in COLZ:
			var at := W(x + signf(x) * 0.64, 0.0, cz + 0.10)
			k.bx("n.bas.b", at.x - 0.085, 0.0, at.z - 0.085, at.x + 0.085, 0.20, at.z + 0.085, 0.014, "b")
			O.light_butter(k, at + W(0, 0.20, 0), 0.0, 1.6)
			z.call("omni", at + W(signf(x) * 0.12, 0.52, 0.0), WARM, 0.75, 3.4, {"shadow": false, "spec": 0.45, "fog": 0.10, "att": 0.9})
	z.call("omni", W(6.9, 1.5, -6.4), WARM, 0.7, 4.6, {"shadow": false, "spec": 0.0, "fog": 0.0, "att": 0.7})
	z.call("bounce", W(0, 2.9, 0), W(22.4, 6.6, 22.4), {"energy": 1.0, "prop": 0.7, "without": ["flame"]})
	z.call("probe", W(0, 2.7, 0), W(21.6, 5.6, 21.6), {"off": W(0, -0.9, 0.0), "interior": true})
	Way.build(z, k, 2, func(q: Kit, side: int) -> void:
		if side == 1:
			q.bx("n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")
			return
		q.bx("n.lac", -0.47, 0.0, -0.02, 0.47, 0.30, 0.10, 0.006, "n")      # (the shelf's own face: five holes of books, on a door)
		q.quad("n.tar", W(-0.45, 0.30, -0.012), W(0.45, 0.30, -0.012), W(0.45, 2.088, -0.012), W(-0.45, 2.088, -0.012), Vector3.BACK)
		for s: float in [-1.0, 1.0]:
			q.bx("n.lac", s * 0.455 - 0.015, 0.30, -0.02, s * 0.455 + 0.015, 2.088, 0.10, 0.0, "nb")
		for r in 6:
			q.bx("n.lac", -0.44, 0.30 + 0.353 * r - 0.011, -0.02, 0.44, 0.30 + 0.353 * r + 0.011, 0.095, 0.0, "n")
		for r in 5:
			for j in 6:
				var x := -0.43 + 0.29 * (j % 3)
				var y := 0.312 + 0.353 * r + (0.128 if j > 2 else 0.0)
				_end(q, x, y, x + 0.275, y + 0.122, 0.065 + 0.01 * sin(j * 2.0 + r), 1 if (r * 6 + j) % 9 == 4 else 0), {"prompt": "Pull the book with no dust on it", "name": "A book with no dust on it", "sub": "All its neighbours have", "deep": 1.0, "t": 0.10,
			"peep": [{"u": 10.6, "eye": W(-10.1, 1.95, -2.4), "at": W(0.0, 0.7, -1.0), "title": "Between two books", "text": "The table, end to end, and eight pairs of hands.\n\nThere is a chalk line on the sill here for each time one of them has stopped writing for longer than it takes to scratch."}],
			"dress": [["cloaks", 9.4, 1.0], ["shoes", 4.2, 1.0], ["faces", 16.2, 1.0]]})
