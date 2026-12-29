extends RefCounted
## ZONE gorge: THE EIGHT WHO LEAN. The way up to the house: a bend of the road on the crest of a bank of rubble, from which one sees all of it at once; a stair of
## nine flights up the side of the hill, under an overhang; and out of the overhang eight giants of stone lean over whoever climbs, the founders of the eight
## Orders, their faces chiselled off and faces of iron bolted on. Each holds a small house of nine storeys, and in each one more storey is lit than in the last:
## crimson at the foot of the stair, white at its head. The ninth plinth is empty.
## Light: what is left of the day is on the far wall of the hollow, kilometres off; here it is the blue overhead and the ringed planet, and eight lamps.
## What one learns here is the way of the house: the rock is on one's left, and one keeps one's left hand on it.
##
## Everything is laid in the WORLD's axes (the tower's foot the origin, y 0 the temple's floor), for the land is asked in them (bn_land.gd); `L` turns a place into
## this zone's own (0, -12, 130), which lamps, uses and notes want. NOTES, LIES and HOLDS are written in the zone's axes as everywhere: y + 12, z - 130.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Herbs := preload("res://black_ninth/bn_herbs.gd")
const Hill := preload("res://black_ninth/bn_hill.gd")
const Court := preload("res://black_ninth/bn_court_bits.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const KEYS := ["s.giant", "s.bone", "s.horn", "land", "land.far", "flame", "g.oil", "p.dark", "p.lant", "h.flag", "h.khal",
	"p.crimson", "p.saffron", "p.gold", "p.green", "p.turquoise", "p.blue", "p.violet", "p.white", "l.crimson", "c.crimson", "c.saffron", "c.gold", "c.green", "c.turquoise", "c.blue", "c.violet", "c.white"]

const EIGHT := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]
const FACE := ["unblinking", "reader", "creditor", "host", "flatterer", "sleeper", "master", "nurse"]
const KIND := [0, 2, 1, 0, 1, 2, 0, 1]       # both hands held out; one held out and one up; hooded, the hands folded
const GX := -7.5                             # where they stand
const GS := 9.4                              # how much larger than a person
const NINTH := Vector3(-7.5, -12.0, 137.0)   # the empty plinth
const TOP := -10.87                          # ... and its top
const FORE := [-15.2, 129.7, 12.4, 142.45]   # the forecourt
const FOOT := [Vector2(-4.62, 136.86), Vector2(-4.58, 137.14)]
const LAMP_E := 7.5                          # what burns in their hands, and how far it reaches
const LAMP_R := 14.2
const BAR := 258.0                           # where the road goes under the bar
const FROM := 253.0                          # and where one starts

## what lies before each of them
const HEM := [
	["Cold, and polished", "They are all worn at the height of a hand. The others along the road are worn on the right side of the fold. This one is worn on the left."],
	["Cold, and polished", "Somebody has written in the dust of the fold with a finger. It says that this was once a book."],
	["Cold, and polished", "There is a coin in the fold. It has been there so long that it is the colour of the stone, and it comes away with some reluctance."],
	["Wet", "It is quite dry everywhere else. It smells of tea."],
	["Cold, and polished", "It really is a very good coat, for stone. One finds that one has said so."],
	["Warm", "You have had your hand on it for rather longer than you meant to."],
	["Cold", "There is a cut in the fold, as long as a hand and quite straight. It has been cleaned out lately."],
	["Clean", "It has been washed. None of the others has."],
]

## the Keeper's tags, in the zone's own axes. A giant's prompt is on the landing before it, and what one looks at is its face
const NOTES := [
	{"kind": "look", "id": "house", "name": "The house", "say": "Look at the house", "sub": "Nine roofs, and one of the windows is dark", "p": Vector3(27.6, -11.9, 119.6), "toward": Vector3(0.0, 40.0, -130.0), "reach": 4.6, "view": true,
		"text": "*No. 541. The house, from the road.* Nine roofs. Eight storeys are lit, each in the colour of somebody who would be angry about it, and the ninth is dark.\n\nGuests conclude that there is nobody at home up there. It is the one thing about the house that it takes trouble to have understood."},
	{"kind": "look", "id": "bar", "name": "The bar", "say": "Look at the bar", "sub": "Black yak hair. One came in under it", "p": Vector3(35.6, -11.6, 126.9), "toward": Vector3(36.7, -10.7, 128.0), "reach": 3.4, "box": [33.4, -11.9, 125.4, 39.9, -10.5, 130.6],
		"text": "*No. 542. The bar.* It keeps nobody out. It counts.\n\nWhoever goes under it with black hair on his sleeve has paid his sixth, and will not be touched again between here and Kirstabal. The other five sixths are looked at, so as to know where they live."},
	{"kind": "look", "id": "yaks", "name": "Two yaks", "say": "Look at the skulls", "sub": "On either side of the road", "at": [Vector3(34.6, -11.9, 128.9), Vector3(38.2, -11.9, 125.0)], "reach": 2.6,
		"each": [[33.05, -13.0, 130.5, 34.65, -11.1, 131.85], [38.75, -13.0, 124.1, 40.35, -11.1, 125.5]],
		"text": "*No. 543. Two yaks.* They were called Dust and Other Dust. They carried for the house for eleven years, and nobody could think how else to keep them on."},
	{"kind": "look", "id": "word", "name": "A word on a stone", "say": "Read the stone", "sub": "One word, cut deep and gilt again every year", "p": Vector3(-2.7, -20.6, 89.2), "toward": Vector3(-4.45, -21.3, 87.65), "reach": 2.9, "box": [-5.8, -22.8, 86.3, -3.5, -20.6, 88.4],
		"text": "*No. 559. A word.* It is *lepht,* left, and it is the only instruction that anybody is given here. One may as well begin. One puts that hand to the rock and keeps it there: up the stair, through the gate, round the house.\n\nWhatever goes wrong here goes wrong to the right."},
	{"kind": "look", "id": "g0", "name": "The first of the eight", "say": "Look up", "sub": "Three eyes. They are open", "p": Vector3(-1.6, -17.9, 78.85), "toward": Vector3(-4.4, -3.4, 78.85), "reach": 2.5, "view": true,
		"text": "*No. 545. The Flashing Eye,* who are scouts. Whoever cut the eight cut this one with his eyes closed, and for three hundred years it was thought a good joke.\n\nThe house has taken off his face and given him three that do not close."},
	{"kind": "look", "id": "g1", "name": "The second of the eight", "say": "Look up", "sub": "Its mouth is sewn", "p": Vector3(-1.6, -15.4, 70.35), "toward": Vector3(-4.4, -1.0, 70.35), "reach": 2.5, "view": true,
		"text": "*No. 546. The History Monks.* Mine. He held a book, and now he holds a house, and his nose is in the third drawer of the library, where I put it.\n\nThe iron has its mouth sewn. I have been asked whether I take it personally."},
	{"kind": "look", "id": "g2", "name": "The third of the eight", "say": "Look up", "sub": "Coins for eyes", "p": Vector3(-1.6, -13.0, 61.85), "toward": Vector3(-4.4, 1.5, 61.85), "reach": 2.5, "view": true,
		"text": "*No. 547. The Beacon,* who give to the poor. There is a hollow in the fold of his robe, and people put coins in it. They are collected on *Tarsḍē* and given to the rich, for balance.\n\nThe house is not without principles."},
	{"kind": "look", "id": "g3", "name": "The fourth of the eight", "say": "Look up", "sub": "It would like one to have something hot", "p": Vector3(-1.6, -10.5, 53.35), "toward": Vector3(-4.4, 3.9, 53.35), "reach": 2.5, "view": true,
		"text": "*No. 548. The Viridian Thought,* which is tea. In the thaw the water runs down his sleeve and over his fingers, and for nine or ten days he pours."},
	{"kind": "look", "id": "g4", "name": "The fifth of the eight", "say": "Look up", "sub": "There is another face under it", "p": Vector3(-1.6, -8.1, 44.85), "toward": Vector3(-4.4, 6.3, 44.85), "reach": 2.5, "view": true,
		"text": "*No. 549. The Iridescent.* He had eyes of blue glass, from a village that he had not saved, but had been very pleasant to. One of them is in the gate now, in the wicket. It looks at shoes."},
	{"kind": "look", "id": "g5", "name": "The sixth of the eight", "say": "Look up", "sub": "Its eyes are shut", "p": Vector3(-1.6, -5.6, 36.35), "toward": Vector3(-4.4, 8.8, 36.35), "reach": 2.5, "view": true,
		"text": "*No. 550. The Azure Dream.* The only face that came away whole. It hangs in the Comb, where the novices can see it last thing at night, for the sake of its expression."},
	{"kind": "look", "id": "g6", "name": "The seventh of the eight", "say": "Look up", "sub": "One of its horns is broken", "p": Vector3(-1.6, -3.2, 27.85), "toward": Vector3(-4.4, 11.2, 27.85), "reach": 2.5, "view": true,
		"text": "*No. 551. The Violet Storm.* It took one man four days. He would have nobody help him, and is said to have asked its pardon first, and again afterwards.\n\nHe had no mask of his own then."},
	{"kind": "look", "id": "g7", "name": "The eighth of the eight", "say": "Look up", "sub": "There is a dressing on it", "p": Vector3(-1.6, -0.75, 19.35), "toward": Vector3(-4.4, 13.7, 19.35), "reach": 2.5, "view": true,
		"text": "*No. 552. The White Lily,* who heal. The iron was bolted on through the cheek. Somebody has put a dressing on the bolt, sixteen metres up, and it is changed."},
	{"kind": "look", "id": "ninth", "name": "A place on the rock", "say": "Look at the rock", "sub": "Somebody is missing from it", "p": Vector3(-2.6, 1.7, 7.0), "toward": Vector3(-14.5, 8.0, 7.0), "reach": 3.0, "view": true,
		"text": "*No. 553. The ninth.* There were eight. I have read the accounts for the cutting, and eight are signed for. All the same there is a hollow in the rock as deep as a man's arm, in the shape of a ninth, standing, and there are the staples that held him.\n\nIt takes three hundred years of rain to cut the rock back like that round somebody. The staples are bent outward."},
	{"kind": "look", "id": "feet", "name": "Two feet", "say": "Look at the stone", "sub": "Worn into it", "p": Vector3(-3.9, 1.3, 7.0), "toward": Vector3(-4.62, 1.12, 6.84), "reach": 1.9, "box": [-4.80, 1.08, 6.76, -4.42, 1.16, 7.24], "till": "stood.ninth",
		"text": "*No. 554. Two feet.* As deep as two fingers, worn by somebody who stood here, and not for an afternoon. They are of no particular size.\n\nEverybody who has stood in them says that they fit."},
	{"kind": "look", "id": "flags", "name": "Black flags", "say": "Look at the flags", "sub": "They are printed, black on black", "at": [Vector3(26.1, -12.3, 122.4), Vector3(18.4, -13.7, 115.8)], "each": [[24.01, -13.98, 123.05, 25.71, -7.73, 124.75], [16.25, -15.10, 116.45, 17.95, -8.85, 118.15]], "reach": 3.4,
		"text": "*No. 556. Flags.* The Song is on them, in black, on black. The wind is supposed to read them on its way past, and to take it to everybody.\n\nOne hopes that it keeps some of it to itself."},
	{"kind": "look", "id": "sticks", "name": "Sticks, fifty-one", "say": "Look at the sticks", "sub": "Left by whoever had finished climbing", "p": Vector3(10.9, 0.9, 3.0), "reach": 2.4, "box": [10.3, 0.0, 1.7, 12.0, 1.75, 4.4],
		"text": "*No. 557. Sticks, fifty-one.* People leave them here, since the climb is over. It is.\n\nThe one who sweeps puts them straight every morning, and has a good one laid by for the day when somebody asks for his back."},
	{"kind": "look", "id": "hollow", "name": "The Dry Hollow", "say": "Look out", "sub": "The far wall still has the sun on it, or had", "at": [Vector3(3.3, -9.0, 44.9), Vector3(11.6, 1.2, 9.4)], "reach": 2.0, "toward": Vector3(140.0, -20.0, 40.0), "view": true, "one": true,
		"text": "*No. 558. The Dry Hollow.* There was a river in it on the map that I learned to draw from. The house has had the map corrected.\n\nBy day the sun is on that wall from morning to evening, and never on this one. One gets to know what warmth looks like."},
]

const HINTS := {
	"Put a stone on it": {"sub": "With the left hand", "name": "A cairn", "round": [0.75, 0.9, 0.5]},
	"Touch the hem": {"sub": "Everybody has", "name": "The hem of a robe", "round": [0.55, 0.35, 0.45]},
	"Climb up on it": {"sub": "There is nobody else on it", "name": "The ninth plinth", "box": [-11.6, -0.6, 3.1, -3.9, 1.2, 10.9]},
	"Try the small door": {"sub": "It has no handle on this side", "name": "A small door", "box": [-13.75, -0.08, 1.75, -13.30, 2.20, 2.90]},
	"Go back the way you came": {"sub": "It is still possible", "name": "The road", "box": [34.4, -13.6, 125.9, 39.0, -10.2, 130.1]},
}

const LIES := [
	["qud", -3.700, -14.267, 61.100, 20.0, "Put there for the poor", 3],
	["candle", -3.630, -16.693, 71.450, 100.0, "To read by", 2],
	["cup", -3.680, -11.822, 52.350, 0.0, "It has been drunk from", 1],
	["scarf", -3.660, -9.378, 44.930, 75.0, "A compliment", 1],
	["apricots", -3.635, -2.044, 20.378, 0.0, "One is told to keep one's strength up", 2],
	["quill", -4.564, 1.130, 7.239, 62.0, "Beside the feet. It has never been blunt", 1],
	["shoe", 1.700, -10.270, 47.660, 205.0, "One. It is pointing down", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "toll", "p": Vector3(33.30, -13.77, 126.30), "yaw": 138.0, "w": 0.62, "d": 0.40, "h": 0.40, "name": "The toll box", "sub": "It is not locked", "says": "What was paid at the bar since *Sanḍē*. The house has never thought it worth a lock. There is nobody up here who steals but the house.",
		"in": [{"name": "In the box", "sub": "This week's", "with": [["qud", 5], "tally", "strip"]}]},
]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


## the world's axes to the zone's
static func L(p: Vector3) -> Vector3:
	return p + Vector3(0.0, 12.0, -130.0)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


## the landing before the j-th of them: its floor, and its middle
static func floor_of(j: int) -> float:
	return -34.0 + 15.0 * Land.RISE * (j + 1)


static func mid_of(j: int) -> float:
	return Land.Z0 - Land.STEP * j - 15 * Land.RUN - Land.LAND * 0.5


static func way(z: float) -> Vector2:      # which way the road runs at z (a unit in x, z; toward the house)
	return -V((Land.stair_x(z + 0.5) - Land.stair_x(z - 0.5)), 1.0).normalized()


static func materials(m: RefCounted) -> void:
	Land.materials(m)
	(load("res://black_ninth/bn_hill.gd") as Script).call("stuffs", m)      # (what grows, and what lies about)
	BnMats.variant(m, "n.path", "gg.step", {"tint": W(0.215, 0.205, 0.195), "worn": 0.55, "nscale": 0.7, "wet": 0.0})      # (the steps are swept: dark stone, a third lighter than the landings. Paler, and lumpy, they were dough)
	BnMats.variant(m, "n.path", "gg.raw", {"tint": W(1.02, 0.96, 0.88), "worn": 0.0, "nscale": 1.2, "tile": 1.7, "course": V(0, 0), "wet": 0.0})      # (where a chisel has been, and the smoke of nine hundred years has not)
	BnMats.variant(m, "n.flag", "gg.land", {"gain": 1.45})
	BnMats.variant(m, "n.rock", "gg.hollow", {"tint": W(0.235, 0.222, 0.215), "rime": 0.0, "wet": 0.2})      # (where a ninth stood)
	# (the forecourt: the paving of the courts behind it. In this zone's axes, z from the gate)
	Court._yard(m, "gg.yard", [[-0.7, 12.4, 0.0, 0.0, 2.2], [-0.6, 9.6, -3.6, 7.2, 1.3], [0.0, 3.0, 9.6, 2.4, 1.0]], [[-12.6, 1.6, 1.6, 0.5], [10.8, 3.4, 0.8, 1.4], [9.0, 11.9, 2.6, 0.3], [-13.2, 11.6, 1.4, 0.5], [-7.6, 1.9, 2.6, 0.5]], "ground.needles",
		{"dressed": 1.0, "lane": Vector4.ZERO, "slab": V(1.5, 1.0), "powder": 0.24, "pools": 0.12, "wet": 0.30, "tint": W(1.25, 1.20, 1.15), "pool": [[0.55, 7.5, 1.75, 1.25], [-3.6, 5.2, 1.2, 0.6], [6.1, 5.0, 1.3, 0.8]],
		"walls": Vector4(13.6, 0.0, 60.0, 1.0), "tops": Vector4(9.6, 0.0, 16.0, 0.030)})
	# (what stands in the water before the gate: its two red leaves in the light of the lamp over them, and on the left the rock with a lantern on it)
	var wet: ShaderMaterial = m.call("mat", "gg.yard")
	wet.set_shader_parameter("west", Vector4(0.150, 0.092, 0.050, 1.0))
	wet.set_shader_parameter("cloth", PackedVector4Array([Vector4(-1.80, 1.80, 0.06, 0.0)]))
	wet.set_shader_parameter("cloth_c", PackedVector3Array([W(1.30, 0.085, 0.055)]))
	wet.set_shader_parameter("cloths", 1)
	# (the side of a boulder with the house's first word in it: cut by the mesh itself, and blackened every spring)
	BnMats._written(m, "gg.word", "bone", {"ink": BnMats.sheet("signs"), "size": V(2.24, 1.0), "at": BnMats.sign_at("lepht"), "aspect": 7.297, "margin": 0.3726, "tile": 1.35, "tint": W(0.62, 0.575, 0.52), "rough": 0.85, "nscale": 1.1})
	if (m.get("added") as Dictionary).has("gg.word"):
		for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
			(((m.get("added") as Dictionary)["gg.word"] as Dictionary)["mat"] as ShaderMaterial).set_shader_parameter(q[0], m.call("tex", "stone.chiselled", q[1]))
	BnMats.variant(m, "n.iron2", "gg.iron", {"metal": 0.30, "tint": "c8a68c", "gain": 1.5, "rough_add": 0.20})
	for j in 8:
		var key := "gg.face." + str(FACE[j])
		if (m.get("added") as Dictionary).has(key):
			BnMats.again(m, key)
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_visage.gdshader")
		s.set_shader_parameter("alb", m.call("tex", "metal.iron.pitted", "albedo"))
		s.set_shader_parameter("nrm", Masks.tex(str(FACE[j]) + "_n"))
		s.set_shader_parameter("orm", Masks.tex(str(FACE[j]) + "_o"))
		m.call("add", key, {"mat": s, "gi": Color(0.26, 0.20, 0.17)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var g := Land.ground(Land.stair_x(FROM), FROM, true)
	z.set_meta("start", [L(W(Land.stair_x(FROM), g + 0.1, FROM)), 16.0])
	z.set_meta("crawl", [L(W(-12.4, -11.9, 132.45)), -90.0])      # (where whoever has come up out of the cistern stands: the small door)
	k.push(Transform3D(Basis.IDENTITY, W(0, 12, -130)))
	_ground(z)
	_stair(k)
	cliff(k)
	_eight(z, k)
	_offerings(z, k)
	_ninth(z, k)
	_forecourt(z, k)
	_parapet(k)
	_road(z, k)
	_grow(k)
	k.pop()


# ------------------------------------------------------------------ the land
static func _ground(z: Node3D) -> void:
	var keep := func(x: float, zz: float) -> bool:
		if x > FORE[0] + 0.6 and x < FORE[2] - 0.6 and zz > 129.0 and zz < FORE[3] - 0.6:
			return false
		return Land.in_gorge(x, zz) or Land.in_gorge(x - 1.9, zz) or Land.in_gorge(x, zz - 1.9) or Land.in_gorge(x + 1.9, zz) or Land.in_gorge(x, zz + 1.9)
	var mi := Land.patch(z, "Ground", -18.0, 129.0, 60.0, 269.4, 0.6, keep, 0.0, true)
	mi.transform = Transform3D(Basis.IDENTITY, W(0, 12.02, -130))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# (it lies in the light of what is outside, not of the eight: their lamps end at the wall across the stair, and what stands on the hill lets itself be let in)
	mi.layers = 1 << int((z.get("host").get("its_layer") as Dictionary)["shell"])
	# what one walks on there is what one sees
	var body := StaticBody3D.new()
	body.name = "Body_gorge_land"
	var sh := CollisionShape3D.new()
	sh.shape = mi.mesh.create_trimesh_shape()
	body.add_child(sh)
	((z.get("host") as Node).get("town_root") as Node3D).add_child(body)


# ------------------------------------------------------------------ the stair
static func _stair(k: Kit) -> void:
	for j in 9:
		var zf := Land.Z0 - Land.STEP * j
		var y0 := -34.0 + 15.0 * Land.RISE * j
		var x1: float = float(Land.XM[j]) + 2.16
		for i in 15:
			# each step of three or four stones that never were quite one height
			var y := y0 + Land.RISE * (i + 1)
			var zz := zf - Land.RUN * i
			var n := 3 + int(h1(j * 15 + i, 1) * 2.4)
			var a := -3.66
			var zb := maxf(FORE[3] - 0.002, zz - Land.RUN - 0.05)      # (the last one ends where the forecourt begins)
			var xm := (x1 - 3.66) * 0.5 + 0.35 * sin(j * 1.7 + i * 0.12)      # (where everybody walks)
			k.bx("n.bas", -3.66, y - 0.62, zb, x1, y - 0.055, zz - 0.045, 0.0, "bnew")
			for q in n:
				var b := lerpf(-3.66, x1, (q + 1.0 + (0.5 * (h1(j * 60 + i * 4 + q, 2) - 0.5) if q < n - 1 else 0.0)) / n)
				_tread(k, a + 0.005, b - 0.005, y + 0.010 * (h1(j * 60 + i * 4 + q, 3) - 0.7), zz + 0.014 * (h1(j * 60 + i * 4 + q, 4) - 0.5), zb, xm)
				a = b
			# snow keeps only where no foot and no broom gets: in the corner under the next step, by the wall
			for s: float in [-1.0, 1.0]:
				if h1(j * 30 + i, 8 + int(s)) < (0.46 if s < 0.0 else 0.30):
					var v := int(h1(j * 30 + i, 10) * 3.0)
					var size := W(lerpf(0.28, 0.95, pow(h1(j * 30 + i, 11 + int(s)), 2.0)), lerpf(0.05, 0.13, h1(j * 30 + i, 13)), lerpf(0.16, 0.33, h1(j * 30 + i, 14)))
					k.put(_drift(k, v, s), Transform3D(Basis.from_scale(size), W(-3.67 if s < 0.0 else x1 + 0.03, y - 0.004, zb + 0.05)))
		var h := 15.0 * Land.RISE
		var d := 15 * Land.RUN
		k.sol_hull(PackedVector3Array([W(-3.7, y0 - 0.4, zf + 0.18), W(x1, y0 - 0.4, zf + 0.18), W(-3.7, y0, zf + 0.18), W(x1, y0, zf + 0.18), W(-3.7, y0 + h - 0.6, zf - d), W(x1, y0 + h - 0.6, zf - d),
			W(-3.7, y0 + h, zf - d), W(x1, y0 + h, zf - d), W(-3.7, y0 + h, zf - d + Land.RUN), W(x1, y0 + h, zf - d + Land.RUN)]))
		if j == 8:
			break
		# the landing: eight flags, one of them always a little loose
		var y1 := y0 + h
		var z0 := zf - d
		var x2 := maxf(float(Land.XM[j]), float(Land.XM[j + 1])) + 2.20
		for r in 2:
			var a := -3.66
			for q in 4:
				var b := lerpf(-3.66, x2, (q + 1.0 + (0.55 * (h1(j * 9 + r * 4 + q, 5) - 0.5) if q < 3 else 0.0)) / 4.0)
				var c := z0 - Land.LAND * 0.5 * r - (0.16 * (h1(j + q, 6) - 0.5) if r == 1 else 0.0)
				var e := z0 - Land.LAND * 0.5 * (r + 1) - (0.16 * (h1(j + q, 6) - 0.5) if r == 0 else 0.10)
				k.bx("gg.land", a + 0.008, y1 - 0.5, e + 0.012, b - 0.008, y1 + 0.004 + 0.005 * h1(j * 9 + r * 4 + q, 7), c, 0.018, "b")
				a = b
		k.sol_box(-3.7, y1 - 0.7, z0 - Land.LAND - 0.05, x2 + 0.1, y1, z0 + 0.02)
		k.put(_drift(k, j % 3, -1.0), Transform3D(Basis.from_scale(W(0.75 + 0.5 * h1(j, 15), 0.13, 1.1 + 1.2 * h1(j, 16))), W(-3.67, y1 - 0.004, z0 - Land.LAND + 0.02)))
		k.put(_drift(k, (j + 1) % 3, 1.0), Transform3D(Basis.from_scale(W(0.45 + 0.5 * h1(j, 17), 0.11, 0.8 + 1.3 * h1(j, 18))), W(x2 + 0.06, y1 - 0.004, z0 - Land.LAND + 0.02)))


## one stone of a step, from x0 to x1, its top at y: a straight edge that stands out a finger's breadth, and a hollow three centimetres deep where everybody walks (xm)
static func _tread(k: Kit, x0: float, x1: float, y: float, zf: float, zb: float, xm: float) -> void:
	var n := maxi(2, ceili((x1 - x0) / 0.30))
	var top: Array = []
	for q: Array in [[zb, 0.0, 0.55], [lerpf(zb, zf, 0.5), 0.0, 0.85], [zf - 0.030, 0.0, 1.0], [zf - 0.008, -0.004, 1.08], [zf, -0.013, 1.12]]:
		var row := PackedVector3Array()
		for i in n + 1:
			var x := lerpf(x0, x1, float(i) / n)
			row.append(W(x, y + float(q[1]) - 0.030 * float(q[2]) * exp(-pow((x - xm) / 0.95, 2.0)), q[0]))
		top.append(row)
	k.sheet("gg.step", top, false, -1.0)
	var lip: PackedVector3Array = top[-1]
	var low := PackedVector3Array()
	for p: Vector3 in lip:
		low.append(W(p.x, y - 0.066, zf))
	k.sheet("gg.step", [lip, low], false, -1.0)
	k.quad("gg.step", W(x0, y - 0.24, zf - 0.016), W(x1, y - 0.24, zf - 0.016), W(x1, y - 0.060, zf - 0.016), W(x0, y - 0.060, zf - 0.016), Vector3.BACK)


## a handful of old snow in a corner (part, a metre each way): the corner is the origin, it lies toward +z, and away from the wall at its left (s -1) or its right (1)
static func _drift(k: Kit, v: int, s: float) -> String:
	var nm := "gor_drift_%d_%d" % [v, int(s)]
	if not k.has_part(nm):
		var p := k.part(nm, 60.0)
		var rows: Array = []
		for r in 7:
			var row := PackedVector3Array()
			for c in 9:
				var t := c / 8.0
				var far := 0.70 + 0.30 * h1(c, v + 51) + 0.12 * sin(c * 2.3 + v)      # (its edge is ragged)
				var w := r / 6.0 * far * (1.0 - 0.55 * t * t)
				var y := pow(1.0 - r / 6.0, 1.3) * pow(1.0 - t, 1.2) * (0.85 + 0.3 * h1(c + 9 * r, v + 53))
				row.append(W(t if s < 0.0 else t - 1.0, y if s < 0.0 else 0.0, w))
			rows.append(row)
		if s > 0.0:
			for r in 7:
				var from: PackedVector3Array = rows[r]
				var row := PackedVector3Array()
				for c in 9:
					var t := 1.0 - c / 8.0
					row.append(W(-t, pow(1.0 - r / 6.0, 1.3) * pow(1.0 - t, 1.2) * (0.85 + 0.3 * h1(c + 9 * r, v + 55)), from[8 - c].z))
				rows[r] = row
		p.sheet("n.snow", rows, false, -1.0)
	return nm


# ------------------------------------------------------------------ the overhang
## the rock at z, from under the ground to well back on its top: [x, y, how much of its roughness it may have]
static func _face(z: float) -> Array:
	var bx := Land.brow_x(z)
	var by := Land.ground(bx - 0.8, z)
	var sy := -34.0 + 22.0 * clampf((Land.Z0 - z) / 73.4, 0.0, 1.0) if z < Land.Z0 else Land.stair_y(z)
	var s := smoothstep(210.0, 225.0, z)
	var f := lerpf(lerpf(-11.5, -14.2, smoothstep(149.0, 141.0, z)), bx - 1.0, s)
	var H := maxf(by - sy, 0.4)
	var e := 1.0 - s
	var top := func(x: float) -> float: return Land.ground(x, z) + 0.05
	var back := minf(bx - 7.6, lerpf(-16.8, bx - 7.6, smoothstep(142.0, 147.0, z)))      # (as far as the land is cut away, or the sky stands in a slit behind the niche)
	return [[f + 0.9 * e, sy - 2.4, 0.3], [f, sy - 0.4, 0.7], [f - 0.8 * e, sy + 0.16 * H, 1.0], [f - 1.1 * e, sy + 0.40 * H, 1.0], [f - 0.5 * e, sy + 0.60 * H, 1.0], [lerpf(f, bx, 0.12), sy + 0.80 * H, 0.8],
		[lerpf(f, bx, 0.50), sy + 0.925 * H, 0.55], [lerpf(f, bx, 0.90), sy + 0.955 * H, 0.8], [bx + 0.35, by - 0.030 * H, 1.0], [bx + 0.05, by - 0.15, 0.5], [bx - 1.0, float(top.call(bx - 1.0)) + 0.05, 0.12],
		[bx - 3.0, float(top.call(bx - 3.0)) + 0.03, 0.0], [bx - 5.2, float(top.call(bx - 5.2)), 0.0], [back, float(top.call(back)) - 0.35, 0.0]]


## (far: the same rock with a quarter of its corners and nothing solid in it, for the tower, which looks down on it while the gorge itself is away)
static func cliff(k: Kit, far := false) -> void:
	var cuts := [2, 3, 5, 4, 4, 3, 3, 2, 1, 1, 2, 2, 1] if far else [3, 5, 9, 8, 7, 6, 6, 3, 2, 2, 3, 3, 3]
	var o := {"amp": 1.7, "size": 6.0, "seed": 9, "strata": 1.9}
	var cols: Array = []
	var nr := 1
	for c: int in cuts:
		nr += c
	var nz := 95 if far else 190
	for c in nz + 1:
		var zz := lerpf(130.6, 233.0, float(c) / nz)
		var q := _face(zz)
		var line: Array = []      # Vector3(x, y, rough)
		for s in cuts.size():
			var a := W(q[s][0], q[s][1], q[s][2])
			var b := W(q[s + 1][0], q[s + 1][1], q[s + 1][2])
			var a0 := W(q[maxi(0, s - 1)][0], q[maxi(0, s - 1)][1], q[s][2])
			var b1 := W(q[mini(q.size() - 1, s + 2)][0], q[mini(q.size() - 1, s + 2)][1], q[s + 1][2])
			for i in int(cuts[s]):
				var t := float(i) / int(cuts[s])
				line.append(a.lerp(b, t).lerp(a.cubic_interpolate(b, a0, b1, t), 0.55))
		line.append(W(q[-1][0], q[-1][1], 0.0))
		var col := PackedVector3Array()
		for r in nr:
			var p: Vector3 = line[r]
			var d: Vector3 = line[mini(r + 1, nr - 1)] - line[maxi(r - 1, 0)]
			var n := V(d.y, -d.x).normalized()
			var u := (Crag.out(W(p.x, p.y, zz), o) - 0.55) * p.z
			col.append(W(p.x + n.x * u, p.y + n.y * u, zz + 0.25 * u))
		cols.append(col)
	var rows: Array = []
	for r in nr:
		var row := PackedVector3Array()
		for col: PackedVector3Array in cols:
			row.append(col[r])
		rows.append(row)
	if far:
		Crag._grid(k, "n.rock", rows, Vector3.RIGHT, Vector3.ZERO, [])
		return
	# the ninth place: it is as deep as his back was, and has his outline
	var at := [nr, nz, 0, 0]
	for r in nr:
		var p: Vector3 = (rows[r] as PackedVector3Array)[int(nz * 0.06)]
		if p.y > -13.6 and p.y < 9.4 and p.x < -12.0:
			at = [mini(at[0], r), at[1], maxi(at[2], r), at[3]]
	for c in nz:
		var zz := lerpf(130.6, 233.0, float(c) / nz)
		if zz > 131.3 and zz < 142.8:
			at = [at[0], mini(at[1], c), at[2], maxi(at[3], c)]
	Crag._grid(k, "n.rock", rows, Vector3.RIGHT, Vector3.ZERO, [at])
	var before: int = k.buf("n.rock").i.size()
	Crag.inset(k, "n.rock", rows, at, 5, Vector3.RIGHT, func(p: Vector3) -> Vector3:
		var g := gone(p.y, p.z)
		if g <= 0.0:
			return p
		var in_ := lerpf(minf(p.x - 1.02, -16.25), minf(p.x - 0.80, -15.30), smoothstep(3.2, 5.4, p.y)) + 0.05 * Crag.field(17, 1.1).get_noise_2d(p.y * 1.3, p.z)      # (over his head the hill's own ground lies half a metre behind the rock)
		return W(lerpf(p.x, in_, g), p.y, p.z))
	_shaded(k, before)
	# what keeps one out of the rock (its foot; the rest is over one's head)
	var a := 131.0
	while a < 222.0:
		var q := _face(a + 2.0)
		k.sol_box(float(q[1][0]) - 5.0, float(q[1][1]) - 2.0, a, float(q[2][0]) + 0.75, float(q[1][1]) + 7.0, a + 4.0)
		a += 4.0


## where his back was, the rock is another: no rain has got there for as long as he stood, and somebody's lamp has smoked at his feet ever since. What of the last faces
## of "n.rock" (from index `from` on) lies as deep as that goes over to a darker one
static func _shaded(k: Kit, from: int) -> void:
	var a: Variant = k.buf("n.rock")
	var b: Variant = k.buf("gg.hollow")
	var back := k.xf.affine_inverse()
	var stay := (a.i as PackedInt32Array).slice(0, from)
	var got := {}
	for j in range(from, a.i.size(), 3):
		var deep := true
		for c in 3:
			var p: Vector3 = back * (a.v[a.i[j + c]] as Vector3)
			deep = deep and gone(p.y, p.z) > 0.90
		for c in 3:
			var o: int = a.i[j + c]
			if not deep:
				stay.append(o)
				continue
			if not got.has(o):
				got[o] = b.v.size()
				b.v.append(a.v[o])
				b.n.append(a.n[o])
				b.u.append(a.u[o])
				b.t.append_array((a.t as PackedFloat32Array).slice(4 * o, 4 * o + 4))
			b.i.append(got[o])
	a.i = stay


## how much of the rock is gone at a place on it, for the one who stood there (tools/make_ghost.py)
static var _gone: Image
static func gone(y: float, z: float) -> float:
	if _gone == null:
		_gone = Image.load_from_file(ProjectSettings.globalize_path("res://black_ninth/tex/ninth.png"))
	var u := (0.5 - (z - 137.0) / 10.34) * _gone.get_width() - 0.5
	var v := (0.5 - (y + 12.0 - GS) / 20.7) * _gone.get_height() - 0.5
	if u < 0.0 or v < 0.0 or u >= _gone.get_width() - 1 or v >= _gone.get_height() - 1:
		return 0.0
	var i := int(u)
	var j := int(v)
	return lerpf(lerpf(_gone.get_pixel(i, j).r, _gone.get_pixel(i + 1, j).r, u - i), lerpf(_gone.get_pixel(i, j + 1).r, _gone.get_pixel(i + 1, j + 1).r, u - i), v - j)


# ------------------------------------------------------------------ the eight
static func _seat(j: int) -> Transform3D:
	var turn := PI * 0.5 + 0.09 * (h1(j, 11) - 0.5)
	return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * GS), W(GX, floor_of(j) + 0.02, mid_of(j)))


## a small house of nine storeys (part), 2.6 high: all of it dark
const TOY_H := [0.275, 0.268, 0.258, 0.248, 0.240, 0.232, 0.222, 0.214, 0.206]
static func _toy_w(n: int) -> float:
	return lerpf(0.52, 0.27, n / 8.0)


static func _toy_y(n: int) -> float:
	var y := 0.0
	for i in n:
		y += float(TOY_H[i])
	return y


static func _toy(k: Kit) -> String:
	if k.has_part("toy_tower"):
		return "toy_tower"
	var p := k.part("toy_tower", 0.0)
	k.shadeless("toy_tower")
	p.bx("n.bas", -0.62, -0.13, -0.62, 0.62, 0.0, 0.62, 0.03, "")
	p.bx("l.crimson", -0.57, -0.17, -0.57, 0.57, -0.125, 0.57, 0.01, "t")
	for n in 9:
		var y := _toy_y(n)
		var h: float = TOY_H[n]
		var w := _toy_w(n)
		p.taper("n.lac", BnPlan.rect(-w, -w, w, w), y, BnPlan.rect(-w * 0.95, -w * 0.95, w * 0.95, w * 0.95), y + h * 0.72, {})
		for s in 4:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), W(0, y, 0)))
			p.quad("p.dark", W(-w * 0.80, h * 0.14, w * 0.995), W(w * 0.80, h * 0.14, w * 0.995), W(w * 0.78, h * 0.58, w * 0.965), W(-w * 0.78, h * 0.58, w * 0.965), Vector3.BACK)
			for q in 5:
				var x := w * (-0.80 + 0.40 * q)
				p.bx("n.lac", x - 0.014, h * 0.10, w * 0.93, x + 0.014, h * 0.62, w * 1.012, 0.0, "tbn")
			p.pop()
		# the eave: a red underside, a gilt edge, black slates, and a horn at each corner
		var e := w + 0.185
		var yo := y + h * 0.64
		p.flat("l.crimson", BnPlan.rect(-e, -e, e, e), yo, false)
		p.prism("n.giltb", BnPlan.rect(-e, -e, e, e), yo, yo + 0.018, {"top": false, "bot": false})
		p.taper("n.slate", BnPlan.rect(-e, -e, e, e), yo + 0.018, BnPlan.rect(-w * 0.86, -w * 0.86, w * 0.86, w * 0.86), y + h * 1.02, {})
		for s in 4:
			var d := V(1, 1).rotated(PI * 0.5 * s)
			p.tube("n.iron", PackedVector3Array([W(d.x * e * 0.93, yo + 0.03, d.y * e * 0.93), W(d.x * (e + 0.03), yo + 0.035, d.y * (e + 0.03)), W(d.x * (e + 0.075), yo + 0.10, d.y * (e + 0.075))]), [0.016, 0.013, 0.004], 5)
	var t := _toy_y(9)
	p.taper("n.slate", BnPlan.ngon(8, 0.30, 0.3927, V(0, 0)), t - 0.02, BnPlan.ngon(8, 0.05, 0.3927, V(0, 0)), t + 0.20, {})
	p.lathe("n.giltb", PackedVector2Array([V(0.05, t + 0.18), V(0.075, t + 0.24), V(0.03, t + 0.29), V(0.055, t + 0.33), V(0.02, t + 0.38), V(0.012, t + 0.60), V(0.0, t + 0.62)]), 10)
	return "toy_tower"


## where his small house stands (its foot, in the world's axes), and how high over that its one lit storey begins
static func small_house(j: int) -> Array:
	var xf := _seat(j)
	var at := W(0.0, 1.092, 0.455)      # on both hands, on one, or hung from the hands that are folded
	if KIND[j] == 1:
		at = W(-0.200, 1.138, 0.500)
	elif KIND[j] == 2:
		at = W(0.0, 0.700, 0.475)
	return [Transform3D(xf.basis.orthonormalized(), xf.origin) * (at * GS) + W(0, 0.17, 0), _toy_y(j)]


## the paper of that storey: it is a thing by itself, for they can be put out
static func lit_storey(j: int) -> Kit:
	var pk := Kit.new()
	var hl: float = TOY_H[j]
	var w := _toy_w(j)
	for s in 4:
		pk.push(Transform3D(Basis(Vector3.UP, 0.06 * (h1(j, 13) - 0.5) + PI * 0.5 * s), W(0, _toy_y(j), 0)))
		pk.quad("p." + str(EIGHT[j]), W(-w * 0.80, hl * 0.13, w * 1.003), W(w * 0.80, hl * 0.13, w * 1.003), W(w * 0.78, hl * 0.60, w * 0.973), W(-w * 0.78, hl * 0.60, w * 0.973), Vector3.BACK)
		pk.pop()
	return pk


static func _eight(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	var lamps: Array = []
	var papers: Array = []
	for j in 8:
		var y := floor_of(j)
		var zc := mid_of(j)
		var xf := _seat(j)
		var G := Transform3D(xf.basis.orthonormalized(), xf.origin)      # (his axes in metres)
		var hue: String = EIGHT[j]
		k.put(S.giant(k, KIND[j]), xf)
		# what he stands on: courses of cut stone down into the hill, and the ledge people leave things on
		k.taper("n.cut", BnPlan.rect(-13.2, zc - 4.20, -3.52, zc + 4.24), y - 4.4, BnPlan.rect(-13.2, zc - 4.12, -3.64, zc + 4.16), y - 0.42, {})
		k.bx("n.stone", -13.2, y - 0.52, zc - 4.22, -3.50, y - 0.34, zc + 4.26, 0.03, "bw")
		k.sol_box(-13.2, y - 4.4, zc - 4.20, -3.60, y + 1.13, zc + 4.24)
		# where the next flight comes up level with his plinth somebody has piled stones on the corner: past them it is two metres down on the other side
		_cairn(k, W(-3.93, y + 1.13, zc - 3.86), 0.66, 10, 200 + 7 * j)
		k.sol_box(-4.30, y + 1.0, zc - 4.24, -3.58, y + 1.85, zc - 3.42)
		if j == 0:      # (the lowest shows two metres of its footing to the road: what has come off the cliff in nine hundred years lies against it)
			for i in 30:      # (blocks behind, stones before them, and what has crumbled off both; none before the stone with the word on it)
				var big := i < 9
				var mid := not big and i < 18
				var bx := lerpf(-13.9, -5.7, (i % 9 + 0.5 + 0.7 * (h1(i, 301) - 0.5)) / 9.0)
				var bz := zc + (4.6 if big else (5.5 if mid else 6.2)) + 0.7 * h1(i, 302)
				var lies := Basis(Vector3.UP, TAU * h1(i, 303)) * Basis(Vector3.RIGHT, 0.9 * (h1(i, 305) - 0.5)) * Basis(Vector3.BACK, 0.9 * (h1(i, 306) - 0.5))
				var by := Land.ground(bx, bz, true) + (0.55 if big else (-0.12 if mid else -0.05))
				k.put(Crag.boulder(k, 1.15 if big else (0.70 if mid else 0.34), i % 4, "n.rockr", 0.90), Transform3D(lies.scaled(Vector3.ONE * lerpf(0.75, 1.2, h1(i, 304))), W(bx, by, bz)))
			k.sol_box(-14.2, y - 4.4, zc + 4.2, -5.2, y - 0.75, zc + 6.1)
		if j == 7:      # (behind the uppermost there is a cleft between his seat and the forecourt's wall)
			k.sol_box(-14.2, y, zc - 4.42, -8.1, y + 5.0, zc - 4.15)
		k.sol_box(-11.0, y + 1.0, zc - 2.6, -4.9, y + 9.0, zc + 2.6)
		k.bx("n.blk", -3.98, y - 0.3, zc - 1.75, -3.42, y + 0.40, zc + 1.75, 0.035, "b")
		k.sol_box(-3.98, y, zc - 1.75, -3.42, y + 0.40, zc + 1.75)
		# the iron face, and the place that was cut flat for it
		var fc := W(0.0, 1.655 * GS, 0.325 * GS)
		k.put(_visage(k, j), G * Transform3D(Basis(Vector3.RIGHT, 0.22), fc))
		# his small house: on both hands, on one, or hung from the hands that are folded
		var T: Vector3 = small_house(j)[0]
		k.put(_toy(k), Transform3D(Basis(Vector3.UP, 0.06 * (h1(j, 13) - 0.5)), T))
		if KIND[j] == 2:
			for s: float in [-1.0, 1.0]:
				k.tube("n.iron", PackedVector3Array([T + W(0, 2.72, 0), T + W(-0.10, 3.05, s * 0.14), G * (W(s * 0.05, 1.045, 0.44) * GS)]), 0.030, 5)
		# the one storey of it that is lit
		var yl := _toy_y(j)
		var pm: Node3D = z.call("mover", "Paper%d" % j, lit_storey(j), Transform3D(Basis.IDENTITY, L(T)))
		for c: Node in pm.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				papers.append([c, j])
		# (no farther than the wall across the stair: it shone over that on the hillside, with an edge drawn by a ruler)
		var o: OmniLight3D = z.call("omni", L(T + W(1.15, yl + 0.35, 0.0)), BnMats.lamp(hue), LAMP_E, LAMP_R, {"att": 0.85, "shadow": true, "cube": true, "fog": 0.55, "spec": 0.25, "size": 0.12, "name": "Lamp_" + hue})
		lamps.append([o, LAMP_E, j])
		# (a little of it stays under his chin, where the shadows of his hands would be all there is)
		z.call("omni", L(T + W(0.75, 1.6 + yl * 0.5, 0.0)), BnMats.lamp(hue), 2.4, 7.5, {"att": 1.0, "fog": 0.0, "spec": 0.15})
		lamps.append([(z.get("lamps") as Array)[-1], 2.4, j])
		# a hand on the hem of his robe
		var hp := L(G * (W(0.03, 0.165, 0.305) * GS))
		var jj := j
		z.call("use", hp, "Touch the hem", func(_c: Dictionary) -> bool:
			var first := not bool(host.call("has", "hem." + hue))
			host.call("set_flag", "hem." + hue)
			host.call("sound", "tick", z.transform * hp, 0.3)
			var n := 0
			for q: String in EIGHT:
				n += 1 if bool(host.call("has", "hem." + q)) else 0
			var more := ""
			if first and jj == 2 and bool(host.call("give", "qud", 1)):
				more = "\n\nYou have it in your hand now."
			if first and n == 8:
				more += "\n\nThat is all eight. There is one place left."
			host.call("toast", HEM[jj][0], str(HEM[jj][1]) + more, 8.0)
			return true, {"kind": "use", "id": "hem%d" % j, "reach": 2.7, "toward": hp, "box": [hp.x - 0.55, hp.y - 0.42, hp.z - 0.56, hp.x + 0.55, hp.y + 0.42, hp.z + 0.20]})
	# the white one's dressing: linen round the bolt in its cheek, and two ends of it hanging down
	var G7 := Transform3D(_seat(7).basis.orthonormalized(), _seat(7).origin)
	k.push(G7 * Transform3D(Basis.IDENTITY, W(-0.150, 1.585, 0.322) * GS))
	k.tube("c.wool", PackedVector3Array([W(-0.28, 0.02, -0.06), W(0.0, 0.05, 0.10), W(0.26, 0.0, -0.02)]), 0.19, 9)
	for s: float in [-1.0, 1.0]:
		var cl: Array = []
		for r in 7:
			var row := PackedVector3Array()
			for c in 4:
				row.append(W(s * 0.10 + 0.17 * (c / 3.0 - 0.5) + s * 0.05 * r * 0.4, -0.10 - 0.30 * r * (1.0 if s < 0.0 else 0.74), 0.20 + 0.03 * sin(r * 1.3 + c + s)))
			cl.append(row)
		k.sheet("c.wool", cl, false, 1.0, true)
	k.pop()
	z.set_meta("eight", {"lamps": lamps, "papers": papers, "t": -1.0})
	var e: Dictionary = z.get_meta("eight")
	z.call("tick", func(dt: float) -> void:
		var t: float = e["t"]
		if t < 0.0:
			return
		t += dt
		e["t"] = t if t < 9.0 else -1.0
		for q: Array in e["lamps"]:
			(q[0] as Light3D).light_energy = float(q[1]) * _burns(int(q[2]), t)
		for q: Array in e["papers"]:
			(q[0] as GeometryInstance3D).set_instance_shader_parameter("dim", _burns(int(q[1]), t)))


## the face of one of them (part), as it hangs there, its middle the origin: his own was taken off with a chisel, a hand and a half wider all round than the iron that
## was hung there for it, and that place is as pale as on the day. Eight bolts as thick as an arm
static func _visage(k: Kit, j: int) -> String:
	var nm := "gor_face_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var name: String = FACE[j]
	var s := 1.46
	var rows: Array = Masks._thin(Masks.grid(name), 2)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3.ZERO))
	O.cloth(p, "gg.face." + name, rows)
	Masks.trim(p, name, true)
	p.pop()
	if p.bufs.has("n.iron2"):      # (its horns and its hair have rusted with it)
		p.bufs["gg.iron"] = p.bufs["n.iron2"]
		p.bufs.erase("n.iron2")
	var pts := PackedVector2Array()
	for row: PackedVector3Array in rows:
		for q: Vector3 in [row[0], row[row.size() - 1]]:
			pts.append(V(q.x, q.y) * s)
	for row: PackedVector3Array in [rows[0], rows[-1]]:
		for q: Vector3 in row:
			pts.append(V(q.x, q.y) * s)
	var hull := Geometry2D.convex_hull(pts)
	# its outline, out from the middle: how far the iron goes in each direction, and as much more as somebody allowed himself with the chisel
	var edge := func(a: float) -> float:
		var u := V(cos(a), sin(a))
		for i in hull.size() - 1:
			var hit: Variant = Geometry2D.segment_intersects_segment(V(0, 0), u * 9.0, hull[i], hull[i + 1])
			if hit != null:
				return (hit as Vector2).length()
		return 1.6
	var n := 30
	var fore := PackedVector2Array()
	var back := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		var r := float(edge.call(a)) + 0.27 + 0.07 * (h1(i, 131 + j) - 0.5)
		fore.append(V(cos(a), -sin(a)) * r)      # (laid down: y is the way it looks)
		back.append(V(cos(a), -sin(a)) * (r + 0.16 + 0.10 * h1(i, 141 + j)))
	if Geometry2D.is_polygon_clockwise(fore) != Geometry2D.is_polygon_clockwise(BnPlan.rect(0, 0, 1, 1)):
		fore.reverse()
		back.reverse()
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.taper("gg.raw", back, -1.30, fore, -0.16, {})
	p.pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var r := float(edge.call(a)) + 0.115
		p.push(Transform3D(Basis(Vector3.BACK, 0.5 * (h1(i, 151 + j) - 0.5)), W(cos(a) * r, sin(a) * r, -0.16)))
		p.bx("gg.iron", -0.135, -0.135, -0.03, 0.135, 0.135, 0.045, 0.012, "n")
		p.ball("gg.iron", W(0, 0, 0.045), 0.085, 9, 0.8)
		p.pop()
	return nm


## how the eight go out, from the top down, and come back from the bottom up
static func _burns(j: int, t: float) -> float:
	var out := 0.5 + (7 - j) * 0.30
	var back := 5.2 + j * 0.30
	return maxf(1.0 - smoothstep(out, out + 0.18, t), smoothstep(back, back + 0.5, t))


## what has been left on the ledge before each of them: one thing for each Order, and butter lamps
static func _offerings(z: Node3D, k: Kit) -> void:
	for j in 8:
		var y := floor_of(j) + 0.40
		var zc := mid_of(j)
		for q in 5:
			if h1(j * 5 + q, 21) < 0.74:
				var s := 1.0 + 0.5 * h1(j * 5 + q, 22)
				O.light_butter(k, W(-3.72 + 0.09 * (h1(j * 5 + q, 23) - 0.5), y, zc - 1.45 + 0.30 * q + 0.08 * (h1(j * 5 + q, 24) - 0.5)), h1(j, q) * 3.0, s)
		# a scarf of his own colour, laid over the ledge
		var cl: Array = []
		var z0 := zc + 0.62 + 0.5 * h1(j, 25)
		for r in 9:
			var row := PackedVector3Array()
			for c in 5:
				var x := -3.92 + 0.115 * r
				var yy := y + 0.012 + 0.010 * sin(c * 2.1 + r) if x < -3.44 else y + 0.004 - (0.115 * (r - 4.2)) * 1.35
				row.append(W(minf(x, -3.395 + 0.010 * sin(c * 1.9 + j)), yy, z0 + 0.075 * c + 0.03 * sin(r * 0.8 + j)))
			cl.append(row)
		k.sheet("c." + EIGHT[j], cl, false, 1.0, true)
	var at := func(j: int, dz: float, yaw: float) -> Transform3D: return k.at(W(-3.70, floor_of(j) + 0.40, mid_of(j) + dz), yaw)
	k.put(P.bowl(k, "n.brz", 0.13), at.call(2, 0.36, 0.0))
	k.put(P.coins(k, 0.10, 0.03, "n.giltb"), (at.call(2, 0.36, 0.0) as Transform3D).translated(W(0, 0.045, 0)))
	k.put(P.torma(k, 0), at.call(0, 0.40, 1.4))
	k.put(P.torma(k, 1), at.call(4, 0.40, 1.6))
	k.put(P.torma(k, 0), at.call(6, 0.30, 1.6))
	k.put(P.bowl(k, "n.pale", 0.11), at.call(5, 0.40, 0.0))
	k.put(P.bowl(k, "n.brz", 0.10), at.call(3, 0.20, 0.0))
	# the end of the first seat, where the stair begins: everybody who has gone up has left a hand on it, and some a light; and what has come down from above since then
	var ys := floor_of(0)
	var flank := func(y: float) -> float: return mid_of(0) + lerpf(4.24, 4.16, clampf((y - ys + 4.4) / 3.98, 0.0, 1.0)) + 0.014
	for q in 26:
		var x := -3.95 - 3.4 * pow(h1(q, 141), 1.3)
		var y := -33.0 + 1.35 * h1(q, 142) + 0.25 * h1(q, 143)
		if y < ys - 0.62:
			k.put(_hand(k), Transform3D(Basis(Vector3.BACK, 0.9 * (h1(q, 144) - 0.5)), W(x, y, flank.call(y))))
	for q: Array in [[-7.9, 214.1, 1.25, 1], [-9.3, 214.6, 1.5, 2], [-6.6, 213.9, 0.62, 0], [-7.0, 215.2, 0.85, 2], [-8.4, 215.6, 0.75, 1], [-5.9, 214.7, 0.42, 1], [-5.4, 213.6, 0.36, 0], [-6.3, 215.7, 0.38, 2], [-10.6, 215.9, 1.05, 0], [-4.8, 214.9, 0.24, 1],
			[-5.1, 215.8, 0.30, 0], [-7.4, 216.4, 0.33, 2], [-4.4, 213.5, 0.20, 2], [-9.0, 216.8, 0.55, 0]]:
		var r: float = q[2]
		k.put(Crag.boulder(k, 0.7 if r > 0.55 else 0.4, int(q[3]), "n.rockr"), Transform3D(Basis(Vector3.UP, 2.1 * float(q[0])).scaled(Vector3.ONE * r / (0.7 if r > 0.55 else 0.4)), W(q[0], Land.ground(q[0], q[1], true) - 0.24 * r, q[1])))
	for q: Array in [[-4.62, 213.42, 1.5], [-4.86, 213.30, 1.2], [-4.45, 213.22, 1.1], [-5.10, 213.36, 1.35]]:
		O.light_butter(k, W(q[0], Land.ground(q[0], q[1], true) + 0.01, q[1]), 0.0, q[2])
	z.call("omni", L(W(-4.74, Land.ground(-4.74, 213.6, true) + 0.52, 213.95)), Color(1.0, 0.72, 0.42), 1.5, 5.6, {"spec": 0.0, "fog": 0.12, "att": 1.0, "size": 0.05})
	# hands, in lime, on the stone they stand on: each at the height at which somebody was glad of it
	for j in 9:
		for q in 9:
			if h1(j * 9 + q, 31) < 0.62:
				var t := h1(j * 9 + q, 32)
				var zz := Land.Z0 - Land.STEP * j - 0.4 - t * 4.6
				if j == 8 and t > 0.45:
					continue
				var y := Land.stair_y(zz) + 1.02 + 0.35 * h1(j * 9 + q, 33)
				var hi := floor_of(mini(j, 7)) - 0.6
				if y < hi and zz < mid_of(mini(j, 7)) + 4.1 and zz > mid_of(mini(j, 7)) - 4.0:
					var lean := lerpf(-3.52, -3.64, clampf((y - hi + 3.4) / 4.0, 0.0, 1.0))
					k.put(_hand(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.6 * (h1(j * 9 + q, 34) - 0.5)), W(lean + 0.012, y, zz)))


static func _hand(k: Kit) -> String:
	return (load("res://black_ninth/bn_z_shell.gd") as Script).call("_hand", k)


# ------------------------------------------------------------------ the ninth
static func _ninth(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0 := -11.4
	var x1 := -4.08
	# the plinth, and the stone at its edge that two feet are worn into
	k.taper("n.cut", BnPlan.rect(x0, 133.34, x1 + 0.10, 140.66), -12.4, BnPlan.rect(x0, 133.42, x1, 140.58), TOP - 0.14, {})
	k.bx("n.stone", x0 - 0.004, TOP - 0.16, 133.36, x1 + 0.06, TOP - 0.02, 140.64, 0.03, "b")
	k.sol_box(x0, -12.6, 133.36, x1 + 0.05, TOP, 140.64)
	var slab := BnPlan.rect(-5.35, 136.30, x1 + 0.03, 137.70)
	k.flat("n.path", BnPlan.rect(x0 + 0.03, 133.40, -5.35, 140.60), TOP)
	k.flat("n.path", BnPlan.rect(-5.35, 133.40, x1 + 0.03, 136.30), TOP)
	k.flat("n.path", BnPlan.rect(-5.35, 137.70, x1 + 0.03, 140.60), TOP)
	var feet: Array = []
	for i in 2:
		var c: Vector2 = FOOT[i]
		var s := -1.0 if i == 0 else 1.0
		var q := PackedVector2Array()
		for p: Array in [[0.135, -0.020], [0.128, 0.022], [0.080, 0.050], [0.020, 0.046], [-0.050, 0.030], [-0.100, 0.034], [-0.130, 0.012], [-0.128, -0.022], [-0.090, -0.036], [-0.020, -0.026], [0.050, -0.040], [0.110, -0.044]]:
			q.append(c + V(float(p[0]), float(p[1]) * s))
		feet.append(q)
	# (in three strips, each cut along the middle of a foot: a face with a hole in it is no polygon)
	var zs := [136.30, FOOT[0].y, FOOT[1].y, 137.70]
	for i in 3:
		var strip: Array[PackedVector2Array] = [BnPlan.rect(-5.35, zs[i], x1 + 0.03, zs[i + 1])]
		for f: PackedVector2Array in feet:
			var next: Array[PackedVector2Array] = []
			for q: PackedVector2Array in strip:
				next.append_array(Geometry2D.clip_polygons(q, f))
			strip = next
		for q: PackedVector2Array in strip:
			if not Geometry2D.is_polygon_clockwise(q):
				k.flat("n.path", q, TOP)
			else:
				var b := q.duplicate()
				b.reverse()
				k.flat("n.path", b, TOP)
	for f: PackedVector2Array in feet:
		k.flat("n.bas", f, TOP - 0.028)
		for j in f.size():
			var a := f[j]
			var b := f[(j + 1) % f.size()]
			var n := V((b - a).y, -(b - a).x).normalized()
			if n.dot((a + b) * 0.5 - f[0].lerp(f[6], 0.5)) > 0.0:
				n = -n
			k.quad("n.path", W(a.x, TOP - 0.03, a.y), W(b.x, TOP - 0.03, b.y), W(b.x, TOP, b.y), W(a.x, TOP, a.y), W(n.x, 0.2, n.y).normalized())
	# four staples as thick as an arm, two of them still in a line, two pulled out and bent
	for q: Array in [[0.9, 135.1, 0.0], [0.7, 138.9, 0.9], [-5.0, 135.2, 0.7], [-5.3, 138.8, 0.0]]:
		var y: float = q[0]
		var zz: float = q[1]
		var b: float = q[2]
		var rx := -16.6
		var pts := PackedVector3Array()
		for t: Array in [[0.0, -0.45, 0.0], [1.7, -0.42, 0.0], [2.05, -0.20, 0.0], [2.10, 0.05, 0.0], [2.05, 0.28, 0.0], [1.7, 0.48, 0.0], [0.0, 0.50, 0.0]]:
			var u := float(t[0])
			pts.append(W(rx + u * 1.62 * (1.0 - 0.25 * b), y - 0.55 * b * smoothstep(0.6, 2.1, u) + 0.35 * b * sin(float(t[1]) * 4.0), zz + float(t[1]) + 0.5 * b * smoothstep(0.9, 2.1, u)))
		k.tube("gg.iron", Kit.bend(pts, 0.22, 4), 0.105, 8)
	# one light on his plinth, that somebody sees to; and over the small door a lantern, whose light goes along the wall
	O.light_butter(k, W(-9.6, TOP + 0.004, 137.05), 0.4, 1.9)
	z.call("omni", L(W(-9.5, TOP + 0.36, 137.05)), Color(1.0, 0.70, 0.38), 0.7, 4.6, {"fog": 0.2, "spec": 0.1, "att": 1.1, "name": "LampNinth"})
	k.tube("n.iron", PackedVector3Array([W(-15.2, -8.55, 132.5), W(-14.2, -8.45, 132.55), W(-13.45, -8.50, 132.6)]), 0.030, 6, true)
	k.tube("n.iron", PackedVector3Array([W(-15.2, -9.3, 132.5), W(-14.2, -8.50, 132.55)]), 0.022, 6)
	k.put(O.hexlamp(k, 0.42, 0.20, 0.42, "p.oil"), k.at(W(-13.50, -8.52, 132.6)))
	z.call("omni", L(W(-13.50, -9.20, 132.6)), Color(1.0, 0.66, 0.36), 5.2, 14.0, {"shadow": true, "cube": true, "fog": 0.25, "spec": 0.15, "att": 0.9, "size": 0.05, "name": "LampSmallDoor"})
	# where he stood the rock is pale
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://black_ninth/tex/ghost.png"))
	im.generate_mipmaps()
	var d := Decal.new()
	d.name = "Ninth"
	d.texture_albedo = ImageTexture.create_from_image(im)
	d.size = W(10.34, 8.0, 20.7)
	d.albedo_mix = 1.0
	d.modulate = Color(0.60, 0.585, 0.56)      # (a shade cleaner than the rock beside it, no more: as pale as it was he had stayed as a ghost)
	d.normal_fade = 0.35
	d.upper_fade = 0.2
	d.lower_fade = 0.2
	d.cull_mask = z.call("layers")
	d.transform = Transform3D(Basis(W(0, 0, -1), W(1, 0, 0), W(0, -1, 0)), L(W(-15.0, -12.0 + GS, 137.0)))
	z.add_child(d)
	# one may stand there
	var up := L(W(-4.6, TOP + 0.02, 137.0))
	z.call("use", L(W(x1 - 0.25, TOP - 0.10, 137.9)), "Climb up on it", func(_c: Dictionary) -> bool:
		host.call("haul_in", "gorge", [L(W(-3.3, -11.98, 137.0)), L(W(-3.7, TOP + 0.05, 137.0)), up], 1.8, {"look": L(W(30.0, -14.0, 150.0)), "then": func() -> void: _stand(z)})
		return true, {"kind": "use", "id": "plinth", "reach": 2.4, "when": func() -> bool: return (host.call("eye_feet") as Vector3).y < TOP - 0.4})
	# the small door behind it, that opens from the other side
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(-13.50, -12.0, 132.33)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.blk", minf(s * 0.50, s * 0.98), -0.1, -1.4, maxf(s * 0.50, s * 0.98), 2.18, 0.16, 0.05, "nb")
	k.bx("n.blk", -1.12, 2.14, -1.4, 1.12, 2.72, 0.20, 0.06, "n")
	k.bx("n.tar", -0.51, -0.05, -0.10, 0.51, 2.16, 0.0, 0.0, "nb")
	for y: float in [0.42, 1.10, 1.78]:
		k.bx("n.iron", -0.49, y - 0.045, -0.02, 0.47, y + 0.045, 0.022, 0.006, "n")
		for x: float in [-0.36, -0.12, 0.12, 0.36]:
			k.ball("n.iron", W(x, y, 0.024), 0.022, 6, 0.8)
	k.bx("n.blk", -0.98, -0.12, -0.2, 0.98, 0.012, 0.42, 0.03, "b")
	k.sol_box(-1.1, -0.2, -1.4, 1.1, 2.7, 0.03)
	k.pop()
	var dp := L(W(-13.46, -10.85, 132.33))
	z.call("use", dp, "Try the small door", func(_c: Dictionary) -> bool:
		host.call("sound", "latch", z.transform * dp, 0.4)
		host.call("toast", "A small door", "It does not move, and it does not rattle either. It fits very well.\n\n*No. 555.* No handle, no keyhole, no wear on the sill. It is oiled. It opens outward, and so far only at night.", 7.0)
		return true, {"kind": "use", "id": "smalldoor", "reach": 1.9})


static func _stand(z: Node3D) -> void:
	var host: Node = z.get("host")
	host.call("set_flag", "stood.ninth")
	var all := true
	for q: String in EIGHT:
		all = all and bool(host.call("has", "hem." + q))
	if not all:
		host.call("toast", "Two feet", "They are worn into the stone as deep as two fingers. They fit.\n\nFrom here one sees all eight of them from behind the ear, and the road, and whoever is on it.", 8.0)
		return
	var e: Dictionary = z.get_meta("eight")
	if float(e["t"]) >= 0.0:
		return
	e["t"] = 0.0
	host.call("set_flag", "stood.all")
	host.call("sound", "horn", z.transform * L(W(0, 20, 60)), 0.8)
	host.call("toast", "The ninth", "They go out from the top down. For as long as one can hold one's breath there is nothing on the stair at all.\n\nThen they come back, from the bottom up, and that is eight; and somebody in the gate has begun to laugh, and thinks better of it.", 10.0)


# ------------------------------------------------------------------ the forecourt
static func _forecourt(z: Node3D, k: Kit) -> void:
	k.flat("gg.yard", PackedVector2Array([V(FORE[0], FORE[1]), V(FORE[2], FORE[1]), V(FORE[2], FORE[3]), V(FORE[0], FORE[3])]), -12.0018)
	k.quad("n.path", W(FORE[0], -12.9, FORE[3]), W(FORE[2], -12.9, FORE[3]), W(FORE[2], -12.0018, FORE[3]), W(FORE[0], -12.0018, FORE[3]), Vector3.BACK)      # (its riser: from the last steps one looks between two stones, under it)
	k.sol_floor(BnPlan.rect(FORE[0], FORE[1] - 1.0, FORE[2] + 0.6, FORE[3]), -12.0, 0.8)
	# its edge toward the stair
	for q: Array in [[-3.98, -3.60], [2.20, FORE[2]]]:
		var a := float(q[0])
		var i := 0
		while a < float(q[1]) - 0.05:
			var b := minf(float(q[1]), a + 0.8 + 0.7 * h1(i, 41))
			k.bx("n.blk", a + 0.006, -12.9, FORE[3] - 0.42, b - 0.006, -11.99 + 0.012 * h1(i, 42), FORE[3] + 0.10, 0.03, "bn")
			a = b
			i += 1
	# two lanterns at the head of the stair
	for s: float in [0.0, 1.0]:
		var p := W(3.9 + 5.0 * s, -12.0, 141.2 - 0.5 * s)
		k.put(O.stonelamp(k, "p.lant"), k.at(p, 0.1 * s))
		k.sol_cyl(p, 0.36, 2.1)
		z.call("lights_too", z.call("omni", L(p + W(0, 1.62, 0.0)), Color(1.0, 0.20, 0.10), 1.5, 7.0, {"fog": 0.35, "spec": 0.2, "att": 1.1}), ["shell"])
	# the sticks: fifty-one of them, against the wall by the gate
	for j in 51:
		var u := h1(j, 51)
		var zz := lerpf(131.75, 134.3, u)
		var ln := 1.15 + 0.5 * h1(j, 52)
		var f := 0.34 + 0.28 * h1(j, 53)
		var a := W(11.78 - f, -12.0, zz + 0.5 * (h1(j, 54) - 0.5))
		var b := W(11.80 - 0.03 * (j % 4), -12.0 + sqrt(maxf(0.3, ln * ln - f * f)), zz)
		k.tube(["n.pale", "n.beam", "n.plank"][j % 3], PackedVector3Array([a, a.lerp(b, 0.5) + W(0.0, 0.0, 0.03 * (h1(j, 55) - 0.5)), b]), 0.012 + 0.005 * h1(j, 56), 6, true)


# ------------------------------------------------------------------ what keeps one on the way
## a rough stone (part): its middle the origin, a metre long along z, 0.36 high, 0.6 wide. A slab that split along its bed and broke off anyhow at its ends
static func _rough(k: Kit, v: int) -> String:
	var nm := "rough_%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var n := 7 + v % 3
		var rings: Array = []
		# (at each height the outline is another one: that is what leans its broken faces this way and that)
		for q: Array in [[-0.18, 0.84, 1], [-0.125, 1.0, 2], [0.115 - 0.02 * (v % 2), 0.94, 3], [0.18, 0.80, 4]]:
			var ring := PackedVector2Array()
			for j in n:
				var b := TAU * (j + 0.50 * (h1(j, v + 40) - 0.5)) / n + 0.3 * v
				var c := V(cos(b), sin(b))
				c /= pow(pow(absf(c.x), 3.4) + pow(absf(c.y), 3.4), 1.0 / 3.4)
				var far := 0.84 + 0.20 * h1(j, v + 60) + 0.07 * (h1(j, v * 9 + int(q[2])) - 0.5)
				ring.append(V(c.x * 0.31, c.y * 0.51) * far * float(q[1]))
			rings.append([ring, q[0]])
		for j in 3:
			p.taper("n.rockw", rings[j][0], rings[j][1], rings[j + 1][0], rings[j + 1][1], {"top": j == 2, "bot": j == 0})
	return nm


## a dry wall `n` courses high along a line on the land (each course where the land is); solid: it keeps the feet in up to 3 m whatever is drawn
static func _wall(k: Kit, pts: PackedVector3Array, n: int, seed: int, solid := true) -> void:
	for c in n + 1:
		var at := 0.0
		var i := 0
		var tot := 0.0
		for j in range(1, pts.size()):
			tot += pts[j].distance_to(pts[j - 1])
		while at < tot - 0.2:
			var ln := 0.50 + 0.55 * h1(i + c * 97, seed)
			if c == n:
				ln = 0.62 + 0.35 * h1(i, seed + 1)
			var t := minf(at + ln * 0.5, tot)
			var d := t
			var j := 1
			while j < pts.size() - 1 and d > pts[j].distance_to(pts[j - 1]):
				d -= pts[j].distance_to(pts[j - 1])
				j += 1
			var u := pts[j] - pts[j - 1]
			var p := pts[j - 1] + u.normalized() * d
			var yaw := atan2(u.x, u.z) + 0.16 * (h1(i + c * 31, seed + 2) - 0.5)
			var y := p.y + 0.17 + 0.31 * c + 0.03 * (h1(i + c * 13, seed + 3) - 0.5)
			var s := W(1.0 + 0.16 * h1(i + c * 7, seed + 4) if c < n else 1.12, 1.0 if c < n else 0.72, ln * 1.08)
			if c < n or h1(i, seed + 5) < 0.93:
				k.put(_rough(k, (i * 3 + c * 5 + seed) % 6), Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 0.10 * (h1(i + c * 17, seed + 6) - 0.5)).scaled(s), W(p.x, y - (0.05 if c == n else 0.0), p.z) + W(cos(yaw), 0, -sin(yaw)) * 0.05 * (h1(i + c * 19, seed + 7) - 0.5)))
			at += ln
			i += 1
	if solid:
		keep_in(k, pts)


## (for the turntable: a piece of wall, a cairn, and the six stones they are made of)
static func stones(k: Kit) -> void:
	_wall(k, PackedVector3Array([W(-2.6, 0, -0.8), W(1.4, 0, -0.8)]), 3, 300, false)
	_cairn(k, W(0.6, 0.0, 0.9), 1.45, 34, 99)
	for v in 6:
		k.put(_rough(k, v), Transform3D(Basis(Vector3.UP, 0.5 * v), W(-2.6 + 0.45 * v, 0.17, 0.55 + 0.62 * (v % 2))))


## what is left of a dry wall: blocks of every size, two abreast and leaning on one another, here a yard high and there a course, and the rest of them in the grass
static func _ruin(k: Kit, pts: PackedVector3Array, hi: float, seed: int) -> void:
	var tot := 0.0
	for j in range(1, pts.size()):
		tot += pts[j].distance_to(pts[j - 1])
	var on := func(d: float) -> Array:      # [where, which way it runs]
		var j := 1
		while j < pts.size() - 1 and d > pts[j].distance_to(pts[j - 1]):
			d -= pts[j].distance_to(pts[j - 1])
			j += 1
		var u := pts[j] - pts[j - 1]
		return [pts[j - 1] + u.normalized() * minf(d, u.length()), V(u.x, u.z).normalized()]
	var lay := func(p: Vector2, y: float, yaw: float, size: Vector3, i: int, tip: float) -> void:
		var v := int(h1(i, seed + 40) * 4.0)
		var b := Basis(Vector3.UP, yaw) * Basis(W(h1(i, seed + 41) - 0.5, 0.0, h1(i, seed + 42) - 0.5).normalized(), tip)
		k.put(Crag.boulder(k, 0.32, 20 + v, "n.rockr", 0.90), Transform3D(b * Basis.from_scale(size / 0.60), W(p.x, y, p.y)))
	var i := 0
	var f := Crag.field(seed, 5.0)
	for side: float in [-1.0, 1.0]:
		var at := 0.0
		while at < tot:
			var q: Array = on.call(at)
			var p: Vector3 = q[0]
			var u: Vector2 = q[1]
			var out := V(-u.y, u.x) * side
			var ln := 0.30 + 0.42 * h1(i, seed + 1)
			var h := hi * clampf(0.52 + 1.3 * f.get_noise_2d(at * 1.7, side * 0.4), 0.0, 1.0)      # (how much of it still stands here)
			var y := Land.ground(p.x, p.z, true) - 0.06
			var top := y
			while top < y + h - 0.08:
				var th := 0.17 + 0.13 * h1(i, seed + 2)
				var off := out * (0.17 + 0.07 * (h1(i, seed + 3) - 0.5) - 0.05 * (top - y)) + u * 0.12 * (h1(i, seed + 4) - 0.5)
				lay.call(V(p.x, p.z) + off, top + th * 0.5, atan2(u.x, u.y) + 0.5 * (h1(i, seed + 5) - 0.5), W(0.30 + 0.12 * h1(i, seed + 6), th * 1.12, ln * 1.10), i, 0.16 * h1(i, seed + 7))
				top += th
				i += 1
			if h1(i, seed + 8) < 0.50:      # (and one that has rolled off)
				var d := 0.45 + 1.15 * pow(h1(i, seed + 9), 1.6)
				var g := V(p.x, p.z) + out * d + u * 0.4 * (h1(i, seed + 10) - 0.5)
				var r := 0.16 + 0.24 * h1(i, seed + 11)
				lay.call(g, Land.ground(g.x, g.y, true) + r * 0.22, TAU * h1(i, seed + 12), W(r * 1.5, r, r * 1.8), i + 900, 0.7 * h1(i, seed + 13))
			i += 1
			at += ln * 0.94


static func keep_in(k: Kit, pts: PackedVector3Array, h := 3.0, t := 0.28) -> void:
	for j in range(1, pts.size()):
		var a := pts[j - 1]
		var b := pts[j]
		var n := V((b - a).z, -(b - a).x).normalized() * t
		var e := V((b - a).x, (b - a).z).normalized() * 0.1
		var q := PackedVector3Array()
		for p: Vector3 in [a - W(e.x, 0, e.y), b + W(e.x, 0, e.y)]:
			for s: float in [-1.0, 1.0]:
				q.append(W(p.x + n.x * s, p.y - 1.0, p.z + n.y * s))
				q.append(W(p.x + n.x * s, p.y + h, p.z + n.y * s))
		k.sol_hull(q)


static func _parapet(k: Kit) -> void:
	# from the gate's east tower round the forecourt, and down the stair on its right
	var g := func(x: float, zz: float) -> Vector3: return W(x, Land.stair_y(zz) - 0.05, zz)
	_wall(k, PackedVector3Array([W(12.12, -12.0, 131.2), W(12.12, -12.0, 142.1)]), 3, 300)
	_wall(k, PackedVector3Array([W(12.0, -12.0, 142.18), W(2.75, -12.0, 142.18)]), 3, 310)
	for j in range(8, -1, -1):
		var zf := Land.Z0 - Land.STEP * j
		var x: float = float(Land.XM[j]) + 2.50
		_wall(k, PackedVector3Array([g.call(x, zf - 15 * Land.RUN + 0.01), g.call(x, zf - 7.5 * Land.RUN), g.call(x, zf - 0.02)]), 3, 320 + j)
		if j > 0:
			var x0: float = float(Land.XM[j - 1]) + 2.50
			var y := floor_of(j - 1)
			_wall(k, PackedVector3Array([W(x, y, zf), W(maxf(x, x0) + 0.05, y, zf + 0.5), W(maxf(x, x0) + 0.05, y, zf + Land.LAND - 0.5), W(x0, y, zf + Land.LAND)]), 3, 340 + j)
	# (at their left there is the stone they stand on; the last gap is under the lowest)
	keep_in(k, PackedVector3Array([W(-3.9, -34.0, 212.8), W(-3.95, -34.0, 216.9)]))


# ------------------------------------------------------------------ the road
static func _on_road(zz: float, side: float) -> Vector3:
	var d := way(zz)
	var p := V(Land.stair_x(zz), zz) + V(-d.y, d.x) * side      # (side + is the right hand of whoever goes to the house)
	return W(p.x, Land.ground(p.x, p.y, true), p.y)


static func _road(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# its borders
	var rt := PackedVector3Array([W(4.0, -34.0, 215.9)])
	var lf := PackedVector3Array([W(-4.2, -34.0, 217.5)])
	var zz := 219.0
	while zz < 262.5:
		var w := lerpf(3.4, 5.0, smoothstep(219.0, 236.0, zz))
		rt.append(_on_road(zz, w))
		lf.append(_on_road(zz, -w))
		zz += 3.0
	keep_in(k, rt, 3.2, 0.2)
	keep_in(k, lf, 3.2, 0.2)
	keep_in(k, PackedVector3Array([lf[-1], W(rt[-1].x, lf[-1].y, rt[-1].z)]), 3.2, 0.3)      # (from side to side, both ends as high: the walk test knows this one by its measures, and lets the house's own people through)
	# a wall that was once along the right of it, and what is left of it farther up
	_ruin(k, rt.slice(0, 5), 1.05, 360)
	_ruin(k, rt.slice(6, 10), 0.62, 366)
	_ruin(k, rt.slice(11, 14), 0.48, 369)
	_ruin(k, lf.slice(4, 7), 0.55, 372)
	for j in rt.size():
		for s in 2:
			var a: Vector3 = (rt if s == 0 else lf)[j]
			if h1(j, 61 + s) < 0.72:
				var r := 0.28 + 0.75 * pow(h1(j, 63 + s), 2.0)
				var p := a + W(1.2 * (h1(j, 65 + s) - 0.5), 0, 1.2 * (h1(j, 67 + s) - 0.5))
				k.put(Crag.boulder(k, [0.4, 0.7, 1.1][int(r * 2.7) % 3], j % 3, "n.rockr"), Transform3D(Basis(Vector3.UP, TAU * h1(j, 69 + s)).scaled(Vector3.ONE * lerpf(0.8, 1.2, h1(j, 71))), W(p.x, Land.ground(p.x, p.z, true) - 0.10, p.z)))
	# the bar: two posts, a pole, and black hair along it from everybody's yak
	var d := way(BAR)
	var c := W(Land.stair_x(BAR), 0.0, BAR)
	var r := W(-d.y, 0, d.x)
	var gy := Land.ground(c.x, c.z, true)
	var yaw := atan2(-r.z, r.x)
	for s: float in [-1.0, 1.0]:
		var p := c + r * 3.15 * s
		var y := Land.ground(p.x, p.z, true)
		k.tube("n.beam", PackedVector3Array([W(p.x, y - 0.4, p.z), W(p.x + 0.03 * s, y + 1.6, p.z), W(p.x, y + 3.35, p.z)]), [0.135, 0.12, 0.10], 9, true)
		k.sol_cyl(W(p.x, y, p.z), 0.16, 3.2)
		k.tube("n.ropek", _ring(W(p.x, gy + 2.82, p.z), 0.135, 5), 0.018, 4)
		_cairn(k, W(p.x, y, p.z) + r * 1.15 * s, 1.15, 17, 80 + int(s))
		k.sol_cyl(W(p.x, y, p.z) + r * 1.15 * s, 0.56, 1.3)
		k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + 0.35 * s) * Basis(Vector3.RIGHT, 0.10), W(p.x, y + 1.36, p.z) + r * 1.15 * s))
		k.put(S.part(k, "skull", {"bone": "s.bone", "horn": "s.horn"}), k.at(Vector3.ZERO))
		k.pop()
	var a := c - r * 3.55
	var b := c + r * 3.60
	k.tube("n.beam", PackedVector3Array([W(a.x, gy + 2.86, a.z), W(c.x, gy + 2.80, c.z), W(b.x, gy + 2.92, b.z)]), [0.075, 0.085, 0.07], 8, true)
	for j in 46:
		var t := (j + 0.5 * h1(j, 91)) / 45.5
		var p := a.lerp(b, lerpf(0.09, 0.92, minf(t, 1.0)))
		var ln := 0.55 + 0.75 * h1(j, 92) + 0.35 * sin(t * PI)
		k.put(_calm(k, _hank(k, j % 4)), Transform3D(Basis(Vector3.UP, yaw + 0.8 * (h1(j, 93) - 0.5)).scaled(W(1.0, ln, 1.0)), W(p.x, gy + 2.80, p.z)))
	var back := L(W(c.x, gy + 1.3, c.z) - W(d.x, 0, d.y) * 0.8)
	z.call("use", back, "Go back the way you came", func(_c: Dictionary) -> bool:
		host.call("toast", "The road", "It goes down to the river that is not there, and over the saddle, and in two days to a town where people lock their doors.\n\nYou have got as far as deciding which foot to begin with. Both of them seem to be pointing at the house.", 9.0)
		return true, {"kind": "use", "id": "back", "reach": 2.6, "toward": back})
	# poles with a long black flag to each, on the left, where one's hand is
	for q: float in [250.5, 244.0, 237.5, 231.5, 225.5]:
		var p := _on_road(q, -lerpf(3.0, 4.4, smoothstep(219.0, 236.0, q)))
		k.put(_calm(k, _darchor(k)), k.at(p, yaw + 0.35 * h1(int(q), 95)))
		k.sol_cyl(p, 0.09, 3.0)
		k.sol_cyl(p, 0.36, 0.30)
		for i in 5:
			k.put(_rough(k, i), Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * 0.55), p + W(cos(i * 1.257) * 0.26, 0.05, sin(i * 1.257) * 0.26)))
	# the word, on a stone that leans where the stair begins, on the left, and looks down the road at whoever is coming
	k.push(Transform3D(Basis(Vector3.UP, 0.72) * Basis(Vector3.RIGHT, -0.13), W(-4.55, -34.0, 217.55)))
	_word(k)
	k.sol_box(-1.05, -0.6, -0.95, 1.05, 1.25, 0.03)
	for q: Array in [[1.12, 0.06, 0.02, 0.62, 0.4], [1.25, 0.02, 0.42, 0.44, 1.7], [-0.35, 0.00, 0.34, 0.52, 1.5], [0.42, -0.01, 0.38, 0.60, 1.62], [0.95, -0.03, 0.56, 0.36, 0.2], [-1.28, 0.04, -0.12, 0.70, 0.9]]:
		k.put(_rough(k, int(absf(float(q[0])) * 7.0) % 6), Transform3D(Basis(Vector3.UP, q[4]).scaled(Vector3.ONE * float(q[3])), W(q[0], q[1], q[2])))
	# three lights on a flat stone, at arm's length from its left edge: what burns square before a word burns it out
	k.put(_rough(k, 1), Transform3D(Basis(Vector3.UP, 1.1).scaled(W(1.0, 0.9, 0.7)), W(-1.32, 0.12, 0.52)))
	k.pop()
	var by := Transform3D(Basis(Vector3.UP, 0.72), W(-4.55, -34.0, 217.55))
	for q: Array in [[-1.42, 0.50, 1.5], [-1.20, 0.60, 1.25], [-1.30, 0.36, 1.15]]:
		O.light_butter(k, by * W(q[0], 0.27, q[1]), 0.0, q[2])
	z.call("lights_too", z.call("omni", L(by * W(-1.30, 0.62, 0.50)), Color(1.0, 0.72, 0.42), 1.5, 4.6, {"spec": 0.0, "fog": 0.10, "att": 1.0, "shadow": true, "size": 0.03}), ["shell"])
	# the cairn at its foot, on the right; and the stone one adds to it
	var cp := W(2.35, -34.0, 220.3)
	cp.y = Land.ground(cp.x, cp.z, true)
	_cairn(k, cp, 1.45, 34, 99)
	k.sol_cyl(cp, 0.72, 1.6)
	k.sol_box(-16.0, -12.5, 129.0, -13.92, -8.5, 142.6)      # (the foot of the rock, west of the last landing)
	var sk := Kit.new()
	sk.put(_rough(sk, 2), Transform3D(Basis(Vector3.UP, 0.7).scaled(W(0.42, 0.55, 0.30)), Vector3.ZERO))
	var mine: Node3D = z.call("mover", "MyStone", sk, Transform3D(Basis.IDENTITY, L(cp + W(-0.05, 1.56, 0.04))))
	mine.visible = false
	var top := L(cp + W(-0.10, 1.05, -0.35))
	z.call("use", top, "Put a stone on it", func(_c: Dictionary) -> bool:
		mine.visible = true
		host.call("set_flag", "stone.put")
		host.call("sound", "clack", z.transform * top, 0.6)
		host.call("toast", "A cairn", "It stays where it is put. There was a place for it.\n\n*No. 544.* One adds a stone and goes round. In the rest of the Sultanate one goes round with one's right hand to it, for luck; here, with the left. The stones do not seem to mind.\n\nThere are people who cannot walk past this without taking one off.", 10.0)
		return true, {"kind": "use", "id": "cairn", "reach": 2.6, "until": func() -> bool: return mine.visible})


## THE FIRST WORD OF THE HOUSE: a boulder up to one's chest, one side of it dressed, and the word cut into that three centimetres deep, with a flat bottom that somebody
## blackens every spring. Its foot the origin, it looks to +z
static func _word(k: Kit) -> void:
	# the boulder, and a smaller one it leans on: so far back that no corner of either comes before the dressed side
	for q: Array in [[0.02, 0.05, 1.72, 1.22, 1.05, 0.4, 3], [-0.95, 0.0, 0.95, 0.72, 0.9, 1.9, 1], [1.02, 0.0, 0.86, 0.80, 0.95, 4.0, 2]]:
		var nm := Crag.boulder(k, 0.7, int(q[6]), "n.rockr", 0.95)
		var T := Transform3D(Basis.from_scale(W(q[2], q[3], q[4])) * Basis(Vector3.UP, q[5]), W(q[0], q[1], 0.0))
		var far := -9.0
		for v: Vector3 in (k.parts[nm] as Kit).bufs["n.rockr"].v:
			var c := T * v
			if absf(c.x) < 1.0 and c.y > 0.14 and c.y < 1.12:
				far = maxf(far, c.z)
		T.origin.z = -far - 0.11
		k.put(nm, T)
	# the dressed side: 2.2 m by 1.0, its edge falls back into the rock
	var ink: Image = (BnMats.sheet("signs") as Texture2D).get_image()
	var a: Vector4 = BnMats.sign_at("lepht")
	var iw := float(ink.get_width())
	var ih := float(ink.get_height())
	var wide := 0.83                                                                             # (of the piece: the word)
	var high := wide * 2.24 * (a.w - a.y) * ih / ((a.z - a.x) * iw)
	var nx := 236
	var ny := 96
	var rows: Array = []
	for j in ny + 1:
		var row := PackedVector3Array()
		var t := float(j) / ny
		for i in nx + 1:
			var s := float(i) / nx
			var u := 2.0 * s - 1.0
			var v := 1.0 - 2.0 * t
			var x := u * (1.12 + 0.030 * sin(v * 3.1 + 0.6) + 0.018 * sin(v * 7.3))
			var y := 0.655 + v * (0.50 + 0.022 * sin(u * 4.7 + 1.0) + 0.014 * sin(u * 11.3))
			var e := pow(pow(absf(u), 6.0) + pow(absf(v), 5.0), 0.18)
			var z := 0.012 * sin(x * 3.3 + y * 2.1) - 0.045 * u * u - 0.34 * pow(smoothstep(0.86, 1.05, e), 1.5)
			var p := V((s - 0.5) / wide + 0.5, (t - 0.5) / high + 0.5)
			if p.x > 0.0 and p.x < 1.0 and p.y > 0.0 and p.y < 1.0:
				z -= 0.032 * smoothstep(0.25, 0.70, _grey(ink, V(lerpf(a.x, a.z, p.x) * iw, lerpf(a.y, a.w, p.y) * ih)))
			row.append(W(x, y, z))
		rows.append(row)
	O.cloth(k, "gg.word", rows)


static func _grey(im: Image, p: Vector2) -> float:
	var x := clampf(p.x - 0.5, 0.0, im.get_width() - 1.01)
	var y := clampf(p.y - 0.5, 0.0, im.get_height() - 1.01)
	var i := int(x)
	var j := int(y)
	return lerpf(lerpf(im.get_pixel(i, j).r, im.get_pixel(i + 1, j).r, x - i), lerpf(im.get_pixel(i, j + 1).r, im.get_pixel(i + 1, j + 1).r, x - i), y - j)


static func _ring(c: Vector3, r: float, turns: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in turns * 10 + 1:
		out.append(c + W(cos(TAU * j / 10.0) * r, 0.034 * j / 10.0, sin(TAU * j / 10.0) * r))
	return out


## a hank of black hair as long as its scale says (part), hung from the origin
static func _hank(k: Kit, v: int) -> String:
	var nm := "hank_%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		for i in 3:
			var a := PI * i / 3.0 + 0.4 * v
			var s := W(cos(a), 0, sin(a))
			p.panel("hl.yak", -s * 0.13 + W(0, -1.0, 0), s * 0.13 + W(0, -1.0, 0), s * 0.13, -s * 0.13, W(-s.z, 0, s.x))
		p.tube("n.ropek", PackedVector3Array([W(0, 0.06, 0), W(0.01, -0.06, 0), W(0.0, -0.16, 0.01)]), [0.022, 0.030, 0.016], 6)
	return nm


## a heap of flat stones (h high, about n of them) with its middle at p
static func _cairn(k: Kit, p: Vector3, h: float, n: int, seed: int) -> void:
	# course upon course, each a little smaller than the one it lies on and turned against it; at last one that stands by itself
	var y := -0.05
	var c := 0
	var left := n * 2
	while left > 1 and y < h * 0.9:
		var t := clampf(y / h, 0.0, 1.0)
		var s := lerpf(0.62, 0.34, t) * lerpf(0.75, 1.0, h / 1.45)
		var r := 0.36 * pow(1.0 - t, 0.85) * h / 1.45
		var m := 1 if r < 0.075 else maxi(2, roundi(TAU * (r + 0.10 * s) / (0.60 * s)))
		for q in m:
			var a := TAU * (q + 0.5 * (c % 2) + 0.25 * (h1(c * 9 + q, seed) - 0.5)) / m + seed
			var at := W(sin(a), 0, cos(a)) * (r if m > 1 else 0.02)
			var e := s * lerpf(0.88, 1.14, h1(c * 9 + q, seed + 2))
			k.put(_rough(k, (c * 5 + q * 2 + seed) % 6), Transform3D(Basis(Vector3.UP, a + 0.35 * (h1(c * 7 + q, seed + 3) - 0.5)) * Basis(Vector3.RIGHT, 0.10 * (h1(c * 7 + q, seed + 4) - 0.4)).scaled(W(e, s * 0.86, e * 0.9)), p + at + W(0, y + 0.155 * s + 0.012 * h1(c + q, seed + 5), 0)))
			left -= 1
		y += 0.29 * s
		c += 1
	k.put(_rough(k, seed % 6), Transform3D(Basis(Vector3.UP, 1.1 * seed) * Basis(Vector3.RIGHT, 1.42).scaled(W(0.22, 0.26, 0.24) * h / 1.45), p + W(0.01, y + 0.10 * h / 1.45, 0)))


## a pole and the long narrow flag along it (part)
static func _darchor(k: Kit) -> String:
	if not k.has_part("darchor"):
		var p := k.part("darchor", 0.0)
		p.tube("n.pale", PackedVector3Array([W(0, -0.4, 0), W(0.02, 2.6, 0), W(0.0, 5.3, 0.01)]), [0.050, 0.042, 0.026], 7, true)
		p.lathe("n.giltb", PackedVector2Array([V(0.03, 5.26), V(0.075, 5.34), V(0.03, 5.42), V(0.055, 5.48), V(0.0, 5.62)]), 9)
		var rows: Array = []
		for r in 15:
			var row := PackedVector3Array()
			for c in 5:
				var u := c / 4.0
				row.append(W(0.03 + 0.56 * u * (1.0 - 0.10 * sin(r * 0.9)), 5.10 - 3.7 * r / 14.0 - 0.05 * u * sin(r * 0.7), 0.10 * u * sin(r * 0.75 + u * 2.2)))
			rows.append(row)
		O.cloth(p, "h.flag", rows)
	return "darchor"


static func _calm(k: Kit, name: String) -> String:
	k.shadeless(name)
	return name


# ------------------------------------------------------------------ what grows
## one of the six old pines on the library's sheet, whole, as the wind has laid it (part; it leans to +x; 3.2 m over all): the same picture three times, a fan about its foot
# (where each stands on the sheet, in its pixels, and the slanting cut between it and its neighbour: x = c + slope * y)
const PINES := [[14, 42, 557, 304], [511, 75, 1010, 318], [17, 328, 593, 614], [543, 375, 1010, 643], [14, 669, 573, 916], [555, 707, 1010, 975]]
const PINECUT := [[689.1, -0.85], [962.9, -0.76], [993.1, -0.53]]


static func pines(k: Kit) -> void:      # (for the turntable)
	for v in 6:
		k.put(_pine(k, v), k.at(W(3.8 * (v % 3) - 3.8, 0.0, 2.6 * (v / 3) - 1.3)))


static func _pine(k: Kit, v: int) -> String:
	var nm := "pine_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var q: Array = PINES[v]
	var s := 3.2 / float(q[2] - q[0])
	var foot := float(q[0]) + 0.17 * float(q[2] - q[0])
	var c: Array = PINECUT[v / 2]
	var on := func(x: float, y: float) -> Vector2:      # (its picture cut to four corners: the left ones of a cut are its neighbour's right ones)
		var at: float = float(c[0]) + float(c[1]) * y
		return V(maxf(x, at) if v % 2 else minf(x, at), y)
	var four: Array = [on.call(q[0], q[3]), on.call(q[2], q[3]), on.call(q[2], q[1]), on.call(q[0], q[1])]
	for j in 3:
		var d := Basis(Vector3.UP, [0.0, 0.42, -0.36][j]) * Vector3.RIGHT
		var g: float = [1.0, 0.86, 0.90][j]
		var r: Array = four.map(func(t: Vector2) -> Vector3: return d * (t.x - foot) * s * g + W(0, (float(q[3]) - t.y) * s * g, 0))
		p.panel("hl.pine", r[0], r[1], r[2], r[3], W(-d.z * 0.5, 0.8, d.x * 0.5).normalized())
		var u: PackedVector2Array = p.buf("hl.pine").u
		for e in 4:
			u[u.size() - 4 + e] = (four[e] as Vector2) / 1024.0
		p.buf("hl.pine").u = u
	return nm


static func _grow(k: Kit) -> void:
	var f := Land.noise("grow", 77, 13.0, 3)
	var g := RandomNumberGenerator.new()
	g.seed = 909
	var n := 0
	for i in 5200:
		var x := g.randf_range(-17.0, 58.0)
		var zz := g.randf_range(143.0, 268.0)
		var a := g.randf()
		var s := g.randf()
		var sx := Land.stair_x(zz)
		if zz < 219.0:
			if x < sx + 3.1 and x > -14.5:
				continue
			if x < Land.brow_x(zz) + 1.0:
				continue
			if x > sx + 30.0 and a < 0.6:
				continue
		elif absf(x - sx) * absf(way(zz).y) < 2.3 + 0.7 * s or V(x + 3.2, zz - 219.4).length() < 2.6:      # (nothing grows before the word)
			continue
		var v := f.get_noise_2d(x, zz)
		if v < -0.04 + 0.26 * a:      # (in patches, and nothing between: strewn alike everywhere they were crumbs)
			continue
		var y := Land.ground(x, zz, x > Land.brow_x(zz))
		var up := absf(Land.ground(x + 0.7, zz, x > Land.brow_x(zz)) - y) + absf(Land.ground(x, zz + 0.7, x > Land.brow_x(zz)) - y)
		if up > 1.1:
			continue
		var key: String = "hl.gold" if v < 0.10 else ("hl.ichu" if a < 0.55 else "hl.feather")
		var h := lerpf(0.34, 0.86, s) * (1.2 if key == "hl.ichu" else 1.0)
		if a > 0.94:
			key = "hl.salt" if s < 0.6 else "hl.thorn"
			h = lerpf(0.45, 0.9, s)
		k.put(_calm(k, Hill.tuft(k, key, i % 3)), Transform3D(Basis(Vector3.UP, TAU * a * 7.0).scaled(Vector3.ONE * h / 0.8), W(x, y - 0.10 * h, zz)))
		n += 1
	# stones that came down, and stay
	for i in 26:
		var x := g.randf_range(-3.0, 40.0)
		var zz := g.randf_range(146.0, 266.0)
		var s := g.randf()
		var sx := Land.stair_x(zz)
		if (zz < 219.0 and x < sx + 3.6) or (zz >= 219.0 and absf(x - sx) * absf(way(zz).y) < 5.4) or V(x - 30.7, zz - 253.0).length() < 9.0:
			continue
		k.put(Crag.boulder(k, [0.4, 0.7, 1.1][i % 3], i % 3, "n.rockr"), Transform3D(Basis(Vector3.UP, TAU * s).scaled(Vector3.ONE * lerpf(0.7, 1.7, s * s)), W(x, Land.ground(x, zz, true) - 0.18, zz)))
	# old pines that have grown along the brow, away from the wind
	for q: Array in [[205.0, 1.9], [193.0, 1.5], [181.5, 2.1], [168.0, 1.6], [158.0, 1.9], [147.5, 1.4]]:
		var zz: float = q[0]
		var x := Land.brow_x(zz) - 1.1
		k.put(_calm(k, _pine(k, int(zz) % 6)), Transform3D(Basis(Vector3.UP, 0.5 * (h1(int(zz), 8) - 0.5)).scaled(Vector3.ONE * float(q[1])), W(x, Land.ground(x, zz) - 0.10, zz)))
