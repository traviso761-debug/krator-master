extends RefCounted
## THE REFUGE (module B): the first bay of cybernetics, where a body is given back in porcelain. One lamp, and what it is pointed at:
## the one warm thing in the place is the skin of whoever lies in the chair. A six-sided theatre, dark green and wet as a dairy, under a
## lamp like a flower of which only the heart still burns; a pit two steps down; five bays let into its walls; a gallery behind glass.
## The families sit to the sides of it. Across from the door stand twelve who have all lain where he lies, and they have one face.
## Through the lock first: one door is always shut.
## Local axes: z = 0 is the well's gallery, -z into the building (due east).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Face := preload("res://sanctum/sn_face.gd")
const Person := preload("res://sanctum/sn_person.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const C := Vector3(0, 0, -20.0)
const R := 15.0
const AP := 12.9904
const H := 12.0
const G := 5.4                # the gallery's floor
const BUSY := {1: Vector3(0.452, 0.605, -0.02), 5: Vector3(0.222, 0.668, -0.548)}      # the arms at work, and what at: the wrist, the shoulder's seam
const WATCH := 4              # the side across from the door, where they stand
const STANDS := [-4.5, -3.75, -3.0, -2.0, -1.25, -0.5, 0.5, 1.25, 2.0, 3.0, 3.75, 4.5]      # (three to a pane)
const KEYS := ["f.anc", "tube", "cer", "wood", "anc", "ancd", "ash", "blk", "brz", "brass", "gilt", "iron", "obs", "cab", "mask", "alab", "cel", "musl", "musl.s", "velv", "blkc", "f.cer", "f.black", "g.white", "g.cyan", "g.day", "g.warm", "g.dim", "g.off", "neph", "f.celad", "wall.c", "skin", "porc", "g.pale", "tiles"]


static func materials(mats: Object) -> void:
	# the ring about the pit: the ancestors' own deck, dark, so that what is lit is the pit
	mats.call("add", "f.anc", {"s": "sn_floor", "lib": "metal.ancient", "tile": 2.4, "slab": Vector2(1.8, 1.8), "calm": 0.72, "rough_mul": 0.62, "rough_add": 0.02, "vary": 0.13, "joint": 0.014, "joint_metal": 0.0, "joint_col": Vector3(0.012, 0.014, 0.016),
		"tint": "8f979c", "sat": 0.5, "gi": Color(0.10, 0.11, 0.115)})
	# the pit: celadon gone grey, a third as light as a sheet of paper, so that what lies on it can be white
	mats.call("add", "f.celad", {"s": "sn_floor", "lib": "cyber.ceramic.surgical", "lib2": "metal.ancient.white.macro", "tile": 2.0, "slab": Vector2(1.2, 1.2), "pat": 2, "p0": 3.0, "p1": 0.15, "rough_mul": 0.55, "vary": 0.10, "joint": 0.010,
		"joint_col": Vector3(0.05, 0.065, 0.06), "tint": "a3b5aa", "sat": 0.7, "gi": Color(0.33, 0.40, 0.36)})
	mats.call("add", "tiles", {"lib": "tile.hex.ceramic", "tile": 1.6, "tint": "8fa89b", "macro_k": 0.15, "rough_mul": 0.5, "sat": 0.3, "gi": Color(0.24, 0.32, 0.28)})
	mats.call("add", "wall.c", {"lib": "cyber.ceramic.surgical", "tile": 2.0, "tint": "6a8378", "rough_mul": 0.62, "macro_k": 0.22, "sat": 0.6, "gi": Color(0.12, 0.17, 0.145)})
	# the sheet hangs along the lamp's rays: a cloth that shadowed itself there would be drawn all over with the contour lines of its own depth
	mats.call("add", "musl.s", (mats.call("spec", "musl") as Dictionary).merged({"cast": false, "both": true, "nscale": 0.07}, true))      # (nor may its threads stand up: along the rays each is either lit or not)
	mats.call("add", "porc", {"lib": "ceramic.mask.porcelain", "tile": 1.0, "rough_mul": 0.7, "tint": "b4b1ab", "nscale": 0.15})
	mats.call("add", "skin", {"lib": "plaster", "tile": 0.7, "tint": "c4946f", "gain": 1.55, "sat": 0.0, "calm": 0.94, "nscale": 0.03, "rough_mul": 0.62, "spec": 0.35, "macro_k": 0.03, "gi": Color(0.5, 0.3, 0.17)})
	mats.call("add", "g.pale", {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.80, 0.92, 0.90), "energy": 0.16, "tile": 1.0, "rim": 0.9, "lit": 1.0})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -2.0), 0.0])
	z.set_meta("dress", {"wood": "cer", "metal": "ancd", "bronze": "brass", "ceramic": "mask", "stone": "cer", "glow": "g.white", "cloth": "blkc", "lacquer": "obs"})
	var host: Node = z.get("host")
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"gif": 0.20, "exp": 1.06, "fog": 3.0, "ambc": Color(0.62, 0.80, 0.78), "ambe": 0.05}, true)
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
			if not (j == 5 and q[2] == 0.0):       # (one run in twelve is still alive)
				continue
			k.quad("g.cyan", Vector3(a.x, float(q[2]) - 0.035, a.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(b.x, float(q[2]) - 0.035, b.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(b.x, float(q[2]) - 0.02, b.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(a.x, float(q[2]) - 0.02, a.y) - Vector3(m.x, 0, m.y) * 0.0006, Vector3(-m.x, 0, -m.y))
		k.band("cer", q[0], q[1], q[3])
	k.flat("f.celad", p3, -0.34)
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
			k.wall("wall.c", Vector2(-w, 0), Vector2(w, 0), 0.8, 0.0, G - 0.5, [{"s": 7.5, "w": 3.0, "h": 3.4}], {"at": Vector2(0, 9), "orders": 2, "od": 0.14, "os": 0.2, "revkey": "anc", "sillkey": "ancd", "back": true, "backkey": "cer"})      # (its back is the lock's own end)
		else:
			k.wall("wall.c", Vector2(-w, 0), Vector2(w, 0), 0.6, 0.0, G - 0.5, [{"s": 7.5, "w": 7.2, "h": 4.1, "nosill": true}], {"at": Vector2(0, 9), "orders": 1, "od": 0.2, "os": 0.3, "revkey": "anc"})
			_bay(k, z, t, [2, 3, 4, 5, 0].find(j))
		# the gallery: a deck over the bays, a bowed glass front, a dark room behind it with three rows of seats
		k.bx("ancd", -w, G - 0.5, -0.6, w, G, 0.55, 0.0, "nwet")
		k.bx("anc", -w, G - 0.06, 0.55, w, G, 0.60, 0.0, "nwe")
		for q: Array in ([[-w + 0.6, 1.7, "g.cyan"], [1.7, w - 0.6, "g.off"]] if j == 3 else [[-w + 0.6, w - 0.6, "g.off"]]):
			k.bx(q[2], q[0], G - 0.3, 0.55, q[1], G - 0.26, 0.562, 0.0, "nwe")
		k.quad("f.black", Vector3(-9.4, G + 0.004, -3.2), Vector3(9.4, G + 0.004, -3.2), Vector3(w, G + 0.004, 0.55), Vector3(-w, G + 0.004, 0.55), Vector3.UP)
		# (the families' boxes are boarded and warm. The Twelve have no box: the wall behind them is the Ancients' own white, bare, so that against it one sees who stands there)
		k.quad("cer" if j == WATCH else "wood", Vector3(-9.4, G, -3.2), Vector3(9.4, G, -3.2), Vector3(9.4, G + 3.4, -3.2), Vector3(-9.4, G + 3.4, -3.2), Vector3.BACK)
		var we := lerpf(9.4, w, 2.6 / 3.4)      # (the boards end where the wall over the glass begins: one over the other they tore like paper)
		k.quad("wood", Vector3(-9.4, G + 3.4, -3.2), Vector3(9.4, G + 3.4, -3.2), Vector3(we, G + 3.4, -0.6), Vector3(-we, G + 3.4, -0.6), Vector3.DOWN)
		for q in (2 if j != WATCH else 0):
			k.bx("blk", -5.6 + 0.4 * q, G, -2.7 + 1.1 * q, 5.6 - 0.4 * q, G + 0.42, -2.3 + 1.1 * q, 0.02, "b")
			k.bx("velv", -5.5 + 0.4 * q, G + 0.42, -2.66 + 1.1 * q, 5.5 - 0.4 * q, G + 0.48, -2.34 + 1.1 * q, 0.02, "b")
		k.bx("brz", -w, G + 0.95, 0.24, w, G + 1.02, 0.34, 0.012, "we")
		k.quad("glass", Vector3(-w, G, 0.30), Vector3(w, G, 0.30), Vector3(w, G + 3.4, 0.30), Vector3(-w, G + 3.4, 0.30), Vector3.BACK)
		for x: float in [-5.0, -2.5, 0.0, 2.5, 5.0]:
			k.bx("anc", x - 0.05, G, 0.2, x + 0.05, G + 3.4, 0.4, 0.0, "tb")
		k.bx("wall.c", -w, G + 3.4, -0.6, w, H - 1.4, 0.55, 0.0, "nwe")
		k.bx("ancd", -w + 0.6, G + 3.62, 0.55, w - 0.6, G + 3.66, 0.562, 0.0, "nwe")
		if j in [0, 2, 5]:       # a lamp on the back wall, turned down: from the floor of the theatre the families are what is warm
			for x: float in [-3.6, 3.6]:
				k.bx("brz", x - 0.10, G + 1.86, -3.2, x + 0.10, G + 2.30, -3.12, 0.01, "n")
				k.bx("g.dim", x - 0.07, G + 1.92, -3.12, x + 0.07, G + 2.24, -3.09, 0.0, "n")
		for q in 3:       # the ceiling comes in by steps to the lamp
			var x := (AP - 0.9 * q) * 0.57735 + 0.2
			k.bx("wall.c" if q % 2 == 0 else "ancd", -x, H - 1.4 + 0.45 * q, -1.0, x, H - 0.95 + 0.45 * q, 0.55 + 0.9 * (q + 1), 0.0, "tnwe")
		k.sol_box(-w - 1.0, 0.0, -3.6, w + 1.0, H, -3.0) if not door else null
		k.sol_box(-w - 0.4, 0.0, -0.8, -3.6 if not door else -1.5, G, 0.0)
		k.sol_box(3.6 if not door else 1.5, 0.0, -0.8, w + 0.4, G, 0.0)
		k.pop()
		# a slim pier in each corner, a tube of light in it
		var c2 := Vector3(cos(deg_to_rad(60.0 * j)), 0, sin(deg_to_rad(60.0 * j))) * (R - 0.42) + C
		k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(60.0 * j)), c2))
		k.prism("anc", Kit.cruci(0.42, 0.62, 3, 0.09), 0.0, H, {"top": false})
		for q in 4:
			k.sol_box(-0.42 + 0.09 * q, 0.0, -0.35 - 0.09 * q, 0.42 - 0.09 * q, 6.0, 0.35 + 0.09 * q)
		k.bx("g.cyan" if j == 3 else "g.off", -0.445, 0.5, -0.045, -0.425, H - 1.6, 0.045, 0.0, "e")
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, C))
	k.flat("ancd", Plan.hexagon(R), H + 0.0, false)
	k.pop()
	_lamp(k, z)
	_table(k, z)
	_watchers(k, z)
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
		host.call("toast", "A left hand", "Porcelain over bronze, and it is warm. It closed on mine very gently, exactly as hard as I did. I let go first.", 7.0)
		(z.get_meta("watch") as Dictionary)["look"] = 8.0        # (and up behind the glass twelve faces turn from the table to whoever that was)
		return true, {"sub": "They are laid out in pairs", "reach": 2.6})
	z.call("use", C + Vector3(0, 1.3, 6.4), "Look up", func(_c: Dictionary) -> bool:
		host.call("toast", "Twelve of them have come", "They come whenever somebody lies in the chair, and stand where a family would. Every one of them has lain in it. They were twelve people once, and it is no longer possible to say which. In my lists they stand as one person, written out twelve times. I took it for a copying error once, and corrected it. Nobody complained.", 11.0)
		return true, {"sub": "Somebody is standing behind the glass", "reach": 2.6})
	z.call("use", C + Vector3(0, 0.9, 0.0), "Look at the one in the chair", func(_c: Dictionary) -> bool:
		host.call("toast", "He is awake", "He asked me what the weather was, outside. I told him: snow, and sun on it. He thought about that for a while. Then he asked them to go on. It was laid down that I should not be asked anything here. I have not reported it.", 8.0)
		return true, {"sub": "The left arm is already done", "reach": 3.0})
	_light(z)


## half of the lock's door
static func _leaf(q: Kit, s: float) -> void:
	q.bx("anc", minf(s * 0.004, s * 1.496), 0.0, -0.08, maxf(s * 0.004, s * 1.496), 3.4, 0.08, 0.04)
	q.bx("obs", minf(s * 0.5, s * 1.1), 1.3, -0.085, maxf(s * 0.5, s * 1.1), 2.2, 0.085, 0.03)
	q.bx("g.cyan", minf(s * 0.05, s * 0.09), 0.3, -0.084, maxf(s * 0.05, s * 0.09), 3.1, 0.084, 0.0)


## what stands in this room's doorway on the Well while the room itself is not drawn (sanctum.gd, _show_neighbours): its door, shut
static func blind(k: Kit) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.25)))
	for s: float in [-1.0, 1.0]:
		_leaf(k, s)
	k.pop()


static func _lock(k: Kit, z: Node3D) -> void:
	var end := C.z + AP + 0.8      # the back of the theatre's wall: one wall between the two rooms, and the second door runs in its thickness
	k.flat("f.cer", Plan.rect(-2.5, C.z + (R + 0.6) * 0.8660254, 2.5, 0.0), 0.0)      # (from the edge of the theatre's own to the edge of the walkway's)
	k.sol_box(-3, -0.5, -7.6, 3, 0.0, 0.6)
	for s: float in [-1.0, 1.0]:
		k.wall("cer", Vector2(s * 2.5, end), Vector2(s * 2.5, 0.0), 0.5, 0.0, 4.0, [], {"at": Vector2(0, -3), "solid": true})
		for j in 5:          # ribs, each with nozzles and a line of light
			var zz := -0.8 - 1.18 * j
			k.bx("anc", minf(s * 2.5, s * 2.18), 0.0, zz - 0.16, maxf(s * 2.5, s * 2.18), 3.7, zz + 0.16, 0.05, "b")
			k.bx("g.white", minf(s * 2.18, s * 2.165), 0.25, zz - 0.03, maxf(s * 2.18, s * 2.165), 3.5, zz + 0.03, 0.0, "e" if s > 0 else "w")
			for q in 4:
				k.push(k.at(Vector3(s * 2.182, 0.7 + 0.7 * q, zz + 0.10), -s * PI * 0.5))
				k.lathe_z("ancd", Vector3(0, 0, 0), 0.028, 0.03)
				k.pop()
	for j in 5:
		var zz := -0.8 - 1.18 * j
		k.bx("anc", -2.3, 3.62, zz - 0.16, 2.3, 4.0, zz + 0.16, 0.05, "t")
	k.flat("cer", Plan.rect(-2.5, end, 2.5, 0.0), 4.0, false)
	k.wall("cer", Vector2(-2.5, 0.0), Vector2(2.5, 0.0), 0.5, 0.0, 4.0, [{"s": 2.5, "w": 3.0, "h": 3.4, "deep": 0.25}], {"at": Vector2(0, -3), "sillkey": "ancd", "revkey": "anc"})      # (the other half of its thickness is the Well's)
	# two doors, never both open: the first shuts behind you before the second gives
	var st := {"t": 0.0, "inn": 0.0}
	var d1: Dictionary = {}
	var d2: Dictionary = {}
	d1 = z.call("door", "LockOut", k.at(Vector3(0, 0, 0.25)), 3.0, 3.4, func(q: Kit) -> void: _leaf(q, -1.0), func(q: Kit) -> void: _leaf(q, 1.0), {"near": 3.4, "speed": 1.4, "when": func() -> bool: return float(d2.get("open", 0.0)) <= 0.0})
	d2 = z.call("door", "LockIn", k.at(Vector3(0, 0, end - 0.42)), 3.0, 3.4, func(q: Kit) -> void: _leaf(q, -1.0), func(q: Kit) -> void: _leaf(q, 1.0), {"near": 7.0, "speed": 1.2, "when": func() -> bool: return float(d1.get("open", 0.0)) <= 0.0 and float(st["inn"]) > 1.6})
	z.set_meta("shut", func() -> bool: return float(d1.get("open", 0.0)) <= 0.0)
	var mist := GPUParticles3D.new()
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		var inside: bool = absf(lp.x) < 2.5 and lp.z < -0.6 and lp.z > end - 0.2 and absf(lp.y) < 3.0
		var beyond: bool = lp.z <= end - 0.2 and lp.z > -34.0 and absf(lp.y) < 6.0
		var was: float = st["inn"]
		st["inn"] = 9.0 if beyond else (float(st["inn"]) + dt if inside else 0.0)
		if inside and was < 0.4 and float(st["inn"]) >= 0.4:
			mist.restart()
			mist.emitting = true
			host.call("sound", "hiss", (z as Node3D).transform * Vector3(0, 2, -3.5), 1.0)
		if float(st["inn"]) > 1.5 and mist.emitting:
			mist.emitting = false)


## one hand, palm up, the fingers a little closed; m: left or right
static func _hand(k: Kit, m: float, key := "mask", joint := "brass") -> void:
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, 1)), Vector3(0, 0.022, 0)))
	k.bx(key, -0.042, -0.014, -0.02, 0.042, 0.014, 0.085, 0.012)
	k.tube(joint, PackedVector3Array([Vector3(0, 0, 0.08), Vector3(0, 0, 0.13)]), 0.026, 10, true)
	k.tube(key, PackedVector3Array([Vector3(0, 0, 0.13), Vector3(0, 0.004, 0.23)]), [0.030, 0.038], 12, true)
	for q in 4:
		var x := -0.032 + 0.0213 * q
		var l: float = [0.072, 0.082, 0.078, 0.060][q if m > 0.0 else 3 - q]
		k.tube(key, PackedVector3Array([Vector3(x, 0.0, -0.018), Vector3(x * 1.08, 0.006, -0.018 - l * 0.5), Vector3(x * 1.1, 0.024, -0.018 - l)]), [0.0095, 0.0090, 0.0068], 7, true)
		k.ball(joint, Vector3(x * 1.08, 0.006, -0.018 - l * 0.5), 0.0098, 7)
	k.tube(key, PackedVector3Array([Vector3(m * 0.040, 0.0, 0.05), Vector3(m * 0.066, 0.010, 0.012), Vector3(m * 0.062, 0.026, -0.022)]), [0.012, 0.0105, 0.008], 7, true)
	k.pop()


## what the bays send the table, and it sends them: five runs of cable under glass, let into the ring, down both steps and on through the
## floor of the pit to the foot of the couch. (Below the brink they lay loose, three hoses each, across the one floor in the building
## where somebody walks with a knife)
static func _feeds(k: Kit) -> void:
	for j in 6:
		if j == 1:
			continue
		var a := deg_to_rad(30.0 + 60.0 * j)
		k.push(Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3.ZERO))       # (-z is out, to the bay)
		var fz := -AP + 0.1      # (where the bay's own floor begins)
		var z1 := -8.2 * 0.8660254       # the edges of the two steps
		var z2 := -7.75 * 0.8660254
		for q: Array in [[0.0, fz, z1], [-0.17, z1, z2], [-0.34, z2, -1.74]]:      # [the floor it lies in, from, to]
			var y: float = q[0]
			var a0: float = q[1]
			var a1: float = q[2]
			k.bx("cab", -0.24, y, a0, 0.24, y + 0.003, a1, 0.0, "bnsew")
			k.bx("glass", -0.27, y, a0, 0.27, y + 0.007, a1, 0.0, "bnsew")
			for s: float in [-1.0, 1.0]:
				k.bx("anc", minf(s * 0.25, s * 0.33), y, a0, maxf(s * 0.25, s * 0.33), y + 0.009, a1, 0.0, "bns")
			var n := maxi(1, roundi((a1 - a0) / 1.0))
			for i in range(1, n):
				var zz := lerpf(a0, a1, float(i) / n)
				k.bx("anc", -0.33, y, zz - 0.04, 0.33, y + 0.009, zz + 0.04, 0.0, "b")
		for q: Array in [[z1, 0.0], [z2, -0.17]]:      # down the faces of the steps, a white lip over each
			var zf: float = q[0]
			var y: float = q[1]
			k.bx("cab", -0.24, y - 0.17, zf, 0.24, y, zf + 0.006, 0.0, "tbnew")
			k.bx("glass", -0.27, y - 0.17, zf, 0.27, y, zf + 0.010, 0.0, "tbnew")
			for s: float in [-1.0, 1.0]:
				k.bx("anc", minf(s * 0.25, s * 0.33), y - 0.17, zf, maxf(s * 0.25, s * 0.33), y, zf + 0.012, 0.0, "tbn")
			k.bx("anc", -0.33, y - 0.012, zf - 0.03, 0.33, y + 0.010, zf + 0.014, 0.0, "b")
		k.bx("ancd", -0.36, -0.34, -1.78, 0.36, -0.245, -1.66, 0.012, "b")      # (the socket in the side of the step)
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
	k.quad("f.celad", Vector3(-3.6, 0.002, 0.1), Vector3(3.6, 0.002, 0.1), Vector3(3.6, 0.002, -3.0), Vector3(-3.6, 0.002, -3.0), Vector3.UP)
	k.sol_box(-3.7, -0.6, -3.1, 3.7, 0.0, 0.2)
	k.quad("tiles", Vector3(-3.6, 0, -3.0), Vector3(3.6, 0, -3.0), Vector3(3.6, 4.1, -3.0), Vector3(-3.6, 4.1, -3.0), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("tiles", Vector3(s * 3.6, 0, -0.6), Vector3(s * 3.6, 0, -3.0), Vector3(s * 3.6, 4.1, -3.0), Vector3(s * 3.6, 4.1, -0.6), Vector3(-s, 0, 0))
		k.sol_box(minf(s * 3.6, s * 3.9), 0.0, -3.0, maxf(s * 3.6, s * 3.9), 4.1, 0.0)
	k.quad("anc", Vector3(-3.6, 4.1, -0.6), Vector3(3.6, 4.1, -0.6), Vector3(3.6, 4.1, -3.0), Vector3(-3.6, 4.1, -3.0), Vector3.DOWN)
	k.bx("ancd", -3.6, 0.0, -3.0, 3.6, 0.12, -2.9, 0.0, "nb")
	k.bx("g.pale" if i in [2, 3] else "g.off", -3.0, 4.02, -1.7, 3.0, 4.09, -1.45, 0.0, "t")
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


## the lamp: six long petals gone out, and in the middle a hexagon of light no wider than a man is tall; six arms folded round it, two of
## them at work
static func _lamp(k: Kit, z: Node3D) -> void:
	k.push(Transform3D(Basis.IDENTITY, C + Vector3(0, 0, 0)))
	k.prism("ancd", Plan.hexagon(4.6), H - 1.0, H, {"bot": true, "top": false})
	k.prism("wall.c", Plan.hexagon(3.9, 30.0), H - 1.35, H - 1.0, {"bot": true, "top": false})
	k.prism("anc", Plan.hexagon(0.9), H - 5.0, H - 1.3, {"bot": true, "top": false})
	k.prism("g.white", Plan.hexagon(0.72), H - 5.06, H - 5.0, {"bot": true, "top": false})
	k.prism("ancd", Plan.hexagon(0.80), H - 5.16, H - 5.0, {"bot": false, "top": false})
	k.prism("ancd", Plan.hexagon(0.76), H - 5.16, H - 5.06, {"in": true, "bot": false, "top": false})      # (the lip round it has an inside: one lies under it)
	k.band("ancd", Plan.hexagon(0.80), Plan.hexagon(0.76), H - 5.16, false)
	for j in 6:
		var a := TAU * j / 6.0 + PI / 6.0
		var f := Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO)       # x outward
		k.push(f)
		# a petal: a long panel of light in a white tray, tipped toward the middle
		k.push(Transform3D(Basis(Vector3.BACK, 0.42), Vector3(1.0, H - 4.55, 0)))
		k.bx("anc", 0.0, 0.0, -0.62, 2.6, 0.14, 0.62, 0.05)
		k.bx("g.pale", 0.14, -0.012, -0.48, 2.46, 0.0, 0.48, 0.0, "t")
		for q in 3:
			k.bx("ancd", 0.7 + 0.6 * q, -0.03, -0.5, 0.74 + 0.6 * q, 0.0, 0.5, 0.0, "t")
		k.pop()
		k.tube("ancd", PackedVector3Array([Vector3(2.2, H - 3.4, 0), Vector3(2.6, H - 1.2, 0)]), 0.05, 8)
		k.pop()
		# an arm: shoulder at the ceiling, two joints, a fine tool
		var b := TAU * j / 6.0
		var out := Vector3(cos(b), 0, sin(b))
		var busy := j in BUSY
		var s0 := out * 3.5 + Vector3(0, H - 1.35, 0)
		var s1 := out * (3.9 if not busy else 3.3) + Vector3(0, H - 4.2, 0)
		var s2 := out * (3.0 if not busy else 1.55) + Vector3(0, H - 6.3 if not busy else 2.35, 0)
		var s3 := out * 2.7 + Vector3(0, H - 7.4, 0)
		k.tube("anc", PackedVector3Array([s0, s1]), [0.20, 0.13], 12, true)
		k.tube("anc", PackedVector3Array([s1, s2]), [0.13, 0.085], 12, true)
		k.tube("cab", PackedVector3Array([s0 + out * 0.25, s1 + out * 0.24, s2 + out * 0.15]), 0.026, 6)
		k.ball("ancd", s1, 0.19, 14)
		k.ball("ancd", s2, 0.125, 12)
		if not busy:
			k.tube("anc", PackedVector3Array([s2, s3]), [0.075, 0.03], 10, true)
			k.tube("gilt", PackedVector3Array([s3, s3 + (s3 - s2).normalized() * 0.16]), [0.014, 0.004], 6, true)
			continue
		# the ones that work: from the elbow down they move, by as much as a hand does that is sewing
		k.ball("g.cyan", s2 + Vector3(0, -0.11, 0), 0.026, 6)
		var tip: Vector3 = BUSY[j]
		var d := (tip - s2).normalized()
		var q := Kit.new()
		var L := s2.distance_to(tip)
		q.tube("anc", PackedVector3Array([Vector3.ZERO, d * (L - 0.46)]), [0.075, 0.034], 22, true)
		q.tube("iron", PackedVector3Array([d * (L - 0.468), d * (L - 0.452)]), 0.0385, 22, true)
		q.ball("cer", d * (L - 0.42), 0.040, 20)
		q.tube("iron", PackedVector3Array([d * (L - 0.39), d * (L - 0.376)]), 0.026, 18, true)
		q.tube("brass", PackedVector3Array([d * (L - 0.40), d * (L - 0.16)]), [0.019, 0.010], 16, true)
		q.tube("gilt", PackedVector3Array([d * (L - 0.16), d * L]), [0.007, 0.0016], 6, true)
		q.ball("g.day", d * (L - 0.004), 0.0035, 6)
		var arm: Node3D = z.call("mover", "Arm%d" % j, q, Transform3D(Basis.IDENTITY, C + s2))
		var ph := 1.9 * j
		var t := {"t": 0.0}
		z.call("tick", func(dt: float) -> void:
			t["t"] = float(t["t"]) + dt
			var u: float = t["t"]
			var rest := smoothstep(0.55, 0.75, sin(u * 0.37 + ph))       # (a stitch, a stitch, and it lifts to look)
			arm.rotation = Vector3(0.006 * sin(u * 5.1 + ph) * (1.0 - rest) - 0.050 * rest, 0.0, 0.008 * sin(u * 2.3 + ph) * (1.0 - rest) + 0.045 * rest))
	k.pop()


## the chair, on two dark steps, and the man in it: his own skin as far as the sheet, his own right arm, and the left one new
static func _table(k: Kit, z: Node3D) -> void:
	k.push(Transform3D(Basis.IDENTITY, C + Vector3(0, -0.34, 0)))
	k.prism("ancd", Plan.hexagon(2.0), 0.0, 0.10, {})
	k.prism("obs", Plan.hexagon(1.6), 0.10, 0.20, {})
	k.sol_cyl(Vector3.ZERO, 1.9, 0.1)
	k.sol_cyl(Vector3.ZERO, 1.52, 0.2)
	# the couch itself
	k.prism("ancd", Plan.hexagon(0.42), 0.20, 0.62, {"top": false})
	k.bx("obs", -0.40, 0.62, -1.08, 0.40, 0.78, 1.08, 0.06)
	k.bx("brass", -0.405, 0.69, -1.02, 0.405, 0.70, 1.02, 0.0, "tb")
	k.bx("blkc", -0.35, 0.78, -1.03, 0.35, 0.84, 1.03, 0.03, "b")
	for s: float in [-1.0, 1.0]:      # a rest for each arm
		k.bx("obs", minf(s * 0.38, s * 0.54), 0.80, -0.40, maxf(s * 0.38, s * 0.54), 0.855, 0.24, 0.02)
	k.sol_box(-0.5, 0.0, -1.1, 0.5, 1.0, 1.1)
	# the sheet, over a body, from the lowest rib to past the feet. Beside his arms it is tucked in between the pad and their rests; from the hip on
	# it goes over the slab's edges, on both sides and at the foot, and hangs in folds that stand away from the stone. `skirt`: how far out and how
	# far down the cloth is, e along it past the pad's edge. As far as his belly it is a piece by itself, with the breast it lies on: that much
	# of him goes up and down, thirteen times a minute
	var skirt := func(e: float) -> Vector2:
		var a := clampf(e / 0.10, 0.0, 1.0)
		var h := maxf(e - 0.10, 0.0)
		return Vector2(0.073 * a + 0.16 * h, 0.072 * a + 0.985 * h)
	var bk := Kit.new()
	bk.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.84, 0)))
	var rows: Array = []
	for j in 36:
		var v := -0.27 + 1.29 * minf(j, 29.0) / 29.0
		var ev: float = [0.0, 0.05, 0.10, 0.17, 0.24, 0.30, 0.36][maxi(j - 29, 0)]
		var most := 0.345 + lerpf(0.045, 0.36, smoothstep(0.25, 0.40, v))
		var row := PackedVector3Array()
		for i in 37:
			var u := most * (i / 18.0 - 1.0)
			var body := 0.0
			var tz := (v + 0.62) / 1.62
			var trunk := 0.215 * exp(-pow(u / 0.19, 4.0)) * smoothstep(1.02, 0.5, tz)
			var legs := 0.135 * (exp(-pow((u - 0.095) / 0.075, 2.0)) + exp(-pow((u + 0.095) / 0.075, 2.0))) * smoothstep(0.38, 0.55, tz) * smoothstep(1.0, 0.93, tz)
			var feet := 0.20 * (exp(-pow((u - 0.10) / 0.055, 2.0)) + exp(-pow((u + 0.10) / 0.055, 2.0))) * exp(-pow((tz - 0.90) / 0.035, 2.0))
			body = maxf(trunk, maxf(legs, feet))
			var eu := maxf(0.0, absf(u) - 0.345)
			var su: Vector2 = skirt.call(eu)
			var sv: Vector2 = skirt.call(ev)
			var y := 0.852 + body - maxf(su.y, sv.y) + 0.006 * sin(u * 31.0 + v * 17.0) * (1.0 if body < 0.05 else 0.3) * smoothstep(0.05, 0.0, maxf(eu, ev))
			if j == 0:        # (the hem, turned under)
				y -= 0.022
			var fu := smoothstep(0.08, 0.32, eu) * (0.013 + 0.013 * sin(v * 21.0 + 1.3 * signf(u)) + 0.007 * sin(v * 37.0 + 2.0))
			var fv := smoothstep(0.08, 0.32, ev) * (0.013 + 0.013 * sin(u * 19.0 + 0.7) + 0.007 * sin(u * 34.0 + 1.0))
			row.append(Vector3(clampf(u, -0.345, 0.345) + signf(u) * (su.x + fu), y, v + sv.x + fv + (0.012 if j == 0 else 0.0)))
		rows.append(row)
	k.sheet("musl.s", rows.slice(11), false, -1.0, false, true)
	var over: Array = []
	for j in 13:
		var row := PackedVector3Array()
		for v: Vector3 in (rows[j] as PackedVector3Array):
			row.append(v + Vector3(0, 0.002, 0))
		over.append(row)
	bk.sheet("musl.s", over, false, -1.0, false, true)
	# neck, shoulders and breast: rings along him, [where, half as wide, half as thick, how high]
	var skin: Array = []
	for q: Array in [[-0.730, 0.050, 0.054, 0.945], [-0.690, 0.056, 0.058, 0.945], [-0.655, 0.090, 0.066, 0.942], [-0.622, 0.150, 0.080, 0.938], [-0.585, 0.192, 0.092, 0.935], [-0.530, 0.206, 0.102, 0.937], [-0.450, 0.194, 0.112, 0.943], [-0.370, 0.180, 0.114, 0.945], [-0.300, 0.172, 0.108, 0.944], [-0.230, 0.166, 0.100, 0.940]]:
		var ring := PackedVector3Array()
		for i in 33:
			var a := TAU * (i % 32) / 32.0
			var x := signf(cos(a)) * pow(absf(cos(a)), 0.80) * float(q[1])
			var y := signf(sin(a)) * pow(absf(sin(a)), 0.88) * float(q[2])
			# the two flat muscles of the breast and the dip between them
			if y > 0.0 and float(q[0]) > -0.60:
				y += 0.011 * exp(-pow((absf(x) - 0.085) / 0.055, 2.0)) * smoothstep(-0.60, -0.46, float(q[0])) * smoothstep(-0.27, -0.40, float(q[0])) - 0.006 * exp(-pow(x / 0.022, 2.0))
			ring.append(Vector3(x, float(q[3]) + y, q[0]))
		skin.append(ring)
	bk.sheet("skin", skin, true, 1.0)
	bk.pop()
	var breast: Node3D = z.call("mover", "Breath", bk, Transform3D(Basis.IDENTITY, C + Vector3(0, -0.34 + 0.84, 0)))
	var air := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		air["t"] = fmod(float(air["t"]) + dt, 4.6)
		var u: float = air["t"]
		var full := smoothstep(0.0, 1.7, u) * (1.0 - smoothstep(1.9, 4.1, u))      # (in, a little stay, out, and nothing for a moment)
		breast.scale = Vector3(1.0 + 0.006 * full, 1.0 + 0.034 * full, 1.0))
	# his face, and his eyes are shut like everybody's; a cloth over the hair; a roll under the neck
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.10), Vector3(0, 1.012, -0.845)))
	Face.head(k, "skin", 0.088, 30, 46, true)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.094, 0.098, 0.080)), Vector3(0, 0.950, -0.925)))
	k.ball("musl", Vector3.ZERO, 1.0, 18)
	k.pop()
	k.tube("musl", PackedVector3Array([Vector3(-0.262, 0.880, -0.80), Vector3(-0.258, 0.880, -0.80), Vector3(-0.244, 0.880, -0.80), Vector3(-0.21, 0.880, -0.80), Vector3(0.21, 0.880, -0.80), Vector3(0.244, 0.880, -0.80), Vector3(0.258, 0.880, -0.80), Vector3(0.262, 0.880, -0.80)]), [0.004, 0.026, 0.043, 0.050, 0.050, 0.043, 0.026, 0.004], 16, true)
	# the arm he came with
	k.tube("skin", PackedVector3Array([Vector3(-0.110, 0.940, -0.590), Vector3(-0.185, 0.946, -0.572), Vector3(-0.260, 0.945, -0.50), Vector3(-0.360, 0.912, -0.30), Vector3(-0.392, 0.904, -0.24), Vector3(-0.428, 0.902, -0.12), Vector3(-0.462, 0.894, 0.06)]), [0.038, 0.058, 0.054, 0.041, 0.040, 0.041, 0.026], 14, true)
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.20), Vector3(-0.486, 0.870, 0.215)))
	_hand(k, -1.0, "skin", "skin")
	k.pop()
	# and the one that is finished: porcelain, gold at the joints
	k.tube("gilt", PackedVector3Array([Vector3(0.196, 0.956, -0.566), Vector3(0.214, 0.951, -0.548)]), 0.0625, 18, true)
	k.tube("porc", PackedVector3Array([Vector3(0.214, 0.951, -0.548), Vector3(0.262, 0.942, -0.49), Vector3(0.352, 0.916, -0.31)]), [0.060, 0.056, 0.043], 16, true)
	k.ball("gilt", Vector3(0.362, 0.912, -0.29), 0.041, 14)
	k.tube("porc", PackedVector3Array([Vector3(0.370, 0.908, -0.272), Vector3(0.428, 0.904, -0.12), Vector3(0.462, 0.896, 0.05)]), [0.040, 0.041, 0.028], 16, true)
	k.ball("gilt", Vector3(0.466, 0.892, 0.068), 0.027, 12)
	k.push(Transform3D(Basis(Vector3.UP, PI - 0.20), Vector3(0.486, 0.870, 0.215)))
	_hand(k, 1.0, "porc")
	k.pop()
	# at his head, on a dish of its own, as high as his and looking up as his does: the face, which is ready
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.63, 0.20, -0.850)))
	k.prism("obs", Plan.hexagon(0.17, 30.0), 0.0, 0.03)
	k.tube("brass", PackedVector3Array([Vector3(0, 0.03, 0), Vector3(0, 0.68, 0)]), 0.013, 14)
	k.prism("brass", Plan.hexagon(0.212, 30.0), 0.680, 0.700, {"bot": true})
	k.prism("blkc", Plan.hexagon(0.196, 30.0), 0.700, 0.722)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.10), Vector3(0, 0.728, 0.01)))
	Face.draw(k, "porc", 0.098, 0.112, 34, 52)
	k.pop()
	k.pop()
	k.pop()


## THE TWELVE: at the glass across from the door, three to a pane, their hands on the sill, their faces bent to the table and lit by it.
## Now and again they nod, all at the same time
static func _watchers(k: Kit, z: Node3D) -> void:
	var a := deg_to_rad(30.0 + 60.0 * WATCH)
	var t := Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), C) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -AP))
	var b := k.part("watcher", 70.0)
	Servant.pleats(b, "blkc", PackedVector2Array([Vector2(0.30, 0.01), Vector2(0.285, 0.12), Vector2(0.245, 0.50), Vector2(0.205, 0.90), Vector2(0.190, 1.08)]), 13, Vector2(0.12, 0.03))
	b.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.66)), Vector3.ZERO))
	b.lathe("blkc", PackedVector2Array([Vector2(0.192, 1.06), Vector2(0.214, 1.24), Vector2(0.222, 1.34), Vector2(0.196, 1.42), Vector2(0.120, 1.47), Vector2(0.080, 1.52)]), 26)
	b.pop()
	for s: float in [-1.0, 1.0]:
		b.tube("blkc", Kit.bend(PackedVector3Array([Vector3(s * 0.190, 1.36, 0.0), Vector3(s * 0.235, 1.08, -0.02), Vector3(s * 0.105, 1.010, 0.13)]), 0.09, 4), 0.058, 10, true)
		b.push(Transform3D(Basis(Vector3.RIGHT, 0.70) * Basis(Vector3.UP, PI + s * 0.16) * Basis(Vector3.BACK, PI), Vector3(s * 0.085, 1.020, 0.262)))      # (the fingers hang over the edge: from below that is all one sees of a hand on a sill)
		_hand(b, -s)
		b.pop()
	k.push(t)
	k.bx("wood", -7.4, G + 0.955, 0.06, 7.4, G + 0.99, 0.24, 0.006, "we")
	k.pop()
	var heads: Array = []
	for x: float in STANDS:
		k.put("watcher", t * Transform3D(Basis(Vector3.UP, atan2(-x, 14.0) * 0.4), Vector3(x, G, -0.04)))
		var hk := Kit.new()
		hk.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.150, 0.046)))
		Face.head(hk, "mask", 0.098, 24, 36, false)
		hk.pop()
		var rows: Array = []
		for q: Array in Person.HOOD:       # (the residents' own hood, cut wider)
			var row := PackedVector3Array()
			for i in 25:
				var f := deg_to_rad(lerpf(-138.0, 138.0, i / 24.0))       # from one cheek round the back of the head to the other
				var zz := -cos(f) * (float(q[2]) if cos(f) > 0.0 else float(q[3]) * 1.15)
				row.append(Vector3(sin(f) * float(q[1]) * 1.16, float(q[0]) * 1.08 + 0.02, zz * 1.10))
			rows.append(row)
		hk.sheet("blkc", rows, false, -1.0, true)
		var xf := t * Transform3D(Basis.IDENTITY, Vector3(x, G + 1.475, -0.02))
		heads.append([z.call("mover", "Watcher%d" % heads.size(), hk, xf), xf, atan2(-x, 13.0)])
	var host: Node = z.get("host")
	var st := {"t": 20.0, "look": 0.0, "k": 0.0}
	z.set_meta("watch", st)
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var was: float = st["look"]
		if was >= 8.0:
			host.call("sound", "cloth", (z as Node3D).transform * (t * Vector3(0, G + 1.4, 0)), 0.7)
		st["look"] = maxf(0.0, was - dt)
		st["k"] = move_toward(float(st["k"]), 1.0 if float(st["look"]) > 0.0 else 0.0, dt * 1.7)
		var turn := smoothstep(0.0, 1.0, float(st["k"]))
		var nod := sin(PI * clampf((fposmod(float(st["t"]), 41.0) - 37.0) / 3.4, 0.0, 1.0))
		var eye: Vector3 = (z as Node3D).transform.affine_inverse() * ((host.call("eye_feet") as Vector3) + Vector3(0, 1.6, 0))
		for q: Array in heads:
			var v := (q[1] as Transform3D).affine_inverse() * eye
			var yaw := clampf(atan2(v.x, v.z), -1.2, 1.2)
			var pit := clampf(atan2(-v.y, Vector2(v.x, v.z).length()), -0.1, 1.0)
			(q[0] as Node3D).transform = (q[1] as Transform3D) * Transform3D(Basis.from_euler(Vector3(lerpf(0.46 + 0.32 * nod, pit, turn), lerpf(q[2], yaw, turn), 0.0)), Vector3.ZERO))


## one lamp. What is not the table has a fifth of it at best, off the floor; the twelve have a lath of light under the sill, as if the
## table reached them; the machines and the shelf of faces have their own, and it is little
static func _light(z: Node3D) -> void:
	var w := Color(0.93, 0.98, 1.0)
	z.call("spot", C + Vector3(0, H - 5.1, 0), C, w, 13.0, 14.0, 21.5, {"shadow": true, "size": 0.35, "bias": 0.06, "nbias": 2.4, "fog": 3.2, "att": 0.55, "name": "Theatre", "edge": 0.30})      # (the sheet hangs along its rays: with less bias it shades itself in contour lines)
	z.call("spot", C + Vector3(0, H - 5.1, 0), C, w, 1.9, 19.0, 74.0, {"shadow": true, "size": 0.8, "blur": 2.6, "fog": 0.35, "att": 0.6, "spec": 0.1, "name": "Spill", "edge": 0.8})      # (what passes the lamp's rim: it finds the ring's walls, with the arms' shadows on them. So wide a cone has texels of 5 cm: hence the blur)
	z.call("area", C + Vector3(0, -0.12, 0), Vector3.UP, 3.4, 3.4, w, 0.10, 3.2, {"spec": 0.0, "fog": 0.0, "name": "FromTheSteps"})
	z.call("spot", Vector3(0, 3.55, -4.3), Vector3(0, 0.0, -10.6), w, 2.4, 11.0, 24.0, {"shadow": true, "size": 0.25, "fog": 0.5, "att": 0.7, "spec": 0.05, "edge": 0.6, "name": "FromTheLock"})
	for j in 6:
		var a := deg_to_rad(30.0 + 60.0 * j)
		var t := Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), C) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -AP))
		if j == WATCH:
			z.call("area", t * Vector3(0, G + 0.86, 0.72), t.basis * Vector3(0, 0.50, -0.87), 10.4, 0.10, Color(0.90, 0.98, 0.96), 6.4, 2.2, {"fog": 0.0, "spec": 0.25, "name": "Twelve"})
			z.call("area", t * Vector3(0, G + 0.10, -1.45), t.basis * Vector3(0, 0.72, -0.69), 10.8, 0.12, Color(0.62, 0.96, 0.88), 1.6, 4.2, {"fog": 0.0, "spec": 0.0, "name": "Behind"})
		elif j in [0, 2, 5]:
			for x: float in [-3.6, 3.6]:
				z.call("omni", t * Vector3(x, G + 2.05, -2.75), Color(1.0, 0.78, 0.50), 0.95, 6.5, {"att": 0.9, "fog": 0.2, "spec": 0.15})
		var e: float = [0.10, 0.0, 0.10, 0.22, 0.30, 0.42][j]
		if e > 0.0:
			z.call("omni", t * Vector3(0, 3.5, -1.5), w, e, 5.0, {"att": 1.0, "fog": 0.2, "spec": 0.4})
	# ... and what so much light on so pale a floor throws back at the room: the galleries' edges, the walls between, the steps of the
	# ceiling. It says that they are there and no more
	z.call("omni", C + Vector3(0, 0.9, 0), Color(0.80, 0.95, 0.93), 0.75, 20.0, {"att": 0.35, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "Room", "stands": "the lit floor of the theatre"})
	for j in 3:
		z.call("omni", Vector3(0, 3.1, -1.2 - 2.4 * j), w, 0.6, 5.0, {"att": 1.0, "fog": 0.5, "shadow": true, "cube": true, "size": 0.12})
	z.call("bounce", C + Vector3(0, H * 0.5, 2.15), Vector3(36.0, H + 3.0, 36.3), {"interior": true, "energy": 1.0, "prop": 0.6})
	z.call("probe", C + Vector3(0, H * 0.5, 0), Vector3(31.0, H + 0.4, 27.0), {"off": Vector3(0, -3.4, 4.0)})
	z.call("probe", Vector3(0, 2.0, -3.3), Vector3(5.2, 4.2, 7.8), {"off": Vector3(0, 0, -0.2)})      # (with the door's own depth: outside it a leaf and a threshold mirror the sky)
