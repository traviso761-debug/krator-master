extends RefCounted
## THE HALL OF FORTY, and the White Stair that goes up out of it (PLAN.md, section 3). 52 by 30 metres and 17 high; the way in is north, under the windows, and the sun
## comes in with whoever comes in.
##   There were forty pillars, eight by five, six and a half metres apart, and visitors got lost. They have been gathered into eight bundles of five, each in the middle
##   of four that were. The roof was never told: its beams still end in forty capitals with nothing under them, and the floor has the forty round stones they stood on.
##   So everything in this room stands on the old forty's lines, and that is why it is quiet: the eight beams, the piers under their ends, seven windows between them, the
##   doors in the bays. At dusk a novice puts a lamp on every stone, and for as long as it is dark one can see how it used to be.
## Axes: x east, z south; one comes in at z -15 and walks toward +z. The stair is steeper in its vault than it looks: it narrows, and the vault comes down.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")

const X := 26.0
const Z := 15.0
const T := 0.9
const TOP := 17.0
const BEAM := 15.6                     # the underside of the eight beams
const COLX := [-22.75, -16.25, -9.75, -3.25, 3.25, 9.75, 16.25, 22.75]      # the old forty: eight lines ...
const ROWZ := [-12.0, -6.0, 0.0, 6.0, 12.0]                                    # ... and five
const AXES := [[-19.5, -9.0], [-6.5, -9.0], [6.5, -9.0], [19.5, -9.0], [-19.5, 9.0], [-6.5, 9.0], [6.5, 9.0], [19.5, 9.0]]
const WHEEL := Vector2(0, -6)          # the wheel in the floor
# the stair
const Z0 := 3.0
const RISE := 9.0 / 54.0
const RUN := 0.34
const LAND := 1.57                     # what a landing has over a step
const Z1 := 24.5                       # its head
const VZ := 15.9                       # where its vault begins
const VE := 25.0                       # ... and ends

const NOTES := [
	{"kind": "look", "id": "stones", "name": "A round stone in the floor", "say": "Look at the stone", "sub": "There is another six metres on", "p": Vector3(-3.25, 0.05, 0.0), "reach": 2.6, "box": [-3.72, 0.0, -0.47, -2.78, 0.03, 0.47],
		"title": "A round stone", "text": "Black, and a little hollow. A pillar stood on it for four hundred years.\n\nThere are thirty-six of these in the floor. There were forty pillars."},
	{"kind": "look", "id": "caps", "name": "A capital", "say": "Look up", "sub": "Something is missing under it", "p": Vector3(3.25, 1.6, 0.0), "reach": 2.4, "toward": Vector3(3.25, 14.6, 0.0), "box": [2.6, 14.05, -0.65, 3.9, 15.6, 0.65],
		"title": "The roof was never told", "text": "Forty capitals, holding up the roof, on nothing. Where the saw went through somebody has gilded the cut.\n\nThe Order did the sums afterwards. They were correct."},
	{"kind": "look", "id": "tie", "name": "A rope of brass", "say": "Look at the rope", "sub": "Seven turns, and no knot", "p": Vector3(-6.5, 1.7, -9.0), "reach": 2.9, "toward": Vector3(-6.5, 3.8, -9.0), "box": [-7.45, 3.3, -9.95, -5.55, 4.35, -8.05],
		"title": "Seven turns", "text": "Five pillars lean on one another, and this keeps them from discussing it.\n\nIt has no knot. Whoever tied it took the end away with them."},
	{"kind": "look", "id": "worn", "name": "Where the paint has gone", "say": "Put a hand where it is worn", "sub": "It fits", "p": Vector3(5.62, 1.15, -8.6), "reach": 1.9, "like": "forty_shaft", "seek": Vector3(5.56, 7.32, -8.52), "r": 0.3,
		"title": "Worn", "text": "The paint is gone at the height of a hand. Lower down it is gone again, at the height of a smaller one."},
	{"kind": "look", "id": "copy", "name": "A shaft with all its paint", "say": "Look at the paint", "sub": "There is a great deal of it", "p": Vector3(20.25, 1.2, -8.4), "reach": 2.0, "toward": Vector3(20.1, 1.6, -8.6), "like": "forty_copy", "seek": Vector3(20.25, 7.32, -8.25), "r": 0.3,
		"title": "Hardly touched", "text": "This one has kept its paint. Everybody leans on the others.\n\nNobody has been told not to lean on this one."},
	{"kind": "look", "id": "kept", "name": "Four pillars", "say": "Look at the pillars", "sub": "They are holding up the stair", "p": Vector3(3.25, 1.3, 12.0), "reach": 3.4, "first": true, "toward": Vector3(2.6, 1.6, 12.0),
		"title": "The other four", "text": "Nobody ever moved these. The stair needed something to stand on.\n\nSo four of the forty out there are copies. The house has been asked which. It said yes.", "deed": "found"},
	{"kind": "look", "id": "brass", "name": "Brass in the steps", "say": "Look at the brass", "sub": "Pieces of something round", "p": Vector3(0.0, 0.3, 2.6), "reach": 2.8, "toward": Vector3(0.0, 0.4, 3.9),
		"title": "Pieces", "text": "A thread of brass goes over the floor and up nine steps, in pieces that do not meet.\n\nAt noon, on two days of the year, they do."},
	{"kind": "look", "id": "great", "name": "The great window", "say": "Look back", "sub": "The window is over the door", "p": Vector3(0.0, 10.0, 22.4), "reach": 5.0, "wide": 0.7, "view": 60.0, "toward": Vector3(0, 10.35, -15.4), "box": [-2.6, 5.9, -15.6, 2.6, 16.2, -15.1],
		"title": "Level", "text": "From up here one is level with the middle of the wheel.\n\nFrom the door one was not level with anything."},
	{"kind": "look", "id": "hollows", "name": "The White Stair", "say": "Look at the steps", "sub": "They have settled an argument", "p": Vector3(1.75, 1.7, 6.6), "reach": 2.6, "toward": Vector3(1.75, 1.9, 7.2),
		"title": "Two hollows", "text": "Up on the right, down on the left, for eight hundred years, and nobody was ever asked to.\n\nThe middle is as good as new."},
	{"kind": "look", "id": "glasses", "name": "The two glasses", "say": "Look at the glass", "sub": "Twelve hours, about", "p": Vector3(4.85, 1.9, 1.5), "reach": 2.4, "toward": Vector3(4.85, 2.0, 2.16),
		"title": "Two glasses", "text": "One is turned at the Opening and the other at the Closing, so that one of them is always resting.\n\nThey do not agree. The clocks upstairs are set by neither."},
	{"kind": "look", "id": "felt", "name": "Overshoes", "say": "Look at the overshoes", "sub": "Sixty pairs, grey", "p": Vector3(-8.0, 0.4, -14.2), "reach": 2.2,
		"title": "Felt", "text": "They are to be worn over one's boots. Whoever crosses in felt polishes the floor.\n\nIt has never been announced as work."},
	{"kind": "look", "id": "crate", "name": "A crate", "say": "Look at the crate", "sub": "It has come a long way, more than once", "p": Vector3(8.35, 0.5, -13.9), "reach": 2.0,
		"title": "For the Abbot", "text": "Refused twice, under two seals, both of them the Abbot's.\n\nThey do not give the same reason. It ticks."},
	{"kind": "read", "id": "week", "name": "The week", "say": "Read the board", "sub": "The glass stands under today", "p": Vector3(-19.5, 1.7, 14.6), "reach": 3.0, "toward": Vector3(-19.5, 2.5, 15.0),
		"title": "The Week", "pages": ["MANḌĒ. The tithe. Carts at the barn from seven. The clerks are not to be hurried; it has been tried.\n\nṬYŪSḌĒ. The great debate, after the last sitting. The gallery is open. So is the question.\n\nVENSḌĒ. Arms, from two until four, on the drill ground; if it is wet, on the Floor. Children to the front.\n\nTARSḌĒ. The Great Stillness, from the Opening until the Closing. No workshop, no word, and the kitchen serves cold. The wheel is excused.",
			"FIRAIḌĒ. Audiences. Whoever has come farthest is heard first. Bring something to sit on.\n\nSA'ARḌĒ. Market in the ward. Pilgrims are at the lower gate from six.\n\nSANḌĒ. The register is read, and danced where it can be.\n\n(And in another hand:) First week of a quarter. The embassy is in on Firaiḍē, received on Sa'arḍē, and out on Manḍē. Count the spoons."]},
	{"kind": "look", "id": "rack", "name": "A rack of lamps", "say": "Look at the lamps", "sub": "Forty", "p": Vector3(19.5, 1.4, 14.4), "reach": 2.8, "toward": Vector3(19.5, 1.5, 15.0),
		"title": "Forty lamps", "text": "At dusk they go out on the floor, one to each stone, and for as long as it is dark the hall is as it was.\n\nFour go on the lowest step. The novices think it is for luck."},
]

const HOLDS := [
	{"is": "basket", "id": "hal.lost", "p": Vector3(-5.1, 0.0, -14.35), "yaw": 180.0, "w": 0.62, "d": 0.44, "h": 0.42, "name": "What was dropped", "sub": "Between the door and the stair", "says": "People let go of things when they look up. One glove, always the left.",
		"in": [{"name": "In the basket", "sub": "They may have it back", "with": [["scarf", 1], ["flag", 1], ["beads", 1]]}]},
	{"is": "press", "id": "hal.brooms", "p": Vector3(-3.4, 0.0, 14.55), "yaw": 180.0, "w": 1.1, "d": 0.42, "h": 1.7, "name": "The sweepers' cupboard", "sub": "Under forty people's feet, most of the day", "says": "Lamp oil, wax, soap. A list of who swept last, going back further than the cupboard does. On the handle of the oldest broom somebody has burnt a number, 29.",
		"in": [{"name": "Behind the doors", "sub": "It is counted by nobody", "with": [["soap", 2], ["lamp", 1], ["butter", 1]]}]},
]
const LIES := [["broom", 4.02, 0.0, 13.1, 90.0, "Nobody is to hinder whoever is sweeping", 1]]

const HINTS := {
	"Sweep": {"kind": "use", "id": "sweep", "name": "The hall's floor", "sub": "There is a hall's worth of it"},
	"Put on the felt": {"kind": "use", "id": "felts", "name": "A pair of overshoes", "sub": "They fit everybody equally badly"},
	"Take the felt off": {"kind": "use", "id": "feltsoff", "name": "Overshoes", "sub": "Back in the row"},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	# where people walk: in past the wheel on its one side and out on the other, so that it is always at the right hand; to the side doors; to the chapels
	var w := PackedVector4Array()
	for line: Array in [
			[[0.0, -16.0, 1.2], [0.5, -12.6, 1.1], [3.0, -9.6, 1.0], [3.7, -6.0, 1.0], [2.9, -2.6, 1.0], [1.2, 0.4, 1.2], [1.0, 3.2, 1.3]],
			[[0.0, -16.0, 1.2], [-0.5, -12.6, 1.1], [-3.0, -9.6, 1.0], [-3.7, -6.0, 1.0], [-2.9, -2.6, 1.0], [-1.2, 0.4, 1.2], [-1.0, 3.2, 1.3]],
			[[-3.4, -4.6, 0.8], [-14.0, -3.4, 0.9], [-27.0, -3.0, 1.0]], [[3.4, -4.6, 0.8], [14.0, -3.4, 0.9], [27.0, -3.0, 1.0]],
			[[-3.4, -3.4, 0.7], [-14.0, 1.8, 0.8], [-27.0, 3.0, 0.9]], [[3.4, -3.4, 0.7], [14.0, 1.8, 0.8], [27.0, 3.0, 0.9]],
			[[1.2, 0.8, 0.7], [9.0, 1.4, 0.7], [12.2, 6.0, 0.7], [13.0, 16.0, 0.8]], [[-1.2, 0.8, 0.7], [-9.0, 1.4, 0.7], [-12.2, 6.0, 0.7], [-13.0, 16.0, 0.8]]]:
		for j in line.size():
			w.append(Vector4(line[j][0], line[j][1], 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	# (z over a half lifts the pen: the shader draws no piece from there on. UV is the world's metres: the zone stands at z 42)
	for j in w.size():
		w[j] = Vector4(w[j].x, w[j].y + 42.0, w[j].z, w[j].w)
	w.resize(36)
	LsMats.variant(m, "p.oil", "p.forty", {"energy": 0.50, "glow": Vector3(1.0, 0.44, 0.13)})
	LsMats.variant(m, "f.shell", "f.hall", {"rough_mul": 0.62, "rough_add": 0.10, "worn": w, "worn_n": 32, "worn_k": 0.85, "worn_to": Vector2(0.90, -0.20), "worn_rag": 0.6, "slab": Vector2(1.625, 1.5), "org": Vector2(0.0, 42.0)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	_given = 0
	z.set_meta("start", [Vector3(0, 0.1, -13.4), 180.0])
	_floor(k)
	_walls(k, m)
	_roof(k, m)
	for j in 8:      # (thirty-six of the forty shafts are the old ones. The four copies are here, one each in the second, the fourth, the fifth and the seventh)
		P.bundle(k, m, Vector2(AXES[j][0], AXES[j][1]), BEAM, {"yaw": TAU / 10.0 * ((j * 3) % 5), "copies": [[], [3], [], [4], [1], [], [2], []][j]})
	_stair(k, m, z)
	_under(k, m, z)
	_vault(k, m, z)
	_light(k, m, z)
	_noon(k, z)
	_week(k, m, z)
	_forty(k, m, z)
	_felt(k, z)
	_waiting(k, z)
	z.snare(Vector3(WHEEL.x, 0.0, WHEEL.y), 2.3, func() -> void: z.host.call("toast", "One is standing on it", "Nobody says anything. Several people have stopped talking.", 6.0))


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit) -> void:
	k.flat("f.hall", R(-X + 1.15, -Z + 1.15, X - 1.15, Z - 1.15), 0.0)
	k.band("m.bas", R(-X + 0.95, -Z + 0.95, X - 0.95, Z - 0.95), R(-X + 1.15, -Z + 1.15, X - 1.15, Z - 1.15), 0.0)
	k.band("f.hall", R(-X, -Z, X, Z), R(-X + 0.95, -Z + 0.95, X - 0.95, Z - 0.95), 0.0)
	k.sol_floor(R(-X - T, -Z - T - 0.3, X + T, Z + T), 0.0, 0.6)
	# the old forty: a round of black stone in a ring of brass, hollowed a little
	var d := k.part("forty_stone", 0.0)
	d.flat("m.bas", P._disc(0.44, 40), 0.004)
	d.band("m.brass", P._disc(0.475, 40), P._disc(0.44, 40), 0.005)
	for x: float in COLX:
		for zz: float in ROWZ:
			k.put("forty_stone", k.at(Vector3(x, 0, zz)))      # (four of them are under the stair, and so is what stands on them)
	# the wheel nobody walks on
	P.disc_pic(k, "m.mand", Vector3(WHEEL.x, 0.005, WHEEL.y), 2.55, 0.985, 72)
	k.band("m.brass", _ring(2.62, WHEEL), _ring(2.55, WHEEL), 0.006)


static func _ring(r: float, c: Vector2) -> PackedVector2Array:
	var p := P._disc(r, 72)
	for j in p.size():
		p[j] += c
	return p


# ------------------------------------------------------------------ the walls
static func _win(s: float) -> Dictionary:
	return {"s": s, "w": 3.3, "y": 6.0, "h": 9.6, "rise": 6.2, "shut": true}


## the bands round a way through: the Order's gate, which is a parabola and has a black field round it as every door in this valley has
static func gate_bands(k: Kit, run: M.Run, op: Dictionary, s := 1.0) -> void:
	M.band(k, "m.mold", run, op, 0.0, 0.10 * s, -0.10, 0.0)
	M.band(k, "m.black", run, op, 0.10 * s, 0.44 * s, -0.030, 0.0)
	M.band(k, "m.terra", run, op, 0.44 * s, 0.53 * s, -0.075, 0.0)


static func _walls(k: Kit, m: RefCounted) -> void:
	var mid := Vector2.ZERO
	# ---- north: the gate, and seven windows between the beams
	var n := M.Flat.new(Vector2(-X, -Z), Vector2(X, -Z), mid)
	var gate := {"s": X, "w": 4.4, "h": 4.2, "rise": 2.5}
	var great := {"s": X, "w": 5.0, "y": 5.9, "h": 10.3, "rise": 6.9, "shut": true, "fill": "p.sky", "fill_d": 0.68, "net": "x.quarry", "net_d": 0.66, "frame": ["m.beam", 0.16, 0.20, 0.38]}
	var ops: Array = [gate, great]
	for x: float in [-19.5, -13.0, -6.5, 6.5, 13.0, 19.5]:
		ops.append(_win(X + x).merged({"fill": "p.sky", "fill_d": 0.68, "net": "x.quarry", "net_d": 0.66, "frame": ["m.beam", 0.12, 0.18, 0.38]}))
	M.wall(k, "m.wall", n, T, 0.0, TOP, ops, {"revkey": "m.lime", "sillkey": "m.hone", "back": true})
	gate_bands(k, n, gate)
	for j in range(1, ops.size()):
		M.band(k, "m.mold", n, ops[j], 0.0, 0.16, -0.06, 0.0, true)
	for x: float in [-19.5, -13.0, -6.5, 6.5, 13.0, 19.5]:
		for q: Array in [[7.52, 1.30], [10.30, 1.24], [12.78, 0.84], [14.36, 0.42]]:
			k.push(k.at(Vector3(x, q[0], -Z - 0.38)))
			P.wheel(k, q[1], {"key": "m.beam", "d": 0.075, "both": true, "glass": false, "rim": maxf(0.09, float(q[1]) * 0.12)})
			k.pop()
	_great(k, great)
	# ---- south: the great arch, the two chapels, and four windows of clay
	var s := M.Flat.new(Vector2(-X, Z), Vector2(X, Z), mid)
	var arch := {"s": X, "w": 10.0, "y": 4.2, "h": 11.0, "rise": 6.2}
	var ca := {"s": X - 13.0, "w": 2.4, "h": 3.6, "rise": 2.1}
	var cb := {"s": X + 13.0, "w": 2.4, "h": 3.6, "rise": 2.1}
	ops = [arch, ca, cb]
	for x: float in [-19.5, -13.0, 13.0, 19.5]:
		ops.append(_win(X + x).merged({"fill": "m.terrad", "fill_d": 0.30, "deep": 0.30}))
	M.wall(k, "m.wall", s, T, 0.0, TOP, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	M.band(k, "m.mold", s, arch, 0.0, 0.22, -0.16, 0.0)
	M.band(k, "m.glyphs", s, arch, 0.22, 0.60, -0.05, 0.0)
	M.band(k, "m.mold", s, arch, 0.60, 0.74, -0.12, 0.0)
	for q: Dictionary in [ca, cb]:
		gate_bands(k, s, q)
	for j in range(3, ops.size()):
		M.band(k, "m.mold", s, ops[j], 0.0, 0.16, -0.06, 0.0, true)
		_clay(k, s, ops[j])
	# ---- east and west: two doors each, four windows of clay
	for e: float in [-1.0, 1.0]:
		var w := M.Flat.new(Vector2(e * X, -Z), Vector2(e * X, Z), mid)
		var da := {"s": Z - 3.0, "w": 2.6, "h": 3.3, "rise": 1.75}
		var db := {"s": Z + 3.0, "w": 2.6, "h": 3.3, "rise": 1.75}
		ops = [da, db]
		for zz: float in [-9.0, -3.0, 3.0, 9.0]:
			ops.append(_win(Z + zz).merged({"fill": "m.terrad", "fill_d": 0.30, "deep": 0.30}))
		M.wall(k, "m.wall", w, T, 0.0, TOP, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
		for q: Dictionary in [da, db]:
			gate_bands(k, w, q)
		for j in range(2, ops.size()):
			M.band(k, "m.mold", w, ops[j], 0.0, 0.16, -0.06, 0.0, true)
			_clay(k, w, ops[j])
		var gaps := [Vector2(Z - 3.0 - 1.83, Z - 3.0 + 1.83), Vector2(Z + 3.0 - 1.83, Z + 3.0 + 1.83)]
		_dress(k, w, gaps, [])
		for zz: float in ROWZ:
			_pier(k, Transform3D(Basis(Vector3.UP, -e * PI * 0.5), Vector3(e * X, 0, zz)))
	_dress(k, n, [Vector2(X - 2.75, X + 2.75)], [])
	_dress(k, s, [Vector2(X - 14.75, X - 11.25), Vector2(X + 11.25, X + 14.75)], [Vector2(X - 5.76, X + 5.76)])
	for x: float in COLX:
		_pier(k, k.at(Vector3(x, 0, -Z)))
		if absf(x) > 4.0:
			_pier(k, Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, Z)))


## the windows of clay: twelve of the valley's hamlets farm, and each was once asked for its history. This is what they sent. Row by row from the east door round to the west
const GIVERS := [["Shar", 9], ["Tsomo", 4], ["Ngonpo", 14], ["Chumig", 10], ["Shingkha", 8], ["Serpo", 0], ["Nub", 6], ["Lho", 7], ["Jang", 15], ["Nyima", 11], ["Ribo", 13], ["Dongkar", 12]]
static var _given := 0
static func _clay(k: Kit, run: M.Run, op: Dictionary) -> void:
	var g: Array = GIVERS[_given % 12]
	_given += 1
	P.sign_field(k, run, op, 0.30, 1.05, 3, hash(g[0]), g[1])


## the foot of a wall, its band of ochre that shoulders have polished, the frieze and the sill that all the windows stand on. gaps: the doors; whole: what goes up through all
static func _dress(k: Kit, run: M.Run, gaps: Array, whole: Array) -> void:
	P.mould(k, "m.hone", run, 0.0, P.skirting(0.36, 0.07), gaps + whole)
	P.strip(k, "m.saff", run, 0.36, 1.46, 0.012, gaps + whole)
	P.strip(k, "m.black", run, 1.46, 1.56, 0.014, gaps + whole)
	P.mould(k, "m.giltm", run, 1.56, P.rail(0.045, 0.022), gaps + whole)
	P.strip(k, "m.glyph", run, 4.66, 5.4525, 0.022, whole)
	P.mould(k, "m.mold", run, 4.56, P.rail(0.12, 0.07), whole)
	P.mould(k, "m.mold", run, 5.44, P.cornice(0.30, 0.20), whole)


## a pier in white, battered, under the end of a beam: on a wall's face, +z toward the room
static func _pier(k: Kit, xf: Transform3D) -> void:
	k.push(xf)
	k.taper("m.lime", R(-0.44, -0.02, 0.44, 0.44), 0.50, R(-0.35, -0.02, 0.35, 0.26), BEAM - 0.78, {"top": false})
	k.bx("m.hone", -0.50, 0.0, -0.02, 0.50, 0.50, 0.50, 0.03, "nb")
	k.sol_box(-0.46, 0.0, 0.0, 0.46, 3.4, 0.46)
	for q: Array in [[0.0, 0.17, 0.30, 0.40, "m.hone"], [0.17, 0.26, 0.30, 0.52, "m.verd"], [0.43, 0.35, 0.36, 0.86, "m.lacr"]]:      # what the beam rests on: a stone, a block, a longer block
		var y := BEAM - 0.78 + float(q[0])
		k.bx(q[4], -float(q[2]), y, -0.02, float(q[2]), y + float(q[1]), float(q[3]), 0.025, "n")
	k.bx("m.gilt", -0.30, BEAM - 0.30, 0.855, 0.30, BEAM - 0.05, 0.872, 0.0, "n")
	k.pop()


## the great window: one wheel, whose spokes go on to the edge; at noon at the turn of the year it lies on the foot of the stair
static func _great(k: Kit, op: Dictionary) -> void:
	var c := Vector2(0, 10.35)
	k.push(k.at(Vector3(c.x, c.y, -Z - 0.38)))
	P.wheel(k, 2.02, {"key": "m.beam", "d": 0.10, "both": true, "glasskey": "m.gilt", "rim": 0.25})
	for j in 8:
		var a := TAU * j / 8.0
		var d := Vector2(-sin(a), cos(a))
		var l := 2.0
		while l < 9.0:
			var q := c + d * l
			if q.y < float(op["y"]) + 0.05 or absf(q.x) > float(op["w"]) * 0.5 - 0.05 or q.y > M.top(op, 0.0, q.x) - 0.05:
				break
			l += 0.02
		k.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		k.bx("m.beam", -0.075, 2.0, -0.07, 0.075, l, 0.07, 0.012, "tb")
		k.pop()
	k.pop()
	for q: Array in [[0.0, 14.02, 0.92], [-1.42, 6.95, 0.80], [1.42, 6.95, 0.80]]:
		k.push(k.at(Vector3(q[0], q[1], -Z - 0.38)))
		P.wheel(k, q[2], {"key": "m.beam", "d": 0.065, "both": true, "glass": false, "rim": 0.11, "lobes": false})
		k.pop()


# ------------------------------------------------------------------ the roof
static func _roof(k: Kit, m: RefCounted) -> void:
	k.flat("m.beam", R(-X, -Z, X, Z), TOP, false)
	k.flat("m.kund", R(-3.02, -Z, 3.02, Z), TOP - 0.012, false)      # (over the way one walks they painted it)
	var j0 := k.part("hal_joist", 0.0)
	j0.bx("m.beam", -0.07, -0.18, -Z, 0.07, 0.0, Z, 0.0, "tns")
	for j in 80:
		k.put("hal_joist", k.at(Vector3(-25.675 + 0.65 * j, TOP, 0)))
	for zz: float in ROWZ:      # over them the five rows
		k.bx("m.lacr", -X, BEAM + 0.80, zz - 0.17, X, TOP - 0.18, zz + 0.17, 0.02, "tew")
	for zz: float in [-9.0, -3.0, 3.0, 9.0]:
		k.bx("m.beam", -X, BEAM + 0.95, zz - 0.11, X, TOP - 0.18, zz + 0.11, 0.015, "tew")
	var b := k.part("hal_beam", 0.0)      # and the eight that carry it all: thirty metres each, painted on both sides
	b.bx("m.lacr", -0.23, 0.0, -Z, 0.23, 0.80, Z, 0.025, "tns")
	for e: float in [-1.0, 1.0]:
		b.quad("m.kund", Vector3(e * 0.236, 0.16, -Z), Vector3(e * 0.236, 0.16, Z), Vector3(e * 0.236, 0.64, Z), Vector3(e * 0.236, 0.64, -Z), Vector3(e, 0, 0))
		for y: float in [0.13, 0.64]:
			b.bx("m.giltm", minf(e * 0.23, e * 0.25), y, -Z, maxf(e * 0.23, e * 0.25), y + 0.035, Z, 0.0, "nswe".replace("e" if e > 0.0 else "w", ""))
	b.bx("m.giltm", -0.12, -0.006, -Z, 0.12, 0.0, Z, 0.0, "tns")
	var cap := P.pendant_capital(k, m)
	for x: float in COLX:
		k.put("hal_beam", k.at(Vector3(x, BEAM, 0)))
		for zz: float in ROWZ:
			k.put(cap, k.at(Vector3(x, BEAM, zz)))
	# the plate along the head of the walls
	for e: float in [-1.0, 1.0]:
		k.bx("m.lacr", minf(e * X, e * (X - 0.34)), BEAM + 0.80, -Z, maxf(e * X, e * (X - 0.34)), TOP, Z, 0.02, "tns" + ("e" if e > 0.0 else "w"))
		k.bx("m.lacr", -X, TOP - 0.46, minf(e * Z, e * (Z - 0.30)), X, TOP, maxf(e * Z, e * (Z - 0.30)), 0.02, "tew" + ("s" if e > 0.0 else "n"))


# ------------------------------------------------------------------ the stair
## where the j-th riser stands, and how wide the stair is there (half)
static func riser(j: int) -> float:
	return Z0 + RUN * j + (LAND if j > 17 else 0.0) + (LAND if j > 35 else 0.0)


static func half(z: float) -> float:
	return lerpf(4.62, 4.55, (z - Z0) / 12.0) if z < Z else lerpf(4.98, 3.92, clampf((z - VZ) / (VE - VZ), 0.0, 1.0))


static func _dip(x: float) -> float:      # (up on the one side and down on the other, for eight hundred years)
	return 0.021 * (exp(-pow((x - 1.75) / 0.75, 2.0)) + exp(-pow((x + 1.75) / 0.75, 2.0)))


static func _stair(k: Kit, m: RefCounted, z: Node3D) -> void:
	var N := 18
	for j in 54:
		var a := riser(j)
		var b := riser(j + 1) if j < 53 else VE + 0.42
		var y := RISE * (j + 1)
		var w := half(a)
		for i in N:
			var x0 := -w + 2.0 * w * i / N
			var x1 := -w + 2.0 * w * (i + 1) / N
			var d0 := _dip(x0)
			var d1 := _dip(x1)
			var nz := Vector3(0, 0, -1)
			var up := Vector3.UP
			M.q4(k, "m.white", [Vector3(x0, y - RISE - 0.02, a), Vector3(x1, y - RISE - 0.02, a), Vector3(x1, y - 0.022 - d1, a), Vector3(x0, y - 0.022 - d0, a)], [nz, nz, nz, nz],
				[Vector2(x0, -y + RISE + 0.02), Vector2(x1, -y + RISE + 0.02), Vector2(x1, -y + 0.022), Vector2(x0, -y + 0.022)])
			M.q4(k, "m.white", [Vector3(x0, y - 0.022 - d0, a), Vector3(x1, y - 0.022 - d1, a), Vector3(x1, y - d1, a + 0.022), Vector3(x0, y - d0, a + 0.022)], [nz, nz, up, up],
				[Vector2(x0, a), Vector2(x1, a), Vector2(x1, a + 0.03), Vector2(x0, a + 0.03)])
			M.q4(k, "m.white", [Vector3(x0, y - d0, a + 0.022), Vector3(x1, y - d1, a + 0.022), Vector3(x1, y - d1 * 0.35, b), Vector3(x0, y - d0 * 0.35, b)], [up, up, up, up],
				[Vector2(x0, a + 0.03 + y), Vector2(x1, a + 0.03 + y), Vector2(x1, b + y), Vector2(x0, b + y)])
	# for the feet: a slab under each flight and each landing (there is a room below)
	for f in 3:
		var a := riser(18 * f)
		var b := riser(18 * f + 17)
		var ya := 3.0 * f
		var w := half(a)
		var pts := PackedVector3Array()
		for x: float in [-w, w]:
			pts.append_array(PackedVector3Array([Vector3(x, ya, a - RUN * 0.5), Vector3(x, maxf(0.0, ya - 0.3), a), Vector3(x, ya + 2.55, b + RUN), Vector3(x, ya + 3.0, b)]))
		k.sol_hull(pts)
		var e: float = riser(18 * f + 18) if f < 2 else VE + 0.42
		k.sol_box(-w, ya + 2.55, b - 0.01, w, ya + 3.0, e + 0.2)
	# ---- its two sides in the hall: a wall one can lean on, and a rail of brass on it. In the east one there is a door
	for e: float in [-1.0, 1.0]:
		var at: Array = [2.42, Z0, riser(17), riser(18) - 0.05, Z + 0.02]
		if e > 0.0:
			at.append_array([DOOR.x, DOOR.y])
			at.sort()
		for j in at.size() - 1:
			var a := Vector2(at[j], coping(at[j]))
			var b := Vector2(at[j + 1], coping(at[j + 1]))
			var xa := half(maxf(a.x, Z0))
			var xb := half(maxf(minf(b.x, Z - 0.01), Z0))
			var y0 := DOOR_H if e > 0.0 and a.x > DOOR.x - 0.01 and b.x < DOOR.y + 0.01 else 0.0
			var A := func(p: Vector2, x: float, y: float) -> Vector3: return Vector3(e * x, y, p.x)
			# the outside, down to the floor; the inside, down to the steps, and from under them to the floor again; the coping
			k.face("m.lime", PackedVector3Array([A.call(a, xa + 0.36, y0), A.call(b, xb + 0.36, y0), A.call(b, xb + 0.36, b.y - 0.13), A.call(a, xa + 0.36, a.y - 0.13)]), Vector3(e, 0, 0))
			k.face("m.white", PackedVector3Array([A.call(a, xa, maxf(0.0, a.y - 1.5)), A.call(b, xb, maxf(0.0, b.y - 1.5)), A.call(b, xb, b.y - 0.13), A.call(a, xa, a.y - 0.13)]), Vector3(-e, 0, 0))
			if b.y > 1.9:
				k.face("m.wall", PackedVector3Array([A.call(a, xa, minf(y0, maxf(0.0, a.y - 1.25))), A.call(b, xb, y0), A.call(b, xb, maxf(y0, b.y - 1.30)), A.call(a, xa, maxf(y0, a.y - 1.30))]), Vector3(-e, 0, 0))
			P.slope(k, "m.hone", A.call(a, xa + 0.18, a.y - 0.065), A.call(b, xb + 0.18, b.y - 0.065), 0.46, 0.13, j == 0)
			P.slope(k, "m.terra", A.call(a, xa + 0.365, a.y - 0.40), A.call(b, xb + 0.365, b.y - 0.40), 0.05, 0.11, false)
			var pts := PackedVector3Array()
			for q: Array in [[a, xa], [b, xb]]:
				for x: float in [q[1], float(q[1]) + 0.36]:
					pts.append(A.call(q[0], x, y0))
					pts.append(A.call(q[0], x, (q[0] as Vector2).y))
			k.sol_hull(pts)
		P.mould(k, "m.hone", M.Flat.new(Vector2(e * (half(Z0) + 0.36), 2.62), Vector2(e * (half(Z - 0.01) + 0.36), Z), Vector2(e * 20.0, 9.0)), 0.0, P.skirting(0.36, 0.06),
			[Vector2(DOOR.x - 2.62 - 0.2, DOOR.y - 2.62 + 0.2)] if e > 0.0 else [])
		for q: Array in [[4.75, 0], [6.05, 6], [7.35, 4], [8.65, 13], [9.95, 5], [11.25, 15], [12.55, 9], [13.85, 1]]:      # eight signs go up it with whoever goes up it
			var y := coping(q[0]) - 1.02
			k.put(P.sigil(k, q[1], "m.lime"), Transform3D(Basis(Vector3.UP, e * PI * 0.5) * Basis.from_scale(Vector3.ONE * 0.82), Vector3(e * (half(q[0]) + 0.362), y, q[0])))
		var line: Array = [Vector2(2.42, coping(2.42)), Vector2(Z0, coping(Z0)), Vector2(riser(17), coping(riser(17))), Vector2(riser(18) - 0.05, coping(riser(18) - 0.05)), Vector2(Z + 0.02, coping(Z + 0.02))]
		var rail := PackedVector3Array()
		for q: Vector2 in line:
			rail.append(Vector3(e * (half(maxf(minf(q.x, Z - 0.01), Z0)) - 0.10), q.y - 0.10, q.x + 0.05))
		k.tube("m.brass", rail, 0.028, 8, true)
		# what stands at its foot
		k.bx("m.white", minf(e * 4.42, e * 5.28), 0.0, 1.72, maxf(e * 4.42, e * 5.28), 1.20, 2.60, 0.03, "b")
		k.bx("m.hone", minf(e * 4.36, e * 5.34), 1.20, 1.66, maxf(e * 4.36, e * 5.34), 1.30, 2.66, 0.03, "b")
		k.sol_box(minf(e * 4.42, e * 5.28), 0.0, 1.72, maxf(e * 4.42, e * 5.28), 1.3, 2.60)
		k.push(k.at(Vector3(e * 4.85, 1.30, 2.16)))
		P.hourglass(k, 1.42, 0.27, {"glass": "m.bulb", "full": 0.62 if e < 0.0 else 0.0, "posts": 4})
		k.pop()


## the head of the wall at its side
const DOOR := Vector2(11.55, 12.55)      # (in it, on the east: where from, where to)
const DOOR_H := 2.05
static func coping(z: float) -> float:
	if z < Z0:
		return 1.12
	if z < riser(17):
		return lerpf(1.14, 3.94, (z - Z0) / (riser(17) - Z0))
	if z < riser(18) - 0.05:
		return lerpf(3.94, 3.97, (z - riser(17)) / (riser(18) - 0.05 - riser(17)))
	return 3.97 + (z - riser(18) + 0.05) * RISE / RUN


## the underside of the steps
static func under(z: float) -> float:
	if z < riser(17):
		return maxf(0.02, (z - Z0) * RISE / RUN - 0.36)
	if z < riser(18):
		return 2.52
	return 3.0 + (z - riser(18)) * RISE / RUN - 0.36


## UNDER THE STAIR: where the brooms are, and four pillars that nobody ever moved. They hold two beams, and the beams the stair
static func _under(k: Kit, m: RefCounted, z: Variant) -> void:
	var at: Array = [4.0, 5.5, 7.0, riser(17), riser(18), 12.4, Z]
	for j in at.size() - 1:
		var a: float = at[j]
		var b: float = at[j + 1]
		var nn := Vector3(0, -(b - a), under(b) - under(a)).normalized()
		k.face("m.plank", PackedVector3Array([Vector3(-half(a), under(a), a), Vector3(half(a), under(a), a), Vector3(half(b), under(b), b), Vector3(-half(b), under(b), b)]), nn)
	k.bx("m.lime", -4.56, 4.15, Z - 0.03, 4.56, under(Z) + 0.2, Z + 0.02, 0.0, "sewtb")
	k.face("m.wall", PackedVector3Array([Vector3(-half(4.9), 0, 4.9), Vector3(half(4.9), 0, 4.9), Vector3(half(4.9), under(4.9) + 0.02, 4.9), Vector3(-half(4.9), under(4.9) + 0.02, 4.9)]), Vector3.BACK)
	for q: Array in [[6.0, 0.24], [12.0, 0.34]]:
		var y := under(q[0]) - 0.03
		k.bx("m.beamd", -half(q[0]), y - float(q[1]), float(q[0]) - 0.17, half(q[0]), y, float(q[0]) + 0.17, 0.02, "ew")
		var h := y - float(q[1])
		var nm := "kept_%d" % roundi(h * 100.0)
		var mk := LsMats.shaft(m, "sh.kept", 3.0, 0.29, 0.0, {"hands_k": 0.0, "smoke": 0.0, "plain": true})
		if not k.has_part(nm):
			var p := k.part(nm, 0.0)
			p.lathe("m.gilt", PackedVector2Array([Vector2(0.40, 0.0), Vector2(0.40, 0.07), Vector2(0.40, 0.07), Vector2(0.36, 0.11), Vector2(0.30, 0.13)]), 28)
			p.lathe(mk, PackedVector2Array([Vector2(0.295, 0.0), Vector2(0.285, h)]), 28)
		for x: float in [-3.25, 3.25]:
			k.put(nm, k.at(Vector3(x, 0.004, q[0])))
			k.sol_cyl(Vector3(x, 0, q[0]), 0.33, maxf(h, 0.5))
	var low := PackedVector3Array()      # (too low for anybody from here on. It has the slope of the flight over it: as a box it stood out through the steps, and nobody could go up)
	for x: float in [-4.5, 4.5]:
		for q: Vector2 in [Vector2(4.0, 0.0), Vector2(4.0, 0.25), Vector2(6.6, 1.55), Vector2(7.4, 1.75), Vector2(7.4, 0.0)]:
			low.append(Vector3(x, q.y, q.x))
	k.sol_hull(low)
	# its door, small, in the east side
	var x0 := half(DOOR.x)
	for q: float in [DOOR.x, DOOR.y]:
		k.face("m.hone", PackedVector3Array([Vector3(x0, 0, q), Vector3(x0 + 0.37, 0, q), Vector3(x0 + 0.37, DOOR_H, q), Vector3(x0, DOOR_H, q)]), Vector3(0, 0, 1.0 if q == DOOR.x else -1.0))
	k.face("m.hone", PackedVector3Array([Vector3(x0, DOOR_H, DOOR.x), Vector3(x0 + 0.37, DOOR_H, DOOR.x), Vector3(x0 + 0.37, DOOR_H, DOOR.y), Vector3(x0, DOOR_H, DOOR.y)]), Vector3.DOWN)
	var xf := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x0 + 0.36, 0, (DOOR.x + DOOR.y) * 0.5))
	k.push(xf)
	P.case(k, DOOR.y - DOOR.x, DOOR_H, {"b": 0.13, "hood": false})
	k.pop()
	P.door(z, "Under", Transform3D(xf.basis, Vector3(x0 + 0.20, 0, (DOOR.x + DOOR.y) * 0.5)), DOOR.y - DOOR.x, DOOR_H, {"one": true, "key": "m.timb", "strap": "m.iron", "ring": false, "sound": 0.35})
	# what is kept there
	var b := k.part("hal_broom", 26.0)
	Wares.draw("broom", b)
	for j in 11:
		k.put("hal_broom", Transform3D(Basis(Vector3.BACK, -PI * 0.5 + 0.05 * sin(j * 2.3)), Vector3(-1.55 + 0.36 * j + 0.03 * sin(j * 5.0), 1.12, Z - 0.09)))
	k.bx("m.timb", -1.9, 1.62, Z - 0.035, 2.6, 1.70, Z, 0.006, "s")
	for q: Array in [[-0.6, 9.0, "c.grey"], [0.25, 8.75, "c.dark"], [-1.35, 8.8, "c.grey"]]:
		k.put(P.basket(k, 0.24, 0.34), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.24, 0.5)
	k.put(P.stool(k), k.at(Vector3(1.6, 0, 9.6)))
	k.sol_cyl(Vector3(1.6, 0, 9.6), 0.2, 0.46)
	k.put(P.jar(k, 0.17, 0.40), k.at(Vector3(-4.05, 0, 12.8)))
	k.put(P.jar(k, 0.14, 0.34), k.at(Vector3(-4.1, 0, 13.3)))
	k.sol_box(-4.4, 0.0, 12.55, -3.85, 0.5, 13.5)
	k.push(k.at(Vector3(1.95, 0.0, 10.3), 0.5))
	k.put(P.cushion(k, "c.maro"), k.at(Vector3.ZERO))
	k.pop()
	k.put(P.lantern(k, 0.55, 0.13, 0.32), k.at(Vector3(0.4, under(12.0) - 0.36, 12.0)))
	z.omni(Vector3(0.4, 1.95, 12.0), Color(1.0, 0.70, 0.40), 0.85, 6.0, {"att": 1.3, "fog": 0.4})


## where the great wheel's shadow lies at noon on the day the year turns, in brass: over the floor and up the steps, wherever that is. On two days it fits
static func _noon(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var s: Dictionary = (host.get("model") as RefCounted).call("sky_state", host.get("site"), 12.0, 0.0)
	var lamp: Vector3 = Vector3(0, 10.8, -Z - 0.4) + (s["sunDir"] as Vector3) * 150.0      # (ls_zone.gd FAR)
	var top := func(zz: float) -> float:
		if zz < Z0:
			return 0.0
		for j in 54:
			if zz < riser(j + 1):
				return RISE * (j + 1)
		return 9.0
	var down := func(p: Vector3) -> Array:      # (where a ray by p comes down, and whether on the flat)
		var d := (p - lamp).normalized()
		var q := p
		for i in 6000:
			var n := q + d * 0.006
			if n.y <= float(top.call(n.z)):
				return [n, float(top.call(q.z)) == float(top.call(n.z))]
			q = n
		return [q, true]
	var lines: Array = []
	for r: float in [1.77, 2.02]:
		var l: Array = []
		for j in 181:
			var a := TAU * j / 180.0
			l.append(Vector3(cos(a) * r, 10.35 + sin(a) * r, -Z - 0.38))
		lines.append(l)
	for j in 8:
		var a := TAU * j / 8.0
		var d := Vector3(sin(a), cos(a), 0)
		for e: float in [-0.055, 0.055]:
			var l: Array = []
			for i in 27:
				l.append(Vector3(0, 10.35, -Z - 0.38) + d * lerpf(0.36, 1.76, i / 26.0) + Vector3(d.y, -d.x, 0) * e)
			lines.append(l)
	for l: Array in lines:
		var was: Array = []
		for p: Vector3 in l:
			var q: Array = down.call(p)
			if not was.is_empty() and bool(q[1]) == bool(was[1]):
				var a: Vector3 = was[0]
				var b: Vector3 = q[0]
				if bool(q[1]) and absf(a.y - b.y) < 0.02 or not bool(q[1]) and absf(a.z - b.z) < 0.02:
					var n := Vector3.UP if bool(q[1]) else Vector3(0, 0, -1)
					var w := (b - a).cross(n).normalized() * 0.019
					var u := n * 0.003 - Vector3(0, _dip(a.x) if bool(q[1]) else 0.0, 0)
					k.quad("m.brass", a - w + u, b - w + u, b + w + u, a + w + u, n)
			was = q


## the week's board: seven leaves of black lacquer under one hood, and a glass that a novice moves every morning
static func _week(k: Kit, m: RefCounted, z: Variant) -> void:
	var f := Transform3D(Basis(Vector3.UP, PI), Vector3(-19.5, 0, Z))
	k.push(f)
	k.bx("m.lacr", -2.25, 1.02, 0.0, 2.25, 1.14, 0.20, 0.02, "n")
	k.bx("m.lacr", -2.25, 3.62, 0.0, 2.25, 3.74, 0.16, 0.02, "n")
	P.eaves(k, 2.35, 3.74, 0.34, "m.verd")
	for j in 7:
		var x := -1.83 + 0.61 * j
		k.bx("m.lack", x - 0.27, 1.20, 0.02, x + 0.27, 3.56, 0.055, 0.012, "n")
		for y: float in [1.235, 3.525]:
			k.bx("m.gilt", x - 0.235, y - 0.006, 0.055, x + 0.235, y + 0.006, 0.0585, 0.0, "n")
		k.push(k.at(Vector3(x, 3.24, 0.055)))      # its sign: scales, two sides, arms, stillness, somebody, a market's rings, the wheel
		k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.36), Vector3.ZERO))
		k.put(P.sigil(k, [2, 1, 11, 4, 3, 0, 5][j], "m.gilt", false), Transform3D.IDENTITY)
		k.pop()
		k.pop()
		for i in 7:      # the hours of it, on pegs: what is not as on other days hangs in red
			var h := absi(hash([j, i, "week"]))
			var special: bool = i in [[1, 2], [4], [4, 5], [0, 1, 2, 3, 4, 5, 6], [2, 3, 4], [0, 1, 2, 3], [1, 2, 5]][j]
			k.put(_tally(k, "m.lacr" if special else ("m.pale" if h % 3 else "m.verd")), k.at(Vector3(x + 0.006 * (h % 5 - 2), 2.86 - 0.235 * i, 0.058)))
	k.pop()
	k.sol_box(-21.8, 0.9, Z - 0.22, -17.2, 3.8, Z)
	var g := Kit.new()
	P.hourglass(g, 0.23, 0.05, {"full": 0.5, "seg": 16})
	var gl: Node3D = z.mover("Today", g, f * Transform3D(Basis.IDENTITY, Vector3(0, 1.14, 0.12)))
	z.set_meta("week", func(wd: int, _h: float) -> void: gl.position = f * Vector3(-1.83 + 0.61 * wd, 1.14, 0.12))


static func _tally(k: Kit, key: String) -> String:
	var nm := "tally_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		p.bx(key, -0.17, -0.082, 0.0, 0.17, 0.066, 0.014, 0.006, "n")
		p.bx("m.brass", -0.006, 0.050, 0.0, 0.006, 0.062, 0.030, 0.0, "n")
		p.bx("m.gilt" if key != "m.pale" else "m.beam", -0.115, -0.014, 0.014, 0.115, -0.002, 0.0152, 0.0, "n")
		p.bx("m.gilt" if key != "m.pale" else "m.beam", -0.115, -0.046, 0.014, 0.05, -0.034, 0.0152, 0.0, "n")
	return nm


## THE FORTY LAMPS: an hourglass of oiled paper as high as a knee. By day all forty stand in their rack, dark; when the light goes there is one on every stone
static func _glass40(k: Kit, on: bool) -> String:
	var nm := "forty_lamp" + ("_lit" if on else "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var prof := PackedVector2Array()
	for j in 15:
		var q := 2.0 * j / 14.0 - 1.0
		prof.append(Vector2(0.155 * (0.40 + 0.60 * q * q), 0.05 + 0.50 * j / 14.0))
	p.lathe("p.forty" if on else "m.parch", prof, 20)
	for y: float in [0.03, 0.57]:
		p.lathe("m.brassl", PackedVector2Array([Vector2(0.0, y - 0.022), Vector2(0.162, y - 0.022), Vector2(0.170, y), Vector2(0.162, y + 0.022), Vector2(0.0, y + 0.022)]), 20)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.063, 0.285), Vector2(0.072, 0.30), Vector2(0.063, 0.315)]), 16)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.158, 0.03, sin(a) * 0.158), Vector3(cos(a) * 0.158, 0.57, sin(a) * 0.158)]), 0.005, 5)
	return nm


static func _forty(k: Kit, m: RefCounted, z: Variant) -> void:
	var f := Transform3D(Basis(Vector3.UP, PI), Vector3(19.5, 0, Z))
	k.push(f)
	for x: float in [-1.98, 1.98]:
		k.bx("m.timb", x - 0.05, 0.0, 0.02, x + 0.05, 3.70, 0.50, 0.012)
	for j in 5:
		k.bx("m.timb", -1.94, 0.22 + 0.70 * j, 0.02, 1.94, 0.27 + 0.70 * j, 0.50, 0.008)
	k.bx("m.timb", -2.06, 3.70, 0.0, 2.06, 3.78, 0.54, 0.014, "n")
	k.pop()
	k.sol_box(17.45, 0.0, Z - 0.52, 21.55, 3.8, Z)
	var day := Kit.new()
	for j in 40:
		day.put(_glass40(day, false), f * Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(-1.68 + 0.48 * (j % 8), 0.27 + 0.70 * (j / 8), 0.27)))
	var night := Kit.new()
	var n := 0
	for x: float in COLX:
		for zz: float in ROWZ:
			if absf(x) < 4.0 and zz > 3.0:
				night.put(_glass40(night, true), night.at(Vector3([-2.7, -0.9, 0.9, 2.7][n % 4], RISE, Z0 + 0.17)))
				n += 1
			else:
				night.put(_glass40(night, true), night.at(Vector3(x, 0.004, zz), x + zz))
	var a: Node3D = z.mover("LampsIn", day)
	var b: Node3D = z.mover("LampsOut", night)
	var host: Node = z.host
	var show := func() -> void:
		var out := float(host.get("day_now")) < 0.42
		a.visible = not out
		b.visible = out
	show.call()
	z.tick(func(_dt: float) -> void: show.call())
	z.lit(z.omni(Vector3(0, 3.0, -Z - 0.75), Color(1.0, 0.76, 0.50), 0.9, 4.5, {"att": 1.0, "fog": 0.0, "nogi": true, "stands": "the lantern in the Asking, behind the stone", "name": "Gate"}), "night", 0.0)
	for q: Array in [[-19.5, -9.0], [-6.5, -9.0], [6.5, -9.0], [19.5, -9.0], [-19.5, 6.0], [-9.0, 4.0], [9.0, 4.0], [19.5, 6.0]]:      # (four stones to a lamp)
		z.lit(z.omni(Vector3(q[0], 0.8, q[1]), Color(1.0, 0.66, 0.34), 1.5, 9.5, {"att": 0.9, "fog": 0.5, "spec": 0.25}), "night", 0.0)


## felt, for over one's boots: whoever crosses in it has done some of the polishing
static func _felt(k: Kit, z: Variant) -> void:
	k.push(k.at(Vector3(-7.4, 0, -Z)))
	k.bx("m.timb", -1.9, 0.0, 0.02, -1.84, 0.62, 0.46, 0.008)
	k.bx("m.timb", 1.84, 0.0, 0.02, 1.9, 0.62, 0.46, 0.008)
	for y: float in [0.06, 0.33]:
		k.bx("m.timb", -1.84, y, 0.02, 1.84, y + 0.03, 0.44, 0.005)
	k.bx("m.timb", -1.94, 0.60, 0.0, 1.94, 0.655, 0.48, 0.010)
	for r in 2:
		for j in 28:
			var h := absi(hash([r, j, "felt"]))
			if h % 9 == 0:
				continue
			k.put(P.overshoe(k), Transform3D(Basis(Vector3.UP, 0.10 * (float(h % 21) / 10.0 - 1.0)), Vector3(-1.75 + 0.1296 * j, 0.09 + 0.27 * r, 0.09 + 0.02 * float(h % 4))))
	k.pop()
	k.sol_box(-9.4, 0.0, -Z, -5.4, 0.66, -Z + 0.5)
	var host: Node = z.host
	z.use(Vector3(-7.0, 0.5, -Z + 0.5), "Put on the felt", func(_c: Dictionary) -> bool:
		host.call("set_flag", "felt")
		host.call("sound", "cloth", Vector3(-7.0, 31.4, 27.6), 0.7)
		host.call("toast", "Felt", "One slides a little. So does everybody.", 6.0)
		return true, {"when": func() -> bool: return not bool(host.call("has", "felt")), "reach": 1.9})
	# the broom: the whole of this floor, by whoever has one
	z.use(Vector3(-3.4, 0.0, -10.6), "Sweep", func(_c: Dictionary) -> bool:
		host.call("pass_time", 0.75, "Swept", "Nobody said thank you. Somebody at the side door has unhooked the rope.", func() -> void: host.call("set_flag", "swept"))
		return true, {"when": func() -> bool: return bool(host.call("carries", "broom")) and not bool(host.call("has", "swept")), "reach": 4.2, "toward": Vector3(-3.4, 0.0, -10.6)})


## what people put down here while they wait: benches in the bays, and at the door what they have come with
static func _waiting(k: Kit, _z: Variant) -> void:
	for e: float in [-1.0, 1.0]:
		for zz: float in [-9.0, 9.0]:
			k.put(P.bench(k, 3.6, "m.timb", 0.42), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(e * (X - 0.62), 0, zz)))
			k.sol_box(minf(e * (X - 0.40), e * (X - 0.85)), 0.0, zz - 1.8, maxf(e * (X - 0.40), e * (X - 0.85)), 0.455, zz + 1.8)
	k.push(k.at(Vector3(7.9, 0, -Z + 0.42)))
	k.put(P.crate(k, 0.74, 0.58, 0.56), k.at(Vector3(0.45, 0, 0.10), 0.12))
	for q: Array in [[-0.10, 0.36], [0.14, 0.30]]:      # (two seals on it, both the Abbot's)
		k.push(Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.BACK, float(q[0])), Vector3(0.45 + float(q[0]) + 0.034, q[1], 0.10 + 0.293 - float(q[0]) * 0.12)))
		k.lathe_z("m.redd", Vector3.ZERO, 0.052, 0.014, 18)
		k.pop()
	k.put(P.chest(k, 0.95, 0.50, 0.48), k.at(Vector3(-1.05, 0, 0.0), -0.06))
	k.put(P.pack(k), k.at(Vector3(-0.32, 0, 0.12), 0.3))
	k.put(P.pack(k, "c.grey", "c.wool"), k.at(Vector3(1.38, 0, 0.05), -0.4))
	k.put(P.pack(k, "c.dark", "c.saff"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(-1.0, 0.485, 0.02)))
	k.put(P.basket(k, 0.24, 0.34), k.at(Vector3(1.86, 0, 0.12)))
	k.tube("m.timb", PackedVector3Array([Vector3(-1.72, 0.0, 0.16), Vector3(-1.78, 1.55, -0.36)]), 0.016, 7, true)
	k.tube("m.timb", PackedVector3Array([Vector3(-1.86, 0.0, 0.20), Vector3(-1.82, 1.38, -0.36)]), 0.017, 7, true)
	k.pop()
	k.sol_box(6.3, 0.0, -Z, 10.0, 0.6, -Z + 0.8)


## the vault it goes up into: brick from here on, as every chapterhouse is. It narrows by two metres and comes down, so that from below it looks longer than it is
static func spring(z: float) -> float:
	return lerpf(9.0, 11.1, clampf((z - VZ) / (VE - VZ), 0.0, 1.0))


static func crown(z: float) -> float:
	return lerpf(15.2, 14.75, clampf((z - VZ) / (VE - VZ), 0.0, 1.0))


static func _vault(k: Kit, m: RefCounted, zn: Node3D) -> void:
	var rows := 10
	for e: float in [-1.0, 1.0]:      # the walls
		for j in rows:
			var a := lerpf(VZ, VE, float(j) / rows)
			var b := lerpf(VZ, VE, float(j + 1) / rows)
			k.face("m.brick", PackedVector3Array([Vector3(e * (half(a) + 0.02), 4.2, a), Vector3(e * (half(b) + 0.02), 4.2, b), Vector3(e * (half(b) + 0.02), spring(b), b), Vector3(e * (half(a) + 0.02), spring(a), a)]), Vector3(-e, 0, 0))
		var pts := PackedVector3Array()
		for q: float in [VZ, VE]:
			for y: float in [3.0, 13.0]:
				pts.append(Vector3(e * (half(q) + 0.02), y, q))
				pts.append(Vector3(e * (half(q) + 0.9), y, q))
		k.sol_hull(pts)
		# a string along the springing, and a rail
		var s := PackedVector3Array()
		var h := PackedVector3Array()
		for j in 7:
			var q := lerpf(VZ, VE, j / 6.0)
			s.append(Vector3(e * (half(q) - 0.02), spring(q), q))
		for j in [33, 35, 36, 53]:
			h.append(Vector3(e * (half(riser(j)) - 0.12), RISE * (j + 1) + 0.92, riser(j)))
		k.tube("m.mold", s, 0.085, 8)
		k.tube("m.brass", h, 0.028, 8, true)
	var sh: Array = []
	for j in rows + 1:
		var q := lerpf(VZ, VE, float(j) / rows)
		var row := PackedVector3Array()
		for c in 33:
			var t := -1.0 + 2.0 * c / 32.0
			row.append(Vector3(t * (half(q) + 0.02), lerpf(spring(q), crown(q), 1.0 - t * t), q))
		sh.append(row)
	k.sheet("m.brick", sh, false, 1.0, false, true)
	for q: float in [VZ + 0.30, 18.95, 21.95, VE - 0.30]:      # four ribs in white, on their own piers
		M.rib(k, "m.lime", Vector3(0, spring(q), q), Vector3.RIGHT, 2.0 * half(q) - 0.44, crown(q) - spring(q) - 0.22, 0.56, 0.24, {"feet": spring(q) - 4.4, "line": "m.terra"})
	# the end: the way out into the Round
	var c := half(VE) + 0.02
	var op := {"s": c, "w": 5.0, "y": 9.0, "h": 4.9, "rise": 3.1}
	M.tympanum(k, "m.brick", Vector2(0, VE), Vector2.RIGHT, Vector2(0, 0), 2.0 * c, spring(VE), crown(VE) - spring(VE), 8.9, [op], {"revkey": "m.lime", "sillkey": "m.hone", "t": 0.42})
	gate_bands(k, M.Flat.new(Vector2(-c, VE), Vector2(c, VE), Vector2.ZERO), op, 0.8)


# ------------------------------------------------------------------ the light
static func _light(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	var sky := Color(0.76, 0.86, 1.0)
	z.lit(z.area(Vector3(0, 10.8, -Z + 0.06), Vector3(0, -0.12, 1), 4.6, 9.6, sky, 0.55, 34.0, {"spec": 0.5, "fog": 0.8}), "day", 0.02)
	for x: float in [-19.5, -13.0, -6.5, 6.5, 13.0, 19.5]:
		z.lit(z.area(Vector3(x, 10.6, -Z + 0.06), Vector3(0, -0.12, 1), 3.0, 9.0, sky, 0.5, 30.0, {"spec": 0.5, "fog": 0.8}), "day", 0.02)
	# the sun, by all seven
	var sun: SpotLight3D = z.sun("Sun", Vector3(0, 10.8, -Z - 0.4), 23.5, 11.5, {"az": Vector2(-84, 84), "reach": 72.0, "soft": 0.14})
	var wins: Array = [[X, 5.0, 5.9, 10.3, 6.9, 0]]
	for x: float in [-19.5, -13.0, -6.5, 6.5, 13.0, 19.5]:
		wins.append([X + x, 3.3, 6.0, 9.6, 6.2, 0])
	z.shafts("Beams", Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK).rotated(Vector3.UP, PI), Vector3(X, 0, -Z)), _mirror(wins), sun, Vector3(-X, 0.02, -Z), Vector3(X, TOP - 0.6, Z), {"k": 0.0013, "thick": T, "grey": 0.18, "net": 0.62})
	# the hill of a wall behind it, and the roof: neither lets it by
	for e: float in [-1.0, 1.0]:
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(e * (X + 0.7), 9.0, 0)), Vector3(0.3, 18.6, 2.0 * Z + 2.0)])
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(0, TOP + 0.35, 5.0)), Vector3(2.0 * X + 2.0, 0.3, 42.0)])
	# two wheels of lamps for the night, and for when the giant stands before the sun (none on the middle line: one has to see through to the thread)
	var lw := P.lamp_wheel(k, 1.45, 16, 9.7)
	for q: Vector2 in [Vector2(-13.0, -3.0), Vector2(13.0, -3.0)]:
		k.put(lw, k.at(Vector3(q.x, BEAM + 0.80, q.y)))
		z.lit(z.omni(Vector3(q.x, 6.2, q.y), Color(1.0, 0.70, 0.40), 2.4, 17.0, {"att": 1.2, "fog": 0.6}), "night", 0.10)
	# the vault's own: a flame on each pier, and nothing hung in it
	for q: float in [VZ + 0.30, 18.95, 21.95]:
		for e: float in [-1.0, 1.0]:
			k.put(P.sconce(k), Transform3D(Basis(Vector3.UP, -e * PI * 0.5), Vector3(e * (half(q) - 0.44), spring(q) - 1.5, q)))
		z.omni(Vector3(0, spring(q) + 0.3, q), Color(1.0, 0.72, 0.42), 1.3, 8.0, {"att": 1.2, "fog": 0.8})
	z.bounce(Vector3(0, 8.7, 4.8), Vector3(54.6, 18.6, 43.0), {"energy": 1.25, "prop": 0.60, "without": ["m.brass", "m.gilt", "m.giltm", "m.brassl", "x.quarry", "g.oil"]})
	z.probe(Vector3(0, 8.4, 0), Vector3(52.2, 17.2, 30.4), {"off": Vector3(0, -5.2, -1.5), "far": 70.0})
	z.probe(Vector3(0, 9.6, 20.4), Vector3(10.4, 12.4, 9.6), {"off": Vector3(0, 0.6, 0), "far": 40.0, "blend": 0.6})
	z.dust(Vector3(0, 5.5, -2.0), Vector3(48, 10, 24), 420, Color(1.0, 0.94, 0.82), 0.011)


## (the beams' own frame looks at the windows from the sun's side: its x runs the other way)
static func _mirror(w: Array) -> Array:
	var out: Array = []
	for q: Array in w:
		var r := q.duplicate()
		r[0] = 2.0 * X - float(q[0])
		out.append(r)
	return out


# ------------------------------------------------------------------ who is to be found here, and what is kept
static func places() -> Array:
	var bench: Array = []
	for e: float in [-1.0, 1.0]:
		for zz: float in [-9.0, 9.0]:
			for j in 5:
				bench.append([e * (X - 0.62), 0.0, zz - 1.36 + 0.68 * j, 270.0 if e > 0.0 else 90.0])
	var round_: Array = []      # (about the wheel in the floor. Nobody stands on it)
	for j in 9:
		var a := TAU * (j + 0.3 * sin(j * 5.0)) / 9.0
		round_.append([WHEEL.x + sin(a) * 3.1, 0.0, WHEEL.y - cos(a) * 3.1, fposmod(rad_to_deg(a) + 180.0, 360.0)])
	var cloths: Array = []      # (side by side in one line, going backwards)
	for j in 6:
		cloths.append([10.2 + 1.05 * j, 0.0, -4.9 + 0.12 * (j % 2), 0.0])
	return [
		{"id": "hal.benches", "room": "hal.forty", "name": "the benches in the bays", "acts": ["REST", "TALK", "PILGRIM"], "pose": "sit", "h": 0.455, "at": bench},
		{"id": "hal.wheel", "room": "hal.forty", "name": "about the wheel in the floor", "acts": ["PILGRIM", "TALK", "WALK"], "pose": "stand", "h": 0.0, "at": round_},
		{"id": "hal.cloths", "room": "hal.forty", "name": "the floor, with cloths", "acts": ["WORK"], "work": "polish", "pose": "kneel", "h": 0.0, "at": cloths},
		{"id": "hal.sweep", "room": "hal.forty", "name": "the floor, with brooms", "acts": ["WORK"], "work": "clean", "pose": "stand", "h": 0.0,
			"at": [[-3.4, 0.0, -10.6, 100.0], [12.8, 0.0, 2.9, 250.0], [-13.4, 0.0, -12.4, 60.0], [22.0, 0.0, 1.6, 300.0], [-12.6, 0.0, 6.2, 170.0]]},
		{"id": "hal.door", "room": "hal.forty", "name": "inside the great door", "acts": ["GUARD", "WATCH"], "pose": "stand", "h": 0.0, "at": [[-3.25, 0.0, -13.7, 160.0], [3.25, 0.0, -13.7, 200.0]]},
		{"id": "hal.ropes", "room": "hal.forty", "name": "between the side doors", "acts": ["GUARD", "WATCH"], "pose": "stand", "h": 0.0, "at": [[-25.0, 0.0, 0.0, 90.0], [25.0, 0.0, 0.0, 270.0]]},
		{"id": "hal.week", "room": "hal.forty", "name": "before the week's board", "acts": ["WALK", "TALK"], "pose": "stand", "h": 0.0, "at": [[-20.7, 0.0, 13.3, 170.0], [-19.4, 0.0, 13.0, 182.0], [-18.2, 0.0, 13.4, 195.0]]},
		{"id": "hal.lamps", "room": "hal.forty", "name": "the rack of lamps", "acts": ["WORK"], "work": "carry", "pose": "stand", "h": 0.0, "at": [[18.6, 0.0, 13.7, 180.0], [20.5, 0.0, 13.6, 185.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "hal.lamps", "room": "hal.forty", "kind": "lamp", "good": "lamp_oil", "kg": 0.32, "m3": 0.0004, "p": [19.5, 1.7, Z - 0.27], "n": 40},
		{"id": "hal.can", "room": "hal.forty", "kind": "jar", "good": "lamp_oil", "kg": 9.0, "m3": 0.0113, "p": [-3.4, 0.2, 14.55], "n": 1},
	]
