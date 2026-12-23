extends RefCounted
## THE REFUGE (module B): the first bay of cybernetics, where a body is given back in porcelain. White, shadowless, exact; the one
## warm thing in it is the skin of whoever lies in the chair. A six-sided theatre under a lamp like a flower, a pit two steps down,
## five bays let into its walls, a gallery for the family behind glass. Through the lock first: one door is always shut.
## Local axes: z = 0 is the well's gallery, -z into the building (due east).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const C := Vector3(0, 0, -20.0)
const R := 15.0
const AP := 12.9904
const H := 12.0
const G := 5.4                # the gallery's floor
const KEYS := ["f.anc", "tube", "cer", "wood", "anc", "ancd", "ash", "blk", "brz", "brass", "gilt", "iron", "obs", "cab", "mask", "alab", "cel", "musl", "velv", "blkc", "f.cer", "f.black", "g.white", "g.cyan", "g.day", "g.warm", "g.dim", "neph"]


static func materials(mats: Object) -> void:
	# the ring about the pit: the ancestors' own deck, dark, so that what is lit is the pit
	mats.call("add", "f.anc", {"s": "sn_floor", "lib": "metal.ancient", "tile": 2.4, "slab": Vector2(1.8, 1.8), "calm": 0.72, "rough_mul": 0.62, "rough_add": 0.02, "vary": 0.13, "joint": 0.014, "joint_metal": 0.0, "joint_col": Vector3(0.012, 0.014, 0.016),
		"tint": "8f979c", "sat": 0.5, "gi": Color(0.10, 0.11, 0.115)})
	mats.call("add", "tiles", {"lib": "tile.hex.ceramic", "tile": 1.6, "tint": "ffffff", "macro_k": 0.1, "rough_mul": 0.5, "sat": 0.2, "gi": Color(0.7, 0.72, 0.72)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -2.0), 0.0])
	z.set_meta("dress", {"wood": "cer", "metal": "ancd", "bronze": "brass", "ceramic": "mask", "stone": "cer", "glow": "g.white", "cloth": "blkc", "lacquer": "obs"})
	var host: Node = z.get("host")
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"gif": 0.22, "exp": 0.98}, true)
	z.set("spec", sp)
	_lock(k, z)
	# the theatre's floor: a ring at the door's level, two steps, the pit
	var o := Plan.hexagon(R + 0.6, 0.0, Vector2(C.x, C.z))
	var p1 := Plan.hexagon(8.2, 0.0, Vector2(C.x, C.z))
	var p2 := Plan.hexagon(7.75, 0.0, Vector2(C.x, C.z))
	var p3 := Plan.hexagon(7.3, 0.0, Vector2(C.x, C.z))
	k.push(Transform3D(Basis.IDENTITY, C))
	k.band("f.anc", Plan.hexagon(R + 0.6), Plan.hexagon(8.55), 0.0)
	k.band("cer", Plan.hexagon(8.55), Plan.hexagon(8.2), 0.0)
	_feeds(k)
	_brink(k)
	k.pop()
	for q: Array in [[p1, p2, 0.0, -0.17], [p2, p3, -0.17, -0.34]]:
		for j in 6:
			var a: Vector2 = q[0][j]
			var b: Vector2 = q[0][(j + 1) % 6]
			var m := (a + b) * 0.5 - Vector2(C.x, C.z)
			k.quad("anc", Vector3(a.x, q[3], a.y), Vector3(b.x, q[3], b.y), Vector3(b.x, q[2], b.y), Vector3(a.x, q[2], a.y), Vector3(-m.x, 0, -m.y))
			if not (j == 4 and q[2] == 0.0):       # (one run in twelve is still alive)
				continue
			k.quad("g.cyan", Vector3(a.x, float(q[2]) - 0.035, a.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(b.x, float(q[2]) - 0.035, b.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(b.x, float(q[2]) - 0.02, b.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(a.x, float(q[2]) - 0.02, a.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(-m.x, 0, -m.y))
		k.band("cer", q[0], q[1], q[3])
	k.flat("f.cer", p3, -0.34)
	k.sol_floor(o, 0.0, 0.2) if false else null
	for j in 6:
		var oo := Plan.hexagon(R + 1.2, 0.0, Vector2(C.x, C.z))
		k.sol_floor(PackedVector2Array([oo[j], oo[(j + 1) % 6], p1[(j + 1) % 6], p1[j]]), 0.0, 0.9)
		var q0 := p1[j]      # (the two steps are a ramp to the feet)
		var q1 := p1[(j + 1) % 6]
		var q2 := p3[(j + 1) % 6]
		var q3 := p3[j]
		k.sol_hull(PackedVector3Array([Vector3(q0.x, 0, q0.y), Vector3(q1.x, 0, q1.y), Vector3(q2.x, -0.34, q2.y), Vector3(q3.x, -0.34, q3.y), Vector3(q0.x, -0.9, q0.y), Vector3(q1.x, -0.9, q1.y), Vector3(q2.x, -0.9, q2.y), Vector3(q3.x, -0.9, q3.y)]))
	k.sol_floor(p2, -0.34, 0.6)
	# walls: six sides, a deep bay in five of them, the lock in the sixth; above, the families' gallery
	for j in 6:
		var a := deg_to_rad(30.0 + 60.0 * j)       # the way out of this side
		var t := Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), C) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -AP))
		k.push(t)
		var door := j == 1
		var w := 7.5
		if door:
			k.wall("cer", Vector2(-w, 0), Vector2(w, 0), 0.8, 0.0, G - 0.5, [{"s": 7.5, "w": 3.0, "h": 3.4}], {"at": Vector2(0, 9), "orders": 2, "od": 0.14, "os": 0.2, "revkey": "anc", "sillkey": "ancd"})
		else:
			k.wall("cer", Vector2(-w, 0), Vector2(w, 0), 0.6, 0.0, G - 0.5, [{"s": 7.5, "w": 7.2, "h": 4.1, "nosill": true}], {"at": Vector2(0, 9), "orders": 1, "od": 0.2, "os": 0.3, "revkey": "anc"})
			_bay(k, z, t, [2, 3, 4, 5, 0].find(j))
		# the gallery: a deck over the bays, a bowed glass front, a dark room behind it with three rows of seats
		k.bx("anc", -w, G - 0.5, -0.6, w, G, 0.55, 0.0, "nwe")
		k.bx("g.cyan" if j in [3, 5] else "ancd", -w + 0.6, G - 0.3, 0.55, w - 0.6 if j != 5 else 1.4, G - 0.26, 0.562, 0.0, "nwe")
		k.quad("f.black", Vector3(-9.4, G, -3.2), Vector3(9.4, G, -3.2), Vector3(w, G, 0.55), Vector3(-w, G, 0.55), Vector3.UP)
		k.quad("wood", Vector3(-9.4, G, -3.2), Vector3(9.4, G, -3.2), Vector3(9.4, G + 3.4, -3.2), Vector3(-9.4, G + 3.4, -3.2), Vector3.BACK)
		k.quad("wood", Vector3(-9.4, G + 3.4, -3.2), Vector3(9.4, G + 3.4, -3.2), Vector3(w, G + 3.4, 0.2), Vector3(-w, G + 3.4, 0.2), Vector3.DOWN)
		for q in 2:
			k.bx("blk", -5.6 + 0.4 * q, G, -2.7 + 1.1 * q, 5.6 - 0.4 * q, G + 0.42, -2.3 + 1.1 * q, 0.02, "b")
			k.bx("velv", -5.5 + 0.4 * q, G + 0.42, -2.66 + 1.1 * q, 5.5 - 0.4 * q, G + 0.48, -2.34 + 1.1 * q, 0.02, "b")
		k.bx("brz", -w, G + 0.95, 0.24, w, G + 1.02, 0.34, 0.012, "we")
		k.quad("glass", Vector3(-w, G, 0.30), Vector3(w, G, 0.30), Vector3(w, G + 3.4, 0.30), Vector3(-w, G + 3.4, 0.30), Vector3.BACK)
		for x: float in [-5.0, -2.5, 0.0, 2.5, 5.0]:
			k.bx("anc", x - 0.05, G, 0.2, x + 0.05, G + 3.4, 0.4, 0.0, "tb")
		k.bx("cer", -w, G + 3.4, -0.6, w, H - 1.4, 0.55, 0.0, "nwe")
		k.bx("ancd", -w + 0.6, G + 3.62, 0.55, w - 0.6, G + 3.66, 0.562, 0.0, "nwe")
		for x: float in [-3.6, 0.0, 3.6]:       # a lamp for every five seats: from the floor of the theatre the families are what is warm
			k.bx("g.warm", x - 0.55, G + 3.34, -1.9, x + 0.55, G + 3.39, -1.6, 0.0, "t")
		for q in 3:       # the ceiling comes in by steps to the lamp
			var x := (AP - 0.9 * q) * 0.57735 + 0.2
			k.bx("cer" if q % 2 == 0 else "anc", -x, H - 1.4 + 0.45 * q, -1.0, x, H - 0.95 + 0.45 * q, 0.55 + 0.9 * (q + 1), 0.0, "tnwe")
		k.sol_box(-w - 1.0, 0.0, -3.6, w + 1.0, H, -3.0) if not door else null
		k.sol_box(-w - 0.4, 0.0, -0.8, -3.6 if not door else -1.5, G, 0.0)
		k.sol_box(3.6 if not door else 1.5, 0.0, -0.8, w + 0.4, G, 0.0)
		k.pop()
		# a slim pier in each corner, a tube of light in it
		var c2 := Vector3(cos(deg_to_rad(60.0 * j)), 0, sin(deg_to_rad(60.0 * j))) * (R - 0.42) + C
		k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(60.0 * j)), c2))
		k.prism("anc", Kit.cruci(0.42, 0.62, 3, 0.09), 0.0, H, {"top": false})
		k.bx("g.white" if j in [0, 2, 3] else "ancd", -0.445, 0.5, -0.045, -0.425, H - 1.6, 0.045, 0.0, "e")
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, C))
	k.flat("cer", Plan.hexagon(R), H + 0.0, false)
	k.pop()
	_lamp(k)
	_table(k, z)
	# the tray of hands
	for s: float in [-1.0, 1.0]:
		k.push(k.at(C + Vector3(s * 5.6, -0.34, 1.2), s * 0.5))
		k.sb("anc", -0.9, 0.0, -0.3, 0.9, 0.92, 0.3, 0.04, "b")
		k.bx("musl", -0.92, 0.92, -0.32, 0.92, 0.94, 0.32, 0.0, "b")
		for q in 5:
			k.push(Transform3D(Basis(Vector3.UP, 0.12 * (q - 2)), Vector3(-0.68 + 0.34 * q, 0.95, 0.0)))
			if s < 0.0:
				_hand(k, 1.0 if q % 2 == 0 else -1.0)
			else:
				k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.12), Vector3(0, 0.0, 0.02)))
				Parts.face(k, "mask", 0.085, 0.07, 10, 14)
				k.pop()
			k.pop()
		k.pop()
	z.call("use", C + Vector3(-5.6, 1.0, 1.2), "Touch one of the hands", func(_c: Dictionary) -> bool:
		host.call("toast", "A left hand", "Porcelain over bronze, and it is warm. It closes on yours very gently, exactly as hard as you do.", 7.0)
		return true, {"sub": "They are laid out in pairs", "reach": 2.6})
	z.call("use", C + Vector3(0, 0.9, 0.0), "Look at the one in the chair", func(_c: Dictionary) -> bool:
		host.call("toast", "He is awake", "He asks what the weather is, outside. You tell him: snow, and sun on it. He thinks about it. Then he asks them to go on.", 8.0)
		return true, {"sub": "The left arm is already done", "reach": 3.0})
	_light(z)


static func _lock(k: Kit, z: Node3D) -> void:
	k.flat("f.cer", Plan.rect(-2.5, -7.4, 2.5, 0.5), 0.0)
	k.sol_box(-3, -0.5, -7.6, 3, 0.0, 0.6)
	for s: float in [-1.0, 1.0]:
		k.wall("cer", Vector2(s * 2.5, -7.05), Vector2(s * 2.5, 0.0), 0.5, 0.0, 4.0, [], {"at": Vector2(0, -3), "solid": true})
		for j in 5:          # ribs, each with nozzles and a line of light
			var zz := -0.8 - 1.32 * j
			k.bx("anc", minf(s * 2.5, s * 2.18), 0.0, zz - 0.16, maxf(s * 2.5, s * 2.18), 3.7, zz + 0.16, 0.05, "b")
			k.bx("g.white", minf(s * 2.18, s * 2.165), 0.25, zz - 0.03, maxf(s * 2.18, s * 2.165), 3.5, zz + 0.03, 0.0, "e" if s > 0 else "w")
			for q in 4:
				k.push(k.at(Vector3(s * 2.17, 0.7 + 0.7 * q, zz + 0.10), -s * PI * 0.5))
				k.lathe_z("ancd", Vector3(0, 0, 0), 0.028, 0.03)
				k.pop()
	for j in 5:
		var zz := -0.8 - 1.32 * j
		k.bx("anc", -2.3, 3.62, zz - 0.16, 2.3, 4.0, zz + 0.16, 0.05, "t")
	k.flat("cer", Plan.rect(-2.5, -7.05, 2.5, 0.0), 4.0, false)
	k.wall("cer", Vector2(-2.5, 0.0), Vector2(2.5, 0.0), 0.5, 0.0, 4.0, [{"s": 2.5, "w": 3.0, "h": 3.4}], {"at": Vector2(0, -3), "sillkey": "ancd", "revkey": "anc"})
	k.wall("cer", Vector2(-2.5, -7.05), Vector2(2.5, -7.05), 0.3, 0.0, 4.0, [{"s": 2.5, "w": 3.0, "h": 3.4}], {"at": Vector2(0, -3), "sillkey": "ancd", "revkey": "anc"})
	# two doors, never both open: the first shuts behind you before the second gives
	var st := {"t": 0.0, "inn": 0.0}
	var leafs := func(q: Kit, s: float) -> void:
		q.bx("anc", minf(s * 0.004, s * 1.496), 0.0, -0.08, maxf(s * 0.004, s * 1.496), 3.4, 0.08, 0.04)
		q.bx("obs", minf(s * 0.5, s * 1.1), 1.3, -0.085, maxf(s * 0.5, s * 1.1), 2.2, 0.085, 0.03)
		q.bx("g.cyan", minf(s * 0.05, s * 0.09), 0.3, -0.084, maxf(s * 0.05, s * 0.09), 3.1, 0.084, 0.0)
	var d1: Dictionary = {}
	var d2: Dictionary = {}
	d1 = z.call("door", "LockOut", k.at(Vector3(0, 0, 0.25)), 3.0, 3.4, func(q: Kit) -> void: leafs.call(q, -1.0), func(q: Kit) -> void: leafs.call(q, 1.0), {"near": 3.4, "speed": 1.4, "when": func() -> bool: return float(d2.get("open", 0.0)) <= 0.0})
	d2 = z.call("door", "LockIn", k.at(Vector3(0, 0, -7.2)), 3.0, 3.4, func(q: Kit) -> void: leafs.call(q, -1.0), func(q: Kit) -> void: leafs.call(q, 1.0), {"near": 7.0, "speed": 1.2, "when": func() -> bool: return float(d1.get("open", 0.0)) <= 0.0 and float(st["inn"]) > 1.6})
	var mist := GPUParticles3D.new()
	mist.name = "Mist"
	mist.amount = 90
	mist.lifetime = 1.8
	mist.emitting = false
	mist.position = Vector3(0, 2.0, -3.5)
	mist.visibility_aabb = AABB(Vector3(-4, -3, -5), Vector3(8, 6, 10))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(2.0, 1.6, 3.0)
	pm.gravity = Vector3(0, -0.5, 0)
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.6
	pm.spread = 180.0
	pm.scale_min = 0.8
	pm.scale_max = 1.8
	var cr := Gradient.new()
	cr.set_color(0, Color(1, 1, 1, 0))
	cr.set_color(1, Color(1, 1, 1, 0))
	cr.add_point(0.25, Color(1, 1, 1, 0.16))
	var ct := GradientTexture1D.new()
	ct.gradient = cr
	pm.color_ramp = ct
	mist.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(1.1, 1.1)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	var g2 := GradientTexture2D.new()
	g2.fill = GradientTexture2D.FILL_RADIAL
	g2.fill_from = Vector2(0.5, 0.5)
	g2.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	g2.gradient = gr
	sm.albedo_texture = g2
	qm.material = sm
	mist.draw_pass_1 = qm
	mist.layers = z.call("layers")
	z.add_child(mist)
	var host: Node = z.get("host")
	z.call("tick", func(dt: float) -> void:
		var lp: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var inside: bool = absf(lp.x) < 2.5 and lp.z < -0.6 and lp.z > -7.0 and absf(lp.y) < 3.0
		var beyond: bool = lp.z <= -7.0 and lp.z > -34.0 and absf(lp.y) < 6.0
		var was: float = st["inn"]
		st["inn"] = 9.0 if beyond else (float(st["inn"]) + dt if inside else 0.0)
		if inside and was < 0.4 and float(st["inn"]) >= 0.4:
			mist.restart()
			mist.emitting = true
			host.call("sound", "hiss", (z as Node3D).transform * Vector3(0, 2, -3.5), 1.0)
		if float(st["inn"]) > 1.5 and mist.emitting:
			mist.emitting = false)


## one hand, palm up, the fingers a little closed; m: left or right
static func _hand(k: Kit, m: float) -> void:
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, 1)), Vector3(0, 0.022, 0)))
	k.bx("mask", -0.042, -0.014, -0.02, 0.042, 0.014, 0.085, 0.012)
	k.tube("brass", PackedVector3Array([Vector3(0, 0, 0.08), Vector3(0, 0, 0.13)]), 0.026, 10, true)
	k.tube("mask", PackedVector3Array([Vector3(0, 0, 0.13), Vector3(0, 0.004, 0.23)]), [0.030, 0.038], 12, true)
	for q in 4:
		var x := -0.032 + 0.0213 * q
		var l: float = [0.072, 0.082, 0.078, 0.060][q if m > 0.0 else 3 - q]
		k.tube("mask", PackedVector3Array([Vector3(x, 0.0, -0.018), Vector3(x * 1.08, 0.006, -0.018 - l * 0.5), Vector3(x * 1.1, 0.024, -0.018 - l)]), [0.0095, 0.0090, 0.0068], 7, true)
		k.ball("brass", Vector3(x * 1.08, 0.006, -0.018 - l * 0.5), 0.0098, 7)
	k.tube("mask", PackedVector3Array([Vector3(m * 0.040, 0.0, 0.05), Vector3(m * 0.066, 0.010, 0.012), Vector3(m * 0.062, 0.026, -0.022)]), [0.012, 0.0105, 0.008], 7, true)
	k.pop()


## what the bays send the table, and it sends them: five runs of cable under glass, let into the ring; at the brink they come out, go
## down the steps in three hoses, and in under the couch
static func _feeds(k: Kit) -> void:
	for j in 6:
		if j == 1:
			continue
		var a := deg_to_rad(30.0 + 60.0 * j)
		k.push(Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3.ZERO))       # (-z is out, to the bay)
		k.bx("cab", -0.24, 0.0, -AP - 0.1, 0.24, 0.003, -7.12, 0.0, "bnsew")
		k.bx("glass", -0.27, 0.0, -AP - 0.1, 0.27, 0.006, -7.12, 0.0, "bnsew")
		for s: float in [-1.0, 1.0]:
			k.bx("anc", minf(s * 0.25, s * 0.33), 0.0, -AP - 0.1, maxf(s * 0.25, s * 0.33), 0.008, -7.10, 0.0, "bns")
		for q in 5:
			k.bx("anc", -0.33, 0.0, -AP + 0.9 + 1.0 * q, 0.33, 0.009, -AP + 0.98 + 1.0 * q, 0.0, "b")
		k.bx("ancd", -0.40, 0.0, -7.32, 0.40, 0.16, -7.06, 0.03, "b")
		for q in 3:
			var x := -0.2 + 0.2 * q
			k.tube("cab", Kit.bend(PackedVector3Array([Vector3(x, 0.09, -7.10), Vector3(x, 0.09, -6.90), Vector3(x, -0.30, -6.20), Vector3(x * 0.9, -0.305, -3.2), Vector3(x * 0.5, -0.305, -1.72), Vector3(x * 0.4, -0.10, -1.45)]), 0.16, 3), 0.032 if q != 1 else 0.045, 7)
		for zz: float in [-5.4, -4.0, -2.6]:
			k.bx("anc", -0.30, -0.34, zz - 0.04, 0.30, -0.255, zz + 0.04, 0.012, "b")
		k.pop()


## the brink of the pit: a low screen of glass in a white rail on every side but the one one comes in by, open at the corners
static func _brink(k: Kit) -> void:
	for j in 6:
		if j == 1:
			continue
		var a := deg_to_rad(30.0 + 60.0 * j)
		k.push(Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3(0, 0, 0)))
		for s: float in [-1.0, 1.0]:
			var x0 := minf(s * 0.62, s * 3.05)
			var x1 := maxf(s * 0.62, s * 3.05)
			k.bx("anc", x0, 0.93, -7.36, x1, 0.99, -7.24, 0.02)
			k.bx("ancd", x0, 0.0, -7.33, x1, 0.05, -7.27, 0.0, "b")
			k.quad("glass", Vector3(x0, 0.05, -7.30), Vector3(x1, 0.05, -7.30), Vector3(x1, 0.93, -7.30), Vector3(x0, 0.93, -7.30), Vector3.BACK)
			for q in 3:
				var x := lerpf(x0 + 0.05, x1 - 0.05, q / 2.0)
				k.bx("anc", x - 0.022, 0.0, -7.34, x + 0.022, 0.93, -7.26, 0.006, "tb")
			k.sol_box(x0, 0.0, -7.40, x1, 1.05, -7.20)
		k.pop()


## what each of the five bays holds. t: the wall's frame, its floor behind z = 0 going back three metres
static func _bay(k: Kit, z: Node3D, t: Transform3D, i: int) -> void:
	k.quad("f.cer", Vector3(-3.6, 0.002, 0.1), Vector3(3.6, 0.002, 0.1), Vector3(3.6, 0.002, -3.0), Vector3(-3.6, 0.002, -3.0), Vector3.UP)
	k.sol_box(-3.7, -0.6, -3.1, 3.7, 0.0, 0.2)
	k.quad("tiles", Vector3(-3.6, 0, -3.0), Vector3(3.6, 0, -3.0), Vector3(3.6, 4.1, -3.0), Vector3(-3.6, 4.1, -3.0), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("tiles", Vector3(s * 3.6, 0, 0), Vector3(s * 3.6, 0, -3.0), Vector3(s * 3.6, 4.1, -3.0), Vector3(s * 3.6, 4.1, 0), Vector3(-s, 0, 0))
		k.sol_box(minf(s * 3.6, s * 3.9), 0.0, -3.0, maxf(s * 3.6, s * 3.9), 4.1, 0.0)
	k.quad("anc", Vector3(-3.6, 4.1, 0.1), Vector3(3.6, 4.1, 0.1), Vector3(3.6, 4.1, -3.0), Vector3(-3.6, 4.1, -3.0), Vector3.DOWN)
	k.bx("ancd", -3.6, 0.0, -3.0, 3.6, 0.12, -2.9, 0.0, "nb")
	k.bx("g.white", -3.0, 4.02, -1.7, 3.0, 4.09, -1.45, 0.0, "t")
	var at := func(x: float, y: float, zz: float) -> Vector3: return t * Vector3(x, y, zz)
	var ry := t.basis.get_euler().y
	match i:
		0, 4:      # bodies waiting: three chassis on their racks, veiled
			for q in 3:
				z.call("prop", "yw_porcelain_chassis_rack", at.call(-2.2 + 2.2 * q, 0, -2.5), ry)
			z.call("prop", "ancients_lab_bench", at.call(0.0, 0, -0.75) if false else at.call(2.6, 0, -1.2), ry - PI * 0.5)
		1:         # the racks and the console
			for q in 4:
				z.call("prop", "ancients_server_rack", at.call(-2.7 + 0.95 * q, 0, -2.4), ry)
			z.call("prop", "yw_neural_busbar_console", at.call(2.3, 0, -2.3), ry)
			z.call("prop", "ancients_control_stand", at.call(0.0, 0, -0.9), ry + PI)
			for q in 5:
				k.tube("cab", Kit.bend(PackedVector3Array([Vector3(-2.7 + 0.95 * minf(q, 3), 2.2, -2.5), Vector3(-2.7 + 0.95 * minf(q, 3), 3.6 + 0.06 * q, -2.6), Vector3(3.4, 3.6 + 0.06 * q, -2.7)]), 0.3, 4), 0.045, 8)
		2:         # those who are being kept
			for q in 3:
				z.call("prop", "yw_wheel_cryo_sarcophagus", at.call(-2.3 + 2.3 * q, 0, -1.6), ry)
				k.bx("anc", -2.75 + 2.3 * q, 1.9, -3.0, -1.85 + 2.3 * q, 3.4, -2.86, 0.04, "n")
				k.bx("g.cyan", -2.6 + 2.3 * q, 2.1, -2.86, -2.0 + 2.3 * q, 2.14, -2.85, 0.0, "n")
				k.bx("g.dim", -2.6 + 2.3 * q, 2.4, -2.86, -2.0 + 2.3 * q, 3.2, -2.852, 0.0, "n")
		3:         # the soul's own shelf
			for q in 3:
				z.call("prop", "yw_phylactery_plinth", at.call(-2.2 + 2.2 * q, 0, -1.9), ry)
			for q in 3:
				k.push(Transform3D(Basis.IDENTITY, Vector3(-2.2 + 2.2 * q, 2.5, -2.92)))
				Parts.face(k, "mask", 0.34, 0.24, 18, 24)
				k.pop()


## the lamp: a hexagon of light, six petals under it, six arms folded round it
static func _lamp(k: Kit) -> void:
	k.push(Transform3D(Basis.IDENTITY, C + Vector3(0, 0, 0)))
	k.prism("cer", Plan.hexagon(4.6), H - 1.0, H, {"bot": true, "top": false})
	k.prism("cer", Plan.hexagon(3.9, 30.0), H - 1.35, H - 1.0, {"bot": true, "top": false})
	k.prism("anc", Plan.hexagon(0.9), H - 5.0, H - 1.3, {"bot": true, "top": false})
	k.prism("g.white", Plan.hexagon(0.72), H - 5.06, H - 5.0, {"bot": true, "top": false})
	for j in 6:
		var a := TAU * j / 6.0 + PI / 6.0
		var f := Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO)       # x outward
		k.push(f)
		# a petal: a long panel of light in a white tray, tipped toward the middle
		k.push(Transform3D(Basis(Vector3.BACK, 0.42), Vector3(1.0, H - 4.55, 0)))
		k.bx("anc", 0.0, 0.0, -0.62, 2.6, 0.14, 0.62, 0.05)
		k.bx("g.white", 0.14, -0.012, -0.48, 2.46, 0.0, 0.48, 0.0, "t")
		for q in 3:
			k.bx("ancd", 0.7 + 0.6 * q, -0.03, -0.5, 0.74 + 0.6 * q, 0.0, 0.5, 0.0, "t")
		k.pop()
		k.tube("ancd", PackedVector3Array([Vector3(2.2, H - 3.4, 0), Vector3(2.6, H - 1.2, 0)]), 0.05, 8)
		k.pop()
		# an arm: shoulder at the ceiling, two joints, a fine tool; two of them are at work
		var b := TAU * j / 6.0
		var out := Vector3(cos(b), 0, sin(b))
		var busy := j in [2, 4]
		var s0 := out * 3.5 + Vector3(0, H - 1.35, 0)
		var s1 := out * (3.9 if not busy else 3.3) + Vector3(0, H - 4.2, 0)
		var s2 := out * (3.0 if not busy else 1.8) + Vector3(0, H - 6.3 if not busy else 2.7, 0)
		var s3 := out * (2.7 if not busy else 0.62) + Vector3(0, H - 7.4 if not busy else 1.25, 0)
		k.tube("anc", PackedVector3Array([s0, s1]), [0.20, 0.13], 12, true)
		k.tube("anc", PackedVector3Array([s1, s2]), [0.13, 0.085], 12, true)
		k.tube("anc", PackedVector3Array([s2, s3]), [0.075, 0.03], 10, true)
		k.tube("gilt", PackedVector3Array([s3, s3 + (s3 - s2).normalized() * 0.16]), [0.014, 0.004], 6, true)
		k.tube("cab", PackedVector3Array([s0 + out * 0.25, s1 + out * 0.24, s2 + out * 0.15]), 0.026, 6)
		k.ball("ancd", s1, 0.19, 14)
		k.ball("ancd", s2, 0.125, 12)
		k.ball("g.cyan", s2 + Vector3(0, -0.11, 0), 0.03, 6)
	k.pop()


## the chair, on a low white dais, and the man in it under a sheet, one arm bare and porcelain
static func _table(k: Kit, z: Node3D) -> void:
	k.push(Transform3D(Basis.IDENTITY, C + Vector3(0, -0.34, 0)))
	k.prism("anc", Plan.hexagon(2.0), 0.0, 0.10, {})
	k.prism("cer", Plan.hexagon(1.6), 0.10, 0.20, {})
	k.sol_cyl(Vector3.ZERO, 1.9, 0.1)
	k.sol_cyl(Vector3.ZERO, 1.52, 0.2)
	# the couch itself
	k.prism("ancd", Plan.hexagon(0.42), 0.20, 0.62, {"top": false})
	k.bx("anc", -0.38, 0.62, -1.05, 0.38, 0.78, 1.05, 0.06)
	k.bx("blkc", -0.33, 0.78, -1.0, 0.33, 0.84, 1.0, 0.03, "b")
	k.sol_box(-0.4, 0.0, -1.1, 0.4, 1.0, 1.1)
	# the sheet, over a body: a heightfield
	var rows: Array = []
	for j in 26:
		var v := -0.62 + 1.62 * j / 25.0           # from the breast to past the feet
		var row := PackedVector3Array()
		for i in 21:
			var u := -0.52 + 1.04 * i / 20.0
			var body := 0.0
			var tz := (v + 0.62) / 1.62
			var trunk := 0.20 * exp(-pow(u / 0.19, 4.0)) * smoothstep(1.02, 0.5, tz)
			var legs := 0.135 * (exp(-pow((u - 0.095) / 0.075, 2.0)) + exp(-pow((u + 0.095) / 0.075, 2.0))) * smoothstep(0.38, 0.55, tz) * smoothstep(1.0, 0.93, tz)
			var feet := 0.20 * (exp(-pow((u - 0.10) / 0.055, 2.0)) + exp(-pow((u + 0.10) / 0.055, 2.0))) * exp(-pow((tz - 0.90) / 0.035, 2.0))
			body = maxf(trunk, maxf(legs, feet))
			var edge := maxf(0.0, absf(u) - 0.36)
			var y := 0.85 + body - edge * 3.0 + 0.008 * sin(u * 31.0 + v * 17.0) * (1.0 if body < 0.05 else 0.3)
			if tz > 0.985:
				y -= 0.2
			row.append(Vector3(clampf(u, -0.42, 0.42) + signf(u) * edge * 0.12, y, v))
		rows.append(row)
	k.sheet("musl", rows, false, -1.0)
	# head and shoulders, on a small white roll; the mask is off, lying beside him: his own face is under a cloth
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.12), Vector3(0, 0.955, -0.80)))
	Parts.face(k, "mask", 0.088, 0.10, 14, 20)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.098, 0.105, 0.125)), Vector3(0, 0.935, -0.80)))
	k.ball("musl", Vector3.ZERO, 1.0, 14)
	k.pop()
	k.tube("musl", PackedVector3Array([Vector3(-0.22, 0.88, -0.86), Vector3(0.22, 0.88, -0.86)]), 0.055, 10, true)
	# the arm that is finished: porcelain, gold at the joints
	k.tube("mask", PackedVector3Array([Vector3(-0.225, 0.985, -0.52), Vector3(-0.34, 0.90, -0.28)]), [0.060, 0.044], 12, true)
	k.ball("gilt", Vector3(-0.34, 0.90, -0.28), 0.045, 12)
	k.tube("mask", PackedVector3Array([Vector3(-0.34, 0.90, -0.28), Vector3(-0.40, 0.905, -0.02)]), [0.042, 0.030], 12, true)
	k.ball("gilt", Vector3(-0.40, 0.905, -0.01), 0.030, 10)
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.22), Vector3(-0.415, 0.888, 0.06)))
	_hand(k, 1.0)
	k.pop()
	k.pop()


static func _light(z: Node3D) -> void:
	var w := Color(0.93, 0.98, 1.0)
	z.call("spot", C + Vector3(0, H - 5.1, 0), C, w, 7.0, 14.0, 40.0, {"shadow": true, "size": 0.5, "fog": 2.2, "att": 0.7, "name": "Theatre", "edge": 0.55})
	for j in 6:
		var a := TAU * j / 6.0 + PI / 6.0
		var o := Vector3(cos(a), 0, sin(a))
		z.call("area", C + o * 2.2 + Vector3(0, H - 3.9, 0), Vector3(-0.35 * o.x, -1, -0.35 * o.z), 2.2, 0.9, w, 0.42, 13.0, {"fog": 0.3, "spec": 0.5})
		if j != 1:
			z.call("omni", C + o * 14.2 + Vector3(0, 3.7, 0), w, 0.95, 6.0, {"att": 0.9, "fog": 0.2})
		z.call("omni", C + o * 14.6 + Vector3(0, G + 2.7, 0), Color(1.0, 0.80, 0.54), 1.15, 6.5, {"att": 1.0, "fog": 0.0})
	for j in 3:
		z.call("omni", Vector3(0, 3.1, -1.2 - 2.4 * j), w, 0.6, 5.0, {"att": 1.0, "fog": 0.5})
	z.call("bounce", C + Vector3(0, H * 0.5, 2.0), Vector3(36.0, H + 3.0, 36.0), {"interior": true, "energy": 0.8, "prop": 0.6})
	z.call("probe", C + Vector3(0, H * 0.5, 0), Vector3(31.0, H + 0.4, 27.0), {"off": Vector3(0, -3.4, 4.0)})
	z.call("probe", Vector3(0, 2.0, -3.5), Vector3(5.2, 4.2, 7.4), {})
