extends RefCounted
## THE CONSORTS AND THE PRINCES (2026-12-24).
## The two consorts have the same room. The second's is what one sees after looking at the first's for as long as one can hold one's breath and then shutting one's eyes:
## everything crimson is the green of the sea in it, everything gold is blue, and what was white is black. It is also three paces narrower, and there is one more of
## everything in it. Behind each of the two portraits is a hole in the wall, and it is the same hole. They are the best of friends; it is their maids who do not speak *(p)*.
## The princes' room was painted by the court painter: the whole horizon, once round. As far up as he could reach, the youngest has improved it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_consort(z, 0)
	_consort(z, 1)
	_princes(z)


# ------------------------------------------------------------------ one room twice
# the first's, and what is left of it on the inside of one's eyelids
const PAL := [
	{"id": "harem.first", "n": 7, "wall": "da.#9a1a2c", "deep": "vt.#6b1420", "dado": "ta.#f2ead8", "line": "gilt", "foot": "cu.bk", "floor": "cal", "rug": "rp.#8c1c2e", "rug2": "rp.#d9a441", "ray": ["pt.#a3202f", "pt.#e0ab4a"],
		"silk": ["sk.#b3202c", "sk.#e6b95a"], "vel": "vt.#a01c30", "two": "vt.#d9a441", "wood": "lq.#6b1420", "white": "wo.#f2ead8", "glass": ["gz.#b3202c", "gz.#e0ab4a", "gz.#f0c9b8", "gz.#7a1430"], "glow": "g.amber", "lamp": Color(1.0, 0.76, 0.48),
		"pic": "po.sitar", "plant": "palmfan", "boots": "cr", "day": Color(1.0, 0.93, 0.86)},
	{"id": "harem.second", "n": 8, "wall": "da.#65e5d3", "deep": "vt.#94ebdf", "dado": "ta.#0d1527", "line": "blued", "foot": "cal", "floor": "blk", "rug": "rp.#73e3d1", "rug2": "rp.#265bbe", "ray": ["pt.#5cdfd0", "pt.#1f54b5"],
		"silk": ["sk.#4cdfd3", "sk.#1946a5"], "vel": "vt.#5fe3cf", "two": "vt.#265bbe", "wood": "lq.#94ebdf", "white": "wo.#0d1527", "glass": ["gz.#4cdfd3", "gz.#1f54b5", "gz.#0f3647", "gz.#85ebcf"], "glow": "g.sky", "lamp": Color(0.62, 0.90, 1.0),
		"pic": "po.poet", "plant": "palmfan", "boots": "tq", "day": Color(0.84, 0.97, 1.0)}]
const Z0 := -24.6
const Z1 := -13.4


static func _consort(z: Node3D, who: int) -> void:
	var k: Cd = z.k
	var C: Dictionary = PAL[who]
	var n: int = C["n"]
	var party := -2.2 if who == 0 else -1.0                 # the wall they share, and which way from it the room lies
	var dir := -1.0 if who == 0 else 1.0
	var W := 8.8 if who == 0 else 5.9
	var X := func(d: float) -> float: return party + dir * d
	var line: String = C["line"]
	var ends := {"head": "persian", "orders": [[0.10, -0.05, line], [0.10, 0.0, str(C["wood"])], [0.04, 0.02, line]], "rev": C["dado"]}
	var st := {
		"floor": {"key": C["floor"], "border": [[0.30, C["foot"]], [0.05, line]]},
		"bands": [[0.0, 0.30, C["foot"]], [0.30, 0.35, line, 0.02], [0.35, 1.02, C["dado"]], [1.02, 1.07, line, 0.02], [1.07, 4.30, C["wall"]], [4.30, 4.36, line, 0.02], [4.36, 99.0, C["dado"]]],
		"door": {"h": ends}}
	var hole := {"x": 0.0, "y": 1.50, "w": 0.46, "h": 0.24, "head": "almond", "orders": [[0.055, -0.03, "brass"]], "rev": "brass", "deep": 0.60, "open": true, "sill": ""}
	var out := {"head": "trap", "orders": [[0.12, -0.04, line], [0.06, 0.0, str(C["wood"])]], "rev": C["dado"], "open": true}
	var win := {}
	# to the winter garden deep seats in the wall, to the court windows with a lattice before them
	if who == 0:
		win = {0: [out.merged({"x": -2.9, "y": 0.46, "w": 1.9, "h": 2.6, "deep": 0.7, "sill": "maho"}), out.merged({"x": 2.9, "y": 0.46, "w": 1.9, "h": 2.6, "deep": 0.7, "sill": "maho"})],
			2: [out.merged({"x": 2.7, "y": 1.15, "w": 1.3, "h": 1.9, "deep": 0.62, "sill": C["dado"], "lamp": [C["day"], 0.85, 8.0, 0.4]}), out.merged({"x": -2.7, "y": 1.15, "w": 1.3, "h": 1.9, "deep": 0.62, "sill": C["dado"], "lamp": [C["day"], 0.85, 8.0, 0.4]})],
			1: [hole]}
	else:
		win = {0: [out.merged({"x": 0.55, "y": 0.46, "w": 0.72, "h": 2.6, "deep": 0.7, "sill": "maho"})], 2: [out.merged({"x": 1.35, "y": 1.15, "w": 1.0, "h": 1.9, "deep": 0.62, "sill": C["dado"], "lamp": [C["day"], 1.3, 8.0, 0.4]})], 3: [hole]}
	var r := Rooms.dress(z, C["id"], st, {"win": win})
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	var mid: Vector2 = r["c"]
	var bed := v2(X.call(W - 1.30), -19.0)
	# overhead rays go out from her bed over the whole ceiling
	var top := Cd.inset(P, 0.02)
	var hub := Cd.moved(Cd.ring(48, 0.74), bed)
	var rays := 44
	for i in rays:
		var a0 := TAU * i / rays
		var a1 := TAU * (i + 1) / rays
		var fan := PackedVector2Array([bed + v2(cos(a0), sin(a0)) * 0.74, bed + v2(cos(a0), sin(a0)) * 20.0, bed + v2(cos(a1), sin(a1)) * 20.0, bed + v2(cos(a1), sin(a1)) * 0.74])
		for poly: PackedVector2Array in Geometry2D.intersect_polygons(fan, top):
			k.flat(C["ray"][i % 2], poly, 5.0, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(bed.x, 5.0, bed.y)))
	if who == 0:      # where the eighth is to go, once she has it: the place has been marked
		k.flat(C["ray"][0], Cd.ring(48, 0.74), 0.0, false)
		for i in 24:
			var a := TAU * i / 24.0
			k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(0, -0.004, 0)))
			k.flat("pt.wh", Cd.rect2(0.60, -0.014, 0.70, 0.014), 0.0, false)
			k.pop()
	else:             # through the ceiling, then
		k.lathe(C["dado"], PackedVector2Array([v2(0.74, 0.0), v2(0.74, 1.34)]), 48, 0.0, TAU, true)
		k.flat("win", Cd.ring(48, 0.74), 1.33, false)
		k.lathe(line, PackedVector2Array([v2(0.70, -0.02), v2(0.74, -0.045), v2(0.80, -0.02), v2(0.81, 0.0)]), 48)
		z.area(Vector3(bed.x, 6.28, bed.y), Vector3.DOWN, 1.1, 1.1, DAY, 2.2, 7.0, {"role": "day", "gi": 1.2, "fog": 0.6})
	k.pop()
	Rooms.shade_top(z, P, 6.5)
	# her rank hangs over her: one more silk than the other
	var gap := 0.352 if who == 0 else 0.402
	for i in n:
		var rr := lerpf(1.30, 0.42, i / float(n - 1))
		k.put(_tier(k, roundi(rr * 100.0), C["silk"][i % 2], C["silk"][(i + 1) % 2], line), Transform3D(Basis(Vector3.UP, 0.13 * i), Vector3(bed.x, 2.42 + gap * i, bed.y)))
	k.tube(line, PackedVector3Array([Vector3(bed.x, 2.40, bed.y), Vector3(bed.x, 5.0 if who == 0 else 6.30, bed.y)]), 0.018, 8)
	k.lathe_at(line, bed, PackedVector2Array([v2(0.0, 2.22), v2(0.03, 2.25), v2(0.02, 2.30), v2(0.055, 2.36), v2(0.02, 2.42)]), 14)
	for i in 6:      # gauze, from the lowest of them to the floor
		var a := TAU * (i + 0.5) / 6.0
		if absf(sin(a)) < 0.6 and signf(cos(a)) == -dir:      # (open to the room)
			continue
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(bed.x + cos(a) * 1.16, 0.02, bed.y + sin(a) * 1.16)))
		Parts.cloth(k, "gauz.go" if who == 0 else "gauz", 0.72, 2.36, 12, 8, func(u: float, v: float) -> Vector3:
			return Vector3((u - 0.5) * (0.86 - 0.62 * sin(PI * minf(1.0, v * 1.3)) * 0.9), 2.36 * (1.0 - v), 0.05 * sin(u * 26.0) * (0.4 + v)), true, true)
		k.pop()
	# the bed itself, round as a drum
	k.push(Transform3D(Basis.IDENTITY, Vector3(bed.x, 0, bed.y)))
	k.lathe(C["wood"], PackedVector2Array([v2(1.10, 0.0), v2(1.12, 0.05), v2(1.05, 0.10), v2(1.05, 0.26), v2(1.13, 0.31), v2(1.13, 0.35), v2(0.0, 0.35)]), 56)
	k.lathe(line, PackedVector2Array([v2(1.055, 0.11), v2(1.075, 0.13), v2(1.055, 0.15)]), 56)
	k.lathe(C["white"], PackedVector2Array([v2(1.05, 0.34), v2(1.08, 0.42), v2(1.06, 0.50), v2(0.96, 0.555), v2(0.0, 0.575)]), 56)
	k.lathe(C["vel"], PackedVector2Array([v2(1.085, 0.40), v2(1.10, 0.47), v2(1.06, 0.535), v2(0.94, 0.585), v2(0.40, 0.610), v2(0.0, 0.612)]), 40, PI * 0.5 - 1.75 * dir if dir < 0.0 else PI * 0.5 - 1.75 - PI * 0.5 + 0.18, PI * 0.5 - 1.75 * dir + 3.14 if dir < 0.0 else PI * 0.5 - 1.75 - PI * 0.5 + 0.18 + 3.14)
	k.sol_cyl(Vector3.ZERO, 1.12, 0.55)
	for i in 5:
		var a := (PI if dir < 0.0 else 0.0) + (i - 2) * 0.42
		k.put(Parts.cushion(k, [C["white"], C["two"], C["vel"], C["two"], C["white"]][i], 0.56, 0.46, 0.17, line), Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -0.75), Vector3(cos(a) * 0.80, 0.74, sin(a) * 0.80)))
	k.pop()
	z.thing({"id": C["id"] + ".bed", "p": Vector3(bed.x, 0.7, bed.y), "kind": "sit", "reach": 2.4})
	z.thing({"id": C["id"] + ".tiers", "p": Vector3(bed.x, 3.4, bed.y), "kind": "look", "reach": 5.0})
	# the carpet, and tea on it: for two, and the cups are one of each
	var tea := v2(X.call(W * 0.40), -18.6)
	var rug := v2(X.call(W * 0.42), -18.9)
	var rw := W * 0.27
	k.flat(C["rug2"], Cd.moved(Cd.rect2(-rw, -2.6, rw, 2.6), rug), 0.010, true)
	k.flat(C["rug"], Cd.moved(Cd.rect2(-rw + 0.10, -2.50, rw - 0.10, 2.50), rug), 0.0135, true)
	k.band(C["rug2"], Cd.moved(Cd.rect2(-rw + 0.24, -2.36, rw - 0.24, 2.36), rug), Cd.moved(Cd.rect2(-rw + 0.32, -2.28, rw - 0.32, 2.28), rug), 0.016, true)
	for i in 5:
		var e := 1.0 - 0.17 * i
		k.flat(C["rug2"] if i % 2 == 0 else C["rug"], Cd.moved(PackedVector2Array([v2(-rw * 0.72 * e, 0), v2(0, -1.9 * e), v2(rw * 0.72 * e, 0), v2(0, 1.9 * e)]), rug), 0.016 + 0.003 * i, true)
	k.put(Parts.tray_table(k, 0.40, 0.36, "brass" if who == 0 else "silv"), Transform3D(Basis.IDENTITY, Vector3(tea.x, 0.02, tea.y)))
	k.sol_cyl(Vector3(tea.x, 0, tea.y), 0.42, 0.45)
	k.put(Parts.ewer(k, 0.26, line), Transform3D(Basis(Vector3.UP, 0.7), Vector3(tea.x + 0.02, 0.39, tea.y - 0.16)))
	k.put(Parts.cup(k, "gz.#b3202c", 0.07), Transform3D(Basis.IDENTITY, Vector3(tea.x - 0.18, 0.39, tea.y + 0.10)))
	k.put(Parts.cup(k, "gz.#4cdfd3", 0.07), Transform3D(Basis.IDENTITY, Vector3(tea.x + 0.18, 0.39, tea.y + 0.08)))
	k.put(Parts.dish(k, "sweets", 0.14, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(tea.x + 0.0, 0.39, tea.y + 0.20)))
	for s: float in [-1.0, 1.0]:
		k.put(Parts.cushion(k, C["vel"] if s < 0.0 else C["two"], 0.74, 0.70, 0.20, line), Transform3D(Basis(Vector3.UP, s * 0.2), Vector3(tea.x + s * 0.92, 0.02, tea.y + 0.10)))
	z.thing({"id": C["id"] + ".tea", "p": Vector3(tea.x, 0.6, tea.y), "kind": "take", "reach": 2.4})
	# lamps: four more than she has canopies
	for i in n + 4:
		var a := TAU * i * 0.382
		var q := v2(tea.x, tea.y) + v2(cos(a), sin(a)) * (0.20 + 0.22 * sqrt(i)) * v2(minf(1.0, W / 7.5), 1.25)
		k.put(Parts.glass_lamp(k, 1.0 + 0.55 * fposmod(i * 0.618, 1.0), 0.62, C["glow"], line), Transform3D(Basis.IDENTITY, Vector3(q.x, 5.0, q.y)))
	z.omni(Vector3(tea.x, 3.5, tea.y), C["lamp"], 2.2, 9.5, {"shadow": true, "gi": 1.3, "fog": 0.4, "size": 0.08})
	z.omni(Vector3(bed.x, 1.5, bed.y), C["lamp"], 0.55, 3.6, {"gi": 0.8, "fog": 0.2})
	# himself, on both sides of the wall between them; and he stands ajar
	k.on_wall(P[1] if who == 0 else P[3], P[2] if who == 0 else P[0], mid, 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3((Z1 - Z0) * 0.5, 0.0, 0.0)))
	var h := 1.0 if who == 0 else -1.0                                  # (which side she is hung by: her face goes to whoever comes in)
	var a0 := -1.18 if who == 0 else 0.06
	k.push(Transform3D(Basis(Vector3.UP, 0.95 * h), Vector3(0.66 * h, 0.92, 0.05)))
	k.plate(C["pic"], Cd.rect2(a0, 0.06, a0 + 1.12, 1.74), 0.030, {"pic": true})
	k.mould(line, PackedVector2Array([v2(a0, 0.06), v2(a0 + 1.12, 0.06), v2(a0 + 1.12, 1.74), v2(a0, 1.74)]), Cd.prof_flat(0.0, 0.10, 0.06, 0.012), true)
	k.plate("plank", Cd.rect2(a0 - 0.09, -0.03, a0 + 1.21, 1.83), 0.0, {"back": true})
	k.pop()
	for y: float in [1.25, 2.35]:
		k.bx("brass", 0.65 * h - 0.05, y, 0.0, 0.65 * h + 0.05, y + 0.10, 0.06, 0.006)
	k.bx("brass", -0.02, 1.80, 0.02, 0.02, 1.98, 0.035, 0.004)      # (the slide, pushed up)
	k.pop()
	k.pop()
	z.thing({"id": C["id"] + ".portrait", "p": Vector3(X.call(0.5), 1.8, -19.4), "kind": "look", "reach": 3.4})
	z.thing({"id": C["id"] + ".hole", "p": Vector3(X.call(0.05), 1.62, -19.0), "kind": "look", "reach": 1.9})
	# her looking-glasses: a fan of them, one fewer than she has canopies, over three times as many bottles
	var van := v2(X.call(0.42), -15.35)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * dir), Vector3(van.x, 0, van.y)))      # (+z into the room)
	k.sb(C["wood"], -0.92, 0.0, -0.36, -0.50, 0.70, 0.22, 0.02)
	k.sb(C["wood"], 0.50, 0.0, -0.36, 0.92, 0.70, 0.22, 0.02)
	k.sb(C["wood"], -0.98, 0.70, -0.40, 0.98, 0.755, 0.27, 0.015)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.bx(line, s * 0.71 - 0.16, 0.10 + 0.20 * i, 0.215, s * 0.71 + 0.16, 0.115 + 0.20 * i, 0.228, 0.0)
			k.ball(line, Vector3(s * 0.71, 0.19 + 0.20 * i, 0.235), 0.017, 8)
	var m := n - 2
	for i in m:
		var a := (i - (m - 1) * 0.5) * 0.36
		k.push(Transform3D(Basis(Vector3.BACK, -a) * Basis(Vector3.RIGHT, 0.05), Vector3(0, 0.80, -0.30 + 0.014 * absf(i - (m - 1) * 0.5))))
		var oval := PackedVector2Array()
		for u in 25:
			oval.append(v2(sin(TAU * u / 25.0) * 0.165, 0.80 - cos(TAU * u / 25.0) * 0.24))
		k.plate("mi", oval, 0.012)
		k.mould(line, oval, Cd.prof_flat(0.0, 0.030, 0.026, 0.006), true)
		k.tube(line, PackedVector3Array([Vector3(0, 0.0, 0.004), Vector3(0, 0.56, 0.004)]), 0.012, 7)
		k.pop()
	for i in n * 3:
		var x := -0.86 + 1.72 * fposmod(i * 0.618, 1.0)
		var w := -0.10 + 0.30 * fposmod(i * 0.755, 1.0)
		k.put(_scent(k, i % 5, C["glass"][i % 4], line), Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(x, 0.757, w)))
	k.put(Parts.cushion(k, C["vel"], 0.50, 0.44, 0.14, line), Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0.72)))
	k.lathe_at(C["wood"], v2(0, 0.72), PackedVector2Array([v2(0.22, 0.0), v2(0.20, 0.05), v2(0.10, 0.20), v2(0.20, 0.38), v2(0.24, 0.43), v2(0.0, 0.43)]), 20)
	k.sol_cyl(Vector3(0, 0, 0.72), 0.25, 0.5)
	k.pop()
	z.thing({"id": C["id"] + ".glasses", "p": Vector3(X.call(0.5), 1.4, -15.35), "kind": "look", "reach": 2.6})
	# her cupboards, four fewer than she has lamps to see them by; in the narrower room the last one stands before the window
	for i in n - 4:
		var by := i < 2 or who == 0
		var p := v2(X.call(0.40), -23.80 + 1.26 * i) if by else v2(4.45, -24.0 if i == 2 else -14.15)
		var turn := PI * 0.5 * dir if by else -PI * 0.5
		k.put(_wardrobe(k, who), Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, 0, p.y)))
		var side := absf(sin(turn)) > 0.5
		k.sol_box(p.x - (0.32 if side else 0.58), 0.0, p.y - (0.58 if side else 0.32), p.x + (0.32 if side else 0.58), 2.4, p.y + (0.58 if side else 0.32))
	# slippers by the bed, a pair to a canopy
	for i in n:
		var a := (0.0 if dir < 0.0 else PI) + (i - (n - 1) * 0.5) * (0.30 if who == 0 else 0.27)
		k.put(Sets.boots(k, ["cr", "sf", "pk", "ma"][i % 4] if who == 0 else ["tq", "bl", "gr", "sy"][i % 4]), Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(bed.x + cos(a) * 1.40, 0.0, bed.y + sin(a) * 1.40)))
	for i in n - 5:      # and her birds
		var p := v2(X.call(W - 0.55), -14.6 - 1.0 * i) if who == 0 else v2(3.55 - 0.72 * i, -13.95 if i < 2 else -14.9)
		z.prop("xanadu_court_birdcage", Vector3(p.x, 0.0, p.y), 0.7 * i, 0.9, {"cr": "cr"} if who == 0 else {"cr": "tq", "go": "bl"})
		k.sol_cyl(Vector3(p.x, 0, p.y), 0.24, 1.6)
	Garden.pot(z, Vector3(X.call(W - 0.62), 0.0, -23.7), C["plant"], 0.62, "gz.#b3202c" if who == 0 else "gz.#4cdfd3", "gz.#e0ab4a" if who == 0 else "gz.#1f54b5", 1.1)
	# in the windows to the garden, cushions to kneel on
	if who == 0:
		for x: float in [-9.5, -3.7]:
			for i in 3:
				k.put(Parts.cushion(k, [C["vel"], C["two"], C["white"]][i], 0.58, 0.52, 0.16, line), Transform3D(Basis(Vector3.UP, 0.3 * (i - 1)), Vector3(x + 0.56 * (i - 1), 0.47, -25.15 + 0.06 * i)))
			z.thing({"id": "harem.first.seat.%d" % (1 if x < -6.0 else 2), "p": Vector3(x, 0.8, -25.1), "kind": "sit", "reach": 2.2})
	else:
		k.put(Parts.cushion(k, C["two"], 0.58, 0.60, 0.18, line), Transform3D(Basis.IDENTITY, Vector3(2.50, 0.47, -25.1)))
		z.thing({"id": "harem.second.seat", "p": Vector3(2.50, 0.8, -25.1), "kind": "sit", "reach": 2.2})
	z.probe(Vector3(mid.x, 2.6, mid.y), Vector3(W + 0.3, 5.3, 11.5), {"interior": true, "box": true, "off": Vector3(-dir * 0.3, -0.7, 1.6)})
	z.thing({"id": C["id"] + ".room", "p": Vector3(X.call(W * 0.5), 3.0, Z1 - 0.2), "kind": "look", "reach": 5.0})


## one of the silks over a consort: a shallow cone with a scalloped edge and a tassel to every second scallop
static func _tier(k: Cd, r100: int, a: String, b: String, line: String) -> String:
	var nm := ("tier_%d_%s_%s" % [r100, a, line]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var r := r100 * 0.01
	var n := maxi(10, roundi(r * 18.0))
	var rows: Array = []
	for j in 6:
		var t := j / 5.0
		var row := PackedVector3Array()
		for i in n * 4 + 1:
			var e := TAU * i / (n * 4)
			var q := lerpf(r, 0.05, t)
			row.append(Vector3(cos(e) * q, 0.20 * pow(t, 1.35) - 0.014 * absf(sin(e * n * 0.5)) * (1.0 - t), sin(e) * q))
		rows.append(row)
	p.sheet(a, rows, false, -1.0, true)
	for i in n:
		var e0 := TAU * i / n
		var e1 := TAU * (i + 1) / n
		var em := (e0 + e1) * 0.5
		var A := Vector3(cos(e0) * r, 0.0, sin(e0) * r)
		var B := Vector3(cos(e1) * r, 0.0, sin(e1) * r)
		var M := Vector3(cos(em) * r, -0.15, sin(em) * r)
		var key := b if i % 2 else a
		for s: float in [1.0, -1.0]:
			p.face(key, PackedVector3Array([A, A + Vector3(0, -0.09, 0), M, B + Vector3(0, -0.09, 0), B]), Vector3(cos(em), 0, sin(em)) * s)
		if i % 2 == 0:
			Parts.tassel(p, line, A + Vector3(0, -0.08, 0), 0.45)
	var hoop := PackedVector3Array()
	for i in n * 2 + 1:
		hoop.append(Vector3(cos(TAU * i / (n * 2)) * (r + 0.004), 0.004, sin(TAU * i / (n * 2)) * (r + 0.004)))
	p.tube(line, hoop, 0.010, 6)
	return nm


## a bottle of scent, as long as a finger
static func _scent(k: Cd, j: int, glass: String, line: String) -> String:
	var nm := ("scent_%d_%s" % [j, glass]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var prof: Array = [
		[[0.022, 0.0], [0.030, 0.012], [0.030, 0.040], [0.010, 0.062], [0.009, 0.080]],
		[[0.016, 0.0], [0.019, 0.005], [0.017, 0.085], [0.009, 0.098], [0.009, 0.110]],
		[[0.012, 0.0], [0.024, 0.004], [0.036, 0.028], [0.020, 0.052], [0.007, 0.060], [0.007, 0.092]],
		[[0.026, 0.0], [0.026, 0.050], [0.012, 0.058], [0.011, 0.070]],
		[[0.014, 0.0], [0.010, 0.006], [0.028, 0.040], [0.010, 0.082], [0.008, 0.100]]][j]
	var l := PackedVector2Array()
	for q: Array in prof:
		l.append(v2(q[0], q[1]))
	p.lathe(glass, l, 14 if j != 3 else 6)
	p.ball(line, Vector3(0, float(prof[-1][1]) + 0.012, 0), 0.013, 8)
	return nm


## a cupboard for robes, one door open on a stuff that the other one also has
static func _wardrobe(k: Cd, who: int) -> String:
	var nm := "wardrobe_%d" % who
	if k.has_part(nm):
		return nm
	var C: Dictionary = PAL[who]
	var p := k.piece(nm, 40.0)
	var key: String = C["wood"]
	var line: String = C["line"]
	p.bx(key, -0.56, 0.0, -0.30, 0.56, 0.12, 0.28, 0.01)
	p.bx(key, -0.56, 0.12, -0.30, -0.53, 2.12, 0.26, 0.0)
	p.bx(key, 0.53, 0.12, -0.30, 0.56, 2.12, 0.26, 0.0)
	p.bx("pt.#241014" if who == 0 else "pt.#c9ebe6", -0.53, 0.12, -0.30, 0.53, 2.12, -0.27, 0.0)
	p.bx(key, -0.60, 2.12, -0.33, 0.60, 2.20, 0.31, 0.012)
	p.plate(key, PackedVector2Array([v2(-0.58, 2.20), v2(0.58, 2.20), v2(0.42, 2.33), v2(0.16, 2.37), v2(0.0, 2.50), v2(-0.16, 2.37), v2(-0.42, 2.33)]), 0.29)
	p.plate(key, PackedVector2Array([v2(-0.58, 2.20), v2(0.58, 2.20), v2(0.42, 2.33), v2(0.16, 2.37), v2(0.0, 2.50), v2(-0.16, 2.37), v2(-0.42, 2.33)]), 0.26, {"back": true})
	p.bx(line, -0.60, 2.105, 0.30, 0.60, 2.125, 0.318, 0.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.27, 0.12, 0.26)))      # the shut one: a mirror in it
	p.bx(key, -0.255, 0.01, -0.015, 0.265, 1.98, 0.015, 0.004)
	p.plate("mi", Cd.moved(Cd.outline("persian", 0.36, 1.62, 10), v2(0.0, 0.18)), 0.018)
	p.mould(line, Cd.moved(Cd.outline("persian", 0.36, 1.62, 10), v2(0.0, 0.18)), Cd.prof_flat(0.0, 0.022, 0.03, 0.004), true)
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, 1.75), Vector3(0.54, 0.12, 0.27)))      # the open one
	p.bx(key, -0.52, 0.01, -0.015, 0.0, 1.98, 0.015, 0.004)
	p.plate(line, Cd.moved(Cd.outline("persian", 0.30, 1.50, 10), v2(-0.26, 0.20)), 0.018)
	p.plate(C["vel"], Cd.moved(Cd.outline("persian", 0.25, 1.44, 10), v2(-0.26, 0.22)), 0.021)
	p.pop()
	p.tube("brass", PackedVector3Array([Vector3(-0.52, 1.92, -0.02), Vector3(0.52, 1.92, -0.02)]), 0.012, 6)
	for i in 7:
		var x := 0.02 + 0.072 * i
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, -0.02)))
		p.bx([C["silk"][0], C["silk"][1], C["vel"], C["two"], C["wall"], "sk.wh", "sk.ma"][i], -0.20, 0.42 + 0.05 * (i % 3), -0.024, 0.20, 1.84, 0.024, 0.018)
		p.pop()
	return nm


# ------------------------------------------------------------------ the princes
static func _princes(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.princes")
	var P: PackedVector2Array = r["poly"]
	var H: float = r["h"]
	k.sol_floor(P, 0.0)
	k.flat("plank", P, 0.0, true)
	k.flat("pt.#4f9fb4", P, H, false)
	Rooms.shade_top(z, P, H + 0.5)
	var st := {"door": {"h": {"head": "round", "orders": [[0.09, -0.03, "pt.#a33526"], [0.05, 0.0, "pt.wh"]], "rev": "pt.wh"}}}
	var sky := {"y": 1.25, "w": 1.5, "h": 1.7, "head": "round", "orders": [[0.09, -0.03, "pt.#a33526"], [0.05, 0.0, "pt.wh"]], "rev": "pt.wh", "deep": 0.62, "open": true, "sill": "pt.wh"}
	var gone: Array = [0.0, 0.0]
	for j in 4:
		var a: Vector2 = P[j]
		var b: Vector2 = P[(j + 1) % 4]
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, r["c"], 0.0)
		var ops: Array = Rooms.doors(r, a, b, st)
		if j == 1:      # two windows on to the court
			for s: float in [5.2, 18.8]:
				ops.append(sky.merged({"s": s, "window": true}))
		if j == 3:      # and the sun, which is a real one: a pane, and somebody lights the lamp behind it
			ops.append({"s": 20.0, "y": 2.70, "w": 1.05, "h": 1.05, "head": "circle", "orders": [[0.07, -0.03, "gilt"]], "rev": "gilt", "deep": 0.12, "fill": "sy.go", "fill_d": 0.06, "sill": "", "pic": false})
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
		var key := "pi.vale1" if j < 2 else "pi.vale2"
		k.push(fr)
		k.skin(key, 0.0, L, 0.0, 4.0, holes, 0.0, {"pic": true, "box": Rect2(-float(gone[j / 2]), 0.0, 32.6, 4.0)})
		k.skin("pt.#4f9fb4", 0.0, L, 4.0, H, holes)
		for op: Dictionary in ops:
			k.opening(op)
		if j == 3:      # its rays
			for i in 16:
				var e := TAU * i / 16.0
				k.push(Transform3D(Basis(Vector3.BACK, e), Vector3(20.0, 3.225, 0.0)))
				k.plate("pt.#f0b51e", PackedVector2Array([v2(-0.07, 0.68), v2(0.07, 0.68), v2(0.0, 1.05 if i % 2 else 0.90)]), 0.010)
				k.pop()
		k.walls_solid(L, 0.0, H, ops, 0.5)
		k.pop()
		gone[j / 2] = float(gone[j / 2]) + L
		Rooms._shade(z, L, H, fr, ops)
		for op: Dictionary in ops:
			if op.get("window", false):
				z.area(fr * Vector3(op["s"], 2.1, -0.4), fr.basis.z, 1.3, 1.5, DAY, 1.5, 12.0, {"role": "day", "gi": 1.4, "fog": 0.5})
	z.omni(Vector3(-20.6, 3.225, -8.0), Color(1.0, 0.74, 0.30), 1.3, 8.0, {"gi": 1.2, "fog": 0.4})
	z.area(Vector3(-16.7, 4.85, 0.0), Vector3.DOWN, 6.0, 20.0, DAY, 0.11, 9.0, {"role": "day", "gi": 1.2, "fog": 0.2})
	z.omni(Vector3(-16.7, 3.4, 3.0), WARM, 1.5, 9.0, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.4, "shadow": true})
	z.omni(Vector3(-16.7, 3.4, -7.0), WARM, 1.0, 8.0, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.4})
	z.probe(Vector3(-16.7, 2.5, 0.0), Vector3(8.9, 5.3, 24.3), {"interior": true, "box": true, "off": Vector3(0.6, -0.6, 2.0)})
	_stars(k)
	_camp(z, k)
	_boat(z, k)
	_nest(z, k)
	_toys(z, k)
	z.thing({"id": "harem.princes.wall", "p": Vector3(-12.5, 1.5, -3.6), "kind": "look", "reach": 5.0})
	z.thing({"id": "harem.princes.sun", "p": Vector3(-20.9, 3.2, -8.0), "kind": "look", "reach": 7.0})


## stars of paper on threads, and what they have been joined up into: a duck, a beast with nine legs, the Sultan
static func _stars(k: Cd) -> void:
	if not k.has_part("paper_star"):
		var p := k.piece("paper_star", 30.0)
		for s: float in [-1.0, 1.0]:
			for i in 10:
				var a0 := TAU * i / 10.0
				var a1 := TAU * (i + 1) / 10.0
				var r0 := 0.115 if i % 2 == 0 else 0.046
				var r1 := 0.115 if i % 2 == 1 else 0.046
				p.face("pp.#f6e9b8" if (i + int(s)) % 2 else "pp.#efd98a", PackedVector3Array([Vector3(sin(a0) * r0, cos(a0) * r0, 0), Vector3(sin(a1) * r1, cos(a1) * r1, 0), Vector3(0, 0, s * 0.030)]), Vector3(sin((a0 + a1) * 0.5) * 0.4, cos((a0 + a1) * 0.5) * 0.4, s))
	var at: Array = []
	for i in 58:
		var p := Vector3(-20.4 + 7.4 * fposmod(i * 0.7548777, 1.0), 3.55 + 1.15 * fposmod(i * 0.5698403, 1.0), -11.4 + 22.8 * fposmod(i * 0.6180340, 1.0))
		at.append(p)
		k.put("paper_star", Transform3D(Basis(Vector3.UP, i * 1.9) * Basis(Vector3.BACK, 0.2 * sin(i)), p))
		k.tube("mu.wh", PackedVector3Array([p + Vector3(0, 0.10, 0), Vector3(p.x, 5.0, p.z)]), 0.0022, 3)
	var near: Array = []
	for i in at.size():      # (each to the two nearest that come after it, and not all)
		var l: Array = []
		for j in range(i + 1, at.size()):
			l.append([(at[i] as Vector3).distance_to(at[j]), j])
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for q in mini(2 if i % 3 else 1, l.size()):
			if float(l[q][0]) < 2.4:
				near.append([i, l[q][1]])
	for q: Array in near:
		k.tube("wo.#c9202c", PackedVector3Array([at[q[0]], at[q[1]]]), 0.0035, 3)


## the eldest is a general: a folding bed, a lantern, a map of the garden, and a curtain that says what it says. Under his pillow is somebody small
static func _camp(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(-19.45, 0.0, 9.35)))
	for s: float in [-1.0, 1.0]:
		k.tube("maho", PackedVector3Array([Vector3(s * 0.45, 0.42, -1.02), Vector3(s * 0.45, 0.42, 1.02)]), 0.024, 8, true)
		for w: float in [-0.8, 0.0, 0.8]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.46, 0.0, w - 0.02), Vector3(-s * 0.44, 0.41, w + 0.02)]), 0.017, 7, true)
	k.put(Parts.cushion(k, "bu.#8a8a5a", 0.92, 2.04, 0.09, "bu.#8a8a5a"), Transform3D(Basis.IDENTITY, Vector3(0, 0.40, 0)))
	k.put(Parts.cushion(k, "wo.#5a6a4a", 0.94, 1.30, 0.10, "wo.#c9202c"), Transform3D(Basis.IDENTITY, Vector3(0, 0.475, -0.34)))
	k.put(Parts.cushion(k, "mu.wh", 0.62, 0.36, 0.14, "mu.wh"), Transform3D(Basis(Vector3.UP, 0.08) * Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.50, 0.74)))
	k.sol_box(-0.5, 0.0, -1.05, 0.5, 0.55, 1.05)
	k.push(Transform3D(Basis(Vector3.UP, 2.6), Vector3(0.24, 0.50, 0.62)))      # it has a knitted shell and one button eye
	k.push(Transform3D(Basis.from_scale(Vector3(1, 0.7, 1.25)), Vector3(0, 0.03, 0)))
	k.ball("wo.#c98a5a", Vector3.ZERO, 0.075, 12)
	k.pop()
	k.ball("wo.#8a6a4a", Vector3(0, 0.025, 0.105), 0.032, 10)
	k.ball("gz.bk", Vector3(0.022, 0.038, 0.126), 0.007, 7)
	k.pop()
	k.pop()
	# the curtain: on a rail round the corner, half drawn
	var y := 2.35
	k.tube("iron", PackedVector3Array([Vector3(-21.0, y, 7.55), Vector3(-18.0, y, 7.55), Vector3(-17.7, y, 7.75), Vector3(-17.7, y, 12.0)]), 0.016, 7)
	k.tube("iron", PackedVector3Array([Vector3(-17.8, y, 7.60), Vector3(-17.8, 5.0, 7.60)]), 0.010, 6)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-19.35, 0.0, 7.55)))
	Parts.cloth(k, "wo.#5a6a4a", 2.9, 2.28, 60, 8, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 2.9, 2.32 - 2.28 * v, 0.055 * sin(u * 62.0) * (0.6 + 0.4 * v)), true, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-17.7, 0.0, 10.9)))
	Parts.cloth(k, "wo.#5a6a4a", 2.0, 2.28, 44, 8, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 2.0, 2.32 - 2.28 * v, 0.060 * sin(u * 50.0) * (0.6 + 0.4 * v)), true, true)
	k.pop()
	# a hand, held up; it means what it means everywhere
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.05), Vector3(-19.2, 1.30, 7.47)))
	k.bx("pt.wh", -0.24, 0.0, -0.012, 0.24, 0.50, 0.012, 0.004)
	var red := "pt.#c9202c"
	k.plate(red, Cd.moved(Cd.ring(20, 0.095), v2(0, 0.17)), 0.016)
	for i in 5:
		var a: float = [1.02, 0.34, 0.08, -0.16, -0.40][i]
		k.push(Transform3D(Basis(Vector3.BACK, a), Vector3(0, 0.17, 0)))
		var l: float = [0.17, 0.225, 0.245, 0.23, 0.195][i]
		k.plate(red, PackedVector2Array([v2(-0.021, 0.05), v2(0.021, 0.05), v2(0.021, l - 0.02), v2(0.013, l - 0.004), v2(0.0, l), v2(-0.013, l - 0.004), v2(-0.021, l - 0.02)]), 0.0165 + 0.0004 * i)
		k.pop()
	k.tube("rope", PackedVector3Array([Vector3(-0.2, 0.49, 0), Vector3(0, 1.0, -0.05), Vector3(0.2, 0.49, 0)]), 0.004, 5)
	k.pop()
	# his table: a drum with the map on it, a sword of lath
	k.put(Parts.drum(k, 0.34, 0.50, "lq.#2c3f78"), Transform3D(Basis.IDENTITY, Vector3(-18.25, 0.0, 8.55)))
	k.sol_cyl(Vector3(-18.25, 0, 8.55), 0.34, 0.5)
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(-18.25, 0.505, 8.55)))
	k.flat("pp.#ecdcae", Cd.rect2(-0.24, -0.17, 0.24, 0.17), 0.004, true)
	k.flat("pt.#3f7a50", Cd.rect2(-0.20, -0.13, 0.02, 0.13), 0.0055, true)
	k.flat("pt.#3f8fa8", Cd.moved(Cd.ring(18, 0.06), v2(0.11, 0.02)), 0.0055, true)
	k.tube("pt.#c9202c", PackedVector3Array([Vector3(-0.18, 0.008, 0.10), Vector3(-0.04, 0.008, 0.0), Vector3(0.05, 0.008, 0.06), Vector3(0.18, 0.008, -0.10)]), 0.003, 4)
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(-20.2, 0.0, 11.75)))
	k.bx("wood", -0.022, 0.16, -0.008, 0.022, 0.98, 0.008, 0.006)
	k.bx("wood", -0.11, 0.15, -0.014, 0.11, 0.19, 0.014, 0.006)
	k.tube("wood", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.16, 0)]), 0.015, 7, true)
	k.pop()
	z.thing({"id": "harem.princes.camp", "p": Vector3(-19.4, 0.8, 9.3), "kind": "sit", "reach": 2.2})
	z.thing({"id": "harem.princes.sign", "p": Vector3(-19.2, 1.5, 7.4), "kind": "read", "reach": 3.0})
	z.thing({"id": "harem.princes.pillow", "p": Vector3(-19.2, 0.6, 9.95), "kind": "look", "reach": 1.8})


## the second goes to sea every night: a boat on four ropes, with a sail made out of a sheet
static func _boat(z: Node3D, k: Cd) -> void:
	var c := Vector3(-18.6, 0.62, 1.7)
	k.push(Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, 0.02), c))
	var L := 1.42
	var beam := func(t: float) -> float: return 0.58 * pow(maxf(0.0, 1.0 - pow(absf(t), 2.4)), 0.7)      # t -1..1 along it
	var sheer := func(t: float) -> float: return 0.50 + 0.20 * t * t
	for inn in 2:
		var rows: Array = []
		for i in 25:
			var t := -1.0 + 2.0 * i / 24.0
			var row := PackedVector3Array()
			for j in 13:
				var a := PI * j / 12.0
				var b: float = beam.call(t)
				var h: float = sheer.call(t)
				var keel := 0.02 + 0.22 * pow(absf(t), 3.0)
				row.append(Vector3(cos(a) * (b - 0.02 * inn), lerpf(h, keel + 0.02 * inn, pow(sin(a), 0.6)), t * L))
			rows.append(row)
		k.sheet("lq.#a33526" if inn == 0 else "plank", rows, false, -1.0 if inn == 0 else 1.0)
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 25:
			var t := -1.0 + 2.0 * i / 24.0
			l.append(Vector3(s * (float(beam.call(t)) - 0.008), sheer.call(t), t * L))
		k.tube("pt.wh", l, 0.024, 8, true)
		k.ball("pt.wh", Vector3(s * 0.44, 0.47, 1.02), 0.052, 12, 0.9)      # she has eyes, of course
		k.ball("obs", Vector3(s * 0.485, 0.475, 1.03), 0.026, 10)
	k.put(Parts.cushion(k, "wo.#e6d8bb", 0.92, 2.1, 0.20, "wo.#e6d8bb"), Transform3D(Basis.IDENTITY, Vector3(0, 0.16, 0)))
	k.put(Parts.cushion(k, "wo.#2c5a8c", 0.94, 1.30, 0.13, "wo.#e6d8bb"), Transform3D(Basis.IDENTITY, Vector3(0, 0.33, 0.30)))
	k.put(Parts.cushion(k, "mu.wh", 0.56, 0.34, 0.14, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0.34, -0.82)))
	k.tube("wood", PackedVector3Array([Vector3(0, 0.10, 0.62), Vector3(0, 2.55, 0.62)]), 0.026, 8, true)
	k.tube("wood", PackedVector3Array([Vector3(-0.95, 2.30, 0.62), Vector3(0.95, 2.36, 0.62)]), 0.018, 7, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0.66)))
	Parts.cloth(k, "mu.wh", 1.7, 1.35, 14, 12, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * 1.74, 2.30 + 0.05 * u - 1.35 * v, 0.24 * sin(PI * v) * sin(PI * u) + 0.012 * sin(u * 30.0)), true, true)
	k.pop()
	var ring_ := PackedVector3Array()      # (there is a blot on the sail. It is a whale)
	for i in 17:
		var a := TAU * i / 16.0
		ring_.append(Vector3(0.10 + cos(a) * 0.26, 1.66 + sin(a) * 0.13, 0.885 + 0.02 * cos(a)))
	k.tube("pt.#2b62c4", ring_, 0.009, 5)
	k.tube("pt.#2b62c4", PackedVector3Array([Vector3(-0.15, 1.68, 0.88), Vector3(-0.30, 1.80, 0.83), Vector3(-0.30, 1.58, 0.83), Vector3(-0.15, 1.64, 0.88)]), 0.009, 5)
	for s: float in [-1.0, 1.0]:
		for t: float in [-0.62, 0.62]:
			var a := Vector3(s * float(beam.call(t)), sheer.call(t), t * L)
			k.tube("rope", PackedVector3Array([a, Vector3(s * 0.52, 5.0 - c.y, t * L)]), 0.012, 6)
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 1.1), Vector3(0.62, 0.30, -0.2)))      # one oar
	k.tube("wood", PackedVector3Array([Vector3(0, -0.6, 0), Vector3(0, 0.75, 0)]), 0.016, 7, true)
	k.plate("wood", PackedVector2Array([v2(-0.055, -0.95), v2(0.055, -0.95), v2(0.05, -0.62), v2(-0.05, -0.62)]), 0.006)
	k.plate("wood", PackedVector2Array([v2(-0.055, -0.95), v2(0.055, -0.95), v2(0.05, -0.62), v2(-0.05, -0.62)]), -0.006, {"back": true})
	k.pop()
	k.pop()
	k.sol_box(c.x - 0.55, 0.3, c.z - 1.35, c.x + 0.55, 1.15, c.z + 1.35)
	# the sea under it, and what swims there
	var l := PackedVector2Array()
	for i in 44:
		var a := TAU * i / 44.0
		l.append(v2(c.x + 0.1, c.z) + v2(cos(a) * 1.55, sin(a) * 2.15) * (1.0 + 0.06 * sin(a * 5.0)))
	k.flat("rp.#1f5f8c", l, 0.012, true)
	k.flat("rp.#3f93a8", Cd.scaled(l, 0.72, v2(c.x + 0.1, c.z)), 0.0155, true)
	for i in 9:
		var a := TAU * i / 9.0 + 0.3
		k.push(Transform3D(Basis(Vector3.UP, -a + 0.6 * sin(i * 2.0)), Vector3(c.x + 0.1 + cos(a) * 1.05, 0.02, c.z + sin(a) * 1.50)))
		var f := PackedVector2Array([v2(0.13, 0.0), v2(0.06, 0.055), v2(-0.05, 0.035), v2(-0.13, 0.065), v2(-0.11, 0.0), v2(-0.13, -0.065), v2(-0.05, -0.035), v2(0.06, -0.055)])
		k.flat(["pp.#d23b2f", "pp.#f0b51e", "pp.#f4f1e8", "pp.#e2679a"][i % 4], f, 0.004, true)
		k.flat("pt.bk", Cd.moved(Cd.ring(8, 0.010), v2(0.075, 0.012)), 0.006, true)
		k.pop()
	k.sb("wood", c.x + 0.80, 0.0, c.z - 1.5, c.x + 1.20, 0.22, c.z - 1.1, 0.01)      # a step to go aboard by
	z.thing({"id": "harem.princes.boat", "p": c + Vector3(0, 0.6, 0), "kind": "sit", "reach": 2.4})


## and the smallest is a bird. It was thought that it would pass
static func _nest(z: Node3D, k: Cd) -> void:
	var c := Vector3(-19.0, 0.0, -8.2)
	k.push(Transform3D(Basis.IDENTITY, c))
	for i in 190:
		var a := i * 2.39996
		var h := 0.05 + 0.40 * fposmod(i * 0.618, 1.0)
		var r := 0.86 + 0.30 * h + 0.10 * sin(i * 1.7)
		var d := Vector3(cos(a), 0, sin(a))
		var t := Vector3(-d.z, 0, d.x)
		var l := 0.34 + 0.16 * sin(i * 2.9)
		k.tube(["bark.c", "wood", "beam", "hay", "bark.o"][i % 5], PackedVector3Array([d * (r + 0.07) - t * l + Vector3(0, h - 0.05, 0), d * r + Vector3(0, h, 0), d * (r + 0.05) + t * l + Vector3(0, h + 0.08 * sin(i * 3.3), 0)]), [0.010, 0.014, 0.006], 5)
	k.lathe("wo.#d9b35c", PackedVector2Array([v2(0.90, 0.36), v2(0.78, 0.26), v2(0.60, 0.20), v2(0.0, 0.17)]), 36, 0.0, TAU, true)
	k.lathe("bark.c", PackedVector2Array([v2(0.88, 0.0), v2(1.02, 0.18), v2(1.06, 0.34)]), 36)
	for q: Array in [[0.30, -0.35, "gz.#a9d3cf"], [0.52, -0.12, "gz.#e6d2b0"], [0.18, -0.58, "gz.#c9dbe6"]]:
		k.push(Transform3D(Basis(Vector3.BACK, 0.5) * Basis.from_scale(Vector3(1, 1.32, 1)), Vector3(q[0], 0.36, q[1])))
		k.ball(q[2], Vector3.ZERO, 0.145, 18)
		k.pop()
	k.put(Parts.cushion(k, "wo.#c9786a", 0.90, 0.80, 0.18, "wo.#e6d8bb"), Transform3D(Basis(Vector3.UP, 0.6), Vector3(-0.22, 0.20, 0.26)))
	for i in 14:      # feathers, from several people's pillows
		var a := i * 2.1
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 1.3), Vector3(cos(a) * (0.5 + 0.09 * i), 0.36 if i < 8 else 0.012, sin(a) * (0.5 + 0.09 * i))))
		k.plate("sk.wh", PackedVector2Array([v2(0, 0), v2(0.022, 0.04), v2(0.020, 0.11), v2(0, 0.15), v2(-0.020, 0.11), v2(-0.022, 0.04)]), 0.0)
		k.pop()
	k.pop()
	k.sol_cyl(c, 1.12, 0.42)
	z.thing({"id": "harem.princes.nest", "p": c + Vector3(0, 0.5, 0), "kind": "sit", "reach": 2.4})


static func _toys(z: Node3D, k: Cd) -> void:
	# the citadel in blocks, half a metre high. The cat has taken it
	k.push(Transform3D(Basis(Vector3.UP, 0.35), Vector3(-14.6, 0.0, 4.9)))
	k.flat("rp.#c9a86a", Cd.ring(8, 1.30, Vector2.ZERO, PI / 8.0), 0.010, true)
	var hue := ["lq.#a33526", "pt.wh", "lq.#cf9a3a", "lq.#2b62c4", "lq.#2f7a5c"]
	for i in 30:
		var a := TAU * i / 30.0
		if absf(sin(a * 0.5 + 0.0)) < 0.10:
			continue
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.95, 0.012, sin(a) * 0.95)))
		k.bx(hue[i % 5], -0.045, 0.0, -0.09, 0.045, 0.11, 0.09, 0.006)
		if i % 2:
			k.bx(hue[(i * 3) % 5], -0.04, 0.11, -0.05, 0.04, 0.19, 0.05, 0.006)
		if i % 6 == 0:
			k.lathe_at(hue[(i / 6) % 5], v2(0, 0), PackedVector2Array([v2(0.055, 0.19), v2(0.055, 0.34), v2(0.075, 0.345), v2(0.0, 0.46)]), 14)
		k.pop()
	for q: Array in [[-0.42, 0.40, 0.10, 0.30], [0.36, 0.46, 0.08, 0.38], [0.46, -0.30, 0.09, 0.26], [-0.50, -0.34, 0.11, 0.22]]:
		k.bx(hue[int(absf(float(q[0])) * 50.0) % 5], float(q[0]) - float(q[2]), 0.012, float(q[1]) - float(q[2]), float(q[0]) + float(q[2]), q[3], float(q[1]) + float(q[2]), 0.008)
		k.lathe_at("pt.wh", v2(q[0], q[1]), PackedVector2Array([v2(float(q[2]) * 0.86, float(q[3])), v2(float(q[2]) * 0.80, float(q[3]) + 0.05), v2(float(q[2]) * 0.4, float(q[3]) + 0.09), v2(0.0, float(q[3]) + 0.14)]), 16)
	k.put(Street._cat(k, 0), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.0, 0.014, 0.02)))
	k.sol_cyl(Vector3.ZERO, 1.0, 0.25)
	k.pop()
	# seven beasts on wheels, in a row, on a string; the last is a real one's cousin, on rockers
	for i in 7:
		var p := Vector3(-14.0 - 0.10 * sin(i * 1.3), 0.0, -9.2 + 0.62 * i)
		k.push(Transform3D(Basis(Vector3.UP, PI + 0.10 * sin(i * 2.0)), p))
		k.bx("wood", -0.13, 0.07, -0.20, 0.13, 0.09, 0.20, 0.004)
		for s: float in [-1.0, 1.0]:
			for w: float in [-0.13, 0.13]:
				k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * s), Vector3(s * 0.135, 0.05, w)))
				k.lathe("lq.#a33526", PackedVector2Array([v2(0.05, 0.0), v2(0.05, 0.016), v2(0.018, 0.020), v2(0.0, 0.020)]), 14)
				k.pop()
		k.push(Transform3D(Basis.from_scale(Vector3(0.86, 0.80, 1.05)), Vector3(0, 0.17, -0.02)))
		k.ball(["lq.#cf9a3a", "lq.#2b62c4", "pt.wh", "lq.#2f7a5c", "lq.#7a3a86", "lq.#e2679a", "lq.#a33526"][i], Vector3.ZERO, 0.135, 16)
		k.pop()
		k.ball("wood", Vector3(0, 0.145, 0.165), 0.048, 12)
		for s: float in [-1.0, 1.0]:
			k.ball("obs", Vector3(s * 0.026, 0.165, 0.202), 0.008, 7)
		k.tube("rope", PackedVector3Array([Vector3(0, 0.09, 0.20), Vector3(0, 0.03, 0.32), Vector3(0, 0.09, 0.42)]), 0.004, 4)
		k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -0.9), Vector3(-15.6, 0.0, -10.3)))
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 17:
			var a := lerpf(-0.62, 0.62, i / 16.0)
			l.append(Vector3(s * 0.30, 1.42 - cos(a) * 1.40, sin(a) * 1.40))
		k.tube("lq.#a33526", l, 0.030, 8, true)
		for w: float in [-0.38, 0.38]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.30, 0.08, w), Vector3(s * 0.22, 0.34, w * 0.8)]), 0.024, 7)
	k.pop()
	k.put(Parts.glyptodont(k, 1.15, "wo.#b98a5e", "wo.#6d4b33", "wo.#c9202c"), Transform3D(Basis(Vector3.UP, -0.9), Vector3(-15.6, 0.12, -10.3)))
	# where he was at work last: a chair, on it the two largest books in the house, and what he works with
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(-13.15, 0.0, -5.0)))
	k.bx("maho", -0.22, 0.40, -0.22, 0.22, 0.45, 0.22, 0.01)
	for s: float in [-1.0, 1.0]:
		for w: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.19, 0.0, w * 0.19), Vector3(s * 0.18, 0.41 if s > 0.0 else 0.92, w * 0.18)]), 0.018, 7, true)
	k.bx("maho", -0.20, 0.70, -0.20, -0.17, 0.90, 0.20, 0.01)
	k.bx("le.cr", -0.18, 0.45, -0.20, 0.18, 0.56, 0.16, 0.01)
	k.bx("le.gr", -0.16, 0.56, -0.17, 0.19, 0.66, 0.18, 0.01)
	k.sol_box(-0.25, 0.0, -0.25, 0.25, 0.6, 0.25)
	k.pop()
	var wax := ["wax.#d23b2f", "wax.#2b62c4", "wax.#f0b51e", "wax.#2f9a4a", "wax.#e2679a", "wax.#7a3fa8", "wax.#1b1a1f", "wax.#f4f1e8"]
	for i in 15:
		var a := i * 2.4
		var p := Vector3(-13.35 - 0.42 * fposmod(i * 0.618, 1.0), 0.017, -4.2 + 1.7 * fposmod(i * 0.755, 1.0))
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI * 0.5), p))
		k.lathe(["pt.#d23b2f", "pt.#2b62c4", "pt.#f0b51e", "pt.#2f9a4a", "pt.#e2679a", "pt.#7a3fa8", "pt.#1b1a1f", "pt.#f4f1e8"][i % 8], PackedVector2Array([v2(0.0, -0.075), v2(0.016, -0.073), v2(0.016, 0.055), v2(0.007, 0.075), v2(0.0, 0.077)]), 10)
		k.pop()
	assert(wax.size() == 8)
	k.bx("wood", -13.75, 0.0, -2.45, -13.35, 0.12, -2.15, 0.01)
	# a kite waits for the wind, and there is a rug one can run round
	k.flat("rp.#a8452f", Cd.moved(Cd.ring(40, 1.75), v2(-15.2, -1.4)), 0.012, true)
	k.band("rp.#e6d8bb", Cd.moved(Cd.ring(40, 1.60), v2(-15.2, -1.4)), Cd.moved(Cd.ring(40, 1.42), v2(-15.2, -1.4)), 0.015, true)
	k.band("rp.#2c5a8c", Cd.moved(Cd.ring(40, 1.10), v2(-15.2, -1.4)), Cd.moved(Cd.ring(40, 0.72), v2(-15.2, -1.4)), 0.015, true)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, 0.2), Vector3(-12.72, 0.05, 9.9)))
	k.plate("sk.sf", PackedVector2Array([v2(0, 0), v2(0.52, 0.72), v2(0, 1.50)]), 0.0)
	k.plate("sk.cr", PackedVector2Array([v2(0, 0), v2(0, 1.50), v2(-0.52, 0.72)]), 0.0)
	k.tube("wood", PackedVector3Array([Vector3(0, 0, 0.008), Vector3(0, 1.5, 0.008)]), 0.008, 5)
	k.tube("wood", PackedVector3Array([Vector3(-0.52, 0.72, 0.008), Vector3(0.52, 0.72, 0.008)]), 0.007, 5)
	k.pop()
	# marbles, where somebody will step on them
	for i in 11:
		k.ball(["gz.tq", "gz.cr", "gz.go", "gz.vi", "gz.gr"][i % 5], Vector3(-16.4 + 0.42 * sin(i * 2.4), 0.022, 6.9 + 0.36 * cos(i * 1.7)), 0.019, 10)
	z.thing({"id": "harem.princes.citadel", "p": Vector3(-14.6, 0.5, 4.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.princes.beasts", "p": Vector3(-14.0, 0.3, -7.4), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.princes.rocker", "p": Vector3(-15.6, 0.8, -10.3), "kind": "sit", "reach": 2.2})
	z.thing({"id": "harem.princes.crayons", "p": Vector3(-13.5, 0.1, -3.4), "kind": "take", "reach": 2.0})
	z.thing({"id": "harem.princes.chair", "p": Vector3(-13.15, 0.7, -5.0), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.princes.stars", "p": Vector3(-16.5, 3.8, 1.0), "kind": "look", "reach": 7.0})
