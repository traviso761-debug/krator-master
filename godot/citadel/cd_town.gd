extends RefCounted
## THE TOWN, as one sees it over the walls (2026-12-24): in the standalone scene a stand-in for every lot of Erehwon (godot/data/erehwon-city/town-laid.json), in its place
## and of its size: battered, white or earthen, black windows, a maroon band. In the open world the town itself is there (cd_mount.gd leaves this out).
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const DATA := "res://data/erehwon-city/town-laid.json"
const SIZES := [[20, 16, 15], [16, 16, 9], [16, 12, 6], [20, 16, 18], [24, 20, 12], [8, 12, 18], [8, 8, 15], [24, 16, 9], [8, 8, 9], [24, 32, 18], [32, 24, 21], [48, 48, 21], [24, 20, 33], [5, 8, 12]]
const REACH := 900.0


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func inside(x: float, z: float, m := 0.0) -> bool:
	return absf(x) < 212.0 + m and z > -3.0 - m and z < 247.0 + m or absf(x) < 36.0 and z > -50.0 and z < 5.0


static func build(z: Node3D) -> Dictionary:
	var k: Cd = z.k
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var n := 0
	var g := 0
	for l: Dictionary in d["lots"]:
		var x: float = l["x"]
		var zz: float = float(l["z"]) - 404.0
		if inside(x, zz, 6.0) or v2(x, zz - 122.0).length() > REACH:
			continue
		var y := Ground.town(x, zz)
		if y < Ground.LAKE + 1.0:
			continue
		if bool(l.get("garden", false)):
			if rng.randf() < 0.34 and v2(x, zz - 122.0).length() < 560.0:
				z.grow().put(["parrotia", "haze", "willow", "bodhi", "cherry", "maple", "topiary", "wisteria"][rng.randi() % 8], Vector3(x + rng.randf_range(-3, 3), y - 0.1, zz + rng.randf_range(-3, 3)), INF, rng.randf_range(0.6, 0.95))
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


static func house(k: Cd, i: int, pal: int) -> String:
	var nm := "th_%d_%d" % [i, pal]
	if k.has_part(nm):
		return nm
	var q: Array = SIZES[i]
	var w: float = q[0]
	var d: float = q[1]
	var h: float = q[2]
	var body := ["pt.wh", "ad.oc", "pt.wh", "ad.ro", "pt.wh"][pal] as String
	var band := ["pt.ma", "pt.ma", "pt.nv", "pt.wh", "pt.cr"][pal] as String
	var p := k.piece(nm, 1500.0)
	var c := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
	var lean := 0.045
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 2.0, 0.0, lean))
		var row := func(key: String, y0: float, y1: float, zz: float) -> void:
			p.plate(key, PackedVector2Array([v2(lean * y0, y0), v2(L - lean * y0, y0), v2(L - lean * y1, y1), v2(lean * y1, y1)]), zz)
		row.call("poly", 0.0, 1.3, 0.05)
		row.call(body, 1.3, h - 1.2, 0.0)
		row.call(band, h - 1.2, h - 0.25, 0.04)
		row.call("cu.bk", h - 0.25, h, 0.12)
		var storeys := maxi(1, int((h - 1.6) / 3.1))
		var n := maxi(1, int((L - 1.6) / 2.9))
		for s in storeys:
			for j in n:
				var x := L * 0.5 + (j - (n - 1) * 0.5) * (L - 2.2) / n
				var y := 1.9 + 3.05 * s
				if y + 1.9 > h - 1.2:
					continue
				if s == 0 and j == n / 2 and e % 2 == 0:      # the door
					p.plate("pt.bk", PackedVector2Array([v2(x - 0.95, 0.4), v2(x + 0.95, 0.4), v2(x + 0.80, 2.9), v2(x - 0.80, 2.9)]), 0.07)
					p.plate(["lq.cr", "lq.nv", "lq.gr"][pal % 3], PackedVector2Array([v2(x - 0.62, 0.4), v2(x + 0.62, 0.4), v2(x + 0.55, 2.55), v2(x - 0.55, 2.55)]), 0.09)
					continue
				p.plate("pt.bk", PackedVector2Array([v2(x - 0.72, y), v2(x + 0.72, y), v2(x + 0.60, y + 1.75), v2(x - 0.60, y + 1.75)]), 0.025)
				p.plate("win" if (s * 5 + j * 3 + e + pal) % 4 == 0 else "glass", PackedVector2Array([v2(x - 0.44, y + 0.28), v2(x + 0.44, y + 0.28), v2(x + 0.40, y + 1.5), v2(x - 0.40, y + 1.5)]), 0.04)
				p.plate(["mu.wh", "mu.cr", "mu.sf"][pal % 3], PackedVector2Array([v2(x - 0.70, y + 1.72), v2(x + 0.70, y + 1.72), v2(x + 0.70, y + 2.0), v2(x - 0.70, y + 2.0)]), 0.08)
		p.pop()
	var t := Cd.inset(c, lean * h)
	p.flat("ramm", t, h - 0.35)
	if pal % 2 == 0:
		for j in 2:
			var u := t[j * 2]
			var f := Vector3(u.x * 0.94, h - 0.3, u.y * 0.94)
			p.tube("maho", PackedVector3Array([f, f + Vector3(0, 3.2, 0)]), 0.05, 4)
			for n: float in [-1.0, 1.0]:
				p.quad("pt." + str(["cr", "bl", "sf"][(i + pal) % 3]), f + Vector3(0, 2.2, 0), f + Vector3(1.5, 2.1, 0.1), f + Vector3(1.5, 3.0, 0.1), f + Vector3(0, 3.1, 0), Vector3(0, 0, n))
	return nm


## a street: a ribbon laid on the ground
static func _way(k: Cd, q: Dictionary) -> void:
	var pts := PackedVector2Array()
	for p: Array in q["pts"]:
		pts.append(v2(p[0], float(p[1]) - 404.0))
	var w := float(q["w"]) * 0.5
	var key := "cu.gy" if str(q["cls"]) == "avenue" else "terr"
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
		if not prev.is_empty() and not inside(p.x, p.y) and v2(p.x, p.y - 122.0).length() < REACH + 200.0:
			for s in 2:
				var A: Vector3 = prev[s]
				var B: Vector3 = prev[s + 1]
				var C: Vector3 = row[s + 1]
				var D: Vector3 = row[s]
				k.quad(key, A, B, C, D, Vector3.UP)
		prev = row
