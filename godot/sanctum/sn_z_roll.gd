extends RefCounted
## THE ROLL (module C, between the trunk and the Forum): a long low dark hall whose two walls are the State. Five thousand plates, a
## name in each, lit when its owner is at home; a third are; one in fourteen has a bar across it. At the far end, daylight.
##   the section: walls three plates of dark stone deep, a corbelled vault closing over them step by step; one strip of floor.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Throat := preload("res://sanctum/sn_z_throat.gd")

const HX := 6.0
const L := -58.4              # its end: the Forum's arcade
const Y0 := 1.05              # the first row of names
const ROWS := 19
const BAYS := 10
const KEYS := ["blk", "bas", "dark", "ashd", "ash", "anc", "ancd", "brz", "brzb", "brass", "gilt", "f.black", "f.nave", "g.warm", "g.cyan", "g.dim", "parch", "wood", "velv", "alab", "obs", "carve"]


static func materials(mats: Object) -> void:
	for s in 2:
		var m := ShaderMaterial.new()
		m.shader = load("res://sanctum/shaders/sn_roll.gdshader")
		m.set_shader_parameter("signs", mats.call("signs"))
		m.set_shader_parameter("alb", mats.call("tex", "stone.alabaster", "albedo"))
		m.set_shader_parameter("seed", float(s))
		mats.call("add", "names%d" % s, {"mat": m, "gi": Color(0.2, 0.18, 0.15), "emit": Color(1.0, 0.70, 0.38), "e": 0.22, "lit": 1.0})


## what stands in this room's doorway on the Forum while the room itself is not drawn: the dark of it
static func blind(k: Kit) -> void:
	# (right behind the Forum's own wall, and a little under its floor: farther in, one saw the sky where this room's threshold is)
	k.quad("obs", Vector3(-4.4, -0.05, L - 0.48), Vector3(4.4, -0.05, L - 0.48), Vector3(4.4, 9.0, L - 0.48), Vector3(-4.4, 9.0, L - 0.48), Vector3.FORWARD)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, 1.6), 0.0])
	k.flat("f.nave", Plan.rect(-HX, L, HX, 3.0), 0.0)
	k.sol_box(-HX - 1, -1, L - 0.6, HX + 1, 0, 3.6)
	# the walls: ten bays of names between piers of black stone, a step for the feet, a rail for the hand
	var bay := (absf(L) - 5.0) / BAYS
	for s: float in [-1.0, 1.0]:
		var x := s * HX
		var top := Y0 + ROWS * 0.36
		for i in BAYS:
			var zc := -2.6 - bay * (i + 0.5)
			var hw := floorf((bay - 0.62) / 0.48) * 0.24
			var key := "names0" if s < 0.0 else "names1"
			var c0 := roundf(zc / 0.48) * 0.48
			k.quad(key, Vector3(x, Y0 + 0.03, c0 - hw), Vector3(x, Y0 + 0.03, c0 + hw), Vector3(x, top, c0 + hw), Vector3(x, top, c0 - hw), Vector3(-s, 0, 0), Vector2(0, 0))
			for e: float in [-1.0, 1.0]:
				k.bx("blk", minf(x, x - s * 0.05), 0.0, minf(c0 + e * hw, zc + e * bay * 0.5), maxf(x, x - s * 0.05), top + 0.4, maxf(c0 + e * hw, zc + e * bay * 0.5), 0.0, "tb")
			k.pier("blk", Vector2(x - s * 0.02, zc - bay * 0.5), 0.0, top + 0.42, 0.42, 0.30, 3, 0.07, {"base": 2, "bs": 0.06, "bh": 0.22, "head": 2, "hs": 0.08, "hh": 0.16})
			# a cowled lamp on each pier, its light on the floor only
			k.push(k.at(Vector3(x - s * 0.44, 0.62, zc - bay * 0.5), -s * PI * 0.5))
			k.bx("brz", -0.13, 0.0, 0.0, 0.13, 0.16, 0.10, 0.012, "n")
			k.quad("g.warm", Vector3(-0.10, -0.004, 0.01), Vector3(0.10, -0.004, 0.01), Vector3(0.10, -0.004, 0.09), Vector3(-0.10, -0.004, 0.09), Vector3.DOWN)
			k.pop()
		# the last two metres of the wall, at either end: ruled like the rest, and blank. There is room for a few hundred more (*proposed*)
		k.pier("blk", Vector2(x - s * 0.02, -2.6), 0.0, top + 0.42, 0.42, 0.30, 3, 0.07, {"base": 2, "bs": 0.06, "bh": 0.22, "head": 2, "hs": 0.08, "hh": 0.16})
		for q: Array in [[L, -2.6 - bay * BAYS], [-2.6, 0.0]]:
			k.wall("blk", Vector2(x, q[0]), Vector2(x, q[1]), 0.4, 0.0, top + 0.42, [], {"at": Vector2(0, -30), "solid": false})
			var n := floori((float(q[1]) - float(q[0]) - 0.36) / 0.48)
			for c in n:
				for r in ROWS:
					k.put(_blank(k), k.at(Vector3(x, Y0 + 0.36 * (r + 0.5) + 0.03, (float(q[0]) + float(q[1])) * 0.5 + (c - (n - 1) * 0.5) * 0.48), -s * PI * 0.5))
		k.bx("blk", minf(x, x - s * 0.05), 0.0, L, maxf(x, x - s * 0.05), Y0 + 0.03, -2.4, 0.0, "b")
		k.bx("blk", minf(x, x - s * 0.05), top, L, maxf(x, x - s * 0.05), top + 0.42, -2.4, 0.0, "")
		k.sb("bas", minf(x, x - s * 0.62), 0.0, L, maxf(x, x - s * 0.62), 0.16, -2.6, 0.02, "be" if s > 0.0 else "bw")
		k.tube("brass", PackedVector3Array([Vector3(x - s * 0.52, 1.0, L + 0.4), Vector3(x - s * 0.52, 1.0, -2.9)]), 0.028, 8, true)
		for i in BAYS * 2 + 1:
			var zz := -2.9 - (absf(L) - 3.5) * i / (BAYS * 2.0)
			k.tube("brass", PackedVector3Array([Vector3(x - s * 0.52, 0.16, zz), Vector3(x - s * 0.52, 1.0, zz)]), 0.018, 6)
		k.sol_box(minf(x, x - s * 0.58), 0.0, L, maxf(x, x - s * 0.58), 1.1, -2.6)
		k.sol_box(minf(x, x + s), 0.0, L, maxf(x, x + s), 10.0, 3.0)
		# the vault: six courses out from the wall's head, each over the last
		for j in 6:
			var y := top + 0.42 + 0.33 * j
			var o := 0.10 + 0.74 * j
			k.bx("dark" if j % 2 == 0 else "bas", minf(x, x - s * (o + 0.8)), y, L, maxf(x, x - s * (o + 0.8)), y + 0.33, 0.0, 0.0, "tns" + ("e" if s > 0.0 else "w"))
			if j in [1, 3, 5]:
				k.bx("brz", minf(x - s * (o + 0.8), x - s * (o + 0.815)), y + 0.05, L, maxf(x - s * (o + 0.8), x - s * (o + 0.815)), y + 0.09, 0.0, 0.0, "tn")
	k.flat("bas", Plan.rect(-1.5, L, 1.5, 0), 10.3, false)
	# the trunk's lobby: the old white, the car's door
	k.wall("anc", Vector2(-HX, 3.0), Vector2(HX, 3.0), 0.6, 0.0, 10.3, [{"s": HX, "w": 2.4, "h": 3.2}], {"at": Vector2(0, -10), "orders": 3, "od": 0.12, "os": 0.2, "sillkey": "ancd", "revkey": "ancd"})
	for s: float in [-1.0, 1.0]:
		k.wall("anc", Vector2(s * HX, 0.0), Vector2(s * HX, 3.0), 0.5, 0.0, 10.3, [], {"at": Vector2(0, 1.5), "solid": false})
		k.bx("g.cyan", s * 1.95 - 0.02, 0.5, 2.96, s * 1.95 + 0.02, 3.4, 3.0, 0.0, "s")
		for j in 3:
			k.bx("anc", minf(s * (3.0 + j), s * (3.7 + j)), 0.3, 2.86, maxf(s * (3.0 + j), s * (3.7 + j)), 9.0 - 0.8 * j, 3.0, 0.04, "s")
	k.flat("anc", Plan.rect(-HX, 0, HX, 3.0), 10.3, false)
	k.wall("dark", Vector2(-HX, 0.0), Vector2(HX, 0.0), 0.3, 8.0, 10.3, [], {"at": Vector2(0, 5), "solid": false, "back": true, "backkey": "dark"})      # (its back is what closes the vault over one's head)
	k.flat("dark", Plan.rect(-HX, -0.3, HX, 0.0), 8.0, false)
	var fl := func(q: Kit, s: float) -> void:
		q.bx("anc", minf(s * 0.004, s * 1.196), 0.0, -0.07, maxf(s * 0.004, s * 1.196), 3.2, 0.07, 0.03)
		q.bx("ancd", minf(s * 0.004, s * 0.05), 0.0, -0.08, maxf(s * 0.004, s * 0.05), 3.2, 0.08, 0.0)
	z.call("door", "Trunk", k.at(Vector3(0, 0, 3.3)), 2.4, 3.2, func(q: Kit) -> void: fl.call(q, -1.0), func(q: Kit) -> void: fl.call(q, 1.0), {"when": func() -> bool: return false})
	k.sol_box(-1.5, 0.0, 3.45, 1.5, 3.4, 3.8)      # (behind the car's door, which is never seen open; the board is for the slit between its leaves)
	k.bx("obs", -1.4, 0.0, 3.42, 1.4, 3.4, 3.45, 0.0, "sewb")
	var host: Node = z.get("host")
	z.call("use", Vector3(0, 1.4, 2.6), "Call the trunk car", func(_c: Dictionary) -> bool:
		host.call("ride", "throat", Vector3(cos(Throat.car()) * 16.4, 75.1, sin(Throat.car()) * 16.4), 0.0, "Back to the third threshold")
		return true, {"sub": "Down to the Visor", "reach": 3.0})
	# the way out to the light
	# (as deep as leaves the last twenty centimetres to the Forum's own wall)
	k.wall("dark", Vector2(-HX, L), Vector2(HX, L), 0.357, 0.0, 10.3, [{"s": HX, "w": 7.6, "h": 8.4, "head": "step", "n": 5, "rise": 2.6}], {"at": Vector2(0, -20), "orders": 2, "od": 0.14, "os": 0.2, "sillkey": "bas", "revkey": "bas"})      # (a sill of brass under that much day lay in the black floor as a yellow patch nobody could explain: the bounced light mirrors it)
	# the keeper's lectern, a third of the way: the book of those who have withdrawn
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -20.0)))
	k.prism("blk", Kit.cruci(0.62, 0.42, 3, 0.07), 0.0, 0.14)
	k.prism("bas", Kit.cruci(0.40, 0.24, 3, 0.06), 0.14, 0.96, {"top": false})
	k.taper("brz", Kit.cruci(0.42, 0.26, 2, 0.05), 0.96, Kit.cruci(0.66, 0.42, 2, 0.05), 1.06, {"bot": true})
	k.face("brz", PackedVector3Array([Vector3(-0.62, 1.06, 0.40), Vector3(0.62, 1.06, 0.40), Vector3(0.62, 1.30, -0.36), Vector3(-0.62, 1.30, -0.36)]), Vector3(0, 0.95, 0.3))
	for s: float in [-1.0, 1.0]:      # (its two cheeks: a sloped desk has sides)
		k.face("brz", PackedVector3Array([Vector3(s * 0.62, 1.04, 0.40), Vector3(s * 0.62, 1.06, 0.40), Vector3(s * 0.62, 1.30, -0.36), Vector3(s * 0.62, 1.04, -0.36)]), Vector3(s, 0, 0))
	k.bx("brz", -0.62, 1.04, -0.40, 0.62, 1.30, -0.35, 0.01, "b")
	# open at the last page written: a name to a line and the day of it, one hand; eleven lines of this winter; and one ruled for the next
	for s: float in [-1.0, 1.0]:
		var a := Vector3(-0.50 if s < 0.0 else 0.02, 1.10 if s < 0.0 else 1.13, 0.30)      # (the foot of the page, left to right as the reader has it)
		var b := Vector3(-0.02 if s < 0.0 else 0.50, 1.13 if s < 0.0 else 1.10, 0.30)
		var up := Vector3(0, 0.19, -0.60)
		k.panel("page.b" if s < 0.0 else "page.c", a, b, b + up, a + up, Vector3(-0.06 * s, 0.95, 0.3))
		k.bx("obs", minf(s * 0.02, s * 0.53), 1.055, 0.27, maxf(s * 0.02, s * 0.53), 1.085, 0.33, 0.0, "b")
	k.sol_box(-0.62, 0.0, -0.42, 0.62, 1.4, 0.42)
	k.pop()
	k.put(Parts.desk_lamp(k), k.at(Vector3(0.0, 1.29, -20.42), 0.0))
	z.call("use", Vector3(0, 1.3, -19.6), "Read the open page", func(_c: Dictionary) -> bool:
		host.call("toast", "The book of those withdrawn", "Three hundred and fifty-one names, with a day to each, and all in one hand, which cannot be, since the first is six hundred years old. The last eleven are dated this winter, and the first of those is the Elder who hears petitions. The queue has not been told. Nor was I, and the queue is mine. The next line is ruled, and blank. I have kept books all my life, and had not met one before that was waiting.", 12.0)
		return true, {"sub": "It is kept open", "reach": 2.6})
	# benches down the middle, for those who come to look one name up
	for i in 5:
		if i == 1:
			continue
		k.put(Parts.bench(k, 2.2, "blk", "bas"), k.at(Vector3(0, 0, -10.0 - 10.0 * i), PI * 0.5))
	_light(z, bay)


## a plate nobody has cut a name in yet
static func _blank(k: Kit) -> String:
	if not k.has_part("blank"):
		k.part("blank", 40.0).bx("bas", -0.215, -0.155, 0.0, 0.215, 0.155, 0.024, 0.007, "n")
	return "blank"


static func _light(z: Node3D, bay: float) -> void:
	var am := Color(1.0, 0.80, 0.54)
	var len := absf(L) - 5.0
	for s: float in [-1.0, 1.0]:
		for i in 2:
			z.call("area", Vector3(s * (HX - 0.1), 4.4, -2.6 - len * (0.25 + 0.5 * i)), Vector3(-s, 0, 0), len * 0.5, 6.4, am, 0.044, 14.0, {"fog": 1.2, "spec": 0.0, "nogi": true})      # (what three hundred lit names shed on the floor before them and on the backs of those who read the others)
		for i in BAYS:
			z.call("spot", Vector3(s * (HX - 0.55), 0.60, -2.6 - bay * (i + 1.0)), Vector3(s * (HX - 1.1), 0.0, -2.6 - bay * (i + 1.0)), am, 1.1, 3.0, 62.0, {"far": 45.0, "nogi": true, "fog": 0.0, "spec": 0.0})
	# the keeper's lamp: warm on the page, green through the shade
	z.call("spot", Vector3(0, 1.60, -20.38), Vector3(0, 1.14, -19.90), Color(1.0, 0.90, 0.70), 0.62, 2.4, 66.0, {"att": 0.9, "fog": 0.0, "spec": 0.05, "edge": 0.6, "nogi": true, "name": "Page"})
	z.call("omni", Vector3(0, 1.95, -20.3), Color(0.70, 1.0, 0.78), 0.16, 3.0, {"att": 1.2, "fog": 0.5, "spec": 0.0})
	z.call("omni", Vector3(0, 6.5, 1.2), Color(0.82, 0.95, 1.0), 1.0, 9.0, {"att": 1.0, "fog": 0.4, "spec": 0.10})
	# the Forum's day, down the hall
	z.call("area", Vector3(0, 4.4, L + 0.3), Vector3(0, -0.10, 1), 7.4, 8.0, Color(0.92, 0.98, 1.0), 1.1, 44.0, {"shadow": true, "fog": 1.3, "spec": 0.0, "name": "ForumDay"})
	z.call("bounce", Vector3(0, 5.1, L * 0.5 + 1.0), Vector3(13.5, 11.5, absf(L) + 6.0), {"interior": true, "energy": 1.1, "prop": 0.5, "without": ["brass"]})      # (the brass is the two handrails)
	z.call("probe", Vector3(0, 5.0, L * 0.5 + 1.5), Vector3(12.2, 10.6, absf(L) + 3.0), {"off": Vector3(0, -3.2, 14.0)})
	z.call("dust", Vector3(0, 4.0, L + 12.0), Vector3(9, 8, 22), 260, Color(0.95, 0.98, 1.0), 0.016)
