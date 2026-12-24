extends RefCounted
## THE ENVOYS' HOUSE from without (2026-12-24): a world's fair got up by people who have not travelled. In the middle a white hall of the country's own sort, its frieze
## in the pink that is in nobody's flag, with six flags on its porch; and grown on to it from every side, as if each had arrived by itself overnight, the neighbours'
## houses as the masons had them described: a box of iron plates whose weathercock is riveted down; two mud towers that have gone on up through the roof; a white cube
## with a clock that has no hands, out of whose window the papers have been blowing for a hundred and forty years; a green hill with one eye; a stair for a frightened
## sun; and, lying across the bath to keep it company, the largest of the enemy. Behind them the pantry, with the only chimney that smokes.
## Axes: the house's own (cd_z_envoys.gd), set down at AT.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Envoys := preload("res://citadel/cd_z_envoys.gd")
const Abroad := preload("res://citadel/cd_envoys_rooms.gd")

const AT := Vector3(-181.0, 0.4, 145.0)
const G := -0.3                          # the walls' foot, in the citadel's own height
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const NOBODY := "pt.#dd8f8c"             # the pink
const MUD := "ad.#c98d4b"
const DUSK := "ta.#4b2170"               # Voth's violet


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a rectangle of the house, in the citadel's axes
static func at(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(x0 + AT.x, z0 + AT.z, x1 + AT.x, z1 + AT.z)


## the citadel's height of something that lies y over the house's floor
static func up(y: float) -> float:
	return y + AT.y


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	_hall(z, k)
	_porch(z, k)
	_iron(z, k)
	_mud(z, k)
	_cube(z, k)
	_pantry(z, k)
	_jaws(z, k)
	_hill(z, k)
	_stair(z, k)
	_grounds(z, k)


# ------------------------------------------------------------------ the hall and its porch
static func _hall(z: Node3D, k: Cd) -> void:
	var st: Dictionary = Shell.WHITE.duplicate(true)
	st["lean"] = 0.03
	(st["frieze"] as Dictionary)["key"] = NOBODY
	var row: Array = []
	for i in 9:
		row.append(Shell.window(-16.0 + 4.0 * i, 6.02 - 5.40, 1.5, 1.30, {"head": "flat", "orders": [[0.14, -0.03, "pt.bk"]], "brow": ""}))
	Shell.block(z, at(-21.9, -7.9, 18.9, 7.9), G, up(9.4), st, {0: row, 2: row.duplicate(true)}, {"behind": false, "from": {0: up(5.4), 1: up(7.6), 2: up(5.4)}, "solid": true})
	Roofs.life(z, Rect2(AT.x - 21.0, AT.z - 7.0, 39.0, 14.0), up(8.8), 31, {"keep": [Rect2(AT.x - 8.0, AT.z - 4.4, 13.0, 8.8)], "fill": 0.45, "kinds": ["pots", "shade", "bed", "flags"]})
	# a roof of its own in the middle, of gilt copper, as a guest house of rank has
	k.push(Transform3D(Basis.IDENTITY, AT))
	for q: Array in [[-7.0, -3.2], [-3.2, -3.2], [0.6, -3.2], [4.4, -3.2], [-7.0, 3.2], [-3.2, 3.2], [0.6, 3.2], [4.4, 3.2]]:
		k.sb("lq.cr", q[0] - 0.13, 8.8, float(q[1]) - 0.13, q[0] + 0.13, 11.2, float(q[1]) + 0.13, 0.02)
		k.bx("gilt", q[0] - 0.19, 11.2, float(q[1]) - 0.19, q[0] + 0.19, 11.36, float(q[1]) + 0.19, 0.01)
	k.bx("lq.#c2574f", -7.3, 11.36, -3.45, 4.7, 11.66, 3.45, 0.01)
	k.bx("gilt", -7.4, 11.66, -3.55, 4.8, 11.74, 3.55, 0.01)
	Shell.hipped(k, "copp", Vector3(-1.3, 11.74, 0.0), 7.3, 4.5, 2.3, {"under": "lq.#c2574f", "lift": 0.5})
	k.pop()


static func _porch(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.0, "foot": [], "body": "pt.wh", "frieze": {"key": NOBODY, "h": 0.8, "disc": 2.3}, "cap": "cu.bk", "crest": ""}
	Shell.block(z, at(18.6, -9.9, 24.5, 9.9), G, up(8.32), st, {}, {"behind": false, "skip": [3], "from": {0: up(6.98), 1: up(6.98), 2: up(6.98)}, "gold": ""})
	k.push(Transform3D(Basis.IDENTITY, AT))
	for s: float in [-1.0, 1.0]:      # its two ends, and the bench along the outer bays
		var a := minf(s * 9.02, s * 9.9)
		var b := maxf(s * 9.02, s * 9.9)
		k.sb("poly", 18.6, -1.6, a - (0.05 if s < 0.0 else 0.0), 24.55, 0.75, b + (0.05 if s > 0.0 else 0.0), 0.02)
		k.sb("pt.wh", 18.6, 0.75, a, 24.5, 7.0, b, 0.0)
		k.sb("cal", 24.34, -0.02, minf(s * 3.95, s * 9.0), 24.86, 0.46, maxf(s * 3.95, s * 9.0), 0.02)
		k.sb("poly", 24.4, -1.6, minf(s * 3.95, s * 9.0), 24.80, 0.0, maxf(s * 3.95, s * 9.0), 0.0)
	# down to the garden
	k.flat("cal", Cd.rect2(24.6, -3.95, 25.7, 3.95), 0.0, true)
	k.sol_floor(Cd.rect2(24.5, -3.95, 25.75, 3.95), 0.0, 1.2)
	Sets.flight(z, Vector3(25.7, 0.0, 0.0), v2(1, 0), 7.9, 0.62, 2.5, {"key": "cal", "sides": [-1, 1]})
	for s: float in [-1.0, 1.0]:
		k.sb("cu.sl", 24.6, -1.4, s * 4.2 - 0.25, 28.0, 0.12, s * 4.2 + 0.25, 0.02)
	# six flags of a size, and the house's own a hand higher
	for j in 7:
		var i := j if j < 3 else j - 1
		var own := j == 3
		var zz: float = 0.0 if own else [-8.3, -6.0, -3.6, 3.6, 6.0, 8.3][i]
		var H := 6.05 if own else 5.85
		k.push(Transform3D(Basis.IDENTITY, Vector3(23.4, 7.72, zz)))
		k.lathe("cu.sl", PackedVector2Array([v2(0.0, 0.0), v2(0.30, 0.0), v2(0.26, 0.22), v2(0.0, 0.22)]), 8)
		k.tube("lq.cr", PackedVector3Array([Vector3(0, 0.1, 0), Vector3(0, H, 0)]), [0.055, 0.038], 9)
		k.lathe("gilt", PackedVector2Array([v2(0.04, H - 0.04), v2(0.10, H + 0.06), v2(0.03, H + 0.16), v2(0.07, H + 0.24), v2(0.0, H + 0.42)]), 14)
		var hue: String = "ma" if own else str(Envoys.HUE[i])
		var L := 3.7
		Parts.cloth(k, "fl." + hue, 0.95, L, 8, 26, func(u: float, v: float) -> Vector3:
			return Vector3(0.05 + 0.02 * sin(v * 6.0), H - 0.25 - v * L, -0.04 - u * 0.95), true, true)
		for e: float in [0.0, 0.5, 1.0]:
			k.tube("sk.wh", PackedVector3Array([Vector3(0, H - 0.25 - L * e, 0), Vector3(0.04, H - 0.25 - L * e, -0.06)]), 0.012, 5)
		k.pop()
	k.pop()
	for q: float in [-6.6, 6.6]:      # what hangs in the porch, seen from the garden at night
		Garden.lamp(z, AT + Vector3(26.4, -0.62, q), 1.1, "g.amber", "gilt", 0.9, 8.0)


# ------------------------------------------------------------------ the Republic, in plates
static func _iron(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.0, "foot": [["fe", 0.65, 0.05]], "body": "fe.w", "frieze": {}, "cap": "fe", "crest": ""}
	var w := {"head": "flat", "orders": [[0.16, -0.05, "fe"]], "rev": "fe", "brow": "", "fill": "ja.k"}
	Shell.block(z, at(-21.9, -21.9, -4.2, -7.9), G, up(6.0), st, {0: [Shell.window(-4.45, 1.7 + AT.y - G, 1.6, 1.6, w), Shell.window(4.35, 1.7 + AT.y - G, 1.6, 1.6, w)]}, {"behind": false, "gold": "", "skip": [1, 2], "roof": "fe.w"})
	k.push(Transform3D(Basis.IDENTITY, AT))
	# the chimney has been taught manners
	for q: Array in [[-13.3, 5.4, -20.6, -12.7, 7.3, -20.0], [-13.3, 7.3, -20.6, -10.6, 7.9, -20.0], [-11.2, 7.9, -20.6, -10.6, 9.2, -20.0], [-11.2, 9.2, -20.6, -10.6, 9.8, -18.2], [-11.2, 9.8, -18.8, -10.6, 11.0, -18.2]]:
		k.sb("fe", q[0], q[1], q[2], q[3], q[4], q[5], 0.02)
	for q: Array in [[-13.38, 7.22, -20.68, -12.62, 7.98, -19.92], [-11.28, 7.22, -20.68, -10.52, 7.98, -19.92], [-11.28, 9.12, -20.68, -10.52, 9.88, -19.92], [-11.28, 9.12, -18.88, -10.52, 9.88, -18.12]]:
		k.bx("fe.w", q[0], q[1], q[2], q[3], q[4], q[5], 0.02)
	k.bx("fe", -11.5, 11.2, -19.1, -10.3, 11.32, -17.9, 0.01)
	for q: Array in [[-11.15, -18.75], [-10.65, -18.75], [-11.15, -18.25], [-10.65, -18.25]]:
		k.bx("fe", q[0] - 0.04, 10.95, float(q[1]) - 0.04, q[0] + 0.04, 11.24, float(q[1]) + 0.04, 0.0)
	# the weathercock points north, whatever the wind; there are four rivets in it
	k.push(Transform3D(Basis.IDENTITY, Vector3(-20.6, 5.4, -20.7)))
	k.bx("fe", -0.06, 0.0, -0.06, 0.06, 3.2, 0.06, 0.0)
	k.bx("fe.b", -0.03, 2.55, -1.2, 0.03, 2.67, 1.1, 0.0)
	k.bx("fe.b", -0.03, 2.35, 0.75, 0.03, 2.87, 1.2, 0.0)
	k.taper("fe.b", Cd.rect2(-0.035, -1.75, 0.035, -1.15), 2.45, Cd.rect2(-0.035, -1.20, 0.035, -1.15), 2.95, {"bot": true})
	for q: Array in [[-0.45, 3.2, 0.5, 3.75], [0.3, 3.75, 0.62, 4.35], [0.62, 4.0, 0.80, 4.12], [0.34, 4.35, 0.54, 4.5], [-0.75, 3.5, -0.45, 4.1]]:
		k.bx("fe.r", -0.035, q[1], -float(q[2]), 0.035, q[3], -float(q[0]), 0.0)
	k.pop()
	k.put(Abroad._square_cat(k), Transform3D(Basis(Vector3.UP, 2.5).scaled(Vector3(1.6, 1.6, 1.6)), Vector3(-6.2, 6.15, -21.75)))      # (and the cat, looking for birds)
	k.pop()


# ------------------------------------------------------------------ Yuni: up through the roof
static func _mud(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.04, "foot": [], "body": MUD, "frieze": {}, "cap": "ad.#a3512c", "crest": ""}
	var ring := at(-4.2, -21.9, 6.4, -7.9)
	Shell.block(z, ring, G, up(6.7), st, {}, {"behind": false, "gold": "", "skip": [2], "bare": true, "from": {0: up(5.3), 1: up(3.3), 3: up(5.3)}})
	k.push(Transform3D(Basis.IDENTITY, AT))
	var top := Cd.rect2(-4.0, -21.7, 6.2, -7.8)
	var holes: Array = []
	for q: Array in [[-0.9, -19.2], [0.9, -19.9], [2.7, -19.2]]:
		holes.append(Cd.ring(20, 0.44, v2(q[0], q[1])))
		k.lathe_at("ad.#a3512c", v2(q[0], q[1]), PackedVector2Array([v2(0.44, 5.5), v2(0.44, 6.42), v2(0.60, 6.42), v2(0.72, 6.08)]), 24)
	for q: PackedVector2Array in Rooms.cut(top, holes):
		k.flat("ad.#a3512c", q, 6.1, true)
	k.sol_floor(top, 6.1, 0.4)
	_tower(k, v2(-2.3, -18.9), 5.9, 4.6, 0)
	_tower(k, v2(4.1, -18.9), 5.9, 5.5, 1)
	# the bricks are ready, on both sides; a ladder to each, and the longer is always being taken away
	for i in 24:
		k.put(Abroad._brick(k), Transform3D(Basis(Vector3.UP, 0.03 * sin(i * 3.0)), Vector3(0.2 + 0.36 * (i % 4), 6.1 + 0.10 * (i / 8), -13.2 + 0.24 * ((i / 4) % 2))))
	k.put(Craft.ladder(k, 4.6), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(1.55, 6.1, -18.7)))
	k.pop()


## one of the two towers, h high: drawn in towards its head, sticks all over it to climb by, horns, and an ostrich's egg on each
static func _tower(k: Cd, c: Vector2, y0: float, h: float, more: int) -> void:
	var soft := func(w: float, d: float) -> PackedVector2Array:
		var l := PackedVector2Array()
		for i in 48:
			var a := TAU * i / 48.0
			l.append(c + v2(signf(cos(a)) * pow(absf(cos(a)), 0.32) * w, signf(sin(a)) * pow(absf(sin(a)), 0.32) * d))
		return l
	var W := func(t: float) -> float: return lerpf(1.45, 0.86, pow(t, 0.8))
	var D := func(t: float) -> float: return lerpf(1.70, 0.94, pow(t, 0.8))
	var rows: Array = []
	for i in 13:
		var t := i / 12.0
		rows.append([soft.call(float(W.call(t)) + 0.025 * sin(i * 2.3), float(D.call(t)) + 0.025 * cos(i * 1.7)), y0 + h * t])
	k.loft(MUD, rows, true)
	k.flat("ad.#a3512c", soft.call(W.call(1.0), D.call(1.0)), y0 + h, true)
	k.sol_box(c.x - 1.2, y0, c.y - 1.4, c.x + 1.2, y0 + h, c.y + 1.4)
	for j in int(h / 0.95):
		var y := y0 + 0.85 + 0.95 * j
		var t := (y - y0) / h
		var w: float = W.call(t)
		var d: float = D.call(t)
		for i in 3:
			var u := (i - 1) * 0.72 * w + (0.12 if j % 2 else -0.06)
			for s: float in [-1.0, 1.0]:
				k.tube("beam", PackedVector3Array([Vector3(c.x + u, y, c.y + s * (d - 0.2)), Vector3(c.x + u, y + 0.03, c.y + s * (d + 0.42))]), 0.042, 7, true)
				k.tube("beam", PackedVector3Array([Vector3(c.x + s * (w - 0.2), y, c.y + u), Vector3(c.x + s * (w + 0.42), y + 0.03, c.y + u)]), 0.042, 7, true)
	for q: Array in [[-0.62, -0.70, 1.0], [0.62, -0.70, 1.0], [-0.62, 0.70, 1.0], [0.62, 0.70, 1.0], [0.0, 0.0, 1.55]]:
		if more and q[0] > 0.0:
			continue
		var hh: float = 0.95 * float(q[2])
		k.lathe_at(MUD, c + v2(q[0], q[1]), PackedVector2Array([v2(0.27, y0 + h - 0.05), v2(0.22, y0 + h + 0.3 * hh), v2(0.12, y0 + h + 0.75 * hh), v2(0.05, y0 + h + hh), v2(0.0, y0 + h + hh + 0.03)]), 16)
		k.ball("cal", Vector3(c.x + float(q[0]), y0 + h + hh + 0.10, c.y + float(q[1])), 0.12, 14, 1.28)
	if more:      # the next course is being laid
		for i in 9:
			k.put(Abroad._brick(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x + 0.45 + 0.22 * (i % 3), y0 + h + 0.10 * (i / 6), c.y - 0.62 + 0.62 * (i % 3) + 0.05 * (i / 3))))


# ------------------------------------------------------------------ the Historians: it is nine, and it stays nine
static func _cube(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.0, "foot": [["cu.cm", 0.36, 0.03]], "body": "pt.wh", "frieze": {}, "cap": "pt.sf", "crest": ""}
	Shell.block(z, at(9.4, -21.9, 18.9, -7.9), G, up(8.6), st, {1: [{"x": 0.1, "y": 0.9 + AT.y - G, "w": 2.0, "h": 2.4, "head": "flat", "bare": true}]},
		{"behind": false, "gold": "", "skip": [2], "roof": "pt.wh", "from": {0: up(5.3), 3: up(3.3)}})
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.flat("ramm", Cd.rect2(6.2, -21.9, 9.5, -7.9), 3.7, true)      # (over the servants' passage)
	k.sol_floor(Cd.rect2(6.2, -21.9, 9.5, -7.9), 3.7, 0.4)
	# the clock. Its hands were taken off, they stand by the wall, and are oiled
	var L := k.on_wall(v2(18.9, -21.9), v2(18.9, -7.9), v2(40, -15), 0.0)
	var s := L - (21.9 - 15.0)
	var c := v2(s, 5.95)
	k.lathe_z("cal", Vector3(c.x, c.y, 0.02), 1.42, 0.03, 72)
	k.mould("pt.bk", Cd.moved(Cd.ring(72, 1.42), c), Cd.prof_flat(-0.02, 0.13, 0.11, 0.02), true)
	k.mould("pt.sf", Cd.moved(Cd.ring(72, 1.55), c), Cd.prof_flat(0.0, 0.07, 0.07, 0.01), true)
	for i in 12:
		var a := TAU * i / 12.0
		var d := v2(cos(a), sin(a))
		var e := v2(-d.y, d.x) * (0.055 if i % 3 == 0 else 0.028)
		k.plate("pt.bk", PackedVector2Array([c + d * (0.98 if i % 3 == 0 else 1.12) - e, c + d * 1.30 - e, c + d * 1.30 + e, c + d * (0.98 if i % 3 == 0 else 1.12) + e]), 0.056)
	k.lathe_z("brass", Vector3(c.x, c.y, 0.05), 0.07, 0.03, 18)
	k.lathe_z("pt.bk", Vector3(c.x, c.y, 0.08), 0.025, 0.003, 10)
	for q: Array in [[s + 3.05, 0.17, 1.30, 0.07], [s + 3.42, -0.12, 0.88, 0.09]]:      # the long one and the short one
		k.push(Transform3D(Basis(Vector3.BACK, q[1]) * Basis(Vector3.RIGHT, -0.16), Vector3(q[0], 0.0, 0.26)))
		k.bx("pt.bk", -float(q[3]) * 0.5, 0.0, -0.012, float(q[3]) * 0.5, float(q[2]) * 0.86, 0.012, 0.0)
		k.taper("pt.bk", Cd.rect2(-float(q[3]) * 1.3, -0.012, float(q[3]) * 1.3, 0.012), float(q[2]) * 0.86, Cd.rect2(-0.004, -0.012, 0.004, 0.012), float(q[2]) * 1.10, {"bot": true})
		k.bx("brass", -0.05, 0.06, 0.012, 0.05, 0.16, 0.020, 0.004)
		k.pop()
	k.pop()
	# out of the window: what the wind took. Each sheet hangs by a hair from one of three rods
	var rods := [[Vector3(18.9, 4.15, -15.9), Vector3(21.5, 4.75, -16.9)], [Vector3(18.9, 7.75, -13.2), Vector3(23.4, 8.45, -12.4)], [Vector3(18.9, 8.15, -16.8), Vector3(23.0, 9.0, -18.0)]]
	for q: Array in rods:
		k.tube("fe", PackedVector3Array(q), [0.020, 0.010], 6, true)
	for i in 17:
		var t := (i + 0.6) / 17.0
		var way := Vector3(18.6, 2.5, -15.0).bezier_interpolate(Vector3(20.6, 2.9, -15.4), Vector3(21.2, 4.2, -13.2), Vector3(23.2, 7.6, -12.6), t)
		var p := way + Vector3(0.28 * sin(i * 2.3), 0.30 * cos(i * 1.7), 0.42 * sin(i * 3.1)) * (0.4 + t)
		k.put(str(Envoys.leaf_of_paper(k, i % 3)), Transform3D(Basis.from_euler(Vector3(sin(i * 1.9) * 1.1, i * 2.1, cos(i * 2.7) * 0.8)).scaled(Vector3(1.15, 1.15, 1.15)), p))
		var up_ := 0.55 + 0.35 * (i % 3)
		k.tube("wo.wh", PackedVector3Array([p, p + Vector3(0, up_, 0)]), 0.0018, 4)
	# a flower pot, half way down: it fell off the sill when it stopped
	k.push(Transform3D(Basis(Vector3(1, 0, 0.4).normalized(), 0.95), Vector3(19.55, 0.72, -13.55)))
	k.lathe("terr", PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.17, 0.24), v2(0.20, 0.24), v2(0.20, 0.30), v2(0.165, 0.30), v2(0.16, 0.25), v2(0.0, 0.24)]), 22)
	k.tube("vt.#4f9a3a", PackedVector3Array([Vector3(0, 0.24, 0), Vector3(0.02, 0.42, 0.02), Vector3(-0.03, 0.58, 0.05)]), 0.010, 6)
	for i in 9:
		var a := TAU * i / 9.0
		k.quad("sk.or", Vector3(-0.03, 0.59, 0.05), Vector3(-0.03 + 0.10 * cos(a - 0.25), 0.62, 0.05 + 0.10 * sin(a - 0.25)), Vector3(-0.03 + 0.14 * cos(a), 0.61, 0.05 + 0.14 * sin(a)), Vector3(-0.03 + 0.10 * cos(a + 0.25), 0.62, 0.05 + 0.10 * sin(a + 0.25)), Vector3.UP)
	k.ball("pt.br", Vector3(-0.03, 0.605, 0.05), 0.045, 10, 0.6)
	k.pop()
	for i in 6:
		k.ball("soil", Vector3(19.5 + 0.11 * sin(i * 2.0), 1.12 + 0.07 * i, -13.5 + 0.12 * cos(i * 3.0)), 0.022, 6)
	k.tube("fe", PackedVector3Array([Vector3(18.9, 0.78, -13.62), Vector3(19.5, 0.86, -13.6)]), 0.010, 6)
	k.pop()
	z.thing({"id": "envoys.cube.clock", "p": AT + Vector3(19.2, 5.9, -15.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "envoys.cube.hands", "p": AT + Vector3(19.3, 0.7, -18.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "envoys.cube.pot", "p": AT + Vector3(19.6, 0.9, -13.5), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ where they live
static func _pantry(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.03, "foot": [["poly", 1.1, 0.07]], "body": "pt.wh", "frieze": {"key": "pt.#5f9c98", "h": 0.55, "disc": 0.0}, "cap": "cu.bk", "crest": ""}
	var ops: Array = []
	for x: float in [-7.4, -2.6, 2.6, 7.4]:
		ops.append(Shell.window(x, 1.55 + AT.y - G, 1.1, 1.6, {"brow": ["cr", "sf", "tq", "go"][ops.size()]}))
	Shell.block(z, at(-4.7, -34.9, 18.9, -21.9), G, up(6.0), st, {0: ops, 1: [{"x": -0.4, "y": AT.y - G, "w": 1.4, "h": 2.4, "head": "flat", "door": true, "shut": false, "rev": "pt.#5f9c98", "deep": 0.93, "sill": "cu.bk",
		"orders": [[0.20, -0.03, "pt.bk"], [0.05, 0.03, "maho"]]}, Shell.window(3.4, 1.7 + AT.y - G, 0.9, 1.2, {"brow": "cr"})]}, {"behind": false, "gold": "", "from": {2: up(5.3)}})
	Roofs.life(z, Rect2(AT.x - 3.9, AT.z - 34.0, 22.0, 11.2), up(5.4), 33, {"keep": [Rect2(AT.x + 1.0, AT.z - 24.4, 3.2, 2.6)], "fill": 0.80, "kinds": ["line", "dry", "line", "pots", "bed", "catch", "shade"]})
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.taper("pt.wh", Cd.rect2(1.4, -23.4, 3.6, -21.95), 5.3, Cd.rect2(1.75, -23.15, 3.25, -22.05), 8.6, {"top": false, "bot": false})
	k.bx("cu.bk", 1.6, 8.6, -23.3, 3.4, 8.75, -21.9, 0.02)
	k.sol_box(1.4, 5.3, -23.4, 3.6, 8.7, -21.95)
	for x: float in [2.1, 2.9]:
		k.lathe_at("terr", v2(x, -22.6), PackedVector2Array([v2(0.24, 8.75), v2(0.19, 9.35), v2(0.23, 9.42), v2(0.23, 9.5), v2(0.16, 9.5), v2(0.15, 9.0)]), 18)
	k.put(Street._cat(k, 4), Transform3D(Basis(Vector3.UP, 1.2), Vector3(1.95, 8.75, -23.05)))
	# by the door: a bench, boots, a broom, the lamp
	k.bx("cal", 19.0, -0.9, -26.6, 19.55, 0.44, -24.6, 0.02)
	k.sol_box(19.0, -0.9, -26.6, 19.55, 0.44, -24.6)
	for j in 3:
		k.put(Sets.boots(k, ["br", "gr", "cr"][j]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2 * j), Vector3(19.25, -0.02, -29.35 - 0.52 * j)))
	k.tube("maho", PackedVector3Array([Vector3(19.35, -0.05, -31.4), Vector3(19.02, 1.55, -31.3)]), 0.015, 6, true)
	k.lathe_at("straw", v2(19.35, -31.4), PackedVector2Array([v2(0.16, -0.10), v2(0.05, 0.34), v2(0.0, 0.36)]), 12)
	k.pop()
	Garden.steam(z, AT + Vector3(2.5, 9.6, -22.6), 0.5, {"n": 22, "size": 2.6, "up": 1.1, "a": 0.13, "life": 7.0, "col": Color(0.80, 0.80, 0.82), "far": 300.0})
	Garden.lamp(z, AT + Vector3(20.1, 0.0, -29.3), 1.3, "g.amber", "fe", 1.0, 8.0)


# ------------------------------------------------------------------ the largest of the enemy
static func _jaws(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.0, "foot": [["cu.gr", 0.6, 0.05]], "body": "rf.cel", "frieze": {}, "cap": "gz.gr", "crest": ""}
	Shell.block(z, at(-21.9, 7.9, -4.2, 21.9), G, up(5.5), st, {2: [Shell.window(0.05, 3.60 + AT.y - G, 5.4, 0.55, {"head": "flat", "orders": [[0.10, 0.02, "lq.cr"]], "rev": "lq.cr", "fill": "gl.frost", "fill_d": 0.36, "brow": ""})]},
		{"behind": false, "gold": "", "skip": [0, 1], "roof": "gz.gr"})
	k.push(Transform3D(Basis.IDENTITY, AT))
	# it lies on its belly along the roof, its tail round the corner of the hall, its chin on the south wall
	var line := PackedVector3Array()
	var wide: Array = []
	var high: Array = []
	for i in 41:
		var t := i / 40.0
		var x := -13.0 + 1.6 * sin(t * PI * 1.0) * (1.0 - t) - 5.4 * pow(1.0 - t, 3.0)
		line.append(Vector3(x, 0.0, lerpf(9.4, 19.6, pow(t, 0.8))))
		wide.append(lerpf(0.16, 2.05, smoothstep(0.0, 0.62, t)) * (1.0 - 0.30 * smoothstep(0.80, 1.0, t)))
		high.append(lerpf(0.22, 1.85, smoothstep(0.0, 0.66, t)) * (1.0 - 0.28 * smoothstep(0.78, 1.0, t)))
	var rows: Array = []
	for i in line.size():
		var d := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := d.cross(Vector3.UP)
		var row := PackedVector3Array()
		for q in 25:
			var a := PI * q / 24.0
			var bump := 1.0 + 0.035 * sin(a * 18.0) * sin(i * 1.55)
			row.append(line[i] + Vector3(0, 4.88, 0) + (side * cos(a) * float(wide[i]) + Vector3.UP * pow(sin(a), 0.8) * float(high[i])) * bump)
		rows.append(row)
	k.sheet("scal", rows, false, -1.0)
	for i in range(3, 39, 2):      # two rows of plates down its back
		var d := (line[mini(i + 1, 40)] - line[i - 1]).normalized()
		var side := d.cross(Vector3.UP)
		for s: float in [-0.34, 0.34]:
			var h: float = high[i]
			var foot := line[i] + side * s * float(wide[i]) + Vector3(0, 4.86 + h * pow(sin(acos(s)), 0.8), 0)
			var l := 0.24 + 0.22 * float(wide[i]) / 2.0
			k.sheet("gz.gr", [PackedVector3Array([foot - d * l + side * 0.06, foot + d * l + side * 0.06]), PackedVector3Array([foot - d * l * 0.1 + Vector3(0, l * 1.05, 0), foot + d * l * 0.25 + Vector3(0, l * 1.05, 0)])], false, 1.0, true)
	for q: Array in [[-1.0, 15.0], [1.0, 15.0], [-1.0, 18.6], [1.0, 18.6]]:      # its elbows and knees
		var p := Vector3(-12.75 + float(q[0]) * 1.8, 5.0, q[1])
		k.push(Transform3D(Basis(Vector3.UP, float(q[0]) * 0.5).scaled(Vector3(1.0, 0.8, 1.5)), p))
		k.ball("scal", Vector3.ZERO, 0.62, 16)
		k.pop()
		for f in 3:
			var g := p + Vector3(float(q[0]) * (1.0 + 0.10 * f), -0.02, 0.62 - 0.34 * f)
			k.tube("scal", PackedVector3Array([p + Vector3(float(q[0]) * 0.35, 0.0, 0.3), g]), [0.17, 0.10], 8, true)
			k.push(Transform3D(Basis(Vector3.UP, float(q[0]) * PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5), g))
			k.lathe("cal", PackedVector2Array([v2(0.075, 0.0), v2(0.06, 0.10), v2(0.0, 0.26)]), 8)
			k.pop()
	# the head, over the edge
	var prof := func(t: float, a: float) -> Vector3:      # t from the neck to the nose, a from one side over to the other
		var w := lerpf(1.55, 0.98, smoothstep(0.0, 0.55, t)) + 0.16 * sin(PI * clampf((t - 0.62) / 0.38, 0.0, 1.0))
		w *= sqrt(clampf((1.02 - t) / 0.10, 0.0, 1.0))
		var h := lerpf(1.45, 0.62, smoothstep(0.05, 0.60, t)) + 0.14 * exp(-pow((t - 0.93) / 0.06, 2.0))
		h *= sqrt(clampf((1.02 - t) / 0.08, 0.0, 1.0))
		return Vector3(-13.0 + cos(a) * w, lerpf(5.08, 4.62, t) + pow(sin(a), 0.75) * h, lerpf(19.3, 24.1, t))
	rows = []
	for i in 29:
		var row := PackedVector3Array()
		for q in 25:
			row.append(prof.call(i / 28.0, PI * q / 24.0))
		rows.append(row)
	k.sheet("scal", rows, false, -1.0)
	var low: Array = []      # the roof of its mouth
	for i in 29:
		var a: Vector3 = prof.call(i / 28.0, 0.0)
		var b: Vector3 = prof.call(i / 28.0, PI)
		low.append(PackedVector3Array([a, (a + b) * 0.5 + Vector3(0, 0.10, 0), b]))
	k.sheet("lq.cr", low, false, 1.0)
	for i in range(15, 28):
		for s: float in [0.0, PI]:
			var p: Vector3 = prof.call((i + 0.5) / 28.0, s)
			var h := 0.34 + 0.12 * (i % 2)
			k.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(lerpf(p.x, -13.0, 0.06), p.y + 0.02, p.z)))
			k.lathe("cal", PackedVector2Array([v2(0.09, 0.0), v2(0.075, h * 0.4), v2(0.0, h)]), 9)
			k.pop()
	for s: float in [-1.0, 1.0]:
		var e := Vector3(-13.0 + s * 0.92, 6.36, 20.5)
		k.push(Transform3D(Basis(Vector3.UP, s * 0.42), e))
		k.ball("cal", Vector3.ZERO, 0.50, 24)
		k.ball("lq.go", Vector3(0, 0.05, 0.17), 0.37, 20)
		k.ball("pt.bk", Vector3(0, 0.08, 0.43), 0.10, 12, 2.6)
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3.ZERO))      # half a lid: it has all day
		k.lathe("scal", PackedVector2Array([v2(0.57, -0.06), v2(0.56, 0.12), v2(0.44, 0.36), v2(0.22, 0.52), v2(0.0, 0.56)]), 24)
		k.pop()
		k.pop()
		k.ball("scal", Vector3(-13.0 + s * 0.42, 5.30, 23.55), 0.17, 12)
		k.ball("pt.bk", Vector3(-13.0 + s * 0.45, 5.37, 23.66), 0.085, 10)
		Garden.steam(z, AT + Vector3(-13.0 + s * 0.45, 5.6, 23.8), 0.3, {"n": 9, "size": 1.5, "up": 0.7, "a": 0.10, "life": 4.0, "col": Color(0.92, 0.98, 0.95), "far": 160.0})
	k.pop()
	z.thing({"id": "envoys.jaws", "p": AT + Vector3(-13.0, 5.0, 23.0), "kind": "look", "reach": 9.0})


# ------------------------------------------------------------------ Dalab: a hill that looks back
static func swell(x: float, z: float) -> float:
	var u := clampf((x - 1.65) / 5.85, -1.0, 1.0)
	var v := clampf((z - 7.9) / 14.6, 0.0, 1.0)
	return -0.75 + 6.35 * pow(maxf(0.0, 1.0 - pow(v, 7.0)), 0.42) + 1.95 * (1.0 - u * u) * smoothstep(0.02, 0.26, v) * (1.0 - pow(v, 5.0))


static func _hill(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	var zs := PackedFloat32Array()
	for i in 37:
		var t := i / 36.0
		zs.append(lerpf(7.85, 22.5, 1.0 - pow(1.0 - t, 1.9)))
	var rows: Array = []
	for q in zs:
		var row := PackedVector3Array()
		for i in 31:
			var x := lerpf(-4.25, 7.55, i / 30.0)
			row.append(Vector3(x, swell(x, q), q))
		rows.append(row)
	k.sheet("lawn", rows, false, -1.0)
	k.sol_box(-4.2, -0.7, 7.9, 7.5, 5.6, 21.6)
	# the window: one climbs in by it if one has been out late
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.6, 1.3, 22.52)))
	k.plate("win", Cd.outline("round", 1.5, 1.9, 12), 0.0)
	k.plate("ja.g", Cd.outline("round", 1.5, 1.9, 12), 0.05)
	k.mould("terr", Cd.outline("round", 1.5, 1.9, 12), Cd.prof_flat(-0.02, 0.26, 0.16, 0.03), false)
	k.bx("terr", -1.05, -0.16, -0.3, 1.05, 0.0, 0.30, 0.02)
	k.pop()
	# the eye. It has lids of turf and lashes of brass; it looks at the garden, and a little up
	var c := Vector3(1.6, swell(1.6, 12.0) - 0.25, 12.0)
	var R := 1.65
	k.push(Transform3D(Basis(Vector3.UP, 0.95) * Basis(Vector3.RIGHT, 0.95), c))      # (+y is where it looks)
	var cap := func(a0: float, a1: float, r: float, n: int) -> PackedVector2Array:
		var l := PackedVector2Array()
		for i in n + 1:
			var a := lerpf(a1, a0, float(i) / n)
			l.append(v2(sin(a) * r, cos(a) * r))
		return l
	k.lathe("gz.wh", cap.call(0.58, 1.75, R, 16), 48)
	k.lathe("gz.gr", cap.call(0.44, 0.585, R + 0.01, 4), 48)
	k.lathe("gz.li", cap.call(0.34, 0.445, R + 0.012, 3), 48)
	k.lathe("gz.go", cap.call(0.22, 0.345, R + 0.014, 3), 48)
	k.lathe("obs", cap.call(0.0, 0.225, R + 0.016, 5), 40)
	for i in 24:      # rays in the iris
		var a := TAU * i / 24.0
		var d := Vector3(cos(a), 0, sin(a))
		var p0 := (d * sin(0.24) + Vector3.UP * cos(0.24)) * (R + 0.02)
		var p1 := (d * sin(0.55) + Vector3.UP * cos(0.55)) * (R + 0.02)
		k.tube("gilt", PackedVector3Array([p0, (p0 + p1).normalized() * (R + 0.025), p1]), 0.010, 5, true)
	for s: float in [1.0, -1.0]:      # the lids: slices of a hood that turns about the eye's own axle
		var lid: Array = []
		for i in 9:
			var t := i / 8.0
			var open := lerpf(0.72 if s > 0.0 else 0.80, 1.72, t)
			var row := PackedVector3Array()
			for j in 33:
				var b := lerpf(-PI * 0.5, PI * 0.5, j / 32.0)
				var tilt := open * (0.35 + 0.65 * pow(cos(b), 0.7)) + (1.0 - pow(cos(b), 0.7)) * 0.9 * (1.0 - t)
				var v := Vector3(sin(b), cos(b) * cos(tilt), -s * cos(b) * sin(tilt))
				row.append(v * (R + 0.10 + 0.05 * t))
			lid.append(row)
		k.sheet("lawn", lid, false, s, true)
		var rim: PackedVector3Array = lid[0]
		k.tube("vt.#3f7d34", rim, 0.075, 8, true)
		for j in range(4, 29, 3):
			var p := rim[j]
			var n := p.normalized()
			var away := Vector3(0, 0, -s)
			k.tube("brass", PackedVector3Array([p, p + n * 0.20 + away * 0.14, p + n * 0.52 + away * 0.52 + Vector3(p.x, 0, 0) * 0.10]), [0.032, 0.024, 0.006], 7, true)
	k.pop()
	k.pop()
	var g: RefCounted = z.grow()
	for i in 760:
		var x := lerpf(-4.0, 7.3, fmod(i * 0.6180339, 1.0))
		var q := lerpf(8.2, 22.0, fmod(i * 0.7548777, 1.0))
		if v2(x - 1.6, q - 12.0).length() < 2.1:
			continue
		var kind: String = "turf" if i % 3 else ["daisy", "poppy", "boon.go", "clover", "boon.wh", "dande"][(i / 3) % 6]
		g.put(kind, AT + Vector3(x, swell(x, q) - 0.03, q), INF, 0.9)
	for q: Array in [[-2.9, 18.6, "bush", 0.55], [6.0, 16.4, "jade", 0.24], [-3.0, 10.4, "bush", 0.42]]:
		g.put(q[2], AT + Vector3(q[0], swell(q[0], q[1]) - 0.1, q[1]), 0.4, q[3])
	z.thing({"id": "envoys.hill", "p": AT + Vector3(2.4, 7.4, 13.2), "kind": "look", "reach": 14.0})


# ------------------------------------------------------------------ Voth: steps for the sun, in case it should want to come down
static func _stair(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.05, "foot": [["gilt.2", 0.5, 0.08], [DUSK, 0.36, 0.05]], "body": "ta.#6b3a94", "frieze": {}, "cap": "gilt.2", "crest": "", "bands": [[-0.9, -0.45, "gilt.2", 0.04], [-0.45, 0.0, DUSK]]}
	var w := {"orders": [[0.15, -0.05, "gilt"], [0.06, 0.03, "pt.bk"]], "rev": DUSK, "fill": "gl.loz.o", "fill_d": 0.24, "brow": ""}
	Shell.block(z, at(7.5, 7.9, 18.9, 21.9), G, up(5.9), st, {1: [Shell.window(0.20 - 2.9, 1.35 + AT.y - G, 1.25, 2.05, w), Shell.window(0.20 + 2.9, 1.35 + AT.y - G, 1.25, 2.05, w)]},
		{"behind": false, "gold": "", "skip": [0], "roof": "gilt.2", "from": {3: up(5.0)}})
	k.push(Transform3D(Basis.IDENTITY, AT))
	var r := Rect2(8.6, 9.2, 9.2, 11.6)
	var y := 5.3
	for i in 5:
		var key: String = [DUSK, "ta.#6b3a94", "gilt.2", DUSK, "ta.#6b3a94"][i]
		var h := 1.0
		k.prism(key, Cd.rect2(r.position.x, r.position.y, r.end.x, r.end.y), y, y + h)
		k.band("gilt", Cd.rect2(r.position.x - 0.05, r.position.y - 0.05, r.end.x + 0.05, r.end.y + 0.05), Cd.rect2(r.position.x + 0.2, r.position.y + 0.2, r.end.x - 0.2, r.end.y - 0.2), y + h + 0.03)
		for q: Array in [[r.position.x - 0.05, r.position.y - 0.05, r.end.x + 0.05, r.position.y + 0.03], [r.position.x - 0.05, r.end.y - 0.03, r.end.x + 0.05, r.end.y + 0.05], [r.position.x - 0.05, r.position.y, r.position.x + 0.03, r.end.y], [r.end.x - 0.03, r.position.y, r.end.x + 0.05, r.end.y]]:
			k.bx("gilt", q[0], y + h - 0.14, q[1], q[2], y + h + 0.028, q[3], 0.0, "t")
		for j in 3:      # lozenges along each step, on the garden's side
			var c := v2(0.0, y + 0.44)
			for s: float in [-1.0, 1.0]:
				var zz := r.get_center().y + s * (1.15 + 1.35 * j)
				if absf(zz - r.get_center().y) > r.size.y * 0.5 - 0.45:
					continue
				k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(r.end.x, 0, zz)))
				k.plate("gilt" if key != "gilt.2" else "cu.vi", PackedVector2Array([c + v2(0, -0.27), c + v2(-0.40, 0), c + v2(0, 0.27), c + v2(0.40, 0)]), 0.012)
				k.pop()
		y += h
		if i < 4:
			r = r.grow(-0.95)
	# up the middle of them, to the garden
	for i in 25:
		k.bx("gilt.2" if i % 2 else "blk", 18.75 - 0.18 * (i + 1), 5.3, 15.0 - 0.75, 18.75 - 0.18 * i, 5.3 + 0.20 * (i + 1), 15.0 + 0.75, 0.0, "b")
	# on the top it stands and looks out, and hopes that everybody is well
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(r.get_center().x + 0.7, y + 1.85, r.get_center().y)))
	k.put(sun(k), Transform3D(Basis.IDENTITY.scaled(Vector3(0.88, 0.88, 0.88)), Vector3.ZERO))
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.02)))
	k.lathe_z("gbeat", Vector3.ZERO, 1.0, 0.10, 48)
	k.pop()
	k.bx("gilt", -0.5, -1.9, -0.35, 0.5, -0.8, -0.05, 0.02)
	k.pop()
	k.sol_box(8.6, 5.3, 9.2, 17.8, 10.3, 20.8)
	k.pop()
	z.spot(AT + Vector3(21.5, 5.8, 15.0), AT + Vector3(14.0, 11.0, 15.0), Color(1.0, 0.72, 0.36), 9.0, 14.0, 26.0, EVE)
	z.thing({"id": "envoys.stair.sun", "p": AT + Vector3(14.6, 11.6, 15.0), "kind": "look", "reach": 16.0})


## the sun they are so afraid for: its face to +z, 1.05 in radius without its rays
static func sun(k: Cd) -> String:
	if k.has_part("voth_sun"):
		return "voth_sun"
	var p := k.piece("voth_sun")
	p.lathe_z("gbeat", Vector3.ZERO, 1.05, 0.14, 48)
	p.mould("gilt", Cd.ring(48, 1.05), Cd.prof_flat(-0.10, 0.13, 0.19, 0.02), true)
	for i in 24:
		var a := TAU * i / 24.0
		var L := 2.55 if i % 2 == 0 else 1.75
		var d := v2(cos(a), sin(a))
		var n := v2(-d.y, d.x)
		var ray := PackedVector2Array()
		for q in 9:
			var t := q / 8.0
			ray.append(d * lerpf(1.10, L, t) + n * (0.13 * (1.0 - t) + 0.055 * sin(t * TAU) * (1.0 if i % 2 else 0.0)))
		for q in range(7, -1, -1):
			var t := q / 8.0
			ray.append(d * lerpf(1.10, L, t) - n * (0.13 * (1.0 - t) - 0.055 * sin(t * TAU) * (1.0 if i % 2 else 0.0)))
		Parts.raised(p, "gilt", ray, 0.0, 0.06)
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		p.plate("gilt", PackedVector2Array([v2(-d.x, d.y) * 1.0 - v2(-n.x, n.y) * 0.10, v2(-d.x, d.y) * L, v2(-d.x, d.y) * 1.0 + v2(-n.x, n.y) * 0.10]), 0.0)
		p.pop()
	for s: float in [-1.0, 1.0]:
		p.ball("cal", Vector3(s * 0.36, 0.16, 0.12), 0.17, 18, 0.62)
		p.ball("pt.bk", Vector3(s * 0.40, 0.13, 0.24), 0.075, 12, 0.7)
		p.tube("gilt", PackedVector3Array([Vector3(s * 0.12, 0.46, 0.17), Vector3(s * 0.36, 0.42, 0.20), Vector3(s * 0.60, 0.26, 0.17)]), 0.035, 8, true)
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.30, 0.16), Vector3(0.0, -0.10, 0.24), Vector3(-0.10, -0.16, 0.18)]), [0.03, 0.05, 0.03], 8, true)
	p.tube("lq.cr", PackedVector3Array([Vector3(-0.34, -0.42, 0.14), Vector3(-0.1, -0.38, 0.18), Vector3(0.1, -0.46, 0.18), Vector3(0.34, -0.42, 0.14)]), 0.045, 8, true)
	return "voth_sun"


# ------------------------------------------------------------------ the ground between the house and the garden
## the garden of the Rills lies on a slant, the house does not: how high the ground is, in the house's own height
static func land(x: float, z: float) -> float:
	var far := -0.70 + 0.0255 * (z + 9.0)
	return lerpf(-0.02, far, smoothstep(23.9, 26.2, x))


static func _grounds(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	# before the cube: gravel, raked, and nobody has walked on it
	var sheet := func(key: String, x0: float, z0: float, x1: float, z1: float, cell: float, f: Callable) -> void:
		var nx := ceili((x1 - x0) / cell)
		var nz := ceili((z1 - z0) / cell)
		var rows: Array = []
		for j in nz + 1:
			var row := PackedVector3Array()
			for i in nx + 1:
				var x := lerpf(x0, x1, float(i) / nx)
				var q := lerpf(z0, z1, float(j) / nz)
				row.append(Vector3(x, land(x, q) + float(f.call(x, q)), q))
			rows.append(row)
		k.sheet(key, rows, false, -1.0)
	var stones := [v2(21.6, -17.6), v2(22.9, -12.6), v2(21.9, -11.9)]
	sheet.call("grav", 18.9, -21.8, 26.3, -10.0, 0.075, func(x: float, q: float) -> float:
		var d := 99.0
		for s: Vector2 in stones:
			d = minf(d, v2(x, q).distance_to(s))
		var line := sin(TAU * d / 0.30) if d < 1.75 else sin(TAU * x / 0.30)
		return 0.02 + 0.024 * line * smoothstep(0.45, 0.7, d))
	for j in 3:
		var s: Vector2 = stones[j]
		k.push(Transform3D(Basis(Vector3.UP, j * 2.0).scaled(Vector3(0.62, [0.95, 0.55, 0.4][j], 0.55)), Vector3(s.x, land(s.x, s.y) - 0.08, s.y)))
		k.put(Garden.boulder(k, j), Transform3D.IDENTITY)
		k.pop()
		k.sol_cyl(Vector3(s.x, -0.8, s.y), 0.42, 1.4)
	k.sweep("cu.sl", PackedVector2Array([v2(26.3, -10.1), v2(26.3, -21.8)]), PackedVector2Array([v2(0.0, -0.4), v2(0.12, -0.4), v2(0.12, 0.10), v2(0.0, 0.10)]), -0.78, {})
	# before the pantry: what one eats. A path down to the garden's little gate
	sheet.call("soil", 18.9, -36.0, 26.3, -21.8, 0.6, func(_x: float, _q: float) -> float: return 0.0)
	sheet.call("cu.cm", 18.9, -28.9, 26.5, -27.1, 0.6, func(_x: float, _q: float) -> float: return 0.03)
	var g: RefCounted = z.grow()
	for i in 5:
		var q: float = [-23.0, -24.5, -26.0, -30.3, -31.8][i]
		for j in 9:
			var x := 20.6 + 0.62 * j
			g.put(["cabb.vi", "beans", "greens", "melon", "tea"][i], AT + Vector3(x, land(x, q), q), INF, 0.85)
	for i in 6:
		var x := 20.4 + 1.0 * i
		g.put(["quin.cr", "firelily", "quin.go"][i % 3], AT + Vector3(x, land(x, -34.2), -34.2), INF, 0.9)
	# before the steps: black, with gold in it
	sheet.call("cu.bk", 18.9, 9.9, 26.3, 22.2, 0.6, func(_x: float, _q: float) -> float: return 0.01)
	for i in 4:
		for j in 6:
			var c := v2(19.9 + 1.55 * i, 11.0 + 2.05 * j)
			var l := [c + v2(0, -0.95), c + v2(0.72, 0), c + v2(0, 0.95), c + v2(-0.72, 0)]
			for e in 4:
				var a: Vector2 = l[e]
				var b: Vector2 = l[(e + 1) % 4]
				k.tube("gilt", PackedVector3Array([Vector3(a.x, land(a.x, a.y) + 0.012, a.y), Vector3(b.x, land(b.x, b.y) + 0.012, b.y)]), 0.018, 4)
	k.sweep("gilt.2", PackedVector2Array([v2(26.3, 22.2), v2(26.3, 9.9)]), PackedVector2Array([v2(0.0, -0.4), v2(0.12, -0.4), v2(0.12, 0.14), v2(0.0, 0.14)]), -0.40, {})
	k.pop()
	for j in 5:
		var q := 11.6 + 2.3 * j
		Garden.pot(z, AT + Vector3(23.6, land(23.6, q), q), ["boon.vi", "lobelia", "aloe", "lobelia", "boon.vi"][j], 0.62, "cu.vi", "gilt", 1.1)
	Garden.lamp(z, AT + Vector3(24.8, land(24.8, 21.0), 21.0), 1.2, "g.violet", "gilt", 0.9, 8.0)
	Garden.lamp(z, AT + Vector3(24.8, land(24.8, 10.9), 10.9), 1.2, "g.violet", "gilt", 0.9, 8.0)
	Garden.lamp(z, AT + Vector3(23.9, land(23.9, -20.8), -20.8), 1.2, "g.moon", "cal", 0.9, 8.0)
	var A := AT
	Garden.floor_(z, A.x + 18.6, A.z - 36.6, A.x + 26.6, A.z - 9.6, 0.6, func(x: float, q: float) -> float: return A.y + land(x - A.x, q - A.z), "EnvoysNorth")
	Garden.floor_(z, A.x + 18.6, A.z + 9.6, A.x + 26.6, A.z + 22.8, 0.6, func(x: float, q: float) -> float: return A.y + land(x - A.x, q - A.z), "EnvoysSouth")


# ------------------------------------------------------------------ what one sees of it when nobody is in
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	Envoys.open_side(k)
	k.flat("cal", Cd.rect2(19.0, -9.0, 24.6, 9.0), -0.01)
	k.flat("pt.#bcdde6", Cd.rect2(19.0, -9.0, 24.6, 9.0), 7.0, false)
	k.on_wall(v2(19.05, -9.05), v2(19.05, 9.05), v2(40, 0), 0.0)
	k.skin("cu.sl", 0.0, 18.1, 0.0, 0.16)
	k.skin(Envoys.PINK, 0.0, 18.1, 0.16, 7.0)
	for i in 7:
		k.plate("lq." + ["cr", "go", "sf", "gr", "vi", "tq", "bk"][i], Cd.moved(Cd.outline("persian", 4.1 - 0.17 * i, 5.55 - 0.09 * i, 10), v2(9.05, 0.0)), 0.01 + 0.012 * i)
	k.pop()
	for q: Array in [[20.6, -5.6], [22.9, -2.6], [20.6, 0.6], [22.9, 3.6], [20.6, 6.4]]:
		k.lathe_at("sk." + ["cr", "go", "sf", "gr", "tq"][int(absf(float(q[1]))) % 5], v2(q[0], q[1]), PackedVector2Array([v2(1.12, 4.7), v2(0.95, 5.35), v2(0.55, 5.85), v2(0.0, 6.1)]), 16)
	# the cube's window, shut
	k.on_wall(v2(18.55, -21.9), v2(18.55, -7.9), v2(40, -15), 0.0)
	k.plate("win", PackedVector2Array([v2(6.0, 0.85), v2(6.0, 3.35), v2(8.2, 3.35), v2(8.2, 0.85)]), 0.0)
	k.plate("ja.k", PackedVector2Array([v2(6.0, 0.85), v2(6.0, 3.35), v2(8.2, 3.35), v2(8.2, 0.85)]), 0.05)
	k.pop()
	k.pop()
