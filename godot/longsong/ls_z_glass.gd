extends RefCounted
## THE LOWER GLASS (PLAN.md, section 3): the bulb of an hourglass, hollowed out of the hill, 52 metres across and 33 high; and in the middle of it a prayer wheel the size of a
## tower, turned by the sand that falls on it. Whoever comes here comes last, and down.
##   THE WAY DOWN GOES ROUND THE WHEEL, once, with the wheel at one's right hand: eight flights, and before each of the eight niches a landing. One is walking a kora, with
##   something to look at from every station, and has seen all eight from above by the time one stands before the first of them on the floor.
##   THREE LIGHTS. The signs on the wheel burn, amber, wherever it looks at a niche; at the south one niche shines back, blue; and in the north, where the signs go out, there
##   is daylight. It has come a hundred metres down with the sand, and two mirrors turn it into the one niche that has nothing in it.
##   THE WALL IS A TALLY: a stroke to a bell, five to a day, a line to a quarter, a pier to a century. There are eight piers and the eighth has three years left (ls_tally).
##   Nothing in the seven niches moves; it is not that they are statues. Only what is on this side of the nets, and in the north, moves at our pace.
## Axes: x east, z south, y up from the floor; the wheel stands on the origin. Azimuths in degrees from north, eastward (clockwise from above).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const R := 26.0
const T := 1.4                         # the wall between hall and niche
const DEEP := 9.4                      # the back of a niche, from the hall's face
const WALL := 16.0                     # so high it is masonry; over that it is the hill
const CROWN := 21.0                    # where the double stair ends, over the wheel
const TOP := 33.0                      # where it comes in (the Neck goes on from there)
const WR := 7.2
const K0 := 10.4                       # the stair round the wheel
const K1 := 12.8
const FALL := CROWN / 8.0
const RISERS := 15
const HALF := 10.65                    # half of one of its landings (degrees)
const NW := 4.0                        # a niche: half its width, and its height
const NH := 14.0
const BEAM_Y := 26.25                  # daylight goes north at this height
const MIRROR := Vector3(0, 26.25, -13.15)
const PATCH := Vector3(0, 0.10, -30.4)
const YEARS := 797.0

const NOTES := [
	{"kind": "look", "id": "up", "name": "The sand", "say": "Look up along the sand", "sub": "There is a star at the top", "p": Vector3(0.0, 22.3, 1.7), "reach": 2.4, "toward": Vector3(0.0, 27.0, 0.0),
		"title": "The other end", "text": "It is not a star. It is the hole in the roof of the house, a hundred metres up, and that is the day coming down.\n\nThe last forty metres take a grain forty minutes."},
	{"kind": "look", "id": "one", "name": "The first niche", "say": "Look into the niche", "sub": "Something is in the middle of a step", "p": Vector3(16.3, 1.5, -16.3), "reach": 4.0, "toward": Vector3(18.5, 3.2, -18.5), "wide": 2.0, "like": "net", "seek": Vector3(18.76, 7.0, -18.76), "r": 1.0,
		"title": "The Hungry Hour", "text": "A tall shape of many arms, in the middle of a step. The step began four hundred years ago.\n\nIts nearest hand is an arm's length from the net. It has not been said whose arm."},
	{"kind": "look", "id": "two", "name": "The second niche", "say": "Look into the niche", "sub": "A bell, not hanging straight", "p": Vector3(23.0, 1.5, 0.0), "reach": 4.0, "toward": Vector3(26.0, 3.0, 0.0), "wide": 2.0, "like": "net", "seek": Vector3(26.53, 7.0, 0.0), "r": 1.0,
		"title": "The Bell That Rings Backward", "text": "It has just been struck. The stroke is still round it, like the rings in a pond.\n\nIt is cracked. The crack is shorter than it was."},
	{"kind": "look", "id": "three", "name": "The third niche", "say": "Look into the niche", "sub": "Black, and pointed", "p": Vector3(16.3, 1.5, 16.3), "reach": 4.0, "toward": Vector3(18.5, 3.0, 18.5), "wide": 2.0, "like": "net", "seek": Vector3(18.76, 7.0, 18.76), "r": 1.0,
		"title": "The Unfinished Fire", "text": "Every tongue of it is still, and as black as glass. There are pages going up in it. They are not burning yet, or not any more.\n\nThe ash is the colour of old paper."},
	{"kind": "look", "id": "six", "name": "The niche behind blue glass", "say": "Look, for one breath", "sub": "It is long enough", "p": Vector3(0.0, 1.5, 23.0), "reach": 4.0, "toward": Vector3(0.0, 4.0, 26.0), "wide": 2.0, "like": "net", "seek": Vector3(0.0, 7.0, 26.53), "r": 1.0,
		"title": "The Second Sun", "text": "A small sun, in the middle of losing its temper. It came here from the old house, the year the old house burned.\n\nOne breath. The next person is waiting."},
	{"kind": "look", "id": "four", "name": "The niche with a lamp in it", "say": "Look into the niche", "sub": "Something has come to the lamp", "p": Vector3(-16.3, 1.5, 16.3), "reach": 4.0, "toward": Vector3(-18.5, 3.0, 18.5), "wide": 2.0, "like": "net", "seek": Vector3(-18.76, 7.0, 18.76), "r": 1.0,
		"title": "The Moth of Many Eyes", "text": "A moth as wide as a cart is long, over a lamp. It was the lamp it came for. Nobody has gone in to put it out.\n\nPilgrims who have dreamed of it describe it accurately."},
	{"kind": "look", "id": "seven", "name": "The seventh niche", "say": "Look into the niche", "sub": "A door, and no wall", "p": Vector3(-16.3, 1.5, -16.3), "reach": 4.0, "toward": Vector3(-18.5, 2.4, -18.5), "wide": 2.0, "like": "net", "seek": Vector3(-18.76, 7.0, -18.76), "r": 1.0,
		"title": "It is not named in here", "text": "A door with no wall, open by a finger's width. It has been leaned on from the other side for so long that it has bent.\n\nThe strips are linen. There is a new one at every bell."},
	{"kind": "look", "id": "eight", "name": "The eighth niche", "say": "Look at the sand", "sub": "The net has been drawn back, and tied", "p": Vector3(0.0, 0.6, -26.2), "reach": 3.4, "toward": Vector3(0.0, 0.1, -28.6), "wide": 1.4, "plate": [-3.5, 0.12, -35.0, 3.5, -27.4],
		"title": "Left blank", "text": "Nothing. A floor of sand, a hand deep. Nobody has ever carried any in.\n\nThere are prints in it. They begin in the middle, and they come this way."},
	{"kind": "look", "id": "dark", "name": "The dark side of the wheel", "say": "Look at the signs", "sub": "They go out", "p": Vector3(0.0, 1.5, -9.0), "reach": 2.6, "toward": Vector3(0.0, 4.0, -7.2), "wide": 1.2,
		"title": "Facing north", "text": "One after another, as they come round to this side, the signs go out. Nobody puts them out.\n\nOn the other side they come on again."},
	{"kind": "look", "id": "bars", "name": "A bar of the wheel", "say": "Look at the bar", "sub": "Leather, and under the leather more leather", "p": Vector3(8.2, 1.0, 3.4), "reach": 2.6, "toward": Vector3(8.0, 1.0, 2.4), "wide": 1.2,
		"title": "Three to a bell", "text": "At every bell three keepers push. The sand would turn it without them.\n\nNobody has proposed to find out."},
	{"kind": "look", "id": "wall", "name": "The wall", "say": "Look at the wall closely", "sub": "It is not courses", "p": Vector3(-9.9, 1.5, -23.6), "reach": 3.0, "toward": Vector3(-10.0, 1.6, -24.0), "wide": 1.0,
		"title": "Strokes", "text": "One to a bell and five to a day; ninety-one days to a line; to a pier, a hundred years.\n\nThis is the eighth pier."},
	{"kind": "look", "id": "lines", "name": "Two lines of sand", "say": "Look at the sand", "sub": "One goes out, the other comes back", "p": Vector3(0.3, 0.2, -17.0), "reach": 2.2, "toward": Vector3(0.3, 0.0, -17.0), "plate": [-0.42, 0.02, -23.5, 0.42, -10.6],
		"title": "Out and back", "text": "Eight go out from under the wheel, one to each niche, and eight come back.\n\nSeven come back full."},
	{"kind": "look", "id": "packs", "name": "The packs", "say": "Look at the packs", "sub": "Eighteen", "p": Vector3(9.35, 1.3, -22.6), "reach": 3.0, "toward": Vector3(9.8, 1.4, -23.7), "wide": 1.0,
		"title": "The day, by weight", "text": "Eighteen packs of twenty-four kilograms: that is what fell since yesterday. Tonight it goes up again, on somebody's back.\n\nThe last pack is never quite full."},
	{"kind": "look", "id": "last", "name": "The end of the wall", "say": "Look at the last line", "sub": "It was begun this morning", "p": Vector3(-9.35, 13.4, -22.6), "reach": 2.4, "toward": Vector3(-9.8, 13.9, -23.7), "wide": 1.0, "view": 30.0,
		"title": "Room", "text": "There is room for three more years.\n\nSomebody has been up here with a rule, and has measured the ceiling."},
]
const RIDES := [["up the ladder at the wall", Vector3(-8.15, 0.05, -19.68), Vector3(-9.53, 12.36, -23.0)]]      # (where one is carried: for the walk test)
const LINES := {"take": ["Mine"], "putback": ["Mine"]}
const HINTS := {
	"Take up the day": {"kind": "use", "id": "take", "name": "The sixth pack", "sub": "Twenty-four kilograms"},
	"Wait for the last bell": {"kind": "use", "id": "take", "name": "The sixth pack", "sub": "At eleven the day goes up"},
	"Climb the ladder": {"kind": "use", "id": "ladder", "name": "A ladder on wheels", "sub": "It is braked with a wedge"},
	"Climb down": {"kind": "use", "id": "down", "name": "The ladder", "sub": "Backwards is best"},
	"Set a foot in the first print": {"kind": "use", "id": "print", "name": "A print", "sub": "There are nine"},
	"Look through the eyepiece": {"kind": "use", "id": "gauge", "name": "A brass telescope on a pillar", "sub": "It looks at one thing"},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "flame", "flame.s", {"speed": 0.0, "wild": 0.0})
	m.call("add", "m.fine", {"lib": "ground.sand.dune", "tile": 1.9, "tint": "e6d8c0", "gain": 0.9, "sat": 0.6, "nscale": 0.10, "macro_k": 0.2, "rough_add": 0.1})
	m.call("add", "g.hour", {"lib": "stone.obsidian", "tile": 0.8, "tint": "d8d4e0", "gain": 0.55, "rough_mul": 0.55, "rough_add": 0.04, "nscale": 0.5, "macro_k": 0.0})
	m.call("add", "g.fire", {"lib": "stone.obsidian", "tile": 1.6, "tint": "e8e0e4", "gain": 0.40, "rough_mul": 0.32, "rough_add": 0.0, "nscale": 0.18, "macro_k": 0.0, "spec": 0.8})
	m.call("add", "m.belt", {"lib": "leather.cuir_bouilli", "tile": 0.35, "tint": "7a4a2c", "gain": 0.55, "nscale": 0.5, "macro_k": 0.3})
	m.call("add", "m.hide", {"lib": "leather.cuir_bouilli", "tile": 0.8, "tint": "e8c8a0", "gain": 0.8, "nscale": 0.8, "macro_k": 0.4})
	_add(m, "m.burn", "ls_burn", "metal.bronze.cast", {"tint": Vector3(0.86, 0.64, 0.42), "R": WR, "rows": BANDS.size(), "row": _rows()}, Color(0.10, 0.05, 0.02))
	_add(m, "m.tally", "ls_tally", "stone.chiselled", {"tile": 2.3, "tint": Vector3(0.92, 0.89, 0.85), "years": YEARS, "rise": Vector2(0.66, 13.9), "field": Vector2(5.40, 0.0)}, Color(0.22, 0.21, 0.20))
	for q: Array in [["m.sun2", 0.0, 9.0], ["m.arc2", 1.0, 1.3]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_held.gdshader")
		s.set_shader_parameter("arc", q[1])
		s.set_shader_parameter("energy", q[2])
		m.call("add", q[0], {"mat": s, "cast": false, "gi": Color(0.6, 0.5, 0.4), "lit": 1.0, "emit": Color(1.0, 0.8, 0.5), "e": 2.0})
	var b := ShaderMaterial.new()
	b.shader = load("res://longsong/shaders/ls_blue.gdshader")
	m.call("add", "gl.blue", {"mat": b, "cast": false, "gi": Color(0.05, 0.1, 0.5), "lit": 1.0})
	m.call("add", "m.bowl", {"lib": "metal.brass.burnished", "tile": 0.6, "tint": "d8b070", "metal": 0.9, "cast": false})
	var rg := ShaderMaterial.new()
	rg.shader = load("res://longsong/shaders/ls_ring.gdshader")
	m.call("add", "m.ring", {"mat": rg, "cast": false, "gi": Color(0, 0, 0), "lit": 1.0})
	m.call("add", "g.gap", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.66, 1.0, 0.82), "energy": 9.0, "tile": 0.7, "rim": 1.0, "lit": 1.0})
	for q: Array in [["m.wing", Vector2(2.7, 1.9), Vector3(1.55, 0.95, 0.34)], ["m.wing2", Vector2(1.9, 1.7), Vector3(1.05, 0.90, 0.26)]]:
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_wing.gdshader")
		s.set_shader_parameter("size", q[1])
		s.set_shader_parameter("big", q[2])
		m.call("add", q[0], {"mat": s, "gi": Color(0.2, 0.15, 0.1)})


static func _add(m: RefCounted, key: String, sh: String, lib: String, o: Dictionary, gi: Color) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/%s.gdshader" % sh)
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", lib, q[1]))
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	m.call("add", key, {"mat": s, "gi": gi})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0, CROWN + 0.1, -9.6), 180.0])
	_floor(k)
	_wall(k)
	_hill(k)
	_wheel(z)
	_kora(k, m)
	_crown(k, z)
	_net(k.part("net", 0.0))
	for j in 8:
		k.push(S.turn(45.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R)))
		_niche(k, j)
		match j:
			1: _hungry(k)
			2: _bell(k)
			3: _fire(k)
			4: _second(k)
			5: _moth(k)
			6: _drop(k, z)
			7: _door(k)
			0: _blank(k, z)
		k.pop()
	_keep(k, z)
	_light(k, z)
	_take_up(z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


# ------------------------------------------------------------------ the floor, and the sand in it
static func _floor(k: Kit) -> void:
	k.band("m.rockf", P._disc(R + 0.05, 96), P._disc(7.62, 96), 0.0)
	k.sol_floor(P._disc(R + 1.0, 32), 0.0, 0.8)
	for r: float in [9.95, 13.35, 24.2]:      # three rings of brass: the stair's foot, and how near one stands
		k.band("m.brass", P._disc(r + 0.022, 96), P._disc(r, 96), 0.003)
	# what the wheel lets go: a ring of sand, in a basin under its edge
	k.band("m.brass", P._disc(7.62, 96), P._disc(7.48, 96), 0.02)
	k.lathe("m.brass", PackedVector2Array([Vector2(7.62, 0.0), Vector2(7.62, 0.02)]), 96)
	k.band("m.sand", P._disc(7.44, 96), P._disc(3.0, 96), -0.10)
	k.lathe("m.bas", PackedVector2Array([Vector2(3.4, -0.10), Vector2(3.1, 0.25), Vector2(2.6, 0.55), Vector2(2.6, 0.95)]), 48)
	k.lathe("m.brz2", PackedVector2Array([Vector2(2.95, 0.62), Vector2(2.95, 0.90)]), 48)
	# eight ways out and eight back
	for j in 8:
		k.push(S.turn(45.0 * j))
		for e: float in [-1.0, 1.0]:
			var x := 0.30 * e
			var poor := j == 0 and e > 0.0
			var w := 0.030 if poor else 0.10
			if poor:
				k.flat("m.brzd", rect(x - 0.10, -28.3, x + 0.10, -7.55), 0.001)
			k.flat("m.sand", rect(x - w, -28.3, x + w, -7.55), 0.002)
			for q: float in [-0.125, 0.100]:
				k.flat("m.brass", rect(x + q, -28.3, x + q + 0.025, -7.60), 0.004)
		k.pop()


# ------------------------------------------------------------------ the wall, and the hill over it
static func _run() -> M.Bow:
	return M.Bow.new(Vector2.ZERO, R, -22.5, 337.5, true, 2.5)


static func _op(j: int) -> Dictionary:
	return {"az": 45.0 * j, "w": NW * 2.0, "h": NH, "rise": NH, "deep": T}


static func _wall(k: Kit) -> void:
	var run := _run()
	var ops: Array = []
	for j in 8:
		ops.append(_op(j))
	M.wall(k, "m.tally", run, T, 0.0, WALL, ops, {"revkey": "m.hone", "sillkey": "m.hone"})
	for op: Dictionary in ops:
		M.band(k, "m.bas", run, op, -0.02, 0.42, -0.10, 0.0)
		M.band(k, "m.brass", run, op, 0.42, 0.47, -0.13, 0.0)
		M.band(k, "m.brzd", run, op, 0.47, 0.60, -0.06, 0.0)
	# over the arches a frieze of the sixteen signs, four times round, and the ledge where the masons stopped
	P.strip(k, "m.brzd", run, 14.86, 15.62, 0.03)
	P.mould(k, "m.hone", run, 14.70, P.rail(0.16, 0.10))
	P.mould(k, "m.hone", run, 15.62, P.cornice(0.38, 0.42))
	for j in 64:
		var az := 360.0 * (j + 0.5) / 64.0
		k.put(P.sigil(k, (j * 7) % 16, "m.brass2", false), S.turn(az, 15.24) * Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3(0, 0, -R + 0.032)))


## the bulb: how far from the axis the rock is, at a height
const BULB := [[16.0, 26.0], [18.0, 25.55], [20.2, 24.4], [22.6, 22.1], [24.9, 19.0], [27.0, 15.2], [28.8, 11.4], [30.2, 8.5], [31.4, 6.7], [32.3, 5.75], [33.0, 5.25]]
static func bulb(y: float) -> float:
	for j in BULB.size() - 1:
		if y <= float(BULB[j + 1][0]):
			return lerpf(BULB[j][1], BULB[j + 1][1], (y - float(BULB[j][0])) / (float(BULB[j + 1][0]) - float(BULB[j][0])))
	return BULB[BULB.size() - 1][1]


static func rock_at(r: float) -> float:      # (the other way about: how high the rock is over a place)
	var y := 16.0
	while y < TOP and bulb(y) > r:
		y += 0.05
	return y


static func _hill(k: Kit) -> void:
	var no := FastNoiseLite.new()
	no.seed = 8
	no.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	no.frequency = 0.085
	no.fractal_octaves = 4
	var rows: Array = []
	var ys: Array = []
	for j in 41:
		ys.append(lerpf(WALL - 0.02, TOP, pow(j / 40.0, 0.86)))
	for j in ys.size():
		var y: float = ys[j]
		var row := PackedVector3Array()
		var amp := smoothstep(16.0, 19.0, y) * (1.0 - smoothstep(30.6, 32.8, y))
		for i in 161:
			var az := 360.0 * (i % 160) / 160.0
			var r := bulb(y)
			var p := S.pol(r, az, y)
			var d := no.get_noise_3dv(p) * 1.5
			d += 0.22 * (absf(fposmod(no.get_noise_3dv(p * 0.7 + Vector3(40, 0, 0)) * 7.0, 1.0) - 0.5) - 0.25)      # (split along its beds)
			row.append(S.pol(r + d * amp + (0.45 if j == 0 else 0.0), az, y + 0.35 * d * amp))
		rows.append(row)
	k.sheet("m.rockd", rows, true, 1.0)
	# the mouth of the neck: a collar of dressed stone in it
	k.lathe("m.hone", PackedVector2Array([Vector2(5.60, 32.05), Vector2(5.32, 31.98), Vector2(5.16, 32.10), Vector2(5.16, 33.0)]), 64, 0.0, TAU, true)
	k.lathe("m.brass", PackedVector2Array([Vector2(5.18, 32.30), Vector2(5.12, 32.33), Vector2(5.18, 32.36)]), 64, 0.0, TAU, true)


# ------------------------------------------------------------------ the wheel
# what is cast round it, from its foot up: from, to, how many signs, how much of its cell a sign takes
const BANDS := [[2.35, 3.35, 64, 0.80], [3.52, 5.22, 32, 0.86], [5.39, 7.09, 32, 0.86], [7.50, 10.40, 16, 0.86], [10.81, 12.51, 32, 0.86], [12.68, 14.38, 32, 0.86], [14.55, 15.55, 64, 0.80]]
const RIBS := [[2.15, 2.35, 0.10], [3.35, 3.52, 0.045], [5.22, 5.39, 0.045], [7.09, 7.50, 0.12], [10.40, 10.81, 0.12], [12.51, 12.68, 0.045], [14.38, 14.55, 0.045], [15.55, 15.75, 0.10]]

static func _rows() -> PackedVector4Array:
	var p := PackedVector4Array()
	for q: Array in BANDS:
		p.append(Vector4(q[0], q[1], q[2], q[3]))
	p.resize(8)
	return p


static func _wheel(z: Variant) -> void:
	var g := Kit.new()
	var N := 128
	for q: Array in BANDS:
		g.lathe("m.burn", PackedVector2Array([Vector2(WR, q[0]), Vector2(WR, q[1])]), N)
	for q: Array in RIBS:
		var a: float = q[0]
		var b: float = q[1]
		var o: float = q[2]
		var h := b - a
		g.lathe("m.brass2" if o < 0.08 else "m.brz2", PackedVector2Array([Vector2(WR, a), Vector2(WR + o * 0.7, a + h * 0.10), Vector2(WR + o, a + h * 0.28), Vector2(WR + o, a + h * 0.72), Vector2(WR + o * 0.7, a + h * 0.90), Vector2(WR, b)]), N)
		if o > 0.08:
			for y: float in [a + h * 0.22, a + h * 0.78]:
				g.lathe("m.gilt", PackedVector2Array([Vector2(WR + o - 0.02, y - 0.035), Vector2(WR + o + 0.025, y), Vector2(WR + o - 0.02, y + 0.035)]), N)
	# its foot: a hoop with eight sockets, and forty petals turned down; its shoulder: forty turned up
	g.lathe("m.brz2", PackedVector2Array([Vector2(3.0, 0.92), Vector2(7.0, 0.92), Vector2(7.24, 0.96), Vector2(7.28, 1.06), Vector2(7.28, 1.34), Vector2(7.22, 1.44), Vector2(7.05, 1.48)]), N)
	for q: Array in [[2.17, -1.0], [15.73, 1.0]]:
		var pt := g.part("petal_%d" % int(float(q[1])), 0.0)
		_petal(pt, 0.565, 0.98, float(q[1]))
		var pi_ := g.part("petal_in_%d" % int(float(q[1])), 0.0)
		_petal(pi_, 0.60, 0.80, float(q[1]))
		for j in 40:
			g.put("petal_%d" % int(float(q[1])), S.turn(9.0 * j, q[0]) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -WR - 0.02)))
			g.put("petal_in_%d" % int(float(q[1])), S.turn(9.0 * j + 4.5, q[0]) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -WR + 0.05)))
	g.lathe("m.brzd", PackedVector2Array([Vector2(7.05, 1.40), Vector2(7.08, 2.2)]), N)
	# its lid, and the cup in the lid
	g.lathe("m.brzd", PackedVector2Array([Vector2(7.05, 15.7), Vector2(7.12, 16.45), Vector2(6.9, 16.72), Vector2(6.1, 17.12), Vector2(4.4, 17.85), Vector2(2.6, 18.75), Vector2(1.72, 19.35), Vector2(1.60, 19.62)]), N)
	for j in 16:
		var p := PackedVector3Array()
		for q: Vector2 in [Vector2(6.9, 16.74), Vector2(6.1, 17.14), Vector2(4.4, 17.87), Vector2(2.6, 18.77), Vector2(1.76, 19.33)]:
			p.append(S.pol(q.x, 22.5 * j, q.y))
		g.tube("m.brass2", p, 0.045, 6)
	g.lathe("m.gilt", PackedVector2Array([Vector2(1.58, 19.56), Vector2(1.74, 19.62), Vector2(1.80, 19.74), Vector2(1.72, 19.86), Vector2(1.56, 19.88)]), 64)
	g.lathe("m.brzd", PackedVector2Array([Vector2(1.56, 19.88), Vector2(1.48, 19.6)]), 64, 0.0, TAU, true)
	g.lathe("m.sand", PackedVector2Array([Vector2(1.50, 19.62), Vector2(1.0, 19.66), Vector2(0.55, 19.80), Vector2(0.30, 20.02), Vector2(0.0, 20.10)]), 48)
	# eight bars for the keepers
	var bar := g.part("bar", 0.0)
	bar.tube("m.timb", PackedVector3Array([Vector3(0, 1.20, -7.2), Vector3(0, 1.12, -8.5), Vector3(0, 1.08, -9.55)]), PackedFloat32Array([0.085, 0.070, 0.058]), 10, true)
	bar.tube("m.hide", PackedVector3Array([Vector3(0, 1.112, -8.62), Vector3(0, 1.09, -9.25), Vector3(0, 1.083, -9.44)]), PackedFloat32Array([0.078, 0.082, 0.070]), 10, true)
	bar.lathe_z("m.brass2", Vector3(0, 1.20, -7.36), 0.15, 0.14, 16, true)
	for j in 8:
		g.put("bar", S.turn(45.0 * j + 11.0))
	var w: Node3D = z.mover("Wheel", g)
	var turn := func(_dt: float) -> void: w.rotation.y = -fposmod(Time.get_ticks_msec() * 0.001 * TAU / 180.0, TAU)      # (once round in three minutes)
	z.pticks.append(turn)
	z.k.sol_cyl(Vector3(0, 0, 0), 7.30, 18.0)
	# and the sand that has turned it, coming away underneath
	for j in 8:
		z.k.push(S.turn(45.0 * j + 22.5))
		z.k.sheet("m.sand", [PackedVector3Array([Vector3(-0.9, 0.93, -6.3), Vector3(0.0, 0.93, -6.42), Vector3(0.9, 0.93, -6.3)]), PackedVector3Array([Vector3(-0.7, 0.4, -6.4), Vector3(0.0, 0.4, -6.50), Vector3(0.7, 0.4, -6.4)]),
			PackedVector3Array([Vector3(-0.62, -0.1, -6.44), Vector3(0.0, -0.1, -6.56), Vector3(0.62, -0.1, -6.44)])], false, 1.0, true)
		z.k.pop()


## a petal of bronze on the drum's face, its root at 0 and its tip at way * h; -z is outward
static func _petal(p: Kit, hw: float, h: float, way: float) -> void:
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var w := hw * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (t - 0.42) / 0.58), 2.4))) * lerpf(0.86, 1.0, smoothstep(0.0, 0.4, t))
		var row := PackedVector3Array()
		for i in 7:
			var u := -1.0 + i / 3.0
			row.append(Vector3(u * w, way * h * t, -(0.10 * sin(t * 2.2) + 0.16 * t * t * t + 0.085 * (1.0 - u * u) * sin(minf(t * 1.25, 1.0) * PI))))
		rows.append(row)
	p.sheet("m.brz2", rows, false, -way)
	var e := PackedVector3Array()
	for j in 9:
		e.append((rows[j] as PackedVector3Array)[0])
	for j in range(7, -1, -1):
		e.append((rows[j] as PackedVector3Array)[6])
	p.tube("m.gilt", e, 0.016, 5)


# ------------------------------------------------------------------ the way down, round the wheel
static func _kora(k: Kit, m: RefCounted) -> void:
	var path := S.line(CROWN, 45.0, HALF, FALL, 0, 7)
	path.append(Vector2(360.0 - HALF, 0.0))
	for j in 8:
		var y := CROWN - FALL * j
		S.landing(k, K0, K1, 45.0 * j - HALF, 45.0 * j + HALF, y, "m.chis", "m.brass", 0.08)
		S.flight(k, "kora", K0, K1, 45.0 * j + HALF, 45.0 * (j + 1) - HALF, y, FALL, RISERS, "m.chis", "m.brass", {"th": 0.05})
	var f := S.fine(path, 3.0)
	f.pop_back()
	f.append(Vector2(360.0 - HALF - 0.6, 0.12))
	S.plate(k, "m.brz2", f, K0 - 0.035, K0, 0.10, 0.36)
	S.plate(k, "m.brz2", f, K1, K1 + 0.035, 0.10, 0.36)
	S.rail(k, f, K0 + 0.03, [Vector2(-7.2, 7.2)])
	S.rail(k, f, K1 - 0.03)
	# its head is closed: nobody comes from that side
	_across(k, -HALF + 0.2, CROWN)
	# what it hangs by
	for j in 8:
		var y := CROWN - FALL * j
		for e: float in [-1.0, 1.0]:
			var az := 45.0 * j + e * (HALF - 0.8)
			for r: float in [K0 - 0.018, K1 + 0.018]:
				if j == 0 and r < K0 and absf(az) < 7.0:
					continue
				_rod(k, r, az, y - 0.34, rock_at(r) + 0.4)
	# one tablet to a landing, on the rail, with the number of what one is looking at
	for j in range(1, 8):
		var y := CROWN - FALL * j
		var n: int = LsPlanEight[j]
		k.push(S.turn(45.0 * j, y))
		k.bx("m.brass", -0.34, 0.98, -K1 - 0.05, 0.34, 1.02, -K1 + 0.16, 0.01)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.55), Vector3(0, 1.10, -K1 + 0.06)))
		P.tablet(k, m, Vector3.ZERO, 0.50, "LS-%03d" % n, "", 0.0)
		k.pop()
		k.pop()


const LsPlanEight := [8, 1, 2, 3, 6, 4, 5, 7]


static func _across(k: Kit, az: float, y: float) -> void:
	for h: float in [1.05, 0.80, 0.54, 0.28]:
		k.tube("m.brass", PackedVector3Array([S.pol(K0 + 0.03, az, y + h), S.pol(K1 - 0.03, az, y + h)]), 0.024 if h > 1.0 else 0.007, 8 if h > 1.0 else 5)
	k.sol_hull(PackedVector3Array([S.pol(K0, az, y), S.pol(K1, az, y), S.pol(K0, az, y + 1.4), S.pol(K1, az, y + 1.4), S.pol(K0, az - 0.5, y), S.pol(K1, az - 0.5, y), S.pol(K0, az - 0.5, y + 1.4), S.pol(K1, az - 0.5, y + 1.4)]))


static func _rod(k: Kit, r: float, az: float, y0: float, y1: float) -> void:
	k.tube("m.brass", PackedVector3Array([S.pol(r, az, y0), S.pol(r, az, y1)]), 0.017, 6)
	var nm := "rod_end"
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.lathe("m.brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.035, 0.0), Vector2(0.045, 0.03), Vector2(0.045, 0.10), Vector2(0.030, 0.16), Vector2(0.030, 0.42), Vector2(0.017, 0.47)]), 12)
	k.put(nm, Transform3D(Basis.IDENTITY, S.pol(r, az, y0 - 0.06)))


# ------------------------------------------------------------------ over the wheel: the double stair comes out of the hill and ends in the air
static func _crown(k: Kit, z: Variant) -> void:
	var r0 := 1.55
	var r1 := 6.2
	var N := 72
	k.band("m.chis", P._disc(r1, N), P._disc(r0, N), CROWN)
	k.band("m.brzd", P._disc(r1, N), P._disc(r0, N), CROWN - 0.10, false)
	for q: float in [r0 + 0.16, 4.62, r1 - 0.18]:
		k.band("m.brass", P._disc(q + 0.026, N), P._disc(q, N), CROWN + 0.003)
	k.lathe("m.brz2", PackedVector2Array([Vector2(r1 - 0.02, CROWN - 0.30), Vector2(r1 + 0.05, CROWN - 0.30), Vector2(r1 + 0.05, CROWN + 0.08), Vector2(r1, CROWN + 0.08), Vector2(r1, CROWN)]), N)
	k.lathe("m.brz2", PackedVector2Array([Vector2(r0, CROWN + 0.08), Vector2(r0 - 0.05, CROWN + 0.08), Vector2(r0 - 0.05, CROWN - 0.24), Vector2(r0, CROWN - 0.24)]), N, 0.0, TAU, true)
	for j in 16:      # (spokes under it)
		k.push(S.turn(22.5 * j))
		k.bx("m.brz2", -0.04, CROWN - 0.28, -r1, 0.04, CROWN - 0.10, -r0, 0.0, "tns")
		k.pop()
	k.sol_floor(P._disc(r1 + 0.05, 32), CROWN, 0.28)
	var full: Array = []
	for j in 73:
		full.append(Vector2(-180.0 + 5.0 * j, CROWN))
	S.rail(k, full, r1 - 0.04, [Vector2(-11.2, 11.2)])
	S.rail(k, full, r0 + 0.04, [], {"post": 15.0})
	# the bridge, north, to the head of the way down
	k.bx("m.chis", -1.2, CROWN - 0.08, -K0 - 0.02, 1.2, CROWN, -r1 + 0.06, 0.0, "ns")
	k.sol_box(-1.2, CROWN - 0.25, -K0 - 0.1, 1.2, CROWN, -r1 + 0.2)
	for e: float in [-1.0, 1.0]:
		k.bx("m.brz2", minf(e * 1.2, e * 1.24), CROWN - 0.28, -K0 + 0.06, maxf(e * 1.2, e * 1.24), CROWN + 0.08, -r1 - 0.02, 0.0, "ns")
		k.flat("m.brass", rect(minf(e * 1.06, e * 1.085), -K0, maxf(e * 1.06, e * 1.085), -r1), CROWN + 0.003)
		for h: float in [1.05, 0.80, 0.54, 0.28]:
			k.tube("m.brass", PackedVector3Array([Vector3(e * 1.2, CROWN + h, -K0 - 0.02), Vector3(e * 1.2, CROWN + h, -r1 + 0.05)]), 0.024 if h > 1.0 else 0.007, 8 if h > 1.0 else 5)
		for j in 5:
			k.tube("m.brass", PackedVector3Array([Vector3(e * 1.2, CROWN - 0.1, lerpf(-K0, -r1, j / 4.0)), Vector3(e * 1.2, CROWN + 1.05, lerpf(-K0, -r1, j / 4.0))]), 0.013, 6)
		k.sol_box(minf(e * 1.17, e * 1.25), CROWN - 0.2, -K0, maxf(e * 1.17, e * 1.25), CROWN + 1.4, -r1)
	# the two stairs: the one that has come down stands in the north, the one that goes up starts in the south
	for up: bool in [false, true]:
		var line := S.line(CROWN + S.FALL * 4.0, 180.0, S.HALF, S.FALL, 0, 4, 180.0 if up else 0.0)      # (it is the same stair, half a turn on)
		for i in 4:
			var y := CROWN + S.FALL * (4 - i)
			var at := 180.0 * i + (180.0 if up else 0.0)
			if i > 0:
				S.landing(k, S.R0, S.R1, at - S.HALF, at + S.HALF, y, "m.chis", "m.brass", 0.07)
			S.flight(k, "helix", S.R0, S.R1, at + S.HALF, at + 180.0 - S.HALF, y, S.FALL, S.RISERS, "m.chis", "m.brass", {"th": 0.05})
		var f := S.fine(line.slice(1, line.size() - 1), 5.0)
		S.plate(k, "m.brz2", f, S.R0 - 0.03, S.R0, 0.10, 0.34)
		S.plate(k, "m.brz2", f, S.R1, S.R1 + 0.03, 0.10, 0.34)
		S.rail(k, f, S.R0 + 0.03, [], {"post": 14.0})
		S.rail(k, f, S.R1 - 0.03, [], {"post": 10.0})
	for j in 12:
		var az := 30.0 * j + 15.0
		_rod(k, S.R1 + 0.06, az, CROWN + 0.02, TOP)
	# whoever goes up goes up with a load, and in the dark: a lantern at the bridge's mouth on either hand, and five up the outside of the stair
	var amber := Color(1.0, 0.70, 0.40)
	for e: float in [-1.0, 1.0]:
		var p := Vector3(e * 1.2, CROWN + 1.05, -r1 + 0.05)
		_lampstand(k, p)
		z.omni(p + Vector3(0.10, 0.36, 0.12), amber, 0.95, 5.5, {"att": 1.0, "fog": 0.5, "spec": 0.4, "nogi": true, "name": "Mouth%d" % int(e)})
	var up_ := S.line(CROWN + S.FALL * 4.0, 180.0, S.HALF, S.FALL, 0, 4, 180.0)
	for j in 5:
		var az := 855.0 - 150.0 * j
		var y := S.height(up_, az) + 1.95
		k.tube("m.iron", PackedVector3Array([S.pol(S.R1 + 0.06, az, y), S.pol(S.R1 + 0.22, az, y + 0.05), S.pol(S.R1 + 0.36, az, y)]), 0.010, 6)
		k.put(P.lantern(k, 0.12, 0.11, 0.26, "p.bone"), k.at(S.pol(S.R1 + 0.36, az, y)))
		z.omni(S.pol(S.R1 + 0.10, az, y - 0.28), amber, 0.95, 5.5, {"att": 1.0, "fog": 0.5, "spec": 0.4, "nogi": true, "name": "Climb%d" % j})
	P.thread(z, Vector2.ZERO, 20.0, TOP + 0.4)
	# the mirrors: one looks along the light and takes a slice of it, the other throws it down
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-45.0)), Vector3(0, BEAM_Y, -0.66)))
	k.bx("m.brassl", -0.30, -0.30, -0.012, 0.30, 0.30, 0.012, 0.006)
	k.pop()
	k.tube("m.brass", PackedVector3Array([Vector3(-0.30, BEAM_Y, -0.66), Vector3(-1.38, BEAM_Y + 0.05, -0.66)]), 0.02, 7)
	k.tube("m.brass", PackedVector3Array([Vector3(0.30, BEAM_Y, -0.66), Vector3(1.38, BEAM_Y + 0.05, -0.66)]), 0.02, 7)
	var d := (PATCH - MIRROR).normalized()
	var nn := (Vector3(0, 0, 1) + d).normalized()      # (it looks half way between where the light comes from and where it goes)
	k.push(Transform3D(Basis.looking_at(-nn, Vector3.UP), MIRROR))
	k.lathe_z("m.brass", Vector3(0, 0, -0.03), 0.50, 0.05, 36, true)
	k.lathe_z("m.brassl", Vector3(0, 0, 0.0), 0.45, 0.03, 36, true)
	k.pop()
	for e: float in [-1.0, 1.0]:
		k.tube("m.brass", PackedVector3Array([MIRROR + Vector3(e * 0.52, 0, 0), MIRROR + Vector3(e * 0.52, 0.5, 0), Vector3(e * 0.34, rock_at(13.1) + 0.3, -13.1)]), 0.022, 7)


# ------------------------------------------------------------------ a niche
static func _niche(k: Kit, j: int) -> void:
	var key := "m.rock" if j == 0 else "m.lead"
	M.vault(k, key, Vector2(0, -T + 0.42), Vector2(0, -DEEP), NW * 2.0 + 0.004, 0.0, NH + 0.002, {"n": 40, "m": 2})      # (it begins inside the wall: that one is round, and ends sooner at the sides)
	M.tympanum(k, key, Vector2(0, -DEEP), Vector2(1, 0), Vector2.ZERO, NW * 2.0, 0.0, NH, 0.0, [], {"t": 0.4})
	if j > 0:
		k.flat("m.lead", rect(-NW, -DEEP, NW, -T + 0.42), 0.004)
		for zz: float in [-1.9, -3.75, -5.6, -7.45, -9.3]:      # (sheets as wide as a man can carry, and rolled where they meet)
			M.rib(k, "m.lead", Vector3(0, 0, zz), Vector3.RIGHT, NW * 2.0 - 0.06, NH - 0.06, 0.07, 0.05, {"solid": false})
		k.put("net", k.at(Vector3(0, 0, -0.55)))
		k.sol_box(-NW, 0.0, -0.75, NW, 4.0, -0.45)
	else:
		for e: float in [-1.0, 1.0]:
			k.sol_box(minf(e * 3.72, e * 4.6), 0.0, -DEEP, maxf(e * 3.72, e * 4.6), 3.6, -T + 0.1)


## the net: strings that all come from one point under the crown of the arch, and lines that hang across them. (They are parabolas about one focus, so they meet at right angles.)
const PS := [0.281, 0.200, 0.130, 0.074, 0.032, 0.0065]
const QS := [0.55, 1.25, 2.3, 3.8, 5.8, 8.4, 11.6]
static func _net(p: Kit) -> void:
	var F := NH - NW * NW / (4.0 * NH)
	for a: float in PS:
		var X := 2.0 * sqrt(a * (F + a))
		var pts := PackedVector3Array()
		for i in 41:
			var t := -1.0 + i / 20.0
			t = signf(t) * pow(absf(t), 0.8)
			pts.append(Vector3(X * t, (F + a) * (1.0 - t * t), 0))
		p.tube("m.brass", pts, 0.017, 6)
	for q: float in QS:
		var X := 2.0 * sqrt(PS[0] * q)
		var pts := PackedVector3Array()
		for i in 19:
			var x := X * (-1.0 + i / 9.0)
			pts.append(Vector3(x, F - q + x * x / (4.0 * q), 0))
		p.tube("m.brass", pts, 0.013, 5)
		for a: float in PS:
			for e: float in [-1.0, 1.0]:
				p.ball("m.lead", Vector3(e * 2.0 * sqrt(a * q), F + a - q, 0), 0.034, 8)
	p.push(p.at(Vector3(0, 1.18, 0.02)))
	P.wheel(p, 0.30, {"key": "m.brass", "d": 0.05, "both": true, "glass": true})
	p.pop()


## a lamp somebody left burning when they closed the net: a bowl on three chains. Its flame stands
static func _lamp(k: Kit, p: Vector3) -> void:
	if not k.has_part("held_lamp"):
		var q := k.part("held_lamp", 0.0)
		q.lathe("m.bowl", PackedVector2Array([Vector2(0.0, -0.16), Vector2(0.05, -0.15), Vector2(0.15, -0.07), Vector2(0.18, 0.0), Vector2(0.165, 0.0), Vector2(0.13, -0.05)]), 24)
		for j in 3:
			var c := S.pol(0.17, 120.0 * j)
			q.tube("m.bowl", PackedVector3Array([c, Vector3(c.x * 0.25, 0.60, c.z * 0.25), Vector3(0, 0.72, 0)]), 0.006, 5)
	k.put("held_lamp", k.at(p))
	k.put(P.flame(k, 0.07, 0.17, "flame.s"), k.at(p + Vector3(0, 0.02, 0)))
	var hy := NH * (1.0 - pow(p.x / NW, 2.0))
	k.tube("m.bowl", PackedVector3Array([p + Vector3(0, 0.72, 0), Vector3(p.x, hy, p.z)]), 0.008, 5)


# ------------------------------------------------------------------ what is in them. (In a niche's own axes: x across, -z in; the net hangs at -0.55)
## LS-001. It is drawn as it was at fifteen moments of its step, the last one nearest. An hour has no face: where one would be there is a ring
static func _hungry(k: Kit) -> void:
	var N := 15
	var to := [Vector3(0.50, 1.80, -1.25), Vector3(-1.45, 3.30, -1.5), Vector3(1.85, 4.9, -1.75), Vector3(-1.0, 6.4, -1.95), Vector3(0.85, 8.4, -2.4), Vector3(-2.45, 1.25, -2.05)]
	for j in N:
		var t := pow(float(j) / (N - 1), 1.2)
		var f := lerpf(0.16, 1.0, pow(float(j) / (N - 1), 2.4))
		var fine := j > N - 5
		var s := t * t * (3.0 - 2.0 * t)
		var pitch := deg_to_rad(lerpf(3.0, 50.0, s))
		var hip := Vector3(-0.55, 4.35, -8.35).lerp(Vector3(0.20, 4.0, -5.0), s)
		var up := Vector3(0.05, cos(pitch), sin(pitch)).normalized()
		var chest := hip + up * 3.5
		var seg := 9 if fine else 6
		k.tube("g.hour", PackedVector3Array([hip - up * 0.25, hip + up * 0.5, hip + up * 1.7 + Vector3(0, 0.10, -0.08), chest - up * 0.6, chest, chest + up * 0.55]), PackedFloat32Array([0.05 * f, 0.20 * f, 0.13 * f, 0.27 * f, 0.20 * f, 0.05 * f]), seg, true)
		# the ring
		var hu := Vector3(0, cos(pitch * 0.55), sin(pitch * 0.55))
		var c := chest + up * 0.55 + hu * 0.52
		var ring := PackedVector3Array()
		var rr := PackedFloat32Array()
		for i in 25:
			var a := TAU * i / 24.0 - PI * 0.5
			ring.append(c + Vector3(cos(a) * 0.50, 0, 0) + hu * sin(a) * 0.52)
			rr.append((0.050 + 0.028 * cos(a * 1.0 + PI * 0.5)) * f)
		k.tube("g.hour", ring, rr, seg)
		# legs: one stays behind, one comes
		var foot := Vector3(0.45, 0.05, -8.1).lerp(Vector3(0.75, 0.05, -3.1), s) + Vector3(0, 0.9 * sin(minf(s * 1.05, 1.0) * PI), 0)
		var knee := (hip + foot) * 0.5 + Vector3(0.1, 0.35, lerpf(0.25, 1.35, s))
		k.tube("g.hour", PackedVector3Array([hip, hip.lerp(knee, 0.5) + Vector3(0, 0.05, 0.05), knee, knee.lerp(foot, 0.5), foot, foot + Vector3(0.02, -0.02, 0.42)]), PackedFloat32Array([0.15 * f, 0.13 * f, 0.075 * f, 0.075 * f, 0.040 * f, 0.02 * f]), seg, true)
		var back := Vector3(-0.95, 0.05, -8.75) + Vector3(0.0, 0.22 * s, 0.30 * s)
		var k2 := (hip + back) * 0.5 + Vector3(-0.12, 0.0, 0.30 + 0.2 * s)
		k.tube("g.hour", PackedVector3Array([hip, hip.lerp(k2, 0.5), k2, k2.lerp(back, 0.5), back, back + Vector3(0, -0.05 - 0.18 * s, 0.35)]), PackedFloat32Array([0.15 * f, 0.12 * f, 0.07 * f, 0.07 * f, 0.04 * f, 0.02 * f]), seg, true)
		# arms
		for i in 6:
			var e := 1.0 if (to[i] as Vector3).x > 0.0 else -1.0
			var sh := hip + up * (1.9 + 0.30 * i) + Vector3(e * 0.24, 0, 0)
			var u := pow(clampf((t - 0.045 * i) / (1.0 - 0.045 * i), 0.0, 1.0), 1.45)
			var rest := sh + Vector3(e * (0.35 + 0.12 * i), -3.1 - 0.2 * i, -0.25)
			var hand := rest.lerp(to[i], u) + Vector3(e * 0.5, 0.9, 0.0) * sin(u * PI)
			var L := 3.35
			var dv := hand - sh
			var h := sqrt(maxf(0.12, L * L - dv.length_squared() * 0.25))
			var side := (Vector3(e * 0.8, 0.75, -0.35) - dv.normalized() * Vector3(e * 0.8, 0.75, -0.35).dot(dv.normalized())).normalized()
			var el := (sh + hand) * 0.5 + side * minf(h, 1.25)
			k.tube("g.hour", PackedVector3Array([sh, sh.lerp(el, 0.5) + side * 0.06, el, el.lerp(hand, 0.5) + side * 0.04, hand]), PackedFloat32Array([0.085 * f, 0.070 * f, 0.048 * f, 0.040 * f, 0.026 * f]), 7 if fine else 5)
			if fine:
				var fw := (hand - el).normalized()
				var ax := fw.cross(Vector3.UP).normalized()
				var ay := ax.cross(fw)
				for g in 5:
					var w := -1.0 + g * 0.5
					var d1 := (fw + ax * w * 0.55 + ay * (0.22 - 0.30 * absf(w))).normalized()
					var d2 := (fw * 0.9 + ax * w * 0.30 - ay * 0.55).normalized()
					var q := hand + d1 * 0.30
					k.tube("g.hour", PackedVector3Array([hand, q, q + d2 * 0.24, q + d2 * 0.24 + (d2 - ay * 0.5).normalized() * 0.16]), PackedFloat32Array([0.022 * f, 0.016 * f, 0.011 * f, 0.004]), 5, true)
	_lamp(k, Vector3(0.35, 6.9, -8.95))


## LS-002. In the middle of its swing; what it said last hangs round it in the air, and lies under it in the dust
static func _bell(k: Kit) -> void:
	k.bx("m.beamd", -2.9, 7.60, -5.95, 2.9, 8.10, -5.45, 0.03)
	for e: float in [-1.0, 1.0]:
		k.taper("m.beamd", rect(e * 2.75 - 0.26, -6.2, e * 2.75 + 0.26, -5.2), 0.0, rect(e * 2.60 - 0.22, -6.0, e * 2.60 + 0.22, -5.4), 7.60)
	k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(31.0)), Vector3(-0.45, 7.60, -5.70)))
	k.bx("m.timb", -0.85, -0.55, -0.20, 0.85, 0.05, 0.20, 0.03)
	for e: float in [-0.5, 0.5]:
		k.bx("m.iron", e - 0.05, -0.75, -0.22, e + 0.05, 0.12, 0.22, 0.01)
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * 0.82), Vector3(0, -0.80, 0)))
	P.bell(k, 1.45, 2.75, "m.brz")
	# its crack, up from the lip
	var c := PackedVector3Array()
	for q: Array in [[2.70, 0.30, 1.0], [2.40, 0.36, 0.90], [2.15, 0.27, 0.86], [1.85, 0.37, 0.84], [1.55, 0.31, 0.80], [1.30, 0.36, 0.785]]:
		c.append(Vector3(sin(q[1]) * 1.462 * float(q[2]), -float(q[0]), cos(q[1]) * 1.462 * float(q[2])))
	k.tube("m.black", c, PackedFloat32Array([0.045, 0.036, 0.030, 0.022, 0.014, 0.002]), 5)
	# the clapper, a hair from the lip it has left
	k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(-23.0)), Vector3(0, -0.35, 0)))
	k.tube("m.iron", PackedVector3Array([Vector3.ZERO, Vector3(0, -2.35, 0)]), PackedFloat32Array([0.035, 0.055]), 8, true)
	k.ball("m.iron", Vector3(0, -2.45, 0), 0.19, 16, 1.2)
	k.tube("m.iron", PackedVector3Array([Vector3(0, -2.6, 0), Vector3(0, -2.95, 0)]), PackedFloat32Array([0.07, 0.05]), 8, true)
	k.pop()
	for j in 6:      # (the ring: as it went out)
		var rr := 1.62 + 0.15 * j + 0.012 * j * j
		var ring := PackedVector3Array()
		for i in 65:
			ring.append(Vector3(cos(TAU * i / 64.0) * rr, -2.72 + 0.03 * sin(TAU * i / 16.0), sin(TAU * i / 64.0) * rr))
		k.tube("m.ring", ring, 0.060 - 0.006 * j, 10)
	k.pop()
	k.pop()
	var pr := PackedVector2Array()
	for j in 97:
		var r := 0.03 + 3.4 * j / 96.0
		pr.append(Vector2(r, 0.030 + 0.030 * cos(r * TAU / 0.34) * exp(-r * 0.42) * smoothstep(3.45, 2.6, r)))
	pr.reverse()
	k.push(k.at(Vector3(0, 0.004, -5.3)))
	k.lathe("m.dry", pr, 72)
	k.pop()
	_lamp(k, Vector3(-1.7, 6.0, -2.4))


## LS-003. Seventeen tongues of it; and what it was given last, on its way up
static func _fire(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, -5.4)))
	k.lathe("m.brz", PackedVector2Array([Vector2(0.0, 0.62), Vector2(0.55, 0.66), Vector2(1.10, 0.86), Vector2(1.42, 1.18), Vector2(1.52, 1.42), Vector2(1.62, 1.46), Vector2(1.62, 1.54), Vector2(1.46, 1.54), Vector2(1.36, 1.24), Vector2(0.0, 1.06)]), 40)
	for j in 3:
		var a := S.pol(1.12, 120.0 * j + 60.0)
		k.tube("m.brz", PackedVector3Array([Vector3(a.x * 0.8, 0.85, a.z * 0.8), Vector3(a.x * 1.10, 0.55, a.z * 1.10), Vector3(a.x * 1.02, 0.22, a.z * 1.02), Vector3(a.x * 1.28, 0.03, a.z * 1.28)]), PackedFloat32Array([0.12, 0.10, 0.075, 0.11]), 9, true)
	# ash: page over page, and none of them whole
	for j in 150:
		var h := hash([j, "ash"])
		var r := 1.30 * sqrt(fposmod(h * 0.000137, 1.0))
		var az := fposmod(h * 0.0713, 360.0)
		var p := S.pol(r, az, 1.10 + 0.10 * (1.0 - r / 1.3) + 0.0011 * (j % 60))
		var q := Basis(Vector3.UP, h * 0.01) * Basis(Vector3.RIGHT, 0.22 * sin(h * 0.3)) * Basis(Vector3.BACK, 0.22 * sin(h * 0.7))
		var w := 0.10 + 0.0006 * (h % 160)
		k.push(Transform3D(q, p))
		k.flat("m.parch", PackedVector2Array([Vector2(-w, -w * 0.8), Vector2(w * 0.7, -w), Vector2(w, w * 0.5), Vector2(w * 0.1, w * 0.95), Vector2(-w * 0.8, w * 0.6)]), 0.0)
		k.pop()
	for j in 17:
		var g := absi(hash([j, "tongue"]))
		var r := 0.0 if j == 0 else (0.45 if j < 7 else 0.92)
		var az := 0.0 if j == 0 else (60.0 * j if j < 7 else 36.0 * j + 11.0)
		var H := (6.1 if j == 0 else (4.4 if j < 7 else 2.5)) * (0.82 + 0.0036 * (g % 100))
		var w := (0.62 if j == 0 else (0.52 if j < 7 else 0.36))
		var ph := 0.01 * (g % 628)
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		for i in 25:
			var t := i / 24.0
			var o := S.pol(r * (1.0 - 0.75 * t) + 0.03, az, 1.10 + H * t)
			var sw := 0.40 * t * (1.0 - 0.35 * t)
			o += Vector3(sin(t * 6.2 + ph), 0, cos(t * 5.1 + ph * 1.7)) * sw
			pts.append(o)
			rad.append(maxf(0.002, w * pow(t + 0.02, 0.28) * pow(1.0 - t, 0.85) * (1.0 + 0.16 * sin(t * 17.0 + ph))))
		k.tube("g.fire", pts, rad, 14, true)
	for j in 30:      # the pages
		var t := j / 29.0
		var a := t * TAU * 2.3 + 0.6
		var r := 0.95 + 0.55 * sin(t * 9.0) * (1.0 - t) + 0.5 * t
		var p := Vector3(cos(a) * r, 1.9 + 6.6 * pow(t, 0.9), sin(a) * r)
		var b := Basis(Vector3.UP, a * 1.7) * Basis(Vector3.RIGHT, 1.1 * sin(j * 1.9)) * Basis(Vector3.BACK, 0.9 * sin(j * 2.7))
		k.push(Transform3D(b, p))
		var rows: Array = []
		var cu := 0.6 + 0.5 * sin(j * 3.1)
		for y in 6:
			var row := PackedVector3Array()
			for x in 5:
				var u := -1.0 + x * 0.5
				var v := -1.0 + y * 0.4
				row.append(Vector3(u * 0.16, v * 0.22, 0.06 * cu * (u * u) + 0.05 * v * v * v))
			rows.append(row)
		k.sheet("m.parch" if j % 5 else "m.black", rows, false, 1.0, true)
		k.pop()
	k.pop()
	_lamp(k, Vector3(0.75, 3.5, -8.7))


## LS-006, behind the Order's blue
static func _second(k: Kit) -> void:
	var c := Vector3(0, 5.15, -5.2)
	var R2 := 1.55
	k.push(k.at(c))
	k.ball("m.sun2", Vector3.ZERO, R2, 48)
	for j in 26:      # its arches: low ones, a few on one pair of feet
		var g := absi(hash([j, "loop"]))
		var a := Vector3(sin(j * 2.4), cos(j * 1.7 + 0.4), sin(j * 0.9 + 2.0)).normalized()
		var side := a.cross(Vector3(0.3, 0.8, 0.5)).normalized().rotated(a, 0.01 * (g % 314))
		var over := a.cross(side)
		for i in 3 + g % 3:
			var sp := 0.085 + 0.034 * i
			var H := (0.03 + 0.0007 * (g % 90)) * (1.0 + 0.6 * i)
			var lean := 0.05 * (i - 1.5)
			var p := PackedVector3Array()
			var r := PackedFloat32Array()
			for q in 17:
				var t := q / 16.0
				var d := (a * cos((t - 0.5) * 2.0 * sp) + side * sin((t - 0.5) * 2.0 * sp) + over * lean * sin(t * PI)).normalized()
				p.append(d * (R2 - 0.02 + H * pow(sin(t * PI), 0.75)))
				r.append(0.0065 + 0.007 * absf(t - 0.5) * 2.0)
			k.tube("m.arc2", p, r, 5)
	# and what it was in the middle of: a long arcade of fine loops over a line that bends, low at both ends; and a third of the way along they have come open
	var up := Vector3(0.52, 0.66, 0.54).normalized()
	var s0 := up.cross(Vector3(0.25, 0.1, -1.0)).normalized()
	var s1 := up.cross(s0)
	for i in 62:
		var g := absi(hash([i, "arcade"]))
		var t := i / 61.0
		var a0 := (up * cos((t - 0.5) * 1.25) + s1 * sin((t - 0.5) * 1.25) + s0 * 0.16 * sin(t * 7.0)).normalized()
		var open_ := exp(-pow((t - 0.36) / 0.085, 2.0))
		var sp := 0.15 + 0.10 * sin(t * PI) + 0.0006 * (g % 100)
		var H := (0.10 + 0.30 * pow(sin(t * PI), 1.2) + 0.0008 * (g % 100)) * (1.0 + 1.7 * open_)
		var p := PackedVector3Array()
		var r := PackedFloat32Array()
		for q in 25:
			var u := q / 24.0
			var d := (a0 * cos((u - 0.5) * 2.0 * sp) + s0 * sin((u - 0.5) * 2.0 * sp) + s1 * (0.05 * sin(u * PI) * sin(i * 0.9))).normalized()
			p.append(d * (R2 - 0.02 + H * pow(sin(u * PI), 0.62)))
			r.append(lerpf(0.011, 0.0045, sin(u * PI)))
		k.tube("m.arc2", p, r, 5)
	k.pop()
	# the glass: blue, and as thick as a hand is wide at the bottom
	M.pane(k, "gl.blue", M.Flat.new(Vector2(-NW, 0), Vector2(NW, 0), Vector2(0, 5)), {"s": NW, "w": NW * 2.0, "h": NH, "rise": NH}, 0.75, true)


## LS-004, and the lamp it came for
static func _moth(k: Kit) -> void:
	k.push(k.at(Vector3(0.0, 0, -3.3)))
	# the lamp: a carter's, on the floor, where he put it down
	k.bx("m.iron", -0.17, 0.0, -0.17, 0.17, 0.06, 0.17, 0.01)
	for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		k.tube("m.iron", PackedVector3Array([Vector3(e.x * 0.15, 0.05, e.y * 0.15), Vector3(e.x * 0.13, 0.46, e.y * 0.13)]), 0.012, 5)
	k.taper("m.iron", rect(-0.17, -0.17, 0.17, 0.17), 0.46, rect(-0.05, -0.05, 0.05, 0.05), 0.60)
	k.tube("m.iron", PackedVector3Array([Vector3(-0.09, 0.56, 0), Vector3(-0.08, 0.74, 0), Vector3(0.08, 0.74, 0), Vector3(0.09, 0.56, 0)]), 0.010, 5)
	k.put(P.flame(k, 0.07, 0.17, "flame.s"), k.at(Vector3(0, 0.10, 0)))
	# itself: it has come round and is about to come down on it
	k.push(Transform3D(Basis(Vector3.UP, 0.14) * Basis(Vector3.BACK, -0.13) * Basis(Vector3.RIGHT, 1.12) * Basis.from_scale(Vector3.ONE * 0.94), Vector3(0.12, 3.15, -2.0)))
	k.tube("c.wool", PackedVector3Array([Vector3(0, 0.05, 0.78), Vector3(0, 0.10, 0.52), Vector3(0, 0.12, 0.25), Vector3(0, 0.05, -0.15), Vector3(0, -0.02, -0.65), Vector3(0, -0.14, -1.10)]), PackedFloat32Array([0.10, 0.19, 0.25, 0.22, 0.17, 0.04]), 16, true)
	for j in 6:
		k.lathe_z("c.dark", Vector3(0, -0.005 - 0.022 * j, -0.28 - 0.14 * j), 0.212 - 0.026 * j, 0.03, 16, true)
	for e: float in [-1.0, 1.0]:
		var an := PackedVector3Array()
		for i in 11:
			var t := i / 10.0
			an.append(Vector3(e * (0.05 + 0.62 * t), 0.10 + 0.34 * sin(t * 2.0), 0.80 + 0.42 * t - 0.25 * t * t))
		k.tube("c.dark", an, 0.010, 5)
		for i in range(1, 11):
			for q: float in [-1.0, 1.0]:
				var l := 0.20 * sin(PI * pow(i / 11.0, 0.7)) + 0.03
				k.tube("c.dark", PackedVector3Array([an[i], an[i] + Vector3(e * 0.10, 0.02, 0.16 * q).normalized() * l]), 0.0035, 4)
		for i in 3:
			var o := Vector3(e * 0.10, -0.08, 0.35 - 0.20 * i)
			k.tube("c.dark", PackedVector3Array([o, o + Vector3(e * 0.32, -0.02, 0.10 - 0.1 * i), o + Vector3(e * 0.42, -0.48, 0.16 - 0.16 * i), o + Vector3(e * 0.50, -0.62, 0.20 - 0.2 * i)]), PackedFloat32Array([0.022, 0.018, 0.012, 0.005]), 5, true)
		_wing(k, "m.wing", e, Vector3(e * 0.14, 0.18, 0.42), 2.7, 1.9, 0.40, 0.42)
		_wing(k, "m.wing2", e, Vector3(e * 0.13, 0.12, 0.02), 1.9, 1.7, 0.24, -0.62)
	k.pop()
	for j in 130:      # what has come off its wings, and has not reached the floor
		var g := absi(hash([j, "scale"]))
		var p := Vector3(-2.3 + 0.0046 * (g % 1000), 0.25 + 0.0052 * (g / 1000 % 1000), -1.7 + 0.0034 * (g / 77 % 1000))
		k.push(Transform3D(Basis(Vector3(0.3, 1, 0.2).normalized(), g * 0.01) * Basis(Vector3.RIGHT, g * 0.013), p))
		var w := 0.014 + 0.00003 * (g % 600)
		k.face("m.giltm", PackedVector3Array([Vector3(-w, 0, 0), Vector3(0, -w * 1.5, 0), Vector3(w, 0, 0), Vector3(0, w * 1.5, 0)]), Vector3.BACK)
		k.face("m.giltm", PackedVector3Array([Vector3(-w, 0, 0), Vector3(0, -w * 1.5, 0), Vector3(w, 0, 0), Vector3(0, w * 1.5, 0)]), Vector3.FORWARD)
		k.pop()
	k.pop()


## a wing: L from its root to its tip, C from its front edge to its back; up: how far it is raised (radians); sweep: how far forward it is held
static func _wing(k: Kit, key: String, e: float, root: Vector3, L: float, C: float, up: float, sweep: float) -> void:
	var rows: Array = []
	var uv: Array = []
	for j in 17:
		var t := j / 16.0
		var row: Array = []
		var u: Array = []
		var front := 0.10 + 0.34 * sin(t * PI * 0.62) + 0.10 * t
		var len_ := C * (0.16 + 0.84 * sin(PI * pow(t, 0.62) * 0.80)) * sqrt(maxf(0.0, 1.0 - pow(t, 5.0)))
		for i in 13:
			var v := i / 12.0
			var x := L * t
			var zz := front - len_ * v + sweep * t
			var lift := 0.17 * sin(t * 2.6) * (1.0 - 0.6 * v) + 0.030 * sin(v * 14.0 + t * 5.0) * v * t
			row.append(root + Vector3(e * (x * cos(up) - lift * sin(up)), x * sin(up) + lift * cos(up), zz))
			u.append(Vector2(x, len_ * v))
		rows.append(row)
		uv.append(u)
	for j in 16:
		for i in 12:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j + 1][i]
			var c: Vector3 = rows[j + 1][i + 1]
			var d: Vector3 = rows[j][i + 1]
			var n := (c - a).cross(d - b)
			if n.length_squared() < 1e-12:
				continue
			n = n.normalized()
			if n.y < 0.0:
				n = -n
			M.q4(k, key, [a, b, c, d], [n, n, n, n], [uv[j][i], uv[j + 1][i], uv[j + 1][i + 1], uv[j][i + 1]])


## LS-005. The largest room for the smallest thing
static func _drop(k: Kit, z: Variant) -> void:
	var c := Vector3(0, 0, -4.4)
	k.push(k.at(c))
	k.lathe("m.hone", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.62, 0.0), Vector2(0.62, 0.12), Vector2(0.40, 0.20), Vector2(0.26, 0.36), Vector2(0.24, 0.62), Vector2(0.34, 0.78), Vector2(0.62, 0.92), Vector2(0.68, 1.02), Vector2(0.60, 1.02), Vector2(0.40, 0.90), Vector2(0.0, 0.84)]), 48)
	k.ball("g.fire", Vector3(0, 1.145, 0), 0.026, 24, 1.12)
	k.tube("g.fire", PackedVector3Array([Vector3(0, 1.165, 0), Vector3(0, 1.185, 0), Vector3(0, 1.200, 0)]), PackedFloat32Array([0.018, 0.007, 0.0005]), 12)
	# the brass finger with a scratch on it
	k.bx("m.brass", 0.30, 0.95, -0.03, 0.34, 1.42, 0.03, 0.004)
	k.bx("m.brass", 0.07, 1.146, -0.012, 0.32, 1.158, 0.012, 0.0)
	for j in 24:
		k.bx("m.black", 0.299, 1.00 + 0.016 * j, 0.0302, 0.299 + (0.026 if j % 4 == 0 else 0.015), 1.0015 + 0.016 * j, 0.0306, 0.0, "n")
	k.pop()
	# what lights it: a lamp behind a bull's-eye of glass, on a stand
	k.push(k.at(Vector3(-1.9, 0, -3.0)))
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.95, 0)]), 0.022, 8)
	k.lathe("m.iron", PackedVector2Array([Vector2(0.26, 0.0), Vector2(0.24, 0.03), Vector2(0.03, 0.06)]), 24)
	var to := (c + Vector3(0, 1.10, 0) - Vector3(-1.9, 2.05, -3.0)).normalized()
	k.push(Transform3D(Basis.looking_at(-to, Vector3.UP), Vector3(0, 2.05, 0)))
	k.lathe_z("m.iron", Vector3(0, 0, -0.10), 0.13, 0.26, 20, true)
	k.lathe_z("m.brass", Vector3(0, 0, 0.14), 0.145, 0.05, 24, true)
	k.lathe_z("g.wax", Vector3(0, 0, 0.172), 0.10, 0.03, 24, true)
	k.pop()
	k.pop()
	# on this side of the net: a telescope that looks at one thing
	k.push(k.at(Vector3(0, 0, 0.75)))
	k.lathe("m.brass", PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, 0.03), Vector2(0.07, 0.07), Vector2(0.040, 0.10), Vector2(0.036, 1.60), Vector2(0.0, 1.62)]), 28)
	k.lathe_z("m.brass", Vector3(0, 1.36, -0.02), 0.045, 0.44, 20, true)
	k.lathe_z("m.brass2", Vector3(0, 1.36, 0.22), 0.058, 0.05, 20, true)
	k.lathe_z("m.black", Vector3(0, 1.36, 0.262), 0.030, 0.05, 20, true)
	k.lathe_z("m.bulb", Vector3(0, 1.36, -0.252), 0.040, 0.02, 20, true)
	k.bx("m.brass", -0.07, 1.28, -0.05, 0.07, 1.44, 0.05, 0.01)
	k.pop()
	k.sol_cyl(Vector3(0, 0, 0.75), 0.2, 1.5)
	var f := S.turn(270.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
	z.lean(f * Vector3(0, 1.4, 1.1), f * Vector3(0.0, 1.30, -3.55), f * Vector3(0.05, 1.14, -4.4), "Look through the eyepiece", "It looks at one thing",
		"The Falling Drop", "One drop of black water, a hand above the basin. The scratch in the brass is where it was a hundred years ago.\n\nThere is room for a hair between the two.")


## LS-007
static func _door(k: Kit) -> void:
	k.push(k.at(Vector3(0.25, 0, -5.2), 0.16))
	var W := 1.25
	var H := 2.55
	k.bx("m.timb", -W * 0.5 - 0.20, 0.0, -0.14, -W * 0.5, H + 0.20, 0.14, 0.02)
	k.bx("m.timb", W * 0.5, 0.0, -0.14, W * 0.5 + 0.20, H + 0.20, 0.14, 0.02)
	k.bx("m.timb", -W * 0.5 - 0.30, H, -0.16, W * 0.5 + 0.30, H + 0.24, 0.16, 0.02)
	k.bx("m.hone", -W * 0.5 - 0.35, 0.0, -0.22, W * 0.5 + 0.35, 0.07, 0.22, 0.02)
	# the leaf: hung on the left, bent toward us, and its edge stands off the post in a curve
	var rows: Array = []
	var edge := PackedVector3Array()
	var gap := PackedVector3Array()
	for j in 21:
		var y := lerpf(0.08, H - 0.01, j / 20.0)
		var bow := sin(PI * clampf((y - 0.08) / (H - 0.09), 0.0, 1.0))
		var row := PackedVector3Array()
		for i in 11:
			var u := i / 10.0
			row.append(Vector3(-W * 0.5 + u * (W - 0.012 - 0.055 * bow), y, 0.02 + 0.10 * bow * sin(u * PI * 0.62) + 0.030 * u))
		rows.append(row)
		edge.append(row[10])
		gap.append(Vector3(W * 0.5, y, 0.02))
	k.sheet("m.timb", rows, false, 1.0, true)
	for j in 20:      # what is on the other side, as far as one can see it
		k.quad("g.gap", edge[j] + Vector3(0, 0, -0.03), Vector3(W * 0.5 + 0.004, edge[j].y, -0.02), Vector3(W * 0.5 + 0.004, edge[j + 1].y, -0.02), edge[j + 1] + Vector3(0, 0, -0.03), Vector3.BACK)
	for y: float in [0.5, 1.28, 2.05]:      # its straps, bent with it
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		var row: PackedVector3Array = rows[clampi(roundi((y - 0.08) / (H - 0.09) * 20.0), 0, 20)]
		for q: Vector3 in row:
			l.append(q + Vector3(0, -0.045, 0.008))
			r.append(q + Vector3(0, 0.045, 0.008))
		k.sheet("m.iron", [l, r], false, 1.0)
	# strips of linen across the gap, one to a bell, sealed with red wax. Those that let go lie where they fell
	for j in 21:
		var g := absi(hash([j, "strip"]))
		var y := 0.24 + 2.05 * fposmod(j * 0.618, 1.0)
		var a := deg_to_rad(-16.0 + 0.32 * (g % 100))
		var w := 0.020 + 0.00010 * (g % 90)
		var l := 0.16 + 0.0011 * (g % 100)
		var dz := 0.155 + 0.0026 * j
		var d := Vector3(cos(a), sin(a), 0)
		var u := Vector3(-d.y, d.x, 0) * w
		var c := Vector3(W * 0.5 - 0.02, y, dz)
		k.quad("m.parch" if g % 3 else "c.white", c - d * l - u, c + d * l - u, c + d * l + u, c - d * l + u, Vector3.BACK)
		if g % 7 == 0:      # (one end has let go)
			var e := c - d * l
			k.quad("c.white", e - u + Vector3(-0.03, -0.32, 0.05), e + u + Vector3(-0.02, -0.34, 0.05), e + u, e - u, Vector3.BACK)
		for e: float in [-0.72, 0.72]:
			k.push(k.at(c + d * l * e + Vector3(0, 0, 0.001)))
			k.lathe_z("m.lacr", Vector3.ZERO, 0.024, 0.012, 10)
			k.pop()
	var heap := FastNoiseLite.new()
	heap.seed = 7
	heap.frequency = 0.9
	for j in 900:
		var g := absi(hash([j, "fallen"]))
		var r := 2.7 * pow(fposmod(g * 0.00137, 1.0), 0.62)
		var az := fposmod(g * 0.0371, 360.0)
		var p := S.pol(r, az) + Vector3(0.35, 0, 0.55)
		var hh := 0.42 * exp(-r * r * 0.55) * (1.0 + 0.4 * heap.get_noise_2d(p.x, p.z))
		if absf(p.x) < W * 0.5 + 0.2 and absf(p.z) < 0.2:
			continue
		k.push(Transform3D(Basis(Vector3.UP, g * 0.01) * Basis(Vector3.RIGHT, 0.45 * sin(g * 0.1)) * Basis(Vector3.BACK, 0.35 * sin(g * 0.07)), p + Vector3(0, hh * fposmod(g * 0.0091, 1.0) + 0.02, 0)))
		var l := 0.13 + 0.0010 * (g % 100)
		var bend := 0.05 * sin(g * 0.3)
		k.sheet("c.white" if g % 4 == 0 else "m.parch", [PackedVector3Array([Vector3(-l, 0, -0.028), Vector3(0, bend, -0.028), Vector3(l, 0.01, -0.028)]), PackedVector3Array([Vector3(-l, 0, 0.028), Vector3(0, bend, 0.028), Vector3(l, 0.01, 0.028)])], false, 1.0, true)
		k.pop()
	k.pop()
	_lamp(k, Vector3(-2.2, 3.3, -3.0))


## LS-008. (left blank)
static func _blank(k: Kit, z: Variant) -> void:
	# the net, drawn to either side and tied
	for e: float in [-1.0, 1.0]:
		for j in 6:
			var a: float = PS[j]
			var F := NH - NW * NW / (4.0 * NH)
			var pts := PackedVector3Array()
			for i in 33:
				var y := (F + a) * (1.0 - pow(1.0 - i / 32.0, 1.0))
				var xb := NW * sqrt(maxf(0.0, 1.0 - y / NH))
				var x := 2.0 * sqrt(maxf(0.0, a * (F + a - y)))
				var tie := 1.0 - 0.72 * exp(-pow((y - 2.1) / 1.1, 2.0))
				pts.append(Vector3(e * (xb - 0.04 - (xb - x) * 0.13 * tie), y, -0.55 + 0.030 * (j - 2.5) * tie))
			k.tube("m.brass", pts, 0.017, 6)
		var xt := NW * sqrt(1.0 - 2.1 / NH)
		var tr := PackedVector3Array()
		for i in 13:
			tr.append(Vector3(e * (xt - 0.12) + 0.13 * cos(TAU * i / 12.0), 2.1 + 0.03 * sin(TAU * i / 6.0), -0.55 + 0.10 * sin(TAU * i / 12.0)))
		k.tube("m.rope", tr, 0.022, 7)
		k.sol_box(e * 3.80 - 0.32, 0.0, -0.66, e * 3.80 + 0.32, 2.6, -0.44)
		k.sol_hull(PackedVector3Array([Vector3(e * 3.92, 0, 0.35), Vector3(e * 4.6, 0, 0.35), Vector3(e * 3.92, 0, -T - 0.05), Vector3(e * 4.6, 0, -T - 0.05), Vector3(e * 3.62, 2.6, 0.35), Vector3(e * 4.6, 2.6, 0.35), Vector3(e * 3.62, 2.6, -T - 0.05), Vector3(e * 4.6, 2.6, -T - 0.05)]))
	# the sand. Fine enough down the middle to have kept what walked on it
	var pr: Array = []
	for j in 9:
		pr.append(Vector2(0.10 * (1.0 if j % 2 else -1.0) + 0.02 * sin(j * 2.0), -5.55 + 0.56 * j))      # (nine of them: right, left ...)
	var no := FastNoiseLite.new()
	no.seed = 81
	no.frequency = 0.35
	var h := func(x: float, zz: float) -> float:
		var y := 0.17 * smoothstep(-0.55, -3.2, zz) + 0.022 * no.get_noise_2d(x, zz) * smoothstep(-0.6, -1.6, zz)
		y += 0.10 * smoothstep(3.0, 4.0, absf(x)) * smoothstep(-0.8, -3.0, zz) + 0.12 * smoothstep(-8.0, -9.4, zz)
		if absf(x) < 0.45:
			for q: Vector2 in pr:
				var d := Vector2(x, zz) - q
				if absf(d.y) < 0.26:
					d.x -= 0.028 * signf(q.x) * (1.0 if d.y > 0.0 else -0.4)      # (a sole: broad before, narrow behind; it points at us)
					var w := lerpf(0.038, 0.052, smoothstep(-0.13, 0.10, d.y))
					var s := maxf(absf(d.x) / w, absf(d.y) / 0.148)
					s = lerpf(s, sqrt(pow(d.x / w, 2.0) + pow(d.y / 0.148, 2.0)), 0.6)
					y += -0.034 * (1.0 - smoothstep(0.72, 1.0, s)) + 0.010 * smoothstep(0.86, 1.10, s) * (1.0 - smoothstep(1.10, 1.7, s))
		return y
	var lay := func(xs: PackedFloat32Array, z0: float, z1: float, dz: float) -> void:
		var rows: Array = []
		var n := roundi((z1 - z0) / dz)
		for j in n + 1:
			var zz := lerpf(z0, z1, float(j) / n)
			var row := PackedVector3Array()
			for x: float in xs:
				row.append(Vector3(x, float(h.call(x, zz)), zz))
			rows.append(row)
		k.sheet("m.fine", rows, false, -1.0)
	var mid := PackedFloat32Array()
	for i in 47:
		mid.append(-0.46 + 0.02 * i)
	lay.call(mid, -5.95, -0.55, 0.02)
	for e: float in [-1.0, 1.0]:
		var xs := PackedFloat32Array()
		for i in 15:
			xs.append(lerpf(-4.0, -0.46, i / 14.0) if e < 0.0 else lerpf(0.46, 4.0, i / 14.0))
		lay.call(xs, -5.95, -0.55, 0.18)
	var wide := PackedFloat32Array()
	for i in 33:
		wide.append(-4.0 + 0.25 * i)
	lay.call(wide, -9.4, -5.95, 0.23)
	k.sol_hull(PackedVector3Array([Vector3(-4, 0.0, -0.4), Vector3(4, 0.0, -0.4), Vector3(-4, 0.16, -3.2), Vector3(4, 0.16, -3.2), Vector3(-4, -0.4, -0.4), Vector3(4, -0.4, -0.4), Vector3(-4, -0.4, -3.2), Vector3(4, -0.4, -3.2)]))
	k.sol_box(-4.0, -0.4, -9.4, 4.0, 0.16, -3.1)
	k.sol_box(-4.0, 0.0, -9.6, 4.0, 4.0, -9.3)
	z.dust(Vector3(0, 3.4, -R - 4.6), Vector3(3.2, 6.0, 5.6), 260, Color(1.0, 0.96, 0.88), 0.010)
	z.use(Vector3(0, 0.8, -R - 5.4), "Set a foot in the first print", func() -> void: z.host.call("toast", "It fits", "It would fit most people.", 7.0), {"sub": "There are nine", "reach": 2.0, "toward": Vector3(0, 0.1, -R - 5.5), "plate": [-0.34, 0.13, -R - 5.85, 0.34, -R - 5.15]})


# ------------------------------------------------------------------ what the keepers keep here
static func _keep(k: Kit, z: Variant) -> void:
	# the packs, on the first pier: eighteen, and a shelf of scoops
	k.push(S.turn(22.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R)))
	for y: float in [0.42, 1.62]:
		k.bx("m.timb", -4.3, y - 0.05, 0.10, 4.3, y, 0.62, 0.01)
	for x: float in [-4.25, -2.13, 0.0, 2.13, 4.25]:
		var in_wall := R - sqrt(R * R - x * x)
		k.bx("m.timb", x - 0.05, 0.0, 0.04 + in_wall, x + 0.05, 2.25, 0.12 + in_wall, 0.01)
		k.bx("m.timb", x - 0.05, 0.0, 0.54, x + 0.05, 1.62, 0.62, 0.01)
	k.bx("m.timb", -4.4, 2.18, 0.08, 4.4, 2.30, 0.20, 0.01)
	_day_pack(k.part("daypack", 0.0))
	_day_pack(k.part("daypack_last", 0.0), 0.0)      # (not quite full)
	for j in 18:
		if j != MINE:
			k.put("daypack_last" if j == 17 else "daypack", k.at(Vector3(-3.95 + 0.465 * j, 0.42, 0.36), 0.05 * sin(j * 2.3)))
	k.tube("m.iron", PackedVector3Array([Vector3(0.9, 2.24, 0.20), Vector3(0.9, 2.44, 0.52), Vector3(0.9, 2.40, 0.72)]), 0.012, 6)
	k.put(P.lantern(k, 0.10, 0.13, 0.30, "p.bone"), k.at(Vector3(0.9, 2.40, 0.72)))
	z.omni(k.xf * Vector3(0.9, 2.05, 1.0), Color(1.0, 0.72, 0.42), 1.55, 8.0, {"att": 1.2, "name": "Packing"})
	for j in 6:
		k.push(k.at(Vector3(-3.6 + 0.42 * j, 1.62, 0.32), 0.1 * sin(j * 3.0)))
		k.sheet("m.brass2", [PackedVector3Array([Vector3(-0.08, 0.07, -0.14), Vector3(-0.07, 0.01, -0.14), Vector3(0.07, 0.01, -0.14), Vector3(0.08, 0.07, -0.14)]), PackedVector3Array([Vector3(-0.09, 0.06, 0.12), Vector3(-0.08, 0.005, 0.14), Vector3(0.08, 0.005, 0.14), Vector3(0.09, 0.06, 0.12)])], false, 1.0, true)
		k.tube("m.timb", PackedVector3Array([Vector3(0, 0.04, -0.14), Vector3(0, 0.06, -0.30)]), 0.014, 7, true)
		k.pop()
	k.sol_box(-4.4, 0.0, 0.0, 4.4, 2.3, 0.62)
	k.pop()
	# the ladder, at the eighth: a trestle on wheels, as high as the wall is written
	var f := S.turn(337.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
	k.push(f)
	var H := 12.3
	var foot := [Vector3(-1.5, 0.28, 0.75), Vector3(1.5, 0.28, 0.75), Vector3(1.5, 0.28, 4.0), Vector3(-1.5, 0.28, 4.0)]
	var head := [Vector3(-0.85, H, 0.55), Vector3(0.85, H, 0.55), Vector3(0.62, H, 1.65), Vector3(-0.62, H, 1.65)]
	for j in 4:
		var hd: Vector3 = head[j] + Vector3(0, 1.05 if j < 4 else 0.0, 0)
		k.tube("m.timb", PackedVector3Array([foot[j], head[j], hd]), 0.055, 8, true)
		k.push(k.at((foot[j] as Vector3) - Vector3(0, 0.0, 0)))
		k.lathe_z("m.timb", Vector3(0, -0.10, 0.0), 0.18, 0.08, 20, true)
		k.lathe_z("m.iron", Vector3(0, -0.10, 0.0), 0.05, 0.13, 12, true)
		k.pop()
	for t: float in [0.05, 0.28, 0.52, 0.76]:
		for j in 4:
			if j == 2 and t < 0.99:
				continue
			k.tube("m.timb", PackedVector3Array([(foot[j] as Vector3).lerp(head[j], t), (foot[(j + 1) % 4] as Vector3).lerp(head[(j + 1) % 4], t)]), 0.038, 7)
	for j in 3:
		var t0: float = [0.05, 0.28, 0.52][j]
		var t1: float = [0.28, 0.52, 0.76][j]
		for e in [[0, 3], [1, 2]]:
			k.tube("m.timb", PackedVector3Array([(foot[e[0]] as Vector3).lerp(head[e[0]], t0), (foot[e[1]] as Vector3).lerp(head[e[1]], t1)]), 0.026, 6)
	for j in 39:
		var t := (j + 1) / 40.0
		k.tube("m.timb", PackedVector3Array([(foot[3] as Vector3).lerp(head[3], t), (foot[2] as Vector3).lerp(head[2], t)]), 0.022, 7)
	k.bx("m.plank", -0.92, H - 0.05, 0.42, 0.92, H, 1.75, 0.01)
	k.tube("m.timb", PackedVector3Array([(head[3] as Vector3) + Vector3(0, 1.05, 0), (head[0] as Vector3) + Vector3(0, 1.05, 0), (head[1] as Vector3) + Vector3(0, 1.05, 0), (head[2] as Vector3) + Vector3(0, 1.05, 0)]), 0.030, 7)
	k.sol_box(-0.95, H - 0.3, 0.38, 0.95, H, 1.80)
	k.sol_box(-0.95, H, 1.72, 0.95, H + 1.5, 1.86)
	k.tube("m.rope", PackedVector3Array([(head[3] as Vector3) + Vector3(0, 0.98, 0.04), Vector3(-0.3, H + 0.80, 1.70), Vector3(0.3, H + 0.80, 1.70), (head[2] as Vector3) + Vector3(0, 0.98, 0.04)]), 0.014, 6)
	for q: Array in [[-1.0, 0.36, -0.86, 1.9], [0.86, 0.36, 1.0, 1.9], [-1.0, 0.30, 1.0, 0.44]]:
		k.sol_box(q[0], H, q[1], q[2], H + 1.5, q[3])
	k.sol_box(-1.7, 0.0, 0.55, 1.7, 3.0, 4.2)
	# up there: a lamp, a mallet, a chisel, and black for the strokes
	k.put(P.jar(k, 0.055, 0.11, "m.pot", false), k.at(Vector3(0.62, H, 0.66)))
	k.tube("m.timb", PackedVector3Array([Vector3(0.10, H + 0.035, 0.80), Vector3(0.36, H + 0.035, 0.94)]), 0.016, 7, true)
	k.tube("m.timb", PackedVector3Array([Vector3(0.31, H + 0.045, 1.02), Vector3(0.41, H + 0.045, 0.86)]), 0.045, 10, true)
	k.tube("m.iron", PackedVector3Array([Vector3(-0.10, H + 0.012, 0.86), Vector3(0.05, H + 0.012, 0.72)]), 0.010, 6, true)
	k.pop()
	_lampstand(k, f * Vector3(-0.98, H + 1.02, 0.42))
	z.omni(f * Vector3(-0.80, H + 1.45, 0.85), Color(1.0, 0.66, 0.34), 0.75, 7.0, {"att": 1.4, "name": "Ladder"})
	var foot_: Vector3 = f * Vector3(0, 0, 4.7)
	z.use(foot_ + Vector3(0, 1.3, 0), "Climb the ladder", func() -> void: z.host.call("haul_in", "glass", [foot_, f * Vector3(0, 0.6, 4.1), f * Vector3(0, H + 0.05, 1.95), f * Vector3(0, H + 0.05, 1.1)], 7.0, {"look": f * Vector3(0, H + 1.6, -0.2)}), {"sub": "It is braked with a wedge", "reach": 2.2})
	z.use(f * Vector3(0, H + 0.9, 1.6), "Climb down", func() -> void: z.host.call("haul_in", "glass", [f * Vector3(0, H + 0.05, 1.1), f * Vector3(0, H + 0.05, 1.95), f * Vector3(0, 0.6, 4.1), foot_], 7.0, {"look": f * Vector3(0, 1.6, 2.0)}), {"sub": "Backwards is best", "reach": 1.5})
	# where the keepers sit: eight stones, a cushion to each, all of them with their backs to what is in the net
	for j in 8:
		k.push(S.turn(45.0 * j + 12.5))
		k.lathe_at("m.bas", Vector2(0, -23.1), PackedVector2Array([Vector2(0.42, 0.0), Vector2(0.44, 0.03), Vector2(0.44, 0.24), Vector2(0.40, 0.28), Vector2(0.0, 0.28)]), 28)
		k.put(P.cushion(k, "c.grey", true), k.at(Vector3(0, 0.28, -23.1)))
		k.sol_cyl(Vector3(0, 0, -23.1), 0.44, 0.30)
		k.pop()


## a pack of the day's sand: a leather sack drawn together at the neck, lashed to a frame that has been on a good many backs. full: how much is in it
static func _day_pack(q: Kit, full := 1.0) -> void:
	var rows: Array = []
	for t: Array in [[0.0, 0.100, 0.060], [0.012, 0.128, 0.082], [0.05, 0.150, 0.100], [0.13, 0.163, 0.114], [0.21, 0.161, 0.112], [0.29, 0.147, 0.102], [0.345, 0.122, 0.085], [0.385, 0.088, 0.062], [0.410, 0.052, 0.040], [0.430, 0.046, 0.036], [0.455, 0.070, 0.054], [0.482, 0.096, 0.070]]:
		var row := PackedVector3Array()
		var y: float = float(t[0]) * lerpf(0.86, 1.0, full)
		for i in 33:
			var a := TAU * i / 32.0
			var c := cos(a)
			var sn := sin(a)
			var e := pow(pow(absf(c), 2.7) + pow(absf(sn), 2.7), -1.0 / 2.7)
			var fold := smoothstep(0.30, 0.42, float(t[0])) * 0.09 * sin(a * 11.0 + 0.7) + 0.012 * sin(a * 3.0 + float(t[0]) * 14.0)
			row.append(Vector3(c * e * float(t[1]) * (1.0 + fold), y, sn * e * float(t[2]) * (1.0 + fold) + 0.03))
		rows.append(row)
	q.sheet("m.hide", rows, false, 1.0, true)
	var nk := 0.420 * lerpf(0.86, 1.0, full)
	for i in 3:      # the cord, three times round, and what is left of it
		var ring := PackedVector3Array()
		for j in 17:
			var a := TAU * j / 16.0
			ring.append(Vector3(cos(a) * 0.055, nk - 0.010 + 0.010 * i, sin(a) * 0.043 + 0.03))
		q.tube("m.rope", ring, 0.0055, 5)
	q.tube("m.rope", PackedVector3Array([Vector3(0.012, nk, 0.075), Vector3(0.030, nk - 0.03, 0.105), Vector3(0.036, nk - 0.11, 0.132)]), 0.0045, 5, true)
	for h: float in [0.115, 0.275]:      # two straps round it, buckled in front
		var st := PackedVector3Array()
		var su := PackedVector3Array()
		var w := 0.166 if h < 0.2 else 0.153
		var d := 0.117 if h < 0.2 else 0.106
		for i in 25:
			var a := PI + TAU * 0.5 * i / 24.0 + PI
			var e := pow(pow(absf(cos(a)), 2.7) + pow(absf(sin(a)), 2.7), -1.0 / 2.7)
			var p := Vector3(cos(a) * e * w, 0.0, sin(a) * e * d + 0.03)
			st.append(p + Vector3(0, h - 0.015, 0))
			su.append(p + Vector3(0, h + 0.015, 0))
		q.sheet("m.belt", [st, su], false, 1.0, true)
		q.bx("m.brass2", 0.035, h - 0.020, 0.03 + d - 0.002, 0.071, h + 0.020, 0.03 + d + 0.007, 0.003)
	for e: float in [-1.0, 1.0]:      # the frame
		q.tube("m.timb", PackedVector3Array([Vector3(e * 0.135, 0.0, -0.075), Vector3(e * 0.140, 0.30, -0.090), Vector3(e * 0.118, 0.60, -0.105)]), 0.013, 7, true)
		q.tube("m.belt", PackedVector3Array([Vector3(e * 0.085, 0.50, -0.115), Vector3(e * 0.105, 0.46, -0.20), Vector3(e * 0.115, 0.30, -0.215), Vector3(e * 0.120, 0.10, -0.13)]), 0.012, 6)
	for y: float in [0.05, 0.50]:
		q.tube("m.timb", PackedVector3Array([Vector3(-0.165, y, -0.088), Vector3(0.165, y, -0.088)]), 0.011, 7, true)
	q.tube("c.felt", PackedVector3Array([Vector3(-0.10, 0.50, -0.090), Vector3(0.10, 0.50, -0.090)]), 0.019, 9, true)


# ------------------------------------------------------------------ the day, taken up again
const MINE := 5      # (of the eighteen, the one that a visitor may have)

## THE PUTTING BACK, for whoever wants to know what a day weighs: a pack, and a hundred metres of stairs. One may walk every step of them; or go up behind the others, which is
## the same way in five pieces with the eyes shut in between. It is poured in at the crown (ls_z_assembly.gd), and that lets one in anywhere.
static func _take_up(z: Variant) -> void:
	var host: Node = z.host
	var xf := S.turn(22.5) * Transform3D(Basis(Vector3.UP, 0.05 * sin(MINE * 2.3)), Vector3(-3.95 + 0.465 * MINE, 0.42, -R + 0.36))
	var q := Kit.new()
	_day_pack(q)
	var mine: Node3D = z.mover("Mine", q, xf)
	z.tick(func(_dt: float) -> void: mine.visible = not bool(host.call("has", "pan")))
	var p := xf * Vector3(0, 0.75, 1.15)
	var late := func() -> bool: return float(host.get("sim_hour")) > 22.5 or float(host.get("sim_hour")) < 2.0
	var o := {"reach": 1.9, "toward": xf * Vector3(0, 0.36, 0), "wide": 0.42}
	z.use(p, "Wait for the last bell", func() -> void:
		host.call("pass_time", fposmod(22.9 - float(host.get("sim_hour")), 24.0), "The last bell", "They have come down barefoot and taken a pack each, and not one of them has looked which. There is one over."),
		o.merged({"sub": "At eleven the day goes up", "id": "take", "when": func() -> bool: return not bool(late.call()) and not bool(host.call("has", "pan"))}))
	z.use(p, "Take up the day", func() -> void:
		host.call("set_flag", "pan")
		host.call("sound", "cloth", (z.transform as Transform3D) * xf.origin, 0.8)
		host.call("toast", "The day, by weight", "It is warm, from the wheel. It is a hundred metres to where it came from. Whatever is shut, somebody will open.", 8.0),
		o.merged({"sub": "Twenty-four kilograms", "id": "take", "when": func() -> bool: return bool(late.call()) and not bool(host.call("has", "pan"))}))
	z.use(p, "Put it back", func() -> void:
		host.call("set_flag", "pan", false)
		host.call("sound", "cloth", (z.transform as Transform3D) * xf.origin, 0.8)
		host.call("toast", "The sixth pack", "Nobody says anything. Somebody will make the way twice.", 6.0),
		o.merged({"sub": "There is a space on the shelf", "id": "putback", "when": func() -> bool: return bool(host.call("has", "pan"))}))
	z.use(S.pol(11.6, 353.5, 1.2), "Go up behind the others", func() -> void: _procession(host), {"sub": "A hundred metres. It takes them forty minutes", "reach": 2.4, "id": "behind", "toward": S.pol(11.6, 346.0, 0.6), "wide": 1.0,
		"box": [-3.9, 0.02, -12.5, -1.95, 0.5, -10.0], "when": func() -> bool: return bool(host.call("has", "pan"))})


## (each piece is walked with the eyes on the way in front; the darkness between two of them is somebody's lamp going round the turn)
static func _procession(host: Node) -> void:
	var kora := S.line(CROWN, 45.0, HALF, FALL, 0, 7)
	kora.append(Vector2(360.0 - HALF, 0.0))
	var a: Array = []
	for j in 20:
		var az := lerpf(352.0, 296.0, j / 19.0)
		a.append(S.pol(11.6, az, S.height(kora, minf(az, 360.0 - HALF))))
	var b: Array = [Vector3(0, CROWN, -10.0), Vector3(0, CROWN, -5.7)]
	for j in 13:
		b.append(S.pol(5.3, 15.0 * j, CROWN))
	var up := S.line(CROWN + S.FALL * 4.0, 180.0, S.HALF, S.FALL, 0, 4, 180.0)
	for j in 40:
		var az := lerpf(900.0, 440.0, j / 39.0)
		b.append(S.pol(2.95, az, S.height(up, az)))
	var c: Array = []
	var d: Array = []
	var neck := S.line(6.0, 180.0, S.HALF, S.FALL, 0, 22, -180.0)
	for j in 40:
		var az := lerpf(180.0 * 13.0 + 180.0, 180.0 * 10.3 + 180.0, j / 39.0)
		c.append(S.pol(2.95, az, S.height(neck, az)))
	for j in 30:      # (its last flight is the Assembly's: the floor let down)
		var az := lerpf(180.0, -350.0, j / 29.0)
		d.append(S.pol(2.95, az, S.height(neck, az) if az > -180.0 else lerpf(6.0, 9.0, clampf((-180.0 - S.HALF - az) / (180.0 - 2.0 * S.HALF), 0.0, 1.0))))
	d.append(Vector3(0.4, 9.0, -5.2))
	d.append(Vector3(0.6, 9.0, -9.5))
	var last := func() -> void:
		host.call("haul_in", "assembly", [Vector3(0, 26.6, 5.2), Vector3(0, 26.6, 2.3)], 5.0, {"look": Vector3(0, 27.3, 0.0), "then": func() -> void: host.call("toast", "The crown", "They stand round it, and wait. It is one's turn.", 6.0)})
	var third := func() -> void:
		host.call("haul_in", "neck", d, 17.0, {"ahead": true, "dark": 1.0, "from": 0.82, "then": last})
	var second := func() -> void:
		host.call("haul_in", "neck", c, 15.0, {"ahead": true, "dark": 1.0, "from": 0.82, "then": third})
	var first := func() -> void:
		host.call("haul_in", "glass", b, 23.0, {"ahead": true, "dark": 1.0, "from": 0.86, "then": second})
	host.call("haul_in", "glass", a, 9.0, {"ahead": true, "dark": 1.0, "from": 0.72, "then": first})


static func _lampstand(k: Kit, p: Vector3) -> void:
	k.tube("m.iron", PackedVector3Array([p, p + Vector3(0, 0.55, 0), p + Vector3(0.10, 0.62, 0.12)]), 0.012, 6)
	k.put(P.lantern(k, 0.12, 0.11, 0.26, "p.bone"), k.at(p + Vector3(0.10, 0.60, 0.12)))


# ------------------------------------------------------------------ the light
static func _light(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.63, 0.32)
	for j in range(1, 8):      # what the signs give, where they burn
		var d := S.pol(1.0, 45.0 * j)
		z.area(d * (WR + 0.35) + Vector3(0, 8.95, 0), d, 3.4, 12.5, amber, 0.20, 25.0, {"att": 1.3, "spec": 0.7, "gi": 1.0, "name": "Burn%d" % j})
	# the day, down the neck
	var day := Color(1.0, 0.965, 0.90)
	var star: Light3D = z.star(z.spot(Vector3(0, 74.0, 0), Vector3.ZERO, day, 34.0, 90.0, rad_to_deg(atan2(0.86, 54.0)), {"att": 0.0, "edge": 0.4, "fog": 0.0, "name": "Star"}))
	z.fall("StarFall", Vector3.ZERO, Vector2(19.7, 0.84), Vector2(TOP + 0.5, 0.88), star, {"k": 0.030, "e": 1.5, "streak": 0.35, "dust": 0.3, "edge": 0.35})
	z.star(z.omni(Vector3(0, 20.75, 0), Color(1.0, 0.90, 0.72), 1.3, 13.0, {"att": 1.2, "spec": 0.2, "name": "Cup"}))
	z.star(z.omni(Vector3(0, 23.4, 0), Color(1.0, 0.93, 0.80), 0.75, 13.5, {"att": 1.1, "spec": 0.3, "fog": 0.3, "name": "Pillar"}), 0.10)      # (the sand itself, as bright as what falls on it)
	# ... north, over the bridge, and down into the last niche
	var along := Basis(Quaternion(Vector3.UP, Vector3(0, 0, 1)))
	z.fall("Slice", Vector3.ZERO, Vector2(0.0, 0.27), Vector2(12.45, 0.27), star, {"k": 0.10, "e": 1.4, "streak": 0.3, "dust": 0.4, "edge": 0.3, "xf": Transform3D(along, MIRROR)})
	var d := (MIRROR - PATCH).normalized()
	var L := MIRROR.distance_to(PATCH)
	var last: Light3D = z.spot(MIRROR + d * -0.25, PATCH, day, 5.5, L + 6.0, rad_to_deg(atan2(1.6, L)), {"att": 0.0, "edge": 0.35, "shadow": true, "fog": 0.0, "soft": 0.1, "name": "Last"})
	z.star(last)
	z.star(z.omni(PATCH + Vector3(0, 0.62, -0.7), Color(1.0, 0.92, 0.80), 1.0, 11.0, {"att": 0.9, "spec": 0.1, "fog": 0.3, "shadow": true, "size": 0.25, "name": "LastBack"}))
	z.fall("LastFall", Vector3.ZERO, Vector2(0.0, 1.45), Vector2(L, 0.36), last, {"k": 0.026, "e": 1.5, "streak": 0.7, "dust": 0.6, "edge": 0.75, "xf": Transform3D(Basis(Quaternion(Vector3.UP, d)), PATCH)})
	# the second sun
	var f4 := S.turn(180.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
	z.spot(f4 * Vector3(0, 5.15, -5.5), f4 * Vector3(0, 2.6, 12.0), Color(0.10, 0.24, 1.0), 7.0, 34.0, 47.0, {"att": 0.7, "shadow": true, "edge": 0.6, "fog": 1.0, "name": "Second"})
	z.omni(f4 * Vector3(0, 5.15, -5.5), Color(1.0, 0.80, 0.56), 2.2, 9.5, {"att": 1.0, "fog": 0.0, "stands": "all of the second sun", "name": "SecondIn"})
	# the lamps that were left
	var warm := Color(1.0, 0.68, 0.38)
	for q: Array in [[1, Vector3(0.35, 7.3, -8.75), 7.0, 26.0, true], [2, Vector3(-1.7, 6.4, -2.4), 3.6, 14.0, true], [3, Vector3(0.75, 3.95, -8.5), 5.0, 17.0, true], [5, Vector3(0.0, 0.34, -3.3), 3.2, 13.0, true], [7, Vector3(-2.2, 3.7, -3.0), 1.9, 12.0, true]]:
		var f := S.turn(45.0 * int(q[0])) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
		z.omni(f * (q[1] as Vector3), warm, q[2], q[3], {"att": 1.1, "shadow": q[4], "fog": 0.6, "name": "Left%d" % int(q[0])})
	var f6 := S.turn(270.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
	z.spot(f6 * Vector3(-1.78, 1.98, -3.08), f6 * Vector3(0, 1.08, -4.4), warm, 15.0, 5.5, 17.0, {"att": 0.6, "shadow": true, "fog": 1.0, "name": "Bullseye"})
	z.omni(S.turn(315.0) * Vector3(0.85, 1.35, -R - 4.92), Color(0.70, 1.0, 0.84), 0.55, 3.2, {"att": 1.2, "fog": 0.4, "name": "Ajar"})
	z.omni(f6 * Vector3(-1.5, 2.6, -2.2), warm, 0.45, 11.0, {"att": 0.9, "spec": 0.2, "fog": 0.4, "name": "DropBack"})
	z.bounce(Vector3(0, 16.0, 0), Vector3(74, 36, 74), {"energy": 0.8, "prop": 0.6, "without": ["m.brass", "m.rope", "g.hour", "m.bulb", "gl.blue", "m.thread"]})
	for q: Vector2 in [Vector2(-13, -13), Vector2(13, -13), Vector2(13, 13), Vector2(-13, 13)]:
		z.probe(Vector3(q.x, 9.0, q.y), Vector3(27, 20, 27), {"off": Vector3(q.x * 0.10, -5.6, q.y * 0.10), "far": 70.0, "blend": 4.0})
	z.probe(Vector3(0, 26.0, 0), Vector3(54, 14, 54), {"off": Vector3(9.0, -3.4, 0), "far": 70.0, "blend": 3.0})
	z.dust(Vector3(0, 27.5, 0), Vector3(3.0, 12.0, 3.0), 160, Color(1.0, 0.95, 0.85), 0.008)


# ------------------------------------------------------------------ the twelve who keep it, and what they carry
## `on`: these places go round with that part of the zone; their numbers are in its own axes, as it stands at the start
static func places() -> Array:
	var stones: Array = []
	var nets: Array = []
	for j in 8:
		var p := S.pol(23.1, 45.0 * j + 12.5)
		stones.append([p.x, 0.0, p.z, fposmod(45.0 * j + 192.5, 360.0)])
		var q := S.pol(23.5, 45.0 * j - 2.2)
		nets.append([q.x, 0.0, q.z, 45.0 * j])
	var bars: Array = []
	for j: int in [0, 3, 5]:      # (three to a bell, each behind a bar)
		var p := S.pol(9.02, 45.0 * j + 11.0 - 3.3)
		bars.append([p.x, 0.0, p.z, fposmod(45.0 * j + 101.0, 360.0)])
	var a := S.turn(45.0) * Vector3(0.98, 0.0, -14.2)
	var b := S.turn(0.0) * Vector3(-0.98, 0.0, -15.4)
	var shelf: Array = []
	for x: float in [-2.9, -0.9, 2.0]:
		var p := S.turn(22.5) * Vector3(x, 0.0, -R + 1.35)
		shelf.append([p.x, 0.0, p.z, 22.5])
	var up := S.turn(337.5) * Vector3(0.0, 12.3, -R + 1.12)
	return [
		{"id": "gla.stones", "room": "gla.cavern", "name": "the eight stones", "acts": ["KEEP", "WATCH", "PRAY"], "pose": "cushion", "h": 0.36, "at": stones},
		{"id": "gla.nets", "room": "gla.cavern", "name": "before a net", "acts": ["KEEP", "WATCH"], "pose": "stand", "h": 0.0, "at": nets},
		{"id": "gla.bars", "room": "gla.cavern", "name": "at the bars", "acts": ["KEEP"], "work": "carry", "pose": "stand", "h": 0.0, "on": "Wheel", "at": bars},
		{"id": "gla.scoops", "room": "gla.cavern", "name": "beside the lines of sand", "acts": ["KEEP", "WORK"], "work": "weigh", "pose": "kneel", "h": 0.0, "at": [[a.x, 0.0, a.z, 315.0], [b.x, 0.0, b.z, 90.0]]},
		{"id": "gla.shelf", "room": "gla.cavern", "name": "the shelf of packs", "acts": ["KEEP", "WORK"], "work": "carry", "pose": "stand", "h": 0.0, "at": shelf},
		{"id": "gla.ladder", "room": "gla.cavern", "name": "up at the last line", "acts": ["KEEP"], "work": "draw", "pose": "stand", "h": 0.0, "at": [[up.x, up.y, up.z, 337.5]]},
	]


static func stores() -> Array:
	var p := S.turn(22.5) * Vector3(0.0, 0.42, -R + 0.36)
	return [{"id": "gla.day", "room": "gla.cavern", "kind": "pack", "good": "sand", "kg": 24.0, "m3": 0.0155, "p": [p.x, p.y, p.z], "n": 18}]
