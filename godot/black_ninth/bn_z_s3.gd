extends RefCounted
## VII. THE COUNTING HOUSE (PLAN.md, section 4; S3, Gold: the Beacon mocked, which gives to the poor). Its one image: a low ceiling of beaten gold with a lamp a hand
## below every square of it, a black floor that says it again, and between the two nothing but bars and people cut out of black paper. It is the one low room of the
## tower (three metres; somebody tall takes his hat off), and in the middle of it the gold stops and a black well goes up: there hangs a balance that is as tall as two
## storeys. Its beam goes through a slot in the floor above, and while one pan stands here the other hangs in the garden.
## The Sultan takes a fifth. The house takes a sixth of what is left, and gives a receipt: there are caravan masters who ask the way to it.
## Axes: the tower's; +z is south, floor at world 21. One comes up the paper stair in the north-east corner; the short way is shut; so round by the north, past five
## cages where money is counted, down the west side past what has been pledged, along the south past the Purse behind his veil and the strongroom, and in to the pan.
##   T6: it knows what is in one's coat. Whoever has taken things on the way is weighed, and the sixth of it is taken, and he gets his receipt; after that it lifts him.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const Tread := preload("res://black_ninth/bn_tread.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const KEYS := ["flame", "g.oil", "k.green", "k.green3", "l.gold", "l.gold4", "l.green", "c.gold", "c.black", "c.crimson", "c.blue", "h.veil", "h.black", "parch", "obs"]

const HALF := 10.2
const LOW := 3.05                        # the gold
const G := 2.04                          # ... in squares of this
const DROP := 0.16                       # ... and how far below it the lamps hang
const PIT := [-6.12, -4.08, 6.12, 4.08]  # where there is none of it: x0, z0, x1, z1. Four by six squares have been taken out, and over them one sees up to the boards
const H := 4.9                           # ... of the floor above
const WELL := [1.75, -1.75, 5.65, 1.75]  # in those boards, right over the pan that waits, a clean opening with the garden's green round its edge;
const RING := 5.27                       # ... a step higher a black ring, and in that the hole the pan goes up through
const MID := [-6.12, -2.04, 6.12, 4.08]  # the balance's own place, behind bars that come up to the hip
const HOLE := [8.25, -5.73, 10.05, -0.45]      # where the paper stair comes up
const TALL := 2.50                       # the bars,
const WAIST := 1.02                      # ... and those one looks over
const GATE := [1.92, 5.08]               # the gap in them, on the south side
const AXLE := Vector3(0.0, 5.27, 0.0)    # the balance: its axle (in the thickness of the floor above), half its beam, and how far below the beam's end a pan hangs
const ARM := 4.40
const CHEEK := 0.20                      # (it is two beams, so far to either side of the middle)
const HANG := 2.40
const TOP := 5.5                         # the floor of the storey above
const REST := 0.20                       # a pan that waits hangs so high over the floor,
const LIFT := TOP - REST                 # ... and goes up so far
const PANX := 3.50                       # (where it hangs then)
const PR := 1.08                         # half its width
const SLOT := 0.31                       # half the slot's width; and at both its ends a hole for the pan: from, to, half as wide
const PANH := [2.35, 5.05, 1.15]
const WARM := Color(1.0, 0.80, 0.54)
const GOLD := Color(1.0, 0.85, 0.60)

## who is where (bn_sim_plan.gd): [x, y, z, which way (0 looks to +z)]
const SPOTS := {
	"count": [[-6.12, 0.262, -9.25, 0.0], [-3.06, 0.262, -9.25, 0.0], [0.0, 0.262, -9.25, 0.0], [3.06, 0.262, -9.25, 0.0], [6.12, 0.262, -9.25, 0.0]],
	"purse": [[-4.6, 0.45, 9.45, 180.0]],
	"guard": [[5.95, 0.0, 4.66, 180.0], [7.4, 0.0, 6.6, 180.0]],
	"queue": [[-3.6, 0.42, -3.05, 180.0], [-2.7, 0.42, -3.05, 180.0], [-0.9, 0.42, -3.05, 180.0], [1.8, 0.42, -3.05, 180.0]],
	"hatch": [[-6.12, 0.0, -6.7, 180.0], [0.0, 0.0, -6.7, 180.0], [6.12, 0.0, -6.7, 180.0]],
	"pledge": [[-8.7, 0.0, -3.8, -90.0], [-8.7, 0.0, 3.4, -90.0]],
}

const NOTES := [
	{"kind": "look", "id": "gold", "name": "A gold ceiling", "say": "Look up", "sub": "Seventy-six lamps, a hand below it", "p": Vector3(7.2, 1.62, -7.6), "toward": Vector3(5.1, 3.1, -7.2), "reach": 2.4, "view": true, "box": [-10.2, 2.80, -10.2, 10.2, 3.26, -4.1],
		"text": "It was a hundred. The other twenty-four are in the accounts.\n\nThey hang so close to it that everybody in here is black from the front. The Purse says that it helps people to sign."},
	{"kind": "look", "id": "short", "name": "The short way", "say": "Look at the bars", "sub": "Shut", "p": Vector3(7.18, 1.3, -2.8), "toward": Vector3(7.18, 1.4, -2.04), "reach": 1.9, "view": true, "box": [6.1, 0.0, -2.12, 8.24, 2.62, -1.96],
		"text": "The balance is five paces off, through here. It is the right way round, so it is shut.\n\nOne goes by the north, the west and the south. It takes four minutes, and people have usually thought of something to pledge by then."},
	{"kind": "look", "id": "sixth", "name": "Six coins", "say": "Look at the sign", "sub": "One of them is black", "p": Vector3(8.95, 1.7, -8.5), "toward": Vector3(8.95, 2.0, -10.2), "reach": 2.2, "view": true, "box": [8.0, 1.55, -10.2, 9.9, 2.35, -10.08],
		"text": "The Sultan takes a fifth of everything, and says that it is for the roads.\n\nWe take the sixth. It is for the roads. There are caravan masters who ask the way to us, because here they get a receipt."},
	{"kind": "look", "id": "clip", "name": "Files and a feather", "say": "Look at the desk", "sub": "He has not looked up", "p": Vector3(-6.12, 1.5, -6.6), "toward": Vector3(-6.12, 0.8, -8.3), "reach": 2.0, "view": true, "box": [-6.95, 0.5, -8.7, -5.3, 1.05, -7.95],
		"text": "A hair off every coin, all round, and the feather is for the dust. It has paid for the roof.\n\nIt has been going on for some time. The Sultan on these is noticeably thinner."},
	{"kind": "look", "id": "foreign", "name": "Other people's money", "say": "Look at the trays", "sub": "Seven kinds of it", "p": Vector3(-3.06, 1.5, -6.6), "toward": Vector3(-3.06, 0.8, -8.3), "reach": 2.0, "view": true, "box": [-3.9, 0.5, -8.7, -2.2, 1.05, -7.95],
		"text": "The square ones are from the Iron Republic. They are always exactly the right number, so they have to be counted twice.\n\nNobody knows who the shells belong to. They came with a letter that says *you know what for*."},
	{"kind": "look", "id": "heap", "name": "The day's heap", "say": "Look at the heap", "sub": "In eights, on a string", "p": Vector3(0.0, 1.5, -6.6), "toward": Vector3(0.0, 0.8, -8.3), "reach": 2.0, "view": true, "box": [-0.9, 0.5, -8.7, 0.9, 1.05, -7.95],
		"text": "He counts it. Then the man on his left counts it, and is not told the answer.\n\nThey have not spoken since the spring."},
	{"kind": "look", "id": "sticks", "name": "Split sticks", "say": "Look at the tallies", "sub": "The left halves", "p": Vector3(3.06, 1.5, -6.6), "toward": Vector3(3.06, 1.6, -9.9), "reach": 2.0, "view": true, "box": [1.9, 1.0, -10.2, 4.2, 2.76, -10.0],
		"text": "Whoever has paid the Sixth gets the right-hand half, and nobody touches him for a year. If he shows it on the road and it fits, he is given tea.\n\nA man came in once with a half that did not fit anything. He was very polite about it. We are still looking."},
	{"kind": "look", "id": "wages", "name": "Small bags", "say": "Look at the bags", "sub": "Each has a name on it", "p": Vector3(6.12, 1.5, -6.6), "toward": Vector3(6.12, 0.8, -8.3), "reach": 2.0, "view": true, "box": [5.2, 0.5, -8.7, 7.0, 1.05, -7.95],
		"text": "Everybody who sleeps in this house is paid, and so are those who would rather sleep somewhere else.\n\nMine has been added up for eleven years. For the last two it has been enough to buy me. I have not said anything, and neither has the clerk."},
	{"kind": "look", "id": "bench", "name": "A bench with eight places", "say": "Look at the bench", "sub": "Worn into it", "p": Vector3(-1.4, 1.0, -4.2), "toward": Vector3(-1.4, 0.4, -3.05), "reach": 1.8, "box": [-4.3, 0.0, -3.35, 2.6, 0.5, -2.75],
		"text": "One waits here to be robbed. It is done by numbers.\n\nThe ninth place is not worn at all. Everybody can count."},
	{"kind": "look", "id": "door", "name": "A door", "say": "Look at the door", "sub": "No. 7,310. Pledged for nine quds", "p": Vector3(-8.5, 1.3, -6.05), "toward": Vector3(-9.8, 1.2, -6.45), "reach": 1.9, "box": [-10.15, 0.0, -6.95, -9.4, 2.12, -5.95],
		"text": "He needed the money in the summer.\n\nHe comes and visits it. He has asked twice whether anybody has knocked."},
	{"kind": "look", "id": "crown", "name": "A wedding crown", "say": "Look at the crown", "sub": "No. 8,122", "p": Vector3(-8.5, 1.5, -4.2), "toward": Vector3(-9.8, 1.45, -4.2), "reach": 1.9, "box": [-10.0, 1.24, -4.42, -9.55, 1.62, -3.98],
		"text": "Pledged after the first wedding, and taken out again for the second, and for the third.\n\nShe says that she would sooner leave it here. She says that it is the crown."},
	{"kind": "look", "id": "leg", "name": "A wooden leg", "say": "Look at the leg", "sub": "No. 8,640. A left one", "p": Vector3(-8.5, 1.3, -2.5), "toward": Vector3(-9.8, 0.85, -2.5), "reach": 1.9, "box": [-10.0, 0.55, -2.72, -9.5, 1.2, -2.28],
		"text": "He hopped out. He said that he would be back for it on Firaiḍē, and he was.\n\nThen he pledged it again. He says that he only needs it for going to fetch the money."},
	{"kind": "look", "id": "dulcimer", "name": "A dulcimer", "say": "Look at the dulcimer", "sub": "No. 9,004. No strings", "p": Vector3(-8.5, 1.5, 2.6), "toward": Vector3(-9.8, 1.4, 2.6), "reach": 1.9, "box": [-10.05, 1.24, 2.05, -9.45, 1.5, 3.15],
		"text": "It is the Damsel's. They all are. There are thirty-one of them between here and Qiblai.\n\nThis one was pledged by a priest, who asked us not to string it. He said that people would only be disappointed."},
	{"kind": "look", "id": "creditor", "name": "The Creditor", "say": "Look at the Creditor", "sub": "He has your price in each eye", "p": Vector3(-8.0, 1.6, 0.0), "toward": Vector3(-10.4, 1.95, 0.0), "reach": 2.2, "view": true, "box": [-11.1, 0.0, -1.2, -9.7, 2.84, 1.2],
		"text": "He was made to be hung opposite the balance, so that whoever is in the pan has somebody to look at.\n\nThe coins in his eyes are changed every spring for the new ones. It has been noticed that he looks a little less well each time."},
	{"kind": "look", "id": "veil", "name": "The Purse", "say": "Look at the veil", "sub": "There is somebody behind it, or there is not", "p": Vector3(-4.6, 1.5, 7.0), "toward": Vector3(-4.6, 1.4, 8.1), "reach": 2.2, "view": true, "box": [-7.5, 0.0, 8.0, -1.7, 2.82, 8.2],
		"text": "He speaks for him about money. He sits behind that so that nobody will see it when he is surprised.\n\nHe has been a caravan master, a tax farmer, and a monk of the Beacon. He says that it is all the same work, and that only the hats are different."},
	{"kind": "look", "id": "strong", "name": "The strongroom", "say": "Look at the gate", "sub": "It is open", "p": Vector3(4.6, 1.4, 6.5), "toward": Vector3(4.5, 1.3, 7.5), "reach": 2.0, "view": true, "box": [3.7, 0.0, 7.4, 5.1, 2.62, 8.7],
		"text": "It has no lock. A lock tells a thief where to look, and in this house that would be everybody.\n\nWhoever takes something out of it is not stopped. He has to go past the balance."},
	{"kind": "look", "id": "marks", "name": "Eight marks and one", "say": "Look at the scale", "sub": "The ninth is the middle", "p": Vector3(1.3, 1.6, 1.4), "toward": Vector3(0.0, 2.3, -0.1), "reach": 2.4, "box": [-2.4, 2.0, -0.2, 2.4, 3.3, 0.1],
		"text": "It has eight marks for too little and too much. The ninth is for *just*.\n\nThe needle goes over it every time. I have never seen it stop there."},
	{"kind": "read", "id": "owed", "name": "A ledger on a chain", "say": "Read what is owed", "sub": "For anybody who is waiting", "p": Vector3(-7.35, 1.3, -4.35), "toward": Vector3(-7.35, 1.1, -3.7), "reach": 1.8, "box": [-7.72, 0.98, -3.98, -6.98, 1.30, -3.42], "title": "Owed to us",
		"pages": ["*The Vizier's brother.* Quds, 11,000. He says that it is his brother's.\n\n*The Vizier.* Quds, 11,000. He says that it is his brother's.\n\n*The Abbot of the White Lily at Reed Lake.* One cure.\n\n*A dealer in geese.* He knows.",
			"*The Mint at Gihon.* A quantity of gold, weight disputed.\n\n*Captain of the Third Gate, Strongbow.* Silence, two years, paid in advance and not kept.\n\n*The Sultan.* One elephant. He has not been told."], "note": "It is on a chain so that people will think that it is worth something to them. It is a copy."},
	{"kind": "look", "id": "keys", "name": "Keys", "say": "Look at the keys", "sub": "One hundred and sixteen", "p": Vector3(9.0, 1.4, 3.4), "toward": Vector3(10.2, 1.5, 3.4), "reach": 1.9, "box": [10.0, 1.1, 2.9, 10.2, 2.05, 3.9],
		"text": "People leave us the key and keep the house. It is only fair, since they still have to live there.\n\nNine of them are for doors that we have here. The man who hung them up has forgotten which, and he was the last who would have said."},
]
const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"pan": ["PanA"],
}

const HINTS := {
	"Let a coin go": {"sub": "One qud, round and round", "name": "A brass funnel", "box": [-9.47, -0.05, -9.47, -8.03, 1.36, -8.03]},
	"Step into the pan": {"name": "The great balance", "sub": "It is the only way up for guests", "round": [1.10, 1.2, 0.3]},
	"Set the pans swinging": {"name": "A small balance", "sub": "For small people"},
}
const LIES := [
	["qud", -6.031, 0.979, -7.191, 0.0, "Left in the bowl", 1],
	["qud", 3.120, 0.962, -7.165, 0.0, "", 2],
	["bell", -9.72, 1.262, -3.30, 20.0, "No. 8,388. *It keeps saying so*", 1],
	["beard", -9.70, 1.262, -4.95, -10.0, "No. 8,517. He was not recognised when he came back for it", 1],
	["shoe", -9.74, 0.592, 4.55, 40.0, "No. 9,115. One only. He is going to come for the other", 1],
	["incense", -9.72, 1.942, 3.35, 0.0, "No. 8,871", 1],
	["dice", -9.72, 1.262, 4.75, 15.0, "No. 9,220. Pledged to pay for a loss at dice", 1],
	["glass", 2.509, 0.420, -3.049, 0.0, "Somebody was sitting here", 1],
	["tally", 3.409, 0.960, -7.171, 25.0, "It is nobody's. It has been offered to nine people", 1],
	["quill", 3.491, 0.959, -7.079, 80.0, "It weighs nothing. He has tried it on all three balances", 1],
]
const HOLDS := [
	{"is": "coffer", "id": "s3.eight", "p": Vector3(6.9, 0.0, 9.55), "yaw": 180.0, "name": "A chest with eight locks", "sub": "All of them are open", "says": "It took four men to get it in. It came from a man who trusted nobody, and he was quite right.", "w": 1.1, "d": 0.6, "h": 0.62, "n": 1, "of": "n.iron", "trim": "n.gilt",
		"in": [{"name": "Inside", "sub": "A great deal of room", "with": [["qud", 18], "cup", "weight"]}]},
	{"is": "press", "id": "s3.beacon", "p": Vector3(2.1, 0.0, 9.80), "yaw": 180.0, "name": "A poor box", "sub": "From the door of the Beacon at Erewhon", "says": "*For the thousand poor.* There are four nails in it, a button, and a promise.", "w": 0.8, "d": 0.45, "h": 1.0, "n": 2, "of": "n.lac", "trim": "n.gilt",
		"in": [{"name": "Above", "with": ["letter"]}, {"name": "Below", "with": [["qud", 2]]}]},
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func materials(m: Object) -> void:
	BnMats.variant(m, "f.temple", "f.count", {"slab": Vector2(1.02, 1.02), "rough_mul": 0.15, "vary": 0.22, "joint": 0.007, "spec": 1.0})
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_gold.gdshader")
	for q: Array in [["alb", "metal.gilt.leaf", "albedo"], ["nrm", "metal.steel.hammered", "normal"], ["rgh", "metal.steel.hammered", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	s.set_shader_parameter("tint", Vector3(1.0, 1.06, 0.62))
	s.set_shader_parameter("glow", Vector3(1.0, 0.90, 0.66))
	s.set_shader_parameter("energy", 0.56)
	s.set_shader_parameter("tile", 1.36)
	s.set_shader_parameter("dent", 0.62)
	s.set_shader_parameter("rose", 0.034)
	s.set_shader_parameter("dirt", 0.55)
	BnMats.variant(m, "h.veil", "h.veil3", {"size": Vector2(1.90, 2.16), "tint": Vector3(0.017, 0.0112, 0.0044), "back": 230.0, "sway": 0.05, "gusts": 0.5, "sheen": 1.6, "edge_w": 0.0})
	BnMats.variant(m, "h.veil", "h.veil3n", {"size": Vector2(0.92, 2.16), "tint": Vector3(0.017, 0.0112, 0.0044), "back": 230.0, "sway": 0.09, "gusts": 0.8, "sheen": 1.6, "edge_w": 0.0})
	s.set_shader_parameter("grid", V(G, G))
	s.set_shader_parameter("first", V(-HALF + G * 0.5, -HALF + G * 0.5))
	s.set_shader_parameter("lampy", 21.0 + LOW - DROP + 0.07)
	s.set_shader_parameter("none", Vector4(PIT[0], PIT[1], PIT[2], PIT[3]))
	m.call("add", "gold3", {"mat": s, "cast": false, "gi": Color(0.50, 0.40, 0.16), "emit": Color(1.0, 0.82, 0.48), "e": 0.80})
	BnMats.variant(m, "k.green", "k.green3", {"energy": 1.15, "fall": 2.3})      # (what one sees of the garden from down here)
	Tread.materials(m)
	BnMats.variant(m, "l.gold", "l.gold4", {"gain": 0.42})      # (behind the Creditor: his face is to be the brightest thing in his niche, not the wall)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(60.0, 60.0, 10.6)), Kit.span(Vector3(-60.0, -60.0, 10.6), Vector3(60.0, 60.0, 60.0))]      # (the counting house, and the stair inside its wall)
	z.set_meta("start", [Vector3(9.15, 0.1, -6.6), 62.0])
	_shell(z, k)
	_ceiling(k)
	_landing(z, k)
	_booths(z, k)
	_queue(z, k)
	_funnel(z, k)
	_pledges(k)
	_shrine(z, k)
	_purse(z, k)
	_strong(k)
	_place(z, k)
	_balance(z, k)
	_light(z)


# ------------------------------------------------------------------ the room
static func _shell(z: Node3D, k: Kit) -> void:
	for q: PackedVector2Array in [rect(-HALF - 0.05, -HALF - 0.05, HOLE[0], HALF + 0.05), rect(HOLE[0], -HALF - 0.05, HALF + 0.05, HOLE[1]), rect(HOLE[0], HOLE[3], HALF + 0.05, HALF + 0.05), rect(HOLE[2], HOLE[1], HALF + 0.05, HOLE[3])]:
		k.flat("f.count", q, 0.0)
		k.sol_floor(q, 0.0, 0.45)
	var o := {"at": V(0, 0), "revkey": "n.lac"}
	var y1 := LOW + 0.2
	var d: Dictionary = Way.door(3)
	k.wall("n.lac", V(-HALF, -HALF), V(HALF, -HALF), 0.5, 0.0, y1, [], o)
	k.wall("n.lac", V(HALF, -HALF), V(HALF, HALF), 0.5, 0.0, y1, [], o)
	k.wall("n.lac", V(-HALF, HALF), V(HALF, HALF), 0.5, 0.0, y1, [{"s": float(d["c"]) + HALF, "w": Way.DW + 0.02, "h": Way.DH + 0.01, "nosill": true}], o)
	k.wall("n.lac", V(-HALF, -HALF), V(-HALF, HALF), 0.5, 0.0, y1, [{"s": HALF, "w": 2.3, "h": 2.84, "shut": true, "nosill": true}], o)
	# a plinth, posts and a rail of gilt; what is between them is lacquer and says the gold again
	for q: Array in [[k.at(W(7.75, 0, -HALF)), HALF - 7.75, []], [Transform3D(Basis(Vector3.UP, -PI * 0.5), W(HALF, 0, HOLE[3])), HALF - float(HOLE[3]), []], [Transform3D(Basis(Vector3.UP, PI), W(HALF, 0, HALF)), 2.0 * HALF, [V(18.75, 19.85)]],
			[Transform3D(Basis(Vector3.UP, PI * 0.5), W(-HALF, 0, HALF)), 2.0 * HALF, [V(8.95, 11.45)]]]:
		k.push(q[0])
		var L: float = q[1]
		var runs: Array = [V(0, L)]
		for c: Vector2 in q[2]:
			runs = [V(0, c.x), V(c.y, L)]
		for r: Vector2 in runs:
			if r.y - r.x < 0.1:
				continue
			k.bx("n.bas", r.x, 0.0, 0.0, r.y, 0.18, 0.07, 0.012, "nb")
			k.bx("n.giltb", r.x, LOW - 0.16, 0.0, r.y, LOW - 0.14, 0.055, 0.0, "nb")
			k.bx("n.lac", r.x, LOW - 0.14, 0.0, r.y, LOW - 0.003, 0.09, 0.0, "nb")
			var n := maxi(1, roundi((r.y - r.x) / 1.02))
			for j in n + 1:
				var x := clampf(lerpf(r.x, r.y, j / float(n)), r.x + 0.05, r.y - 0.05)
				k.bx("n.lac", x - 0.05, 0.18, 0.0, x + 0.05, LOW - 0.16, 0.05, 0.0, "nb")
				k.bx("n.giltb", x - 0.009, 0.18, 0.05, x + 0.009, LOW - 0.16, 0.054, 0.0, "nb")      # (a cut edge a centimetre wide is a row of dots from across the room, and reads as a crack)
		k.pop()
	# where feet go: off the paper stair, along the five hatches, down the west side, past the veil, and in by the gap; and where nobody has turned round for years
	Tread.way(k, PackedVector2Array([V(9.15, -6.1), V(8.8, -7.0), V(7.8, -6.1), V(0.0, -5.75), V(-6.6, -5.7), V(-8.15, -3.6), V(-8.15, 3.6), V(-6.6, 5.75), V(-1.0, 5.85), V(3.0, 5.6), V(3.5, 4.1), V(3.5, 1.65)]), 0.0, 1.05)
	for c: Array in [[HALF, HALF, -1.0, -1.0], [-HALF, HALF, 1.0, -1.0], [HALF, float(HOLE[3]) + 0.15, -0.7, 0.7]]:
		Tread.corner(k, V(c[0], c[1]), float(c[2]) * 1.1, float(c[3]) * 1.1, 0.0)


static func _ceiling(k: Kit) -> void:
	var bowl := k.part("bowl3", 0.0)
	bowl.lathe("n.iron2", PackedVector2Array([V(0.0, -0.045), V(0.055, -0.040), V(0.115, -0.010), V(0.135, 0.020), V(0.128, 0.022), V(0.105, 0.0), V(0.0, -0.022)]), 14)
	bowl.lathe("n.gilt", PackedVector2Array([V(0.130, 0.018), V(0.140, 0.022), V(0.130, 0.027)]), 14)
	for j in 3:
		var a := TAU * j / 3.0
		bowl.tube("n.iron", PackedVector3Array([W(cos(a) * 0.13, 0.02, sin(a) * 0.13), W(cos(a) * 0.10, DROP + 0.13, sin(a) * 0.10)]), 0.0035, 4)
	k.shadeless("bowl3")
	var stud := k.part("stud3", 26.0)
	stud.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3.ZERO))
	stud.lathe("n.gilt", PackedVector2Array([V(0.075, 0.0), V(0.070, 0.014), V(0.040, 0.030), V(0.0, 0.052)]), 12)
	stud.pop()
	var hook := k.part("hook3", 0.0)      # (what a lamp hung from)
	hook.tube("n.iron", Kit.bend(PackedVector3Array([W(0, 0.13, 0), W(0, 0.015, 0), W(0.035, -0.02, 0), W(0.055, 0.02, 0)]), 0.02, 3), 0.005, 5)
	hook.lathe("n.iron", PackedVector2Array([V(0.0, 0.118), V(0.035, 0.122), V(0.040, 0.13)]), 8)
	var e := 0.075
	for i in 10:
		for j in 10:
			var x0 := -HALF + G * i
			var z0 := -HALF + G * j
			var c := V(x0 + G * 0.5, z0 + G * 0.5)
			var gone := c.x > float(PIT[0]) and c.x < float(PIT[2]) and c.y > float(PIT[1]) and c.y < float(PIT[3])
			if gone and absf(c.y) < G:
				continue      # (the boards over the balance are plain: _well)
			var y := H if gone else LOW
			var a := rect(x0, z0, x0 + G, z0 + G)
			var b := rect(x0 + e, z0 + e, x0 + G - e, z0 + G - e)
			k.band("n.lac", a, b, y, false)
			for q in 4:
				var p0 := b[q]
				var p1 := b[(q + 1) % 4]
				var n := (c - (p0 + p1) * 0.5).normalized()
				k.quad("n.lac", W(p0.x, y, p0.y), W(p1.x, y, p1.y), W(p1.x, y + 0.13, p1.y), W(p0.x, y + 0.13, p0.y), W(n.x, 0, n.y))
			if gone:      # a square nobody has filled again: boards, a thread of gilt along its edge, a hook
				k.flat("n.plank", b, y + 0.13, false)
				k.band("n.giltb", rect(x0 + e - 0.014, z0 + e - 0.014, x0 + G - e + 0.014, z0 + G - e + 0.014), b, y - 0.003, false)
				k.put("hook3", k.at(W(c.x, y, c.y), i * 1.3 + j))
				continue
			k.flat("gold3", b, y + 0.13, false)
			k.put("bowl3", k.at(W(c.x, LOW - DROP, c.y), i * 1.3 + j))
			k.put(O.flame(k, 0.052, 0.13), k.at(W(c.x, LOW - DROP + 0.004, c.y), i * 2.1 + j * 0.7))
	for i in 9:
		for j in 9:
			var p := V(-HALF + G * (i + 1), -HALF + G * (j + 1))
			if p.x > float(PIT[0]) + 0.1 and p.x < float(PIT[2]) - 0.1 and p.y > float(PIT[1]) + 0.1 and p.y < float(PIT[3]) - 0.1:
				continue
			k.put("stud3", k.at(W(p.x, LOW, p.y)))
	# where it stops, a lip of gilt, and black boards going up from it, with a post at every square that is missing
	var m := rect(PIT[0], PIT[1], PIT[2], PIT[3])
	k.sweep("n.giltb", PackedVector2Array([m[0], m[3], m[2], m[1]]), PackedVector2Array([V(0.0, -0.06), V(0.03, -0.05), V(0.03, 0.03), V(0.0, 0.07), V(-0.05, 0.05), V(-0.05, -0.02), V(0.0, -0.06)]), LOW, {"closed": true})
	for q in 4:
		var p0 := m[q]
		var p1 := m[(q + 1) % 4]
		var L := p0.distance_to(p1)
		_side(k, "n.lac", p0, p1, LOW, H, Vector2.ZERO)
		var n := -((p0 + p1) * 0.5).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), W((p0.x + p1.x) * 0.5, 0, (p0.y + p1.y) * 0.5)))      # (+z into the well)
		var c := roundi(L / G)
		for j in range(1, c):
			var x := -L * 0.5 + G * j
			k.bx("n.lac", x - 0.05, LOW + 0.07, 0.0, x + 0.05, H - 0.12, 0.05, 0.0, "nb")
			k.bx("n.giltb", x - 0.009, LOW + 0.07, 0.05, x + 0.009, H - 0.12, 0.054, 0.0, "nb")
		k.bx("n.lac", -L * 0.5, H - 0.12, 0.0, L * 0.5, H - 0.002, 0.07, 0.0, "nt")
		k.bx("n.giltb", -L * 0.5, H - 0.135, 0.0, L * 0.5, H - 0.12, 0.055, 0.0, "nt")
		k.pop()
	_well(k)


static func _side(k: Kit, key: String, p0: Vector2, p1: Vector2, y0: float, y1: float, to: Vector2) -> void:      # an upright strip from p0 to p1 that looks toward `to`
	var d := (p1 - p0).normalized()
	var n := V(-d.y, d.x)
	if n.dot(to - p0) < 0.0:
		n = -n
	k.quad(key, W(p0.x, y0, p0.y), W(p1.x, y0, p1.y), W(p1.x, y1, p1.y), W(p0.x, y1, p0.y), W(n.x, 0, n.y))


## THE WAY OUT, seen from below: plain boards; in them, right over the pan that waits, a clean rectangle with a lamp's length of the garden's green behind its lip; a step
## higher a black ring, and in the ring the hole itself. The slot for the beam and the other pan's hole are black: nothing up there is green that is not the way
static func _well(k: Kit) -> void:
	var a: float = PANH[0]
	var b: float = PANH[1]
	var w: float = PANH[2]
	var x0: float = PIT[0]
	var x1: float = PIT[2]
	var wx0: float = WELL[0]
	var wz0: float = WELL[1]
	var wx1: float = WELL[2]
	var wz1: float = WELL[3]
	var c := 0.20      # (how deep the lamps stand behind the lip)
	for q: PackedVector2Array in [rect(x0, -G, -b, G), rect(-b, -G, -a, -w), rect(-b, w, -a, G), rect(-a, -G, wx0, -SLOT), rect(-a, SLOT, wx0, G), rect(wx0, -G, wx1, wz0), rect(wx0, wz1, wx1, G), rect(wx1, -G, x1, G)]:
		k.flat("n.lac", q, H, false)
	var cx := (a + b) * 0.5
	var mid := V(cx, 0.0)
	# the ring, washed by what is behind the lip
	for q: PackedVector2Array in [rect(wx0 - c, wz0 - c, a, -SLOT), rect(wx0 - c, SLOT, a, wz1 + c), rect(a, wz0 - c, b, -w), rect(a, w, b, wz1 + c), rect(b, wz0 - c, wx1 + c, wz1 + c)]:
		k.flat("n.lac", q, RING, false)
	var o := rect(wx0 - c, wz0 - c, wx1 + c, wz1 + c)
	var far := rect(a - 0.06, -w - 0.06, b + 0.06, w + 0.06)
	for q in 4:
		var p0 := o[q]
		var p1 := o[(q + 1) % 4]
		var f0 := far[q]
		var f1 := far[(q + 1) % 4]
		var n := (mid - (p0 + p1) * 0.5).normalized()
		n = V(signf(n.x), 0.0) if absf(p0.x - p1.x) < 0.01 else V(0.0, signf(n.y))
		var N := W(n.x, 0, n.y)
		if q == 3:      # (its west side has the slot through it)
			for s: float in [-1.0, 1.0]:
				var e0 := V(p0.x, s * (SLOT + 0.004))
				var e1 := V(p0.x, s * absf(p0.y))
				var g0 := V(f0.x, s * (SLOT + 0.004))
				var g1 := V(f0.x, s * absf(f0.y))
				k.panel("k.green3", W(e0.x, H + 0.03, e0.y), W(e1.x, H + 0.03, e1.y), W(e1.x, RING, e1.y), W(e0.x, RING, e0.y), N)
				k.panel("k.green3", W(e0.x, RING - 0.003, e0.y), W(e1.x, RING - 0.003, e1.y), W(g1.x, RING - 0.003, g1.y), W(g0.x, RING - 0.003, g0.y), Vector3.DOWN)
			continue
		k.panel("k.green3", W(p0.x, H + 0.03, p0.y), W(p1.x, H + 0.03, p1.y), W(p1.x, RING, p1.y), W(p0.x, RING, p0.y), N)
		k.panel("k.green3", W(p0.x, RING - 0.003, p0.y), W(p1.x, RING - 0.003, p1.y), W(f1.x, RING - 0.003, f1.y), W(f0.x, RING - 0.003, f0.y), Vector3.DOWN)
	# the lip
	for q: Array in [[wx0 - 0.03, wz0 - 0.03, wx1 + 0.03, wz0], [wx0 - 0.03, wz1, wx1 + 0.03, wz1 + 0.03], [wx1, wz0, wx1 + 0.03, wz1], [wx0 - 0.03, wz0, wx0, -SLOT], [wx0 - 0.03, SLOT, wx0, wz1]]:
		k.bx("n.giltb", q[0], H - 0.045, q[1], q[2], H + 0.075, q[3], 0.0, "")
	for q: PackedVector2Array in [rect(wx0 - c, wz0 - c, wx1 + c, wz0), rect(wx0 - c, wz1, wx1 + c, wz1 + c), rect(wx1, wz0, wx1 + c, wz1), rect(wx0 - c, wz0, wx0, -SLOT), rect(wx0 - c, SLOT, wx0, wz1)]:
		k.flat("n.lac", q, H + 0.028)
	# the hole's own sides, the slot's, the other hole's: black, an edge of gilt below
	for q: Array in [[a, -SLOT, a, -w], [a, -w, b, -w], [b, -w, b, w], [b, w, a, w], [a, w, a, SLOT]]:
		_side(k, "n.lac", V(q[0], q[1]), V(q[2], q[3]), RING, TOP, V(cx, 0))
	for s: float in [-1.0, 1.0]:
		_side(k, "n.lac", V(wx0 - c, s * SLOT), V(a, s * SLOT), RING, TOP, V(0, 0))
		_side(k, "n.lac", V(wx0 - c, s * SLOT), V(wx0, s * SLOT), H, H + 0.03, V(0, 0))
		_side(k, "n.lac", V(-a, s * SLOT), V(wx0 - c, s * SLOT), H, TOP, V(0, 0))
	for q: Array in [[-a, -SLOT, -a, -w], [-a, -w, -b, -w], [-b, -w, -b, w], [-b, w, -a, w], [-a, w, -a, SLOT]]:
		_side(k, "n.lac", V(q[0], q[1]), V(q[2], q[3]), H, TOP, V(-cx, 0))
	k.tube("n.giltb", PackedVector3Array([W(a, RING, -SLOT), W(a, RING, -w), W(b, RING, -w), W(b, RING, w), W(a, RING, w), W(a, RING, SLOT)]), 0.012, 6)
	k.tube("n.giltb", PackedVector3Array([W(wx0 - 0.03, H, -SLOT), W(-a, H, -SLOT), W(-a, H, -w), W(-b, H, -w), W(-b, H, w), W(-a, H, w), W(-a, H, SLOT), W(wx0 - 0.03, H, SLOT)]), 0.012, 6)


## what is left of a rectangle round the balance's slot and its two holes: the floor of the storey above (bn_z_s4.gd)
static func around(r: PackedVector2Array) -> Array:
	var a: float = PANH[0]
	var b: float = PANH[1]
	var w: float = PANH[2]
	var x0 := r[0].x
	var z0 := r[0].y
	var x1 := r[2].x
	var z1 := r[2].y
	return [rect(x0, z0, -b, z1), rect(b, z0, x1, z1), rect(-b, z0, -a, -w), rect(-b, w, -a, z1), rect(a, z0, b, -w), rect(a, w, b, z1), rect(-a, z0, a, -SLOT), rect(-a, SLOT, a, z1)]


## iron bars from a to b, h high. doors: [from, to] along it with nothing in them; hatch: [from, to, y0, y1]
static func _bars(k: Kit, a: Vector2, b: Vector2, h: float, o := {}) -> void:
	var nm := "bar3_%d" % roundi(h * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.tube("n.iron", PackedVector3Array([W(0, 0.04, 0), W(0, h + 0.03, 0)]), 0.0115, 6)
		p.push(p.at(W(0, h + 0.02, 0)))
		p.lathe("n.gilt", PackedVector2Array([V(0.010, 0.0), V(0.020, 0.018), V(0.011, 0.040), V(0.0, 0.10)]), 6)
		p.pop()
	var L := a.distance_to(b)
	var u := (b - a) / L
	k.push(Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), W(a.x, 0, a.y)))
	var doors: Array = o.get("doors", [])
	var hatch: Array = o.get("hatch", [])
	var n := maxi(1, roundi(L / 0.145))
	for j in range(1, n):
		var x := L * j / n
		var no := false
		for q: Vector2 in doors:
			no = no or x > q.x - 0.05 and x < q.y + 0.05
		if no:
			continue
		var cut: Array = []
		for q: Array in hatch:
			if x > float(q[0]) and x < float(q[1]):
				cut = q
		if cut.is_empty():
			k.put(nm, k.at(W(x, 0, 0)))
		else:
			k.tube("n.iron", PackedVector3Array([W(x, 0.04, 0), W(x, float(cut[2]), 0)]), 0.0115, 6)
			k.tube("n.iron", PackedVector3Array([W(x, float(cut[3]), 0), W(x, h, 0)]), 0.0115, 6)
	for q: Array in hatch:
		k.bx("n.iron", float(q[0]) - 0.02, float(q[2]) - 0.03, -0.022, float(q[1]) + 0.02, float(q[2]), 0.022, 0.004)
		k.bx("n.iron", float(q[0]) - 0.02, float(q[3]), -0.022, float(q[1]) + 0.02, float(q[3]) + 0.03, 0.022, 0.004)
	var runs: Array = [V(0, L)]
	for q: Vector2 in doors:
		var next: Array = []
		for r: Vector2 in runs:
			if q.x > r.x + 0.02:
				next.append(V(r.x, q.x))
			if q.y < r.y - 0.02:
				next.append(V(q.y, r.y))
		runs = next
	for r: Vector2 in runs:
		for y: float in ([0.03, 1.60, h - 0.10] if h > 2.0 else [0.03, h - 0.10]):
			k.bx("n.iron", r.x, y, -0.017, r.y, y + 0.042, 0.017, 0.004, "ew")
		var posts: Array = [r.x, r.y]
		if h < 2.0:      # (those one looks over: a gilt line on their rail, and a post to every square)
			k.bx("n.giltb", r.x, h - 0.056, -0.020, r.y, h - 0.044, 0.020, 0.0, "ew")
			var m := roundi((r.y - r.x) / G)
			for j in range(1, m):
				posts.append(lerpf(r.x, r.y, j / float(m)))
		for x: float in posts:
			k.bx("n.iron", x - 0.032, 0.0, -0.032, x + 0.032, h + 0.04, 0.032, 0.006, "b")
			k.ball("n.gilt", W(x, h + 0.085, 0), 0.048, 10)
		k.sol_box(r.x, 0.0, -0.035, r.y, maxf(h, 1.14), 0.035)
	k.pop()


## the house's sign in this storey: six coins, and the sixth is black (its middle at the origin, on z 0, looking to +z)
static func _six(k: Kit, r: float) -> void:
	k.bx("n.lac", -r * 7.6, -r * 1.7, 0.0, r * 7.6, r * 1.7, r * 0.28, r * 0.10)
	k.bx("n.giltb", -r * 7.3, -r * 1.45, r * 0.28, r * 7.3, -r * 1.36, r * 0.32, 0.0, "n")
	k.bx("n.giltb", -r * 7.3, r * 1.36, r * 0.28, r * 7.3, r * 1.45, r * 0.32, 0.0, "n")
	for j in 6:
		var c := W((j - 2.5) * r * 2.4, 0, r * 0.28)
		var key := "n.gilt" if j < 5 else "n.iron2"
		k.lathe_z(key, c, r, r * 0.14, 24)
		k.lathe_z("n.lac", c + W(0, 0, r * 0.14), r * 0.80, r * 0.008, 24)
		k.lathe_z(key, c + W(0, 0, r * 0.148), r * 0.74, r * 0.05, 24)
		k.bx("n.lac", c.x - r * 0.20, -r * 0.20, c.z + r * 0.19, c.x + r * 0.20, r * 0.20, c.z + r * 0.205, 0.0, "nsewtb".replace("s", ""))


# ------------------------------------------------------------------ the head of the paper stair
static func _landing(z: Node3D, k: Kit) -> void:
	var x0: float = HOLE[0]
	O.rail(k, V(x0 - 0.04, float(HOLE[3]) + 0.04), V(x0 - 0.04, float(HOLE[1]) + 0.04), 0.0, {"h": 1.02, "bay": 1.3})
	O.rail(k, V(HALF, float(HOLE[3]) + 0.04), V(x0 - 0.04, float(HOLE[3]) + 0.04), 0.0, {"h": 1.02, "bay": 1.0, "no_first": true, "no_last": true})
	k.push(k.at(W(8.95, 1.95, -HALF + 0.05)))
	_six(k, 0.105)
	k.pop()
	var m: RefCounted = z.get("mats")
	k.panel(BnMats.sign(m, "counting", V(1.30, 0.34), "wood"), W(8.30, 2.42, -HALF + 0.075), W(9.60, 2.42, -HALF + 0.075), W(9.60, 2.76, -HALF + 0.075), W(8.30, 2.76, -HALF + 0.075), Vector3.BACK)
	k.bx("n.lac", 8.22, 2.36, -HALF, 9.68, 2.82, -HALF + 0.07, 0.012, "n")
	# below it a chest to sit on, and somebody's hat
	k.push(k.at(W(8.95, 0, -HALF + 0.36)))
	k.sb("n.lac", -0.80, 0.0, -0.24, 0.80, 0.42, 0.24, 0.014, "b")
	k.bx("n.giltb", -0.805, 0.34, -0.245, 0.805, 0.352, 0.245, 0.0, "tbn")
	P.cushion(k, 1.5, 0.10, "c.gold")
	k.pop()
	# the short way
	_bars(k, V(6.12, -2.04), V(8.18, -2.04), TALL)
	k.push(k.at(W(7.15, 1.35, -2.075), PI))
	_six(k, 0.045)
	k.pop()


# ------------------------------------------------------------------ the five cages
static func _roll(k: Kit, v: int) -> String:      # a hole with rolled accounts in it, 0.40 wide and 0.34 high
	var nm := "rolls3_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n: int = [7, 5, 6, 3][v]
	for j in n:
		var r := 0.040 + 0.012 * P.h1(j, v)
		var x := -0.145 + 0.092 * (j % 4) + 0.046 * (j / 4)
		var y := 0.046 + 0.078 * (j / 4)
		var zz := 0.24 + 0.05 * P.h1(j + 9, v)
		p.lathe_z("n.pale" if (j + v) % 5 else "c.sack", W(x, y, 0.0), r, zz, 9)
		p.lathe_z("n.lac", W(x, y, zz), r * 0.42, 0.0015, 7)
		if (j + v) % 3 == 0:
			p.bx("c.gold", x - 0.012, y - r - 0.05, zz - 0.010, x + 0.012, y - r + 0.02, zz + 0.002, 0.0, "tb")
	return nm


static func _booths(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	for j in 6:      # what stands between them: boards to the hip, iron over it
		var x := -7.65 + 3.06 * j
		k.sb("n.lac", x - 0.03, 0.0, -HALF, x + 0.03, 1.10, -7.22, 0.008, "b")
		_bars(k, V(x, -HALF + 0.1), V(x, -7.2), TALL)
	# the last of them is the first thing one sees up here, from two metres: three fields, a gilt bead, a rail polished by everybody who has waited, and what one is told while one does
	k.push(k.at(W(7.68, 0, -HALF), PI * 0.5))      # (its own x runs to the north wall: 0 at the wall, -2.98 at the front)
	k.bx("n.bas", -2.98, 0.0, 0.0, -0.02, 0.14, 0.035, 0.010, "nb")
	k.bx("n.lac", -2.98, 1.02, 0.0, -0.02, 1.10, 0.050, 0.012, "n")
	k.bx("n.giltb", -2.98, 0.985, 0.0, -0.02, 1.003, 0.030, 0.0, "n")
	for c in 3:
		var x0 := -2.92 + 0.975 * c
		k.bx("n.lac", x0, 0.21, 0.0, x0 + 0.90, 0.93, 0.020, 0.014, "n")
		for q: Array in [[x0 + 0.075, 0.275, x0 + 0.825, 0.283], [x0 + 0.075, 0.857, x0 + 0.825, 0.865], [x0 + 0.075, 0.283, x0 + 0.083, 0.857], [x0 + 0.817, 0.283, x0 + 0.825, 0.857]]:
			k.bx("n.giltb", q[0], q[1], 0.018, q[2], q[3], 0.026, 0.0, "n")
	var up_ := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))      # (a page is laid flat, its foot to -z: this hangs it on a wall)
	_paper(k, m, "wait3a", 0.30, 0.42, Transform3D(Basis(Vector3.BACK, 0.03) * up_, W(-2.42, 0.59, 0.024)), 9, 0.31)
	_paper(k, m, "wait3b", 0.26, 0.36, Transform3D(Basis(Vector3.BACK, -0.05) * up_, W(-2.10, 0.55, 0.026)), 7, 0.57)
	_paper(k, m, "wait3c", 0.30, 0.42, Transform3D(Basis(Vector3.BACK, -0.02) * up_, W(-0.53, 0.58, 0.024)), 10, 0.83)
	k.pop()
	for j in 5:
		var cx := -6.12 + 3.06 * j
		_bars(k, V(cx - 1.53, -7.2), V(cx + 1.53, -7.2), TALL, {"hatch": [[1.53 - 0.36, 1.53 + 0.36, 0.98, 1.42]]})
		k.push(k.at(W(cx, 0, -HALF)))      # (his back wall at z 0; +z is where the public stands)
		k.bx("n.lac", -1.49, 0.0, 0.0, 1.49, 0.26, 2.72, 0.012, "b")
		k.sol_box(-1.49, 0.0, 0.0, 1.49, 0.26, 2.72)
		k.flat("n.felt", rect(-1.40, 0.45, 1.40, 2.60), 0.2615)
		# the sill under the hatch, with a bowl let into it; and over the hatch the sign
		k.sb("n.lac", -0.46, 0.92, 2.74, 0.46, 0.96, 3.20, 0.010)
		k.bx("n.giltb", -0.462, 0.932, 3.198, 0.462, 0.946, 3.204, 0.0, "n")
		for s: float in [-0.38, 0.38]:
			k.tube("n.iron", PackedVector3Array([W(s, 0.92, 3.12), W(s, 0.62, 3.0)]), 0.014, 6)
		k.lathe_at("n.brz", V(0.0, 3.03), PackedVector2Array([V(0.115, 0.963), V(0.125, 0.972), V(0.115, 0.975), V(0.07, 0.962), V(0.0, 0.960)]), 18)
		k.push(k.at(W(0, 1.60, 3.03)))
		_six(k, 0.045)
		k.pop()
		# the wall behind him: accounts, rolled, up to the gold
		k.bx("n.lac", -1.40, 0.92, 0.0, 1.40, 1.0, 0.34, 0.010, "n")
		if j != 3:
			for c in 7:
				for r in 5:
					var x := -1.20 + 0.40 * c
					var y := 1.0 + 0.35 * r
					if P.h1(c * 7 + r * 31, j) < 0.86:
						k.put(_roll(k, int(P.h1(c * 5 + r * 3, j + 4) * 4.0)), k.at(W(x, y + 0.012, 0.0)))
			for c in 8:
				k.bx("n.lac", -1.40 + 0.40 * c - 0.012, 1.0, 0.0, -1.40 + 0.40 * c + 0.012, 2.75, 0.32, 0.0, "nb")
			for r in 6:
				k.bx("n.lac", -1.40, 1.0 + 0.35 * r - 0.010, 0.0, 1.40, 1.0 + 0.35 * r + 0.010, 0.318, 0.0, "n")
		else:
			k.push(k.at(W(0, 1.02, 0.02)))
			R.tallies(k, 2.5, 1.72)
			k.pop()
		# his place: a seat and a low desk
		k.put(P.seat(k, "c.black"), k.at(W(0, 0.262, 0.95)))
		k.put(P.lowtable(k, 1.70, 0.62, 0.36, "n.lac"), k.at(W(0, 0.262, 1.85)))
		k.sol_box(-0.85, 0.26, 1.54, 0.85, 0.64, 2.16)
		k.push(k.at(W(0, 0.624, 1.85)))      # (his desk's top; he looks to +z)
		_desk(k, m, j)
		k.pop()
		k.pop()


static func _coin(k: Kit, key: String, p: Vector3, r := 0.0165, seg := 10) -> void:
	k.push(k.at(p))
	k.lathe(key, PackedVector2Array([V(r, 0.0), V(r, 0.0028), V(0.0, 0.0030)]), seg)
	k.pop()


static func _pile(k: Kit, key: String, x: float, zz: float, n: int, r := 0.0165) -> void:      # a stack, not quite straight
	var pts := PackedVector2Array([V(r, 0.0), V(r, 0.0030 * n), V(0.0, 0.0030 * n + 0.0004)])
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.02 * sin(x * 91.0)) * Basis(Vector3.BACK, 0.02 * sin(zz * 73.0)), W(x, 0.0, zz)))
	k.lathe(key, pts, 11)
	k.pop()


static func _paper(k: Kit, m: RefCounted, name: String, w: float, h: float, at: Transform3D, lines: int, sd: float, o := {}) -> void:
	k.push(at)
	k.panel(BnMats.page(m, name, V(w, h), lines, sd, o), W(w * 0.5, 0, -h * 0.5), W(-w * 0.5, 0, -h * 0.5), W(-w * 0.5, 0, h * 0.5), W(w * 0.5, 0, h * 0.5), Vector3.UP)      # (its foot to -z, where he sits)
	k.pop()


static func _desk(k: Kit, m: RefCounted, j: int) -> void:
	# a book and a pen everybody has
	k.push(k.at(W(-0.58, 0.004, -0.04), PI + 0.12))
	R.open_book(k, 0.40, 0.27, BnMats.page(m, "acc_l%d" % j, V(0.20, 0.27), 12, 600.0 + j, {}), BnMats.page(m, "acc_r%d" % j, V(0.20, 0.27), 7 + j, 610.0 + j, {}), "l.gold", 0.022)
	k.pop()
	k.tube("n.bone", PackedVector3Array([W(-0.34, 0.045, -0.16), W(-0.22, 0.004, -0.02)]), 0.003, 5)
	match j:
		0:      # clipped: files, a feather, a saucer of dust, a pair of scales no bigger than a hand
			for e in 5:
				k.push(k.at(W(-0.10 + 0.03 * e, 0.004, 0.12), 0.1 * sin(e * 2.0)))
				k.bx("n.iron", -0.004, 0.0, -0.10, 0.004, 0.004, 0.03, 0.0)
				k.bx("n.pale", -0.007, 0.0, 0.03, 0.007, 0.010, 0.10, 0.003)
				k.pop()
			k.lathe_at("n.brz", V(0.16, 0.0), PackedVector2Array([V(0.0, 0.002), V(0.05, 0.004), V(0.066, 0.016), V(0.060, 0.016), V(0.045, 0.008), V(0.0, 0.007)]), 16)
			k.lathe_at("n.gilt", V(0.16, 0.0), PackedVector2Array([V(0.036, 0.008), V(0.016, 0.018), V(0.0, 0.022)]), 12)
			k.tube("n.bone", PackedVector3Array([W(0.24, 0.006, -0.10), W(0.36, 0.010, 0.10)]), 0.0025, 5)
			k.bx("c.wool", 0.29, 0.006, 0.0, 0.345, 0.009, 0.14, 0.0)
			for e in 40:
				_coin(k, "n.gilt", W(0.46 + 0.10 * P.h1(e, 3), 0.002 + 0.0024 * (e / 6), -0.12 + 0.24 * P.h1(e, 4)), 0.0145)
			for e in 6:
				_pile(k, "n.gilt", 0.64 + 0.045 * (e % 3), -0.10 + 0.06 * (e / 3), 8 + e, 0.0145)
		1:      # seven kinds, in a tray with seven places
			k.bx("n.lac", -0.16, 0.0, -0.20, 0.76, 0.010, 0.20, 0.0, "b")
			for e in 8:
				k.bx("n.lac", -0.16 + 0.1314 * e - 0.004, 0.010, -0.20, -0.16 + 0.1314 * e + 0.004, 0.034, 0.20, 0.0, "b")
			for s: float in [-0.20, 0.194]:
				k.bx("n.lac", -0.16, 0.010, s, 0.76, 0.034, s + 0.006, 0.0, "b")
			for e in 7:
				var x := -0.094 + 0.1314 * e
				for q in 22:
					var p := W(x + 0.09 * (P.h1(q, e) - 0.5), 0.012 + 0.0022 * (q / 5), 0.34 * (P.h1(q, e + 20) - 0.5))
					match e:
						0, 4:
							k.push(k.at(p, P.h1(q, 5) * 3.0))
							k.bx("n.iron" if e == 0 else "n.brz", -0.015, 0.0, -0.015, 0.015, 0.004, 0.015, 0.001, "b")
							k.pop()
						1:
							k.ball("n.bone", p + W(0, 0.005, 0), 0.011, 7, 0.7)
						2:
							k.push(k.at(p, P.h1(q, 6) * 3.0))
							k.bx("n.blade2", -0.034, 0.0, -0.006, 0.034, 0.006, 0.006, 0.002, "b")
							k.pop()
						3:
							_coin(k, "n.brz", p, 0.019, 9)
						5:
							_coin(k, "n.blade2", p, 0.012, 8)
						_:
							_coin(k, "n.ox", p, 0.015, 6)
		2:      # the heap, a board with grooves, and strings of eight
			k.put(P.coins(k, 0.30, 0.13), k.at(W(0.44, 0.0, 0.02)))
			k.put(P.coins(k, 0.16, 0.06), k.at(W(0.10, 0.0, 0.14), 1.2))
			for e in 9:
				k.tube("n.rope", PackedVector3Array([W(-0.16 + 0.035 * e, 0.012, -0.24), W(-0.16 + 0.035 * e, 0.012, 0.0)]), 0.002, 4)
				for q in (8 if e < 8 else 3):
					k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(-0.16 + 0.035 * e, 0.0165, -0.22 + 0.026 * q)))
					k.lathe("n.gilt", PackedVector2Array([V(0.0, 0.0), V(0.0165, 0.0), V(0.0165, 0.003), V(0.0, 0.003)]), 10)
					k.pop()
		3:      # sticks, and the knife that splits them
			for e in 26:
				k.push(k.at(W(0.0 + 0.028 * (e % 13), 0.002 + 0.012 * (e / 13), 0.02 + 0.02 * sin(e * 1.7)), 0.05 * sin(e * 2.3)))
				k.bx("n.tar", -0.011, 0.0, -0.085, 0.011, 0.010, 0.085, 0.002, "b")
				k.pop()
			k.push(k.at(W(0.55, 0.0, 0.0), 0.5))
			k.bx("n.blade2", -0.11, 0.004, -0.012, 0.05, 0.007, 0.012, 0.0)
			k.bx("n.beam", 0.05, 0.0, -0.014, 0.17, 0.016, 0.014, 0.004)
			k.pop()
			k.bx("n.beam", 0.45, 0.0, 0.12, 0.72, 0.05, 0.22, 0.006, "b")
		4:      # wages
			for e in 26:
				var a := 0.017 * sin(e * 5.0)
				k.push(k.at(W(-0.10 + 0.12 * (e % 7) + a, 0.0, -0.19 + 0.115 * (e / 7)), e * 1.1))
				k.lathe("c.sack" if e % 9 != 4 else "c.black", PackedVector2Array([V(0.0, 0.0), V(0.036, 0.0), V(0.044, 0.022), V(0.034, 0.052), V(0.012, 0.066), V(0.018, 0.080), V(0.022, 0.092), V(0.0, 0.084)]), 9)
				k.tube("c.gold", PackedVector3Array([W(0.012, 0.066, 0.0), W(0.040, 0.050, 0.010), W(0.052, 0.020, 0.012)]), 0.0022, 4)
				k.pop()


# ------------------------------------------------------------------ those who wait
static func _queue(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	# the bench: a plank with eight hollows and a ninth place
	k.sb("n.beam", -4.3, 0.36, -3.34, 2.6, 0.42, -2.76, 0.012)
	for x: float in [-4.0, -1.8, 0.4, 2.3]:
		k.bx("n.beam", x - 0.05, 0.0, -3.26, x + 0.05, 0.36, -2.84, 0.010, "b")
	for j in 8:
		k.push(k.at(W(-3.88 + 0.72 * j, 0.4205, -3.05)))
		k.lathe("n.pale", PackedVector2Array([V(0.19, 0.0), V(0.0, 0.0006)]), 18)
		k.pop()
	# a ledger on a chain
	k.push(k.at(W(-7.35, 0, -3.70), PI))
	var top := R.lectern(k, 0.62, 0.46)
	k.push(top)
	R.open_book(k, 0.52, 0.35, BnMats.page(m, "owed_l", V(0.26, 0.35), 13, 631.0, {}), BnMats.page(m, "owed_r", V(0.26, 0.35), 13, 632.0, {}), "l.gold")
	k.pop()
	k.tube("n.iron", PackedVector3Array([top * W(0.26, 0.0, 0.0), W(0.40, 0.55, 0.05), W(0.30, 0.06, 0.10)]), 0.006, 5)
	k.pop()
	# what came in this morning and has not been written down: sacks, tea bricks, a saddle; with a steelyard on a tripod to weigh it
	for q: Array in [[4.0, -3.0, 0.2, 0.0], [4.62, -3.05, -0.3, 0.0], [5.24, -2.95, 0.1, 0.0], [4.3, -3.02, 0.05, 0.30], [4.95, -3.0, -0.15, 0.30], [4.62, -3.62, 1.2, 0.0]]:
		k.put(P.sack(k, int(P.h1(int(float(q[0]) * 100.0), 5) * 2.99)), k.at(W(q[0], float(q[3]) * 0.80, q[1]), float(q[2]) + PI * 0.5 + (PI if float(q[3]) > 0.1 else 0.0)))
	k.put(P.sack(k, 3), k.at(W(3.52, 0.0, -3.42), 0.4))
	k.sol_box(3.66, 0.0, -3.9, 5.6, 0.6, -2.7)
	k.sol_cyl(W(3.52, 0.0, -3.42), 0.22, 0.6)
	k.push(k.at(W(5.45, 0, -4.05), 0.4))
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		k.tube("n.beam", PackedVector3Array([W(cos(a) * 0.62, 0.0, sin(a) * 0.62), W(0, 2.05, 0)]), 0.022, 7, true)
	k.tube("n.iron", PackedVector3Array([W(0, 2.02, 0), W(0, 1.72, 0)]), 0.008, 5)
	k.push(Transform3D(Basis(Vector3.BACK, 0.10), W(0, 1.70, 0)))
	k.tube("n.iron", PackedVector3Array([W(-0.26, 0, 0), W(0.92, 0, 0)]), 0.012, 7, true)
	k.pop()
	k.tube("n.iron", PackedVector3Array([W(0.60, 1.75, 0), W(0.60, 1.62, 0)]), 0.004, 4)
	k.lathe_at("n.iron2", V(0.60, 0.0), PackedVector2Array([V(0.0, 1.44), V(0.05, 1.45), V(0.062, 1.50), V(0.040, 1.58), V(0.012, 1.60), V(0.0, 1.63)]), 12)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("n.iron", PackedVector3Array([W(-0.25, 1.67, 0), W(-0.25 + cos(a) * 0.24, 0.95, sin(a) * 0.24)]), 0.0035, 4)
	k.lathe_at("n.iron2", V(-0.25, 0.0), PackedVector2Array([V(0.0, 0.925), V(0.20, 0.93), V(0.26, 0.96), V(0.255, 0.968), V(0.19, 0.942), V(0.0, 0.938)]), 20)
	k.sol_cyl(Vector3.ZERO, 0.45, 2.0)
	k.pop()


# ------------------------------------------------------------------ a coin that takes its time
static func _funnel(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var c := W(-8.75, 0, -8.75)
	var deep := func(r: float) -> float: return 1.02 - 0.030 / maxf(r, 0.055)      # (the brass, by how far out)
	k.push(k.at(c))
	k.prism("n.lac", PackedVector2Array([V(-0.42, -0.42), V(0.42, -0.42), V(0.42, 0.42), V(-0.42, 0.42)]), 0.0, 0.12, {})
	k.lathe("n.lac", PackedVector2Array([V(0.30, 0.12), V(0.26, 0.20), V(0.20, 0.36), V(0.24, 0.62), V(0.50, 0.88), V(0.66, 0.96), V(0.67, 1.03), V(0.645, 1.045), V(0.62, 1.03), V(0.621, 0.972)]), 28)
	k.lathe("n.gilt", PackedVector2Array([V(0.672, 0.985), V(0.680, 0.995), V(0.672, 1.005)]), 28)
	var prof := PackedVector2Array()
	for j in 19:
		var r := lerpf(0.622, 0.055, pow(j / 18.0, 0.7))
		prof.append(V(r, deep.call(r)))
	k.lathe("n.gilt", prof, 40)
	k.lathe("n.lac", PackedVector2Array([V(0.056, 0.476), V(0.0, 0.476)]), 14)
	# the little gate it is let go from
	k.bx("n.iron", 0.56, 1.03, -0.03, 0.66, 1.10, 0.03, 0.004, "b")
	k.sol_cyl(Vector3.ZERO, 0.62, 1.0)
	k.pop()
	var q := Kit.new()
	q.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
	q.lathe("n.gilt", PackedVector2Array([V(0.0, -0.0016), V(0.0175, -0.0016), V(0.0175, 0.0016), V(0.0, 0.0016)]), 16)
	q.pop()
	var coin: Node3D = z.call("mover", "Coin", q, k.at(c))
	coin.visible = false
	var st := {"t": -1.0, "a": 0.0, "n": 0, "s": 0.0}
	var secs := 11.0
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t := float(st["t"]) / secs
		if t >= 1.0:
			st["t"] = -1.0
			coin.visible = false
			host.call("sound", "coin", z.transform * (c + W(0, 0.5, 0)), 0.8)
			st["n"] = int(st["n"]) + 1
			host.call("toast", "Down", ["All five of them had stopped to listen. Now all five have lost their place.", "“Eleven,” says somebody. “It was nine last time.” There is a bet on this as well.", "It has gone to where the others go. That is under the Purse's bed, in a jar."][mini(int(st["n"]) - 1, 2)], 5.0)
			return
		var r := lerpf(0.585, 0.058, t * (0.55 + 0.45 * t))
		var w := 2.6 * pow(0.585 / r, 1.15)
		st["a"] = float(st["a"]) + w * dt
		var a: float = st["a"]
		var out := W(cos(a), 0, -sin(a))
		var fwd := W(-sin(a), 0, -cos(a))
		var up := (Vector3.UP * 0.85 - out * minf(0.9, w * 0.05)).normalized()
		var x := up.cross(fwd).normalized()
		coin.transform = Transform3D(Basis(x, x.cross(fwd) * -1.0, fwd).orthonormalized() * Basis(Vector3.RIGHT, float(st["t"]) * 22.0), c + out * r + W(0, float(deep.call(r)), 0) + up * 0.0175)
		st["s"] = float(st["s"]) - dt
		if float(st["s"]) <= 0.0:
			st["s"] = TAU / w
			host.call("sound", "tick", z.transform * c, 0.25))
	z.call("use", c + W(0.45, 1.05, 0.45), "Let a coin go", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return true
		if not bool(host.call("carries", "qud")):
			host.call("toast", "No coin", "You have not got one. It has been noticed.", 4.0)
			return true
		host.call("hand_over", "qud")
		st["t"] = 0.0
		st["a"] = 0.0
		coin.visible = true
		return true, {"kind": "use", "reach": 1.9})


# ------------------------------------------------------------------ what people have left here
static func _pledges(k: Kit) -> void:
	for q: Array in [[-1.55, 5.0, 4], [5.65, 4.1, 3]]:      # [its south end, how long, bays]
		k.push(k.at(W(-HALF, 0, q[0]), PI * 0.5))      # (+z into the room; x runs north from its south end)
		var L: float = q[1]
		var n: int = q[2]
		for j in n + 1:
			var x := L * j / n
			k.bx("n.lac", x - 0.025, 0.0, 0.0, x + 0.025, 2.62, 0.66, 0.006, "nb")
		for y: float in [0.55, 1.22, 1.90, 2.58]:
			k.bx("n.lac", 0.0, y, 0.0, L, y + 0.04, 0.68, 0.006, "n")
			k.bx("n.giltb", 0.0, y + 0.012, 0.68, L, y + 0.022, 0.683, 0.0, "n")
		for e: Array in [[-0.025, -0.029], [L + 0.025, L + 0.029]]:      # (its two ends are seen as well: a field of black with a thread round it, not a gap in the wall)
			for t: Array in [[0.05, 0.06, 0.062, 2.52], [0.598, 0.06, 0.610, 2.52], [0.062, 0.06, 0.598, 0.072], [0.062, 2.508, 0.598, 2.52], [0.062, 1.20, 0.598, 1.212]]:
				k.bx("n.giltb", minf(e[0], e[1]), t[1], t[0], maxf(e[0], e[1]), t[3], t[2], 0.0, "")
		k.sol_box(0.0, 0.0, 0.0, L, 2.6, 0.62)
		k.pop()
	# shelves' tops: 0.59, 1.26, 1.94, 2.62; a tag on everything
	var tag := P.tag(k)
	var tagged := func(x: float, y: float, zz: float) -> void: k.put(tag, Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.4 * sin(zz * 9.0)), W(x, y, zz)))
	# a door
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.10) * Basis(Vector3.RIGHT, -0.16), W(-9.66, 0.0, -6.06)))
	k.push(k.at(W(-0.02, 0.0, 0.0)))
	O.leaf(k, 0.88, 2.02, "green")
	k.pop()
	k.pop()
	k.sol_box(-10.2, 0.0, -7.0, -9.45, 2.0, -6.0)
	tagged.call(-9.52, 1.15, -6.45)
	# a wedding crown: a gilt cap with wires, each with a bead that trembled
	k.push(k.at(W(-9.78, 1.26, -4.2)))
	k.lathe("c.crimson", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.14, 0.03), V(0.12, 0.05), V(0.0, 0.05)]), 18)
	k.lathe("n.gilt2", PackedVector2Array([V(0.105, 0.05), V(0.112, 0.06), V(0.108, 0.13), V(0.080, 0.18), V(0.0, 0.20)]), 20)
	for j in 24:
		var a := TAU * j / 24.0
		var r := 0.10 + 0.035 * (j % 2)
		k.tube("n.gilt", PackedVector3Array([W(cos(a) * 0.105, 0.11, sin(a) * 0.105), W(cos(a) * r * 1.3, 0.20 + 0.03 * (j % 3), sin(a) * r * 1.3)]), 0.0018, 4)
		k.ball("l.gold" if j % 3 else "c.crimson", W(cos(a) * r * 1.3, 0.205 + 0.03 * (j % 3), sin(a) * r * 1.3), 0.0085, 6)
	k.pop()
	tagged.call(-9.52, 1.25, -4.05)
	# a wooden leg, standing by itself
	k.push(Transform3D(Basis(Vector3.BACK, 0.10), W(-9.76, 0.59, -2.5)))
	k.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.028, 0.0), V(0.026, 0.05), V(0.030, 0.24), V(0.058, 0.32), V(0.070, 0.44), V(0.066, 0.45), V(0.05, 0.36), V(0.0, 0.33)]), 14)
	k.lathe("n.iron", PackedVector2Array([V(0.0305, 0.0), V(0.0315, 0.0), V(0.0310, 0.03), V(0.030, 0.03)]), 14)
	for s: float in [-1.0, 1.0]:
		k.bx("n.hide", s * 0.062 - 0.004, 0.36, -0.018, s * 0.062 + 0.004, 0.58, 0.018, 0.002)
	k.pop()
	tagged.call(-9.52, 0.58, -2.36)
	# a dulcimer without its strings
	k.push(k.at(W(-9.78, 1.262, 2.6), PI * 0.5 + 0.06))
	k.prism("n.beam", PackedVector2Array([V(-0.50, 0.16), V(0.50, 0.16), V(0.30, -0.18), V(-0.30, -0.18)]), 0.0, 0.075, {"bot": true})
	for x: float in [-0.20, 0.17]:
		k.push(k.at(W(x, 0.0752, 0.0)))
		k.lathe("n.lac", PackedVector2Array([V(0.045, 0.0), V(0.0, 0.0005)]), 16)
		k.lathe("n.gilt", PackedVector2Array([V(0.052, 0.0), V(0.052, 0.003), V(0.044, 0.003), V(0.044, 0.0)]), 16)
		k.pop()
	for j in 9:
		for s: float in [-1.0, 1.0]:
			k.tube("n.brz", PackedVector3Array([W(s * (0.44 - 0.022 * j), 0.07, 0.13 - 0.034 * j), W(s * (0.44 - 0.022 * j), 0.10, 0.13 - 0.034 * j)]), 0.0032, 5, true)
	k.pop()
	tagged.call(-9.52, 1.25, 2.95)
	# and the rest: saddles, shoes, horns, a chest, a drum, kettles, a cage with nobody in it, a stack of carpets, a stack of hats
	var put := func(part: String, x: float, y: float, zz: float, yaw: float) -> void:
		k.put(part, k.at(W(x, y, zz), yaw))
		tagged.call(-9.52, y - 0.01, zz + 0.12)
	put.call(R.saddle(k, 0), -9.80, 1.94, -2.35, PI * 0.5)
	put.call(R.saddle(k, 1), -9.80, 0.59, 3.70, PI * 0.5 + 0.2)
	put.call(P.pair(k, 1), -9.72, 0.59, -3.55, PI * 0.5 + 0.2)
	put.call(P.pair(k, 3), -9.72, 0.59, -4.05, PI * 0.5 - 0.1)
	put.call(P.pair(k, 4), -9.72, 1.94, 4.75, PI * 0.5 - 0.3)
	put.call(P.chest(k, 0.62, 0.40, 0.36), -9.84, 0.59, -5.30, PI * 0.5)
	put.call(P.chest(k, 0.52, 0.36, 0.30, "l.green"), -9.84, 1.94, -5.35, PI * 0.5 + 0.1)
	k.push(k.at(W(-9.80, 1.262, -2.3), PI * 0.5 + 0.3))
	R.toy_camel(k)
	k.pop()
	tagged.call(-9.52, 1.25, -2.15)
	for q: Array in [[-9.80, 1.94, -4.1, 1.0, "n.brz"], [-9.72, 1.94, -3.72, 0.72, "n.gilt2"], [-9.82, 0.59, 2.35, 1.15, "n.brz"], [-9.76, 1.94, 2.35, 0.85, "n.blade2"], [-9.80, 1.262, 5.25, 0.95, "n.brz"]]:      # kettles and ewers
		k.push(Transform3D(Basis(Vector3.UP, float(q[2]) * 2.0).scaled(Vector3.ONE * float(q[3])), W(q[0], q[1], q[2])))
		k.lathe(q[4], PackedVector2Array([V(0.0, 0.0), V(0.07, 0.0), V(0.06, 0.02), V(0.115, 0.09), V(0.105, 0.17), V(0.045, 0.235), V(0.035, 0.29), V(0.052, 0.32), V(0.0, 0.34)]), 18)
		k.tube(q[4], Kit.bend(PackedVector3Array([W(0.10, 0.09, 0), W(0.20, 0.15, 0), W(0.21, 0.28, 0), W(0.25, 0.31, 0)]), 0.05, 4), 0.012, 7, true)
		k.tube(q[4], Kit.bend(PackedVector3Array([W(-0.05, 0.28, 0), W(-0.17, 0.28, 0), W(-0.17, 0.11, 0), W(-0.10, 0.09, 0)]), 0.05, 4), 0.008, 6)
		k.pop()
	k.push(k.at(W(-9.78, 1.94, 3.9)))      # a bird cage, its door open
	k.lathe("n.gilt2", PackedVector2Array([V(0.0, 0.0), V(0.17, 0.0), V(0.175, 0.02), V(0.0, 0.021)]), 20)
	for j in 18:
		if j == 4 or j == 5:
			continue
		var a := TAU * j / 18.0
		k.tube("n.gilt", PackedVector3Array([W(cos(a) * 0.165, 0.02, sin(a) * 0.165), W(cos(a) * 0.165, 0.28, sin(a) * 0.165), W(cos(a) * 0.11, 0.37, sin(a) * 0.11), W(0, 0.42, 0)]), 0.0022, 4)
	k.tube("n.gilt", PackedVector3Array([W(-0.16, 0.15, 0.0), W(0.16, 0.15, 0.0)]), 0.004, 5)
	k.pop()
	tagged.call(-9.52, 1.93, 3.98)
	for j in 5:      # carpets, rolled: three on the top of all, and two stood in the corner like people who have been told to wait
		var r := 0.105 + 0.02 * P.h1(j, 5)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(-9.95 + 0.25 * j, 2.62 + r, -4.4 + 0.1 * sin(j * 2.0))) if j < 3 else Transform3D(Basis(Vector3.BACK, 0.05 + 0.03 * (j - 3)), W(-10.0 + 0.02 * (j - 3), 0.0, 5.86 + 0.27 * (j - 3))))
		k.lathe(["c.rug", "c.rugt", "c.khal", "c.stripe", "c.horn"][j], PackedVector2Array([V(0.0, 0.0), V(r, 0.0), V(r, 1.9), V(0.0, 1.9)]), 14)
		k.pop()
	k.sol_box(-HALF, 0.0, 5.70, -9.78, 1.9, 6.28)
	for j in 6:      # hats, one in the other
		k.push(Transform3D(Basis(Vector3.BACK, 0.04 * sin(j * 2.0)), W(-9.76, 1.262 + 0.030 * j, 3.72)))
		k.lathe(["c.black", "c.wool", "c.blue", "c.crimson", "c.gold", "c.fur"][j], PackedVector2Array([V(0.125, 0.0), V(0.130, 0.03), V(0.105, 0.12), V(0.0, 0.15)]), 16)
		k.pop()
	tagged.call(-9.52, 1.25, 3.8)


# ------------------------------------------------------------------ the Creditor, at the end of the balance's beam
static func _shrine(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	k.push(k.at(W(-HALF, 0, 0), PI * 0.5))
	O.niche(k, 2.3, 2.84, 0.95, {"back": "l.gold4", "side": "n.lac", "steps": 5, "rise": 0.62})
	for s: float in [-1.0, 1.0]:      # (the seam between the hole and the wall: a strip over it)
		k.bx("n.lac", s * 1.185 - 0.045, 0.0, 0.0, s * 1.185 + 0.045, LOW - 0.003, 0.06, 0.0, "nbt")
		k.bx("n.giltb", s * 1.150 - 0.013, 0.30, 0.0, s * 1.150 + 0.013, 2.84, 0.064, 0.0, "nb")
	k.bx("n.lac", -1.14, 2.84, 0.0, 1.14, LOW - 0.003, 0.06, 0.0, "ntew")
	k.bx("n.giltb", -1.14, 2.842, 0.0, 1.14, 2.860, 0.064, 0.0, "nt")
	k.sb("n.bas", -1.15, 0.0, -0.95, 1.15, 0.30, 0.36, 0.02, "nb")
	k.push(k.at(W(0, 0.30, -0.18)))
	k.sb("n.lac", -0.80, 0.0, -0.26, 0.80, 0.68, 0.26, 0.012, "b")
	k.bx("n.giltb", -0.83, 0.68, -0.29, 0.83, 0.715, 0.29, 0.005)
	O.valance(k, "c.gold", -0.80, 0.80, 0.67, 0.34, 0.275)
	k.pop()
	# not butter: money, in eight heaps, each larger than the last; and a saucer
	for j in 8:
		k.put(P.coins(k, 0.06 + 0.008 * j, 0.03 + 0.008 * j), k.at(W(-0.70 + 0.19 * j, 1.017, -0.16 + 0.05 * (j % 2)), j * 0.9))
	O.light_butter(k, W(-0.62, 1.017, 0.04), 0.0, 1.0)
	k.tube("n.iron", PackedVector3Array([W(0, 1.03, -0.58), W(0, 1.88, -0.60)]), 0.020, 8)
	k.put(Masks.mask(k, m, "creditor", 0.42), k.at(W(0, 1.98, -0.44)))
	k.pop()
	z.call("spot", W(-8.0, 1.15, 0.9), W(-HALF - 0.44, 2.04, 0.0), Color(1.0, 0.80, 0.54), 5.0, 4.6, 36.0, {"shadow": true, "att": 0.7, "fog": 0.12, "spec": 0.0, "edge": 0.7})


# ------------------------------------------------------------------ the Purse, who is not seen
static func _purse(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var x0 := -7.5
	var x1 := -1.7
	k.sb("n.lac", x0, 0.0, 8.1, x1, 0.45, HALF, 0.014, "b")
	k.flat("f.boardk", rect(x0 + 0.02, 8.12, x1 - 0.02, HALF), 0.455)
	for zz: Array in [[8.0, 0.15], [7.70, 0.0]]:
		k.sb("n.lac", -5.4, 0.0, float(zz[0]) - 0.26, -3.8, 0.15 + float(zz[1]), float(zz[0]) + 0.12, 0.010, "b")
	k.sol_hull(PackedVector3Array([W(-5.4, 0.0, 7.14), W(-3.8, 0.0, 7.14), W(-5.4, 0.45, 8.04), W(-3.8, 0.45, 8.04), W(-5.4, 0.45, 8.14), W(-3.8, 0.45, 8.14), W(-5.4, 0.0, 8.14), W(-3.8, 0.0, 8.14)]))      # (for the feet)
	# four black posts, a stepped lintel, and between them a veil in two halves that do not quite meet
	for x: float in [x0 + 0.08, -5.55, -3.65, x1 - 0.08]:
		k.bx("n.lac", x - 0.07, 0.45, 8.12, x + 0.07, 2.62, 8.26, 0.012, "b")
		k.bx("n.gilt", x - 0.075, 2.10, 8.115, x + 0.075, 2.16, 8.265, 0.004)
	k.bx("n.lac", x0 - 0.05, 2.62, 8.06, x1 + 0.05, 2.80, 8.32, 0.014, "")
	k.bx("n.giltb", x0 - 0.05, 2.66, 8.055, x1 + 0.05, 2.675, 8.06, 0.0, "s")
	O.valance(k, "c.gold", x0 + 0.08, x1 - 0.08, 2.62, 0.30, 8.10)
	for q: Array in [[-6.50, false], [-5.07, true], [-4.12, true], [-2.70, false]]:
		k.put(P.width(k, "veil3n" if q[1] else "veil3", "h.veil3n" if q[1] else "h.veil3", 0.92 if q[1] else 1.90, 2.16, 2.0 if q[1] else 4.0, 0.7), k.at(W(q[0], 2.62, 8.20 + (0.02 if q[1] else 0.0))))
	# who sits there with his back to the lamp and holds a coin up to it: a coat, a turban, and an arm (whether there is anybody in them is another matter)
	k.put(k.stands(P.cloak(k, 2, "c.black")), Transform3D(Basis(Vector3.UP, PI - 0.25) * Basis.IDENTITY.scaled(W(1.32, 0.98, 1.10)), W(-4.62, 0.60, 9.08)))
	var tb := k.part("purse_hat", 0.0)
	tb.ball("c.gold", W(0, 0.0, 0), 0.215, 18, 0.62)
	tb.ball("c.gold", W(0.05, 0.10, 0.02), 0.150, 16, 0.62)
	tb.ball("n.gilt", W(-0.02, 0.20, 0.0), 0.040, 10)
	tb.tube("c.gold", PackedVector3Array([W(-0.17, 0.02, 0), W(-0.05, 0.13, 0.12), W(0.12, 0.10, 0.12), W(0.20, -0.02, 0.0)]), 0.045, 9)
	k.put(k.stands("purse_hat"), k.at(W(-4.60, 1.60, 9.02), PI))
	var am := k.part("purse_arm", 0.0)
	am.tube("c.black", Kit.bend(PackedVector3Array([W(-0.22, 1.14, 0.02), W(-0.56, 0.96, -0.06), W(-0.52, 1.33, -0.10)]), 0.10, 5), [0.10, 0.10, 0.085, 0.075, 0.07, 0.062, 0.055, 0.05, 0.04, 0.032, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.016].slice(0, Kit.bend(PackedVector3Array([W(-0.22, 1.14, 0.02), W(-0.56, 0.96, -0.06), W(-0.52, 1.33, -0.10)]), 0.10, 5).size()), 9)
	am.ball("n.bone", W(-0.515, 1.37, -0.10), 0.036, 10, 1.2)
	am.tube("n.bone", PackedVector3Array([W(-0.52, 1.39, -0.10), W(-0.505, 1.455, -0.11)]), 0.010, 6, true)
	am.tube("n.bone", PackedVector3Array([W(-0.49, 1.38, -0.10), W(-0.480, 1.450, -0.11)]), 0.011, 6, true)
	am.lathe_z("n.gilt", W(-0.492, 1.488, -0.111), 0.032, 0.004, 18)
	k.put(k.stands("purse_arm"), k.at(W(-4.62, 0.40, 9.10)))
	# behind it: a cushion, a frame of beads, his box, and a lamp that shows as little as it can
	k.push(k.at(W(-4.6, 0.45, 9.45), PI))
	P.cushion(k, 0.80, 0.16, "c.gold")
	k.pop()
	k.put(P.lowtable(k, 1.20, 0.50, 0.32, "n.lac"), k.at(W(-4.6, 0.45, 8.78)))
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.5), W(-4.75, 0.775, 8.80)))
	k.bx("n.beam", -0.26, 0.0, -0.01, 0.26, 0.015, 0.01, 0.0)
	k.bx("n.beam", -0.26, 0.24, -0.01, 0.26, 0.255, 0.01, 0.0)
	for s: float in [-0.255, 0.245]:
		k.bx("n.beam", s, 0.0, -0.01, s + 0.010, 0.25, 0.01, 0.0)
	for j in 9:
		var x := -0.215 + 0.054 * j
		k.tube("n.iron", PackedVector3Array([W(x, 0.01, 0), W(x, 0.245, 0)]), 0.0018, 4)
		var up := int(P.h1(j, 91) * 6.0)
		for b in 7:
			k.ball("n.gilt" if j < 8 else "n.lac", W(x, 0.030 + 0.024 * b + (0.05 if b > up else 0.0), 0), 0.0115, 8, 0.8)
	k.pop()
	k.put(P.chest(k, 0.70, 0.44, 0.42, "l.gold"), k.at(W(-6.55, 0.45, 9.75), PI))
	k.put(P.coins(k, 0.24, 0.08), k.at(W(-3.1, 0.452, 9.5)))
	k.put(P.cloak(k, 0, "c.black"), k.at(W(-2.45, 1.82, HALF - 0.06), PI))
	O.light_butter(k, W(-4.16, 0.775, 8.86), 0.0, 1.2)
	z.call("spot", W(-4.52, 1.12, 10.08), W(-4.58, 1.62, 8.2), Color(1.0, 0.86, 0.66), 7.5, 4.8, 58.0, {"shadow": true, "casts": Kit.STANDS, "att": 0.35, "fog": 0.05, "spec": 0.0, "edge": 0.55, "bias": 0.02})
	z.call("omni", W(-4.16, 1.15, 9.05), WARM, 0.55, 2.6, {"fog": 0.1, "spec": 0.1, "att": 1.0})
	k.sol_box(x0, 0.45, 8.10, x1, 2.8, 8.24)      # (nobody goes in to him: not even between the two halves. He does, by the middle; the walk test knows this body by its size, `THROUGH`)
	var host: Node = z.get("host")
	z.call("use", W(-4.6, 1.55, 8.05), "Draw the veil aside", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * W(-4.6, 1.5, 8.2), 0.6)
		if bool(host.call("has", "veil.hand")):
			host.call("toast", "The Purse", "It is held, this time, from within, between two fingers, before you have touched it.", 5.0)
			return true
		host.call("set_flag", "veil.hand")
		host.call("toast", "The Purse", "Somebody takes the edge of it out of your fingers from the other side, and puts it back where it was. Not roughly.\n\nThe hand with the coin has not moved. So there are two of them in there; or there is one, and he has three hands.", 9.0)
		return true, {"kind": "use", "reach": 1.5, "first": 0.5, "id": "veil.hand", "sub": "Two widths of silk that do not quite meet", "name": "The Purse", "box": [-5.54, 0.44, 8.14, -3.65, 2.66, 8.32]})


# ------------------------------------------------------------------ the strongroom
static func _strong(k: Kit) -> void:
	_bars(k, V(1.2, 7.5), V(8.3, 7.5), TALL, {"doors": [V(2.6, 3.7)]})
	_bars(k, V(1.2, 7.5), V(1.2, HALF - 0.05), TALL)
	_bars(k, V(8.3, 7.5), V(8.3, HALF - 0.05), TALL)
	_bars(k, V(3.8, 7.60), V(2.75, 7.78), TALL - 0.25)      # (its gate, pushed right back against the bars, and left)
	k.push(k.at(W(4.35, 0, 7.5), PI))
	k.bx("n.iron", -0.55, TALL - 0.10, -0.03, 0.55, TALL - 0.04, 0.03, 0.004)
	k.push(k.at(W(0, TALL + 0.16, 0)))
	_six(k, 0.062)
	k.pop()
	k.pop()
	# heaps on a hide, in the order in which they came
	k.push(k.at(W(4.5, 0.0, 9.3), 0.1))
	k.prism("n.hide", PackedVector2Array([V(-1.25, -0.50), V(-0.9, -0.72), V(0.2, -0.62), V(1.15, -0.70), V(1.32, -0.2), V(1.18, 0.62), V(0.3, 0.72), V(-0.8, 0.62), V(-1.32, 0.35)]), 0.0, 0.010, {})
	for q: Array in [[-0.62, 0.05, 0.52, 0.24], [0.30, 0.08, 0.60, 0.30], [0.95, -0.22, 0.28, 0.11], [-0.15, -0.42, 0.22, 0.08], [-1.02, -0.32, 0.20, 0.08]]:
		k.put(P.coins(k, q[2], q[3]), k.at(W(q[0], 0.010, q[1]), float(q[2]) * 7.0))
	k.pop()
	k.sol_box(3.3, 0.0, 8.75, 5.7, 0.35, 10.0)
	# what a pilgrim weighs, in gold: the clerks keep one ready
	k.put(P.lowtable(k, 0.66, 0.46, 0.44, "n.lac"), k.at(W(2.0, 0, 8.35)))
	k.push(k.at(W(2.0, 0.44, 8.35), 0.3))
	_ingots(k, 6)
	k.pop()
	# vessels out of three temples, a rolled carpet or two, the Sultan with his face to the wall
	for q: Array in [[5.9, 8.05, 1.5, "n.gilt2"], [6.4, 7.95, 1.15, "n.gilt2"], [7.7, 8.2, 1.9, "n.brz"], [7.9, 9.0, 1.3, "n.gilt2"], [1.55, 9.2, 1.2, "n.gilt2"]]:
		k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2])), W(q[0], 0, q[1])))
		k.lathe(q[3], PackedVector2Array([V(0.0, 0.0), V(0.08, 0.0), V(0.085, 0.02), V(0.045, 0.05), V(0.05, 0.08), V(0.15, 0.17), V(0.165, 0.27), V(0.10, 0.36), V(0.075, 0.42), V(0.105, 0.47), V(0.095, 0.47), V(0.060, 0.42), V(0.0, 0.40)]), 22)
		k.pop()
		k.sol_cyl(W(q[0], 0.0, q[1]), 0.15 * float(q[2]), 0.47 * float(q[2]))
	k.sol_box(5.20, 0.0, HALF - 0.36, 6.50, 1.75, HALF)
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.10), W(5.85, 0.0, HALF - 0.32)))
	k.bx("n.gilt", -0.62, 0.0, -0.03, 0.62, 1.75, 0.03, 0.02)
	k.bx("n.plank", -0.55, 0.07, 0.030, 0.55, 1.68, 0.034, 0.0, "n")
	for s: float in [-1.0, 1.0]:
		k.tube("n.rope", PackedVector3Array([W(-0.5, 1.45, 0.04), W(0.0, 1.62, 0.05), W(0.5, 1.45, 0.04)]), 0.005, 4)
	k.pop()
	# on the wall behind: keys, on the room's east side
	k.push(k.at(W(HALF - 0.052, 1.98, 3.4), -PI * 0.5))
	R.keys(k)
	k.pop()
	# the weights of the great balance, eight sizes, on three steps; the ninth has never been needed
	k.push(k.at(W(9.45, 0, 6.6), -PI * 0.5))
	for r in 3:
		k.sb("n.lac", -1.25, 0.0, -0.70 + 0.32 * r - 0.0, 1.25, 0.66 - 0.22 * r, -0.70 + 0.32 * (r + 1), 0.010, "b")
	for j in 8:
		var s := 0.55 + 0.13 * j
		var row := 0 if j > 5 else (1 if j > 2 else 2)
		var x: float = [-0.95, -0.35, 0.22, -0.92, -0.35, 0.28, -0.75, -0.05][j]
		k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), W(x, 0.66 - 0.22 * row, -0.54 + 0.32 * row)))
		k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.10, 0.0), V(0.115, 0.02), V(0.105, 0.10), V(0.060, 0.17), V(0.030, 0.185), V(0.0, 0.19)]), 16)
		k.lathe("n.gilt", PackedVector2Array([V(0.108, 0.075), V(0.114, 0.080), V(0.106, 0.088)]), 16)
		var ring := PackedVector3Array()
		for e in 13:
			ring.append(W(sin(TAU * e / 12.0) * 0.036, 0.215 + cos(TAU * e / 12.0) * 0.036, 0))
		k.tube("n.iron", ring, 0.009, 6)
		k.pop()
	k.pop()


## so many small bars of gold, as people do not expect them: twelve kilograms and a half in each, and no longer than a hand
static func _ingots(k: Kit, n: int) -> void:
	for j in n:
		var row: int = [0, 0, 0, 1, 1, 2, 2, 2][j]
		var x: float = [-0.10, 0.0, 0.10, -0.05, 0.05, 0.0, 0.0, 0.0][j]
		k.push(k.at(W(x, 0.041 * row, 0), 0.03 * sin(j * 2.0)))
		k.taper("n.coin", rect(-0.045, -0.10, 0.045, 0.10), 0.0, rect(-0.034, -0.088, 0.034, 0.088), 0.040, {})
		k.flat("n.coin", rect(-0.034, -0.088, 0.034, 0.088), 0.040)
		k.pop()


# ------------------------------------------------------------------ the balance's place
static func _place(z: Node3D, k: Kit) -> void:
	var x0: float = MID[0]
	var z0: float = MID[1]
	var x1: float = MID[2]
	var z1: float = MID[3]
	var g0: float = GATE[0]
	var g1: float = GATE[1]
	var pw := 0.50
	_bars(k, V(x0, z0), V(x1, z0), WAIST)
	_bars(k, V(x0, z0), V(x0, z1), WAIST)
	_bars(k, V(x1, z0), V(x1, z1), WAIST)
	_bars(k, V(x0, z1), V(g0 - pw, z1), WAIST)
	_bars(k, V(g1 + pw, z1), V(x1, z1), WAIST)
	# a ring of gilt in the floor under each pan, and a line of it from the gate to the one that waits
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * PANX, 0, 0)))
		k.lathe("n.giltb", PackedVector2Array([V(PR + 0.16, 0.0), V(PR + 0.16, 0.0065), V(PR + 0.10, 0.007), V(PR + 0.10, 0.0)]), 48)
		k.pop()
	k.bx("n.giltb", PANX - 0.02, 0.0, 1.56, PANX + 0.02, 0.0065, z1, 0.0, "b")
	# ... and a step before it: one gets up into it as one gets up on a mule
	k.push(k.at(W(PANX, 0, 1.345)))
	k.sb("n.lac", -0.55, 0.02, -0.175, 0.55, 0.12, 0.175, 0.012, "b")
	k.bx("n.giltb", -0.553, 0.088, -0.178, 0.553, 0.098, 0.178, 0.0, "tb")
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.46 - 0.05, 0.0, -0.15, s * 0.46 + 0.05, 0.02, 0.15, 0.0, "tb")
	k.pop()
	# two piers with a bowl of fire on each: whoever comes up out of the library sees over all the bars that this is where one goes in
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W((g0 + g1) * 0.5 + s * ((g1 - g0) * 0.5 + pw * 0.5), 0, z1)))
		k.bx("n.bas", -0.29, 0.0, -0.19, 0.29, 0.16, 0.19, 0.016, "b")
		k.sb("n.lac", -0.25, 0.0, -0.15, 0.25, 1.86, 0.15, 0.012, "b")
		for y: float in [0.24, 1.80]:
			k.bx("n.giltb", -0.254, y, -0.154, 0.254, y + 0.014, 0.154, 0.0, "tb")
		k.bx("n.lac", -0.29, 1.86, -0.19, 0.29, 1.92, 0.19, 0.012, "")
		k.bx("n.giltb", -0.293, 1.884, -0.193, 0.293, 1.898, 0.193, 0.0, "tb")
		k.lathe("n.iron2", PackedVector2Array([V(0.10, 1.92), V(0.07, 1.95), V(0.09, 1.975), V(0.165, 2.02), V(0.200, 2.075), V(0.192, 2.078), V(0.155, 2.035), V(0.0, 2.015)]), 24)
		k.lathe("n.gilt", PackedVector2Array([V(0.194, 2.072), V(0.206, 2.076), V(0.194, 2.083)]), 24)
		k.lathe("g.oil", PackedVector2Array([V(0.176, 2.055), V(0.0, 2.058)]), 20)
		for j in 3:
			var a := TAU * j / 3.0 + s
			k.put(O.flame(k, 0.085, 0.24 - 0.04 * j), k.at(W(cos(a) * 0.055, 2.05, sin(a) * 0.055), a * 1.7))
		k.pop()
	# the thread's hook on the one, on the other the house's sign
	P.hook(z, k, W(g0 - pw * 0.5, 1.45, z1 + 0.152), 0.0, "gold", "Behind the bars somebody closes a book. “He is with us,” he says, “or he is lighter than he looks.”")
	k.push(k.at(W(g1 + pw * 0.5, 1.45, z1 + 0.15)))
	_six(k, 0.030)
	k.pop()


# ------------------------------------------------------------------ the balance
static func _pan(q: Kit, waits: bool) -> void:
	q.lathe("n.iron2", PackedVector2Array([V(0.0, -0.060), V(PR - 0.20, -0.050), V(PR - 0.015, 0.070), V(PR - 0.015, 0.095), V(PR - 0.055, 0.092), V(PR - 0.18, 0.004), V(0.0, 0.0)]), 56)
	q.lathe("n.giltb", PackedVector2Array([V(PR - 0.050, 0.092), V(PR - 0.004, 0.086), V(PR + 0.010, 0.102), V(PR - 0.004, 0.120), V(PR - 0.050, 0.114), V(PR - 0.050, 0.092)]), 56)
	# what one stands on in the one: a round cut out of a hall's red runner, worn through where the feet come. In the other there is only black felt
	q.flat("c.rugn" if waits else "c.black", _disc(PR - 0.28), 0.012)
	q.lathe("c.black", PackedVector2Array([V(PR - 0.235, 0.003), V(PR - 0.24, 0.015), V(PR - 0.282, 0.0145)]), 48)
	q.sol_cyl(W(0, -0.05, 0), PR - 0.07, 0.055)
	if not q.has_part("link3"):
		var p := q.part("link3", 0.0)
		var pts := PackedVector3Array()
		for j in 9:
			var a := TAU * j / 8.0
			pts.append(W(cos(a) * 0.015, sin(a) * 0.034, 0))
		p.tube("n.giltb", pts, 0.0062, 5)
	# four chains, upright, from a square of bars: a gap a metre wide on every side of it, and two threads of gold with nothing between them for whoever stands in the garden
	var fy := 1.90
	var fx := 0.50
	var fz := 0.80
	for s: float in [-1.0, 1.0]:
		q.tube("n.giltb", PackedVector3Array([W(-fx, fy, s * fz), W(fx, fy, s * fz)]), 0.016, 7, true)
		q.tube("n.giltb", PackedVector3Array([W(s * fx, fy, -fz), W(s * fx, fy, fz)]), 0.016, 7, true)
		for e: float in [-1.0, 1.0]:
			var c := W(s * fx, fy, e * fz)
			var rim := W(s * fx, 0, e * fz).normalized() * (PR - 0.02) + W(0, 0.115, 0)
			var n := int(c.distance_to(rim) / 0.056)
			var up := (c - rim).normalized()
			var side := up.cross(Vector3.BACK).normalized()
			for i in n:
				q.put("link3", Transform3D(Basis(side, up, side.cross(up)) * Basis(Vector3.UP, PI * 0.5 * (i % 2)), rim.lerp(c, (i + 0.5) / n)))
			q.ball("n.giltb", rim + W(0, 0.010, 0), 0.028, 10)
			q.ball("n.giltb", c, 0.036, 10)
			q.tube("n.giltb", PackedVector3Array([c, W(0, HANG - 0.22, 0)]), 0.010, 6)
	q.lathe_at("n.giltb", V(0, 0), PackedVector2Array([V(0.0, HANG - 0.27), V(0.05, HANG - 0.25), V(0.058, HANG - 0.21), V(0.02, HANG - 0.17), V(0.0, HANG - 0.16)]), 16)
	q.tube("n.iron", PackedVector3Array([W(0, HANG - 0.18, 0), W(0, HANG + 0.02, 0)]), 0.014, 7)


static func _disc(r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in 40:
		out.append(V(cos(TAU * j / 40.0) * r, sin(TAU * j / 40.0) * r))
	return out


static func _balance(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var m: RefCounted = z.get("mats")
	assert(m != null)
	# the stand
	k.push(k.at(W(0, 0, -0.62)))
	k.sb("n.bas", -0.78, 0.0, -0.44, 0.78, 0.14, 0.44, 0.02, "b")
	k.sb("n.lac", -0.60, 0.14, -0.32, 0.60, 0.26, 0.32, 0.016, "b")
	k.bx("n.giltb", -0.605, 0.225, -0.325, 0.605, 0.238, 0.325, 0.0, "tb")
	k.taper("n.lac", rect(-0.40, -0.22, 0.40, 0.22), 0.26, rect(-0.20, -0.15, 0.20, 0.15), 0.90, {})
	k.bx("n.gilt", -0.225, 0.90, -0.175, 0.225, 0.95, 0.175, 0.012)
	k.bx("n.lac", -0.17, 0.95, -0.13, 0.17, 1.92, 0.13, 0.014, "b")
	k.bx("l.gold", -0.11, 1.02, 0.13, 0.11, 1.86, 0.134, 0.0, "n")
	k.bx("n.gilt", -0.24, 1.92, -0.17, 0.24, 1.97, 0.17, 0.012)
	k.bx("n.lac", -0.32, 1.97, -0.13, 0.32, 2.13, 0.56, 0.012)      # (it carries the arc)
	k.sol_box(-0.5, 0.26, -0.3, 0.5, 2.1, 0.3)
	k.pop()
	# the arc of eight marks, and the ninth
	var at := func(a: float, r: float, zz: float) -> Vector3: return W(r * sin(a), AXLE.y - r * cos(a), zz)
	var a1 := deg_to_rad(47.0)
	var n := 34
	for j in n:
		var p := lerpf(-a1, a1, j / float(n))
		var q := lerpf(-a1, a1, (j + 1) / float(n))
		var mid := (p + q) * 0.5
		k.quad("n.giltb", at.call(p, 3.16, -0.10), at.call(q, 3.16, -0.10), at.call(q, 3.02, -0.10), at.call(p, 3.02, -0.10), Vector3.BACK)
		k.quad("n.iron", at.call(p, 3.16, -0.14), at.call(q, 3.16, -0.14), at.call(q, 3.02, -0.14), at.call(p, 3.02, -0.14), Vector3.FORWARD)
		k.quad("n.iron", at.call(p, 3.16, -0.14), at.call(q, 3.16, -0.14), at.call(q, 3.16, -0.10), at.call(p, 3.16, -0.10), W(sin(mid), -cos(mid), 0))
		k.quad("n.giltb", at.call(p, 3.02, -0.14), at.call(q, 3.02, -0.14), at.call(q, 3.02, -0.10), at.call(p, 3.02, -0.10), W(-sin(mid), cos(mid), 0))
	for j in 8:
		var a := deg_to_rad(-35.0 + 10.0 * j)
		k.lathe_z("n.lac", at.call(a, 3.09, -0.10), 0.034, 0.012, 16)
		k.lathe_z("n.gilt", at.call(a, 3.09, -0.088), 0.020, 0.010, 14)
	k.lathe_z("n.iron", at.call(0.0, 3.09, -0.10), 0.055, 0.014, 20)
	k.lathe_z("n.bone", at.call(0.0, 3.09, -0.086), 0.034, 0.012, 18)
	for s: float in [-1.0, 1.0]:
		var end: Vector3 = at.call(s * a1, 3.09, -0.12)      # (its ends hang from the boards, behind where the beam goes up and down)
		k.tube("n.iron", PackedVector3Array([end, end + W(0, 0, -0.26), W(end.x, H if s < 0.0 else RING, end.z - 0.26)]), 0.014, 7)
		k.ball("n.gilt", at.call(s * a1, 3.09, -0.12), 0.05, 12)
		# the cheeks that carry the axle
		k.push(k.at(W(0, 0, s * (SLOT + 0.03)), 0.0 if s > 0.0 else PI))
		O.slab(k, "n.lac", PackedVector2Array([V(-0.62, 4.86), V(-0.40, 4.66), V(0.40, 4.66), V(0.62, 4.86), V(0.62, 5.46), V(-0.62, 5.46)]), -0.02, 0.05)
		k.lathe_z("n.gilt", W(0, AXLE.y, 0.05), 0.18, 0.03, 26)
		k.lathe_z("n.lac", W(0, AXLE.y, 0.08), 0.15, 0.012, 26)
		k.lathe_z("n.gilt", W(0, AXLE.y, 0.092), 0.06, 0.04, 16)
		k.pop()
	# the beam: two long tongues of old gilt, a forearm apart, with rungs between them and a wheel in the middle; and a needle as long as two men. (There were one before,
	# of black iron: against black boards nobody saw what they had come for)
	var q := Kit.new()
	var up := PackedVector2Array()
	var dn := PackedVector2Array()
	for j in 41:
		var t := j / 20.0 - 1.0
		var e := absf(t)
		up.append(V(ARM * t, 0.20 - 0.17 * e + 0.05 * pow(e, 4.0)))
		dn.append(V(ARM * t, -0.17 + 0.13 * e))
	for s: float in [-1.0, 1.0]:
		for j in 40:      # (long and bent: in short pieces, so that it stays a clean slab)
			O.slab(q, "n.giltb", PackedVector2Array([dn[j], dn[j + 1], up[j + 1], up[j]]), s * CHEEK - 0.016, s * CHEEK + 0.016)
		for l: PackedVector2Array in [up, dn]:
			var pts := PackedVector3Array()
			for p: Vector2 in l:
				pts.append(W(p.x, p.y, s * CHEEK))
			q.tube("n.gilt", pts, 0.021, 6)
		for e: float in [-1.0, 1.0]:
			var curl := PackedVector3Array()
			for j in 22:
				var a := j * 0.42
				var r := 0.20 * exp(-a * 0.16)
				curl.append(W(e * (ARM + 0.03 + r * sin(a) * 0.9), 0.02 + 0.20 - r * cos(a), s * CHEEK))
			q.tube("n.giltb", curl, 0.019, 8, true)
	for e: float in [-1.0, 1.0]:
		q.tube("n.iron2", PackedVector3Array([W(e * ARM, 0, -CHEEK - 0.05), W(e * ARM, 0, CHEEK + 0.05)]), 0.030, 10, true)      # (the pin a pan hangs from)
		for x: float in [0.95, 1.80, 2.65, 3.50]:
			q.tube("n.iron", PackedVector3Array([W(e * x, 0.0, -CHEEK), W(e * x, 0.0, CHEEK)]), 0.012, 6)
	O.wheel(q, 0.44, {"thick": 0.13, "rim": "n.gilt", "spoke": "n.iron", "iron": "n.iron2", "beads": false})
	q.tube("n.iron2", PackedVector3Array([W(0, 0, -SLOT), W(0, 0, SLOT)]), 0.045, 12, true)
	O.slab(q, "n.giltb", PackedVector2Array([V(-0.045, -0.46), V(0.045, -0.46), V(0.016, -2.62), V(0.066, -2.74), V(0.0, -3.06), V(-0.066, -2.74), V(-0.016, -2.62)]), -0.012, 0.012)
	var beam: Node3D = z.call("mover", "Beam", q, k.at(AXLE))
	var pa := Kit.new()
	_pan(pa, true)
	var pb := Kit.new()
	_pan(pb, false)
	pb.push(pb.at(W(0, 0.0126, 0), 0.4))
	_ingots(pb, 6)
	pb.pop()
	var a: Node3D = z.call("mover", "PanA", pa, k.at(W(PANX, REST, 0)), true)
	var b: Node3D = z.call("mover", "PanB", pb, k.at(W(-PANX, TOP, 0)), true)
	var st := {"h": 0.0, "ride": false, "on": false, "back": 0.0, "tip": 0.0, "was": 0.0}      # (h: how far above where it waits. ride: somebody is being taken; on: he stands in it)
	z.set_meta("balance", st)
	var lay := func() -> void:
		var th := asin(clampf((float(st["h"]) + REST + HANG - AXLE.y) / ARM, -0.9, 0.9))
		var e := W(cos(th) * ARM, sin(th) * ARM, 0)
		beam.transform = Transform3D(Basis(Vector3.BACK, th), AXLE)
		var tip := Basis(Vector3.RIGHT, float(st["tip"]))
		a.transform = Transform3D(tip, AXLE + e + tip * W(0, -HANG, 0))
		b.transform = Transform3D(Basis.IDENTITY, AXLE - e - W(0, HANG, 0))
	lay.call()
	var inv := func() -> Vector3: return z.global_transform.affine_inverse() * (host.call("eye_feet") as Vector3)
	(z.get("pticks") as Array).append(func(dt: float) -> void:
		var p: Vector3 = inv.call()
		var was: float = st["h"]
		if bool(st["ride"]):
			if bool(st["on"]):
				st["h"] = clampf(p.y - 0.03 - REST, -0.13, LIFT + 0.03)
		elif bool(st.get("call", false)):      # (rung for, from the garden)
			st["h"] = move_toward(was, LIFT, dt * 1.5)
			st["call"] = float(st["h"]) < LIFT
		elif was != 0.0 and p.y > -1.2 and p.y < 4.2 and absf(p.x) < 11.0 and absf(p.z) < 11.0:      # (somebody is down here, and the pan is not)
			st["back"] = float(st["back"]) + dt
			if float(st["back"]) > 2.5:
				st["h"] = move_toward(was, 0.0, dt * 1.1)
		else:
			st["back"] = 0.0
		if float(st["h"]) != was or float(st["tip"]) != float(st["was"]):
			st["was"] = st["tip"]
			lay.call())
	var way := func(h0: float, h1: float) -> Array:
		var pts: Array = []
		for j in 25:
			var h := lerpf(h0, h1, j / 24.0)
			var th := asin((h + REST + HANG - AXLE.y) / ARM)
			pts.append(W(cos(th) * ARM, h + REST + 0.03, 0))
		return pts
	# one gets in: from where one stands, by the step (or, up there, straight over the edge); the pan does not move before both feet are in it
	var board := func(low: bool, then: Callable) -> void:
		if not bool(host.get("walk_mode")) or not (host.get("haul_now") as Dictionary).is_empty():
			return
		st["ride"] = true
		var me: Vector3 = inv.call()
		var pts: Array = [me, W(PANX, 0.15, maxf(1.36, me.z - 0.45)), W(PANX, 0.16, 1.24), W(PANX, REST + 0.03, 0.86), W(PANX, REST + 0.03, 0)] if low else [me, (way.call(LIFT, LIFT) as Array)[0]]
		host.call("haul_in", "s3", pts, 1.5, {"look": W(-3.4, 1.7, 0.2) if low else W(-3.4, TOP + 1.2, 0), "then": func() -> void:
			st["on"] = true
			then.call()})
	# T6. up, for whoever is what he looks like; or up a little, and down again, and lighter
	var ride := func(up_: bool) -> void:
		board.call(up_, func() -> void:
			var pts: Array = (way.call(0.0, -0.11) as Array) + (way.call(-0.11, LIFT) as Array) if up_ else way.call(LIFT, 0.0)      # (it gives a hand's breadth, and thinks about it)
			if up_:
				pts.append(W(5.75, TOP + 0.03, 0))
			host.call("sound", "chain", z.transform * AXLE, 1.0)
			host.call("haul_in", "s3", pts, 8.5, {"look": W(-3.4, 3.9, 0) if up_ else W(-3.4, 2.0, 0.4), "then": func() -> void:
				st["on"] = false
				st["h"] = LIFT if up_ else 0.0
				lay.call()
				if not up_:
					host.call("haul_in", "s3", [W(PANX, REST + 0.03, 0), W(PANX, REST + 0.03, 0.9), W(PANX, 0.15, 1.36), W(3.42, 0.03, 2.2)], 1.3, {"look": W(3.4, 1.4, 6.0), "then": func() -> void: st["ride"] = false})
					return
				st["ride"] = false
				if not bool(host.call("has", "rode.balance")):
					host.call("set_flag", "rode.balance")
					host.call("toast", "What a pilgrim weighs", "Six small bars went down past you as you came up. That is what you come to, in gold.\n\nPeople are always a little hurt by the size of it.", 9.0)}))
	z.set_meta("ride", ride)
	z.call("use", W(PANX, 1.1, PR + 0.02), "Step into the pan", func(_c: Dictionary) -> bool:
		if bool(st["ride"]) or float(st["h"]) > 0.05:
			return true
		var got := booty(host)
		if got.is_empty() or bool(host.call("paid", "gold")) or bool(host.call("has", "paid.sixth")):
			ride.call(true)
			return true
		var all := 0
		for g: Array in got:
			all += int(g[1])
		var take := int(ceil(all / 6.0))
		var first: Array = (way.call(0.0, -0.11) as Array) + (way.call(-0.11, 1.15) as Array)
		board.call(true, func() -> void:
			host.call("sound", "chain", z.transform * AXLE, 0.8)
			host.call("haul_in", "s3", first, 2.6, {"look": W(-3.4, 3.4, 0), "then": func() -> void:
				host.call("sound", "clack", z.transform * AXLE, 1.0)
				var tw := z.create_tween()
				tw.tween_interval(0.9)
				tw.tween_method(func(v: float) -> void: st["tip"] = v, 0.0, 0.42, 0.5)
				tw.tween_callback(func() -> void:
					var last: Vector3 = first[first.size() - 1]
					st["on"] = false
					host.call("haul_in", "s3", [last, W(3.42, 0.03, 2.05)], 0.55, {"fall": true, "look": W(3.0, 1.0, -1.0), "then": func() -> void:
						var left := take
						for g: Array in got:
							while left > 0 and int(g[1]) > 0:
								host.call("hand_over", g[0])
								g[1] = int(g[1]) - 1
								left -= 1
						host.call("give", "tally", 1)
						host.call("set_flag", "paid.sixth")
						host.call("set_flag", "fell.balance")
						host.call("sound", "coin", z.transform * W(3.4, 0.5, 1.5), 1.0)
						host.call("toast", "“%s,” says somebody behind the bars" % _count(all).capitalize(), "“He has %s things on him that he did not come with.”\n\nThe pan has tipped you out, quite gently, and you are %s lighter, and there is half a stick in your hand. It is a receipt. Nobody will touch you for a year." % [_count(all), "one thing" if take == 1 else _count(take) + " things"], 10.0)})
					st["ride"] = false)
				tw.tween_interval(0.4)
				tw.tween_method(func(v: float) -> void: st["tip"] = v, 0.42, 0.0, 0.8)}))
		return true, {"kind": "use", "reach": 2.0, "id": "pan", "until": func() -> bool: return bool(st["ride"]) or float(st["h"]) > 0.05})
	# a small one for whoever waits: it stands on the bench's end and has been pushed so often that it never quite stops
	var sb := Kit.new()
	sb.tube("n.gilt", PackedVector3Array([W(-0.20, 0, 0), W(0.20, 0, 0)]), 0.006, 6, true)
	for s: float in [-1.0, 1.0]:
		for e in 3:
			var t := TAU * e / 3.0
			sb.tube("n.iron", PackedVector3Array([W(s * 0.195, 0, 0), W(s * 0.195 + cos(t) * 0.055, -0.19, sin(t) * 0.055)]), 0.0014, 4)
		sb.lathe_at("n.gilt2", V(s * 0.195, 0.0), PackedVector2Array([V(0.0, -0.205), V(0.045, -0.203), V(0.062, -0.188), V(0.058, -0.188), V(0.042, -0.198), V(0.0, -0.200)]), 16)
	var foot := W(2.38, 0.42, -2.98)
	k.push(k.at(foot))
	k.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.09, 0.0), V(0.09, 0.02), V(0.02, 0.04), V(0.012, 0.30), V(0.0, 0.31)]), 14)
	k.pop()
	var home := k.at(foot + W(0, 0.30, 0), 0.35)
	var small: Node3D = z.call("mover", "SmallBalance", sb, home)
	for c: Node in small.get_children():      # (half a metre of wire that never quite stops: its shadow would have the whole room's drawn again in every frame)
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sw := {"a": 0.05, "t": 0.0}
	z.call("tick", func(dt: float) -> void:
		sw["t"] = float(sw["t"]) + dt
		sw["a"] = maxf(0.02, float(sw["a"]) * pow(0.90, dt))
		small.transform = home * Transform3D(Basis(Vector3.BACK, float(sw["a"]) * sin(float(sw["t"]) * 2.6)), Vector3.ZERO))
	z.call("use", foot + W(0, 0.25, 0.0), "Set the pans swinging", func(_c: Dictionary) -> bool:
		sw["a"] = 0.42
		host.call("sound", "tick", z.transform * foot, 0.5)
		return true, {"kind": "use", "reach": 1.7, "round": [0.26, 0.26, 0.10]})


static func _count(n: int) -> String:
	return ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen"][n] if n < 17 else str(n)


## what is in the visitor's coat that was not there at the gate: [[bare id, how many]]
static func booty(host: Node) -> Array:
	var out: Array = []
	var t := host.get("touch") as Object
	if t == null:
		return out
	var inv := t.get("inv") as RefCounted
	var items: Dictionary = (t.get("wares") as GDScript).get("ITEMS")
	for id: String in items:
		var full := id if id.begins_with("bn_") else "bn_" + id
		var n := int(inv.call("count", full))
		if n > 0 and not full in ["bn_strip", "bn_cord", "bn_bowl", "bn_tally"]:
			out.append([full.trim_prefix("bn_"), n])
	return out


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	# what comes down from the gold: four sheets of it
	var y := LOW - 0.06
	z.call("area", W(0, y, -7.14), Vector3.DOWN, 20.0, 6.0, GOLD, 0.46, 7.5, {"spec": 0.0, "fog": 0.10, "shadow": true, "att": 0.6})
	z.call("area", W(0, y, 7.14), Vector3.DOWN, 20.0, 6.0, GOLD, 0.46, 7.5, {"spec": 0.0, "fog": 0.10, "shadow": true, "att": 0.6})
	z.call("area", W(-8.16, y, 0.0), Vector3.DOWN, 4.0, 8.0, GOLD, 0.52, 6.5, {"spec": 0.0, "fog": 0.10, "att": 0.6})
	z.call("area", W(8.16, y, 0.0), Vector3.DOWN, 4.0, 8.0, GOLD, 0.52, 6.5, {"spec": 0.0, "fog": 0.10, "att": 0.6})
	# out of the well something paler falls on the red round that waits: from wherever one stands it is the brightest thing on the floor, and it is under the way out
	z.call("spot", W(PANX + 0.02, 7.6, 0.0), W(PANX, REST, 0.0), Color(0.95, 1.0, 0.74), 6.0, 10.0, 11.5, {"shadow": true, "casts": 0, "att": 0.25, "fog": 0.9, "spec": 0.3, "edge": 0.35, "name": "WellSpot"})
	z.call("area", W((float(WELL[0]) + float(WELL[2])) * 0.5, H + 0.16, 0), Vector3.DOWN, 3.6, 3.2, Color(0.46, 1.0, 0.55), 0.34, 5.0, {"spec": 0.0, "fog": 0.2, "att": 0.8, "nogi": true, "name": "WellGreen"})
	# and the two fires at the gate: they light the beam from below, and whoever steps between them
	for s: float in [-1.0, 1.0]:
		z.call("omni", W((float(GATE[0]) + float(GATE[1])) * 0.5 + s * 1.83, 2.34, float(MID[3]) - 0.02), Color(1.0, 0.80, 0.52), 1.5, 6.5, {"spec": 0.25, "fog": 0.35, "att": 1.1, "nogi": true, "name": "GateFire%d" % (0 if s < 0.0 else 1)})
	z.call("bounce", W(0.5, 2.6, -0.7), W(22.4, 5.6, 22.4), {"energy": 1.7, "prop": 0.6, "without": ["flame"], "once": true})
	z.call("probe", W(0, 1.02, 0), W(20.6, 4.24, 20.6), {"off": W(0, 0.5, 5.6), "interior": true})      # (it fades out over its last metre, so its box goes a metre below the floor: up to the floor and no farther, the marble had nothing of the gold and mirrored the plain grey squares that the bounced light is reckoned with)
	var k: Kit = z.get("k")
	Way.build(z, k, 3, func(q: Kit, side: int) -> void:
		if side == 1:
			q.bx("n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")
			return
		q.bx("n.iron", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n")      # (a strongroom door: iron straps, eight locks, no hinge)
		for y2: float in [0.14, 0.72, 1.30, 1.88]:
			q.bx("n.plate", -0.46, y2, 0.0, 0.46, y2 + 0.09, 0.018, 0.004, "n")
			for j in 6:
				q.ball("n.iron", W(-0.40 + 0.16 * j, y2 + 0.045, 0.018), 0.018, 8)
		for j in 8:
			var c := W(-0.20 + 0.40 * (j % 2), 0.38 + 0.44 * (j / 2) - (0.04 if j > 5 else 0.0), 0.0)
			q.lathe_z("n.gilt", c, 0.055, 0.016, 16)
			q.bx("n.lac", c.x - 0.008, c.y - 0.026, 0.0165, c.x + 0.008, c.y + 0.014, 0.018, 0.0, "n"), {"prompt": "Lean on the iron door", "name": "An iron door", "sub": "Eight locks. None of them has ever had a key in it", "deep": 1.0, "t": 0.10,
			"peep": [{"u": 13.0, "eye": W(0.5, 1.75, 9.4), "at": W(0.0, 1.2, -3.0), "title": "Through a coin", "text": "From here one sees the balance, and who is in it, and the faces of the five while they pretend not to look.\n\nWhoever stands here shouts the number."}],
			"dress": [["ropes", 9.6, 1.0], ["shoes", 5.2, 1.0], ["brooms", 17.0, 1.0]]})
