extends RefCounted
## THE LONG PASSAGE (2026-12-24; painted 2026-12-27): a hundred and twenty metres between the guests' rooms and the Sultan's own, and the river Alph runs along both its walls from where it
## rises to where nobody sees it (cd_alph.gd). It takes a person in no hurry two minutes, and in that time it gets dark; where, nobody can say, though everybody has tried.
## It gets dark by lot: every tile on the foot of the walls and every brick of the floor is of one glaze, from ivory to black, and which one was drawn (shaders/cd_dusk.gdshader). In the
## vault, which is painted as a sky, stars of glass have been let in, and fewer of them as one goes, by lot again; and before the last of them there begin to be stars that are only gold.
## At the garden end is a window of alabaster; at the other somebody has left the door open on the Chasm, and the lamps there burn by day. Axes: the zone's own (0, 4.5, 165.5).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Alph := preload("res://citadel/cd_alph.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")
const Parts := preload("res://citadel/cd_parts.gd")
## the lime of the doorways: how far along, and the colour
const TONE := [[0.0, "c0b498"], [0.16, "a3a694"], [0.33, "82888c"], [0.50, "665a70"], [0.65, "4c3a54"], [0.80, "34263a"], [0.92, "221826"], [1.0, "171118"]]
## what a doorway is lined with has the colour of whatever lies behind it, as in the waiting wing's back corridor: nobody has to open one to know
const BEHIND := {"waiting.glass": "lw.#94743a", "waiting.back": "lw.#4c3531", "waiting.ledge": "lw.#443640", "decree.dock": "lw.#35506e", "decree.gongs": "lw.#5a4a2c", "feast.servery": "lw.#3c6550", "feast.balcony": "lw.#43201f",
	"divan.ante": "lw.#2e5443", "wheel.gold": "leafg.v", "cups.court": "lw.#94595a"}
const RIB := [[0.0, "5f2220"], [0.30, "5c2030"], [0.50, "432050"], [0.65, "35204e"], [0.80, "231430"], [1.0, "120b16"]]      # the ribs of the vault, and the walls at the ends
const Y := 4.2            # where the vault springs
const A := 2.4            # half its width
const ZC := 0.1           # its middle
const BASE := 0.12        # a foot of black stone, then tiles to
const TILE := 1.30        # here, a round one along the top of them, and from
const LIP := 1.42         # here on it is painted
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.70, 0.40)
## the hollows in the walls: how far along, and on which side (1 the north). Each has its vessel; past the middle they are lit
const HOLLOWS := {-58.96: 1.0, -54.88: -1.0, -46.72: 1.0, -42.64: -1.0, -38.56: 1.0, -34.48: 1.0, -26.32: 1.0, -22.24: -1.0, -16.9375: -1.0, -8.6875: 1.0, 4.5625: -1.0, 11.72: 1.0,
	16.9375: -1.0, 22.24: 1.0, 26.32: -1.0, 30.4: 1.0, 34.48: -1.0, 38.56: -1.0, 42.64: 1.0, 46.72: -1.0, 50.8: 1.0, 54.88: 1.0, 58.96: -1.0}
## the benches, and over the four in the middle part a Sultan each
const SEATS := {-50.8: -1.0, -26.32: -1.0, -22.24: 1.0, -12.8125: 1.0, -4.5625: 1.0, 4.5625: 1.0, 16.9375: 1.0, 26.32: 1.0, 34.48: 1.0, 46.72: 1.0, 54.88: -1.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func far(x: float) -> float:
	return clampf((x + 61.0) / 122.0, 0.0, 1.0)


static func _of(row: Array, x: float, f: float) -> String:
	var t := far(x)
	var c := Color(str(row[-1][1]))
	for i in row.size() - 1:
		if t <= float(row[i + 1][0]):
			c = Color(str(row[i][1])).lerp(Color(str(row[i + 1][1])), (t - float(row[i][0])) / (float(row[i + 1][0]) - float(row[i][0])))
			break
	return Color(c.r * f, c.g * f, c.b * f).to_html(false)


## the lime's colour at x, and `f` times as much of it
static func tone(x: float, f := 1.0) -> String:
	return "ta.#" + _of(TONE, x, f)


static func rib(x: float) -> String:
	return "fs.#" + _of(RIB, x, 1.0)


static func build(z: Node3D) -> void:
	var W: Array = []
	for j in 21:
		W.append(-61.0 + 40.8 * j / 20.0)
	var M: Array = [-2.5, 2.5]
	for j in 8:
		M.append(2.5 + 16.5 * (j + 1) / 8.0)
		M.append(-2.5 - 16.5 * (j + 1) / 8.0)
	M.sort()
	var E: Array = []
	for j in 21:
		E.append(20.2 + 40.8 * j / 20.0)
	_part(z, "spine.west", W, 0)
	_part(z, "spine.mid", M, 1)
	_part(z, "spine.east", E, 2)
	for j in 2:      # (under the arches between the parts the floor goes from wall to wall: their jambs do not stand on all of it)
		var x := -19.6 + 39.2 * j
		(z.k as Cd).flat("dusk.f%d" % (j + 1), Cd.rect2(x - 0.62, ZC - 2.4, x + 0.62, ZC + 2.4), -0.004, true)
	for x: float in [-47.4, -26.0, 0.0, 26.0, 47.4]:
		z.probe(Vector3(x, 3.3, ZC), Vector3(24.5, 6.9, 5.4), {"box": true, "interior": true, "off": Vector3(0, -1.2, 0)})
	z.bounce(Vector3(-40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.0, 3.2, ZC), Vector3(39.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-58.0, 0.05, 0.1), 90.0])


## the stuffs of a part: the same, but each throws back as much light as it does there
static func _stuffs(z: Node3D, which: int) -> Dictionary:
	var out := {}
	var share: float = [1.0, 0.62, 0.12][which]
	var gi := {"dusk.w": Color(0.34, 0.42, 0.36), "dusk.l": Color(0.20, 0.32, 0.36), "dusk.f": Color(0.34, 0.20, 0.15), "alph": Color(0.38, 0.36, 0.26), "alph.v": Color(0.26, 0.40, 0.46)}
	if which > 0:
		gi = {"dusk.w": Color(0.12, 0.24, 0.32), "dusk.l": Color(0.06, 0.12, 0.24), "dusk.f": Color(0.18, 0.09, 0.09), "alph": Color(0.26, 0.20, 0.16), "alph.v": Color(0.16, 0.14, 0.26)}
	for key: String in gi:
		var c: Color = gi[key]
		out[key] = z.mats.call("like", key + str(which) if not "." in key or key.begins_with("dusk") else key + "." + str(which), key, {"gi": Color(c.r * share, c.g * share, c.b * share)})
	return out


static func _part(z: Node3D, rid: String, xs: Array, which: int) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, rid)
	var P: PackedVector2Array = r["poly"]
	var S := _stuffs(z, which)
	var x0: float = xs[0]
	var x1: float = xs[-1]
	# every door in the lime of its own place, a hand deep, with a border of glazed tile laid into it
	var at := {}
	for l: Dictionary in r["links"]:
		var x := clampf((l["p"] as Vector2).x, x0, x1)
		at[str(l["to"])] = {"head": "persian", "orders": [[0.198, 0.05, tone(x, 0.62)]], "rev": BEHIND.get(str(l["to"]), tone(x, 0.86)), "sill": tone(x, 0.62)}
	if at.has("divan.lattice"):      # (one that is not there)
		at["divan.lattice"] = {"head": "flat", "orders": [], "rev": tone(-56.0, 0.9), "deep": 0.42, "sill": tone(-56.0, 0.62)}
	if at.has("chasm.hill"):
		(at["chasm.hill"] as Dictionary).merge({"h": 3.6, "head": "persian", "deep": 0.68}, true)
	var st := {"door": {}, "at": at}
	var bord: String = ["bo.turq", "bo.blue", "bo.plum"][which]
	# the floor; it goes on a little way under the walls, for the doors stand back in them
	k.sol_floor(P, 0.0)
	k.flat(S["dusk.f"], Cd.rect2(x0, P[0].y - 0.07, x1, P[2].y + 0.07), 0.0, true)
	var hollow: Array = []      # (where something may stand in the wall: [x, side])
	for e: int in [0, 2]:
		var s := 1.0 if e == 0 else -1.0
		var fr := Cd.wall_frame(P[e], P[(e + 1) % 4], r["c"], 0.0)
		var L := P[e].distance_to(P[(e + 1) % 4])
		var ops: Array = Rooms.doors(r, P[e], P[(e + 1) % 4], st)
		var way: float = fr.basis.x.x
		var from := fr.origin.x
		var gaps: Array = []
		for op: Dictionary in ops:
			var h := Cd.hole(op)
			var lo := INF
			var hi := -INF
			for p in h:
				if p.y < 0.3:
					lo = minf(lo, p.x)
					hi = maxf(hi, p.x)
			gaps.append(v2(lo, hi))
			if str(op["link"]["kind"]) == "secret":
				op["bands"] = [[0.0, BASE, "noir", 0.022], [BASE, TILE, S["dusk.w"]], [TILE, LIP, S["dusk.l"], 0.020], [LIP, Y, S["alph"]]]
		for x: float in HOLLOWS:
			if float(HOLLOWS[x]) == s and x > x0 and x < x1:
				ops.append({"s": (x - from) * way, "y": 1.52, "w": 0.62, "h": 1.20, "head": "persian", "orders": [[0.028, -0.014, "leafg.t"], [0.050, 0.012, "gz.#1f3f63"]], "rev": "leafg.t", "deep": 0.35, "fill": "leafg.t", "fill_d": 0.34, "sill": tone(x, 0.70), "blind": true})
				hollow.append([x, s])
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
		k.push(fr)
		var a := minf((x0 - from) * way, (x1 - from) * way)
		var b := maxf((x0 - from) * way, (x1 - from) * way)
		k.skin("noir", a, b, 0.0, BASE, holes, 0.022)
		k.skin(S["dusk.w"], a, b, BASE, TILE, holes)
		k.skin(S["dusk.l"], a, b, TILE, LIP, holes, 0.020)
		k.skin(S["alph"], a, b, LIP, Y, holes)
		Alph.paint(k, "alph.fig", from, way, x0, x1, holes)
		for q: Array in [[0.0, BASE, "noir", 0.022], [TILE, LIP, S["dusk.l"], 0.020]]:      # (what stands out has a face above and below, and an end at every door)
			var runs: Array = [v2(a, b)]
			for g: Vector2 in gaps:
				var rest: Array = []
				for c: Vector2 in runs:
					if g.x > c.x:
						rest.append(v2(c.x, minf(c.y, g.x)))
					if g.y < c.y:
						rest.append(v2(maxf(c.x, g.y), c.y))
				runs = rest.filter(func(c: Vector2) -> bool: return c.y - c.x > 0.001)
			for c: Vector2 in runs:
				var lo: float = q[0]
				var hi: float = q[1]
				var d: float = q[3]
				k.quad(q[2], Vector3(c.x, hi, d), Vector3(c.y, hi, d), Vector3(c.y, hi, -0.004), Vector3(c.x, hi, -0.004), Vector3.UP)
				if lo > 0.0:
					k.quad(q[2], Vector3(c.x, lo, d), Vector3(c.y, lo, d), Vector3(c.y, lo, -0.004), Vector3(c.x, lo, -0.004), Vector3.DOWN)
				k.quad(q[2], Vector3(c.x, lo, d), Vector3(c.x, hi, d), Vector3(c.x, hi, -0.004), Vector3(c.x, lo, -0.004), Vector3.LEFT)
				k.quad(q[2], Vector3(c.y, lo, d), Vector3(c.y, hi, d), Vector3(c.y, hi, -0.004), Vector3(c.y, lo, -0.004), Vector3.RIGHT)
		for op: Dictionary in ops:
			k.opening(op)
			if not op.has("blind") and str(op["link"]["kind"]) != "secret":
				Rooms.border(k, op, bord, 0.022, 0.176, -0.047, 0.0)
		var open := ops.filter(func(o: Dictionary) -> bool: return not o.has("blind"))
		k.walls_solid(L, 0.0, 6.0, open, 0.5)
		k.pop()
		Rooms._shade(z, L, 6.5, fr, open)
	# the ends go up into the vault
	var line := Cd._vault_line("persian", A, Y, 8)
	for e: int in [1, 3]:
		var ops := Rooms.doors(r, P[e], P[(e + 1) % 4], st)
		var x := P[1].x if e == 1 else P[0].x
		if e == 3 and which == 0:
			ops.append({"s": 2.4, "y": 1.52, "w": 2.7, "h": 4.0, "head": "persian", "orders": [[0.03, -0.015, "leafg.t"], [0.22, 0.10, tone(x, 0.80)]], "rev": tone(x), "deep": 0.42, "fill": "gl.sheet", "fill_d": 0.30, "sill": tone(x, 0.8), "window": true, "lamp": [Color(1.0, 0.93, 0.82), 0.80, 26.0, 0.8]})
		var fr := Cd.wall_frame(P[e], P[(e + 1) % 4], r["c"], 0.0)
		k.push(fr)
		var out := PackedVector2Array([v2(0, LIP)])
		for p in line:
			out.append(v2(p.x + A, p.y))
		out.append(v2(A * 2.0, LIP))
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
			k.opening(op)
			if op.has("lamp"):
				Rooms._window(z, fr, op)
			else:
				Rooms.border(k, op, bord, 0.022, 0.176, -0.047, 0.0)
		k.skin("noir", 0.0, A * 2.0, 0.0, BASE, holes)
		k.skin(S["dusk.w"], 0.0, A * 2.0, BASE, TILE, holes)
		k.skin(S["dusk.l"], 0.0, A * 2.0, TILE, LIP, holes)
		_lunette(k, rib(x), out, holes)
		k.walls_solid(A * 2.0, 0.0, 6.5, ops, 0.5)
		k.pop()
		Rooms._shade(z, A * 2.0, 6.5, fr, ops)
	Rooms.shade_top(z, P, Y + Cd.rise_of("persian", A * 2.0) + 0.5)
	# the vault, and its ribs, which stand on corbels, so that nothing cuts through the picture
	var ribs: Array = []
	for j in xs.size():
		if (j % 2 == 0) if which != 1 else (float(xs[j]) < 0.0 and j % 2 == 0 or float(xs[j]) > 0.0 and j % 2 == 1):
			ribs.append(xs[j])
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, ZC)))      # (local z runs east, local x north to the plus)
	k.barrel(S["alph.v"], "persian", A, Y, x0, x1)
	for x: float in ribs:
		_rib(k, line, clampf(x, x0 + 0.17, x1 - 0.17))
	k.pop()
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5 + which
	for j in ribs.size() - 1:
		var m := (float(ribs[j]) + float(ribs[j + 1])) * 0.5
		var n := _stars(k, line, m, float(ribs[j + 1]) - float(ribs[j]), rnd)
		if n > 0.03:
			z.area(Vector3(m, 6.05, ZC), Vector3(0, -1, 0), 1.7, 1.7, Color(1.0, 0.95, 0.87), n * lerpf(1.25, 2.6, minf(1.0, far(m) * 2.0)), 10.0, {"role": "day", "gi": 1.6, "fog": 0.5, "spec": 0.4})
	# in the hollows a vessel of alabaster each: past the middle they are lit
	hollow.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	for q: Array in hollow:
		var m: float = q[0]
		var s: float = q[1]
		var on := m > 6.0
		var p := Vector3(m, 1.52, ZC - s * (A + 0.17))
		k.put(_urn(k, on), Transform3D(Basis.IDENTITY, p))
		if on:
			# (the vessel stands back in the wall: what it lights is the picture across from it, and a little of its own hollow)
			z.spot(p + Vector3(0, 0.42, s * 0.20), p + Vector3(0, 1.05, s * 5.0), WARM, 5.2 if m < 24.0 else 3.4, 9.0, 52.0, {"gi": 1.6, "fog": 0.4, "att": 0.9, "edge": 0.8, "spec": 0.25})
			z.omni(p + Vector3(0, 0.55, s * 0.34), WARM, 0.42, 3.4, {"gi": 1.0, "flick": 0.25, "spec": 0.2})
		else:
			z.omni(p + Vector3(0, 0.62, s * 0.46), WARM, 0.75, 6.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4})
	_sitting(z, k, x0, x1)
	if which == 0:
		z.thing({"id": "spine.window", "p": Vector3(-60.4, 2.0, ZC), "kind": "look", "reach": 3.2})
		z.thing({"id": "spine.river", "p": Vector3(-59.0, 2.0, ZC + A - 0.1), "kind": "look", "reach": 2.6})
		z.thing({"id": "spine.tiles", "p": Vector3(-57.0, 0.81, ZC + A - 0.02), "kind": "look", "reach": 2.2})
		z.thing({"id": "spine.town", "p": Vector3(-27.5, 2.3, ZC + A - 0.1), "kind": "look", "reach": 2.6})
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-26.40, 0.0, ZC + A)))      # (under the piece of lime that is off)
		preload("res://citadel/cd_traces.gd").mason(k, 2.70)
		k.pop()
		z.thing({"id": "spine.mason", "p": Vector3(-26.92, 0.34, ZC + A - 0.62), "kind": "look", "reach": 2.2})
	if which == 1:
		z.thing({"id": "spine.crossing", "p": Vector3(0.0, 0.4, ZC), "kind": "look"})
		z.thing({"id": "spine.woman", "p": Vector3(13.15, 2.3, ZC + A - 0.1), "kind": "look", "reach": 2.6})
		var last: Array = []
		for q: Array in hollow:
			if float(q[0]) <= 6.0 and (last.is_empty() or float(q[0]) > float(last[0])):
				last = q
		var u := Vector3(last[0], 1.52, ZC - float(last[1]) * (A + 0.17))
		k.tube("wick", PackedVector3Array([u + Vector3(-0.020, 0.488, 0.0), u + Vector3(0.030, 0.500, 0.012), u + Vector3(0.072, 0.532, 0.018), u + Vector3(0.096, 0.549, 0.020), u + Vector3(0.106, 0.520, 0.021), u + Vector3(0.108, 0.470, 0.022)]), 0.0052, 6, true)
		z.thing({"id": "spine.urn", "p": u + Vector3(0.0, 0.42, float(last[1]) * 0.12), "kind": "look"})
	if which == 2:
		z.thing({"id": "spine.dark", "p": Vector3(40.4, 1.6, ZC - 2.0), "kind": "look"})
		z.thing({"id": "spine.sea", "p": Vector3(56.6, 2.3, ZC + A - 0.1), "kind": "look", "reach": 2.6})


## somewhere to sit now and then; and in the middle part under a Sultan: four of them, and each has been hung a little further into the dark than the last
static func _sitting(z: Node3D, k: Cd, x0: float, x1: float) -> void:
	var P: Array = ["po.pensive", "po.poet", "po.sitar", "po.staff"]
	var q := 0
	for m: float in SEATS:
		var mid := absf(m) < 19.0
		if m > x0 and m < x1:
			var s: float = SEATS[m]
			k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(m, 0.0, ZC - s * A)))
			k.put(_bench(k, 0 if far(m) < 0.30 else (1 if far(m) < 0.66 else 2)), Transform3D(Basis.IDENTITY, Vector3.ZERO))
			k.sol_box(-0.78, 0.0, 0.0, 0.78, 0.46, 0.42)
			if mid:
				var l := Cd.moved(Cd.outline("flat", 0.94, 1.41, 2), v2(0.0, 1.56))
				k.plate(z.mats.call("pic", P[q], 0.94, 1.41), l, 0.030, {"pic": true})
				k.mould("wal", l, Cd.prof_flat(0.0, 0.075, 0.062, 0.012), false)
				k.mould("gilt", l, Cd.prof_flat(-0.004, 0.012, 0.042, 0.002), false)
				if q == 2:
					z.thing({"id": "spine.sultans", "p": Vector3(m, 2.2, ZC - s * (A - 0.3)), "kind": "look"})
			k.pop()
		if mid:
			q += 1


## a bench for two who do not know one another: walnut, its legs turned, an apron sawn to a row of arches; and over the seat a strip of weaving, which has gone thin where one sits. `d`: how
## far into the dark it stands (0-2)
static func _bench(k: Cd, d: int) -> String:
	var nm := "spinebench_%d" % d
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	const W := 0.76
	const H := 0.450
	for x: float in [-W + 0.07, 0.0, W - 0.07]:
		for z_: float in [0.055, 0.360]:
			Joiner.post(p, "wal", Vector3(x, 0, z_), H - 0.045, 0.031, "vase", 12)
		Joiner.rung(p, "wal", Vector3(x, 0.115, 0.055), Vector3(x, 0.115, 0.360), 0.0115)
	Joiner.rung(p, "wal", Vector3(-W + 0.07, 0.115, 0.208), Vector3(W - 0.07, 0.115, 0.208), 0.0130)
	Joiner.board(p, "wal", -W, H - 0.045, 0.0, W, H, 0.208, 0.004)
	Joiner.board(p, "wal", -W, H - 0.045, 0.210, W, H, 0.420, 0.006)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.372)))
	Joiner.cut(p, "wal", Joiner.apron(2.0 * W - 0.10, H - 0.045, 0.034, 0.066, 7), -0.009, 0.009, Vector3.RIGHT)
	p.pop()
	for x: float in [-W + 0.012, W - 0.012]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0.208)))
		Joiner.cut(p, "wal", Joiner.apron(0.36, H - 0.045, 0.034, 0.050, 2), -0.008, 0.008, Vector3.RIGHT)
		p.pop()
	const DROP := 0.20
	const R := 0.022
	var flat_ := W - 0.004
	var arc := R * PI * 0.5
	var L := 2.0 * (flat_ + arc + DROP)
	Parts.cloth(p, str(["kl.awayo", "kl.sadu", "kl.cold"][d]), L, 0.345, 72, 8, func(u: float, v: float) -> Vector3:
		var s := (u - 0.5) * L
		var a := absf(s) - flat_
		var e := signf(s)
		var zz := 0.040 + 0.345 * v + 0.004 * sin(s * 5.0 + d)
		if a <= 0.0:      # (two hollows: here people have sat)
			var sat := exp(-pow((absf(s) - 0.36) / 0.17, 2.0)) * sin(PI * clampf(v * 1.1, 0.0, 1.0))
			return Vector3(s, H + 0.0090 - 0.0065 * sat + 0.0016 * sin(s * 31.0 + v * 4.0), zz)
		if a < arc:
			var t := a / R
			return Vector3(e * (flat_ + sin(t) * R), H + 0.0085 - R + cos(t) * R, zz)
		var h := a - arc
		return Vector3(e * (flat_ + R + 0.003 * sin(v * 9.0 + d + e) * h / DROP), H + 0.0085 - R - h, zz), true, true)
	var thread: String = ["wo.#6e4a35", "wo.#4c3a33", "wo.#2c3c46"][d]
	for e: float in [-1.0, 1.0]:      # and at either end what was left on the loom, tied off in tufts
		for i in 17:
			var zz := 0.048 + 0.0205 * i + 0.004 * sin(e * (flat_ + arc + DROP) * 5.0 + d)
			var top := Vector3(e * (flat_ + R), H + 0.0085 - R - DROP + 0.004, zz)
			p.tube(thread, PackedVector3Array([top, top + Vector3(e * 0.002, -0.014, 0.0), top + Vector3(e * (0.002 + 0.003 * sin(i * 2.3)), -0.044 - 0.006 * absf(sin(i * 5.1)), 0.004 * sin(i * 3.7))]), [0.0034, 0.0048, 0.0060], 6, true)
	return nm


## a wall with a vault's outline and openings in it
static func _lunette(k: Cd, key: String, out: PackedVector2Array, holes: Array) -> void:
	for q: PackedVector2Array in Rooms.cut(out, holes):
		k.plate(key, q, 0.0)


static func _rib(k: Cd, line: PackedVector2Array, x: float) -> void:
	var pts := PackedVector3Array()
	var nr := PackedVector3Array()
	for i in line.size():
		pts.append(Vector3(line[i].x, line[i].y, x))
		nr.append(Cd.on_vault(line, line[i].x)[1])
	k.strap(rib(x), pts, nr, 0.34, 0.12)
	var nm := _corbel(k, 0 if far(x) < 0.36 else (1 if far(x) < 0.66 else 2))
	for s: float in [-1.0, 1.0]:
		k.put(nm, Transform3D(Basis.IDENTITY, Vector3(s * A, Y, x)))


## what a rib stands on: four rows of cells, one over the other, that come out of a point in the wall
static func _corbel(k: Cd, j: int) -> String:
	var nm := "spine_corbel_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rows: Array = [["gz.#2c7f8b", "lw.#d6c6aa"], ["gz.#23467e", "lw.#8f7a80"], ["gz.#2c1838", "gz.#14121e"]][j]
	p.honey([rows[0], rows[1], rows[0], rows[1]], ["lw.#d6c6aa", "leafg.t", "leafg.t"][j], Cd.ring(10, 0.034), -0.62, 4, 0.05, 0.150, 0.036, {"closed": true, "outs": PackedFloat32Array([-0.028, -0.034, -0.036, -0.040])})
	p.lathe(rows[0], PackedVector2Array([v2(0.0, -0.70), v2(0.014, -0.690), v2(0.020, -0.670), v2(0.012, -0.648), v2(0.034, -0.618)]), 14)
	p.lathe(rows[1], PackedVector2Array([v2(0.168, -0.022), v2(0.182, -0.014), v2(0.182, 0.012), v2(0.0, 0.012)]), 20)
	p.settle()
	return nm


## stars of glass let into the vault over a stretch: one in the middle, eight round it, and small ones beyond. Each is there or not, by lot, and the lots grow worse as one goes.
## How many there are, as a share of a full one
static func _stars(k: Cd, line: PackedVector2Array, x: float, wide: float, r: RandomNumberGenerator) -> float:
	var t := far(x)
	var odds := 1.0 - smoothstep(0.10, 0.66, t)
	var got := 0.0
	var all := 0.0
	if r.randf() < odds:      # (the vault has a crease along its crown: the great one hangs level under it)
		k.put(_star(k, "gl.honey"), Transform3D(Basis(Vector3.RIGHT, Vector3.BACK * -1.0, Vector3.DOWN) * Basis.IDENTITY.scaled(Vector3(0.44, 0.44, 1.0)), Vector3(x, float(Cd.on_vault(line, 0.235)[0]) - 0.012, ZC)))
		got += 0.19
	all += 0.19
	var set_: Array = []
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		set_.append([cos(a) * 0.74, sin(a) * 0.74, 0.215])
	for j in 16:
		var a := TAU * j / 16.0
		set_.append([cos(a) * 1.30, sin(a) * 1.30, 0.125])
	for q: Array in set_:
		var s: float = q[2]
		all += s * s
		if r.randf() > odds or absf(float(q[0])) > wide * 0.5 - 0.30:
			continue
		got += s * s
		var hue := r.randf()
		var g: String = "gl.frost" if hue < 0.55 else ("gl.honey" if hue < 0.78 else "gl.alab")
		var on := Cd.on_vault(line, float(q[1]))
		var n := Basis(Vector3.UP, PI * 0.5) * (on[1] as Vector3)
		var e := Vector3.RIGHT
		k.put(_star(k, g), Transform3D(Basis(e * s, n.cross(e) * s, n), Vector3(x + float(q[0]), float(on[0]), ZC - float(q[1])) + n * 0.004))
	return got / all


static func _star(k: Cd, glass: String) -> String:
	var nm := "spine_star_" + glass.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var l := Cd.moved(Cd.outline("star", 1.0, 1.0, 2), v2(0.0, -0.5))
	p.plate(glass, l, 0.004)
	p.mould("lw.#d8c7a6", l, Cd.prof_flat(-0.010, 0.115, 0.020, 0.006), true)
	return nm


static func _urn(k: Cd, on: bool) -> String:
	var nm := "spine_urn_%d" % int(on)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var glass := "sy.#ffb469" if on else "ln.#ffc383"
	p.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.085, 0.018), v2(0.05, 0.030)]), 24)
	p.lathe(glass, PackedVector2Array([v2(0.048, 0.028), v2(0.110, 0.115), v2(0.150, 0.240), v2(0.146, 0.360), v2(0.105, 0.455), v2(0.080, 0.500), v2(0.094, 0.545)]), 28)
	p.lathe("cal", PackedVector2Array([v2(0.094, 0.545), v2(0.088, 0.548), v2(0.074, 0.505), v2(0.0, 0.47)]), 28)
	return nm
