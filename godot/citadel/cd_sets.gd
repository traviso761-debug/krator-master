extends RefCounted
## GROUPS OF FURNITURE, LAMPS WITH THEIR LIGHT, STAIRS (2026-12-24): what the zones' builders say in one line. Places are from a room's own middle
## (r: a record of cd_rooms.gd `rec`), x and z in metres, turns in degrees; `on` works along a wall: in its frame, s from the wall's middle.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const WARM := Color(1.0, 0.77, 0.49)
const AMBER := Color(1.0, 0.66, 0.34)
const EVE := {"role": "eve", "by": 0.55}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func p3(r: Dictionary, x: float, y: float, z_: float) -> Vector3:
	return Rooms.p3(r, x, y, z_)


## puts a part down
static func put(z: Node3D, r: Dictionary, nm: String, x: float, z_: float, turn := 0.0, y := 0.0, s := 1.0) -> void:
	(z.k as Cd).put(nm, Transform3D(Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * s), p3(r, x, y, z_)))


## runs f(L) in the frame of the room's wall j: x along it from its middle, y up from the floor, z into the room
static func on(z: Node3D, r: Dictionary, j: int, f: Callable, y := 0.0) -> void:
	var poly: PackedVector2Array = r["poly"]
	var a := poly[j]
	var b := poly[(j + 1) % poly.size()]
	var fr := Cd.wall_frame(a, b, r["c"], float(r["y"]) + y)
	var L := a.distance_to(b)
	z.k.push(fr * Transform3D(Basis.IDENTITY, Vector3(L * 0.5, 0, 0)))
	f.call(L)
	z.k.pop()


## a lamp that hangs: kind glass | star | wheel | gchand. y: the ceiling's height it hangs from, drop: how far; e, reach: its light
const GLASS := {"amber": ["g.amber", Color(1.0, 0.60, 0.24)], "rose": ["g.rose", Color(1.0, 0.34, 0.40)], "lime": ["g.lime", Color(0.66, 1.0, 0.40)], "sky": ["g.sky", Color(0.40, 0.70, 1.0)], "violet": ["g.violet", Color(0.66, 0.46, 1.0)]}


## o with the glass and the light of one of the five colours. `soft`: how much of the flame's own light comes out beside it, above and below the glass
static func stained(hue: String, o := {}, soft := 0.0) -> Dictionary:
	return {"glow": GLASS[hue][0], "col": (GLASS[hue][1] as Color).lerp(Color(1.0, 0.84, 0.62), soft)}.merged(o, true)


static func hung(z: Node3D, r: Dictionary, kind: String, x: float, z_: float, y: float, drop: float, e: float, reach: float, o := {}) -> void:
	var k: Cd = z.k
	var nm := ""
	match kind:
		"star":
			nm = Parts.star_lamp(k, o.get("r", 0.32), drop, o.get("glow", "g.oil"), o.get("key", "gilt"))
		"wheel":
			nm = Parts.wheel_lamp(k, o.get("r", 1.2), o.get("n", 16), drop, o.get("wo", {"wheel": o.get("wheel", false)}))
		"bowl":
			nm = Parts.bowl_lamp(k, o.get("r", 0.20), drop, o.get("stone", "al.o"), o.get("key", "bron.m"))
		"gourd":
			nm = Parts.gourd_lamp(k, o.get("s", 1.0), drop)
		"horn":
			nm = Parts.horn_lamp(k, o.get("s", 1.0), drop)
		"cords":
			nm = Parts.cord_lamp(k, o.get("r", 0.5), o.get("n", 18), drop, o.get("harp", false), o.get("key", "bron"))
		"hoop":
			nm = Parts.hoop_lamp(k, o.get("r", 0.42), o.get("n", 6), drop, o.get("key", "copp.w"), o.get("glow", "g.oil"))
		_:
			nm = Parts.glass_lamp(k, drop, o.get("s", 1.0), o.get("glow", "g.oil"), o.get("key", "gilt"))
	put(z, r, nm, x, z_, o.get("turn", 0.0), y)
	if e > 0.0:
		var q := {"gi": o.get("gi", 1.3), "shadow": o.get("shadow", false), "fog": o.get("fog", 0.6)}
		if q["shadow"]:
			q["cube"] = true
			q["size"] = 0.08
		q.merge(o.get("role", EVE), true)
		z.omni(p3(r, x, y - drop - (0.45 if kind == "wheel" else 0.30), z_), o.get("col", WARM), e, reach, q)


## a lamp that stands
static func stand(z: Node3D, r: Dictionary, x: float, z_: float, h: float, e: float, reach: float, o := {}) -> void:
	var y: float = o.get("y", 0.0)
	put(z, r, Parts.stand_lamp(z.k, h, o.get("glow", "g.oil"), o.get("key", "gilt")), x, z_, 0.0, y)
	if e > 0.0:
		var q := {"gi": 1.2, "fog": 0.6}
		q.merge(o.get("role", {}), true)
		z.omni(p3(r, x, y + h + 0.22, z_), o.get("col", WARM), e, reach, q)


## a lamp on wall j at s, y up it
static func arm(z: Node3D, r: Dictionary, j: int, s: float, y: float, e: float, reach: float, o := {}) -> void:
	on(z, r, j, func(_L: float) -> void:
		z.k.put(Parts.arm_lamp(z.k, o.get("glow", "g.oil"), o.get("key", "gilt")), Transform3D(Basis.IDENTITY, Vector3(s, y, 0.0)))
		for b: Array in r.get("bands", []):      # (over a lamp the lime is brown. Silk one takes down and washes)
			if float(b[0]) < y + 0.5 and float(b[1]) > y + 1.0 and str(b[2]).left(3) in ["lw.", "pt.", "pq.", "ta."]:
				z.k.put(Parts.soot(z.k, false, 1.0), Transform3D(Basis.IDENTITY, Vector3(s, y + 0.86, 0.014)))
		if e > 0.0:
			var q := {"gi": 1.0, "fog": 0.5}
			q.merge(o.get("role", EVE), true)
			z.omni((z.k.xf as Transform3D) * Vector3(s, y + 0.32, 0.42), o.get("col", WARM), e, reach, q))


## seats along wall j, from s0 to s1
static func seat(z: Node3D, r: Dictionary, j: int, s0: float, s1: float, o := {}) -> void:
	on(z, r, j, func(_L: float) -> void: Parts.banquette(z.k, s0, s1, o))


static func carpet(z: Node3D, r: Dictionary, key: String, w: float, l: float, x: float, z_: float, turn := 0.0, edge := "rp.cr", y := 0.0) -> void:
	put(z, r, Parts.rug(z.k, z.mats.call("pic", key, w, l) if key.begins_with("rg.") else key, w, l, edge), x, z_, turn, y + 0.003)


## a tray on legs with what is on it: food: [what...] (Parts.dish's), a ewer and cups
static func tray(z: Node3D, r: Dictionary, x: float, z_: float, food: Array, o := {}) -> void:
	var k: Cd = z.k
	var R: float = o.get("r", 0.44)
	var h: float = o.get("h", 0.40)
	put(z, r, Parts.tray_table(k, R, h, o.get("key", "brass")), x, z_, o.get("turn", 0.0))
	var n := food.size()
	for j in n:
		var a := TAU * j / maxi(n, 1) + 0.7
		var d := R * (0.50 if n > 1 else 0.0)
		put(z, r, Parts.dish(k, str(food[j]), R * (0.36 if n > 2 else 0.46), o.get("ware", "gz.wh")), x + cos(a) * d, z_ + sin(a) * d, 57.0 * j, h + 0.012)
	if o.get("ewer", true):
		put(z, r, Parts.ewer(k, 0.30, o.get("plate", "gilt")), x + R * 0.12, z_ - R * 0.16, 40.0, h + 0.012)
	for j in o.get("cups", 3):
		var a: float = TAU * j / 3.0 + 2.1
		put(z, r, Parts.cup(k, o.get("plate", "gilt")), x + cos(a) * R * 0.80, z_ + sin(a) * R * 0.80, 0.0, h + 0.012)


## cushions about a place, d from it
static func round_seats(z: Node3D, r: Dictionary, x: float, z_: float, d: float, n: int, keys: Array, a0 := 0.3, size := 0.66) -> void:
	for j in n:
		var a := a0 + TAU * j / n
		put(z, r, Parts.cushion(z.k, str(keys[j % keys.size()]), size, size, 0.19), x + cos(a) * d, z_ + sin(a) * d, rad_to_deg(-a) + 7.0 * sin(j * 2.7), 0.010)


## a plant in a jar. plant: a key of cd_plants.gd
static func pot(z: Node3D, r: Dictionary, plant: String, x: float, z_: float, h := 0.7, key := "gz.tq", trim := "gz.nv", s := 1.0, y := 0.0) -> void:
	var k: Cd = z.k
	var nm := "pot_%d_%s_%s" % [roundi(h * 100), key, trim]
	if not k.has_part(nm):
		var p := k.piece(nm)
		var w := h * 0.46
		p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(w * 0.62, 0.0), v2(w * 0.66, h * 0.06), v2(w * 0.62, h * 0.12), v2(w * 0.86, h * 0.45), v2(w * 0.90, h * 0.70), v2(w * 0.80, h * 0.86)]), 28)
		p.lathe(trim, PackedVector2Array([v2(w * 0.80, h * 0.86), v2(w * 0.96, h * 0.92), v2(w * 0.98, h), v2(w * 0.84, h), v2(w * 0.80, h * 0.90)]), 28)
		p.lathe("soil", PackedVector2Array([v2(w * 0.82, h * 0.91), v2(0.0, h * 0.94)]), 20)
		p.sol_cyl(Vector3.ZERO, w * 0.9, h)
	put(z, r, nm, x, z_, 0.0, y)
	z.grow().put(plant, p3(r, x, y + h * 0.92, z_), INF, s)


## a trough of plants along x (turn 0) or z
static func trough(z: Node3D, r: Dictionary, plants: Array, x: float, z_: float, l: float, turn := 0.0, o := {}) -> void:
	var k: Cd = z.k
	var h: float = o.get("h", 0.45)
	var w: float = o.get("w", 0.5)
	var key: String = o.get("key", "gz.tq")
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(turn)), p3(r, x, o.get("y", 0.0), z_)))
	k.bx(key, -l * 0.5, 0.0, -w * 0.5, l * 0.5, h, w * 0.5, 0.02, "bt")
	k.band(str(o.get("trim", "gilt")), Cd.rect2(-l * 0.5 - 0.01, -w * 0.5 - 0.01, l * 0.5 + 0.01, w * 0.5 + 0.01), Cd.rect2(-l * 0.5 + 0.05, -w * 0.5 + 0.05, l * 0.5 - 0.05, w * 0.5 - 0.05), h)
	k.flat("soil", Cd.rect2(-l * 0.5 + 0.04, -w * 0.5 + 0.04, l * 0.5 - 0.04, w * 0.5 - 0.04), h - 0.03)
	k.sol_box(-l * 0.5, 0.0, -w * 0.5, l * 0.5, h, w * 0.5)
	var xf: Transform3D = k.xf
	k.pop()
	var n := maxi(1, roundi(l / float(o.get("gap", 0.36))))
	for j in n:
		z.grow().put(str(plants[j % plants.size()]), xf * Vector3(-l * 0.5 + l * (j + 0.5) / n, h - 0.04, 0.06 * sin(j * 2.3)), INF, o.get("s", 1.0))


## open shelves on wall j between s0 and s1, up to h, with what is on them. what: plate | jars | books | cloth | tea | loaves | tools | lamps
static func shelves(z: Node3D, r: Dictionary, j: int, s0: float, s1: float, h: float, what: Array, o := {}) -> void:
	on(z, r, j, func(_L: float) -> void: rack(z, z.k, s0, s1, h, what, o))


static func rack(_z: Node3D, k: Cd, s0: float, s1: float, h: float, what: Array, o := {}) -> void:
	var d: float = o.get("d", 0.42)
	var wood: String = o.get("wood", "maho")
	var n: int = o.get("n", maxi(2, roundi(h / 0.48)))
	var bay: float = o.get("bay", 1.3)
	var m := maxi(1, roundi((s1 - s0) / bay))
	var w := (s1 - s0) / m
	for q in m + 1:
		var x := s0 + w * q
		k.bx(wood, x - 0.03, 0.0, 0.01, x + 0.03, h, d, 0.0, "b")
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([roundi(s0 * 100), roundi(s1 * 100), what])
	for i in n:
		var y := 0.08 + (h - 0.12) * i / n
		k.bx(wood, s0, y - 0.035, 0.012, s1, y, d - 0.005, 0.0)
		var room := (h - 0.12) / n - 0.05
		for q in m:
			_goods(k, str(what[(i * 3 + q) % what.size()]), s0 + w * q + 0.05, s0 + w * (q + 1) - 0.05, y, d, room, rng)
	k.bx(wood, s0 - 0.03, h - 0.03, 0.0, s1 + 0.03, h + 0.02, d + 0.03, 0.0)
	k.sol_box(s0, 0.0, 0.0, s1, h, d)


## what lies on a length of shelf from x0 to x1 at height y, `room` high over it
static func _goods(k: Cd, what: String, x0: float, x1: float, y: float, d: float, room: float, rng: RandomNumberGenerator) -> void:
	var x := x0
	var g := 0
	while x < x1 - 0.06:
		g += 1
		var step := 0.2
		match what:
			"books":
				var t := rng.randf_range(0.035, 0.075)
				var hh := minf(room * 0.94, rng.randf_range(0.24, 0.34))
				k.bx(["wal", "le.#3f2313", "le.#4a1511", "le.#241f1b", "le.#5f4a33", "le.#22302b", "mu.cm"][rng.randi() % 7], x, y, d * 0.22, x + t, y + hh, d * 0.86, 0.004, "b")
				if rng.randf() < 0.45:
					k.bx("brass", x - 0.001, y + hh * 0.17, d * 0.86, x + t + 0.001, y + hh * 0.19, d * 0.86 + 0.002, 0.0, "bn")
				step = t + (0.002 if rng.randf() < 0.93 else 0.12)
			"scrolls":
				var at_y := y      # a heap of them, no two alike; some lie in a cover of cloth
				for q in 5:
					var w := rng.randf_range(0.020, 0.034)
					if at_y + w * 2.0 > y + room * 0.86 or q > 1 and rng.randf() < 0.22:
						break
					var out := d * rng.randf_range(0.76, 0.90)
					var c := Vector3(x + 0.036 + rng.randf_range(-0.006, 0.006), at_y + w, d * 0.10)
					var key: String = ["pp.#b8a67f", "pp.#a3906a", "pp.#c4b48f", "wo.#4a2a20", "wo.#3b413a", "pp.#8f7d5b"][rng.randi() % 6]
					k.tube(key, PackedVector3Array([c, c + Vector3(0, 0, out - d * 0.10)]), w, 12, true)
					k.tube("wal", PackedVector3Array([c, c + Vector3(0, 0, out - d * 0.10 + 0.020)]), w * 0.26, 7, true)
					if key.begins_with("pp") and rng.randf() < 0.6:
						k.tube("wo.#5a1c16", PackedVector3Array([c + Vector3(0, 0, out * 0.80), c + Vector3(0, 0, out * 0.80 + 0.006)]), w + 0.0014, 12)
					at_y += w * 1.94
				step = 0.071
			"jars":
				var hh := minf(room * 0.86, rng.randf_range(0.20, 0.34))
				var nm := Parts.jar(k, hh, ["gz.#143e46", "gz.#2b2622", "gz.wh", "cu.#6b4330", "gz.#6f7f74"][rng.randi() % 5], "gz.#2b2622" if rng.randf() < 0.5 else "cu.#54402f")
				step = hh * 0.86 + 0.03
				if x + step <= x1 + 0.03:
					k.put(nm, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + step * 0.5, y, d * 0.5)))
			"plate":
				var kind := rng.randi() % 3
				if kind == 0:
					k.put(Parts.ewer(k, minf(room * 0.9, 0.32), "gilt" if rng.randf() < 0.5 else "silv"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + 0.12, y, d * 0.5)))
					step = 0.24
				elif kind == 1:      # chargers on edge
					var R := minf(room * 0.44, 0.16)
					for q in 3:
						k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.22), Vector3(x + R, y + R * 0.99, d * 0.30 + 0.05 * q)))
						k.lathe(["brass", "silv", "gz.#1d2c3c"][q], PackedVector2Array([v2(0.0, 0.0), v2(R * 0.6, 0.004), v2(R, 0.03), v2(R, 0.036), v2(R * 0.6, 0.012), v2(0.0, 0.008)]), 24)
						k.pop()
					step = R * 2.0 + 0.04
				else:
					for q in 2:
						for q2 in 3:
							k.put(Parts.cup(k, "gilt" if q == 0 else "silv", 0.10), Transform3D(Basis.IDENTITY, Vector3(x + 0.05 + 0.10 * q, y, d * (0.24 + 0.24 * q2))))
					step = 0.22
			"cloth":
				const LINEN := ["mu.wh", "mu.cm", "mu.#c9bfa8", "mu.#a3967e", "mu.wh", "mu.#d8d0bf", "mu.#26304a"]      # (washed, unbleached, and one in seven blue)
				var hue: String = LINEN[rng.randi() % 7]
				var c := mini(int(room / 0.075), 4)
				for q in c:
					k.bx(LINEN[rng.randi() % 7] if q % 2 == 1 else hue, x + 0.01, y + 0.072 * q, d * 0.14, x + 0.36, y + 0.072 * q + 0.070, d * 0.88, 0.02, "b")
				step = 0.40
			"tea":
				k.bx(["cu.#54402f", "da.#39463a", "wal"][g % 3], x, y, d * 0.2, x + 0.16, y + minf(room * 0.7, 0.16), d * 0.8, 0.008, "b")
				k.bx("mu.cm", x + 0.03, y + 0.03, d * 0.8, x + 0.13, y + 0.12, d * 0.8 + 0.003, 0.0, "bn")
				step = 0.175
			"loaves":
				k.put(Parts.dish(k, "bread", 0.15, "terr"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + 0.17, y, d * 0.5)))
				step = 0.35
			"lamps":
				k.put(Parts.stand_lamp(k, 0.20, "gz.#b9a87a", "brass"), Transform3D(Basis.IDENTITY, Vector3(x + 0.10, y, d * 0.5)))
				step = 0.22
			_:
				k.bx("maho", x, y, d * 0.15, x + 0.30, y + minf(room * 0.75, 0.20), d * 0.85, 0.01, "b")
				k.bx("brass", x + 0.12, y + 0.08, d * 0.85, x + 0.18, y + 0.12, d * 0.85 + 0.006, 0.0, "bn")
				step = 0.33
		x += step


# ------------------------------------------------------------------ stairs from one room to another
## the flight of the plan's link between rooms a and b, whole, drawn in zone z: it leaves the upper room at the link's place and goes into the lower one
## (or, `up`: rises within the lower one). o: way (Vector2: which way it goes down; else away from the upper room's middle), key, wall, vault, w
static func flight(z: Node3D, at: Vector3, way: Vector2, w: float, drop: float, run: float, o := {}) -> void:
	var k: Cd = z.k
	var f := way.normalized()
	k.push(Transform3D(Basis(Vector3(f.y, 0, -f.x), Vector3.UP, Vector3(f.x, 0, f.y)), at))      # (z: the way down)
	var key: String = o.get("key", "cu.cm")
	var n := maxi(1, roundi(drop / 0.17))
	var land: float = o.get("land", 0.0)      # a landing half way
	var g := (run - land) / n
	var zz := 0.0
	for j in n:
		var y := -drop / n * (j + 1)
		if land > 0.0 and j == n / 2:
			k.flat(key, Cd.rect2(-w * 0.5, zz, w * 0.5, zz + land), y + drop / n)
			zz += land
		k.quad(key, Vector3(-w * 0.5, y, zz), Vector3(w * 0.5, y, zz), Vector3(w * 0.5, y + drop / n, zz), Vector3(-w * 0.5, y + drop / n, zz), Vector3(0, 0, 1))
		var yt := y + (0.005 if j == n - 1 else 0.0)      # (the last one lies on the floor it leads to, not in it)
		k.quad(key, Vector3(-w * 0.5, yt, zz), Vector3(w * 0.5, yt, zz), Vector3(w * 0.5, yt, zz + g), Vector3(-w * 0.5, yt, zz + g), Vector3.UP)
		k.bx(str(o.get("nose", "gilt.2")), -w * 0.5, y + drop / n - 0.025, zz - 0.004, w * 0.5, y + drop / n + 0.003, zz + 0.012, 0.0, "ewn") if o.has("nose") else null
		zz += g
	var mid := drop * float(n / 2) / n
	var z1 := (n / 2) * g
	if o.get("open", false):      # it is seen from below and from its sides: a soffit, strings, a moulding along them
		_under(k, w, 0.0, 0.0, z1 if land > 0.0 else run, (n / 2) if land > 0.0 else n, drop / n, g, str(o.get("soffit", key)), str(o.get("line", "")), land > 0.0)
		if land > 0.0:
			_under(k, w, z1 + land, -mid, run, n - n / 2, drop / n, g, str(o.get("soffit", key)), str(o.get("line", "")), false)
			k.bx(key, -w * 0.5, -mid - 0.30, z1, w * 0.5, -mid - 0.002, z1 + land, 0.0, "tn")
	if land > 0.0:
		k.sol_hull(_ramp(w, 0.0, 0.0, z1, -mid))
		k.sol_box(-w * 0.5, -mid - 0.5, z1, w * 0.5, -mid, z1 + land)
		k.sol_hull(_ramp(w, z1 + land, -mid, run, -drop))
	else:
		k.sol_hull(_ramp(w, 0.0, 0.0, run, -drop))
	if o.has("wall"):      # it goes down through a floor: walls from there down, a ceiling that goes down with the steps
		var wk: String = o["wall"]
		var hh: float = o.get("head", 2.6)
		var zs := minf(run, hh * run / drop)      # where that ceiling leaves the floor above
		for s: float in [-1.0, 1.0]:
			var x := s * w * 0.5
			if o.get("hung", false):      # (it hangs in a room, whose own zone draws it from without: its walls go no lower than its steps, nor does what stops one)
				var under := drop / n + 0.04
				k.face(wk, PackedVector3Array([Vector3(x, 0.0, 0.0), Vector3(x, -under, 0.0), Vector3(x, -drop - under, run), Vector3(x, hh - drop, run), Vector3(x, 0.0, zs)]), Vector3(-s, 0, 0))
				var hull := PackedVector3Array()
				for q: Vector2 in [Vector2(-0.02, 0.0), Vector2(-0.5, 0.0), Vector2(-drop - 0.02, run * (drop - 0.48) / drop), Vector2(-drop - 0.02, run), Vector2(hh - drop, run), Vector2(-0.02, zs)]:
					hull.append(Vector3(x, q.x, q.y))
					hull.append(Vector3(x + s * 0.14, q.x, q.y))
				k.sol_hull(hull)
				continue
			k.quad(wk, Vector3(x, -drop - 0.02, 0.0), Vector3(x, -drop - 0.02, run), Vector3(x, 0.0, run), Vector3(x, 0.0, 0.0), Vector3(-s, 0, 0))
			k.sol_box(minf(x, x + s * 0.3), -drop, 0.0, maxf(x, x + s * 0.3), -0.02, run)
		if zs < run:
			k.quad(wk, Vector3(-w * 0.5, 0.0, zs), Vector3(w * 0.5, 0.0, zs), Vector3(w * 0.5, hh - drop, run), Vector3(-w * 0.5, hh - drop, run), Vector3(0, -1, -0.5).normalized())
		k.quad(wk, Vector3(-w * 0.5, 0.0, -0.004), Vector3(w * 0.5, 0.0, -0.004), Vector3(w * 0.5, -0.20, -0.004), Vector3(-w * 0.5, -0.20, -0.004), Vector3(0, 0, 1))
	if o.has("rail"):
		for s: float in o.get("sides", [-1.0, 1.0]):      # (-1: the left hand as one goes down)
			var x := -s * (w * 0.5 - 0.05)
			var line := PackedVector3Array([Vector3(x, 0.92, 0.0), Vector3(x, 0.92 - mid, z1)])
			if land > 0.0:
				line.append_array(PackedVector3Array([Vector3(x, 0.92 - mid, z1 + land), Vector3(x, 0.92 - drop, run)]))
			else:
				line = PackedVector3Array([Vector3(x, 0.92, 0.0), Vector3(x, 0.92 - drop, run)])
			k.tube(str(o["rail"]), line, 0.024, 8, true)
			var m := maxi(2, roundi(run / 1.2))
			for j in m + 1:
				var u := float(j) / m
				var zq := run * u
				var yq := -drop * u if land <= 0.0 else (-mid * zq / z1 if zq < z1 else (-mid if zq < z1 + land else -mid - (drop - mid) * (zq - z1 - land) / (run - z1 - land)))
				k.tube(str(o["rail"]), PackedVector3Array([Vector3(x, yq - 0.06, zq), Vector3(x, yq + 0.92, zq)]), 0.014, 6)
			k.sol_hull(PackedVector3Array([Vector3(x - 0.03, 0, 0), Vector3(x + 0.03, 0, 0), Vector3(x - 0.03, 1.0, 0), Vector3(x + 0.03, 1.0, 0), Vector3(x - 0.03, -drop, run), Vector3(x + 0.03, -drop, run), Vector3(x - 0.03, 1.0 - drop, run), Vector3(x + 0.03, 1.0 - drop, run)]))
	k.pop()


## what is under a flight of n steps from (y0, z0) down to z1: to the floor, or (hang) to a landing's edge
static func _under(k: Cd, w: float, z0: float, y0: float, z1: float, n: int, rise: float, g: float, key: String, line: String, hang: bool) -> void:
	var thk := 0.13
	var low := y0 - rise * n - (0.30 if hang else 0.0)
	var sof := func(z_: float) -> float: return maxf(low, y0 - rise * (z_ - z0) / g - rise - thk)
	var zc := minf(z1, z0 + (y0 - rise - thk - low) / rise * g)
	k.quad(key, Vector3(-w * 0.5, sof.call(z0), z0), Vector3(w * 0.5, sof.call(z0), z0), Vector3(w * 0.5, low, zc), Vector3(-w * 0.5, low, zc), Vector3(0, -1, -0.4).normalized())
	k.quad(key, Vector3(-w * 0.5, sof.call(z0), z0), Vector3(w * 0.5, sof.call(z0), z0), Vector3(w * 0.5, y0 - 0.002, z0), Vector3(-w * 0.5, y0 - 0.002, z0), Vector3(0, 0, -1))      # (its head, to whoever stands under the floor it comes from)
	if zc < z1 - 0.01:      # (the last step or two, where it ends on a landing and not on a floor)
		k.quad(key, Vector3(-w * 0.5, low, zc), Vector3(w * 0.5, low, zc), Vector3(w * 0.5, low, z1), Vector3(-w * 0.5, low, z1), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		var x := s * w * 0.5
		for j in n:
			var a := z0 + g * j
			var b := a + g
			var y := y0 - rise * (j + 1)
			var ya: float = sof.call(a)
			var yb: float = sof.call(b)
			if y - minf(ya, yb) > 1e-3:
				k.quad(key, Vector3(x, ya, a), Vector3(x, yb, b), Vector3(x, y, b), Vector3(x, y, a), Vector3(s, 0, 0))
		if line != "":
			k.tube(line, PackedVector3Array([Vector3(x, sof.call(z0) + 0.03, z0), Vector3(x, low + 0.03, zc)]), 0.028, 6)


static func _ramp(w: float, z0: float, y0: float, z1: float, y1: float) -> PackedVector3Array:
	var h := w * 0.5
	return PackedVector3Array([Vector3(-h, y0, z0), Vector3(h, y0, z0), Vector3(-h, y1, z1), Vector3(h, y1, z1), Vector3(-h, y1 - 0.5, z0), Vector3(h, y1 - 0.5, z0), Vector3(-h, y1 - 0.5, z1), Vector3(h, y1 - 0.5, z1)])


## the hole a stair needs in the floor it leaves: `head` over the steps, `slab` of floor. The same arguments as `flight`
static func well(at: Vector2, way: Vector2, w: float, drop: float, run: float, head := 2.5, slab := 0.0) -> PackedVector2Array:
	var f := way.normalized()
	var x := Vector2(-f.y, f.x)
	var l := minf(run, (head + slab) * run / drop)
	var p := PackedVector2Array([at - x * w * 0.5, at + x * w * 0.5, at + x * w * 0.5 + f * l, at - x * w * 0.5 + f * l])
	return p


## a parapet round three sides of it
static func well_rail(z: Node3D, hole: PackedVector2Array, y: float, key := "beam", ja := "ja.k", gold := "iron") -> void:
	(z.k as Cd).parapet(key, ja, PackedVector3Array([Vector3(hole[0].x, y, hole[0].y), Vector3(hole[3].x, y, hole[3].y), Vector3(hole[2].x, y, hole[2].y), Vector3(hole[1].x, y, hole[1].y)]), 1.0, {"gold": gold})


# ------------------------------------------------------------------ columns
## a row of columns from a to b (Vector2 in the zone), n of them
static func columns(z: Node3D, kind: String, a: Vector2, b: Vector2, n: int, y: float, h: float, r: float, o := {}) -> void:
	var k: Cd = z.k
	for j in n:
		var c := a.lerp(b, float(j) / maxi(1, n - 1))
		var o2 := o.duplicate()
		if o.has("keys"):
			o2["key"] = (o["keys"] as Array)[j % (o["keys"] as Array).size()]
			o2["name"] = "%s_%s_%d" % [kind, o2["key"], roundi(h * 100)]
		k.put(k.column(kind, h, r, o2), Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))


## a row of arches along x in the current frame between columns at xs, springing at y: the wall over them from y to y1, t thick, both faces and soffits
static func arcade(k: Cd, xs: Array, y: float, y1: float, o := {}) -> void:
	var t: float = o.get("t", 0.5)
	var key: String = o.get("key", "pt.wh")
	var kind: String = o.get("head", "persian")
	var gap: float = o.get("gap", 0.45)      # how much of the opening the columns' heads take
	var foot: float = o.get("foot", 0.0)
	var holes: Array = []
	for j in xs.size() - 1:
		var w := float(xs[j + 1]) - float(xs[j]) - gap
		var m := (float(xs[j]) + float(xs[j + 1])) * 0.5
		var rise := minf(Cd.rise_of(kind, w), y1 - y - 0.25)
		var l := Cd.outline(kind, w, y - foot + rise, 9)
		var q := PackedVector2Array()
		for p in l:
			q.append(Vector2(p.x + m, maxf(p.y + foot, y)))
		holes.append(q)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), Vector3(0, 0, s * t * 0.5)))
		var hs: Array = []
		for q: PackedVector2Array in holes:
			var h2 := PackedVector2Array()
			for p in q:
				h2.append(Vector2(p.x * s, p.y - 0.001))
			if s < 0.0:
				h2.reverse()
			h2[0].y = y - 0.02
			h2[-1].y = y - 0.02
			hs.append(h2)
		k.skin(key, minf(float(xs[0]) * s, float(xs[-1]) * s), maxf(float(xs[0]) * s, float(xs[-1]) * s), y, y1, hs, 0.0)
		if o.has("edge"):
			for h2: PackedVector2Array in hs:
				k.mould(str(o["edge"]), h2, Cd.prof_rope(0.06, 0.035), false)
		k.pop()
	for q: PackedVector2Array in holes:
		k.rule(str(o.get("rev", key)), Cd.up3(q, -t * 0.5), Cd.up3(q, t * 0.5), 1.0, false, 0.8)


# ------------------------------------------------------------------ small things
## f(j, op) in the frame of the sill of every niche of a dressed room's walls: x along it, y up, z out into the room (the sill's middle is the origin)
static func niches(z: Node3D, r: Dictionary, f: Callable) -> void:
	var j := 0
	for w: Dictionary in r["walls"]:
		for u: Dictionary in w["ops"]:
			if not u.has("niche"):
				continue
			z.k.push((w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(float(u["s"]), float(u.get("y", 0.0)), 0.0)))
			f.call(j, u)
			z.k.pop()
			j += 1


## what stands in niches, in turn: plate | jars | lamp | books | bloom:<plant> | bird | bowl
static func fill(z: Node3D, r: Dictionary, what: Array, o := {}) -> void:
	var k: Cd = z.k
	var one := func(j: int, u: Dictionary) -> void:
		var w: float = u["w"]
		var h: float = u["h"]
		if h > float(o.get("max", 3.4)):
			return
		var d: float = (u["niche"] as Dictionary).get("deep", 0.3)
		var b: float = -d * 0.42 if d > 0.2 else -(d + w * 0.20)      # (a niche that begins to be round close behind the wall: in the middle of its floor)
		var it := str(what[j % what.size()])
		if it.begins_with("bloom:"):
			var hh := clampf(h * 0.30, 0.22, 0.55)
			k.put(Parts.jar(k, hh, str(o.get("jar", "gz.wh")), str(o.get("trim", "gz.nv"))), Transform3D(Basis.IDENTITY, Vector3(0, 0, b)))
			z.grow().put(it.substr(6), (k.xf as Transform3D) * Vector3(0, hh * 0.96, b), INF, float(o.get("s", 0.5)) * clampf(h / 1.6, 0.6, 1.4))
			return
		match it:
			"jars":
				var hh := clampf(h * 0.52, 0.2, 0.62)
				k.put(Parts.jar(k, hh, ["gz.tq", "gz.go", "terr", "gz.nv", "gz.wh"][j % 5], ["gz.nv", "terr", "gz.wh", "gilt", "gz.nv"][j % 5]), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(-w * 0.12, 0, b)))
				if w > 0.8:
					k.put(Parts.jar(k, hh * 0.55, ["terr", "gz.wh", "gz.tq"][j % 3], ["gz.nv", "gz.tq", "terr"][j % 3]), Transform3D(Basis(Vector3.UP, j * 2.3), Vector3(w * 0.24, 0, b + 0.05)))
			"plate":
				k.put(Parts.ewer(k, clampf(h * 0.42, 0.2, 0.46), "gilt" if j % 2 == 0 else "silv"), Transform3D(Basis(Vector3.UP, 0.6 + j), Vector3(-w * 0.10, 0, b)))
				k.put(Parts.cup(k, "gilt", 0.10), Transform3D(Basis.IDENTITY, Vector3(w * 0.22, 0, b + 0.04)))
			"lamp":
				k.put(Parts.butter_lamps(k, w * 0.66, 5, 2), Transform3D(Basis.IDENTITY, Vector3(0, 0, b)))
				if o.has("light"):
					var c: Array = o["light"]
					z.omni((k.xf as Transform3D) * Vector3(0, h * 0.42, b + 0.10), c[0], c[1], c[2], {"gi": 1.2, "fog": 0.4})
			"books":
				var rng := RandomNumberGenerator.new()
				rng.seed = hash([j, w])
				k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -d + 0.02 if d > 0.2 else -(d + w * 0.27))))
				_goods(k, "books", -w * 0.36, w * 0.36, 0.0, d * 0.92 if d > 0.2 else w * 0.27, minf(h * 0.5, 0.36), rng)
				k.pop()
			"bowl":
				k.put(Parts.dish(k, ["fruit", "nuts", "sweets", "birds"][j % 4], minf(w * 0.30, 0.22), "gz.wh"), Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(0, 0, b)))
			"bird":
				k.put(perch(k, ["gz.tq", "gz.cr", "gz.em", "gz.vi"][j % 4]), Transform3D(Basis(Vector3.UP, 0.7 + j * 1.9), Vector3(0, 0, b)))
			"wheel":
				k.push(Transform3D(Basis.IDENTITY, Vector3(0, h * 0.40, -d + 0.05)))
				k.lathe_z("gilt", Vector3.ZERO, minf(w * 0.30, 0.3), 0.03, 24)
				k.pop()
	niches(z, r, one)


## a songbird in enamel, 13 cm from beak to tail, its feet at the origin, looking along +z
static func bird(k: Cd, coat := "gz.tq", beak := "gilt") -> String:
	var nm := "bird_%s_%s" % [coat, beak]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.tube(coat, PackedVector3Array([Vector3(0, 0.050, -0.045), Vector3(0, 0.048, -0.022), Vector3(0, 0.050, 0.006), Vector3(0, 0.060, 0.026), Vector3(0, 0.074, 0.036)]), [0.010, 0.021, 0.026, 0.021, 0.014], 10, true)
	p.ball(coat, Vector3(0, 0.082, 0.041), 0.0165, 12, 1.0)
	p.tube(beak, PackedVector3Array([Vector3(0, 0.081, 0.054), Vector3(0, 0.079, 0.072)]), [0.0055, 0.0008], 6, true)
	for s: float in [-1.0, 1.0]:
		p.ball("obs", Vector3(s * 0.0125, 0.086, 0.048), 0.0030, 8, 1.0)
		p.tube(beak, PackedVector3Array([Vector3(s * 0.009, 0.032, 0.004), Vector3(s * 0.010, 0.0, 0.006)]), 0.0018, 5)
		# the wing: three rows laid back along the flank
		for q in 3:
			var a := Vector3(s * (0.024 - 0.002 * q), 0.062 - 0.007 * q, 0.012 - 0.010 * q)
			var b := Vector3(s * (0.010 + 0.002 * q), 0.056 - 0.004 * q, -0.074 + 0.006 * q)
			var m := (a + b) * 0.5
			var up := Vector3(s * 0.006, 0.010, 0)
			p.face(beak if q == 1 else coat, PackedVector3Array([a, m + up, b, m - up]), Vector3(s, 0.3, 0))
			p.face(coat, PackedVector3Array([a, m - up, b, m + up]), Vector3(-s, -0.3, 0))
	for q in 3:
		var x := (q - 1) * 0.010
		var pts := PackedVector3Array([Vector3(x * 0.4, 0.052, -0.040), Vector3(x + 0.006, 0.050, -0.092), Vector3(x, 0.049, -0.104), Vector3(x - 0.006, 0.050, -0.092)])
		p.face(coat, pts, Vector3.UP)
		p.face(coat, pts, Vector3.DOWN)
	return nm


## a bird on a gilt branch in a foot of black stone, for a niche: 0.42 m
static func perch(k: Cd, coat := "gz.tq") -> String:
	var nm := "perch_" + coat
	if k.has_part(nm):
		return nm
	var b := bird(k, coat, "gilt")
	var p := k.piece(nm)
	p.lathe("blk", PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.085, 0.035), v2(0.055, 0.05), v2(0.0, 0.055)]), 16)
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.04, 0), Vector3(0.03, 0.13, 0.0), Vector3(-0.01, 0.22, 0.01), Vector3(0.05, 0.31, 0.0), Vector3(0.13, 0.34, 0.0)]), [0.012, 0.010, 0.008, 0.007, 0.004], 8, true)
	p.tube("gilt", PackedVector3Array([Vector3(-0.01, 0.22, 0.01), Vector3(-0.07, 0.29, 0.02), Vector3(-0.12, 0.31, 0.02)]), [0.007, 0.005, 0.003], 7, true)
	p.put_flat(b, Transform3D(Basis(Vector3.UP, 1.2).scaled(Vector3.ONE * 1.25), Vector3(0.055, 0.314, 0.0)), k)
	return nm


## a pair of slippers of felt, side by side, their toes to +z
static func slippers(k: Cd, key: String) -> String:
	var nm := "slippers_" + key.replace("#", "").replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, s * 0.07), Vector3(s * 0.066, 0.0, 0.0)))
		var sole := func(grow: float) -> PackedVector2Array:
			var l := PackedVector2Array()
			for i in 28:
				var a := TAU * i / 28.0
				l.append(Vector2(cos(a) * (0.041 + 0.008 * sin(a) + grow) + 0.004 * s * sin(a), sin(a) * (0.132 + grow)))
			return l
		p.prism("le.#2a1d14", sole.call(0.0), 0.0, 0.008, {})
		p.prism(key, sole.call(-0.003), 0.008, 0.019, {"bot": false})
		var rows: Array = []      # the upper, from the toe to the instep
		for i in 9:
			var t := i / 8.0
			var zz := lerpf(0.126, 0.004, t)
			var w := 0.041 * sqrt(maxf(1.0 - pow((zz - 0.02) / 0.115, 2.0) * 0.86, 0.02)) + 0.004
			var h := 0.012 + 0.040 * pow(t, 0.62)
			var row := PackedVector3Array()
			for q in 11:
				var a := PI * q / 10.0
				row.append(Vector3(-cos(a) * w + 0.004 * s * zz / 0.132, 0.014 + sin(a) * h, zz - 0.010 * sin(a) * t))
			rows.append(row)
		p.sheet(key, rows, false, 1.0, true)
		p.pop()
	return nm


## a pair of soft boots, left at a door
static func boots(k: Cd, hue := "cr") -> String:
	var nm := "boots_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var kid := hue.contains(".")      # (a stuff by its whole name: leather; else velvet of that hue)
	for s: float in [-1.0, 1.0]:
		var x := s * 0.075
		p.tube(hue if kid else "vt." + hue, PackedVector3Array([Vector3(x, 0.05, -0.10), Vector3(x, 0.052, 0.02), Vector3(x + s * 0.012, 0.043, 0.11), Vector3(x + s * 0.012, 0.036, 0.165), Vector3(x + s * 0.010, 0.036, 0.198)]), [0.046, 0.050, 0.043, 0.030, 0.012], 10, true)
		p.tube(hue if kid else "vt." + hue, PackedVector3Array([Vector3(x, 0.05, -0.095), Vector3(x, 0.16, -0.10), Vector3(x + s * 0.01, 0.27, -0.10)]), [0.046, 0.048, 0.058], 10, true)
		p.lathe_at("bron" if kid else "gilt", v2(x + s * 0.01, -0.10), PackedVector2Array([v2(0.059, 0.255), v2(0.062, 0.267), v2(0.059, 0.281)]), 12)
		p.bx("iron", x - 0.045, 0.0, -0.145, x + 0.045, 0.012, 0.14, 0.004)
	return nm


## a water pipe: a glass belly, a turned stem, a bowl of coals, a hose in cloth
static func qalian(k: Cd, glass := "gz.tq", hue := "cr") -> String:
	var nm := "qalian_%s_%s" % [glass, hue]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.13, 0.0), v2(0.135, 0.02), v2(0.10, 0.035)]), 24)
	p.lathe(glass, PackedVector2Array([v2(0.10, 0.035), v2(0.145, 0.10), v2(0.15, 0.16), v2(0.11, 0.24), v2(0.045, 0.30), v2(0.036, 0.36)]), 28)
	p.lathe("gilt", PackedVector2Array([v2(0.036, 0.36), v2(0.052, 0.375), v2(0.036, 0.39), v2(0.022, 0.42), v2(0.034, 0.46), v2(0.018, 0.50), v2(0.018, 0.60), v2(0.036, 0.63), v2(0.018, 0.66), v2(0.03, 0.72), v2(0.062, 0.76), v2(0.070, 0.79), v2(0.060, 0.79), v2(0.040, 0.765)]), 20)
	p.lathe("g.ember", PackedVector2Array([v2(0.055, 0.782), v2(0.03, 0.80), v2(0.0, 0.803)]), 14)
	p.tube("sk." + hue, Cd.bend(PackedVector3Array([Vector3(0.03, 0.42, 0.0), Vector3(0.20, 0.50, 0.04), Vector3(0.34, 0.20, 0.12), Vector3(0.30, 0.016, 0.28), Vector3(0.05, 0.016, 0.34), Vector3(-0.14, 0.016, 0.24), Vector3(-0.10, 0.016, 0.16)]), 0.09, 5), 0.012, 8)
	return nm


## a mat of cloths lying in a wheel round a place: n of them, each w by l, from r0 out
static func wheel_of_rugs(z: Node3D, r: Dictionary, keys: Array, n: int, x: float, z_: float, r0: float, w: float, l: float, edges: Array, a0 := 0.0) -> void:
	for j in n:
		var a := a0 + TAU * j / n
		carpet(z, r, str(keys[j % keys.size()]), w, l, x + sin(a) * (r0 + l * 0.5), z_ + cos(a) * (r0 + l * 0.5), rad_to_deg(a), str(edges[j % edges.size()]), 0.004 * (j % 2))


## a stair down round a square well: S its side, w the flights', c its middle, y the floor it leaves. n flights of `drop`, clockwise as one looks down, from the
## corner (-x, -z) toward +x; landings in the corners, four posts from top to bottom, a rail toward the shaft. Returns the hole to cut in the floor above
static func square_stair(z: Node3D, c: Vector2, y: float, S: float, w: float, n: int, drop: float, o := {}) -> PackedVector2Array:
	var k: Cd = z.k
	var key: String = o.get("key", "plank")
	var post: String = o.get("post", "beam")
	var h := S * 0.5
	var run := S - 2.0 * w
	var ways := [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
	var corner := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for j in n:
		var d: Vector2 = ways[j % 4]
		var a: Vector2 = c + (corner[j % 4] as Vector2) * (h - w * 0.5) + d * w * 0.5
		var y0 := y - drop / n * j
		flight(z, Vector3(a.x, y0, a.y), d, w, drop / n, run, {"key": key, "nose": o.get("nose", "brass"), "open": true, "soffit": o.get("soffit", key), "rail": o.get("rail", "brass"), "sides": [-1.0, 1.0]})
		if j > 0:
			var m: Vector2 = c + (corner[j % 4] as Vector2) * (h - w * 0.5)
			k.sb(key, m.x - w * 0.5, y0 - 0.16, m.y - w * 0.5, m.x + w * 0.5, y0, m.y + w * 0.5, 0.0)
			var e: Vector2 = c + (corner[j % 4] as Vector2) * (h - 0.05)      # (and round the landing's corner)
			var e0: Vector2 = e - (ways[(j - 1) % 4] as Vector2) * (w - 0.05)
			var e1: Vector2 = e + d * (w - 0.05)
			k.handrail(str(o.get("rail", "brass")), PackedVector3Array([Vector3(e0.x, y0, e0.y), Vector3(e.x, y0, e.y), Vector3(e1.x, y0, e1.y)]), 0.6)
	for q: Vector2 in corner:
		var m := c + q * (h - w + 0.06)
		k.bx(post, m.x - 0.06, y - drop, m.y - 0.06, m.x + 0.06, y + 1.1, m.y + 0.06, 0.008)
		k.sol_box(m.x - 0.06, y - drop, m.y - 0.06, m.x + 0.06, y + 1.1, m.y + 0.06)
	var hole := PackedVector2Array([c + Vector2(-h + w, -h), c + Vector2(h, -h), c + Vector2(h, h), c + Vector2(-h, h), c + Vector2(-h, -h + w), c + Vector2(-h + w, -h + w)])
	return hole


## THE HOIST'S GATE, one at either end of it: two leaves in the side the bearers come and go by, which fold right back when the platform is there and they are near
## (which: 1 above, 2 below: cd_sim_chair.gd hoist()). x: the plane it stands in; z0..z1: the opening; y: the floor. What closes the shaft to a visitor is there always
static func hoist_gate(z: Node3D, nm: String, x: float, z0: float, z1: float, y: float, which: int) -> void:
	var w := (z1 - z0) * 0.5
	var leaf: Array = []
	for s: float in [-1.0, 1.0]:
		var q := Cd.new()      # (its own frame: the hinge at the origin, the leaf along -s z)
		var a := 0.0
		var b := -s * (w - 0.012)
		q.bx("lq.ox", -0.028, 0.06, minf(a, b), 0.028, 0.13, maxf(a, b), 0.006)
		q.bx("lq.ox", -0.034, 0.96, minf(a, b), 0.034, 1.05, maxf(a, b), 0.008)
		q.bx("gilt", -0.022, 1.05, minf(a, b), 0.022, 1.066, maxf(a, b), 0.004)
		for e: float in [a - s * 0.03, b + s * 0.03]:
			q.bx("lq.ox", -0.030, 0.06, e - 0.030, 0.030, 1.05, e + 0.030, 0.006)
		for n: float in [-1.0, 1.0]:
			q.quad("ja.g", Vector3(n * 0.004, 0.13, a), Vector3(n * 0.004, 0.13, b), Vector3(n * 0.004, 0.96, b), Vector3(n * 0.004, 0.96, a), Vector3(n, 0, 0))
		for e: float in [0.22, 0.86]:
			q.lathe_z("iron", Vector3(0.0, e, 0.0), 0.040, 0.05, 10)
		leaf.append([z.mover(nm + ("N" if s < 0.0 else "S"), q, Transform3D(Basis.IDENTITY, Vector3(x, y, z0 if s < 0.0 else z1))), s])
	(z.k as Cd).sol_box(x - 0.05, y, z0 - 0.5, x + 0.05, y + 1.1, z1 + 0.5)
	var now := [-1.0]
	z.tick(func(dt: float) -> void:
		var want: float = (z.host.call("hoist") as Vector3)[which] if z.host != null and z.host.has_method("hoist") else 0.0
		var to: float = want if float(now[0]) < 0.0 else move_toward(float(now[0]), want, dt * 0.55)
		if to == float(now[0]):
			return
		if float(now[0]) == 0.0:
			z.host.sound("door", z.to_global(Vector3(x, y + 1.0, (z0 + z1) * 0.5)), 0.4)
		now[0] = to
		var e := to * to * (3.0 - 2.0 * to)
		for q: Array in leaf:
			(q[0] as Node3D).basis = Basis(Vector3.UP, float(q[1]) * e * PI * 0.965))
