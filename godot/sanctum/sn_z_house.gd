extends RefCounted
## A GOLD HOUSE (module C): the solar that forty-two suites share. It turns round its valley: one end is the light well, the other
## the seam window, eight metres by twenty-four, and at ten on a midwinter morning the sun stands exactly in it (azimuth 30, altitude
## 22.5: Plan.audit has the sum). So the room is a sundial with one hour on it: the light comes in over the water and the trees and
## lands on a gold face with its eyes shut, above the door one came in by. Nine lamps of the forty-two are lit. The tea is hot.
## Local axes: z = 0 is the well's gallery, -z toward the window (azimuth 30).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Fountains := preload("res://krator/kit_fountains.gd")
const Water := preload("res://krator/water_bake.gd")

const W := 11.0
const D := 23.75
const H := 28.0
const EAVE := 25.0
const PIERS := [-1.0, -7.13, -13.27, -19.4]
const BAYS := [-4.07, -10.2, -16.33]
const SUITE_Z := -21.6
const TIERS := [5.0, 10.0, 15.0, 20.0]
const WIN := {"s": 11.0, "w": 8.0, "y": 0.9, "h": 22.5, "head": "step", "n": 5, "rise": 4.5}
const POOL := Vector2(0, -6.4)
const SUN := Vector3(0.0, 0.3827, -0.9239)     # toward the sun, in the room's own axes
const FACE_Y := 9.4
const LIT := [2, 5, 9, 12, 16, 19, 23, 26, 29]   # which of the loggias have somebody in them

const KEYS := ["gilt.m", "blk.h", "g.bowl", "cream", "ash", "ashd", "cal", "blk", "carve", "gilt", "brz", "brass", "wood", "plas", "dam", "velv", "rug", "musl", "cel", "neph", "alab", "obs", "soil", "moss", "bark", "parch", "iron",
	"f.loz", "f.pale", "f.black", "l.ginkgo", "l.palm", "l.frond", "l.fern", "l.vine0", "l.vine1", "l.vine4", "l.willow", "g.warm", "g.dim", "g.off", "g.neph", "g.gold", "verd", "mask"]


static func materials(mats: Object) -> void:
	# the basin is tiled, and lit from under its rim. (Of black stone it mirrored the window and nothing else, and was a hole in the floor)
	mats.call("add", "tile.b", {"s": "sn_floor", "lib": "ceramic.celadon.glazed", "lib2": "ceramic.celadon.glazed", "tile": 0.9, "slab": Vector2(0.10, 0.10), "pat": 0, "rough_mul": 0.8, "vary": 0.30, "calm": 0.35, "joint": 0.006, "joint_metal": 0.0, "joint_col": Vector3(0.52, 0.56, 0.50), "gi": Color(0.30, 0.38, 0.31)})
	mats.call("add", "g.rim", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.86, 0.58), "energy": 1.8, "tile": 0.9, "lit": 1.0})
	for q: Array in [["ony.sun", Vector2(13.0, 17.3), 0.5, 0.30], ["ony.nook", Vector2(1.7, 2.3), 1.1, 0.35]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://sanctum/shaders/sn_onyx.gdshader")
		m.set_shader_parameter("alb", mats.call("tex", "stone.onyx", "albedo"))
		m.set_shader_parameter("rgh", mats.call("tex", "stone.onyx", "roughness"))
		m.set_shader_parameter("size", q[1])
		m.set_shader_parameter("slab", Vector2(2.17, 2.16) if q[0] == "ony.sun" else Vector2(0.85, 2.3))      # (behind the small face one pair of slabs: two make a cross)
		m.set_shader_parameter("tile", 3.0 if q[0] == "ony.sun" else 1.4)
		m.set_shader_parameter("energy", q[2])
		m.set_shader_parameter("dark", q[3])
		m.set_shader_parameter("lamp", Vector4(0.0, (q[1] as Vector2).y * 0.4, (q[1] as Vector2).y * 0.7, 1.0))
		mats.call("add", q[0], {"mat": m, "gi": Color(0.62, 0.40, 0.18), "emit": Color(1.0, 0.6, 0.25), "e": 0.35, "lit": 1.0})


## what stands in this room's doorway on the Well while the room itself is not drawn, and that is only from very far: the light in it
static func blind(k: Kit) -> void:
	k.quad("g.hall", Vector3(-6.2, 0, 0.37), Vector3(6.2, 0, 0.37), Vector3(6.2, 5.0, 0.37), Vector3(-6.2, 5.0, 0.37), Vector3.BACK)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -1.6), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	# (the sky and the sunlit cloud are seen through the window; what lights the room is its own lamp in the sun's place)
	sp.merge({"sky": true, "sun": true, "sun_out": true, "ambe": 0.0, "haze": 0.0, "exp": 0.90, "fog": 4.0, "gif": 0.22}, true)      # (white walls bounce a great deal: less of it in the air)
	z.set("spec", sp)
	_floor(k, z)
	_sides(k, z)
	_window(k, z)
	_screen(k, z)
	_ceiling(k)
	_garden(k, z)
	_doors(k, z)
	_light(z)
	_uses(k, z)


# ------------------------------------------------------------------ the floor, the basin, the rill
static func _floor(k: Kit, z: Node3D) -> void:
	var hex := Plan.hexagon(2.75, 30.0, POOL)
	var rill := Plan.rect(-0.42, -23.0, 0.42, POOL.y)
	for s: float in [-1.0, 1.0]:
		var half := Plan.rect(minf(0.0, s * W), -D - 0.1, maxf(0.0, s * W), 0.4)
		for p: PackedVector2Array in Geometry2D.clip_polygons(half, hex):
			for r: PackedVector2Array in Geometry2D.clip_polygons(p, rill):
				k.flat("f.loz", r, 0.0)
	k.sol_box(-W - 0.5, -0.8, -D - 0.5, W + 0.5, 0.0, 0.6)
	# the basin: a kerb one can sit on, a black bowl, water almost to the brim
	k.push(Transform3D(Basis.IDENTITY, Vector3(POOL.x, 0, POOL.y)))
	var a := Plan.hexagon(2.75, 30.0)
	var b := Plan.hexagon(2.60, 30.0)
	var c := Plan.hexagon(2.20, 30.0)
	k.taper("cal", a, 0.0, a, 0.12, {"top": false})
	k.band("cal", a, b, 0.12)
	k.taper("cal", b, 0.12, b, 0.40, {"top": false})
	k.band("blk.h", Plan.hexagon(2.66, 30.0), c, 0.46)
	k.taper("blk.h", Plan.hexagon(2.66, 30.0), 0.40, Plan.hexagon(2.66, 30.0), 0.46, {"top": false})
	k.band("blk", Plan.hexagon(2.66, 30.0), b, 0.40, false)
	for j in 6:
		var p := c[j]
		var q := c[(j + 1) % 6]
		var m := (p + q) * 0.5
		k.quad("tile.b", Vector3(p.x, 0.02, p.y), Vector3(q.x, 0.02, q.y), Vector3(q.x, 0.355, q.y), Vector3(p.x, 0.355, p.y), Vector3(-m.x, 0, -m.y))
		k.quad("blk", Vector3(p.x, 0.355, p.y), Vector3(q.x, 0.355, q.y), Vector3(q.x, 0.46, q.y), Vector3(p.x, 0.46, p.y), Vector3(-m.x, 0, -m.y))
		k.quad("g.rim", Vector3(p.x, 0.325, p.y) * Vector3(0.995, 1, 0.995), Vector3(q.x, 0.325, q.y) * Vector3(0.995, 1, 0.995), Vector3(q.x, 0.345, q.y) * Vector3(0.995, 1, 0.995), Vector3(p.x, 0.345, p.y) * Vector3(0.995, 1, 0.995), Vector3(-m.x, 0, -m.y))
		# (what the strip under the rim gives: down the tiles beneath it, and out over the floor)
		z.call("omni", k.xf * Vector3(m.x * 0.90, 0.315, m.y * 0.90), Color(1.0, 0.92, 0.70), 0.62, 1.7, {"att": 1.0, "fog": 0.0, "spec": 0.15, "gi": 0.0, "nogi": true, "far": 45.0, "name": "Rim%d" % j})
		k.quad("gilt", Vector3(p.x, 0.415, p.y) * Vector3(0.996, 1, 0.996), Vector3(q.x, 0.415, q.y) * Vector3(0.996, 1, 0.996), Vector3(q.x, 0.44, q.y) * Vector3(0.996, 1, 0.996), Vector3(p.x, 0.44, p.y) * Vector3(0.996, 1, 0.996), Vector3(-m.x, 0, -m.y))
	k.flat("tile.b", c, 0.03)
	k.lathe("cal", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.34, 0.24), Vector2(0.20, 0.30), Vector2(0.16, 0.52), Vector2(0.62, 0.66), Vector2(0.66, 0.70), Vector2(0.60, 0.70), Vector2(0.0, 0.64)]), 24)
	k.lathe("gilt", PackedVector2Array([Vector2(0.0, 0.64), Vector2(0.05, 0.66), Vector2(0.035, 0.80), Vector2(0.0, 0.82)]), 10)
	var ring := PackedVector3Array()
	for p: Vector2 in a:
		ring.append(Vector3(p.x, 0.0, p.y))
		ring.append(Vector3(p.x, 0.46, p.y))
	k.sol_hull(ring)
	k.pop()
	var jets: Node3D = Fountains.build_fountains_for_proto([{"pos": [0.0, 0.37, 0.0], "r": 2.19, "sides": 6, "spoutY": 0.82, "jetH": 0.55, "bowlR": 0.60, "bowlY": 0.70}], 60.0)
	if jets != null:
		jets.transform = Transform3D(Basis(Vector3.UP, PI / 6.0), Vector3(POOL.x, 0, POOL.y))      # (its corners in the kerb's)
		for g: Node in jets.find_children("BasinWater*", "MeshInstance3D", true, false):      # its bed seen through it, and the net of light a moving surface lays there
			var wm := (g as MeshInstance3D).material_override as ShaderMaterial
			for u: Array in [["colour", Vector3(0.030, 0.085, 0.060)], ["metal", 0.0], ["shore", true], ["shore_foam", 0.0], ["clear_sigma", Vector3(1.4, 0.35, 0.55)], ["glow", 0.5], ["caustic_scale", 1.1]]:
				wm.set_shader_parameter(u[0], u[1])
			Water.clear_material(wm, 1.1)
			wm.set_shader_parameter("caustic_k", 1.6)
		for g: Node in jets.find_children("WaterPlume*", "GeometryInstance3D", true, false):      # (its water, its rings; the spray is ours: drops)
			g.get_parent().remove_child(g)
			g.free()
		_drops(z, jets, Vector3(0, 0.83, 0), 150, {"up": 2.35, "across": 0.42, "land": -0.14})
		_drops(z, jets, Vector3(0, 0.695, 0), 200, {"up": 0.0, "across": 0.10, "r0": 0.655, "land": -0.325, "turn": 0.0, "size": 0.006})
		for g: Node in jets.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).layers = z.call("layers")
			(g as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		z.add_child(jets)
	k.push(Transform3D(Basis.IDENTITY, Vector3(POOL.x, 0, POOL.y)))
	k.lathe("water", PackedVector2Array([Vector2(0.011, 0.80), Vector2(0.012, 0.92), Vector2(0.016, 1.00), Vector2(0.010, 1.03), Vector2(0.0, 1.035)]), 8)      # (where the jet is still whole)
	k.pop()
	# the rill: black stone, a hand deep, a gilt line at each lip; three slabs across it
	var z0 := -23.0
	var z1 := POOL.y - 2.38
	for s: float in [-1.0, 1.0]:
		k.bx("blk", minf(s * 0.42, s * 0.27), -0.2, z0, maxf(s * 0.42, s * 0.27), 0.012, z1, 0.0, "b")
		k.bx("gilt", minf(s * 0.43, s * 0.415), 0.0, z0, maxf(s * 0.43, s * 0.415), 0.016, z1, 0.0, "b")
	k.quad("blk", Vector3(-0.27, -0.16, z1), Vector3(0.27, -0.16, z1), Vector3(0.27, -0.16, z0), Vector3(-0.27, -0.16, z0), Vector3.UP)
	k.quad("water", Vector3(-0.27, -0.04, z1), Vector3(0.27, -0.04, z1), Vector3(0.27, -0.04, z0), Vector3(-0.27, -0.04, z0), Vector3.UP)
	for zz: float in [-10.4, -20.6]:
		k.bx("cal", -0.62, -0.02, zz - 0.45, 0.62, 0.03, zz + 0.45, 0.012, "b")
	# its spring: a bronze lip in the sill, a square trough
	k.bx("blk", -0.9, 0.0, -D + 0.02, 0.9, 0.34, -23.0 + 0.24, 0.02, "bn")
	k.bx("blk", -0.72, 0.341, -D + 0.12, 0.72, 0.345, -23.0 + 0.14, 0.0, "bnsew")
	k.quad("water", Vector3(-0.72, 0.35, -23.0 + 0.14), Vector3(0.72, 0.35, -23.0 + 0.14), Vector3(0.72, 0.35, -D + 0.1), Vector3(-0.72, 0.35, -D + 0.1), Vector3.UP)
	k.bx("gilt", -0.16, 0.62, -D, 0.16, 0.66, -D + 0.34, 0.01, "n")
	k.quad("water", Vector3(-0.12, 0.35, -D + 0.33), Vector3(0.12, 0.35, -D + 0.33), Vector3(0.12, 0.645, -D + 0.33), Vector3(-0.12, 0.645, -D + 0.33), Vector3.BACK)
	k.sol_box(-0.9, 0.0, -D, 0.9, 0.34, -22.76)
	# runners at the edges of the beam, where people walk: from the way in to a suite's own door (they used to stop three metres short of it)
	for s: float in [-1.0, 1.0]:
		k.bx("rug", minf(s * 6.5, s * 8.3), 0.0, SUITE_Z - 0.9, maxf(s * 6.5, s * 8.3), 0.018, -5.2, 0.0, "b" + ("e" if s > 0.0 else "w"))
		k.bx("rug", minf(s * 8.3, s * (W + 0.02)), 0.0, SUITE_Z - 0.9, maxf(s * 8.3, s * (W + 0.02)), 0.018, SUITE_Z + 0.9, 0.0, "bwe")
		k.quad("rug", Vector3(s * 8.3, 0.0, -5.2), Vector3(s * 8.3, 0.0, SUITE_Z + 0.9), Vector3(s * 8.3, 0.018, SUITE_Z + 0.9), Vector3(s * 8.3, 0.018, -5.2), Vector3(s, 0, 0))


# ------------------------------------------------------------------ the two long walls: six alcoves, then the suites' loggias
static func _sides(k: Kit, z: Node3D) -> void:
	for s: float in [-1.0, 1.0]:
		var ops: Array = [{"s": -SUITE_Z, "w": 2.4, "y": 0.0, "h": 4.4}]
		for b: float in BAYS:
			ops.append({"s": -b, "w": 4.4, "y": 0.0, "h": 3.9, "head": "step", "n": 2, "rise": 0.7, "nosill": true})
			for y: float in TIERS:
				ops.append({"s": -b, "w": 4.4, "y": y, "h": 3.7, "head": "step", "n": 2, "rise": 0.7, "shut": true, "nosill": true})
		for j in 4:
			ops.append({"s": -SUITE_Z, "w": 1.5, "y": float(TIERS[j]) + 0.8, "h": 2.7, "head": "step", "n": 2, "rise": 0.5, "fill": "frost" if (j + int(s)) % 3 == 0 else "g.off", "metres": true, "fill_d": 0.42, "shut": true})
		k.wall("cream", Vector2(s * W, 0.0), Vector2(s * W, -D), 0.6, 0.0, EAVE, ops, {"at": Vector2(0, -12), "orders": 1, "od": 0.16, "os": 0.2, "revkey": "cream", "sillkey": "gilt"})
		for j in 4:
			k.push(k.at(Vector3(s * (W + 0.30), 0, SUITE_Z), -s * PI * 0.5))
			Parts.tracery(k, "brz", {"s": 0.0, "w": 1.5, "y": float(TIERS[j]) + 0.8, "h": 2.7, "head": "step", "n": 2, "rise": 0.5}, 4, 0.45, 0.04, 0.05)
			k.pop()
		# engaged piers, foot to eave; a gilt channel in each
		for p: float in PIERS:
			k.pier("cream", Vector2(s * (W + 0.05), p), 0.0, EAVE, 0.62, 0.74, 3, 0.14, {"base": 3, "head": 3, "hs": 0.12})
			k.bx("gilt", minf(s * (W - 0.575), s * (W - 0.56)), 1.2, p - 0.05, maxf(s * (W - 0.575), s * (W - 0.56)), EAVE - 1.6, p + 0.05, 0.0, "tb" + ("e" if s > 0.0 else "w"))
			k.sol_box(minf(s * (W - 0.6), s * W), 0.0, p - 0.76, maxf(s * (W - 0.6), s * W), 6.0, p + 0.76)
		# a string at each floor, a skirting between the openings
		for y: float in TIERS + [EAVE - 0.5]:
			k.sweep("cream", PackedVector2Array([Vector2(s * W, 0.0), Vector2(s * W, -D)]), PackedVector2Array([Vector2(0, -0.62), Vector2(0.12, -0.5), Vector2(0.12, -0.36), Vector2(0.26, -0.24), Vector2(0.26, -0.02), Vector2(0, -0.02)]), y, {"at": Vector2(0, -12)})
			k.sweep("gilt", PackedVector2Array([Vector2(s * W, 0.0), Vector2(s * W, -D)]), PackedVector2Array([Vector2(0.258, -0.16), Vector2(0.275, -0.16), Vector2(0.275, -0.09), Vector2(0.258, -0.09)]), y, {"at": Vector2(0, -12)})
		# (the first string crosses the head of the suite's door, and from the porch one looked up into it from behind)
		k.quad("cream", Vector3(s * (W - 0.004), TIERS[0] - 0.62, SUITE_Z - 1.7), Vector3(s * (W - 0.004), TIERS[0] - 0.62, SUITE_Z + 1.7), Vector3(s * (W - 0.004), TIERS[0] - 0.36, SUITE_Z + 1.7), Vector3(s * (W - 0.004), TIERS[0] - 0.36, SUITE_Z - 1.7), Vector3(s, 0, 0))
		for i in BAYS.size():
			var at: Transform3D = k.at(Vector3(s * W, 0, BAYS[i]), -s * PI * 0.5)
			_alcove(k, z, at, i + (3 if s > 0.0 else 0))
			for j in TIERS.size():
				var n := i + 3 * j + (12 if s > 0.0 else 0)
				var lit: bool = LIT.has(n)
				var t: Transform3D = at * Transform3D(Basis.IDENTITY, Vector3(0, float(TIERS[j]) + 0.008, 0))      # (over the wall's own sill)
				k.put(_loggia(k, lit), t)
				# (the balcony's rails stand on the main kit: a part does not hold parts)
				for x: float in [-1.2, 1.2]:
					k.put(Parts.rail(k, 2.4, "brz"), t * Transform3D(Basis.IDENTITY, Vector3(x, 0, 0.72)))
				if lit:
					k.put(Parts.pendant(k, 0.7, 0.15, "g.warm"), t * Transform3D(Basis.IDENTITY, Vector3(0.9, 3.55, -1.2)))
					z.call("omni", t * Vector3(0.6, 2.4, -0.9), Color(1.0, 0.77, 0.50), 1.5, 6.5, {"att": 1.0, "fog": 0.3, "spec": 0.3})
				if (n * 5) % 3 != 1:
					k.put(Parts.vine(k, 1.7, 2.4 + 0.5 * (n % 3), n % 3), t * Transform3D(Basis.IDENTITY, Vector3(-1.0 + 0.9 * (n % 3), 0.95, 0.80)))
				if n % 2 == 0:
					k.put(Parts.clump(k, "l.fern", 0.9, 0.8, 9, n % 3), t * Transform3D(Basis.IDENTITY, Vector3(1.7 - 3.4 * (n % 4) / 3.0, 0.02, 0.36)))


## drops from a spout or a lip (shaders/sn_drops.gdshader), n of them in the air at a time; `at` in the parent's axes
static func _drops(z: Node3D, to: Node3D, at: Vector3, n: int, o: Dictionary) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = n
	var g := RandomNumberGenerator.new()
	g.seed = 3301 + n
	var lip := float(o.get("turn", 1.0)) < 0.5
	for i in n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(g.randf(), (floorf(g.randf() * 26.0) + g.randf_range(-0.06, 0.06)) / 26.0 if lip else g.randf(), g.randf(), g.randf_range(0.15, 1.0)))
	mm.custom_aabb = AABB(Vector3(-1.2, -0.8, -1.2), Vector3(2.4, 1.8, 2.4))
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_drops.gdshader")
	for q: String in o:
		m.set_shader_parameter(q, o[q])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Drops"
	mi.multimesh = mm
	mi.material_override = m
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 45.0
	to.add_child(mi)


## a loggia 4.4 by 3.7, 2.3 deep, with a balcony; its foot's middle at the origin, +z the room
static func _loggia(k: Kit, lit: bool) -> String:
	var name := "loggia_%d" % int(lit)
	if k.has_part(name):
		return name
	var p: Kit = k.part(name, 0.0)
	var x := 2.42
	p.quad("cal", Vector3(-x, 0.0, -2.3), Vector3(x, 0.0, -2.3), Vector3(x, 0.0, -0.1), Vector3(-x, 0.0, -0.1), Vector3.UP)
	p.quad("wood", Vector3(-x, 3.72, -2.3), Vector3(x, 3.72, -2.3), Vector3(x, 3.72, -0.2), Vector3(-x, 3.72, -0.2), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		p.quad("plas", Vector3(s * x, 0, -2.3), Vector3(s * x, 0, -0.3), Vector3(s * x, 3.72, -0.3), Vector3(s * x, 3.72, -2.3), Vector3(-s, 0, 0))
		p.bx("wood", s * 1.2 - 0.07, 3.46, -2.3, s * 1.2 + 0.07, 3.72, -0.3, 0.0, "tns")
	p.quad("plas", Vector3(-x, 0, -2.3), Vector3(x, 0, -2.3), Vector3(x, 3.72, -2.3), Vector3(-x, 3.72, -2.3), Vector3.BACK)
	# a door of two leaves, a lattice window: warm behind or shuttered
	p.bx("wood", -1.85, 0.0, -2.3, -0.45, 2.75, -2.20, 0.0, "bn")
	for q in 2:
		p.bx("brz", -1.72 + 0.58 * q, 0.04, -2.2, -1.16 + 0.58 * q, 2.6, -2.16, 0.02, "bn")
		p.bx("gilt", -1.60 + 0.58 * q, 1.1, -2.16, -1.28 + 0.58 * q, 2.3, -2.15, 0.0, "nbtew")
	p.bx("wood", 0.2, 0.55, -2.3, 2.1, 2.75, -2.18, 0.0, "n")
	p.quad("g.warm" if lit else "velv", Vector3(0.32, 0.67, -2.175), Vector3(1.98, 0.67, -2.175), Vector3(1.98, 2.63, -2.175), Vector3(0.32, 2.63, -2.175), Vector3.BACK)
	for q in range(1, 5):
		p.bx("wood", 0.32 + 0.332 * q - 0.02, 0.67, -2.175, 0.32 + 0.332 * q + 0.02, 2.63, -2.14, 0.0, "tbn")
	for q in range(1, 6):
		p.bx("wood", 0.32, 0.67 + 0.327 * q - 0.02, -2.17, 1.98, 0.67 + 0.327 * q + 0.02, -2.145, 0.0, "nwe")
	# the balcony: a slab on two stepped corbels
	p.bx("cream", -2.5, -0.20, -0.1, 2.5, 0.0, 0.84, 0.03, "n")
	p.bx("gilt", -2.5, -0.13, 0.838, 2.5, -0.09, 0.852, 0.0, "nwe")
	for s: float in [-1.0, 1.0]:
		for q in 3:
			p.bx("cream", s * 1.7 - 0.17, -0.42 - 0.24 * q, 0.0, s * 1.7 + 0.17, -0.20 - 0.24 * q, 0.70 - 0.2 * q, 0.0, "nt")
		p.bx("brz", minf(s * 2.4, s * 2.45), 0.0, 0.0, maxf(s * 2.4, s * 2.45), 0.98, 0.72, 0.0, "bn")
	if not lit:      # chairs nobody has sat in: a dust sheet over two of them
		p.taper("musl", Plan.rect(-0.7, -1.5, 0.5, -0.7), 0.02, Plan.rect(-0.55, -1.42, 0.35, -0.9), 0.95, {"top": true})
	else:
		p.bx("wood", -0.35, 0.0, -1.5, 0.25, 0.44, -0.95, 0.03, "b")
		p.bx("dam", -0.33, 0.44, -1.48, 0.23, 0.54, -0.97, 0.03, "b")
		p.bx("wood", -0.35, 0.44, -1.56, 0.25, 1.15, -1.48, 0.02, "b")
	return name


## an alcove 4.4 wide, 3.9 high, 1.75 deep: a seat on three sides, a lit stone behind it, tea on the table
static func _alcove(k: Kit, z: Node3D, t: Transform3D, v: int) -> void:
	k.push(t)
	var x := 2.42
	var d := -2.05
	k.bx("blk", -x, -0.03, d, x, 0.15, 0.012, 0.02, "bnwe")      # (its foot is under the floor and a hand before the wall: no crack)
	k.sol_box(-x, 0.0, d, x, 0.15, -0.02)
	k.quad("rug", Vector3(-1.3, 0.156, -0.14), Vector3(1.3, 0.156, -0.14), Vector3(1.3, 0.156, d + 0.66), Vector3(-1.3, 0.156, d + 0.66), Vector3.UP)
	k.quad("wood", Vector3(-x, 0, d), Vector3(x, 0, d), Vector3(x, 3.95, d), Vector3(-x, 3.95, d), Vector3.BACK)
	k.quad("wood", Vector3(-x, 3.93, d), Vector3(x, 3.93, d), Vector3(x, 3.93, -0.1), Vector3(-x, 3.93, -0.1), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		var xs := s * (x - 0.004)      # (a hair before the stone's own reveal)
		k.quad("wood", Vector3(xs, 0, d), Vector3(xs, 0, -0.2), Vector3(xs, 3.95, -0.2), Vector3(xs, 3.95, d), Vector3(-s, 0, 0))
		for yy: float in [1.35, 2.95]:       # rails and stiles of the panelling
			k.bx("wood", minf(s * x, s * (x - 0.03)), yy, d, maxf(s * x, s * (x - 0.03)), yy + 0.09, -0.3, 0.0, "nwe" if false else "n")
	for xx: float in [-2.3, -1.35, 1.35, 2.3]:
		k.bx("wood", xx - 0.05, 0.9, d, xx + 0.05, 3.9, d + 0.035, 0.0, "nb")
	for yy: float in [0.95, 1.35, 3.3]:
		k.bx("wood", -x, yy, d, x, yy + 0.09, d + 0.045, 0.0, "nwe")
	# behind the seat: a stone with a lamp in it, or an ancestor, or a cloth
	match v % 3:
		0:
			k.panel("ony.nook", Vector3(-0.85, 1.05, d + 0.05), Vector3(0.85, 1.05, d + 0.05), Vector3(0.85, 3.35, d + 0.05), Vector3(-0.85, 3.35, d + 0.05), Vector3.BACK)
			for s: float in [-1.0, 1.0]:
				k.bx("gilt", s * 0.90 - 0.05, 1.0, d, s * 0.90 + 0.05, 3.4, d + 0.075, 0.0, "n")
			for yy: float in [1.0, 3.35]:
				k.bx("gilt", -0.95, yy - 0.056, d, 0.95, yy + 0.05, d + 0.08, 0.0, "n")
		1:
			for q in 3:
				k.bx("gilt", -1.0 + 0.13 * q, 1.05, d, -0.9 + 0.13 * q, 2.7 + 0.22 * q, d + 0.09 - 0.02 * q, 0.0, "nb")
				k.bx("gilt", 0.9 - 0.13 * q, 1.05, d, 1.0 - 0.13 * q, 2.7 + 0.22 * q, d + 0.09 - 0.02 * q, 0.0, "nb")
			k.quad("obs", Vector3(-0.66, 1.05, d + 0.03), Vector3(0.66, 1.05, d + 0.03), Vector3(0.66, 3.15, d + 0.03), Vector3(-0.66, 3.15, d + 0.03), Vector3.BACK)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.05, d + 0.04)))
			Parts.face(k, "cel", 0.40, 0.30, 22, 32)
			k.pop()
		2:
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 3.35, d + 0.10)))
			Parts.curtain(k, "dam", 2.3, 2.35, 7, 0.05, 2.0 + v)
			k.pop()
			k.bx("gilt", -1.3, 3.34, d + 0.05, 1.3, 3.40, d + 0.13, 0.01)
	# the seat round three sides
	for q: Array in [[-x, d + 0.02, x, d + 0.64], [-x, d + 0.64, -x + 0.62, -0.35], [x - 0.62, d + 0.64, x, -0.35]]:
		k.bx("wood", q[0], 0.15, q[1], q[2], 0.50, q[3], 0.01, "b")
		k.bx("dam", float(q[0]) + 0.02, 0.50, float(q[1]) + 0.01, float(q[2]) - 0.02, 0.62, float(q[3]) - 0.01, 0.035, "b")
		k.sol_box(q[0], 0.15, q[1], q[2], 0.62, q[3])
	for xx: float in [-1.75, -0.6, 0.6, 1.75]:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(xx, 0.63, d + 0.16)))
		k.bx("velv" if absf(xx) > 1.0 else "musl", -0.42, 0.0, -0.09, 0.42, 0.46, 0.09, 0.07)
		k.pop()
	# a table one knee high; tea for four on it
	k.bx("blk", -0.62, 0.52, -1.02, 0.62, 0.57, -0.42, 0.015)
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", s * 0.5 - 0.03, 0.156, -0.98, s * 0.5 + 0.03, 0.52, -0.46, 0.0, "tb")
	k.sol_box(-0.62, 0.15, -1.02, 0.62, 0.57, -0.42)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.22, 0.57, -0.74)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.06, 0.0), Vector2(0.105, 0.05), Vector2(0.11, 0.10), Vector2(0.06, 0.16), Vector2(0.035, 0.165), Vector2(0.03, 0.19), Vector2(0.0, 0.20)]), 18)
	k.pop()
	k.tube("cel", PackedVector3Array([Vector3(-0.13, 0.64, -0.74), Vector3(-0.07, 0.68, -0.74), Vector3(-0.05, 0.72, -0.74)]), 0.013, 6, true)
	for q in 4:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.10 + 0.13 * (q % 2) * 2.0, 0.572, -0.86 + 0.26 * int(q / 2.0))))
		k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.022, 0.0), Vector2(0.040, 0.055), Vector2(0.036, 0.055), Vector2(0.018, 0.010), Vector2(0.0, 0.010)]), 12)
		k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.put(Parts.sconce(k), t * Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (x - 0.02), 1.85, -0.95)))
	z.call("omni", t * Vector3(0, 2.7, -0.55), Color(1.0, 0.76, 0.48), 1.35, 6.0, {"att": 1.0, "fog": 0.3, "spec": 0.4, "name": "Alcove%d" % v})


# ------------------------------------------------------------------ the seam window
static func _window(k: Kit, z: Node3D) -> void:
	# (two blind windows beside it, a carved field in each: the same steps, shut)
	var bl := {"w": 3.1, "y": 3.4, "h": 18.4, "head": "step", "n": 4, "rise": 2.8, "fill": "carve", "fill_d": 1.06, "metres": true, "shut": true}
	var b0 := bl.duplicate()
	var b1 := bl.duplicate()
	b0["s"] = 2.86
	b1["s"] = 22.0 - 2.86
	for s: float in [-1.0, 1.0]:
		k.quad("neph", Vector3(s * 8.14 - 1.0, 4.2, -D - 1.045), Vector3(s * 8.14 + 1.0, 4.2, -D - 1.045), Vector3(s * 8.14 + 1.0, 6.2, -D - 1.045), Vector3(s * 8.14 - 1.0, 6.2, -D - 1.045), Vector3.BACK)
		for q: Array in [[-1.08, 4.12, 1.08, 4.2], [-1.08, 6.2, 1.08, 6.28], [-1.08, 4.12, -1.0, 6.28], [1.0, 4.12, 1.08, 6.28]]:
			k.bx("gilt", s * 8.14 + float(q[0]), q[1], -D - 1.06, s * 8.14 + float(q[2]), q[3], -D - 1.01, 0.0, "n")
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 8.14, 5.2, -D - 1.04)))
		Parts.face(k, "cel", 0.52, 0.36, 24, 34)
		k.pop()
		for x: float in [-1.28, 1.28]:
			k.bx("gilt", s * 8.14 + x - 0.02, 3.4, -D - 1.06, s * 8.14 + x + 0.02, 18.6, -D - 1.02, 0.0, "nb")
	# in each, from under its steps down to the face, a hanging: the State's own, seven metres of it
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 8.14, 14.9, -D - 0.86)))
		Parts.banner(k, 2.1, 7.2)
		k.pop()
	k.wall("cream", Vector2(-W, -D), Vector2(W, -D), 3.0, 0.0, EAVE, [WIN, b0, b1], {"at": Vector2(0, -10), "orders": 3, "od": 0.34, "os": 0.34, "revkey": "cream", "sillkey": "cal"})
	k.sol_box(-4.4, 0.0, -D - 2.2, 4.4, 8.0, -D - 1.2)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -D - 2.45)))
	var op := WIN.duplicate()
	op["s"] = 0.0
	Parts.tracery(k, "brz", op, 5, 2.25, 0.13, 0.26)
	Parts.tracery(k, "brz", op, 15, 0.75, 0.030, 0.06)
	# a gilt figure in the grid: three nested steps at the crossing of each third bay
	for q in 3:
		var y := 0.9 + 2.25 * 2.0 + 6.75 * q
		for r in 3:
			var g := 0.86 - 0.24 * r
			for s: float in [-1.0, 1.0]:
				k.bx("gilt", s * g - 0.025, y - g, 0.10, s * g + 0.025, y + g, 0.16, 0.0)
				k.bx("gilt", -g, y + s * g - 0.025, 0.10, g, y + s * g + 0.025, 0.16, 0.0)
	k.quad("glass", Vector3(-4.0, 0.9, -0.1), Vector3(4.0, 0.9, -0.1), Vector3(4.0, 23.4, -0.1), Vector3(-4.0, 23.4, -0.1), Vector3.BACK)
	k.pop()
	# the wall as the sun sees it: what it may not pass
	var co: Array = z.get("cast_only")
	var zc := -D - 1.5
	co.append([Transform3D(Basis.IDENTITY, Vector3(-9.0, 14.0, zc)), Vector3(10.0, 30.0, 3.0)])
	co.append([Transform3D(Basis.IDENTITY, Vector3(9.0, 14.0, zc)), Vector3(10.0, 30.0, 3.0)])
	co.append([Transform3D(Basis.IDENTITY, Vector3(0, 0.0, zc)), Vector3(9.0, 1.8, 3.0)])
	co.append([Transform3D(Basis.IDENTITY, Vector3(0, 29.4, zc)), Vector3(9.0, 12.0, 3.0)])
	var rows: Array = Kit._op_rows(op, 0.0)
	for r: Array in rows:
		for s: float in [-1.0, 1.0]:
			if float(r[2]) < 3.98:
				co.append([Transform3D(Basis.IDENTITY, Vector3(s * (2.1 + float(r[2]) * 0.5), (float(r[0]) + float(r[1])) * 0.5, zc)), Vector3(4.2 - float(r[2]), float(r[1]) - float(r[0]) + 0.02, 2.6)])
	co.append([Transform3D(Basis.IDENTITY, Vector3(0, 29.2, -11.0)), Vector3(30.0, 0.6, 34.0)])


# ------------------------------------------------------------------ the wall with the face
static func _screen(k: Kit, z: Node3D) -> void:
	var op := {"s": 11.0, "w": 13.0, "y": 5.8, "h": 17.3, "head": "step", "n": 4, "rise": 4.0, "fill": "ony.sun", "fill_d": 0.62, "shut": true}
	k.wall("cream", Vector2(-W, 0.0), Vector2(W, 0.0), 0.7, 0.0, EAVE, [{"s": 11.0, "w": 12.0, "y": 0.0, "h": 4.9, "nosill": true, "deep": 0.38}, op], {"at": Vector2(0, -10), "orders": 2, "od": 0.18, "os": 0.26, "revkey": "cream", "sillkey": "gilt"})
	k.push(k.at(Vector3(0, 0, 0.40), PI))
	var o2 := op.duplicate()
	o2["s"] = 0.0
	Parts.tracery(k, "brz", o2, 6, 2.1625, 0.10, 0.16)
	Parts.tracery(k, "brz", o2, 18, 0.7208, 0.026, 0.05)
	k.pop()
	k.push(k.at(Vector3(0, FACE_Y, -0.02), PI))
	_face(k)
	k.pop()
	# the lintel under it, on two pairs of piers
	k.bx("cream", -6.2, 4.9, -0.34, 6.2, 5.75, 0.3, 0.03, "s")
	k.bx("gilt", -6.2, 5.02, -0.352, 6.2, 5.08, -0.338, 0.0, "s")
	k.bx("gilt", -6.2, 5.60, -0.352, 6.2, 5.66, -0.338, 0.0, "s")
	for s: float in [-1.0, 1.0]:
		k.pier("cal", Vector2(s * 2.5, 0.0), 0.0, 4.9, 0.34, 0.34, 3, 0.07, {"base": 3, "head": 4, "hs": 0.09})
		k.sol_box(s * 2.5 - 0.36, 0.0, -0.36, s * 2.5 + 0.36, 4.9, 0.36)
	const KS := preload("res://krator/kscript_plaques.gd")
	var n := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(4.2, 0.42)
	n.mesh = q
	n.material_override = KS.eternian_plaque_mat(["home", "sun", "water"], "h", "heir")
	n.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0, 5.34, -0.356))
	n.layers = z.call("layers")
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(n)


## the sleeper: a gilded face 6.7 m high, a stepped crown, two lappets, a collar; facing +z, its middle at the origin
static func _face(k: Kit) -> void:
	var h := 2.6
	Parts.face(k, "gilt", h, 1.25, 52, 76)
	var y := 1.22 * h
	for q: Array in [[2.42, 0.62, 0.62], [1.90, 0.60, 0.70], [1.30, 0.62, 0.62], [0.62, 0.95, 0.46]]:
		k.bx("gilt.m", -q[0], y - 0.12, -0.3, q[0], y + float(q[1]) - 0.10, q[2], 0.05, "n")      # (with its underside: it is seen from the floor, thirteen metres down)
		k.bx("obs", -float(q[0]) + 0.16, y + 0.10, float(q[2]) - 0.01, float(q[0]) - 0.16, y + 0.17, float(q[2]) + 0.012, 0.0, "nb")
		y += float(q[1])
	for s: float in [-1.0, 1.0]:
		for q in 3:
			k.bx("gilt.m", s * 2.62 - 0.30 + 0.05 * q, -3.55 + 0.5 * q, -0.3, s * 2.62 + 0.30 - 0.05 * q, 2.9, 0.28 + 0.10 * q, 0.04, "n")
		for q in 9:
			k.bx("obs", s * 2.62 - 0.17, -2.2 + 0.52 * q, 0.47, s * 2.62 + 0.17, -2.13 + 0.52 * q, 0.492, 0.0, "n")
	for q in 3:
		k.bx("gilt.m", -1.9 - 0.42 * q, -3.62 - 0.0 * q, -0.3, 1.9 + 0.42 * q, -3.30 - 0.10 * q, 0.62 - 0.14 * q, 0.03, "n")


# ------------------------------------------------------------------ the ceiling
static func _ceiling(k: Kit) -> void:
	var o := Plan.rect(-W, -D, W, 0.0)
	k.sweep("cream", o, Kit.prof_coffer(4, 1.05, 0.70), EAVE, {"closed": true, "at": Vector2(0, -D * 0.5)})
	k.lips("gilt", o, 4, 1.05, 0.70, EAVE, 0.085, 0.016, {"closed": true, "at": Vector2(0, -D * 0.5)})
	k.flat("plas", Plan.rect(-W + 4.1, -D + 4.1, W - 4.1, -4.1), EAVE + 2.8, false)
	# three stepped lights in the flat of it, and beams between
	for q in 3:
		var zz := -D * 0.5 + 5.0 * (q - 1)
		k.bx("cream", -5.6, EAVE + 2.42, zz - 1.7, 5.6, EAVE + 2.8, zz + 1.7, 0.0, "t")
		k.bx("gilt", -5.3, EAVE + 2.36, zz - 1.4, 5.3, EAVE + 2.42, zz + 1.4, 0.0, "t")
		k.quad("g.dim", Vector3(-5.1, EAVE + 2.355, zz - 1.2), Vector3(5.1, EAVE + 2.355, zz - 1.2), Vector3(5.1, EAVE + 2.355, zz + 1.2), Vector3(-5.1, EAVE + 2.355, zz + 1.2), Vector3.DOWN)
		for x in range(-4, 5):
			k.bx("brz", x * 1.13 - 0.03, EAVE + 2.30, zz - 1.4, x * 1.13 + 0.03, EAVE + 2.37, zz + 1.4, 0.0, "t")
	for s: float in [-1.0, 1.0]:      # lanterns off the line of the sun
		for zz: float in [-4.07, -16.33]:
			k.put(Parts.pendant(k, 9.0, 0.62), k.at(Vector3(s * 6.6, EAVE + 2.8, zz)))


# ------------------------------------------------------------------ what grows
static func _garden(k: Kit, z: Node3D) -> void:
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 2.0, s * 4.8)
		var x1 := maxf(s * 2.0, s * 4.8)
		for q: Array in [[-19.2, -11.2]]:
			var z0: float = q[0]
			var z1: float = q[1]
			k.bx("cal", x0 - 0.12, 0.0, z0 - 0.12, x1 + 0.12, 0.12, z1 + 0.12, 0.02, "b")
			for w: Array in [[x0, z0, x1, z0 + 0.22], [x0, z1 - 0.22, x1, z1], [x0, z0, x0 + 0.22, z1], [x1 - 0.22, z0, x1, z1]]:
				k.bx("cal", w[0], 0.12, w[1], w[2], 0.56, w[3], 0.02, "b")
			k.bx("gilt", x0 - 0.012, 0.40, z0 - 0.012, x1 + 0.012, 0.44, z1 + 0.012, 0.0, "tb")
			k.quad("moss", Vector3(x0 + 0.2, 0.48, z0 + 0.2), Vector3(x1 - 0.2, 0.48, z0 + 0.2), Vector3(x1 - 0.2, 0.50, z1 - 0.2), Vector3(x0 + 0.2, 0.50, z1 - 0.2), Vector3.UP)
			k.sol_box(x0, 0.0, z0, x1, 0.56, z1)
		var c := s * 3.4
		k.put(Parts.tree(k, "l.ginkgo", 8.4, 2.9, 0 if s > 0.0 else 1, 0.62), k.at(Vector3(c + 0.15, 0.44, -13.0), s * 0.7))
		k.put(Parts.tree(k, "l.ginkgo", 6.2, 2.1, 2, 0.55), k.at(Vector3(c - s * 0.3, 0.44, -17.9), s * 1.9 + 1.0))
		_treefern(k, Vector3(c + s * 0.4, 0.46, -15.5), 3.3, s)
		var g := RandomNumberGenerator.new()
		g.seed = 77 + int(s)
		for j in 34:
			var leaf: String = ["l.fern", "l.palm", "l.fern", "l.willow"][g.randi() % 4]
			var h: float = {"l.fern": 0.7, "l.palm": 1.35, "l.willow": 0.62}[leaf] * g.randf_range(0.8, 1.25)
			k.put(Parts.clump(k, leaf, h * 1.15, h, 8, g.randi() % 3), k.at(Vector3(c + g.randf_range(-1.05, 1.05), 0.46, g.randf_range(-18.8, -11.6)), g.randf() * TAU))
		# tubs at the well's end, one at each side of the way in
		for q: Array in [[4.9, -2.6], [4.9, -10.0]]:
			k.put(Parts.tub(k, 0.85, 0.62, "cal"), k.at(Vector3(s * float(q[0]), 0, q[1])))
			k.put(Parts.clump(k, "l.palm", 1.9, 2.5, 11, int(absf(float(q[1]))) % 3), k.at(Vector3(s * float(q[0]), 0.52, q[1]), s))
		k.put(Parts.lamp(k), k.at(Vector3(s * 3.4, 0, -8.7)))
	z.call("dust", Vector3(0, 8.0, -13.0), Vector3(8.0, 15.0, 20.0), 420, Color(1.0, 0.92, 0.74), 0.016)


## a tree fern: a dark fibrous trunk that leans, a crown of fronds
static func _treefern(k: Kit, at: Vector3, h: float, lean: float) -> void:
	var top := at + Vector3(0.24 * lean, h, 0.1)
	k.tube("bark", PackedVector3Array([at, at + Vector3(0.02, h * 0.3, 0), at + Vector3(0.10 * lean, h * 0.7, 0.05), top]), 0.13, 9, true)
	for q in 26:
		var a := TAU * q / 26.0 * 5.0 + 0.2 * sin(q * 3.1)
		var tier := q % 3
		var pitch := [1.18, 0.72, 0.30][tier] as float
		var side := Vector3(-sin(a), 0, cos(a))
		var L: float = ([1.5, 2.3, 2.5][tier] as float) * (1.0 + 0.14 * sin(q * 1.7))
		var w := 0.62
		var p := top - Vector3(0, 0.10, 0)
		var l := PackedVector3Array([p - side * w * 0.5])
		var r := PackedVector3Array([p + side * w * 0.5])
		for j in 5:       # it arches: each fifth of it a little lower than the last
			p += (Vector3(cos(a), 0, sin(a)) * cos(pitch) + Vector3(0, sin(pitch), 0)) * L * 0.2
			pitch -= 0.34 + 0.05 * tier
			l.append(p - side * w * 0.5)
			r.append(p + side * w * 0.5)
		k.strip("l.frond", l, r)
	k.lathe_at("bark", Vector2(top.x, top.z), PackedVector2Array([Vector2(0.05, top.y - 0.38), Vector2(0.14, top.y - 0.33), Vector2(0.17, top.y - 0.12), Vector2(0.11, top.y + 0.06), Vector2(0.0, top.y + 0.16)]), 9)


# ------------------------------------------------------------------ the way into the suites
static func _doors(k: Kit, z: Node3D) -> void:
	var fr: Dictionary = Plan.frames()
	var inv: Transform3D = (fr["house"] as Transform3D).affine_inverse()
	for q: Array in [["suite_kept", -1.0], ["suite_held", 1.0]]:
		var s: float = q[1]
		var t: Transform3D = inv * (fr[q[0]] as Transform3D)
		# a splayed throat from the solar's wall to the suite's own line
		var a := Vector2(s * (W + 0.55), SUITE_Z + 1.2)
		var b := Vector2(s * (W + 0.55), SUITE_Z - 1.2)
		var j0 := t * Vector3(1.2, 0, 0.36)      # (to the back of the suite's own wall, whose sill and reveal go on from there)
		var j1 := t * Vector3(-1.2, 0, 0.36)
		var c := Vector2(j0.x, j0.z)
		var d := Vector2(j1.x, j1.z)
		if c.distance_to(a) > c.distance_to(b):
			var m := c
			c = d
			d = m
		var a6 := a + Vector2(s * 0.05, 0.0)      # (floor and boards begin where the wall's own threshold and head end)
		var b6 := b + Vector2(s * 0.05, 0.0)
		k.flat("f.black", PackedVector2Array([a6, b6, d, c]), 0.004)
		k.flat("wood", PackedVector2Array([a6, b6, d, c]), 4.4, false)
		for e: Array in [[a, c, b], [b, d, a]]:
			var n := Vector2((e[1] as Vector2).y - (e[0] as Vector2).y, (e[0] as Vector2).x - (e[1] as Vector2).x).normalized()
			if n.dot((e[2] as Vector2) - (e[0] as Vector2)) < 0.0:
				n = -n
			k.quad("wood", Vector3(e[0].x, 0, e[0].y), Vector3(e[1].x, 0, e[1].y), Vector3(e[1].x, 4.4, e[1].y), Vector3(e[0].x, 4.4, e[0].y), Vector3(n.x, 0, n.y))
			var o := n * -0.4
			k.sol_hull(PackedVector3Array([Vector3(e[0].x, 0, e[0].y), Vector3(e[1].x, 0, e[1].y), Vector3(e[0].x + o.x, 0, e[0].y + o.y), Vector3(e[1].x + o.x, 0, e[1].y + o.y),
				Vector3(e[0].x, 4.4, e[0].y), Vector3(e[1].x, 4.4, e[1].y), Vector3(e[0].x + o.x, 4.4, e[0].y + o.y), Vector3(e[1].x + o.x, 4.4, e[1].y + o.y)]))
		k.sol_hull(PackedVector3Array([Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(c.x + s * 0.6, -0.4, c.y), Vector3(d.x + s * 0.6, -0.4, d.y), Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(c.x + s * 0.6, 0, c.y), Vector3(d.x + s * 0.6, 0, d.y)]))
		z.call("bronze", "Suite_" + str(q[0]), t * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.14)), 2.4, 4.4, {"near": 3.0, "speed": 0.7})
		z.call("omni", Vector3(s * (W + 1.6), 3.6, SUITE_Z), Color(1.0, 0.70, 0.40), 0.9, 4.5, {"att": 1.0, "fog": 0.2})
		k.put(Parts.bowl(k, 0.9, 0.24), k.at(Vector3(s * (W + 1.6), 4.4, SUITE_Z)))
		z.call("prop", "eternian_court_alabaster_lamp", Vector3(s * 10.2, 0, SUITE_Z + 1.95 - 0.0), 0.0)
	z.call("prop", "et_court_anker_horologium", Vector3(-9.9, 0, -23.2), 0.0)
	z.call("prop", "eternian_court_ancestor_niche", Vector3(9.9, 0, -23.35), 0.0)


# ------------------------------------------------------------------ the light of ten in the morning
static func _light(z: Node3D) -> void:
	var sun := Color(1.0, 0.80, 0.50)
	var to := Vector3(0, 10.0, -13.0)
	var ten: Light3D = z.call("spot", to + SUN * 150.0, to, sun, 6.4, 260.0, 6.0, {"shadow": true, "fog": 0.0, "att": 0.0, "edge": 0.25, "size": 1.3, "soft": 0.05, "gi": 1.0, "spec": 0.26, "bias": 0.03, "nbias": 1.0, "blur": 0.8, "name": "Ten"})
	# ... and in the air: one body of light, in the window's own shape. (A shaft from each of its five lights fanned out over it, from the door, and a fan
	# of rays over a gate is the one figure nobody here may draw)
	z.call("shafts", "Air", Transform3D(Basis(Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1)), Vector3(0, 0, -D)),
		[[0.0, WIN["w"], WIN["y"], WIN["h"], WIN["rise"], WIN["n"]]], ten, Vector3(-W, 0, -D), Vector3(W, H, 0.0), {"thick": 3.0, "k": 0.0009, "fwd": 0.1, "dust": 0.35, "grey": 0.0, "glass": 0.25})
	z.call("area", Vector3(0, 12.5, -D - 1.2), Vector3(0, -0.12, 1), 7.6, 22.0, Color(0.74, 0.86, 1.0), 0.13, 34.0, {"fog": 0.4, "spec": 0.5, "att": 0.9, "nogi": true})
	for s: float in [-1.0, 1.0]:
		for zz: float in [-4.07, -16.33]:
			z.call("omni", Vector3(s * 6.6, 18.2, zz), Color(1.0, 0.70, 0.40), 0.7, 15.0, {"att": 1.0, "fog": 0.3, "spec": 0.4})
	z.call("omni", Vector3(0, 1.2, POOL.y), Color(1.0, 0.86, 0.6), 0.18, 9.0, {"att": 0.9, "fog": 0.1, "spec": 0.0, "nogi": true})
	# (it ends in the thickness of the front, thirteen of its cells short of the walk outside, which it used to light too: the storeys to both sides
	# of the front had this room's brown for their daylight)
	z.call("bounce", Vector3(0, 13.6, -13.574), Vector3(31.0, 30.0, 27.852), {"interior": true, "energy": 0.56, "prop": 0.6})
	z.call("probe", Vector3(0, 13.9, -11.3), Vector3(26.0, 28.2, 25.8), {"off": Vector3(0, -8.6, 5.9), "far": 60.0})      # (out over the threshold: it fades over its last metre, and that metre showed the sky)
	# the lamps of the walk outside, in at the open door: each zone's lamps light that zone only, and the light changed colour along the sill
	for s: float in [-1.0, 1.0]:
		z.call("omni", Vector3(s * 4.6, 3.1, 1.5), Color(1.0, 0.82, 0.58), 0.9, 9.0, {"att": 1.0, "fog": 0.1, "spec": 0.06, "far": 45.0, "nogi": true})


static func _uses(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	# the house's lamps, a small one a suite, by the way in
	k.push(k.at(Vector3(-8.6, 1.35, -0.02), PI))
	k.bx("wood", -0.62, -0.52, 0.0, 0.62, 0.62, 0.05, 0.015, "n")
	k.bx("gilt", -0.55, 0.50, 0.05, 0.55, 0.52, 0.056, 0.0, "n")
	for j in 42:
		var on: bool = j in [3, 8, 12, 17, 21, 26, 30, 35, 40]
		var p := Vector3(-0.48 + 0.16 * (j % 7), 0.36 - 0.15 * int(j / 7.0), 0.05)
		k.lathe_z("g.neph" if on else "g.off", p + Vector3(0, 0, 0.0), 0.030, 0.03, 10)
	k.pop()
	z.call("use", Vector3(-8.6, 1.3, -0.4), "Count the lamps", func(_c: Dictionary) -> bool:
		host.call("toast", "Forty-two suites, nine lamps", "A lamp is lit while somebody lives behind it. The other thirty-three are expected: so says the steward, who has their beds made every morning. My office sends oil for forty-two. Nobody has ever written to say that it was too much.", 8.0)
		return true, {"sub": "One for each suite of the house", "reach": 2.8})
	z.call("use", Vector3(-W - 0.2, 0.8, float(BAYS[1])), "Pour a cup", func(_c: Dictionary) -> bool:
		host.call("toast", "The tea is hot", "It is made fresh each morning at ten, for four. The cushions have never been sat on. I put the cup back exactly where it had been. It took me three attempts.", 8.0)
		return true, {"sub": "Four cups are laid", "reach": 2.8})
	z.call("use", Vector3(W + 0.2, 0.8, float(BAYS[0])), "Sit down", func(_c: Dictionary) -> bool:
		host.call("toast", "Nobody minds", "From here one sees the light come down the face, brow first. By eleven it will have gone from the chin, and the lamps will be lit again. I have sat through fourteen sessions on the lighting of this room. Nobody mentioned in any of them that it has a morning.", 8.0)
		return true, {"sub": "The seat is warm from the sun", "reach": 2.8})
	z.call("use", Vector3(0, 0.6, POOL.y + 2.4), "Put a hand in the water", func(_c: Dictionary) -> bool:
		host.call("toast", "Snow, an hour ago", "It melts on the terrace over the window, falls through the wall, and crosses the room on its way to the farms. It is so cold that it aches. I left my hand in until I could no longer feel which was the water.", 7.0)
		return true, {"sub": "It comes from under the window", "reach": 2.4})
	z.call("use", Vector3(0, 1.2, -D + 0.3), "Look out", func(_c: Dictionary) -> bool:
		host.call("toast", "Ten in the morning, midwinter", "The sun stands in the cleft of the star as if it had been hung there. Below it is the gold roof of a Ministry, which is mine, and after that only cloud. I had never seen it from above. It wants sweeping.", 8.0)
		return true, {"sub": "The window faces the valley between two arms of the star", "reach": 3.0})
