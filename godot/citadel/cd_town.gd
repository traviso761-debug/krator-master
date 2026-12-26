extends RefCounted
## THE TOWN, as one sees it over the walls (2026-12-24): in the standalone scene a stand-in for every lot of Erehwon (godot/data/erehwon-city/town-laid.json), in its place
## and of its size: battered, white or the colour of the earth, black windows, a dark band under the roof. In the open world the town itself is there (cd_mount.gd leaves this out).
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Place := preload("res://citadel/cd_place.gd")
const DATA := "res://data/erehwon-city/town-laid.json"
const SIZES := [[20, 16, 15], [16, 16, 9], [16, 12, 6], [20, 16, 18], [24, 20, 12], [8, 12, 18], [8, 8, 15], [24, 16, 9], [8, 8, 9], [24, 32, 18], [32, 24, 21], [48, 48, 21], [24, 20, 33], [5, 8, 12]]
const REACH := 900.0


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> Dictionary:
	var k: Cd = z.k
	var d: Dictionary = Place.trim(JSON.parse_string(FileAccess.get_file_as_string(DATA)))      # (without what stood where the citadel stands)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var n := 0
	var g := 0
	for l: Dictionary in d["lots"]:
		var x: float = l["x"]
		var zz: float = float(l["z"]) - 404.0
		if v2(x, zz - 122.0).length() > REACH:
			continue
		var y := Ground.town(x, zz)
		if y < Ground.LAKE + 1.0:
			continue
		if bool(l.get("garden", false)):
			if rng.randf() < 0.62 and v2(x, zz - 122.0).length() < 620.0:
				z.grow().put(["cedar.s", "cypress.t", "pagfir", "cypress", "ginkgo", "pagfir", "cedar", "cedar.s", "cypress.t"][rng.randi() % 9], Vector3(x + rng.randf_range(-3, 3), y - 0.1, zz + rng.randf_range(-3, 3)), INF, rng.randf_range(0.6, 0.95))
				g += 1
			continue
		var best := 0
		var err := 1e9
		var w: float = l["w"]
		var dd: float = l["d"]
		var h: float = l["h"]
		for i in SIZES.size():
			var s: Array = SIZES[i]
			var e := absf(log(w / s[0])) + absf(log(dd / s[1])) + absf(log(h / s[2]))
			if e < err:
				err = e
				best = i
		var q: Array = SIZES[best]
		var pal := rng.randi() % 5
		var basis := Basis(Vector3.UP, float(l["ry"])) * Basis.from_scale(Vector3(w / q[0], h / q[2], dd / q[1]))
		k.put(house(k, best, pal), Transform3D(basis, Vector3(x, y - 0.4, zz)))
		if v2(x, zz).length() < 260.0:
			k.push(Transform3D(Basis(Vector3.UP, float(l["ry"])), Vector3(x, y, zz)))
			k.sol_box(-w * 0.5, 0.0, -dd * 0.5, w * 0.5, h, dd * 0.5)
			k.pop()
		n += 1
	for q: Dictionary in d["ways"]:
		_way(k, q)
	return {"houses": n, "trees": g}


## where people live: cells of eight metres, 0 to 1
const CELL := 8.0
static var _cov := {}
static func cover() -> Dictionary:
	if not _cov.is_empty():
		return _cov
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for l: Dictionary in d["lots"]:
		if bool(l.get("garden", false)):
			continue
		var x: float = l["x"]
		var zz: float = float(l["z"]) - 404.0
		var r := maxf(float(l["w"]), float(l["d"])) * 0.5 + 3.0
		for i in range(floori((x - r) / CELL), floori((x + r) / CELL) + 1):
			for j in range(floori((zz - r) / CELL), floori((zz + r) / CELL) + 1):
				_cov[Vector2i(i, j)] = 1.0
	return _cov


static func lived(c: Dictionary, x: float, z: float) -> float:
	var u := x / CELL - 0.5
	var v := z / CELL - 0.5
	var i := floori(u)
	var j := floori(v)
	var a := lerpf(float(c.get(Vector2i(i, j), 0.0)), float(c.get(Vector2i(i + 1, j), 0.0)), u - i)
	var b := lerpf(float(c.get(Vector2i(i, j + 1), 0.0)), float(c.get(Vector2i(i + 1, j + 1), 0.0)), u - i)
	return lerpf(a, b, v - j)


## whether a street runs there
static var _ways := {}
static func on_way(x: float, z: float) -> bool:
	if _ways.is_empty():
		for q: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(DATA)) as Dictionary)["ways"]:
			var last := Vector2.INF
			for p: Array in q["pts"]:
				var c := v2(p[0], float(p[1]) - 404.0)
				if last.is_finite():
					for i in ceili(last.distance_to(c) / 2.0) + 1:
						var o := last.move_toward(c, 2.0 * i)
						for a in [-1, 0, 1]:
							for b in [-1, 0, 1]:
								_ways[Vector2i(floori(o.x / 3.0) + a, floori(o.y / 3.0) + b)] = true
				last = c
	return _ways.has(Vector2i(floori(x / 3.0), floori(z / 3.0)))


## one of the town's houses: blind and battered below, slits above that, then windows that grow from storey to storey, and at the top a gallery of dark timber on the side that
## has the sun; a room or two on the roof
static func house(k: Cd, i: int, pal: int) -> String:
	var nm := "th_%d_%d" % [i, pal]
	if k.has_part(nm):
		return nm
	var q: Array = SIZES[i]
	var w: float = q[0]
	var d: float = q[1]
	var h: float = q[2]
	var body := ["pt.wh", "rm.#8b7f70", "pt.cm", "pt.wh", "ad.#8f8474"][pal] as String
	var band := ["pt.ox", "pt.br", "pt.ox", "pt.bk", "pt.br"][pal] as String
	var p := k.piece(nm, 1500.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31 * i + pal
	var lean := 0.055
	_box(p, rng, Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5), 0.0, h, lean, body, band, true)
	var t := Cd.inset(Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5), lean * h)
	if w > 11.0 and h > 7.0:      # what they built on the roof when the second son married
		var a := t[pal % 2 * 2]
		var c := a + (Vector2.ZERO - a) * 0.12
		var e := v2(-signf(a.x) * w * rng.randf_range(0.30, 0.44), -signf(a.y) * d * rng.randf_range(0.34, 0.60))
		_box(p, rng, Cd.rect2(minf(c.x, c.x + e.x), minf(c.y, c.y + e.y), maxf(c.x, c.x + e.x), maxf(c.y, c.y + e.y)), h - 0.4, h + rng.randf_range(2.5, 3.3), 0.03, body, band, false)
	for j in 2:      # poles with a rag of white
		var u := t[j * 2 + 1]
		var f := Vector3(u.x * 0.94, h - 0.3, u.y * 0.94)
		p.tube("beam", PackedVector3Array([f, f + Vector3(0, 2.6, 0)]), 0.045, 4)
		for n: float in [-1.0, 1.0]:
			p.quad("mu.wh", f + Vector3(0, 0.9, 0), f + Vector3(0.42, 0.8, 0.1), f + Vector3(0.36, 2.4, 0.06), f + Vector3(0, 2.5, 0), Vector3(0, 0, n))
	return nm


static func _box(p: Cd, rng: RandomNumberGenerator, c: PackedVector2Array, y0: float, h: float, lean: float, body: String, band: String, whole: bool) -> void:
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		var H := h - y0
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, y0, lean))
		var row := func(key: String, ya: float, yb: float, zz: float) -> void:
			p.plate(key, PackedVector2Array([v2(lean * ya, ya), v2(L - lean * ya, ya), v2(L - lean * yb, yb), v2(lean * yb, yb)]), zz)
		if whole:
			row.call("poly", 0.0, 1.3, 0.05)
		row.call(body, 1.3 if whole else 0.0, H - 0.95, 0.0)
		row.call(band, H - 0.95, H - 0.25, 0.04)
		row.call("cu.bk", H - 0.25, H, 0.12)
		var storeys := maxi(1, int((H - 1.4) / 2.95))
		for s in storeys:
			var y := (1.75 if whole else 0.7) + 2.95 * s
			var up := float(s + 1) / storeys if storeys > 1 else 1.0
			if s == 0 and whole and storeys > 1:
				if e % 2 == 0:      # the door, and otherwise nothing but stone and lime
					var x := L * 0.5 + rng.randf_range(-0.16, 0.16) * L
					p.plate("pt.bk", PackedVector2Array([v2(x - 0.95, 0.4), v2(x + 0.95, 0.4), v2(x + 0.80, 2.9), v2(x - 0.80, 2.9)]), 0.07)
					p.plate("beam", PackedVector2Array([v2(x - 0.62, 0.4), v2(x + 0.62, 0.4), v2(x + 0.55, 2.55), v2(x - 0.55, 2.55)]), 0.09)
				continue
			if s == storeys - 1 and whole and e % 2 == 0 and L > 9.0 and storeys > 2:      # the gallery
				var g := L * rng.randf_range(0.17, 0.23)
				p.bx("beam", L * 0.5 - g, y - 0.35, 0.0, L * 0.5 + g, y + 2.05, 0.55, 0.0, "n")
				p.bx("cu.bk", L * 0.5 - g - 0.2, y + 2.05, 0.0, L * 0.5 + g + 0.2, y + 2.2, 0.75, 0.0, "n")
				var m := maxi(2, int(g * 2.0 / 1.05))
				for j in m:
					var x := L * 0.5 - g + g * 2.0 * (j + 0.5) / m
					p.plate("win" if rng.randf() < 0.45 else "glass", PackedVector2Array([v2(x - 0.38, y + 0.45), v2(x + 0.38, y + 0.45), v2(x + 0.38, y + 1.75), v2(x - 0.38, y + 1.75)]), 0.56)
				continue
			var hw := lerpf(0.22, 0.46, up)
			var hh := lerpf(0.8, 1.55, up)
			var n := maxi(1, int((L - 1.6) / lerpf(4.1, 2.9, up)))
			for j in n:
				if rng.randf() < lerpf(0.42, 0.10, up) or y + hh + 0.5 > H - 0.95:
					continue
				var x := L * 0.5 + (j - (n - 1) * 0.5) * (L - 2.4) / n + rng.randf_range(-0.18, 0.18)
				p.plate("pt.bk", PackedVector2Array([v2(x - hw - 0.28, y), v2(x + hw + 0.28, y), v2(x + hw + 0.16, y + hh + 0.25), v2(x - hw - 0.16, y + hh + 0.25)]), 0.025)
				p.plate("win" if rng.randf() < 0.3 else "glass", PackedVector2Array([v2(x - hw, y + 0.28), v2(x + hw, y + 0.28), v2(x + hw * 0.92, y + hh), v2(x - hw * 0.92, y + hh)]), 0.04)
				if up > 0.6:
					p.plate("mu.wh", PackedVector2Array([v2(x - hw - 0.26, y + hh + 0.22), v2(x + hw + 0.26, y + hh + 0.22), v2(x + hw + 0.26, y + hh + 0.46), v2(x - hw - 0.26, y + hh + 0.46)]), 0.08)
		p.pop()
	p.flat("clay", Cd.inset(c, lean * (h - y0)), h - 0.35)


## a street: a ribbon laid on the ground
static func _way(k: Cd, q: Dictionary) -> void:
	var pts := PackedVector2Array()
	for p: Array in q["pts"]:
		pts.append(v2(p[0], float(p[1]) - 404.0))
	var w := float(q["w"]) * 0.5
	var key := "cu.gy" if str(q["cls"]) == "avenue" else "track"
	var prev: Array = []
	for i in pts.size():
		var a := pts[maxi(0, i - 1)]
		var b := pts[mini(pts.size() - 1, i + 1)]
		if a.distance_to(b) < 0.01:
			continue
		var n := (b - a).normalized().orthogonal() * w
		var p := pts[i]
		var row: Array = []
		for s: float in [-1.0, 0.0, 1.0]:
			var c := p + n * s
			row.append(Vector3(c.x, maxf(Ground.town(c.x, c.y), Ground.town(p.x, p.y) - 0.3) + 0.10, c.y))
		if not prev.is_empty() and v2(p.x, p.y - 122.0).length() < REACH + 200.0:
			for s in 2:
				var A: Vector3 = prev[s]
				var B: Vector3 = prev[s + 1]
				var C: Vector3 = row[s + 1]
				var D: Vector3 = row[s]
				k.quad(key, A, B, C, D, Vector3.UP)
		prev = row
