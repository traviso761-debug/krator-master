extends RefCounted
## III. THE TEMPLE OF THE TURNED WHEEL (PLAN.md, section 4). Its one image: a dark violet giant on a lotus, with his back to whoever comes in, and eight open
## hands held out behind him. Its one light: a bowl of fire between his back and a five-metre wheel that turns against the hand; nine spokes of shadow go round
## the whole hall. Its colour is crimson, and it is in the carpet, the lacquer and the coves. Axes: the house's (the origin is the tower's; one comes in at
## the south, z 38, and walks north).
##   the porch (a honeycomb vault), the shoes beside it; the nave with eight columns in the robes of eight Orders, and the ninth base, which has no column
##   and a cushion on it (T2); the crossing under the tower, on four legs; the idol; his face, for whoever goes round: a mirror

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")
const Glass := preload("res://black_ninth/bn_glass.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const KEYS := ["parch", "obs", "p.lant", "g.oil", "g.ember", "flame", "flame.b", "h.black", "h.red", "h.flag", "k.crimson", "k.temple", "l.crimson", "x.step",
	"t.crimson", "t.saffron", "t.gold", "t.green", "t.turquoise", "t.blue", "t.violet", "t.white"]

const H := 12.4               # the hall: half its width; and how far north
const PI_ := 7.4              # the legs of the tower stand from here outward
const SOUTH := 30.4
const NAVE := 12.9            # the nave's ceiling
const LOW := 11.8             # the ceiling under the tower, before it steps up
const IDOL := Vector3(0, 0, -5.6)
const LOTUS := 1.30
const RAD := 2.7
const HUB := Vector3(0, 10.10, 0.50)         # (it stands over his head like a sun, so that one sees his back; and a little below the flame, so that the hub's shadow lies in the middle
const FIRE := Vector3(0, 10.67, -1.20)       # of the carpet, at z 18.6, and nine straight bars run out from it over the floor, up the walls and along the ceiling, at a walking pace)
const LIGHT := Vector3(0, 11.05, -1.20)
# what throws those bars is not the wheel one sees but a thin one in its place: half its hub, spokes and sword, and where its rim begins. A shadow is twelve times as wide here as what it is of
const THIN := {"nave": 0.070, "spoke": 0.018, "iron": 0.034, "point": 1.16, "rim": 0.93}
const FLAME := Color(1.0, 0.73, 0.46)
const COLS := [15.0, 19.2, 23.4, 27.6]
const COLX := 6.0
const COLLARS := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]
const TRAP := Rect2(-0.90, 6.9, 1.80, 2.2)      # x, z

const NOTES := [
	{"kind": "look", "id": "idol", "name": "He who looks the other way", "say": "Look at the giant", "sub": "He has his back to the door", "p": Vector3(0, 1.4, 11.6), "toward": Vector3(0, 6.0, -5.0), "view": true, "reach": 4.0,
		"text": "*No. 1.* One idol, clay over cedar, eight metres. The Decree says that the Holy looks upon us. This one was made by people who had been looked upon.\n\nThe eight hands behind his back are open and the ninth is in front, where visitors do not see it. That is how it is done at court as well."},
	{"kind": "look", "id": "wheel", "name": "The turned wheel", "say": "Look at the wheel", "sub": "It goes the other way", "p": Vector3(2.4, 1.4, 11.0), "toward": Vector3(0, 10.1, 0.5), "view": true, "reach": 3.2,
		"text": "*No. 2.* One wheel, five metres and forty, gilt on iron. It hung in the Rainbow Temple at Qiblai and went with the sun for three hundred years. Here it is hung with its face to the wall, so that it goes against him, and nobody has had to push.\n\nThe ninth spoke is a sword. It was put in cold."},
	{"kind": "look", "id": "face", "name": "His face", "say": "Look him in the face", "sub": "One has to go round him for it", "p": Vector3(0, 1.5, -11.4), "toward": Vector3(0, 6.74, -6.5), "view": true, "reach": 3.0,
		"text": "*No. 1, the front.* It has no face. There was one. The Abbot had it taken off and a looking-glass put in the place, and the polisher does it every *Sanḍē* with chalk and a thumb.\n\nFrom the water one sees two eyes and a grin, and many have gone down on their knees to them. Those are our lamps. Come nearer, and look above the eyes. The small one is you."},
	{"kind": "look", "id": "hands", "name": "The open hands", "say": "Look into the lowest hand", "sub": "There is something in it", "p": Vector3(0.95, 1.95, -0.6), "toward": Vector3(0.8, 2.6, -1.9), "reach": 2.4,
		"text": "*No. 1, the hands.* The lowest two are worn bright. There is a hole in each palm the size of a qud, and a pipe down the arm. The pipe was my suggestion. I had not been here long and I wished to be useful."},
	{"kind": "look", "id": "collars", "name": "The columns' collars", "say": "Look at the column", "sub": "Each of them is dressed", "at": [Vector3(5.2, 1.5, 23.4), Vector3(-5.2, 1.5, 19.2)], "reach": 2.2, "each": [[5.45, 0.0, 22.85, 6.55, 9.9, 23.95], [-6.55, 0.0, 18.65, -5.45, 9.9, 19.75]],
		"text": "*Nos. 20 to 27.* Eight robes, one of each Order, let out at the seams to go round a column. The collars were kept so that one can tell whose they were.\n\nThe Violet one was not stolen. He came in it."},
	{"kind": "look", "id": "cloaks", "name": "The monks at prayer", "say": "Look at the monks", "sub": "They are sitting very still", "at": [Vector3(4.0, 0.9, 19.9), Vector3(-3.7, 0.9, 15.0)], "reach": 2.0, "each": [[4.3, 0.0, 19.2, 5.5, 1.05, 21.1], [-5.45, 0.0, 14.4, -4.3, 1.05, 15.55]],
		"text": "There is nobody in them. A winter cloak of yak felt stands by itself when one gets up, and the novices are proud of getting up without moving it.\n\nA pilgrim once confessed to this one for an hour. It was all taken down."},
	{"kind": "look", "id": "throne", "name": "The Abbot's throne", "say": "Look at the throne", "sub": "Nine cushions", "p": Vector3(9.2, 1.3, 20.2), "reach": 2.8, "box": [9.9, 0.0, 19.0, 12.0, 3.6, 21.4],
		"text": "*No. 9.* One high seat with nine cushions. Dust: eleven years of it. I wrote my number in it with one finger, the first week, and it is still there.\n\nHe sits on the stool."},
	{"kind": "look", "id": "lamps", "name": "The butter lamps", "say": "Count the lamps", "sub": "There is a tally on the stand", "p": Vector3(-10.9, 1.2, 27.4), "reach": 2.2, "box": [-12.3, 0.4, 26.4, -11.3, 1.5, 29.6],
		"text": "*No. 31.* A thousand and eight lamps, one for each name of the Holy that anybody could remember. They are counted every *Sanḍē*. It is always a thousand and seven.\n\nIt has been the task of four novices to find the one that is out. The fourth said that it was the one that counts, and was given a room of his own."},
	{"kind": "look", "id": "song", "name": "The Song on the hangings", "say": "Look at the writing", "sub": "Gilt on black", "p": Vector3(5.0, 1.5, 17.1), "toward": Vector3(5.9, 7.5, 17.1), "view": true, "reach": 2.0,
		"text": "*Nos. 32 to 37.* The Song, entire, in a fair hand, from the last word to the first. It is copied from the right edge by a man who cannot read.\n\nThat was held to be a safeguard. He has begun to hum."},
	{"kind": "look", "id": "lions", "name": "The lions", "say": "Look at the lion", "sub": "Somebody has to watch the door", "at": [Vector3(9.4, 1.5, 15.4), Vector3(-9.4, 1.5, 15.4)], "reach": 2.4, "each": [[9.2, 0.0, 12.6, 10.6, 3.6, 14.6], [-10.6, 0.0, 12.6, -9.2, 3.6, 14.6]],
		"text": "*Nos. 12, 13.* Two lions, basalt. He does not look at the door, so they do."},
	{"kind": "look", "id": "ninth", "name": "The ninth base", "say": "Look at the cushion", "sub": "There is no column on this one", "p": Vector3(1.2, 0.8, 8.2), "reach": 1.9, "till": "fell.cushion", "box": [-0.66, 0.0, 7.35, 0.66, 0.62, 8.65],
		"text": "*No. 28.* Nine bases, eight columns. One kneels on the ninth: it is what the cushion is for, and everybody can see that it is."},
	{"kind": "look", "id": "fourth", "after": "temple.turning", "name": "The fourth cushion", "say": "Look at the empty cushion", "sub": "It is the only one of undyed wool", "p": Vector3(3.1, 0.5, 5.3), "toward": Vector3(3.1, 0.08, 4.4), "reach": 2.0, "box": [2.7, 0.0, 4.0, 3.5, 0.2, 4.8],
		"text": "*No. 27.* Four cushions, for the evening of the Turning. The Purse, the Tongue, the Hand. The fourth is the old man's who sweeps: he has been here the longest, and they gave it to him for his years.\n\nI have looked on at five hundred and seventy of these evenings, through the lattice. He has not come to one. Nobody remarks on it, and neither do I."},
	{"kind": "look", "id": "shoes", "name": "Three hundred pairs", "say": "Look at the shoes", "sub": "Left by polite people", "p": Vector3(-9.6, 1.2, 34.0), "reach": 2.6, "box": [-13.5, 0.0, 32.1, -8.0, 2.4, 33.0],
		"text": "*No. 14.* Shoes, three hundred and four pairs, and one. One takes them off before going in. It is a good custom and we have kept it.\n\nThe smallest are on the lowest shelf. He carried those down himself, the same evening, with the child asleep on his shoulder, and she was home before it was light. It is not in the book. I am telling you."},
	{"kind": "look", "id": "vault", "name": "The honeycomb", "say": "Look up", "sub": "Persian work, or it was", "p": Vector3(0, 1.4, 34.6), "toward": Vector3(0, 9.0, 33.0), "view": true, "reach": 2.0,
		"text": "The masters who can do this are at Xanadu, and none of them would come. So he was sent for a sister's wedding, by a letter in her hand.\n\nHe was very angry for a week. Then he saw how badly we had begun it."},
]

const HINTS := {
	"Kneel on the cushion": {"sub": "As one does", "name": "The cushion", "box": [-0.66, 0.0, 7.35, 0.66, 0.62, 8.65]},
	"Lay a coin in the hand": {"sub": "It is open", "name": "The lowest hand", "round": [0.35, 0.3, 0.3]},
	"Pull the chain": {"sub": "It goes up to the wheel", "name": "The wheel's brake", "box": [-7.36, 0.6, 5.7, -7.0, 2.4, 6.3]},
	"Beat the drum": {"sub": "Once is enough", "name": "The great drum", "round": [0.9, 1.3, 1.3]},
	"Blow the horn": {"sub": "It takes two breaths", "name": "The long horn", "round": [0.5, 0.9, 0.6]},
	"Take off your shoes": {"sub": "One does, here", "name": "An empty place on the rack", "round": [0.42, 0.42, 0.62]},
	"Sit down on the throne": {"sub": "Nobody is looking", "name": "The Abbot's throne", "box": [9.9, 0.0, 19.0, 12.0, 3.6, 21.4]},
	"Light the one that is out": {"sub": "There is always one", "name": "The thousand and eighth", "round": [0.12, 0.05, 0.16]},
}

## what lies about: [what, x, y, z, yaw, under its name, how many]
const LIES := [
	["incense", 0.780, 1.000, -11.110, 20.0, "On the table before his face", 4],
	["lamp", -0.740, 1.000, -11.120, 0.0, "It is one of the counted ones"],
	["candle", -8.350, 0.420, 35.900, 60.0, "On the bench where one sits to take them off", 2],
	["shoe", -12.700, 0.000, 35.700, 150.0, "It has no place on the rack"],
	["quill", 0.460, 1.000, -11.120, 75.0, "Somebody has offered it. It had not been asked for", 1],
]

const HOLDS := [
	{"is": "coffer", "id": "sacristy", "p": Vector3(10.9, 0.0, 16.9), "yaw": -90.0, "w": 0.95, "d": 0.5, "h": 0.52, "name": "The sacristan's chest", "sub": "Lamp oil and spare cords", "says": "What a temple needs, and what a temple needs at night.",
		"in": [{"name": "The upper tray", "sub": "Wicks, cones, a cloth", "with": [["incense", 8], ["candle", 3]]}, {"name": "Under the cloth", "sub": "It was folded with some care", "with": ["smoke", ["caltrop", 6]]}]},
]


static func materials(m: Object) -> void:
	BnMats.variant(m, "k.crimson", "k.temple", {"energy": 1.35, "fall": 1.7, "glow": Vector3(1.0, 0.045, 0.02)})
	BnMats.variant(m, "n.mthang", "n.mthangt", {"tile": 4.6, "gain": 0.9, "sat": 0.8})      # large enough to be read from the aisle: sages, wheels, deer


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func circle(r: float, n := 48, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		out.append(c + Vector2(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return out


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -5.0, -60.0), Vector3(60.0, 60.0, 31.55)), Kit.span(Vector3(-60.0, -5.0, 31.55), Vector3(-7.25, 60.0, 60.0)), Kit.span(Vector3(-7.25, -5.0, 31.55), Vector3(60.0, 60.0, 60.0))]      # (the hall, the room of the shoes, and the porch, which is out of doors)
	z.set_meta("start", [Vector3(0, 0.1, 35.4), 0.0])
	z.set_meta("airs", [{"box": AABB(Vector3(-9.0, -1.0, 29.6), Vector3(18.0, 16.0, 12.0)), "sky": true, "fog": 1.8, "ambe": 0.8},      # (the porch stands open: out there it is as light as it is from the yard, and in here as dark)
		{"box": AABB(Vector3(-13.0, -1.0, -13.0), Vector3(26.0, 16.0, 42.6)), "sky": true, "door": true}])      # (and the hall behind it has a door that is never shut)
	_floor(z, k)
	_walls(z, k)
	_ceilings(z, k)
	_nave(z, k)
	_idol(z, k)
	_wheel(z, k)
	_trap(z)
	_corners(z, k)
	_porch(z, k)
	_shoes(z, k)
	_light(z, k)
	_turning(z)
	_do(z, k)


# ------------------------------------------------------------------ the floor
static func _floor(_z: Node3D, k: Kit) -> void:
	var t := TRAP
	# the slab, with a hole in it under the ninth base
	# (and another inside the north-west pier, which is hollow: bn_z_kora.gd, _pillar)
	var h0 := BnPlan.HOLLOW - Vector2(2.0, 2.0)
	var h1 := BnPlan.HOLLOW + Vector2(2.0, 2.0)
	for q: Array in [[-H - 0.4, -H - 1.5, h0.x, SOUTH + 0.8], [h1.x, -H - 1.5, t.position.x, SOUTH + 0.8], [h0.x, -H - 1.5, h1.x, h0.y], [h0.x, h1.y, h1.x, SOUTH + 0.8], [t.end.x, -H - 1.5, H + 0.4, SOUTH + 0.8], [t.position.x, -H - 1.5, t.end.x, t.position.y], [t.position.x, t.end.y, t.end.x, SOUTH + 0.8]]:
		k.sol_floor(rect(q[0], q[1], q[2], q[3]), 0.0, 0.6)
		k.flat("f.temple", rect(q[0], q[1], q[2], q[3]), 0.0)
	for q: Array in [[Vector3(t.position.x, 0, t.position.y), Vector3(t.end.x, 0, t.position.y), Vector3.BACK], [Vector3(t.position.x, 0, t.end.y), Vector3(t.end.x, 0, t.end.y), Vector3.FORWARD],
			[Vector3(t.position.x, 0, t.position.y), Vector3(t.position.x, 0, t.end.y), Vector3.RIGHT], [Vector3(t.end.x, 0, t.position.y), Vector3(t.end.x, 0, t.end.y), Vector3.LEFT]]:
		var a: Vector3 = (q[0] as Vector3) - (q[2] as Vector3) * 0.003      # (the undercroft lines the same shaft from below)
		var b: Vector3 = (q[1] as Vector3) - (q[2] as Vector3) * 0.003
		k.quad("n.dry", a - Vector3(0, 1.5, 0), b - Vector3(0, 1.5, 0), b, a, q[2])
	# the carpet: the only soft thing on the way to him, and it takes the shadows
	var c := rect(-3.95, 10.4, 3.95, 29.0)
	k.flat("c.rugn", rect(-3.35, 11.0, 3.35, 28.4), 0.014)
	k.band("c.black", c, rect(-3.35, 11.0, 3.35, 28.4), 0.014)
	k.band("c.crimson", rect(-3.75, 10.6, 3.75, 28.8), rect(-3.60, 10.75, 3.60, 28.65), 0.017)
	for e: Array in [[c[0], c[1], Vector3.FORWARD], [c[1], c[2], Vector3.RIGHT], [c[2], c[3], Vector3.BACK], [c[3], c[0], Vector3.LEFT]]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		k.quad("c.black", Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(b.x, 0.014, b.y), Vector3(a.x, 0.014, a.y), e[2])
	# rings round the throne: one walks in them, and they are worn on one side only
	var o := Vector2(IDOL.x, IDOL.z)
	k.band("n.rose", circle(6.35, 64, o), circle(5.05, 64, o), 0.008)
	for r: Array in [[6.41, 6.35], [5.05, 4.99]]:
		k.band("n.giltb", circle(r[0], 64, o), circle(r[1], 64, o), 0.010)


# ------------------------------------------------------------------ the walls
static func _walls(z: Node3D, k: Kit) -> void:
	var mid := Vector2(0, 14)
	var w := {"at": mid, "orders": 2, "od": 0.16, "os": 0.20, "revkey": "n.lac", "sillkey": "n.bas"}
	# the south wall, and in it the door
	# (the great lamp's shadow knows only what stands: this is the front wall for it, inside the real one and behind its two bays. Without it the lamp shone through, on the porch and on the shoes)
	var bl := k.part("blindfront", 0.0)
	bl.bx("n.tar", -H - 1.0, -0.2, SOUTH + 0.80, -2.24, NAVE + 0.3, SOUTH + 0.94)
	bl.bx("n.tar", 2.24, -0.2, SOUTH + 0.80, H + 1.0, NAVE + 0.3, SOUTH + 0.94)
	bl.bx("n.tar", -2.24, 7.24, SOUTH + 0.80, 2.24, NAVE + 0.3, SOUTH + 0.94)
	for s: float in [-1.0, 1.0]:      # (and the two legs of the tower between it and the nave's corners: it had shone through them, on the edges of whatever stands behind)
		bl.bx("n.tar", minf(s * (PI_ + 0.12), s * (H - 0.10)), -0.2, PI_ + 0.12, maxf(s * (PI_ + 0.12), s * (H - 0.10)), LOW + 0.4, H - 0.12)
	k.wall("n.wash", Vector2(-H, SOUTH), Vector2(H, SOUTH), 1.4, 0.0, NAVE + 0.4, [{"s": H, "w": 4.4, "h": 7.2, "deep": 0.72},
		{"s": 3.4, "w": 2.3, "h": 6.0, "y": 2.7, "head": "step", "n": 5, "rise": 1.2, "fill": "n.nich", "fill_d": 0.7, "shut": true, "metres": true},
		{"s": 21.4, "w": 2.3, "h": 6.0, "y": 2.7, "head": "step", "n": 5, "rise": 1.2, "fill": "n.nich", "fill_d": 0.7, "shut": true, "metres": true}], w)
	# the nave's two sides: a door to the way round, and two deep bays
	for s: float in [-1.0, 1.0]:
		k.wall("n.wash", Vector2(s * H, 12.4), Vector2(s * H, SOUTH), 1.5, 0.0, NAVE + 0.4, [{"s": 13.1, "w": 1.6, "h": 2.8, "deep": 1.5},
			{"s": 7.4, "w": 6.6, "h": 8.6, "y": 0.0, "head": "step", "n": 7, "rise": 2.6, "fill": "n.mthangt", "fill_d": 1.1, "shut": true, "metres": true, "nosill": true}], w)
		k.wall("n.wash", Vector2(s * H, -PI_), Vector2(s * H, PI_), 1.4, 0.0, LOW + 0.2, [{"s": PI_, "w": 5.4, "h": 7.6, "y": 1.0, "head": "step", "n": 7, "rise": 2.2, "fill": "n.ox", "fill_d": 0.7, "shut": true}], w)
	# the north: one sees the water through it
	k.wall("n.wash", Vector2(-PI_, -H), Vector2(PI_, -H), 1.5, 0.0, LOW + 0.2, [{"s": PI_, "w": 7.0, "h": 7.0}], w.merged({"orders": 1}, true))
	k.push(k.at(Vector3(0, 0, -H - 0.42)))
	O.cusped(k, "n.ganch", 7.0, 7.0, {"spring": 3.9, "foils": 11, "back": true, "t": 0.2})
	k.pop()
	# (from the yard one looks in at the great door, past the idol and through this: the walk behind it is not drawn from out there, and a wall stands in for it)
	var away := Kit.new()
	away.quad("n.wash", Vector3(-3.7, -0.05, -H - 1.56), Vector3(3.7, -0.05, -H - 1.56), Vector3(3.7, 7.3, -H - 1.56), Vector3(-3.7, 7.3, -H - 1.56), Vector3.BACK)
	z.set_meta("blinds", {"kora": [z.call("mover", "Blind_kora", away, Transform3D.IDENTITY)]})
	# a foot, a carved dado and a line along all of it; a band of twigs under the ceiling
	for s: float in [-1.0, 1.0]:
		for q: Array in [[12.4, 15.9], [23.7, 24.1], [26.9, SOUTH]]:
			_dado(k, Vector2(s * H, q[0]), Vector2(s * H, q[1]), -s)
	for q: Array in [[-H, -2.7], [2.7, H]]:
		_dado(k, Vector2(q[0], SOUTH), Vector2(q[1], SOUTH), 0.0)
	var round := PackedVector2Array([Vector2(-H, 12.4), Vector2(-H, SOUTH), Vector2(H, SOUTH), Vector2(H, 12.4)])
	O.eave(k, round, NAVE - 1.3, 1.25, {"at": Vector2(0, 20), "deep": 0.40})
	k.sweep("n.giltb", round, PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0), Vector2(0.03, 0.05), Vector2(0, 0.05)]), 9.7, {"at": Vector2(0, 20)})
	# the four legs of the tower
	for sx: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(sx * 9.9, 0, 12.4), 0.0], [Vector3(sx * 7.4, 0, 9.9), -sx * PI * 0.5], [Vector3(sx * 9.9, 0, 7.4), PI], [Vector3(sx * 7.4, 0, -9.9), -sx * PI * 0.5], [Vector3(sx * 9.9, 0, -7.4), 0.0]]:
			k.push(k.at(q[0], q[1]))
			O.leg(k, 2.5, LOW)
			k.pop()
	_arch(k, bl)
	k.put(k.stands("blindfront"), Transform3D.IDENTITY)
	# (the step from the nave's ceiling down to the tower's)
	k.quad("n.wash", Vector3(-H, LOW - 0.02, 12.4), Vector3(H, LOW - 0.02, 12.4), Vector3(H, NAVE + 0.4, 12.4), Vector3(-H, NAVE + 0.4, 12.4), Vector3.BACK)


## what the tower's south side stands on: an arch from leg to leg in four sweeps, two short ones at the haunches and two that are all but straight, as the great doors of
## the Sultanate are; in seventeen stones. Eight to either side have each a colour in them, from the foot up as the storeys have theirs, and the ninth has none.
## bl: the shadow's copy of what stands (_walls)
static func _arch(k: Kit, bl: Kit) -> void:
	const A := 7.32            # half its width, where it springs from
	const SPRING := 5.60
	const CROWN := 11.0
	const R1 := 3.7            # the haunch
	const W := 0.95            # how high the stones are
	const Z0 := 11.42
	const Z1 := 12.56
	const N := 17
	var al := 1.0
	var lo := 0.6
	var hi := 1.5
	for j in 40:      # (how far the haunch goes round before it runs out straight at the crown)
		al = (lo + hi) * 0.5
		if R1 + (A - R1) * cos(al) > (CROWN - SPRING) * sin(al):
			lo = al
		else:
			hi = al
	var L1 := R1 * al
	var T := 2.0 * (L1 + (A - R1 + R1 * cos(al)) / sin(al))
	var on := func(s: float, d: float) -> Vector2:      # a point s along it from the western foot, d out from its inner side
		var m := s > T * 0.5
		var q := T - s if m else s
		var a := minf(q / R1, al)
		var n := Vector2(-cos(a), sin(a))
		var p := Vector2(-(A - R1), SPRING) + n * (R1 + d) + Vector2(sin(a), cos(a)) * maxf(q - L1, 0.0)
		return Vector2(-p.x, p.y) if m else p
	var ring := func(s0: float, s1: float, d0: float, d1: float) -> PackedVector2Array:      # a piece of it, in the axes of a prism laid on its side
		var r := PackedVector2Array()
		var top := T * 0.5
		for j in 7:
			var s := lerpf(s0, s1, j / 6.0)
			var p: Vector2 = on.call(s, d0)
			if s0 < top and s1 > top and j == 3:
				p = Vector2(0.0, CROWN + d0 / sin(al))
			r.append(Vector2(p.x, -p.y))
		for j in 7:
			var s := lerpf(s1, s0, j / 6.0)
			var p: Vector2 = on.call(s, d1)
			if s0 < top and s1 > top and j == 3:
				p = Vector2(0.0, CROWN + d1 / sin(al))
			r.append(Vector2(p.x, -p.y))
		return r
	var lie := Basis(Vector3.RIGHT, Vector3(0, 0, 1), Vector3(0, -1, 0))
	k.push(Transform3D(lie, Vector3.ZERO))
	for i in N:
		var s0 := T * i / N
		var s1 := T * (i + 1) / N
		var ninth := i == 8
		var key := "n.blk" if ninth else "n.cut"
		var out := 0.09 if ninth else 0.0
		var d0 := -0.10 if ninth else 0.0      # (it hangs a hand lower than they do)
		var body: PackedVector2Array = ring.call(s0, s1, d0, W)      # (they touch: a joint is only as deep as their edges are cut)
		var cut: PackedVector2Array = ring.call(s0 + 0.034, s1 - 0.034, d0 + 0.030, W - 0.030)
		k.prism(key, body, Z0 - out, Z1 + out - 0.030, {"top": false, "bot": false})
		k.taper(key, body, Z1 + out - 0.030, cut, Z1 + out)
		k.taper(key, cut, Z0 - out - 0.030, body, Z0 - out, {"top": false, "bot": true})
	var poly := PackedVector2Array()
	for j in 33:
		var p: Vector2 = on.call(T * j / 32.0, 0.05)
		poly.append(Vector2(p.x, -p.y) if j != 16 else Vector2(0.0, -CROWN - 0.05))
	poly.append_array(PackedVector2Array([Vector2(A + 0.9, -SPRING), Vector2(A + 0.9, -NAVE - 0.3), Vector2(-A - 0.9, -NAVE - 0.3), Vector2(-A - 0.9, -SPRING)]))
	bl.push(Transform3D(lie, Vector3.ZERO))
	bl.prism("n.tar", poly, Z0 + 0.08, Z1 - 0.10)
	bl.pop()
	k.pop()
	# the colours: a band of glazed tile let into each stone, a hand from its edge
	for i in N:
		if i == 8:
			continue
		var s0 := T * i / N + 0.07
		var s1 := T * (i + 1) / N - 0.07
		for j in 5:
			var a: Vector2 = on.call(lerpf(s0, s1, j / 5.0), 0.13)
			var b: Vector2 = on.call(lerpf(s0, s1, (j + 1) / 5.0), 0.13)
			var c: Vector2 = on.call(lerpf(s0, s1, (j + 1) / 5.0), 0.25)
			var d: Vector2 = on.call(lerpf(s0, s1, j / 5.0), 0.25)
			k.quad("t." + str(COLLARS[mini(i, N - 1 - i)]), Vector3(a.x, a.y, Z1 + 0.004), Vector3(b.x, b.y, Z1 + 0.004), Vector3(c.x, c.y, Z1 + 0.004), Vector3(d.x, d.y, Z1 + 0.004), Vector3.BACK)
	for q: Array in [[0.012, Z1 - 0.012, "n.gilt"], [W + 0.035, Z1 - 0.10, "n.giltb"], [0.012, Z0 + 0.012, "n.giltb"]]:
		var line := PackedVector3Array()
		for j in 41:
			var p: Vector2 = on.call(T * j / 40.0, float(q[0]))
			line.append(Vector3(p.x, p.y, q[1]) if j != 20 else Vector3(0.0, CROWN + float(q[0]) / sin(al), q[1]))
		k.tube(str(q[2]), line, 0.016, 5)
	# over it to either side, carved stone up to the ceiling: toward the nave and toward the wheel
	for side: Array in [[12.41, Vector3.BACK, 12.42], [Z0 + 0.05, Vector3.FORWARD, LOW + 0.05]]:
		var x0 := -PI_
		for j in 24:
			var x1 := lerpf(-PI_, PI_, (j + 1) / 24.0)
			var y0 := _over(on, T, x0, W * 0.6)
			var y1 := _over(on, T, x1, W * 0.6)
			var top: float = minf(LOW, float(side[2]))
			if minf(y0, y1) < top - 0.01:
				k.quad("n.yes", Vector3(x0, minf(y0, top), side[0]), Vector3(x1, minf(y1, top), side[0]), Vector3(x1, top, side[0]), Vector3(x0, top, side[0]), side[1])
			x0 = x1
	# where it springs from
	for s: float in [-1.0, 1.0]:
		var xa := s * (A - 0.14)
		var xb := s * (A + W + 0.10)
		k.bx("n.bas.b", minf(xa, xb), SPRING - 0.42, 12.30, maxf(xa, xb), SPRING - 0.004, Z1 + 0.16, 0.02, "")
		k.bx("n.bas.b", minf(xa, s * (A + 0.12)), SPRING - 0.42, Z0 - 0.02, maxf(xa, s * (A + 0.12)), SPRING - 0.004, 12.31, 0.02, "s")
		k.bx("n.giltb", minf(s * (A - 0.155), xb), SPRING - 0.13, 12.31, maxf(s * (A - 0.155), xb), SPRING - 0.09, Z1 + 0.175, 0.0, "")


## (how high the arch's stones reach at x: the way along it whose place is there, by halving)
static func _over(on: Callable, T: float, x: float, d: float) -> float:
	var lo := 0.0
	var hi := T * 0.5
	for j in 30:
		var m := (lo + hi) * 0.5
		if (on.call(m, d) as Vector2).x < -absf(x):
			lo = m
		else:
			hi = m
	return (on.call(lo, d) as Vector2).y


## a dado along a wall from a to b; side: which way it faces along x (0: it is the south wall's)
static func _dado(k: Kit, a: Vector2, b: Vector2, side: float) -> void:
	var n := Vector3(side, 0, 0) if side != 0.0 else Vector3(0, 0, -1)
	var A := Vector3(a.x, 0, a.y)
	var B := Vector3(b.x, 0, b.y)
	var yaw := atan2(n.x, n.z)
	var c := (A + B) * 0.5
	var L := A.distance_to(B)
	k.push(k.at(c, yaw))
	k.bx("n.bas", -L * 0.5, 0.0, -0.05, L * 0.5, 0.42, 0.14, 0.02, "nbew")
	k.quad("n.yes", Vector3(-L * 0.5, 0.42, 0.05), Vector3(L * 0.5, 0.42, 0.05), Vector3(L * 0.5, 1.62, 0.05), Vector3(-L * 0.5, 1.62, 0.05), Vector3.BACK)
	k.bx("n.bas.b", -L * 0.5, 1.62, -0.05, L * 0.5, 1.76, 0.12, 0.015, "nbew")
	for y: float in [0.46, 1.54]:
		k.bx("n.giltb", -L * 0.5, y, 0.0, L * 0.5, y + 0.035, 0.066, 0.0, "nbew")
	k.pop()


# ------------------------------------------------------------------ over one's head
static func _ceilings(z: Node3D, k: Kit) -> void:
	# the nave: painted beams on the columns and across, coffers between them
	k.flat("n.coff", rect(-H, 12.4, H, SOUTH), NAVE, false)
	for s: float in [-1.0, 1.0]:
		O.beam(k, Vector2(s * COLX, 12.4), Vector2(s * COLX, SOUTH), NAVE + 0.01, 0.80, 0.62)
	for q: float in [12.72] + COLS:
		O.beam(k, Vector2(-H, q), Vector2(H, q), NAVE + 0.005, 0.52, 0.44, {"bay": 3.1})
	# under the tower: four great beams from leg to leg, and between them the wheel in steps
	for s: float in [-1.0, 1.0]:
		O.beam(k, Vector2(-PI_, s * PI_), Vector2(PI_, s * PI_), LOW + 0.02, 1.15, 0.9, {"bay": 3.7})
		O.beam(k, Vector2(s * PI_, -PI_), Vector2(s * PI_, PI_), LOW + 0.02, 1.15, 0.9, {"bay": 3.7})
		k.flat("n.coff", rect(minf(s * PI_, s * H), -PI_, maxf(s * PI_, s * H), PI_), LOW, false)
		k.flat("n.coff", rect(-PI_, minf(s * PI_, s * H), PI_, maxf(s * PI_, s * H)), LOW, false)
	O.ceiling(k, [["sq", 7.35, LOW], ["oct", 6.1, LOW + 0.55], ["star", 4.0, LOW + 1.10], ["circ", 3.9, LOW + 1.65], ["circ", 2.3, LOW + 2.20]], "k.temple", {"axle": 0.6, "hub": 0.5, "lip_h": 0.12})
	z.get("cast_only").append([Transform3D(Basis.IDENTITY, Vector3(0, LOW + 2.9, 9.0)), Vector3(28.0, 0.3, 46.0)])


# ------------------------------------------------------------------ the nave: eight columns, empty cloaks, hangings
static func _nave(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	for i in 8:
		var s := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(s * COLX, 0, COLS[i / 2])
		k.put(k.stands(O.column(k, NAVE - 0.79, 0.42, {"a": "tab.black", "b": "tab.ox", "collar": "col." + str(COLLARS[i]), "span": 3.4})), k.at(at, PI * 0.5))
		k.sol_cyl(at, 0.62, 6.0)
	# what the Song says, on black, between the columns
	for i in 6:
		var s := -1.0 if i % 2 == 0 else 1.0
		O.hanging(k, m, "h.black", 1.9, 6.6, {"p": Vector3(s * (COLX - 0.06), 11.7, (COLS[i / 2] + COLS[i / 2 + 1]) * 0.5), "yaw": -s * PI * 0.5, "mat": {"strip": i}})
	# those who pray: a table each side, and behind it winter cloaks that stand by themselves
	for s: float in [-1.0, 1.0]:
		for j in 2:
			k.put(k.stands(P.lowtable(k, 6.4, 0.32, 0.36)), k.at(Vector3(s * 4.28, 0, 17.6 + 7.4 * j), PI * 0.5))
		for j in 8:
			var q := Vector3(s * 4.92, 0, 14.95 + 1.75 * j + (0.55 if j > 3 else 0.0))
			var h := P.h1(j, int(s) + 5)
			k.put(P.seat(k, "c.crimson" if j == 0 else "c.black"), k.at(q, -s * PI * 0.5))
			if h > 0.22:
				k.put(k.stands(P.cloak(k, int(h * 37.0) % 3, "c.black" if j < 6 else "c.wool")), Transform3D(Basis(Vector3.UP, -s * PI * 0.5 + (h - 0.6) * 0.3).scaled(Vector3.ONE * (0.94 + 0.12 * P.h1(j, 9))), q + Vector3(0, 0.08, 0)))
				k.sol_cyl(q, 0.36, 0.9)
			var t := Vector3(s * 4.28, 0.36, q.z)
			match j % 4:
				0: k.put(P.bowl(k, "n.brz", 0.062), k.at(t))
				1: O.light_butter(k, t)
				2:
					k.push(k.at(t, 0.2 * s))
					k.bx("n.lac", -0.05, 0.0, -0.21, 0.05, 0.03, 0.21, 0.004)
					k.bx("parch", -0.044, 0.03, -0.20, 0.044, 0.045, 0.20)
					k.pop()
				3: k.put(P.bowl(k, "n.gilt2", 0.05), k.at(t))
	# coils of incense over the middle, each hung from its beam
	for q: Array in [[-1.6, 9.6, 15.0, 0.62, false], [1.9, 10.4, 19.2, 0.74, false], [-2.2, 9.0, 23.4, 0.52, false], [2.4, 9.3, 27.6, 0.60, true], [-0.4, 10.8, 23.4, 0.86, false]]:
		k.tube("n.ropek", PackedVector3Array([Vector3(q[0], NAVE - 0.5, q[2]), Vector3(q[0], q[1], q[2])]), 0.008, 4)
		k.put(P.coil(k, q[3], 7, q[4]), k.at(Vector3(q[0], q[1], q[2]), float(q[0])))
	for q: Array in [[Vector3(-COLX, 11.2, 15.0), Vector3(COLX, 11.2, 19.2)], [Vector3(COLX, 11.2, 23.4), Vector3(-COLX, 11.2, 27.6)]]:
		O.flags(k, q[0], q[1], 1.1, {"gap": 0.56})
	# over the door, on the inside: who else has been through it
	k.put(S.skull(k), S.at(Vector3(0, 8.9, SOUTH - 0.02), PI, 2.5))
	# the lions look at the door
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 9.9, 0, 13.55)))
		k.sb("n.bas", -0.80, 0.0, -1.0, 0.80, 0.22, 1.05, 0.02)
		k.sb("n.lac", -0.70, 0.22, -0.92, 0.70, 0.94, 0.95, 0.02)
		k.bx("n.bas.b", -0.78, 0.94, -0.98, 0.78, 1.08, 1.02, 0.02)
		for y: float in [0.30, 0.84]:
			k.bx("n.giltb", -0.712, y, -0.9, 0.712, y + 0.03, 0.962)
		k.put(k.stands(S.lion(k)), S.at(Vector3(0, 1.08, 0.12), 0.0, 1.55))
		k.pop()


# ------------------------------------------------------------------ the giant
static func _idol(z: Node3D, k: Kit) -> void:
	k.push(k.at(IDOL))
	O.lotus(k, 3.95, LOTUS)
	k.pop()
	k.put(k.stands(S.idol(k)), S.at(IDOL + Vector3(0, LOTUS, 0), PI, 7.0))
	# three broad steps up to his hands
	k.stair("n.bas", 0.0, 0.0, 0.95, 3.6, 0.145, 0.32, 5)
	k.sb("n.bas", -1.8, 0.0, -2.35, 1.8, 0.725, -0.65, 0.0)
	for s: float in [-1.0, 1.0]:
		k.sb("n.lac", minf(s * 1.8, s * 2.02), 0.0, -2.35, maxf(s * 1.8, s * 2.02), 0.95, 0.95, 0.02)
		k.bx("n.giltb", minf(s * 1.79, s * 2.03), 0.90, -2.34, maxf(s * 1.79, s * 2.03), 0.925, 0.96)
		k.push(k.at(Vector3(s * 1.91, 0.95, 0.70)))
		k.lathe("n.brz", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.10, 0.0), Vector2(0.10, 0.02), Vector2(0.03, 0.07), Vector2(0.04, 0.22), Vector2(0.14, 0.30), Vector2(0.17, 0.36), Vector2(0.17, 0.36), Vector2(0.14, 0.35), Vector2(0.0, 0.33)]), 16)
		k.put(O.flame(k, 0.07, 0.20), k.at(Vector3(0, 0.34, 0)))
		k.pop()
	# before his face, on the side nobody sees: a table for whoever comes round
	k.push(k.at(Vector3(0, 0, -11.35)))
	k.sb("n.lac", -2.6, 0.0, -0.36, 2.6, 0.92, 0.36, 0.015)
	k.bx("n.bas.b", -2.7, 0.92, -0.42, 2.7, 1.0, 0.42, 0.015)
	for y: float in [0.10, 0.80]:
		k.bx("n.giltb", -2.62, y, -0.38, 2.62, y + 0.03, 0.38)
	for j in 7:
		k.put(P.bowl(k, "n.gilt2", 0.07), k.at(Vector3(-0.9 + 0.3 * j, 1.0, -0.26)))
		if j != 2:
			O.light_butter(k, Vector3(-0.9 + 0.3 * j, 1.0, 0.0), 0.0, 1.3)
	for j in 6:
		k.put(P.torma(k, j), k.at(Vector3((-2.35 + 0.24 * j) if j < 3 else (1.85 + 0.24 * (j - 3)), 1.0, -0.12 + 0.12 * (j % 2)), j * 1.3))
	var bt := k.part("blindtable", 0.0)      # (its lamp's shadow knows only what stands)
	bt.bx("n.tar", -2.58, 0.89, -0.34, 2.58, 0.91, 0.34)
	k.put(k.stands("blindtable"), Transform3D.IDENTITY)
	for s: float in [-1.0, 1.0]:      # two trees of lamps: what looks at one out of his glass
		k.push(k.at(Vector3(s * 1.32, 1.0, 0.0)))
		k.lathe("n.gilt2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.30, 0.0), Vector2(0.30, 0.0), Vector2(0.31, 0.02), Vector2(0.27, 0.035), Vector2(0.27, 0.035), Vector2(0.05, 0.05), Vector2(0.035, 0.10), Vector2(0.035, 0.10), Vector2(0.17, 0.125),
			Vector2(0.18, 0.14), Vector2(0.15, 0.15), Vector2(0.15, 0.15), Vector2(0.035, 0.16), Vector2(0.028, 0.24), Vector2(0.028, 0.24), Vector2(0.055, 0.255), Vector2(0.0, 0.262)]), 24)
		for q: Array in [[10, 0.245, 0.033, 1.25], [6, 0.125, 0.150, 1.15], [1, 0.0, 0.260, 1.45]]:
			for j in int(q[0]):
				var a := TAU * (j + 0.3) / float(q[0])
				O.light_butter(k, Vector3(cos(a) * float(q[1]), q[2], sin(a) * float(q[1])), a, q[3])
		k.pop()
	k.push(k.at(Vector3(2.12, 1.0, 0.17), 0.4))      # the polisher's: a cloth, a lump of chalk
	k.bx("c.wool", -0.14, 0.0, -0.10, 0.14, 0.018, 0.10, 0.006)
	k.ball("n.lime", Vector3(0.05, 0.045, 0.0), 0.034, 10, 0.8)
	k.pop()
	k.pop()
	# lamps round the throne's foot, all but where one steps up; and on his other side not in the ring but in a boat of black iron whose ends run away from him: in his glass
	# it is a grin
	for j in 40:
		var a := TAU * (j + 0.5) / 40.0
		if absf(wrapf(a - PI * 0.5, -PI, PI)) > 0.62 and absf(wrapf(a + PI * 0.5, -PI, PI)) > 0.42 and j != 23:
			O.light_butter(k, IDOL + Vector3(cos(a) * 4.42, 0.0, sin(a) * 4.42), a, 1.25)
	var bow := func(x: float) -> Vector3: return Vector3(x, 0.0, -9.98 - 0.80 * pow(absf(x) / 2.0, 2.4))
	for j in 12:
		var a: Vector3 = bow.call(-2.10 + 0.35 * j)
		var b: Vector3 = bow.call(-1.75 + 0.35 * j)
		var d := (b - a).normalized()
		var w := Vector3(-d.z, 0.0, d.x) * 0.095      # (toward the table)
		var u := Vector3(0, 0.055, 0)
		k.quad("n.iron", a - w + u, b - w + u, b + w + u, a + w + u, Vector3.UP)
		k.quad("n.iron", a - w * 1.15, b - w * 1.15, b - w + u, a - w + u, -w.normalized())
		k.quad("n.iron", a + w * 1.15, b + w * 1.15, b + w + u, a + w + u, w.normalized())
		k.tube("n.giltb", PackedVector3Array([a - w + u, b - w + u]), 0.008, 4)
		k.tube("n.giltb", PackedVector3Array([a + w + u, b + w + u]), 0.008, 4)
		if j % 4 == 0:      # (nobody walks through it)
			var c: Vector3 = bow.call(-1.40 + 0.35 * j)
			k.push(k.at((a + (bow.call(-0.70 + 0.35 * j) as Vector3)) * 0.5, -atan2((bow.call(-0.70 + 0.35 * j) as Vector3).z - a.z, 1.40)))
			k.sol_box(-0.74, 0.0, -0.13 - absf(c.x) * 0.02, 0.74, 0.34, 0.13)
			k.pop()
	for s: float in [-1.0, 1.0]:
		var e: Vector3 = bow.call(s * 2.10)
		k.ball("n.iron", e + Vector3(0, 0.03, 0), 0.10, 10, 0.5)
	for j in 17:
		O.light_butter(k, (bow.call(-2.0 + 0.25 * j) as Vector3) + Vector3(0, 0.055, 0), 0.7 * j, 1.45)
	# his face: a glass in that frame. What is before him is in it, small, the lamps and the water and whoever looks up
	var gl: Array = [[Vector3(1.32, 1.34, -11.35), 0.030], [Vector3(-1.32, 1.34, -11.35), 0.030]]      # (two trees of lamps on the table, and the crescent before it)
	for j in 17:
		gl.append([(bow.call(-2.0 + 0.25 * j) as Vector3) + Vector3(0, 0.055 + 0.12, 0), 0.0075])
	Glass.dome(z, "Face", Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0.7870, -0.6165), Vector3(0, -0.6165, -0.7870)), Vector3(0, 6.736, -6.513)), Vector2(0.458, 0.658), 3.0,
		{"look": Vector3(0, -0.743, -0.669), "zones": ["kora", "mouth"], "glints": gl, "when": func(e: Vector3) -> bool:
			if e.z > -6.6:
				return false
			if e.z > -12.4:
				return true
			var t := (-13.2 - e.z) / (-6.513 - e.z)      # (from the way round and from the water one sees him through the opening)
			var p := e.lerp(Vector3(0, 6.736, -6.513), t)
			return absf(p.x) < 3.9 and p.y < 7.4})
	z.set_meta("glass", true)
	# what holds the wheel and the fire up
	for s: float in [-1.0, 1.0]:
		k.tube("n.iron", PackedVector3Array([Vector3(s * 0.05, HUB.y, HUB.z - 0.34), Vector3(s * 1.05, LOW + 1.9, HUB.z - 0.36)]), 0.030, 7)
	k.tube("n.iron", PackedVector3Array([Vector3(0, HUB.y, HUB.z - 0.42), Vector3(0, HUB.y, HUB.z + 0.02)]), 0.060, 10, true)
	k.shadeless(P.hanglamp(k, 0.36, 3.2))
	k.put(P.hanglamp(k, 0.36, 3.2), k.at(FIRE))
	for q: Array in [[0.0, 0.0, 1.0], [0.15, 0.08, 0.75], [-0.14, 0.09, 0.70], [0.02, -0.16, 0.82]]:
		k.put(O.flame(k, 0.19, 0.62), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2])), FIRE + Vector3(q[0], 0.0, q[1])))


# ------------------------------------------------------------------ the wheel
static func _wheel(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	O.wheel(q, RAD, {"rim": "n.gilt", "spoke": "n.gilt", "iron": "n.iron", "grip": "n.iron", "in": 0.86, "slim": 0.55, "long": 2.34, "thick": 0.062})
	var n: Node3D = z.call("mover", "Wheel", q, Transform3D(Basis.IDENTITY, HUB))
	for c: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# what the fire draws of it: spokes as thin as a rod (nine bars of half a metre on the carpet, and light between them; as broad as they are carved, they were one darkness)
	var th := Kit.new()
	th.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	th.lathe("n.iron", PackedVector2Array([Vector2(0.0, -0.03), Vector2(THIN["nave"], -0.03), Vector2(THIN["nave"], 0.03), Vector2(0.0, 0.03)]), 16)
	var r0 := RAD * float(THIN["rim"])
	th.lathe("n.iron", PackedVector2Array([Vector2(r0, 0.03), Vector2(r0, -0.03), Vector2(RAD, -0.03), Vector2(RAD, 0.03), Vector2(r0, 0.03)]), 56)
	th.pop()
	for j in 8:
		th.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0), Vector3.ZERO))
		th.bx("n.iron", -float(THIN["spoke"]), 0.03, -0.015, float(THIN["spoke"]), r0 + 0.02, 0.015)
		th.pop()
	var iron: float = THIN["iron"]
	th.bx("n.iron", -iron, -RAD * float(THIN["point"]), -0.02, iron, RAD * (float(THIN["point"]) - 0.05), 0.02)
	th.bx("n.iron", -0.20, -RAD * 0.86, -0.02, 0.20, -RAD * 0.80, 0.02)
	var thin: Node3D = z.call("mover", "WheelShade", th, Transform3D(Basis.IDENTITY, HUB))
	for c: Node in thin.find_children("*", "GeometryInstance3D", true, false):
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		(c as GeometryInstance3D).layers = Kit.STANDS
	var st := {"a": 0.35, "v": 1.0, "to": 1.0, "t": 0.0}
	z.set_meta("wheel", st)
	# what it and its nine shadows are seen by from elsewhere: the great door, with the light that falls out of it; the two small ones, from beside them; and from
	# the north whatever of the nave one sees past him through the opening
	var front: Array = [Vector3(0, 0.3, 34.0), Vector3(0, 0.3, 37.5), Vector3(-2.0, 1.0, 31.0), Vector3(2.0, 1.0, 31.0), Vector3(0, 6.6, 31.0)]
	var sides: Array = [Vector3(-13.8, 0.4, 25.5), Vector3(-13.8, 2.4, 25.5), Vector3(13.8, 0.4, 25.5), Vector3(13.8, 2.4, 25.5)]
	var nave: Array = [HUB]
	for j in 8:
		nave.append(HUB + Vector3(cos(TAU * j / 8.0), sin(TAU * j / 8.0), 0) * RAD)
	for x: float in [-9.0, -4.0, 0.0, 4.0, 9.0]:
		for y: float in [0.4, 5.0, 11.0]:
			nave.append(Vector3(x, y, 12.0))
	var turns := func() -> bool:
		return z.call("watched", front) or z.call("watched", sides, 14.0) or z.call("seen_through", [[Vector3(0, 3.5, -14.8), Vector3(3.5, 0, 0), 3.5]], nave)
	var air := _spokes(z)
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) <= 0.0:
				st["to"] = 1.0
				host.call("sound", "chain", z.transform * HUB, 0.8)
		st["v"] = move_toward(float(st["v"]), float(st["to"]), dt * 0.5)
		if float(st["v"]) == 0.0 or not bool(turns.call()):
			return      # (it waits until somebody looks. Nobody has ever caught it at it)
		st["a"] = fposmod(float(st["a"]) + dt * 0.105 * float(st["v"]), TAU)
		n.transform = Transform3D(Basis(Vector3.BACK, float(st["a"])), HUB)
		thin.transform = n.transform
		if air != null:
			air.set_shader_parameter("turn", float(st["a"])))
	# its brake: a chain down the leg, with a ring in it
	var at := Vector3(-PI_ + 0.20, 0, 6.0)
	k.tube("n.iron", PackedVector3Array([Vector3(at.x, 1.35, at.z), Vector3(at.x, LOW - 1.3, at.z)]), 0.014, 5)
	var ring := PackedVector3Array()
	for j in 17:
		ring.append(Vector3(at.x, 1.22 + cos(TAU * j / 16.0) * 0.12, at.z + sin(TAU * j / 16.0) * 0.12))
	k.tube("n.iron", ring, 0.016, 6)
	z.call("use", Vector3(at.x + 0.10, 1.25, at.z), "Pull the chain", func(_c: Dictionary) -> bool:
		st["to"] = 0.0
		st["t"] = 7.5
		host.call("sound", "chain", z.transform * HUB, 1.0)
		host.call("toast", "It stops", "Nine shadows stand still on the floor. Somewhere above you a pen stops too. Then the weight goes over, and everything goes on, the same way round as before.", 8.0)
		host.call("set_flag", "wheel.stopped")
		return true, {"reach": 1.9})


## what one sees of the fire in the air of the nave: eight wedges of light and nine bars of dark, which go round with the wheel (bn_spokes.gdshader)
static func _spokes(z: Node3D) -> ShaderMaterial:
	if not KFxSwitch.on("sn_shafts"):
		return null
	var lo := Vector3(-H, 0.0, HUB.z + 0.12)
	var hi := Vector3(H, NAVE - 0.5, SOUTH)
	var cube := BoxMesh.new()
	cube.size = hi - lo
	var arr := cube.get_mesh_arrays()
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for j in vs.size():
		vs[j] += (lo + hi) * 0.5
	arr[Mesh.ARRAY_VERTEX] = vs
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_spokes.gdshader")
	var c := FLAME.srgb_to_linear()
	c = c.lerp(Color(c.get_luminance(), c.get_luminance(), c.get_luminance()), 0.35).lerp(Color(0.62, 0.10, 0.045), 0.5)      # (half of it the red of the coves: a warm haze before a violet back is brown)
	var posts := PackedVector4Array()
	for q: float in COLS:
		posts.append(Vector4(COLX, q, 0.46, 0.0))
	for q: Array in [["fire", LIGHT], ["hub", HUB], ["rad", RAD], ["nave", float(THIN["nave"]) / RAD], ["spoke", float(THIN["spoke"]) / RAD], ["iron", float(THIN["iron"]) / RAD], ["point", THIN["point"]], ["rim", THIN["rim"]], ["flame", 0.012], ["lo", lo], ["hi", hi], ["col", Vector3(c.r, c.g, c.b)], ["k", 0.0017], ["fwd", 0.25], ["dust", 0.35], ["post", posts]]:
		m.set_shader_parameter(q[0], q[1])
	var mi := MeshInstance3D.new()
	mi.name = "Spokes_air"
	mi.mesh = am
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	return m


# ------------------------------------------------------------------ T2, the cushion of honour
static func _trap(z: Node3D) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	var w := TRAP.size.x * 0.5 - 0.008
	var d := TRAP.size.y - 0.016
	var up := Vector3(0, 0, 0.008)      # (its hinge is at its north edge: its own axes start there)
	q.push(q.at(up))
	q.flat("f.temple", rect(-w, 0, w, d), 0.0)
	q.bx("n.iron", -w, -0.14, 0.0, w, -0.001, d, 0.0, "t")
	var c := d * 0.5
	q.bx("n.bas", -0.65, 0.0, c - 0.65, 0.65, 0.24, c + 0.65, 0.02, "b")
	q.bx("n.bas", -0.55, 0.24, c - 0.55, 0.55, 0.36, c + 0.55, 0.02, "b")
	q.push(q.at(Vector3(0, 0.36, c)))
	P.cushion(q, 0.92, 0.22, "c.crimson")
	q.pop()
	q.sol_box(-w, -0.14, 0.0, w, 0.0, d)
	q.sol_box(-0.65, 0.0, c - 0.65, 0.65, 0.50, c + 0.65)
	q.pop()
	var hinge := Transform3D(Basis.IDENTITY, Vector3(0, 0, TRAP.position.y))
	var lid: Node3D = z.call("mover", "Trap", q, hinge, true)
	var kneel := func() -> Array: return [Things.piece_of(lid, AABB(Vector3(-0.72, 0.004, c - 0.72), Vector3(1.44, 0.75, 1.44)))]      # (the line goes round the cushion and its base, and nobody is told of the slab)
	z.set_meta("lines", {"kneel on the cushion": kneel, "ninth": kneel, "fourth": ["Fourth"]})
	var st := {"open": 0.0, "to": 0.0, "t": 0.0}
	z.set_meta("trap", st)
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) <= 0.0:
				st["to"] = 0.0
		var was: float = st["open"]
		st["open"] = move_toward(was, float(st["to"]), dt * (3.2 if float(st["to"]) > 0.5 else 0.28))
		if float(st["open"]) != was:
			lid.transform = hinge * Transform3D(Basis(Vector3.RIGHT, 1.52 * float(st["open"])), Vector3.ZERO))
	var fall := func() -> void:
		if not (host.get("zones") as Dictionary).has("under"):      # (this hall by itself: there is nothing under it to fall into)
			return
		st["to"] = 1.0
		st["t"] = 5.0
		host.call("set_flag", "fell.cushion")
		host.call("sound", "slab", z.transform * Vector3(0, 0, 8.0), 1.0)
		if (host.get("zones") as Dictionary).has("under"):
			(host.get("zones") as Dictionary)["under"].call("receive", "cushion")
		host.call("haul", PackedVector3Array([Vector3(0, 0.45, 8.0), Vector3(0, -0.6, 8.05), Vector3(0, -11.2, 8.1), Vector3(0, -13.2, 8.1)]), 1.75, {"fall": true, "dark": 1.0, "then": func() -> void:
			host.call("haul", PackedVector3Array([Vector3(0, -13.2, 8.1), Vector3(2.6, -12.6, 9.4), Vector3(4.6, -11.98, 10.4)]), 3.4, {"then": func() -> void:
				host.call("toast", "The Charity", "It is black, and it is not deep. A square of red light lies on the water where one came from, and then it gets narrower.\n\n*Everybody kneels where the cushion is,* says a tag on the lowest rung. *I have asked them to use a plainer one.*", 12.0)})})
	z.call("use", Vector3(0, 0.62, 8.9), "Kneel on the cushion", func(_c: Dictionary) -> bool:
		host.call("haul", PackedVector3Array([Vector3((host.get("walker") as Node3D).global_position), Vector3(0, 0.5, 8.05)]), 0.9, {"look": Vector3(0, 7.0, -3.0), "then": func() -> void: fall.call()})
		return true, {"reach": 1.9, "first": 0.9})
	z.call("snare", Vector3(0, 0.6, 8.0), Vector3(0.34, 0.45, 0.34), fall, {"again": true})


# ------------------------------------------------------------------ the two sides: a throne nobody uses, and those who make the noise
static func _corners(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# in the east bay: nine cushions, and the stool
	k.push(k.at(Vector3(11.45, 0, 20.2), -PI * 0.5))
	k.sb("n.bas", -1.35, 0.0, -1.0, 1.35, 0.20, 1.15, 0.02)
	k.sb("n.lac", -1.10, 0.20, -0.90, 1.10, 1.05, 0.72, 0.02)
	k.bx("n.bas.b", -1.16, 1.05, -0.94, 1.16, 1.13, 0.78, 0.015)
	for y: float in [0.28, 0.94]:
		k.bx("n.giltb", -1.112, y, -0.8, 1.112, y + 0.03, 0.732)
	for j in 3:
		k.push(k.at(Vector3(-0.72 + 0.72 * j, 0.62, 0.722)))
		k.put(O.boss(k, 0.17), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.4), Vector3.ZERO))
		k.pop()
	var y0 := 1.13
	for j in 9:
		k.push(k.at(Vector3(0.012 * sin(j * 2.3), y0, -0.06 + 0.012 * cos(j * 3.1)), 0.03 * sin(j * 1.7)))
		P.cushion(k, 1.30 - 0.035 * j, 0.115, ["c.crimson", "c.black", "c.violet", "c.crimson", "c.black", "c.gold", "c.crimson", "c.black", "c.crimson"][j])
		k.pop()
		y0 += 0.098
	# its back: flames cut in black wood round the turned wheel
	var fl := PackedVector2Array()
	for j in 33:
		var a := PI * j / 32.0
		var r := 1.0 + 0.17 * absf(sin(a * 9.0))
		fl.append(Vector2(cos(a) * r * 1.02, 2.35 + sin(a) * r * 1.35))
	fl.append(Vector2(-1.02, 1.1))
	fl.append(Vector2(1.02, 1.1))
	k.push(k.at(Vector3(0, 0, -0.86)))
	O.slab(k, "n.lac", fl, -0.06, 0.05, {"bot": true})
	var l := PackedVector3Array()
	for v: Vector2 in fl.slice(0, 33):
		l.append(Vector3(v.x, v.y, 0.055))
	k.tube("n.gilt", l, 0.022, 6)
	k.push(k.at(Vector3(0, 2.75, 0.10)))
	O.wheel(k, 0.52, {"beads": false, "seg": 40})
	k.pop()
	k.pop()
	k.pop()
	k.put(P.stool(k, 0.26), k.at(Vector3(9.35, 0, 20.75), 0.35))
	z.call("use", Vector3(10.35, 1.5, 19.75), "Sit down on the throne", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(10.9, 2.95, 20.2), z.transform * Vector3(0, 2.4, 19.0))):
			host.call("set_flag", "sat.throne")
			host.call("sound", "cloth", z.transform * Vector3(11.0, 2.0, 20.2), 1.0)
			host.call("toast", "Nine cushions", "A great deal of dust, and no draught, and one sees the whole hall. One also sees, from here only, that every cloak on the other side has a pair of shoes under it.", 9.0)
		return true, {"reach": 2.4})
	# in the west bay: the drum, two horns, a gong
	k.put(P.drum(k), k.at(Vector3(-10.9, 0, 21.6), PI * 0.5 - 0.35))
	for j in 2:
		k.put(P.horn(k), k.at(Vector3(-11.3, 0, 17.3 + 1.0 * j), PI * 0.5 - 0.08 + 0.16 * j))
		k.put(P.seat(k), k.at(Vector3(-11.75, 0, 17.3 + 1.0 * j), PI * 0.5))
		k.push(k.at(Vector3(-11.3, 0, 17.3 + 1.0 * j), PI * 0.5 - 0.08 + 0.16 * j))
		k.sol_box(-0.20, 0.0, 0.05, 0.20, 0.95, 3.48)
		k.pop()
	k.push(k.at(Vector3(-10.9, 0, 21.6), PI * 0.5 - 0.35))
	k.sol_box(-1.06, 0.0, -0.46, 1.06, 2.6, 0.46)
	k.pop()
	z.call("use", Vector3(-10.2, 1.45, 21.35), "Beat the drum", func(_c: Dictionary) -> bool:
		host.call("sound", "drum", z.transform * Vector3(-10.9, 1.4, 21.6), 1.0)
		host.call("toast", "Once", "It goes out through the door and across the hollow, and comes back from the far wall as if it had been somebody else. In the kitchen they put down the ladle.", 7.0)
		host.call("set_flag", "drum")
		return true, {"reach": 2.2})
	z.call("use", Vector3(-10.9, 1.05, 17.35), "Blow the horn", func(_c: Dictionary) -> bool:
		host.call("sound", "horn", z.transform * Vector3(-8.2, 0.5, 17.3), 1.0)
		host.call("toast", "Two breaths", "It is so low that it is felt in the teeth. The butter shakes in the lamps.", 6.0)
		return true, {"reach": 1.9})
	# the lamps, in ranks along the walls. (1,008 of them with those round the throne and on the stands under the tower)
	for q: Array in [[Vector3(-H + 0.10, 0, 28.0), PI * 0.5, 3.0, 5, 19], [Vector3(H - 0.10, 0, 28.0), -PI * 0.5, 3.0, 5, 19], [Vector3(-6.4, 0, SOUTH - 0.10), PI, 5.0, 4, 31], [Vector3(6.4, 0, SOUTH - 0.10), PI, 5.0, 4, 31],
			[Vector3(-H + 0.06, 0, 0.0), PI * 0.5, 5.0, 6, 31], [Vector3(H - 0.06, 0, 0.0), -PI * 0.5, 5.0, 6, 31]]:
		k.push(k.at((q[0] as Vector3) + Basis(Vector3.UP, q[1]) * Vector3(0, 0, 0.17 * float(q[3])), q[1]))
		O.butter_rows(k, q[2], q[3], q[4])
		k.pop()
	k.put(P.tag(k), k.at(Vector3(-11.32, 1.02, 26.45), PI * 0.5))
	# hands that hold lamps, out of the south legs and the wall by the door
	for q: Array in [[Vector3(-7.2, 3.3, 12.53), 0.0], [Vector3(12.2, 3.3, 12.53), 0.0], [Vector3(-3.6, 3.4, SOUTH - 0.02), PI], [Vector3(3.6, 3.4, SOUTH - 0.02), PI]]:
		k.put(S.sconce(k), S.at(q[0], q[1], 2.1))
		var f: Vector3 = (q[0] as Vector3) + Basis(Vector3.UP, q[1]) * (Vector3(-0.02, 0.245, 0.42) * 2.1)
		k.put(O.flame(k, 0.09, 0.26), k.at(f))


# ------------------------------------------------------------------ the porch
static func _porch(z: Node3D, k: Kit) -> void:
	var y := 12.0
	var at := Vector2(0, 35)
	k.sol_floor(rect(-6.4, SOUTH + 0.7, 6.4, 38.3), 0.0, 0.6)
	k.flat("f.nflag", rect(-6.4, SOUTH + 0.8, 6.4, 38.3), 0.0)
	k.band("n.giltb", rect(-4.6, 32.6, 4.6, 37.4), rect(-4.55, 32.65, 4.55, 37.35), 0.006)
	# the wall one goes through
	k.wall("n.stone", Vector2(-6, 31.8), Vector2(6, 31.8), 0.68, 0.0, 6.6, [{"s": 6.0, "w": 4.4, "h": 7.2, "deep": 0.68}], {"at": at, "revkey": "n.lac"})
	k.push(k.at(Vector3(0, 0, 31.8)))
	k.quad("n.stone", Vector3(-6, 6.6, 0), Vector3(-2.2, 6.6, 0), Vector3(-2.2, 7.3, 0), Vector3(-6, 7.3, 0), Vector3.BACK)
	k.quad("n.stone", Vector3(2.2, 6.6, 0), Vector3(6, 6.6, 0), Vector3(6, 7.3, 0), Vector3(2.2, 7.3, 0), Vector3.BACK)
	k.quad("n.stone", Vector3(-6, 7.2, 0), Vector3(6, 7.2, 0), Vector3(6, y, 0), Vector3(-6, y, 0), Vector3.BACK)
	for s: float in [-1.0, 1.0]:      # (what the wall above is thick: the last hand of the jambs, and the lintel's underside)
		k.quad("n.lac", Vector3(s * 2.2, 6.6, 0), Vector3(s * 2.2, 6.6, -0.72), Vector3(s * 2.2, 7.2, -0.72), Vector3(s * 2.2, 7.2, 0), Vector3(-s, 0, 0))
	k.quad("n.lac", Vector3(-2.2, 7.2, 0), Vector3(2.2, 7.2, 0), Vector3(2.2, 7.2, -0.72), Vector3(-2.2, 7.2, -0.72), Vector3.DOWN)
	O.frame(k, 4.4, 7.2, {"hue": "crimson", "out": 0.62, "hood": false})
	k.pop()
	# its two sides, each with a deep seat for whoever waits; on the left the shoes
	for s: float in [-1.0, 1.0]:
		var ops: Array = [{"s": 2.6, "w": 3.0, "h": 4.6, "y": 0.62, "head": "step", "n": 5, "rise": 1.3, "fill": "n.zel", "fill_d": 0.9, "shut": true, "metres": true}] if s > 0.0 else [{"s": 2.6, "w": 1.2, "h": 2.4, "deep": 0.7}]
		k.wall("n.stone", Vector2(s * 6, 31.8), Vector2(s * 6, 38), 0.9, 0.0, 7.56, ops, {"at": at, "orders": 1, "od": 0.14, "os": 0.16, "revkey": "n.lac"})
	k.push(k.at(Vector3(-6, 0, 34.4), PI * 0.5))
	O.frame(k, 1.2, 2.4, {"hue": "crimson", "out": 0.34, "thru": 0.15})
	k.pop()
	O.eave(k, PackedVector2Array([Vector2(-6, 38), Vector2(-6, 31.8), Vector2(6, 31.8), Vector2(6, 38)]), 7.55, 0.8, {"at": at, "deep": 0.34})
	k.push(k.at(Vector3(0, 8.3, 37.9)))
	O.honeycomb(k, 11.9, 6.1, 5.2)
	k.pop()
	# lanterns, and what the wall says to whoever can read it
	for q: Array in [[-3.2, 34.6, 3.4, 10.98], [3.2, 34.6, 3.4, 10.98], [0.0, 36.4, 2.5, 13.42]]:      # (how high the vault is over each)
		k.put(O.lantern(k, q[2], 0.42, 1.0), k.at(Vector3(q[0], 9.6, q[1])))
		k.tube("n.iron", PackedVector3Array([Vector3(q[0], 9.6, q[1]), Vector3(q[0], q[3], q[1])]), 0.008, 4)
	P.gates(z, "Gate", Transform3D(Basis.IDENTITY, Vector3(0, 0, 31.1)), 4.4, 7.2, {"rest": [1.30, 1.42], "near": 3.2, "speed": 0.35, "full": 1.52, "sound": 1.0})
	for s: float in [-1.0, 1.0]:      # the doors to the way round
		P.gates(z, "Kora%s" % ("E" if s > 0.0 else "W"), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (H + 1.42), 0, 25.5)), 1.6, 2.8, {"one": true, "near": 2.2})
		k.push(k.at(Vector3(s * H, 0, 25.5), -s * PI * 0.5))
		O.frame(k, 2.4, 3.2, {"hue": "crimson", "out": 0.34})
		k.pop()


# ------------------------------------------------------------------ three hundred pairs
static func _shoes(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var c := Vector2(-10.5, 34.3)
	k.sol_floor(rect(-13.8, 31.8, -6.3, 36.8), 0.0, 0.5)
	k.flat("f.board", rect(-13.6, 32.0, -6.4, 36.6), 0.0)
	var o := {"at": c, "revkey": "n.lac"}
	k.wall("n.wash", Vector2(-7.4, 32.0), Vector2(-7.4, 36.6), 0.72, 0.0, 3.4, [{"s": 2.4, "w": 1.2, "h": 2.4, "deep": 0.72}], o)
	k.wall("n.wash", Vector2(-13.6, 36.6), Vector2(-7.4, 36.6), 0.8, 0.0, 3.4, [], o)
	k.wall("n.wash", Vector2(-13.6, 32.0), Vector2(-7.4, 32.0), 0.8, 0.0, 3.4, [], o)
	k.wall("n.wash", Vector2(-13.6, 32.0), Vector2(-13.6, 36.6), 0.8, 0.0, 3.4, [], o)
	k.flat("n.plank", rect(-13.6, 32.0, -7.4, 36.6), 3.4, false)
	for x: float in [-12.4, -10.9, -9.4, -7.9]:
		k.bx("n.beam", x - 0.09, 3.18, 32.0, x + 0.09, 3.41, 36.6, 0.01, "tns")
	# the racks: along the north wall and the west one, seven shelves
	var i := 0
	for q: Array in [[Vector3(-10.6, 0, 32.0), 0.0, 5.7], [Vector3(-13.6, 0, 34.75), PI * 0.5, 3.4]]:
		k.push(k.at(q[0], q[1]))
		var w: float = q[2]
		k.quad("n.lime", Vector3(-w * 0.5, 0.06, 0.004), Vector3(w * 0.5, 0.06, 0.004), Vector3(w * 0.5, 2.38, 0.004), Vector3(-w * 0.5, 2.38, 0.004), Vector3.BACK)      # (limewashed behind the shelves: one is to see whose are here)
		for b in int(w / 0.95) + 1:
			var x := lerpf(-w * 0.5, w * 0.5, float(b) / int(w / 0.95))
			k.bx("n.plank", x - 0.018, 0.0, 0.0, x + 0.018, 2.42, 0.34, 0.003)
		var under: Array = []
		for s in 8:
			var y := 0.06 + 0.33 * s
			k.bx("n.plank", -w * 0.5, y, 0.0, w * 0.5, y + 0.022, 0.34, 0.003, "n")
			if s == 7:
				continue
			var n := int(w / 0.245)
			var row: Array = []
			for j in n:      # (three hundred people, one after another: no two alike side by side or one over the other, some set down in haste, some with the toes to the wall)
				i += 1
				var kind := int(P.h1(i, 33) * 12.0) % 12
				while kind == 7 or kind == 11 or (j > 0 and kind == int(row[j - 1])) or (s > 0 and kind == int(under[j])):
					kind = (kind + 5) % 12
				if s == 0:
					kind = 7 if P.h1(i, 34) < 0.6 else 11      # (the smallest, on the lowest shelf)
				row.append(kind)
				if P.h1(i, 21) < 0.06:
					continue
				var size := 0.90 + 0.17 * P.h1(i, 35)
				var yaw := 0.34 * (P.h1(i, 5) - 0.5)
				var at := Vector3(-w * 0.5 + w * (j + 0.5) / n + 0.02 * (P.h1(i, 4) - 0.5), y + 0.022, 0.030 + 0.04 * P.h1(i, 36))
				if P.h1(i, 37) < 0.11:      # (toes to the wall: he meant to be quick)
					at.z = 0.30
					yaw += PI
				k.put(P.pair(k, kind), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at))
			under = row
		k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, 2.4, 0.36)
		k.pop()
	k.sb("n.tar", -9.9, 0.36, 35.75, -7.7, 0.42, 36.2, 0.01)      # a bench
	for x: float in [-9.7, -7.95]:
		k.bx("n.tar", x - 0.03, 0.0, 35.8, x + 0.03, 0.36, 36.15, 0.006)
	k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, 0.10) * Basis(Vector3.BACK, 0.05), Vector3(-7.62, 0.0, 36.32)))
	k.put(O.hexlamp(k, 0.5, 0.17, 0.32), k.at(Vector3(-10.4, 3.2, 34.6)))
	z.call("omni", Vector3(-10.4, 2.05, 34.6), Color(1.0, 0.79, 0.54), 5.6, 7.5, {"shadow": true, "fog": 0.1, "gi": 1.0, "att": 1.0, "spec": 0.05})
	z.call("omni", Vector3(-10.4, 2.92, 34.6), Color(1.0, 0.70, 0.38), 0.7, 3.6, {"fog": 0.0, "att": 1.0, "spec": 0.0})      # (and what goes up from it, to the beams)
	z.call("bounce", Vector3(-10.5, 3.0, 34.8), Vector3(6.4, 6.4, 6.4), {"energy": 1.0, "prop": 0.65, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_64})
	P.gates(z, "ShoeDoor", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-6.78, 0, 34.4)), 1.2, 2.4, {"one": true, "near": 1.9})
	var mine := Kit.new()
	mine.put(P.pair(mine, 1), Transform3D.IDENTITY)
	var n: Node3D = z.call("mover", "YourShoes", mine, Transform3D(Basis(Vector3.UP, 0.1), Vector3(-8.35, 1.072, 32.055)))
	n.visible = false
	z.call("use", Vector3(-8.35, 1.25, 32.42), "Take off your shoes", func(_c: Dictionary) -> bool:
		n.visible = true
		host.call("set_flag", "shoes")
		host.call("sound", "cloth", z.transform * Vector3(-8.3, 1.0, 32.4), 0.7)
		host.call("toast", "Three hundred and five", "There is an empty place on the rack, and it is the right size. The floor is cold. One makes no noise at all.", 7.0)
		return true, {"reach": 2.0, "until": func() -> bool: return bool(host.call("has", "shoes"))})


# ------------------------------------------------------------------ light
static func _light(z: Node3D, k: Kit) -> void:
	# THE lamp. It stands between his back and the wheel, and is two: what it does near by (his back, the ceiling, the arms' shadows on the walls), and what
	# goes through the wheel into the nave, which would burn everything near it if it came from the same one. Both draw only what stands (Kit.STANDS)
	z.call("omni", LIGHT, FLAME, 5.5, 21.0, {"shadow": true, "cube": true, "att": 0.85, "fog": 0.0, "spec": 0.6, "bias": 0.06, "blur": 1.3, "name": "Fire", "gi": 1.0, "casts": Kit.STANDS})
	z.call("spot", LIGHT, LIGHT + Vector3(0, -0.47, 0.88) * 20.0, FLAME, 14.0, 60.0, 47.0, {"shadow": true, "att": 0.42, "fog": 0.03, "spec": 0.6, "bias": 0.05, "blur": 0.6, "size": 0.0, "name": "Spokes", "gi": 1.0, "casts": Kit.STANDS})
	# and once more down his back, which hangs far below it: the ceiling over it had all of the light and he had none
	z.call("spot", LIGHT, Vector3(0, 4.4, -5.0), FLAME, 7.0, 20.0, 36.0, {"shadow": true, "att": 0.6, "fog": 0.0, "spec": 0.5, "bias": 0.05, "name": "Back", "casts": Kit.STANDS})
	# the lamps on his table and at his feet, on the side nobody sees: his lap, his chest and his chin have their light from below, and so has whoever looks up
	z.call("omni", Vector3(0, 1.72, -11.2), Color(1.0, 0.64, 0.30), 2.9, 15.0, {"shadow": true, "cube": true, "att": 0.9, "fog": 0.12, "spec": 0.0, "size": 0.12, "bias": 0.05, "name": "Table", "casts": Kit.STANDS})
	# the butter: ranks of small flames, one lamp for each rank
	for q: Array in [[Vector3(-10.9, 1.5, 28.0), 1.0], [Vector3(10.9, 1.5, 28.0), 1.0], [Vector3(-6.2, 1.5, 29.2), 0.9], [Vector3(6.2, 1.5, 29.2), 0.9], [Vector3(-10.9, 1.7, 0.0), 1.2], [Vector3(10.9, 1.7, 0.0), 1.2]]:
		z.call("omni", q[0], Color(1.0, 0.62, 0.28), q[1], 5.5, {"fog": 0.35, "spec": 0.4, "att": 1.3})
	# (and what the two long ranks beside him throw up: the painted ceiling over them came down as two black wings, and it is ten metres above the flames)
	for sx: float in [-1.0, 1.0]:
		z.call("area", Vector3(sx * 10.7, 1.95, 0.0), Vector3(-sx * 0.10, 1.0, -0.10).normalized(), 1.0, 3.2, Color(1.0, 0.60, 0.28), 1.3, 17.0, {"att": 0.8, "spec": 0.0, "fog": 0.0, "name": "RankUp", "nogi": true})
	for q: Array in [[Vector3(-7.25, 4.25, 13.6), 1.7, 8.5], [Vector3(12.0, 4.25, 13.6), 1.7, 8.5], [Vector3(-3.6, 4.3, 29.3), 0.6, 5.0], [Vector3(3.6, 4.3, 29.3), 0.6, 5.0]]:
		z.call("omni", q[0], Color(1.0, 0.62, 0.28), q[1], q[2], {"fog": 0.3, "spec": 0.4})
	# a lamp at the foot of each column on the side of the aisle, two before each lion, one in each corner: black needs a floor to stand on
	for i in 8:
		var s := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(s * (COLX + 1.05), 0.0, COLS[i / 2] + 0.45)
		O.light_butter(k, p, 0.4 * i, 1.7)
		z.call("omni", p + Vector3(0, 0.40, 0), Color(1.0, 0.66, 0.34), 0.62, 4.8, {"fog": 0.12, "spec": 0.06, "att": 1.3, "name": "Foot%d" % i})
	for s: float in [-1.0, 1.0]:
		for d: float in [-0.95, 0.95]:
			O.light_butter(k, Vector3(s * 9.9 + d, 0.22, 14.35), d, 1.6)
		z.call("omni", Vector3(s * 9.9, 0.75, 15.35), Color(1.0, 0.66, 0.34), 1.8, 4.6, {"fog": 0.12, "spec": 0.15, "att": 1.0})
		# (behind the lions; and in the two corners at his back, beside the way out. Once they stood at x 11.5 and z 10: in the middle of the piers, and shone out through the stone)
		for q: Vector2 in [Vector2(11.72, 13.0), Vector2(6.75, -11.75)]:
			O.light_butter(k, Vector3(s * q.x, 0.0, q.y), q.y, 1.7)
			z.call("omni", Vector3(s * (q.x - 0.12), 0.44, q.y + 0.12), Color(1.0, 0.66, 0.34), 1.3 if q.y > 0.0 else 1.1, 4.8, {"fog": 0.12, "spec": 0.08, "att": 1.0})
	# what the carpet gives back of all that light, up under the beams of the nave and on the hangings (the voxels are too coarse to carry it so far)
	z.call("area", Vector3(0, 0.30, 19.7), Vector3.UP, 7.6, 18.0, Color(1.0, 0.30, 0.13), 0.12, 15.0, {"spec": 0.0, "fog": 0.0, "name": "CarpetUp", "nogi": true})
	# from the north: the lanterns over the water, on what he keeps in front of him
	z.call("spot", Vector3(0, 4.6, -17.5), Vector3(0, 5.2, -5.6), Color(1.0, 0.14, 0.05), 3.4, 22.0, 46.0, {"fog": 0.20, "spec": 0.6, "att": 0.8})
	# the porch: three red lanterns; and what is left of the day behind whoever comes in
	z.call("lights_too", z.call("omni", Vector3(0, 6.2, 35.0), Color(1.0, 0.20, 0.07), 2.4, 9.5, {"shadow": true, "fog": 0.5, "att": 1.0}), ["shell", "court"])
	z.call("lit", z.call("area", Vector3(0, 5.0, 38.4), Vector3(0, -0.1, -1), 9.0, 9.0, Color(0.42, 0.56, 0.86), 0.12, 20.0, {"fog": 0.6, "spec": 0.4}), "day", 0.12)
	# (two of them, one behind the other: a single one this long is 22 m wide and lies on the gallery round the hall and on the library above it: sn_light.gd, true_box)
	z.call("bounce", Vector3(0.0, 6.675, 17.65), Vector3(27.7, 13.85, 27.7), {"energy": 0.9, "prop": 0.6, "without": ["flame", "flame.b"]})
	z.call("bounce", Vector3(0.0, 6.675, 0.0), Vector3(27.7, 13.85, 27.7), {"energy": 0.9, "prop": 0.6, "without": ["flame", "flame.b"], "more": true})
	z.call("probe", Vector3(0, 6.4, 21.4), Vector3(24.8, 12.9, 18.0), {"off": Vector3(0, -3.6, -2.0), "far": 60.0})
	z.call("probe", Vector3(0, 7.2, 0.0), Vector3(24.8, 14.4, 24.8), {"off": Vector3(0, -2.0, -8.6), "far": 60.0})
	z.call("dust", Vector3(0, 5.0, 14.0), Vector3(20.0, 9.0, 32.0), 420, Color(1.0, 0.72, 0.42), 0.012)


## On Sanḍē, for the Turning, a low bowl of fire stands before the one who speaks. His mask is lit from below, as no face is by day, and his shadow stands up behind
## him, as high as the giant, and has the giant's eight arms
static func _turning(z: Node3D) -> void:
	var q := Kit.new()
	O.brazier(q, Vector3.ZERO, 0.34, 0.36)
	var n: Node3D = z.call("mover", "Bowl", q, Transform3D(Basis.IDENTITY, Vector3(0, 0, 2.85)), true)
	for c: Node in n.find_children("*", "GeometryInstance3D", true, false):
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l: Light3D = z.call("omni", Vector3(0, 0.64, 2.85), Color(1.0, 0.60, 0.24), 5.0, 14.0, {"shadow": true, "cube": true, "att": 0.95, "fog": 0.10, "spec": 0.0, "size": 0.24, "bias": 0.04, "name": "BowlFire", "nogi": true})      # (as broad as the bowl: his lacquer shows it, and nothing else of the mask)
	# the same fire once more for his mask, which is black lacquer and shows nothing but the shine on it: next to no light, all of it highlight, and for people alone (in the polished floor it was a white bar)
	var sh: Light3D = z.call("omni", Vector3(0, 0.80, 2.85), Color(1.0, 0.66, 0.32), 0.30, 6.0, {"att": 0.95, "fog": 0.0, "spec": 4.5, "size": 0.40, "name": "BowlShine", "nogi": true})
	sh.light_cull_mask = 1 << 19
	var e := l.light_energy
	var four: Array = []      # the cushions of the three officers, and one of undyed wool
	for j in 4:
		var u := Kit.new()
		P.cushion(u, 0.62, 0.115, "c.wool" if j == 3 else "c.black", "n.rope" if j == 3 else "n.gilt")
		four.append(z.call("mover", "Fourth" if j == 3 else "Three%d" % j, u, Transform3D(Basis(Vector3.UP, [0.04, -0.03, 0.02, -0.05][j]), Vector3([-3.1, -1.8, 1.8, 3.1][j], 0.0, 4.4)), false))
	var show := func(on: bool) -> void:
		for c: Node3D in four:
			c.visible = on
		n.visible = on
		l.visible = on
		sh.visible = on
		(n as CollisionObject3D).collision_layer = 1 if on else 0
	show.call(false)
	z.set_meta("week", func(wd: int, h: float) -> void:
		var on := wd == 6 and h > 18.9 and h < 21.4
		if on != n.visible:
			(z.get("host") as Node).call("set_flag", "temple.turning", on)
			show.call(on))
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		if n.visible:
			st["t"] = float(st["t"]) + dt
			var t: float = st["t"]
			l.light_energy = e * (1.0 + 0.07 * sin(t * 9.1 + 2.0 * sin(t * 2.3)) + 0.05 * sin(t * 21.7 + sin(t * 5.0))))


# ------------------------------------------------------------------ what a hand can do here besides
static func _do(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	z.call("use", Vector3(0.82, 2.05, -1.35), "Lay a coin in the hand", func(_c: Dictionary) -> bool:
		if not bool(host.call("hand_over", "qud")):
			host.call("toast", "The open hand", "There is nothing in your pockets that would do. It stays open.", 5.0)
			return true
		host.call("sound", "coin", z.transform * Vector3(0.8, 2.6, -1.9), 1.0)
		host.call("toast", "It rolls", "One hears it go down inside the arm, and through the floor, and along, and then a short sound, and then a pen.", 7.0)
		host.call("set_flag", "gave.idol")
		return true, {"reach": 2.0})
	# the thousand and eighth: one lamp in the first rank is out, whichever one lights
	k.put(O.butter(k), k.at(Vector3(10.35, 0.36, 16.6)))
	var fl := Kit.new()
	fl.put(O.flame(fl, 0.020, 0.062), Transform3D.IDENTITY)
	var n: Node3D = z.call("mover", "LastLamp", fl, Transform3D(Basis.IDENTITY, Vector3(10.35, 0.44, 16.6)))
	n.visible = false
	k.bx("n.lac", 10.20, 0.0, 16.45, 10.50, 0.36, 16.75, 0.01)
	k.sol_box(10.20, 0.0, 16.45, 10.50, 0.45, 16.75)
	k.sol_box(-1.5, 1.95, -3.2, 1.5, 2.95, -1.2)      # (his lap and the open hand are at the height of a head)
	z.call("use", Vector3(10.35, 0.46, 16.6), "Light the one that is out", func(_c: Dictionary) -> bool:
		n.visible = true
		host.call("set_flag", "lamp.1008")
		host.call("toast", "A thousand and eight", "It takes. The whole hall is very slightly brighter. Then, a long way off, behind the giant, something goes out.", 7.0)
		return true, {"reach": 2.2, "until": func() -> bool: return bool(host.call("has", "lamp.1008"))})
