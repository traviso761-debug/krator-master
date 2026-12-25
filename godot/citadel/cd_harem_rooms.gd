extends RefCounted
## THE CONSORTS (2026-12-24; the princes' room next door is cd_harem_princes.gd).
## The two consorts have the same room. The second's is what one sees after looking at the first's for as long as one can hold one's breath and then shutting one's eyes:
## everything crimson is the green of the sea in it, everything gold is blue, and what was white is black. It is also three paces narrower, and there is one more of
## everything in it. Behind each of the two portraits is a hole in the wall, and it is the same hole. They are the best of friends; it is their maids who do not speak *(p)*.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const Princes := preload("res://citadel/cd_harem_princes.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_consort(z, 0)
	_consort(z, 1)
	Princes.build(z)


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
