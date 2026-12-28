extends RefCounted
## THE ROOM OF ROBES (second draft, 2026-12-27). It had been a red bedchamber with a lift in it, and too dark for anybody to see who came down. Now it is one long press: an arcade of
## gilt and red wood round two of its walls, in every bay either a door that is all mirror or a rail of robes of state, all alike, crimson, by the metre, their gold cuffs in one line;
## the floor a river garden in blue and green; and down the shaft of the hoist, onto the boards that he stands on, whatever light there is in the house above.
## Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const DEEP := 0.66       # a press
const HIGH := 2.62       # its rail's arches spring under this
const RED := ["da.#8e1a1c", "da.#7c1518", "da.#9c2422"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	# the fat red column: the winders' own stair is in it, and nobody asks why it is so fat
	var fat := Plan.WINDERS
	const FAT := Plan.WINDERS_R + 0.20
	var shaft := Cd.ring(20, FAT - 0.03, fat)
	var r := Rooms.dress(z, "wheel.crimson", {
		"floor": {"key": "blk", "border": [[0.30, "porph"], [0.04, "brass"]], "wells": [shaft, Cd.rect2(-19.56, -17.76, -16.44, -14.24)]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.30, "gilt"], [0.30, 3.06, "da.cr"], [3.06, 3.14, "gilt"], [3.14, 3.92, "ink.r"], [3.92, 4.0, "gilt"], [4.0, 99.0, "da.#6a1418"]],
		"frieze": {"ids": ["flashing"], "y": 3.18, "h": 0.70, "key": "ink.r"},
		"door": {"h": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.cr"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}, "g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.cr"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}},
		"wall": [], "corn": {"mould": "gilt", "h": 0.34, "d": 0.22},
		"ceil": {"k": "beams", "beam": "lq.ox", "bracket": "lq.ox", "gap": 1.1, "board": "gceil", "wells": [Cd.rect2(-19.6, -17.8, -16.4, -14.2), shaft]}})
	k.lathe_at("lq.ox", fat, PackedVector2Array([v2(FAT, 0.0), v2(FAT, 6.4)]), 40)
	for y: float in [0.0, 1.2, 4.35, 6.2]:
		k.lathe_at("gilt", fat, PackedVector2Array([v2(FAT, y), v2(FAT + 0.07, y + 0.03), v2(FAT + 0.07, y + 0.15), v2(FAT, y + 0.18)]), 40)
	for q in 24:
		k.push(Transform3D(Basis(Vector3.UP, TAU * q / 24.0), Vector3(fat.x, 2.75, fat.y)))
		k.put(k.wheel_part("gilt", 8, 0.08), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.10), Vector3(0, 0.55 * (q % 3 - 1), FAT + 0.005)))
		k.pop()
	for q in 20:      # (a shell and no more: they go up inside it)
		k.push(Transform3D(Basis(Vector3.UP, TAU * q / 20.0), Vector3(fat.x, 0, fat.y)))
		k.sol_box(FAT - 0.06, 0.0, -FAT * 0.17, FAT, 6.4, FAT * 0.17)
		k.pop()
	# the hoist: a floor of planks on four chains, let down from his own door with him on it (cd_sim_chair.gd says where it is; the chains are cd_z_sultan.gd's)
	var c := Vector3(-18.0, 0, -16.0)
	var p := Cd.new()
	for j in 10:
		p.bx("plank", -1.5 + 0.3 * j + 0.004, -0.062, -1.7, -1.2 + 0.3 * j - 0.004, 0.0, 1.7, 0.004)
	for t: float in [-1.45, -0.5, 0.5, 1.45]:
		p.bx("beam", -1.5, -0.16, t - 0.07, 1.5, -0.062, t + 0.07, 0.006)
	for a: float in [-1.05, 1.05]:      # (where the four of them stand, the chair on their shoulders)
		for b: float in [-0.48, 0.48]:
			var base := p.buf("worn").v.size()
			p.flat("worn", Cd.moved(Cd.rect2(-0.34, -0.34, 0.34, 0.34), v2(a, b)), 0.003)
			for i in range(base, p.buf("worn").v.size()):
				p.buf("worn").u[i] = v2(p.buf("worn").v[i].x - a, p.buf("worn").v[i].z - b)
	p.sweep("bron", Cd.rect2(-1.5, -1.7, 1.5, 1.7), PackedVector2Array([v2(0.0, -0.07), v2(0.016, -0.07), v2(0.016, 0.006), v2(0.0, 0.006)]), 0.0, {"closed": true})
	for q: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(float(q[0]) * 1.42, 0.0, float(q[1]) * 1.62)))
		p.lathe("iron", PackedVector2Array([v2(0.055, 0.0), v2(0.055, 0.02), v2(0.03, 0.05), v2(0.024, 0.09)]), 12)
		p.pop()
	var platform: Node3D = z.mover("Hoist", p, Transform3D(Basis.IDENTITY, c + Vector3(0, 7.4, 0)))
	var pit := Cd.rect2(c.x - 1.56, c.z - 1.76, c.x + 1.56, c.z + 1.76)      # (a hand deep: down there its boards are level with the floor's)
	k.flat("beam.k", pit, -0.21)
	for j in 4:
		var a := pit[j]
		var b := pit[(j + 1) % 4]
		k.quad("beam.k", Vector3(a.x, -0.21, a.y), Vector3(b.x, -0.21, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(c.x - (a.x + b.x) * 0.5, 0, c.z - (a.y + b.y) * 0.5).normalized())
	z.tick(func(_dt: float) -> void:
		if z.host != null and z.host.has_method("hoist"):
			platform.position.y = 7.4 * (z.host.call("hoist") as Vector3).x)
	k.parapet("lq.ox", "ja.g", PackedVector3Array([Vector3(c.x + 1.78, 0, c.z + 1.98), Vector3(c.x - 1.78, 0, c.z + 1.98), Vector3(c.x - 1.78, 0, c.z - 1.98), Vector3(c.x + 1.78, 0, c.z - 1.98)]), 1.05, {"gold": "gilt"})
	Sets.hoist_gate(z, "HoistGateB", c.x + 1.78, c.z - 1.84, c.z + 1.84, 0.0, 2)
	for t: float in [-1.0, 1.0]:      # (a lamp on either post of the gate)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(1.90, 2.05, 1.98 * t)))
		k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D.IDENTITY)
		k.pop()
		z.omni(c + Vector3(2.32, 2.37, 1.98 * t), Color(1.0, 0.80, 0.55), 0.62 if t > 0.0 else 0.50, 5.5, {"gi": 0.9, "fog": 0.4})
	for q: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		k.put(k.column("twist", 6.35, 0.12, {"key": "lq.ox", "gold": "gilt", "base": "blk", "name": "hoist"}), Transform3D(Basis.IDENTITY, Vector3(c.x + float(q[0]) * 1.78, 0, c.z + float(q[1]) * 1.98)))
	# down the shaft comes whatever light there is above: he stands in it
	z.spot(c + Vector3(0.55, 9.6, 0.25), c + Vector3(0, 0.6, 0), Color(1.0, 0.95, 0.86), 7.0, 13.0, 17.0, {"shadow": true, "soft": true, "fog": 1.6, "gi": 0.8, "spec": 0.6})
	z.area(c + Vector3(0, 6.55, 0), Vector3.DOWN, 2.9, 3.2, Color(1.0, 0.95, 0.88), 0.70, 7.0, {"shadow": false, "spec": 0.1, "gi": 0.6})
	# the presses: along the north wall to the cabinet, along the west wall between the corner and the window side
	Sets.on(z, r, 3, func(L: float) -> void: _presses(z, k, -L * 0.5 + 0.10, 4.50, ["r", "m", "r", "r", "m", "r"]))
	Sets.on(z, r, 2, func(L: float) -> void: _presses(z, k, -L * 0.5 + 0.12, L * 0.5 - 0.85, ["r", "m", "r", "r", "m", "r"]))
	# by the way in, two tall mirrors in gilt frames, leaning
	Sets.on(z, r, 1, func(L: float) -> void:
		for q: Array in [[-L * 0.5 + 6.9, 2.42], [-L * 0.5 + 9.2, 2.62]]:
			var l := Cd.moved(Cd.outline("persian", 1.44, q[1], 10), v2(0.0, 0.0))
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.055), Vector3(q[0], 0.04, 0.24)))
			k.plate("mi.o", l, 0.03)
			k.mould("gilt", l, Cd.prof_rope(0.10, 0.08), true)
			k.pop()
			k.sol_box(float(q[0]) - 0.8, 0.0, 0.0, float(q[0]) + 0.8, 2.6, 0.32))
	Rooms.furnish(z, r, [["xanadu_court_cabinet", 5.4, -6.3, 0.0], ["xanadu_court_dowry_chest", 2.2, 3.0, 0.0], ["xanadu_court_great_divan", -3.5, 3.05, 0.0]], {"tq": "ma", "bl": "cr", "nv": "ox"})
	for q: Array in [["ox", 1.6], ["bk", 2.9], ["ox", 4.2]]:
		Sets.put(z, r, Regalia.armour(k, q[0], "gilt"), 5.9, q[1], -90.0)
	Sets.carpet(z, r, "rg.river", 4.0, 6.0, 2.75, -1.35, 0.0, "rp.cr")
	Sets.hung(z, r, "hoop", 2.4, -0.8, 6.6, 2.6, 1.7, 8.5, {"r": 0.75, "n": 14, "key": "brass", "shadow": true, "role": {}})
	Sets.arm(z, r, 4, 4.6, 2.05, 0.7, 5.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(2.0, -1.0, 0)})
	z.thing({"id": "wheel.hoist", "p": c + Vector3(1.8, 1.1, 0), "kind": "use", "reach": 2.4})
	z.thing({"id": "wheel.robes", "p": Rooms.p3(r, 2.4, 1.2, -6.2), "kind": "look"})


## an arcade of presses in the wall's frame from x0 to x1: "r" robes on a rail, "m" a pair of doors that are all mirror
static func _presses(z: Node3D, k: Cd, x0: float, x1: float, bays: Array) -> void:
	var n := bays.size()
	var w := (x1 - x0) / n
	var rng := RandomNumberGenerator.new()
	rng.seed = roundi(absf(x0) * 100.0)
	k.bx("lq.ox", x0, 0.0, 0.0, x1, 0.24, DEEP, 0.004, "nb")
	k.bx("gilt", x0, 0.236, DEEP - 0.02, x1, 0.252, DEEP + 0.006, 0.0, "nb")
	k.bx("lq.ox", x0 - 0.05, HIGH + 0.24, 0.0, x1 + 0.05, HIGH + 0.36, DEEP + 0.03, 0.006, "n")
	k.bx("gilt", x0 - 0.07, HIGH + 0.36, 0.0, x1 + 0.07, HIGH + 0.40, DEEP + 0.06, 0.006, "n")
	k.quad("lq.bk", Vector3(x0, 0.24, 0.02), Vector3(x1, 0.24, 0.02), Vector3(x1, HIGH + 0.24, 0.02), Vector3(x0, HIGH + 0.24, 0.02), Vector3(0, 0, 1))
	for i in n + 1:      # posts, gilt at the foot and the head
		var x := x0 + w * i
		k.bx("lq.ox", x - 0.055, 0.24, 0.0, x + 0.055, HIGH + 0.24, DEEP, 0.008, "ntb")
		for y: float in [0.24, 1.30, HIGH - 0.52]:
			k.bx("gilt", x - 0.062, y, DEEP - 0.06, x + 0.062, y + 0.07, DEEP + 0.010, 0.004, "n")
		if i in [1, n - 1]:      # a lamp to either side of the doors that are mirrors
			k.put(Parts.arm_lamp(k, "g.oil", "gilt"), Transform3D(Basis.IDENTITY, Vector3(x, 1.72, DEEP + 0.004)))
			z.omni(k.xf * Vector3(x, 2.06, DEEP + 0.46), Color(1.0, 0.80, 0.55), 0.80, 4.6, {"gi": 1.0, "fog": 0.4, "shadow": i == 1})
	for i in n:
		var a := x0 + w * i + 0.055
		var b := x0 + w * (i + 1) - 0.055
		var m := (a + b) * 0.5
		# the head of the bay: a board with a low pointed arch cut in it, a gilt line along the arch
		var top := HIGH + 0.245
		var last := Vector3.ZERO
		var open := PackedVector3Array()
		for g in 25:
			var t := g / 12.0 - 1.0
			var q := Vector3(m + (b - a) * 0.5 * t, HIGH - 0.30 + 0.36 * pow(maxf(0.0, 1.0 - pow(absf(t), 2.6)), 0.60) + 0.075 * pow(1.0 - absf(t), 1.6), DEEP - 0.030)
			open.append(q + Vector3(0, 0, 0.004))
			if g > 0:
				k.quad("lq.ox", last, q, Vector3(q.x, top, q.z), Vector3(last.x, top, q.z), Vector3(0, 0, 1))
				k.quad("lq.ox", last, q, q - Vector3(0, 0, 0.030), last - Vector3(0, 0, 0.030), Vector3(q.y - last.y, last.x - q.x, 0).normalized())
			last = q
		k.tube("gilt", open, 0.009, 7, true)
		if str(bays[i]) == "m":
			for s: float in [-1.0, 1.0]:      # two leaves; one stands a finger open
				var g := 0.0 if s < 0.0 else 0.10 + 0.10 * rng.randf()
				k.push(Transform3D(Basis(Vector3.UP, s * g), Vector3(m + s * (b - a) * 0.5, 0.26, DEEP - 0.075)))
				var hw := (b - a) * 0.5 - 0.006
				var x2 := minf(0.0, -s * hw)
				k.bx("lq.ox", x2, 0.0, -0.022, x2 + hw, HIGH - 0.05, 0.012, 0.004, "")
				var l := Cd.moved(Cd.outline("persian", hw - 0.16, HIGH - 0.26, 10), v2(x2 + hw * 0.5, 0.10))
				k.plate("mi.o", l, 0.0135)
				k.mould("gilt", l, PackedVector2Array([v2(-0.006, 0.012), v2(0.0, 0.028), v2(0.016, 0.028), v2(0.024, 0.012)]), true)
				k.ball("gilt", Vector3(-s * (hw - 0.05), 1.10, 0.030), 0.020, 12, 1.0)
				k.pop()
		else:
			k.tube("brass", PackedVector3Array([Vector3(a, 2.20, 0.34), Vector3(b, 2.20, 0.34)]), 0.017, 10)
			var x := a + 0.075
			while x < b - 0.06:
				k.put(robe(k, rng.randi() % 5), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.07, 0.07)), Vector3(x, 2.20, 0.34)))
				x += rng.randf_range(0.094, 0.118)
			for q in 3:      # boxes for what goes on the head, on the shelf in the arch
				k.put(hatbox(k, q), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(lerpf(a + 0.30, b - 0.30, q / 2.0), 2.335, 0.30)))
			k.bx("lq.ox", a, 2.31, 0.02, b, 2.335, 0.56, 0.003, "nwe")
	k.sol_box(x0 - 0.05, 0.0, 0.0, x1 + 0.05, HIGH + 0.4, DEEP + 0.03)


## a robe of state on its hanger as one sees it in a press, from the side: a sleeve in front, and behind it a hand's breadth of folds down to the shins. The rail is at the origin
static func robe(k: Cd, v: int) -> String:
	var nm := "staterobe_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + v
	var key: String = RED[v % 3]
	p.tube("brass", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, -0.03, 0.0), Vector3(0, 0.012, -0.020), Vector3(0, 0.022, 0.0), Vector3(0, 0.012, 0.020)]), 0.0035, 6)
	# shoulders slope from the hook; the body: rings from there to the hem, thin across, deep into the press, in folds
	var rings: Array = []
	var hem := -1.80 + 0.02 * (v % 3)
	for j in 11:
		var t := j / 10.0
		var y := lerpf(-0.10, hem, pow(t, 1.15))
		var deep := lerpf(0.085, 0.235, smoothstep(0.0, 0.16, t)) + 0.030 * smoothstep(0.3, 1.0, t)
		var thin := lerpf(0.020, 0.040, smoothstep(0.0, 0.2, t)) + 0.016 * smoothstep(0.4, 1.0, t)
		var row := PackedVector3Array()
		for g in 22:
			var a := TAU * g / 22.0
			var fold := 1.0 + 0.30 * smoothstep(0.12, 0.7, t) * sin(a * 5.0 + v * 1.7 + 0.8 * t)
			row.append(Vector3(cos(a) * thin * fold + 0.010 * sin(t * 4.0 + v), y + 0.010 * sin(a * 3.0 + v) * t, sin(a) * deep - 0.005))
		row.append(row[0])
		rings.append(row)
	p.sheet(key, rings, true, 1.0)
	var band: Array = []      # the hem, a hand high, in gold
	for u: float in [0.0, 1.0]:
		var row := PackedVector3Array()
		for g in 22:
			var q0: Vector3 = (rings[9] as PackedVector3Array)[g].lerp((rings[10] as PackedVector3Array)[g], 0.62 + 0.39 * u)
			row.append(Vector3(q0.x * 1.05, q0.y, q0.z * 1.012))
		row.append(row[0])
		band.append(row)
	p.sheet("br.horn", band, true, 1.0)
	# the sleeve: from the shoulder, forward and down, wide at the hand; a cuff
	var line := [Vector3(0, -0.165, 0.205), Vector3(0.004, -0.34, 0.262), Vector3(-0.003, -0.58, 0.272), Vector3(0.004, -0.80, 0.266), Vector3(0.0, -0.97, 0.262)]
	var wide := [0.030, 0.044, 0.048, 0.055, 0.064]
	var tube: Array = []
	for j in 5:
		var row := PackedVector3Array()
		for g in 14:
			var a := TAU * g / 14.0
			var f := 1.0 + 0.16 * sin(a * 4.0 + j * 0.6 + v) * smoothstep(0.0, 2.0, j)
			row.append((line[j] as Vector3) + Vector3(cos(a) * float(wide[j]) * 0.72 * f, 0.0, sin(a) * float(wide[j]) * f))
		row.append(row[0])
		tube.append(row)
	p.sheet(key, tube, true, 1.0)
	var cuff: Array = []
	for u: float in [-0.862, -0.972]:
		var row := PackedVector3Array()
		for g in 14:
			var a := TAU * g / 14.0
			var wd := lerpf(0.0625, 0.069, (-0.862 - u) / 0.11)
			row.append(Vector3(cos(a) * wd * 0.75, u, 0.264 + sin(a) * wd))
		row.append(row[0])
		cuff.append(row)
	p.sheet("br.horn", cuff, true, 1.0)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.75, 1.0, 1.0)), Vector3(0, -0.965, 0.264)))
	p.flat("vt.#2a0a0c", Cd.ring(14, 0.062), 0.0, false)
	p.pop()
	return nm


static func hatbox(k: Cd, v: int) -> String:
	var nm := "hatbox_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var h: float = [0.17, 0.14, 0.20][v]
	var r: float = [0.165, 0.180, 0.150][v]
	var key: String = ["le.#3d1a18", "le.#6a4420", "le.#2a2430"][v]
	p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(r, 0.0), v2(r, h - 0.05)]), 28)
	p.lathe(key, PackedVector2Array([v2(r + 0.004, h - 0.055), v2(r + 0.004, h - 0.004), v2(r - 0.004, h), v2(0.0, h + 0.004)]), 28)
	p.lathe("brass", PackedVector2Array([v2(r + 0.004, h - 0.060), v2(r + 0.0065, h - 0.054), v2(r + 0.004, h - 0.048)]), 28)
	p.tube("le.#8a6a44", PackedVector3Array([Vector3(-0.05, h + 0.004, 0), Vector3(-0.03, h + 0.026, 0), Vector3(0.03, h + 0.026, 0), Vector3(0.05, h + 0.004, 0)]), 0.006, 6)
	return nm
