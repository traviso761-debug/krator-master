extends RefCounted
## WHAT GOES ON ON THE ROOFS (2026-12-25, PLAN.md 2a). A flat roof is the best room of a house in this country, and the driest: peppers, apricots, tea and maize lie
## out on cloths, quilts are aired, whoever is hot sleeps there, and from every corner a string of flags goes to the next. Seen from the terraces and the walls the
## roofs are the citadel's second garden. `life(z, r, y, seed, o)` fills a deck r at height y; everything on it can be carried up by its hatch.
const Cd := preload("res://citadel/cd_kit.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const FAR := 240.0
const FRUIT := ["6e2018", "a8642c", "b58a3c", "2c1c22", "cbbd98", "94702f", "474c33", "6e3a2c"]      # peppers, apricots, maize, raisins, curd, barley, tea, rosehips
const CANVAS := ["mu.#b9ad94", "mu.#8f7f66", "mu.#4a5a74"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## o: keep: [Rect2…] what stands there already; cell: how far apart things are; fill: how full it is, 0..1; kinds: what may stand there, repeated as often as it is likely;
## hatch: false = no stair-house; hue: the awnings'
static func life(z: Node3D, r: Rect2, y: float, sd: int, o := {}) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 7000 + sd
	var cell: float = o.get("cell", 4.3)
	var kinds: Array = o.get("kinds", ["dry", "dry", "dry", "line", "line", "shade", "pots", "pots", "bed", "catch", "cist", "chim", "flags", "birds"])
	var keep: Array = o.get("keep", [])
	var nx := maxi(1, int(r.size.x / cell))
	var nz := maxi(1, int(r.size.y / cell))
	var bag: Array = []
	var todo: bool = o.get("hatch", true)
	for i in nx:
		for j in nz:
			var c := v2(r.position.x + r.size.x * (i + 0.5) / nx, r.position.y + r.size.y * (j + 0.5) / nz)
			var free := true
			for q: Rect2 in keep:
				if q.grow(1.6).has_point(c):
					free = false
			if not free:
				continue
			if todo and rng.randf() < 0.2:
				todo = false
				k.put(_hatch(k), Transform3D(Basis(Vector3.UP, PI * 0.5 * (rng.randi() % 4)), Vector3(c.x, y, c.y)))
				k.sol_box(c.x - 1.0, y, c.y - 1.0, c.x + 1.0, y + 2.3, c.y + 1.0)
				continue
			if rng.randf() > float(o.get("fill", 0.62)):
				continue
			if bag.is_empty():
				bag = kinds.duplicate()
				for a in range(bag.size() - 1, 0, -1):
					var b := rng.randi() % (a + 1)
					var t: Variant = bag[a]
					bag[a] = bag[b]
					bag[b] = t
			var kind: String = bag.pop_back()
			var p := Vector3(c.x + rng.randf_range(-0.4, 0.4), y, c.y + rng.randf_range(-0.4, 0.4))
			var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 * (rng.randi() % 4) + rng.randf_range(-0.07, 0.07)), p)
			match kind:
				"dry":
					for q in 2 + rng.randi() % 2:
						k.put(_dry(k, FRUIT[rng.randi() % FRUIT.size()]), fr * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)), Vector3(-1.15 + 1.45 * q, 0.01, rng.randf_range(-0.2, 0.2))))
				"line":
					k.put(_line(k, rng.randi() % 5), fr)
				"shade":
					k.put(_shade(k, rng.randi() % 3), fr)
				"pots":
					for q in 3 + rng.randi() % 2:
						var s := fr * Vector3(-1.1 + 0.85 * q, 0.0, 0.35 * (q % 2))
						Garden.pot(z, s, ["snow", "firelily", "osmanthus", "penst", "berry", "iris", "trumpet"][rng.randi() % 7], rng.randf_range(0.36, 0.56), ["cu.#7d4a30", "cu.#6d5236", "gz.#22324e", "cu.#7d4a30"][rng.randi() % 4], "cu.#54402f", 0.8, false)
				"bed":
					k.put(_bed(k, ["5a2620", "2c3a54", "4a3a2e", "6d5a34"][rng.randi() % 4]), fr)
				"catch":
					k.put(_catch(k), Transform3D(Basis.IDENTITY, p))
				"cist":
					k.put(_cistern(k), fr)
				"chim":
					k.put(_chimneys(k), fr)
					if rng.randf() < 0.5:
						Garden.steam(z, p + Vector3(0, 2.0, 0), 0.2, {"n": 12, "size": 1.6, "up": 0.9, "a": 0.10, "life": 5.0, "col": Color(0.70, 0.68, 0.66), "far": 170.0})
				"birds":
					k.put(_loft(k), fr)
				"flags":
					var h := 4.2
					k.tube("beam.k", PackedVector3Array([p, p + Vector3(0, h, 0)]), 0.045, 6)
					for q in 2:
						var a := rng.randf() * TAU
						var e := Vector3(clampf(p.x + cos(a) * 9.0, r.position.x + 0.3, r.end.x - 0.3), y + 0.9, clampf(p.z + sin(a) * 9.0, r.position.y + 0.3, r.end.y - 0.3))
						Garden.flags(k, p + Vector3(0, h - 0.1, 0), e, 0.7, 0.42)
						k.tube("beam.k", PackedVector3Array([Vector3(e.x, y, e.z), e + Vector3(0, 0.05, 0)]), 0.03, 5)


## fruit, grain or peppers, drying on a cloth
static func _dry(k: Cd, hue: String) -> String:
	var nm := "dry_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, FAR)
	p.bx("mu.cm", -0.70, 0.0, -1.12, 0.70, 0.012, 1.12, 0.0, "b")
	p.bx("rp.#" + hue, -0.58, 0.008, -1.0, 0.58, 0.075, 1.0, 0.06, "b")
	return nm


static func _line(k: Cd, j: int) -> String:
	var nm := "airing_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, FAR)
	for s: float in [-1.8, 1.8]:
		p.tube("beam.k", PackedVector3Array([Vector3(s, 0, 0), Vector3(s, 2.35, 0)]), 0.045, 6)
		p.bx("cu.gy", s - 0.2, 0.0, -0.2, s + 0.2, 0.22, 0.2, 0.02, "b")
	p.tube("rope", PackedVector3Array([Vector3(-1.8, 2.28, 0), Vector3(0, 2.16, 0), Vector3(1.8, 2.28, 0)]), 0.012, 4)
	var what: Array = [["wo.#5a3428", "mu.cm", "mu.wh"], ["mu.wh", "wo.#2c3a54"], ["mu.wh", "mu.cm", "mu.wh"], ["wo.#4a3a2e", "mu.wh", "wo.#6d5a40"], ["mu.cm", "mu.#3a4a63", "mu.wh"]][j]
	var w := 3.2 / what.size()
	for i in what.size():
		var x := -1.6 + w * (i + 0.5)
		var h: float = [1.45, 1.2, 1.55][(i + j) % 3]
		Parts.cloth(p, what[i], w * 0.9, h, 4, 3, func(u: float, v: float) -> Vector3: return Vector3(x + (u - 0.5) * w * 0.9, 2.21 - 0.05 * (1.0 - absf(x) / 1.8) - v * h, 0.03 + 0.03 * sin(u * 7.0 + i) * v), true, true)
	return nm


static func _shade(k: Cd, j: int) -> String:
	var nm := "rooftent_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, FAR)
	for sx: float in [-1.7, 1.7]:
		for sz: float in [-1.35, 1.35]:
			p.tube("beam.k", PackedVector3Array([Vector3(sx, 0, sz), Vector3(sx, 2.35 if sz < 0.0 else 2.15, sz)]), 0.040, 6)
	Parts.cloth(p, CANVAS[j], 3.5, 2.8, 12, 8, func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 3.5
		return Vector3(x, 2.38 - 0.20 * v - 0.55 * v * (1.0 - v) - 0.10 * (1.0 - 4.0 * (x / 3.5) * (x / 3.5)) - 0.015 * sin(u * 23.0) * sin(v * PI), (v - 0.5) * 2.8), true, true)
	p.bx("rp.#4a2a22", -1.3, 0.0, -0.95, 1.3, 0.018, 0.95, 0.0, "b")
	for s: float in [-0.7, 0.7]:
		p.bx("wo.#4a3a2e" if s < 0.0 else "wo.#2c3a54", s - 0.32, 0.016, -0.72, s + 0.32, 0.18, -0.12, 0.07, "b")
	p.lathe_at("copp", v2(0.0, 0.42), PackedVector2Array([v2(0.0, 0.05), v2(0.30, 0.06), v2(0.33, 0.10), v2(0.30, 0.09), v2(0.0, 0.08)]), 16)
	p.lathe_at("cu.#7d4a30", v2(0.05, 0.42), PackedVector2Array([v2(0.05, 0.09), v2(0.09, 0.15), v2(0.05, 0.25), v2(0.03, 0.30), v2(0.0, 0.30)]), 12)
	return nm


static func _bed(k: Cd, hue: String) -> String:
	var nm := "roofbed_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, FAR)
	for sx: float in [-0.46, 0.46]:
		for sz: float in [-1.0, 1.0]:
			p.lathe_at("wal", v2(sx, sz), PackedVector2Array([v2(0.035, 0.0), v2(0.05, 0.1), v2(0.035, 0.3), v2(0.05, 0.44), v2(0.0, 0.47)]), 8)
	p.bx("beam.k", -0.48, 0.27, -1.02, 0.48, 0.34, 1.02, 0.01)
	p.bx("mu.cm", -0.45, 0.33, -0.98, 0.45, 0.45, 0.98, 0.05, "b")
	p.bx("wo.#" + hue, -0.50, 0.30, -0.35, 0.50, 0.49, 1.03, 0.05, "b")
	p.bx("mu.cm", -0.33, 0.44, -0.95, 0.33, 0.57, -0.62, 0.05, "b")
	return nm


## a wind-catcher: it turns its four mouths to whatever breeze there is and sends it down into the house
static func _catch(k: Cd) -> String:
	if k.has_part("windcatch"):
		return "windcatch"
	var p := k.piece("windcatch", 400.0)
	p.bx("pt.wh", -0.85, 0.0, -0.85, 0.85, 1.5, 0.85, 0.02, "b")
	p.bx("cu.bk", -0.95, 1.5, -0.95, 0.95, 1.62, 0.95, 0.02)
	for sx: float in [-0.72, 0.72]:
		for sz: float in [-0.72, 0.72]:
			p.bx("beam.k", sx - 0.13, 1.62, sz - 0.13, sx + 0.13, 3.1, sz + 0.13, 0.0, "b")
	for a in 4:
		p.push(Transform3D(Basis(Vector3.UP, a * PI * 0.5), Vector3.ZERO))
		p.quad("blk", Vector3(-0.6, 1.62, 0.35), Vector3(0.6, 1.62, 0.35), Vector3(0.6, 3.1, 0.35), Vector3(-0.6, 3.1, 0.35), Vector3.BACK)
		for x: float in [-0.3, 0.0, 0.3]:
			p.bx("pt.wh", x - 0.045, 1.62, 0.34, x + 0.045, 3.1, 0.78, 0.0, "bn")
		p.pop()
	p.bx("cu.bk", -1.0, 3.1, -1.0, 1.0, 3.24, 1.0, 0.02)
	p.bx("pt.wh", -0.7, 3.24, -0.7, 0.7, 3.5, 0.7, 0.0, "b")
	p.bx("pt.wh", -0.4, 3.5, -0.4, 0.4, 3.78, 0.4, 0.0, "b")
	return "windcatch"


static func _cistern(k: Cd) -> String:
	if k.has_part("rooftank"):
		return "rooftank"
	var p := k.piece("rooftank", FAR)
	for sx: float in [-0.5, 0.5]:
		for sz: float in [-0.5, 0.5]:
			p.bx("beam.k", sx - 0.06, 0.0, sz - 0.06, sx + 0.06, 0.9, sz + 0.06, 0.0, "b")
	p.bx("beam.k", -0.68, 0.9, -0.68, 0.68, 0.98, 0.68, 0.01)
	p.lathe("copp.o", PackedVector2Array([v2(0.60, 0.98), v2(0.64, 1.2), v2(0.64, 2.05), v2(0.58, 2.2), v2(0.0, 2.42)]), 20)
	for y: float in [1.2, 1.62, 2.05]:
		p.lathe("bron", PackedVector2Array([v2(0.645, y - 0.03), v2(0.668, y), v2(0.645, y + 0.03)]), 20)
	p.tube("bron", PackedVector3Array([Vector3(0.6, 1.08, 0), Vector3(0.82, 1.08, 0), Vector3(0.82, 0.0, 0)]), 0.035, 6)
	return "rooftank"


static func _chimneys(k: Cd) -> String:
	if k.has_part("chimneys"):
		return "chimneys"
	var p := k.piece("chimneys", 400.0)
	p.bx("pt.wh", -1.0, 0.0, -0.42, 1.0, 0.8, 0.42, 0.02, "b")
	p.bx("cu.bk", -1.08, 0.8, -0.5, 1.08, 0.9, 0.5, 0.02)
	for q: Array in [[-0.62, 1.95, "cu.#7d4a30"], [0.0, 2.25, "cu.#6d5236"], [0.62, 1.8, "cu.#7d4a30"]]:
		p.lathe_at(q[2], v2(q[0], 0.0), PackedVector2Array([v2(0.22, 0.9), v2(0.17, 1.2), v2(0.15, float(q[1]) - 0.3), v2(0.24, float(q[1]) - 0.18), v2(0.20, float(q[1])), v2(0.12, float(q[1])), v2(0.12, float(q[1]) - 0.3)]), 14)
	return "chimneys"


static func _loft(k: Cd) -> String:
	if k.has_part("birdloft"):
		return "birdloft"
	var p := k.piece("birdloft", FAR)
	for sx: float in [-0.7, 0.7]:
		p.bx("beam.k", sx - 0.06, 0.0, -0.06, sx + 0.06, 1.1, 0.06, 0.0, "b")
	p.bx("pt.wh", -1.0, 1.1, -0.42, 1.0, 2.0, 0.42, 0.01)
	p.bx("cu.bk", -1.1, 2.0, -0.55, 1.1, 2.08, 0.55, 0.01)
	for s: float in [0.0, PI]:
		p.push(Transform3D(Basis(Vector3.UP, s), Vector3.ZERO))
		for i in 10:
			p.lathe_z("blk", Vector3(-0.72 + 0.36 * (i % 5), 1.38 + 0.36 * (i / 5), 0.421), 0.085, 0.006, 10)
		p.bx("beam.k", -0.95, 1.22, 0.42, 0.95, 1.25, 0.60, 0.0)
		p.pop()
	return "birdloft"


## how one comes up: the head of the stair
static func _hatch(k: Cd) -> String:
	if k.has_part("roofstair"):
		return "roofstair"
	var p := k.piece("roofstair", 400.0)
	p.bx("pt.wh", -0.95, 0.0, -1.0, 0.95, 2.3, 1.0, 0.02, "b")
	p.bx("cu.bk", -1.07, 2.3, -1.12, 1.07, 2.42, 1.12, 0.02)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 1.0)))
	p.plate("pt.bk", Cd.outline("trap", 1.25, 2.08, 2), 0.012)
	p.plate("wal", Cd.outline("trap", 0.92, 1.92, 2), 0.028)
	p.pop()
	return "roofstair"
