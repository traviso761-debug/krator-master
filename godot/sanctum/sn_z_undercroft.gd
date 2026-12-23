extends RefCounted
## THE UNDERCROFT (the podium, sector S) and THE CUT: what the star stands on. A forest of piers five metres through, their heads
## stepping out till they meet, in a sheet of black water; one causeway; the paper mains running over it; and where the only shaft
## of day comes down, the thing the State keeps under itself: a face ten metres long, lying in the water, asleep. The path goes round it.
##   the light: one shaft (cold), a low lamp every seven metres (warm), the sparks in the mains, the gauges of the plant.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const HX := 45.5
const HZ := -92.0
const TOP := 26.0
const WY := -1.0
const GRID := 14.0
const PLZ := -42.0        # the middle of the island
const KEYS := ["cream", "gilt", "dark", "ash", "ashd", "bas", "blk", "brz", "brzb", "brass", "verd", "iron", "f.flag", "f.court", "g.warm", "g.neph", "g.cyan", "g.day", "anc", "ancd", "conc", "moss", "cab"]


static func materials(mats: Object) -> void:
	var w := (((mats.call("spec", "water") as Dictionary)["mat"]) as ShaderMaterial).duplicate() as ShaderMaterial
	w.set_shader_parameter("drop", Vector4(2.6, 150.0 + PLZ + 4.2, 5.0, 0.10))
	mats.call("add", "sleepw", {"mat": w, "gi": Color(0.02, 0.03, 0.03), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -2.0), 0.0])
	_forest(k)
	_way(k, z)
	_plant(k, z)
	_stalk(k)
	_light(z)
	var host: Node = z.get("host")
	z.call("use", Vector3(0, 0.9, PLZ + 6.4), "Look at the Sleeper", func(_c: Dictionary) -> bool:
		host.call("toast", "It was carved asleep", "The first of them to come down here, with lamps, found the water already lit from above. They cut a face to lie in the light, and shut its eyes, so that nobody should be the one who woke it.", 12.0)
		return true, {"sub": "Seven metres from chin to crown, and it is lying in the State's drinking water", "reach": 3.4})
	z.call("use", Vector3(-1.96, 1.5, HZ - 10.6), "Touch the line in the wall", func(_c: Dictionary) -> bool:
		host.call("toast", "It is not warm", "One in five of them is still lit. The Heirs have measured it: whatever it carries, it has carried the same amount of it, to eleven places, since they began to measure.", 11.0)
		return true, {"sub": "The wall is older than everybody", "reach": 1.9})


static func _forest(k: Kit) -> void:
	k.flat("water", Plan.rect(-HX, HZ, HX, 0), WY)
	k.sol_box(-HX, -4.0, HZ, HX, WY - 0.6, 0.0)
	# the pier: a stepped shaft out of the water, a head of eight steps that meets its neighbours' over one's own head
	var p := k.part("croft_pier", 0.0)
	p.prism("bas", Kit.cruci(2.7, 2.7, 3, 0.4), -1.6, -0.2)
	p.prism("bas", Kit.cruci(2.4, 2.4, 3, 0.4), -0.2, 0.5)
	p.prism("dark", Kit.cruci(2.05, 2.05, 3, 0.4), 0.5, 12.2, {"top": false})
	for y: float in [4.2, 8.2]:
		p.prism("verd", Kit.cruci(2.11, 2.11, 3, 0.4), y, y + 0.22, {"bot": true})
	for j in 8:
		var hw := 2.05 + 0.62 * (j + 1)
		p.prism("dark", Kit.cruci(hw, hw, 3, 0.4 - 0.03 * j), 12.2 + 1.5 * j, 12.2 + 1.5 * (j + 1), {"top": false, "bot": true})
	p.sol_box(-2.4, -2.0, -2.4, 2.4, 6.0, 2.4)
	for i in 6:
		for x: float in [-38.5, -24.5, -10.5, 10.5, 24.5, 38.5]:
			k.put("croft_pier", k.at(Vector3(x, 0, -7.0 - GRID * i)))
	# over the piers, and the slots between: a dark lid, open where the shaft comes down
	var a := PLZ + 3.5
	var b := PLZ - 3.5
	for r: Array in [[-HX, HZ, -3.5, 0.0], [3.5, HZ, HX, 0.0], [-3.5, a, 3.5, 0.0], [-3.5, HZ, 3.5, b]]:
		k.flat("dark", Plan.rect(r[0], r[1], r[2], r[3]), TOP - 1.8, false)
	for q: Array in [[Vector2(-3.5, a), Vector2(3.5, a)], [Vector2(-3.5, b), Vector2(3.5, b)], [Vector2(-3.5, a), Vector2(-3.5, b)], [Vector2(3.5, a), Vector2(3.5, b)]]:
		k.wall("ash", q[0], q[1], 0.6, TOP - 1.8, 58.0, [], {"at": Vector2(0, PLZ), "solid": false, "back": true})
	k.flat("g.day", Plan.rect(-3.5, b, 3.5, a), 57.9, false)
	# its walls: south, where one comes in, and the two sides
	k.wall("dark", Vector2(-HX, 0), Vector2(HX, 0), 1.0, -2.0, TOP, [{"s": HX, "w": 5.0, "y": 0.0, "h": 5.0}], {"at": Vector2(0, -40), "orders": 2, "od": 0.3, "os": 0.3, "back": false, "sillkey": "bas"})
	for s: float in [-1.0, 1.0]:
		k.wall("dark", Vector2(s * HX, 0), Vector2(s * HX, HZ), 1.0, -2.0, TOP, [], {"at": Vector2(0, -40)})


static func _way(k: Kit, z: Node3D) -> void:
	# the causeway, a kerb, and the island round the head
	var isl := Plan.ngon(6, 9.6, 0.0, Vector2(0, PLZ))
	k.prism("bas", isl, -1.8, -0.04, {"top": false})
	k.flat("f.flag", isl, 0.0)
	k.sol_floor(isl, 0.0, 2.0)
	var za := PLZ + 9.6 * 0.866
	var zb := PLZ - 9.6 * 0.866
	for r: Array in [[0.0, za], [zb, HZ]]:
		var z0: float = r[0]
		var z1: float = r[1]
		k.flat("f.flag", Plan.rect(-4.5, z1, 4.5, z0), 0.0)
		k.sol_box(-4.5, -2.0, z1, 4.5, 0.0, z0)
		for s: float in [-1.0, 1.0]:
			k.quad("bas", Vector3(s * 4.5, -1.8, z0), Vector3(s * 4.5, -1.8, z1), Vector3(s * 4.5, 0.0, z1), Vector3(s * 4.5, 0.0, z0), Vector3(s, 0, 0))
			k.sb("bas", minf(s * 4.5, s * 4.1), 0.0, z1, maxf(s * 4.5, s * 4.1), 0.34, z0, 0.03, "b")
	for j in 6:   # the island's own kerb, open at the two ends
		if j == 1 or j == 4:
			for s: float in [-1.0, 1.0]:
				var e := PLZ + (9.6 * 0.866 - 0.2) * (1.0 if j == 1 else -1.0)
				k.sb("bas", minf(s * 4.1, s * 4.75), 0.0, e - 0.2, maxf(s * 4.1, s * 4.75), 0.34, e + 0.2, 0.03, "b")
			continue
		var a := isl[j]
		var b := isl[(j + 1) % 6]
		var d := (b - a).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5)))
		k.sb("bas", -4.8, 0.0, -0.4, 4.8, 0.34, 0.0, 0.03, "b")
		k.pop()
	# the sleeper: a face of pale stone lying in its own water, looking up the shaft with its eyes shut, a stepped crown behind it
	var pool := Plan.ngon(6, 7.0, 0.0, Vector2(0, PLZ))
	for j in 6:
		var a := pool[j]
		var b := pool[(j + 1) % 6]
		var c2 := Vector2(0, PLZ)
		k.quad("bas", Vector3(a.x, -1.8, a.y), Vector3(b.x, -1.8, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(c2.x - a.x - b.x, 0, 2.0 * c2.y - a.y - b.y))
		var d2 := (b - a).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(-d2.y, d2.x)), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5)))
		k.sb("bas", -3.62, 0.0, -0.10, 3.62, 0.40, 0.30, 0.03, "b")
		k.sol_box(-3.6, 0.0, -0.1, 3.6, 1.1, 0.2)
		k.pop()
	k.flat("sleepw", pool, -0.55)
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-54.0)), Vector3(0, 1.05, PLZ + 1.0)))
	Parts.face(k, "cream", 3.35, 3.3, 56, 80)
	for s: float in [-1.0, 1.0]:   # the cap that frames it, in three steps each side
		k.bx("verd", minf(s * 2.75, s * 3.5), -2.6, -3.2, maxf(s * 2.75, s * 3.5), 4.3, 0.35, 0.05, "")
		k.bx("verd", minf(s * 3.5, s * 4.0), -1.7, -3.2, maxf(s * 3.5, s * 4.0), 3.6, -0.35, 0.05, "")
	for q: Array in [[2.9, 3.75, 4.9, 0.95], [2.3, 4.9, 5.9, 0.55], [1.6, 5.9, 6.8, 0.15], [0.8, 6.8, 7.6, -0.25]]:
		k.bx("verd", -float(q[0]), q[1], -2.8, q[0], q[2], q[3], 0.06, "")
		k.bx("gilt", -float(q[0]) - 0.02, float(q[1]) + 0.12, -2.0, float(q[0]) + 0.02, float(q[1]) + 0.24, float(q[3]) + 0.03, 0.0, "")
	k.pop()
	k.sol_cyl(Vector3(0, -1, PLZ), 6.0, 5.0)
	# low lamps on the kerb, one side and then the other
	var bl := k.part("bollard", 90.0)
	bl.prism("bas", Kit.cruci(0.20, 0.20, 2, 0.04), 0.0, 0.62)
	bl.prism("brz", Kit.cruci(0.22, 0.22, 2, 0.04), 0.62, 0.66, {"bot": true})
	bl.prism("g.warm", Kit.cruci(0.15, 0.15, 2, 0.03), 0.66, 0.86, {"top": false})
	bl.prism("brz", Kit.cruci(0.23, 0.23, 2, 0.04), 0.86, 0.93, {"bot": true})
	bl.prism("brz", Kit.cruci(0.14, 0.14, 2, 0.03), 0.93, 0.98)
	for i in 13:
		var zz := -3.5 - GRID * 0.5 * i
		if absf(zz - PLZ) < 9.0:
			continue
		for s: float in [-1.0, 1.0]:
			k.put("bollard", k.at(Vector3(s * 4.3, 0.34, zz)))
	# the mains: three a side over the causeway's edge, yoked to the piers
	for s: float in [-1.0, 1.0]:
		for j in 3:
			var y := 7.2 + 0.86 * j
			k.tube("main", PackedVector3Array([Vector3(s * 7.4, y, 0.0), Vector3(s * 7.4, y, HZ)]), 0.31, 14)
		k.tube("brass", PackedVector3Array([Vector3(s * 6.7, 6.6, 0.0), Vector3(s * 6.7, 6.6, HZ)]), 0.10, 8)
		k.tube("verd", PackedVector3Array([Vector3(s * 8.0, 6.5, 0.0), Vector3(s * 8.0, 6.5, HZ)]), 0.16, 10)
		for i in 6:
			var zz := -7.0 - GRID * i
			for dz: float in [-1.5, 1.5]:
				k.bx("iron", minf(s * 6.5, s * 8.6), 6.15, zz + dz - 0.12, maxf(s * 6.5, s * 8.6), 6.35, zz + dz + 0.12, 0.02)
				k.bx("iron", minf(s * 6.5, s * 6.72), 6.35, zz + dz - 0.12, maxf(s * 6.5, s * 6.72), 9.7, zz + dz + 0.12, 0.02)
				k.bx("iron", minf(s * 6.5, s * 8.6), 9.7, zz + dz - 0.12, maxf(s * 6.5, s * 8.6), 9.9, zz + dz + 0.12, 0.02)


static func _plant(k: Kit, z: Node3D) -> void:
	# the plant in the side aisles: cisterns of verdigrised bronze, a pump with its wheel, the pipes that join them
	var t := k.part("tank", 0.0)
	t.prism("bas", Plan.ngon(8, 3.3, 22.5), -1.6, 0.5)
	t.lathe("verd", PackedVector2Array([Vector2(2.7, 0.5), Vector2(2.7, 7.2), Vector2(2.7, 7.2), Vector2(2.5, 7.9), Vector2(1.9, 8.5), Vector2(1.0, 8.8), Vector2(0.0, 8.9)]), 32)
	for y: float in [0.6, 2.2, 3.8, 5.4, 7.0]:
		t.lathe("brz", PackedVector2Array([Vector2(2.7, y), Vector2(2.86, y), Vector2(2.86, y), Vector2(2.86, y + 0.2), Vector2(2.86, y + 0.2), Vector2(2.7, y + 0.2)]), 32)
	for j in 12:
		var a := TAU * j / 12.0
		t.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
		t.bx("brz", 2.7, 0.8, -0.05, 2.79, 7.0, 0.05, 0.0, "tbw")
		t.pop()
	t.tube("verd", Kit.bend(PackedVector3Array([Vector3(0, 8.8, 0), Vector3(0, 11.2, 0), Vector3(7.0, 11.2, 0)]), 0.9, 6), 0.34, 12)
	t.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.9, 2.8)))
	t.bx("brzb", -0.45, 0.0, -0.1, 0.45, 1.0, 0.12, 0.02)
	for x: float in [-0.24, 0.0, 0.24]:
		t.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.66, 0.12)))
		t.lathe("brass", PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.10, 0.03), Vector2(0.085, 0.03)]), 14)
		t.lathe("g.neph", PackedVector2Array([Vector2(0.085, 0.025), Vector2(0.0, 0.026)]), 14)
		t.pop()
	t.pop()
	for i: Array in [[-17.5, -14.0, 0.0], [17.5, -28.0, PI], [-17.5, -56.0, 0.3], [17.5, -70.0, PI], [31.5, -14.0, PI], [-31.5, -42.0, 0.0], [31.5, -56.0, 2.4], [-31.5, -84.0 + 14.0, 0.0]]:
		k.put("tank", k.at(Vector3(i[0], 0, i[1]), i[2]))
	for w: Array in [[17.5, -42.0], [-17.5, -28.0]]:
		var s := signf(w[0])
		k.sb("bas", float(w[0]) - 2.6, -1.8, float(w[1]) - 3.0, float(w[0]) + 2.6, 0.6, float(w[1]) + 3.0, 0.05, "b")
		for dz: float in [-1.9, 1.9]:
			k.bx("iron", float(w[0]) - 0.5, 0.6, float(w[1]) + dz - 0.25, float(w[0]) + 0.5, 3.4, float(w[1]) + dz + 0.25, 0.04, "b")
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(float(w[0]) + 1.6 * s, 1.5, float(w[1]) - 0.0)))
		k.pop()
		k.tube("verd", Kit.bend(PackedVector3Array([Vector3(float(w[0]) + 1.4 * s, -1.0, float(w[1])), Vector3(float(w[0]) + 1.4 * s, 4.4, float(w[1])), Vector3(float(w[0]) + 1.4 * s, 4.4, float(w[1]) - 9.0)]), 0.9, 6), 0.42, 12)
		var g := Kit.new()
		g.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		g.lathe("iron", PackedVector2Array([Vector2(2.3, -0.16), Vector2(2.7, -0.16), Vector2(2.7, -0.16), Vector2(2.7, 0.16), Vector2(2.7, 0.16), Vector2(2.3, 0.16), Vector2(2.3, 0.16), Vector2(2.3, -0.16)]), 40)
		g.lathe("brz", PackedVector2Array([Vector2(0.0, -0.3), Vector2(0.4, -0.3), Vector2(0.4, -0.3), Vector2(0.4, 0.3), Vector2(0.4, 0.3), Vector2(0.0, 0.3)]), 20)
		g.pop()
		for j in 8:
			g.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
			g.taper("iron", PackedVector2Array([Vector2(-0.14, -0.06), Vector2(0.14, -0.06), Vector2(0.14, 0.06), Vector2(-0.14, 0.06)]), 0.35, PackedVector2Array([Vector2(-0.08, -0.05), Vector2(0.08, -0.05), Vector2(0.08, 0.05), Vector2(-0.08, 0.05)]), 2.35)
			g.pop()
		g.tube("iron", PackedVector3Array([Vector3(0, 0, -2.2), Vector3(0, 0, 2.2)]), 0.16, 12, true)
		var wh: Node3D = z.call("mover", "Wheel", g, Transform3D(Basis.IDENTITY, Vector3(w[0], 3.1, w[1])))
		var sp := 0.55 * s
		z.call("tick", func(dt: float) -> void: wh.rotate_object_local(Vector3.BACK, sp * dt))


static func _stalk(k: Kit) -> void:
	# the stalk: the old fabric, white, bare of the Heirs' stone; a slot cut through it for the way in; a fifth of its lines alive
	k.wall("anc", Vector2(-HX, HZ), Vector2(HX, HZ), 1.6, -2.0, TOP, [{"s": HX, "w": 4.4, "y": 0.0, "h": 7.0}], {"at": Vector2(0, -40), "orders": 3, "od": 0.5, "os": 0.7, "sillkey": "bas", "revkey": "anc"})
	for i in 13:
		var x := -42.0 + 7.0 * i
		if absf(x) < 4.0:
			continue
		k.bx("anc", x - 1.1, -1.8, HZ, x + 1.1, TOP, HZ + 0.7, 0.12, "nb")
		k.bx("anc", x - 0.7, -1.8, HZ + 0.7, x + 0.7, 17.0 + 3.0 * (i % 3), HZ + 1.2, 0.12, "nb")
		var live := i in [3, 9, 10]
		k.bx("g.cyan" if live else "ancd", x - 0.05, 1.0, HZ + 1.2, x + 0.05, 15.0 + 3.0 * (i % 3), HZ + 1.23, 0.0, "n")
	# the Cut
	k.flat("f.flag", Plan.rect(-2.2, -131.2, 2.2, HZ - 1.6), 0.0)
	k.flat("anc", Plan.rect(-2.2, -131.2, 2.2, HZ - 1.6), 7.0, false)
	k.sol_box(-2.4, -1.0, -131.2, 2.4, 0.0, HZ + 1.0)
	for s: float in [-1.0, 1.0]:
		k.wall("anc", Vector2(s * 2.2, HZ - 1.6), Vector2(s * 2.2, -131.2), 0.6, 0.0, 7.0, [], {"at": Vector2(0, -110)})
		k.bx("ancd", minf(s * 2.2, s * 2.08), 0.0, -131.2, maxf(s * 2.2, s * 2.08), 0.30, HZ - 1.6, 0.02, "b")
		for i in 6:
			var zz := HZ - 4.6 - 6.0 * i
			k.bx("anc", minf(s * 2.2, s * 1.98), 0.0, zz - 0.6, maxf(s * 2.2, s * 1.98), 7.0, zz + 0.6, 0.05, "tb")
			k.bx("g.cyan" if (i == 1 and s < 0) or (i == 4 and s > 0) else "ancd", minf(s * 1.98, s * 1.96), 1.0, zz - 0.03, maxf(s * 1.98, s * 1.96), 6.2, zz + 0.03, 0.0)
		k.bx("g.warm", minf(s * 2.2, s * 2.12), 6.75, -131.0, maxf(s * 2.2, s * 2.12), 6.85, HZ - 2.0, 0.0)


static func _light(z: Node3D) -> void:
	var am := Color(1.0, 0.66, 0.34)
	z.call("spot", Vector3(0, 56.0, PLZ), Vector3(0, 0, PLZ), Color(0.80, 0.90, 1.0), 24.0, 74.0, 8.0, {"shadow": true, "fog": 5.0, "size": 0.4, "att": 0.35, "edge": 0.5, "gi": 1.6, "name": "Shaft"})
	for i in 13:
		var zz := -3.5 - GRID * 0.5 * i
		if absf(zz - PLZ) < 9.0:
			continue
		var s := 1.0 if i % 2 == 0 else -1.0
		z.call("omni", Vector3(s * 4.3, 1.5, zz), am, 1.0, 11.0, {"att": 1.2, "fog": 1.0, "far": 80.0})
	# the forest: a cold lamp at the water line behind each pair of piers, thrown up into the stepped heads
	var cold := Color(0.42, 0.72, 0.80)
	for i in 6:
		var zz := -7.0 - GRID * i
		for s: float in [-1.0, 1.0]:
			z.call("spot", Vector3(s * 14.2, -0.6, zz + 6.6), Vector3(s * 11.5, 17.0, zz), cold, 2.4, 30.0, 42.0, {"fog": 0.25, "att": 0.9, "far": 90.0})
			if i % 2 == 0:
				z.call("omni", Vector3(s * 31.5, 3.0, zz - 7.0), cold, 1.2, 26.0, {"att": 0.9, "fog": 0.4})
	for q: Array in [[-17.5, -11.0], [17.5, -25.0], [-17.5, -53.0], [17.5, -67.0], [31.5, -11.0]]:
		z.call("omni", Vector3(q[0], 2.6, float(q[1]) + 1.0), Color(0.45, 1.0, 0.66), 0.5, 7.0, {"att": 1.2, "fog": 1.0})
	for x: float in [-21.0, 21.0, 28.0]:
		z.call("omni", Vector3(x, 8.0, HZ + 2.4), Color(0.15, 0.82, 0.95), 0.9, 13.0, {"att": 1.1, "fog": 1.0})
	for i in 3:
		z.call("omni", Vector3(0, 5.6, -100.0 - 11.0 * i), am, 0.5, 9.0, {"fog": 0.6})
	# the sparks in the mains: four lamps that run with them
	var run: Array = []
	for i in 4:
		run.append(z.call("omni", Vector3(-6.4 if i % 2 == 0 else 6.4, 7.6, -20.0 * i), am, 0.8, 8.0, {"nogi": true, "fog": 1.5, "att": 1.2}))
	var t := [0.0]
	z.call("tick", func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		for i in 4:
			var q := fposmod(float(t[0]) * 14.0 + 27.0 * i, 124.0)
			(run[i] as Node3D).position.z = -q if i < 2 else -92.0 + q
			(run[i] as Light3D).light_energy = 0.8 if q < 90.0 else 0.0)
	z.call("bounce", Vector3(0, 11.5, -46.0), Vector3(92.0, 29.0, 94.0), {"interior": true, "energy": 1.3, "prop": 0.6})
	z.call("probe", Vector3(0, 11.0, -46.0), Vector3(91.0, 26.0, 92.0), {"off": Vector3(0, -8.0, 24.0)})
	z.call("dust", Vector3(0, 11.0, PLZ), Vector3(7, 24, 7), 500, Color(0.85, 0.94, 1.0), 0.022)
