extends RefCounted
## THE WAITING (2026-12-24, drawn again on the 25th under PLAN.md 2a): the west wing. Four rooms, each better than the last, along a loggia over the first
## garden. One spends the longest time in them, so they are the best rooms in the house, and each of them has its own way of saying how long.
## The loggia: a ball of brass in the crown of an arch, and on the wall across from it the lines its shadow comes by. The Felt Room: the tent the Sultan's
## family came in, with the palace built round it; its fire has not gone out since. The Tile Room: a rill, and stars. The Painted Cabinet: the visitors'
## cards. The Glass Room: cream plaster, and the afternoon going over it in colours. Behind them a plain corridor with a red line, from which it is all worked.
## Axes: the zone's own (-41, 4.5, 136): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const WARM := Color(1.0, 0.78, 0.52)
const DAY := Color(1.0, 0.97, 0.90)
const BUFF := "ta.#a98c62"      # the loggia's plaster: the colour of the hills behind the town, so that what the sun writes on it can be read


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_loggia(z)
	_felt(z)
	_tile(z)
	_cabinet(z)
	_glass(z)
	_behind(z)
	_ledge(z)
	# one volume for the guests' rooms, one for what is behind them
	z.bounce(Vector3(-11.0, 4.2, 0.3), Vector3(21.2, 9.6, 53.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(10.0, 5.9, 0.4), Vector3(22.0, 13.0, 53.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-19.4, 0.05, -22.0), 180.0])
	z.set_meta("airs", [{"box": AABB(Vector3(-23.0, -1.0, -26.0), Vector3(5.4, 8.0, 52.4)), "out": true, "exp": 1.0, "fog": 0.4}])      # (one is as good as out of doors there)


# ------------------------------------------------------------------ the loggia
static func _loggia(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.loggia")
	Rooms.floor_(z, r, {"key": "trav.f", "border": [[0.26, "basp"], [0.03, "brass"]]})
	# (the Glass Room's two windows, as one sees them from here: dark, with a lamp behind them at night)
	var pane := {"w": 1.7, "h": 3.4, "y": 0.75, "head": "persian", "n": 10, "orders": [[0.14, -0.03, "trav"], [0.05, 0.05, "wal"]], "rev": "trav", "deep": 0.58, "fill_d": 0.56, "pic": true, "sill": "trav"}
	Rooms.walls(z, r, {"bands": [[0.0, 0.14, "basp"], [0.14, 1.5, "haft"], [1.5, 1.6, "trav", 0.03], [1.6, 4.7, BUFF], [4.7, 5.35, "ink.s"], [5.35, 99.0, BUFF]],
		"frieze": {"ids": ["rills", "air", "incense"], "y": 4.72, "h": 0.60, "key": "ink.s"},
		"door": {"g": {"orders": [[0.30, -0.05, "trav"], [0.05, 0.06, "gz.tq"]], "rev": "trav"}}},
		{"only": [0, 1, 2], "h": 6.0, "more": {1: [pane.merged({"x": 24.5, "fill": "gl.flame.o"}), pane.merged({"x": 18.7, "fill": "gl.river.o"})]}})
	open_side(k)
	Rooms.ceiling(z, r, r["poly"], 6.0, {"k": "beams", "beam": "wal", "bracket": "wal", "gold": "gilt.2", "gap": 1.14, "w": 0.16, "h": 0.22, "board": "gceil"})
	_dial(k)
	_umbra(z)
	for j in 5:
		Sets.hung(z, r, "glass", 0.0, -20.9 + 10.28 * j, 6.0, 2.1, 1.2, 7.5, {"glow": "g.oil", "key": "brass"})
	# one sits against the wall, or opposite the dial with the garden behind one
	for zz: float in [-13.4, -10.6, -6.6, 15.4]:
		Sets.put(z, r, Garden.bench(k, 1.9, "wal"), 1.22, zz - 0.3, 90.0)
	for zz: float in [5.5, 8.9, 12.3]:
		Sets.put(z, r, Garden.bench(k, 1.9, "wal"), -1.02, zz - 0.3, 90.0)
	for j in 8:
		Sets.pot(z, r, "cypress", -1.02, [-23.6, -20.1, -13.3, -6.5, -2.4, 2.6, 17.2, 24.2][j] - 0.3, 0.66, "gz.bl", "gz.nv", 0.15)
	z.area(Vector3(-20.6, 2.9, 0.3), Vector3(1, -0.12, 0), 50.0, 4.0, DAY, 0.16, 14.0, {"role": "day", "gi": 0.8, "fog": 0.2, "spec": 0.3})
	z.probe(Vector3(-19.4, 3.0, 0.3), Vector3(3.6, 6.6, 52.0), {"interior": false, "box": true})
	z.sh.flat("shade", Cd.rect2(-21.4, -25.8, -17.4, 26.4), 6.6, true)
	z.thing({"id": "waiting.dial", "p": Vector3(-17.9, 2.4, 9.6), "kind": "read", "reach": 3.0})
	z.thing({"id": "waiting.columns", "p": Vector3(-20.9, 1.6, -4.9), "kind": "look"})


## its garden side (cd_z_shells.gd draws this again for those who look from the garden): sixteen ropes of one pale stone, turned alternately left and right
static func open_side(k: Cd) -> void:
	var n := 15
	var zs: Array = []
	var x := BALL.x
	for j in n + 1:
		zs.append(-25.4 + 51.4 * j / n)
	for j in n + 1:
		var zz := clampf(zs[j], -25.2, 25.8)
		k.put(k.column("twist", 3.55, 0.165, {"key": "trav", "gold": "trav", "name": "log_twist" + ["", "_l"][j % 2], "base": "trav", "bell": "trav", "cap": 0.62, "way": [1.0, -1.0][j % 2]}), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, zz)))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))      # (the arcade's x runs to the north)
	var xs: Array = []
	for j in n + 1:
		xs.append(-float(zs[n - j]))
	Sets.arcade(k, xs, 3.55, 6.05, {"t": 0.42, "key": "lime", "edge": "trav", "rev": "gn.cm", "gap": 0.40})
	k.pop()
	for j in n:      # and between them a rail, but where the stair comes up from the garden
		if j != 7:
			k.parapet("trav", "ja.c", PackedVector3Array([Vector3(x, 0, clampf(zs[j], -25.2, 25.8) + 0.2), Vector3(x, 0, clampf(zs[j + 1], -25.2, 25.8) - 0.2)]), 0.92, {"gold": "trav", "bay": 1.6})
	k.tube("iron", PackedVector3Array([BALL, Vector3(BALL.x, 5.1, BALL.z)]), 0.008, 6)
	k.ball("brass", BALL, 0.115, 24)


## THE DIAL. The wall tells how long one has been here. The ball hangs in the crown of an arch; on the wall across from it, in thin brass let into the lime, lie
## the places its shadow comes by in an afternoon: a line for every hour, beaded with one bead for each since noon, and across them the days: the longest
## below, the shortest above, and the straight one in the middle for the day this story begins. All of it is reckoned, none of it is drawn by hand
const LAT := -59.47
const BALL := Vector3(-21.0, 4.55, 7.15)
const WALL := -17.8
const LOW := 1.70
static func shadow(h: float, dec: float) -> Vector2:      # where it falls at h o'clock when the sun's declination is dec: (z, height); INF when it falls nowhere
	var H := deg_to_rad(15.0 * (h - 12.0))
	var f := deg_to_rad(LAT)
	var d := deg_to_rad(dec)
	var e := -cos(d) * sin(H)
	var n := cos(f) * sin(d) - sin(f) * cos(d) * cos(H)
	var u := sin(f) * sin(d) + cos(f) * cos(d) * cos(H)
	if u < 0.004 or e > -0.12:
		return Vector2.INF
	var t := (BALL.x - WALL) / e
	return Vector2(BALL.z + t * n, BALL.y - t * u)


static func _dial(k: Cd) -> void:
	k.on_wall(v2(WALL, -25.4), v2(WALL, 26.0), v2(-19.4, 0.3), 0.0)      # (x runs south from -25.4)
	var line := func(pts: PackedVector2Array, w: float, key: String) -> void:
		if pts.size() < 2:
			return
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for j in pts.size():
			var d := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized()
			var o := Vector2(-d.y, d.x) * w * 0.5
			a.append(Vector3(pts[j].x - o.x, pts[j].y - o.y, 0.005))
			b.append(Vector3(pts[j].x + o.x, pts[j].y + o.y, 0.005))
		k.rule(key, a, b, 1.0)
	var inside := func(q: Vector2) -> bool: return q != Vector2.INF and q.y >= LOW and q.y < BALL.y + 0.01 and q.x < 16.4 and q.x > 2.0
	var run := func(n: int, at: Callable, w: float, key: String) -> Array:      # a curve, cut off where the wall's tiles begin
		var pts := PackedVector2Array()
		for j in n + 1:
			var q: Vector2 = at.call(float(j) / n)
			if inside.call(q):
				pts.append(q + Vector2(25.4, 0.0))
			elif pts.size() > 1:
				break
			else:
				pts.clear()
		line.call(pts, w, key)
		return [pts]
	for j in 7:      # the days
		var dec: float = [-23.44, -20.2, -11.5, 0.0, 11.5, 20.2, 23.44][j]
		run.call(110, func(t: float) -> Vector2: return shadow(lerpf(13.2, 21.4, t), dec), 0.018 if j in [0, 3, 6] else 0.007, "brass" if j in [0, 3, 6] else "basp")
	for j in 29:      # the hours, and their quarters
		var h := 13.75 + 0.25 * j
		var whole := j % 4 == 1
		var got: Array = run.call(60, func(t: float) -> Vector2: return shadow(h, lerpf(23.44, -23.44, t)), 0.020 if whole else 0.0055, "basp")
		var pts: PackedVector2Array = got[0]
		if whole and pts.size() > 3:
			var e := pts[-1]
			var d := (pts[-1] - pts[-3]).normalized()
			for q in roundi(h) - 12:      # (the figures: beads)
				k.lathe_z("brass", Vector3(e.x - d.x * (0.12 + 0.105 * q), e.y - d.y * (0.12 + 0.105 * q), 0.0), 0.036, 0.012, 14)
	k.lathe_z("brass", Vector3(BALL.z + 25.4, BALL.y, 0.0), 0.045, 0.012, 20)      # (where the shadow would be if the sun stood in the garden)
	k.pop()


## and the shadow itself, laid where the sky's own sun throws it (the engine's shadow map is too coarse for a thing a hand wide)
static func _umbra(z: Node3D) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_umbra.gdshader")
	var mi := MeshInstance3D.new()
	mi.name = "Umbra"
	mi.mesh = quad
	mi.material_override = m
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.visible = false
	z.add_child(mi)
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		var light: Dictionary = z.host.daylight
		var s: Vector3 = (z.transform.basis.inverse() * (light["to"] as Vector3)).normalized()
		mi.visible = s.x < -0.10 and s.y > 0.006
		if not mi.visible:
			return
		var t := (BALL.x - WALL) / s.x
		var p := BALL - s * t
		mi.visible = p.y > LOW and p.z < 25.0
		var rim := t * 0.0047      # (half as wide as the sun looks from there)
		var R := 0.115 + rim
		var e := v2(-s.z, -s.y)      # (the way the shadow is drawn out: along the wall, and down it)
		var d := e.normalized() if e.length() > 0.001 else v2(1, 0)
		mi.transform = Transform3D(Basis(Vector3(0, d.y, d.x) * R / absf(s.x), Vector3(0, d.x, -d.y) * R, Vector3(-1, 0, 0)), Vector3(WALL - 0.009, p.y, p.z))
		m.set_shader_parameter("soft", rim / R)
		m.set_shader_parameter("dark", clampf((light["sun"] as Vector3).length() * 0.8, 0.0, 1.0)))


# ------------------------------------------------------------------ the black tent
## The tent the Sultan's family came in. The palace was built round it, and it has not been struck since: a wall of willow lattice with white felt behind it, a
## roof of brown felt on ninety-six poles, the ring they meet in, open to the sky, and under the ring the fire. Its four doors are the room's
const TENT := Vector3(-9.3, 0.0, -17.5)
const RT := 7.12          # its radius (the room is fifteen metres square)
const EAVE := 3.62
const EYE := 7.72
const RING := 1.04
static func _slope(t: float, off := 0.0) -> Vector2:      # a pole from the wall (0) to the ring (1): (radius, height); it is bent where it leaves the wall
	return v2(lerpf(RT, RING + 0.10, t) - off * 0.55, lerpf(EAVE, EYE, t) + 0.36 * sin(PI * pow(t, 0.55)) * (1.0 - t) - off * 0.83)


static func _felt(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.felt")
	Rooms.floor_(z, r, {"key": "clay"})
	var bare := {"orders": [], "rev": "smok.w", "sill": "cu.#54483c"}
	k.band("felt.m", Cd.ring(48, RT + 0.3, v2(TENT.x, TENT.z)), Cd.ring(48, 1.66, v2(TENT.x, TENT.z)), 0.006)      # (brown felt over the beaten earth, but not where sparks fall)
	r["walls"] = Rooms.walls(z, r, {"bands": [[0.0, 99.0, "smok.w"]], "door": {"g": bare, "s": bare, "secret": bare, "h": bare}, "wall": []}, {"h": 4.4})
	Rooms.shade_top(z, r["poly"], 8.4)
	z.sh.flat("shade", Cd.rect2(-17.2, -25.4, -1.4, -9.6), 4.5, true)
	# where its doors are: the angle's two ends, in the tent's own round
	var gone: Array = []
	for j in 4:
		for op: Dictionary in ((r["walls"][j] as Dictionary)["ops"] as Array):
			var L: float = (r["walls"][j] as Dictionary)["L"]
			var x: float = float(op["s"]) - L * 0.5
			var w: float = op["w"]
			_porch(z, r, j, x, w, float(op["h"]), str((op["link"] as Dictionary)["kind"]) == "secret")
			var ends: Array = []
			for s: float in [-1.0, 1.0]:
				var c := asin(clampf((x + s * (w * 0.5 + 0.17)) / RT, -1.0, 1.0))      # (0: square across from the wall's middle; to the right hand as one looks at it)
				ends.append(wrapf(float([-PI * 0.5, 0.0, PI * 0.5, PI][j]) + c, 0.0, TAU))
			gone.append([ends.min(), ends.max()] if absf(float(ends[0]) - float(ends[1])) < PI else [ends.max(), ends.min() + TAU])
	var open := func(a: float) -> bool:
		for g: Array in gone:
			for o: float in [0.0, TAU, -TAU]:
				if a + o > float(g[0]) and a + o < float(g[1]):
					return true
		return false
	k.push(Transform3D(Basis.IDENTITY, TENT))
	_shell(k, gone, open)
	_ring(k)
	_hearth(z, k)
	k.pop()
	_inside(z, r, open)
	# the day comes in by the ring and nowhere else, and stands in the smoke
	z.area(TENT + Vector3(0, 7.5, 0), Vector3(0, -1, 0), 1.5, 1.5, Color(0.93, 0.96, 1.0), 7.5, 12.0, {"role": "day", "gi": 1.4, "fog": 0.8, "spec": 0.4})
	z.beam("Smoke", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), TENT + Vector3(0, 7.5, 0)), 1.9, 1.9, 7.45, 0.50, {"k": 0.034, "dust": 0.95, "col": Color(0.94, 0.96, 1.0)})
	Garden.steam(z, TENT + Vector3(0, 1.55, 0), 0.22, {"n": 18, "size": 1.5, "up": 0.95, "a": 0.075, "life": 6.5, "col": Color(0.80, 0.80, 0.82), "far": 24.0})
	z.omni(TENT + Vector3(0, 0.34, 0), Color(1.0, 0.44, 0.15), 2.6, 9.5, {"shadow": true, "cube": true, "size": 0.16, "gi": 1.7, "fog": 0.9, "name": "Hearth", "flick": 0.12})
	z.probe(TENT + Vector3(0, 3.4, 0), Vector3(15.2, 8.0, 15.2), {"box": true, "interior": true, "off": Vector3(3.4, -1.8, 3.4)})
	z.thing({"id": "waiting.hearth", "p": TENT + Vector3(0, 0.9, 1.0), "kind": "look", "reach": 2.8})
	z.thing({"id": "waiting.saddle", "p": TENT + Vector3(5.9, 1.2, 1.9), "kind": "look", "reach": 2.6})
	z.thing({"id": "waiting.ring", "p": TENT + Vector3(0, 7.4, 0), "kind": "look", "reach": 9.0})


## the way in through the tent's wall: a box of old boards, as deep as the round leaves it, and over it the door felt, rolled up
static func _porch(z: Node3D, r: Dictionary, j: int, x: float, w: float, h: float, secret: bool) -> void:
	var k: Cd = z.k
	Sets.on(z, r, j, func(_L: float) -> void:
		var hw := w * 0.5
		var far := absf(x) + hw + 0.17
		var d := 7.5 - sqrt(RT * RT - far * far) + 0.05      # (where the lattice meets it)
		for s: float in [-1.0, 1.0]:
			k.bx("wal", minf(x + s * hw, x + s * (hw + 0.17)), 0.0, 0.0, maxf(x + s * hw, x + s * (hw + 0.17)), EAVE, d + 0.10, 0.012, "bn")
			k.bx("gilt.2", minf(x + s * (hw + 0.075), x + s * (hw + 0.095)), 0.12, d + 0.10, maxf(x + s * (hw + 0.075), x + s * (hw + 0.095)), h, d + 0.106, 0.0, "bn")
			k.sol_box(minf(x + s * hw, x + s * (hw + 0.17)), 0.0, 0.0, maxf(x + s * hw, x + s * (hw + 0.17)), EAVE, d + 0.10)
		k.bx("wal", x - hw - 0.17, h, 0.0, x + hw + 0.17, EAVE + 0.02, d + 0.12, 0.012, "n")
		k.sol_box(x - hw - 0.17, h, 0.0, x + hw + 0.17, EAVE, d + 0.12)
		if secret:      # (for those who wait upon the waiting: a flap one does not see until it lifts)
			k.put(Parts.drapes(k, "felt.b", w, h, {"line": "felt.w", "rod": "wal", "tail": ""}), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, d - 0.06)))
		else:
			var q := PackedVector3Array()
			for i in 13:
				var t := i / 12.0
				q.append(Vector3(x + lerpf(-hw + 0.03, hw - 0.03, t), h - 0.13 - 0.03 * sin(PI * t), d + 0.03))
			k.tube("felt.w", q, 0.10, 14, true)
			for t: float in [-0.6, 0.0, 0.6]:
				k.tube("rope", PackedVector3Array([Vector3(x + t * hw - 0.012, h - 0.15, d + 0.03), Vector3(x + t * hw + 0.012, h - 0.15, d + 0.03)]), 0.108, 14, true))


## its wall and its roof, from within
static func _shell(k: Cd, gone: Array, open: Callable) -> void:
	# white felt behind the willow; between the doors
	var cuts: Array = gone.duplicate()
	cuts.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for j in cuts.size():
		var a0: float = cuts[j][1]
		var a1: float = cuts[(j + 1) % cuts.size()][0]
		while a1 < a0:
			a1 += TAU
		var sg := maxi(6, roundi((a1 - a0) / TAU * 96.0))
		k.lathe("felt.w", PackedVector2Array([v2(RT, 0.0), v2(RT + 0.02, 1.8), v2(RT, EAVE)]), sg, a0, a1, true)
		k.lathe("felt.b", PackedVector2Array([v2(RT - 0.10, 0.0), v2(RT - 0.10, 0.34), v2(RT, 0.36)]), sg, a0, a1, true)      # (and at its foot a dark one, against the draught)
		# the belt that holds it, where the poles are tied
		var lo := PackedVector3Array()
		var hi := PackedVector3Array()
		var way := PackedVector3Array()
		for i in sg + 1:
			var a := lerpf(a0, a1, float(i) / sg)
			lo.append(Vector3(cos(a) * (RT - 0.12), 3.10, sin(a) * (RT - 0.12)))
			hi.append(Vector3(cos(a) * (RT - 0.12), 3.54, sin(a) * (RT - 0.12)))
			way.append(Vector3(-cos(a), 0, -sin(a)))
		k.ribbon("bd.tent", lo, hi, way, 1.76)
		for i in sg:      # what one leans on is solid
			var a := lerpf(a0, a1, float(i) / sg)
			var b := lerpf(a0, a1, float(i + 1) / sg)
			if i % 3 == 0:
				b = lerpf(a0, a1, float(mini(i + 3, sg)) / sg)
				var q := PackedVector3Array()
				for y: float in [0.0, EAVE]:
					for ra: float in [RT - 0.08, RT + 0.45]:
						for an: float in [a, b]:
							q.append(Vector3(cos(an) * ra, y, sin(an) * ra))
				k.sol_hull(q)
	# the lattice: willow rods that climb to the left, and others over them that climb to the right
	var N := 132
	for way: float in [-1.0, 1.0]:
		for j in N:
			var pts := PackedVector3Array()
			for i in 13:
				var t := i / 12.0
				var a := TAU * j / N + way * t * 0.47
				var ra := RT - 0.045 - (0.028 if way > 0.0 else 0.0)
				if open.call(a):
					if pts.size() > 1:
						k.tube("willow", pts, 0.0135, 5)
					pts = PackedVector3Array()
				else:
					pts.append(Vector3(cos(a) * ra, 0.05 + 3.45 * t, sin(a) * ra))
			if pts.size() > 1:
				k.tube("willow", pts, 0.0135, 5)
	# the roof: felt, the poles, and over the poles the broad bands they are lashed with
	var prof := PackedVector2Array()
	for j in 15:
		prof.append(_slope(j / 14.0))
	k.lathe("felt.b", prof, 96, 0.0, TAU, true)
	var pole := k.piece("tent_pole")
	var line := PackedVector3Array()
	for j in 11:
		var q := _slope(j / 10.0, 0.055)
		line.append(Vector3(q.x, q.y, 0.0))
	pole.tube("willow", line, 0.030, 8)
	pole.tube("lq.ox", PackedVector3Array([line[0], line[1]]), 0.0315, 8)      # (the lower end red, where hands take hold of it)
	for j in 96:
		k.put("tent_pole", Transform3D(Basis(Vector3.UP, TAU * (j + 0.5) / 96.0), Vector3.ZERO))
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var side := Vector3(-sin(a), 0, cos(a)) * 0.21
		var l := PackedVector3Array()
		var m := PackedVector3Array()
		for i in 15:
			var q := _slope(0.015 + 0.97 * i / 14.0, 0.115)
			var c := Vector3(cos(a) * q.x, q.y, sin(a) * q.x)
			l.append(c - side)
			m.append(c + side)
		k.ribbon("bd.tent", l, m, Vector3(-cos(a), -1.3, -sin(a)), 1.68)
	# (above it all, the dark between the tent and the palace's roof)
	k.lathe("smok.w", PackedVector2Array([v2(RING - 0.02, EYE + 0.12), v2(RING - 0.02, 9.9)]), 40, 0.0, TAU, true)


## the ring the poles meet in, with its cross of bent sticks: whoever counts the sticks is told that the smoke got out before the count was done
static func _ring(k: Cd) -> void:
	k.lathe("wal", PackedVector2Array([v2(RING - 0.06, EYE + 0.13), v2(RING - 0.09, EYE + 0.04), v2(RING - 0.06, EYE - 0.10), v2(RING + 0.06, EYE - 0.15), v2(RING + 0.20, EYE - 0.10), v2(RING + 0.24, EYE + 0.02)]), 56)
	k.lathe("gilt.2", PackedVector2Array([v2(RING + 0.055, EYE - 0.153), v2(RING + 0.075, EYE - 0.156), v2(RING + 0.095, EYE - 0.147)]), 56)
	for s in 2:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3.ZERO))
		for o: float in [-0.34, 0.0, 0.34]:
			var h := sqrt((RING - 0.05) * (RING - 0.05) - o * o)
			var q := PackedVector3Array()
			for i in 13:
				var u := lerpf(-1.0, 1.0, i / 12.0)
				q.append(Vector3(u * h, EYE + 0.05 + 0.26 * (1.0 - u * u) + 0.02 * s, o))
			k.tube("wal", q, 0.024, 8)
		k.pop()


## the fire, and over it, on a chain from the ring, the kettle
static func _hearth(z: Node3D, k: Cd) -> void:
	k.prism("cu.#54483c", Cd.ring(24, 1.12), 0.0, 0.10)
	k.sol_cyl(Vector3(0, 0.05, 0), 1.12, 0.10)
	k.lathe("cu.#54483c", PackedVector2Array([v2(1.02, 0.10), v2(1.00, 0.22), v2(0.92, 0.26), v2(0.80, 0.24), v2(0.76, 0.12)]), 32)
	k.lathe("ashe", PackedVector2Array([v2(0.80, 0.125), v2(0.60, 0.15), v2(0.30, 0.20), v2(0.0, 0.215)]), 28)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7119
	for j in 60:      # embers
		var a := rng.randf() * TAU
		var d := 0.44 * sqrt(rng.randf())
		k.ball("g.ember" if rng.randf() < 0.62 else "cu.bk", Vector3(cos(a) * d, 0.225 + 0.05 * (1.0 - d * 2.0) * rng.randf(), sin(a) * d), rng.randf_range(0.022, 0.050), 7, rng.randf_range(0.6, 1.0))
	for j in 5:      # five logs, pushed in from outside as they burn
		var a := TAU * j / 5.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("gnarl.d", PackedVector3Array([d * 0.96 + Vector3(0, 0.33, 0), d * 0.55 + Vector3(0, 0.29, 0), d * 0.22 + Vector3(0, 0.24, 0)]), [0.062, 0.058, 0.040], 9, true)
		k.ball("g.ember", d * 0.20 + Vector3(0, 0.24, 0), 0.047, 9, 0.9)
	# three legs of iron
	for j in 3:
		var a := TAU * j / 3.0 + 0.9
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("iron", PackedVector3Array([d * 0.70 + Vector3(0, 0.12, 0), d * 0.68 + Vector3(0, 0.55, 0)]), 0.018, 7, true)
	k.lathe("iron", PackedVector2Array([v2(0.66, 0.53), v2(0.71, 0.53), v2(0.71, 0.57), v2(0.66, 0.57), v2(0.66, 0.53)]), 36)
	# the kettle: a metre wide, black, and mended
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.62), v2(0.20, 0.63), v2(0.40, 0.72), v2(0.52, 0.90), v2(0.55, 1.08), v2(0.53, 1.16), v2(0.60, 1.20), v2(0.60, 1.225), v2(0.51, 1.225), v2(0.50, 1.12)]), 40)
	k.flat("wa.black", Cd.ring(32, 0.495), 1.10)
	for j in 3:
		var a := TAU * j / 3.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("iron", PackedVector3Array([d * 0.585 + Vector3(0, 1.21, 0), d * 0.40 + Vector3(0, 1.62, 0), Vector3(0, 2.05, 0)]), 0.012, 7)
		k.ball("iron", d * 0.585 + Vector3(0, 1.21, 0), 0.030, 9)
	k.sol_cyl(Vector3(0, 0.62, 0), 0.98, 1.24)
	var link := k.piece("tent_link")
	var q := PackedVector3Array()
	for j in 13:
		var a := TAU * j / 12.0
		q.append(Vector3(0.045 * cos(a), 0.088 * sin(a), 0.0))
	link.tube("iron", q, 0.013, 6)
	var y := 2.13
	var n := 0
	while y < EYE + 0.28:
		k.put("tent_link", Transform3D(Basis(Vector3.UP, PI * 0.5 * (n % 2) + 0.05 * n), Vector3(0, y, 0)))
		y += 0.150
		n += 1


## what a family has with it: low beds round the wall, chests with the quilts folded on them, rugs one over the other, and where the host sits, a saddle
static func _inside(z: Node3D, r: Dictionary, open: Callable) -> void:
	var k: Cd = z.k
	# places round the wall, 1.9 m each, but for the doors
	var n := 21
	for j in n:
		var a := TAU * (j + 0.5) / n
		var ok := true
		for d: float in [-0.17, -0.08, 0.0, 0.08, 0.17]:
			ok = ok and not bool(open.call(wrapf(a + d, 0.0, TAU)))
		if not ok:
			continue
		var chest := j in [1, 2, 8, 12, 19]
		k.push(Transform3D(Basis.IDENTITY, TENT) * Cd.facing_in(a, 0.0, RT - 0.17))
		if chest:
			k.put(_chest(k, j % 3), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.32)))
			k.sol_box(-0.85, 0.0, 0.0, 0.85, 0.7, 0.66)
		else:
			Parts.banquette(k, -0.95, 0.95, {"base": "wal", "bed": ["felt.b", "rp.#4a1c16", "felt.b"][j % 3], "d": 0.92, "h": 0.24, "cushions": [["kl.brown", "ab.red"], ["ab.blue", "kl.sadu"], ["rd.plum", "kl.brown"]][j % 3], "roll": "rp.#5a2018"})
		k.pop()
	# rugs: nine of them about the fire like the hours about a dial, brown, red and white
	for j in 9:
		var a := TAU * (j + 0.5) / 9.0 + 0.10
		var key := str(["rg.andes", "kl.brown", "kl.sadu"][j % 3])
		Sets.carpet(z, r, key, 1.72, 2.9, sin(a) * 3.35, cos(a) * 3.35, rad_to_deg(a), ["rp.#2a1a14", "rp.#3c2618", "rp.#4a1c16"][j % 3], 0.004 * (j % 3))
	Sets.carpet(z, r, "rg.order", 2.5, 2.5, 5.0, 1.9, 21.0, "rp.#2a1a14", 0.013)
	Sets.round_seats(z, r, 0.0, 0.0, 2.15, 9, ["rp.#5a2018", "kl.brown", "rp.#2a2f45"], 0.42, 0.62)
	# THE SADDLE stands where in any other room there would be a throne: on two boards and a beam with four legs
	k.push(Transform3D(Basis.IDENTITY, TENT) * Cd.facing_in(0.30, 0.0, RT - 1.05))
	k.bx("wal", -0.80, 0.0, -0.55, 0.80, 0.14, 0.55, 0.015, "b")
	k.bx("gilt.2", -0.805, 0.055, -0.555, 0.805, 0.075, 0.555, 0.0, "tb")
	k.put(Parts.rug(k, "kl.sadu", 1.36, 0.94, "rp.#2a1a14", "rp.#2a1a14"), Transform3D(Basis.IDENTITY, Vector3(0, 0.145, 0)))
	k.push(Transform3D(Basis(Vector3.UP, 0.42), Vector3(0, 0.15, 0)))
	k.bx("wal", -0.46, 0.60, -0.055, 0.46, 0.71, 0.055, 0.012)
	for e: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			k.tube("wal", PackedVector3Array([Vector3(e * 0.36, 0.66, f * 0.03), Vector3(e * 0.44, 0.0, f * 0.27)]), [0.034, 0.026], 8, true)
		k.tube("wal", PackedVector3Array([Vector3(e * 0.415, 0.20, -0.20), Vector3(e * 0.415, 0.20, 0.20)]), 0.016, 7)
	k.pop()
	k.sol_box(-0.80, 0.0, -0.55, 0.80, 0.15, 0.55)
	k.sol_box(-0.5, 0.15, -0.36, 0.5, 1.2, 0.36)
	k.push(Transform3D(Basis(Vector3.UP, 0.42), Vector3(0, 0.735, 0)))
	_saddle(k)
	k.pop()
	k.pop()
	# what hangs on the lattice: the bags they packed it in, a bow and its arrows, rope, a skimmer, a ladle
	var hang: Array = [[2.06, "bag", 0], [2.24, "rope", 0], [2.75, "bag", 1], [3.52, "bow", 0], [3.86, "bag", 2], [4.10, "rope", 0], [0.62, "bag", 1], [5.62, "bow", 0], [5.86, "bag", 0], [1.02, "ladle", 0]]
	for q: Array in hang:
		if not bool(open.call(wrapf(float(q[0]) - 0.09, 0.0, TAU))) and not bool(open.call(wrapf(float(q[0]) + 0.09, 0.0, TAU))):
			k.put(_hung(k, q[1], q[2]), Transform3D(Basis.IDENTITY, TENT) * Cd.facing_in(q[0], 2.42 if q[1] != "bow" else 2.66, RT - 0.09))
	for q: Array in [[4.6, -1.9, ["bread", "nuts"]], [-4.5, 2.7, ["bread", "soup"]], [-1.6, -4.7, ["nuts", "fruit"]], [2.2, 4.6, ["sweets", "nuts"]]]:
		Sets.tray(z, r, q[0], q[1], q[2], {"key": "copr", "plate": "copr", "ware": "cu.#54402f"})
	for q: Array in [[-5.35, 1.05, "br"], [-5.0, 1.35, "bk"], [-5.45, -2.05, "ox"], [1.75, -5.65, "br"], [1.35, -5.5, "bk"]]:
		Sets.put(z, r, Sets.boots(k, q[2]), q[0], q[1], 60.0 + 40.0 * float(q[0]))
	# four lamps of butter on the chests, no more: one sees by the fire
	for a: float in [0.45, 2.55, 3.75, 5.80]:
		var c := TENT + Vector3(cos(a) * 6.2, 1.02, sin(a) * 6.2)
		z.omni(c, Color(1.0, 0.70, 0.36), 0.34, 4.2, {"gi": 1.2, "fog": 0.3, "spec": 0.4})


## what a lattice is for: it hangs from its origin, in front of the wall it is turned to
static func _hung(k: Cd, what: String, how: int) -> String:
	var nm := "tent_%s_%d" % [what, how]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	match what:
		"bag":      # one half of a saddle bag, woven, with its loops
			var key := str(["kl.sadu", "kl.brown", "kl.awayo"][how])
			p.tube("rope", PackedVector3Array([Vector3(-0.17, -0.20, 0.03), Vector3(-0.05, -0.05, 0.02), Vector3(0, 0, 0.01), Vector3(0.05, -0.05, 0.02), Vector3(0.17, -0.20, 0.03)]), 0.009, 6)
			var rows: Array = []
			for i in 9:
				var t := i / 8.0
				var row := PackedVector3Array()
				for j in 9:
					var u := lerpf(-1.0, 1.0, j / 8.0)
					row.append(Vector3(u * (0.25 + 0.02 * sin(PI * t)), -0.72 + 0.54 * t, 0.025 + 0.095 * (1.0 - pow(absf(u), 2.6)) * pow(sin(PI * clampf(t * 0.88 + 0.06, 0.0, 1.0)), 0.6)))
				rows.append(row)
			p.sheet(key, rows, false, 1.0)
			p.tube("felt.b", PackedVector3Array([Vector3(-0.25, -0.18, 0.03), Vector3(0.0, -0.185, 0.045), Vector3(0.25, -0.18, 0.03)]), 0.014, 7, true)
			for j in 7:
				Parts.tassel(p, "vt.#5a1c18" if j % 2 == 0 else "felt.b", Vector3(-0.21 + 0.07 * j, -0.72, 0.035), 0.55)
		"rope":
			for j in 6:
				var q := PackedVector3Array()
				for i in 25:
					var a := TAU * i / 24.0
					q.append(Vector3(sin(a) * (0.13 + 0.006 * j), -0.20 + cos(a) * (0.20 + 0.008 * ((j * 2) % 5)), 0.02 + 0.014 * (j % 3) + 0.004 * sin(a * 3.0 + j)))
				p.tube("rope", q, 0.0095, 6)
			p.tube("rope", PackedVector3Array([Vector3(0.10, -0.06, 0.055), Vector3(0.0, -0.10, 0.075), Vector3(-0.10, -0.06, 0.055)]), 0.012, 6, true)
		"bow":
			var q := PackedVector3Array()
			for i in 21:
				var u := lerpf(-1.0, 1.0, i / 20.0)
				q.append(Vector3(0.16 - 0.30 * pow(absf(u), 1.7) + 0.16 * pow(absf(u), 5.0) + 0.05 * exp(-u * u * 40.0) * -1.0, -0.62 + 0.62 * u, 0.04))
			p.tube("lq.ox", q, 0.014, 8, true)
			p.tube("leath", PackedVector3Array([q[9], q[10], q[11]]), 0.019, 8, true)
			p.tube("hair", PackedVector3Array([q[1], q[19]]), 0.0025, 4)
			p.push(Transform3D(Basis(Vector3.BACK, 0.10), Vector3(0.36, -0.40, 0.055)))      # its quiver, and nineteen arrows
			p.lathe("le.#4a2a1a", PackedVector2Array([v2(0.0, -0.62), v2(0.045, -0.62), v2(0.05, -0.60), v2(0.066, 0.0), v2(0.070, 0.0), v2(0.070, 0.022), v2(0.058, 0.022), v2(0.055, -0.02), v2(0.0, -0.02)]), 18)
			p.lathe("silv", PackedVector2Array([v2(0.066, -0.12), v2(0.071, -0.115), v2(0.071, -0.085), v2(0.066, -0.08)]), 18)
			for j in 19:
				var a := j * 2.399
				var d := 0.045 * sqrt((j + 0.5) / 19.0)
				var o := Vector3(cos(a) * d, 0, sin(a) * d)
				p.tube("wd.#8a6a44", PackedVector3Array([o * 0.7 + Vector3(0, -0.04, 0), o * 1.35 + Vector3(0, 0.20 + 0.02 * (j % 3), 0)]), 0.0032, 4)
				for s: float in [0.0, 2.1, 4.2]:
					var w := Vector3(cos(a + s), 0, sin(a + s)) * 0.011
					var c := o * 1.25 + Vector3(0, 0.13 + 0.02 * (j % 3), 0)
					p.quad(["felt.w", "felt.b", "vt.#5a1c18"][j % 3], c, c + w, c + w * 0.8 + Vector3(0, 0.055, 0), c + Vector3(0, 0.065, 0), w.cross(Vector3.UP).normalized())
					p.quad(["felt.w", "felt.b", "vt.#5a1c18"][j % 3], c, c + w, c + w * 0.8 + Vector3(0, 0.055, 0), c + Vector3(0, 0.065, 0), -w.cross(Vector3.UP).normalized())
			p.pop()
		"ladle":
			for q: Array in [[-0.10, 0.075, "copr"], [0.08, 0.055, "iron"], [0.22, 0.065, "copr"]]:
				p.tube("iron", PackedVector3Array([Vector3(q[0], 0.0, 0.035), Vector3(q[0], -0.62, 0.030)]), 0.006, 6)
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], -0.68, 0.03)))
				p.lathe(q[2], PackedVector2Array([v2(0.0, -0.022), v2(float(q[1]) * 0.6, -0.018), v2(q[1], 0.004), v2(float(q[1]) * 0.96, 0.008), v2(0.0, -0.010)]), 18)
				p.pop()
	return nm


## a chest of dark boards with iron at its corners, and the night's quilts on it, seven of them, folded
static func _chest(k: Cd, how: int) -> String:
	var nm := "tent_chest_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx("wal", -0.80, 0.06, -0.28, 0.80, 0.56, 0.30, 0.012)
	p.bx("lq.ox", -0.70, 0.14, 0.30, 0.70, 0.48, 0.304, 0.0, "n")
	for x: float in [-0.80, -0.26, 0.26, 0.80]:
		p.bx("iron", x - 0.022, 0.05, -0.285, x + 0.022, 0.565, 0.308, 0.0)
	p.lathe_z("brass", Vector3(0.0, 0.40, 0.30), 0.055, 0.020, 16)
	var keys: Array = [["rp.#5a2018", "kl.brown", "felt.w", "rp.#2a2f45", "kl.sadu", "rp.#6b5236", "felt.b"], ["felt.b", "rp.#6b5236", "kl.sadu", "rp.#5a2018", "felt.w", "kl.brown", "rp.#3a2a20"], ["kl.brown", "felt.w", "rp.#2a2f45", "rp.#5a2018", "felt.b", "kl.awayo", "rp.#6b5236"]][how]
	var y := 0.57
	for j in 7:
		var h: float = [0.085, 0.10, 0.075][(j + how) % 3]
		var w := 0.70 - 0.012 * j + 0.02 * sin(j * 2.1 + how)
		p.bx(str(keys[j]), -w, y, -0.24 + 0.01 * sin(j * 1.7), w, y + h, 0.24 + 0.012 * sin(j * 2.9 + how), h * 0.42)
		y += h - 0.004
	return nm


## a saddle of the high plain: two bows of wood, a seat of felt and leather between them, two flaps, stirrups like little boxes. Along x, its foot at y 0
static func _saddle(k: Cd) -> void:
	for s: float in [-1.0, 1.0]:      # the bows: before and behind, one higher than the other
		var line := PackedVector3Array()
		var H := 0.44 if s > 0.0 else 0.36
		for j in 17:
			var a := PI * j / 16.0
			line.append(Vector3(s * (0.27 + 0.05 * sin(a)), 0.02 + H * pow(sin(a), 0.62), 0.27 * cos(a)))
		k.tube("wal", line, 0.034, 9, true)
		k.tube("silv", PackedVector3Array(Array(line).slice(5, 12).map(func(v: Vector3) -> Vector3: return v + Vector3(s * 0.02, 0.018, 0))), 0.022, 8, true)
		k.ball("silv", line[8] + Vector3(s * 0.01, 0.045, 0), 0.030, 12)
	var seat: Array = []
	for i in 13:      # (rows along x, points over it from one side to the other)
		var t := i / 12.0
		var x := lerpf(-0.26, 0.26, t)
		var row := PackedVector3Array()
		var top := 0.235 + 0.13 * pow(absf(t * 2.0 - 1.0), 2.4) + 0.03 * t
		for j in 15:
			var u := lerpf(-1.0, 1.0, j / 14.0)
			row.append(Vector3(x, top - 0.23 * pow(absf(u), 2.2), 0.27 * u))
		seat.append(row)
	k.sheet("le.#3f2313", seat, false, 1.0, true)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, -s * 0.30), Vector3(0, 0.10, s * 0.265)))
		k.bx("le.#3f2313", -0.20, -0.36, -0.007, 0.20, 0.03, 0.007, 0.004)
		k.tube("le.#2a170d", PackedVector3Array([Vector3(0.02, 0.0, s * 0.016), Vector3(0.02, -0.40, s * 0.05)]), 0.008, 5)
		for q: float in [-0.06, 0.06]:
			k.bx("brass", 0.02 + q - 0.006, -0.50, s * 0.05 - 0.035, 0.02 + q + 0.006, -0.40, s * 0.05 + 0.035, 0.0)
		k.bx("brass", -0.046, -0.505, s * 0.05 - 0.04, 0.086, -0.493, s * 0.05 + 0.04, 0.0)
		k.bx("brass", -0.046, -0.405, s * 0.05 - 0.012, 0.086, -0.393, s * 0.05 + 0.012, 0.0)
		k.pop()


# ------------------------------------------------------------------ blue tile and running water
static func _tile(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.tile")
	var y := 0.0
	# the floor in two halves, a rill between them from the wall to the garden
	for s: float in [-1.0, 1.0]:
		var a := Cd.rect2(-16.8, -8.8 if s < 0 else -1.78, -1.8, -2.22 if s < 0 else 5.0)
		var b := Cd.inset(a, 0.34)
		k.band("haft", a, b, y)
		k.band("brass", b, Cd.inset(b, 0.025), y)
		var c := Cd.inset(b, 0.025)
		k.flat(Rooms.sawn(z, "cal"), c, y)
		k.quad("cal", Vector3(-16.8, y - 0.16, -2.0 + s * 0.22), Vector3(-1.8, y - 0.16, -2.0 + s * 0.22), Vector3(-1.8, y, -2.0 + s * 0.22), Vector3(-16.8, y, -2.0 + s * 0.22), Vector3(0, 0, -s))
	k.sol_floor(r["poly"], y - 0.02)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, -2.0)))      # (its water runs to -z of its own frame: west)
	k.flat("gz.tq", Cd.rect2(-0.22, -16.8, 0.22, -1.8), y - 0.15)
	k.flat("wa.run", Cd.rect2(-0.22, -16.8, 0.22, -1.8), y - 0.055)
	k.pop()
	var st := {
		"bands": [[0.0, 0.16, "basp"], [0.16, 2.46, "zel.b"], [2.46, 2.56, "cal", 0.03], [2.56, 5.5, "kash"], [5.5, 5.58, "cal", 0.03], [5.58, 6.5, "ink.b"], [6.5, 6.58, "cal", 0.03], [6.58, 99.0, "bann"]],
		"frieze": {"ids": ["sea", "caverns"], "y": 5.60, "h": 0.88, "key": "ink.b"},
		"door": {"g": {"orders": [[0.09, -0.05, "cal"], [0.26, 0.06, "haft"], [0.05, 0.05, "cal"]], "rev": "zel.b"}, "secret": {"rev": "beam.k"}},
		"wall": [{"what": "niche", "w": 1.15, "h": 2.3, "y": 2.90, "head": "persian", "gap": 0.8, "orders": [[0.08, -0.03, "cal"], [0.12, 0.04, "gz.nv"], [0.03, 0.04, "gilt"]], "niche": {"back": "gz.wh", "hood": ["gz.wh", "gz.tq"], "edge": "gilt", "deep": 0.13, "tiers": 4, "cells": 5, "floor": "cal"}}],
		"corn": {"honey": ["gz.#123b41", "gz.#182650", "gz.#123b41"], "edge": "gilt", "tiers": 3, "wide": 0.5, "hi": 0.34, "out": 0.22},
		"ceil": {"k": "dome", "r": 4.7, "soffit": "tl.nv", "keys": ["tl.nv"], "gores": 16, "lobe": 0.04, "ring": ["gz.#123b41", "gz.#182650"], "tiers": 4, "out": 0.20, "hi": 0.36, "drum": 1.5, "dkey": "gz.nv", "glass": "gl.river", "panes": 16, "h": 4.3, "rib": "gilt", "rw": 0.05, "eye": "gilt", "eye_r": 0.45}}
	var spring := {"x": -0.1, "y": 0.32, "w": 2.7, "h": 4.9, "head": "persian", "orders": [[0.09, -0.05, "cal"], [0.32, 0.05, "haft"], [0.05, 0.06, "cal"], [0.16, 0.04, "gz.nv"], [0.03, 0.05, "gilt"]],
		"niche": {"back": "zel.b", "hood": ["gz.wh", "gz.tq", "gz.wh"], "edge": "gilt", "deep": 0.30, "tiers": 6, "cells": 9, "floor": "cal"}}
	r["walls"] = Rooms.walls(z, r, st, {"more": {1: [spring]}})
	Sets.niches(z, r, func(j: int, op: Dictionary) -> void:      # a white jar in each, and nothing in it
		if float(op["w"]) < 2.0:
			k.put(Parts.jar(k, 0.92 if j % 2 == 0 else 0.78, "gz.wh" if j % 2 == 0 else "gz.nv", "gz.nv" if j % 2 == 0 else "gz.wh"), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(0, 0, -0.38))))
	var top := Rooms.cornice(k, r["poly"], 8.0, st["corn"])
	Rooms.ceiling(z, r, top, 8.0, st["ceil"])
	# where the water comes from: a slab of carved scales it runs down
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-0.1, 0, -0.10)))
		var slab: Array = []
		for j in 25:
			var t := j / 24.0
			slab.append(PackedVector3Array([Vector3(-0.46, 1.95 - 1.55 * t, 0.10 + 0.34 * t + 0.022 * absf(sin(t * 34.0))), Vector3(0.46, 1.95 - 1.55 * t, 0.10 + 0.34 * t + 0.022 * absf(sin(t * 34.0)))]))
		k.sheet("cal", slab, false, -1.0)
		var wet: Array = []
		for q: PackedVector3Array in slab:
			wet.append(PackedVector3Array([q[0] + Vector3(0.03, 0.004, 0.012), q[1] + Vector3(-0.03, 0.004, 0.012)]))
		k.sheet("wa.fall", wet, false, -1.0)
		for s: float in [-1.0, 1.0]:
			k.bx("cal", minf(s * 0.46, s * 0.56), 0.0, 0.0, maxf(s * 0.46, s * 0.56), 2.02, 0.50, 0.01, "bn")
		k.bx("cal", -0.75, 0.0, 0.42, 0.75, 0.34, 1.14, 0.015, "b")
		k.flat("wa.pool", Cd.rect2(-0.66, 0.50, 0.66, 1.05), 0.345)
		k.sol_box(-0.76, 0.0, 0.0, 0.76, 0.4, 1.15)
		k.sol_box(-0.56, 0.0, 0.0, 0.56, 2.0, 0.5)
		k.pop())
	# light: the drum's blue glass, and day by the loggia's door
	z.area(Vector3(-9.3, 11.4, -1.9), Vector3(0, -1, 0), 7.0, 7.0, Color(0.78, 0.92, 1.0), 0.40, 15.0, {"role": "day", "gi": 1.1, "fog": 0.3, "spec": 0.4})
	Sets.hung(z, r, "wheel", 0.0, 0.0, 13.5, 8.9, 1.9, 11.0, {"r": 1.5, "n": 24, "shadow": false, "wheel": true})
	for q: Array in [[0, -4.6], [0, 4.6], [2, -4.6], [2, 4.6]]:
		Sets.arm(z, r, q[0], q[1], 2.10, 0.7, 5.0, {"key": "brass"})
	# the merchants' places: four carpets, each with its low table, its scales and its samples
	for j in 4:
		var x := [-4.4, 4.0, -4.4, 4.0][j] as float
		var zz := [-3.3, -3.3, 3.7, 3.7][j] as float
		Sets.carpet(z, r, "rg.eye", 2.6, 3.9, x, zz, 90.0, "rp.#1b2140")
		Sets.put(z, r, _counter(k, j), x, zz, 0.0 if j % 2 == 0 else 180.0, 0.012)
		Sets.round_seats(z, r, x, zz, 1.15, 4, ["vt.nv", "rp.#5a2018", "vt.nv", "rp.#8a6a3c"], 0.78 + j * 0.2)
	Sets.tray(z, r, -1.4, -4.6, ["sweets", "fruit", "nuts"], {"key": "brass"})
	Sets.tray(z, r, 1.2, 4.9, ["melon", "sweets"], {"key": "brass"})
	for q: Array in [[-6.5, -5.9], [6.3, -5.9], [-6.5, 5.9], [6.3, 5.9]]:      # four pots of fire lilies
		Sets.pot(z, r, "firelily", q[0], q[1], 0.62, "gz.nv", "gz.wh", 1.15)
	z.probe(Vector3(-9.3, 5.0, -1.9), Vector3(15.2, 13.0, 14.0), {"box": true, "interior": true, "off": Vector3(0, -2.6, 2.0)})
	z.thing({"id": "waiting.salsabil", "p": Vector3(-2.4, 1.2, -2.0), "kind": "look"})
	z.thing({"id": "waiting.tiles", "p": Vector3(-9.3, 1.6, -8.5), "kind": "look"})


## a merchant's low table: a pair of scales, and what he has brought for them, a little of each kind in little heaps on squares of cloth
static func _counter(k: Cd, j: int) -> String:
	var nm := "wait_counter_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.bx("wal", -0.36, 0.30, -0.80, 0.36, 0.345, 0.80, 0.010)
	p.bx("brass", -0.345, 0.3452, -0.785, 0.345, 0.3470, 0.785, 0.0, "b")
	p.bx("wal", -0.33, 0.3465, -0.77, 0.33, 0.3485, 0.77, 0.0, "b")
	for x: float in [-1.0, 1.0]:
		for zz: float in [-1.0, 1.0]:
			p.tube("wal", PackedVector3Array([Vector3(x * 0.30, 0.31, zz * 0.72), Vector3(x * 0.325, 0.17, zz * 0.745), Vector3(x * 0.30, 0.0, zz * 0.72)]), [0.034, 0.028, 0.020], 8, true)
		p.bx("wal", x * 0.30 - 0.012, 0.24, -0.72, x * 0.30 + 0.012, 0.30, 0.72, 0.0)
	var goods: Array = [["sd.#b5452a", "sd.#d9982f", "sd.#5a3a22", "sd.#8a8f3a"], ["sd.#e9e2d0", "sd.#c9a86a", "sd.#7a2f22", "sd.#3b2a20"], ["sd.#2b3a5c", "sd.#a5382c", "sd.#c89a3c", "sd.#4d5c33"], ["sd.#cdbb94", "sd.#6b4a2c", "sd.#a85a2a", "sd.#e6d9b4"]][j % 4]
	for i in 6:
		var c := Vector3(-0.14 + 0.28 * (i % 2), 0.3495, 0.02 + 0.24 * (i / 2))
		p.bx(["da.#5a1f33", "vt.nv"][(i + j) % 2], c.x - 0.095, c.y, c.z - 0.095, c.x + 0.095, c.y + 0.003, c.z + 0.095, 0.0, "b")
		p.lathe_at(goods[(i + j) % 4], v2(c.x, c.z), PackedVector2Array([v2(0.066, c.y + 0.003), v2(0.045, c.y + 0.018), v2(0.018, c.y + 0.036), v2(0.0, c.y + 0.040)]), 14)
	# the scales
	p.lathe_at("brass", v2(0.0, -0.45), PackedVector2Array([v2(0.075, 0.349), v2(0.075, 0.358), v2(0.03, 0.372), v2(0.010, 0.40), v2(0.008, 0.70), v2(0.016, 0.712), v2(0.0, 0.73)]), 16)
	var tip := 0.05 * (1.0 if j % 2 == 0 else -1.0)
	p.tube("brass", PackedVector3Array([Vector3(-0.20, 0.70 - tip, -0.45), Vector3(0, 0.704, -0.45), Vector3(0.20, 0.70 + tip, -0.45)]), 0.005, 6)
	for s: float in [-1.0, 1.0]:
		var y := 0.70 + tip * s
		for a: float in [0.4, 2.5, 4.6]:
			p.tube("brass", PackedVector3Array([Vector3(s * 0.20, y, -0.45), Vector3(s * 0.20 + 0.055 * cos(a), y - 0.21, -0.45 + 0.055 * sin(a))]), 0.0013, 3)
		p.lathe_at("brass", v2(s * 0.20, -0.45), PackedVector2Array([v2(0.0, y - 0.222), v2(0.035, y - 0.220), v2(0.060, y - 0.208), v2(0.058, y - 0.207), v2(0.030, y - 0.216), v2(0.0, y - 0.217)]), 18)
	p.sol_box(-0.36, 0.0, -0.80, 0.36, 0.36, 0.80)
	return nm


# ------------------------------------------------------------------ green lacquer and gold
static func _cabinet(z: Node3D) -> void:
	var k: Cd = z.k
	var hole := {"what": "niche", "w": 0.62, "h": 0.95, "y": 2.75, "head": "ogee", "gap": 0.30, "orders": [[0.05, 0.03, "gilt"]], "niche": {"back": "lq.dg", "deep": 0.24, "floor": "gilt"}}
	var r := Rooms.dress(z, "waiting.cabinet", {
		"floor": {"key": "wal", "border": [[0.35, "beam.k"], [0.03, "brass"], [0.24, "wal"], [0.03, "brass"]]},
		"bands": [[0.0, 0.22, "beam.k"], [0.22, 0.28, "gilt"], [0.28, 2.45, "lq.dg"], [2.45, 2.56, "gilt"], [2.56, 4.0, "lq.dg"], [4.0, 4.55, "ink.k"], [4.55, 99.0, "lq.gr"]],
		"door": {"g": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "lq.gr"], [0.06, 0.06, "gilt"]], "rev": "lq.dg"}, "secret": {"rev": "lq.dg"}},
		"frieze": {"ids": ["flashing", "ancestral"], "y": 4.02, "h": 0.51, "key": "ink.k"},
		"wall": [hole],
		"corn": {"mould": "gilt", "h": 0.42, "d": 0.26},
		"ceil": {"k": "coffer", "keys": ["lq.dg", "gilt", "lq.gr", "gilt"], "cell": 1.16, "deep": 0.42}})
	# the wall under the niches: gardens in gold on green
	for j in 4:
		Sets.on(z, r, j, func(L: float) -> void:
			var free: Array = []
			var ops: Array = (r["walls"][j] as Dictionary)["ops"]
			for q: Vector2 in Rooms.clear_of(L, ops, 0.3, 2.4, 0.16):
				free.append(q)
			for q: Vector2 in free:
				var F := q.y - q.x
				var n := maxi(1, roundi(F / 1.7))
				if F < 0.7:
					continue
				for i in n:
					var w := F / n - 0.16
					var x := q.x + F * (i + 0.5) / n - L * 0.5
					var l := Cd.moved(Cd.outline("cusp" if w > 1.1 else "ogee", w, 1.78, 8), v2(x, 0.50))
					k.plate(z.mats.call("pic", ["pi.vase", "pi.vaset"][i % 2], w, 1.78), l, 0.006, {"pic": true})
					k.mould("gilt", l, Cd.prof_rope(0.06, 0.035), true))
	# blue and white in the niches, in such numbers that nobody has ever counted them twice alike
	for j in 4:
		for u: Dictionary in (r["walls"][j] as Dictionary)["ops"]:
			if str(u.get("what", "")) != "niche":
				continue
			k.push((r["walls"][j] as Dictionary)["fr"])
			var nm := Parts.jar(k, 0.46 + 0.10 * float(int(u["i"]) % 3), ["gz.wh", "gz.nv", "gz.tq", "neph"][int(u["i"]) % 4], ["gz.nv", "gilt", "gz.wh", "gilt"][int(u["i"]) % 4])
			k.put(nm, Transform3D(Basis(Vector3.UP, float(u["i"])), Vector3(float(u["s"]), float(u["y"]), -0.10)))
			k.pop()
	Sets.hung(z, r, "wheel", 0.0, 0.0, 6.9, 3.5, 1.9, 9.0, {"r": 0.95, "n": 16, "role": {}, "shadow": true})
	for q: Array in [[0, -4.6], [0, 4.6], [2, -5.0], [2, 4.4], [3, -3.6], [3, 3.6]]:
		Sets.arm(z, r, q[0], q[1], 2.05, 0.42, 4.2, {"role": {}})
	var o := {"base": "lq.dg", "bed": "vt.dg", "cushions": ["da.#8a6a34", "vt.dg", "vt.#5a1c18", "vt.dg"], "roll": "da.#8a6a34", "d": 0.95, "h": 0.32}
	Sets.seat(z, r, 3, -4.5, 4.5, o)
	Sets.seat(z, r, 1, 1.0, 4.4, o)
	Sets.seat(z, r, 1, -4.4, -1.0, o)
	Sets.carpet(z, r, "rg.eye", 3.4, 5.1, 0.0, 0.0, 90.0, "rp.#16241c")
	z.prop("xanadu_court_card_cabinet", Rooms.p3(r, 4.4, 0, -4.4), 0.0)
	z.prop("xanadu_court_astrolabe", Rooms.p3(r, -5.0, 0, -4.2), 0.0)
	z.prop("xanadu_court_armillary", Rooms.p3(r, 0.0, 0, 0.0), 0.3)
	Sets.tray(z, r, -3.9, 1.8, ["sweets", "fruit"], {"key": "gilt"})
	Sets.tray(z, r, -3.9, -1.8, ["nuts", "sweets"], {"key": "gilt"})
	Sets.tray(z, r, 3.9, 2.4, ["fruit"], {"key": "gilt"})
	Sets.round_seats(z, r, 0.0, 0.0, 2.0, 6, ["vt.dg", "da.#8a6a34"], 0.5)
	z.probe(Vector3(-10.7, 3.2, 11.1), Vector3(12.4, 7.2, 10.0), {"box": true, "interior": true, "off": Vector3(2.0, -1.0, 2.0)})
	z.thing({"id": "waiting.jars", "p": Vector3(-14.0, 2.6, 6.4), "kind": "look"})
	z.thing({"id": "waiting.visitors", "p": Rooms.p3(r, 4.4, 1.0, -4.4), "kind": "read"})


# ------------------------------------------------------------------ glass
## Cream plaster, carved all over with stars, walnut, and a pale floor: there is no colour in the room but what the sun brings in by the glass. From two o'clock it
## goes over the south wall, by five it has come to the east one, and nobody who has watched it all the way has been kept waiting for less than three hours
static func _glass(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"w": 1.7, "h": 3.4, "y": 0.75, "head": "persian", "n": 10, "orders": [[0.13, -0.04, "wal"], [0.05, 0.05, "gilt.2"], [0.05, 0.05, "wal"]], "rev": "wal", "fill_d": 0.34, "pic": true, "sill": "wal"}
	var win := {3: []}
	for q: Array in [[-3.2, "gl.flame", Color(1.0, 0.62, 0.30)], [2.6, "gl.river", Color(0.55, 0.78, 1.0)]]:
		(win[3] as Array).append(pane.merged({"x": q[0], "fill": q[1], "lamp": [q[2], 0.55, 6.0, 0.4]}))
	for q in 3:      # over the loggia's roof the sky itself
		(win[3] as Array).append({"w": 1.5, "h": 1.15, "y": 6.30, "x": -2.9 + 2.9 * q, "head": "cusp", "n": 8, "orders": [[0.10, -0.03, "wal"], [0.03, 0.04, "gilt.2"]], "rev": "wal", "fill_d": 0.34, "fill": "gl.oros", "sill": "wal", "lamp": [Color(1.0, 0.80, 0.55), 0.45, 6.0, 0.3]})
	var r := Rooms.dress(z, "waiting.glass", {
		"floor": {"key": "trav.f", "border": [[0.30, "basp"], [0.03, "brass"]]},
		"bands": [[0.0, 0.16, "basp"], [0.16, 0.74, "wal"], [0.74, 0.80, "gilt.2"], [0.80, 4.75, "gn.cm"], [4.75, 4.86, "wal", 0.05], [4.86, 5.75, "ta.cm"], [5.75, 5.86, "wal", 0.05], [5.86, 99.0, "ta.cm"]],
		"door": {"g": {"orders": [[0.10, -0.05, "wal"], [0.05, 0.05, "gilt.2"], [0.12, 0.06, "wal"]], "rev": "gn.cm"}, "secret": {"rev": "wal"}},
		"wall": [{"what": "niche", "w": 1.05, "h": 3.0, "y": 0.95, "head": "persian", "gap": 0.55, "orders": [[0.10, -0.02, "ta.cm"], [0.03, 0.04, "gilt.2"]], "niche": {"back": "ta.cm", "hood": ["gn.cm", "ta.cm"], "edge": "gilt.2", "deep": 0.13, "tiers": 4, "cells": 5, "floor": "trav"}}],
		"corn": {"honey": ["ta.cm", "gn.cm", "ta.cm"], "edge": "gilt.2", "tiers": 3, "wide": 0.42, "hi": 0.30, "out": 0.20},
		"ceil": {"k": "coffer", "keys": ["wal", "beam.k", "wal", "gilt.2"], "cell": 1.16, "deep": 0.40}}, {"win": win})
	Sets.niches(z, r, func(j: int, _op: Dictionary) -> void:
		k.put(Parts.jar(k, [1.05, 0.8, 0.95][j % 3], "gz.cm", "gz.cm"), Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(0, 0, -0.33))))
	# the sun, piece by piece: through the garden's arches by the two tall windows, and over the loggia's roof by the three small ones
	var lo := Vector3(-16.8, 0.0, 17.2)
	var hi := Vector3(-4.6, 7.6, 26.0)
	var way := Basis(Vector3.UP, PI * 0.5)
	z.glass_sun("Flame", Transform3D(way, Vector3(-17.1, 2.45, 24.8)), 1.7, 3.4, "gl_flame", 170.0, lo, hi, {"k": 0.0018, "sat": 2.6, "mean": Color(1.0, 0.60, 0.28), "back": 0.6, "back_r": 7.0, "floor": 0.0})
	z.glass_sun("River", Transform3D(way, Vector3(-17.1, 2.45, 19.0)), 1.7, 3.4, "gl_river", 170.0, lo, hi, {"k": 0.0018, "sat": 2.6, "mean": Color(0.50, 0.74, 1.0), "back": 0.6, "back_r": 7.0, "floor": 0.0})
	z.glass_sun("Over", Transform3D(way, Vector3(-17.1, 6.88, 21.6)), 7.4, 1.15, "gl_orosi", 84.0, lo, hi, {"k": 0.0013, "sat": 2.8, "mean": Color(1.0, 0.78, 0.52), "back": 0.5, "back_r": 8.0, "floor": 0.0})
	Sets.hung(z, r, "wheel", 0.0, 0.0, 7.8, 4.1, 1.5, 9.0, {"r": 1.05, "n": 18, "shadow": true})
	var o := {"base": "wal", "bed": "vt.#2a1520", "cushions": ["da.#5a1f33", "vt.#2a1520", "da.#8a6a3c"], "roll": "da.#5a1f33", "d": 0.92}
	Sets.seat(z, r, 0, 1.7, 5.9, o)
	Sets.seat(z, r, 0, -5.9, -1.7, o)
	Sets.seat(z, r, 1, -4.2, -0.9, o)
	Sets.seat(z, r, 2, -5.9, -1.8, o)
	for q: Array in [[4.9, -0.6, 0.3], [-4.9, 3.3, 1.2]]:
		z.prop("xanadu_court_birdcage", Rooms.p3(r, q[0], 0, q[1]), q[2], 1.1)
	# in the middle water that hardly moves: what comes in by the glass lies on it too
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 0, 0, 0)))
	k.lathe("trav", PackedVector2Array([v2(1.40, 0.0), v2(1.40, 0.05), v2(1.32, 0.08), v2(1.32, 0.08), v2(1.32, 0.31), v2(1.32, 0.31), v2(1.36, 0.34), v2(1.36, 0.38), v2(1.33, 0.40), v2(1.08, 0.40), v2(1.05, 0.38), v2(1.05, 0.12)]), 48)
	k.lathe("gilt.2", PackedVector2Array([v2(1.322, 0.285), v2(1.332, 0.292), v2(1.322, 0.300)]), 48)
	k.flat("wa.black", Cd.ring(48, 1.06), 0.33)
	k.lathe("trav", PackedVector2Array([v2(0.17, 0.30), v2(0.14, 0.36), v2(0.06, 0.42), v2(0.045, 0.62), v2(0.07, 0.66), v2(0.30, 0.74), v2(0.36, 0.80), v2(0.355, 0.82), v2(0.30, 0.79), v2(0.0, 0.76)]), 32)
	k.flat("wa.black", Cd.ring(32, 0.335), 0.805)
	k.sol_cyl(Vector3(0, 0.2, 0), 1.36, 0.42)
	k.pop()
	z.probe(Vector3(-10.7, 4.0, 21.6), Vector3(12.4, 8.4, 9.0), {"box": true, "interior": true, "off": Vector3(1.0, -1.0, 1.0)})
	z.thing({"id": "waiting.panes", "p": Vector3(-16.4, 2.0, 24.2), "kind": "look"})
	z.thing({"id": "waiting.fountain", "p": Rooms.p3(r, 0, 0.9, 0), "kind": "look"})


# ------------------------------------------------------------------ behind it all
const PLAIN := {"floor": {"key": "cu.#6b655c"}, "bands": [[0.0, 0.12, "cu.#4a4640"], [0.12, 1.15, "lime"], [1.15, 1.21, "pt.ox"], [1.21, 99.0, "lime"]], "door": {"s": {"orders": [[0.09, -0.03, "beam.k"]], "rev": "beam.k"}, "secret": {"rev": "beam.k"}, "h": {"rev": "beam.k"}},
	"ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.3, "board": "wd.#8d8168"}}
const HALVES := [[-24.98, -9.4, "lw.#6e2f28"], [-9.4, 5.6, "lw.#264a70"], [5.6, 16.6, "lw.#2c5a42"], [16.6, 25.98, "lw.#8a6a38"]]      # from where to where: the tent, the tiles, the cabinet, the glass
static func _gone(ops: Array, L: float) -> Array:
	var out: Array = []
	for op: Dictionary in ops:
		if float(op.get("y", 0.0)) < 1.1:
			out.append(Vector2(float(op["s"]) - L * 0.5 - Rooms.half(op) - 0.10, float(op["s"]) - L * 0.5 + Rooms.half(op) + 0.10))
	return out


static func _behind(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "waiting.back", PLAIN)
	# (behind which room one is, in the dark and with a tray: the lime of the wall's lower half says it)
	for q: Array in HALVES:
		for e in 2:
			Sets.on(z, r, 3 if e == 0 else 1, func(L: float) -> void:
				var way := -1.0 if e == 0 else 1.0      # (the west wall is read from the south to the north)
				var a: float = way * (float(q[0]) - 0.5)
				var b: float = way * (float(q[1]) - 0.5)
				var ops: Array = r["walls"][3 if e == 0 else 1]["ops"]
				for run: Vector2 in Cd._sub([Vector2(minf(a, b), maxf(a, b))], _gone(ops, L)):
					k.quad(q[2], Vector3(run.x, 0.12, 0.004), Vector3(run.y, 0.12, 0.004), Vector3(run.y, 1.15, 0.004), Vector3(run.x, 1.15, 0.004), Vector3.BACK))
	# (the hollow of the Tile Room's spring is deeper than the wall is thick: its back stands out into the corridor, limed like the rest)
	var pier := PackedVector2Array([v2(-0.62, -3.75), v2(0.0, -3.30), v2(0.0, -0.70), v2(-0.62, -0.25)])
	for q: Array in [[0.0, 0.12, "cu.#4a4640", 0.012], [0.12, 1.15, "lime", 0.0], [1.15, 1.21, "pt.ox", 0.004], [1.21, 3.6, "lime", 0.0]]:
		k.prism(q[2], Cd.inset(pier, -float(q[3])), q[0], q[1], {"bot": false, "top": false})
	var hull := PackedVector3Array()
	for p in pier:
		hull.append_array(PackedVector3Array([Vector3(p.x, 0.0, p.y), Vector3(p.x, 3.6, p.y)]))
	k.sol_hull(hull)
	for j in 6:
		Sets.arm(z, r, 1, -21.0 + 8.4 * j, 2.15, 0.8, 6.0, {"key": "iron", "role": {}})
	Sets.shelves(z, r, 1, -23.6, -20.4, 2.1, ["cloth", "tea"], {"d": 0.34, "wood": "wal"})
	Sets.shelves(z, r, 1, 10.4, 14.4, 2.1, ["plate", "lamps", "jars"], {"d": 0.34, "wood": "wal"})
	for q: Array in [[-0.95, -8.6], [-0.95, 4.4], [-0.95, 14.6]]:
		z.prop("xanadu_common_stool", Rooms.p3(r, q[0], 0, q[1]), 0.3)
	for q: Array in [[0, "xanadu_common_robe_rack", 1.0, -24.2, 0.0]]:
		z.prop(q[1], Rooms.p3(r, q[2], 0, q[3]), q[4])
	# the board of bells: a bell for every room, a tongue of its own stuff on each
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.bx("wal", -2.6, 1.5, 0.0, 0.2, 2.2, 0.03, 0.006, "n")
		for j in 9:
			var x := -2.45 + 0.31 * j
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 2.02, 0.10)))
			k.lathe("brass", PackedVector2Array([v2(0.055, -0.11), v2(0.045, -0.08), v2(0.03, -0.02), v2(0.0, 0.0)]), 14)
			k.tube(["felt.b", "vt.nv", "vt.dg", "vt.#2a1520", "rope", "leath", "vt.ox", "felt.w"][j % 8], PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, -0.30, 0)]), 0.007, 6)
			k.pop())
	z.thing({"id": "waiting.bells", "p": Vector3(2.0, 1.8, -0.8), "kind": "use"})
	z.probe(Vector3(0.8, 1.8, 0.5), Vector3(3.0, 4.0, 51.4), {"box": true, "interior": true})

	# the ushers' own room: what they know, and where they sit down
	var u := Rooms.dress(z, "waiting.ushers", PLAIN)
	z.prop("xanadu_works_scribe_desk", Rooms.p3(u, -5.2, 0, 1.0), PI * 0.5)
	z.prop("xanadu_works_scribe_desk", Rooms.p3(u, -5.2, 0, 3.6), PI * 0.5)
	z.prop("xanadu_common_robe_rack", Rooms.p3(u, 0.0, 0, -5.7), 0.0)
	z.prop("xanadu_common_robe_rack", Rooms.p3(u, 2.2, 0, -5.7), 0.0)
	z.prop("xanadu_common_relic_case", Rooms.p3(u, 7.6, 0, -4.0), -PI * 0.5)
	z.prop("xanadu_common_tea_copper", Rooms.p3(u, 7.4, 0, 1.0), -PI * 0.5)
	Sets.carpet(z, u, "kl.brown", 3.0, 4.6, 2.0, 1.0, 0.0, "rp.#2a1a14")
	z.prop("xanadu_court_table", Rooms.p3(u, 2.0, 0, 1.0), PI * 0.5)
	for j in 6:
		z.prop("xanadu_common_stool", Rooms.p3(u, 2.0 + (1.15 if j % 2 == 0 else -1.15), 0, -0.4 + 1.3 * (j / 2)), 0.4 * j)
	for j in 3:
		z.prop("xanadu_court_pallet", Rooms.p3(u, -6.9 + 2.0 * j, 0, -4.9), 0.0)
	Sets.shelves(z, u, 2, -8.0, -4.2, 2.2, ["books", "scrolls", "tea"], {"wood": "wal"})
	Sets.hung(z, u, "glass", 2.0, 1.0, 5.0, 2.5, 1.7, 9.0, {"role": {}, "shadow": true, "key": "iron"})
	Sets.hung(z, u, "glass", -5.2, 2.2, 5.0, 2.6, 1.2, 7.0, {"role": {}, "key": "iron"})
	z.probe(Rooms.p3(u, 0, 2.5, 0), Vector3(17.2, 5.6, 13.2), {"box": true, "interior": true})
	z.thing({"id": "waiting.rules", "p": Rooms.p3(u, -5.2, 1.0, 1.0), "kind": "read"})

	# the head of the back stair: thirty-three steps of it are in this wall's thickness, the last eight in the lamp room
	var s := Rooms.rec(z, "waiting.stair")
	var hole := Sets.well(v2(12.0, -7.459), v2(0, 1), 1.8, 5.634, 9.659, 2.6)
	Rooms.floor_(z, s, {"key": "cu.#6b655c", "wells": [hole]})
	Rooms.walls(z, s, PLAIN)
	Rooms.ceiling(z, s, s["poly"], 5.0, PLAIN["ceil"])
	Sets.flight(z, Vector3(12.0, 0.0, -7.459), v2(0, 1), 1.8, 5.634, 9.659, {"key": "cu.gy", "wall": "lime", "head": 2.6})
	Sets.well_rail(z, hole, 0.0)
	Sets.hung(z, s, "glass", 0.0, -2.0, 5.0, 2.2, 1.7, 10.0, {"role": {}, "key": "iron"})
	Sets.shelves(z, s, 0, -7.9, -3.0, 2.4, ["lamps", "jars", "cloth"], {"wood": "wal"})
	Sets.shelves(z, s, 0, 3.2, 8.0, 2.4, ["cloth", "jars"], {"wood": "wal"})
	z.prop("xanadu_common_workbench", Rooms.p3(s, 6.8, 0, 2.0), -PI * 0.5)
	z.prop("xanadu_common_tool_rack", Rooms.p3(s, 8.1, 0, -1.2), -PI * 0.5)
	z.probe(Rooms.p3(s, 0, 2.5, 0), Vector3(17.2, 5.6, 12.0), {"box": true, "interior": true})
	# the silver room: it is counted every night, and is never the same
	_silver(z, k)


## Twelve hundred and twelve spoons, on two walls: each lies on two pins of its own, a hair further turned than its neighbour, so that any gap shows from the door. The thirteenth
## that the book has since last year has no place there, and lies on the table
const SPOONS := [101, 6]      # to a wall: so many in a row, so many rows
static func _silver(z: Node3D, k: Cd) -> void:
	var v := Rooms.dress(z, "waiting.silver", {"floor": {"key": "floorw"}, "bands": [[0.0, 0.14, "wal"], [0.14, 3.62, "lw.#5a2622"], [3.62, 3.70, "wal", 0.04], [3.70, 99.0, "lw.#cdbb98"]], "door": PLAIN["door"], "ceil": PLAIN["ceil"]})
	_spoon(k)
	for e in 2:
		Sets.on(z, v, 0 if e == 0 else 2, func(_L: float) -> void:
			# below, drawers; over them the cloth, wine red, in a frame of walnut, and the spoons on it
			for q in 10:
				k.put(Holds.shut(k, "drawers", {"w": 1.62, "d": 0.50, "h": 0.94, "of": "wal", "trim": "silv", "cols": 2, "rows": 4}), Transform3D(Basis.IDENTITY, Vector3(-7.425 + 1.65 * q, 0.0, 0.26)))
			k.sol_box(-8.26, 0.0, 0.0, 8.26, 0.94, 0.52)
			k.bx("vt.#40101a", -8.24, 1.06, 0.0, 8.24, 3.50, 0.022, 0.0, "n")
			for y: float in [1.02, 3.50]:
				k.bx("wal", -8.30, y, 0.0, 8.30, y + 0.06, 0.055, 0.008, "n")
			for x: float in [-8.30, 8.24]:
				k.bx("wal", x, 1.02, 0.0, x + 0.06, 3.56, 0.055, 0.008, "n")
			for row in SPOONS[1]:
				for q in SPOONS[0]:
					var a := 0.92 * sin(q * 0.187 + row * 0.62 + (0.0 if e == 0 else 2.1)) * cos(row * 0.23 + 0.2)
					var at := Vector3(-8.08 + 16.16 * q / (SPOONS[0] - 1), 1.265 + 0.405 * row, 0.040)
					k.put("spoon", Transform3D(Basis(Vector3.BACK, a).scaled(Vector3.ONE * 1.42), at)))
	# what is larger than a spoon
	Sets.shelves(z, v, 3, -5.7, -1.0, 2.9, ["plate", "jars", "plate"], {"n": 5, "wood": "wal"})
	Sets.shelves(z, v, 3, 1.2, 5.7, 2.9, ["plate", "plate", "jars"], {"n": 5, "wood": "wal"})
	# the one too many, on a cloth of its own
	var o := Rooms.p3(v, -2.0, 0.817, 0.0)      # (on the western table)
	k.push(Transform3D(Basis(Vector3.UP, 0.3), o))
	k.put(Parts.rug(k, "vt.#40101a", 0.42, 0.42), Transform3D(Basis.IDENTITY, Vector3(0, 0.002, 0)))
	k.put("spoon", Transform3D((Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.5)).scaled(Vector3.ONE * 1.42), Vector3(0, 0.026, 0)))
	k.pop()
	z.thing({"id": "waiting.spoon", "p": o, "kind": "look", "reach": 2.2})
	z.thing({"id": "waiting.spoons", "p": Rooms.p3(v, -1.5, 2.2, -5.7), "kind": "look", "reach": 4.0})
	for x: float in [-2.4, 2.4]:
		z.prop("xanadu_court_table", Rooms.p3(v, x, 0, 0), 0.0, 1.0, {"lacquer": "wal"})
	for e in 2:      # a long lamp behind the cornice over either wall: it is by the shine that one counts them
		var side := -1.0 if e == 0 else 1.0
		z.area(Rooms.p3(v, 0.0, 3.95, side * 5.05), Vector3(0.0, -0.80, side * 0.60), 15.6, 0.22, Color(1.0, 0.90, 0.74), 3.3, 5.0, {"gi": 1.6, "spec": 1.0, "fog": 0.0})
	for j in 6:
		z.prop("xanadu_common_stool", Rooms.p3(v, -3.4 + 1.36 * j, 0, 1.1 if j % 2 == 0 else -1.1), 0.7 * j)
	z.prop("xanadu_court_strongbox", Rooms.p3(v, 7.7, 0, -2.6), -PI * 0.5)
	z.prop("xanadu_court_strongbox", Rooms.p3(v, 7.7, 0, 0.0), -PI * 0.5)
	z.prop("xanadu_court_ledger_chest", Rooms.p3(v, 7.7, 0, 2.6), -PI * 0.5)
	for q: Array in [[-5.2, 1.5], [0.0, 2.6], [5.2, 1.5]]:
		Sets.hung(z, v, "wheel", q[0], 0.0, 5.0, 2.0, q[1], 9.5, {"role": {}, "key": "silv", "r": 0.62, "n": 8, "shadow": q[0] == 0.0})
	z.probe(Rooms.p3(v, 0, 2.5, 0), Vector3(17.2, 5.6, 12.0), {"box": true, "interior": true})
	z.thing({"id": "waiting.silver", "p": Rooms.p3(v, 7.4, 0.9, 2.6), "kind": "read"})


## a table spoon: its bowl's middle in the origin, its handle up, and its hollow to +z
static func _spoon(k: Cd) -> void:
	if k.has_part("spoon"):
		return
	var p := k.piece("spoon", 26.0)
	var rows: Array = []
	for i in 6:      # the bowl
		var t := i / 5.0
		var row := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			row.append(Vector3(cos(a) * 0.0215 * t, sin(a) * 0.0290 * t * (1.0 - 0.10 * sin(a)), 0.0085 * (t * t - 1.0)))
		rows.append(row)
	p.sheet("silv", rows, true, 1.0, true)
	var back: Array = []
	for i in 7:      # the handle, broadest at its end
		var t := i / 6.0
		var w := lerpf(0.0042, 0.0030, t) + 0.0062 * smoothstep(0.62, 0.92, t) * (1.0 - 0.7 * smoothstep(0.94, 1.0, t))
		var y := 0.027 + 0.112 * t
		var zz := 0.0 + 0.010 * sin(PI * t) - 0.004 * t
		back.append(PackedVector3Array([Vector3(-w, y, zz), Vector3(-w * 0.4, y, zz + 0.0022), Vector3(w * 0.4, y, zz + 0.0022), Vector3(w, y, zz)]))
	p.sheet("silv", back, false, 1.0, true)
	for q: Vector2 in [Vector2(-0.013, 0.036), Vector2(0.013, 0.036)]:      # the two pins it hangs on by the shoulders of its bowl
		p.tube("brass", PackedVector3Array([Vector3(q.x, q.y, -0.018), Vector3(q.x, q.y, 0.006)]), 0.0016, 5, true)


## the way up to the hall's west gallery: a stair about a well, twelve metres of white and one long lamp
static func _ledge(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "waiting.ledge", {"floor": {"key": "cal", "border": [[0.4, "porph"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, "porph"], [0.2, 1.5, "gg.#5a2439"], [1.5, 1.6, "gilt.2"], [1.6, 9.6, "lw.#6b3046"], [9.6, 10.6, "gg.#5a2439"], [10.6, 99.0, "ta.#2a2034"]],
		"wall": [], "corn": {"steps": ["ta.#2a2034", "ta.#20182a"], "n": 3, "dx": 0.18, "dy": 0.2, "gold": "gilt"},
		"ceil": {"k": "flat", "key": "nstar", "border": [[0.3, "gilt"]]}})
	# three flights round the room to a landing at nine metres, by the gallery's door (22.7, 17.36). Each flight ends exactly at the edge of its landing
	var key := "cal"
	var w := 1.5
	var open := {"key": key, "nose": "gilt.2", "open": true, "soffit": "ta.wh", "line": "gilt"}
	Sets.flight(z, Vector3(18.7, 3.0, 25.1), v2(-1, 0), w, 3.0, 6.0, open)
	k.sb(key, 18.7, 2.7, 24.1, 20.4, 3.0, 25.95, 0.0)
	Sets.flight(z, Vector3(19.6, 6.0, 17.9), v2(0, 1), w, 3.0, 6.2, open)
	k.sb(key, 18.7, 5.7, 15.2, 20.4, 6.0, 17.9, 0.0)
	Sets.flight(z, Vector3(12.2, 9.0, 16.0), v2(1, 0), w, 3.0, 6.5, open)
	k.sb(key, 10.6, 8.7, 15.2, 12.2, 9.0, 18.5, 0.0)
	k.sb(key, 12.2, 8.7, 16.76, 20.38, 9.0, 18.5, 0.0)
	# their undersides, which is what one sees of them for as long as one waits: boards, painted with a vine between gilt lines
	for q: Array in [[18.7, 24.1, 20.36, 25.95, 2.7], [18.7, 15.2, 20.36, 17.9, 5.7], [10.6, 15.2, 12.2, 18.5, 8.7], [12.2, 16.76, 20.36, 18.5, 8.7]]:
		var slab := Cd.rect2(q[0], q[1], q[2], q[3])
		var y := float(q[4]) - 0.012
		var a1 := Cd.inset(slab, 0.16)
		var a2 := Cd.inset(slab, 0.20)
		k.band("wd.#3a1a26", slab, a1, y, false)
		k.band("gilt", a1, a2, y - 0.004, false)
		k.flat("fs.#2c4a58", a2, y, false)
		var g := 0.018
		for e: Array in [[slab[0].x - g, slab[0].y - g, slab[2].x + g, slab[0].y], [slab[0].x - g, slab[2].y, slab[2].x + g, slab[2].y + g], [slab[0].x - g, slab[0].y, slab[0].x, slab[2].y], [slab[2].x, slab[0].y, slab[2].x + g, slab[2].y]]:
			k.bx("gilt.2", e[0], float(q[4]) - 0.012, e[1], e[2], float(q[4]) + 0.035, e[3], 0.004)
	# what holds it up
	for q: Array in [[16.0, 24.45, 1.36], [18.85, 24.25, 2.7], [18.95, 21.0, 4.22], [18.85, 17.75, 5.7], [15.6, 16.62, 7.12], [12.3, 18.35, 8.7], [15.6, 18.35, 8.7]]:
		k.put(k.column("flute", q[2], 0.12, {"key": "porph", "gold": "gilt.2", "name": "led_%d" % roundi(float(q[2]) * 10)}), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.13, q[2])
	for q: Array in [[Vector3(12.7, 0.0, 24.42), Vector3(18.7, 3.0, 24.42)], [Vector3(18.92, 3.0, 24.1), Vector3(18.92, 6.0, 17.9)], [Vector3(18.77, 6.0, 17.85), Vector3(18.77, 6.0, 16.72)], [Vector3(18.7, 6.0, 16.68), Vector3(12.2, 9.0, 16.68)],
			[Vector3(12.25, 9.0, 16.83), Vector3(20.3, 9.0, 16.83)], [Vector3(10.65, 9.0, 18.43), Vector3(20.3, 9.0, 18.43)], [Vector3(10.67, 9.0, 15.3), Vector3(10.67, 9.0, 18.43)]]:
		k.parapet("cal", "ja.g", PackedVector3Array([q[0], q[1]]), 0.95, {"gold": "gilt", "bay": 1.0})
	# one long lamp: nine stars on nine cords, turning down the well
	for j in 9:
		var a := 0.9 * j
		Sets.hung(z, r, "star", 1.0 + 0.95 * cos(a), 1.6 + 0.95 * sin(a), 12.0, 2.6 + 0.86 * j, [1.4, 0.0, 0.0, 0.0, 1.3, 0.0, 0.0, 0.0, 1.2][j], 10.0, {"r": 0.20 + 0.03 * (j % 3), "role": {}})
	for q: Array in [[0, -4.6, "tp.ice"], [0, 0.2, "tp.damsel"], [3, 0.0, "tp.dome2"]]:
		Sets.on(z, r, q[0], func(_L: float) -> void: k.put(Parts.hanging(k, z.mats.call("pic", q[2], 3.9, 2.6), 3.9, 2.6, "gilt"), Transform3D(Basis.IDENTITY, Vector3(q[1], 4.2, 0.0))))
	z.prop("xanadu_court_statue", Rooms.p3(r, -5.6, 0, -3.4), PI * 0.75)
	z.prop("xanadu_court_bookcase", Rooms.p3(r, -8.0, 0, 3.0), PI * 0.5)
	z.probe(Rooms.p3(r, 0, 6.0, 0), Vector3(17.2, 12.4, 11.0), {"box": true, "interior": true})
