extends RefCounted
## THE REGISTER (the podium, sector S): what is behind the giant. Fifty-four desks in rows, each with its green lamp and its own
## brass tube from the ceiling; two floors of file boxes; the upper offices' frosted windows, some lit, someone passing. All the
## desks face the door one comes in by, so the first thing a petitioner sees is every clerk's covered face.
##   the light: nephrite and lamp oil. Green low, amber high.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const HX := 15.0
const HZ := -36.0
const GY := 4.8          # the gallery's floor
const GD := 3.2          # its depth
const TOP := 13.2

const KEYS := ["cream", "ash", "blk", "brz", "brzb", "brass", "wood", "parch", "velv", "blkc", "musl", "obs", "g.neph", "g.warm", "g.dim", "f.pale", "f.loz", "f.black", "carve", "gilt", "rug", "dark"]


static func materials(_mats: Object) -> void:
	pass


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -1.6), 0.0])
	k.flat("f.loz", Plan.rect(-2.3, HZ, 2.3, 0), 0.0)
	for s: float in [-1.0, 1.0]:
		k.flat("f.pale", Plan.rect(s * 2.3, HZ, s * HX, 0), 0.0)
	k.sol_box(-HX - 1, -1, -53, HX + 1, 0, 0.5)
	# the walls: cream stone, frosted windows high up, the door out under the clock
	var win := func(n: int, L: float) -> Array:
		var a: Array = []
		for j in n:
			a.append({"s": L * (j + 0.5) / n, "w": 2.4, "y": 9.75, "h": 2.7, "head": "step", "n": 3, "rise": 0.6, "fill": "frost", "fill_d": 0.45, "shut": true})
		return a
	for s: float in [-1.0, 1.0]:
		k.wall("cream", Vector2(s * HX, 0), Vector2(s * HX, HZ), 0.6, 0.0, TOP, win.call(8, 36.0), {"at": Vector2(0, -18), "orders": 2, "od": 0.14, "os": 0.12, "sillkey": "brass"})
	var no: Array = win.call(5, 30.0)
	no.append({"s": HX, "w": 3.0, "h": 4.4, "head": "flat"})
	k.wall("cream", Vector2(-HX, HZ), Vector2(HX, HZ), 0.8, 0.0, TOP, no, {"at": Vector2(0, -18), "orders": 2, "od": 0.2, "os": 0.16, "sillkey": "blk"})
	k.wall("cream", Vector2(-HX, 0), Vector2(HX, 0), 0.3, 0.0, TOP, [{"s": HX, "w": 2.2, "h": 5.0}], {"at": Vector2(0, -18), "orders": 1, "od": 0.12, "os": 0.2, "sillkey": "blk"})
	# the ceiling: beams a desk row apart, and down the middle a trough of alabaster
	for s: float in [-1.0, 1.0]:
		k.flat("cream", Plan.rect(s * 4.0, HZ, s * HX, 0), TOP, false)
	var tr := Plan.rect(-4.0, HZ, 4.0, 0)
	k.sweep("cream", tr, Kit.prof_coffer(4, 0.5, 0.34), TOP, {"closed": true})
	k.flat("g.dim", Kit.inset(tr, 2.0), TOP + 1.36, false)
	for i in 8:
		var zc := -2.25 - 4.5 * i
		for s: float in [-1.0, 1.0]:
			k.bx("cream", minf(s * 3.9, s * HX), TOP - 0.62, zc - 0.28, maxf(s * 3.9, s * HX), TOP, zc + 0.28, 0.0, "t")
			k.bx("cream", minf(s * 3.9, s * HX), TOP - 0.86, zc - 0.14, maxf(s * 3.9, s * HX), TOP - 0.62, zc + 0.14, 0.0, "t")
		k.bx("brz", -2.05, TOP + 1.2, zc - 0.05, 2.05, TOP + 1.36, zc + 0.05)
	k.bx("brz", -0.05, TOP + 1.24, HZ + 2.0, 0.05, TOP + 1.36, -2.0)
	# the gallery on its bronze posts, all round but the door's side
	var slab := func(x0: float, z0: float, x1: float, z1: float) -> void:
		k.sb("ash", x0, GY - 0.34, z0, x1, GY, z1, 0.0)
		k.flat("f.pale", Plan.rect(x0, z0, x1, z1), GY + 0.006)
	slab.call(-HX, HZ, -HX + GD, -3.4)
	slab.call(HX - GD, HZ, HX, -3.4)
	slab.call(-HX + GD, HZ, HX - GD, HZ + GD)
	var edge := PackedVector2Array([Vector2(-HX + GD, -3.4), Vector2(-HX + GD, HZ + GD), Vector2(HX - GD, HZ + GD), Vector2(HX - GD, -3.4)])
	k.sweep("brz", edge, PackedVector2Array([Vector2(0.0, -0.42), Vector2(0.10, -0.42), Vector2(0.10, -0.06), Vector2(0.16, -0.06), Vector2(0.16, 0.02), Vector2(0, 0.02)]), GY, {"at": Vector2(0, -12)})
	Parts.rails(k, Vector2(-HX + GD - 0.06, -3.5), Vector2(-HX + GD - 0.06, HZ + GD), GY, 2.0)
	Parts.rails(k, Vector2(-HX + GD, HZ + GD - 0.06), Vector2(HX - GD, HZ + GD - 0.06), GY, 2.0)
	Parts.rails(k, Vector2(HX - GD + 0.06, HZ + GD), Vector2(HX - GD + 0.06, -3.5), GY, 2.0)
	for s: float in [-1.0, 1.0]:
		for i in 8:
			var zc := -3.7 - 4.2 * i
			k.pier("brz", Vector2(s * (HX - GD + 0.05), zc), 0.0, GY - 0.34, 0.13, 0.13, 2, 0.035, {"base": 2, "bs": 0.05, "bh": 0.12, "head": 3, "hs": 0.06, "hh": 0.10})
	for x: float in [-7.6, -3.4, 3.4, 7.6]:
		k.pier("brz", Vector2(x, HZ + GD - 0.05), 0.0, GY - 0.34, 0.13, 0.13, 2, 0.035, {"base": 2, "bs": 0.05, "bh": 0.12, "head": 3, "hs": 0.06, "hh": 0.10})
	# two winding stairs up to it, by the entrance
	for s: float in [-1.0, 1.0]:
		var c := Vector2(s * (HX - 1.55), -1.85)
		k.lathe_at("brz", c, PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.10, 6.0), Vector2(0.14, 6.0), Vector2(0.0, 6.2)]), 12)
		k.helix("brz", c, 0.10, 1.25, 0.0, PI * 0.5 if s > 0 else PI * 0.5, -s * TAU / 26.0, GY / 26.0, 26, {"thick": 0.05, "nose": "brass", "per": 2})
		k.helix_wall("brass", c, 1.24, 0.03, 0.05, PI * 0.5, PI * 0.5 - s * TAU, 40, func(a: float) -> float: return absf(a - PI * 0.5) / TAU * GY + 0.95, {"solid": false})
	# the shelves: two floors of boxes
	for s: float in [-1.0, 1.0]:
		for i in 10:
			var zc := -5.2 - 3.06 * i
			k.put(Parts.shelf(k, 3.0, 4.1, (i * 3 + (1 if s > 0 else 0)) % 5), k.at(Vector3(s * HX, 0, zc), -s * PI * 0.5))
			k.put(Parts.shelf(k, 3.0, 4.1, (i * 2 + (2 if s > 0 else 0)) % 5), k.at(Vector3(s * HX, GY, zc), -s * PI * 0.5))
	for x: float in [-10.0, -6.9, -3.6, 3.6, 6.9, 10.0]:
		k.put(Parts.shelf(k, 3.0, 4.1, int(absf(x)) % 5), k.at(Vector3(x, GY, HZ), 0.0))
		if absf(x) > 4.0:
			k.put(Parts.shelf(k, 3.0, 4.1, int(absf(x) + 2) % 5), k.at(Vector3(x, 0, HZ), 0.0))
	# ladders on rails
	for q: Array in [[-1.0, -14.0, 0.0], [1.0, -22.0, 0.0], [1.0, -10.0, GY]]:
		var s: float = q[0]
		for dz: float in [-0.24, 0.24]:
			k.tube("wood", PackedVector3Array([Vector3(s * (HX - 1.25), q[2], float(q[1]) + dz), Vector3(s * (HX - 0.55), float(q[2]) + 4.0, float(q[1]) + dz)]), 0.026, 6)
		for j in 11:
			var t := (j + 0.7) / 11.6
			k.bx("wood", s * (HX - 1.25 + 0.70 * t) - 0.03, float(q[2]) + 4.0 * t - 0.012, float(q[1]) - 0.24, s * (HX - 1.25 + 0.70 * t) + 0.03, float(q[2]) + 4.0 * t + 0.012, float(q[1]) + 0.24)
	# the desks, and over every one its tube
	var dt := k.part("drop", 90.0)
	dt.tube("tube", PackedVector3Array([Vector3(0, 11.0, 0), Vector3(0, 1.18, 0)]), 0.042, 8)
	dt.lathe("brass", PackedVector2Array([Vector2(0.10, 1.04), Vector2(0.055, 1.12), Vector2(0.042, 1.2)]), 14)
	dt.lathe("brass", PackedVector2Array([Vector2(0.10, 1.04), Vector2(0.055, 1.12), Vector2(0.042, 1.2)]), 14, 0.0, TAU, true)
	for s: float in [-1.0, 1.0]:
		for c in 3:
			var x := s * (4.0 + 2.55 * c)
			k.tube("tube", PackedVector3Array([Vector3(x + 0.72, 11.0, -1.0), Vector3(x + 0.72, 11.0, HZ + 0.2)]), 0.11, 10)
			for i in 8:
				k.bx("brz", x + 0.70, 11.1, -2.25 - 4.5 * i - 0.02, x + 0.74, TOP - 0.8, -2.25 - 4.5 * i + 0.02)
			for j in 9:
				var zd := -7.0 - 2.7 * j
				k.put(Parts.desk(k, (j * 3 + c * 5 + (7 if s > 0 else 0)) % 7), k.at(Vector3(x, 0, zd)))
				k.put("drop", k.at(Vector3(x + 0.72, 0, zd + 0.1)))
	z.call("portieres", k, {"ward": ["port.s", "brass", 0.14, Vector2.ZERO, "cream", 0.02]})
	# the Paper Gate's passage
	k.flat("f.black", Plan.rect(-2.5, -52, 2.5, HZ - 0.8), 0.0)
	for s: float in [-1.0, 1.0]:
		k.wall("ash", Vector2(s * 2.5, HZ - 0.8), Vector2(s * 2.5, -52), 0.5, 0.0, 5.0, [], {"at": Vector2(0, -44)})
		k.sweep("blk", PackedVector2Array([Vector2(s * 2.5, HZ - 0.8), Vector2(s * 2.5, -52)]), Kit.prof_skirt(0.4, 0.1), 0.0, {"at": Vector2(0, -44)})
		for j in 3:
			k.tube("tube", PackedVector3Array([Vector3(s * (2.25 - 0.3 * j), 4.6, HZ - 0.6), Vector3(s * (2.25 - 0.3 * j), 4.6, -52.0)]), 0.11, 10)
		for i in 4:
			var zc := HZ - 2.4 - 4.0 * i
			k.bx("ash", minf(s * 2.5, s * 2.16), 0.0, zc - 0.35, maxf(s * 2.5, s * 2.16), 5.0, zc + 0.35, 0.02, "tb")
			if i < 3:
				k.put(Parts.sconce(k), k.at(Vector3(s * 2.5, 1.9, zc - 2.0), -s * PI * 0.5))
	k.flat("ash", Plan.rect(-2.5, -52, 2.5, HZ - 0.8), 5.0, false)
	z.call("bronze", "PaperGate", k.at(Vector3(0, 0, HZ - 0.5)), 3.0, 4.4)
	# the engines of the place
	for s: float in [-1.0, 1.0]:
		z.call("figure", "res://data/stations/eternian_state/eternian_pneumatic_tube_dispatch_rig.glb", Vector3(s * 5.6, 0, HZ + 4.6), 0.0, 2.7, {"solid": true})
	z.call("figure", "res://data/stations/eternian_state/eternian_anker_clock_parade_rig.glb", Vector3(0, GY, HZ + 1.2), 0.0, 3.4)
	z.call("figure", "res://data/stations/eternian_state/eternian_talking_head_terminal_rig.glb", Vector3(3.4, 0, -3.2), PI * 0.5 + 0.5, 2.2, {"solid": true})
	z.call("use", Vector3(3.4, 1.2, -3.2), "Ask the ancestor", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "A recorded precedent", "\"In the matter of a person asking who hears petitions: petitions are heard.\"  The jaw shuts. It has said this eleven thousand times.")
		return true, {"sub": "It answers from what was said before"})
	z.call("use", Vector3(-5.6, 1.2, HZ + 5.4), "Read the top capsule", func(_c: Dictionary) -> bool:
		if (z.get("host") as Node).call("has", "tally"):
			(z.get("host") as Node).call("toast", "Number 4,511", "It is yours. Received at the screen, sorted, copied twice, and marked for a floor higher than any on the board. As you put it back the tube takes it out of your hand.", 11.0)
			(z.get("host") as Node).call("sound", "capsule", (z as Node3D).transform * Vector3(-5.6, 1.6, HZ + 4.6), 1.2)
			return true
		(z.get("host") as Node).call("toast", "Routing slip", "Received at the screen. Sorted. Copied twice. Sent up. No reply is on file for any petition sent higher than the ninth floor.")
		return true, {"sub": "Dispatch bank"})
	_light(z)


static func _light(z: Node3D) -> void:
	var gr := Color(0.62, 1.0, 0.72)
	var am := Color(1.0, 0.72, 0.42)
	for s: float in [-1.0, 1.0]:
		for c in 3:
			for j in 5:
				z.call("omni", Vector3(s * (4.0 + 2.55 * c), 1.15, -7.0 - 5.4 * j), am.lerp(gr, 0.55), 0.42, 3.8, {"att": 1.0, "fog": 0.5, "far": 45.0, "spec": 0.3})
	z.call("area", Vector3(0, TOP + 1.1, -18.0), Vector3(0, -1, 0), 3.6, 31.0, am, 0.045, 22.0, {"shadow": true, "fog": 0.8, "spec": 0.0})
	for s: float in [-1.0, 1.0]:
		for i in 3:
			z.call("omni", Vector3(s * (HX - 1.6), 3.6, -7.5 - 10.5 * i), am, 0.26, 7.0, {"att": 1.2, "fog": 0.4, "far": 50.0})
			z.call("omni", Vector3(s * (HX - 1.6), GY + 3.4, -7.5 - 10.5 * i), am, 0.22, 7.0, {"att": 1.2, "fog": 0.4, "far": 50.0})
	z.call("spot", Vector3(0, 10.5, HZ + 7.0), Vector3(0, GY + 1.6, HZ + 1.2), am, 2.4, 12.0, 26.0, {"shadow": true, "fog": 0.6})
	for i in 3:
		z.call("omni", Vector3(0, 3.4, HZ - 4.4 - 4.0 * i), am, 0.5, 5.0, {"far": 40.0})
	z.call("bounce", Vector3(0, 7.2, -18.0), Vector3(31.5, 16.0, 37.0), {"interior": true, "energy": 0.6, "prop": 0.4})
	z.call("probe", Vector3(0, 7.0, -18.0), Vector3(30.0, 14.0, 36.0), {"off": Vector3(0, -3.0, 4.0)})
	z.call("dust", Vector3(0, 5.0, -18.0), Vector3(26, 9, 32), 240, Color(1.0, 0.85, 0.6))
