extends RefCounted
## THE UNDERCROFT'S THREE OTHER ROOMS (bn_z_under.gd has the cistern, the lane, the vats, and all that is written down about any of them):
##   charity  a dark vault with nine rooms on it, each with its own lamp behind its own openwork: what light there is in the passage is what gets out of the cells
##   store    the Sixth: what is laid aside of everything that comes over the pass, in what it came in, round a pair of scales one could weigh a mule on; and before
##            the scales a ring of chalk under one low lamp, in which somebody has been making six equal heaps for eleven days
##   forge    a stolen bell, mouth down, for a hood: the fire is under it, and it hums
## A cell is built in its own axes: x along the passage, z out to it, the wall's inner face at z 0.

const Kit := preload("res://sanctum/sn_kit.gd")
const Vous := preload("res://black_ninth/bn_vous.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.72, 0.44)
const MOONLIGHT := Color(0.55, 0.70, 1.0)

const CEIL := 2.9                   # as high as the passage's walls are; and the best of the cells
const DOOR := 1.55                  # where in its front the door is, and the openwork
const PANE := -0.75
## [which side of the passage, its middle, its openwork]
const CELLS := [[-1, 27.6], [1, 30.4], [-1, 33.2], [1, 36.0], [-1, 38.8], [1, 41.6], [-1, 44.4], [1, 47.2], [-1, 50.0]]
## no two of them are of a size. [its left side, its right one, how deep it is, how high, the middle of its openwork (or none)]: whoever is nobody's brother has what a bed
## takes and as much again; the closet is a closet; and the first has a doorway and nothing else
const ROOMS := [[-1.00, 2.15, 2.75, 2.34, 0.12], [-2.60, 2.60, 2.40, 2.42, -0.75], [-2.60, 2.15, 3.10, 2.38, -0.75], [-2.60, 2.60, 4.10, 2.42, -0.75], [-1.75, 2.60, 3.10, 2.38, -0.75], [-2.60, 2.60, 4.60, 2.90, -0.75],
	[-2.60, 2.60, 4.60, 2.34, -0.75], [-2.60, 2.60, 4.60, 2.55, -0.75], [-0.20, 2.25, 3.20, 2.34, INF]]
const WORK := [["n.tar", 0, 0.32, 0.017], ["n.iron", 2, 0.17, 0.011], ["n.tar", 1, 0.62, 0.015], ["n.iron", 3, 0.36, 0.013], ["n.tar", 3, 0.44, 0.018], ["n.pale", 0, 0.42, 0.024], ["n.tar", 1, 0.44, 0.012], ["n.iron", 0, 0.24, 0.011], ["n.iron", 2, 0.24, 0.013]]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Beds.rect(x0, z0, x1, z1)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


const NIGHT := [26.0, 30.4, 33.2, 36.0, 38.8, 41.6, 44.4, 47.2, 50.8]      # the lights in the passage, east and west by turns; the last has never been lit


static func frame(j: int) -> Transform3D:
	var c: Array = CELLS[j]
	return Transform3D(Basis(Vector3.UP, PI * 0.5), W(14.2, 0, c[1])) if int(c[0]) < 0 else Transform3D(Basis(Vector3.UP, -PI * 0.5), W(17.8, 0, c[1]))


static func materials(m: Object) -> void:
	for j in WORK.size():
		var q: Array = WORK[j]
		if not (m.get("added") as Dictionary).has("x.cell%d" % j):
			m.call("add", "x.cell%d" % j, BnMats.lattice(m, q[0], q[1], q[2], q[3]))
	if not (m.get("added") as Dictionary).has("wheels"):
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_hand.gdshader")
		s.set_shader_parameter("prints", BnMats.sheet("wheels"))
		s.set_shader_parameter("cells", 8.0)
		s.set_shader_parameter("k", 0.92)
		s.set_shader_parameter("whole", 1.0)
		m.call("add", "wheels", {"mat": s, "cast": false, "gi": Color(0, 0, 0)})
	BnMats.variant(m, "n.earth", "lentil", {"tint": "8c5a32", "gain": 0.9, "rough_add": -0.1})
	BnMats.variant(m, "n.lime", "salt", {"tint": "d6d0c6", "gain": 1.05})
	BnMats.variant(m, "n.lime", "wash.cell", {"tint": "a89f8e", "gain": 0.85, "macro_k": 0.4})
	BnMats.variant(m, "n.wall", "wall.soot", {"tint": "7d736b", "gain": 0.95, "calm": 0.62, "nscale": 0.7})
	BnMats.variant(m, "n.felt", "felt.two", {"both": true})
	BnMats.variant(m, "n.brz", "bell.old", {"tint": "9a7a52", "gain": 0.8, "rough_add": 0.10})
	BnMats.variant(m, "n.earth", "clay.map", {"tint": "9c8f7a", "gain": 1.0})
	BnMats.variant(m, "n.earth", "clay.dark", {"tint": "4a3c34", "gain": 0.8})      # (where the bronze has been)
	if not (m.get("added") as Dictionary).has("scratch.first"):
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_scratch.gdshader")
		s.set_shader_parameter("ink", BnMats.sheet("song"))
		s.set_shader_parameter("size", V(1.30, 0.78))
		s.set_shader_parameter("lines", 6.0)
		s.set_shader_parameter("seed", 420.0)
		s.set_shader_parameter("len", PackedFloat32Array([0.46, 0.52, 0.49, 0.60, 0.97, 0.17, 0.0, 0.0]))      # (the sixth was only begun)
		m.call("add", "scratch.first", {"mat": s, "cast": false, "gi": Color(0, 0, 0)})
	BnMats.page(m, "ran_l", V(0.24, 0.32), 12, 421.0)
	BnMats.page(m, "ran_r", V(0.24, 0.32), 12, 422.0)
	for j in 3:
		BnMats.page(m, "sur%d" % j, V(0.5, 0.36), 4 + j * 3, 424.0 + j)


# ================================================================== the Charity
static func charity(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	const X0 := 14.6
	const X1 := 17.4
	const Z0 := 19.0
	const ZA := 24.2
	const Z1 := 60.6
	k.flat("n.flag", rect(X0 - 0.4, Z0, X1 + 0.4, Z1), 0.0)
	k.sol_floor(rect(9.0, Z0, 23.0, 62.0), 0.0)
	# the lobby, where one comes in wet
	k.wall("n.stone", V(X0, Z0), V(X0, ZA), 0.02, 0.0, CEIL, [{"s": 20.4 - Z0, "w": 1.4, "h": 2.3, "nosill": true}], {"at": V(16, 22), "solid": false})
	k.wall("n.stone", V(X1, Z0), V(X1, ZA), 0.4, 0.0, CEIL, [], {"at": V(16, 22)})
	k.wall("n.stone", V(X0, Z0), V(X1, Z0), 0.4, 0.0, 3.3, [], {"at": V(16, 22)})
	k.sol_box(13.4, 0.0, 22.0, 14.6, CEIL, ZA)      # (the corner between the quay and the first cell: rock)
	var wo: Array = []
	var eo: Array = []
	for j in CELLS.size():
		var c: Array = CELLS[j]
		var s := float(c[0])
		var ops := wo if s < 0.0 else eo
		ops.append({"s": float(c[1]) + s * DOOR - ZA, "w": 0.97, "h": 2.11, "nosill": true})
		if j < 8:
			ops.append({"s": float(c[1]) + s * float(ROOMS[j][4]) - ZA, "w": 1.6, "h": minf(1.42, float(ROOMS[j][3]) - 1.03), "y": 0.98})
	# between two doors a niche at the height of a shin, and a light in it: one sees where whoever walks here puts his feet, and not his face. Eight burn
	for j in NIGHT.size():
		(wo if j % 2 == 1 else eo).append({"s": float(NIGHT[j]) - ZA, "w": 0.28, "h": 0.40, "y": 0.24, "head": "lancet", "rise": 0.17, "n": 5, "fill": "wall.soot", "fill_d": 0.24, "deep": 0.24, "shut": true, "metres": true})
	eo.append({"s": 55.8 - ZA, "w": 4.6 + 2.0 * Vous.MORE, "h": 2.42 + Vous.MORE, "nosill": true, "head": "lancet", "rise": 1.05 + Vous.MORE, "n": 16, "even": true})
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(17.8, 0, 55.8)))
	Vous.ring(k, "n.cut", 4.6, 1.37, 1.05, {"n": 13, "t": 0.36, "z0": -0.05, "z1": 0.46, "back": true, "key": 0.07, "imposts": "n.bas.b", "seed": 5})
	Vous.jambs(k, "n.cut", 4.6, 1.37, -0.016, 0.416)
	k.pop()
	k.wall("n.stone", V(X0, ZA), V(X0, Z1), 0.4, 0.0, CEIL, wo, {"at": V(16, 40), "back": true, "backkey": "wash.cell", "revkey": "n.cut", "sillkey": "n.cut"})
	k.wall("n.stone", V(X1, ZA), V(X1, Z1), 0.4, 0.0, CEIL, eo, {"at": V(16, 40), "back": true, "backkey": "wash.cell", "revkey": "n.cut", "sillkey": "n.cut"})
	k.wall("n.stone", V(X0, Z1), V(X1, Z1), 0.02, 0.0, 3.3, [{"s": 1.4, "w": 1.4, "h": 2.3, "nosill": true}], {"at": V(16, 40), "solid": false})
	# its vault, and a rib to every wall between two cells
	var rows: Array = []
	var prof := func(u: float) -> float: return 2.50 + 0.72 * (1.0 - pow(absf(u), 1.8))
	for r in 10:
		var row := PackedVector3Array()
		for c in 17:
			var u := c / 8.0 - 1.0
			row.append(W(16.0 + 1.4 * u, prof.call(u), lerpf(Z0, Z1, r / 9.0)))
		rows.append(row)
	k.sheet("n.stone", rows, false, 1.0)
	for zz: float in [24.4, 29.0, 34.6, 40.2, 45.8, 51.4, 57.0]:
		var arc := PackedVector3Array()
		for c in 17:
			var u := (c / 8.0 - 1.0) * 0.985
			arc.append(W(16.0 + 1.4 * u, prof.call(u) - 0.01, zz))
		k.tube("n.cut", arc, 0.085, 8)
		for s: float in [-1.0, 1.0]:
			k.taper("n.cut", rect(16.0 + s * 1.4 - 0.05, zz - 0.06, 16.0 + s * 1.4 + 0.05, zz + 0.06), 2.26, rect(16.0 + s * 1.4 - 0.10, zz - 0.11, 16.0 + s * 1.4 + 0.10, zz + 0.11), 2.52, {"bot": true, "top": false})
	for j in CELLS.size():
		_cell(z, k, m, host, j)
	_host_room(z, k, m, host)
	for j in NIGHT.size():
		var s := -1.0 if j % 2 == 1 else 1.0
		var c := W(16.0 + s * 1.515, 0.244, float(NIGHT[j]))
		if j < 8:
			O.light_butter(k, c, 0.0, 1.35)
			z.call("omni", c + W(-s * 0.26, 0.24, 0.0), FIRE, 1.35, 4.2, {"fog": 0.25, "spec": 0.12, "att": 1.0})
		else:
			k.put(O.butter(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.35), c))
	# a lamp for whoever comes out of the water
	k.put(O.lantern(k, 0.24, 0.15, 0.32, "p.oil"), k.at(W(16.0, 3.18, 21.6)))
	z.call("omni", W(16.0, 2.36, 21.6), WARM, 1.6, 5.6, {"fog": 0.25, "spec": 0.12, "att": 1.0})
	k.put(O.lantern(k, 0.24, 0.15, 0.32, "p.oil"), k.at(W(16.0, 3.18, 58.9)))      # and one before the store's door
	z.call("omni", W(16.0, 2.20, 58.9), WARM, 1.9, 7.4, {"fog": 0.25, "spec": 0.12, "att": 1.0, "shadow": true, "size": 0.02})
	k.bx("n.pale", 17.04, 0.42, 20.0, 17.36, 0.46, 22.6, 0.008)      # a bench to take one's boots off on
	for zz: float in [20.2, 22.4]:
		k.bx("n.pale", 17.08, 0.0, zz - 0.03, 17.34, 0.42, zz + 0.03, 0.006, "tb")
	k.sol_box(17.04, 0.0, 20.0, 17.4, 0.46, 22.6)
	for j in 3:
		k.put(P.pair(k, j), k.at(W(17.12, 0.0, 20.65 + 0.55 * j), -PI * 0.5))
	k.put(Beds.hung(k, "c.wool"), k.at(W(17.40, 1.86, 21.2), -PI * 0.5))
	# and where nobody lives, between the ninth of the lamps in the wall and the host's arch, a saucer on three chains: one walks towards the light, but one sees the floor
	k.put(_saucer(k), k.at(W(15.55, 3.03, 53.0)))
	k.put(O.flame(k, 0.020, 0.062), k.at(W(15.55, 3.03 - 0.375, 53.0)))
	z.call("omni", W(15.55, 2.62, 53.0), FIRE, 1.25, 7.0, {"fog": 0.25, "spec": 0.10, "att": 1.0})
	# the next room's door
	P.gates(z, "StoreDoor", Transform3D(Basis.IDENTITY, W(16.0, 0, 61.4)), 1.4, 2.3, {"hue": "none", "near": 1.9, "full": 1.3})
	z.call("probe", W(16.0, 1.5, 42.0), W(14.4, 3.2, 37.6), {"off": W(0, 0.2, 0), "k": 0.6})


## one cell: three walls, a ceiling, its openwork, its door, its lamp; then what whoever lives in it has made of it
static func _cell(z: Node3D, k: Kit, m: Object, host: Node, j: int) -> void:
	var f := frame(j)
	var r: Array = ROOMS[j]
	var x0: float = r[0]
	var x1: float = r[1]
	var d: float = r[2]
	var h: float = r[3]
	var pane: float = r[4]
	var mid := V((x0 + x1) * 0.5, -d * 0.5)
	k.push(f)
	k.flat("n.flag" if j != 5 else "f.board", rect(x0, -d, x1, 0.0), 0.0)
	k.flat("n.plank", rect(x0, -d, x1, 0.0), h, false)
	for u: float in ([0.21, 0.57, 0.885] if x1 - x0 > 4.0 else [0.26, 0.76]):
		var x := lerpf(x0, x1, u)
		k.bx("n.tar", x - 0.07, h - 0.13, -d, x + 0.07, h, 0.0, 0.008, "tns")
	var hole := [{"s": d - 2.60, "w": 0.26, "h": 0.22, "y": 0.62}]      # (two of them play chess through the wall)
	k.wall("wash.cell", V(x0, -d), V(x1, -d), 0.2, 0.0, h, [], {"at": mid})
	k.wall("wash.cell", V(x0, -d), V(x0, 0), 0.2, 0.0, h, hole if j == 2 else [], {"at": mid})
	k.wall("wash.cell", V(x1, -d), V(x1, 0), 0.2, 0.0, h, hole if j == 4 else [], {"at": mid})
	if j < 8:
		O.screen(k, "x.cell%d" % j, pane - 0.76, 1.02, pane + 0.76, 0.94 + minf(1.42, h - 1.03), 0.20, {"frame": 0.045, "key": "n.tar" if j % 2 == 0 else "n.iron", "solid": true})
	# over its door a plate of bone, and a stroke on it for every month
	k.bx("n.bone", DOOR - 0.20, 2.22, 0.40, DOOR + 0.20, 2.36, 0.412, 0.004, "n")
	for q in [1, 2, 9, 5, 7, 14, 6, 11, 0][j]:
		k.bx("n.lac", DOOR - 0.175 + 0.026 * q, 2.245, 0.412, DOOR - 0.169 + 0.026 * q, 2.33, 0.4135, 0.0, "n")
	match j:
		0: _tea(z, k, host)
		1: _bags(z, k, host)
		2, 4: _chess(z, k, host, j)
		3: _locks(z, k, host)
		5: _rich(z, k, m)
		6: _lentils(z, k, host)
		7: _surveyor(z, k)
		8: _first(z, k)
	k.pop()
	if j != 8:      # the lamp: behind its openwork, as high as a man's eyes
		var lz := -minf(1.75, d * 0.45)
		var at := f * W(pane, 1.92 if j == 5 else h - 0.33, lz)
		k.push(f)
		if j == 5:
			var lamp := O.hexlamp(k, 0.55, 0.17, 0.34, "p.oil")
			k.put(lamp, k.at(W(pane, h, lz)))
			k.shadeless(lamp)
		else:
			k.put(_saucer(k), k.at(W(pane, h, lz)))
			k.put(O.flame(k, 0.020, 0.062), k.at(W(pane, h - 0.375, lz)))
		k.pop()
		z.call("omni", at, WARM if j != 5 else Color(1.0, 0.80, 0.56), [2.5, 2.3, 2.6, 3.0, 2.6, 3.9, 3.3, 3.3][j], 11.0, {"fog": 0.4, "spec": 0.15, "shadow": true, "att": 0.9, "size": 0.012, "blur": 0.6})
	if j != 3 and j != 8:
		_door(z, host, j, f * Transform3D(Basis.IDENTITY, W(DOOR, 0.004, 0.2)))


## a saucer of oil on three chains, a wick over its lip (part): it hangs from the origin, its flame 0.33 below that
static func _saucer(k: Kit) -> String:
	if not k.has_part("saucer"):
		var p := k.part("saucer", 30.0)
		k.shadeless("saucer")      # (or it stands on its own light)
		p.lathe("n.iron2", PackedVector2Array([V(0.0, -0.405), V(0.030, -0.405), V(0.062, -0.392), V(0.080, -0.366), V(0.084, -0.362)]), 18)
		p.lathe("n.iron", PackedVector2Array([V(0.084, -0.362), V(0.074, -0.372), V(0.0, -0.376)]), 18)
		for j in 3:
			var a := TAU * j / 3.0
			p.tube("n.iron", PackedVector3Array([W(cos(a) * 0.081, -0.362, sin(a) * 0.081), W(cos(a) * 0.010, -0.075, sin(a) * 0.010)]), 0.0032, 5)
		p.tube("n.iron", PackedVector3Array([W(0, -0.080, 0), W(0, 0, 0)]), 0.0055, 6)
		p.lathe("n.iron", PackedVector2Array([V(0.0, -0.092), V(0.016, -0.086), V(0.016, -0.072), V(0.0, -0.066)]), 9)
	return "saucer"


static func _leaf(q: Kit, plate := true) -> void:      # a cell's door, one side of it: planks, two bands, a hole to look through
	for b: Array in [[-0.480, 0.0, 0.480, 1.44], [-0.480, 1.72, 0.480, 2.100], [-0.480, 1.44, -0.13, 1.72], [0.13, 1.44, 0.480, 1.72]]:
		q.bx("n.tar", b[0], b[1], -0.075, b[2], b[3], 0.0, 0.0, "n")
	for j in 3:
		q.tube("n.iron", PackedVector3Array([W(-0.075 + 0.075 * j, 1.43, -0.03), W(-0.075 + 0.075 * j, 1.73, -0.03)]), 0.008, 6)
	for x: float in [-0.29, -0.10, 0.10, 0.29]:
		q.bx("n.lac", x - 0.003, 0.0, 0.0, x + 0.003, 1.44, 0.002, 0.0, "n")
	for y: float in [0.24, 1.22, 1.88]:
		q.bx("n.iron", -0.475, y - 0.035, 0.0, 0.475, y + 0.035, 0.010, 0.003, "n")
		for x: float in [-0.40, -0.2, 0.0, 0.2, 0.40]:
			q.lathe_z("n.iron2", W(x, y, 0.016), 0.011, 0.012, 8)
	if plate:
		q.bx("n.iron2", 0.24, 0.96, 0.0, 0.40, 1.14, 0.014, 0.004, "n")
		q.lathe_z("n.lac", W(0.32, 1.06, 0.0155), 0.012, 0.003, 10)


const SAID := {
	2: ["He is thinking", "He does not look up. *Shut it,* he says, *there is a draught, and he can hear it.*"],
	4: ["He is waiting", "*Has he moved?* He has been asking everybody. *Tell him that I have all the time in the world. No. Do not tell him that.*"],
	5: ["The master of the caravan", "*Is it the first of the month?* It is not. *Then there is wine,* he says, and moves a cushion."],
	6: ["A tax farmer", "*Four thousand and eleven,* he says, and holds up a hand so that one does not speak. It is too late. He looks at the hand, and then at the floor, and begins at the door."],
	7: ["The surveyor", "They look at the open door for some time. Then they ask what is on the other side of the pass, and when one says, they write it down."],
}


static func _door(z: Node3D, host: Node, j: int, xf: Transform3D) -> void:
	var o := {"t": 0.15, "hidden": false, "prompt": "Open the cell", "back": "Push the door", "name": "A cell", "sub": "Shut, and not locked" if j < 2 else "It wants a key"}
	if j >= 2:
		o["when"] = func() -> bool: return bool(host.call("carries", "cellkey")) or bool(host.call("has", "cells"))
		o["no"] = ["It is locked", "It is the ordinary kind of lock. The key will be hanging up wherever there is tea."]
		o["then"] = func() -> void:
			if not bool(host.call("has", "cell.%d" % j)):
				host.call("set_flag", "cell.%d" % j)
				host.call("set_flag", "cells")
				host.call("toast", SAID[j][0], SAID[j][1], 7.0)
	P.pivot(z, "Cell%d" % j, xf, 0.965, 2.105, func(q: Kit, _side: int) -> void: _leaf(q), o)


static func _bowl(k: Kit, p: Vector3, r := 0.085, key := "n.bas.b") -> void:
	k.push(k.at(p))
	k.lathe(key, PackedVector2Array([V(0.0, 0.0), V(r * 0.45, 0.0), V(r * 0.45, 0.010), V(r * 0.85, r * 0.42), V(r, r * 0.78), V(r * 0.95, r * 0.80), V(r * 0.80, r * 0.42), V(r * 0.40, 0.018), V(0.0, 0.016)]), 16)
	k.pop()


## I. where one wakes after the tea. It is three paces by three; one has the bed in one's back
const STOOL := Vector3(1.24, 0.0, -2.35)
static func _tea(z: Node3D, k: Kit, host: Node) -> void:
	k.put(Beds.pallet(k, 1, "c.wool"), k.at(W(-0.05, 0.0, -2.29)))
	k.sol_box(-0.97, 0.0, -2.65, 0.87, 0.34, -1.93)
	k.put(P.stool(k), k.at(STOOL))
	k.put(O.butter(k), k.at(STOOL + W(-0.05, 0.44, 0.0)))
	O.light_butter(k, STOOL + W(-0.05, 0.44, 0.0), 0.0, 1.0)
	k.sol_box(STOOL.x - 0.22, 0.0, STOOL.z - 0.22, STOOL.x + 0.22, 0.45, STOOL.z + 0.22)
	_bowl(k, W(1.66, 0.0, -2.12))
	k.put(P.pair(k, 1), k.at(W(-0.45, 0.0, -1.74), PI))
	k.sol_box(-0.61, 0.0, -1.90, -0.29, 0.30, -1.58)
	k.put(Beds.jar(k, 0.15, 0.34, "n.bas.b", 0), k.at(W(1.92, 0.0, -2.52)))
	k.sol_cyl(W(1.92, 0.0, -2.52), 0.15, 0.36)
	k.tube("n.iron", PackedVector3Array([W(-0.55, 1.62, -2.75), W(-0.55, 1.64, -2.65)]), 0.008, 6, true)      # an empty peg with a tag on it
	k.put(P.tag(k), k.at(W(-0.55, 1.62, -2.65)))
	var f := frame(0)
	z.set_meta("cell", [f * W(0.42, 0.02, -1.08), -90.0])
	_wheels(z, k, host, f)


## Whoever wakes in here draws the wheel on the wall sooner or later, to see whether he still knows how it goes: thirty-one of them, by six hands or so. And into
## every one somebody has put a ninth spoke, plumb, by night. One may draw it too, and then go away for a while.
const WHEELS := 31
const MINE := Vector3(0.93, 1.40, 0.44)      # x and y on the back wall of one's own, and how large


static func _wheels(z: Node3D, k: Kit, host: Node, f: Transform3D) -> void:
	var r: Array = ROOMS[0]
	var placed: Array = [[0, -0.55, 1.62, 0.17], [0, MINE.x, MINE.y, MINE.z * 0.62]]      # [wall, along it, height, radius]: the peg with its tag; and one's own
	var rows: Array = []
	var ninth: Array = []
	var i := 0
	while rows.size() < WHEELS and i < 900:
		i += 1
		var wall: int = [0, 0, 0, 1, 1, 2][int(h1(i, 1) * 6.0)]      # (the back one, the one on the right, and the one by the pallet)
		var along: float = [lerpf(float(r[0]) + 0.22, float(r[1]) - 0.22, h1(i, 2)), lerpf(0.25 - float(r[2]), -0.42, h1(i, 2)), lerpf(0.25 - float(r[2]), -0.62, h1(i, 2))][wall]
		var y := 0.48 + 1.40 * (h1(i, 3) + h1(i, 4)) * 0.5 + (0.12 if wall == 0 and along > 0.2 else 0.0)      # (from a pallet one draws low)
		var size := 0.20 + 0.34 * h1(i, 5) * h1(i, 6)
		var free := true
		for q: Array in placed:
			if int(q[0]) == wall and V(float(q[1]) - along, float(q[2]) - y).length() < float(q[3]) + size * 0.47:
				free = false
				break
		if not free:
			continue
		placed.append([wall, along, y, size * 0.47])
		var g: Transform3D = f * _on_wall(wall, along, y, size)
		var hand := int(h1(i, 7) * 6.0)
		rows.append([g * Transform3D(Basis(Vector3.BACK, 0.22 * (h1(i, 8) - 0.5)), Vector3.ZERO), Color(0.030, 0.027, 0.025), Color((hand + 0.5) / 8.0, 0.15 + 0.75 * h1(i, 9), h1(i, 10), 1.0)])
		ninth.append([g.translated_local(W(0, 0, 0.001 / size)), Color(0.0040, 0.0034, 0.0056), Color((6.5 if h1(i, 11) < 0.5 else 7.5) / 8.0, 1.0, h1(i, 12), 1.0)])
	_drawn(z, "Wheels0", rows)
	_drawn(z, "Ninths0", ninth)
	var at: Transform3D = f * _on_wall(0, MINE.x, MINE.y, MINE.z)
	var mine := _drawn(z, "MyWheel", [[at * Transform3D(Basis(Vector3.BACK, -0.05), Vector3.ZERO), Color(0.022, 0.020, 0.019), Color(0.5 / 8.0, 0.95, 0.37, 1.0)]])
	var theirs := _drawn(z, "MyNinth", [[at.translated_local(W(0, 0, 0.001 / MINE.z)), Color(0.0040, 0.0034, 0.0056), Color(6.5 / 8.0, 1.0, 0.61, 1.0)]])
	mine.visible = bool(host.call("has", "wheel.drawn"))
	theirs.visible = bool(host.call("has", "wheel.ninth"))
	k.tube("n.tar", PackedVector3Array([STOOL + W(0.065, 0.449, 0.045), STOOL + W(0.145, 0.449, 0.105)]), 0.0085, 6, true)
	z.call("use", f * (STOOL + W(0.105, 0.50, 0.08)), "Draw the wheel", func(_c: Dictionary) -> bool:
		host.call("set_flag", "wheel.drawn")
		host.call("set_flag", "wheel.at", float(host.get("sim_day")) * 24.0 + float(host.get("sim_hour")))
		mine.visible = true
		host.call("sound", "paper", at.origin if not z.is_inside_tree() else z.global_transform * at.origin, 0.7)
		host.call("toast", "The wheel", "A rim, a hub, and four strokes through the middle, which makes eight. One has drawn it so often that the hand does it by itself.\n\nIt turns with the sun. One looks at the others, and adds a small arrow.", 7.0)
		return true, {"kind": "use", "reach": 1.8, "name": "A piece of charcoal", "sub": "A great many people have held it", "until": func() -> bool: return bool(host.call("has", "wheel.drawn")), "box": P.boxed(f, AABB(STOOL + W(0.05, 0.435, 0.02), W(0.115, 0.035, 0.11)))})
	z.call("tick", func(_dt: float) -> void:      # (when one is well away from it, or has been for half an hour)
		if theirs.visible or not mine.visible:
			return
		var eye: Vector3 = z.global_transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var ago := float(host.get("sim_day")) * 24.0 + float(host.get("sim_hour")) - float(host.call("flag", "wheel.at", 0.0))
		if eye.distance_to(f.origin) > 8.0 and ago > 0.15:
			host.call("set_flag", "wheel.ninth")
			theirs.visible = true)


## a place on one of the first cell's walls (0 the back, 1 the right, 2 the left), as large as s, looking into the room
static func _on_wall(wall: int, along: float, y: float, s: float) -> Transform3D:
	var r: Array = ROOMS[0]
	const OFF := 0.004      # (in front of the plaster)
	var g: Transform3D = [Transform3D(Basis.IDENTITY, W(along, y, OFF - float(r[2]))), Transform3D(Basis(Vector3.UP, -PI * 0.5), W(float(r[1]) - OFF, y, along)), Transform3D(Basis(Vector3.UP, PI * 0.5), W(float(r[0]) + OFF, y, along))][wall]
	return g * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO)


## what is drawn on a wall: one draw call. rows: [where, colour, which of the eight pictures and how black]
static func _drawn(z: Node3D, name: String, rows: Array) -> MultiMeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = V(1.0, 1.0)
	mesh.material = (z.get("mats") as Object).call("mat", "wheels")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for j in rows.size():
		mm.set_instance_transform(j, rows[j][0])
		mm.set_instance_color(j, rows[j][1])
		mm.set_instance_custom_data(j, rows[j][2])
	var mi := MultiMeshInstance3D.new()
	mi.name = name
	mi.multimesh = mm
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.visibility_range_end = 40.0
	z.add_child(mi)
	return mi


## II. the bags of everybody who has had tea here
static func _bags(z: Node3D, k: Kit, host: Node) -> void:
	const B := Vector3(0, 0, 2.2)      # (it is a closet: its back is nearer than the others')
	k.push(k.at(B))
	for y: float in [0.42, 0.98, 1.54]:
		k.bx("n.beam", -2.55, y - 0.035, -4.58, 2.55, y, -4.06, 0.006, "n")
	for x: float in [-2.5, -0.85, 0.85, 2.5]:
		k.bx("n.tar", x - 0.035, 0.0, -4.12, x + 0.035, 1.90, -4.04, 0.006, "b")
	k.sol_box(-2.55, 0.0, -4.6, 2.55, 1.6, -4.04)
	var n := 0
	for r in 4:
		var y: float = [0.0, 0.42, 0.98, 1.54][r]
		for c in 6:
			n += 1
			var x := -2.12 + 0.85 * c + 0.06 * (h1(n, 2) - 0.5)
			var a := 0.5 * (h1(n, 3) - 0.5)
			if r == 2 and c == 3:
				continue
			match int(h1(n, 4) * 5.0):
				0, 1:
					k.put(Beds.sack(k, n % 3, ["c.sack", "c.wool", "n.hide"][n % 3]), Transform3D(Basis(Vector3.UP, PI * 0.5 + a).scaled(W(0.62, 0.80, 0.66)), W(x, y, -4.30)))
				2:
					k.put(Beds.basket(k, 0.17, 0.26), k.at(W(x, y, -4.32), a))
				3:
					k.put(P.chest(k, 0.50, 0.32, 0.26, "n.hide"), k.at(W(x, y, -4.34), a * 0.4))
				4:
					k.put(P.sack(k, 3, "c.sack"), Transform3D(Basis(Vector3.UP, a).scaled(W(0.62, 0.62, 0.62)), W(x, y, -4.32)))
			k.put(P.tag(k), k.at(W(x + 0.10, y + 0.20, -4.08), a))
	k.pop()
	# one's own, with the strap done up as one never does it
	var mine := Kit.new()
	mine.put(P.sack(mine, 3, "n.hide"), Transform3D(Basis.IDENTITY.scaled(W(0.68, 0.66, 0.68)), Vector3.ZERO))
	mine.tube("n.lac", PackedVector3Array([W(-0.14, 0.05, 0.10), W(-0.13, 0.30, 0.13), W(0.0, 0.40, 0.08), W(0.13, 0.30, 0.13), W(0.14, 0.05, 0.10)]), 0.012, 6)
	var f := frame(1) * Transform3D(Basis.IDENTITY, W(0.43, 0.98, -4.32) + B)
	var n0: Node3D = z.call("mover", "OwnBag", mine, f)
	var flag := "bag.back"
	n0.visible = not bool(host.call("has", flag))
	z.call("use", f * W(0, 0.2, 0.2), "Take your bag", func(_c: Dictionary) -> bool:
		host.call("set_flag", flag)
		n0.visible = false
		host.call("sound", "cloth", (z.transform * f).origin, 0.8)
		host.call("give", "dumpling", 1)
		host.call("toast", "It is all there", "One counts twice, and is a little ashamed, and counts again. There is a dumpling in it that was not there before, in a leaf, still warm.", 7.0)
		return true, {"kind": "use", "reach": 1.9, "name": "One's own bag", "sub": "Somebody has mended the strap", "until": func() -> bool: return bool(host.call("has", flag))})


## III and V. the wall has a hole in it, and there is a board on each side
static func _chess(z: Node3D, k: Kit, host: Node, j: int) -> void:
	var s := -1.0 if j == 2 else 1.0
	var px := 0.44 if j == 2 else -0.20      # (the one on the left has to get past it to his board)
	k.put(Beds.pallet(k, 0 if j == 2 else 1, "c.wool" if j == 2 else "c.black"), k.at(W(px, 0.0, -2.64)))
	k.sol_box(px - 0.92, 0.0, -3.0, px + 0.92, 0.34, -2.28)
	# a table under the hole, a board on it (one square of eight by eight is five centimetres)
	var c := W(s * 2.12, 0.0, -2.60)
	k.push(k.at(c))
	k.bx("n.beam", -0.42, 0.44, -0.36, 0.42, 0.48, 0.36, 0.010)
	for x: float in [-0.36, 0.36]:
		for zz: float in [-0.30, 0.30]:
			k.bx("n.beam", x - 0.03, 0.0, zz - 0.03, x + 0.03, 0.44, zz + 0.03, 0.005, "tb")
	k.sol_box(-0.42, 0.0, -0.36, 0.42, 0.48, 0.36)
	k.bx("n.lac", -0.235, 0.48, -0.235, 0.235, 0.496, 0.235, 0.004, "b")
	for r in 8:
		for q in 8:
			if (r + q) % 2 == 0:
				k.flat("n.bone", rect(-0.2 + 0.05 * q, -0.2 + 0.05 * r, -0.15 + 0.05 * q, -0.15 + 0.05 * r), 0.4966)
	for kind in 3:
		for side in 2:
			var nm := "chess%d%d" % [kind, side]
			if not k.has_part(nm):
				var p := k.part(nm, 9.0)
				p.lathe("n.white" if side == 0 else "n.iron", PackedVector2Array([[V(0.013, 0.0), V(0.014, 0.004), V(0.006, 0.012), V(0.005, 0.022), V(0.009, 0.028), V(0.007, 0.036), V(0.0, 0.040)],
					[V(0.015, 0.0), V(0.016, 0.005), V(0.008, 0.016), V(0.007, 0.038), V(0.013, 0.042), V(0.013, 0.054), V(0.0, 0.054)], [V(0.017, 0.0), V(0.018, 0.006), V(0.009, 0.020), V(0.007, 0.052), V(0.014, 0.060), V(0.004, 0.072), V(0.006, 0.078), V(0.0, 0.084)]][kind]), 9)
	const MEN := [[0, 0, 1, 1], [3, 0, 2, 1], [4, 0, 2, 1], [7, 0, 1, 1], [0, 1, 0, 1], [1, 2, 0, 1], [2, 1, 0, 1], [4, 3, 0, 1], [5, 2, 1, 1], [6, 1, 0, 1], [7, 1, 0, 1], [0, 7, 1, 0], [4, 7, 2, 0], [3, 7, 2, 0], [5, 7, 1, 0], [0, 6, 0, 0], [1, 6, 0, 0], [2, 4, 0, 0], [3, 4, 0, 0], [5, 5, 1, 0], [6, 6, 0, 0], [7, 5, 0, 0]]
	for q in MEN.size():
		var e: Array = MEN[q]
		if q == 8:      # (the one they do not agree about)
			continue
		k.put("chess%d%d" % [e[2], e[3]], k.at(W(-0.175 + 0.05 * int(e[0]), 0.4967, -0.175 + 0.05 * int(e[1]))))
	k.pop()
	var f := k.xf * k.at(c)
	var one := Kit.new()
	one.lathe("n.iron", PackedVector2Array([V(0.015, 0.0), V(0.016, 0.005), V(0.008, 0.016), V(0.007, 0.038), V(0.013, 0.042), V(0.013, 0.054), V(0.0, 0.054)]), 12)
	var here := W(-0.175 + 0.05 * (5 if j == 2 else 6), 0.4967, -0.175 + 0.05 * (2 if j == 2 else 3))
	var there := W(-0.175 + 0.05 * (6 if j == 2 else 5), 0.4967, -0.175 + 0.05 * (3 if j == 2 else 2))
	var nn: Node3D = z.call("mover", "Rook%d" % j, one, f * Transform3D(Basis.IDENTITY, here))
	var st := {"n": 0}
	z.call("use", f * W(-s * 0.25, 0.62, 0.0), "Move it back", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		nn.transform = f * Transform3D(Basis.IDENTITY, there if int(st["n"]) % 2 == 1 else here)
		host.call("sound", "wood", (z.transform * f).origin, 0.4)
		host.call("toast", "Their fortieth game", "There is a silence on the other side of the wall, and then a click. *He says,* says a voice through the hole, *that he saw that.*" if int(st["n"]) % 2 == 1 else "One puts it where it was. It was better there. Neither of them will ever say so.", 6.0)
		return true, {"kind": "use", "reach": 1.7, "first": 0.3, "name": "A game of chess", "sub": "The two boards differ by one piece"})
	k.put(P.stool(k), k.at(W(s * 1.35, 0.0, -2.55)))
	k.sol_box(s * 1.35 - 0.2, 0.0, -2.75, s * 1.35 + 0.2, 0.44, -2.35)
	_bowl(k, W(s * 2.42, 0.48, -2.40))
	k.put(P.pair(k, j), k.at(W(1.56, 0.0, -2.86) if j == 2 else W(0.93, 0.0, -2.86), PI))
	k.put(Beds.hung(k, "c.wool" if j == 2 else "c.black"), k.at(W(1.7, 1.78, -3.10)))
	var jx := 1.90 if j == 2 else -1.50
	k.put(Beds.jar(k, 0.13, 0.30, "n.cut", 0), k.at(W(jx, 0.0, -2.84)))
	k.sol_cyl(W(jx, 0.0, -2.84), 0.13, 0.32)
	var gx := 0.0 if j == 2 else 0.45
	for r in 5:      # the games, on the wall
		for q in 9:
			if r * 9 + q < 39:
				k.bx("n.lac", gx - 2.0 + 0.045 * q + (0.0 if q < 5 else 0.05), 1.72 - 0.11 * r, -3.099, gx - 1.992 + 0.045 * q + (0.0 if q < 5 else 0.05), 1.80 - 0.11 * r, -3.097, 0.0, "n")


## what they are packed in (part): it fills a crate of 0.76 x 0.52 x 0.40, and has been pressed flat in the middle
static func _straw(k: Kit) -> String:
	if not k.has_part("glstraw"):
		var p := k.part("glstraw", 24.0)
		var rows: Array = []
		for r in 8:
			var row := PackedVector3Array()
			for c in 11:
				var u := c / 10.0 * 2.0 - 1.0
				var v := r / 7.0 * 2.0 - 1.0
				var flat := smoothstep(0.45, 0.80, maxf(absf(u), absf(v)))
				row.append(W(u * 0.356, 0.372 + flat * (0.016 * (h1(r * 11 + c, 71) - 0.30) - 0.020 * smoothstep(0.9, 1.0, maxf(absf(u), absf(v)))), v * 0.236))
			rows.append(row)
		p.sheet("n.straw", rows, false, -1.0)
	return "glstraw"


static func _gunlock(k: Kit) -> String:
	if not k.has_part("glock"):
		var p := k.part("glock", 16.0)
		O.slab(p, "n.iron2", PackedVector2Array([V(-0.085, -0.012), V(-0.03, -0.020), V(0.05, -0.016), V(0.075, 0.0), V(0.05, 0.016), V(-0.02, 0.014), V(-0.07, 0.010)]), 0.0, 0.007)
		p.tube("n.iron", PackedVector3Array([W(-0.03, 0.0, 0.007), W(-0.035, 0.03, 0.016), W(-0.015, 0.055, 0.016), W(0.004, 0.045, 0.016)]), [0.007, 0.006, 0.006, 0.004], 6, true)
		p.bx("n.iron", 0.018, 0.010, 0.006, 0.034, 0.050, 0.022, 0.003)
		p.lathe_z("n.brz", W(0.026, 0.004, 0.012), 0.009, 0.010, 8)
	return "glock"


## IV. he makes gunlocks. He asked for the locks himself, and put them on the inside
static func _locks(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(DOOR, 0.004, 0.2)))
	k.push(k.at(W(0, 0, 0.075)))
	_leaf(k, false)
	for q in 8:      # (what one sees of them outside is where the keys would go)
		var y := 0.46 + 0.155 * (q if q < 4 else q - 4)
		var x := 0.22 if q < 4 else 0.37
		k.bx("n.iron2", x - 0.045, y - 0.055, 0.0, x + 0.045, y + 0.055, 0.016, 0.005, "n")
		k.lathe_z("n.lac", W(x, y + 0.012, 0.0175), 0.011, 0.003, 10)
		k.bx("n.lac", x - 0.004, y - 0.028, 0.016, x + 0.004, y + 0.006, 0.0190, 0.0, "n")
	k.pop()
	k.push(k.at(W(0, 0, -0.075), PI))
	_leaf(k, false)
	for q in 8:
		var y := 0.42 + 0.20 * q
		k.bx("n.iron2", -0.44, y - 0.07, 0.0, -0.18, y + 0.07, 0.06, 0.008, "n")
	k.pop()
	k.sol_box(-0.485, 0.0, -0.08, 0.485, 2.11, 0.08)
	k.pop()
	# his bench
	k.push(k.at(W(0, 0, 0.5)))
	k.bx("n.beam", -2.3, 0.80, -4.55, 1.5, 0.86, -3.90, 0.012)
	for x: float in [-2.2, -0.4, 1.4]:
		for zz: float in [-4.48, -3.97]:
			k.bx("n.tar", x - 0.05, 0.0, zz - 0.05, x + 0.05, 0.80, zz + 0.05, 0.006, "tb")
	k.sol_box(-2.3, 0.0, -4.6, 1.5, 0.86, -3.88)
	for q in 23:
		k.put(_gunlock(k), Transform3D(Basis(Vector3.UP, 0.3 * (h1(q, 3) - 0.5)) * Basis(Vector3.RIGHT, -PI * 0.5), W(-2.05 + 0.26 * (q % 9), 0.862, -4.42 + 0.15 * (q / 9))))
	k.put(Beds.crate(k, 0.62, 0.40, 0.30), k.at(W(1.0, 0.86, -4.25), 0.1))
	k.bx("n.iron", 0.25, 0.86, -4.05, 0.37, 1.0, -3.85, 0.01)      # a vice
	k.tube("n.iron2", PackedVector3Array([W(0.31, 0.92, -3.70), W(0.31, 0.92, -4.0)]), 0.016, 8, true)
	k.tube("n.iron", PackedVector3Array([W(0.21, 0.92, -3.72), W(0.41, 0.92, -3.72)]), 0.007, 6, true)
	for q in 9:      # his files, in a rack; the ninth is out
		if q != 5:
			k.tube("n.iron2", PackedVector3Array([W(-1.9 + 0.09 * q, 1.62, -4.56), W(-1.9 + 0.09 * q, 1.36 - 0.02 * (q % 3), -4.56)]), 0.006, 5, true)
			k.tube("n.pale", PackedVector3Array([W(-1.9 + 0.09 * q, 1.72, -4.56), W(-1.9 + 0.09 * q, 1.62, -4.56)]), 0.011, 6, true)
	k.bx("n.beam", -2.0, 1.60, -4.6, -1.08, 1.635, -4.53, 0.006, "n")
	k.put(P.stool(k), k.at(W(-0.6, 0.0, -3.45)))
	k.put(Beds.pallet(k, 0, "c.wool"), k.at(W(2.18, 0.0, -2.75), PI * 0.5))
	k.sol_box(1.8, 0.0, -3.70, 2.56, 0.34, -1.80)
	k.pop()
	var f := frame(3)
	z.call("use", f * W(DOOR - 0.14, 1.36, 0.42), "Knock", func(_c: Dictionary) -> bool:
		var n := int(host.get_meta("knocked", 0)) + 1
		host.set_meta("knocked", n)
		host.call("sound", "wood", z.transform * (f * W(DOOR, 1.3, 0.3)), 0.7)
		host.call("toast", "A cell with eight locks", ["*Who is it?* One says. *That is what they all say,* he says, and one hears him go back to his bench.", "*You are still there,* he says. *I counted the first time.*", "He does not answer. A file goes on, on the other side, in time with one's knocking, and then a little ahead of it."][mini(n - 1, 2)], 6.0)
		return true, {"kind": "use", "reach": 1.7, "name": "A cell with eight locks", "sub": "The locks are on the inside", "box": [17.42, -0.03, 37.03, 17.78, 2.14, 38.07]})
	z.call("use", f * W(DOOR + 0.30, 0.72, 0.42), "Try the key", func(_c: Dictionary) -> bool:
		if not bool(host.call("carries", "cellkey")):
			host.call("toast", "No key", "One would need eight of them, or the one that they have here for everything.", 4.0)
			return true
		host.call("sound", "die", z.transform * (f * W(DOOR, 1.0, 0.3)), 0.8)
		host.call("toast", "Eight clicks", "Eight of them click, one after another, from the bottom up. Then, one after another, from the top down, they click back.", 6.0)
		return true, {"kind": "use", "reach": 1.6, "name": "Eight keyholes", "sub": "One key", "box": [17.40, 0.36, 37.60, 17.60, 1.06, 38.0]})


## VI. his brother pays for him by the month
static func _rich(_z: Node3D, k: Kit, _m: Object) -> void:
	for q: Array in [["c.rugt", -2.45, -3.95, 0.95, -1.4, 0.0], ["c.rug", -1.2, -2.3, 1.9, -0.35, 0.04]]:
		k.bx(q[0], q[1], 0.0, q[2], q[3], 0.014 + 0.008 * (1 if q[5] > 0.0 else 0), q[4], 0.004, "b")
	# a divan along the back, and what makes it bearable
	k.sb("n.lac", -2.5, 0.0, -4.55, 0.9, 0.30, -3.72, 0.012)
	k.bx("n.gilt", -2.5, 0.20, -3.725, 0.9, 0.225, -3.712, 0.0, "n")
	k.bx("c.rugn", -2.48, 0.30, -4.53, 0.88, 0.42, -3.74, 0.05, "b")
	for q in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.12 * (h1(q, 9) - 0.5)) * Basis(Vector3.RIGHT, -0.32), W(-2.1 + 0.66 * q, 0.66, -4.36)))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		P.cushion(k, 0.56, 0.15, ["c.khal", "c.rugn", "c.rug", "c.khal", "c.rugt"][q] if q != 2 else "c.black", "n.gilt")
		k.pop()
		k.pop()
	k.sol_box(-2.45, 0.30, -4.55, 0.85, 0.90, -4.18)      # (cushions, against a wall; whoever lies here lies before them)
	# wine, a tray, a brazier
	for q in 6:
		k.put(Beds.jar(k, 0.10 + 0.02 * (q % 2), 0.36, "n.cut" if q % 3 else "n.bas.b", 1), k.at(W(1.42 + 0.27 * (q % 4), 0.0, -4.30 + 0.27 * (q / 4))))
	k.sol_box(1.2, 0.0, -4.55, 2.55, 0.42, -3.9)
	k.push(k.at(W(-0.85, 0.022, -2.75)))
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.26), V(0.36, 0.26), V(0.40, 0.29), V(0.39, 0.30), V(0.35, 0.272), V(0.0, 0.272)]), 32)
	k.lathe("n.lac", PackedVector2Array([V(0.19, 0.0), V(0.17, 0.03), V(0.10, 0.12), V(0.13, 0.23), V(0.20, 0.26)]), 16)
	k.sol_cyl(W(0, 0, 0), 0.36, 0.30)
	_bowl(k, W(0.12, 0.272, 0.05), 0.06, "n.gilt2")
	_bowl(k, W(-0.12, 0.272, 0.13), 0.06, "n.gilt2")
	k.put(P.coins(k, 0.10, 0.03, "n.gilt"), k.at(W(-0.10, 0.272, -0.14)))
	k.pop()
	O.brazier(k, W(-2.05, 0.0, -1.0), 0.24, 0.46)
	# a hanging over each bare wall, and a picture that has been turned round
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 2.58, 2.5, -2.4), -s * PI * 0.5))
		O.cloth(k, "c.rugt" if s < 0.0 else "c.rugn", _hang(2.6, 1.9, 0.03))
		k.tube("n.lac", PackedVector3Array([W(-1.4, 0.02, 0.02), W(1.4, 0.02, 0.02)]), 0.018, 6, true)
		k.pop()
	k.push(k.at(W(-0.7, 1.72, -4.6)))
	k.bx("c.sack", -0.42, -0.52, 0.0, 0.42, 0.52, 0.030, 0.0, "n")
	for q: Array in [[-0.50, -0.60, 0.50, -0.50], [-0.50, 0.50, 0.50, 0.60], [-0.50, -0.50, -0.40, 0.50], [0.40, -0.50, 0.50, 0.50]]:
		k.bx("n.pale", q[0], q[1], 0.0, q[2], q[3], 0.045, 0.004, "n")
	k.bx("n.pale", -0.40, -0.03, 0.030, 0.40, 0.03, 0.044, 0.0, "n")
	k.tube("n.rope", PackedVector3Array([W(-0.45, 0.36, 0.05), W(0.0, 0.33, 0.075), W(0.45, 0.36, 0.05)]), 0.006, 5)
	k.pop()


static func _hang(w: float, h: float, amp: float) -> Array:
	var rows: Array = []
	for r in 9:
		var row := PackedVector3Array()
		var t := r / 8.0
		for c in 29:
			var u := c / 28.0 - 0.5
			row.append(W(u * w, -h * t, 0.035 + amp * (0.4 + 0.6 * t) * sin(u * 26.0 + 0.6 * sin(u * 9.0))))
		rows.append(row)
	return rows


## VII. he may go when he has counted them
static func _lentils(z: Node3D, k: Kit, host: Node) -> void:
	if not k.has_part("pile"):
		var p := k.part("pile", 0.0)
		p.lathe("lentil", PackedVector2Array([V(0.056, 0.0), V(0.030, 0.013), V(0.0, 0.026)]), 8)
		for q in 5:
			var a := q * 2.4
			var c := W(cos(a) * (0.058 + 0.010 * (q % 3)), 0.0, sin(a) * (0.058 + 0.010 * (q % 3)))
			p.face("lentil", PackedVector3Array([c + W(-0.005, 0.003, 0.004), c + W(0.005, 0.003, 0.004), c + W(0.004, 0.003, -0.005), c + W(-0.004, 0.003, -0.005)]), Vector3.UP)
	var n := 0
	for r in 25:
		for c in 32:
			var x := -2.42 + 0.151 * c
			var zz := -4.42 + 0.152 * r
			if x > 0.72 and zz > -1.62 or x > 1.05 and x < 1.75 and zz > -3.4 or x < -1.45 and zz < -3.72 or x > 1.62 and zz < -3.4:
				continue
			n += 1
			k.put("pile", Transform3D(Basis(Vector3.UP, h1(n, 1) * 6.0), W(x + 0.012 * (h1(n, 2) - 0.5), 0.001, zz + 0.012 * (h1(n, 3) - 0.5))))
	k.sol_box(-2.5, 0.0, -4.5, 0.66, 0.05, -0.3)
	k.put(P.sack(k, 3, "c.sack"), k.at(W(2.18, 0.0, -4.15)))
	k.put(P.sack(k, 3, "c.sack"), k.at(W(1.72, 0.0, -4.30), 0.8))
	k.sol_box(1.5, 0.0, -4.5, 2.5, 0.6, -3.85)
	k.put(Beds.pallet(k, 0, "c.wool"), k.at(W(-1.5 - 0.02, 0.0, -4.15)))
	k.put(P.stool(k), k.at(W(1.38, 0.0, -2.9)))
	for r in 12:      # what he has got to so far
		for q in 24:
			if r * 24 + q < 270 and q % 6 != 5:
				k.bx("n.lac", -2.4 + 0.05 * q, 2.06 - 0.10 * r, -4.599, -2.392 + 0.05 * q, 2.13 - 0.10 * r, -4.597, 0.0, "n")
	var st := {"n": 0}
	z.call("use", frame(6) * W(0.95, 0.1, -1.55), "Take one", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		host.call("sound", "coin", z.transform * (frame(6) * W(0.7, 0.1, -1.8)), 0.25)
		host.call("toast", "One lentil", ["*Four thousand and ten,* says somebody, very quietly.", "One looks at it. It looks like the others. One could put it back, and that would be worse.", "He knows. He has begun again without being asked."][mini(int(st["n"]) - 1, 2)], 5.0)
		return true, {"kind": "use", "reach": 1.8, "name": "Lentils, in tens", "sub": "He can go home when he has counted them"})


## VIII. what is drawn upstairs was drawn by whoever lives in here
static func _surveyor(z: Node3D, k: Kit) -> void:
	k.put(Beds.pallet(k, 0, "c.wool"), k.at(W(2.2, 0.0, -2.9), PI * 0.5))
	k.sol_box(1.82, 0.0, -3.85, 2.58, 0.34, -1.95)
	k.push(k.at(W(-0.75, 0.0, -3.55)))      # the passes, in clay
	k.bx("n.beam", -1.15, 0.66, -0.75, 1.15, 0.74, 0.75, 0.012)
	for x: float in [-1.0, 1.0]:
		for zz: float in [-0.62, 0.62]:
			k.bx("n.tar", x - 0.05, 0.0, zz - 0.05, x + 0.05, 0.66, zz + 0.05, 0.006, "tb")
	k.sol_box(-1.15, 0.0, -0.75, 1.15, 0.95, 0.75)
	var rows: Array = []
	for r in 41:
		var row := PackedVector3Array()
		for c in 61:
			var x := lerpf(-1.10, 1.10, c / 60.0)
			var zz := lerpf(-0.70, 0.70, r / 40.0)
			row.append(W(x, 0.745 + _hills(x, zz), zz))
		rows.append(row)
	k.sheet("clay.map", rows, false, -1.0)
	for e in 4:      # the clay's own edge
		var pts: Array = []
		for c in 31:
			var t := c / 30.0
			var p: Vector2 = [V(lerpf(-1.10, 1.10, t), 0.70), V(lerpf(1.10, -1.10, t), -0.70), V(1.10, lerpf(0.70, -0.70, t)), V(-1.10, lerpf(-0.70, 0.70, t))][e]
			pts.append(p)
		for c in 30:
			var a: Vector2 = pts[c]
			var b: Vector2 = pts[c + 1]
			k.quad("clay.map", W(a.x, 0.74, a.y), W(b.x, 0.74, b.y), W(b.x, 0.745 + _hills(b.x, b.y), b.y), W(a.x, 0.745 + _hills(a.x, a.y), a.y), [Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT][e])
	for q: Array in [[-0.72, 0.25], [-0.36, -0.10], [-0.05, 0.30], [0.22, -0.22], [0.50, 0.12], [0.78, -0.30], [-0.55, -0.42], [0.88, 0.40]]:      # eight pins with a flag, and a place somebody has smoothed with a thumb
		var y := 0.745 + _hills(q[0], q[1])
		k.tube("n.iron2", PackedVector3Array([W(q[0], y - 0.01, q[1]), W(q[0], y + 0.13, q[1])]), 0.0022, 5, true)
		k.quad("c.black", W(q[0], y + 0.095, q[1]), W(float(q[0]) + 0.05, y + 0.105, q[1]), W(float(q[0]) + 0.05, y + 0.115, q[1]), W(q[0], y + 0.13, q[1]), Vector3.BACK)
		k.quad("c.black", W(float(q[0]) + 0.05, y + 0.105, q[1]), W(q[0], y + 0.095, q[1]), W(q[0], y + 0.13, q[1]), W(float(q[0]) + 0.05, y + 0.115, q[1]), Vector3.FORWARD)
	k.pop()
	for j in 3:      # sheets on the wall, a cord with knots, two rods
		k.push(k.at(W(-1.9 + 0.62 * j, 1.62 + 0.06 * (j % 2), -4.59)))
		k.panel("leaf.sur%d" % j, W(-0.25, -0.18, 0), W(0.25, -0.18, 0), W(0.25, 0.18, 0), W(-0.25, 0.18, 0), Vector3.BACK)
		for q: Array in [[0.0, -0.19, 0.07], [0.09, 0.18, -0.05]]:
			k.tube("n.lac", PackedVector3Array([W(-0.22, 0.05 - 0.10 * j * 0.3 + float(q[0]), 0.002), W(-0.05, float(q[2]), 0.002), W(0.08, 0.04 + float(q[2]), 0.002), W(0.22, -0.06 + float(q[0]), 0.002)]), 0.0014, 4)
		k.pop()
	for s: float in [0.0, 0.11]:
		k.tube("n.pale", PackedVector3Array([W(0.75 + s, 0.0, -4.42), W(0.70 + s, 2.1, -4.57)]), 0.016, 7, true)
	k.put(P.stool(k), k.at(W(-0.7, 0.0, -2.35)))
	k.put(P.pair(k, 2), k.at(W(1.55, 0.0, -1.75), PI * 0.5))


static func _hills(x: float, zz: float) -> float:
	var h := 0.0
	for q: Array in [[-0.60, 0.05, 0.34, 0.20], [-0.18, 0.12, 0.30, 0.17], [0.18, 0.08, 0.32, 0.22], [0.62, -0.10, 0.30, 0.19], [0.92, 0.10, 0.24, 0.13], [-0.98, -0.10, 0.22, 0.11], [0.0, -0.55, 0.26, 0.09], [-0.35, 0.58, 0.22, 0.07], [0.48, 0.52, 0.24, 0.08]]:
		var d := V(x - float(q[0]), (zz - float(q[1])) * 1.25).length() / float(q[2])
		h = maxf(h, float(q[3]) * maxf(0.0, 1.0 - d) * (1.0 + 0.3 * sin(x * 31.0 + zz * 17.0) * (1.0 - d)))
	h += 0.010 * sin(x * 23.0 + 1.0) * sin(zz * 19.0) + 0.006 * sin(x * 47.0 - zz * 39.0)
	var thumb := V(x - 0.38, zz - 0.30).length()      # (where the ninth pass is)
	return maxf(0.012, h) * smoothstep(0.05, 0.14, thumb) + 0.02 * (1.0 - smoothstep(0.05, 0.14, thumb))


## IX. the first room of whoever keeps the Left-hand Book: nobody has slept in it since, and its door is nailed open. It is the smallest of them, and has no openwork
static func _first(z: Node3D, k: Kit) -> void:
	const B := -3.2
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(2.25 - 0.08, 0.0, -0.64)))      # (it stands against the side wall, quite flat)
	_leaf(k)
	for q in 9:      # nine nails, as long as a hand
		k.lathe_z("n.iron2", W(-0.36 + 0.09 * q, 0.55 + 0.30 * (q % 4) + 0.02 * q, 0.030), 0.017, 0.022, 7)
	k.pop()
	k.sol_box(2.09, 0.0, -1.14, 2.25, 2.11, -0.14)
	k.put(Beds.pallet(k, 2, "c.wool"), k.at(W(0.18, 0.0, -2.22), PI * 0.5))
	k.sol_box(-0.18, 0.0, -3.14, 0.54, 0.34, -1.30)
	_bowl(k, W(0.76, 0.0, -1.52))
	k.panel("scratch.first", W(0.72, 0.98, B + 0.003), W(2.02, 0.98, B + 0.003), W(2.02, 1.76, B + 0.003), W(0.72, 1.76, B + 0.003), Vector3.BACK)
	k.push(Transform3D(Basis(Vector3.UP, 0.62), W(1.58, 0.0, B + 0.40)))      # what it was scratched with. It lies where it was let go
	k.tube("n.iron2", PackedVector3Array([W(-0.085, 0.006, 0), W(-0.020, 0.008, 0), W(0.055, 0.011, 0)]), [0.0052, 0.0040, 0.0046], 6, true)
	k.push(Transform3D(Basis.from_scale(W(1.45, 0.7, 1.0)), W(0.078, 0.003, 0)))
	k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.010, 0.001), V(0.020, 0.008), V(0.023, 0.014)]), 14)
	k.lathe("n.iron", PackedVector2Array([V(0.023, 0.014), V(0.017, 0.009), V(0.0, 0.004)]), 14)
	k.pop()
	k.pop()
	# somebody puts a lamp on the floor under it, every night. (From down there every scratch has its shadow)
	O.light_butter(k, W(1.20, 0.0, B + 0.34), 0.4, 1.5)
	z.call("omni", frame(8) * W(1.20, 0.36, B + 0.37), FIRE, 1.7, 6.5, {"fog": 0.35, "spec": 0.10, "shadow": true, "att": 0.95, "size": 0.012})


## the host's room: whoever is on duty makes tea in it, and the key is where it can be reached from outside
static func _host_room(z: Node3D, k: Kit, _m: Object, host: Node) -> void:
	var f := Transform3D(Basis(Vector3.UP, -PI * 0.5), W(17.8, 0, 55.8))
	k.push(f)
	k.flat("f.board", rect(-3.8, -4.6, 3.8, 0.0), 0.0)
	k.flat("n.plank", rect(-3.8, -4.6, 3.8, 0.0), CEIL, false)
	for x: float in [-2.9, -1.0, 1.0, 2.9]:
		k.bx("n.tar", x - 0.08, CEIL - 0.17, -4.6, x + 0.08, CEIL, 0.0, 0.008, "tns")
	k.wall("wash.cell", V(-3.8, -4.6), V(3.8, -4.6), 0.4, 0.0, CEIL, [{"s": 1.6, "w": 0.9, "h": 1.1, "y": 0.9, "shut": true, "fill": "wash.cell", "fill_d": 0.34, "metres": true}], {"at": V(0, -2)})
	k.wall("wash.cell", V(-3.8, -4.6), V(-3.8, 0), 0.4, 0.0, CEIL, [], {"at": V(0, -2)})
	k.wall("wash.cell", V(3.8, -4.6), V(3.8, 0), 0.4, 0.0, CEIL, [], {"at": V(0, -2)})
	# the stove, a kettle on it, steam
	k.sb("n.bas", 1.7, 0.0, -4.6, 3.6, 0.80, -3.5, 0.03)
	k.bx("n.lac", 2.25, 0.16, -3.50, 3.05, 0.52, -3.494, 0.0, "n")
	k.bx("g.ember", 2.32, 0.18, -3.62, 2.98, 0.26, -3.482, 0.01)
	k.lathe_at("n.iron", V(2.65, -4.05), PackedVector2Array([V(0.0, 0.80), V(0.30, 0.80), V(0.30, 0.825), V(0.0, 0.825)]), 24)
	k.push(k.at(W(2.65, 0.825, -4.05), 0.7))
	k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.15, 0.0), V(0.19, 0.06), V(0.18, 0.15), V(0.10, 0.21), V(0.09, 0.22), V(0.10, 0.23), V(0.02, 0.26), V(0.02, 0.29), V(0.0, 0.295)]), 22)
	k.tube("n.iron2", PackedVector3Array([W(0.16, 0.08, 0), W(0.24, 0.12, 0), W(0.27, 0.21, 0)]), [0.022, 0.016, 0.011], 8, true)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.13, 0.17, 0), W(-0.13, 0.36, 0), W(0.13, 0.36, 0), W(0.13, 0.17, 0)]), 0.08, 5), 0.008, 6)
	k.pop()
	P.steam(z, "Kettle", f * (W(2.65, 0.825, -4.05) + W(0.27 * cos(0.7), 0.24, -0.27 * sin(0.7))), 0.13, 0.55, {})
	# a table and nine bowls: whoever is let out is given one first
	k.push(k.at(W(-0.5, 0.0, -2.35)))
	k.bx("n.beam", -1.35, 0.40, -0.42, 1.35, 0.45, 0.42, 0.012)
	for x: float in [-1.2, 1.2]:
		k.bx("n.beam", x - 0.05, 0.0, -0.34, x + 0.05, 0.40, 0.34, 0.008, "tb")
	k.sol_box(-1.35, 0.0, -0.42, 1.35, 0.45, 0.42)
	for q in 9:
		_bowl(k, W(-1.08 + 0.27 * q, 0.45, -0.20 if q % 2 == 0 else 0.18), 0.075, "n.gilt2" if q == 8 else "n.cut")
	k.pop()
	for q: Array in [[-1.5, -1.45, 0.2], [0.1, -1.38, -0.1], [-0.9, -3.25, 3.0], [0.7, -3.3, 3.3]]:
		k.put(P.stool(k), k.at(W(q[0], 0.0, q[1]), q[2]))
		k.sol_box(float(q[0]) - 0.18, 0.0, float(q[1]) - 0.18, float(q[0]) + 0.18, 0.43, float(q[1]) + 0.18)
	# shelves of bowls and blankets, in the wall's own cupboard and beside it
	for y: float in [0.9, 1.28, 1.66]:
		if y > 1.0:
			k.bx("n.beam", -2.65, y - 0.03, -4.94, -1.75, y, -4.6, 0.004, "n")
		for q in 4:
			_bowl(k, W(-2.50 + 0.21 * q, y, -4.76), 0.075, "n.cut")
	# the ledger, on a sloped board; the key on its hook, at the arch
	k.push(k.at(W(-3.42, 0.0, -1.55), PI * 0.5))
	var top := R.lectern(k, 0.62, 0.46)
	k.push(top)
	R.open_book(k, 0.48, 0.32, "leaf.ran_l", "leaf.ran_r", "n.hide")
	k.pop()
	k.pop()
	k.bx("n.beam", -3.80, 1.42, -0.62, -3.775, 1.56, -0.22, 0.006, "w")
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-3.775, 1.51, -0.42), W(-3.70, 1.50, -0.42), W(-3.70, 1.56, -0.42)]), 0.02, 3), 0.007, 6, true)
	var lamp := O.lantern(k, 0.40, 0.16, 0.34, "p.oil")
	k.put(lamp, k.at(W(-0.5, CEIL, -2.35)))
	k.shadeless(lamp)
	k.pop()
	z.call("omni", f * W(-0.5, 1.86, -2.35), WARM, 3.0, 9.0, {"fog": 0.4, "spec": 0.15, "shadow": true, "att": 1.0})
	var key := Kit.new()
	key.tube("n.iron2", _loop(0.030, W(0, -0.030, 0)), 0.0045, 6)
	key.tube("n.iron2", PackedVector3Array([W(0, -0.060, 0), W(0, -0.185, 0)]), 0.0065, 7, true)
	key.bx("n.iron2", 0.0, -0.183, -0.003, 0.042, -0.140, 0.003, 0.0)
	var kf := f * Transform3D(Basis(Vector3.UP, PI * 0.5), W(-3.70, 1.55, -0.42))
	var kn: Node3D = z.call("mover", "CellKey", key, kf)
	kn.visible = not bool(host.call("carries", "cellkey"))
	z.call("use", kf.origin + W(0, -0.1, 0), "Take the key", func(_c: Dictionary) -> bool:
		kn.visible = false
		host.call("give", "cellkey", 1)
		host.call("sound", "coin", z.transform * kf.origin, 0.6)
		host.call("toast", "The key", "It opens all eight cells. The ninth has no door. It hangs just inside the arch, at the height of the hand of whoever goes by: *so that nobody need ask,* says the tag.", 7.0)
		return true, {"kind": "use", "reach": 1.9, "name": "A key on a hook", "sub": "One, for all of them", "until": func() -> bool: return bool(host.call("carries", "cellkey"))})


static func _loop(r: float, c: Vector3) -> PackedVector3Array:
	var a := PackedVector3Array()
	for q in 15:
		a.append(c + W(sin(TAU * q / 14.0) * r, cos(TAU * q / 14.0) * r, 0))
	return a


# ================================================================== the Sixth
const SPRING := 4.2
static func store(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	const X0 := 6.0
	const X1 := 28.0
	const Z0 := 62.0
	const Z1 := 82.0
	const NW := 13.4
	const NE := 20.6
	k.flat("n.flag", rect(X0, Z0, X1, Z1), 0.0)
	k.flat("n.flag", rect(15.2, 82.0, 18.8, 83.65), 0.0)
	k.flat("n.flag", rect(15.3, 60.6, 16.7, 62.0), 0.0)
	k.sol_floor(rect(X0, Z0, X1, Z1), 0.0)
	k.sol_floor(rect(15.2, 82.0, 18.8, 84.0), 0.0)
	var mid := V(17, 72)
	k.wall("n.wall", V(X0, Z0), V(X1, Z0), 1.4, 0.0, 5.7, [{"s": 10.0, "w": 1.4, "h": 2.3, "nosill": true}], {"at": mid, "revkey": "n.cut"})
	k.wall("n.wall", V(X0, Z1), V(X1, Z1), 1.65, 0.0, 5.7, [{"s": 11.0, "w": 3.6, "h": 4.2, "nosill": true}], {"at": mid, "revkey": "n.cut"})
	k.wall("n.wall", V(X0, Z0), V(X0, Z1), 0.8, 0.0, 5.7, [], {"at": mid})
	k.wall("n.wall", V(X1, Z0), V(X1, Z1), 0.8, 0.0, 5.7, [], {"at": mid})
	for x: float in [NW, NE]:
		for j in 4:
			Vous.rib(k, "n.cut", V(x, Z0 + 5.0 * j), V(x, Z0 + 5.0 * (j + 1)), 0.72, SPRING, 4.14, 2.5, 1.22, {"n": 11, "t": 0.34, "key": 0.07, "ring": "n.bas.b", "mortar": "n.dry", "seed": 20 + j + int(x)})
		for zz: float in [67.0, 72.0, 77.0]:
			k.pier("n.cut", V(x, zz), 0.0, 2.5, 0.43, 0.43, 1, 0.07)
			k.bx("n.bas.b", x - 0.52, 0.0, zz - 0.52, x + 0.52, 0.22, zz + 0.52, 0.03, "b")
			k.bx("n.bas.b", x - 0.50, 2.36, zz - 0.50, x + 0.50, 2.50, zz + 0.50, 0.03, "")
			k.sol_box(x - 0.46, 0.0, zz - 0.46, x + 0.46, 2.5, zz + 0.46)
		for e: Array in [[Z0, 1.0], [Z1, -1.0]]:
			k.sb("n.cut", x - 0.43, 0.0, minf(float(e[0]), float(e[0]) + 0.43 * float(e[1])), x + 0.43, 2.5, maxf(float(e[0]), float(e[0]) + 0.43 * float(e[1])), 0.02, "b")
	var rows: Array = []
	for r in 5:
		var row := PackedVector3Array()
		for c in 21:
			var u := c / 10.0 - 1.0
			row.append(W(17.0 + 3.26 * u, SPRING + 1.42 * (1.0 - pow(absf(u), 1.75)), lerpf(Z0, Z1, r / 4.0)))
		rows.append(row)
	k.sheet("n.stone", rows, false, 1.0)
	for q: Array in [[X0, NW - 0.3], [NE + 0.3, X1]]:
		k.flat("n.plank", rect(q[0], Z0, q[1], Z1), SPRING - 0.02, false)
		for j in 14:
			var zz := Z0 + 0.72 + 1.43 * j
			k.bx("n.tar", q[0], SPRING - 0.24, zz - 0.09, q[1], SPRING, zz + 0.09, 0.01, "tew")
	_scale(z, k, host)
	_six(z, k, host)
	_goods(z, k, m)
	# one lamp over the scales, and a poor one to each two bays
	Beds.hood(k, k.at(W(17.0, 5.52, 72.9)), 0.55, 0.42)
	z.call("spot", W(17.0, 4.70, 72.9), W(17.0, 0.0, 71.7), WARM, 6.0, 10.0, 62.0, {"shadow": true, "fog": 0.30, "spec": 0.12, "att": 0.9, "edge": 0.6})
	for q: Array in [[9.7, 67.0], [9.7, 77.0], [24.3, 67.0], [24.3, 80.2]]:
		k.put(O.lantern(k, 0.95, 0.17, 0.36, "p.oil"), k.at(W(q[0], SPRING - 0.1, q[1])))
		z.call("omni", W(q[0], 2.72, q[1]), WARM, 1.9, 8.9, {"fog": 0.25, "spec": 0.10, "att": 1.0})
	k.tube("n.iron", PackedVector3Array([W(17.5, 2.66, 62.0), W(17.5, 2.72, 62.36), W(17.5, 2.64, 62.70)]), 0.012, 6, true)      # (and beside the way in from the Charity what they have there)
	k.put(O.lantern(k, 0.12, 0.13, 0.28, "p.oil"), k.at(W(17.5, 2.64, 62.70)))      # (paper: a flame in a saucer nobody sees from the ring, only the bright spot on the wall)
	z.call("omni", W(17.5, 2.34, 62.72), WARM, 1.6, 8.0, {"fog": 0.25, "spec": 0.10, "att": 1.0, "nogi": true})
	k.put(O.lantern(k, 1.75, 0.20, 0.42, "p.oil"), k.at(W(17.0, SPRING + 1.40, 80.4)))      # and one inside the gate, for whoever comes in from the court with a load
	z.call("lights_too", z.call("omni", W(17.0, SPRING - 0.95, 80.4), WARM, 2.0, 11.0, {"fog": 0.25, "spec": 0.10, "att": 1.0, "shadow": true}), ["court"])      # (the great door's leaves are the court's)
	z.call("probe", W(17.0, 2.8, 72.0), W(22.4, 5.8, 20.4), {"off": W(0, -0.6, 4.0), "k": 0.7})


## THE PURSE'S SCALES: a beam of iron and oak hung from the vault, a floor on four chains at one end, weights at the other
static func _scale(z: Node3D, k: Kit, host: Node) -> void:
	var piv := W(17.0, 3.72, 71.6)
	const ARM := 2.05
	k.tube("n.iron", PackedVector3Array([piv, W(17.0, 5.60, 71.6)]), 0.032, 8)
	k.lathe_at("n.iron", V(17.0, 71.6), PackedVector2Array([V(0.0, 5.50), V(0.22, 5.52), V(0.22, 5.60)]), 14)
	for s: float in [-1.0, 1.0]:
		k.bx("n.iron", 16.94, 3.42, 71.6 + s * 0.13 - 0.018, 17.06, 3.95, 71.6 + s * 0.13 + 0.018, 0.006)
	k.bx("n.iron", 16.94, 3.92, 71.45, 17.06, 3.98, 71.75, 0.006)
	var q := Kit.new()      # the beam
	O.slab(q, "n.beam", PackedVector2Array([V(-ARM - 0.12, -0.05), V(0.0, -0.13), V(ARM + 0.12, -0.05), V(ARM + 0.12, 0.05), V(0.0, 0.16), V(-ARM - 0.12, 0.05)]), -0.07, 0.07)
	for x: float in [-ARM, -1.0, 1.0, ARM]:
		q.bx("n.iron", x - 0.05, -0.115, -0.078, x + 0.05, 0.125, 0.078, 0.005)
	q.bx("n.iron", -0.10, -0.15, -0.085, 0.10, 0.18, 0.085, 0.01)
	q.tube("n.iron2", PackedVector3Array([W(0, 0.17, 0), W(0, 0.62, 0)]), [0.018, 0.004], 7, true)      # the tongue that says who owes whom
	var beam: Node3D = z.call("mover", "Scales", q, Transform3D(Basis.IDENTITY, piv))
	var pans: Array = []
	for s: float in [-1.0, 1.0]:
		var p := Kit.new()
		for c in 4:
			var a := W([-0.62, 0.62, 0.62, -0.62][c], -3.56, [-0.62, -0.62, 0.62, 0.62][c])
			_chain(p, W(0, -0.46, 0), a)
		p.tube("n.iron", _ring(0.05, W(0, -0.42, 0)), 0.012, 6)
		p.tube("n.iron", PackedVector3Array([W(0, -0.05, 0), W(0, -0.38, 0)]), 0.014, 6)
		p.bx("n.plank", -0.72, -3.62, -0.72, 0.72, -3.57, 0.72, 0.008)
		for e: Array in [[-0.74, -0.74, 0.74, -0.70], [-0.74, 0.70, 0.74, 0.74], [-0.74, -0.70, -0.70, 0.70], [0.70, -0.70, 0.74, 0.70]]:
			p.bx("n.iron", e[0], -3.635, e[1], e[2], -3.555, e[3], 0.004)
		if s > 0.0:      # the weights: eight of a kind and one that is only a stone
			for c in 9:
				var x := -0.42 + 0.42 * (c % 3)
				var zz := -0.42 + 0.42 * (c / 3)
				if c == 8:
					p.ball("n.stone", W(x, -3.47, zz), 0.12, 12, 0.8)
				else:
					p.lathe_at("n.iron2", V(x, zz), PackedVector2Array([V(0.0, -3.57), V(0.13, -3.57), V(0.14, -3.54), V(0.14, -3.38), V(0.10, -3.35), V(0.03, -3.35), V(0.03, -3.31), V(0.05, -3.29), V(0.0, -3.27)]), 16)
		pans.append(z.call("mover", "Pan%d" % int(s), p, Transform3D(Basis.IDENTITY, piv + W(s * ARM, 0, 0))))
		if s > 0.0:
			k.sol_box(piv.x + ARM - 0.74, 0.0, piv.z - 0.74, piv.x + ARM + 0.74, 0.55, piv.z + 0.74)
		else:
			k.sol_box(piv.x - ARM - 0.72, 0.0, piv.z - 0.72, piv.x - ARM + 0.72, 0.075, piv.z + 0.72)
	var st := {"a": 0.035, "on": false, "said": false, "look": 0.0}
	var set_to := func(a: float) -> void:
		beam.transform = Transform3D(Basis(Vector3.BACK, a), piv)
		for j in 2:
			var s := -1.0 if j == 0 else 1.0
			(pans[j] as Node3D).transform = Transform3D(Basis.IDENTITY, piv + W(s * ARM * cos(a), s * ARM * sin(a), 0))
	set_to.call(-0.030)
	st["a"] = -0.030
	z.call("tick", func(dt: float) -> void:
		st["look"] = float(st["look"]) - dt
		if float(st["look"]) <= 0.0:
			st["look"] = 0.15
			var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
			var on := absf(p.x - piv.x + ARM) < 0.66 and absf(p.z - piv.z) < 0.66 and p.y < 0.6 and p.y > -0.3
			if on != bool(st["on"]):
				st["on"] = on
				host.call("sound", "chain", z.transform * piv, 0.5)
				if on and not bool(st["said"]):
					st["said"] = true
					host.call("toast", "The scales", "It goes down a hand's breadth under one, and something at the other end does not come up. *One sixth of you is thirteen kilos,* says a tag on the chain. *He has written down which.*", 8.0)
		var to := 0.012 if bool(st["on"]) else -0.030
		if absf(to - float(st["a"])) > 0.0002:
			st["a"] = lerpf(float(st["a"]), to, 1.0 - exp(-dt * 2.2))
			set_to.call(float(st["a"])))


## THE SIX HEAPS. Whoever brings the goods makes them, and the house chooses. A ring of chalk in six parts, a lamp hung low over its middle, so that each heap throws
## its shadow outward like a spoke; five are made, all alike to a hand's breadth, a cup on each. In the sixth part there are a cup and the pot.
## (They stand square to the room and not to the ring, and the way from the gate to the scales goes through between them, over the sixth)
const SIX := Vector2(17.0, 76.35)
const SIX_R := 2.75
static func _six(z: Node3D, k: Kit, host: Node) -> void:
	var c := SIX
	var pts := PackedVector2Array()
	for j in 61:
		pts.append(c + Vector2.from_angle(TAU * j / 60.0) * SIX_R)
	for j in 60:
		_chalk(k, pts[j], pts[j + 1], 0.034, 400 + j)
	for j in 6:
		var d := Vector2.from_angle(PI * (0.5 + j / 3.0))
		_chalk(k, c + d * 0.34, c + d * (SIX_R - 0.03), 0.030, 500 + 40 * j)
	for j in 14:
		_chalk(k, c + Vector2.from_angle(TAU * j / 14.0) * 0.34, c + Vector2.from_angle(TAU * (j + 1) / 14.0) * 0.34, 0.028, 760 + j)
	var at: Array = []      # the middles of its six parts, the sixth last: against the hand, from the one on the right as one comes in
	for a: Vector2 in [V(1.0, 1.48), V(1.86, 0.0), V(0.95, -1.55), V(-1.86, 0.0), V(-1.0, 1.48), V(-1.38, -1.62)]:      # (who comes in with a load goes behind the near two: bn_sim_plan.gd, us.a)
		at.append(c + a)
	var top := 0.0
	for j in 5:
		var q: Vector2 = at[j]
		k.push(k.at(W(q.x, 0, q.y), 0.05 * (h1(j, 61) - 0.5)))
		k.put(_bale(k, 0), k.at(W(0, 0, -0.10), 0.04 * (h1(j, 62) - 0.5)))
		k.put(Beds.sack(k, 1, "c.sack"), k.at(W(0.0, 0.504, -0.12), 0.10 * (h1(j, 63) - 0.5)))
		k.put(Beds.keg(k, 0.16, 0.36, "n.plank", "n.brz"), k.at(W(0.24, 0, 0.56), 6.0 * h1(j, 64)))
		for i in 6:
			k.put(_brick(k), k.at(W(-0.21 + 0.004 * (i % 2), 0.053 * (i / 2), 0.475 + 0.142 * (i % 2)), 0.03 * (h1(j * 6 + i, 65) - 0.5)))
		top = 0.504 + 0.296
		k.put(P.bowl(k, "n.white", 0.052), k.at(W(0.02, top, -0.12)))
		k.sol_box(-0.46, 0.0, -0.59, 0.46, top, 0.74)
		k.pop()
		for i in j + 1:      # (its number, in strokes, by the chalk)
			var o := (q - c).normalized()
			var t := Vector2(-o.y, o.x)
			var s := c + o * (SIX_R - 0.17) + t * (0.07 * i - 0.035 * j)
			_chalk(k, s, s + o * 0.12, 0.018, 900 + 10 * j + i)
	# the sixth: a cup, a stroke for every day he has been at it, and the pot
	k.put(P.bowl(k, "n.white", 0.052), k.at(W(15.95, 0.0, 74.62)))
	for i in 11:
		var s := Vector2(15.24 + 0.055 * i + 0.05 * (i / 5), 74.98)
		_chalk(k, s, s + Vector2(0.008, 0.15), 0.014, 980 + i)
	var pot := Kit.new()
	pot.lathe("n.white", PackedVector2Array([V(0.0, 0.0), V(0.050, 0.0), V(0.052, 0.008), V(0.082, 0.040), V(0.090, 0.075), V(0.078, 0.112), V(0.046, 0.132), V(0.042, 0.138)]), 24)
	pot.lathe("n.white", PackedVector2Array([V(0.050, 0.136), V(0.040, 0.148), V(0.014, 0.156), V(0.012, 0.164), V(0.018, 0.172), V(0.012, 0.182), V(0.0, 0.184)]), 18)
	pot.lathe("l.blue", PackedVector2Array([V(0.0905, 0.066), V(0.0915, 0.075), V(0.0900, 0.084)]), 24)
	pot.tube("n.white", Kit.bend(PackedVector3Array([W(0.074, 0.050, 0), W(0.120, 0.062, 0), W(0.132, 0.128, 0), W(0.158, 0.140, 0)]), 0.03, 4), 0.012, 8)
	pot.tube("n.white", Kit.bend(PackedVector3Array([W(-0.066, 0.112, 0), W(-0.135, 0.122, 0), W(-0.138, 0.046, 0), W(-0.078, 0.040, 0)]), 0.03, 4), 0.008, 7)
	var spot := func(i: int) -> Vector3:      # (on a heap it stands beside the cup)
		var q: Vector2 = at[i]
		return W(q.x, 0.0, q.y) if i == 5 else W(q.x + 0.15, top - 0.026, q.y - 0.11)
	var n: Node3D = z.call("mover", "Pot", pot, k.at(spot.call(5), 0.5))
	var st := {"at": 5, "t": 1.0, "from": spot.call(5)}
	var said := ["It looks well there. It would look as well on any of the others.", "There, too.", "This is the best of the heaps now, by one pot.", "He will see it from the gate.",
		"All five have had it now, and there is not a mark on any of them that it was ever there.", "It was easier to look at before."]
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 1.0:
			st["t"] = minf(1.0, float(st["t"]) + dt / 0.8)
			var t := smoothstep(0.0, 1.0, float(st["t"]))
			n.position = (st["from"] as Vector3).lerp(spot.call(int(st["at"])), t) + W(0, 0.34 * sin(PI * t), 0))
	for i in 6:
		var p: Vector3 = spot.call(i)
		z.call("use", W(p.x, 1.1, p.z), "Move the pot", func(_c: Dictionary) -> bool:
			st["from"] = spot.call(i)
			st["at"] = (i + 1) % 6
			st["t"] = 0.0
			host.call("set_flag", "pot.moved")
			host.call("sound", "tick", z.transform * p, 0.7)
			host.call("toast", "The pot", said[int(st["at"])], 5.0)
			return true, {"kind": "use", "id": "pot#%d" % i, "reach": 1.9, "name": "The pot", "sub": "There are six cups", "until": func() -> bool: return int(st["at"]) != i or float(st["t"]) < 1.0,
				"box": [p.x - 0.27, p.y - 0.03, p.z - 0.27, p.x + 0.27, p.y + 0.26, p.z + 0.27]})
	Beds.hood(k, k.at(W(c.x, 5.60, c.y)), 3.14, 0.34)
	z.call("lights_too", z.call("omni", W(c.x, 2.04, c.y), Color(1.0, 0.82, 0.58), 5.6, 9.5, {"shadow": true, "cube": true, "fog": 0.35, "spec": 0.10, "att": 0.85, "size": 0.012, "name": "Six"}), ["court"])


## one brick of tea, in its paper or out of it (part)
static func _brick(k: Kit) -> String:
	if not k.has_part("teabrick.one"):
		k.part("teabrick.one", 0.0).bx("parch", -0.120, 0.0, -0.069, 0.120, 0.052, 0.069, 0.007)
	return "teabrick.one"


## a line of chalk on a stone floor, drawn by hand: a hand's breadth at a time, never of one width, and here and there not at all
static func _chalk(k: Kit, a: Vector2, b: Vector2, w: float, seed: int) -> void:
	var m := maxi(1, int(a.distance_to(b) / 0.13))
	var t := (b - a).normalized()
	var s := Vector2(-t.y, t.x)
	for j in m:
		var i := seed * 64 + j
		if h1(i, 71) > 0.93:
			continue
		var p := a.lerp(b, float(j) / m - 0.01) + s * 0.007 * (h1(i, 72) - 0.5)
		var q := a.lerp(b, float(j + 1) / m + 0.01) + s * 0.007 * (h1(i + 1, 72) - 0.5)
		var u := w * lerpf(0.32, 0.60, h1(i, 73))
		var v := w * lerpf(0.32, 0.60, h1(i + 1, 73))
		k.flat("n.white", PackedVector2Array([p - s * u, q - s * v, q + s * v, p + s * u]), 0.006)


static func _ring(r: float, c: Vector3) -> PackedVector3Array:
	var a := PackedVector3Array()
	for q in 13:
		a.append(c + W(sin(TAU * q / 12.0) * r, cos(TAU * q / 12.0) * r, 0))
	return a


## a chain between two points: links turned a quarter to each other
static func _chain(k: Kit, a: Vector3, b: Vector3, r := 0.020) -> void:
	var d := (b - a)
	var L := d.length()
	var y := -d / L
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.8 else Vector3.BACK).normalized()
	var n := int(L / (r * 3.4))
	if not k.has_part("link"):
		var p := k.part("link", 7.0)
		p.tube("n.iron", PackedVector3Array([W(-0.011, -0.022, 0), W(0.0, -0.032, 0), W(0.011, -0.022, 0), W(0.011, 0.022, 0), W(0.0, 0.032, 0), W(-0.011, 0.022, 0), W(-0.011, -0.022, 0)]), 0.0055, 5)
	for j in n:
		var t := (j + 0.5) / n
		var bs := Basis(x, y, x.cross(y))
		k.put("link", Transform3D(bs * Basis(Vector3.UP, PI * 0.5 * (j % 2)) * Basis.IDENTITY.scaled(Vector3.ONE * (L / n) / 0.052), a.lerp(b, t)))


## what is in the eight bays. [bay, good, in what, how many, kg in each, what one could hold (kg, m3), how heavy a cubic metre of it is packed, where]: bn_z_under.gd stores()
const STORES := [
	["salt", "sack", 42, 40.0, 45.0, 0.040, 1150.0, [9.0, 64.0]],
	["tea", "brick", 866, 1.9, 1.9, 0.0017, 1120.0, [6.5, 69.5]],
	["tallow", "tub", 15, 72.0, 80.0, 0.082, 890.0, [8.6, 74.4]],
	["iron", "bar", 90, 22.0, 22.0, 0.0029, 7600.0, [8.8, 79.3]],
	["cloth", "bale", 21, 48.0, 60.0, 0.190, 260.0, [25.0, 64.2]],
	["gunlocks", "crate", 11, 52.0, 60.0, 0.100, 540.0, [25.2, 69.6]],
	["powder", "keg", 14, 32.0, 36.0, 0.036, 920.0, [25.4, 74.5]],
	["what could not be divided", "loose", 9, 0.0, 0.0, 0.0, 0.0, [25.0, 79.6]],
]


static func _goods(z: Node3D, k: Kit, m: Object) -> void:
	# I. salt, in the sacks it was carried in: three walls of eighteen
	var n := 0
	for r in 6:
		for c in 9:
			n += 1
			var row := c / 3
			if row == 0 and r < 4:      # (nobody sees the ones behind)
				continue
			k.put(Beds.sack(k, n % 3, "c.sack"), Transform3D(Basis(Vector3.UP, (PI * 0.5 if row < 2 else 0.0) + 0.10 * (h1(n, 1) - 0.5)), W([6.62, 7.60, 9.4][row] + (0.80 * (c % 3) if row == 2 else 0.03 * (h1(n, 4) - 0.5)), 0.235 * r + 0.12, (62.62 + 0.52 * (c % 3) + 1.0 if row < 2 else 62.5) + 0.04 * (h1(n, 2) - 0.5))))
	k.sol_box(6.0, 0.0, 63.2, 8.2, 1.5, 65.2)
	k.sol_box(8.9, 0.0, 62.0, 11.6, 1.5, 62.9)
	k.push(k.at(W(9.6, 0, 65.2), 0.4))      # one of them is open, with a scoop in it
	k.put(P.sack(k, 3, "c.sack"), k.at(W(0, 0, 0)))
	k.lathe("salt", PackedVector2Array([V(0.16, 0.56), V(0.10, 0.62), V(0.0, 0.66)]), 12)
	k.sol_cyl(W(0, 0, 0), 0.24, 0.6)
	k.pop()
	# II. tea, in the bricks that are money on the other side
	k.push(k.at(W(6.28, 0.0, 69.5), PI * 0.5))
	R.tea_wall(k, 3.6, 1.55)
	k.pop()
	k.push(k.at(W(8.6, 0.0, 67.75)))
	R.tea_wall(k, 1.5, 0.7)
	k.pop()
	# III. tallow
	for j in 15:
		var up := j >= 9
		var c := j % 3 if not up else (j - 9) % 3
		var r := j / 3 if not up else (j - 9) / 3
		var p := W(6.55 + 0.60 * (r + (0.5 if up else 0.0)), 0.52 if up else 0.0, 73.0 + 0.62 * c + (0.3 if up else 0.0) + 0.6)
		k.put(Beds.keg(k, 0.27, 0.52, "n.pale", "n.rope"), k.at(p, h1(j, 3) * 6.0))
		k.lathe_at("n.wax", V(p.x, p.z), PackedVector2Array([V(0.235, p.y + 0.50), V(0.12, p.y + 0.515), V(0.0, p.y + 0.51)]), 14)
	k.sol_box(6.2, 0.0, 73.2, 8.2, 1.04, 75.3)
	# IV. iron, in bars as long as a mule is wide twice
	if not k.has_part("bar"):
		k.part("bar", 0.0).bx("n.iron", -1.2, 0.0, -0.022, 1.2, 0.044, 0.022, 0.004)
	for b in 10:
		var by := (b / 4) if b < 8 else 2
		var bx: float = [78.3, 79.0, 79.7, 80.4, 78.45, 79.15, 79.85, 80.5, 78.8, 79.7][b]
		for j in 9:
			k.put("bar", Transform3D(Basis(Vector3.UP, 0.012 * (h1(b * 9 + j, 5) - 0.5)), W(7.6 + 0.05 * (h1(b * 9 + j, 6) - 0.5), 0.10 + 0.19 * by + 0.045 * (j / 3), bx + 0.047 * (j % 3 - 1))))
		for x: float in [6.9, 8.3]:
			k.bx("n.iron2", x - 0.02, 0.095 + 0.19 * by, bx - 0.078, x + 0.02, 0.24 + 0.19 * by, bx + 0.078, 0.004)
	for x: float in [6.8, 8.4]:
		for y: float in [0.0, 0.242, 0.432]:
			if y < 0.3 or x < 7.0:
				k.bx("n.tar", x - 0.05, y, 78.0, x + 0.05, y + 0.092 if y == 0.0 else y + 0.045, 80.8, 0.006)
	k.sol_box(6.3, 0.0, 78.0, 8.9, 0.62, 80.8)
	# V. cloth, in bales: raw, so that it can be dyed next door
	for j in 21:
		var up := j / 9
		var c := j % 9
		if up == 2 and c > 2:
			continue
		k.put(_bale(k, j % 3), Transform3D(Basis(Vector3.UP, 0.05 * (h1(j, 7) - 0.5)), W(27.4 - 0.98 * (c / 3), 0.505 * up, 62.55 + 1.02 * (c % 3) + 0.05)))
	k.sol_box(24.8, 0.0, 62.0, 28.0, 1.02, 65.3)
	# VI. gunlocks, in straw
	for j in 11:
		var p: Vector3 = [W(27.5, 0, 68.1), W(27.5, 0, 68.9), W(27.5, 0, 69.7), W(27.5, 0, 70.5), W(27.5, 0.42, 68.3), W(27.5, 0.42, 69.1), W(27.5, 0.42, 69.9), W(27.5, 0.84, 68.6), W(27.5, 0.84, 69.4), W(26.3, 0, 68.4), W(25.4, 0, 70.9)][j]
		var stood := k.at(p, PI * 0.5 + 0.08 * (h1(j, 8) - 0.5) + (0.4 if j == 10 else 0.0))
		k.put(Beds.crate(k, 0.76, 0.52, 0.40), stood)
		if j in [3, 5, 6, 7, 8, 9, 10]:      # (the others have one on top of them)
			k.put(_straw(k), stood)
	k.sol_box(27.1, 0.0, 67.6, 28.0, 1.24, 71.0)
	k.sol_box(26.0, 0.0, 68.0, 26.6, 0.42, 68.8)
	k.sol_box(25.05, 0.0, 70.5, 25.75, 0.42, 71.3)
	for j in 14:
		k.put(_gunlock(k), Transform3D(Basis(Vector3.UP, 6.0 * h1(j, 9)) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.3 * (h1(j, 10) - 0.5)), W(26.3 + 0.30 * (h1(j, 11) - 0.5), 0.376 + 0.018 * (j % 3), 68.4 + 0.46 * (h1(j, 12) - 0.5))))
	# VII. what is behind the felt, and has no lamp
	var hung := k.part("curtain.store", 0.0)
	Beds.curtain(hung, "felt.two", V(-2.0, 0.0), V(0.35, 0.0), 0.04, 2.62, {"folds": 5, "amp": 0.05, "seed": 3})
	Beds.curtain(hung, "felt.two", V(1.25, 0.0), V(2.0, 0.0), 0.04, 2.62, {"folds": 4, "amp": 0.09, "seed": 5})
	hung.tube("n.tar", PackedVector3Array([W(-2.06, 2.66, 0), W(2.06, 2.66, 0)]), 0.035, 8, true)
	k.put("curtain.store", k.at(W(21.55, 0, 74.5), -PI * 0.5))
	k.sol_box(21.5, 0.0, 72.5, 21.6, 2.6, 74.1)
	k.sol_box(21.5, 0.0, 75.75, 21.6, 2.6, 76.5)
	for j in 14:
		var up := j >= 8
		var c := (j if not up else j - 8)
		k.put(Beds.keg(k, 0.19, 0.46, "n.plank", "n.brz"), k.at(W(27.6 - 0.46 * (c / 4 if not up else c / 3), 0.47 if up else 0.05, 73.7 + 0.46 * (c % 4 if not up else c % 3) + (0.23 if up else 0.0)), h1(j, 13) * 6.0))
	k.bx("n.felt", 26.7, 0.0, 73.3, 27.95, 0.05, 75.6, 0.01, "b")
	k.sol_box(26.8, 0.0, 73.4, 28.0, 0.98, 75.5)
	_left_over(k, m)


static func _bale(k: Kit, i: int) -> String:
	var nm := "bale%d" % i
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var key: String = ["c.wool", "c.sack", "c.wool"][i]
		for q in 5:
			p.bx(key, -0.44 + 0.012 * (q % 2), 0.100 * q, -0.47, 0.44 - 0.010 * (q % 3), 0.100 * (q + 1), 0.47, 0.032)
		for zz: float in [-0.26, 0.26]:
			p.bx("n.rope", -0.452, 0.0, zz - 0.012, 0.452, 0.512, zz + 0.012, 0.010)
		p.bx("n.rope", -0.012, 0.0, -0.482, 0.012, 0.510, 0.482, 0.010)
	return nm


## VIII. a sixth of what does not come in sixths
static func _left_over(k: Kit, _m: Object) -> void:
	# a sixth of a carpet, cut like a cake; a sixth of a chandelier; a wheel (of a cart with six); one shoe out of three pairs; a sixth of the Sultan
	k.push(k.at(W(27.96, 0, 78.9), -PI * 0.5))
	var rows: Array = []
	for r in 13:
		var t := r / 12.0
		var row := PackedVector3Array()
		for c in 21:
			var u := c / 20.0 - 0.5
			row.append(W(u * (0.10 + 1.55 * t), 3.0 - 2.55 * t, 0.05 + 0.02 * sin(u * 14.0 + t * 3.0)))
		rows.append(row)
	k.sheet("c.rugt", rows, false, -1.0, true)
	k.tube("n.iron", PackedVector3Array([W(0, 3.0, 0.0), W(0, 3.02, 0.12)]), 0.012, 6, true)
	k.pop()
	k.push(k.at(W(24.6, SPRING - 0.24, 78.6), 0.7))      # one arm of six, hung by its own chain, which it does not hang straight from
	_chain(k, W(0, -0.62, 0), W(0, 0, 0), 0.016)
	k.push(Transform3D(Basis(Vector3.BACK, -0.34), W(0, -0.62, 0)))
	k.lathe("n.brz", PackedVector2Array([V(0.0, -0.42), V(0.035, -0.38), V(0.07, -0.30), V(0.035, -0.20), V(0.05, -0.10), V(0.02, 0.0), V(0.0, 0.0)]), 14)
	k.tube("n.brz", Kit.bend(PackedVector3Array([W(0.03, -0.26, 0), W(0.30, -0.44, 0), W(0.62, -0.34, 0), W(0.64, -0.16, 0)]), 0.14, 6), 0.014, 7)
	k.lathe_at("n.brz", V(0.64, 0.0), PackedVector2Array([V(0.0, -0.17), V(0.07, -0.16), V(0.075, -0.145), V(0.02, -0.14), V(0.024, -0.09), V(0.0, -0.09)]), 12)
	k.lathe_at("n.wax", V(0.64, 0.0), PackedVector2Array([V(0.017, -0.10), V(0.016, 0.06), V(0.0, 0.066)]), 9)
	k.pop()
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.16), W(26.9, 0.0, 81.55)))      # a wheel
	k.push(k.at(W(0, 0.62, 0)))
	for j in 12:
		k.push(Transform3D(Basis(Vector3.BACK, TAU * j / 12.0), Vector3.ZERO))
		k.bx("n.beam", 0.08, -0.024, -0.022, 0.54, 0.024, 0.022, 0.004, "ew")
		k.pop()
	for j in 24:
		k.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 24.0), Vector3.ZERO))
		k.bx("n.beam", 0.53, -0.080, -0.035, 0.605, 0.080, 0.035, 0.004, "tb")
		k.bx("n.iron", 0.603, -0.081, -0.036, 0.618, 0.081, 0.036, 0.0, "tb")
		k.pop()
	k.lathe_z("n.beam", W(0, 0, -0.10), 0.095, 0.20, 16, true)
	k.pop()
	k.pop()
	k.sol_box(26.3, 0.0, 81.2, 27.5, 1.25, 82.0)
	k.bx("n.beam", 22.4, 0.52, 81.55, 25.6, 0.57, 81.98, 0.008, "s")      # a shelf for what is small
	for x: float in [22.6, 24.0, 25.4]:
		k.bx("n.tar", x - 0.04, 0.0, 81.6, x + 0.04, 0.52, 81.95, 0.005, "tb")
	k.sol_box(22.4, 0.0, 81.5, 25.6, 0.57, 82.0)
	k.push(k.at(W(22.85, 0.572, 81.86), PI + 0.2))
	P.shoe(k, 0, "l.crimson")
	k.pop()
	k.put(R.saddle(k, 1), k.at(W(23.7, 0.60, 81.76), PI * 0.5))
	k.push(k.at(W(24.7, 0.57, 81.78), PI))      # a sixth of a bell: a slice of bronze
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0) + V(0.30, 0.0), V(0.31, 0.02), V(0.28, 0.10), V(0.25, 0.22), V(0.24, 0.40), V(0.20, 0.50), V(0.09, 0.56)]), 8, 1.05, 2.10)
	k.lathe("n.brz", PackedVector2Array([V(0.27, 0.0), V(0.25, 0.10), V(0.22, 0.22), V(0.21, 0.40), V(0.17, 0.48), V(0.07, 0.54)]), 8, 1.05, 2.10, true)
	k.pop()
	k.push(k.at(W(24.6, 0, 78.4)))      # what was agreed for the mule: its rug and its bell
	k.put(R.saddle(k, 0), k.at(W(0.0, 0.62, 0.0)))
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.tube("n.pale", PackedVector3Array([W(s * 0.05, 0.66, e * 0.30), W(s * 0.28, 0.0, e * 0.36)]), 0.022, 6, true)
	k.sol_box(-0.3, 0.0, -0.4, 0.3, 0.8, 0.4)
	k.pop()


# ================================================================== the forge
static func forge(z: Node3D, k: Kit, m: Object, host: Node) -> void:
	const X0 := -28.0
	const X1 := -6.0
	const Z0 := 62.0
	const Z1 := 82.0
	const H := 5.6
	var c := V(-17.0, 71.0)
	k.flat("n.cinder", rect(X0, Z0, X1, Z1), 0.0)
	var worn := PackedVector2Array()      # (round the fire the ground is flagged, as far as sparks go, and where one walks from the door)
	for j in 24:
		worn.append(c + V(cos(TAU * j / 24.0), sin(TAU * j / 24.0)) * (4.35 + 0.35 * h1(j, 93)))
	k.flat("n.flag", worn, 0.004)
	k.flat("n.flag", rect(-18.8, 82.0, -15.2, 83.65), 0.0)
	k.sol_floor(rect(X0, Z0, X1, Z1), 0.0)
	k.sol_floor(rect(-18.8, 82.0, -15.2, 84.0), 0.0)
	k.wall("wall.soot", V(X0, Z0), V(X1, Z0), 0.8, 0.0, H, [], {"at": c})
	k.wall("n.stone", V(X0, Z1), V(X1, Z1), 1.65, 0.0, H, [{"s": 11.0, "w": 3.6, "h": 4.2, "nosill": true}], {"at": c, "revkey": "n.cut"})
	k.wall("n.stone", V(X0, Z0), V(X0, Z1), 0.8, 0.0, H, [], {"at": c})
	# across the hall a wall on three arches: before it the fire, behind it the coal, and what is only fetched. (Whoever is not wanted at the fire stands behind it and is not there)
	var arches := [[65.1, 3.4, 1.90, 1.55], [70.9, 5.0, 1.90, 2.10], [76.7, 3.4, 1.90, 1.55]]
	var ops: Array = []
	for a: Array in arches:
		ops.append({"s": float(a[0]) - Z0, "w": float(a[1]) + 2.0 * Vous.MORE, "h": float(a[2]) + float(a[3]) + Vous.MORE, "nosill": true, "head": "lancet", "rise": float(a[3]) + Vous.MORE, "n": 16, "even": true})
	k.wall("n.stone", V(-22.0, Z0), V(-22.0, Z1), 0.6, 0.0, H, ops, {"at": c, "back": true, "revkey": "n.cut"})
	for j in 3:
		var a: Array = arches[j]
		k.push(k.at(W(-22.0, 0.0, a[0]), PI * 0.5))
		Vous.ring(k, "n.cut", a[1], a[2], a[3], {"n": [11, 13, 11][j], "t": 0.40, "z0": -0.66, "z1": 0.06, "back": true, "key": 0.07, "imposts": "n.bas.b", "seed": 30 + j})
		Vous.jambs(k, "n.cut", a[1], a[2], -0.616, 0.016)
		k.pop()
	k.tube("n.iron", PackedVector3Array([W(-22.58, 2.62, 67.6), W(-22.84, 2.66, 67.6), W(-23.06, 2.58, 67.6)]), 0.012, 6, true)      # (and a light on their dark side, for the coal)
	k.put(_saucer(k), k.at(W(-23.06, 2.58, 67.6)))
	k.put(O.flame(k, 0.020, 0.062), k.at(W(-23.06, 2.58 - 0.375, 67.6)))
	z.call("omni", W(-23.14, 2.28, 67.6), WARM, 1.5, 6.5, {"fog": 0.25, "spec": 0.10, "att": 1.0, "nogi": true})
	k.wall("wall.soot", V(X1, Z0), V(X1, Z1), 0.8, 0.0, H, [], {"at": c})
	# four posts round the fire, and over it a way out for the smoke
	const S := 3.5
	const F := 1.9
	var hole := PackedVector2Array([c + V(-F, -F), c + V(F, -F), c + V(F, F), c + V(-F, F)])
	k.band("n.plank", rect(X0, Z0, X1, Z1), hole, H, false)
	for s in 4:
		var a := hole[s]
		var b := hole[(s + 1) % 4]
		var d := (b - a).normalized()
		var nn := Vector3(-d.y, 0, d.x) if V(-d.y, d.x).dot(c - (a + b) * 0.5) > 0.0 else Vector3(d.y, 0, -d.x)
		k.quad("n.tar", W(a.x, H, a.y), W(b.x, H, b.y), W(b.x, 6.12, b.y), W(a.x, 6.12, a.y), nn)
	# over it the upper court's grating (bn_court_up.gd draws it for whoever is up there: nine bars, and somebody's boots), and what there is of a sky behind that
	const G := 0.70
	k.band("n.lac", rect(c.x - F, c.y - F, c.x + F, c.y + F), rect(c.x - G, c.y - G, c.x + G, c.y + G), 6.00, false)
	for s in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), W(c.x, 0, c.y)))
		k.quad("n.cinder", W(-G, 6.00, -G), W(G, 6.00, -G), W(G, 6.13, -G), W(-G, 6.13, -G), Vector3.BACK)
		k.pop()
	k.panel("p.gut", W(c.x - G, 6.13, c.y - G), W(c.x + G, 6.13, c.y - G), W(c.x + G, 6.13, c.y + G), W(c.x - G, 6.13, c.y + G), Vector3.DOWN)
	for j in 9:
		k.bx("n.iron", c.x - 0.617 + 0.15 * j, 6.03, c.y - G, c.x - 0.583 + 0.15 * j, 6.08, c.y + G, 0.0, "ns")
	for s: float in [-0.30, 0.30]:
		k.bx("n.iron", c.x - G, 5.995, c.y + s - 0.022, c.x + G, 6.03, c.y + s + 0.022, 0.0, "ew")
	k.put(P.pair(k, 1), k.at(W(c.x + 0.05, 6.082, c.y + 0.02), 0.16))
	for q: Array in [["night", MOONLIGHT, 2.4], ["day", Color(0.80, 0.88, 1.0), 5.0]]:      # (it comes down past the bell with the smoke in it)
		z.call("lit", z.call("spot", W(c.x, 5.94, c.y), W(c.x, 0.0, c.y), q[1], q[2], 7.5, 46.0, {"fog": 0.6, "spec": 0.2, "att": 0.7, "edge": 0.5}), q[0])
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := c + V(sx, sz) * S
			k.sb("n.tar", p.x - 0.19, 0.30, p.y - 0.19, p.x + 0.19, H - 0.34, p.y + 0.19, 0.03, "tb")
			k.sb("n.bas", p.x - 0.32, 0.0, p.y - 0.32, p.x + 0.32, 0.30, p.y + 0.32, 0.03, "b")
			for q: Array in [[sx, 0.0], [0.0, sz]]:      # (a brace each way, inward)
				var e := V(-float(q[0]), -float(q[1]))
				k.tube("n.tar", PackedVector3Array([W(p.x + e.x * 0.12, H - 1.45, p.y + e.y * 0.12), W(p.x + e.x * 1.05, H - 0.42, p.y + e.y * 1.05)]), 0.075, 4)
	for s: float in [-1.0, 1.0]:
		k.bx("n.tar", X0, H - 0.40, c.y + s * S - 0.17, X1, H, c.y + s * S + 0.17, 0.02, "tew")
		k.bx("n.tar", c.x + s * S - 0.17, H - 0.38, Z0, c.x + s * S + 0.17, H - 0.002, Z1, 0.02, "tns")
	for j in 7:
		var x := X0 + 1.4 + 1.55 * j + (4.4 if j > 3 else 0.0)
		if absf(x - c.x) > 3.8:
			k.bx("n.tar", x - 0.09, H - 0.24, Z0, x + 0.09, H, Z1, 0.012, "tns")
	_by_the_door(z, k, W(c.x - S, 0.0, c.y + S + 0.19))
	_casting(z, k, host)
	_hearth(z, k, host, c)
	_benches(z, k, m, host, c)
	z.call("probe", W(c.x, 2.8, 72.0), W(22.4, 5.8, 20.4), {"off": W(0, -0.8, 4.5), "k": 0.7})


## on the post nearest the door, on the side one comes from (p: the middle of that face, on the floor): a light, two aprons, and the long hammers at its foot
static func _by_the_door(z: Node3D, k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.tube("n.iron", PackedVector3Array([W(0.0, 2.44, -0.02), W(0.0, 2.60, 0.10), W(0.0, 2.62, 0.26), W(0.0, 2.585, 0.34)]), 0.011, 6, true)
	k.put(_saucer(k), k.at(W(0.0, 2.58, 0.34)))
	k.put(O.flame(k, 0.020, 0.062), k.at(W(0.0, 2.58 - 0.375, 0.34)))
	k.put(Beds.hung(k, "n.hide", false), k.at(W(-0.075, 1.78, 0.004), 0.05))
	k.put(Beds.hung(k, "n.hide", false), k.at(W(0.085, 1.70, 0.045), -0.09))
	for q: Array in [[-0.245, 0.50, -0.07, 0.10], [0.235, 0.52, 0.10, -0.16], [0.305, 0.47, 0.17, 0.32]]:      # (each stands on its head: x, z of the head, x of the grip, how it is turned)
		var foot := W(q[0], 0.075, q[1])
		var grip := W(float(q[0]) + float(q[2]) * 0.35, 0.96, 0.165)
		k.tube("n.pale", PackedVector3Array([foot, foot.lerp(grip, 0.5) + W(0.004, 0.0, 0.006), grip]), [0.019, 0.017, 0.020], 8, true)
		k.push(k.at(foot, q[3]) * Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3.ZERO))
		k.bx("n.iron", -0.092, -0.040, -0.040, 0.092, 0.040, 0.040, 0.010)
		k.pop()
	k.sol_box(-0.36, 0.0, 0.0, 0.42, 0.98, 0.56)
	k.pop()
	z.call("omni", p + W(0.05, 2.24, 0.46), WARM, 1.15, 4.8, {"fog": 0.2, "spec": 0.12, "att": 1.0, "nogi": true})


## THE DARK END, behind the third arch: where he casts. He has the hood over his head all day, and when the hammer is good it rings; so he has wanted to make one.
## Eight stand along the wall on two beams, each with its crack in another place and its number before it in chalk, and there is room for one more. That one is still in its clay
const PIT := Vector2(-24.95, 78.5)
static func _casting(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(PIT.x, 0.0, PIT.y)))
	for j in 18:      # a ring of stones, no higher than one steps over, and sand in it
		k.push(Kit.radial(TAU * j / 18.0, 0.0, 1.03))
		k.bx("n.cut", -0.115, 0.0, -0.156, 0.115 + 0.02 * h1(j, 131), 0.112 + 0.022 * h1(j, 132), 0.156, 0.014, "b")
		k.pop()
	k.lathe("n.earth", PackedVector2Array([V(1.10, 0.030), V(0.90, 0.075), V(0.62, 0.105), V(0.0, 0.105)]), 28)
	var cope := PackedVector2Array([V(0.600, 0.09), V(0.615, 0.17), V(0.575, 0.34), V(0.535, 0.62), V(0.505, 0.90), V(0.455, 1.14), V(0.330, 1.30), V(0.150, 1.36), V(0.125, 1.46), V(0.165, 1.56), V(0.148, 1.565), V(0.085, 1.45), V(0.0, 1.44)])
	k.lathe("clay.map", cope, 30)
	for q: Array in [[0.25, 0.601], [0.62, 0.541], [1.00, 0.490]]:      # hoops, and five straps under them
		var ring := PackedVector3Array()
		for i in 31:
			ring.append(W(cos(TAU * i / 30.0) * float(q[1]), q[0], sin(TAU * i / 30.0) * float(q[1])))
		k.tube("n.iron", ring, 0.012, 5)
	for s in 5:
		var a := TAU * s / 5.0 + 0.3
		var strap := PackedVector3Array()
		for i in range(1, 7):
			strap.append(W(cos(a) * (cope[i].x + 0.005), cope[i].y, sin(a) * (cope[i].x + 0.005)))
		k.tube("n.iron", strap, 0.010, 4, true)
	k.sol_cyl(W(0, 0, 0), 1.14, 0.12)
	k.sol_cyl(W(0, 0, 0), 0.60, 1.50)
	# three poles, a wheel, and the chain that it was to have been drawn out by
	for s in 3:      # (none of them between the mould and the arch one sees it through)
		var a := PI / 6.0 + TAU * s / 3.0
		k.tube("n.tar", PackedVector3Array([W(cos(a) * 1.50, 0.0, sin(a) * 1.50), W(-cos(a) * 0.12, 4.20, -sin(a) * 0.12)]), [0.075, 0.055], 7, true)
		k.sol_cyl(W(cos(a) * 1.46, 0, sin(a) * 1.46), 0.10, 2.2)
	for i in 5:
		var lash := PackedVector3Array()
		for q in 13:
			lash.append(W(cos(TAU * q / 12.0) * 0.135, 3.86 + 0.026 * i, sin(TAU * q / 12.0) * 0.135))
		k.tube("n.rope", lash, 0.014, 5)
	k.tube("n.iron", PackedVector3Array([W(0, 3.90, 0), W(0, 3.66, 0)]), 0.014, 6)
	k.lathe_z("n.iron2", W(0.0, 3.60, -0.035), 0.105, 0.07, 20, true)
	_chain(k, W(-0.105, 3.60, 0), W(0.0, 2.30, 0), 0.020)
	for s: float in [-1.0, 1.0]:
		_chain(k, W(0.0, 2.30, 0), W(s * 0.31, 1.305, 0), 0.014)
	var a0 := PI / 6.0      # (and the other end made fast to the pole by the wall)
	var hold := W(lerpf(cos(a0) * 1.50, -cos(a0) * 0.12, 0.30), 1.26, lerpf(sin(a0) * 1.50, -sin(a0) * 0.12, 0.30)) + W(cos(a0), 0, sin(a0)) * 0.07
	_chain(k, W(0.105, 3.60, 0), hold, 0.016)
	k.pop()
	# the eight
	for x: float in [-27.78, -27.32]:
		k.bx("n.tar", x - 0.07, 0.0, 75.30, x + 0.07, 0.12, 81.30, 0.012, "b")
	k.sol_box(-27.90, 0.0, 75.28, -27.24, 0.72, 81.32)
	for j in 8:
		var zz := 75.72 + 0.66 * j
		var s := 0.90 + 0.22 * h1(j, 134)
		k.put(_cracked(k, j % 2), Transform3D(Basis(Vector3.UP, 1.5 * (h1(j, 133) - 0.5)).scaled(Vector3.ONE * s), W(-27.55, 0.12, zz)))
		for i in j + 1:
			var zi := zz + 0.052 * (i - j * 0.5)
			_chalk(k, V(-27.17, zi), V(-27.03, zi + 0.006), 0.016, 1400 + 10 * j + i)
	Beds.hood(k, k.at(W(-24.2, 5.36, 79.8)), 1.6, 0.30)
	z.call("spot", W(-24.2, 3.52, 79.8), W(-26.7, 0.4, 78.1), WARM, 5.6, 7.0, 62.0, {"fog": 0.25, "spec": 0.15, "att": 0.9, "edge": 0.6, "shadow": true})
	z.call("omni", W(-24.2, 3.30, 79.8), WARM, 1.5, 6.0, {"fog": 0.1, "spec": 0.05, "att": 1.0, "nogi": true})      # (what the hood lets by to the sides)
	# in the corner what the other eight were taken out of
	for j in 13:
		var a := TAU * h1(j, 141)
		var r := 0.62 * sqrt(h1(j, 142))
		var lay := Basis(Vector3.UP, TAU * h1(j, 143)) * Basis(Vector3.BACK, PI * 0.5 + 0.5 * (h1(j, 144) - 0.5))      # (hollow side down, more or less)
		k.put(_shard(k, j % 3), Transform3D(lay, W(-23.55 + cos(a) * r, 0.02 + 0.30 * (1.0 - r / 0.62) + 0.04 * h1(j, 145), 81.10 + sin(a) * r * 0.8)))
	k.sol_cyl(W(-23.55, 0.0, 81.15), 0.72, 0.42)
	var st := {"n": 0}
	z.call("use", W(PIT.x, 1.05, PIT.y), "Knock on it", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		host.call("sound", "slab", z.transform * W(PIT.x, 1.0, PIT.y), 0.5)
		host.call("toast", "The ninth", "It was poured in the spring of the year in which I came, and has been cold since the summer of it. One need only take the clay off. He walks round it. *He says it is still too warm,* says the striker." if int(st["n"]) == 1
			else "Something in it answers, very low. It may have been the chain.", 8.0)
		return true, {"kind": "use", "id": "mould", "reach": 1.9, "name": "The ninth", "sub": "It is still in its clay", "box": [PIT.x - 0.66, 0.12, PIT.y - 0.66, PIT.x + 0.66, 1.60, PIT.y + 0.66]})


## a piece of a mould (part): burnt clay, a hand thick, its hollow toward -x, its middle at the origin
static func _shard(k: Kit, kind: int) -> String:
	var nm := "shard%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var h: float = [0.46, 0.34, 0.40][kind]
	var w: float = [0.62, 0.86, 0.48][kind]      # (half of how much of the round it is)
	p.push(Transform3D(Basis.IDENTITY, W(-0.50, -h * 0.5, 0)))
	p.lathe("clay.map", PackedVector2Array([V(0.565, 0.0), V(0.548, h * 0.45), V(0.505, h)]), 12, -w, w)
	p.lathe("clay.dark", PackedVector2Array([V(0.505, 0.0), V(0.490, h * 0.5), V(0.450, h)]), 12, -w, w, true)
	for e: Array in [[0.0, 0.565, 0.505, -1.0], [h, 0.505, 0.450, 1.0]]:      # its broken edges
		for i in 12:
			var a := lerpf(-w, w, i / 12.0)
			var b := lerpf(-w, w, (i + 1) / 12.0)
			p.face("clay.map", PackedVector3Array([W(cos(a) * e[1], e[0], sin(a) * e[1]), W(cos(b) * e[1], e[0], sin(b) * e[1]), W(cos(b) * e[2], e[0], sin(b) * e[2]), W(cos(a) * e[2], e[0], sin(a) * e[2])]), W(0, e[3], 0))
	for s: float in [-1.0, 1.0]:
		p.face("clay.map", PackedVector3Array([W(cos(w) * 0.505, 0.0, s * sin(w) * 0.505), W(cos(w) * 0.565, 0.0, s * sin(w) * 0.565), W(cos(w) * 0.505, h, s * sin(w) * 0.505), W(cos(w) * 0.450, h, s * sin(w) * 0.450)]), W(-sin(w), 0, s * cos(w)))
	p.pop()
	return nm


## a bell that has a crack in it (part), half a metre high, on its lip, the crack toward +x; two of them
static func _cracked(k: Kit, kind: int) -> String:
	var nm := "cracked%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var prof := PackedVector2Array([V(0.255, 0.0), V(0.276, 0.004), V(0.283, 0.018), V(0.252, 0.075), V(0.218, 0.165), V(0.200, 0.290), V(0.183, 0.385), V(0.122, 0.440), V(0.0, 0.452)])
	p.lathe("bell.old", prof, 28)
	for q: Array in [[0.092, 0.2480], [0.108, 0.2420], [0.330, 0.1950], [0.346, 0.1920]]:
		var ring := PackedVector3Array()
		for i in 25:
			ring.append(W(cos(TAU * i / 24.0) * float(q[1]), q[0], sin(TAU * i / 24.0) * float(q[1])))
		p.tube("bell.old", ring, 0.0045, 4)
	for s: float in [-1.0, 1.0]:      # its crown: two ears
		p.tube("bell.old", Kit.bend(PackedVector3Array([W(0.0, 0.440, s * 0.085), W(0.0, 0.555, s * 0.072), W(0.0, 0.555, s * 0.012), W(0.0, 0.446, s * 0.012)]), 0.026, 5), 0.013, 7)
	var way: Array = [[0.000, 0.00], [0.070, 0.07], [0.125, -0.02], [0.200, 0.08], [0.270, 0.03], [0.335, 0.10], [0.395, 0.06]] if kind == 0 else [[0.000, 0.00], [0.055, -0.08], [0.110, 0.01], [0.165, -0.05], [0.225, 0.05]]
	var pts := PackedVector3Array()
	var wide: Array = []
	for i in way.size():
		var y := float(way[i][0])
		var r := 0.283
		for e in range(2, prof.size()):
			if y <= prof[e].y or e == prof.size() - 1:
				r = lerpf(prof[e - 1].x, prof[e].x, clampf((y - prof[e - 1].y) / maxf(prof[e].y - prof[e - 1].y, 0.001), 0.0, 1.0))
				break
		pts.append(W(cos(float(way[i][1])) * r, y, sin(float(way[i][1])) * r))
		wide.append(lerpf(0.0065, 0.0015, float(i) / (way.size() - 1)))
	p.tube("obs", pts, wide, 4, true)
	return nm


static func _hearth(z: Node3D, k: Kit, host: Node, c: Vector2) -> void:
	const R0 := 1.42
	var oct := PackedVector2Array()
	for j in 8:
		oct.append(c + V(cos(TAU * (j + 0.5) / 8.0), sin(TAU * (j + 0.5) / 8.0)) * R0)
	k.prism("n.bas", oct, 0.0, 0.66, {"top": false})
	var lip := PackedVector2Array()
	var inn := PackedVector2Array()
	for p in oct:
		lip.append(c + (p - c) * 1.05)
		inn.append(c + (p - c) * 0.80)
	k.prism("n.iron", lip, 0.66, 0.74, {"bot": true, "top": false})
	k.band("n.iron", lip, inn, 0.74)
	k.sol_cyl(W(c.x, 0, c.y), R0 * 1.02, 0.74)
	k.push(k.at(W(c.x, 0, c.y)))
	k.lathe("n.cinder", PackedVector2Array([V(1.20, 0.70), V(0.85, 0.80), V(0.62, 0.84)]), 20)
	k.lathe("g.ember", PackedVector2Array([V(0.70, 0.80), V(0.42, 0.90), V(0.18, 0.95), V(0.0, 0.95)]), 16)
	for q: Array in [[0.0, 0.0, 1.3], [0.32, 0.14, 0.95], [-0.30, 0.20, 1.05], [0.10, -0.34, 0.9], [-0.22, -0.28, 0.8]]:
		k.put(O.flame(k, 0.22, 0.70, "flame.b"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2])), W(q[0], 0.86, q[1])))
	# the hood: a temple's bell, mouth down as it always hung, a man's height across and a half; it has been struck from the inside with a hammer, to see
	k.push(k.at(W(0, 2.22, 0)))
	k.lathe("bell.old", PackedVector2Array([V(1.300, 0.0), V(1.312, 0.05), V(1.290, 0.12), V(1.225, 0.24), V(1.160, 0.42), V(1.120, 0.60), V(1.092, 0.62), V(1.092, 0.66), V(1.118, 0.68), V(1.080, 1.02), V(1.050, 1.32), V(1.028, 1.34), V(1.028, 1.38), V(1.045, 1.40), V(1.000, 1.66), V(0.900, 1.86), V(0.700, 2.00), V(0.420, 2.08), V(0.30, 2.09), V(0.30, 2.09)]), 64)
	k.lathe("wall.soot", PackedVector2Array([V(1.220, 0.0), V(1.215, 0.12), V(1.120, 0.40), V(1.050, 0.75), V(0.980, 1.35), V(0.900, 1.72), V(0.640, 1.90), V(0.30, 1.96)]), 48, 0.0, TAU, true)
	k.lathe("bell.old", PackedVector2Array([V(1.220, 0.0), V(1.300, 0.0)]), 64)
	for j in 32:
		var a := TAU * j / 32.0
		k.put(O.boss(k, 0.040), Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.10), W(sin(a) * 1.066, 1.16, cos(a) * 1.066)))
		if j % 4 == 0:      # its lotus, once a door for the sound
			k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.10), W(sin(a) * 1.098, 0.85, cos(a) * 1.098)))
			k.lathe_z("bell.old", W(0, 0, 0.014), 0.105, 0.022, 20)
			for q in 8:
				k.lathe_z("bell.old", W(cos(TAU * q / 8.0) * 0.072, sin(TAU * q / 8.0) * 0.072, 0.024), 0.020, 0.014, 8)
			k.pop()
	k.pop()
	k.lathe("n.iron", PackedVector2Array([V(0.30, 4.28), V(0.30, 5.0), V(0.34, 5.02), V(0.34, 5.10), V(0.30, 5.12), V(0.30, 6.70)]), 20)      # its smoke goes up through where it hung
	for s: float in [-1.0, 1.0]:
		k.bx("n.tar", -3.5, 5.20, s * 0.62 - 0.13, 3.5, 5.46, s * 0.62 + 0.13, 0.02)
		for t: float in [-1.0, 1.0]:
			_chain(k, W(t * 0.72, 4.18, s * 0.50), W(t * 0.72, 5.24, s * 0.60), 0.034)
			k.tube("n.iron", PackedVector3Array([W(t * 0.72, 5.2, s * 0.60), W(t * 0.72, 5.48, s * 0.60)]), 0.028, 6, true)
	k.pop()
	k.sol_cyl(W(c.x, 2.22, c.y), 1.3, 2.0)
	var fire: OmniLight3D = z.call("omni", W(c.x, 1.45, c.y), FIRE, 13.0, 19.0, {"fog": 0.22, "spec": 0.3, "shadow": true, "cube": true, "att": 1.0, "size": 0.10, "casts": 0xFFFFF})
	var glow: OmniLight3D = z.call("omni", W(c.x, 2.62, c.y), Color(1.0, 0.56, 0.28), 3.0, 3.0, {"fog": 0.0, "spec": 0.1})
	# (the bell keeps the fire from seven metres of ceiling, and that was a hole. But round the pipe its crown does not close, and a little of the fire climbs out there, onto the
	# two beams that carry it and the boards round the grating)
	const CROWN := 5.0
	var crown: SpotLight3D = z.call("spot", W(c.x, 4.15, c.y), W(c.x, 5.6, c.y), FIRE, CROWN, 9.0, 82.0, {"fog": 0.0, "spec": 0.05, "att": 0.6, "edge": 0.5, "nogi": true, "name": "BellCrown"})
	# (the great door's leaves are the court's, and the fire does not reach them; let into the court, its shadow would be drawn anew for everybody who walks there: so its light on them is a lamp of its own, for them alone)
	var on_door: OmniLight3D = z.call("lights_too", z.call("omni", W(c.x, 1.9, 79.9), FIRE, 6.0, 5.0, {"fog": 0.0, "spec": 0.0, "att": 1.0, "nogi": true}), ["court"])
	on_door.light_cull_mask &= ~int(z.call("layers"))
	var up := {"e": 0.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		up["e"] = maxf(0.0, float(up["e"]) - dt * 0.30)
		var t := Time.get_ticks_msec() * 0.001
		var flick := 1.0 + 0.05 * sin(t * 9.0) + 0.04 * sin(t * 13.7 + 1.0) + 0.03 * sin(t * 23.0)
		fire.light_energy = 13.0 * flick * (1.0 + 0.85 * float(up["e"]))
		glow.light_energy = 3.0 * flick * (1.0 + 0.9 * float(up["e"]))
		crown.light_energy = CROWN * flick * (1.0 + 0.9 * float(up["e"])))
	# the bellows: two boards, a hide, a pole to pull
	var b := W(c.x - 2.95, 0.0, c.y + 0.0)
	k.push(k.at(b))
	for s: float in [-1.0, 1.0]:
		k.bx("n.tar", -0.75, 0.0, s * 0.62 - 0.05, -0.65, 1.0, s * 0.62 + 0.05, 0.008, "b")
		k.bx("n.tar", 0.55, 0.0, s * 0.42 - 0.05, 0.65, 0.86, s * 0.42 + 0.05, 0.008, "b")
	k.bx("n.tar", -0.80, 0.62, -0.70, -0.60, 0.70, 0.70, 0.01)
	k.bx("n.tar", 0.50, 0.62, -0.50, 0.70, 0.70, 0.50, 0.01)
	k.tube("n.iron", PackedVector3Array([W(0.92, 0.80, 0), W(1.75, 0.80, 0)]), [0.09, 0.045], 10, true)
	k.sol_box(-0.95, 0.0, -0.72, 0.95, 1.25, 0.72)
	k.tube("n.tar", PackedVector3Array([W(-0.2, 3.05, 1.75), W(-0.2, 2.85, -1.1)]), 0.05, 7, true)
	k.pop()
	var pear := func(t: float) -> float: return 0.60 * pow(sin(clampf(t, 0.0, 1.0) * 2.35 + 0.15), 0.75) if t < 1.0 else 0.07
	var hide := func(open: float) -> Array:
		var rr: Array = []
		for r in 9:
			var v := r / 8.0
			var row := PackedVector3Array()
			for q in 41:
				var a := q / 40.0 * 2.0 - 1.0
				var t := 1.0 - absf(a)
				var w: float = pear.call(1.0 - t * 0.985)
				var fold := 0.045 * absf(sin(v * PI * 4.0)) * (1.0 if v > 0.01 and v < 0.99 else 0.0)
				var x := lerpf(0.92, -0.92, t)
				var lift := open * (0.92 - x) / 1.84
				row.append(W(x - fold * t, 0.72 + v * (0.10 + lift), signf(a) * (w - fold)))
			rr.append(row)
		return rr
	var q2 := Kit.new()
	q2.sheet("n.hide", hide.call(0.42), false, 1.0, true)
	var low: Node3D = z.call("mover", "BellowsHide", q2, Transform3D(Basis.IDENTITY, b))
	var bd := Kit.new()
	var plan := PackedVector2Array()
	for q in 21:
		var t := q / 20.0
		plan.append(V(lerpf(-0.94, 0.94, t), pear.call(t) + 0.03))
	for q in 21:
		var t := 1.0 - q / 20.0
		plan.append(V(lerpf(-0.94, 0.94, t), -float(pear.call(t)) - 0.03))
	bd.prism("n.beam", plan, 0.0, 0.05, {"bot": true})
	bd.bx("n.iron", -0.90, 0.05, -0.06, 0.4, 0.062, 0.06, 0.003, "b")
	bd.lathe_at("n.iron", V(-0.25, 0.0), PackedVector2Array([V(0.13, 0.055), V(0.13, 0.10), V(0.13, 0.10), V(0.0, 0.10)]), 12)
	k.push(k.at(b))
	k.prism("n.beam", plan, 0.67, 0.72, {"bot": true})
	k.pop()
	var board: Node3D = z.call("mover", "BellowsBoard", bd, Transform3D(Basis(Vector3.BACK, -0.22), b + W(0, 0.72 + 0.31, 0)))
	var st := {"t": 9.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 3.0:
			return
		st["t"] = float(st["t"]) + dt
		var o := 0.5 + 0.5 * cos(minf(3.0, float(st["t"])) / 3.0 * TAU * 2.0)
		low.transform = Transform3D(Basis.IDENTITY.scaled(W(1, lerpf(0.55, 1.0, o), 1)), b + W(0, 0.72 * (1.0 - lerpf(0.55, 1.0, o)), 0))
		board.transform = Transform3D(Basis(Vector3.BACK, -0.22 * lerpf(0.45, 1.0, o)), b + W(0, 0.72 + lerpf(0.17, 0.31, o), 0)))
	z.call("use", b + W(-0.2, 1.3, 1.05), "Work the bellows", func(_c: Dictionary) -> bool:
		st["t"] = 0.0
		up["e"] = 1.0
		up["n"] = int(up["n"]) + 1
		host.call("sound", "wind", z.transform * b, 0.9)
		host.call("toast", "The bellows", ["The fire stands up, and the bell over it says one long low word.", "It hums as long as the fire draws. In the hall upstairs they tune to it.", "It is hotter. Nobody has asked one to stop."][mini(int(up["n"]) - 1, 2)], 5.0)
		return true, {"kind": "use", "reach": 2.0, "name": "The bellows", "sub": "One yak, two boards"})
	z.call("use", W(c.x, 1.9, c.y + 1.75), "Strike the hood", func(_c: Dictionary) -> bool:
		host.call("sound", "bell", z.transform * W(c.x, 3.0, c.y), 1.0)
		host.call("toast", "The hood", "It is still in tune. It takes a long time to stop, and the smith waits until it has, and then says: *Everybody does it once.*", 6.0)
		return true, {"kind": "use", "reach": 2.4, "name": "A bell over the fire", "sub": "It was a temple's. They say that it is warmer here", "box": [c.x - 1.3, 2.2, c.y - 1.3, c.x + 1.3, 4.3, c.y + 1.3]})


static func _anvil(k: Kit) -> String:
	if not k.has_part("anvil"):
		var p := k.part("anvil", 0.0)
		p.lathe("n.pale", PackedVector2Array([V(0.0, 0.0) + V(0.30, 0.0), V(0.29, 0.05), V(0.265, 0.30), V(0.27, 0.46), V(0.0, 0.465)]), 18)
		for y: float in [0.10, 0.38]:
			p.lathe("n.iron", PackedVector2Array([V(0.285, y), V(0.293, y + 0.005), V(0.288, y + 0.04), V(0.277, y + 0.045)]), 18)
		O.slab(p, "n.iron", PackedVector2Array([V(-0.17, 0.465), V(0.17, 0.465), V(0.12, 0.54), V(0.08, 0.60), V(0.12, 0.66), V(0.20, 0.70), V(0.20, 0.77), V(-0.20, 0.77), V(-0.20, 0.70), V(-0.12, 0.66), V(-0.08, 0.60), V(-0.12, 0.54)]), -0.065, 0.065)
		p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), W(0.20, 0.735, 0)))
		p.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0) + V(0.040, 0.0), V(0.038, 0.06), V(0.022, 0.20), V(0.006, 0.29), V(0.0, 0.295)]), 12)
		p.pop()
		p.bx("n.iron2", -0.20, 0.768, -0.064, 0.20, 0.774, 0.064, 0.002, "b")
	return "anvil"


static func _hammer(k: Kit) -> String:
	if not k.has_part("hammer"):
		var p := k.part("hammer", 14.0)
		p.tube("n.pale", PackedVector3Array([W(0, 0.0, 0), W(0.0, 0.02, 0.34)]), [0.013, 0.016], 7, true)
		p.bx("n.iron2", -0.070, -0.024, -0.028, 0.070, 0.024, 0.028, 0.008)
	return "hammer"


static func _benches(z: Node3D, k: Kit, m: Object, host: Node, c: Vector2) -> void:
	# three anvils, and what lies on them. The smith has the fire in his face, his own one step from it, and the water at his right hand
	for q: Array in [[-14.35, 72.1, 0.5], [-17.6, 68.15, 3.3], [-17.0, 73.85, 0.10]]:
		k.put(_anvil(k), k.at(W(q[0], 0, q[1]), q[2]))
		k.sol_cyl(W(q[0], 0, q[1]), 0.30, 0.77)
		k.put(_hammer(k), k.at(W(float(q[0]) + 0.02, 0.80, float(q[1]) + 0.02), float(q[2]) + 1.2))
	k.tube("n.iron2", PackedVector3Array([W(-17.44, 0.79, 73.76), W(-16.90, 0.79, 73.86)]), 0.012, 6, true)
	k.tube("g.ember", PackedVector3Array([W(-16.90, 0.79, 73.86), W(-16.68, 0.79, 73.90)]), [0.012, 0.004], 6, true)
	k.push(k.at(W(-17.6, 0.785, 68.15), 0.3))      # (on the third a plate, beaten hollow. It has no eyes yet)
	k.lathe("n.iron2", PackedVector2Array([V(0.150, 0.055), V(0.110, 0.020), V(0.050, 0.004), V(0.0, 0.0)]), 20, 0.0, TAU, true)
	k.lathe("n.iron", PackedVector2Array([V(0.0, -0.004), V(0.050, 0.0), V(0.110, 0.016), V(0.152, 0.053)]), 20)
	k.pop()
	# the water, and what goes into it
	k.push(k.at(W(-15.0, 0.0, 74.40)))
	k.tube("n.iron2", PackedVector3Array([W(0.42, 0.632, -0.10), W(0.55, 0.632, -0.74)]), 0.011, 6, true)
	k.tube("g.ember", PackedVector3Array([W(0.37, 0.632, 0.14), W(0.42, 0.632, -0.10)]), [0.005, 0.011], 6, true)
	k.put(_tongs(k), Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, -PI * 0.5), W(-0.52, 0.636, 0.30)))
	k.sb("n.bas", -0.95, 0.0, -0.36, 0.95, 0.62, -0.26, 0.012)
	k.sb("n.bas", -0.95, 0.0, 0.26, 0.95, 0.62, 0.36, 0.012)
	k.sb("n.bas", -0.95, 0.0, -0.26, -0.85, 0.62, 0.26, 0.012)
	k.sb("n.bas", 0.85, 0.0, -0.26, 0.95, 0.62, 0.26, 0.012)
	k.flat("obs", rect(-0.85, -0.26, 0.85, 0.26), 0.52)
	k.sol_box(-0.85, 0.0, -0.26, 0.85, 0.52, 0.26)
	k.pop()
	k.put(_tongs(k), Transform3D(Basis(Vector3.UP, 2.6) * Basis(Vector3.RIGHT, 0.20), W(-17.32, 0.70, 74.16)))      # (and one leans on the anvil's block)
	var steam: MeshInstance3D = P.steam(z, "Quench", W(-15.2, 0.52, 74.40), 0.7, 1.5, {})
	steam.visible = false
	var st := {"t": 0.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			steam.visible = float(st["t"]) > 0.0)
	z.call("use", W(-15.0, 0.75, 74.72), "Quench it", func(_c: Dictionary) -> bool:
		st["t"] = 4.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "steam", z.transform * W(-15.0, 0.5, 74.4), 0.9)
		host.call("toast", "The trough", "It goes in red and comes out black. That is the whole of what this house believes, says the smith, and it takes a second." if int(st["n"]) == 1 else "It was already cold. It hisses anyway.", 6.0)
		return true, {"kind": "use", "reach": 1.9, "name": "A trough", "sub": "Something on the edge is still red"})
	# the grindstone (the course's own: bn_dojo_rooms.gd)
	(load("res://black_ninth/bn_dojo_rooms.gd") as Script).call("_grindstone", z, k, W(-10.4, 0.0, 76.6))
	# caltrops on the west bench, in nine heaps; the ninth is of one
	k.push(k.at(W(-28.0, 0.0, 71.0), PI * 0.5))
	_bench(k, 6.4)
	for j in 9:
		var cx := -2.72 + 0.68 * j
		k.lathe_at("n.pale", V(cx, 0.40), PackedVector2Array([V(0.0, 0.88), V(0.26, 0.88), V(0.29, 0.925), V(0.275, 0.925), V(0.25, 0.895), V(0.0, 0.895)]), 20)
		for q in (15 if j < 8 else 1):
			var a := h1(j * 40 + q, 1) * TAU
			var r := 0.17 * sqrt(h1(j * 40 + q, 2)) if j < 8 else 0.0
			k.put(A.caltrop(k), Transform3D(Basis(Vector3.UP, a * 3.0) * Basis(Vector3.RIGHT, h1(j * 40 + q, 3) * 2.0), W(cx + cos(a) * r, 0.925 + 0.075 * (1.0 - r / 0.19) * h1(j * 40 + q, 4), 0.40 + sin(a) * r)))
	k.pop()
	# hooks on the east wall: eight and a nail
	k.push(k.at(W(-6.0, 0.0, 70.2), -PI * 0.5))
	k.bx("n.beam", -2.6, 1.98, 0.0, 2.6, 2.10, 0.04, 0.008, "n")
	for j in 9:
		var x := -2.24 + 0.56 * j
		k.tube("n.iron", PackedVector3Array([W(x, 2.04, 0.03), W(x, 2.07, 0.16)]), 0.010, 6, true)
		if j < 8:
			k.put(A.hook(k), k.at(W(x, 1.86, 0.10)))
	_bench(k, 5.2)
	for j in 40:      # sword nails: square, as long as a hand, in rows of eight, and each row has room for one more
		var r := j / 8
		var col := j % 8
		k.put(_nail(k), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.05 * (h1(j, 4) - 0.5)), W(-1.9 + 0.105 * col + 1.15 * (r % 3), 0.892, 0.30 + 0.24 * (r / 3))))
	k.pop()
	# the masks: iron, eight, in the order they are hammered; the ninth hook has a leather apron on it
	k.push(k.at(W(-17.0, 0.0, 62.0)))
	k.bx("n.beam", -4.4, 2.52, 0.0, 4.4, 2.64, 0.05, 0.010, "n")
	k.bx("n.beam", -4.4, 1.50, 0.0, 4.4, 1.60, 0.05, 0.010, "n")
	for j in 9:
		var x := -3.92 + 0.98 * j
		if j < 8:
			k.put(Masks.mask(k, m, Masks.NINE[j], 0.40, {"iron": true, "bare": j > 4, "lod": 2}), k.at(W(x, 2.08, 0.10)))
			if j == 3:      # (his ladle stands out into the room)
				k.sol_box(x - 0.12, 1.12, 0.45, x + 0.12, 1.45, 0.96)
		else:
			k.put(Beds.hung(k, "n.hide", false), k.at(W(x, 2.42, 0.05)))
	k.pop()
	_racks(k)
	Beds.hood(k, k.at(W(-9.2, 5.36, 67.75)), 1.5, 0.30)
	z.call("spot", W(-9.2, 3.62, 67.75), W(-9.2, 1.25, 66.1), WARM, 4.2, 6.5, 68.0, {"fog": 0.25, "spec": 0.15, "att": 0.9, "edge": 0.6})
	# coal, a barrow of it
	k.push(k.at(W(-25.9, 0.0, 64.0)))
	for q: Array in [[-1.6, -1.6, -1.5, 1.5], [1.5, -1.6, 1.6, 1.5], [-1.5, 1.4, 1.5, 1.5]]:
		k.sb("n.plank", q[0], 0.0, q[1], q[2], 0.80, q[3], 0.01, "b")
	var rows: Array = []
	for r in 13:
		var row := PackedVector3Array()
		for q in 17:
			var x := lerpf(-1.5, 1.5, q / 16.0)
			var zz := lerpf(-1.98, 1.40, r / 12.0)
			row.append(W(x, 0.28 + 0.75 * clampf((1.40 - zz) / 3.0, 0.0, 1.0) * (1.0 - 0.18 * absf(x)) + 0.05 * sin(x * 9.0 + zz * 5.0) * sin(zz * 11.0), zz))
		rows.append(row)
	k.sheet("n.cinder", rows, false, -1.0)
	k.sol_box(-1.5, 0.0, -2.0, 1.5, 0.85, 1.4)
	k.pop()
	# two lamps for whoever has to see what he does
	for q: Array in [[-26.6, 71.0, 1.6], [-7.6, 70.2, 1.6]]:
		Beds.hood(k, k.at(W(q[0], 5.36, q[1])), 1.6, 0.30)
		z.call("spot", W(q[0], 3.52, q[1]), W(float(q[0]) + (-0.6 if q[0] < -17.0 else 0.6), 0.8, q[1]), WARM, 5.4, 6.5, 66.0, {"fog": 0.25, "spec": 0.15, "att": 0.9, "edge": 0.6})
	Beds.hood(k, k.at(W(-17.0, 5.36, 64.1)), 1.5, 0.30)
	z.call("spot", W(-17.0, 3.62, 64.1), W(-17.0, 1.9, 62.0), Color(1.0, 0.85, 0.62), 5.0, 7.5, 68.0, {"fog": 0.2, "spec": 0.4, "att": 0.7, "edge": 0.5})


## a pair of tongs (part), hung from the origin by its jaws: 0.66 long, down
static func _tongs(k: Kit) -> String:
	if not k.has_part("tongs"):
		var p := k.part("tongs", 16.0)
		for s: float in [-1.0, 1.0]:
			p.tube("n.iron", PackedVector3Array([W(s * 0.006, 0.0, s * 0.004), W(s * 0.026, -0.05, s * 0.005), W(s * 0.004, -0.13, s * 0.006), W(-s * 0.020, -0.26, s * 0.005), W(-s * 0.034, -0.66, s * 0.003)]), [0.006, 0.007, 0.009, 0.007, 0.006], 6, true)
		p.lathe_z("n.iron2", W(0, -0.13, 0.016), 0.011, 0.010, 8)
	return "tongs"


static func _horseshoe(k: Kit) -> String:
	if not k.has_part("horseshoe"):
		var p := k.part("horseshoe", 14.0)
		var a := PackedVector3Array()
		for q in 13:
			var t := lerpf(-0.62, PI + 0.62, q / 12.0)
			a.append(W(cos(t) * 0.056, -0.062 + sin(t) * 0.066, 0.0))
		p.tube("n.iron", a, 0.0095, 5, true)
	return "horseshoe"


## WHAT HE WORKS WITH, across the other end of the hall: nine bays a forearm wide, open behind. Tongs, hammers, blades that are not yet blades, horseshoes, chisels,
## chain, heads for spears, what one casts in. In the ninth there is a nail in the back rail, and nothing on it
static func _racks(k: Kit) -> void:
	const B := 0.62
	k.push(k.at(W(-9.2, 0.0, 65.85)))
	for j in 10:
		var x := -2.79 + B * j
		k.bx("n.tar", x - 0.035, 0.0, -0.25, x + 0.035, 2.50, 0.25, 0.006, "b")
	for y: float in [0.10, 2.22]:
		k.bx("n.beam", -2.755, y, -0.23, 2.755, y + 0.055, 0.23, 0.005, "ew")
	k.bx("n.beam", -2.90, 2.50, -0.29, 2.90, 2.58, 0.29, 0.010)
	k.sol_box(-2.83, 0.0, -0.26, 2.83, 2.58, 0.26)
	for j in 9:
		var x := -2.48 + B * j
		k.push(k.at(W(x, 0, 0)))
		match j:
			0:
				for y: float in [2.02, 1.18]:
					k.bx("n.iron", -0.275, y, -0.012, 0.275, y + 0.024, 0.012, 0.0, "ew")
					for q in 5:
						k.put(_tongs(k), k.at(W(-0.21 + 0.105 * q, y + 0.03, 0.016), 0.4 * (h1(q, 101) - 0.5)))
			1:
				for r in 3:
					k.bx("n.beam", -0.275, 1.92 - 0.60 * r, -0.10, 0.275, 1.95 - 0.60 * r, 0.10, 0.004, "ew")
					for q in 3:
						k.put(_hammer(k), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2 * (h1(r * 3 + q, 102) - 0.5)) * Basis(Vector3.RIGHT, PI * 0.5), W(-0.18 + 0.18 * q, 1.975 - 0.60 * r, 0.115)))
			2:      # blanks, on end
				for q in 8:
					var lean := 0.06 * (h1(q, 103) - 0.5)
					k.push(Transform3D(Basis(Vector3.BACK, lean) * Basis(Vector3.RIGHT, -0.10), W(-0.22 + 0.063 * q, 0.155, 0.12)))
					k.bx("n.iron2", -0.021, 0.0, -0.0035, 0.021, 1.18 + 0.20 * h1(q, 104), 0.0035, 0.0025, "b")
					k.bx("n.iron", -0.009, 1.16, -0.003, 0.009, 1.50 + 0.05 * h1(q, 104), 0.003, 0.0, "b")
					k.pop()
				k.bx("n.beam", -0.275, 1.10, -0.05, 0.275, 1.14, -0.02, 0.003, "ew")
			3:
				for r in 5:
					k.tube("n.iron", PackedVector3Array([W(-0.275, 2.06 - 0.37 * r, 0.0), W(0.275, 2.06 - 0.37 * r, 0.0)]), 0.008, 5)
					for q in (9 if r < 4 else 5):
						k.put(_horseshoe(k), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.5 * (h1(r * 9 + q, 105) - 0.5)), W(-0.23 + 0.057 * q, 2.074 - 0.37 * r, 0.0)))
			4:
				for r in 3:
					k.bx("n.pale", -0.275, 1.78 - 0.56 * r, -0.13, 0.275, 1.83 - 0.56 * r, 0.13, 0.005, "ew")
					for q in 12:
						var t := h1(r * 12 + q, 106)
						k.tube("n.iron2", PackedVector3Array([W(-0.225 + 0.09 * (q % 6), 1.74 - 0.56 * r - 0.04 * t, -0.06 + 0.12 * (q / 6)), W(-0.225 + 0.09 * (q % 6), 1.95 - 0.56 * r + 0.08 * t, -0.06 + 0.12 * (q / 6))]), 0.007 + 0.004 * h1(q, 107), 6, true)
			5:
				for q in 3:
					var xx := -0.16 + 0.16 * q
					k.tube("n.iron", PackedVector3Array([W(xx - 0.05, 2.0, 0.02), W(xx - 0.05, 2.03, 0.08)]), 0.008, 5, true)
					_chain(k, W(xx - 0.05, 2.0, 0.05), W(xx - 0.02, 0.42 + 0.22 * q, 0.05), 0.026)
					_chain(k, W(xx - 0.02, 0.42 + 0.22 * q, 0.05), W(xx + 0.05, 2.0, 0.05), 0.026)
			6:
				for r in 4:
					k.bx("n.beam", -0.275, 0.56 + 0.44 * r, -0.21, 0.275, 0.59 + 0.44 * r, 0.21, 0.004, "ew")
					for q in 6:
						k.push(Transform3D(Basis(Vector3.RIGHT, -0.55), W(-0.205 + 0.082 * q, 0.60 + 0.44 * r, 0.05)))
						k.face("n.iron2", PackedVector3Array([W(-0.026, 0.09, 0.006), W(0.0, 0.0, 0.006), W(0.026, 0.09, 0.006), W(0.0, 0.29, 0.006)]), Vector3.BACK)
						k.face("n.iron2", PackedVector3Array([W(-0.026, 0.09, -0.004), W(0.0, 0.29, -0.004), W(0.026, 0.09, -0.004), W(0.0, 0.0, -0.004)]), Vector3.FORWARD)
						k.pop()
			7:
				for r in 3:
					k.bx("n.beam", -0.275, 0.72 + 0.56 * r, -0.22, 0.275, 0.76 + 0.56 * r, 0.22, 0.004, "ew")
				for q: Array in [[-0.13, 0.155, 0.21], [0.14, 0.155, 0.17], [-0.02, 0.76, 0.22], [-0.14, 1.32, 0.15], [0.13, 1.32, 0.19]]:
					k.bx("n.cut", float(q[0]) - 0.115, q[1], -0.15, float(q[0]) + 0.115, float(q[1]) + float(q[2]), 0.15, 0.012, "b")
				for q in 3:
					k.put(Beds.pot(k, 0.085, "n.bas.b"), k.at(W(-0.18 + 0.18 * q, 1.88, 0.03)))
			8:
				k.bx("n.beam", -0.275, 1.72, -0.16, 0.275, 1.80, -0.12, 0.004, "ew")
				k.tube("n.iron", PackedVector3Array([W(0.0, 1.76, -0.125), W(0.0, 1.775, -0.05)]), 0.006, 5, true)
		k.pop()
	k.pop()


static func _bench(k: Kit, w: float) -> void:
	k.bx("n.beam", -w * 0.5, 0.80, 0.0, w * 0.5, 0.88, 0.78, 0.012, "n")
	var n := int(w / 1.6) + 1
	for j in n:
		var x := lerpf(-w * 0.5 + 0.12, w * 0.5 - 0.12, float(j) / (n - 1))
		k.bx("n.tar", x - 0.06, 0.0, 0.60, x + 0.06, 0.80, 0.72, 0.008, "tb")
	k.bx("n.tar", -w * 0.5 + 0.1, 0.18, 0.62, w * 0.5 - 0.1, 0.26, 0.70, 0.006)
	k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, 0.88, 0.78)


static func _nail(k: Kit) -> String:
	if not k.has_part("swordnail"):
		var p := k.part("swordnail", 12.0)
		p.taper("n.iron2", rect(-0.006, -0.006, 0.006, 0.006), 0.012, rect(-0.0015, -0.0015, 0.0015, 0.0015), 0.17, {})
		p.bx("n.iron2", -0.016, 0.0, -0.016, 0.016, 0.014, 0.016, 0.004)
	return "swordnail"
