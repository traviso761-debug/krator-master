extends RefCounted
## THE ANCESTORS' GALLERY (module H): 79 metres of one bay, twenty-six times. No window. Two rows of niches a side, a head in each,
## a standing figure every sixth bay, a tenth of them under a cloth, one lamp in ten lit. The lamps between wake as one passes and
## go out behind, so that one walks in a small room of light and the dead are met one at a time. It runs dead straight from the
## well to the Hall of Last Light (WC x sqrt 3: Plan.audit), so the far end is white, and the last three bays are empty.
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

const KEYS := ["ash", "ashd", "blk", "bas", "brz", "brzb", "verd", "cal", "cel", "gilt", "brass", "obs", "musl", "neph", "rug", "f.black", "g.dim", "g.lamp", "mask", "iron"]


static func materials(mats: Object) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_niche.gdshader")
	m.set_shader_parameter("alb", mats.call("tex", "stone.alabaster", "albedo"))
	mats.call("add", "g.niche", {"mat": m, "gi": Color(0.3, 0.25, 0.2), "cast": false})
	mats.call("add", "g.tenth", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.60, 0.28), "energy": 3.4, "tile": 0.9, "lit": 1.0})


static func bay_z(i: int) -> float:
	return -0.4 - BAY * (i + 0.5)


## whose niche it is: "" nobody, else [key, veiled]
static func who(i: int, s: float, row: int) -> Array:
	if i >= FRESH:
		return []
	var h := posmod((i * 37 + (11 if s > 0.0 else 0) + row * 53) * 2654435761, 1000)
	var keys := ["brz", "cal", "cel", "brzb", "verd", "cal", "brz", "cel", "gilt"]
	return [keys[h % keys.size()], h % 10 == 4]


static func tenth(i: int, s: float, row: int) -> bool:
	return row == 0 and (i * 2 + (1 if s > 0.0 else 0)) % 5 == 2 and i < FRESH


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -1.2), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"amb": 0.075, "ambc": Color(0.58, 0.72, 1.0), "fog": 5.5}, true)
	z.set("spec", sp)
	# the floor: black, polished; one brass line down it to the light, a hair of brass at each bay
	k.flat("f.black", Plan.rect(-HW, -L - 0.4, HW, 0.0), 0.0)
	k.sol_box(-HW - 1.4, -0.8, -L - 0.6, HW + 1.4, 0.0, 0.3)
	k.bx("brass", -0.035, 0.0, -L - 0.4, 0.035, 0.004, -0.2, 0.0, "bnsew")
	for i in N + 1:
		k.bx("brass", -HW + 0.4, 0.0, -0.4 - BAY * i - 0.008, HW - 0.4, 0.003, -0.4 - BAY * i + 0.008, 0.0, "bnsew")
	k.wall("ash", Vector2(-HW, 0), Vector2(HW, 0), 0.4, 0.0, H, [{"s": HW, "w": 5.0, "y": 0.0, "h": 4.3}], {"at": Vector2(0, -9), "orders": 1, "od": 0.12, "os": 0.16, "sillkey": "brzb"})
	k.wall("ash", Vector2(-HW, -L), Vector2(HW, -L), 0.4, 0.0, H, [{"s": HW, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2}], {"at": Vector2(0, -9), "orders": 2, "od": 0.10, "os": 0.16, "sillkey": "brzb"})
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * HW, s * (HW + 1.2)), 0.0, -L - 0.4, maxf(s * HW, s * (HW + 1.2)), H, 0.0)
		for i in N:
			var t: Transform3D = k.at(Vector3(s * HW, 0, bay_z(i)), -s * PI * 0.5)
			var tall: bool = i in TALL
			k.put(_bay(k, tall), t)
			k.sol_box(minf(s * HW, s * (HW - 0.34)), 0.0, bay_z(i) - BAY * 0.5 - 0.26, maxf(s * HW, s * (HW - 0.34)), 6.0, bay_z(i) - BAY * 0.5 + 0.26)
			if tall:
				var kinds := [["censor", "brz"], ["proxy", "cal"], ["steward", "verd"], ["quiet", "brzb"]]
				var q: Array = kinds[(TALL.find(i) + (2 if s > 0.0 else 0)) % 4]
				k.put(Parts.statue(k, q[0], "stand", q[1]), t * Transform3D(Basis.from_scale(Vector3.ONE * 2.55), Vector3(0, 1.30, -0.62)))
				k.put(_lamp(k, "g.niche", 1.5), t * Transform3D(Basis.IDENTITY, Vector3(0, 0.955, -0.02)))
				continue
			for row in 2:
				var w := who(i, s, row)
				var y := 1.05 if row == 0 else 5.35
				var sc := 1.72 if row == 0 else 1.40
				if not w.is_empty():
					k.put(Parts.bust(k, w[0], w[1]), t * Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3(0, y, -0.50)))
				k.put(_lamp(k, "g.tenth" if tenth(i, s, row) else "g.niche", 1.2 if row == 0 else 0.9), t * Transform3D(Basis.IDENTITY, Vector3(0, y - 0.015, -0.045)))
	z.call("bronze", "Dead", k.at(Vector3(0, 0, -0.22)), 5.0, 4.3, {"near": 5.5, "key": "brzb", "speed": 0.55})
	# the pilasters at the two ends
	for s: float in [-1.0, 1.0]:
		k.put(_pier(k), k.at(Vector3(s * HW, 0, -0.4), -s * PI * 0.5))
	# benches where the plan says, every thirty metres, against the piers
	for zz: float in [-0.4 - BAY * 10.0, -0.4 - BAY * 20.0]:
		for s: float in [-1.0, 1.0]:
			k.put(Parts.bench(k, 2.2, "blk", "brzb"), k.at(Vector3(s * 3.02, 0, zz), PI * 0.5))
	# the ceiling: a slot of darkness between the corbels, a line of gilt at its lip
	k.flat("ashd", Plan.rect(-1.40, -L, 1.40, 0.0), H, false)
	_fresh(k, z)
	_light(k, z)
	z.call("bounce", Vector3(0, 5.0, -L * 0.5), Vector3(11.5, 11.5, L + 3.0), {"interior": true, "energy": 1.1, "prop": 0.5})
	for q in 4:
		z.call("probe", Vector3(0, 5.0, -10.0 - 19.7 * q), Vector3(9.4, 10.4, 21.0), {"off": Vector3(0, -3.3, 0), "far": 60.0, "blend": 1.5})
	z.call("dust", Vector3(0, 3.0, -L + 12.0), Vector3(7.0, 5.0, 26.0), 160, Color(1.0, 0.95, 0.86), 0.011)


## one bay of one wall, 3 m: the wall at z = 0, +z the gallery. tall: one niche, seven metres
static func _bay(k: Kit, tall: bool) -> String:
	var nm := "gbay_%d" % int(tall)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var ops: Array = []
	if tall:
		ops = [{"s": 1.5, "w": 1.9, "y": 0.94, "h": 7.0, "head": "step", "n": 5, "rise": 1.3, "fill": "gilt", "fill_d": 1.02, "metres": true}]
	else:
		ops = [{"s": 1.5, "w": 1.62, "y": 1.05, "h": 3.05, "head": "step", "n": 4, "rise": 0.72, "fill": "gilt", "fill_d": 0.94, "metres": true},
			{"s": 1.5, "w": 1.22, "y": 5.35, "h": 2.35, "head": "step", "n": 3, "rise": 0.5, "fill": "gilt", "fill_d": 0.78, "metres": true}]
	p.wall("ash", Vector2(-1.5, 0), Vector2(1.5, 0), 1.1, 0.0, 8.4, ops, {"at": Vector2(0, 5), "orders": 2, "od": 0.11, "os": 0.09, "revkey": "ash", "sillkey": "blk", "solid": false})
	p.bx("blk", -1.5, 0.0, 0.0, 1.5, 0.42, 0.10, 0.012, "bnew")
	p.bx("blk", -1.5, 0.42, 0.0, 1.5, 0.50, 0.05, 0.0, "bnew")
	# whose it is: a plate no longer than a forearm
	for y: float in ([0.72] if tall else [0.80, 5.08]):
		p.bx("brass", -0.42, y - 0.065, 0.0, 0.42, y + 0.065, 0.014, 0.004, "n")
	if not tall:
		p.bx("ash", -1.5, 4.55, 0.0, 1.5, 4.66, 0.10, 0.0, "new")
		p.bx("ash", -1.5, 4.66, 0.0, 1.5, 4.86, 0.18, 0.0, "new")
		p.bx("brass", -1.5, 4.745, 0.18, 1.5, 4.775, 0.187, 0.0, "tbnew")
	# the corbels: four steps out over the walk, a line of brass on the last
	for q in 4:
		p.bx("ash", -1.5, 8.40 + 0.40 * q, -0.1, 1.5, 8.80 + 0.40 * q, 0.65 * (q + 1), 0.0, "tnew")
	p.bx("brass", -1.5, 9.62, 2.598, 1.5, 9.66, 2.606, 0.0, "tbnew")
	_pier_at(p, 1.5)
	return nm


## the pier between two bays and the rib it carries across the corbels
static func _pier_at(p: Kit, x: float) -> void:
	p.bx("blk", x - 0.30, 0.0, 0.0, x + 0.30, 0.42, 0.42, 0.012, "bn")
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


## a strip of alabaster in the sill
static func _lamp(k: Kit, key: String, w: float) -> String:
	var nm := "nlamp_%s_%d" % [key, int(w * 10)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.bx(key, -w * 0.5, 0.0, -0.05, w * 0.5, 0.045, 0.05, 0.0, "b")
	p.bx("brzb", -w * 0.5 - 0.03, 0.0, 0.05, w * 0.5 + 0.03, 0.075, 0.065, 0.0, "b")
	return nm


## the newest end: three bays with nobody in them. In one, a plinth, a cloth folded on it, and a plate already cut
static func _fresh(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var zz := bay_z(FRESH)
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * HW, 0, zz), -s * PI * 0.5))
		k.prism("blk", Kit.cruci(0.50, 0.38, 2, 0.08, Vector2(0, -0.50)), 1.05, 1.22)
		if s > 0.0:
			for q in 4:
				k.bx("musl", -0.24 + 0.012 * q, 1.22 + 0.035 * q, -0.66, 0.24 - 0.01 * q, 1.253 + 0.035 * q, -0.34, 0.012, "b")
		k.pop()
	z.call("use", Vector3(3.6, 1.0, zz), "Read the plate", func(_c: Dictionary) -> bool:
		host.call("toast", "It has already been cut", "The plate is new, and the letters in it are sharp. It is a number and not a name. You know the number: it is on the paper in your sleeve.", 10.0)
		return true, {"sub": "The niche is empty. A cloth is folded on the plinth", "reach": 2.8})
	z.call("use", Vector3(-3.4, 1.0, bay_z(TALL[1])), "Bow", func(_c: Dictionary) -> bool:
		host.call("bow")
		host.call("toast", "You bow", "The lamp at its feet stays lit a little longer than the others did.", 6.0)
		return true, {"sub": "Two metres and a half of a person of no height at all", "reach": 2.8})


# ------------------------------------------------------------------ one lamp in ten, and six that follow
static func _light(k: Kit, z: Node3D) -> void:
	var am := Color(1.0, 0.82, 0.56)          # (paler than flame: a deeper amber goes red as it falls off, and nothing here is red)
	for i in N:
		for s: float in [-1.0, 1.0]:
			if tenth(i, s, 0) and not (i in TALL):
				z.call("omni", Vector3(s * (HW - 0.62), 1.50, bay_z(i)), am, 1.25, 5.8, {"att": 0.9, "fog": 0.7, "spec": 0.7, "far": 60.0})
	# the white end: the drum's noon light down the first bays
	# (a lamp for the shadows it throws, and a window, which throws none, for its long reflection in the floor)
	z.call("spot", Vector3(0, 7.0, -L - 9.0), Vector3(0, 1.2, -L + 26.0), Color(1.0, 0.95, 0.86), 26.0, 62.0, 34.0, {"shadow": true, "fog": 1.0, "spec": 0.2, "att": 1.1, "size": 0.5, "name": "WhiteEnd"})
	z.call("area", Vector3(0, 4.2, -L - 0.2), Vector3(0, -0.06, 1), 4.4, 7.6, Color(1.0, 0.95, 0.86), 0.45, 26.0, {"fog": 0.6, "spec": 1.0, "nogi": true})
	# ... and the well's, much less, at the near one
	z.call("area", Vector3(0, 2.2, 0.35), Vector3(0, -0.1, -1), 4.6, 4.0, Color(0.72, 0.84, 1.0), 0.10, 12.0, {"fog": 0.8, "spec": 0.3})
	var pool: Array = []
	for j in 8:
		pool.append(z.call("omni", Vector3(0, -50, 0), am, 0.0, 5.6, {"att": 1.0, "fog": 0.6, "spec": 0.8, "live": true, "name": "Walks%d" % j}))
	var mats: Object = z.get("mats")
	var gl: ShaderMaterial = mats.call("mat", "g.niche")
	var host: Node = z.get("host")
	var tk := func(dt: float) -> void:
		var e: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var here: bool = absf(e.x) < HW + 1.0 and e.z < 1.0 and e.z > -L - 1.0 and absf(e.y) < 3.0
		gl.set_shader_parameter("who", (z as Node3D).transform * (e + Vector3(0, 1.0, 0)) if here else Vector3(0, -1000, 0))
		# the eight nearest niches of the lower row get the lamps, each as bright as it is near
		var c := roundi((-0.4 - e.z) / BAY - 0.5)
		var j := 0
		for di: int in [0, 1, -1, 2]:
			for s: float in [-1.0, 1.0]:
				var i := c + di
				var l: OmniLight3D = pool[j]
				j += 1
				if not here or i < 0 or i >= N:
					l.light_energy = 0.0
					continue
				var p := Vector3(s * (HW - 0.10), 1.42, bay_z(i))
				var d := Vector2(p.x - e.x, p.z - e.z).length()
				var w := 1.0 - smoothstep(3.0, 8.4, d)
				l.position = p
				l.light_energy = 0.0 if tenth(i, s, 0) else 1.7 * w
	z.call("tick", tk)
