extends RefCounted
## THE ORNAMENT OF THE HOUSE OF THE NINTH SPOKE (PLAN.md, section 2): what the Sanctum's mason (sanctum/sn_kit.gd) is asked for in this house, and in
## no other. Tibet gives the eaves, the clothed columns and the bow brackets; the Mughals the pierced screens; Persia the stepped niches; the cholets the
## ceilings, a wheel in steps, each lit from its own cove. Every function takes a kit; one that says "part" makes it once and gives its name.
##   Law 3: what comes in a row comes in eight, and the ninth is different.   Law 4: a wheel's spokes are straight and reach the rim.

const Kit := preload("res://sanctum/sn_kit.gd")


# ------------------------------------------------------------------ small tools
## an outline drawn upright (x, y), thick from z0 to z1
static func slab(k: Kit, key: String, poly: PackedVector2Array, z0: float, z1: float, o := {}) -> void:
	var q := PackedVector2Array()
	for p: Vector2 in poly:
		q.append(Vector2(p.x, -p.y))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.prism(key, q, z0, z1, {"top": true, "bot": true}.merged(o, true))
	k.pop()


## a cloth of rows of points whose UV runs 0..1 over all of it (its shader knows how large it is); seen from both sides by its shader
static func cloth(k: Kit, key: String, rows: Array) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var nr := rows.size()
	var m := (rows[0] as PackedVector3Array).size()
	for r in nr:
		var row: PackedVector3Array = rows[r]
		var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		for c in m:
			var du := row[mini(c + 1, m - 1)] - row[maxi(c - 1, 0)]
			var dv := up[c] - dn[c]
			var n := (k.xf.basis * dv.cross(du)).normalized()
			var T := (k.xf.basis * du).normalized()
			b.v.append(k.xf * row[c])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(Vector2(float(c) / (m - 1), float(r) / (nr - 1)))
	for r in nr - 1:
		for c in m - 1:
			var i0 := base + r * m + c
			b.i.append_array(PackedInt32Array([i0, i0 + 1, i0 + m, i0 + 1, i0 + m + 1, i0 + m]))


static func ring(kind: String, h: float, hz := -1.0) -> PackedVector2Array:
	## sixteen points round an outline, always at the same angles, so that any outline can step into any other: sq, di (a square on its corner), oct,
	## star (one square turned on another), circ
	var out := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16.0
		var r := h
		match kind:
			"sq": r = h / maxf(absf(cos(a)), absf(sin(a)))
			"di": r = h * 1.41421 / (absf(cos(a)) + absf(sin(a)))
			"oct": r = h / cos(wrapf(a, -PI / 8.0, PI / 8.0))
			"star": r = h * 1.41421 if j % 2 == 0 else h * 1.08239
		out.append(Vector2(cos(a) * r, sin(a) * r * (1.0 if hz < 0.0 else hz / h)))
	return out


static func _grow(p: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in p:
		out.append(q + q.normalized() * d)
	return out


# ------------------------------------------------------------------ the emblem
## THE TURNED WHEEL, upright, its middle at the origin, facing +z: a broad rim with beads on it, eight straight spokes like blades from the hub to the
## rim, a petal where each arrives; and the ninth, which goes through: an iron sword from below, point up. R: the rim's radius. o: rim, spoke, iron (keys),
## sword (true), thick, beads (true). (Nothing sticks out past the rim like a handle: the first one was a ship's helm)
static func wheel(k: Kit, R: float, o := {}) -> void:
	var rim: String = o.get("rim", "n.gilt")
	var spk: String = o.get("spoke", rim)
	var th: float = o.get("thick", 0.075) * R
	var seg: int = o.get("seg", 56)
	var r0 := R * float(o.get("in", 0.80))      # (where the rim begins; and how slender the spokes and the hub are: 1 as it was carved)
	var slim: float = o.get("slim", 1.0)
	var hs := lerpf(1.0, slim, 0.8)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	var prof := PackedVector2Array()
	for q: Array in [[r0, 0.36], [r0, 0.36], [r0 + R * 0.030, 0.62], [r0 + R * 0.055, 0.40], [r0 + R * 0.055, 0.40], [R * 0.945, 0.40], [R * 0.945, 0.40], [R * 0.97, 0.62], [R, 0.36], [R, 0.36]]:
		prof.append(Vector2(q[0], q[1] * th))
	var back := prof.duplicate()
	back.reverse()
	var all := PackedVector2Array()
	for q: Vector2 in back:      # from the outer edge, over the back, to the inner; and over the front out again
		all.append(Vector2(q.x, q.y))
	for q: Vector2 in prof:
		all.append(Vector2(q.x, -q.y))
	all.append(all[0])
	k.lathe(rim, all, seg)
	var hub := PackedVector2Array([Vector2(0.0, th * 0.95), Vector2(R * 0.055 * hs, th * 0.95), Vector2(R * 0.055 * hs, th * 0.95), Vector2(R * 0.075 * hs, th * 1.25), Vector2(R * 0.11 * hs, th * 1.05), Vector2(R * 0.12 * hs, th * 0.70), Vector2(R * 0.12 * hs, th * 0.70), Vector2(R * 0.17 * hs, th * 0.86), Vector2(R * 0.205 * hs, th * 0.50), Vector2(R * 0.205 * hs, th * 0.50), Vector2(R * 0.205 * hs, -th * 0.50), Vector2(R * 0.205 * hs, -th * 0.50), Vector2(R * 0.12 * hs, -th * 0.9), Vector2(0.0, -th * 1.0)])
	hub.reverse()
	k.lathe(rim, hub, 32)
	k.pop()
	if o.get("beads", true):
		var bd := (0.89 - r0 / R) / 0.09
		var rb := (r0 / R + 1.0) * 0.5
		var nb := "bead_%d_%s_%d" % [roundi(R * 100.0), rim, roundi(bd * 100.0)]
		if not k.has_part(nb):
			k.part(nb, maxf(30.0, R * 40.0)).ball(rim, Vector3.ZERO, R * 0.028 * bd, 7)
		for j in 40:
			var a := TAU * (j + 0.5) / 40.0
			for s: float in [1.0, -1.0]:
				k.put(nb, k.at(Vector3(cos(a) * R * rb, sin(a) * R * rb, s * th * 0.42)))
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		k.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3.ZERO))
		var rows: Array = []
		for q: Array in [[0.17 * hs, 0.030], [0.26, 0.052], [0.36, 0.030], [0.40, 0.046], [0.44, 0.030], [0.60, 0.060], [0.76, 0.038], [0.85, 0.040]]:
			rows.append([q[0], float(q[1]) * slim])
		blade(k, spk, rows, R, th * 0.62)
		for s: float in [1.0, -1.0]:      # the petal it ends in, laid over the rim
			slab(k, rim, Kit.scaled(PackedVector2Array([Vector2(-0.035, 0.76), Vector2(0.035, 0.76), Vector2(0.085, 0.86), Vector2(0.060, 0.94), Vector2(0.0, float(o.get("petal", 1.075))), Vector2(-0.060, 0.94), Vector2(-0.085, 0.86)]), R), minf(s * th * 0.40, s * th * 0.72), maxf(s * th * 0.40, s * th * 0.72))
		k.pop()
	if o.get("sword", true):
		sword(k, R * float(o.get("long", 2.62)), {"iron": o.get("iron", "n.iron"), "grip": o.get("grip", "n.iron"), "at": -R * float(o.get("long", 2.62)) * 0.519, "z": 0.0, "w": R * 0.072 * lerpf(1.0, slim, 0.5), "t": th * 2.7})


## a blade along y with a ridge down both faces: [[how far out, half its width], ...] in measures of R
static func blade(k: Kit, key: String, rows: Array, R: float, t: float) -> void:
	for s: float in [1.0, -1.0]:
		for q: float in [-1.0, 1.0]:
			for j in rows.size() - 1:
				var a := Vector3(q * float(rows[j][1]), rows[j][0], 0.0) * R
				var b := Vector3(q * float(rows[j + 1][1]), rows[j + 1][0], 0.0) * R
				var c := Vector3(0, float(rows[j + 1][0]) * R, s * t * 0.5)
				var d := Vector3(0, float(rows[j][0]) * R, s * t * 0.5)
				var n := (b - a).cross(d - a).normalized()
				if n.z * s < 0.0:
					n = -n
				k.face(key, PackedVector3Array([a, b, c, d]), n)


## a straight broad blade, point up, its pommel at y = at, l long over all
static func sword(k: Kit, l: float, o := {}) -> void:
	var y0: float = o.get("at", 0.0)
	var w: float = o.get("w", l * 0.03)
	var t: float = o.get("t", w * 0.5)
	var z: float = o.get("z", 0.0)
	var hilt := l * 0.17
	var iron: String = o.get("iron", "n.iron")
	var grip: String = o.get("grip", "n.gilt")
	var ys := [y0 + hilt, y0 + hilt + (l - hilt) * 0.72, y0 + l * 0.93, y0 + l]
	var ws := [w * 0.8, w, w * 1.18, 0.0]
	for s: float in [1.0, -1.0]:      # two planes to a side, a ridge between them
		for q: float in [-1.0, 1.0]:
			for j in 3:
				var a := Vector3(q * ws[j], ys[j], z)
				var b := Vector3(q * ws[j + 1], ys[j + 1], z)
				var c := Vector3(0, ys[j + 1], z + s * t * 0.5 * (1.0 if j < 2 else 0.0))
				var d := Vector3(0, ys[j], z + s * t * 0.5)
				var n := (b - a).cross(d - a).normalized()
				if n.z * s < 0.0:
					n = -n
				k.face(iron, PackedVector3Array([a, b, c, d] if j < 2 else [a, b, d]), n)
	k.push(k.at(Vector3(0, 0, z)))
	k.lathe(grip, PackedVector2Array([Vector2(0.0, y0), Vector2(w * 0.35, y0 + hilt * 0.02), Vector2(w * 0.9, y0 + hilt * 0.13), Vector2(w * 0.5, y0 + hilt * 0.24), Vector2(w * 0.42, y0 + hilt * 0.30), Vector2(w * 0.62, y0 + hilt * 0.55), Vector2(w * 0.42, y0 + hilt * 0.80), Vector2(w * 0.6, y0 + hilt * 0.86)]), 12)
	k.bx(grip, -w * 2.0, y0 + hilt * 0.86, -t * 0.7, w * 2.0, y0 + hilt * 1.04, t * 0.7, w * 0.08)
	k.pop()


# ------------------------------------------------------------------ eaves and rafters
static func _rafter(k: Kit, body: String, tip: String, w: float, d: float, far := 46.0) -> String:
	var nm := "raf_%s_%s_%d_%d" % [body, tip, roundi(w * 1000.0), roundi(d * 1000.0)]
	if not k.has_part(nm):
		var p := k.part(nm, far)
		p.bx(body, -w * 0.5, -w * 0.5, -0.02, w * 0.5, w * 0.5, d, w * 0.08, "n")
		p.bx(tip, -w * 0.36, -w * 0.36, d - 0.004, w * 0.36, w * 0.36, d + 0.012, 0.0, "n")
	return nm


## a row of rafter ends from a to b (x, z), sticking out along n, their middles at y; the ninth of every nine has another end
static func rafters(k: Kit, a: Vector2, b: Vector2, n: Vector2, y: float, w: float, d: float, body := "n.lac", tip := "n.giltb", ninth := "n.lacr", gap := 2.1, far := 46.0) -> void:
	var L := a.distance_to(b)
	var m := maxi(1, int(L / (w * gap)))
	var u := (b - a) / L
	var yaw := atan2(n.x, n.y)
	for j in m:
		var p := a + u * (L * (j + 0.5) / m)
		k.put(_rafter(k, body, tip if j % 9 != 4 else ninth, w, d, far), Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, y, p.y)))


## THE BAND UNDER AN EAVE, along a path (x, z): a lath, dyed twigs laid end on, three quarters of it, bosses in them, a tier of rafter ends, a slab. s: its size
## (1: 1.0 m high); o: at (a point on the side it faces), closed, twig, line, foot (the lath under it), tip, boss (metres between two, 0 none), deep (the slab's
## overhang, in s), board, far (60 and more: it is out of doors, its lath is limed white and its rafters' ends are painted)
static func eave(k: Kit, path: PackedVector2Array, y: float, s: float, o := {}) -> void:
	var open := float(o.get("far", 46.0)) >= 60.0
	var twig: String = o.get("twig", "n.twig")
	twig = {"n.twig": "n.ends", "n.twigk": "n.endsk"}.get(twig, twig)
	var line: String = o.get("line", "n.giltb")
	var board: String = o.get("board", "n.lac")
	var tip: String = o.get("tip", "n.tip" if open else "n.giltb")
	var closed: bool = o.get("closed", false)
	var so := {"closed": closed, "at": o.get("at", Vector2.ZERO)}
	if o.has("flip"):
		so["flip"] = o["flip"]
	k.sweep(o.get("foot", "n.lath" if open else line), path, PackedVector2Array([Vector2(0, 0), Vector2(0.105 * s, 0.0), Vector2(0.105 * s, 0.055 * s), Vector2(0.05 * s, 0.055 * s)]), y, so)
	k.sweep(twig, path, PackedVector2Array([Vector2(0.05 * s, 0.055 * s), Vector2(0.085 * s, 0.10 * s), Vector2(0.085 * s, 0.71 * s), Vector2(0.05 * s, 0.755 * s)]), y, so)
	k.sweep(line, path, PackedVector2Array([Vector2(0.05 * s, 0.755 * s), Vector2(0.115 * s, 0.755 * s), Vector2(0.115 * s, 0.80 * s), Vector2(0.06 * s, 0.80 * s)]), y, so)
	var dp: float = o.get("deep", 0.46) * s
	k.sweep(board, path, PackedVector2Array([Vector2(0.06 * s, 0.80 * s), Vector2(0.06 * s, 0.93 * s), Vector2(dp, 0.93 * s), Vector2(dp, 0.965 * s)]), y, so)
	k.sweep(line, path, PackedVector2Array([Vector2(dp, 0.965 * s), Vector2(dp + 0.02 * s, 0.965 * s), Vector2(dp + 0.02 * s, 1.0 * s), Vector2(0.0, 1.0 * s)]), y, so)
	var at: Vector2 = so["at"]
	var m := path.size()
	var d0 := path[1] - path[0]      # (which side it faces is asked once, of the first stretch, as the kit's sweep does: asked of each, the ends of the beams looked inward on every other side of whatever had it outside)
	var sd := -1.0 if Vector2(-d0.y, d0.x).dot(at - (path[0] + path[1]) * 0.5) < 0.0 else 1.0
	for j in (m if closed else m - 1):
		var a := path[j]
		var b := path[(j + 1) % m]
		if a.distance_to(b) < 0.3 * s:
			continue
		var u := (b - a).normalized()
		var n := Vector2(-u.y, u.x) * sd
		rafters(k, a + n * 0.06 * s, b + n * 0.06 * s, n, y + 0.866 * s, 0.105 * s, clampf(dp - 0.15 * s, 0.13 * s, 0.30 * s), board, tip, o.get("ninth", "n.lacr"), o.get("gap", 2.1), o.get("far", 46.0))
		var gap: float = o.get("boss", 1.9)
		if gap > 0.0:
			var L := a.distance_to(b)
			var c := int(L / gap)
			for q in c:
				var p := a + u * (L * (q + 0.5) / c) + n * 0.082 * s
				k.put(boss(k, 0.17, o.get("far", 40.0)), Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)).scaled(Vector3.ONE * s), Vector3(p.x, y + 0.405 * s, p.y)))


## the end board of an eave that stops in the open: at `p` (the band's foot, on the wall's line), looking along `n`; `out` is where the band looks. As large as
## the band's own cut, and a finger thick
static func eave_end(k: Kit, p: Vector3, n: Vector3, s: float, out := Vector3.BACK, deep := 0.46) -> void:
	var o := PackedVector2Array([Vector2(-0.02, 0.0), Vector2(0.110, 0.0), Vector2(0.110, 0.75), Vector2(0.120, 0.755), Vector2(0.120, 0.80), Vector2(deep - 0.07, 0.81), Vector2(deep - 0.07, 0.92), Vector2(deep + 0.03, 0.928), Vector2(deep + 0.03, 1.004), Vector2(-0.02, 1.004)])
	var right := Vector3.UP.cross(n)      # (x to the right of whoever looks at it, y up, z toward them)
	var q := PackedVector2Array()
	var way := 1.0 if right.dot(out) > 0.0 else -1.0
	for c: Vector2 in o:
		q.append(Vector2(c.x * way, c.y) * s)
	if way < 0.0:
		q.reverse()
	k.push(Transform3D(Basis(right, Vector3.UP, n), p))
	slab(k, "n.lac", q, -0.004, 0.022)
	k.pop()


## a gilt boss with the turned wheel on it, on what faces +z (part)
static func boss(k: Kit, r := 0.17, far := 40.0) -> String:
	var plain := far >= 60.0      # (out of doors there are a thousand of them, and nobody comes nearer than six metres)
	var nm := "boss_%d%s" % [roundi(r * 1000.0), "o" if plain else ""]
	if not k.has_part(nm) and plain:
		var p := k.part(nm, far)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([Vector2(r, -0.01), Vector2(r, 0.035), Vector2(r * 0.84, 0.045), Vector2(r * 0.80, 0.020), Vector2(r * 0.26, 0.024), Vector2(0.0, 0.06)]), 14)
		p.pop()
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			var u := Vector3(cos(a), sin(a), 0)
			var v := Vector3(-sin(a), cos(a), 0) * r * 0.055
			p.quad("n.gilt", u * r * 0.2 - v + Vector3(0, 0, 0.040), u * r * 0.2 + v + Vector3(0, 0, 0.040), u * r * 0.84 + v + Vector3(0, 0, 0.040), u * r * 0.84 - v + Vector3(0, 0, 0.040), Vector3.BACK)
		p.bx("n.iron", -r * 0.055, -r * 1.12, 0.03, r * 0.055, r * 1.12, 0.056, 0.0, "n")
	elif not k.has_part(nm):
		var p := k.part(nm, far)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([Vector2(r, 0.0), Vector2(r, 0.03), Vector2(r, 0.03), Vector2(r * 0.84, 0.045), Vector2(r * 0.80, 0.022), Vector2(r * 0.80, 0.022), Vector2(r * 0.30, 0.026), Vector2(r * 0.24, 0.052), Vector2(0.0, 0.06)]), 20)
		p.pop()
		for j in 8:
			p.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0 - PI * 0.5), Vector3.ZERO))
			p.bx("n.gilt", -r * 0.05, r * 0.2, 0.02, r * 0.05, r * 0.84, 0.042, 0.0, "n")
			p.pop()
		p.bx("n.iron", -r * 0.055, -r * 1.12, 0.03, r * 0.055, r * 1.12, 0.056, 0.0, "n")
	return nm


# ------------------------------------------------------------------ frames
## A DOOR'S FRAME on a wall's face (the wall at z 0, the room at +z; the opening w by h, its middle at x 0, its foot at y 0): the black trapezoid of
## Tibet, stepped lines of a cholet inside it, a hood of rafter ends, a cloth. o: hue, hood (true), cloth (true), y (its sill), out (how wide the
## black is at the foot), solid
static func frame(k: Kit, w: float, h: float, o := {}) -> void:
	var hue: String = o.get("hue", "crimson")
	var y0: float = o.get("y", 0.0)
	var hw := w * 0.5
	var out: float = o.get("out", 0.46)
	var up := out * 0.62
	k.push(k.at(Vector3(0, y0, 0)))
	var c := hw - 0.003      # (three millimetres into the opening: flush with the wall's own reveal, or with the gilt line, the two flickered through one another)
	var o0 := PackedVector2Array([Vector2(-hw - out, 0), Vector2(-c, 0), Vector2(-c, h - 0.003), Vector2(c, h - 0.003), Vector2(c, 0), Vector2(hw + out, 0), Vector2(hw + up, h + 0.34), Vector2(-hw - up, h + 0.34)])
	slab(k, "n.lac", o0, -0.02, 0.085, {"bot": false})
	var thru: float = o.get("thru", 0.0)
	if thru > 0.0:      # (where the wall's own opening steps inward behind it: from inside one looked out past its last step, behind the frame, which has no back)
		for s: float in [-1.0, 1.0]:
			k.quad("n.lac", Vector3(s * c, 0, -0.018), Vector3(s * c, 0, -thru), Vector3(s * c, h - 0.003, -thru), Vector3(s * c, h - 0.003, -0.018), Vector3(-s, 0, 0))
		k.quad("n.lac", Vector3(-c, h - 0.003, -0.018), Vector3(c, h - 0.003, -0.018), Vector3(c, h - 0.003, -thru), Vector3(-c, h - 0.003, -thru), Vector3.DOWN)
	var lines := [["n.giltb", 0.0, 0.05, 0.13], ["l." + hue if hue != "none" else "n.ox", 0.05, 0.13, 0.115], ["n.giltb", 0.17, 0.195, 0.10]]
	for q: Array in lines:      # stepped lines round the opening, the nearest to it the proudest
		var a: float = q[1]
		var b: float = q[2]
		var d: float = q[3]
		for s: float in [-1.0, 1.0]:
			k.bx(q[0], minf(s * (hw + a), s * (hw + b)), 0.0, 0.0, maxf(s * (hw + a), s * (hw + b)), h + a, d, 0.006, "n")
		k.bx(q[0], -hw - b, h + a, 0.0, hw + b, h + b, d, 0.006, "n")
	if o.get("hood", true):
		var x := hw + up + 0.10
		var yt := h + 0.34
		k.bx("n.lac", -x, yt, -0.02, x, yt + 0.06, 0.16, 0.008, "n")
		rafters(k, Vector2(-x, 0.02), Vector2(x, 0.02), Vector2(0, 1), yt + 0.13, 0.10, 0.20, "n.lac", "l." + hue if hue != "none" else "n.giltb")
		k.bx("n.lac", -x - 0.03, yt + 0.19, -0.02, x + 0.03, yt + 0.24, 0.26, 0.008, "n")
		rafters(k, Vector2(-x - 0.05, 0.06), Vector2(x + 0.05, 0.06), Vector2(0, 1), yt + 0.31, 0.10, 0.30, "n.lac", "n.giltb")
		k.bx("n.lac", -x - 0.14, yt + 0.37, -0.02, x + 0.14, yt + 0.46, 0.46, 0.012, "n")
		k.bx("n.giltb", -x - 0.15, yt + 0.40, 0.0, x + 0.15, yt + 0.425, 0.475, 0.0, "ntb")
		if o.get("cloth", true):
			valance(k, "h." + hue if hue != "none" else "h.flag", -x - 0.08, x + 0.08, yt + 0.37, 0.27, 0.42)
	k.pop()


## a pleated strip of cloth under an edge, from x0 to x1 at height y, h deep, hung at z
static func valance(k: Kit, key: String, x0: float, x1: float, y: float, h: float, z: float) -> void:
	var L := x1 - x0
	var n := maxi(12, int(L / 0.045))
	var rows: Array = []
	for r in 4:
		var t := r / 3.0
		var row := PackedVector3Array()
		for c in n + 1:
			var u := float(c) / n
			row.append(Vector3(x0 + L * u, y - h * t, z + sin(u * L * 36.0) * 0.020 * (0.35 + 0.9 * t)))
		rows.append(row)
	cloth(k, key, rows)


## A WINDOW: a deep trapezoid frame, the paper behind stepped battens, a hood. On a wall's face as `frame`; o: hue, paper (key), hood, back (how deep the paper stands)
static func window(k: Kit, w: float, h: float, o := {}) -> void:
	frame(k, w, h, {"out": 0.30, "hue": o.get("hue", "none"), "hood": o.get("hood", true), "cloth": o.get("cloth", false), "y": o.get("y", 0.0)})
	var y0: float = o.get("y", 0.0)
	var b: float = o.get("back", 0.10)
	var hw := w * 0.5
	k.quad(o.get("paper", "p.bone"), Vector3(-hw, y0, -b), Vector3(hw, y0, -b), Vector3(hw, y0 + h, -b), Vector3(-hw, y0 + h, -b), Vector3.BACK)
	k.quad(o.get("lattice", "x.step"), Vector3(-hw, y0, -b + 0.03), Vector3(hw, y0, -b + 0.03), Vector3(hw, y0 + h, -b + 0.03), Vector3(-hw, y0 + h, -b + 0.03), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", minf(s * hw, s * (hw + 0.04)), y0, -b - 0.02, maxf(s * hw, s * (hw + 0.04)), y0 + h, 0.02, 0.0, "n")
	k.bx("n.lac", -hw, y0 + h, -b - 0.02, hw, y0 + h + 0.04, 0.02, 0.0, "n")
	k.bx("n.bas.b", -hw - 0.10, y0 - 0.09, -b - 0.02, hw + 0.10, y0, 0.18, 0.01)


## a leaf of a door, w by h, hinged at x 0 and running to +x, black lacquer both sides: bands of iron studs, the hue's lines, a ring held in a mask's teeth
static func leaf(k: Kit, w: float, h: float, hue := "crimson", t := 0.07) -> void:
	var line: String = {"none": "n.ox", "plain": "n.plank"}.get(hue, "l." + hue)
	k.bx("n.lac", 0.0, 0.0, -t * 0.5, w, h, t * 0.5, 0.004)
	for s: float in [-1.0, 1.0]:
		var z := s * t * 0.5
		var n := int(roundf(h / 0.52))
		for j in n:
			var y := h * (j + 0.5) / n
			k.bx("n.iron", 0.02, y - 0.055, minf(z, z + s * 0.012), w - 0.02, y + 0.055, maxf(z, z + s * 0.012), 0.003)
			var m := maxi(3, int(w / 0.19))
			for c in m:
				k.put(_stud(k), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(w * (c + 0.5) / m, y, z + s * 0.012)))
			# the fields between the bands, in the colour of the storey: a black leaf in a black wall is a hole
			var up := h - 0.045 if j == n - 1 else y + h / n - 0.085
			k.bx(line, 0.045, y + 0.085, minf(z, z + s * 0.005), w - 0.045, up, maxf(z, z + s * 0.005), 0.003)
			if j == 0:
				k.bx(line, 0.045, 0.045, minf(z, z + s * 0.005), w - 0.045, y - 0.085, maxf(z, z + s * 0.005), 0.003)
			if j < n - 1:
				k.bx("n.lac", 0.075, y + h * 0.5 / n - 0.008, minf(z + s * 0.005, z + s * 0.009), w - 0.075, y + h * 0.5 / n + 0.008, maxf(z + s * 0.005, z + s * 0.009), 0.0)
		k.put(pull(k), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(w - 0.20, minf(1.18, h * 0.45), z + s * 0.012)))


static func _stud(k: Kit) -> String:
	if not k.has_part("n_stud"):
		var p := k.part("n_stud", 18.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([Vector2(0.032, 0.0), Vector2(0.030, 0.010), Vector2(0.018, 0.022), Vector2(0.0, 0.027)]), 9)
		p.pop()
	return "n_stud"


## the ring one pulls a door by, held in the teeth of a face as large as a hand (part, on what faces +z)
static func pull(k: Kit) -> String:
	if k.has_part("n_pull"):
		return "n_pull"
	var p := k.part("n_pull", 22.0)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.105), Vector3(0, 0, -0.03)))
	var rows: Array = []
	var g: Array = (load("res://black_ninth/bn_masks.gd") as Script).call("grid", "master")
	for r in range(0, g.size(), 6):
		var row := PackedVector3Array()
		for c in range(0, (g[r] as PackedVector3Array).size(), 5):
			row.append(g[r][c])
		rows.append(row)
	p.sheet("n.gilt2", rows, false, -1.0)
	for s: float in [-1.0, 1.0]:
		p.tube("n.gilt2", PackedVector3Array([Vector3(s * 0.50, 0.9, 0.4), Vector3(s * 0.78, 1.3, 0.55), Vector3(s * 0.80, 1.75, 0.5)]), PackedFloat32Array([0.17, 0.12, 0.02]), 6)
	p.pop()
	var pts := PackedVector3Array()
	for j in 19:
		var a := TAU * j / 18.0
		pts.append(Vector3(sin(a) * 0.080, -0.150 + cos(a) * 0.080, 0.075 + 0.012 * cos(a)))
	p.tube("n.iron", pts, 0.011, 6)
	return "n_pull"


# ------------------------------------------------------------------ ceilings
## THE CHOLET'S CEILING: a wheel in steps. steps: [[outline, half size, height of its soffit]] from the outside in; the room's own ceiling joins the
## first. Each step has a lip, a cove behind it lit in the storey's hue (`cove`, a key k.<hue>), and eight ribs that run down all of them to the hub; the
## ninth spoke is the axle and comes through. o: soffits (keys, in turn), lip, rib, hub (radius), axle (how far it hangs down; 0 none), hz (a room's depth over its width), top,
## open (Vector2: no hub but a hole of that radius, whose side goes up so far)
static func ceiling(k: Kit, steps: Array, cove: String, o := {}) -> void:
	var sof: Array = o.get("soffits", ["n.lac", "n.mgilt"])
	var lip: String = o.get("lip", "n.giltb")
	var rib: String = o.get("rib", "n.gilt")
	var hz: float = o.get("hz", 1.0)
	var c: float = o.get("deep", 0.20)
	var lh: float = o.get("lip_h", 0.10)
	var n := steps.size()
	var out := ring(steps[0][0], steps[0][1], float(steps[0][1]) * hz)
	var wash: float = o.get("wash", 0.55)
	for j in n:
		var y: float = steps[j][2]
		if j > 0 and wash > 0.0:      # the light of the cove on the soffit over it, going out toward the middle
			var next: float = float(steps[j + 1][1]) if j < n - 1 else float(o.get("hub", 0.42))
			var w := minf(wash, (float(steps[j][1]) + c - next) * 0.62)
			var far := _grow(out, -w)
			if j < n - 1:      # (never in over the edge of the next step: a star's points come out much farther than its hollows)
				var nx := ring(steps[j + 1][0], steps[j + 1][1], float(steps[j + 1][1]) * hz)
				for q in 16:
					var r := out[q].length()
					far[q] = out[q] * (clampf(r - w, minf(nx[q].length() + 0.02, r), r) / r)
			for q in 16:
				var a := out[q]
				var b := out[(q + 1) % 16]
				k.panel(cove, Vector3(b.x, y, b.y), Vector3(a.x, y, a.y), Vector3(far[q].x, y, far[q].y), Vector3(far[(q + 1) % 16].x, y, far[(q + 1) % 16].y), Vector3.DOWN)
			out = far
		if j < n - 1:
			var inn := ring(steps[j + 1][0], steps[j + 1][1], float(steps[j + 1][1]) * hz)
			var y1: float = steps[j + 1][2]
			var wall := _grow(inn, c)
			k.band(sof[j % sof.size()], out, inn, y, false)
			for q in 16:
				var a := inn[q]
				var b := inn[(q + 1) % 16]
				var a2 := wall[q]
				var b2 := wall[(q + 1) % 16]
				var nn := -((a + b) * 0.5).normalized()
				nn = Vector2(-(b - a).y, (b - a).x).normalized()
				if nn.dot(-(a + b)) < 0.0:
					nn = -nn
				var N := Vector3(nn.x, 0, nn.y)
				k.quad(lip, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + lh, b.y), Vector3(a.x, y + lh, a.y), N)
				k.quad("n.lac", Vector3(a.x, y + lh, a.y), Vector3(b.x, y + lh, b.y), Vector3(b2.x, y + lh, b2.y), Vector3(a2.x, y + lh, a2.y), Vector3.UP)
				# the riser, from behind the lip up to the next soffit; seen from the middle, left to right is against the clock
				k.panel(cove, Vector3(b2.x, y + lh * 0.4, b2.y), Vector3(a2.x, y + lh * 0.4, a2.y), Vector3(a2.x, y1, a2.y), Vector3(b2.x, y1, b2.y), N)
			for q in 8:      # the ribs lie along the odd points, where the outlines come nearest to one another
				var i := q * 2 + 1
				var dir := out[i].normalized()
				var yaw := atan2(-dir.y, dir.x)
				k.push(k.at(Vector3.ZERO, yaw))
				var w := 0.045
				k.bx(rib, inn[i].length() - 0.02, y - 0.055, -w, out[i].length(), y + 0.004, w, 0.012, "t")
				k.bx(rib, inn[i].length() - 0.055, y - 0.055, -w, inn[i].length() + 0.004, y + lh, w, 0.012, "")
				k.pop()
			out = wall
		elif o.has("open"):      # no hub: the last step runs round a hole, and what stands in it is somebody else's floor (S7's: the white room's disc)
			var q: Vector2 = o["open"]      # (its radius, how far up its side goes)
			k.band(o.get("top", sof[j % sof.size()]), out, ring("circ", q.x), y, false)
			k.lathe("n.lac", PackedVector2Array([Vector2(q.x, y), Vector2(q.x, y + q.y)]), 72, 0.0, TAU, true)
			k.lathe(rib, PackedVector2Array([Vector2(q.x - 0.002, y + 0.004), Vector2(q.x + 0.004, y - 0.030), Vector2(q.x + 0.05, y - 0.035), Vector2(q.x + 0.07, y + 0.002)]), 72)
		else:
			var hub: float = o.get("hub", 0.42)
			k.flat(o.get("top", sof[j % sof.size()]), out, y, false)
			k.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, y, 0)))      # hanging: up is down
			k.lathe(rib, PackedVector2Array([Vector2(hub, 0.0), Vector2(hub, 0.06), Vector2(hub, 0.06), Vector2(hub * 0.82, 0.10), Vector2(hub * 0.78, 0.07), Vector2(hub * 0.78, 0.07), Vector2(hub * 0.46, 0.11), Vector2(hub * 0.40, 0.18), Vector2(hub * 0.20, 0.24), Vector2(0.0, 0.26)]), 32)
			k.pop()
			for q in 8:
				var i := q * 2 + 1
				var dir := out[i].normalized()
				k.push(k.at(Vector3.ZERO, atan2(-dir.y, dir.x)))
				k.bx(rib, hub * 0.8, y - 0.05, -0.04, out[i].length(), y + 0.004, 0.04, 0.010, "t")
				k.pop()
			var ax: float = o.get("axle", 1.1)
			if ax > 0.0:
				k.lathe("n.iron", PackedVector2Array([Vector2(0.0, y - ax), Vector2(0.018, y - ax + 0.05), Vector2(0.045, y - ax + 0.34), Vector2(0.045, y - ax + 0.34), Vector2(0.075, y - ax + 0.36), Vector2(0.075, y - ax + 0.41), Vector2(0.032, y - ax + 0.43), Vector2(0.032, y)]), 12)


## A LONG COFFER over an aisle or a table, in steps, each lit from the one before: from x0, z0 to x1, z1 at height y; steps: [[how far in, how far up], ...], each counted
## from the first edge; o: soffits, lip, wheels (how many of the turned wheel in its last field, along the longer way), thick (of theirs)
static func coffer(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float, steps: Array, cove: String, o := {}) -> void:
	var sof: Array = o.get("soffits", ["n.mgilt", "n.lac"])
	var a := Rect2(x0, z0, x1 - x0, z1 - z0)
	var ya := y
	for j in steps.size():
		var b := Rect2(x0, z0, x1 - x0, z1 - z0).grow(-float(steps[j][0]))
		var yb := y + float(steps[j][1])
		var p := a.position
		var e := a.end
		k.panel(cove, Vector3(p.x, ya, e.y), Vector3(p.x, ya, p.y), Vector3(p.x, yb, p.y), Vector3(p.x, yb, e.y), Vector3.RIGHT)
		k.panel(cove, Vector3(e.x, ya, p.y), Vector3(e.x, ya, e.y), Vector3(e.x, yb, e.y), Vector3(e.x, yb, p.y), Vector3.LEFT)
		k.panel(cove, Vector3(p.x, ya, p.y), Vector3(e.x, ya, p.y), Vector3(e.x, yb, p.y), Vector3(p.x, yb, p.y), Vector3.BACK)
		k.panel(cove, Vector3(e.x, ya, e.y), Vector3(p.x, ya, e.y), Vector3(p.x, yb, e.y), Vector3(e.x, yb, e.y), Vector3.FORWARD)
		var ra := PackedVector2Array([p, Vector2(e.x, p.y), e, Vector2(p.x, e.y)])
		var rb := PackedVector2Array([b.position, Vector2(b.end.x, b.position.y), b.end, Vector2(b.position.x, b.end.y)])
		k.band(sof[j % sof.size()], ra, rb, yb, false)
		var lip := PackedVector2Array([Vector2(p.x, p.y), Vector2(p.x, e.y), e, Vector2(e.x, p.y)])
		k.sweep(str(o.get("lip", "n.giltb")), lip, PackedVector2Array([Vector2(0.0, -0.04), Vector2(0.03, -0.03), Vector2(0.03, 0.055), Vector2(0.0, 0.075), Vector2(-0.045, 0.055), Vector2(-0.045, 0.0), Vector2(0.0, -0.04)]), ya, {"closed": true})
		a = b
		ya = yb
	k.flat(str(o.get("field", "n.lac")), PackedVector2Array([a.position, Vector2(a.end.x, a.position.y), a.end, Vector2(a.position.x, a.end.y)]), ya + 0.001, false)
	var n: int = o.get("wheels", 0)
	for j in n:
		var t := (j + 0.5) / n
		var c := a.get_center()
		var at := Vector3(lerpf(a.position.x, a.end.x, t), ya - 0.03, c.y) if a.size.x > a.size.y else Vector3(c.x, ya - 0.03, lerpf(a.position.y, a.end.y, t))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at))
		wheel(k, minf(a.size.x, a.size.y) * 0.44, {"thick": float(o.get("thick", 0.026)), "beads": false, "sword": false, "petal": float(o.get("petal", 1.075))})      # (petal: how far the petals reach, 1 the rim. Seen from below, against a light, what is beyond it is a ship's helm)
		k.pop()


# ------------------------------------------------------------------ columns
## A COLUMN IN ITS CLOTHES (part): a stepped foot, a shaft sheathed in tabs of cloth laid like scales, a pleated collar, a block and two bow brackets that
## open along x. h: the floor to the top of the brackets; r: the shaft; o: a, b (the tabs' keys, row about), span (the upper bracket's length), base
static func column(k: Kit, h: float, r := 0.34, o := {}) -> String:
	var ka: String = o.get("a", "tab.black")
	var kb: String = o.get("b", "tab.ox")
	var wood: String = o.get("wood", "n.lac")      # (in the white room it is white, and its lines are ink)
	var gild: String = o.get("gild", "n.gilt")
	var nm := "col_%d_%d_%s_%s_%s" % [roundi(h * 100.0), roundi(r * 100.0), ka, kb, str(o.get("span", 0))]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var b0 := r * 1.55
	p.bx(o.get("base", "n.bas"), -b0, 0.0, -b0, b0, 0.24, b0, 0.02)
	p.bx(o.get("base", "n.bas"), -b0 * 0.84, 0.24, -b0 * 0.84, b0 * 0.84, 0.36, b0 * 0.84, 0.02)
	p.lathe(gild, PackedVector2Array([Vector2(r * 1.22, 0.36), Vector2(r * 1.30, 0.41), Vector2(r * 1.22, 0.46), Vector2(r * 1.04, 0.49)]), 24)
	var hb := r * 3.6      # what the brackets take
	var yt := h - hb
	p.lathe(wood, PackedVector2Array([Vector2(r, 0.44), Vector2(r * 0.94, yt)]), 20)
	# the scales, from the foot up, each row over the one below it
	var per := 9
	var L := 0.46
	var step := 0.27
	var y0 := 0.50 + L
	var rows := int((yt - 0.95 - y0) / step) + 1
	for j in rows:
		var top := y0 + step * j
		for c in per:
			var am := TAU * (c + 0.5 * (j % 2)) / per
			var g: Array = []
			for a in 5:
				var t := a / 4.0
				var row := PackedVector3Array()
				for q in 5:
					var u := q / 4.0 - 0.5
					var an := am + u * TAU / per * 1.16
					var y := top - t * L * (1.0 - 0.36 * absf(u * 2.0) * smoothstep(0.3, 1.0, t))
					var rr := r * lerpf(1.0, 0.94, y / yt) + 0.014 + 0.050 * t * t + 0.010 * cos(u * PI)
					row.append(Vector3(cos(an) * rr, y, sin(an) * rr))
				g.append(row)
			cloth(p, ka if j % 2 == 0 else kb, g)
	# the collar: pleats under a gilt ring, with a hem of small tassels
	var yc := yt - 0.10
	var g2: Array = []
	for a in 6:
		var t := a / 5.0
		var row := PackedVector3Array()
		for q in 73:
			var an := TAU * q / 72.0
			row.append(Vector3(cos(an), 0, sin(an)) * (r * 1.02 + 0.03 + 0.09 * t + (0.016 + 0.02 * t) * sin(an * 24.0)) + Vector3(0, yc - t * 0.72, 0))
		g2.append(row)
	cloth(p, o.get("collar", "col.ox"), g2)
	p.lathe(gild, PackedVector2Array([Vector2(r * 1.0, yc - 0.03), Vector2(r * 1.22, yc), Vector2(r * 1.26, yc + 0.05), Vector2(r * 1.1, yc + 0.10), Vector2(r * 1.02, yt)]), 24)
	for q in 24:
		var an := TAU * (q + 0.5) / 24.0
		p.lathe_at(gild, Vector2(cos(an), sin(an)) * (r * 1.02 + 0.125), PackedVector2Array([Vector2(0.0, yc - 0.86), Vector2(0.016, yc - 0.84), Vector2(0.008, yc - 0.76), Vector2(0.018, yc - 0.74), Vector2(0.0, yc - 0.71)]), 5)
	brackets(p, yt, hb, r, o.get("span", r * 9.0), wood, o.get("line", "l.crimson"), "n.giltb" if gild == "n.gilt" else gild)
	return nm


## the head of a column from y up: a block, a small bow, a great bow, and the seat of a beam
static func brackets(p: Kit, y: float, h: float, r: float, span: float, wood := "n.lac", line := "l.crimson", gild := "n.giltb") -> void:
	var s := h / 3.6
	p.taper(wood, Kit.cruci(r * 0.95, r * 0.95, 1, r * 0.12), y, Kit.cruci(r * 1.35, r * 1.35, 1, r * 0.12), y + s * 0.62, {"top": true})
	p.bx(gild, -r * 1.42, y + s * 0.62, -r * 1.42, r * 1.42, y + s * 0.74, r * 1.42, 0.008)
	bow(p, y + s * 0.74, span * 0.56, s * 1.15, r * 0.95, wood, line, gild)
	p.bx(gild, -span * 0.29, y + s * 1.89, -r * 1.02, span * 0.29, y + s * 1.99, r * 1.02, 0.008)
	bow(p, y + s * 1.99, span, s * 1.32, r * 1.05, wood, line, gild)
	p.bx(wood, -span * 0.5, y + s * 3.31, -r * 1.12, span * 0.5, y + h, r * 1.12, 0.010)


## one bow of a bracket: flat on top, its underside two curves like a drawn bow with a cloud's lobe at each end; w long, h high, d half its thickness
static func bow(p: Kit, y: float, w: float, h: float, d: float, key: String, line: String, gild := "n.giltb") -> void:
	var up := PackedVector2Array()
	var hw := w * 0.5
	var pts: Array = [[1.0, 1.0], [1.0, 0.72], [0.97, 0.60], [0.90, 0.54], [0.82, 0.56], [0.77, 0.62], [0.72, 0.54], [0.63, 0.42], [0.55, 0.38], [0.48, 0.40], [0.44, 0.30], [0.36, 0.13], [0.26, 0.03], [0.16, 0.0]]
	for q: Array in pts:
		up.append(Vector2(float(q[0]) * hw, y + float(q[1]) * h))
	for j in range(pts.size() - 1, -1, -1):
		up.append(Vector2(-float(pts[j][0]) * hw, y + float(pts[j][1]) * h))
	slab(p, key, up, -d, d)
	for s: float in [-1.0, 1.0]:      # a line of gilt that follows the bow, a line of colour inside it
		for q: Array in [[gild, 0.0, 0.030, 0.014], [line, 0.055, 0.10, 0.008]]:
			for m: float in [-1.0, 1.0]:
				for j in range(1, pts.size() - 1):
					var a := Vector2(float(pts[j][0]) * hw * m, y + float(pts[j][1]) * h)
					var b := Vector2(float(pts[j + 1][0]) * hw * m, y + float(pts[j + 1][1]) * h)
					var a2 := a + Vector2(-m * 0.3, 1.0).normalized() * float(q[2])
					var b2 := b + Vector2(-m * 0.3, 1.0).normalized() * float(q[2])
					a += Vector2(-m * 0.3, 1.0).normalized() * float(q[1])
					b += Vector2(-m * 0.3, 1.0).normalized() * float(q[1])
					var z := s * (d + float(q[3]))
					p.quad(q[0], Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b2.x, b2.y, z), Vector3(a2.x, a2.y, z), Vector3(0, 0, s))


# ------------------------------------------------------------------ light
static func flame(k: Kit, w := 0.045, h := 0.10, key := "flame") -> String:
	var nm := "flame_%d_%d%s" % [roundi(w * 1000.0), roundi(h * 1000.0), key.substr(5).replace(".", "_")]
	if not k.has_part(nm):
		var p := k.part(nm, 60.0)
		k.shadeless(nm)
		p.pid = 0
		p.panel(key, Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, h, 0), Vector3(-w, h, 0), Vector3.BACK, Vector2(0, 1))
	return nm


## a butter lamp: a goblet of old gilt, its butter, its flame (part, and its flame with it: put both by `light_butter`)
static func butter(k: Kit) -> String:
	if not k.has_part("butter"):
		var p := k.part("butter", 30.0)
		p.lathe("n.gilt2", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.034, 0.0), Vector2(0.034, 0.008), Vector2(0.012, 0.022), Vector2(0.010, 0.040), Vector2(0.020, 0.046), Vector2(0.040, 0.066), Vector2(0.046, 0.090), Vector2(0.046, 0.090), Vector2(0.041, 0.090), Vector2(0.036, 0.074), Vector2(0.0, 0.070)]), 12)
		p.lathe("n.wax", PackedVector2Array([Vector2(0.040, 0.080), Vector2(0.0, 0.083)]), 12)
		k.shadeless("butter")      # (nine centimetres of brass right under its own light: its shadow was a black blot as large as a man's hat, on the wall behind every one)
	return "butter"


static func light_butter(k: Kit, p: Vector3, yaw := 0.0, s := 1.0) -> void:
	k.put(butter(k), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p))
	k.put(flame(k, 0.020, 0.062), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), p + Vector3(0, 0.080 * s, 0)))


## a tray of them, n by m, on a stepped stand of black lacquer that faces +z
static func butter_rows(k: Kit, w: float, tiers: int, per: int, o := {}) -> void:
	var d := 0.17
	for t in tiers:
		var y := 0.55 + 0.15 * t
		k.bx("n.lac", -w * 0.5, 0.0 if t == 0 else y - 0.15, -d * t - d, w * 0.5, y, -d * t, 0.006, "b" if t == 0 else "")
		k.bx("n.giltb", -w * 0.5 - 0.004, y - 0.022, -d * t - d + 0.01, w * 0.5 + 0.004, y - 0.004, -d * t + 0.006, 0.0, "nb")
		for j in per:
			var gone: bool = o.get("out", 0) > 0 and (j * 7 + t * 5) % int(o.get("out", 0)) == 0
			var p := Vector3(-w * 0.5 + w * (j + 0.5) / per, y, -d * (t + 0.5))
			if gone:
				k.put(butter(k), k.at(p))
			else:
				light_butter(k, p)
	k.sol_box(-w * 0.5, 0.0, -d * tiers, w * 0.5, 0.55 + 0.15 * (tiers - 1), 0.0)


## A PAPER LANTERN (part), hung from the origin, its cord `drop` long: r across, h high. key: p.lant (red), p.oil
static func lantern(k: Kit, drop := 0.8, r := 0.26, h := 0.62, key := "p.lant") -> String:
	var nm := "lant_%d_%d_%d_%s" % [roundi(drop * 100.0), roundi(r * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)      # (its lamp stands inside it: its hoops and its lid drew rings and fans on every wall, as large as a cart's wheel)
	var y1 := -drop
	var y0 := y1 - h
	var prof := PackedVector2Array()
	for j in 11:
		var t := j / 10.0
		prof.append(Vector2(r * (0.62 + 0.38 * sin(PI * t) ** 0.6), y0 + h * t))
	p.lathe(key, prof, 18)
	for e: Array in [[y1, 1.0], [y0, -1.0]]:
		var y: float = e[0]
		var s: float = e[1]
		var q := PackedVector2Array([Vector2(0.0, y + s * 0.05), Vector2(r * 0.52, y + s * 0.05), Vector2(r * 0.66, y + s * 0.02), Vector2(r * 0.66, y - s * 0.03), Vector2(r * 0.58, y - s * 0.03)])
		if s > 0.0:
			q.reverse()
		p.lathe("n.lac2", q, 18)
		p.lathe("n.giltb", PackedVector2Array([Vector2(r * 0.675, y - 0.008), Vector2(r * 0.675, y + 0.008)]), 18)
	p.tube("n.iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y1 + 0.05, 0)]), 0.007, 5)
	p.lathe("n.gilt", PackedVector2Array([Vector2(0.0, y0 - 0.12), Vector2(0.018, y0 - 0.10), Vector2(0.022, y0 - 0.075), Vector2(0.006, y0 - 0.05)]), 8)
	p.lathe("c.crimson", PackedVector2Array([Vector2(0.0, y0 - 0.34), Vector2(0.026, y0 - 0.335), Vector2(0.018, y0 - 0.15), Vector2(0.0, y0 - 0.115)]), 7)
	return nm


## a lamp of six panes in black lacquer with a little eave, hung from the origin (part). key: the paper
static func hexlamp(k: Kit, drop := 0.8, r := 0.24, h := 0.46, key := "p.oil") -> String:
	var nm := "hexl_%d_%d_%d_%s" % [roundi(drop * 100.0), roundi(r * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)      # (see the lantern's)
	var y1 := -drop
	var y0 := y1 - h
	var hx := PackedVector2Array()
	var h0 := PackedVector2Array()
	var h2 := PackedVector2Array()
	for j in 6:
		var a := TAU * (j + 0.5) / 6.0
		hx.append(Vector2(cos(a), sin(a)) * r)
		h0.append(Vector2(cos(a), sin(a)) * r * 0.76)
		h2.append(Vector2(cos(a), sin(a)) * r * 1.45)
	p.taper(key, Kit.scaled(h0, 0.96), y0, Kit.scaled(hx, 0.96), y1, {"top": false})
	for j in 6:
		p.tube("n.lac", PackedVector3Array([Vector3(h0[j].x, y0 - 0.02, h0[j].y), Vector3(hx[j].x, y1, hx[j].y)]), 0.012, 5)
		var q := (j + 1) % 6
		p.tube("n.giltb", PackedVector3Array([Vector3(h0[j].x, y0, h0[j].y), Vector3(h0[q].x, y0, h0[q].y)]), 0.010, 5)
		p.tube("n.giltb", PackedVector3Array([Vector3(hx[j].x, y1, hx[j].y), Vector3(hx[q].x, y1, hx[q].y)]), 0.010, 5)
		p.tube("n.lac", PackedVector3Array([Vector3(h2[j].x, y1 + 0.05, h2[j].y), Vector3(hx[j].x * 0.7, y1 + 0.075, hx[j].y * 0.7), Vector3(0, y1 + 0.20, 0)]), 0.010, 5)
	p.taper("n.lac", Kit.scaled(h2, 0.98), y1 + 0.02, Kit.scaled(hx, 0.16), y1 + 0.20, {"bot": true})
	p.lathe("n.gilt", PackedVector2Array([Vector2(0.05, y1 + 0.18), Vector2(0.055, y1 + 0.21), Vector2(0.02, y1 + 0.25), Vector2(0.03, y1 + 0.28), Vector2(0.0, y1 + 0.31)]), 8)
	p.tube("n.iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y1 + 0.28, 0)]), 0.006, 5)
	p.lathe("n.gilt", PackedVector2Array([Vector2(0.0, y0 - 0.09), Vector2(0.02, y0 - 0.06), Vector2(0.008, y0 - 0.03), Vector2(0.05, y0 - 0.02)]), 8)
	return nm


## a stone lantern of the avenue (part), 2.1 m high: a stepped foot, a shaft, a small house with a lamp in it, two eaves
static func stonelamp(k: Kit, key := "p.lant") -> String:
	var nm := "stonelamp_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var st := "n.bas"
	p.bx(st, -0.40, 0.0, -0.40, 0.40, 0.16, 0.40, 0.02)
	p.bx(st, -0.31, 0.16, -0.31, 0.31, 0.28, 0.31, 0.02)
	p.taper(st, Kit.cruci(0.20, 0.20, 1, 0.045), 0.28, Kit.cruci(0.145, 0.145, 1, 0.035), 1.02, {})
	p.bx("n.giltb", -0.165, 0.62, -0.165, 0.165, 0.645, 0.165)
	p.taper(st, Kit.cruci(0.15, 0.15, 1, 0.03), 1.02, Kit.cruci(0.31, 0.31, 1, 0.05), 1.16, {"top": true})
	for a in 4:
		var c := Vector2(-0.225 if a % 2 == 0 else 0.225, -0.225 if a < 2 else 0.225)
		p.bx(st, c.x - 0.045, 1.16, c.y - 0.045, c.x + 0.045, 1.56, c.y + 0.045, 0.006)
	p.bx(key, -0.19, 1.16, -0.19, 0.19, 1.56, 0.19, 0.0, "tb")
	for q: Array in [[1.56, 0.44, 0.30, 0.13], [1.72, 0.30, 0.16, 0.12]]:      # an eave: wide and thin at its edge, turned up a little at the corners
		var y: float = q[0]
		var a: float = q[1]
		var b: float = q[2]
		var hh: float = q[3]
		p.bx(st, -a, y, -a, a, y + 0.035, a, 0.008)
		p.taper(st, PackedVector2Array([Vector2(-a, -a), Vector2(a, -a), Vector2(a, a), Vector2(-a, a)]), y + 0.035, PackedVector2Array([Vector2(-b, -b), Vector2(b, -b), Vector2(b, b), Vector2(-b, b)]), y + hh, {"top": true})
		for c in 4:
			var s := Vector2(-1.0 if c % 2 == 0 else 1.0, -1.0 if c < 2 else 1.0)
			p.tube(st, PackedVector3Array([Vector3(s.x * b, y + hh, s.y * b), Vector3(s.x * a * 0.94, y + 0.055, s.y * a * 0.94), Vector3(s.x * a * 1.10, y + 0.10, s.y * a * 1.10)]), PackedFloat32Array([0.02, 0.026, 0.012]), 6)
	p.lathe("n.gilt", PackedVector2Array([Vector2(0.10, 1.84), Vector2(0.11, 1.87), Vector2(0.05, 1.90), Vector2(0.075, 1.96), Vector2(0.05, 2.02), Vector2(0.018, 2.05), Vector2(0.0, 2.14)]), 12)
	p.sol_cyl(Vector3(0, 0, 0), 0.40, 2.0)
	return nm


## a fire in an iron bowl on three legs, r across (its flames with it); 0.95 m to the rim
static func brazier(k: Kit, p: Vector3, r := 0.42, y := 0.85, solid := true) -> void:
	var nm := "brazier_%d_%d" % [roundi(r * 100.0), roundi(y * 100.0)]
	if not k.has_part(nm):
		var q := k.part(nm, 0.0)
		q.lathe("n.iron2", PackedVector2Array([Vector2(0.0, y - r * 0.55), Vector2(r * 0.45, y - r * 0.50), Vector2(r * 0.86, y - r * 0.18), Vector2(r, y), Vector2(r, y), Vector2(r * 1.10, y + 0.02), Vector2(r * 1.10, y + 0.045), Vector2(r * 0.96, y + 0.045), Vector2(r * 0.90, y - 0.02)]), 24)
		q.lathe("g.ember", PackedVector2Array([Vector2(r * 0.92, y - 0.03), Vector2(r * 0.5, y + 0.02), Vector2(0.0, y + 0.05)]), 14)
		for j in 3:
			var a := TAU * j / 3.0 + 0.5
			var d := Vector3(cos(a), 0, sin(a))
			q.tube("n.iron", Kit.bend(PackedVector3Array([d * r * 1.02 + Vector3(0, y + 0.03, 0), d * r * 0.90 + Vector3(0, y * 0.55, 0), d * r * 1.25 + Vector3(0, 0.03, 0), d * r * 1.42 + Vector3(0, 0.02, 0)]), 0.12), 0.020, 7)
		q.tube("n.iron", _circle(r * 0.86, y * 0.42, 18), 0.012, 5)
	k.put(nm, k.at(p))
	for q: Array in [[0.0, 0.0, 1.0], [0.38, 0.25, 0.72], [-0.34, 0.30, 0.66], [0.10, -0.42, 0.78], [-0.28, -0.26, 0.58]]:
		k.put(flame(k, 0.19, 0.62, "flame.b"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2]) * r / 0.42), p + Vector3(float(q[0]) * r, y - 0.02, float(q[1]) * r)))
	if solid:
		k.sol_cyl(p, r * 1.1, y)


static func _circle(r: float, y: float, n: int, c := Vector2.ZERO) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		out.append(Vector3(c.x + cos(a) * r, y, c.y + sin(a) * r))
	return out


# ------------------------------------------------------------------ cloth that hangs
## THE SONG, FALLING (part): a strip of cloth w wide from a rod at height h that turns at the floor and runs out as a sitting mat, `run` metres. key:
## h.red, h.black, h.bone. The rod is at the origin's plane, the mat comes out toward +z
static func scriptfall(k: Kit, m: RefCounted, w: float, h: float, run: float, key := "h.red") -> String:
	var nm := "fall_%s_%d_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0), roundi(run * 100.0)]
	if k.has_part(nm):
		return nm
	var L := h + run
	var mk: String = (load("res://black_ninth/bn_mats.gd") as Script).call("variant", m, key, nm, {"size": Vector2(w, L), "held": clampf((run + 0.9) / L, 0.0, 0.9), "sway": 0.03})
	var p := k.part(nm, 0.0)
	var R := 0.55
	var rows: Array = []
	var n := 30
	for j in n + 1:
		var s := L * j / n
		var y := h - s
		var z := 0.0
		var turn := h - R
		if s > turn:
			var a := minf((s - turn) / R, PI * 0.5)
			y = R - sin(a) * R + 0.022
			z = R - cos(a) * R
			if s > turn + R * PI * 0.5:
				z = R + (s - turn - R * PI * 0.5)
				y = 0.022
		var row := PackedVector3Array()
		for c in 5:
			row.append(Vector3(w * (c / 4.0 - 0.5), y, z))
		rows.append(row)
	cloth(p, mk, rows)
	p.tube("n.lac", PackedVector3Array([Vector3(-w * 0.5 - 0.07, h + 0.02, 0), Vector3(w * 0.5 + 0.07, h + 0.02, 0)]), 0.024, 8, true)
	for s: float in [-1.0, 1.0]:
		p.ball("n.gilt", Vector3(s * (w * 0.5 + 0.09), h + 0.02, 0), 0.036, 8)
	return nm


## a hanging as large as one likes, flat against what is behind it, a rod over it and one in its hem (not a part)
static func hanging(k: Kit, m: RefCounted, key: String, w: float, h: float, o := {}) -> void:
	var nm := "hg_%s_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0)]
	if o.has("mat"):
		nm += "_%x" % (str(o["mat"]).hash() & 0xffff)
	var mk: String = (load("res://black_ninth/bn_mats.gd") as Script).call("variant", m, key, nm, {"size": Vector2(w, h)}.merged(o.get("mat", {}), true))
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		var n: int = o.get("n", 14)
		for j in n + 1:
			var row := PackedVector3Array()
			for c in 7:
				var u := c / 6.0 - 0.5
				row.append(Vector3(w * u, -h * j / n, 0.03 + 0.012 * sin(u * 9.0 + j * 0.4)))
			rows.append(row)
		cloth(p, mk, rows)
		for y: float in [0.0, -h]:
			p.tube("n.lac", PackedVector3Array([Vector3(-w * 0.5 - 0.06, y, 0.03), Vector3(w * 0.5 + 0.06, y, 0.03)]), 0.018, 7, true)
			for s: float in [-1.0, 1.0]:
				p.ball("n.gilt", Vector3(s * (w * 0.5 + 0.075), y, 0.03), 0.028, 7)
	k.put(nm, k.at(o.get("p", Vector3.ZERO), o.get("yaw", 0.0)))


## a line of prayer flags from a to b that hangs through by `sag`; keys: in turn (black, and now and then a thread of colour)
static func flags(k: Kit, a: Vector3, b: Vector3, sag: float, o := {}) -> void:
	var L := a.distance_to(b)
	var gap: float = o.get("gap", 0.62)
	var n := maxi(2, int(L / gap))
	var w: float = o.get("w", 0.46)
	var h: float = o.get("h", 0.40)
	var keys: Array = o.get("keys", ["h.flag"])
	var pts := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		pts.append(a.lerp(b, t) - Vector3(0, 4.0 * sag * t * (1.0 - t), 0))
	k.tube("n.ropek", pts, 0.008, 4)
	for j in n:
		var key: String = keys[j % keys.size()]
		if key == "h.flag":      # (on a line they are printed: the Song, backwards)
			key = "h.pray"
		var nm := "flag_%s_%d" % [key, roundi(w * 100.0)]
		if not k.has_part(nm):
			var p := k.part(nm, 90.0)
			var rows: Array = []
			for r in 4:
				var row := PackedVector3Array()
				for c in 4:
					row.append(Vector3(w * (c / 3.0 - 0.5), -h * r / 3.0, 0.02 * sin(c * 2.0 + r)))
				rows.append(row)
			cloth(p, key, rows)
		var d := pts[j + 1] - pts[j]
		var x := d.normalized()
		var z := x.cross(Vector3.UP).normalized()
		k.put(nm, Transform3D(Basis(x, z.cross(x), z), (pts[j] + pts[j + 1]) * 0.5))


# ------------------------------------------------------------------ openwork, rails, screens
## a lattice panel in a frame: from x0 to x1, y0 to y1 at z, `key` one of x.*
static func screen(k: Kit, key: String, x0: float, y0: float, x1: float, y1: float, z := 0.0, o := {}) -> void:
	k.quad(key, Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), Vector3.BACK)
	var f: float = o.get("frame", 0.05)
	var fk: String = o.get("key", "n.lac")
	for q: Array in [[x0 - f, y0 - f, x0, y1 + f], [x1, y0 - f, x1 + f, y1 + f], [x0, y1, x1, y1 + f], [x0, y0 - f, x1, y0]]:
		k.bx(fk, q[0], q[1], z - f * 0.6, q[2], q[3], z + f * 0.6, 0.005)
	if o.get("solid", false):
		k.sol_box(x0 - f, y0 - f, z - 0.05, x1 + f, y1 + f, z + 0.05)


## a moon gate: a round way through a screen w by h, its middle at `cy`, R its radius (part, at the origin's plane; the foot of the ring is cut by the floor)
static func moongate(k: Kit, w: float, h: float, R: float, cy: float, key := "x.moon") -> String:
	var nm := "moon_%d_%d_%d_%s" % [roundi(w * 100.0), roundi(h * 100.0), roundi(R * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := 64
	p.push(k.at(Vector3.ZERO))
	for j in n:
		var a0 := TAU * j / n
		var a1 := TAU * (j + 1) / n
		var q: Array = []
		for a: float in [a0, a1]:
			var d := Vector2(cos(a), sin(a))
			var lim := INF
			if absf(d.x) > 1e-5:
				lim = minf(lim, w * 0.5 / absf(d.x))
			if d.y > 1e-5:
				lim = minf(lim, (h - cy) / d.y)
			elif d.y < -1e-5:
				lim = minf(lim, cy / -d.y)
			q.append([d * minf(R, lim), d * maxf(lim, minf(R, lim))])
		var i0: Vector2 = q[0][0]
		var o0: Vector2 = q[0][1]
		var i1: Vector2 = q[1][0]
		var o1: Vector2 = q[1][1]
		if i0.distance_to(o0) < 0.001 and i1.distance_to(o1) < 0.001:
			continue
		p.face(key, PackedVector3Array([Vector3(i0.x, i0.y, 0), Vector3(o0.x, o0.y, 0), Vector3(o1.x, o1.y, 0), Vector3(i1.x, i1.y, 0)]), Vector3.BACK)
	p.pop()
	var up := PackedVector3Array()
	var lo := -asin(clampf(cy / R, -1.0, 1.0))
	for j in 57:
		var a := lo + (PI - 2.0 * lo) * j / 56.0
		up.append(Vector3(cos(a) * R, sin(a) * R, 0))
	p.tube("n.lac", up, 0.085, 8)
	p.tube("n.giltb", up, PackedFloat32Array([0.03]) if false else 0.03, 6)
	for s: float in [-1.0, 1.0]:
		var ring2 := PackedVector3Array()
		for v: Vector3 in up:
			ring2.append(Vector3(v.x * 0.985, v.y * 0.985, s * 0.075))
		p.tube("n.giltb", ring2, 0.014, 5)
	for s: float in [-1.0, 1.0]:
		p.bx("n.lac", minf(s * w * 0.5, s * (w * 0.5 - 0.09)), -cy, -0.07, maxf(s * w * 0.5, s * (w * 0.5 - 0.09)), h - cy, 0.07, 0.006)
	p.bx("n.lac", -w * 0.5, h - cy - 0.10, -0.07, w * 0.5, h - cy, 0.07, 0.006)
	p.bx("n.lac", -w * 0.5, -cy, -0.07, -sqrt(maxf(0.0, R * R - cy * cy)), -cy + 0.10, 0.07, 0.006)
	p.bx("n.lac", sqrt(maxf(0.0, R * R - cy * cy)), -cy, -0.07, w * 0.5, -cy + 0.10, 0.07, 0.006)
	return nm


## a rail of black lacquer: posts with a gilt bud, a lattice between them, from a to b (x, z) at the floor y; it keeps one back
static func rail(k: Kit, a: Vector2, b: Vector2, y: float, o := {}) -> void:
	var h: float = o.get("h", 1.05)
	var L := a.distance_to(b)
	var n := maxi(1, int(roundf(L / float(o.get("bay", 1.6)))))
	var u := (b - a) / L
	k.push(Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), Vector3(a.x, y, a.y)))
	for j in n + 1:
		if (j == 0 and o.get("no_first", false)) or (j == n and o.get("no_last", false)):
			continue
		k.put(_post(k, h, o.get("key", "n.lac"), o.get("line", "n.giltb"), o.get("bud", "n.gilt")), k.at(Vector3(L * j / n, 0, 0)))
	k.bx(o.get("key", "n.lac"), 0.0, h - 0.10, -0.045, L, h - 0.02, 0.045, 0.01)
	k.bx(o.get("line", "n.giltb"), 0.0, h - 0.125, -0.02, L, h - 0.105, 0.02)
	k.bx(o.get("key", "n.lac"), 0.0, 0.10, -0.035, L, 0.17, 0.035, 0.006)
	if o.get("fill", "x.step") != "":      # (none: whoever asks for it puts balusters there)
		k.quad(o.get("fill", "x.step"), Vector3(0, 0.17, 0), Vector3(L, 0.17, 0), Vector3(L, h - 0.12, 0), Vector3(0, h - 0.12, 0), Vector3.BACK)
	k.sol_box(0.0, 0.0, -0.06, L, h, 0.06)
	k.pop()


## the rail of a flight: from the foot of its line a to its head b (on the noses of the treads), upright posts, everything else goes up with the stair. o: as rail
static func slope(k: Kit, a: Vector3, b: Vector3, o := {}) -> void:
	var h: float = o.get("h", 1.0)
	var d := Vector2(b.x - a.x, b.z - a.z)
	var L := d.length()
	var s := (b.y - a.y) / L
	var n := maxi(1, int(roundf(L / float(o.get("bay", 1.4)))))
	k.push(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), a))
	for j in n + 1:
		if (j == 0 and o.get("no_first", false)) or (j == n and o.get("no_last", false)):
			continue
		k.put(_post(k, h, o.get("key", "n.lac"), o.get("line", "n.giltb"), o.get("bud", "n.gilt")), k.at(Vector3(L * j / n, s * L * j / n - 0.02, 0)))
	for q: Array in [[o.get("key", "n.lac"), h - 0.10, h - 0.02, 0.045], [o.get("line", "n.giltb"), h - 0.125, h - 0.105, 0.020], [o.get("key", "n.lac"), 0.10, 0.17, 0.035]]:
		var y0: float = q[1]
		var y1: float = q[2]
		var w: float = q[3]
		var up := Vector3(-s, 1, 0).normalized()
		k.quad(q[0], Vector3(0, y1, w), Vector3(L, y1 + s * L, w), Vector3(L, y1 + s * L, -w), Vector3(0, y1, -w), up)
		k.quad(q[0], Vector3(0, y0, w), Vector3(L, y0 + s * L, w), Vector3(L, y0 + s * L, -w), Vector3(0, y0, -w), -up)
		for t: float in [-1.0, 1.0]:
			k.quad(q[0], Vector3(0, y0, t * w), Vector3(L, y0 + s * L, t * w), Vector3(L, y1 + s * L, t * w), Vector3(0, y1, t * w), Vector3(0, 0, t))
			k.quad(q[0], Vector3(L * (t * 0.5 + 0.5), y0 + s * L * (t * 0.5 + 0.5), -w), Vector3(L * (t * 0.5 + 0.5), y0 + s * L * (t * 0.5 + 0.5), w), Vector3(L * (t * 0.5 + 0.5), y1 + s * L * (t * 0.5 + 0.5), w), Vector3(L * (t * 0.5 + 0.5), y1 + s * L * (t * 0.5 + 0.5), -w), Vector3(t, 0, 0))
	k.quad(o.get("fill", "x.step"), Vector3(0, 0.17, 0), Vector3(L, 0.17 + s * L, 0), Vector3(L, h - 0.12 + s * L, 0), Vector3(0, h - 0.12, 0), Vector3.BACK)
	var pts := PackedVector3Array()
	for z: float in [-0.05, 0.05]:
		pts.append_array(PackedVector3Array([Vector3(0, 0, z), Vector3(0, h, z), Vector3(L, s * L, z), Vector3(L, s * L + h, z)]))
	k.sol_hull(pts)
	k.pop()


static func _post(k: Kit, h: float, key: String, line := "n.giltb", bud := "n.gilt") -> String:
	var nm := "post_%d_%s%s" % [roundi(h * 100.0), key, bud if bud != "n.gilt" else ""]
	if not k.has_part(nm):
		var p := k.part(nm, 60.0)
		p.bx(key, -0.075, 0.0, -0.075, 0.075, h + 0.06, 0.075, 0.012)
		p.bx(line, -0.082, h - 0.02, -0.082, 0.082, h + 0.005, 0.082)
		p.lathe(bud, PackedVector2Array([Vector2(0.05, h + 0.06), Vector2(0.06, h + 0.08), Vector2(0.03, h + 0.10), Vector2(0.062, h + 0.145), Vector2(0.055, h + 0.19), Vector2(0.012, h + 0.235), Vector2(0.0, h + 0.26)]), 10)
	return nm


## a niche in steps, as the cholets and the honeycombs of Persia have them: an opening w by h in a wall, with what is behind it. On the wall's face; it goes `d`
## deep; a stepped head; lit from behind its own lip when `cove` names a key
static func niche(k: Kit, w: float, h: float, d: float, o := {}) -> void:
	var hw := w * 0.5
	var back: String = o.get("back", "n.ox")
	var side: String = o.get("side", "n.lac")
	var c := hw - 0.003      # (its lining stands three millimetres inside the hole it is put in: that has a lining of its own)
	k.quad(back, Vector3(-hw, 0, -d), Vector3(hw, 0, -d), Vector3(hw, h, -d), Vector3(-hw, h, -d), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad(side, Vector3(s * c, 0, 0), Vector3(s * c, 0, -d), Vector3(s * c, h, -d), Vector3(s * c, h, 0), Vector3(-s, 0, 0))
	k.quad(side, Vector3(-hw, h - 0.003, 0), Vector3(hw, h - 0.003, 0), Vector3(hw, h - 0.003, -d), Vector3(-hw, h - 0.003, -d), Vector3.DOWN)
	k.quad(o.get("floor", "n.bas"), Vector3(-hw, 0.004, 0), Vector3(hw, 0.004, 0), Vector3(hw, 0.004, -d), Vector3(-hw, 0.004, -d), Vector3.UP)
	var n: int = o.get("steps", 4)
	var rise: float = o.get("rise", w * 0.34)
	for j in n:      # the stepped head: each block a little nearer the middle, set back a little from the one before
		var f := float(j + 1) / (n + 1.0)
		var y := h - rise * (1.0 - float(j) / n)
		var y1 := h - rise * (1.0 - float(j + 1) / n)
		var x := hw * (1.0 - 0.86 * f)
		for s: float in [-1.0, 1.0]:
			k.bx(side, minf(s * hw, s * x), y, -d * 0.55 + 0.02 * j, maxf(s * hw, s * x), y1 + 0.001, 0.0, 0.006, "n")      # (each with its underside: who stands in the niche looks up at them)
			k.bx("n.giltb", minf(s * x, s * (x + 0.022)), y, -0.02, maxf(s * x, s * (x + 0.022)), y1, 0.012, 0.0, "n")
			var x0 := hw * (1.0 - 0.86 * float(j) / (n + 1.0)) if j > 0 else hw
			k.bx("n.giltb", minf(s * x, s * x0), y - 0.022, -0.02, maxf(s * x, s * x0), y, 0.012, 0.0, "n")
	if o.has("cove"):
		k.bx(side, -hw, 0.0, -0.05, hw, 0.09, -0.01, 0.006)
		k.panel(o["cove"], Vector3(-hw, 0.0, -d + 0.004), Vector3(hw, 0.0, -d + 0.004), Vector3(hw, h * 0.8, -d + 0.004), Vector3(-hw, h * 0.8, -d + 0.004), Vector3.BACK)


# ------------------------------------------------------------------ the large members
## A CUSPED ARCH, as the Mughals cut them: a plate in the plane z 0, `t` thick behind it, that fills the head of an opening w wide between its springing (o.spring) and
## its top h, with so many foils (an odd number) cut out of it. o: rise, foils, depth (of a foil), t, line (key of the thread along its edge), side (key), back
static func cusped(k: Kit, key: String, w: float, h: float, o := {}) -> void:
	var hw := w * 0.5
	var y0: float = o.get("spring", h * 0.62)
	var rise: float = o.get("rise", (h - y0) * 0.88)
	var nf: int = o.get("foils", 9)
	var dp: float = o.get("depth", w * 0.045)
	var t: float = o.get("t", 0.16)
	var pts := PackedVector2Array()
	var m := nf * 6
	for j in m + 1:
		var f := PI * j / m
		var b := Vector2(-cos(f) * hw, rise * pow(maxf(sin(f), 0.0), 0.82) * 0.90 + rise * 0.10 * exp(-pow(cos(f) / 0.16, 2.0)))
		var r := b.length()
		pts.append(Vector2(0, y0) + b / r * (r - dp * (1.0 - absf(sin(f * nf)))))
	var edge := func(p: Vector2) -> Vector2:
		var d := p - Vector2(0, y0)
		var q := INF
		if absf(d.x) > 1e-6:
			q = minf(q, (hw + 0.002) / absf(d.x))
		if d.y > 1e-6:
			q = minf(q, (h - y0) / d.y)
		return Vector2(0, y0) + d * maxf(q, 1.0)
	var bk: bool = o.get("back", false)
	for j in m:
		var a := pts[j]
		var b := pts[j + 1]
		var qa: Vector2 = edge.call(a)
		var qb: Vector2 = edge.call(b)
		var poly := PackedVector3Array([Vector3(a.x, a.y, 0), Vector3(qa.x, qa.y, 0)])
		if absf(qa.y - h) > 1e-4 and absf(qb.y - h) < 1e-4:
			poly.append(Vector3(-hw - 0.002, h, 0))
		elif absf(qa.y - h) < 1e-4 and absf(qb.y - h) > 1e-4:
			poly.append(Vector3(hw + 0.002, h, 0))
		poly.append(Vector3(qb.x, qb.y, 0))
		poly.append(Vector3(b.x, b.y, 0))
		k.face(key, poly, Vector3.BACK)
		if bk:
			var q := PackedVector3Array()
			for v: Vector3 in poly:
				q.append(v - Vector3(0, 0, t))
			k.face(key, q, Vector3.FORWARD)
		var n := Vector2(-(b - a).y, (b - a).x).normalized()
		if n.dot(Vector2(0, y0) - a) < 0.0:
			n = -n
		k.quad(o.get("side", key), Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b.x, b.y, -t), Vector3(a.x, a.y, -t), Vector3(n.x, n.y, 0))
	if o.get("line", "n.giltb") != "":
		var l := PackedVector3Array()
		for q: Vector2 in pts:
			l.append(Vector3(q.x, q.y, 0.004))
		k.tube(o.get("line", "n.giltb"), l, o.get("lw", 0.018), 5)
		if bk:
			var l2 := PackedVector3Array()
			for v: Vector3 in l:
				l2.append(v - Vector3(0, 0, t + 0.008))
			k.tube(o.get("line", "n.giltb"), l2, o.get("lw", 0.018), 5)


## one petal of a throne (part): its foot at the origin, w wide and h high, bulging out along +z, its tip rolled over; edged
static func _petal(k: Kit, w: float, h: float, key: String, line: String) -> String:
	var nm := "petal_%d_%d_%s" % [roundi(w * 100.0), roundi(h * 100.0), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var at := func(t: float, u: float) -> Vector3:
		var hw := w * 0.5 * (0.66 + 0.34 * sin(PI * minf(t / 0.50, 1.0) * 0.5)) * pow(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.36) / 0.64, 1.5)), 0.72)
		var out := h * (0.36 * sin(PI * minf(t * 0.86, 1.0)) + 0.20 * pow(t, 5.0))
		return Vector3(u * hw, h * t, out - u * u * h * 0.20 * (1.0 - 0.6 * t))
	var rows: Array = []
	for r in 10:
		var row := PackedVector3Array()
		for c in 9:
			row.append(at.call(r / 9.0, c / 4.0 - 1.0))
		rows.append(row)
	p.sheet(key, rows, false, 1.0, true)
	for g: float in [1.0, 0.62]:      # its edge, and a second line inside it
		var l := PackedVector3Array()
		for j in 25:
			var q := j / 12.0
			var t := (q if q <= 1.0 else 2.0 - q) * (1.0 if g == 1.0 else 0.86)
			var u := (-1.0 if q <= 1.0 else 1.0) * g
			l.append((at.call(t, u) as Vector3) + Vector3(0, 0, 0.012 * h))
		p.tube(line, l, h * (0.026 if g == 1.0 else 0.010), 5)
	return nm


## A LOTUS THRONE, its foot on y 0, its seat at h, r its radius: a ring of petals that turns down, a string of beads, a ring that opens up. o: n, key, line, seat
static func lotus(k: Kit, r: float, h: float, o := {}) -> void:
	var n: int = o.get("n", 16)
	var key: String = o.get("key", "n.lac2")
	var line: String = o.get("line", "n.gilt")
	var w := TAU * r * 0.90 / n * 1.02
	k.lathe("n.lac", PackedVector2Array([Vector2(r * 1.02, 0.0), Vector2(r * 1.02, h * 0.06), Vector2(r * 1.02, h * 0.06), Vector2(r * 0.80, h * 0.12), Vector2(r * 0.76, h * 0.40), Vector2(r * 0.76, h * 0.60), Vector2(r * 0.76, h * 0.92), Vector2(r * 0.74, h), Vector2(r * 0.74, h), Vector2(0.0, h)]), 48)
	var H := h * 0.56
	var up := _petal(k, w, H, key, line)
	for j in n:
		for q: Array in [[float(j), 0.815, 1.0, 0.0], [j + 0.5, 0.765, 1.06, 0.0]]:      # a ring in front, and one that shows between its petals
			var a: float = TAU * float(q[0]) / n
			var d := Vector3(sin(a), 0, cos(a)) * r * float(q[1])
			k.put(up, Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -float(q[3]))).scaled(Vector3.ONE * float(q[2])), d + Vector3(0, h * 0.50, 0)))
			k.put(up, Transform3D((Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI)) * Basis.IDENTITY.scaled(Vector3(1.0, 0.80, 0.9) * float(q[2])), d + Vector3(0, h * 0.47, 0)))      # (the ring that turns down is the same petal on its head)
	var nb := "lbead_%d" % roundi(h * 100.0)
	if not k.has_part(nb):
		k.part(nb, 40.0).ball(line, Vector3.ZERO, h * 0.036, 8)
	var m := int(TAU * r * 0.845 / (h * 0.075))
	for j in m:
		var a := TAU * j / m
		k.put(nb, k.at(Vector3(sin(a) * r * 0.845, h * 0.484, cos(a) * r * 0.845)))
	k.sol_cyl(Vector3.ZERO, r * 0.90, h)


## A VAULT OF HONEYCOMB over a porch, as it is built: tiers of small arched niches, each tier standing out over the one below it with a pointed foot between every two, under a fluted cap. Over a
## half room w wide and d deep behind its front (z 0, the middle of the front the origin), h high. o: tiers [[how far it stands in from the wall, how high it is], ...],
## n (niches a tier; the odd tiers begin with half a one), face, backs (what each tier's niches are lined with), cap, flutes, line
static func honeycomb(k: Kit, w: float, d: float, h: float, o := {}) -> void:
	var tiers: Array = o.get("tiers", [[0.36, 0.60], [0.72, 0.57], [1.06, 0.54], [1.38, 0.50], [1.68, 0.46], [1.96, 0.43], [2.22, 0.40]])
	var n: int = o.get("n", 30)
	var face: String = o.get("face", "n.ganch")
	var backs: Array = o.get("backs", ["n.ox", "n.lac", "n.ox", "n.mgilt", "n.ox", "n.lac", "n.ox"])
	var cap: Array = o.get("cap", ["n.mgilt"])
	var line: String = o.get("line", "n.gilt")
	var base := PackedVector2Array([Vector2(-w * 0.5, 0), Vector2(-w * 0.5, -d * 0.72), Vector2(-w * 0.36, -d), Vector2(w * 0.36, -d), Vector2(w * 0.5, -d * 0.72), Vector2(w * 0.5, 0)])
	var L := 0.0
	for j in 5:
		L += base[j].distance_to(base[j + 1])
	var on := func(f: float, s: float) -> Vector2:      # a point of the outline drawn in by f, s of the way along it from the left
		var q := clampf(s, 0.0, 1.0) * L
		for j in 5:
			var e := base[j].distance_to(base[j + 1])
			if q <= e or j == 4:
				var p := base[j].lerp(base[j + 1], minf(q / e, 1.0))
				var round := Vector2(-cos(PI * s) * w * 0.5, -sin(PI * s) * d)      # (it turns into a half circle as it goes up)
				return p.lerp(round, clampf((1.0 - f) * 1.4, 0.0, 1.0)) * f
			q -= e
		return Vector2.ZERO
	var foot := "muqfoot_%s" % line.replace(".", "_")
	if not k.has_part(foot):
		var p := k.part(foot, 60.0)
		p.lathe(face, PackedVector2Array([Vector2(0.0, -0.150), Vector2(0.016, -0.135), Vector2(0.022, -0.115), Vector2(0.016, -0.100), Vector2(0.036, -0.070), Vector2(0.060, 0.0)]), 8)
		p.ball(line, Vector3(0, -0.158, 0), 0.019, 8)
	var plan := [Vector2(-1.0, 0.0), Vector2(-0.64, -0.66), Vector2(0.0, -1.0), Vector2(0.64, -0.66), Vector2(1.0, 0.0)]      # a niche from above: folded, not round (round, with the hole
	const PH := 4                                                                                                                  # in the shelf under it, each was an eye)
	var ts := [0.0, 0.26, 0.50, 0.71, 0.88, 1.0]
	var y0 := 0.0
	var f0 := 1.0      # (the outline of the tier below)
	for j in tiers.size():
		var f := 1.0 - float(tiers[j][0]) / (w * 0.5)
		var th: float = tiers[j][1]
		var step := (f0 - f) * w * 0.5
		var half := 0.5 * (j % 2)
		for c in n + (j % 2):
			var s0 := (c - half) / n
			var s1 := (c + 1 - half) / n
			var u0 := 0.5 if s0 < 0.0 else 0.0      # (half a niche at either end of every other tier)
			var u1 := 0.5 if s1 > 1.0 else 1.0
			var a2: Vector2 = on.call(f, s0)
			var b2: Vector2 = on.call(f, s1)
			if u0 > 0.0:
				a2 = b2 + (a2 - b2) * 2.0
			if u1 < 1.0:
				b2 = a2 + (b2 - a2) * 2.0
			var X := Vector3(b2.x - a2.x, 0, b2.y - a2.y)
			var cw := X.length()
			X /= cw
			var Z := X.cross(Vector3.UP).normalized()
			var O0 := Vector3((a2.x + b2.x) * 0.5, y0, (a2.y + b2.y) * 0.5)
			var at := func(x: float, y: float, z: float) -> Vector3: return O0 + X * x + Vector3(0, y, 0) + Z * z
			var hw := cw * 0.5
			var a := hw - 0.013      # (the niches touch: with a margin round each, and three colours turn about in one tier, it was a counterpane)
			var dp := minf(step * 0.96, 0.66 * cw)
			var ys := th * 0.30
			var yt := th * 0.97
			var q0 := 0 if u0 == 0.0 else PH / 2
			var q1 := PH if u1 == 1.0 else PH / 2
			var rows: Array = []
			var le: Array = []
			var ri: Array = []
			var arch := PackedVector3Array()
			var tail := PackedVector3Array()
			for r in ts.size() + 1:
				var t: float = 0.0 if r == 0 else float(ts[r - 1])
				var y := 0.0 if r == 0 else lerpf(ys, yt, t)
				var g := 1.0 - pow(t, 1.8)
				var row := PackedVector3Array()
				for q in range(q0, q1 + 1):
					row.append(at.call((plan[q] as Vector2).x * a * g, y, (plan[q] as Vector2).y * dp * pow(g, 0.7)))
				rows.append(row)
				le.append(PackedVector3Array([at.call(-hw, y, 0.0), at.call(-a * g, y, 0.0)]))
				ri.append(PackedVector3Array([at.call(a * g, y, 0.0), at.call(hw, y, 0.0)]))
				arch.append(at.call(-a * g, y, 0.004))
				tail.append(at.call(a * g, y, 0.004))
			for r in rows.size() - 1:
				var lo: PackedVector3Array = rows[r]
				var up: PackedVector3Array = rows[r + 1]
				for q in lo.size() - 1:
					var nn := (lo[q + 1] - lo[q]).cross(up[q] - lo[q] if up[q].distance_squared_to(lo[q]) > 1e-8 else up[q + 1] - lo[q])
					k.face(backs[j % backs.size()], PackedVector3Array([lo[q], lo[q + 1], up[q + 1], up[q]] if up[q].distance_squared_to(up[q + 1]) > 1e-8 else [lo[q], lo[q + 1], up[q]]), nn.normalized())
			var x0 := lerpf(-hw, hw, u0)
			var x1 := lerpf(-hw, hw, u1)
			if u0 == 0.0:
				k.sheet(face, le, false, 1.0)
				k.tube(line, arch, 0.010, 4)
			if u1 == 1.0:
				k.sheet(face, ri, false, 1.0)
				k.tube(line, tail, 0.010, 4)
			k.quad(face, at.call(x0, yt, 0.0), at.call(x1, yt, 0.0), at.call(x1, th, 0.0), at.call(x0, th, 0.0), Z)
			# what one sees of it from under: a shelf as deep as it stands out, with the niche cut into it
			var inner := PackedVector3Array()
			var outer := PackedVector3Array()
			var xs: Array = [[-hw, 0.0]] if u0 == 0.0 else []
			for q in range(q0, q1 + 1):
				xs.append([(plan[q] as Vector2).x * a, (plan[q] as Vector2).y * dp])
			if u1 == 1.0:
				xs.append([hw, 0.0])
			for q: Array in xs:
				inner.append(at.call(q[0], 0.0, q[1]))
				var e: Vector2 = on.call(f0 + 0.006, lerpf(s0, s1, (float(q[0]) + hw) / cw))
				outer.append(Vector3(e.x, y0, e.y))
			k.sheet(face, [inner, outer], false, -1.0)
			if u0 == 0.0:
				k.put(foot, k.at(Vector3(a2.x, y0, a2.y)))
		f0 = f
		y0 += th
	# the cap: a shell in as many flutes as half the niches
	var m: int = o.get("flutes", 14)
	var ch := h - y0
	for c in m:
		var rows: Array = []
		for r in 8:
			var ph := PI * 0.5 * r / 7.0
			var row := PackedVector3Array()
			for q in 7:
				var u := q / 6.0
				var bulge := sin(PI * u)
				var p: Vector2 = (on.call(f0 * maxf(cos(ph), 0.0), (c + u) / m) as Vector2) * (1.0 + 0.085 * bulge)
				row.append(Vector3(p.x, y0 + ch * (sin(ph) + 0.07 * bulge * cos(ph)), p.y))
			rows.append(row)
		k.sheet(cap[c % cap.size()], rows, false, 1.0)
		if c > 0:
			var rib := PackedVector3Array()
			for r in 8:
				var ph := PI * 0.5 * r / 7.0
				var p: Vector2 = on.call(f0 * maxf(cos(ph), 0.0), float(c) / m)
				rib.append(Vector3(p.x, y0 + ch * sin(ph) - 0.004, p.y))
			k.tube(line, rib, 0.014, 5)
	var ed := PackedVector3Array()
	for q in 41:
		var p: Vector2 = on.call(f0, q / 40.0)
		ed.append(Vector3(p.x, y0, p.y))
	k.tube(line, ed, 0.020, 5)


static func vaults(k: Kit) -> void:
	honeycomb(k, 11.9, 6.1, 5.2)


## A PAINTED BEAM from a to b (x, z), its top at y, h high and w wide: black lacquer, a panel of the hue between gilt lines on either side, the wheel's boss on it at
## every bay, gilt under it. o: hue, bay
static func beam(k: Kit, a: Vector2, b: Vector2, y: float, h: float, w: float, o := {}) -> void:
	var L := a.distance_to(b)
	var u := (b - a) / L
	var key := "l." + str(o.get("hue", "crimson")) if o.get("hue", "crimson") != "none" else "n.ox"
	k.push(Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), Vector3(a.x, y - h, a.y)))
	k.bx("n.lac", 0.0, 0.0, -w * 0.5, L, h, w * 0.5, 0.012, "ew")
	k.quad("n.mgilt", Vector3(0.0, -0.003, -w * 0.30), Vector3(L, -0.003, -w * 0.30), Vector3(L, -0.003, w * 0.30), Vector3(0.0, -0.003, w * 0.30), Vector3.DOWN)
	var bay: float = o.get("bay", 2.4)
	var n := maxi(1, int(roundf(L / bay)))
	for s: float in [-1.0, 1.0]:
		var z := s * w * 0.5
		for q: Array in [["n.giltb", 0.14, 0.18, 0.014], [key, 0.22, 0.78, 0.008], ["n.giltb", 0.82, 0.86, 0.014]]:
			k.bx(q[0], 0.0, h * float(q[1]), minf(z, z + s * float(q[3])), L, h * float(q[2]), maxf(z, z + s * float(q[3])), 0.0, "ew" + ("n" if s > 0.0 else "s"))
		for j in n:
			var x := L * (j + 0.5) / n
			k.push(k.at(Vector3(x, h * 0.5, z + s * 0.008), 0.0 if s > 0.0 else PI))
			slab(k, "n.lac", PackedVector2Array([Vector2(-h * 0.75, 0), Vector2(-h * 0.30, -h * 0.26), Vector2(h * 0.30, -h * 0.26), Vector2(h * 0.75, 0), Vector2(h * 0.30, h * 0.26), Vector2(-h * 0.30, h * 0.26)]), 0.0, 0.012)
			slab(k, "n.giltb", PackedVector2Array([Vector2(-h * 0.62, 0), Vector2(-h * 0.26, -h * 0.20), Vector2(h * 0.26, -h * 0.20), Vector2(h * 0.62, 0), Vector2(h * 0.26, h * 0.20), Vector2(-h * 0.26, h * 0.20)]), 0.012, 0.018)
			k.put(boss(k, 0.17), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h * 0.95), Vector3(0, 0, 0.018)))
			k.pop()
	k.pop()


## A LEG OF THE TOWER, one face of it on z 0 looking to +z, from x -hw to hw, up to h: a plinth, a carved dado between lines, a stepped recess with a hanging
## or small niches in it, a band of twigs, brackets. o: hue, fill ("niches", "none"), top (what it stops at under a ceiling), solid
static func leg(k: Kit, hw: float, h: float, o := {}) -> void:
	var fy := 9.4 if h > 11.0 else h * 0.78
	k.wall("n.wash", Vector2(-hw, 0), Vector2(hw, 0), 0.9, 2.5, h, [{"s": hw, "w": hw * 0.96, "h": fy - 3.6, "y": 3.1, "head": "step", "n": 5, "rise": hw * 0.34, "fill": o.get("back", "n.nich"), "fill_d": 0.62, "shut": true, "metres": true}],
		{"at": Vector2(0, 5), "orders": 2, "od": 0.14, "os": 0.18, "revkey": "n.lac", "solid": false})
	k.quad("n.yes", Vector3(-hw, 1.05, 0.0), Vector3(hw, 1.05, 0.0), Vector3(hw, 2.5, 0.0), Vector3(-hw, 2.5, 0.0), Vector3.BACK)
	k.bx("n.bas", -hw - 0.16, 0.0, -0.1, hw + 0.16, 0.86, 0.16, 0.03, "nb")
	k.bx("n.bas.b", -hw - 0.10, 0.86, -0.1, hw + 0.10, 1.05, 0.10, 0.02, "nb")
	for y: float in [1.12, 2.36]:
		k.bx("n.giltb", -hw - 0.012, y, -0.01, hw + 0.012, y + 0.045, 0.03, 0.0, "nb")
	k.bx("n.bas", -hw - 0.06, 2.46, -0.02, hw + 0.06, 2.60, 0.09, 0.015, "n")
	eave(k, PackedVector2Array([Vector2(-hw, 0), Vector2(hw, 0)]), h - 1.15, 1.15, {"at": Vector2(0, 5), "deep": 0.42})
	if o.get("solid", true):
		k.sol_box(-hw - 0.16, 0.0, -0.9, hw + 0.16, h, 0.12)


## how a sample of all of it looks: the turntable's (sanctum/tools/see_part.gd --of=...:board)
static func flames(k: Kit) -> void:
	k.bx("n.lac", -1.4, -0.06, -0.6, 2.6, 0.0, 0.6, 0.01)
	k.bx("n.ox", -1.4, 0.0, -0.62, 2.6, 2.2, -0.58, 0.01)
	for j in 5:
		light_butter(k, Vector3(-1.0 + 0.16 * j, 0.0, 0.1 * (j % 2)))
	brazier(k, Vector3(0.45, 0, 0), 0.42, 0.85, false)
	k.put(flame(k, 0.34, 1.0, "flame.b"), k.at(Vector3(1.75, 0.0, 0.0)))


static func board(k: Kit) -> void:
	k.push(k.at(Vector3(-4.2, 0, 0)))
	k.put(column(k, 6.4, 0.34), Transform3D.IDENTITY)
	k.pop()
	k.push(k.at(Vector3(-0.6, 2.6, 0)))
	wheel(k, 1.3)
	k.pop()
	k.push(k.at(Vector3(3.2, 0, -0.4)))
	k.bx("n.wall", -2.0, 0.0, -0.5, 2.0, 4.6, 0.0)
	frame(k, 1.4, 2.6, {"hue": "crimson"})
	k.push(k.at(Vector3(-0.7, 0, 0.05), -0.25))
	leaf(k, 1.38, 2.58)
	k.pop()
	eave(k, PackedVector2Array([Vector2(-2.0, 0.0), Vector2(2.0, 0.0)]), 3.7, 0.9, {"at": Vector2(0, 5)})
	k.pop()
	k.put(lantern(k, 0.5), k.at(Vector3(-2.4, 4.6, 0.4)))
	k.put(hexlamp(k, 0.5), k.at(Vector3(-1.7, 4.8, 0.6)))
	k.put(stonelamp(k), k.at(Vector3(6.6, 0, 0.8)))
	brazier(k, Vector3(5.6, 0, 2.2))
	k.push(k.at(Vector3(-2.4, 0, 2.0)))
	butter_rows(k, 1.6, 3, 9, {"out": 5})
	k.pop()
	rail(k, Vector2(-7.0, 2.4), Vector2(-3.8, 2.4), 0.0)


static func roofs(k: Kit) -> void:
	ceiling(k, [["sq", 5.0, 5.0], ["star", 3.1, 5.35], ["oct", 2.6, 5.75], ["star", 1.45, 6.1], ["circ", 1.2, 6.5]], "k.crimson")


static func gates(k: Kit) -> void:
	for j in 4:
		k.put(moongate(k, 5.0, 5.0, 2.1 - 0.12 * j, 2.2), k.at(Vector3(0, 2.2, -2.4 * j)))
	screen(k, "x.star", 3.2, 0.3, 5.2, 2.6)
	screen(k, "x.starg", 5.5, 0.3, 7.5, 2.6)
	screen(k, "x.bars", -5.4, 0.3, -3.4, 2.6)


## the large members, for the turntable
static func large(k: Kit) -> void:
	k.push(k.at(Vector3(-5.5, 0, 0)))
	k.bx("n.wall", -3.4, 0.0, -0.5, -2.2, 8.0, -0.02)
	k.bx("n.wall", 2.2, 0.0, -0.5, 3.4, 8.0, -0.02)
	cusped(k, "n.ganch", 4.4, 7.2, {"spring": 4.6, "foils": 9, "back": true})
	k.pop()
	lotus(k, 2.2, 0.9, {"key": "n.lac2"})
	k.push(k.at(Vector3(5.8, 0.0, 1.5)))
	honeycomb(k, 5.0, 3.0, 4.6)
	k.pop()
	beam(k, Vector2(-3.0, -2.0), Vector2(3.4, -2.0), 3.4, 0.6, 0.5)
	k.push(k.at(Vector3(12.0, 0, 0)))
	leg(k, 2.5, 11.6)
	k.pop()


static func thrones(k: Kit) -> void:
	lotus(k, 3.6, 1.0)
	k.push(k.at(Vector3(7.4, 0, 0)))
	lotus(k, 2.6, 0.9, {"key": "l.crimson", "n": 12})
	k.pop()
