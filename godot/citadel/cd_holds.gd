extends RefCounted
## WHAT HOLDS SOMETHING, AND OPENS (2026-12-25): a chest, a strongbox, a wall of small drawers, a press with doors, a hamper. They stand where a builder has asked for one of
## the catalogue's chests (cd_wares.gd, STANDS): those are one closed mesh each, on ball feet and with gilt bars as broad as a hand, and look like toys beside the rest.
## A piece that opens is built of the nodes the party yard's furniture is known by (Slide_Drawer*, Pivot_Lid*, Pivot_DoorL*: krator/furniture_compartments.gd), as the
## Sanctum's are (sanctum/sn_goods.gd); each gives back what can be opened of it: [{node, at, shapes, floors: [[node, box], …]}].
## Its back is at -z, its foot on the ground, its front to +z. Whatever nobody is to open is the same piece drawn shut, one shared part for all that are alike: shut(kit, kind, o).

const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Goods := preload("res://sanctum/sn_goods.gd")

## the stuffs a chest may be made of, to be loaded with the rest
const KEYS := ["oak", "oak.d", "wal", "blkw", "fe", "iron", "bron", "brass", "silv", "gilt", "void", "pp.cm", "mu.cm", "vt.#4a1f1b", "vt.#2e392b", "wo.#33402f", "hide.#4a3527", "wd.#8f8672", "rope", "tin"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ ironwork
## one face of a chest, w wide from y0 to y1, in that face's own frame (+z outward): a stepped plate on each corner, a strap at each of `straps`, clenched nails
static func _irons(k: Cd, t: String, w: float, y0: float, y1: float, straps: Array, top := true) -> void:
	const TH := 0.0026
	for s: float in [-1.0, 1.0]:
		for q in 3:
			var l: float = [0.118, 0.078, 0.040][q]
			for up: bool in ([false, true] if top else [false]):
				var y := y1 - 0.028 * (q + 1) if up else y0 + 0.028 * q
				k.bx(t, minf(s * w * 0.5, s * (w * 0.5 - l)), y, 0.0, maxf(s * w * 0.5, s * (w * 0.5 - l)), y + 0.028, TH, 0.0, "n")
				if q != 1:
					k.lathe_z(t, Vector3(s * (w * 0.5 - l * 0.78), y + 0.014, TH), 0.0062, 0.0036, 8)
	for x: float in straps:
		k.bx(t, x - 0.020, y0, 0.0, x + 0.020, y1, TH, 0.0, "n")
		var n := maxi(2, roundi((y1 - y0) / 0.085))
		for j in n:
			k.lathe_z(t, Vector3(x, lerpf(y0 + 0.024, y1 - 0.024, j / float(n - 1)), TH), 0.0062, 0.0036, 8)


## a drop handle on two eyes, on a face's own frame; r: half its width
static func _bail(k: Cd, t: String, at: Vector3, r := 0.050, thick := 0.0050) -> void:
	for s: float in [-1.0, 1.0]:
		k.lathe_z(t, at + Vector3(s * r, 0, 0), thick * 2.3, thick * 2.6, 10)
	var pts := PackedVector3Array()
	for j in 11:
		var a := PI * j / 10.0
		pts.append(at + Vector3(-cos(a) * r, -sin(a) * r * 0.82, thick * 2.0 + 0.004 * sin(a)))
	k.tube(t, pts, thick, 6)


## a stepped plate with a keyhole in it, w wide, middle at `at`
static func _lock(k: Cd, t: String, at: Vector3, w: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	Parts.raised(k, t, Parts.stepped(w, w * 1.12, 3), 0.0, 0.0032)
	k.lathe_z("void", Vector3(0, w * 0.055, 0.0033), w * 0.050, 0.0004, 10)
	k.bx("void", -w * 0.020, -w * 0.15, 0.0033, w * 0.020, w * 0.05, 0.0036, 0.0, "n")
	for a: Vector2 in [v2(0, w * 0.45), v2(0, -w * 0.45), v2(w * 0.36, 0), v2(-w * 0.36, 0)]:
		k.lathe_z(t, Vector3(a.x, a.y, 0.0032), w * 0.040, w * 0.026, 8)
	k.pop()


# ------------------------------------------------------------------ a chest
## o: w d h (with its lid), of, trim, straps (where along it), look "wood" | "hide" | "iron", keys: how many locks. Its lid turns on a line a hand's thickness before its back,
## so that it can stand against a wall
const LID := 0.050
const BK := 0.060
const CHEST := {"w": 1.12, "d": 0.56, "h": 0.60, "of": "oak", "trim": "fe", "look": "wood", "keys": 1, "lined": "mu.cm"}


static func chest(z: Node3D, nm: String, xf: Transform3D, o_: Dictionary) -> Array:
	var o := CHEST.merged(o_, true)
	var k := Cd.new()
	var box := _chest_body(k, o, true)
	var hw: float = o["w"] * 0.5
	var hd: float = o["d"] * 0.5
	k.sol_box(-hw, 0.0, -hd, hw, o["h"], hd)
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var q := Cd.new()
	_chest_lid(q, o)
	var hb: float = o["h"] - LID
	var part := Goods._sub(z, root, "Pivot_Lid", q, Transform3D(Basis.IDENTITY, Vector3(0, hb, -hd + BK)))
	return [{"node": part, "at": Vector3(0, hb + LID * 0.5, 0.06), "shapes": [root], "floors": [[root, box]]}]


static func _straps(o: Dictionary) -> Array:
	return o.get("straps", [-0.30 * float(o["w"]), 0.30 * float(o["w"])])


static func _chest_body(k: Cd, o: Dictionary, inside: bool) -> AABB:
	var w: float = o["w"]
	var d: float = o["d"]
	var m: String = o["of"]
	var t: String = o["trim"]
	var look: String = o["look"]
	const T := 0.030
	var hw := w * 0.5
	var hd := d * 0.5
	var foot := 0.075
	var hb: float = o["h"] - LID
	for s: float in [-1.0, 1.0]:      # on two runners, so that neither damp nor mice come at it
		k.bx("oak.d" if look != "iron" else "fe", s * (hw - 0.15) - 0.036, 0.0, -hd + 0.012, s * (hw - 0.15) + 0.036, foot, hd - 0.012, 0.007, "b")
	var mid := foot + (hb - foot) * 0.53      # (of two boards each side: the joint is seen)
	for q: Array in [[foot, mid], [mid, hb]]:
		k.bx(m, -hw, q[0], hd - T, hw, q[1], hd, 0.0035)
		k.bx(m, -hw, q[0], -hd, hw, q[1], -hd + T, 0.0035)
		for s: float in [-1.0, 1.0]:
			k.bx(m, minf(s * hw, s * (hw - T)), q[0], -hd + T, maxf(s * hw, s * (hw - T)), q[1], hd - T, 0.0, "ns")
	# what one sees when it is open: the tray at the top of it, lined
	var y0 := maxf(foot + 0.016, hb - 0.165)
	var lin: String = o["lined"]
	if inside:
		k.bx(lin, -hw + T, y0 - 0.002, -hd + T, hw - T, y0, hd - T, 0.0, "bnews")
	for s: float in ([-1.0, 1.0] if inside else []):
		k.bx("wd.#8f8672", -hw + T, y0, minf(s * (hd - T), s * (hd - T - 0.009)), hw - T, y0 + 0.058, maxf(s * (hd - T), s * (hd - T - 0.009)), 0.0, "bew" + ("s" if s > 0.0 else "n"))
		k.bx("wd.#8f8672", minf(s * (hw - T), s * (hw - T - 0.009)), y0, -hd + T + 0.009, maxf(s * (hw - T), s * (hw - T - 0.009)), y0 + 0.058, hd - T - 0.009, 0.0, "bns" + ("e" if s > 0.0 else "w"))
	k.bx(m, -hw, hb, -hd, hw, hb + LID, -hd + BK, 0.004, "b")      # the part of the lid that stays
	var straps := _straps(o)
	var faces := [[Transform3D(Basis.IDENTITY, Vector3(0, 0, hd)), w, straps], [Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -hd)), w, []],
		[Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(hw, 0, 0)), d, []], [Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-hw, 0, 0)), d, []]]
	for j in 4:
		k.push(faces[j][0])
		if look == "hide":
			_nailed(k, t, faces[j][1], foot, hb)
		else:
			_irons(k, t, faces[j][1], foot, hb, faces[j][2])
			if look == "iron":
				_rivets(k, t, faces[j][1], foot, hb)
		if j >= 2:
			_bail(k, t, Vector3(0, lerpf(foot, hb, 0.66), 0.0026), 0.058, 0.0062)
		k.pop()
	var locks: int = o["keys"]
	var lw := 0.115 if locks == 1 else 0.092
	for j in locks:
		_lock(k, t, Vector3((j - (locks - 1) * 0.5) * w * 0.26, hb - 0.085, hd + (0.0028 if look == "iron" else 0.0)), lw)
	return AABB(Vector3(-hw + T + 0.016, y0 + 0.0004, -hd + T + 0.016), Vector3((hw - T - 0.016) * 2.0, hb - y0 - 0.006, d - T * 2.0 - 0.032))


## its lid, from its hinge: the line along the back at the origin
static func _chest_lid(q: Cd, o: Dictionary) -> void:
	var w: float = o["w"]
	var hw := w * 0.5
	var m: String = o["of"]
	var t: String = o["trim"]
	var straps := _straps(o)
	var locks: int = o["keys"]
	var D: float = o["d"] - BK
	q.bx(m, -hw - 0.006, 0.002, 0.001, hw + 0.006, LID, D + 0.010, 0.007)
	for x: float in straps:
		q.bx(t, x - 0.020, LID, 0.004, x + 0.020, LID + 0.0026, D + 0.002, 0.0, "b")
		q.bx(t, x - 0.020, 0.006, D + 0.010, x + 0.020, LID - 0.006, D + 0.0128, 0.0, "n")
		for j in 4:
			q.lathe_at(t, v2(x, lerpf(0.05, D - 0.05, j / 3.0)), PackedVector2Array([v2(0.0062, LID + 0.0026), v2(0.0055, LID + 0.0050), v2(0.0, LID + 0.0060)]), 8)
	for s: float in [-1.0, 1.0]:      # corners of the lid
		for j in 3:
			var l: float = [0.118, 0.078, 0.040][j]
			q.bx(t, minf(s * (hw + 0.002), s * (hw - l)), LID, D + 0.004 - 0.028 * (j + 1), maxf(s * (hw + 0.002), s * (hw - l)), LID + 0.0026, D + 0.004 - 0.028 * j, 0.0, "b")
	for j in locks:      # the hasps
		var x := (j - (locks - 1) * 0.5) * w * 0.26
		q.bx(t, x - 0.017, -0.046, D + 0.011, x + 0.017, LID - 0.008, D + 0.0155, 0.0015)
	if o["look"] == "iron":
		for x: float in [-hw * 0.62, 0.0, hw * 0.62]:
			q.bx(t, x - 0.026, LID, 0.004, x + 0.026, LID + 0.0050, D + 0.002, 0.001, "b")


## a skin drawn over the boards wet, and nailed: two rows of nails round the edge of a face
static func _nailed(k: Cd, t: String, w: float, y0: float, y1: float) -> void:
	for g: float in [0.022, 0.052]:
		var a := v2(-w * 0.5 + g, y0 + g)
		var b := v2(w * 0.5 - g, y1 - g)
		var ps := [a, v2(b.x, a.y), b, v2(a.x, b.y)]
		for e in 4:
			var p: Vector2 = ps[e]
			var u: Vector2 = ps[(e + 1) % 4]
			var n := maxi(2, roundi(p.distance_to(u) / 0.044))
			for j in n:
				var c := p.lerp(u, j / float(n))
				k.lathe_z(t, Vector3(c.x, c.y, 0.0), 0.0064, 0.0042, 7)


## plates of iron: rivets along every edge, and once across
static func _rivets(k: Cd, t: String, w: float, y0: float, y1: float) -> void:
	var n := maxi(3, roundi(w / 0.062))
	for y: float in [y0 + (y1 - y0) * 0.53 - 0.016, y0 + (y1 - y0) * 0.53 + 0.016]:
		for j in n:
			k.lathe_z(t, Vector3(lerpf(-w * 0.5 + 0.03, w * 0.5 - 0.03, j / float(n - 1)), y, 0.0), 0.0060, 0.0040, 7)


# ------------------------------------------------------------------ a wall of small drawers
## o: w d h, cols, rows, of, trim, real: [[column, row from the top], …] (those that open). Each has a slip in a small frame, and a ring
const DRAWERS := {"w": 1.36, "d": 0.50, "h": 1.62, "cols": 5, "rows": 7, "of": "wal", "trim": "bron", "real": [], "lined": "wd.#8f8672"}


static func drawers(z: Node3D, nm: String, xf: Transform3D, o_: Dictionary) -> Array:
	var o := DRAWERS.merged(o_, true)
	var k := Cd.new()
	var g := _drawers_body(k, o)
	var hd: float = o["d"] * 0.5
	k.sol_box(-float(o["w"]) * 0.5 - 0.01, 0.0, -hd, float(o["w"]) * 0.5 + 0.01, o["h"], hd + 0.02)
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var out: Array = []
	var W: float = g["W"]
	var H: float = g["H"]
	for j in (o["real"] as Array).size():
		var p: Vector3 = (g["at"] as Callable).call(o["real"][j][0], o["real"][j][1])
		var q := Cd.new()
		_front(q, o["of"], o["trim"], W, H, hd - 0.004)
		var bz := -hd + 0.03
		var x := W * 0.5 - 0.004
		for s: float in [-1.0, 1.0]:
			q.bx("wd.#8f8672", minf(s * x, s * (x - 0.008)), 0.002, bz, maxf(s * x, s * (x - 0.008)), H * 0.80, hd - 0.022, 0.0, "s")
		q.bx("wd.#8f8672", -x + 0.008, 0.002, bz, x - 0.008, H * 0.80, bz + 0.008, 0.0, "ew")
		var fl := maxf(0.010, H * 0.80 - 0.115)
		q.bx(o["lined"], -x + 0.008, fl - 0.008, bz + 0.008, x - 0.008, fl, hd - 0.022, 0.0, "new")
		var part := Goods._sub(z, root, "Slide_Drawer%d" % (j + 1), q, Transform3D(Basis.IDENTITY, p))
		out.append({"node": part, "at": p + Vector3(0, H * 0.5, hd), "shapes": [part], "floors": [[part, AABB(Vector3(-x + 0.012, fl + 0.0004, bz + 0.012), Vector3((x - 0.012) * 2.0, maxf(H - fl - 0.006, 0.05), float(o["d"]) - 0.075))]]})
	return out


## all of it but the drawers that open. Back: how wide and high a drawer's face is, and where the foot of one stands: at.call(column, row from the top)
static func _drawers_body(k: Cd, o: Dictionary) -> Dictionary:
	var w: float = o["w"]
	var h: float = o["h"]
	var cols: int = o["cols"]
	var rows: int = o["rows"]
	var m: String = o["of"]
	var t: String = o["trim"]
	var real: Array = o["real"]
	const T := 0.026
	const R := 0.015                # a rail
	var hw := w * 0.5
	var hd: float = o["d"] * 0.5
	var lo := 0.115
	var hi := h - 0.060
	k.bx("blkw", -hw + 0.022, 0.0, -hd, hw - 0.022, lo - 0.004, hd - 0.030, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), lo - 0.004, -hd, maxf(s * hw, s * (hw - T)), hi, hd, 0.003, "bt")
	k.bx(m, -hw - 0.004, lo - 0.016, -hd, hw + 0.004, lo + 0.010, hd + 0.006, 0.004)
	k.bx(m, -hw + T, lo, -hd, hw - T, hi, -hd + 0.012, 0.0, "btew")
	k.bx(m, -hw - 0.008, hi, -hd, hw + 0.008, hi + 0.022, hd + 0.010, 0.004)
	k.bx(m, -hw - 0.024, hi + 0.022, -hd, hw + 0.024, h, hd + 0.026, 0.009)
	var a := lo + 0.010
	var ch := (hi - a) / rows
	var cw := (w - T * 2.0) / cols
	for j in range(1, rows):
		k.bx(m, -hw + T, a + ch * j - R * 0.5, hd - 0.05, hw - T, a + ch * j + R * 0.5, hd - 0.002, 0.0, "new")
	for i in range(1, cols):
		k.bx(m, -hw + T + cw * i - R * 0.5, a, hd - 0.05, -hw + T + cw * i + R * 0.5, hi, hd - 0.003, 0.0, "nbt")
	k.quad("void", Vector3(-hw + T, a, hd - 0.05), Vector3(hw - T, a, hd - 0.05), Vector3(hw - T, hi, hd - 0.05), Vector3(-hw + T, hi, hd - 0.05), Vector3.BACK)
	var at := func(c: int, r: int) -> Vector3: return Vector3(-hw + T + cw * (c + 0.5), hi - ch * (r + 1) + R * 0.5 + 0.0015, 0.0)
	var W := cw - R - 0.004
	var H := ch - R - 0.003
	for c in cols:
		for r in rows:
			if not [c, r] in real:
				k.push(Transform3D(Basis.IDENTITY, at.call(c, r)))
				_front(k, m, t, W, H, hd - 0.005 - 0.0014 * ((c * 7 + r * 5) % 3))
				k.pop()
	return {"W": W, "H": H, "at": at}


## the face of a small drawer: its middle over the origin, w by h, its face at z
static func _front(k: Cd, m: String, t: String, w: float, h: float, z: float) -> void:
	k.bx(m, -w * 0.5, 0.0, z - 0.018, w * 0.5, h, z, 0.0035, "n")
	var y := h * (0.60 if h > 0.12 else 0.5)
	var lw := minf(w * 0.40, 0.062)
	if h > 0.12:
		k.bx(t, -lw * 0.5 - 0.004, y + 0.006, z, lw * 0.5 + 0.004, y + 0.036, z + 0.0016, 0.0, "n")
		k.bx("pp.cm", -lw * 0.5, y + 0.010, z + 0.0016, lw * 0.5, y + 0.032, z + 0.0021, 0.0, "n")
		y -= 0.018
	k.lathe_z(t, Vector3(0, y, z), 0.0085, 0.007, 7)
	var pts := PackedVector3Array()
	for j in 10:
		var a := TAU * j / 9.0
		pts.append(Vector3(sin(a) * 0.0135, y - 0.0135 + cos(a) * 0.0135, z + 0.0075))
	k.tube(t, pts, 0.0019, 4)


# ------------------------------------------------------------------ a press
## a cupboard with two doors, of which the left one is opened. o: w d h, shelves, of, trim, field "wood" | "lattice" | "lac:<stuff>" (raised fields of that, in a thread of the trim)
const PRESS := {"w": 1.26, "d": 0.54, "h": 1.92, "shelves": 4, "of": "oak", "trim": "fe", "field": "wood"}
const PLINTH := 0.105


static func press(z: Node3D, nm: String, xf: Transform3D, o_: Dictionary) -> Array:
	var o := PRESS.merged(o_, true)
	var k := Cd.new()
	var floors := _press_body(k, o, true)
	var hw: float = o["w"] * 0.5
	var hd: float = o["d"] * 0.5
	var h: float = o["h"]
	k.sol_box(-hw - 0.006, 0.0, -hd, hw + 0.006, h, hd + 0.004)
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var q := Cd.new()
	_door(q, o["of"], o["trim"], hw - 0.002, h - 0.075 - PLINTH - 0.006, 1.0, o["field"])
	var part := Goods._sub(z, root, "Pivot_DoorL", q, Transform3D(Basis.IDENTITY, Vector3(-hw, PLINTH + 0.003, hd)))
	floors.sort_custom(func(a: AABB, b: AABB) -> bool: return absf(a.position.y - 0.95) < absf(b.position.y - 0.95))      # (the shelf at one's hand first)
	return [{"node": part, "at": Vector3(-hw * 0.4, h * 0.56, hd), "shapes": [root], "floors": floors.map(func(b: AABB) -> Array: return [root, b])}]


static func _press_body(k: Cd, o: Dictionary, inside: bool) -> Array:
	var d: float = o["d"]
	var h: float = o["h"]
	var n: int = o["shelves"]
	var m: String = o["of"]
	const T := 0.030
	var hw: float = o["w"] * 0.5
	var hd := d * 0.5
	var lo := PLINTH
	var hi := h - 0.075
	k.bx("oak.d" if m != "blkw" else "blkw", -hw - 0.006, 0.0, -hd, hw + 0.006, lo, hd + 0.004, 0.006, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), lo, -hd, maxf(s * hw, s * (hw - T)), hi, hd - 0.026, 0.0, "bt")
	k.bx(m, -hw + T, lo, -hd, hw - T, hi, -hd + 0.014, 0.0, "btew")
	k.bx(m, -hw - 0.006, hi, -hd, hw + 0.006, hi + 0.030, hd + 0.004, 0.004)
	k.bx(m, -hw - 0.030, hi + 0.030, -hd, hw + 0.030, h, hd + 0.030, 0.012)
	var floors: Array = []
	var each := (hi - lo) / n
	for j in (n if inside else 0):
		var y := lo + each * j
		k.bx(m, -hw + T, y, -hd + 0.014, hw - T, y + 0.020, hd - 0.034, 0.0, "newb" if j == 0 else "new")
		floors.append(AABB(Vector3(-hw + T + 0.014, y + 0.0204, -hd + 0.024), Vector3((hw - T - 0.014) * 2.0, each - 0.05, d - 0.075)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(hw, lo + 0.003, hd)))      # the right one: shut, and bolted on the inside
	_door(k, m, o["trim"], hw - 0.002, hi - lo - 0.006, -1.0, o["field"])
	k.pop()
	return floors


# ------------------------------------------------------------------ shut
const KINDS := {"chest": CHEST, "drawers": DRAWERS, "press": PRESS}


## the same piece, and nobody opens it: one part for all that are alike, in the kit k
static func shut(k: Cd, kind: String, o_: Dictionary) -> String:
	var o: Dictionary = (KINDS[kind] as Dictionary).merged(o_, true)
	o["real"] = []
	var nm := "held_%s_%d" % [kind, hash(str(o))]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var hw: float = o["w"] * 0.5
	var hd: float = o["d"] * 0.5
	match kind:
		"chest":
			_chest_body(p, o, false)
			p.push(Transform3D(Basis.IDENTITY, Vector3(0, float(o["h"]) - LID, -hd + BK)))
			_chest_lid(p, o)
			p.pop()
		"drawers":
			_drawers_body(p, o)
		"press":
			_press_body(p, o, false)
			p.push(Transform3D(Basis.IDENTITY, Vector3(-hw, PLINTH + 0.003, hd)))
			_door(p, o["of"], o["trim"], hw - 0.002, float(o["h"]) - 0.075 - PLINTH - 0.006, 1.0, o["field"])
			p.pop()
	return nm


## a door from its hinge at the origin toward s: a frame, two fields in it; its face at z = 0
static func _door(k: Cd, m: String, t: String, w: float, h: float, s: float, field: String) -> void:
	const F := 0.070
	var bx := func(key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, c := 0.0, skip := "") -> void:
		k.bx(key, minf(s * x0, s * x1), y0, z0, maxf(s * x0, s * x1), y1, z1, c, skip)
	bx.call(m, 0.0, 0.0, -0.024, F, h, 0.0, 0.003)
	bx.call(m, w - F, 0.0, -0.024, w, h, 0.0, 0.003)
	var ys := [0.0, h * 0.40, h - F]
	for y: float in ys:
		bx.call(m, F, y, -0.024, w - F, y + F, 0.0, 0.003, "ew")
	for j in 2:
		var y0: float = ys[j] + F
		var y1: float = ys[j + 1]
		if field == "lattice" and j == 1:      # strips of wood crossing, a dark cloth behind
			bx.call("wo.#33402f", F, y0, -0.020, w - F, y1, -0.018, 0.0, "ew")
			var L := w - F * 2.0
			var H := y1 - y0
			var step := 0.058
			for dir: float in [-1.0, 1.0]:
				var i := -int(H / step) - 1
				while i * step < L:
					var a := v2(i * step, 0.0) if dir > 0.0 else v2(i * step + H, 0.0)
					var b := v2(i * step + H, H) if dir > 0.0 else v2(i * step, H)
					var c := _clip(a, b, L)
					if c.size() == 2 and c[0].distance_to(c[1]) > 0.02:
						var p0 := Vector3(s * (F + c[0].x), y0 + c[0].y, -0.0105 - 0.0035 * dir)
						var p1 := Vector3(s * (F + c[1].x), y0 + c[1].y, -0.0105 - 0.0035 * dir)
						var side := (p1 - p0).normalized().cross(Vector3.BACK) * 0.0065
						k.quad(m, p0 - side, p1 - side, p1 + side, p0 + side, Vector3.BACK)
						k.quad(m, p0 - side, p1 - side, p1 - side - Vector3(0, 0, 0.005), p0 - side - Vector3(0, 0, 0.005), -side.normalized())
						k.quad(m, p0 + side, p1 + side, p1 + side - Vector3(0, 0, 0.005), p0 + side - Vector3(0, 0, 0.005), side.normalized())
					i += 1
		else:
			var lac := field.begins_with("lac:")
			bx.call(m, F, y0, -0.020, w - F, y1, -0.012, 0.0, "ew")
			bx.call(field.substr(4) if lac else m, F + 0.030, y0 + 0.030, -0.012, w - F - 0.030, y1 - 0.030, -0.004, 0.006, "n")
			if lac:
				for e: Array in [[F + 0.015, y0 + 0.015, w - F - 0.015, y0 + 0.023], [F + 0.015, y1 - 0.023, w - F - 0.015, y1 - 0.015], [F + 0.015, y0 + 0.023, F + 0.023, y1 - 0.023], [w - F - 0.023, y0 + 0.023, w - F - 0.015, y1 - 0.023]]:
					bx.call(t, e[0], e[1], -0.012, e[2], e[3], -0.0085, 0.001, "n")
	for y: float in [h * 0.12, h * 0.86]:      # its hinges: two straps, stepped at the end
		for q in 3:
			bx.call(t, 0.0, y - 0.020 + 0.0066 * q, 0.0, [0.110, 0.150, 0.185][q], y + 0.020 - 0.0066 * q, 0.0022 + 0.0003 * q, 0.0, "n")
		for x: float in [0.025, 0.085, 0.140]:
			k.lathe_z(t, Vector3(s * x, y, 0.0026), 0.0055, 0.0034, 8)
	k.push(Transform3D(Basis.IDENTITY, Vector3(s * (w - 0.034), h * 0.52, 0.0)))
	if s > 0.0:
		_lock(k, t, Vector3.ZERO, 0.056)
	_bail(k, t, Vector3(0, -0.055 if s > 0.0 else 0.0, 0.0), 0.017, 0.0028)
	k.pop()


static func _clip(a: Vector2, b: Vector2, L: float) -> Array:
	var d := b - a
	var t0 := 0.0
	var t1 := 1.0
	var ta := (0.0 - a.x) / d.x
	var tb := (L - a.x) / d.x
	t0 = maxf(t0, minf(ta, tb))
	t1 = minf(t1, maxf(ta, tb))
	return [a + d * t0, a + d * t1] if t1 > t0 else []


# ------------------------------------------------------------------ a small box
## o: w d h, of, trim. For a table: what one keeps for oneself
static func casket(z: Node3D, nm: String, xf: Transform3D, o: Dictionary) -> Array:
	var w: float = o.get("w", 0.34)
	var d: float = o.get("d", 0.22)
	var h: float = o.get("h", 0.15)
	var m: String = o.get("of", "blkw")
	var t: String = o.get("trim", "bron")
	const T := 0.010
	const LID := 0.026
	var hw := w * 0.5
	var hd := d * 0.5
	var hb := h - LID
	var k := Cd.new()
	for s: float in [-1.0, 1.0]:
		for s2: float in [-1.0, 1.0]:
			k.bx(t, s * (hw - 0.014) - 0.011, 0.0, s2 * (hd - 0.014) - 0.011, s * (hw - 0.014) + 0.011, 0.012, s2 * (hd - 0.014) + 0.011, 0.002, "b")
	k.bx(m, -hw, 0.012, hd - T, hw, hb, hd, 0.0015, "b")
	k.bx(m, -hw, 0.012, -hd, hw, hb, -hd + T, 0.0015, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), 0.012, -hd + T, maxf(s * hw, s * (hw - T)), hb, hd - T, 0.0, "bns")
	k.bx("vt.#4a1f1b", -hw + T, 0.020, -hd + T, hw - T, 0.0215, hd - T, 0.0, "bnews")
	k.bx(m, -hw, hb, -hd, hw, h, -hd + LID + 0.006, 0.0015, "b")
	_lock(k, t, Vector3(0, hb - 0.036, hd), 0.040)
	if o.get("sol", false):
		k.sol_box(-hw, 0.0, -hd, hw, h, hd)
	var root: Node3D = z.call("mover", nm, k, xf, false)
	var q := Cd.new()
	var D := d - LID - 0.006
	q.bx(m, -hw - 0.003, 0.0012, 0.0005, hw + 0.003, LID, D + 0.004, 0.003)
	q.bx(t, -0.011, -0.016, D + 0.004, 0.011, LID - 0.004, D + 0.0062, 0.0, "n")
	var part := Goods._sub(z, root, "Pivot_Lid", q, Transform3D(Basis.IDENTITY, Vector3(0, hb, -hd + LID + 0.006)))
	return [{"node": part, "at": Vector3(0, h * 0.8, 0.02), "shapes": [root], "floors": [[root, AABB(Vector3(-hw + T + 0.006, 0.0217, -hd + T + 0.006), Vector3((hw - T - 0.006) * 2.0, hb - 0.026, d - T * 2.0 - 0.012))]]}]
