extends RefCounted
## THE PALACE FROM WITHOUT (2026-12-24; its colours drawn again on the 26th). A madder-red hall stands up out of white wings, as the red house of a holy city stands out of
## its white one; the Divan's two blocks are amber, and all that looks upon the Upper Garden behind is blue. Its front is a portal of tile over the porch's roof, lapis and turquoise, and deep in its arch the wheel of glass that lights the Hall. As one
## comes up the court the wheel goes down behind the eave and the arch is left. Over it stands THE DOME IN AIR: thirty-two sockets, a gilt rib for every Sultan there has been,
## and there have been seventeen: just the half that faces the court, so that from the court it is whole and from the garden behind one sees that it is not. Round this the
## other domes: one wound like a turban, one ribbed, one all stars. No two agree. In the world's own axes; F is the palace's floor.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Talar := preload("res://citadel/cd_z_talar.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Chasm := preload("res://citadel/cd_z_chasm.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const Baths := preload("res://citadel/cd_shell_bath.gd")
const Bay := preload("res://citadel/cd_bay.gd")

const F := 4.5
const PORCH := 15.9            # the porch's roof
const HEAD := 21.2             # the front, over it
const HALF := 16.9
const FRONT := 105.0
const HALL := 31.8             # the Hall's roof
const WARM := Color(1.0, 0.78, 0.50)

const RED := {"lean": 0.03, "foot": [], "body": "pt.ma", "frieze": {"key": "pt.ox", "h": 1.4, "disc": 3.1}, "cap": "cu.bk", "crest": "", "pave": ["terrw", 2.4, ["gz.#1c7f86"], "buff"]}
const WHITE := {"lean": 0.045, "foot": [["poly", 1.1, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.95, "disc": 2.6}, "cap": "cu.bk", "crest": "", "pave": ["red", 2.4, ["reda"], "buff"]}
const OCHRE := {"lean": 0.045, "foot": [["poly", 1.1, 0.10]], "body": "oc.w", "frieze": {"key": "pt.ma", "h": 1.1, "disc": 2.4}, "cap": "cu.bk", "crest": "", "pave": ["red", 2.4, ["basp"], "buff"]}
const ROSE := {"lean": 0.045, "foot": [["poly", 1.1, 0.10]], "body": "ad.ro", "frieze": {"key": "pt.ma", "h": 0.7, "disc": 0.0}, "cap": "cu.bk", "crest": "", "pave": ["buff", 2.0, ["buff.d"], "reda"]}
const BLUE := {"lean": 0.045, "foot": [["poly", 1.1, 0.10]], "body": "pq.#5279b4", "frieze": {"key": "pt.ma", "h": 0.95, "disc": 2.6}, "cap": "cu.bk", "crest": "", "pave": ["terrw", 2.4, ["gz.#1c7f86", "gz.#27509a"], "buff"]}      # behind, where the Upper Garden is: blue is good for the breath
const AMBER := {"lean": 0.045, "foot": [["poly", 1.1, 0.10]], "body": "pt.#c0832c", "frieze": {"key": "pt.ma", "h": 1.1, "disc": 2.4}, "cap": "cu.bk", "crest": "", "pave": ["terrw", 2.2, ["gz.#27509a"], "buff"]}
const CLAY := "ad.#6e2f1c"
const GOLDEN := {"lean": 0.0, "foot": [["poly", 1.2, 0.08]], "body": CLAY, "frieze": {"key": "gbeat", "h": 1.2, "disc": 0.0, "line": "blk", "end": "maho"}, "cap": "cu.bk", "crest": "", "pave": ["red", 2.6, ["gz.#8f6420"], "buff"]}      # (a band of beaten gold round a house of clay)
const TAKHT := {"lean": 0.075, "foot": [], "body": "poly", "frieze": {}, "cap": "cu.bk", "crest": ""}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	_front(z)
	_dome_in_air(z)
	for s: float in [-1.0, 1.0]:
		_tower(z, s)
	_hall(z)
	_west(z)
	_east(z)
	_spine(z)
	_wheel(z)
	_divan(z)
	_cups(z)
	_takht(z)


# ------------------------------------------------------------------ the front
## a frame round an opening of the wall: from half-breadth a to b, under and over the heights ta and tb
static func _frame(k: Cd, key: String, m: float, a: float, b: float, ta: float, tb: float, zz: float) -> void:
	k.skin(key, m - b, m - a, 0.0, tb, [], zz)
	k.skin(key, m + a, m + b, 0.0, tb, [], zz)
	k.skin(key, m - a, m + a, ta, tb, [], zz)


static func _rope(k: Cd, m: float, a: float, ta: float, w := 0.16) -> void:
	k.mould("gz.tq", PackedVector2Array([v2(m - a, 0.0), v2(m - a, ta), v2(m + a, ta), v2(m + a, 0.0)]), Cd.prof_rope(w, w * 0.9), false)


static func _front(z: Node3D) -> void:
	var k: Cd = z.k
	var m := HALF
	k.on_wall(v2(-HALF, FRONT), v2(HALF, FRONT), v2(0, 0), PORCH)
	var orders: Array = [[0.16, -0.12, "cal"], [0.70, 0.46, "gz.tq"], [0.12, 0.08, "cal"], [1.10, 0.44, "haft"], [0.12, 0.08, "cal"], [0.70, 0.46, "bk.t"], [0.12, 0.08, "cal"], [1.10, 0.44, "kash"], [0.14, 0.10, "gilt"]]
	var arch := {"s": m, "w": 12.2, "h": 12.4, "head": "persian", "n": 24, "orders": orders, "deep": 2.46, "rev": "gz.nv", "sill": ""}
	k.opening(arch)
	k.skin("haft", m - 13.3, m + 13.3, 0.0, 17.7, [Cd.hole(arch)])
	for s: float in [-1.0, 1.0]:      # in the two corners over the arch the wheel of the Decree
		var c := Vector3(m + s * 10.3, 14.7, 0.02)
		k.lathe_z("cal", c, 1.72, 0.05, 48)
		k.lathe_z("gz.nv", c + Vector3(0, 0, 0.03), 1.55, 0.05, 48)
		k.put(k.wheel_part("gilt", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3(1.40, 1.40, 1.1)), c + Vector3(0, 0, 0.08)))
	_rope(k, m, 13.38, 17.78)
	_frame(k, "bk.chain", m, 13.46, 13.92, 17.86, 18.32, 0.0)
	_frame(k, "cal", m, 13.92, 13.98, 18.32, 18.38, 0.03)
	_frame(k, "cal", m, 15.72, 15.78, 20.12, 20.18, 0.03)
	_frame(k, "bk.chain", m, 15.78, 16.24, 20.18, 20.64, 0.0)
	_rope(k, m, 16.32, 20.72)
	_frame(k, "cv.cm", m, 16.40, HALF, 20.80, HEAD, 0.0)
	# the Song goes up one side, over and down the other: in Xanadu, the decree, the river
	var b := 1.74
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(m - 13.98, 0.0, 0.0)))
	k.frieze("ink.b", ["xanadu"], 0.0, 18.38, 0.0, b, 0.012)
	k.pop()
	k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(m + 13.98, 18.38, 0.0)))
	k.frieze("ink.b", ["alph"], 0.0, 18.38, 0.0, b, 0.012)
	k.pop()
	k.frieze("ink.b", ["decree"], m - 13.98, 27.96, 18.38, b, 0.012)
	for s: float in [-1.0, 1.0]:
		var x := m + s * (13.98 + b * 0.5)
		k.plate("gz.nv", Cd.rect2(x - b * 0.5, 18.38, x + b * 0.5, 18.38 + b), 0.012)
		k.put(k.wheel_part("gilt", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * b * 0.44), Vector3(x, 18.38 + b * 0.5, 0.01)))
	# at the back of the arch, in shadow, the wheel
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -2.44)))
	var W := Plan.WHEEL_WIN
	var mid := W.x + F - PORCH
	var sun := {"s": m, "y": mid - W.y, "w": W.y * 2.0, "h": W.y * 2.0, "head": "circle", "n": 28, "deep": 1.35, "rev": "cu.cm", "shut": true, "fill": "gl.wheel.o", "fill_d": 0.9, "pic": true,
		"orders": [[0.08, -0.10, "gilt"], [0.46, 0.14, "mbro"], [0.08, 0.10, "gilt"]]}
	k.opening(sun)
	k.skin("nstar", m - 6.4, m + 6.4, 0.0, 12.9, [Cd.hole(sun)])
	k.push(Transform3D(Basis.IDENTITY, Vector3(m, mid, -0.42)))      # its stone: sixteen thin spokes, two rounds
	for j in 16:
		k.push(Transform3D(Basis(Vector3.BACK, TAU * j / 16.0), Vector3.ZERO))
		k.bx("cal", -0.075, 0.9, -0.16, 0.075, 5.0, 0.16, 0.02, "tb")
		k.pop()
	for q: Array in [[0.98, 0.26], [3.05, 0.17]]:
		k.mould("cal", Cd.outline("circle", q[0] * 2.0, q[0] * 2.0, 28).duplicate(), Cd.prof_rope(q[1], 0.34), true)
	k.pop()
	k.pop()
	k.pop()
	# its two sides, its back, its head: three rows of cells stepping out, slates, a row of leaves
	for s: float in [-1.0, 1.0]:
		var L := k.on_wall(v2(s * HALF, FRONT), v2(s * HALF, 108.4), v2(s * 40.0, 106.0), PORCH)
		k.skin("cv.cm", 0.0, L, 0.0, HEAD)
		k.pop()
		k.on_wall(v2(s * HALF, 107.5), v2(s * 18.6, 107.5), v2(s * 17.0, 0.0), PORCH - 0.4)
		k.skin("pt.ma", 0.0, 1.7, 0.0, HALL - PORCH + 0.4)
		k.pop()
	var L2 := k.on_wall(v2(-HALF, 108.4), v2(HALF, 108.4), v2(0, 150), HALL - 0.8)
	k.skin("pt.wh", 0.0, L2, 0.0, PORCH + HEAD - HALL + 0.8)
	k.pop()
	for x: float in [-11.0, 0.0, 11.0]:      # it is only a front: three stepped buttresses hold it up from the roof
		for q: Array in [[3.8, 0.4], [2.6, 2.2], [1.4, 4.0]]:
			k.bx("pt.wh", x - 0.9, HALL - 0.7, 108.3, x + 0.9, HALL + float(q[1]), 108.4 + float(q[0]), 0.0, "bn")
			k.bx("cu.bk", x - 1.0, HALL + float(q[1]), 108.3, x + 1.0, HALL + float(q[1]) + 0.10, 108.5 + float(q[0]), 0.0, "bn")
	var path := PackedVector2Array([v2(-HALF, 108.4), v2(-HALF, FRONT), v2(HALF, FRONT), v2(HALF, 108.4)])
	k.honey(["pt.cm", "kash", "pt.cm"], "cal", path, PORCH + HEAD, 3, 0.62, 0.36, 0.30, {"closed": false, "at": v2(0, -400.0)})
	var y1 := PORCH + HEAD + 1.08
	var lid := Cd.rect2(-HALF - 1.0, FRONT - 1.0, HALF + 1.0, 108.8)
	k.prism("cu.bk", lid, y1, y1 + 0.26, {"bot": true})
	k.crest("gilt", PackedVector2Array([v2(-HALF - 0.8, FRONT - 0.75), v2(HALF + 0.8, FRONT - 0.75)]), y1 + 0.26, 0.62, 0.72, {"kind": "leaf", "t": 0.12})
	for s: float in [-1.0, 1.0]:
		k.crest("gilt", PackedVector2Array([v2(s * (HALF + 0.8), FRONT - 0.4), v2(s * (HALF + 0.8), 108.6)]), y1 + 0.26, 0.62, 0.72, {"kind": "leaf", "t": 0.12})
	k.put(Parts.finial(k, 3.4, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, y1 + 1.2, FRONT - 0.2)))
	# (the porch's roof has a back edge where the front does not stand on it)
	for s: float in [-1.0, 1.0]:
		k.on_wall(v2(s * 18.5, 107.42), v2(s * 30.9, 107.42), v2(s * 24.0, 130.0), 12.6)
		k.skin("pt.wh", 0.0, 12.4, 0.0, 3.4)
		k.pop()
		k.on_wall(v2(s * 30.0, 107.40), v2(s * 30.9, 107.40), v2(s * 30.4, 0.0), 12.6)      # (and a hand's breadth of it is seen from the loggia, round the corner of the hall)
		k.skin("pt.wh", 0.0, 0.9, 0.0, 3.4)
		k.pop()
		k.on_wall(v2(s * 30.0, 107.3), v2(s * 30.0, 109.8), v2(s * 50.0, 108.0), F)
		k.skin("cv.cm", 0.0, 2.5, 0.0, 11.45)
		k.pop()
		k.on_wall(v2(s * 29.99, 107.3), v2(s * 29.99, 107.5), v2(0.0, 107.4), F)      # (it stands a hand's breadth before the front: from the loggia one sees round it)
		k.skin("cv.cm", 0.0, 0.2, 0.0, 11.45)
		k.pop()
	# at night the Hall's lamps come out through the wheel and lie on the porch's roof
	for q: Array in [[-3.0, 1.6, Color(1.0, 0.36, 0.16)], [3.0, 1.6, Color(1.0, 0.36, 0.16)], [0.0, 3.6, Color(1.0, 0.72, 0.36)], [0.0, -2.6, Color(1.0, 0.62, 0.30)]]:
		z.omni(Vector3(q[0], F + W.x + float(q[1]), FRONT - 0.9), q[2], 2.6, 12.0, {"role": "eve", "by": 0.0, "nogi": true, "spec": 0.2})


# ------------------------------------------------------------------ the Dome in Air
static func _dome_in_air(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(0.0, 120.2)
	var y := HALL - 0.6
	var foot := y + 6.4
	k.prism("cu.gy", Cd.ring(8, 12.2, c, PI / 8), y, y + 1.3)
	k.sweep("cu.bk", Cd.ring(8, 12.2, c, PI / 8), PackedVector2Array([v2(0.0, 1.12), v2(-0.16, 1.18), v2(-0.16, 1.36), v2(0.4, 1.40)]), y, {"closed": true})
	k.lathe_at("pt.wh", c, PackedVector2Array([v2(10.25, y + 1.3), v2(10.25, y + 1.7), v2(10.05, y + 1.85), v2(9.95, y + 6.0)]), 96)
	k.lathe_at("pt.wh", c, PackedVector2Array([v2(8.5, y + 6.4), v2(8.5, y + 1.4)]), 64)
	k.flat("cu.wh", Cd.ring(64, 8.55, c), y + 1.42)
	var ids := ["air", "caves", "air"]
	var R := 10.02
	var h := 1.55
	var long := 0.0
	for id: String in ids:
		long += Cd.song_long(id, h)
	k.lathe_at("gilt", c, PackedVector2Array([v2(9.98, y + 2.62), v2(10.10, y + 2.66), v2(10.10, y + 2.74), v2(9.98, y + 2.78)]), 96)
	k.song_along("ink.b", ids, h, func(s: float) -> Array:
		var a := -s / R - PI * 0.5 + long / R * 0.5 + (TAU - long / R) / 6.0
		return [Vector3(c.x + cos(a) * R, y + 2.78, c.y + sin(a) * R), Vector3.UP], func(s: float) -> Vector3:
		var a := -s / R - PI * 0.5 + long / R * 0.5 + (TAU - long / R) / 6.0
		return Vector3(cos(a), 0, sin(a)), 0.0, (TAU * R - long) / 3.0, 0.3)
	k.lathe_at("gilt", c, PackedVector2Array([v2(9.98, y + 4.33), v2(10.10, y + 4.37), v2(10.10, y + 4.45), v2(9.98, y + 4.49)]), 96)
	k.lathe_at("cu.bk", c, PackedVector2Array([v2(9.95, y + 5.95), v2(10.35, y + 6.12), v2(10.35, y + 6.36), v2(8.4, y + 6.40)]), 96)
	# the feet: seventeen shod in blue glaze, fifteen sockets with a lid of brass
	var prof := Cd.dome_prof("persian", 9.2, 13.0, 26)
	var at := Vector3(c.x, foot, c.y)
	for j in 32:
		var a := -PI * j / 16.0      # (from the east by the north to the west, as the sun goes)
		k.push(Transform3D(Basis(Vector3.UP, -a), at))
		if j <= 16:
			k.bx("gz.nv", 8.75, 0.0, -0.42, 9.65, 0.85, 0.42, 0.05, "b")
			k.bx("gilt", 8.70, 0.85, -0.47, 9.70, 1.0, 0.47, 0.03)
		else:
			k.bx("cu.gy", 8.80, 0.0, -0.34, 9.60, 0.42, 0.34, 0.04, "b")
			k.bx("brass", 8.90, 0.42, -0.24, 9.50, 0.50, 0.24, 0.02, "b")
		k.pop()
		if j > 16:
			continue
		var pts := PackedVector3Array()
		var rs := PackedFloat32Array()
		for i in prof.size():
			var r := maxf(prof[i].x, 0.85)
			pts.append(at + Vector3(cos(a) * r, prof[i].y + 0.9 * (1.0 - float(i) / prof.size()), sin(a) * r))
			rs.append(lerpf(0.27, 0.12, float(i) / (prof.size() - 1)))
			if prof[i].x < 0.85:
				break
		k.tube("gilt", pts, Array(rs), 8)
		for q: float in [0.30, 0.55, 0.78]:      # beads, where it was joined
			var i := int(q * (pts.size() - 1))
			k.ball("gilt", pts[i], 0.36 - 0.12 * q, 12, 0.8)
	for q: int in [8, 14, 19, 23]:      # hoops tie those that stand to one another
		var r := prof[q].x
		var hoop := PackedVector3Array()
		for i in 49:
			var a := -PI * i / 48.0
			hoop.append(at + Vector3(cos(a) * r, prof[q].y + 0.9 * (1.0 - float(q) / prof.size()), sin(a) * r))
		k.tube("gilt", hoop, 0.065, 6)
	k.push(Transform3D(Basis.IDENTITY, at + Vector3(0, 12.86, 0)))
	k.lathe("gilt", PackedVector2Array([v2(1.05, -0.12), v2(1.15, 0.0), v2(1.05, 0.14), v2(0.75, 0.14), v2(0.70, 0.0), v2(0.80, -0.12), v2(1.05, -0.12)]), 32)
	k.lathe("gz.nv", PackedVector2Array([v2(0.0, 0.05), v2(0.70, 0.10), v2(0.60, 0.42), v2(0.22, 0.62), v2(0.0, 0.62)]), 24)
	k.put(Parts.finial(k, 4.2, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0)))
	k.pop()
	k.sol_cyl(Vector3(c.x, y, c.y), 10.2, 6.4)
	for j in 6:      # by night there is a lamp in it, as if somebody were at home
		var a := -PI * (j + 0.5) / 6.0
		z.omni(at + Vector3(cos(a) * 6.8, 1.0, sin(a) * 6.8), WARM, 3.0, 13.0, {"role": "eve", "by": 0.0, "nogi": true, "spec": 0.6})


# ------------------------------------------------------------------ the two towers where the wind says the Song
static func _tower(z: Node3D, s: float) -> void:
	var k: Cd = z.k
	var c := v2(s * 21.0, 110.3)
	var h := 2.35
	var st := {"lean": 0.024, "foot": [], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 1.3}, "cap": "cu.bk", "crest": ""}
	var slits: Array = []
	for j in 3:
		slits.append(Shell.window(0.0, 5.0 + 4.6 * j, 0.85, 1.9, {"brow": "wh"}))
	var ops := {}
	for e in 4:
		var l: Array = []
		for op: Dictionary in slits:
			l.append(op.duplicate())
		ops[e] = l
	Shell.block(z, Cd.rect2(c.x - h, c.y - h, c.x + h, c.y + h), 12.4, 33.6, st, ops, {"behind": false, "gold": "", "roof": "maho"})
	var y := 33.75
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		k.put(k.column("andes", 4.9, 0.17, {"key": "maho", "gold": "gilt", "base": "cu.bk", "bell": "maho", "cap": 0.5, "name": "tow", "far": 160.0}), Transform3D(Basis.IDENTITY, Vector3(c.x + q[0] * 1.42, y - 0.6, c.y + q[1] * 1.42)))
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3(c.x, y + 4.3, c.y)))
		k.bx("maho", -1.9, 0.0, 1.27, 1.9, 0.30, 1.57, 0.02)
		k.bx("gilt", -1.95, 0.30, 1.22, 1.95, 0.38, 1.62, 0.01)
		k.pop()
	Shell.hipped(k, "rf.go", Vector3(c.x, y + 4.75, c.y), 2.75, 2.75, 2.5, {"fin": 2.2})
	# the drum turns by itself, faster when there is wind
	var p := Cd.new()
	Parts.drum_into(p, 1.02, 3.6, "copr" if s < 0.0 else "bron", 40)
	for j in 2:
		Talar._letters(p, ["air", "circle"][j] if s < 0.0 else ["sea", "thread"][j], 1.025, 1.02 + 0.92 * j, 0.72)
	for j in 6:      # six cups of beaten copper catch it
		var t := TAU * j / 6.0
		p.tube("iron", PackedVector3Array([Vector3(cos(t) * 0.9, 3.42, sin(t) * 0.9), Vector3(cos(t) * 1.55, 3.42, sin(t) * 1.55)]), 0.03, 6)
		p.push(Transform3D(Basis(Vector3.UP, -t), Vector3(cos(t) * 1.62, 3.42, sin(t) * 1.62)))
		p.ball("copp", Vector3.ZERO, 0.24, 14, 1.0)
		p.pop()
	var mv: Node3D = z.mover("WindDrum%s" % ("W" if s < 0.0 else "E"), p, Transform3D(Basis.IDENTITY, Vector3(c.x, y + 0.05, c.y)), false)
	var t := {"t": 3.0 * s}
	z.tick(func(dt: float) -> void:
		t["t"] = float(t["t"]) + dt
		mv.rotate_y(-dt * (0.35 + 0.30 * sin(float(t["t"]) * 0.11) * sin(float(t["t"]) * 0.037 + 1.0))))
	z.omni(Vector3(c.x, y + 3.6, c.y), WARM, 2.2, 7.0, {"role": "eve", "by": 0.0, "nogi": true})


# ------------------------------------------------------------------ the Hall
static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var ops := {}
	const TALL := {"orders": [[0.34, -0.04, "pt.bk"], [0.08, 0.09, "gilt"]], "deep": 0.55, "fill_d": 0.40}
	for e: int in [1, 3]:      # eight tall windows a side, black-framed under white cloth, dark lattice in them
		var l: Array = []
		for j in 8:
			l.append(Shell.window((j - 3.5) * 6.7, 9.8, 1.7, 6.6, TALL))
		ops[e] = l
	ops[2] = Shell.row(3, 9.0, 9.8, 1.7, 6.6, TALL)
	(ops[3] as Array).append(Shell.gap(153.36 - 135.5, 2.5, 1.3, 2.3, 1.2))      # (from the ledge to the gallery behind the screen: under the west wing's roof)
	Shell.block(z, Cd.rect2(-18.6, 107.4, 18.6, 163.6), 11.0, HALL, RED, ops, {"behind": false, "skip": [0], "solid": true, "t": 1.5})
	# where the throne is, a roof of the old kind: beaten gold, turned up at its corners as if it were about to leave
	var c := Vector3(0, HALL - 0.6, 148.6)
	k.sb("pt.ma", -8.6, c.y, c.z - 5.4, 8.6, c.y + 2.5, c.z + 5.4, 0.0, "tb")
	for e in 4:
		var hw := 8.6 if e % 2 == 0 else 5.4
		var hd := 5.4 if e % 2 == 0 else 8.6
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3(0, c.y, c.z)))
		k.bx("pt.ox", -hw - 0.05, 1.5, hd, hw + 0.05, 2.35, hd + 0.08, 0.0, "nb")
		var n := int(hw * 2.0 / 1.7)
		for j in n:
			k.put(k.wheel_part("gilt", 8, 0.14), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.30), Vector3((j - (n - 1) * 0.5) * hw * 2.0 / n, 1.92, hd + 0.09)))
			k.bx("maho", (j - (n - 1) * 0.5) * hw * 2.0 / n - 0.09, 2.35, hd - 0.1, (j - (n - 1) * 0.5) * hw * 2.0 / n + 0.09, 2.55, hd + 1.1, 0.01)
		k.pop()
	Shell.hipped(k, "rf.go", c + Vector3(0, 2.75, 0), 10.6, 7.3, 4.6, {"ridge": 5.0, "fin": 2.6, "lift": 0.9})


# ------------------------------------------------------------------ the west wing: where one waits
## what is open in its roof over the ushers' robes, and over the bedding of the house (cd_ushers.gd)
static var SLITS := [Cd.rect2(-34.72, 112.5, -32.88, 122.5), Cd.rect2(-30.02, 112.5, -28.18, 122.5), Cd.rect2(-25.32, 112.5, -23.48, 122.5), Cd.rect2(-36.6, 126.15, -21.6, 127.15)]


## over a slit in that roof a long low ridge of frosted glass between two kerbs
static func _ridge(z: Node3D, hole: PackedVector2Array) -> void:
	var k: Cd = z.k
	var c := (hole[0] + hole[2]) * 0.5
	var e := (hole[2] - hole[0]).abs() * 0.5
	var a := minf(e.x, e.y) + 0.04      # half as wide
	var l := maxf(e.x, e.y) + 0.04      # half as long
	var up := a * 0.62
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) if e.x > e.y else Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
	for s: float in [-1.0, 1.0]:
		k.bx("cal", s * (a + 0.08) - 0.10, 12.38, -l - 0.18, s * (a + 0.08) + 0.10, 12.72, l + 0.18, 0.02)
		k.bx("cal", -a + 0.02, 12.38, s * (l + 0.10) - 0.08, a - 0.02, 12.72, s * (l + 0.10) + 0.08, 0.02)
		k.face("rf.pb", PackedVector3Array([Vector3(-a - 0.06, 12.72, s * (l + 0.02)), Vector3(a + 0.06, 12.72, s * (l + 0.02)), Vector3(0.0, 12.72 + up, s * (l + 0.02))]), Vector3(0, 0, s))
	var n := maxi(4, roundi(l * 2.0 / 0.86))
	for j in n:
		var za := -l + l * 2.0 * j / n
		var zb := za + l * 2.0 / n
		for s: float in [-1.0, 1.0]:
			k.quad("gl.frost.o", Vector3(s * (a + 0.06), 12.72, za), Vector3(s * (a + 0.06), 12.72, zb), Vector3(0.0, 12.72 + up, zb), Vector3(0.0, 12.72 + up, za), Vector3(s * 0.5, 0.86, 0))
	for j in n + 1:
		var zz := -l + l * 2.0 * j / n
		k.tube("rf.pb", PackedVector3Array([Vector3(-a - 0.07, 12.71, zz), Vector3(0.0, 12.735 + up, zz), Vector3(a + 0.07, 12.71, zz)]), 0.028, 6)
	k.tube("rf.pb", PackedVector3Array([Vector3(0.0, 12.74 + up, -l - 0.06), Vector3(0.0, 12.74 + up, l + 0.06)]), 0.055, 8, true)
	k.sol_box(-a - 0.2, 12.3, -l - 0.2, a + 0.2, 13.1, l + 0.2)
	k.pop()
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(c.x, 12.42, c.y)), Vector3(e.x * 2.0 + 0.4, 0.06, e.y * 2.0 + 0.4)])


static func _west(z: Node3D) -> void:
	var k: Cd = z.k
	# the front on the terrace: white and quiet, two rows of windows under their cloths
	var up: Array = []
	for x: float in [-55.6, -45.4, -40.4, -35.4]:
		up.append(Shell.window(-(x + 38.5), 5.0, 1.15, 1.8))
	for x: float in [-45.4, -40.4, -35.4]:
		up.append(Shell.window(-(x + 38.5), 1.7, 1.15, 1.9))
	Shell.block(z, Cd.rect2(-58.5, 109.5, -18.5, 163.0), F, 13.0, WHITE, {0: up}, {"skip": [1], "from": {2: 10.9, 3: 10.5}, "brow": "wh", "solid": true, "wells": [Cd.rect2(-37.9, 151.0, -19.0, 162.4), Cd.rect2(-22.36, 138.2, -20.6, 150.0)] + SLITS})
	for q: PackedVector2Array in SLITS:
		_ridge(z, q)      # (the stair in the tree goes up through it, under the higher roof; and the silver room has its day from a slit)
	Shell.block(z, Cd.rect2(-38.3, 150.6, -18.5, 163.1), 11.8, 17.4, WHITE.merged({"foot": []}, true), {}, {"skip": [1], "gold": "gilt"})
	# over the slit a long low ridge of frosted glass between two kerbs
	for x: float in [-22.45, -20.62]:
		k.bx("cal", x - 0.09, 12.38, 138.05, x + 0.11, 12.72, 150.15, 0.02)
	for zz: float in [138.10, 150.10]:
		k.bx("cal", -22.34, 12.38, zz - 0.08, -20.71, 12.72, zz + 0.08, 0.02)
		var way := 1.0 if zz > 144.0 else -1.0
		k.face("rf.pb", PackedVector3Array([Vector3(-22.42, 12.72, zz + 0.02 * way), Vector3(-20.62, 12.72, zz + 0.02 * way), Vector3(-21.52, 13.26, zz + 0.02 * way)]), Vector3(0, 0, way))
	for j in 14:
		var za := 138.10 + 12.0 * j / 14.0
		var zb := za + 12.0 / 14.0
		k.quad("gl.frost.o", Vector3(-22.42, 12.72, za), Vector3(-22.42, 12.72, zb), Vector3(-21.52, 13.26, zb), Vector3(-21.52, 13.26, za), Vector3(-0.5, 0.86, 0))
		k.quad("gl.frost.o", Vector3(-20.62, 12.72, za), Vector3(-20.62, 12.72, zb), Vector3(-21.52, 13.26, zb), Vector3(-21.52, 13.26, za), Vector3(0.5, 0.86, 0))
	for j in 15:
		var zz := 138.10 + 12.0 * j / 14.0
		k.tube("rf.pb", PackedVector3Array([Vector3(-22.43, 12.71, zz), Vector3(-21.52, 13.275, zz), Vector3(-20.61, 12.71, zz)]), 0.028, 6)
	k.tube("rf.pb", PackedVector3Array([Vector3(-21.52, 13.28, 138.05), Vector3(-21.52, 13.28, 150.15)]), 0.055, 8, true)
	k.sol_box(-22.54, 12.3, 138.0, -20.5, 13.1, 150.2)
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(-21.5, 12.42, 144.1)), Vector3(2.2, 0.06, 12.4)])
	# the loggia's roof is a walk along the garden
	_eave_of(z, v2(-62.35, 109.5), v2(-62.35, 163.0), v2(-90, 136), 10.55, 1.0, "pt.ox", "cal")
	k.flat("clay", Cd.rect2(-62.2, 109.5, -58.0, 163.0), 10.72)
	k.on_wall(v2(-62.35, 109.5), v2(-58.4, 109.5), v2(-60, 0), F)
	var gate := {"s": 2.0, "w": 2.6, "h": 3.4, "head": "persian", "n": 10, "deep": 0.52, "rev": "gn.wh", "sill": "cu.bk", "orders": [[0.08, -0.05, "gilt"], [0.28, 0.08, "gz.tq"], [0.06, 0.05, "gilt"]]}
	k.opening(gate)
	for q: Array in [[0.0, 1.1, "poly"], [1.1, 6.1, "pt.wh"], [6.1, 7.0, "pt.ox"]]:
		k.skin(q[2], 0.0, 3.95, q[0], q[1], [Cd.hole(gate)])
	k.walls_solid(3.95, 0.0, 7.0, [gate], 0.5)
	k.bx("cu.bk", -0.12, 7.0, -0.4, 4.0, 7.16, 0.22, 0.01)
	k.pop()
	# over the Tile Room a dome of nothing but stars; over the Felt Room the hole its smoke goes out by; over the Glass Room four ribs of iron and the sky
	Shell.cupola(z, v2(-50.3, 134.1), 12.3, {"r": 6.1, "drum": 3.4, "n": 16, "win": [0.85, 1.35, 1.15], "glass": ["gl.river"], "dkey": "tl.nv", "jamb": "gz.wh", "dome": ["persian", 6.2, 7.4], "keys": ["tl.nv"], "gores": 16,
		"lobe": 0.04, "rib": "gilt", "rw": 0.10, "fin": 2.2})
	k.push(Transform3D(Basis.IDENTITY, Vector3(-50.3, 12.3, 118.5)))
	k.lathe("ad.cm", PackedVector2Array([v2(1.35, 0.0), v2(1.25, 1.7), v2(1.38, 1.8), v2(1.30, 2.05), v2(1.02, 2.12)]), 32)
	for j in 6:
		var a := TAU * j / 6.0
		k.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.1, 2.0, sin(a) * 1.1), Vector3(cos(a) * 1.1, 2.9, sin(a) * 1.1)]), 0.06, 8)
	k.lathe("copp", PackedVector2Array([v2(1.62, 2.86), v2(1.10, 3.06), v2(0.55, 3.55), v2(0.0, 3.80)]), 32)
	k.lathe("copp", PackedVector2Array([v2(0.0, 3.0), v2(1.62, 2.84)]), 32)
	k.pop()


## the edge of a roof that is walked on: a band of cloth-coloured brushwood, beam ends, a pierced parapet
static func _eave_of(z: Node3D, a: Vector2, b: Vector2, at: Vector2, y: float, h: float, key: String, trim: String) -> void:
	var k: Cd = z.k
	var L := k.on_wall(a, b, at, y)
	k.skin("cu.bk", 0.0, L, 0.0, 0.16, [], 0.04)
	k.skin(key, 0.0, L, 0.16, h, [], 0.08)
	k.quad("cu.bk", Vector3(0, 0, -0.3), Vector3(L, 0, -0.3), Vector3(L, 0, 0.08), Vector3(0, 0, 0.08), Vector3.DOWN)
	k.bx("cu.bk", 0.0, h, -0.5, L, h + 0.14, 0.30, 0.0, "ew")
	k.bx("gilt", 0.0, h - 0.05, 0.08, L, h, 0.12, 0.0, "ewnb")
	var n := maxi(1, int(L / 2.4))
	for j in n:
		var x := L * (j + 0.5) / n
		k.put(k.wheel_part("gilt", 8, 0.14), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h * 0.33), Vector3(x, h * 0.56, 0.09)))
		k.lathe_z(trim, Vector3(x + L / n * 0.5, h * 0.56, 0.085), h * 0.12, 0.03, 16)
	k.pop()


# ------------------------------------------------------------------ the east wing: the Hall of the Two Horns, a house of red clay on black stone, with a band of beaten gold round it, as the mountain people had theirs
static func _east(z: Node3D) -> void:
	var k: Cd = z.k
	var rings: Array = [[0.10, -0.06, "gbeat"], [0.40, 0.16, "blk"], [0.07, 0.06, "gbeat"]]
	var tall := func(x: float) -> Dictionary:
		return {"x": x, "y": 1.5, "w": 2.1, "h": 5.0, "head": "step", "shut": true, "rev": "blk", "deep": 0.52, "fill": "gbeat", "fill_d": 0.44, "pic": false, "orders": [[0.40, -0.06, "blk"], [0.07, 0.12, "gbeat"], [0.12, 0.14, "blk"]]}
	var disc := func(x: float) -> Dictionary:
		return {"x": x, "y": 8.0, "w": 2.2, "h": 2.2, "head": "circle", "n": 24, "shut": true, "rev": "blk", "deep": 0.42, "fill": "mi.g", "fill_d": 0.34, "pic": false, "orders": rings}
	# (the wall's middle is at x 38.8; seen from the north its frame runs from east to west)
	var front: Array = []
	for j in 3:
		var X := 46.0 + 4.3 * j
		front.append(tall.call(38.8 - X))
		front.append(disc.call(38.8 - X))
	front.append(tall.call(38.8 - 32.2))
	front.append(disc.call(38.8 - 32.2))
	var way: Array = [[0.12, -0.10, "gbeat"], [0.42, 0.16, "blk"], [0.07, 0.05, "gbeat"], [0.42, 0.16, "reda"], [0.11, 0.08, "blk"]]
	Shell.block(z, Cd.rect2(20.4, 109.5, 57.2, 150.2), F, 19.2, GOLDEN, {0: front}, {"skip": [3], "from": {1: 13.5, 2: 10.0}, "look": {"circle": {"orders": rings, "rev": "blk"}}, "doors": {"feast.hall": {"head": "step", "orders": way, "rev": "blk"}}})
	k.on_wall(v2(20.4, 109.5), v2(57.2, 109.5), v2(39, 0), F)
	# over the door the stepped cross, as big as a house, a round mirror in its middle
	k.put(Parts.chakana(k, 5.4, 5.4, ["blk", "gbeat", "reda", "blk"], 5, 3, "mi.h"), Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, 1.6)), Vector3(57.2 - 39.0, 9.15, 0.10)))
	for x: float in [57.2 - 43.6, 57.2 - 48.15, 57.2 - 52.45, 57.2 - 34.4]:      # pilasters of red stone, a ring of gold at every joint
		for q: Array in [[1.2, 4.6], [4.6, 8.0], [8.0, 11.8]]:
			k.bx("reda", x - 0.30, q[0], -0.02, x + 0.30, q[1], 0.26, 0.05, "n")
			k.bx("gbeat", x - 0.40, float(q[1]) - 0.10, -0.02, x + 0.40, float(q[1]) + 0.10, 0.36, 0.03, "n")
	k.pop()
	# two horns on its roof
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		var rs: Array = []
		for j in 15:
			var t := j / 14.0
			var a := lerpf(-0.35, 2.05, t)
			pts.append(Vector3(38.8 + s * (0.9 + 5.2 * sin(a) + 0.0), 19.1 + 0.9 + 4.7 * (1.0 - cos(a)) * 0.92, 112.0))
			rs.append(0.72 * pow(1.0 - t, 0.72) + 0.03)
		k.tube("bron", pts, rs, 14, true)
		for q: int in [3, 5, 7]:
			k.tube("gilt", PackedVector3Array([pts[q].lerp(pts[q + 1], 0.0), pts[q].lerp(pts[q + 1], 0.35)]), float(rs[q]) + 0.06, 14, true)
	k.sb("blk", 36.6, 18.4, 110.9, 41.0, 20.3, 113.1, 0.05, "b")
	k.lathe_z("gilt", Vector3(38.8, 0, 0), 0.0, 0.0, 6)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(38.8, 20.6, 110.85)))
	k.lathe_z("gilt", Vector3.ZERO, 0.85, 0.14, 36)
	k.lathe_z("mi.h", Vector3(0, 0, 0.1), 0.66, 0.08, 36)
	k.pop()
	# the balcony's roof; its north end, with a way in from the terrace; the servery and the passage behind it
	_eave_of(z, v2(62.35, 109.5), v2(62.35, 150.0), v2(90, 130), 13.6, 1.0, "pt.ox", "gilt")
	k.flat("clay", Cd.rect2(56.8, 109.5, 62.2, 150.0), 13.78)
	k.on_wall(v2(57.2, 109.5), v2(62.35, 109.5), v2(60, 0), F)
	var gate := {"s": 62.35 - 59.6, "w": 2.0, "h": 3.0, "head": "step", "deep": 0.6, "rev": "blk", "sill": "blk", "orders": [[0.08, -0.08, "gbeat"], [0.36, 0.14, "blk"], [0.05, 0.05, "gbeat"]]}
	k.opening(gate)
	for q: Array in [[0.0, 1.2, "poly"], [1.2, 9.2, CLAY], [9.2, 10.1, "gbeat"]]:
		k.skin(q[2], 0.0, 5.15, q[0], q[1], [Cd.hole(gate)])
	k.walls_solid(5.15, 0.0, 10.1, [gate], 0.5)
	k.bx("cu.bk", -0.12, 10.1, -0.4, 5.2, 10.26, 0.22, 0.01)
	k.pop()
	Shell.block(z, Cd.rect2(20.4, 150.2, 62.3, 163.2), F, 10.4, WHITE, {1: Shell.row(2, 5.0, 2.2, 1.1, 1.7, {"brow": "wh"})}, {"skip": [0, 2, 3], "behind": false, "gold": ""})


# ------------------------------------------------------------------ the passage across
static func _spine(z: Node3D) -> void:
	var k: Cd = z.k
	Shell.block(z, Cd.rect2(-62.3, 162.9, 62.3, 169.4), F, 11.4, WHITE, {}, {"skip": [0, 2], "brow": "", "gold": "gilt", "solid": true, "doors": {"spine.east": {"head": "persian", "n": 14}}, "wells": [Cd.rect2(-57.25, 168.3, -54.75, 169.5)]})
	for q: Array in [[-62.3, -59.5], [-25.0, -23.5], [23.5, 25.6], [59.4, 62.3]]:      # (the slits of it that show between the houses to the south)
		k.on_wall(v2(q[0], 169.4), v2(q[1], 169.4), v2((float(q[0]) + float(q[1])) * 0.5, 200.0), F)
		k.skin("pt.wh", 0.0, float(q[1]) - float(q[0]), 0.0, 6.9)
		k.sol_box(0.0, 0.0, -0.4, float(q[1]) - float(q[0]), 6.9, 0.0)
		k.pop()
	# its eyes: little lanterns of coloured glass along the roof
	for q: Array in Shell.eyes("spine"):
		_lantern(k, v2(q[0], q[2]), 10.75, float(q[5]) * 0.5, str(q[8]) + ".o")


static func _lantern(k: Cd, c: Vector2, y: float, r: float, glass: String) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))
	k.lathe("pt.wh", PackedVector2Array([v2(r + 0.34, 0.0), v2(r + 0.30, 0.5), v2(r + 0.36, 0.55), v2(r + 0.36, 0.66), v2(r + 0.05, 0.68)]), 32)
	k.lathe(glass, PackedVector2Array([v2(r + 0.08, 0.66), v2(r * 0.94 + 0.05, 0.66 + r * 0.30), v2(r * 0.70, 0.66 + r * 0.62), v2(r * 0.36, 0.66 + r * 0.82), v2(0.0, 0.66 + r * 0.88)]), 24)
	for j in 8:
		var a := TAU * j / 8.0
		var pts := PackedVector3Array()
		for q: Array in [[r + 0.09, 0.66], [r * 0.94 + 0.06, 0.66 + r * 0.30], [r * 0.70 + 0.01, 0.67 + r * 0.62], [r * 0.36, 0.67 + r * 0.82], [0.0, 0.67 + r * 0.88]]:
			pts.append(Vector3(cos(a) * float(q[0]), q[1], sin(a) * float(q[0])))
		k.tube("gilt", pts, 0.028, 5)
	k.ball("gilt", Vector3(0, 0.70 + r * 0.88, 0), 0.10, 10, 1.2)
	k.pop()


# ------------------------------------------------------------------ the Wheel House
static func _wheel(z: Node3D) -> void:
	var k: Cd = z.k
	var body := BLUE.duplicate(true)
	body["bands"] = [[6.7, 6.86, "cu.bk", 0.05], [6.86, 7.02, "gilt", 0.03]]
	# behind, on the axis, hangs the bay of the state bedchamber (cd_bay.gd); far to the right of it there is one small window with a frame of plain deal, open: that is the plain room's
	var plain := {"x": 15.5, "y": 12.83 - F, "w": 1.14, "h": 1.39, "head": "flat", "orders": [[0.075, -0.02, "beam"]], "rev": "lw.#d6cfbf", "deep": 0.46}
	Shell.block(z, Cd.rect2(-23.6, 169.4, 23.6, 216.4), F, 18.3, body, {2: [Bay.hole(F), plain]}, {"from": {0: 11.0}, "brow": "wh", "t": 0.8,
		"hole": Cd.ring(16, 7.4, v2(0, 193.0), PI / 16)})
	Bay.out(z)
	_night_dome(z)
	k.bx("pt.wh", 23.0, F, 190.9, 26.2, 8.7, 195.1, 0.0, "b")
	k.bx("cu.bk", 23.0, 8.7, 190.7, 26.2, 8.86, 195.3, 0.0, "b")
	# the great ribbed dome: turquoise, forty lobes, a band of letters under it as tall as a child
	var c := v2(0, 193.0)
	k.prism("cu.gy", Cd.ring(8, 11.2, c, PI / 8), 17.7, 18.9, {"in": Cd.ring(16, 7.4, c, PI / 16)})
	Shell.cupola(z, c, 18.7, {"r": 8.3, "drum": 6.0, "n": 16, "win": [1.05, 2.0, 1.75], "glass": ["gl.warm", "gl.cool"], "dkey": "haft", "jamb": "gz.wh", "line": ["miracle"], "line_h": 1.15, "ink": "ink.b", "eave": "gz.wh",
		"dome": ["onion", 8.9, 12.0], "rows": 26, "keys": ["gz.tq"], "gores": 40, "lobe": 0.13, "per": 5, "fin": 3.4, "a0": PI / 16.0})
	# a kiosk on each corner but one, to sit in when there is wind; on the fourth stands the crown of the Sultan's bath, white, with glass in it (cd_z_sultan.gd _wave)
	Baths.low_dome(z, v2(-17.9, 209.2), 17.66, 2.95, 2.25, [[0.0, 1, 0.40], [0.47, 8, 0.15], [0.80, 16, 0.13], [1.12, 16, 0.11]], PI / 16.0)
	for q: Array in [[-1, -1], [1, -1], [1, 1]]:
		k.put(Parts.kiosk(k, 1.75, 3.0, 8, {"name": "wh", "col": "maho", "gold": "gilt", "face": "kash", "eave": "rf.tq", "soffit": "cedar", "dkey": "bk.l"}), Transform3D(Basis.IDENTITY, Vector3(q[0] * 19.0, 17.7, 193.0 + q[1] * 19.4)))


## the state bedchamber's dome, before the great one: night blue between ribs of silver, and in it from outside, where they are only lenses of bottle glass, the stars that he had
## learnt the names of as a boy (the same ones: cd_bay.gd stars)
static func _night_dome(z: Node3D) -> void:
	var k: Cd = z.k
	const RR := 4.2
	const HH := 3.72
	var c := Vector3(0, 18.86, 210.5)
	# (the room is higher than the roof about it: its own roof stands up out of that by a step)
	var lid := Cd.rect2(-12.35, 205.65, 12.35, 215.30)
	k.prism(str(BLUE["body"]), lid, 17.7, 18.50, {"bot": false, "topkey": "terrw"})
	k.sweep("cu.bk", lid, PackedVector2Array([v2(0.0, -0.10), v2(0.07, -0.07), v2(0.07, 0.03), v2(-0.24, 0.03), v2(-0.24, 0.0)]), 18.50, {"closed": true, "at": v2(100.0, 210.0)})
	k.sol_box(-12.35, 17.3, 205.65, 12.35, 18.50, 215.30)
	k.lathe_at("haft", v2(c.x, c.z), PackedVector2Array([v2(RR + 0.10, 18.45), v2(RR + 0.10, 18.72)]), 48)
	k.lathe_at("gz.wh", v2(c.x, c.z), PackedVector2Array([v2(RR + 0.11, 18.66), v2(RR + 0.22, 18.72), v2(RR + 0.22, 18.80), v2(RR - 0.05, 18.90)]), 48)
	k.dome(["gz.#142a66"], c, Cd.dome_prof("", RR, HH, 14), 24, {"per": 3, "rib": "silv", "rw": 0.045, "proud": 0.7})
	if not k.has_part("starlens"):
		k.piece("starlens", 260.0).ball("ln.#dfe0d2", Vector3.ZERO, 1.0, 8, 0.55)
	for s: Array in Bay.stars():
		var a: float = s[0]
		var t: float = s[1]
		var n := Vector3(cos(a) * sin(t) / RR, cos(t) / HH, sin(a) * sin(t) / RR).normalized()
		k.put("starlens", Transform3D(Basis(Quaternion(Vector3.UP, n)).scaled(Vector3.ONE * float(s[2]) * 2.1), c + Vector3(cos(a) * sin(t) * RR, cos(t) * HH, sin(a) * sin(t) * RR)))
	k.put(Parts.finial(k, 1.7, "silv"), Transform3D(Basis.IDENTITY, c + Vector3(0, HH - 0.04, 0)))
	k.sol_cyl(Vector3(c.x, 18.4, c.z), RR * 0.95, 2.6)


# ------------------------------------------------------------------ the Divan and the Library
static func _divan(z: Node3D) -> void:
	var k: Cd = z.k
	# the hidden stair to the listening room comes up out of the corridor's roof here, in a blind bay of its own
	Shell.block(z, Cd.rect2(-57.45, 168.15, -54.55, 169.7), 10.8, 14.8, OCHRE.merged({"foot": [], "frieze": {}}, true), {}, {"skip": [2], "behind": false, "solid": false, "brow": "", "gold": ""})
	Shell.block(z, Cd.rect2(-59.6, 169.4, -37.3, 191.8), F, 15.6, AMBER, {0: [Shell.gap(-(-56.0 + 48.45), 0.0, 2.3, 3.2, 0.5)]}, {"skip": [], "from": {0: 11.0, 1: 11.2, 2: 15.4}, "brow": "wh", "t": 0.8})
	Shell.block(z, Cd.rect2(-37.3, 169.4, -25.0, 191.8), F, 11.7, AMBER, {1: Shell.row(3, 5.2, 1.6, 1.0, 1.6, {"brow": "wh"})}, {"skip": [0, 2, 3], "behind": false, "gold": ""})
	Shell.block(z, Cd.rect2(-59.6, 191.8, -25.0, 215.6), F, 16.0, BLUE, {}, {"from": {0: 11.3}, "brow": "wh", "t": 0.8})
	# the council's dome is wound like a turban, green and black
	Shell.cupola(z, v2(-48.0, 181.0), 14.9, {"r": 8.7, "drum": 3.1, "n": 16, "dkey": "gz.dg", "line": ["savage", "wailing"], "line_h": 1.3, "ink": "ink.k", "eave": "cu.bk",
		"dome": ["onion", 8.9, 11.4], "rows": 30, "keys": ["gz.em", "gz.dg", "gz.gr", "gz.bk"], "gores": 24, "lobe": 0.16, "turn": 1.25, "fin": 3.0})
	# the Library's one hole, and the mirror that follows the sun for it
	for q: Array in Shell.eyes("divan"):
		var e := v2(q[0], q[2])
		var r := float(q[5]) * 0.5
		k.lathe_at("pt.wh", e, PackedVector2Array([v2(r + 0.7, 15.4), v2(r + 0.62, 16.5), v2(r + 0.72, 16.58), v2(r + 0.72, 16.74), v2(r, 16.76), v2(r, 15.4)]), 40)
		for s: float in [-1.0, 1.0]:
			k.tube("brass", PackedVector3Array([Vector3(e.x + s * 1.34, 16.7, e.y), Vector3(e.x + s * 1.34, 18.0, e.y)]), 0.045, 8)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3(e.x, 17.9, e.y)))
		k.lathe_z("mi", Vector3(0, 0, 0.0), 1.22, 0.05, 40)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		k.lathe_z("brass", Vector3(0, 0, 0.0), 1.30, 0.10, 40)
		k.pop()
		k.pop()


# ------------------------------------------------------------------ the Court of Cups and the two rooms by it
static func _cups(z: Node3D) -> void:
	var k: Cd = z.k
	var heads := [11.4, 11.9, 10.8, 14.1]
	var out := Cd.rect2(25.5, 169.5, 59.5, 195.5)
	var inn := Cd.rect2(27.0, 171.0, 58.0, 194.0)
	var nor := [v2(0, -1), v2(1, 0), v2(0, 1), v2(-1, 0)]
	for e in 4:
		var a := out[e]
		var b := out[(e + 1) % 4]
		var n: Vector2 = nor[e]
		var foot := F if e % 2 == 1 else (11.0 if e == 0 else 10.2)
		var st: Dictionary = ROSE.duplicate(true)
		st["lean"] = 0.0
		if e % 2 == 0:
			st["foot"] = []
			st["frieze"] = {}
		if float(heads[e]) - foot > 0.05:
			var ops: Array = Shell.row(4, 5.6, 2.4, 1.0, 1.6, {"brow": "wh"}) if e == 1 else []
			if e == 3:
				ops = [Shell.gap(192.6 - 182.5, 0.0, 2.5, 3.5)]      # (the white passage from the Wheel House)
			Shell.wall(z, a, b, (a + b) * 0.5 + n * 9.0, foot, float(heads[e]), st, ops, {"solid": e % 2 == 1, "ends": [false, false]})
		k.on_wall(a, b, (a + b) * 0.5 + n * 9.0, float(heads[e]))
		k.bx("cu.dg", -0.2 if e % 2 == 1 else 0.0, 0.0, -1.62, a.distance_to(b) + (0.2 if e % 2 == 1 else 0.0), 0.15, 0.24, 0.0, "")
		k.pop()
		if inn.is_empty():
			pass
	Shell.block(z, Cd.rect2(25.5, 195.5, 59.5, 215.6), F, 10.4, ROSE, {2: Shell.row(3, 4.2, 1.7, 1.0, 1.6, {"brow": "wh"}).map(func(q: Dictionary) -> Dictionary:
		q["x"] = float(q["x"]) + 7.8
		return q), 1: Shell.row(3, 4.6, 1.7, 1.0, 1.6, {"brow": "wh"})}, {"skip": [0], "brow": "wh", "hole": Cd.ring(20, 0.90, v2(50.2, 204.8))})
	_heliostat(z, k, v2(50.2, 204.8), 9.8)
	# the slit over the valets, of two kinds of glass (cd_cups_valets.gd): it runs due north, so that at noon the sun stands in it
	for q: Array in [[33.81, 33.988, "gl.two.b.o"], [34.012, 34.19, "gl.two.y.o"]]:
		k.quad(q[2], Vector3(q[0], 9.915, 196.6), Vector3(q[1], 9.915, 196.6), Vector3(q[1], 9.915, 213.0), Vector3(q[0], 9.915, 213.0), Vector3.UP)
	for x: float in [33.79, 34.0, 34.21]:
		k.bx("bron", x - 0.022, 9.78, 196.57, x + 0.022, 9.935, 213.03, 0.004, "b")
	for j in 21:
		k.bx("bron", 33.80, 9.78, 196.6 + 0.82 * j - 0.013, 34.20, 9.928, 196.6 + 0.82 * j + 0.013, 0.0, "bew")
	k.sol_box(33.75, 9.7, 196.55, 34.25, 9.93, 213.05)


## the eye over the eighteen chairs, and the mirror that looks after the sun for it: an oval of polished bronze in a fork, and the fork on a ring round the eye. It is turned so that whatever
## time of the day it is the light goes straight down
static func _heliostat(z: Node3D, k: Cd, c: Vector2, y: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))
	k.lathe("pt.wh", PackedVector2Array([v2(1.16, 0.0), v2(1.13, 0.05), v2(1.10, 0.52), v2(1.16, 0.57), v2(1.16, 0.66), v2(0.64, 0.70), v2(0.64, 0.60)]), 40)
	k.lathe("bron", PackedVector2Array([v2(0.93, 0.670), v2(0.93, 0.720), v2(0.915, 0.735), v2(0.885, 0.735), v2(0.87, 0.720), v2(0.87, 0.680)]), 48)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.655, 0)))
	k.plate("gl.frost.o", Cd.ring(32, 0.655), 0.0)
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(c.x, y, c.y), 1.14, 0.70)
	# the fork (it turns about the plumb line)
	var fork := Cd.new()
	fork.lathe("bron", PackedVector2Array([v2(0.955, 0.725), v2(0.955, 0.765), v2(0.940, 0.780), v2(0.860, 0.780), v2(0.845, 0.765), v2(0.845, 0.725)]), 48)
	for s: float in [-1.0, 1.0]:
		var arm := PackedVector3Array()
		for q: Array in [[0.90, 0.76], [0.99, 0.92], [1.03, 1.16], [0.96, 1.44], [0.87, 1.70], [0.83, 1.96]]:
			arm.append(Vector3(s * float(q[0]), q[1], 0.0))
		fork.tube("bron", arm, [0.046, 0.040, 0.034, 0.032, 0.034, 0.040], 10, true)
		for t: float in [-1.0, 1.0]:
			fork.tube("bron", PackedVector3Array([Vector3(s * 0.80, 0.77, t * 0.44), Vector3(s * 0.96, 1.02, t * 0.20), Vector3(s * 1.028, 1.16, 0.0)]), [0.020, 0.018, 0.016], 8, true)
		fork.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.83, 1.96, 0)))
		fork.lathe("bron", PackedVector2Array([v2(0.0, -0.075), v2(0.058, -0.070), v2(0.066, -0.050), v2(0.066, 0.050), v2(0.058, 0.070), v2(0.0, 0.075)]), 18)
		fork.pop()
	# a wheel with a worm to it, by which it is tilted
	fork.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.93, 1.96, 0)))
	fork.lathe("bron", PackedVector2Array([v2(0.150, -0.012), v2(0.165, -0.012), v2(0.165, 0.012), v2(0.150, 0.012), v2(0.150, -0.012)]), 28)
	for j in 6:
		var a := TAU * j / 6.0
		fork.tube("bron", PackedVector3Array([Vector3.ZERO, Vector3(cos(a) * 0.155, 0, sin(a) * 0.155)]), 0.008, 6)
	fork.pop()
	# and what it holds: fifteen plates in a frame, ribbed behind
	var eye := Cd.new()
	var oval := PackedVector2Array()
	for j in 48:
		oval.append(v2(cos(TAU * j / 48.0) * 0.76, sin(TAU * j / 48.0) * 1.38))
	for i in 5:
		for j in 3:
			var cell := Cd.rect2(-0.78 + 0.52 * j + 0.003, -1.40 + 0.56 * i + 0.003, -0.78 + 0.52 * (j + 1) - 0.003, -1.40 + 0.56 * (i + 1) - 0.003)
			for q: PackedVector2Array in Geometry2D.intersect_polygons(cell, oval):
				eye.plate("bron.m", q, 0.020, {"uo": v2(0.37 * i + 0.11 * j, 0.23 * j)})
	eye.plate("bron.d", Cd.scaled(oval, 1.0, Vector2.ZERO), 0.012)
	eye.plate("bron.d", oval, -0.004, {"back": true})
	var rim := PackedVector3Array()
	for q in oval:
		rim.append(Vector3(q.x, q.y, 0.006))
	rim.append(rim[0])
	eye.tube("bron", rim, 0.030, 8)
	for x: float in [-0.40, 0.0, 0.40]:
		var h := 1.38 * sqrt(1.0 - pow(x / 0.76, 2.0))
		eye.bx("bron.d", x - 0.018, -h, -0.052, x + 0.018, h, -0.004, 0.0, "s")
	for w: float in [-0.80, 0.0, 0.80]:
		var b := 0.76 * sqrt(1.0 - pow(w / 1.38, 2.0))
		eye.bx("bron.d", -b, w - 0.020, -0.066, b, w + 0.020, -0.004, 0.0, "s")
	var turn: Node3D = z.mover("EyeFork", fork, Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)), false)
	var tilt: Node3D = z.mover("EyeMirror", eye, Transform3D(Basis.IDENTITY, Vector3(c.x, y + 1.96, c.y)), false)
	var was := [Vector3.ZERO]
	var follow := func(_dt: float) -> void:
		var to := Vector3(0.0, 0.5, -0.866)
		if z.host != null and z.host.get("daylight") != null:
			var way: Vector3 = (z.global_transform.basis.inverse() * ((z.host.get("daylight") as Dictionary)["to"] as Vector3)).normalized() if z.is_inside_tree() else to
			if way.y > 0.03:
				to = way
			elif was[0] != Vector3.ZERO:
				return      # (by night it stands as the last light left it)
		if to.distance_to(was[0]) < 0.006:
			return
		was[0] = to
		var n := (to + Vector3.DOWN).normalized()
		var x := Vector3.UP.cross(n).normalized()
		turn.basis = Basis(x, Vector3.UP, x.cross(Vector3.UP))
		tilt.basis = Basis(x, n.cross(x), n)
	follow.call(0.0)
	z.tick(follow)


# ------------------------------------------------------------------ what it all stands on
## on the east it stands on the brink of the Chasm, eight metres high, and behind it are the kitchens: five hearths look out, the wash-house has its hatch, its windows
## and the door to the bridge
static func _over_the_chasm(z: Node3D, k: Cd, x: float) -> void:
	const FOOT := -4.4
	var y1 := F - 0.12
	var lean: float = TAKHT["lean"]
	Shell.wall(z, v2(x + 0.44, 95.5), v2(x + 0.44, 101.0), v2(x + 30.0, 160.0), -1.5, y1, TAKHT, [], {"ends": [false, false], "t": 1.2})
	var a := v2(x + (y1 - FOOT) * lean, 101.0)
	var b := v2(x + (y1 - FOOT) * lean, 230.4)
	var ops: Array = []
	var mid := (a.y + b.y) * 0.5
	for Z: float in Chasm.HEARTHS:
		ops.append({"x": mid - Z, "y": -1.7 - FOOT, "w": 3.0, "h": 4.3, "head": "persian", "n": 16, "orders": [[0.34, 0.12, "cal"], [0.10, 0.04, "gz.tq"], [0.16, -0.02, "cu.bk"]], "rev": "cu.bk", "deep": 2.0, "sill": "cal"})
	ops.append({"x": mid - 138.6, "y": -1.9 - FOOT, "w": 1.5, "h": 2.2, "head": "flat", "orders": [[0.16, 0.05, "cu.bk"]], "rev": "pt.wh", "deep": 2.2, "sill": "cal"})
	ops.append({"x": mid - 142.0, "y": -1.2 - FOOT, "w": 1.1, "h": 1.7, "head": "trap", "orders": [[0.16, 0.05, "cu.bk"]], "rev": "pt.wh", "deep": 2.2, "sill": "cal"})
	ops.append({"x": mid - 146.0, "y": -2.36 - FOOT, "w": 2.4, "h": 2.6, "head": "round", "n": 14, "orders": [[0.22, 0.08, "cal"], [0.08, 0.04, "gz.tq"]], "rev": "pt.wh", "deep": 2.2, "sill": "", "door": true})
	# and south of the bridge the household: the end of its passage, the servants' hall, the men's loft, each through two metres of the old wall
	for q: Array in [[165.6, 0.95, 1.3, 1.7], [174.2, 1.35, 1.2, 2.3], [180.5, 1.05, 2.1, 2.9], [186.8, 1.35, 1.2, 2.3], [195.2, 1.4, 1.2, 2.2], [202.7, 1.2, 1.9, 2.9], [210.2, 1.4, 1.2, 2.2]]:
		ops.append(_loophole(mid - float(q[0]), float(q[1]) - 2.5 - FOOT, q[2], q[3]))
	Shell.wall(z, a, b, v2(x + 30.0, 160.0), FOOT, y1, TAKHT, ops, {"ends": [false, false], "t": 1.2})
	k.on_wall(a, b, v2(x + 30.0, 160.0), FOOT)
	for j in 5:      # a grate of bronze as high as one's belt before each fire
		var s := b.y - float(Chasm.HEARTHS[j])
		k.crest("bron", PackedVector2Array([v2(s - 1.45, -1.0), v2(s + 1.45, -1.0)]), -1.7 - FOOT, 0.30, 1.0, {"kind": "leaf", "t": 0.03})
	k.pop()


## a window of the household below, as the terrace shows it: a deep hole with bars in it (cd_old.gd embrasure is its other side)
static func _loophole(at: float, y: float, w: float, h: float) -> Dictionary:
	return {"x": at, "y": y, "w": w + 0.06, "h": h + 0.06, "head": "flat", "orders": [[0.24, -0.05, "old.d"]], "rev": "old.d", "deep": 0.55, "sill": "old.d"}


static func _takht(z: Node3D) -> void:
	var k: Cd = z.k
	for s: float in [-1.0, 1.0]:
		var x := s * 62.35
		if s < 0.0:
			var ops: Array = []      # (on this side the linen cellar and the women's loft look out, a hand over the ground)
			for q: Array in [[174.17, 1.3, 0.92], [180.5, 1.3, 0.92], [186.83, 1.3, 0.92], [195.17, 1.3, 0.96], [202.7, 1.7, 0.98], [210.23, 1.3, 0.96]]:
				ops.append(_loophole(float(q[0]) - 162.95, 3.62 - 2.5 + 1.5, q[1], q[2]))
			ops.append(Shell.gap(165.6 - 162.95, 0.0, 2.6, 1.5, 1.0, "kit.w"))      # (under the ground: the steps down to the tunnel)
			Shell.wall(z, v2(x - 0.44, 95.5), v2(x - 0.44, 230.4), v2(x - 30.0, 160.0), -1.5, F - 0.12, TAKHT, ops, {"ends": [false, false], "t": 1.2})
		else:
			_over_the_chasm(z, k, x)
		k.on_wall(v2(x, 95.5), v2(x, 230.4), v2(x + s * 30.0, 160.0), F - 0.12)
		k.bx("cu.bk", 0.0, 0.0, -0.3, 134.9, 0.13, 0.22, 0.0, "nb")
		k.pop()
	Shell.wall(z, v2(-62.8, 230.4), v2(62.8, 230.4), v2(0, 260.0), -0.6, F - 0.12, TAKHT, [], {"ends": [false, false], "t": 0.6, "solid": false})
	# the strips of floor nobody else draws: a walk outside the Divan, the wells between the houses
	for q: Array in [[-62.35, 163.0, -59.4, 217.6], [59.3, 163.0, 62.35, 217.6], [-25.2, 169.3, -23.4, 217.6], [23.4, 169.3, 25.7, 217.6], [-59.6, 215.4, -23.4, 217.6], [23.4, 215.4, 59.6, 217.6], [-23.6, 216.2, -1.6, 217.6], [1.6, 216.2, 23.6, 217.6]]:
		k.flat("cu.gy", Cd.rect2(q[0], q[1], q[2], q[3]), F - 0.012)
		k.sol_floor(Cd.rect2(q[0], q[1], q[2], q[3]), F - 0.012, 0.5)
	for s: float in [-1.0, 1.0]:
		k.parapet("cu.cm", "ja.w", PackedVector3Array([Vector3(s * 62.15, F, 163.2 if s < 0.0 else 169.4), Vector3(s * 62.15, F, 217.4)]), 1.0, {"gold": "gilt", "bay": 1.9})
