extends RefCounted
## THE ANCESTORS' GALLERY (module H): 79 metres of one bay, and in the middle of it somebody in the way. No window. Two rows of niches
## a side, a head in each, a standing figure every sixth bay, a tenth of them under a cloth, one lamp in ten lit. The lamps between wake
## as one passes and go out behind, so that one walks in a small room of light and the dead are met one at a time. It runs dead straight
## from the well to the Hall of Last Light (WC x sqrt 3: Plan.audit), so the far end is white. At half way the walls step back and the
## ceiling goes up, and in the only light from above stands one figure with her back to whoever comes, her arms up, black against that
## white. The line in the floor goes round her. Past her fewer and fewer niches are filled, and the last are not even cut.
## Local axes: z = 0 is the well's gallery, -z toward the prow.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const HW := 4.0
const H := 10.0
const BAY := 3.0
const N := 26
const L := 78.8
const TALL := [3, 9, 15, 21]       # the bays with a standing figure two rows high
const FRESH := 23                  # from here on nobody yet
const FLAT := 22                   # from here on the wall on the left has only their outlines: the Unrobing is 1.2 m behind it (Plan.audit)
const RND := [11, 14]              # the bays the crossing takes
const RZ0 := -33.4
const RZ1 := -45.4
const RC := -39.4
const RW := 6.0                    # half its width
const RH := 14.0

const KEYS := ["ash", "ashd", "blk", "bas", "brz", "brzb", "verd", "cal", "cel", "gilt", "brass", "gilt.t", "obs", "musl", "neph", "rug", "f.black", "g.dim", "g.lamp", "mask", "iron", "hd.b", "hd.w", "hd.c", "hd.k", "brzd", "g.day", "velv", "neph", "g.white"]


static func materials(mats: Object) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_niche.gdshader")
	m.set_shader_parameter("alb", mats.call("tex", "stone.alabaster", "albedo"))
	mats.call("add", "g.niche", {"mat": m, "gi": Color(0.3, 0.25, 0.2), "cast": false})
	mats.call("add", "g.tenth", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.60, 0.28), "energy": 3.4, "tile": 0.9, "lit": 1.0})


static func bay_z(i: int) -> float:
	return -0.4 - BAY * (i + 0.5)


## whose niche it is: [] nobody, else [stone, veiled, what it wore]
static func who(i: int, s: float, row: int) -> Array:
	if i >= FRESH or (i >= FLAT and s < 0.0):
		return []
	var h := posmod((i * 37 + (11 if s > 0.0 else 0) + row * 53) * 2654435761, 1000)
	var keys := ["hd.b", "hd.w", "hd.c", "brzd", "hd.w", "hd.k", "hd.b", "hd.w", "hd.c"]
	return [keys[h % keys.size()], h % 10 == 4, (h / 9) % 4]


static func tenth(i: int, s: float, row: int) -> bool:
	return row == 0 and (i * 2 + (1 if s > 0.0 else 0)) % 5 == 2 and not who(i, s, row).is_empty()


static func there(i: int) -> bool:
	return i < RND[0] or i > RND[1]


## what stands in this room's doorway on the Well while the room itself is not drawn: its door, shut
static func blind(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 2.5, 0, 0.16)))
		Parts.leaf(k, 2.496, 4.3, "brzb", s > 0.0)
		k.pop()


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -1.2), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"amb": 0.075, "ambc": Color(0.58, 0.72, 1.0), "fog": 5.5}, true)
	z.set("spec", sp)
	# the floor: black, polished; one brass line down it to the light, a hair of brass at each bay
	k.flat("f.black", Plan.rect(-HW, RZ0, HW, 0.0), 0.0)
	k.flat("f.black", Plan.rect(-HW, -L - 0.4, HW, RZ1), 0.0)
	k.sol_box(-HW - 3.4, -0.8, -L - 0.6, HW + 3.4, 0.0, 0.3)
	for q: Array in [[RC + 3.05, -0.2], [-L - 0.4, RC - 3.05]]:
		k.bx("brass", -0.035, 0.0, q[0], 0.035, 0.004, q[1], 0.0, "bnsew")
	for i in N + 1:
		if i <= RND[0] or i > RND[1]:
			k.bx("brass", -HW + 0.4, 0.0, -0.4 - BAY * i - 0.008, HW - 0.4, 0.003, -0.4 - BAY * i + 0.008, 0.0, "bnsew")
	k.wall("ash", Vector2(-HW, 0), Vector2(HW, 0), 0.4, 0.0, H, [{"s": HW, "w": 5.0, "y": 0.0, "h": 4.3, "deep": 0.25}], {"at": Vector2(0, -9), "orders": 1, "od": 0.12, "os": 0.16, "sillkey": "brzb"})
	k.wall("ash", Vector2(-HW, -L), Vector2(HW, -L), 0.4, 0.0, H, [{"s": HW, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2}], {"at": Vector2(0, -9), "orders": 2, "od": 0.10, "os": 0.16, "sillkey": "brzb"})
	for s: float in [-1.0, 1.0]:
		for q: Array in [[-L - 0.4, RZ1], [RZ0, 0.0]]:
			k.sol_box(minf(s * HW, s * (HW + 1.2)), 0.0, q[0], maxf(s * HW, s * (HW + 1.2)), H, q[1])
		for i in N:
			if not there(i):
				continue
			var t: Transform3D = k.at(Vector3(s * HW, 0, bay_z(i)), -s * PI * 0.5)
			var tall: bool = i in TALL
			var uncut: bool = i >= FLAT and s < 0.0
			k.put(_uncut(k) if uncut else _bay(k, tall), t)
			k.sol_box(minf(s * HW, s * (HW - 0.34)), 0.0, bay_z(i) - BAY * 0.5 - 0.26, maxf(s * HW, s * (HW - 0.34)), 6.0, bay_z(i) - BAY * 0.5 + 0.26)
			if uncut:
				continue
			if tall:
				var kinds := [["censor", "brzd"], ["proxy", "hd.w"], ["steward", "hd.k"], ["quiet", "hd.b"]]
				var q: Array = kinds[(TALL.find(i) + (2 if s > 0.0 else 0)) % 4]
				# (cut in full: for two drafts these were the figures the crowd has at forty metres, a cone with five pleats, made four and a half metres high)
				k.put(Parts.statue(k, q[0], "stand", q[1], 0, 1), t * Transform3D(Basis.from_scale(Vector3.ONE * 2.55), Vector3(0, 1.30, -0.62)))
				k.put(_arm(k, "g.niche", 1.5), t * Transform3D(Basis.IDENTITY, Vector3(0, 7.55, 0)))
				continue
			for row in 2:
				var w := who(i, s, row)
				var y := 1.05 if row == 0 else 5.35
				var sc := 1.72 if row == 0 else 1.40
				if not w.is_empty():
					k.put(Parts.bust(k, w[0], w[1], w[2], row == 0), t * Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.3 + row * 1.7 + s)) * Basis.from_scale(Vector3.ONE * sc), Vector3(0, y, -0.50)))
				if row == 0:
					k.put(_arm(k, "g.tenth" if tenth(i, s, row) else "g.niche", 0.62), t * Transform3D(Basis.IDENTITY, Vector3(0, 4.30, 0)))
	z.call("bronze", "Dead", k.at(Vector3(0, 0, -0.22)), 5.0, 4.3, {"near": 5.5, "key": "brzb", "speed": 0.55})
	# the pilasters at the two ends: a bay brings its own on its left, so the right-hand wall wants one at its far end, the left at its near
	for s: float in [-1.0, 1.0]:
		k.put(_pier(k), k.at(Vector3(s * HW, 0, -0.4 - (BAY * N if s > 0.0 else 0.0)), -s * PI * 0.5))
		for zz: float in [-0.2, -L + 0.2]:      # (and from there to the end walls is another forty centimetres: the piers hid all but a hand of it, and the sky stood in that)
			k.push(k.at(Vector3(s * HW, 0, zz), -s * PI * 0.5))
			k.bx("ash", -0.2, 0.5, -0.1, 0.2, 8.4, 0.0, 0.0, "tbnew")
			k.bx("blk", -0.2, 0.0, 0.0, 0.2, 0.42, 0.10, 0.0, "bnew")
			k.bx("blk", -0.2, 0.42, 0.0, 0.2, 0.50, 0.05, 0.0, "bnew")
			_over(k, true, 0.2)
			k.pop()
	# benches where the plan says, every thirty metres, against the piers
	for zz: float in [-0.4 - BAY * 5.0, -0.4 - BAY * 20.0]:
		for s: float in [-1.0, 1.0]:
			k.put(Parts.bench(k, 2.2, "blk", "brzb"), k.at(Vector3(s * 3.02, 0, zz), PI * 0.5))
	# the ceiling: a slot of darkness between the corbels, a line of gilt at its lip
	k.flat("ashd", Plan.rect(-1.40, RZ0, 1.40, 0.0), H, false)
	k.flat("ashd", Plan.rect(-1.40, -L, 1.40, RZ1), H, false)
	_round(k, z)
	_fresh(k, z)
	_light(k, z)
	z.call("bounce", Vector3(0, 7.0, -(L + 1.2) * 0.5), Vector3(14.6, 15.6, L + 1.8), {"interior": true, "energy": 0.8, "prop": 0.5})
	for q: Array in [[-7.7, 18.6], [-25.2, 17.4], [-53.8, 17.6], [-70.4, 18.0]]:
		z.call("probe", Vector3(0, 5.0, q[0]), Vector3(9.4, 10.4, q[1]), {"off": Vector3(0, -3.3, 0), "far": 60.0, "blend": 1.5})
	z.call("probe", Vector3(0, 7.0, RC), Vector3(12.6, 14.4, 12.6), {"off": Vector3(3.6, -4.8, 3.6), "far": 60.0, "blend": 1.0})
	z.call("dust", Vector3(0, 3.0, -L + 12.0), Vector3(7.0, 5.0, 26.0), 160, Color(1.0, 0.95, 0.86), 0.011)


## one bay of one wall, 3 m: the wall at z = 0, +z the gallery. tall: one niche, seven metres
static func _bay(k: Kit, tall: bool) -> String:
	var nm := "gbay_%d" % int(tall)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var ops: Array = []
	if tall:
		ops = [{"s": 1.5, "w": 1.9, "y": 0.94, "h": 7.0, "head": "step", "n": 5, "rise": 1.3, "fill": "blk", "fill_d": 1.02, "metres": true}]
	else:
		ops = [{"s": 1.5, "w": 1.62, "y": 1.05, "h": 3.05, "head": "step", "n": 4, "rise": 0.72, "fill": "blk", "fill_d": 0.94, "metres": true},
			{"s": 1.5, "w": 1.22, "y": 5.35, "h": 2.35, "head": "step", "n": 3, "rise": 0.5, "fill": "blk", "fill_d": 0.78, "metres": true}]
	p.wall("ash", Vector2(-1.5, 0), Vector2(1.5, 0), 1.1, 0.0, 8.4, ops, {"at": Vector2(0, 5), "orders": 2, "od": 0.11, "os": 0.09, "revkey": "ash", "sillkey": "blk", "solid": false})
	p.bx("blk", -1.5, 0.0, 0.0, 1.5, 0.42, 0.10, 0.012, "bnew")
	p.bx("blk", -1.5, 0.42, 0.0, 1.5, 0.50, 0.05, 0.0, "bnew")
	p.bx("gilt.t", -1.5, 0.408, 0.05, 1.5, 0.434, 0.106, 0.0, "bnew")
	# whose it is: a plate no longer than a forearm
	for y: float in ([0.72] if tall else [0.80, 5.08]):
		p.bx("brass", -0.42, y - 0.065, 0.0, 0.42, y + 0.065, 0.014, 0.004, "n")
	_over(p, not tall)
	return nm


## the same bay before anybody has cut it: the wall, and on it, in a hair of brass, where the two niches will be
static func _uncut(k: Kit) -> String:
	if k.has_part("gbay_u"):
		return "gbay_u"
	var p := k.part("gbay_u", 0.0)
	p.wall("ash", Vector2(-1.5, 0), Vector2(1.5, 0), 0.3, 0.0, 8.4, [], {"at": Vector2(0, 5), "solid": false})
	p.bx("blk", -1.5, 0.0, 0.0, 1.5, 0.42, 0.10, 0.012, "bnew")
	p.bx("blk", -1.5, 0.42, 0.0, 1.5, 0.50, 0.05, 0.0, "bnew")
	p.bx("gilt.t", -1.5, 0.408, 0.05, 1.5, 0.434, 0.106, 0.0, "bnew")
	for op: Dictionary in [{"w": 1.62, "y": 1.05, "h": 3.05, "head": "step", "n": 4, "rise": 0.72}, {"w": 1.22, "y": 5.35, "h": 2.35, "head": "step", "n": 3, "rise": 0.5}]:
		var rows := Kit._op_rows(op, 0.0)
		for q in rows.size():
			var r: Array = rows[q]
			var up: float = float(rows[q + 1][2]) if q + 1 < rows.size() else 0.0
			for s: float in [-1.0, 1.0]:
				p.bx("brass", s * float(r[2]) - 0.006, r[0], 0.0, s * float(r[2]) + 0.006, r[1], 0.004, 0.0, "tbn")
				p.bx("brass", minf(s * up, s * float(r[2])), float(r[1]) - 0.006, 0.0, maxf(s * up, s * float(r[2])), float(r[1]) + 0.006, 0.004, 0.0, "ewn")
		p.bx("brass", -float(rows[0][2]), float(rows[0][0]) - 0.006, 0.0, float(rows[0][2]), float(rows[0][0]) + 0.006, 0.004, 0.0, "ewn")
	_over(p, true)
	return "gbay_u"


static func _over(p: Kit, string: bool, h := 1.5) -> void:
	if string:
		p.bx("ash", -h, 4.55, 0.0, h, 4.66, 0.10, 0.0, "new")
		p.bx("ash", -h, 4.66, 0.0, h, 4.86, 0.18, 0.0, "new")
		p.bx("brass", -h, 4.745, 0.18, h, 4.775, 0.187, 0.0, "tbnew")
	# the corbels: four steps out over the walk, a line of brass on the last
	for q in 4:
		p.bx("ash", -h, 8.40 + 0.40 * q, -0.1, h, 8.80 + 0.40 * q, 0.65 * (q + 1), 0.0, "tnew")
	p.bx("brass", -h, 9.62, 2.598, h, 9.66, 2.606, 0.0, "tbnew")
	if h == 1.5:
		_pier_at(p, 1.5)


## the pier between two bays and the rib it carries across the corbels
static func _pier_at(p: Kit, x: float) -> void:
	p.bx("blk", x - 0.30, 0.0, 0.0, x + 0.30, 0.426, 0.42, 0.012, "bn")
	p.bx("gilt.t", x - 0.305, 0.412, 0.0, x + 0.305, 0.440, 0.425, 0.0, "bnt")      # (without a line along it the foot of either wall was one black with the floor)
	p.bx("ash", x - 0.24, 0.42, 0.0, x + 0.24, 8.40, 0.30, 0.02, "bnt")
	p.bx("ash", x - 0.14, 0.42, 0.30, x + 0.14, 8.40, 0.38, 0.012, "bnt")
	p.bx("brass", x - 0.012, 0.9, 0.38, x + 0.012, 7.7, 0.388, 0.0, "tbn")
	for q in 4:
		p.bx("ash", x - 0.24, 8.06 + 0.40 * q, 0.0, x + 0.24, 8.46 + 0.40 * q, 0.65 * (q + 1) + 0.12, 0.012, "nt")


static func _pier(k: Kit) -> String:
	if k.has_part("gpier"):
		return "gpier"
	_pier_at(k.part("gpier", 0.0), 0.0)
	return "gpier"


## a picture lamp: a brass arm from the wall over a niche, out and up and over, and at its end a hood w wide with a strip of alabaster
## under it. Its light falls on a face from above and before it, as the day would. (The first draft had the strips in the sills, and a
## face lit from below is a skull.) The wall at z = 0, the arm's foot at the origin
static func _arm(k: Kit, key: String, w: float) -> String:
	var nm := "narm_%s_%d" % [key, int(w * 100)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.bx("brz", -0.07, -0.10, 0.0, 0.07, 0.10, 0.025, 0.006, "n")
	p.bx("brz", -0.045, -0.07, 0.025, 0.045, 0.07, 0.04, 0.004, "n")
	p.tube("brz", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.03), Vector3(0, 0.06, 0.36), Vector3(0, 0.20, 0.92), Vector3(0, 0.10, 1.30), Vector3(0, -0.10, 1.34)]), 0.20, 5), 0.014, 7)
	var rows: Array = []      # the hood: a half pipe, open toward the wall and down
	for x: float in [-w * 0.5, w * 0.5]:
		var row := PackedVector3Array()
		for i in 9:
			var a := lerpf(-0.35, PI - 0.55, i / 8.0)
			row.append(Vector3(x, -0.17 + 0.075 * sin(a), 1.32 + 0.075 * cos(a)))
		rows.append(row)
	p.sheet("brz", rows, false, 1.0, true)
	p.tube(key, PackedVector3Array([Vector3(-w * 0.5 + 0.02, -0.17, 1.31), Vector3(w * 0.5 - 0.02, -0.17, 1.31)]), 0.026, 8, true)
	return nm


## the crossing: the walls step back two metres, the ceiling goes up four, a ring of light in it, and one figure under that
static func _round(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var p := PackedVector2Array([Vector2(-HW, RZ0), Vector2(HW, RZ0), Vector2(RW, RZ0 - 2.0), Vector2(RW, RZ1 + 2.0), Vector2(HW, RZ1), Vector2(-HW, RZ1), Vector2(-RW, RZ1 + 2.0), Vector2(-RW, RZ0 - 2.0)])
	var c := Vector2(0, RC)
	k.flat("f.black", p, 0.0)
	k.band("brass", Plan.ngon(96, 3.085, 0.0, c), Plan.ngon(96, 3.015, 0.0, c), 0.004)      # the line goes round
	k.band("brass", Plan.ngon(96, 4.40, 0.0, c), Plan.ngon(96, 4.385, 0.0, c), 0.003)
	var top := RH - 2.6
	for j in 8:
		var a := p[j]
		var b := p[(j + 1) % 8]
		var o := {"at": c, "orders": 1, "od": 0.10, "os": 0.12, "revkey": "ash", "sillkey": "blk"}
		if j == 0 or j == 4:      # over the gallery's own section, the wall that carries the difference
			k.wall("ash", a, b, 0.4, H - 0.05, top, [], {"at": c})
			k.sol_box(-HW, H, a.y - 0.2, HW, top, a.y + 0.2)
			continue
		if j == 2 or j == 6:      # the long sides: reeds from the bench to the coffer
			k.wall("ash", a, b, 0.8, 0.0, top, [{"s": 4.0, "w": 6.4, "y": 0.9, "h": 9.6, "head": "step", "n": 4, "rise": 1.6, "shut": true, "fill": "ash", "fill_d": 0.62, "metres": true}], o)
			var mid := (a + b) * 0.5
			k.push(Transform3D(Basis(Vector3.UP, atan2(-mid.x, 0.0)), Vector3(mid.x, 0, mid.y)))
			for q in 12:
				var x := -2.86 + 0.52 * q
				_reed(k, x, 0.9, 10.1 - (0.0 if absf(x) < 2.0 else 0.4 if absf(x) < 2.5 else 0.8), 0.235, -0.56)
			k.sb("blk", -2.2, 0.0, 0.02, 2.2, 0.46, 0.56, 0.02, "bn")
			k.pop()
		else:
			k.wall("ash", a, b, 0.6, 0.0, top, [], o)
	for q in 4:              # the ends of the gallery's corbels, that one sees into from here
		for s: float in [-1.0, 1.0]:
			for e: Array in [[RZ0, -1.0], [RZ1, 1.0]]:
				var x0 := s * (HW - 0.65 * (q + 1))
				var zz: float = e[0]
				var yt := minf(8.80 + 0.40 * q, H - 0.05)      # (where the wall over the opening begins)
				k.quad("ash", Vector3(x0, 8.40 + 0.40 * q, zz), Vector3(s * HW, 8.40 + 0.40 * q, zz), Vector3(s * HW, yt, zz), Vector3(x0, yt, zz), Vector3(0, 0, e[1]))
	for e: Array in [[RZ0, 1.0], [RZ1, -1.0]]:      # (that wall hangs five centimetres below the gallery's ceiling: the strip of it one sees from under there)
		k.quad("ash", Vector3(-1.46, H - 0.05, e[0]), Vector3(1.46, H - 0.05, e[0]), Vector3(1.46, H, e[0]), Vector3(-1.46, H, e[0]), Vector3(0, 0, e[1]))
	for j in 8:
		k.prism("ash", Plan.ngon(8, 0.34, 22.5, p[j]), 0.0, top, {"top": false})
		k.prism("blk", Plan.ngon(8, 0.44, 22.5, p[j]), 0.0, 0.432)
		k.sol_cyl(Vector3(p[j].x, 0, p[j].y), 0.40, 6.0)
	# the coffer: four steps in and up, from the eight sides to a round eye
	var y := top
	var r := p
	for q in 4:
		var e := Kit.inset(r, 0.80)
		k.band("ash", r, e, y, false)
		k.sweep("brass", e, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.02, 0.0), Vector2(0.02, 0.03), Vector2(0.0, 0.03)]), y, {"closed": true, "at": c})
		for j in 8:
			var a := e[j]
			var b := e[(j + 1) % 8]
			var n := (c - (a + b) * 0.5).normalized()
			k.quad("ash", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.65, b.y), Vector3(a.x, y + 0.65, a.y), Vector3(n.x, 0, n.y))
		r = e
		y += 0.65
	k.flat("ash", r, y, false)
	k.band("g.day", Plan.ngon(72, 1.95, 0.0, c), Plan.ngon(72, 1.45, 0.0, c), y - 0.02, false)      # the eye: a ring of white glass round a white disc
	for q: float in [1.97, 1.43]:
		k.lathe_at("brz", c, PackedVector2Array([Vector2(q - 0.03, y), Vector2(q - 0.03, y - 0.10), Vector2(q - 0.03, y - 0.10), Vector2(q + 0.03, y - 0.10), Vector2(q + 0.03, y - 0.10), Vector2(q + 0.03, y)]), 72)
	# the plinth, a bench round it with four gaps to pass one's hand through, and her
	k.prism("blk", Plan.ngon(8, 1.55, 22.5, c), 0.0, 0.30)
	k.prism("blk", Plan.ngon(8, 1.30, 22.5, c), 0.30, 1.15)
	k.prism("brass", Plan.ngon(8, 1.31, 22.5, c), 1.06, 1.09)
	k.sol_cyl(Vector3(c.x, 0, c.y), 1.45, 5.0)
	for q in 4:
		var a0 := TAU * q / 4.0 + 0.10
		k.arc("blk", c, 2.05, 2.55, a0, a0 + TAU / 4.0 - 0.20, 0.46, 0.09, 10, {"solid": true, "outer": true})
		for t: float in [0.18, 0.5, 0.82]:
			k.push(Kit.radial(a0 + (TAU / 4.0 - 0.20) * t, 0.0, 2.30, c))
			k.bx("brzb", -0.18, 0.0, -0.05, 0.18, 0.375, 0.05, 0.01, "b")
			k.pop()
	z.call("figure", "res://data/statues/eternian/et_statue_orans_gold.glb", Vector3(c.x, 1.15, c.y), PI, 4.5, {"solid": false, "body": "hd.b", "foot": "blk"})
	z.call("use", Vector3(0, 1.2, RC + 1.9), "Look up", func(_c: Dictionary) -> bool:
		host.call("toast", "She has her back turned", "Everybody meets her that way. She went first, before there was a gallery, and it was built up to her from behind.", 9.0)
		return true, {"sub": "One has to go round her", "reach": 2.8})


## a half-round reed on a wall whose recess is at zb: x its middle, r its radius
static func _reed(k: Kit, x: float, y0: float, y1: float, r: float, zb: float) -> void:
	var r0 := PackedVector3Array()
	var r1 := PackedVector3Array()
	for j in 9:
		var a := PI * j / 8.0
		r0.append(Vector3(x - cos(a) * r, y0, zb + sin(a) * r))
		r1.append(Vector3(x - cos(a) * r, y1, zb + sin(a) * r))
	k.sheet("ash", [r0, r1], false, 1.0)
	var cap := PackedVector2Array()
	for v: Vector3 in r1:
		cap.append(Vector2(v.x, v.z))
	k.flat("ash", cap, y1)


## the newest end: three bays with nobody in them. In one, a plinth, a cloth folded on it, and a plate already cut
static func _fresh(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var zz := bay_z(FRESH)
	k.push(k.at(Vector3(HW, 0, zz), -PI * 0.5))
	k.prism("blk", Kit.cruci(0.50, 0.38, 2, 0.08, Vector2(0, -0.50)), 1.05, 1.22)
	for q in 4:
		k.bx("musl", -0.24 + 0.012 * q, 1.22 + 0.035 * q, -0.66, 0.24 - 0.01 * q, 1.253 + 0.035 * q, -0.34, 0.012, "b")
	k.pop()
	z.call("use", Vector3(3.6, 1.0, zz), "Read the plate", func(_c: Dictionary) -> bool:
		host.call("toast", "It has already been cut", "The plate is new, and the letters in it are sharp. It is a number and not a name. I know the number. It is on the paper in my sleeve.", 10.0)
		return true, {"sub": "The niche is empty. A cloth is folded on the plinth", "reach": 2.8})
	z.call("use", Vector3(-3.4, 1.0, bay_z(TALL[1])), "Bow", func(_c: Dictionary) -> bool:
		host.call("bow")
		host.call("toast", "I bowed", "The lamp over its head stayed lit a little longer than the others had. It is the first time today that I have bowed to one of them and known what for.", 6.0)
		return true, {"sub": "Two metres and a half of a person of no height at all", "reach": 2.8})


# ------------------------------------------------------------------ one lamp in ten, and eight that follow
const LAMP := Vector2(1.32, 4.06)      # how far out from the wall a lamp hangs over a niche, and how high


static func _light(_k: Kit, z: Node3D) -> void:
	var wh := Color(1.0, 0.90, 0.74)          # (paler than flame: a deeper amber goes red as it falls off, and nothing here is red)
	# (hardly any gloss: behind every head there is polished black, and it showed each lamp as a white egg)
	var o := {"shadow": true, "att": 0.9, "edge": 0.7, "fog": 0.5, "spec": 0.08, "size": 0.05}
	for i in N:
		for s: float in [-1.0, 1.0]:
			if not there(i) or (i >= FLAT and s < 0.0):
				continue
			var zz := bay_z(i)
			if i in TALL:
				z.call("spot", Vector3(s * (HW - LAMP.x), 7.30, zz), Vector3(s * (HW + 0.45), 4.6, zz), wh, 6.0, 8.0, 34.0, o.merged({"name": "Tall%d%d" % [i, int(s > 0.0)], "far": 60.0}))
			elif tenth(i, s, 0):
				z.call("spot", Vector3(s * (HW - LAMP.x), LAMP.y, zz), Vector3(s * (HW + 0.40), 2.10, zz), wh, 9.0, 5.8, 38.0, o.merged({"name": "Tenth%d%d" % [i, int(s > 0.0)], "far": 60.0}))
	# the white end: the drum's noon light down the first bays
	# (a lamp for the shadows it throws, hers too, and a window, which throws none. The window has next to no gloss: a polished floor shows
	# an area light as a white card, and the drum behind it is reflected already, as it is)
	z.call("spot", Vector3(0, 7.0, -L - 9.0), Vector3(0, 1.2, -L + 26.0), Color(1.0, 0.95, 0.86), 26.0, 84.0, 34.0, {"shadow": true, "fog": 1.0, "spec": 0.0, "att": 1.0, "size": 0.5, "name": "WhiteEnd"})
	z.call("area", Vector3(0, 4.2, -L - 0.2), Vector3(0, -0.06, 1), 4.4, 7.6, Color(1.0, 0.95, 0.86), 0.45, 26.0, {"fog": 0.6, "spec": 0.06, "nogi": true})
	# ... the ring over the one in the way (a pipe from a mirror on the roof)
	z.call("area", Vector3(0, RH - 0.10, RC), Vector3.DOWN, 3.4, 3.4, Color(0.94, 0.97, 1.0), 1.5, 17.0, {"shadow": true, "fog": 0.9, "spec": 0.15, "name": "Eye"})
	# (straight from above she had no face: a narrow lamp from the edge of the coffer, before her and high. One who comes from the well
	# has it against him, and meets her outline first)
	z.call("spot", Vector3(0, 9.6, RC - 5.2), Vector3(0, 3.6, RC), Color(0.98, 0.98, 1.0), 9.0, 13.0, 17.0, {"shadow": true, "fog": 0.5, "spec": 0.3, "att": 0.8, "edge": 0.6, "size": 0.05, "name": "OnHer"})
	# ... and the well's, much less, at the near one
	z.call("area", Vector3(0, 2.2, 0.35), Vector3(0, -0.1, -1), 4.6, 4.0, Color(0.72, 0.84, 1.0), 0.10, 12.0, {"fog": 0.8, "spec": 0.05})
	# ... and what is left of both between two lamps, lying along the vault: a dark wall is still a wall, not a hole in the picture (it
	# throws no shadow and shows in no floor)
	for q: Array in [[-17.2, 29.0], [-62.2, 31.0]]:
		z.call("area", Vector3(0, H - 0.5, q[0]), Vector3.DOWN, 2.4, q[1], Color(0.60, 0.74, 1.0), 0.026, 12.0, {"fog": 0.0, "spec": 0.0, "nogi": true, "name": "Between"})
		# (and what so many lit niches throw up: the steps of the vault, one can just make them out)
		z.call("area", Vector3(0, 3.2, q[0]), Vector3.UP, 2.4, q[1], Color(1.0, 0.92, 0.80), 0.040, 13.0, {"fog": 0.0, "spec": 0.0, "nogi": true, "name": "ToTheVault"})
	var low: Array = []
	var high: Array = []
	for j in 8:
		low.append(z.call("spot", Vector3(0, -50, 0), Vector3(0, -51, 0.1), wh, 0.0, 5.8, 38.0, o.merged({"live": true, "name": "Walks%d" % j})))
	for j in 4:
		high.append(z.call("spot", Vector3(0, -50, 0), Vector3(0, -51, 0.1), wh, 0.0, 12.0, 15.0, o.merged({"live": true, "name": "WalksHigh%d" % j, "shadow": false, "fog": 0.0})))
	var mats: Object = z.get("mats")
	var gl: ShaderMaterial = mats.call("mat", "g.niche")
	var host: Node = z.get("host")
	var aim := func(l: SpotLight3D, from: Vector3, to: Vector3) -> void:
		l.transform = Transform3D(Basis.looking_at((to - from).normalized()), from)
	var tk := func(_dt: float) -> void:
		var e: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var here: bool = absf(e.x) < RW + 1.0 and e.z < 1.0 and e.z > -L - 1.0 and absf(e.y) < 3.0
		gl.set_shader_parameter("who", (z as Node3D).transform * (e + Vector3(0, 1.0, 0)) if here else Vector3(0, -1000, 0))
		# the eight nearest niches of the lower row get the lamps, each as bright as it is near; the four over the nearest get less, from
		# across the way
		var c := roundi((-0.4 - e.z) / BAY - 0.5)
		var j := 0
		for di: int in [0, 1, -1, 2]:
			for s: float in [-1.0, 1.0]:
				var i := c + di
				var l: SpotLight3D = low[j]
				var hi: SpotLight3D = high[j] if j < 4 else null
				j += 1
				if not here or i < 0 or i >= N or not there(i) or i in TALL or (i >= FLAT and s < 0.0):
					l.light_energy = 0.0
					if hi != null:
						hi.light_energy = 0.0
					continue
				var p := Vector3(s * (HW - LAMP.x), LAMP.y, bay_z(i))
				var w := 1.0 - smoothstep(3.0, 8.4, Vector2(s * HW - e.x, p.z - e.z).length())
				aim.call(l, p, Vector3(s * (HW + 0.40), 2.10, p.z))
				l.light_energy = 0.0 if tenth(i, s, 0) else 4.6 * w
				if hi != null:
					aim.call(hi, Vector3(-s * 2.5, 9.2, p.z), Vector3(s * (HW + 0.40), 6.25, p.z))
					hi.light_energy = 5.0 * w
	z.call("tick", tk)
