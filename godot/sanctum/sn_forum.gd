extends RefCounted
## WHAT STANDS IN THE FORUM: the water clock in the middle of it, the lantern round the lift, the green line in the floor that leads from
## the one to the other, and the windows of the shops, with what is sold in each.
##   the clock: a glass as tall as three men, let full of water between one midnight and the next; the man who stands on the water is as
##   high as the day is old. The overflow comes down in six threads.
##   the lantern: the cage goes up through a lit head of alabaster, two storeys high: it can be found from every side of the square. A bead
##   on a rod before it stands as high as the cage does.
## Everything is in the well's axes (sn_z_well.gd), which calls this.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Face := preload("res://sanctum/sn_face.gd")
const Folk := preload("res://sanctum/sn_folk.gd")
const KS := preload("res://krator/kscript_plaques.gd")

const KEYS := ["cal", "cream", "blk", "bas", "brz", "brzb", "brass", "gilt", "iron", "verd", "obs", "neph", "cel", "wood", "mask", "musl", "velv", "blkc", "dam", "felt", "parch", "rug", "pack.a", "pack.b", "moss", "soil", "alab", "glass", "g.warm",
	"clk.water", "clk.small", "g.lantern", "sign.up", "f.trav"]
const TRADES := ["the provisioner", "the lamp mender", "the mask maker", "the brush maker", "the robe house", "the clock man"]
const SAYS := [["house:bowl", "grain"], ["house:lamp", "fire"], ["office:eye", "man"], ["house:brush", "paper"], ["house:shirt", "needle"], ["house:clock", "bell"]]
## [the side of the arcade, the shop's place in it] -> its trade: the six that are kept by somebody (sn_sim_plan.gd)
const KEPT := {"2.2": 0, "0.4": 1, "1.5": 2, "3.2": 3, "4.5": 4, "5.4": 5}

const GLASS_R := 0.60
const FOOT := 1.16             # the clock's glass, from the floor of the square
const FULL := 3.75             # as far as the water comes up in a day
const LAN_R := 2.20            # the lantern's posts, round the lift's middle


static func materials(mats: Object) -> void:
	var cw := ShaderMaterial.new()      # (the water in the clock: a lens as tall as four men, shaders/sn_column.gdshader)
	cw.shader = load("res://sanctum/shaders/sn_column.gdshader")
	cw.set_shader_parameter("radius", GLASS_R - 0.012)
	cw.set_shader_parameter("sun", 0.55)      # (at 1 it was one flat mint from across the square)
	mats.call("add", "clk.water", {"mat": cw, "gi": Color(0.05, 0.3, 0.2), "cast": false})
	mats.call("add", "clk.small", {"s": "sn_glow", "lib": "stone.nephrite", "glow": Vector3(0.06, 0.36, 0.24), "energy": 0.9, "tile": 0.5, "rim": 1.5, "lit": 1.0, "emit": Color(0.1, 0.4, 0.3), "e": 0.2})
	mats.call("add", "g.lantern", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.72, 0.43), "energy": 1.15, "tile": 0.9, "rim": 0.8, "lit": 1.0, "emit": Color(1.0, 0.78, 0.5), "e": 0.8})
	# the platform and its bridges are of a darker stone than the square: the light of the whole well falls on them, and white would drown in it
	mats.call("add", "f.trav", {"s": "sn_floor", "lib": "stone.travertine", "tile": 2.4, "slab": Vector2(1.5, 1.5), "rough_mul": 0.62, "vary": 0.12, "sat": 0.55, "calm": 0.35, "tint": "ddd5c6"})
	mats.call("add", "sign.up", {"mat": KS.eternian_plaque_mat(["up", "sun"], "h", "heir"), "gi": Color(0.2, 0.18, 0.12)})
	for j in SAYS.size():
		mats.call("add", "sign%d" % j, {"mat": KS.eternian_plaque_mat(SAYS[j], "h", "heir" if j % 2 == 0 else "stone"), "gi": Color(0.2, 0.18, 0.12)})


## which trade the shop at a place of the arcade is: next door never sells the same
static func trade(face: int, j: int) -> int:
	if KEPT.has("%d.%d" % [face, j]):
		return KEPT["%d.%d" % [face, j]]
	var not_these: Array = []
	for d: int in [-1, 1]:
		if KEPT.has("%d.%d" % [face, j + d]):
			not_these.append(KEPT["%d.%d" % [face, j + d]])
	var v := (face * 5 + j * 2 + j / 3) % 6
	while v in not_these or (j > 0 and not KEPT.has("%d.%d" % [face, j - 1]) and v == trade(face, j - 1)):
		v = (v + 1) % 6
	return v


# ------------------------------------------------------------------ the windows
## a shop's window from inside its frame (x -0.67 .. 0.67, y 0 .. 2.7, z 0 the wall's face, going back): the box, its lamp, the goods
static func window(p: Kit, v: int, s: float) -> void:
	var back: String = ["wood", "blkc", "velv", "parch", "musl", "velv"][v]
	p.quad(back, Vector3(-0.69, 0, -0.92), Vector3(0.69, 0, -0.92), Vector3(0.69, 2.7, -0.92), Vector3(-0.69, 2.7, -0.92), Vector3.BACK)
	for q: float in [-1.0, 1.0]:
		p.quad("wood", Vector3(q * 0.67, 0, -0.92), Vector3(q * 0.67, 0, 0.0), Vector3(q * 0.67, 2.7, 0.0), Vector3(q * 0.67, 2.7, -0.92), Vector3(-q, 0, 0))
	p.quad("wood" if v in [0, 3] else ("musl" if v == 4 else "velv"), Vector3(-0.69, 0.005, -0.92), Vector3(0.69, 0.005, -0.92), Vector3(0.69, 0.005, 0.0), Vector3(-0.69, 0.005, 0.0), Vector3.UP)
	p.quad("wood", Vector3(-0.69, 2.69, -0.92), Vector3(0.69, 2.69, -0.92), Vector3(0.69, 2.69, 0.0), Vector3(-0.69, 2.69, 0.0), Vector3.DOWN)
	p.bx("brass", -0.60, 2.55, -0.10, 0.60, 2.69, -0.07, 0.0, "t")      # (the lamp's own shade, toward the street)
	p.bx("g.warm", -0.56, 2.62, -0.20, 0.56, 2.66, -0.12, 0.0, "t")
	var g := RandomNumberGenerator.new()
	g.seed = 500 + v * 10 + (1 if s > 0.0 else 0)
	match v:
		0: _food(p, s, g)
		1: _lamps(p, s, g)
		2: _masks(p, s)
		3: _brushes(p, s, g)
		4: _cloth(p, s, g)
		5: _clocks(p, s)
	# the glazing: bars in twos and threes, and the glass
	for x: float in [-0.225, 0.225]:
		p.bx("brz", x - 0.012, 0.0, 0.02, x + 0.012, 2.7, 0.055, 0.0, "tbn")
	for y: float in [0.72, 1.98]:
		p.bx("brz", -0.67, y - 0.012, 0.02, 0.67, y + 0.012, 0.05, 0.0, "wen")
	p.quad("glass", Vector3(-0.67, 0, 0.035), Vector3(0.67, 0, 0.035), Vector3(0.67, 2.7, 0.035), Vector3(-0.67, 2.7, 0.035), Vector3.BACK)


## a round thing on a wall: its face toward +z
static func _disc(p: Kit, key: String, c: Vector3, r: float, d: float, seg := 28) -> void:
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))
	p.lathe(key, PackedVector2Array([Vector2(r, 0.0), Vector2(r, d * 0.7), Vector2(r, d * 0.7), Vector2(r * 0.93, d), Vector2(r * 0.93, d), Vector2(0.0, d)]), seg)
	p.pop()


static func _shelves(p: Kit, ys: Array, z0 := -0.90, z1 := -0.40) -> void:
	for y: float in ys:
		p.bx("wood", -0.665, y - 0.035, z0, 0.665, y, z1, 0.006, "nwe")
		p.bx("brass", -0.665, y - 0.004, z1, 0.665, y + 0.022, z1 + 0.006, 0.0, "nwe")


static func _food(p: Kit, s: float, g: RandomNumberGenerator) -> void:
	_shelves(p, [0.94, 1.62])
	var heaps := ["pack.b", "moss", "soil"] if s > 0.0 else ["parch", "pack.b", "moss"]
	for j in 3:      # three sacks standing open
		p.push(Transform3D(Basis(Vector3.UP, g.randf() * 3.0), Vector3(-0.43 + 0.43 * j, 0.005, -0.40 - 0.10 * (j % 2))))
		p.lathe("musl" if j % 2 == 0 else "pack.a", PackedVector2Array([Vector2(0.155, 0.0), Vector2(0.200, 0.08), Vector2(0.192, 0.34), Vector2(0.182, 0.42), Vector2(0.215, 0.46), Vector2(0.200, 0.485), Vector2(0.170, 0.45)]), 16)
		p.lathe(heaps[j], PackedVector2Array([Vector2(0.180, 0.43), Vector2(0.110, 0.500), Vector2(0.0, 0.545)]), 14)
		p.pop()
	for j in 5:      # jars with lids
		var k := 0.80 + 0.35 * g.randf()
		p.push(Transform3D(Basis.IDENTITY.scaled(Vector3(k, k, k)), Vector3(-0.54 + 0.27 * j, 0.94, -0.66 + g.randf_range(-0.05, 0.05))))
		p.lathe("cel" if (j + int(s)) % 2 == 0 else "cal", PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.115, 0.07), Vector2(0.12, 0.20), Vector2(0.075, 0.29), Vector2(0.075, 0.32)]), 16)
		p.lathe("brzb", PackedVector2Array([Vector2(0.085, 0.31), Vector2(0.085, 0.335), Vector2(0.02, 0.355), Vector2(0.022, 0.385), Vector2(0.0, 0.395)]), 12)
		p.pop()
	if s > 0.0:      # tea in bricks, a gilt band round each
		for q: Array in [[0, 0], [1, 0], [2, 0], [3, 0], [0.5, 1], [1.5, 1], [2.5, 1], [1, 2], [2, 2], [1.5, 3]]:
			var x := -0.40 + 0.235 * float(q[0])
			var y := 1.62 + 0.112 * float(q[1])
			p.bx("parch", x - 0.105, y, -0.80, x + 0.105, y + 0.105, -0.56, 0.008, "")
			p.bx("gilt", x - 0.107, y + 0.035, -0.802, x + 0.107, y + 0.070, -0.558, 0.0, "tb")
	else:            # loaves
		for j in 7:
			p.push(Transform3D(Basis(Vector3.UP, 0.25 * g.randf_range(-1, 1)).scaled(Vector3(0.150, 0.075, 0.095)), Vector3(-0.48 + 0.24 * (j % 4 if j < 4 else j - 4 + 0.5), 1.62 + 0.068 + (0.12 if j >= 4 else 0.0), -0.66)))
			p.ball("pack.b", Vector3.ZERO, 1.0, 14)
			p.pop()
	for j in 5:      # white roots and green heads, drying on strings
		var x := -0.50 + 0.25 * j
		var n := 4 + (j * 3) % 3
		p.tube("brzb", PackedVector3Array([Vector3(x, 2.69, -0.34), Vector3(x, 2.50 - 0.085 * n, -0.34)]), 0.004, 5)
		for i in n:
			p.ball("cal" if j % 2 == 0 else "moss", Vector3(x + 0.018 * (1 if i % 2 == 0 else -1), 2.46 - 0.085 * i, -0.34), 0.040 if j % 2 == 0 else 0.050, 9)


## a lantern of six panes, hung from a cord
static func _lantern(p: Kit, c: Vector3, r: float, h: float, lit: bool, drop: float) -> void:
	p.push(Transform3D(Basis(Vector3.UP, c.x * 7.0), c))
	p.prism("g.warm" if lit else "alab", Parts._hex(r * 0.86), 0.05 * h, 0.95 * h, {"top": false})
	for j in 6:
		p.prism("brz", Kit.cruci(r * 0.07, r * 0.07, 1, 0.0, Vector2(cos(TAU * j / 6.0), sin(TAU * j / 6.0)) * r * 0.92), 0.0, h, {"top": false})
	p.prism("brz", Parts._hex(r), -0.02, 0.05 * h, {"bot": true})
	for j in 3:
		p.prism("brz", Parts._hex(r * (1.12 - 0.32 * j)), h * (0.95 + 0.07 * j), h * (1.02 + 0.07 * j), {"bot": true})
	p.tube("brass", PackedVector3Array([Vector3(0, h * 1.16, 0), Vector3(0, drop, 0)]), 0.004, 5)
	p.pop()


static func _lamps(p: Kit, s: float, g: RandomNumberGenerator) -> void:
	var at := [[-0.44, 1.72, -0.30, 0.13, 0.32], [0.02, 1.96, -0.52, 0.10, 0.24], [0.42, 1.62, -0.34, 0.15, 0.40], [-0.20, 1.16, -0.62, 0.11, 0.30], [0.46, 1.08, -0.66, 0.085, 0.20], [-0.50, 0.86, -0.42, 0.095, 0.22], [0.16, 0.74, -0.30, 0.12, 0.28]]
	for j in at.size():
		var q: Array = at[j]
		_lantern(p, Vector3(float(q[0]) * s, q[1], q[2]), q[3], q[4], j != (3 if s > 0.0 else 5), 2.69 - float(q[1]))
	# on the floor of it one taken to pieces: its glass, two rings, the pin, and the tools in their roll
	p.lathe_at("alab", Vector2(-0.38, -0.30), PackedVector2Array([Vector2(0.075, 0.005), Vector2(0.095, 0.05), Vector2(0.095, 0.17), Vector2(0.06, 0.22), Vector2(0.05, 0.21)]), 16)
	for q: Array in [[-0.12, -0.24, 0.075], [-0.02, -0.40, 0.055]]:
		p.lathe_at("brass", Vector2(q[0], q[1]), PackedVector2Array([Vector2(float(q[2]) + 0.002, 0.005), Vector2(q[2], 0.005), Vector2(q[2], 0.022), Vector2(float(q[2]) - 0.014, 0.022), Vector2(float(q[2]) - 0.014, 0.005)]), 18)
	p.bx("felt", 0.12, 0.005, -0.46, 0.60, 0.018, -0.16, 0.004, "b")
	for j in 6:
		p.tube("brass" if j % 2 == 0 else "iron", PackedVector3Array([Vector3(0.17 + 0.075 * j, 0.026, -0.42 + 0.02 * (j % 3)), Vector3(0.17 + 0.075 * j, 0.026, -0.21 - 0.025 * (j % 2))]), 0.007, 6, true)


static func _masks(p: Kit, s: float) -> void:
	var ks: Array = ["mask", "cel", "mask", "mask", "gilt", "mask", "", "mask", "brzb"] if s > 0.0 else ["cal", "mask", "neph", "mask", "", "mask", "mask", "blk", "mask"]
	for j in 9:      # (one peg is empty on either side)
		var x := -0.43 + 0.43 * (j % 3)
		var y := 2.18 - 0.78 * (j / 3)
		p.tube("brass", PackedVector3Array([Vector3(x, y + 0.16, -0.92), Vector3(x, y + 0.17, -0.80)]), 0.008, 6, true)
		if str(ks[j]) == "":
			continue
		p.push(Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(x, y, -0.86)))
		Face.draw(p, ks[j], 0.128, 0.125, 16, 24)
		p.pop()


static func _brushes(p: Kit, s: float, g: RandomNumberGenerator) -> void:
	p.tube("brass", PackedVector3Array([Vector3(-0.67, 2.42, -0.46), Vector3(0.67, 2.42, -0.46)]), 0.010, 8)
	for j in 8:      # the largest is for writing on a wall, the least for an eyelash
		var u := j / 7.0 if s > 0.0 else 1.0 - j / 7.0
		var L := lerpf(1.02, 0.34, u)
		var r := lerpf(0.030, 0.006, pow(u, 0.7))
		var x := -0.56 + 0.16 * j
		p.push(Transform3D(Basis.IDENTITY, Vector3(x, 2.40, -0.46)))
		p.tube("brass", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.05, 0)]), 0.003, 5)
		p.tube(["wood", "obs", "cel"][j % 3], PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0, -0.05 - L * 0.66, 0)]), [r * 0.8, r], 10, true)
		p.tube("brass", PackedVector3Array([Vector3(0, -0.05 - L * 0.66, 0), Vector3(0, -0.05 - L * 0.73, 0)]), [r * 1.08, r * 1.2], 10)
		p.tube("musl" if j % 2 == 0 else "blkc", PackedVector3Array([Vector3(0, -0.05 - L * 0.73, 0), Vector3(0, -0.05 - L * 0.78, 0), Vector3(0, -0.05 - L * 0.85, 0), Vector3(0, -0.05 - L * 0.92, 0), Vector3(0, -0.05 - L * 0.98, 0), Vector3(0, -0.05 - L * 1.02, 0), Vector3(0, -0.05 - L * 1.04, 0)]),
			[r * 1.16, r * 1.34, r * 1.36, r * 1.10, r * 0.68, r * 0.28, 0.0008], 10)      # (hair, full and soft: with a shoulder to it, it was a spear)
		p.pop()
	# paper: sheets in a pile, rolls in a heap; a stone, a stick of ink
	for j in 5:
		p.bx("parch", -0.60 + 0.006 * (j % 2), 0.005 + 0.055 * j, -0.80, -0.06 + 0.008 * (j % 3), 0.055 + 0.055 * j, -0.42 + 0.006 * (j % 2), 0.0, "b")
	for q: Array in [[0, 0], [1, 0], [2, 0], [0.5, 1], [1.5, 1], [1, 2]]:
		p.tube("parch" if int(float(q[0]) * 2.0) % 3 != 1 else "musl", PackedVector3Array([Vector3(0.18 + 0.135 * float(q[0]), 0.075 + 0.118 * float(q[1]), -0.86), Vector3(0.18 + 0.135 * float(q[0]), 0.075 + 0.118 * float(q[1]), -0.36)]), 0.066, 12, true)
	p.bx("obs", -0.48, 0.005, -0.30, -0.24, 0.045, -0.14, 0.012, "b")
	p.bx("neph" if s > 0.0 else "cel", 0.02, 0.005, -0.26, 0.20, 0.03, -0.215, 0.006, "b")


static func _cloth(p: Kit, s: float, g: RandomNumberGenerator) -> void:
	if s > 0.0:      # a robe on its bar, as one wears it
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - 0.30), Vector3(-0.08, 0.38, -0.46)))
		Parts.cape_on(p, "velv", 0)
		p.pop()
		p.tube("brass", PackedVector3Array([Vector3(-0.67, 2.46, -0.46), Vector3(0.67, 2.46, -0.46)]), 0.010, 8)
		p.bx("dam", 0.26, 0.005, -0.62, 0.60, 0.09, -0.24, 0.02, "b")
		p.bx("musl", 0.28, 0.09, -0.60, 0.58, 0.16, -0.26, 0.02, "b")
		p.tube("gilt", Kit.bend(PackedVector3Array([Vector3(0.43, 0.165, -0.58), Vector3(0.43, 0.170, -0.30), Vector3(0.50, 0.170, -0.24), Vector3(0.52, 0.02, -0.20)]), 0.04, 3), 0.008, 6)
		return
	_shelves(p, [0.62, 1.24, 1.86], -0.90, -0.34)
	var ks := ["velv", "dam", "musl", "blkc", "felt", "pack.a"]
	for y in 4:
		for j in 3:
			var x := -0.43 + 0.43 * j
			var h := 0.005 + 0.62 * y
			for i in 2 + (y * 2 + j) % 3:
				p.bx(ks[(y * 3 + j + i * 2) % ks.size()], x - 0.175 + g.randf_range(-0.01, 0.01), h + 0.088 * i, -0.80, x + 0.175 + g.randf_range(-0.01, 0.01), h + 0.082 + 0.088 * i, -0.42 + g.randf_range(-0.015, 0.015), 0.022, "b" if i == 0 else "")


## every dial has its two hands level: a shut eye
static func _clocks(p: Kit, s: float) -> void:
	var at := [[-0.34, 2.12, 0.235], [0.33, 2.22, 0.165], [0.10, 1.52, 0.285], [-0.46, 1.38, 0.120], [0.50, 1.24, 0.130], [-0.32, 0.84, 0.190], [0.20, 0.86, 0.150]]
	for j in at.size():
		var q: Array = at[j]
		var c := Vector3(float(q[0]) * s, q[1], -0.918)
		var r: float = q[2]
		_disc(p, ["gilt", "brz", "gilt", "brzb", "brass", "brz", "gilt"][j], c, r, 0.055)
		_disc(p, "cal" if j % 3 != 2 else "obs", c + Vector3(0, 0, 0.054), r * 0.86, 0.004)
		var ink := "obs" if j % 3 != 2 else "gilt"
		for i in 12:
			var a := TAU * i / 12.0
			p.quad(ink, c + Vector3(cos(a) * r * 0.74 - r * 0.028, sin(a) * r * 0.74 - r * 0.028, 0.060), c + Vector3(cos(a) * r * 0.74 + r * 0.028, sin(a) * r * 0.74 - r * 0.028, 0.060), c + Vector3(cos(a) * r * 0.74 + r * 0.028, sin(a) * r * 0.74 + r * 0.028, 0.060), c + Vector3(cos(a) * r * 0.74 - r * 0.028, sin(a) * r * 0.74 + r * 0.028, 0.060), Vector3.BACK)
		p.bx(ink, c.x - r * 0.62, c.y - r * 0.022, c.z + 0.062, c.x, c.y + r * 0.022, c.z + 0.068, 0.0, "n")
		p.bx(ink, c.x, c.y - r * 0.034, c.z + 0.062, c.x + r * 0.42, c.y + r * 0.034, c.z + 0.068, 0.0, "n")
	# and the great one of the square, a hand high
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.28 * s, 0.005, -0.42)))
	for j in 3:
		p.prism("cal", Parts._hex(0.20 - 0.035 * j), 0.035 * j, 0.035 * (j + 1))
	p.lathe("clk.small", PackedVector2Array([Vector2(0.075, 0.105), Vector2(0.075, 0.27), Vector2(0.0, 0.27)]), 16)
	p.lathe("glass", PackedVector2Array([Vector2(0.082, 0.105), Vector2(0.082, 0.50)]), 16)
	p.prism("cal", Parts._hex(0.125), 0.50, 0.56, {"bot": true})
	p.prism("gilt", Parts._hex(0.09), 0.56, 0.59)
	p.pop()
	for j in 3:      # wheels, on the velvet
		_wheel(p, Vector3((0.14 + 0.20 * j) * s, 0.012, -0.34 - 0.10 * (j % 2)), 0.085 - 0.018 * j)


static func _wheel(p: Kit, c: Vector3, r: float) -> void:
	p.push(Transform3D(Basis.IDENTITY, c))
	p.prism("brass", Parts._hex(r * 0.90), 0.0, 0.012)
	p.prism("brass", Parts._hex(r * 0.90, PI / 6.0), 0.0, 0.0125)
	p.prism("iron", Parts._hex(r * 0.20), 0.012, 0.045)
	p.pop()


# ------------------------------------------------------------------ the water clock
static func clock(k: Kit, z: Node3D, fy: float) -> void:
	var host: Node = z.get("host")
	var mats: Object = z.get("mats")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, fy, 0)))
	# three steps out of the pool, all of the same white stone, and a bowl on them that takes what runs over
	for j in 3:
		k.prism("cal", Plan.hexagon(1.92 - 0.27 * j, 30.0), -0.20 + 0.32 * j, 0.44 + 0.22 * j, {"top": true})
	k.prism("gilt", Plan.hexagon(1.395, 30.0), 0.80, 0.83, {"top": false})
	k.prism("cal", Plan.hexagon(1.22, 30.0), 0.88, FOOT - 0.10, {"top": true})
	k.prism("brass", Plan.hexagon(0.80, 30.0), FOOT - 0.10, FOOT - 0.05, {"top": true})
	k.lathe("brass", PackedVector2Array([Vector2(GLASS_R + 0.055, FOOT - 0.06), Vector2(GLASS_R + 0.055, FOOT + 0.05), Vector2(GLASS_R + 0.012, FOOT + 0.07)]), 48)
	# six posts of it round the glass, and the head: four courses, each let back from the one below, a gilt line in the joints
	var top := FOOT + 4.86
	for j in 6:
		var a := TAU * j / 6.0 + PI / 6.0
		var c := Vector2(cos(a), sin(a)) * 1.02
		k.prism("cal", Kit.cruci(0.085, 0.085, 2, 0.026, c), 0.88, top, {"top": false})
		k.prism("cal", Kit.cruci(0.125, 0.125, 2, 0.03, c), 0.88, 1.10)
		k.prism("gilt", Kit.cruci(0.098, 0.098, 2, 0.026, c), 1.10, 1.125)
		k.prism("gilt", Kit.cruci(0.098, 0.098, 2, 0.026, c), top - 0.20, top - 0.17, {"bot": true})
	for q: Array in [[1.42, top, top + 0.20, "cal"], [1.35, top + 0.20, top + 0.24, "gilt"], [1.30, top + 0.24, top + 0.46, "cal"], [1.02, top + 0.46, top + 0.66, "cal"], [0.96, top + 0.66, top + 0.69, "gilt"], [0.74, top + 0.69, top + 0.87, "cal"], [0.40, top + 0.87, top + 1.02, "cal"]]:
		k.prism(q[3], Plan.hexagon(q[0], 30.0), q[1], q[2], {"bot": true})
	k.prism("gilt", Plan.hexagon(0.17, 30.0), top + 1.02, top + 1.30)
	# the scale: a gilt rule up two of the posts' inner sides, a brass hoop round the glass every second hour, a broad one at the watches
	for h in 13:
		var y := FOOT + 0.05 + FULL * h / 12.0
		var broad := h % 3 == 0
		k.lathe("gilt" if broad else "brass", PackedVector2Array([Vector2(GLASS_R + 0.004, y - (0.022 if broad else 0.007)), Vector2(GLASS_R + 0.016, y - (0.022 if broad else 0.007)), Vector2(GLASS_R + 0.016, y + (0.022 if broad else 0.007)), Vector2(GLASS_R + 0.004, y + (0.022 if broad else 0.007)), Vector2(GLASS_R + 0.004, y - (0.022 if broad else 0.007))]), 48)      # (closed: one looks at the far side of it through the glass)
		if broad:
			for j in 6:
				var a := TAU * j / 6.0 + PI / 6.0
				k.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.615, y, sin(a) * 0.615), Vector3(cos(a) * 0.95, y, sin(a) * 0.95)]), 0.009, 6)
	k.lathe("glass", PackedVector2Array([Vector2(GLASS_R, FOOT), Vector2(GLASS_R, top)]), 48)
	k.prism("g.lantern", Plan.hexagon(0.42, 30.0), top - 0.03, top, {"bot": true, "top": false})
	k.sol_cyl(Vector3(0, 0, 0), 1.75, 5.0)
	k.sol_cyl(Vector3(0, -0.4, 0), 4.0, 0.6)
	k.pop()
	# the water, and the man on it
	var wk := Kit.new()
	wk.lathe("clk.water", PackedVector2Array([Vector2(GLASS_R - 0.012, 0.0), Vector2(GLASS_R - 0.012, 1.0), Vector2(GLASS_R - 0.012, 1.0), Vector2(0.0, 1.0)]), 48)
	var water: Node3D = z.call("mover", "ClockWater", wk, Transform3D(Basis.IDENTITY, Vector3(0, fy + FOOT, 0)))
	var fk := Kit.new()
	fk.lathe("gilt", PackedVector2Array([Vector2(0.20, -0.06), Vector2(0.34, -0.01), Vector2(0.36, 0.045), Vector2(0.34, 0.045), Vector2(0.28, 0.02), Vector2(0.0, 0.02)]), 36)
	fk.tube("gilt", PackedVector3Array([Vector3(0.0, 0.62, 0.10), Vector3(0.0, 0.62, GLASS_R - 0.03)]), 0.007, 6, true)      # (his staff, level: what it points at is the hour)
	var man: Node3D = z.call("mover", "ClockMan", fk, Transform3D(Basis.IDENTITY, Vector3(0, fy + FOOT, 0)))
	var body := MeshInstance3D.new()
	body.mesh = Folk.shape("quiet", 0, 0, mats)
	body.transform = Transform3D(Basis.IDENTITY.scaled(Vector3(0.56, 0.56, 0.56)), Vector3(0, 0.02, 0))
	body.layers = int(z.call("layers"))
	body.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	man.add_child(body)
	for n: Node in [water, man]:      # (he is never still, and his lamp throws no shadow: he throws none either, or the sun would be drawn anew for him in every frame)
		for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var st := {"t": 0.0, "lv": -1.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var lv := hour_of(host) / 24.0
		st["lv"] = lv
		var y := 0.05 + FULL * lv
		water.scale = Vector3(1.0, y, 1.0)
		man.position = Vector3(0, fy + FOOT + y + 0.004 * sin(float(st["t"]) * 1.3), 0)
		man.rotation = Vector3(0.010 * sin(float(st["t"]) * 0.9), 0.16 * sin(float(st["t"]) * 0.11), 0.012 * sin(float(st["t"]) * 0.7 + 1.0)))
	_threads(z, Vector3(0, fy, 0), top + 0.02)
	z.call("spot", Vector3(0, fy + top - 0.06, 0), Vector3(0, fy, 0), Color(1.0, 0.90, 0.72), 3.0, 5.5, 17.0, {"shadow": false, "att": 0.8, "fog": 0.0, "spec": 0.2, "nogi": true, "name": "ClockLamp"})
	z.call("use", Vector3(0, fy + 1.2, 0), "Read the water", func(_c: Dictionary) -> bool:
		var h := int(hour_of(host))
		var word: String = ["The water has just been let out", "The first hour", "The second hour", "The third hour", "The fourth hour", "The fifth hour", "The sixth hour", "The seventh hour", "The eighth hour", "The ninth hour", "The tenth hour", "The eleventh hour", "The middle of the day", "The first after the middle", "The second after the middle", "The third after the middle",
			"The fourth after the middle", "The fifth after the middle", "The sixth after the middle", "The seventh after the middle", "The eighth after the middle", "The ninth after the middle", "The tenth after the middle", "The last hour"][clampi(h, 0, 23)]
		host.call("toast", word, "It runs in a cup at a time, and the man who stands on it is as high as the day is old. At midnight somebody pulls the plug, and he goes down past all of it in a minute. I know that minute. In the Offices we have it at the end of every quarter.", 9.0)
		return true, {"sub": "He stands as high as the day is old", "reach": 6.6, "wide": 3.2})


static func hour_of(host: Object) -> float:
	var sim: Variant = host.get("sim")
	if sim is Node and (sim as Node).get("clock_min") != null:
		return fposmod(float((sim as Node).get("clock_min")) / 60.0, 24.0)
	return 10.0


## what runs over: six threads of water from the head's corners to the pool
static func _threads(z: Node3D, at: Vector3, y0: float) -> void:
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/fountain_jet.gdshader")
	sm.set_shader_parameter("flow_rate", 1.5)
	sm.set_shader_parameter("flutter_amp", 0.010)
	sm.set_shader_parameter("opacity", 0.75)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y1 := 0.31
	var T := sqrt(2.0 * (y0 - y1) / 9.81)
	const N := 14
	const M := 8
	for j in 6:
		var a := TAU * j / 6.0 + PI / 6.0
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var ring := func(i: int) -> Array:
			var u := float(i) / N
			var t := T * sqrt(u)       # (as many rings where it is slow as where it is fast)
			var c := out * (1.44 + 0.62 * t) + Vector3(0, y0 - 0.5 * 9.81 * t * t, 0)
			var v := (out * 0.62 + Vector3(0, -9.81 * t, 0)).normalized()
			var n := side.cross(v).normalized()
			var r := lerpf(0.034, 0.016, smoothstep(0.0, 0.35, u)) + 0.030 * smoothstep(0.55, 1.0, u)      # (it draws thin as it falls, and then it breaks)
			var out_a: Array = []
			for q in M + 1:
				var b := TAU * q / M
				var d := side * cos(b) + n * sin(b)
				out_a.append([c + d * r, d, Vector2(float(q) / M, u), Color(1.0, 0.15 + 0.8 * smoothstep(0.35, 1.0, u), lerpf(0.85, 0.50, u))])
			return out_a
		var prev: Array = ring.call(0)
		for i in range(1, N + 1):
			var cur: Array = ring.call(i)
			for q in M:
				for w: Array in [prev[q], prev[q + 1], cur[q + 1], prev[q], cur[q + 1], cur[q]]:
					st.set_normal(w[1])
					st.set_uv(w[2])
					st.set_color(w[3])
					st.add_vertex(w[0])
			prev = cur
	var mi := MeshInstance3D.new()
	mi.name = "ClockThreads"
	mi.mesh = st.commit()
	mi.material_override = sm
	mi.position = at
	mi.layers = int(z.call("layers"))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)


# ------------------------------------------------------------------ the lift's lantern, and the way to it
## a hollow ring of stone or metal round the shaft
static func _hoop(k: Kit, key: String, ro: float, ri: float, y0: float, y1: float) -> void:
	var o := Plan.ngon(6, ro, 30.0)
	var i := Plan.ngon(6, ri, 30.0)
	k.prism(key, o, y0, y1, {"top": false})
	k.band(key, o, i, y1)
	k.band(key, o, i, y0, false)
	for j in 6:
		var a := i[j]
		var b := i[(j + 1) % 6]
		var n := -(a + b).normalized()
		k.quad(key, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(n.x, 0, n.y))


static func lantern(k: Kit, z: Node3D, base: Transform3D, stops: Array) -> void:
	k.push(base)
	var hx := Plan.ngon(6, LAN_R, 30.0)
	for j: int in [1, 2, 3, 4]:      # (the other two corners are in the wall)
		var c := hx[j]
		k.prism("cream", Kit.cruci(0.115, 0.115, 2, 0.034, c), 0.0, 8.55, {"top": false})
		k.prism("blk", Kit.cruci(0.155, 0.155, 2, 0.036, c), 0.0, 0.42)
		k.prism("gilt", Kit.cruci(0.128, 0.128, 2, 0.034, c), 0.42, 0.45)
		k.prism("gilt", Kit.cruci(0.128, 0.128, 2, 0.034, c), 2.80, 2.86, {"bot": true})
		k.prism("cream", Kit.cruci(0.150, 0.150, 2, 0.036, c), 2.86, 3.02, {"bot": true})
		k.sol_box(c.x - 0.14, 0.0, c.y - 0.14, c.x + 0.14, 5.0, c.y + 0.14)
	_hoop(k, "cream", LAN_R + 0.10, LAN_R - 0.12, 2.98, 3.16)
	_hoop(k, "gilt", LAN_R + 0.06, LAN_R - 0.10, 3.16, 3.19)
	for j in 5:
		var a := hx[j]
		var b := hx[j + 1]
		var m := (a + b) * 0.5
		var n := m.normalized()
		var front := j == 2
		k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(m.x, 0, m.y)))
		var y0 := 4.16 if front else 3.19
		for s: float in [-1.0, 1.0]:      # alabaster, lit from the inside; seen from the cage too
			k.quad("g.lantern", Vector3(-1.0 * s, y0, 0.0), Vector3(1.0 * s, y0, 0.0), Vector3(1.0 * s, 8.44, 0.0), Vector3(-1.0 * s, 8.44, 0.0), Vector3(0, 0, s))
		for x: float in [-0.34, 0.34]:
			k.bx("gilt", x - 0.016, y0, -0.03, x + 0.016, 8.44, 0.05, 0.0, "tb")
		for q in (3 if front else 4):
			var y := 8.44 - 1.07 * (q + 1)
			k.bx("gilt", -1.0, y - 0.016, -0.03, 1.0, y + 0.016, 0.04, 0.0, "we")
		if front:
			k.bx("brzb", -0.96, 3.19, -0.05, 0.96, 4.10, 0.05, 0.015, "")
			k.panel("sign.up", Vector3(-0.82, 3.27, 0.056), Vector3(0.82, 3.27, 0.056), Vector3(0.82, 4.02, 0.056), Vector3(-0.82, 4.02, 0.056), Vector3.BACK)
			k.bx("gilt", -1.0, 4.10, -0.05, 1.0, 4.16, 0.06, 0.0, "we")
			# the rod, a tick for every floor it stops at
			k.tube("brzb", PackedVector3Array([Vector3(0, 4.30, 0.11), Vector3(0, 8.36, 0.11)]), 0.014, 8)
			for st: Array in stops:
				var y := _mark(float(st[0]))
				k.bx("brzb", -0.17, y - 0.011, 0.03, 0.17, y + 0.011, 0.10, 0.0, "")
		k.pop()
	_hoop(k, "cream", LAN_R + 0.20, LAN_R - 0.16, 8.44, 8.70)
	_hoop(k, "gilt", LAN_R + 0.14, LAN_R - 0.14, 8.70, 8.75)
	_hoop(k, "cream", LAN_R + 0.36, LAN_R - 0.16, 8.75, 9.02)
	_hoop(k, "gilt", LAN_R + 0.28, LAN_R - 0.14, 9.02, 9.06)
	_hoop(k, "cream", LAN_R + 0.10, LAN_R - 0.16, 9.06, 9.30)
	k.pop()
	var b := Kit.new()
	b.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	b.prism("obs", Parts._hex(0.125), -0.035, 0.035, {"bot": true})
	b.prism("gilt", Parts._hex(0.070), 0.035, 0.050)
	b.pop()
	var out := base * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-LAN_R * 0.8660254, 0, 0))      # (its +z toward the square)
	var bead: Node3D = z.call("mover", "LiftBead", b, out * Transform3D(Basis.IDENTITY, Vector3(0, _mark(float(stops[2][0])), 0.13)))
	var lift: Dictionary = z.get_meta("lift")
	(z.get("pticks") as Array).append(func(_dt: float) -> void:
		var y := _mark(float(lift["y"]))
		if absf(bead.position.y - (out.origin.y + y)) > 0.0004:
			bead.position = out * Vector3(0, y, 0.13))
	z.call("omni", base * Vector3(-0.3, 6.2, 0), Color(1.0, 0.82, 0.58), 1.0, 9.0, {"att": 0.9, "fog": 0.3, "spec": 0.0, "far": 90.0, "name": "Lantern"})
	z.call("spot", base * Vector3(-2.05, 4.0, 0), base * Vector3(-3.5, 0, 0), Color(1.0, 0.84, 0.62), 2.6, 6.5, 40.0, {"shadow": true, "size": 0.06, "att": 0.9, "fog": 0.3, "spec": 0.1, "far": 60.0, "edge": 0.7, "name": "LanternFoot"})


## how high the bead stands for a cage at this height
static func _mark(y: float) -> float:
	return lerpf(4.52, 8.14, (y - 75.0) / 270.0)


## the one green line in the floor: from the arch one comes in by, past two sides of the square, to the lift's gate
static func way(k: Kit, fy: float, lift_a: float, lift_r: float) -> void:
	var r := 16.9 / 0.8660254
	var pts := PackedVector2Array([Vector2(0, 24.1), Vector2(0, 16.9)])
	for a: float in [120.0, 180.0, 240.0]:
		pts.append(Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a))) * r)
	var e := Vector2(cos(lift_a), sin(lift_a))
	pts.append(e * (lift_r - 3.0))
	for q: Array in [["brass", 0.40, 0.003], ["neph", 0.365, 0.008]]:      # (five millimetres apart, or it flickers from the galleries)
		for poly: PackedVector2Array in Geometry2D.offset_polyline(pts, q[1], Geometry2D.JOIN_MITER, Geometry2D.END_BUTT):
			k.flat(q[0], poly, fy + float(q[2]))
		k.flat(q[0], Plan.ngon(6, float(q[1]) + 0.86, rad_to_deg(lift_a) + 30.0, e * (lift_r - 3.2)), fy + float(q[2]) + 0.002)
