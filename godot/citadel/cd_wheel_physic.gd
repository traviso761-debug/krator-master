extends RefCounted
## THE PHYSICIANS' ROOM (second draft, 2026-12-27). It had a wall of coloured bottles, and looked like a sorcerer's shop. The White Lily's colour is white, and here everything is:
## marble, lime, glaze, linen, silver; so that the only colour in the room is what one takes. It lies heaped in open bowls on a stair of marble as long as the wall, as a person is
## arranged: what is for the head on top, what is for the feet at the bottom. Over the drawers somebody cut open like a house. In the middle the balance on which he is weighed
## against coin at the turn of the year. Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const MILK := Color(1.0, 0.968, 0.915)
const HALF := 4.40       # the stair: so long to either side of the wall's middle
const TIERS := 5
const FOOT := 0.66       # its first step
const RISE := 0.20
const RUN := 0.225
const OUT := 1.46        # how far its front stands from the wall
const ROW := 29          # bowls to a step
const GONE := Vector2i(17, 3)      # the one that is out: in the row that is for the heart
static var bowls := 0
## what there is: the stuff, its colour, how it lies, how high it is heaped (metres)
const DRUGS := [["pw", "#c98a12", "dust", 0.085], ["pw", "#7c2415", "dust", 0.080], ["pw", "#141c48", "cake", 0.05], ["pw", "#cfc650", "lump", 0.05], ["pw", "#2f8f7c", "lump", 0.055], ["pw", "#a92a1a", "dust", 0.075],
	["pw", "#1c6e4a", "dust", 0.080], ["pw", "#1f3f98", "dust", 0.078], ["pw", "#d79c1c", "lump", 0.055], ["pg", "#4c0c22", "grain", 0.055], ["pw", "#1b1b1c", "lump", 0.05], ["pg", "#dedcd4", "grain", 0.060], ["pw", "#d8d0be", "dust", 0.080],
	["pw", "#a9652a", "dust", 0.075], ["sk", "#a34558", "petal", 0.050], ["sk", "#cc7a18", "petal", 0.050], ["sk", "#3546a0", "petal", 0.045], ["pg", "#7d8c6a", "grain", 0.050], ["pw", "#6b3a20", "stick", 0.05], ["pw", "#93260f", "stick", 0.035],
	["pw", "#a5742c", "lump", 0.050], ["sk", "#46562c", "petal", 0.045], ["pw", "#b8742a", "lump", 0.045], ["pw", "#532a68", "dust", 0.075], ["pw", "#6c9cc6", "dust", 0.078], ["pw", "#63662c", "dust", 0.078], ["pw", "#e4ded0", "lump", 0.045], ["sk", "#d9cfb4", "petal", 0.045]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.white", {
		"floor": {"key": "cal", "border": [[0.35, "serp"], [0.03, "silv"]], "wells": [], "dots": [1.05, ["serp", "amaz.d", "serp"]]},
		"bands": [[0.0, 0.18, "serp"], [0.18, 1.96, "gn.wh"], [1.96, 2.04, "serp"], [2.04, 2.07, "silv"], [2.07, 99.0, "net"]],
		"door": {"h": {"orders": [[0.08, -0.05, "silv"], [0.24, 0.05, "gn.wh"], [0.06, 0.06, "silv"]], "rev": "ta.wh"}}, "at": {"wheel.hub": {"h": 2.96}},
		"wall": [], "ceil": {"k": "vault", "key": "net", "kind": "persian", "press": 0.56, "rib": "gn.wh", "gap": 2.8, "rw": 0.3, "rd": 0.10, "end": "net"}, "wall_h": 3.4}, {"h": 3.4})
	_stair(z, r)
	_balance(z, r)
	_picture(z, r)
	Rooms.furnish(z, r, [["xanadu_common_apothecary_chest", -2.1, -6.6, 0.0], ["xanadu_common_apothecary_chest", 0.0, -6.6, 0.0], ["xanadu_common_apothecary_chest", 2.1, -6.6, 0.0], ["xanadu_works_herb_bench", 4.6, -5.9, 0.0], ["xanadu_works_herb_still", -5.4, -5.5, 45.0],
		["xanadu_order_lily_hospital_bed", 3.8, 4.8, 0.0], ["xanadu_order_lily_hospital_bed", 1.4, 4.8, 0.0], ["xanadu_works_scribe_desk", -3.4, 5.9, 180.0], ["xanadu_common_stool", 4.65, -5.28, 0.0]])
	for q: Array in [[-5.45, 5.75], [5.3, 6.1], [5.3, -3.6], [5.3, 3.4]]:
		Sets.pot(z, r, "treelily", q[0], q[1], 0.7, "gz.wh", "silv", 1.0)
	for x: float in [-3.4, 3.4]:      # (what comes back from a white vault)
		z.omni(Rooms.p3(r, x, 4.35, 0.0), MILK, 1.70, 10.0, {"shadow": false, "gi": 0.3, "fog": 0.0, "spec": 0.0})
	_herbs(z, r)
	k.put(linen_screen(k), Transform3D(Basis(Vector3.UP, 0.06), Rooms.p3(r, 2.60, 0.0, 2.55)))
	k.push(Transform3D(Basis(Vector3.UP, 0.06), Rooms.p3(r, 2.60, 0.0, 2.55)))
	k.sol_box(-1.55, 0.0, -0.16, 1.55, 1.8, 0.16)
	k.pop()
	for q: Array in [[-2.6, -4.2], [-2.6, 4.2], [3.0, 0.0]]:
		Sets.hung(z, r, "bowl", q[0], q[1], 6.4, 2.8, 0.58, 9.5, {"r": 0.30, "key": "silv", "col": MILK, "role": {}, "shadow": q[0] > 0.0})
	z.probe(Rooms.p3(r, 0, 3.4, 0), Vector3(12.7, 7.0, 14.2), {"box": true, "interior": true, "off": Vector3(3.0, -1.2, 0)})
	z.thing({"id": "wheel.scales", "p": Rooms.p3(r, -2.6, 1.4, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "wheel.drawers", "p": Rooms.p3(r, 0.0, 1.0, -6.3), "kind": "open"})
	z.thing({"id": "wheel.body", "p": Rooms.p3(r, 0.0, 3.2, -6.8), "kind": "look", "reach": 4.6})


# ------------------------------------------------------------------ what one takes
## the stair of bowls along the west wall, and behind it a sheet of milky glass with lamps
static func _stair(z: Node3D, r: Dictionary) -> void:
	Sets.on(z, r, 3, func(_L: float) -> void:
		var k: Cd = z.k
		# its body: a front with ten drawers in it, and five steps
		k.bx("serp", -HALF, 0.0, 0.0, HALF, 0.12, OUT - 0.05, 0.0, "nb")
		k.bx("cal", -HALF, 0.12, 0.0, HALF, FOOT - 0.045, OUT - 0.02, 0.0, "ntb")
		for j in 10:
			var x := -HALF + 2.0 * HALF * (j + 0.5) / 10.0
			Parts.raised(k, "cal", Cd.rect2(x - 0.385, 0.185, x + 0.385, FOOT - 0.105), OUT - 0.02, OUT - 0.004)
			for s: float in [-1.0, 1.0]:
				k.ball("silv", Vector3(x + s * 0.20, 0.37, OUT + 0.006), 0.014, 10)
		for j in TIERS + 1:
			var y := FOOT + RISE * j
			var front := OUT - RUN * j
			if j > 0:
				k.quad("cal", Vector3(-HALF, y - RISE, front - 0.02), Vector3(HALF, y - RISE, front - 0.02), Vector3(HALF, y - 0.045, front - 0.02), Vector3(-HALF, y - 0.045, front - 0.02), Vector3(0, 0, 1))
			var back := front - RUN if j < TIERS else 0.03
			k.bx("cal", -HALF - 0.03, y - 0.045, back - 0.04, HALF + 0.03, y, front, 0.006, "nb" if j < TIERS else "n")
			for s: float in [-1.0, 1.0]:      # its two ends
				k.quad("cal", Vector3(s * HALF, 0.12, back - 0.02), Vector3(s * HALF, 0.12, front - 0.02), Vector3(s * HALF, y - 0.04, front - 0.02), Vector3(s * HALF, y - 0.04, back - 0.02), Vector3(s, 0, 0))
			# a rail of silver, a finger over the edge
			k.tube("silv", PackedVector3Array([Vector3(-HALF - 0.01, y + 0.034, front - 0.014), Vector3(HALF + 0.01, y + 0.034, front - 0.014)]), 0.0042, 7, true)
			for q in 11:
				var x := -HALF + 2.0 * HALF * q / 10.0
				k.tube("silv", PackedVector3Array([Vector3(x, y - 0.002, front - 0.014), Vector3(x, y + 0.034, front - 0.014)]), 0.0034, 6)
		# one kind lies in several bowls beside and over one another: which, is settled by the nearest of so many places
		var rng := RandomNumberGenerator.new()
		rng.seed = 90417
		var places: Array = []
		for i in DRUGS.size():
			places.append(v2(rng.randf() * ROW, rng.randf_range(-0.4, TIERS - 0.6)))
		for q in 14:      # (they keep their distance)
			for i in places.size():
				for l in places.size():
					if i != l:
						var d: Vector2 = (places[i] - places[l]) * v2(1.0, 2.2)
						if d.length() < 5.0:
							places[i] = (places[i] as Vector2) + d.normalized() * v2(0.35, 0.10)
				places[i] = v2(clampf(places[i].x, 0.0, ROW - 1.0), clampf(places[i].y, 0.0, TIERS - 1.0))
		bowls = 0
		for j in TIERS:
			for i in ROW:
				if Vector2i(i, j) == GONE:
					continue
				var best := 0
				var far := 1e9
				for l in places.size():
					var d: float = ((places[l] as Vector2 - v2(i, j)) * v2(1.0, 2.0)).length()
					if d < far:
						far = d
						best = l
				var at := Vector3(-HALF + 2.0 * HALF * (i + 0.5) / ROW, FOOT + RISE * j, OUT - RUN * (j + 0.5) - 0.005)
				_serve(k, best, rng.randi() % 3, at, rng.randf() * TAU, rng.randf_range(0.90, 1.08))
				bowls += 1
		# the one from the row for the heart, by itself on a small table of the same marble, a spoon in it
		k.push(Transform3D(Basis.IDENTITY, Vector3(HALF + 0.52, 0.0, 1.05)))
		k.lathe("cal", PackedVector2Array([v2(0.0, 0.0), v2(0.17, 0.0), v2(0.17, 0.03), v2(0.06, 0.06), v2(0.045, 0.30), v2(0.055, 0.72), v2(0.10, 0.785)]), 24)
		k.lathe("cal", PackedVector2Array([v2(0.10, 0.785), v2(0.27, 0.785), v2(0.276, 0.80), v2(0.27, 0.815), v2(0.0, 0.815)]), 32)
		_serve(k, 9, 0, Vector3(0.02, 0.815, -0.03), 0.7, 1.0)
		k.tube("silv", PackedVector3Array([Vector3(0.03, 0.876, -0.02), Vector3(0.075, 0.905, 0.03), Vector3(0.135, 0.935, 0.085)]), [0.0030, 0.0024, 0.0034], 7, true)
		k.sol_cyl(Vector3.ZERO, 0.27, 0.82)
		k.pop()
		z.thing({"id": "wheel.phials", "p": z.k.xf * Vector3(HALF - 1.4, 1.30, 0.9), "kind": "look", "reach": 3.2})
		# behind the top step the sheet of milky glass, in silver
		var y0 := FOOT + RISE * TIERS
		const Y1 := 3.26
		var T := (k.xf.basis * Vector3.RIGHT).normalized()
		var c0 := k.xf * Vector3(-HALF, y0, 0.0)
		k.plate("ph.back", Cd.rect2(-HALF + 0.10, y0 + 0.10, HALF - 0.10, Y1 - 0.10), 0.035, {"uo": v2(-c0.dot(T), c0.y)})
		for s: float in [-1.0, 1.0]:
			k.bx("cal", minf(s * (HALF - 0.10), s * HALF), y0, 0.0, maxf(s * (HALF - 0.10), s * HALF), Y1, 0.10, 0.006, "nb")
		k.bx("cal", -HALF + 0.10, y0, 0.0, HALF - 0.10, y0 + 0.10, 0.09, 0.0, "nbwe")
		k.bx("cal", -HALF - 0.05, Y1 - 0.10, 0.0, HALF + 0.05, Y1, 0.14, 0.008, "n")
		for q in range(1, 10):
			var x := -HALF + 2.0 * HALF * q / 10.0
			k.bx("silv", x - 0.011, y0 + 0.10, 0.035, x + 0.011, Y1 - 0.10, 0.062, 0.003, "ntb")
		for q in range(1, 3):
			var y := lerpf(y0 + 0.10, Y1 - 0.10, q / 3.0)
			k.bx("silv", -HALF + 0.10, y - 0.008, 0.035, HALF - 0.10, y + 0.008, 0.056, 0.002, "nwe")
		# and before it the jars: painted, and tied over with parchment
		for q in 15:
			var x := -HALF + 0.42 + (2.0 * HALF - 0.84) * q / 14.0
			k.put(Parts.painted_jar(k, 0.40) if q % 3 == 1 else jar(k, 0.25 if q % 3 else 0.29), Transform3D(Basis(Vector3.UP, 1.9 * q), Vector3(x, y0, 0.205)))
		k.sol_box(-HALF, 0.0, 0.0, HALF, 1.4, OUT)
		k.sol_box(-HALF, 1.4, 0.0, HALF, 3.2, 0.42)
		# light: what comes through the glass; and a row of lamps behind the head-piece that shines down on it all
		var F := k.xf
		z.area(F * Vector3(0.0, 2.45, 0.16), F.basis * Vector3(0, -0.15, 1), 8.4, 1.3, MILK, 0.42, 7.0, {"shadow": false, "spec": 0.05})
		z.area(F * Vector3(0.0, 3.24, 0.95), F.basis * Vector3(0, -1.0, -0.10), 8.4, 0.12, MILK, 1.45, 3.4, {"gi": 0.7, "spec": 0.4}))
	z.k.bx("silv", -21.10, 3.24, -4.4, -20.98, 3.275, 4.4, 0.004, "")      # (the trough they are in, on six rods)
	for q in 6:
		z.k.tube("silv", PackedVector3Array([Vector3(-21.04, 3.27, -4.0 + 1.6 * q), Vector3(-21.98, 3.62, -4.0 + 1.6 * q)]), 0.008, 6)


## a bowl of something, its foot at `at`
static func _serve(k: Cd, i: int, variant: int, at: Vector3, yaw: float, s: float) -> void:
	k.put(bowl(k), Transform3D(Basis(Vector3.UP, yaw), at))
	k.put(heap(k, i, variant), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(1.0, s, 1.0)), at + Vector3(0, 0.047, 0)))


static func bowl(k: Cd) -> String:
	if k.has_part("drugbowl"):
		return "drugbowl"
	var p := k.piece("drugbowl")
	p.lathe("gz.#e9e7df", PackedVector2Array([v2(0.0, 0.008), v2(0.040, 0.006), v2(0.043, 0.0), v2(0.047, 0.0), v2(0.046, 0.012), v2(0.076, 0.030), v2(0.094, 0.052), v2(0.099, 0.068), v2(0.0965, 0.0695), v2(0.091, 0.054), v2(0.080, 0.040)]), 24)
	return "drugbowl"


## what is in it: r 0.088 across its foot, which lies a hand's thickness under the rim
static func heap(k: Cd, i: int, variant: int) -> String:
	var nm := "drug_%d_%d" % [i, variant]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var d: Array = DRUGS[i]
	var key: String = "%s.%s" % [d[0], d[1]]
	var how: String = d[2]
	var high: float = d[3]
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + i * 7 + variant * 1009
	const R := 0.0885
	var lean := rng.randf() * TAU
	var up := func(q: float, a: float) -> float:      # its surface: a cone that has slid a little on one side
		var h: float = high * pow(1.0 - q, 1.0 + 0.5 * q) * (1.0 + 0.16 * cos(a - lean) * sin(PI * q))
		return h + 0.0030 * sin(a * 3.0 + i) * sin(PI * q) + 0.0022 * sin(a * 7.0 + variant) * q * (1.0 - q) * 4.0
	var under := "pw." + str(d[1])
	var low := 1.0 if how in ["dust", "grain"] else 0.55
	var rows: Array = []
	for j in 7:
		var q := j / 6.0
		var row := PackedVector3Array()
		for g in 20:
			var a := TAU * g / 20.0
			row.append(Vector3(cos(a) * R * q, float(up.call(q, a)) * low + 0.004 * (1.0 - q), sin(a) * R * q))
		row.append(row[0])
		rows.append(row)
	p.sheet(key if how in ["dust", "grain"] else under, rows, true, 1.0)
	match how:
		"lump", "cake":
			for q in (17 if how == "lump" else 13):
				var t := sqrt((q + 0.5) / 17.0)
				var a := q * 2.4 + variant
				var s := rng.randf_range(0.0085, 0.0150) if how == "lump" else 0.0135
				var b := Basis(Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5).normalized(), rng.randf() * TAU) if how == "lump" else Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3))
				p.push(Transform3D(b, Vector3(cos(a) * R * 0.80 * t, high * (1.0 - t) * 0.85 + s * 0.5, sin(a) * R * 0.80 * t)))
				p.bx(key, -s, -s * 0.66, -s * 0.85, s, s * 0.66, s * 0.85, s * (0.42 if how == "lump" else 0.12), "")
				p.pop()
		"petal":
			for q in 54:
				var t := sqrt(rng.randf())
				var a := rng.randf() * TAU
				var s := rng.randf_range(0.010, 0.017)
				p.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.7, 0.7)), Vector3(cos(a) * R * 0.90 * t, high * (1.0 - t) * 0.8 + rng.randf_range(0.002, 0.012), sin(a) * R * 0.90 * t)))
				p.sheet(key, [PackedVector3Array([Vector3(-s, 0.0, -s * 0.10), Vector3(-s, 0.0, s * 0.10)]), PackedVector3Array([Vector3(0, s * 0.30, -s * 0.62), Vector3(0, s * 0.30, s * 0.62)]), PackedVector3Array([Vector3(s, 0.0, -s * 0.16), Vector3(s, 0.0, s * 0.16)])], false, 1.0)
				p.pop()
		"stick":
			for q in 26:
				var a := rng.randf() * TAU
				var l := rng.randf_range(0.030, 0.052) if i != 19 else rng.randf_range(0.014, 0.026)
				var c := Vector3(rng.randf_range(-1, 1) * R * 0.40, high * rng.randf_range(0.35, 0.95), rng.randf_range(-1, 1) * R * 0.40)
				var e := Vector3(cos(a) * l, rng.randf_range(-0.006, 0.010), sin(a) * l)
				p.tube(key, PackedVector3Array([c - e, c + Vector3(0, 0.002, 0), c + e]), 0.0044 if i != 19 else 0.0011, 5, true)
	return nm


## a drug jar with a waist, painted, tied over with parchment
static func jar(k: Cd, h: float) -> String:
	var nm := "drugjar_%d" % int(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var r := 0.068
	Parts.turn(p, "gz.wh", [[r * 0.78, 0.0], [r * 0.84, h * 0.03]], 28)
	var at := p.buf("ja.b").u.size()
	Parts.turn(p, "ja.b", [[r * 0.84, h * 0.03], [r, h * 0.12], [r * 0.90, h * 0.34], [r * 0.86, h * 0.52], [r * 0.92, h * 0.70], [r, h * 0.84], [r * 0.80, h * 0.92], [r * 0.78, h * 0.96]], 30)
	Parts._wrap(p, "ja.b", at, r)
	p.lathe("hide", PackedVector2Array([v2(r * 0.86, h * 0.915), v2(r * 0.90, h * 0.93), v2(r * 0.84, h * 0.955), v2(r * 0.86, h * 0.995), v2(r * 0.80, h * 1.01), v2(0.0, h * 1.018)]), 24)
	p.lathe("rope", PackedVector2Array([v2(r * 0.84, h * 0.945), v2(r * 0.885, h * 0.955), v2(r * 0.84, h * 0.965)]), 20)
	return nm


# ------------------------------------------------------------------ the balance
## he is weighed on it at the turn of the year, against coin: a beam five metres long
static func _balance(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -2.6, 0, 0)))
	k.prism("cal", Cd.rect2(-1.0, -3.2, 1.0, 3.2), 0.0, 0.16)
	k.bx("silv", -1.01, 0.12, -3.21, 1.01, 0.145, 3.21, 0.0, "tb")
	k.put(k.column("flute", 3.9, 0.17, {"key": "cal", "gold": "silv", "cap": 0.34, "name": "bal"}), Transform3D(Basis.IDENTITY, Vector3(0, 0.16, 0)))
	k.ball("silv", Vector3(0, 4.2, 0), 0.13, 20, 1.0)
	for s: float in [-1.0, 1.0]:
		k.put(k.wheel_part("silv", 8, 0.10), Transform3D(Basis(Vector3.UP, s * PI * 0.5).scaled(Vector3.ONE * 0.24), Vector3(s * 0.13, 4.2, 0)))
	var tilt := 0.09      # (it is never level: the Sultan's side stays down)
	k.push(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, 4.2, 0)))
	k.tube("silv", PackedVector3Array([Vector3(0, 0.0, -2.5), Vector3(0, 0.12, 0.0), Vector3(0, 0.0, 2.5)]), [0.035, 0.075, 0.035], 12, true)
	k.tube("silv", PackedVector3Array([Vector3(0, 0.10, 0.0), Vector3(0, 0.62, 0.0)]), [0.016, 0.004], 8, true)      # its tongue
	k.pop()
	for s: float in [-1.0, 1.0]:
		var end := Vector3(0, 4.2 - s * 2.5 * sin(tilt), s * 2.5 * cos(tilt))
		var y := end.y - 3.15
		for j in 4:
			var a := TAU * (j + 0.5) / 4.0
			k.tube("silv", PackedVector3Array([end, Vector3(cos(a) * 0.72, y, end.z + sin(a) * 0.72)]), 0.012, 6)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, y, end.z)))
		k.lathe("silv", PackedVector2Array([v2(0.0, -0.06), v2(0.55, -0.05), v2(0.80, 0.02), v2(0.84, 0.05), v2(0.78, 0.045), v2(0.5, -0.01), v2(0.0, -0.02)]), 36)
		if s > 0.0:
			k.put(Parts.cushion(k, "vt.#6a1a18", 0.95, 0.95, 0.24), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)))
		else:
			for q in 9:
				var a := TAU * q / 8.0
				k.put(bag(k), Transform3D(Basis(Vector3.UP, a * 2.0), Vector3(cos(a) * 0.42, 0.0, sin(a) * 0.42) if q < 8 else Vector3(0, 0.0, 0)))
		k.pop()
	k.sol_box(-0.95, 0.0, -3.2, 0.95, 0.9, 3.2)
	k.pop()


## a bag of a thousand quds, tied and sealed
static func bag(k: Cd) -> String:
	if k.has_part("bag"):
		return "bag"
	var p := k.piece("bag")
	p.lathe("le.#5b4636", PackedVector2Array([v2(0.0, 0.0), v2(0.13, 0.0), v2(0.17, 0.05), v2(0.165, 0.14), v2(0.10, 0.23), v2(0.035, 0.27), v2(0.06, 0.32), v2(0.075, 0.35), v2(0.0, 0.33)]), 16)
	p.lathe("gilt", PackedVector2Array([v2(0.045, 0.262), v2(0.05, 0.275), v2(0.045, 0.288)]), 12)
	return "bag"


# ------------------------------------------------------------------ the picture, and what hangs to dry
## somebody cut open like a house (data/art/pi_body.jpg, tools/make_body.py): a scroll over the drawers, in the silks it was given long after it was painted
static func _picture(z: Node3D, r: Dictionary) -> void:
	const W := 1.14        # half of it, and how high it is; then the silks round it
	const HIGH := 3.04
	const SIDE := 0.21
	const OVER := 0.25
	const UNDER := 0.33
	const HEAD := 5.82     # the batten it hangs from
	Sets.on(z, r, 0, func(_L: float) -> void:
		var k: Cd = z.k
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.009), Vector3(0.0, HEAD, 0.026)))      # (the roller at its foot holds it off the wall)
		var y0 := -OVER - HIGH
		k.skin("da.#571a22", -W - SIDE, W + SIDE, y0 - UNDER, 0.0, [Cd.rect2(-W - 0.034, y0 - 0.034, W + 0.034, y0 + HIGH + 0.034)], 0.0)
		k.skin("da.#9c7430", -W - 0.036, W + 0.036, y0 - 0.036, y0 + HIGH + 0.036, [Cd.rect2(-W, y0, W, y0 + HIGH)], 0.0012)
		k.piece_of("pi.body", Vector3(-W, y0, 0.002), Vector3(W, y0, 0.002), Vector3(W, y0 + HIGH, 0.002), Vector3(-W, y0 + HIGH, 0.002), Rect2(0, 0, 1, 1))
		k.tube("wal.o", PackedVector3Array([Vector3(-W - SIDE - 0.02, 0.004, 0.002), Vector3(W + SIDE + 0.02, 0.004, 0.002)]), 0.015, 10, true)
		k.tube("wal.o", PackedVector3Array([Vector3(-W - SIDE - 0.05, y0 - UNDER, 0.0), Vector3(W + SIDE + 0.05, y0 - UNDER, 0.0)]), 0.027, 14, true)
		for s: float in [-1.0, 1.0]:
			k.ball("silv", Vector3(s * (W + SIDE + 0.066), y0 - UNDER, 0.0), 0.034, 16)
			k.tube("wo.#54201a", PackedVector3Array([Vector3(s * 0.62, 0.012, 0.002), Vector3(0.0, 0.30, -0.010)]), 0.0035, 6)
			# two ribbons, for tying it when it is rolled up
			Parts.cloth(k, "da.#7a2a1c", 0.040, 0.86, 2, 10, func(u: float, v: float) -> Vector3:
				return Vector3(s * 0.62 + (u - 0.5) * 0.040, 0.010 - 0.86 * v, 0.022 + 0.007 * sin(v * 7.0 + s) - 0.012 * v + 0.004 * (u - 0.5) * sin(v * 11.0)), true, true)
		k.ball("silv", Vector3(0.0, 0.305, -0.008), 0.016, 12)
		# and its veil, which is let down over it when somebody ill is brought in, tied up in four loops
		Parts.cloth(k, "da.#a37a2c", 2.0 * (W + SIDE) - 0.04, 0.22, 96, 8, func(u: float, v: float) -> Vector3:
			var q := absf(sin(u * PI * 4.0))
			var fall := (0.085 + 0.135 * pow(q, 0.75)) * v
			return Vector3((u - 0.5) * (2.0 * (W + SIDE) - 0.04) + 0.010 * sin(u * 97.0) * (1.0 - q), 0.004 - fall, 0.020 + 0.022 * sin(v * PI) * (0.35 + q) + 0.0045 * sin(v * 26.0 + 5.0 * q) * q), true, true)
		k.pop()
		z.spot(k.xf * Vector3(0.0, 5.15, 2.9), k.xf * Vector3(0.0, HEAD - OVER - HIGH * 0.48, 0.0), MILK, 0.62, 6.0, 38.0, {"soft": true, "gi": 0.3, "spec": 0.15}))


## a folding screen between the beds and the rest: four leaves of white linen, gathered on rods, in frames of silver
static func linen_screen(k: Cd, n := 4, W := 0.76, metal := "silv", linen := "leinen", full := 1.0) -> String:      # (full: how deep the linen lies in folds)
	var nm := "linenscreen%d_%d_%s_%s" % [n, int(W * 100), metal, linen]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for i in n:
		var way := 0.34 if i % 2 == 0 else -0.34
		var x0 := (i - n * 0.5) * W * cos(0.34)
		p.push(Transform3D(Basis(Vector3.UP, way), Vector3(x0, 0.0, -0.127 * (1.0 if i % 2 else -1.0))))
		for x: float in [0.012, W - 0.012]:
			p.tube(metal, PackedVector3Array([Vector3(x, 0.02, 0), Vector3(x, 1.80, 0)]), 0.0095, 8, true)
			p.ball(metal, Vector3(x, 1.815, 0), 0.017, 10, 1.0)
			p.ball(metal, Vector3(x, 0.016, 0), 0.016, 8, 1.0)
		for y: float in [0.24, 1.74]:
			p.tube(metal, PackedVector3Array([Vector3(0.012, y, 0), Vector3(W - 0.012, y, 0)]), 0.0060, 8, true)
		# it is gathered on both rods: ten folds to a leaf, no two alike, which let go of one another half way down
		Parts.cloth(p, linen, (W - 0.05) * 1.55, 1.50, 120 if full > 0.9 else 60, 9, func(u: float, v: float) -> Vector3:
			var f := u * TAU * (10.0 if full > 0.9 else 5.0) + 1.5 * sin(u * 9.0 + i * 2.1) + 0.55 * sin(v * 2.4 + u * 17.0 + i)
			var slack := 0.42 + 0.58 * sin(PI * clampf(v, 0.03, 0.97))
			return Vector3(0.025 + (W - 0.05) * u + full * 0.0075 * sin(2.0 * f) * slack, 1.752 - 1.524 * v, full * (0.0185 * sin(f) + 0.0055 * sin(2.3 * f + 1.0 + i)) * slack), true, true)
		p.pop()
	return nm


## a rail over the beds with herbs hung on it by their feet
static func _herbs(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var g = z.grow()
	const Y := 3.30
	var a := Rooms.p3(r, -5.0, Y, 3.55)
	var b := Rooms.p3(r, 5.2, Y, 3.55)
	k.tube("silv", PackedVector3Array([a, b]), 0.013, 8, true)
	for q in 4:
		var x := lerpf(a.x, b.x, (q + 0.5) / 4.0)
		k.tube("silv", PackedVector3Array([Vector3(x, Y, a.z), Vector3(x, Y + 1.7, a.z)]), 0.006, 6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 28
	var kinds := ["salvia", "tea", "poppy", "salvia", "flaxb", "aster", "tea", "daisy", "salvia", "osmanthus", "indigo", "aster", "penst", "salvia", "poppy", "daisy"]
	for i in 25:
		var x := lerpf(a.x + 0.25, b.x - 0.25, i / 24.0) + rng.randf_range(-0.06, 0.06)
		var key: String = kinds[(i * 7) % kinds.size()]
		var drop := rng.randf_range(0.10, 0.22)
		k.tube("rope", PackedVector3Array([Vector3(x, Y + 0.012, a.z), Vector3(x + 0.004, Y - drop - 0.02, a.z)]), 0.0028, 4)
		k.tube("rope", PackedVector3Array([Vector3(x - 0.020, Y - drop - 0.030, a.z), Vector3(x + 0.020, Y - drop - 0.030, a.z)]), 0.012, 6, true)
		if not g.at.has(key):
			g.at[key] = []
		for q in 3:
			var turn := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, PI + rng.randf_range(-0.10, 0.10))
			(g.at[key] as Array).append(Transform3D(turn.scaled(Vector3(0.50, 0.92, 0.50) * rng.randf_range(0.78, 1.0)), Vector3(x + rng.randf_range(-0.015, 0.015), Y - drop, a.z)))
