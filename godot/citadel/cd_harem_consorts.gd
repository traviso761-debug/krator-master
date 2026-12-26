extends RefCounted
## THE CONSORTS (2026-12-25, their second version). *The same room twice; the second is the photographic negative of the first.*
## What is dark in the one is pale in the other: walls of madder so deep that it is nearly black, and walls the colour of sea ice; a white bed in white muslin round a lamp, and
## a black one in black muslin under a hole in the roof; the one carpet, the one portrait, developed and undeveloped. The first consort is entitled to eight lengths of muslin
## and has seven: the hook for the eighth has been empty for some time. The second has the narrower room and all eight *(p)*. Behind the Sultan's portrait on each side is a hole
## in the wall, and it is the same hole; and the slippers beside each bed are the other one's. They are the best of friends. It is their maids who do not speak.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Princes := preload("res://citadel/cd_harem_princes.gd")
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const Z0 := -24.6
const Z1 := -13.4
const HOOP := 4.10                                   # how high it hangs
const FIRST := {"id": "harem.first", "n": 7, "party": -2.2, "dir": -1.0, "W": 8.8,
	"wall": "da.#3d0f12", "dado": "lq.#1a0b0a", "line": "goldk", "foot": "lq.#0f0706", "floor": "blkw", "top": "lq.#1a0b0a", "wood": "wal", "iron": "iron",
	"linen": "mu.cm", "cover": "vt.#3d0f12", "gauze": "gauz", "rug": "rg.sun.d", "edge": "rp.#3a0f0f", "pic": "po.sitar", "mirror": "obs.m", "seat": ["vt.#3d0f12", "da.#6b4a22"],
	"robes": ["wo.#1d1211", "vt.#3d0f12", "da.#4a1816", "wo.#2a0f0e", "vt.#241010", "da.#3d0f12", "wo.#3a1512"], "vase": "gz.#120d0c", "twig": "willow.w", "slip": "wo.#b4cbc8", "flask": "gz.#1f0d0c",
	"day": Color(1.0, 0.94, 0.86), "lamp": Color(1.0, 0.80, 0.55)}
const SECOND := {"id": "harem.second", "n": 8, "party": -1.0, "dir": 1.0, "W": 5.9,
	"wall": "da.#aebfbd", "dado": "ta.#d3d8d5", "line": "silv", "foot": "ta.#dfe3e0", "floor": "wd.#bdc4c1", "top": "ta.#dde1de", "wood": "wd.#b3bab8", "iron": "silv",
	"linen": "wo.#17191c", "cover": "vt.#a9c0bd", "gauze": "gauz.k", "rug": "rg.sun.n", "edge": "rp.#a9c4c2", "pic": "po.sitar.n", "mirror": "mi", "seat": ["vt.#a9c0bd", "da.#7f97ae"],
	"robes": ["wo.#c9d2d0", "vt.#a9c0bd", "da.#b9cfcc", "wo.#d5dcda", "vt.#c3d0ce", "da.#a9c0bd", "wo.#b3c4c2"], "vase": "gz.#d9dedb", "twig": "willow", "slip": "wo.#4a1a16", "flask": "glass",
	"day": Color(0.86, 0.96, 1.0), "lamp": Color(0.92, 0.96, 1.0)}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_consort(z, FIRST)
	_consort(z, SECOND)
	Princes.build(z)


static func _consort(z: Node3D, C: Dictionary) -> void:
	var k: Cd = z.k
	var one: bool = int(C["n"]) == 7
	var party: float = C["party"]                           # the wall they share, and which way from it the room lies
	var dir: float = C["dir"]
	var W: float = C["W"]
	var X := func(d: float) -> float: return party + dir * d
	var id: String = C["id"]
	var line: String = C["line"]
	var wood: String = C["wood"]
	var ends := {"head": "persian", "orders": [[0.11, -0.04, wood], [0.018, 0.0, line]], "rev": C["dado"]}
	var st := {
		"floor": {"key": C["floor"], "border": [[0.26, C["foot"]], [0.016, line]]},
		"bands": [[0.0, 0.20, C["foot"]], [0.20, 0.96, C["dado"]], [0.96, 0.98, line, 0.012], [0.98, 4.46, C["wall"]], [4.46, 4.48, line, 0.012], [4.48, 99.0, C["dado"]]],
		"door": {"h": ends}}
	var hole := {"x": 0.0, "y": 1.50, "w": 0.46, "h": 0.24, "head": "almond", "orders": [[0.030, -0.02, "bron"]], "rev": "bron", "deep": 0.60, "open": true, "sill": ""}
	var out := {"head": "trap", "orders": [[0.10, -0.03, wood], [0.018, 0.0, line]], "rev": C["dado"], "open": true}
	var win := {}
	# to the winter garden deep seats in the wall; to the court windows with a lattice before them
	var court := {"y": 1.15, "h": 1.9, "deep": 0.62, "sill": C["dado"], "fill": "ja.k" if one else "ja.w", "fill_d": 0.40}
	if one:
		win = {0: [out.merged({"x": -2.9, "y": 0.46, "w": 1.9, "h": 2.6, "deep": 0.7, "sill": wood}), out.merged({"x": 2.9, "y": 0.46, "w": 1.9, "h": 2.6, "deep": 0.7, "sill": wood})],
			2: [out.merged({"x": 2.7, "w": 1.3, "lamp": [C["day"], 0.42, 8.0, 0.4]}).merged(court), out.merged({"x": -2.7, "w": 1.3, "lamp": [C["day"], 0.42, 8.0, 0.4]}).merged(court)],
			1: [hole]}
	else:
		win = {0: [out.merged({"x": 0.55, "y": 0.46, "w": 0.72, "h": 2.6, "deep": 0.7, "sill": wood})],
			2: [out.merged({"x": 1.35, "w": 1.0, "lamp": [C["day"], 0.9, 8.0, 0.4]}).merged(court)], 3: [hole]}
	var r := Rooms.dress(z, id, st, {"win": win})
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	var mid: Vector2 = r["c"]
	var bed := v2(X.call(W - 1.36), -19.0)
	var to := 0.0 if one else PI                            # (from the bed into the room)
	# overhead
	if one:
		k.flat(C["top"], P, 5.0, false)
	else:           # over hers there is a hole in the roof, and glass in it
		for poly: PackedVector2Array in Rooms.cut(P, [Cd.moved(Cd.ring(48, 0.74), bed)]):
			k.flat(C["top"], poly, 5.0, false)
		k.push(Transform3D(Basis.IDENTITY, Vector3(bed.x, 5.0, bed.y)))
		k.lathe(C["dado"], PackedVector2Array([v2(0.74, 0.0), v2(0.74, 1.34)]), 48, 0.0, TAU, true)
		k.flat("win", Cd.ring(48, 0.74), 1.33, false)
		k.lathe(line, PackedVector2Array([v2(0.735, -0.006), v2(0.745, -0.016), v2(0.765, -0.006), v2(0.768, 0.0)]), 48)
		k.pop()
		z.area(Vector3(bed.x, 6.28, bed.y), Vector3.DOWN, 1.1, 1.1, DAY, 2.6, 7.0, {"role": "day", "gi": 1.2, "fog": 0.6})
		z.beam("Eighth", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(bed.x, 6.2, bed.y)), 1.36, 1.36, 5.6, 0.42, {"k": 0.028, "dust": 0.45, "col": DAY})
	Rooms.cornice(k, P, 5.0, {"mould": C["dado"], "h": 0.14, "d": 0.09})
	Rooms.shade_top(z, P, 5.25)      # (under the deck of the roof: the court beside it lies in its shadow)
	_bed(z, k, C, bed, to)
	# the carpet, and tea on it: for two. The cups are one of each, here as there
	var rug := v2(X.call(3.05 if one else 1.72), -18.7)
	k.put(Parts.rug(k, C["rug"], 4.2, 2.8, C["edge"], ""), Transform3D(Basis(Vector3.UP, PI * 0.5 * dir), Vector3(rug.x, 0.004, rug.y)))
	var tea := v2(rug.x + dir * 0.10, -18.25)
	k.put(Parts.tray_table(k, 0.33, 0.30, "bron" if one else "silv"), Transform3D(Basis.IDENTITY, Vector3(tea.x, 0.016, tea.y)))
	k.sol_cyl(Vector3(tea.x, 0, tea.y), 0.34, 0.36)
	k.put(Parts.ewer(k, 0.24, "bron" if one else "silv"), Transform3D(Basis(Vector3.UP, 0.7 * dir), Vector3(tea.x + 0.01, 0.322, tea.y - 0.13)))
	k.put(Parts.cup(k, "cu.#1f1b18", 0.065), Transform3D(Basis.IDENTITY, Vector3(tea.x, 0.322, tea.y - 0.02) + Vector3(-0.15, 0, 0.08)))
	var cup := Cd.new()
	cup.put(Parts.cup(cup, "cu.#cfcabc", 0.065), Transform3D.IDENTITY)
	var pale: Node3D = z.mover("Cup_" + id.replace(".", "_"), cup, Transform3D(Basis.IDENTITY, Vector3(tea.x, 0.322, tea.y - 0.02) + Vector3(0.15, 0, 0.08)))
	for s: float in [-1.0, 1.0]:
		k.put(Parts.cushion(k, C["seat"][0 if s < 0.0 else 1], 0.70, 0.66, 0.17, C["seat"][0 if s < 0.0 else 1]), Transform3D(Basis(Vector3.UP, s * 0.16), Vector3(tea.x + s * 0.80, 0.018, tea.y + 0.06)))
	z.thing({"id": id + ".tea", "p": Vector3(tea.x, 0.6, tea.y), "kind": "take", "reach": 2.4, "nodes": [pale]})
	z.thing({"id": id + ".rug", "p": Vector3(rug.x, 0.05, rug.y - 0.9), "kind": "look", "reach": 2.6})
	# himself, on both sides of the wall between them; and he stands ajar
	k.on_wall(P[1] if one else P[3], P[2] if one else P[0], mid, 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3((Z1 - Z0) * 0.5, 0.0, 0.0)))
	var h := 1.0 if one else -1.0                                        # (which side she is hung by: his face goes to whoever comes in)
	var a0 := -1.18 if one else 0.06
	k.push(Transform3D(Basis(Vector3.UP, 0.80 * h), Vector3(0.66 * h, 0.92, 0.05)))
	k.plate(C["pic"], Cd.rect2(a0, 0.06, a0 + 1.12, 1.74), 0.026, {"pic": true})
	k.mould("goldk" if one else "silv", PackedVector2Array([v2(a0, 0.06), v2(a0 + 1.12, 0.06), v2(a0 + 1.12, 1.74), v2(a0, 1.74)]), Cd.prof_flat(0.0, 0.055, 0.045, 0.010), true)
	k.plate(wood, Cd.rect2(a0 - 0.03, 0.03, a0 + 1.15, 1.77), 0.0, {"back": true})
	k.pop()
	for y: float in [1.25, 2.35]:
		k.bx("bron", 0.65 * h - 0.045, y, 0.0, 0.65 * h + 0.045, y + 0.08, 0.055, 0.005)
	k.bx("bron", -0.02, 1.80, 0.02, 0.02, 1.98, 0.035, 0.004)      # (the slide, pushed up)
	k.pop()
	k.pop()
	z.thing({"id": id + ".portrait", "p": Vector3(X.call(0.5), 1.8, -19.4), "kind": "look", "reach": 3.4})
	if id == "harem.first":      # a hairpin with a note round it, in the middle: too far in for either side
		for s: float in [-0.0035, 0.0035]:
			k.tube("silv", PackedVector3Array([Vector3(-1.640, 1.5035, -19.004 + s), Vector3(-1.566, 1.5035, -19.000 + s)]), 0.0011, 5, true)
		k.tube("silv", PackedVector3Array([Vector3(-1.566, 1.5035, -19.0035), Vector3(-1.5625, 1.5035, -19.000), Vector3(-1.566, 1.5035, -18.9965)]), 0.0011, 5)
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-1.592, 1.5085, -19.001)))
		k.lathe("page.a", PackedVector2Array([v2(0.0, 0.0), v2(0.0075, 0.0), v2(0.0075, 0.034), v2(0.0, 0.034)]), 10)
		k.pop()
	z.thing({"id": id + ".hole", "p": Vector3(X.call(0.05), 1.62, -19.0), "kind": "look", "reach": 1.9})
	# her looking-glass leans where it was put down: the one is black glass, the other silver, and each shows its room as if it were the other
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * dir), Vector3(X.call(0.02), 0.0, -15.62)))      # (+z into the room)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.115), Vector3(0, 0.012, 0.31)))
	k.plate(C["mirror"], Cd.rect2(-0.58, 0.05, 0.58, 2.30), 0.012)
	k.mould(wood, PackedVector2Array([v2(-0.58, 0.05), v2(0.58, 0.05), v2(0.58, 2.30), v2(-0.58, 2.30)]), Cd.prof_flat(0.0, 0.050, 0.040, 0.008), true)
	k.plate(wood, Cd.rect2(-0.63, 0.0, 0.63, 2.35), -0.012, {"back": true})
	k.pop()
	k.sol_box(-0.64, 0.0, 0.0, 0.64, 2.34, 0.36)
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.22 * dir, 0.0, 0.26)))      # a low chest beside it: nine flasks, a comb, a light
	k.sb(wood, -0.44, 0.0, -0.22, 0.44, 0.44, 0.22, 0.010)
	k.bx(line, -0.425, 0.215, 0.2195, 0.425, 0.219, 0.2215, 0.0)
	for i in 9:
		k.put(_flask(k, i % 5, C["flask"]), Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(-0.36 + 0.066 * i + 0.012 * sin(i * 2.7), 0.441, -0.09 + 0.05 * sin(i * 1.9))))
	k.bx("horn" if one else "beam.k", 0.02, 0.441, 0.07, 0.17, 0.446, 0.105, 0.001)
	for i in 18:
		k.bx("horn" if one else "beam.k", 0.022 + 0.0081 * i, 0.441, 0.105, 0.0262 + 0.0081 * i, 0.4445, 0.142, 0.0)
	k.put(_wick(k), Transform3D(Basis.IDENTITY, Vector3(0.33, 0.441, 0.02)))
	k.pop()
	k.pop()
	z.omni(Vector3(X.call(0.34), 0.66, -15.62 - 1.55), C["lamp"], 0.55, 3.8, {"role": "eve", "by": 0.45, "gi": 0.8, "fog": 0.2, "spec": 0.2})
	z.thing({"id": id + ".mirror", "p": Vector3(X.call(0.4), 1.4, -15.62), "kind": "look", "reach": 2.8})
	# two cupboards; one of them stands open, as it does over there
	for i in 2:
		k.put(_cupboard(k, C, i == 1), Transform3D(Basis(Vector3.UP, PI * 0.5 * dir), Vector3(X.call(0.33), 0, -23.85 + 1.30 * i)))
		k.sol_box(X.call(0.33) - 0.31, 0.0, -23.85 + 1.30 * i - 0.60, X.call(0.33) + 0.31, 2.3, -23.85 + 1.30 * i + 0.60)
	z.thing({"id": id + ".robes", "p": Vector3(X.call(0.5), 1.3, -22.55), "kind": "look", "reach": 2.4})
	# a cage, open, and nothing in it. The bird is with the other one
	var cg := v2(X.call(W - 1.05), -14.75)
	k.put(_cage(k, "iron" if one else "pt.#d9dedb"), Transform3D(Basis(Vector3.UP, 0.7 * dir), Vector3(cg.x, 1.62, cg.y)))
	k.tube(C["iron"], PackedVector3Array([Vector3(cg.x, 2.33, cg.y), Vector3(cg.x, 5.0, cg.y)]), 0.0035, 5)
	z.thing({"id": id + ".cage", "p": Vector3(cg.x, 1.9, cg.y), "kind": "look", "reach": 2.6})
	# a dry branch, the same one: it was sawn down its length
	var vs := v2(X.call(W - 0.62), -23.75)
	k.lathe_at(C["vase"], vs, PackedVector2Array([v2(0.10, 0.0), v2(0.15, 0.03), v2(0.205, 0.24), v2(0.195, 0.42), v2(0.10, 0.60), v2(0.055, 0.70), v2(0.052, 0.86), v2(0.066, 0.885), v2(0.058, 0.884), v2(0.040, 0.80)]), 36)
	k.push(Transform3D(Basis(Vector3.UP, 0.0 if one else PI), Vector3(vs.x, 0.66, vs.y)))
	_branch(k, C["twig"])
	k.pop()
	k.sol_cyl(Vector3(vs.x, 0, vs.y), 0.20, 0.8)
	z.thing({"id": id + ".branch", "p": Vector3(vs.x, 1.5, vs.y), "kind": "look", "reach": 2.6})
	# in the windows to the garden, something to kneel on
	if one:
		for x: float in [-9.5, -3.7]:
			k.put(Parts.cushion(k, C["seat"][0], 1.55, 0.56, 0.10, C["seat"][0]), Transform3D(Basis.IDENTITY, Vector3(x, 0.47, -25.03)))
			z.thing({"id": "harem.first.seat.%d" % (1 if x < -6.0 else 2), "p": Vector3(x, 0.8, -25.1), "kind": "sit", "reach": 2.2})
	else:
		k.put(Parts.cushion(k, C["seat"][0], 0.58, 0.56, 0.10, C["seat"][0]), Transform3D(Basis.IDENTITY, Vector3(2.50, 0.47, -25.03)))
		z.thing({"id": "harem.second.seat", "p": Vector3(2.50, 0.8, -25.1), "kind": "sit", "reach": 2.2})
	z.probe(Vector3(mid.x, 2.6, mid.y), Vector3(W + 0.3, 5.3, 11.5), {"interior": true, "box": true, "off": Vector3(-dir * 0.3, -0.7, 1.6)}.merged({"ambc": Color(1.0, 0.72, 0.52), "ambe": 0.10} if one else {}))
	z.thing({"id": id + ".room", "p": Vector3(X.call(W * 0.5), 3.0, Z1 - 0.2), "kind": "look", "reach": 5.0})


## round as a drum; over it an iron hoop with eight hooks, and from the hooks muslin to the floor. `to`: the way into the room
static func _bed(z: Node3D, k: Cd, C: Dictionary, bed: Vector2, to: float) -> void:
	var one: bool = int(C["n"]) == 7
	k.push(Transform3D(Basis.IDENTITY, Vector3(bed.x, 0, bed.y)))
	k.lathe(C["wood"], PackedVector2Array([v2(0.98, 0.0), v2(0.98, 0.07), v2(1.055, 0.08), v2(1.06, 0.26), v2(1.05, 0.27), v2(0.0, 0.27)]), 72)
	k.lathe(C["linen"], PackedVector2Array([v2(1.015, 0.26), v2(1.045, 0.30), v2(1.045, 0.42), v2(1.01, 0.465), v2(0.90, 0.482), v2(0.0, 0.49)]), 72)
	# a cover, thrown back toward the foot: half the round, its edge turned over
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var row := PackedVector3Array()
		for i in 49:
			var a := to + lerpf(-1.28, 1.28, i / 48.0)
			var edge := 0.30 + 0.10 * cos((i / 48.0 - 0.5) * PI) + 0.02 * sin(i * 0.8)      # (the chord where it lies turned back)
			var inner := minf(1.0, edge / maxf(0.12, cos(a - to)))
			var rr := lerpf(inner, 1.075, t)
			var y := 0.505 + 0.012 * sin(i * 0.9 + j * 0.5) * (1.0 - t) - (0.030 if t > 0.75 else 0.0) - (0.16 if j == 8 else 0.0) + (0.030 if j == 0 else 0.0) + (0.018 if j == 1 else 0.0)
			row.append(Vector3(cos(a) * rr, y, sin(a) * rr))
		rows.append(row)
	k.sheet(C["cover"], rows, false, 1.0, true)
	k.sol_cyl(Vector3.ZERO, 1.06, 0.48)
	z.bed(Vector3(-cos(to) * 0.05, 0.50, -sin(to) * 0.05), Vector3(cos(to), 0, sin(to)))
	for i in 2:
		var a := to + PI + (i - 0.5) * 0.72
		k.put(Parts.pillow(k, C["linen"], 0.62, 0.42, 0.14), Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -0.32), Vector3(cos(a) * 0.70, 0.525, sin(a) * 0.70)))
	# the hoop
	var ring := PackedVector3Array()
	for i in 65:
		ring.append(Vector3(cos(TAU * i / 64.0) * 0.97, HOOP, sin(TAU * i / 64.0) * 0.97))
	k.tube(C["iron"], ring, 0.011, 8)
	for i in 4:
		var a := to + TAU * (i + 0.5) / 4.0
		k.tube(C["iron"], PackedVector3Array([Vector3(cos(a) * 0.97, HOOP, sin(a) * 0.97), Vector3(cos(a) * 0.97, 5.0, sin(a) * 0.97)]), 0.0045, 6)
	for i in 8:
		var a := to + TAU * i / 8.0
		var o := Vector3(cos(a), 0, sin(a))
		k.tube(C["iron"], PackedVector3Array([o * 0.97 + Vector3(0, HOOP + 0.004, 0), o * 1.015 + Vector3(0, HOOP + 0.030, 0), o * 1.040 + Vector3(0, HOOP - 0.004, 0), o * 1.022 + Vector3(0, HOOP - 0.034, 0), o * 0.990 + Vector3(0, HOOP - 0.026, 0)]), 0.0050, 6, true)
		if i == 0 and one:      # the eighth
			continue
		var aside := i == 0
		var name_ := i
		Parts.cloth(k, C["gauze"], 1.05, HOOP + 0.3, 40, 30, func(u: float, v: float) -> Vector3:
			var half := lerpf(0.050, 0.365, smoothstep(0.0, 0.42, v))
			var at := a
			var tie := exp(-pow((v - 0.70) / 0.11, 2.0))
			if aside:      # (hers opens where the first one's was never closed)
				at += 0.47 * smoothstep(0.0, 0.62, v)
				half = lerpf(0.050, 0.150, smoothstep(0.0, 0.35, v)) * (1.0 - 0.52 * tie)
			var b := at + (u - 0.5) * 2.0 * half
			var fold := (0.022 + 0.036 * v) * sin(u * TAU * 5.0 + name_ * 1.7 + 0.6 * sin(v * 3.0)) * (1.0 - 0.6 * smoothstep(0.93, 1.0, v))
			var rr := 1.03 + 0.21 * smoothstep(0.0, 1.0, v) + fold + 0.20 * smoothstep(0.945, 1.0, v)
			var y := maxf(0.014 + 0.010 * absf(sin(u * 17.0)), (HOOP - 0.02) * (1.0 - v / 0.955))
			return Vector3(cos(b) * rr, y, sin(b) * rr), true)
		if aside:
			var b := a + 0.47 * smoothstep(0.0, 0.62, 0.70)
			var q := PackedVector3Array()
			for u in 13:
				var c := TAU * u / 12.0
				q.append(Vector3(cos(b), 0, sin(b)) * (1.18 + 0.058 * cos(c)) + Vector3(-sin(b), 0, cos(b)) * 0.092 * sin(c) + Vector3(0, HOOP * (1.0 - 0.70 / 0.955), 0))
			k.tube(C["linen"], q, 0.010, 6)
	k.pop()
	# the first sleeps round a lamp; the second under a piece of sky, and by night she has a lamp too
	k.put(_lamp(k, C["iron"]), Transform3D(Basis.IDENTITY.scaled(Vector3(1.35, 1.35, 1.35)), Vector3(bed.x, 3.15, bed.y)))
	k.tube(C["iron"], PackedVector3Array([Vector3(bed.x, 3.14, bed.y), Vector3(bed.x, 5.0 if one else 6.32, bed.y)]), 0.0035, 5)
	z.omni(Vector3(bed.x, 2.58, bed.y), C["lamp"], 3.1 if one else 1.5, 11.0 if one else 9.5, ({"shadow": true, "gi": 1.4, "fog": 0.45, "size": 0.03, "spec": 0.25} if one else {"role": "eve", "by": 0.0, "shadow": true, "gi": 1.2, "fog": 0.4, "size": 0.03, "spec": 0.2}))
	z.thing({"id": str(C["id"]) + ".bed", "p": Vector3(bed.x, 0.7, bed.y), "kind": "sit", "reach": 2.4})
	z.thing({"id": str(C["id"]) + ".lengths", "p": Vector3(bed.x, 3.4, bed.y), "kind": "look", "reach": 5.0})
	z.thing({"id": str(C["id"]) + ".slippers", "p": Vector3(bed.x + cos(to) * 1.62, 0.1, bed.y + sin(to) * 1.62), "kind": "look", "reach": 2.0})
	k.put(Homes._shoes(k, 0, C["slip"]), Transform3D(Basis(Vector3.UP, PI * 0.5 - to + 0.25).scaled(Vector3.ONE * 0.88), Vector3(bed.x + cos(to) * 1.60, 0.0, bed.y + sin(to) * 1.60 + 0.10)))


## a dish of oil on three wires. Its origin is where the wires meet
static func _lamp(k: Cd, key: String) -> String:
	var nm := "con_lamp_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.shadeless(nm)
	k.shadeless(nm)
	p.lathe(key, PackedVector2Array([v2(0.0, -0.445), v2(0.024, -0.440), v2(0.052, -0.415), v2(0.064, -0.385), v2(0.060, -0.383), v2(0.047, -0.408), v2(0.0, -0.420)]), 24)
	p.lathe("ln.#ffc27a" if key == "iron" else "ln.#f0ecdd", PackedVector2Array([v2(0.0, -0.405), v2(0.010, -0.392), v2(0.009, -0.370), v2(0.0, -0.340)]), 10)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube(key, PackedVector3Array([Vector3(cos(a) * 0.062, -0.385, sin(a) * 0.062), Vector3.ZERO]), 0.0014, 4)
	return nm


static func _wick(k: Cd) -> String:
	if k.has_part("con_wick"):
		return "con_wick"
	var p := k.piece("con_wick", 30.0)
	p.lathe("cu.#6b655a", PackedVector2Array([v2(0.0, 0.0), v2(0.030, 0.0), v2(0.046, 0.016), v2(0.050, 0.030), v2(0.044, 0.030), v2(0.030, 0.018), v2(0.0, 0.016)]), 20)
	p.lathe("ln.#ffb765", PackedVector2Array([v2(0.0, 0.020), v2(0.008, 0.032), v2(0.007, 0.052), v2(0.0, 0.076)]), 10)
	return "con_wick"


## a flask as long as a finger, all of one glass
static func _flask(k: Cd, j: int, glass: String) -> String:
	var nm := ("flask_%d_%s" % [j, glass]).replace("#", "").replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var prof: Array = [
		[[0.0, 0.0], [0.022, 0.0], [0.030, 0.012], [0.030, 0.040], [0.010, 0.062], [0.009, 0.080]],
		[[0.0, 0.0], [0.016, 0.0], [0.019, 0.005], [0.017, 0.085], [0.009, 0.098], [0.009, 0.110]],
		[[0.0, 0.0], [0.012, 0.0], [0.024, 0.004], [0.036, 0.028], [0.020, 0.052], [0.007, 0.060], [0.007, 0.092]],
		[[0.0, 0.0], [0.024, 0.0], [0.026, 0.050], [0.012, 0.058], [0.011, 0.070]],
		[[0.0, 0.0], [0.014, 0.0], [0.028, 0.040], [0.010, 0.082], [0.008, 0.100]]][j]
	var l := PackedVector2Array()
	for q: Array in prof:
		l.append(v2(q[0], q[1]))
	p.lathe(glass, l, 18)
	p.lathe("beam.k", PackedVector2Array([v2(0.0085, float(prof[-1][1]) - 0.004), v2(0.0095, float(prof[-1][1]) + 0.012), v2(0.0, float(prof[-1][1]) + 0.014)]), 10)
	return nm


## a cupboard for robes
static func _cupboard(k: Cd, C: Dictionary, open: bool) -> String:
	var nm := "con_cup_%d_%d" % [int(C["n"]), int(open)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var key: String = C["wood"]
	var line: String = C["line"]
	p.bx(key, -0.58, 0.0, -0.28, 0.58, 0.10, 0.27, 0.006)
	p.bx(key, -0.58, 0.10, -0.28, -0.55, 2.16, 0.26, 0.0)
	p.bx(key, 0.55, 0.10, -0.28, 0.58, 2.16, 0.26, 0.0)
	p.bx(C["foot"], -0.55, 0.10, -0.28, 0.55, 2.16, -0.25, 0.0)
	p.bx(key, -0.61, 2.16, -0.29, 0.61, 2.21, 0.30, 0.006)
	for s: float in [-1.0, 1.0]:
		var ajar := open and s > 0.0
		p.push(Transform3D(Basis(Vector3.UP, 1.42 if ajar else 0.0), Vector3(s * 0.575, 0.105, 0.262)))      # (from its hinge; a leaf reaches back to the middle)
		var a := 0.0 if s < 0.0 else -0.572
		p.bx(key, a, 0.0, 0.0, a + 0.572, 2.045, 0.024, 0.003)
		p.mould(line, Cd.rect2(a + 0.075, 0.09, a + 0.497, 1.955), Cd.prof_flat(0.0, 0.006, 0.027, 0.001), true)
		p.lathe_z("bron", Vector3(a + (0.545 if s < 0.0 else 0.027), 1.02, 0.024), 0.011, 0.014, 12)
		p.pop()
	if open:
		p.tube("bron", PackedVector3Array([Vector3(-0.55, 1.92, -0.02), Vector3(0.55, 1.92, -0.02)]), 0.010, 8)
		for i in 7:
			var x := 0.03 + 0.074 * i
			var foot := 0.34 + 0.06 * (i % 3)
			var g: Array = []
			for j in 8:      # each on its peg, seen from the side
				var t := j / 7.0
				var row := PackedVector3Array()
				for u in 21:
					var b := TAU * u / 20.0
					var w := lerpf(0.018, 0.030, t) * (1.0 + 0.45 * sin(b * 4.0 + i * 1.9 + j * 0.3) * t)
					row.append(Vector3(x + cos(b) * w, lerpf(foot, 1.86, 1.0 - t) - 0.06 * absf(sin(b)) * (1.0 if j == 0 else 0.0), -0.02 + sin(b) * lerpf(0.215, 0.235, t)))
				g.append(row)
			p.sheet(C["robes"][i], g, false, 1.0, true)
	return nm


## a cage of wire, hung from the ceiling, its door open. Its foot is at y 0, its top at 0.71
static func _cage(k: Cd, key: String) -> String:
	var nm := ("con_cage_" + key).replace("#", "").replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	const N := 26
	const R := 0.205
	p.lathe(key, PackedVector2Array([v2(0.0, -0.012), v2(R + 0.008, -0.010), v2(R + 0.012, 0.020), v2(R + 0.005, 0.021), v2(R + 0.002, 0.0), v2(0.0, -0.002)]), 36)
	for y: float in [0.20, 0.42]:
		var l := PackedVector3Array()
		for i in 37:
			l.append(Vector3(cos(TAU * i / 36.0) * R, y, sin(TAU * i / 36.0) * R))
		p.tube(key, l, 0.0024, 5)
	for i in N:
		var a := TAU * (i + 0.5) / N
		var o := Vector3(cos(a), 0, sin(a))
		var door := i < 2 or i >= N - 2
		var l := PackedVector3Array([o * R + Vector3(0, 0.42 if door else 0.0, 0)])
		for j in 8:
			var b := PI * 0.5 * j / 7.0
			l.append(o * R * cos(b) + Vector3(0, 0.42 + 0.23 * sin(b), 0))
		p.tube(key, l, 0.0015, 4)
	p.push(Transform3D(Basis(Vector3.UP, -TAU * 2.0 / N), Vector3(cos(TAU * 2.0 / N) * R, 0.0, sin(TAU * 2.0 / N) * R)))      # its door, swung out
	p.push(Transform3D(Basis(Vector3.UP, 0.75), Vector3.ZERO))
	for q: Array in [[0.0, 0.03, 0.0, 0.40], [0.098, 0.03, 0.098, 0.40], [0.0, 0.03, 0.098, 0.03], [0.0, 0.40, 0.098, 0.40], [0.033, 0.03, 0.033, 0.40], [0.066, 0.03, 0.066, 0.40]]:
		p.tube(key, PackedVector3Array([Vector3(q[0], q[1], 0), Vector3(q[2], q[3], 0)]), 0.0016, 4)
	p.pop()
	p.pop()
	p.tube("willow", PackedVector3Array([Vector3(-R, 0.24, 0.02), Vector3(R * 0.96, 0.245, -0.03)]), 0.0045, 6)
	p.lathe(key, PackedVector2Array([v2(0.012, 0.640), v2(0.016, 0.655), v2(0.006, 0.668), v2(0.0, 0.672)]), 12)
	var eye := PackedVector3Array()
	for i in 13:
		eye.append(Vector3(cos(TAU * i / 12.0) * 0.018, 0.690 + sin(TAU * i / 12.0) * 0.018, 0.0))
	p.tube(key, eye, 0.0024, 5)
	return nm


## a branch without a leaf, from a vase's mouth
static func _branch(k: Cd, key: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var stack: Array = [[Vector3.ZERO, Vector3(0.10, 1.0, 0.16).normalized(), 0.0105, 1.55]]
	var made := 0
	while not stack.is_empty() and made < 60:
		var q: Array = stack.pop_back()
		made += 1
		var at: Vector3 = q[0]
		var d: Vector3 = q[1]
		var r0: float = q[2]
		var long: float = q[3]
		var n := maxi(3, int(long / 0.085))
		var pts := PackedVector3Array([at])
		var rr := PackedFloat32Array([r0])
		for i in n:
			d = (d + Vector3(rng.randf_range(-0.23, 0.23), rng.randf_range(-0.12, 0.17), rng.randf_range(-0.23, 0.23))).normalized()
			at += d * long / n
			pts.append(at)
			rr.append(maxf(0.0010, r0 * (1.0 - 0.86 * float(i + 1) / n)))
			if long > 0.16 and i > (2 if long > 1.0 else 0) and rng.randf() < 0.62:
				var side := d.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
				stack.append([at, (d * 0.75 + side * 0.85).normalized(), rr[-1] * 0.72, long * rng.randf_range(0.26, 0.46)])
		k.tube(key, pts, Array(rr), 6, true)
