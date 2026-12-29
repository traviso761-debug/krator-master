extends RefCounted
## THE ROUND (PLAN.md section 4): a street bent into a circle about the Assembly. A hundred and eight wheels stand along it at one's right hand, a sign over each, and at each
## of its eight doors a piece of the day comes down through the ceiling. Between the doors it is lamplight and brass. Two pairs of ropes hang across it: how far one has got
## round is how far one has got.
## The zone's origin is the middle of the Assembly's floor. Azimuths are degrees from north, eastward; one goes that way about (the wheels at one's right hand).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Assembly := preload("res://longsong/ls_z_assembly.gd")

const R0 := 18.8                       # the back of the Assembly's drum
const R1 := 23.6
const RM := 21.2
const SPR := 6.60                      # where its ceiling springs
const RISE := 1.40
const WY := 0.72                       # a wheel's foot
const EACH := 2.72                     # degrees from one wheel to the next: twenty-seven to a quarter
const ALWAYS := 80                     # the one that is turning when one comes by
const STAIR := Vector3(26.0, 0.0, 11.3)      # the two stairs to the Upper Round (the other at -x)
const UP := 9.0

## what stands over each of the eight doors (P.SIGNS)
const OVER := [6, 8, 12, 14, 9, 0, 3, 4]

const NOTES := [
	{"kind": "look", "id": "signs", "name": "A sign over a wheel", "say": "Look at the signs", "sub": "One to a wheel", "p": Vector3(9.3, 1.9, -18.2), "reach": 2.6, "toward": Vector3(8.6, 2.6, -16.8), "wide": 1.2, "like": "sign_", "seek": Vector3(8.6, 2.56, -16.75), "r": 0.8,
		"title": "Sixteen kinds", "text": "A hundred and eight signs of fired clay, of sixteen kinds. They come round again, but never in the same order.\n\nThe Catalogue has nine papers on it. The tilers left no paper at all."},
	{"kind": "look", "id": "line", "name": "A line of writing", "say": "Look at the writing", "sub": "It goes on round the corner", "p": Vector3(-9.0, 2.2, -18.6), "reach": 3.4, "toward": Vector3(-8.7, 3.8, -16.7), "wide": 1.4, "view": 20.0,
		"title": "All one sentence", "text": "It goes round the whole wall, and joins itself, and there is no first word. Novices are told there is one, and sent to look.\n\nIt keeps them walking the right way round."},
	{"kind": "look", "id": "channel", "name": "The floor", "say": "Look at the floor", "sub": "There is a way worn in it", "p": Vector3(15.6, 0.3, -13.0), "reach": 2.2, "toward": Vector3(15.9, 0.0, -12.6), "plate": [14.4, 0.02, -14.2, 16.6, -11.8],
		"title": "An arm's length from the wheels", "text": "Eight hundred years of soles, all going the same way.\n\nBy the other wall there is a second track. It is a good deal fainter, and the heels are at the other end."},
	{"kind": "look", "id": "always", "name": "A wheel that is turning", "say": "Look at this one", "sub": "It is going round already", "p": Vector3(-20.0, 1.5, 3.40), "reach": 2.2, "toward": Vector3(-18.83, 1.2, 3.20), "wide": 0.6, "box": [-18.98, 0.70, 2.90, -18.45, 1.6, 3.50],
		"title": "The eighty-first", "text": "One always finds it turning. It has been supposed that somebody has just gone by.\n\nThey have been looked for."},
	{"kind": "look", "id": "well", "name": "A piece of the day", "say": "Look up", "sub": "Glass, as thick as a hand", "p": Vector3(15.0, 1.6, -15.0), "reach": 2.0, "toward": Vector3(15.0, 7.4, -15.0), "wide": 1.0, "view": 12.0,
		"title": "Second hand", "text": "The daylight comes in by the paper windows upstairs, and what is left of it goes through the floor to here.\n\nWhen it dims for a moment, somebody up there has stopped to think."},
	{"kind": "read", "id": "week", "name": "The week, on seven boards", "say": "Read the boards", "sub": "Today's has the ring on it", "p": Vector3(8.85, 1.5, -21.4), "reach": 2.6, "toward": Vector3(9.15, 1.6, -22.1), "wide": 1.6, "box": [7.7, 1.05, -22.95, 10.6, 2.15, -21.1],
		"title": "The week", "pages": [
			"Manḍē\n\nThe tithe. Carts from fifteen hamlets, the scales, the clerks. Whoever can carry, carries.",
			"Ṭyūsḍē\n\nThe great debate, in the Court of Open and Shut. The gallery is open to guests. Guests may take a side. It is not advised.",
			"Vensḍē\n\nThe demonstration of arms, from two until four: on the drill ground if it is dry, on the Floor if it is not. Children sit in front.",
			"Tarsḍē\n\nThe Great Stillness, from the Opening to the Closing. The workshops are shut, the kitchen serves cold, and nobody speaks. The wheel turns.",
			"Firaiḍē\n\nAudiences. Testimony. Those who have come a long way are heard before those who have come from far up.",
			"Sa'arḍē\n\nMarket. Pilgrims, by the great door, all day. Caravans load. One is asked not to buy the bells.",
			"Sanḍē\n\nThe festival of the register. There are four, in turn. This is one of them."]},
	{"kind": "look", "id": "pebbles", "name": "Two bowls of pebbles", "say": "Look at the bowls", "sub": "One is fuller than the other", "p": Vector3(8.35, 1.2, 21.3), "reach": 2.4, "toward": Vector3(8.8, 0.95, 22.0), "wide": 0.9, "box": [8.0, 0.72, 21.4, 9.7, 1.05, 22.6],
		"title": "A hundred and eight", "text": "A pebble goes from the left bowl to the right for every time round. When the left one is empty it has been fourteen kilometres.\n\nFour of the elders do this daily. They are always back for tea."},
	{"kind": "look", "id": "old", "name": "A house cut in a slab", "say": "Look at the slab", "sub": "It has been touched a great deal, in one place", "p": Vector3(-8.35, 1.5, 21.3), "reach": 2.6, "toward": Vector3(-8.85, 1.7, 22.1), "wide": 1.4, "box": [-10.3, 0.7, 21.0, -7.6, 2.9, 23.0],
		"title": "The house before this one", "text": "Cut from memory, by the eleven who had seen it. No two of them agreed about the windows.\n\nWhere its door was there is only a smooth place now, the size of a palm."},
	{"kind": "look", "id": "noon", "name": "The line goes on", "say": "Look at the line", "sub": "From this door to that one", "p": Vector3(0.0, 0.3, 21.2), "reach": 2.4, "toward": Vector3(0.0, 0.0, 21.6), "plate": [-0.3, 0.02, 18.0, 0.3, 25.0],
		"title": "Three weeks in autumn", "text": "It comes out of the Assembly here, and goes to the red door. Three weeks before midwinter's half, and three weeks after, the sun stands on that door at noon.\n\nIt is left open a hand's breadth then, out of courtesy."},
	{"kind": "look", "id": "lamps", "name": "The lamplighter's hatch", "say": "Look at the shelves", "sub": "Glasses, oil and wick", "p": Vector3(5.97, 1.50, -22.26), "reach": 2.4, "toward": Vector3(6.15, 1.45, -22.94), "wide": 1.1, "box": [5.26, 1.00, -23.63, 7.14, 2.20, -22.66],
		"title": "A thousand and ninety lamps", "text": "Twice a day, and three times when the Dark falls between. Whoever does it counts aloud.\n\nWhoever speaks to them has sent them back to the front door."},
	{"kind": "look", "id": "inks", "name": "Ink, by the spoon", "say": "Look at the inks", "sub": "Two pots, and one of them has a lock", "p": Vector3(11.52, 1.50, -19.96), "reach": 2.4, "toward": Vector3(11.87, 1.45, -20.57), "wide": 1.1, "box": [11.07, 1.00, -21.43, 12.89, 2.20, -20.07],
		"title": "Black and red", "text": "Black is given to anybody. Red is entered in a book, with a reason.\n\nThe commonest reason is \"a mistake\". The next is \"somebody else's\"."},
	{"kind": "look", "id": "letters", "name": "Letters for the road", "say": "Look at the letters", "sub": "Fifty-four holes, one to a road", "p": Vector3(19.96, 1.50, -11.53), "reach": 2.4, "toward": Vector3(20.57, 1.45, -11.88), "wide": 1.1, "box": [20.07, 1.00, -12.89, 21.43, 2.20, -11.07],
		"title": "Whoever goes that way takes them", "text": "The hole for Hook is full. So is the one for the Vale.\n\nThe hole for Voth has a saucer in it, and the saucer is clean."},
	{"kind": "look", "id": "wash", "name": "Water, and nineteen towels", "say": "Look at the towels", "sub": "One is a good deal older than the rest", "p": Vector3(22.26, 1.50, 5.97), "reach": 2.4, "toward": Vector3(22.94, 1.45, 6.15), "wide": 1.1, "box": [22.66, 1.00, 5.26, 23.63, 2.20, 7.14],
		"title": "Both hands", "text": "Ink may stay on. It is thought of as a kind of handwriting.\n\nButter may not. In the Catalogue they can tell from the thumb marks what there was to eat, in any year since the third hundred."},
	{"kind": "look", "id": "shoes", "name": "The shoe hatch", "say": "Look at the shoes", "sub": "Mended by Sa'arḍē", "p": Vector3(19.96, 1.50, 11.52), "reach": 2.4, "toward": Vector3(20.57, 1.45, 11.87), "wide": 1.1, "box": [20.07, 1.00, 11.07, 21.43, 2.20, 12.89],
		"title": "The left sole goes first", "text": "It is the outer one, going round, and walks a metre further every time.\n\nOne pair is worn through on the right. Its ticket has a day on it and no name."},
	{"kind": "look", "id": "eyes", "name": "Forty pairs, on pegs", "say": "Look at the glasses", "sub": "One tries them until the writing stops moving", "p": Vector3(11.52, 1.50, 19.96), "reach": 2.4, "toward": Vector3(11.87, 1.45, 20.57), "wide": 1.1, "box": [11.07, 1.00, 20.07, 12.89, 2.20, 21.43],
		"title": "They are not lent", "text": "They belong to whoever can see with them, until they cannot.\n\nThe last peg has a pair with one glass in it, and a list of people waiting."},
	{"kind": "look", "id": "shut", "name": "A shutter, barred", "say": "Look at the shutter", "sub": "The bar is on this side", "p": Vector3(5.97, 1.50, 22.26), "reach": 2.4, "toward": Vector3(6.15, 1.45, 22.94), "wide": 1.1, "box": [5.22, 1.00, 22.49, 7.03, 2.60, 23.22],
		"title": "To stop it rattling", "text": "So one is told. It has never been heard to rattle.\n\nThat is always given as the proof."},
	{"kind": "look", "id": "wax", "name": "Lamps for somebody", "say": "Look at the lamps", "sub": "Butter in them, and nobody's name", "p": Vector3(-5.97, 1.50, 22.26), "reach": 2.4, "toward": Vector3(-6.15, 1.45, 22.94), "wide": 1.1, "box": [-7.14, 1.00, 22.66, -5.26, 2.20, 23.63],
		"title": "Taken one at a time", "text": "One is lighted from the last that was, and carried to whoever it is for.\n\nThere are four things in this house that nobody counts. This is one."},
	{"kind": "look", "id": "back", "name": "Books brought back", "say": "Look at the shelf", "sub": "The top row is late", "p": Vector3(-11.53, 1.50, 19.96), "reach": 2.4, "toward": Vector3(-11.88, 1.45, 20.57), "wide": 1.1, "box": [-12.89, 1.00, 20.07, -11.07, 2.20, 21.43],
		"title": "Late", "text": "The top row is for books kept longer than a hundred years. There is no fine.\n\nThere is a look. People have been known to send a grandchild."},
	{"kind": "look", "id": "keys", "name": "A hundred and eight keys", "say": "Look at the keys", "sub": "Every hook has one", "p": Vector3(-19.96, 1.50, 11.53), "reach": 2.4, "toward": Vector3(-20.57, 1.45, 11.88), "wide": 1.1, "box": [-21.43, 1.00, 11.07, -20.07, 2.20, 12.89],
		"title": "A hundred and seven locks", "text": "It has been thought better not to say which key it is."},
	{"kind": "look", "id": "cloaks", "name": "Five cloaks, wet", "say": "Look at the cloaks", "sub": "Wet to the knee", "p": Vector3(-22.26, 1.50, 5.97), "reach": 2.4, "toward": Vector3(-22.94, 1.45, 6.15), "wide": 1.1, "box": [-23.63, 1.00, 5.26, -22.66, 2.20, 7.14],
		"title": "Every fourth morning", "text": "It has not rained for nine days.\n\nThey hang here until noon, and drip. There is a small gutter cut for it in the sill. The gutter is very old."},
	{"kind": "look", "id": "buns", "name": "Bread, for whoever is late", "say": "Look at the basket", "sub": "There is a cloth over it, to keep it honest", "p": Vector3(-22.26, 1.50, -5.97), "reach": 2.4, "toward": Vector3(-22.94, 1.45, -6.15), "wide": 1.1, "box": [-23.63, 1.00, -7.14, -22.66, 2.20, -5.26],
		"title": "On the way to a lesson", "text": "Any novice on the way to a lesson may take one.\n\nIt has been noticed that there are some who are on the way to a lesson from the Opening until noon."},
	{"kind": "look", "id": "hats", "name": "Hats of reed", "say": "Look at the hats", "sub": "For the courts, in summer", "p": Vector3(-11.53, 1.50, -19.96), "reach": 2.4, "toward": Vector3(-11.88, 1.45, -20.57), "wide": 1.1, "box": [-12.89, 1.00, -21.43, -11.07, 2.20, -20.07],
		"title": "One size", "text": "They fit everybody. That was the difficulty, and it took the hatters at Chumig sixty years."},
	{"kind": "look", "id": "gloves", "name": "Gloves on a string", "say": "Look at the gloves", "sub": "Every one is for the right hand", "p": Vector3(-5.97, 1.50, -22.26), "reach": 2.4, "toward": Vector3(-6.15, 1.45, -22.94), "wide": 1.1, "box": [-7.14, 1.00, -23.63, -5.26, 2.20, -22.66],
		"title": "Thirty-one", "text": "People leave them here when they have stopped looking for the other.\n\nThere is a place where the other ones are kept. It is run by somebody else."},
]
const HOLDS := []
const LIES := [["beads", 8.980, 0.662, 22.150, 20.0, "Put down between two rounds", 1],
	["bun", -22.629, 0.987, -6.498, 40.0, "Still warm on one side", 1], ["bun", -22.646, 0.987, -6.378, 130.0, "The smallest", 1],
	["pen", 11.884, 0.987, -20.344, -40.0, "Reed, and cut for a left hand", 1]]
const HINTS := {
	"turn the wheel": {"kind": "use", "id": "wheel", "name": "A prayer wheel", "sub": "With the right hand"},
	"Listen at the window": {"kind": "use", "id": "listen", "name": "A window with a light behind it", "sub": "There is no door to it that anybody has been shown"},
	"Drink": {"kind": "use", "id": "drink", "name": "A spout, and cups on chains", "sub": "For whoever has just come up the stairs"},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("ro.floor"):
		return
	var f := ShaderMaterial.new()
	f.shader = load("res://longsong/shaders/ls_rings.gdshader")
	for q: Array in [["alb", "stone.chiselled", "albedo"], ["rgh", "stone.chiselled", "roughness"], ["alb2", "stone.chiselled", "albedo"], ["rgh2", "stone.chiselled", "roughness"]]:
		f.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	for q: Array in [["r0", R0], ["course", 0.60], ["slab", 0.98], ["way", 0.95], ["r1", 40.0], ["brass", 0.0], ["joint", 0.014], ["joint_col", Vector3(0.03, 0.028, 0.024)], ["tint", Vector3(0.40, 0.375, 0.345)], ["tint2", Vector3(0.72, 0.66, 0.57)],
			["rough", Vector2(0.75, 0.0)], ["vary", 0.24], ["worn", 0.85], ["track", Vector3(20.25, 0.42, 1.0)], ["track2", Vector3(22.75, 0.22, 0.38)]]:
		f.set_shader_parameter(q[0], q[1])
	m.call("add", "ro.floor", {"mat": f, "gi": Color(0.20, 0.18, 0.15)})
	LsMats.variant(m, "m.terra", "ro.clay", {"tint": "fff0e2", "gain": 1.02, "sat": 0.62})      # (by lamplight the house's clay goes to blood)
	LsMats.variant(m, "m.redd", "ro.red", {"tint": "f0d4c6", "gain": 1.02, "sat": 0.70})
	LsMats.variant(m, "m.glyphs", "ro.glyph", {"tint": Vector3(1.62, 1.46, 1.28), "sat": 0.55})
	LsMats.variant(m, "m.mosa", "ro.mosa", {"tile": Vector2(1.205, 0.69)})
	LsMats.variant(m, "g.oil", "ro.dusk", {})
	LsMats.variant(m, "m.sand", "ro.bun", {"tint": "c88a4a", "gain": 0.9, "tile": 0.7})
	LsMats.variant(m, "p.sky", "ro.glass", {"day": 1.0, "energy": 3.0, "glow": Vector3(0.90, 0.97, 0.86)})
	((m.get("added") as Dictionary)["ro.glass"] as Dictionary)["e"] = 0.0


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [S.pol(21.4, 2.0, 0.1), 180.0])
	_floor(k)
	_inner(k)
	_outer(k)
	_ceiling(k)
	_wheels(k, z)
	z.set_meta("lines", (z.get_meta("lines", {}) as Dictionary).merged({"rope.OneE": ["RopeOneE"], "rope.OneW": ["RopeOneW"], "rope.TwoE": ["RopeTwoE"], "rope.TwoW": ["RopeTwoW"], "always": (z.get_meta("lines", {}) as Dictionary)["Round#%d" % ALWAYS]}))
	_niches(k, m, z)
	_hatches(k, m, z)
	_ropes(k, z)
	for e: float in [1.0, -1.0]:
		_stair(k, z, e)
	_light(k, z)


static func azs(j: int) -> float:
	return 45.0 * j


# ------------------------------------------------------------------ the street
static func _floor(k: Kit) -> void:
	k.band("ro.floor", P._disc(R1 + 0.03, 192), P._disc(R0 - 0.03, 192), 0.0)
	for j in 24:
		Assembly._deck(k, R0 - 0.9, R1 + 1.0, 15.0 * j - 7.5, 15.0 * j + 7.5, 0.0, 0.5)
	# the noon line, from the Assembly's south door to the Red Door
	k.bx("m.brass", -0.018, 0.0, 17.9, 0.018, 0.006, 25.45, 0.0, "b")
	for d in range(205, 236):
		var y := Assembly.noon(d)
		if y > R0 + 0.3 and y < 25.2:
			var w := 0.20 if d % 7 == 0 else 0.085
			k.bx("m.brass", -w, 0.0, y - 0.007, w, 0.0055, y + 0.007, 0.0, "b")


static func inner_run() -> M.Bow:
	return M.Bow.new(Vector2.ZERO, R0, -7.5, 352.5, false, 3.75)


static func _inner(k: Kit) -> void:
	var run := inner_run()
	var ops: Array = []
	for j in 4:
		# (the Assembly's half of the wall is measured at its own face, a metre and eighty further in: the two have to meet in the middle of it)
		ops.append({"az": 90.0 * j, "w": (3.6 if j == 0 else 2.4) * 18.8 / 17.0, "h": 5.4 if j == 0 else 4.4, "y": 0.0, "rise": 3.4 if j == 0 else 2.8, "rev": "m.lime"})
	M.wall(k, "m.brick", run, 0.9, 0.0, SPR + 0.1, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	var g: Array = []
	for j in 4:
		M.band(k, "ro.clay", run, ops[j], 0.0, 0.14, -0.08, 0.0)
		M.band(k, "m.black", run, ops[j], 0.14, 0.42, -0.03, 0.0)
		M.band(k, "ro.clay", run, ops[j], 0.42, 0.50, -0.06, 0.0)
		var c := run.at(90.0 * j)
		var hw := 2.52 if j == 0 else 1.86
		g.append(Vector2(c - hw, c + hw))
	# where the wheels stand: a step of granite, red behind them, a shelf over them
	P.mould(k, "m.gran", run, 0.0, PackedVector2Array([Vector2(0.62, 0), Vector2(0.62, 0.10), Vector2(0.57, 0.14), Vector2(0.57, 0.52), Vector2(0.61, 0.56), Vector2(0.61, 0.64), Vector2(0, 0.64)]), g)
	P.strip(k, "ro.red", run, 0.62, 1.84, 0.026, g)
	P.mould(k, "m.timb", run, 1.80, PackedVector2Array([Vector2(0, 0), Vector2(0.54, 0), Vector2(0.56, 0.03), Vector2(0.56, 0.10), Vector2(0.50, 0.14), Vector2(0, 0.17)]), g)
	P.strip(k, "m.brassl", run, 1.835, 1.875, 0.565, g)
	# the line of writing, broken by nothing but the doors
	var t: Array = []
	for j in 4:
		var c := run.at(90.0 * j)
		var hw := 2.06 if j == 0 else 1.37
		t.append(Vector2(c - hw, c + hw))
	P.strip(k, "ro.glyph", run, 3.42, 3.92, 0.03, t)
	for y: float in [3.38, 3.92]:
		P.strip(k, "ro.clay", run, y - 0.03, y + 0.05, 0.045, t)
	P.mould(k, "ro.clay", run, SPR - 0.42, P.cornice(0.42, 0.22))
	# posts, and what the feet must not pass
	var ps := k.part("ro_post", 60.0)
	ps.lathe("m.lacr", PackedVector2Array([Vector2(0.040, 0.0), Vector2(0.040, 0.06), Vector2(0.026, 0.09), Vector2(0.032, 0.40), Vector2(0.024, 0.78), Vector2(0.038, 1.02), Vector2(0.046, 1.10), Vector2(0.046, 1.17)]), 12)
	for q in 4:
		for i in 10:
			k.put("ro_post", S.turn(45.0 + 90.0 * q + shift(q) + (i - 4.5) * 3.0 * EACH) * Transform3D(Basis.IDENTITY, Vector3(0, 0.635, -R0 - 0.50)))
		for i in 9:
			k.push(S.turn(45.0 + 90.0 * q + shift(q) + (i - 4.0) * 3.0 * EACH))
			k.sol_box(-1.40, 0.0, -R0 - 0.60, 1.40, 1.98, -R0 + 0.2)
			k.pop()
	for j in 4:
		for e: float in [-1.0, 1.0]:
			k.push(S.turn(90.0 * j + e * rad_to_deg((2.42 if j == 0 else 1.78) / R0 + 0.45 / (R0 + 0.6))))
			k.sol_box(-0.45, 0.0, -R0 - 0.60, 0.45, 1.98, -R0 + 0.2)
			k.pop()


static func shift(q: int) -> float:      # (the great door takes more room than the others)
	return 0.9 if q == 0 else (-0.9 if q == 3 else 0.0)


static func out_run() -> M.Bow:
	return M.Bow.new(Vector2.ZERO, R1, -7.5, 352.5, true, 3.75)


## the eight doors in the outer wall: [w, h, rise, how thick the wall is there]
static func way(j: int) -> Array:
	return [[6.0, 6.0, 3.6, 0.72], [3.0, 4.2, 2.6, 1.02], [3.0, 3.8, 2.4, 1.72], [3.0, 4.2, 2.6, 1.02], [3.0, 4.4, 2.7, 1.92], [3.0, 4.2, 2.6, 1.02], [3.0, 3.8, 2.4, 1.72], [3.0, 4.2, 2.6, 1.02]][j]


static func _outer(k: Kit) -> void:
	var run := out_run()
	var ops: Array = []
	var hs: Array = []
	var g: Array = []
	for j in 8:
		var w: Array = way(j)
		ops.append({"az": azs(j), "w": w[0], "h": w[1], "y": 0.0, "rise": w[2], "rev": "m.lime", "deep": w[3]})
		var c := run.at(azs(j))
		g.append(Vector2(c - float(w[0]) * 0.5 - 0.50, c + float(w[0]) * 0.5 + 0.50))
	for q: Array in HATCHES:
		var o := {"az": q[0], "w": 1.9, "y": 0.96, "h": 1.86, "rise": 1.12, "deep": 0.62, "fill": "m.limes", "fill_d": 0.62, "shut": true, "rev": "m.lime", "trim": ["ro.clay", 0.075, 0.035]}
		if q[1] == "window":
			o.merge({"fill": "p.bone", "fill_d": 0.34, "net": "x.wheel", "net_d": 0.20}, true)
		elif q[1] == "shut":
			o.merge({"fill": "p.pane", "fill_d": 0.40}, true)
		hs.append(o)
	for a: float in [22.5, 157.5, 202.5, 337.5]:
		var c := run.at(a)
		g.append(Vector2(c - 1.56, c + 1.56))
		ops.append({"az": a, "w": 2.9, "y": 0.52, "h": 3.3, "rise": 2.1, "deep": 0.62, "fill": "m.limeg", "fill_d": 0.62, "shut": true, "rev": "m.lime", "trim": ["ro.clay", 0.10, 0.04]})
	for a: float in [114.08, 245.92]:
		ops.append({"az": a, "w": 1.1, "h": 2.75, "y": 0.0, "rise": 1.35, "rev": "m.lime", "deep": 1.15})
		var c := run.at(a)
		g.append(Vector2(c - 0.72, c + 0.72))
	M.wall(k, "m.lime", run, 1.0, 0.0, SPR + 0.1, ops + hs, {"revkey": "m.lime", "sillkey": "m.hone"})
	for j in 8:
		var op: Dictionary = ops[j]
		M.band(k, "ro.clay", run, op, 0.0, 0.11, -0.07, 0.0)
		M.band(k, "m.black", run, op, 0.11, 0.40, -0.022, 0.0)
		M.band(k, "ro.clay", run, op, 0.40, 0.48, -0.05, 0.0)
		if j > 0:      # its sign
			k.put(P.sigil(k, OVER[j], "ro.clay"), S.turn(azs(j)) * Transform3D(Basis.IDENTITY.scaled(Vector3(0.92, 0.92, 1.2)), Vector3(0, float(op["h"]) + 1.02, -R1 + 0.012)))
	for q: int in [12, 13]:
		M.band(k, "m.black", run, ops[q], 0.0, 0.15, -0.018, 0.0)
		M.band(k, "ro.clay", run, ops[q], 0.15, 0.20, -0.035, 0.0)
	# a dado of red wash, a line over it
	P.strip(k, "ro.mosa", run, 0.20, 0.89, 0.022, g)
	P.strip(k, "m.brassl", run, 0.885, 0.915, 0.030, g)
	P.mould(k, "m.gran", run, 0.0, P.skirting(0.22, 0.05), g)
	P.mould(k, "m.mold", run, SPR - 0.34, P.cornice(0.34, 0.18))


static func _ceiling(k: Kit) -> void:
	var pr := PackedVector2Array()
	for i in 15:
		var t := 1.0 - 2.0 * i / 14.0
		pr.append(Vector2(RM + t * (R1 - R0) * 0.5, SPR + RISE * (1.0 - t * t)))
	k.lathe("m.lime", pr, 96, 0.0, TAU, true)
	var p := k.part("ro_rib", 0.0)
	M.rib(p, "ro.clay", Vector3(0, SPR, 0), Vector3(0, 0, 1), R1 - R0 - 0.05, RISE - 0.16, 0.34, 0.24, {"feet": 0.46, "solid": false, "n": 14})
	for e: float in [-1.0, 1.0]:
		var zz := e * 2.4
		p.taper("ro.clay", _sq(0, zz - e * 0.03, 0.10, 0.03), SPR - 0.98, _sq(0, zz - e * 0.17, 0.23, 0.19), SPR - 0.52, {"bot": true, "top": false})
		p.bx("ro.clay", -0.25, SPR - 0.52, minf(zz + e * 0.02, zz - e * 0.38), 0.25, SPR - 0.44, maxf(zz + e * 0.02, zz - e * 0.38), 0.012)
	for j in 24:
		k.put("ro_rib", S.turn(15.0 * j + 7.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -RM)))
	# at every door a piece of the day: six-sided, framed in clay
	var w := k.part("ro_well", 0.0)
	w.flat("ro.glass", P._disc(0.90, 6), 7.52, false)
	w.prism("ro.clay", P._disc(1.06, 6), 7.30, 8.1, {"top": false})
	w.band("ro.clay", P._disc(1.06, 6), P._disc(0.86, 6), 7.30, false)
	w.prism("m.mold", P._disc(0.86, 6), 7.30, 7.53, {"in": true, "top": false})
	for j in 3:
		w.push(w.at(Vector3.ZERO, TAU * j / 6.0))
		w.bx("m.brz2", -0.88, 7.455, -0.022, 0.88, 7.51, 0.022, 0.0, "tew")
		w.pop()
	for j in 8:
		k.put("ro_well", S.turn(azs(j)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -RM)))


static func _sq(x: float, z: float, a: float, b: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x - a, z - b), Vector2(x + a, z - b), Vector2(x + a, z + b), Vector2(x - a, z + b)])


# ------------------------------------------------------------------ a hundred and eight wheels
static func wheel_az(j: int) -> float:
	var q := j / 27
	return 45.0 + 90.0 * q + shift(q) + (j % 27 - 13) * EACH


static func _wheels(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var xs: Array = []
	for j in 108:
		xs.append(S.turn(wheel_az(j)) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -R0 - 0.305)))
	P.prayer_wheels(z, k, "Round", xs, {"y": WY})
	# over each a sign: sixteen kinds, never twice running, never in the same order
	var last := -1
	var before := -1
	for j in 108:
		var s := (j * 7 + (j / 16) * 5 + (j * j / 11)) % 16
		while s == last or s == before:
			s = (s + 3) % 16
		before = last
		last = s
		k.put(P.sigil(k, s, "ro.clay"), S.turn(wheel_az(j)) * Transform3D(Basis(Vector3.UP, PI).scaled(Vector3(0.80, 0.80, 1.0)), Vector3(0, 2.60, -R0 - 0.008)))
	# whoever goes by with the wheels at their right hand turns them in passing. The eighty-first does not wait for that
	var spin: Callable = z.get_meta("wheels_Round")
	var st := {"was": Vector3.ZERO, "t": 0.0, "j": -1}
	z.tick(func(dt: float) -> void:
		spin.call(ALWAYS, 1.15)
		var lp: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		var d := lp - (st["was"] as Vector3)
		st["was"] = lp
		var r := Vector2(lp.x, lp.z).length()
		if absf(lp.y) > 0.6 or r < R0 + 0.4 or r > R0 + 1.45 or dt <= 0.0 or d.length() > 1.0:
			return
		var on := Vector3(-lp.z, 0, lp.x).normalized()      # (eastward from the north: the way one goes)
		var v := d.dot(on) / dt
		if v > 0.45:
			var az := fposmod(rad_to_deg(atan2(lp.x, -lp.z)), 360.0)
			for j in 108:
				if absf(wrapf(wheel_az(j) - az, -180.0, 180.0)) < EACH * 0.55 and j != int(st["j"]):
					st["j"] = j
					spin.call(j, 3.4)
					host.call("sound", "wheel", (z.transform as Transform3D) * S.pol(R0, wheel_az(j), 1.1), 0.25)
					break
		elif v < -0.9:
			st["t"] = float(st["t"]) + dt
			if float(st["t"]) > 5.0 and not bool(host.call("has", "widdershins")):
				host.call("set_flag", "widdershins")
				host.call("toast", "The other way round", "With the right hand to the wheels. Somebody has stood aside for one, and is looking at the ceiling.", 7.0))


# ------------------------------------------------------------------ four niches between the doors
static func _niches(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	# the week, on seven boards
	k.push(S.turn(22.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1 - 0.60)))
	k.bx("m.timb", -1.42, 2.02, 0.0, 1.42, 2.10, 0.06, 0.01, "n")
	var wk := [8, 15, 2, 6, 3, 10, 9]
	for j in 7:
		var x := -1.14 + 0.38 * j
		k.tube("m.iron", PackedVector3Array([Vector3(x, 2.04, 0.05), Vector3(x, 2.04, 0.10), Vector3(x, 1.97, 0.10)]), 0.006, 5)
		k.bx("m.maho", x - 0.155, 1.22, 0.055, x + 0.155, 1.96, 0.085, 0.008)
		k.put(P.sigil(k, wk[j], "m.brassl", false), Transform3D(Basis.IDENTITY.scaled(Vector3(0.25, 0.25, 0.4)), Vector3(x, 1.72, 0.087)))
		for i in 4:
			k.quad("m.parch", Vector3(x - 0.10, 1.50 - 0.06 * i, 0.0862), Vector3(x + 0.10 - 0.03 * ((i + j) % 3), 1.50 - 0.06 * i, 0.0862), Vector3(x + 0.10 - 0.03 * ((i + j) % 3), 1.516 - 0.06 * i, 0.0862), Vector3(x - 0.10, 1.516 - 0.06 * i, 0.0862), Vector3.BACK)
	k.pop()
	var rg := Kit.new()
	rg.lathe("m.gilt", PackedVector2Array([Vector2(0.150, -0.010), Vector2(0.162, 0.0), Vector2(0.150, 0.010), Vector2(0.138, 0.0), Vector2(0.150, -0.010)]), 32)
	var ring: Node3D = z.mover("Today", rg)
	var today := func(d: int, _h: float) -> void:
		ring.transform = S.turn(22.5) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-1.14 + 0.38 * posmod(d, 7), 1.72, -R1 - 0.60 + 0.10))
	today.call(0, 8.4)
	z.set_meta("week", today)
	# water for whoever has just come up
	k.push(S.turn(337.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1 - 0.60)))
	k.put(P.sigil(k, 4, "ro.clay"), Transform3D(Basis.IDENTITY.scaled(Vector3(0.9, 0.9, 1.4)), Vector3(0, 2.10, 0.0)))
	k.tube("m.brz", Kit.bend(PackedVector3Array([Vector3(0, 1.52, 0.0), Vector3(0, 1.52, 0.20), Vector3(0, 1.44, 0.24)]), 0.05, 4), PackedFloat32Array([0.030, 0.028, 0.026, 0.024, 0.024, 0.022, 0.022]).slice(0, Kit.bend(PackedVector3Array([Vector3(0, 1.52, 0.0), Vector3(0, 1.52, 0.20), Vector3(0, 1.44, 0.24)]), 0.05, 4).size()), 10)
	k.tube("water", PackedVector3Array([Vector3(0, 1.45, 0.24), Vector3(0, 1.10, 0.262), Vector3(0, 0.80, 0.27)]), PackedFloat32Array([0.012, 0.009, 0.008]), 8)
	k.pop()
	P.basin(k, S.pol(R1 + 0.30, 337.5, 0.0), 0.46, 0.84, "m.hone", {"w": 0.13, "low": 0.09})
	var cup := k.part("ro_cup", 40.0)
	cup.lathe("m.brassd", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.028, 0.0), Vector2(0.038, 0.05), Vector2(0.040, 0.075), Vector2(0.036, 0.075), Vector2(0.026, 0.012), Vector2(0.0, 0.010)]), 14)
	for a: float in [-0.42, 0.40, 0.52]:
		k.put("ro_cup", S.turn(337.5) * Transform3D(Basis.IDENTITY, Vector3(a, 0.84, -R1 - 0.02 + absf(a) * 0.25 - 0.18)))
	z.use(S.pol(R1 - 0.35, 337.5, 1.15), "Drink", func() -> void:
		host.call("sound", "water", (z.transform as Transform3D) * S.pol(R1 + 0.2, 337.5, 1.0), 0.8)
		host.call("toast", "Very cold", "It tastes of the inside of the mountain. There is nothing the matter with it. It is tasted every morning by somebody whose work that is.", 7.0),
		{"sub": "For whoever has just come up the stairs", "reach": 2.2, "toward": S.pol(R1 + 0.2, 337.5, 1.0), "id": "drink", "box": Assembly._box(S.pol(R1 + 0.30, 337.5, 0.5), 0.62)})
	# whoever walks it all day long
	k.push(S.turn(157.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1 - 0.60)))
	k.bx("m.timb", -1.44, 0.52, 0.0, 1.44, 0.66, 0.60, 0.012, "n")
	k.put(P.cushion(k, "c.maro", false), k.at(Vector3(0.75, 0.66, 0.30)))
	var bw := k.part("ro_bowl", 50.0)
	bw.lathe("m.maho", PackedVector2Array([Vector2(0.07, 0.0), Vector2(0.075, 0.02), Vector2(0.15, 0.08), Vector2(0.185, 0.155), Vector2(0.172, 0.155), Vector2(0.13, 0.075), Vector2(0.0, 0.045)]), 24)
	for q: Array in [[-0.95, 26, 0.066], [-0.42, 82, 0.058]]:
		k.put("ro_bowl", k.at(Vector3(q[0], 0.66, 0.32)))
		for i in int(q[1]) / 2:
			var a := i * 2.4
			var r := 0.135 * sqrt((i + 0.5) / (float(q[1]) * 0.5))
			k.ball("m.grand" if i % 3 > 0 else "m.white", Vector3(float(q[0]) + cos(a) * r, 0.66 + float(q[2]) + 0.022 * (1.0 - r / 0.14) + (0.03 if int(q[1]) > 50 else 0.0), 0.32 + sin(a) * r), 0.019, 6, 0.7)
	k.pop()
	# the house before this one, cut from memory
	k.push(S.turn(202.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1 - 0.60)))
	k.bx("m.chis", -1.18, 0.86, 0.0, 1.18, 2.62, 0.10, 0.02, "n")
	k.bx("m.gran", -1.30, 0.52, 0.0, 1.30, 0.86, 0.26, 0.02, "n")
	for h: Array in [[[-1.10, 1.02], [-0.72, 1.62], [-0.44, 1.46], [-0.08, 2.40], [0.30, 1.92], [0.56, 2.12], [1.10, 1.10], [1.10, 0.94], [-1.10, 0.94]]]:
		var poly := PackedVector2Array()
		for q: Array in h:
			poly.append(Vector2(q[0], q[1]))
		P.relief(k, "m.chis", poly, 0.10, 0.012, 0.006)
	for q: Array in [[-0.62, 1.06, 0.40, 0.26], [-0.22, 1.06, 0.62, 0.42], [0.40, 1.06, 0.36, 0.30], [-0.40, 1.34, 0.34, 0.24], [0.00, 1.50, 0.42, 0.30], [0.36, 1.38, 0.28, 0.22], [0.08, 1.82, 0.26, 0.24]]:
		P.relief(k, "m.chis", P._r(q[0], q[1], float(q[0]) + float(q[2]), float(q[1]) + float(q[3])), 0.112, 0.034, 0.008)
		for i in 3:
			var x := float(q[0]) + float(q[2]) * (i + 0.6) / 3.2
			k.quad("m.chisd", Vector3(x, float(q[1]) + float(q[3]) * 0.50, 0.1465), Vector3(x + 0.035, float(q[1]) + float(q[3]) * 0.50, 0.1465), Vector3(x + 0.032, float(q[1]) + float(q[3]) * 0.78, 0.1465), Vector3(x + 0.003, float(q[1]) + float(q[3]) * 0.78, 0.1465), Vector3.BACK)
	k.lathe_z("m.bas", Vector3(0.09, 1.10, 0.142), 0.055, 0.006, 20)
	k.pop()
	for a: float in [157.5, 202.5]:
		k.push(S.turn(a))
		k.sol_box(-1.4, 0.0, -R1 - 0.65, 1.4, 0.88, -R1 - 0.02)
		k.pop()


# ------------------------------------------------------------------ sixteen hatches: what a street has instead of shops
## [azimuth, what it is, the two words on its board]
const HATCHES := [
	[15.0, "lamps", "LAMPS", "OIL WICK"], [30.0, "inks", "INK", "BLACK RED"], [60.0, "letters", "LETTERS", "ROADS"], [75.0, "window", "NIGHT", "QUIET"],
	[105.0, "wash", "HANDS", "WATER"], [120.0, "shoes", "SHOES", "MENDED"], [150.0, "eyes", "GLASSES", "READING"], [165.0, "shut", "CLOSED", ""],
	[195.0, "wax", "LAMPS", "FOR SOMEBODY"], [210.0, "back", "BOOKS", "BROUGHT BACK"], [240.0, "keys", "KEYS", "WARDEN"], [255.0, "cloaks", "CLOAKS", "WET"],
	[285.0, "buns", "BREAD", "NOVICES"], [300.0, "window", "NIGHT", "QUIET"], [330.0, "hats", "HATS", "SUMMER"], [345.0, "gloves", "GLOVES", "RIGHT"],
]


static func _hatches(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var arm := k.part("ro_arm", 0.0)
	arm.bx("m.iron", -0.04, -0.16, 0.0, 0.04, 0.10, 0.02, 0.004, "n")
	arm.tube("m.iron", PackedVector3Array([Vector3(0, 0.04, 0.0), Vector3(0, 0.05, 0.30), Vector3(0, 0.02, 0.50), Vector3(0, -0.01, 0.50)]), 0.013, 6)
	arm.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, -0.13, 0.0), Vector3(0, -0.10, 0.22), Vector3(0, 0.045, 0.34)]), 0.12, 4), 0.009, 6)
	# a hatch: its counter on two brackets, and two shutters folded back
	var c := k.part("ro_hatch", 0.0)
	c.bx("m.timb", -1.07, 0.925, -0.02, 1.07, 0.985, 0.21, 0.014)
	for e: float in [-1.0, 1.0]:
		c.bx("m.beam", e * 0.80 - 0.035, 0.66, 0.0, e * 0.80 + 0.035, 0.925, 0.05, 0.006, "n")
	var sh := k.part("ro_shutter", 0.0)
	for i in 3:
		sh.bx("m.pale", -0.235 + 0.157 * i, 0.0, 0.0, -0.235 + 0.157 * i + 0.153, 1.20, 0.026, 0.004, "n")
	for y: float in [0.18, 0.96]:
		sh.bx("m.beam", -0.235, y, 0.026, 0.235, y + 0.09, 0.046, 0.005, "n")
		sh.bx("m.iron", -0.250, y + 0.028, 0.046, 0.10, y + 0.062, 0.052, 0.0, "n")
	for i in HATCHES.size():
		var q: Array = HATCHES[i]
		var what: String = q[1]
		k.push(S.turn(q[0]) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1)))
		var side := 1.0 if i % 2 == 0 else -1.0
		P.tablet(k, m, Vector3(-side * 1.36, 2.46, 0.012), 0.46, q[2], q[3])
		if what != "window" and what != "shut":
			k.put("ro_hatch", Transform3D.IDENTITY)
			k.sol_box(-1.07, 0.60, -0.02, 1.07, 0.985, 0.21)
			for e: float in [-1.0, 1.0]:
				k.put("ro_shutter", k.at(Vector3(e * 1.32, 0.99, 0.022 + 0.004 * e)))
			_goods(k, m, what)
		elif what == "shut":
			_barred(k)
		else:
			k.bx("m.hone", -1.05, 0.90, -0.02, 1.05, 0.96, 0.10, 0.012)
			var at := S.pol(R1 - 0.4, q[0], 1.5)
			var first := i < 8
			z.use(at, "Listen at the window", func() -> void:
				host.call("sound", "paper", (z.transform as Transform3D) * S.pol(R1 + 0.3, q[0], 1.4), 0.6)
				if first:
					host.call("toast", "Somebody turns a page", "After about as long as it takes to read one, somebody turns a page.", 7.0)
				else:
					host.call("toast", "Somebody turns a page", "After a while the same page is turned back.", 7.0),
				{"sub": "There is no door to it that anybody has been shown", "reach": 2.0, "toward": S.pol(R1 + 0.2, q[0], 1.6), "id": "listen%d" % i, "name": "A window with a light behind it", "box": Assembly._box(S.pol(R1 + 0.16, q[0], 1.85), 0.75)})
		k.pop()


## a closed shutter that fits its arch, with light round it, and a bar
static func _barred(k: Kit) -> void:
	k.bx("m.hone", -1.05, 0.90, -0.02, 1.05, 0.96, 0.10, 0.012)
	for e: float in [-1.0, 1.0]:
		var poly := PackedVector2Array()
		var x0 := 0.012
		var x1 := 0.925
		poly.append(Vector2(e * x0, 0.975))
		poly.append(Vector2(e * x1, 0.975))
		for i in 9:
			var x := lerpf(x1, x0, i / 8.0)
			poly.append(Vector2(e * x, 0.96 + 1.86 - 1.12 * pow(x / 0.95, 2.0) - 0.028))
		if e < 0.0:
			poly.reverse()
		P.slab(k, "m.timb", poly, -0.14, -0.10)
		for y: float in [1.16, 1.62]:
			k.bx("m.iron", minf(e * 0.10, e * 0.92), y, -0.10, maxf(e * 0.10, e * 0.92), y + 0.05, -0.092, 0.0, "n")
	k.bx("m.beamd", -1.04, 1.36, -0.085, 1.04, 1.47, 0.045, 0.014)
	for e: float in [-1.0, 1.0]:
		k.bx("m.iron", e * 1.02 - 0.03, 1.30, 0.0, e * 1.02 + 0.03, 1.53, 0.062, 0.006, "n")
	k.lathe_z("m.iron", Vector3(0.0, 1.415, 0.045), 0.045, 0.018, 12)


static func _shelf(k: Kit, y: float, d := 0.26, w := 0.92) -> void:
	k.bx("m.beam", -w, y - 0.030, -0.62, w, y, -0.62 + d, 0.005, "n")


## what is in each, in its own frame: the counter's top is y 0.985, the back z -0.62, the wall's face z 0
static func _goods(k: Kit, m: RefCounted, what: String) -> void:
	var R := RandomNumberGenerator.new()
	R.seed = what.hash()
	match what:
		"lamps":
			_shelf(k, 1.46)
			_shelf(k, 1.92, 0.22, 0.62)
			if not k.has_part("ro_chim"):
				var p := k.part("ro_chim", 40.0)
				p.lathe("glass", PackedVector2Array([Vector2(0.030, 0.0), Vector2(0.034, 0.03), Vector2(0.052, 0.09), Vector2(0.036, 0.16), Vector2(0.028, 0.27)]), 14)
				p.lathe("m.brass", PackedVector2Array([Vector2(0.034, 0.0), Vector2(0.036, 0.012), Vector2(0.031, 0.02)]), 14)
				var o := k.part("ro_can", 40.0)
				o.lathe("m.brassd", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.095, 0.0), Vector2(0.10, 0.02), Vector2(0.10, 0.17), Vector2(0.05, 0.23), Vector2(0.022, 0.245), Vector2(0.022, 0.275), Vector2(0.0, 0.28)]), 20)
				o.tube("m.brassd", Kit.bend(PackedVector3Array([Vector3(0.09, 0.10, 0), Vector3(0.17, 0.20, 0), Vector3(0.24, 0.30, 0)]), 0.06, 3), 0.009, 6)
				o.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(-0.10, 0.05, 0), Vector3(-0.17, 0.06, 0), Vector3(-0.17, 0.17, 0), Vector3(-0.09, 0.18, 0)]), 0.04, 3), 0.007, 6)
			for i in 9:
				k.put("ro_chim", k.at(Vector3(-0.80 + 0.20 * i, 1.46, -0.50 + 0.03 * (i % 2)), i * 0.7))
			for i in 5:
				k.put("ro_chim", k.at(Vector3(-0.44 + 0.22 * i, 1.92, -0.52), i * 0.7))
			for q: Array in [[-0.62, -0.34, 0.5], [-0.28, -0.40, 0.2], [0.06, -0.30, 0.9]]:
				k.put("ro_can", k.at(Vector3(q[0], 0.985, q[1]), q[2]))
			for i in 4:      # coils of wick
				k.tube("m.rope", P.circle(0.085 - 0.004 * i, 1.0 + 0.026 * i, 18, Vector2(0.62, -0.30)), 0.013, 5)
			for i in 7:
				k.put(P.butter(k), k.at(Vector3(-0.84 + 0.115 * i, 0.985, -0.04 + 0.012 * (i % 3)), i))
		"inks":
			_shelf(k, 1.50)
			for i in 8:
				k.put(P.jar(k, 0.075, 0.17, "m.bas" if i != 5 else "m.lacr", true), k.at(Vector3(-0.74 + 0.21 * i, 1.50, -0.48)))
			k.put(P.jar(k, 0.17, 0.30, "m.bas", false), k.at(Vector3(-0.30, 0.985, -0.33)))
			_turned(k, "m.bas", Vector3(-0.30, 1.235, -0.33), PackedVector2Array([Vector2(0.105, 0.0), Vector2(0.0, 0.002)]), 20)
			k.put(P.jar(k, 0.12, 0.22, "m.lacr", true), k.at(Vector3(0.10, 0.985, -0.36)))
			k.bx("m.brass", 0.045, 1.07, -0.250, 0.155, 1.15, -0.232, 0.004)      # its lock
			k.tube("m.brass", PackedVector3Array([Vector3(-0.27, 1.22, -0.30), Vector3(-0.16, 1.40, -0.20)]), 0.007, 6)      # the spoon
			k.ball("m.brass", Vector3(-0.275, 1.215, -0.305), 0.024, 8, 0.5)
			for i in 7:
				k.tube("m.reed", PackedVector3Array([Vector3(0.56 + 0.012 * cos(i * 0.9), 1.0, -0.30 + 0.012 * sin(i * 0.9)), Vector3(0.56 + 0.05 * cos(i * 0.9), 1.24 + 0.02 * (i % 3), -0.30 + 0.05 * sin(i * 0.9))]), 0.0045, 5)
			_turned(k, "m.pot", Vector3(0.56, 0.985, -0.30), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.05, 0.0), Vector2(0.058, 0.12), Vector2(0.052, 0.12), Vector2(0.045, 0.01), Vector2(0.0, 0.01)]), 16)
			for i in 9:
				k.bx("m.parch", 0.30 + R.randf_range(-0.01, 0.01), 0.985 + 0.004 * i, -0.17 + R.randf_range(-0.01, 0.01), 0.52 + R.randf_range(-0.01, 0.01), 0.989 + 0.004 * i, 0.12, 0.0, "b")
			for i in 5:      # rings it has left
				k.push(k.at(Vector3(-0.72 + 0.16 * i, 0.9862, 0.02 + 0.05 * (i % 2))))
				k.band("m.bas", P._disc(0.050 + 0.004 * i, 22), P._disc(0.045 + 0.004 * i, 22), 0.0)
				k.pop()
		"letters":
			var nx := 9
			var ny := 6
			var cw := 1.72 / nx
			var ch := 0.98 / ny
			for i in nx + 1:
				k.bx("m.maho", -0.86 + cw * i - 0.006, 1.06, -0.60, -0.86 + cw * i + 0.006, 1.06 + ch * ny, -0.36, 0.0, "nbt")
			for j in ny + 1:
				k.bx("m.maho", -0.866, 1.06 + ch * j - 0.006, -0.60, 0.866, 1.06 + ch * j + 0.006, -0.355, 0.0, "n")
			for j in ny:
				for i in nx:
					var x := -0.86 + cw * (i + 0.5)
					var y := 1.066 + ch * j
					k.bx("m.brassl", x - 0.028, y - 0.010, -0.356, x + 0.028, y + 0.002, -0.350, 0.0, "n")
					if i == 6 and j == 3:      # (Voth)
						_turned(k, "m.white", Vector3(x, y, -0.42), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.03, 0.0), Vector2(0.056, 0.014), Vector2(0.052, 0.016), Vector2(0.026, 0.005), Vector2(0.0, 0.005)]), 18)
						continue
					var n := 7 if i == 2 and j == 2 or i == 3 and j == 4 else R.randi_range(0, 3)
					for t in n:
						var xx := x - 0.07 + 0.020 * t + R.randf_range(0.0, 0.006)
						var lean := R.randf_range(0.0, 0.03)
						var h := R.randf_range(0.085, 0.13)
						var f := PackedVector3Array([Vector3(xx, y, -0.385), Vector3(xx + 0.004, y, -0.385), Vector3(xx + lean + 0.004, y + h, -0.385), Vector3(xx + lean, y + h, -0.385)])
						k.quad("m.parch" if t % 3 > 0 else "c.white", f[0], f[0] + Vector3(0, 0, -0.2), f[3] + Vector3(0, 0, -0.2), f[3], Vector3(-1, 0, 0))
						k.quad("m.parch" if t % 3 > 0 else "c.white", f[1], f[1] + Vector3(0, 0, -0.2), f[2] + Vector3(0, 0, -0.2), f[2], Vector3(1, 0, 0))
						k.quad("m.parch", f[0], f[1], f[2], f[3], Vector3.BACK)
			for i in 6:      # one tied up to go
				k.bx("m.parch", 0.20, 0.985 + 0.012 * i, -0.16, 0.46, 0.995 + 0.012 * i, 0.03, 0.0, "b")
			k.bx("c.saff", 0.32, 0.984, -0.162, 0.335, 1.062, 0.032, 0.0, "b")
			_turned(k, "m.lacr", Vector3(0.3275, 1.061, -0.065), PackedVector2Array([Vector2(0.028, 0.0), Vector2(0.024, 0.008), Vector2(0.0, 0.010)]), 14)
			k.bx("m.brassd", -0.62, 0.985, -0.24, -0.24, 1.17, -0.02, 0.012)
			k.bx("m.bas", -0.54, 1.168, -0.145, -0.32, 1.172, -0.115, 0.0)
		"wash":
			_turned(k, "m.brz2", Vector3(-0.28, 0.985, -0.22), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.11, 0.012), Vector2(0.22, 0.08), Vector2(0.255, 0.135), Vector2(0.265, 0.14), Vector2(0.245, 0.14), Vector2(0.21, 0.09), Vector2(0.0, 0.055)]), 32)
			k.push(k.at(Vector3(-0.28, 1.092, -0.22)))
			k.flat("water", P._disc(0.226, 28), 0.0)
			k.pop()
			k.put(P.jar(k, 0.13, 0.34, "m.brassd", false), k.at(Vector3(0.20, 0.985, -0.34)))
			k.bx("m.white", 0.42, 0.985, -0.20, 0.58, 1.0, -0.08, 0.006)
			for y: float in [1.72, 2.18]:
				k.tube("m.brass", PackedVector3Array([Vector3(-0.80 if y < 2.0 else -0.56, y, -0.44), Vector3(0.80 if y < 2.0 else 0.56, y, -0.44)]), 0.010, 7, true)
			for i in 19:
				var up := i >= 11
				var x := -0.70 + 0.14 * i if not up else -0.49 + 0.14 * (i - 11)
				_towel(k, "c.white" if i != 13 else "c.grey", Vector3(x, 1.735 if not up else 2.195, -0.44), 0.115, 0.36 + 0.05 * ((i * 5) % 3))
		"shoes":
			_shelf(k, 1.40, 0.34)
			_shelf(k, 1.78, 0.34, 0.80)
			var p := _sandal(k)
			for i in 11:
				var up := i > 5
				var x := -0.76 + 0.29 * i if not up else -0.58 + 0.29 * (i - 6)
				for e: float in [-1.0, 1.0]:
					k.put(p, k.at(Vector3(x + e * 0.055, 1.40 if not up else 1.78, -0.56), R.randf_range(-0.05, 0.05)))
			k.bx("m.timb", -0.10, 0.985, -0.34, 0.04, 1.14, -0.20, 0.008)      # the last, and one on it
			k.put(p, k.at(Vector3(-0.03, 1.15, -0.40)))
			k.tube("m.maho", PackedVector3Array([Vector3(0.30, 1.0, -0.14), Vector3(0.52, 1.0, -0.06)]), 0.013, 7, true)
			k.bx("m.iron", 0.505, 0.986, -0.10, 0.55, 1.022, 0.0, 0.006)
			for i in 14:
				k.ball("m.brass", Vector3(-0.60 + R.randf_range(-0.05, 0.05), 0.99, -0.14 + R.randf_range(-0.05, 0.05)), 0.006, 4)
			_turned(k, "m.pot", Vector3(-0.36, 0.985, -0.18), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.045, 0.0), Vector2(0.06, 0.05), Vector2(0.055, 0.05), Vector2(0.0, 0.035)]), 14)
		"eyes":
			k.bx("m.maho", -0.86, 1.10, -0.61, 0.86, 2.12, -0.59, 0.006, "n")
			if not k.has_part("ro_eyes"):
				var p := k.part("ro_eyes", 30.0)
				for e: float in [-1.0, 1.0]:
					p.tube("m.brass", _ring(Vector3(e * 0.034, 0, 0.012), 0.024), 0.0024, 5)
					p.lathe_z("glass", Vector3(e * 0.034, 0, 0.011), 0.023, 0.002, 16)
				p.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(-0.011, 0.004, 0.012), Vector3(0, 0.013, 0.016), Vector3(0.011, 0.004, 0.012)]), 0.01, 3), 0.0024, 5)
				p.tube("m.brass", PackedVector3Array([Vector3(0, 0.016, 0.0), Vector3(0, 0.018, 0.030)]), 0.003, 5, true)
			for i in 40:
				k.put("ro_eyes", k.at(Vector3(-0.77 + 0.171 * (i % 10), 1.96 - 0.17 * (i / 10), -0.59)) * Transform3D(Basis.IDENTITY.scaled(Vector3(1.45, 1.45, 1.45)), Vector3.ZERO))
			P.tablet(k, m, Vector3(-0.50, 1.16, -0.18), 0.34, "READ", "ONE LINE", 0.0)
			k.bx("m.timb", -0.62, 0.985, -0.30, -0.38, 1.03, -0.16, 0.006)
			k.lathe_z("glass", Vector3(0.26, 1.13, -0.22), 0.095, 0.012, 28)
			k.tube("m.brass", _ring(Vector3(0.26, 1.13, -0.214), 0.097), 0.007, 6)
			k.tube("m.brass", PackedVector3Array([Vector3(0.26, 0.985, -0.215), Vector3(0.26, 1.035, -0.215)]), 0.008, 7)
			_turned(k, "m.brassd", Vector3(0.26, 0.985, -0.215), PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.03, 0.014), Vector2(0.0, 0.016)]), 20)
		"wax":
			for t in 3:
				k.bx("m.lacr", -0.86, 0.985 if t == 0 else 1.10 + 0.13 * (t - 1), -0.62, 0.40, 1.10 + 0.13 * t, -0.24 - 0.12 * t, 0.006, "nb")
				for i in 9:
					var pp := Vector3(-0.79 + 0.14 * i, 1.10 + 0.13 * t, -0.30 - 0.12 * t)
					if (i * 5 + t * 3) % 7 == 0:
						continue
					k.put(P.butter(k), k.at(pp))
			P.light_butter(k, Vector3(-0.09, 1.36, -0.54))
			k.put(P.jar(k, 0.16, 0.34, "m.timb", false), k.at(Vector3(0.64, 0.985, -0.36)))
			_turned(k, "m.days", Vector3(0.64, 1.28, -0.36), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.06, 0.03), Vector2(0.0, 0.045)]), 16)
			k.tube("m.pale", PackedVector3Array([Vector3(0.66, 1.28, -0.34), Vector3(0.76, 1.48, -0.24)]), 0.010, 6, true)
			for i in 5:
				k.put(P.butter(k), k.at(Vector3(0.36 + 0.09 * (i % 3), 0.985, -0.02 - 0.09 * (i / 3)), i))
		"back":
			k.push(k.at(Vector3(0, 0.985, -0.62)))
			P.pecha_rack(k, 1.80, 1.02, {"d": 0.42, "base": 0.02, "cell": [0.36, 0.235], "gaps": 0.30, "seed": 21, "solid": false, "key": "m.maho"})
			k.pop()
			for i in 4:
				k.put(P.pecha(k, 0.16, 0.09, P.WRAPS[i % P.WRAPS.size()], 0.46), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.12 * i - 0.2), Vector3(-0.48 + 0.02 * i, 1.03 + 0.092 * i, -0.04)))
		"keys":
			k.bx("m.pale", -0.86, 1.08, -0.61, 0.86, 2.10, -0.585, 0.006, "n")
			if not k.has_part("ro_key"):
				for q: Array in [["ro_key", "m.iron", 1.0], ["ro_keyb", "m.brass", 0.85], ["ro_keyg", "m.verd", 1.1]]:
					var p := k.part(q[0], 30.0)
					var b: float = q[2]
					p.tube(q[1], _ring(Vector3(0, -0.018 * b, 0.014), 0.014 * b), 0.0032, 5)
					p.tube(q[1], PackedVector3Array([Vector3(0, -0.032 * b, 0.014), Vector3(0, -0.088 * b, 0.014)]), 0.0036, 5)
					p.bx(q[1], 0.0, -0.088 * b, 0.0115, 0.018 * b, -0.068 * b, 0.0165, 0.0)
					p.tube("m.brass", PackedVector3Array([Vector3(0, 0.0, 0.0), Vector3(0, -0.002, 0.022), Vector3(0, 0.008, 0.024)]), 0.002, 4)
			for i in 108:
				var nm := "ro_keyg" if i == 77 else "ro_keyb" if (i * 7) % 5 == 0 else "ro_key"
				k.put(nm, k.at(Vector3(-0.77 + 0.14 * (i % 12), 2.00 - 0.105 * (i / 12), -0.585), 0.0))
			k.bx("m.parch", -0.30, 0.985, -0.30, 0.10, 1.03, -0.02, 0.006)
			k.tube("m.reed", PackedVector3Array([Vector3(0.14, 0.992, -0.20), Vector3(0.28, 0.992, -0.06)]), 0.005, 5, true)
		"cloaks":
			for i in 5:
				var x := -0.66 + 0.33 * i
				k.tube("m.brass", PackedVector3Array([Vector3(x, 2.12, -0.62), Vector3(x, 2.13, -0.50), Vector3(x, 2.17, -0.48)]), 0.010, 6)
				P.hanging(k, m, ["h.maro", "h.felt", "h.maro", "h.felt", "h.maro"][i], 0.29, 1.02 + 0.03 * (i % 2), {"p": Vector3(x, 2.12, -0.52), "rod": "", "folds": 0.028, "hem": false})
				_turned(k, "water", Vector3(x + 0.03, 0.9862, -0.44 + 0.02 * (i % 2)), PackedVector2Array([Vector2(0.075, 0.0), Vector2(0.0, 0.0016)]), 14)
			k.bx("m.lead", -0.90, 0.985, -0.30, 0.90, 0.990, -0.27, 0.0)
		"buns":
			k.push(k.at(Vector3(-0.12, 0.985, -0.18)))
			k.lathe("m.reed", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.42, 0.10), Vector2(0.43, 0.10), Vector2(0.43, 0.115), Vector2(0.40, 0.115), Vector2(0.33, 0.02), Vector2(0.0, 0.02)]), 32)
			for i in 14:
				var a := i * 2.4
				var r := 0.29 * sqrt((i + 0.5) / 14.0)
				k.ball("ro.bun", Vector3(cos(a) * r, 0.055 + 0.028 * (1.0 - r / 0.3), sin(a) * r), 0.058, 10, 0.66)
			k.pop()
			var rows: Array = []      # the cloth
			for j in 7:
				var row := PackedVector3Array()
				for i in 9:
					var x := -0.50 + 0.085 * i
					var zz := -0.58 + 0.075 * j
					var r := Vector2(x + 0.12, zz + 0.18).length()
					row.append(Vector3(x, 0.985 + (0.135 + 0.022 * sin(x * 24.0) * cos(zz * 21.0) if r < 0.43 else 0.012 + 0.01 * sin(i * 1.7 + j)), zz))
				rows.append(row)
			P.cloth(k, "c.white", rows)
			k.put(P.jar(k, 0.12, 0.30, "m.brassd", true), k.at(Vector3(0.56, 0.985, -0.36)))
			for i in 4:
				_turned(k, "m.maho", Vector3(0.46 + 0.10 * i, 0.985, -0.06 - 0.03 * (i % 2)), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.024, 0.0), Vector2(0.042, 0.05), Vector2(0.038, 0.05), Vector2(0.0, 0.012)]), 14)
			P.valance(k, m, -0.90, 0.90, 2.24, 0.26, -0.06)
		"hats":
			if not k.has_part("ro_hat"):
				var p := k.part("ro_hat", 60.0)
				p.lathe("m.reed", PackedVector2Array([Vector2(0.285, 0.0), Vector2(0.282, 0.008), Vector2(0.16, 0.085), Vector2(0.05, 0.150), Vector2(0.0, 0.162)]), 28)
				p.lathe("m.beam", PackedVector2Array([Vector2(0.0, 0.150), Vector2(0.045, 0.142), Vector2(0.155, 0.078), Vector2(0.283, -0.002)]), 28)
				p.tube("m.beam", P.circle(0.284, 0.0, 28), 0.006, 5)
			for i in 6:
				var x := -0.60 + 0.40 * (i % 4) if i < 4 else -0.40 + 0.40 * (i - 4)
				var y := 1.52 if i < 4 else 1.92
				k.put("ro_hat", Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.18).rotated(Vector3.BACK, 0.2 * (i % 3 - 1)), Vector3(x, y, -0.58)))
			for i in 5:
				k.put("ro_hat", k.at(Vector3(0.34, 0.99 + 0.028 * i, -0.24), 0.0))
			k.tube("m.pale", PackedVector3Array([Vector3(-0.72, 1.0, -0.12), Vector3(0.0, 1.0, -0.02)]), 0.012, 6, true)
		"gloves":
			for r in 3:
				var y := 2.18 - 0.40 * r
				var w := 0.60 if r == 0 else 0.86
				k.tube("m.rope", PackedVector3Array([Vector3(-w, y + 0.02, -0.46), Vector3(-w * 0.4, y - 0.012, -0.46), Vector3(w * 0.4, y - 0.012, -0.46), Vector3(w, y + 0.02, -0.46)]), 0.005, 5)
				var n: int = [8, 11, 12][r]
				for i in n:
					var g := _glove(k, ["c.wool", "c.maro", "c.grey", "c.dark", "c.felt"][(i * 3 + r) % 5])
					k.put(g, Transform3D(Basis(Vector3.BACK, R.randf_range(-0.10, 0.10)), Vector3(lerpf(-w + 0.08, w - 0.08, (i + 0.5) / n), y - 0.002, -0.46)))


## something turned, that stands at c
static func _turned(k: Kit, key: String, c: Vector3, prof: PackedVector2Array, seg := 20) -> void:
	k.push(k.at(c))
	k.lathe(key, prof, seg)
	k.pop()


static func _ring(c: Vector3, r: float, n := 14) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in n + 1:
		out.append(c + Vector3(cos(TAU * i / n), sin(TAU * i / n), 0) * r)
	return out


## a towel over a rod
static func _towel(k: Kit, key: String, p: Vector3, w: float, h: float) -> void:
	var nm := "ro_tow_%s_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0)]
	if not k.has_part(nm):
		var q := k.part(nm, 40.0)
		var rows: Array = []
		for j in 9:
			var t := j / 8.0
			var y := -h * absf(t * 2.0 - 1.0) * (1.0 if t > 0.5 else 0.7)
			var zz := -0.014 if t < 0.45 else 0.014 if t > 0.55 else 0.0
			var row := PackedVector3Array()
			for i in 5:
				row.append(Vector3(w * (i / 4.0 - 0.5), y, zz + 0.006 * sin(i * 2.2 + 1.0) * absf(t * 2.0 - 1.0)))
			rows.append(row)
		P.cloth(q, key, rows)
	k.put(nm, k.at(p))


static func _sandal(k: Kit) -> String:
	if not k.has_part("ro_sandal"):
		var p := k.part("ro_sandal", 40.0)
		var o := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			var zz := 0.13 + 0.13 * cos(a)
			o.append(Vector2((0.040 + 0.008 * cos(a)) * sin(a), zz))
		p.prism("m.reed", o, 0.0, 0.016, {"bot": true})
		p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(-0.043, 0.012, 0.12), Vector3(-0.020, 0.050, 0.17), Vector3(0.0, 0.020, 0.215)]), 0.03, 3), 0.005, 5)
		p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(0.043, 0.012, 0.12), Vector3(0.020, 0.050, 0.17), Vector3(0.0, 0.020, 0.215)]), 0.03, 3), 0.005, 5)
	return "ro_sandal"


## a glove for the right hand, pegged up by its cuff, its back to one
static func _glove(k: Kit, key: String) -> String:
	var nm := "ro_glove_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 40.0)
		var o := PackedVector2Array([Vector2(-0.040, 0.0), Vector2(0.040, 0.0), Vector2(0.044, -0.075)])
		o.append_array(PackedVector2Array([Vector2(0.078, -0.098), Vector2(0.084, -0.140), Vector2(0.066, -0.143), Vector2(0.047, -0.122)]))      # the thumb: as it hangs, to the right
		for i in 4:
			var x := 0.0345 - 0.0225 * i
			var l: float = [0.215, 0.232, 0.224, 0.200][i]
			o.append_array(PackedVector2Array([Vector2(x + 0.0098, -0.155), Vector2(x + 0.0085, -l + 0.008), Vector2(x, -l), Vector2(x - 0.0085, -l + 0.008), Vector2(x - 0.0098, -0.155)]))
		o.append(Vector2(-0.046, -0.080))
		o.reverse()
		P.relief(p, key, o, -0.008, 0.016, 0.006)
		p.bx("m.pale", -0.007, -0.022, -0.016, 0.007, 0.020, 0.022, 0.002)
	return nm


# ------------------------------------------------------------------ the ropes
const ROPES := [
	["OneE", 67.5, 2, "The first rope", "A novice looks at one's shoes, and then, politely, at nothing.\n\nBeyond here it is people's work. Whoever has done a turn of it may go on. So may whoever carries a broom."],
	["OneW", 292.5, 2, "The first rope", "\"It is only a rope,\" says the novice. \"It has only ever been a rope.\"\n\nBeyond here it is people's work. Whoever has done a turn of it may go on. So may whoever carries a broom."],
	["TwoE", 112.5, 3, "The second rope", "One shows both hands here. Ink is all right. Sand is all right. Butter is not.\n\nThese are clean. They are asked to come back when they are not."],
	["TwoW", 247.5, 3, "The second rope", "One shows both hands here. Ink is all right. Sand is all right. Butter is not.\n\nThese are clean. They are asked to come back when they are not."],
]


static func _ropes(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var p := k.part("ro_stand", 0.0)
	p.lathe("m.brass", PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.03), Vector2(0.06, 0.07), Vector2(0.026, 0.12), Vector2(0.022, 0.55), Vector2(0.030, 0.60), Vector2(0.022, 0.65), Vector2(0.020, 0.98), Vector2(0.036, 1.02), Vector2(0.036, 1.05), Vector2(0.0, 1.10)]), 18)
	for q: Array in ROPES:
		var az: float = q[1]
		var two := int(q[2]) == 3
		var f := S.turn(az)
		for r: float in [R0 + 0.92, R1 - 0.32]:
			k.put("ro_stand", f * Transform3D(Basis.IDENTITY, Vector3(0, 0, -r)))
			k.push(f)
			k.sol_cyl(Vector3(0, 0, -r), 0.15, 1.1)
			k.pop()
		var up := Kit.new()
		var a := R0 + 0.94
		var b := R1 - 0.34
		var pts := PackedVector3Array()
		for i in 15:
			var t := i / 14.0
			pts.append(Vector3(0, 0.98 - 0.42 * 4.0 * t * (1.0 - t), -lerpf(a, b, t)))
		up.tube("c.saff" if not two else "c.maro", pts, 0.026, 8, true)
		up.push(up.at(Vector3(0, 0.545, -(a + b) * 0.5)))
		P.bell(up, 0.052, 0.085, "m.brass")
		up.pop()
		var rope: Node3D = z.mover("Rope" + str(q[0]), up, f)
		var sk := Kit.new()
		sk.sol_box(-0.10, 0.0, -R1, 0.10, 1.35, -R0 - 0.55)
		var wall: Node3D = z.mover("RopeWall" + str(q[0]), sk, f, true)
		var dn := Kit.new()      # ... and unhooked: it hangs down the one post
		var pd := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			pd.append(Vector3(0.10 * sin(t * 9.0) * t, maxf(0.028, 0.98 - t * 1.6), -b - 0.02 + 0.30 * maxf(0.0, t - 0.55) * 2.0))
		dn.tube("c.saff" if not two else "c.maro", pd, 0.026, 8, true)
		var loose: Node3D = z.mover("RopeLoose" + str(q[0]), dn, f)
		var xf := f * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, -RM))
		var d := {"name": "Rope" + str(q[0]), "open": 0.0, "held": 0.0, "look": 0.0, "folk": false, "side": 1.0, "xf": xf, "w": 3.4}
		var ring: int = q[2]
		var may := func() -> bool: return bool(host.call("may", ring))
		d["may"] = may
		var set_ := func(e: float) -> void:
			rope.visible = e < 0.5
			loose.visible = e >= 0.5
			for c: Node in wall.get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = e >= 0.5
		set_.call(0.0)
		z.tick(func(dt: float) -> void:
			var lp: Vector3 = ((z.transform as Transform3D) * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
			var here := absf(lp.x) < 2.6 and absf(lp.z) < 2.2 and absf(lp.y) < 1.2
			d["look"] = float(d["look"]) - dt
			if float(d["look"]) <= 0.0:
				d["look"] = 0.3
				d["folk"] = host.call("someone_near", (z.transform as Transform3D) * xf, 2.4, 1.8)
			if d.has("force"):
				d["held"] = 0.5 if bool(d["force"]) else 0.0
			elif bool(d["folk"]) or here and bool(may.call()):
				d["held"] = 1.6
			d["held"] = maxf(0.0, float(d["held"]) - dt)
			var now := 1.0 if float(d["held"]) > 0.0 else 0.0
			if now != float(d["open"]):
				d["open"] = now
				set_.call(now)
				host.call("sound", "chime", (z.transform as Transform3D) * xf.origin + Vector3(0, 0.6, 0), 0.5))
		(z.doors as Array).append(d)
		z.use(f * Vector3(0, 0.9, -RM), "Ring for the novice" if not two else "Show both hands", func() -> void:
			host.call("sound", "chime", (z.transform as Transform3D) * xf.origin + Vector3(0, 0.6, 0), 0.8)
			host.call("toast", q[3], q[4], 9.0), {"sub": "A rope across the way, with a bell on it" if not two else "There is a towel. It has seen a good deal", "reach": 2.4, "id": "rope." + str(q[0]), "name": q[3],
				"box": Assembly._box(f * Vector3(0, 0.75, -RM), 0.55), "when": func() -> bool: return not bool(may.call()) and float(d["open"]) < 0.5})


# ------------------------------------------------------------------ the two stairs to the Upper Round
static func _stair(k: Kit, z: Variant, e: float) -> void:
	var c := Vector3(STAIR.x * e, 0.0, STAIR.z)
	var da := -70.6 * e + (360.0 if e > 0.0 else 0.0)      # (its two doors stand over one another, this way from its middle)
	var r1 := 2.5
	k.push(k.at(c))
	var run := M.Bow.new(Vector2.ZERO, r1, da - 180.0, da + 180.0, true, 7.5)
	M.wall(k, "m.lime", run, 0.30, 0.0, 12.4, [{"az": da, "w": 1.1, "h": 2.75, "y": 0.0, "rise": 1.35, "rev": "m.lime"}, {"az": da, "w": 1.1, "h": 2.75, "y": UP, "rise": 1.35, "rev": "m.lime"}], {"revkey": "m.lime", "sillkey": "m.hone"})
	k.flat("m.flag", P._disc(r1 + 0.02, 48), 0.0)
	k.sol_floor(P._disc(r1 + 0.2, 16), 0.0, 0.4)
	k.lathe("m.lime", PackedVector2Array([Vector2(r1, 12.4), Vector2(0.66, 13.5)]), 48, 0.0, TAU, true)
	k.flat("ro.glass", P._disc(0.68, 24), 13.5, false)
	k.lathe("m.timb", PackedVector2Array([Vector2(0.70, 13.36), Vector2(0.60, 13.36), Vector2(0.60, 13.36), Vector2(0.60, 13.52)]), 24, 0.0, TAU, true)
	k.lathe("m.white", PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.46, UP + 0.72), Vector2(0.46, UP + 0.72), Vector2(0.50, UP + 0.76), Vector2(0.50, UP + 0.84), Vector2(0.40, UP + 0.92), Vector2(0.0, UP + 0.98)]), 28)
	k.sol_cyl(Vector3.ZERO, 0.46, UP + 0.9)
	# up two turns, less a landing; so, seen from the top, down clockwise
	var half := 22.0
	S.landing(k, 0.45, r1 + 0.02, da - half, da + half, UP, "m.white", "m.brass", 0.12, "m.lime")
	S.flight(k, "ro_tread", 0.45, r1 + 0.02, da + half, da + 720.0 - half, UP, UP, 50, "m.white", "m.brass", {"th": 0.09})
	var path := S.fine([Vector2(da + half, UP), Vector2(da + 720.0 - half, 0.18)], 8.0)
	var pts := PackedVector3Array()
	for v: Vector2 in path:
		pts.append(S.pol(r1 - 0.06, v.x, v.y + 0.92))
	k.tube("m.rope", pts, 0.022, 7, true)
	for i in range(0, path.size(), 5):
		var v: Vector2 = path[i]
		k.tube("m.brass", PackedVector3Array([S.pol(r1 + 0.02, v.x, v.y + 0.98), S.pol(r1 - 0.06, v.x, v.y + 0.95)]), 0.010, 5)
	for y: float in [0.98, 0.5]:      # the landing's open end
		k.tube("m.brass", PackedVector3Array([S.pol(0.44, da - half, UP + y), S.pol(r1, da - half, UP + y)]), 0.022 if y > 0.6 else 0.008, 7)
	var h := PackedVector3Array()
	for r: float in [0.45, r1]:
		for a: float in [da - half - 0.8, da - half + 0.8]:
			h.append(S.pol(r, a, UP - 0.1))
			h.append(S.pol(r, a, UP + 1.3))
	k.sol_hull(h)
	k.pop()
	# the two passages, as far as what is the Assembly's
	for y: float in [0.0, UP]:
		var a := c + S.pol(r1 + 0.28, da)
		var b := Vector3(22.40 * e, 0, 10.02) if y > 1.0 else S.pol(R1 + 1.13, 114.08 if e > 0.0 else 245.92)
		var way_ := (b - a)
		var x := way_.cross(Vector3.UP).normalized()
		var hw := 0.55
		for s: float in [-1.0, 1.0]:
			var p0 := a + x * s * hw
			var p1 := b + x * s * hw
			k.sol_hull(PackedVector3Array([Vector3(p0.x, y, p0.z), Vector3(p1.x, y, p1.z), Vector3(p0.x, y + 2.85, p0.z), Vector3(p1.x, y + 2.85, p1.z), Vector3(p0.x, y, p0.z) + x * s * 0.3, Vector3(p1.x, y, p1.z) + x * s * 0.3, Vector3(p0.x, y + 2.85, p0.z) + x * s * 0.3, Vector3(p1.x, y + 2.85, p1.z) + x * s * 0.3]))
		# its vault goes from inside the one arch to inside the other
		var near_ := c + S.pol(r1 + 0.13, da)
		var az := rad_to_deg(atan2(b.x, -b.z))
		var rows: Array = [_arch(near_, S.turn(da).basis.x, y), _arch(S.pol(Vector2(b.x, b.z).length() - 0.12, az), -S.turn(az).basis.x, y)]
		k.sheet("m.lime", rows, false, -1.0)
		var q := [near_ - S.turn(da).basis.x * hw, S.pol(R1 + 0.98, az) + S.turn(az).basis.x * hw, S.pol(R1 + 0.98, az) - S.turn(az).basis.x * hw, near_ + S.turn(da).basis.x * hw]
		k.quad("m.hone", (q[0] as Vector3) + Vector3(0, y + 0.004, 0), (q[1] as Vector3) + Vector3(0, y + 0.004, 0), (q[2] as Vector3) + Vector3(0, y + 0.004, 0), (q[3] as Vector3) + Vector3(0, y + 0.004, 0), Vector3.UP)
		var fl := PackedVector3Array()
		for v: Vector3 in q:
			fl.append(v + Vector3(0, y, 0) - way_.normalized() * (0.4 if v.distance_to(a) < 1.0 else -0.05))
			fl.append(v + Vector3(0, y - 0.35, 0) - way_.normalized() * (0.4 if v.distance_to(a) < 1.0 else -0.05))
		k.sol_hull(fl)
	P.door(z, "Stair" + ("E" if e > 0.0 else "W"), S.turn(114.08 if e > 0.0 else 245.92) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R1 - 0.9)), 1.06, 2.72, {"one": true, "rise": 1.33, "name": "The door of the stair"})


## the line of an arch of the stairs' doors, a hair inside it, round p
static func _arch(p: Vector3, x: Vector3, y: float) -> PackedVector3Array:
	var out := PackedVector3Array([p - x * 0.546 + Vector3(0, y, 0)])
	for i in 17:
		var t := -1.0 + i / 8.0
		out.append(p + x * 0.546 * t + Vector3(0, y + 2.744 - 1.35 * t * t, 0))
	out.append(p + x * 0.546 + Vector3(0, y, 0))
	return out


# ------------------------------------------------------------------ light
static func _light(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "ro.glass", "up", 1.0, 0.03)
	var day := Color(1.0, 0.965, 0.88)
	var amber := Color(1.0, 0.70, 0.40)
	for j in 8:
		var p := S.pol(RM, azs(j))
		var l: Light3D = z.lit(z.spot(p + Vector3(0, 9.2, 0), p, day, 7.0, 11.5, 17.0, {"att": 0.0, "edge": 0.9, "fog": 0.0, "spec": 0.35, "name": "Well%d" % j}), "day")
		z.fall("Fall%d" % j, p, Vector2(0.02, 1.32), Vector2(7.42, 0.84), l, {"k": 0.036, "e": 1.0, "streak": 0.35, "dust": 0.5, "edge": 0.35})
	# ... and between them the street's own lamps: a paper one at every hatch
	for i in HATCHES.size():
		var q: Array = HATCHES[i]
		var e := 1.0 if i % 2 == 0 else -1.0
		var f := S.turn(q[0])
		k.put("ro_arm", f * Transform3D(Basis.IDENTITY, Vector3(e * 1.36, 2.98, -R1)))
		k.put(P.lantern(k, 0.10, 0.17, 0.44), f * Transform3D(Basis.IDENTITY, Vector3(e * 1.36, 2.97, -R1 + 0.50)))
		z.omni(f * Vector3(e * 1.36, 2.62, -R1 + 0.62), amber, 1.25, 8.0, {"att": 1.05, "fog": 0.5, "spec": 0.45, "nogi": i % 2 == 1, "name": "Lamp%d" % i})
	# at dusk, two lamps at every door
	host.call("with_day", "ro.dusk", "energy", 0.03, 2.2)
	var dl := P.sconce(k, "ro.dusk")
	for j in 8:
		var hw := float(way(j)[0]) * 0.5 + 0.86
		var da := rad_to_deg(hw / R1)
		for e: float in [-1.0, 1.0]:
			k.put(dl, S.turn(azs(j) + e * da) * Transform3D(Basis.IDENTITY, Vector3(0, 2.42, -R1 + 0.012)))
		z.lit(z.omni(S.pol(R1 - 1.25, azs(j), 3.1), amber, 1.9, 9.0, {"att": 1.0, "fog": 0.5, "spec": 0.45, "nogi": true, "name": "Dusk%d" % j}), "night", 0.0)
	for e: float in [-1.0, 1.0]:
		var c := Vector3(STAIR.x * e, 0, STAIR.z)
		z.lit(z.spot(c + Vector3(0, 13.4, 0), c, day, 3.2, 15.0, 24.0, {"att": 0.35, "edge": 0.8, "fog": 0.3, "shadow": true, "nogi": true, "name": "Top%d" % int(e)}), "day")
		z.omni(c + Vector3(0, 11.3, 0), Color(1.0, 0.86, 0.66), 0.9, 7.0, {"att": 1.0, "nogi": true, "name": "Head%d" % int(e)})
	z.bounce(Vector3(0, 4.0, 0), Vector3(58.0, 10.4, 58.0), {"energy": 1.0, "prop": 0.6, "without": ["m.brass", "m.brassl", "m.gilt", "ro.glass", "m.lacr", "g.oil"]})
	for j in 8:      # (what the brass shows is the piece of street it stands in)
		var p := S.pol(RM + 0.4, 45.0 * j + 22.5, 3.9)
		z.probe(p, Vector3(18.5, 8.2, 18.5), {"off": Vector3(0, -1.6, 0), "far": 24.0, "blend": 3.0})


# ------------------------------------------------------------------ for the residents
static func places() -> Array:
	var turn: Array = []
	for j in range(0, 108, 3):
		var p := S.pol(20.05, wheel_az(j))
		turn.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), fposmod(wheel_az(j) + 180.0, 360.0)])
	var nov: Array = []
	for q: Array in ROPES:
		var p := S.pol(R1 - 0.75, float(q[1]) + (2.4 if float(q[1]) > 180.0 else -2.4))
		nov.append([p.x, 0.0, p.z, fposmod(float(q[1]) + (90.0 if float(q[1]) > 180.0 else 270.0), 360.0)])
	var s := S.pol(R1 + 0.02, 157.5 + 1.8)
	var w := S.pol(R1 - 0.45, 337.5)
	return [
		{"id": "rou.wheels", "room": "rou.n", "name": "the wheels of the Round", "acts": ["PRAY", "PILGRIM", "WALK"], "pose": "stand", "h": 0.0, "at": turn},
		{"id": "rou.ropes", "room": "rou.e", "name": "beside a rope", "acts": ["GUARD", "WATCH"], "pose": "stand", "h": 0.0, "at": nov},
		{"id": "rou.pebbles", "room": "rou.s", "name": "the seat by the pebbles", "acts": ["REST"], "pose": "sit", "h": 0.66, "at": [[s.x, 0.0, s.z, 337.5]]},
		{"id": "rou.water", "room": "rou.n", "name": "the spout at the head of the stairs", "acts": ["REST", "PILGRIM"], "pose": "stand", "h": 0.0, "at": [[w.x, 0.0, w.z, 337.5]]},
	]


static func stores() -> Array:
	return []
