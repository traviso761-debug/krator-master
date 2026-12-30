extends RefCounted
## THE UNDER-WAY (zone "way"; its own axes are the citadel's, its floor at 0): the servants' tunnel from the kitchens to the Dome, a hundred and seventy
## metres under the court and the garden of the rills, for people with trays. Sooty brick over two walls of lime, a small lamp in a niche every eight paces.
## Its one idea is THE WALL OF HANDS. Whoever starts work in the palace lays a hand on the lime on the first day, and somebody blows colour round it through a
## reed; so there are some eleven thousand of them, in seven coats, and they have come to within eighteen metres of the end (shaders/cd_hands.gdshader). Nobody
## ever told them to. The two rooms at its ends are plain: a stair with a slide for barrels beside it; and under the Dome a rack of sixty covers, all alike.
## The branch to the household below (57 m) has a lamp at either end, nothing between them, and a rope to go by.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")

const A := 1.7                      # half the tunnel's width
const SP := 2.30                    # where its vault begins
const CR := 3.00                    # and how high that is
const EAST := 119.0                 # the kitchens' end
const LONG := 171.2                 # from there to the wall under the Dome
const MID := -12.3
const BAYS := 21
const UNTIL := 152.0                # how far the hands have got (the shader's `until`)
const BR := Vector2(16.3, -9.6)     # the branch: where it leaves the tunnel
const BL := 57.4
const STONE := "cu.#565046"
const WARM := Color(1.0, 0.76, 0.48)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_main(z)
	_branch(z)
	_steps(z)
	_lift(z)
	_dark(z)
	z.set_meta("start", [Vector3(28.2, 3.05, 45.6), 90.0])


## the vault's line across the tunnel, from the left springing over the crown to the right one; `out`: so much farther out
static func arc(out := 0.0, n := 12) -> PackedVector2Array:
	var h := CR - SP
	var R := (A * A + h * h) / (2.0 * h)
	var f := asin(A / R)
	var l := PackedVector2Array()
	for j in n + 1:
		var a := -f + 2.0 * f * j / n
		l.append(v2(sin(a) * (R + out), CR - R + cos(a) * (R + out)))
	return l


## from the tunnel's own metres (z: from the kitchens' end; x: to the left as one comes back, south) to the zone's
static func run() -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(EAST, 0, MID))


# ------------------------------------------------------------------ a length of tunnel
## drawn in a frame whose z runs along it: vault, ribs, floor with the wheels' two tracks, and two walls with what is cut through them. ops: [left, right],
## each op's "z" is where along the tunnel its middle is
static func _bore(k: Cd, L: float, walls: Array, vault: String, bays: int, ops: Array) -> void:
	var l := arc()
	var n := bays
	k.rule(vault, Cd.up3(l, 0.0), Cd.up3(l, L), 1.0)
	var rib := "wayrib_" + vault.replace(".", "")
	if not k.has_part(rib):
		var p := k.piece(rib)
		var c := v2(0, CR - (A * A + (CR - SP) * (CR - SP)) / (2.0 * (CR - SP)))
		var pts := Cd.up3(l, 0.0)
		var nr := PackedVector3Array()
		for q in l:
			var d := (c - q).normalized()
			nr.append(Vector3(d.x, d.y, 0))
		p.strap(vault, pts, nr, 0.36, 0.11)
		for s: float in [-1.0, 1.0]:
			var x0 := s * A
			var x1 := s * (A - 0.15)
			p.taper(STONE, Cd.rect2(minf(x0, s * (A - 0.03)), -0.15, maxf(x0, s * (A - 0.03)), 0.15), 2.08, Cd.rect2(minf(x0, x1), -0.20, maxf(x0, x1), 0.20), 2.32, {"bot": true, "top": true})
	for j in range(1, n):
		k.put(rib, Transform3D(Basis.IDENTITY, Vector3(0, 0, L * j / n)))
	# the floor: flags, a way down the middle that feet have polished, a groove on either hand of it that the carts have made
	for q: Array in [["flag", [[-A, 0.0], [-0.47, 0.0]]], ["flag.t", [[-0.47, 0.0], [-0.455, -0.016], [-0.375, -0.016], [-0.36, 0.0]]], ["flag.w", [[-0.36, 0.0], [0.36, 0.0]]],
			["flag.t", [[0.36, 0.0], [0.375, -0.016], [0.455, -0.016], [0.47, 0.0]]], ["flag", [[0.47, 0.0], [A, 0.0]]]]:
		var line := PackedVector2Array()
		for e: Array in q[1]:
			line.append(v2(e[0], e[1]))
		k.rule(str(q[0]), Cd.up3(line, 0.0), Cd.up3(line, L), -1.0)
	k.sol_box(-A - 0.4, -0.4, -0.4, A + 0.4, 0.0, L + 0.4)
	for w in 2:
		var x := -A if w == 0 else A
		var list: Array = []
		for op: Dictionary in ops[w]:
			var o := op.duplicate()
			o["s"] = L - float(op["z"]) if w == 0 else float(op["z"])
			list.append(o)
		k.push(Cd.wall_frame(v2(x, 0), v2(x, L), v2(0, L * 0.5)))
		var holes: Array = []
		for o: Dictionary in list:
			holes.append(Cd.hole(o))
			k.opening(o)
			if o.has("lamp"):
				k.put(_flame(k), Transform3D(Basis(Vector3.UP, float(o["s"]) * 5.0), Vector3(o["s"], float(o["y"]) + 0.004, -0.10)))
				k.put(Parts.soot(k, false, 0.44), Transform3D(Basis.IDENTITY, Vector3(o["s"], float(o["y"]) + float(o["h"]) - 0.07, 0.004)))
		k.skin(str(walls[w]), 0.0, L, 0.0, SP, holes)
		k.walls_solid(L, 0.0, CR, list, 0.4)
		k.pop()


## the end of a tunnel, seen from within: it closes the frame at z = 0 towards +z
static func _end(k: Cd, key: String, hole := PackedVector2Array()) -> void:
	var poly := PackedVector2Array([v2(-A, 0.0), v2(A, 0.0)])
	var l := arc()
	for j in range(l.size() - 1, -1, -1):
		poly.append(l[j])
	for q: PackedVector2Array in ([poly] if hole.is_empty() else Rooms.cut(poly, [hole])):
		k.plate(key, q, 0.0)
	if hole.is_empty():
		k.sol_box(-A - 0.4, 0.0, -0.4, A + 0.4, CR, 0.0)


## a dish of oil with a wick, for a niche
static func _flame(k: Cd) -> String:
	var nm := "wayflame"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 200.0)
	k.shadeless(nm)
	p.lathe("terrw", PackedVector2Array([v2(0.0, 0.0), v2(0.036, 0.0), v2(0.040, 0.008), v2(0.066, 0.034), v2(0.068, 0.040), v2(0.060, 0.040), v2(0.034, 0.018), v2(0.0, 0.016)]), 14)
	p.lathe("lq.#120c08", PackedVector2Array([v2(0.056, 0.034), v2(0.0, 0.034)]), 14)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.036), v2(0.0085, 0.046), v2(0.0095, 0.058), v2(0.0055, 0.076), v2(0.0, 0.094)]), 8)
	return nm


static func _niche(at: float) -> Dictionary:
	return {"z": at, "y": 1.44, "w": 0.32, "h": 0.46, "head": "persian", "n": 5, "deep": 0.21, "rev": "pt.#3a3128", "fill": "pt.#2c241d", "fill_d": 0.21, "pic": false, "shut": true, "lamp": true}


static func _arch(at: float, w: float, deep: float) -> Dictionary:
	return {"z": at, "w": w, "h": 2.15, "head": "flat", "orders": [[0.20, -0.03, STONE]], "rev": STONE, "deep": deep, "sill": "flag.w"}


# ------------------------------------------------------------------ the tunnel
static func _main(z: Node3D) -> void:
	var k: Cd = z.k
	var fr := run()
	var bay := LONG / BAYS
	var left: Array = [_arch(EAST + 51.0, 2.0, 0.4)]
	var right: Array = [_arch(EAST - 116.0, 2.4, 1.6), _arch(EAST - BR.x, 2.4, 1.0)]
	var lamps: Array = []
	for j in BAYS:
		var at := bay * (j + 0.5)
		(left if j % 2 == 0 else right).append(_niche(at))
		lamps.append([at, -1.0 if j % 2 == 0 else 1.0])
	k.push(fr)
	_bore(k, LONG, ["hands.n", "hands.s"], "brk.s", BAYS, [left, right])
	_end(k, "brk.s")
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, LONG)))
	_end(k, "lime.c")
	k.pop()
	_tube(k)
	k.pop()
	# the lamps stand a hand in front of the wall: what they are for is the wall itself
	var lit: Array = []
	for q: Array in lamps:
		var p := fr * Vector3(float(q[1]) * (A - 0.24), 1.60, float(q[0]))
		lit.append([z.omni(p, WARM, 1.45, 8.6, {"nogi": true, "spec": 0.35, "fog": 1.2, "flick": 0.35, "size": 0.02}), float(q[0])])
	z.omni(fr * Vector3(0.0, 1.9, LONG - 1.6), WARM, 0.7, 7.0, {"nogi": true, "spec": 0.2, "fog": 1.0})
	_hands(z, fr)
	_paint(z, fr)
	_carts(z, fr)
	z.thing({"id": "way.hands", "p": fr * Vector3(-1.5, 1.45, 40.0), "kind": "look", "reach": 60.0})
	z.thing({"id": "way.masons", "p": fr * Vector3(-1.5, 1.45, 2.0), "kind": "look"})
	z.thing({"id": "way.blank", "p": fr * Vector3(1.5, 1.45, 166.0), "kind": "look"})


## WHOEVER LAYS A HAND ON THE WALL. Two are there already, long dry: a wide one low down, as if somebody had been sitting; and one with six fingers. The rest
## of the shader's eight places are for the visitor (on either wall), the oldest giving way to the newest
const OLD := {"hands.n": [Vector4(31.4, 0.92, 4000.0, 31.0), Vector4(88.2, 1.52, 4000.0, 30.0)], "hands.s": [Vector4(-9.0, 1.0, -1.0, 0.0), Vector4(120.6, 1.36, 4000.0, 30.0)]}
static func _hands(z: Node3D, fr: Transform3D) -> void:
	var st := {}
	for key: String in ["hands.n", "hands.s"]:
		var list := PackedVector4Array()
		for q: Vector4 in OLD[key]:
			list.append(q)
		while list.size() < 8:
			list.append(Vector4(0, 0, -1.0, 0))
		var m := z.mats.mat(key) as ShaderMaterial
		m.set_shader_parameter("mine", list)
		m.set_shader_parameter("until", UNTIL)
		st[key] = {"list": list, "next": 2, "mat": m}
	z.thing({"id": "way.wide", "p": fr * Vector3(-1.6, 0.92, 31.4), "kind": "look"})
	z.thing({"id": "way.six", "p": fr * Vector3(-1.6, 1.52, 88.2), "kind": "look"})
	z.thing({"id": "way.six2", "p": fr * Vector3(1.6, 1.36, 120.6), "kind": "look"})
	for s: float in [-1.0, 1.0]:
		var key := "hands.n" if s < 0.0 else "hands.s"
		for at: float in [155.6, 159.4, 163.2]:
			z.use(fr * Vector3(s * 1.6, 1.38, at), "Lay a hand on the wall", func() -> bool:
				var q: Dictionary = st[key]
				var i := int(q["next"])
				var l: PackedVector4Array = q["list"]      # (a packed array in a dictionary is a copy: it is written back whole)
				l[i] = Vector4(at + randf_range(-1.1, 1.1), randf_range(1.24, 1.60), 0.001, float(randi() % 30))
				q["list"] = l
				q["next"] = 2 + (i - 1) % 6
				if z.host != null:
					z.host.sound("breath", z.to_global(fr * Vector3(s * 1.6, 1.4, at)), 0.6)
				return true, {"reach": 2.6, "sub": "red earth, blown through a reed"})
	z.tick(func(dt: float) -> void:
		for key: String in st:
			var q: Dictionary = st[key]
			var l: PackedVector4Array = q["list"]
			var moved := false
			for i in range(2, 8):
				if l[i].z >= 0.0 and l[i].z < 900.0:
					l[i].z += dt
					moved = true
			if moved:
				q["list"] = l
				(q["mat"] as ShaderMaterial).set_shader_parameter("mine", l))


## the bowl of red earth, a jug, two reeds and a rag, where the lime is still empty; and round it what has dripped
static func _paint(z: Node3D, fr: Transform3D) -> void:
	var k: Cd = z.k
	k.push(fr)
	k.sb(STONE, 1.10, 0.0, 157.0, 1.68, 0.46, 157.9, 0.02)
	k.pop()
	var at := fr * Transform3D(Basis.IDENTITY, Vector3(1.38, 0.46, 157.3))
	k.push(at)
	k.lathe("terrw", PackedVector2Array([v2(0.0, 0.0), v2(0.07, 0.0), v2(0.075, 0.012), v2(0.13, 0.055), v2(0.15, 0.085), v2(0.14, 0.088), v2(0.12, 0.062), v2(0.0, 0.040)]), 22)
	k.lathe("sd.#7a3520", PackedVector2Array([v2(0.128, 0.072), v2(0.07, 0.060), v2(0.0, 0.052)]), 22)
	k.pop()
	k.push(at * Transform3D(Basis.IDENTITY, Vector3(-0.02, 0, 0.36)))
	k.lathe("terrw", PackedVector2Array([v2(0.0, 0.0), v2(0.06, 0.0), v2(0.085, 0.07), v2(0.08, 0.13), v2(0.045, 0.19), v2(0.05, 0.22), v2(0.042, 0.222), v2(0.038, 0.19), v2(0.0, 0.17)]), 18)
	k.pop()
	k.push(at * Transform3D(Basis(Vector3.UP, 0.35), Vector3(-0.06, 0.0, -0.21)))      # the rag: it has wiped the same three fingers for years
	Parts.cloth(k, "mu.#9a6a55", 0.26, 0.20, 13, 10, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 0.24 + 0.012 * sin(v * 7.0), 0.010 + 0.012 * absf(sin(u * 9.0 + v * 3.0)) * sin(PI * v) + 0.006 * sin(v * 11.0 + u * 4.0) * sin(PI * u) + 0.006, (v - 0.5) * 0.17 + 0.014 * sin(u * 6.0)), true, true)
	k.pop()
	for q: Array in [[0.10, 0.10, 0.5], [0.13, 0.14, 0.9]]:
		k.push(at * Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.012, q[1])))
		k.tube("willow.w", PackedVector3Array([Vector3(-0.15, 0, 0), Vector3(0.16, 0.003, 0.01)]), 0.007, 7, true)
		k.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for j in 26:      # (drops of it on the flags)
		var c := v2(rng.randf_range(-0.2, 1.5), 157.4 + rng.randfn(0.0, 1.6))
		var r := 0.006 + 0.020 * pow(rng.randf(), 3.0)
		var p := PackedVector2Array()
		for i in 7:
			var a := TAU * i / 7.0
			p.append(c + v2(cos(a), sin(a)) * r * rng.randf_range(0.7, 1.2))
		k.push(fr)
		k.flat("sd.#5e2817", p, 0.003)
		k.pop()
	z.thing({"id": "way.bowl", "p": fr * Vector3(1.38, 0.55, 157.4), "kind": "look"})


## A SPEAKING TUBE the whole length of it, so that the Dome can say what it wants: a mouth of brass at either end, stopped with a plug on a chain
static func _tube(k: Cd) -> void:
	var x := -A + 0.075
	k.tube("bron", PackedVector3Array([Vector3(x, 2.205, 5.95), Vector3(x, 2.205, LONG - 3.0)]), 0.017, 8)
	for e: Array in [[5.95, 1.0], [LONG - 3.0, -1.0]]:
		var zz: float = e[0]
		var s: float = e[1]
		k.tube("bron", Cd.bend(PackedVector3Array([Vector3(x, 2.205, zz + 0.02 * s), Vector3(x, 2.205, zz - 0.22 * s), Vector3(x, 1.52, zz - 0.22 * s), Vector3(x + 0.12, 1.45, zz - 0.22 * s)]), 0.06, 5), 0.017, 8)
		k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(1, 0, 0).rotated(Vector3(0, 0, 1), -0.35), Vector3(0, 1, 0).rotated(Vector3(0, 0, 1), -0.35)), Vector3(x + 0.11, 1.455, zz - 0.22 * s)))
		k.lathe("brass", PackedVector2Array([v2(0.018, 0.0), v2(0.021, 0.03), v2(0.034, 0.055), v2(0.050, 0.068), v2(0.046, 0.070), v2(0.026, 0.052), v2(0.0, 0.040)]), 18)
		k.pop()
		# its plug, on a chain: it is out
		var top := Vector3(x + 0.022, 1.66, zz - 0.22 * s)
		k.tube("brass", PackedVector3Array([Vector3(x, 1.66, zz - 0.22 * s - 0.020), Vector3(x + 0.022, 1.66, zz - 0.22 * s - 0.004), Vector3(x + 0.022, 1.66, zz - 0.22 * s + 0.004), Vector3(x, 1.66, zz - 0.22 * s + 0.020)]), 0.0025, 6)
		var at := func(t: float) -> Vector3: return top + Vector3(0.035 * sin(PI * minf(1.0, t * 1.4)) + 0.02 * t, -0.50 * t, 0.075 * smoothstep(0.0, 0.5, t))
		for j in 42:
			var a: Vector3 = at.call(j / 42.0)
			var b: Vector3 = at.call((j + 0.72) / 42.0)
			k.tube("brass", PackedVector3Array([a, b]), 0.0026 if j % 2 == 0 else 0.0018, 5, true)
		k.push(Transform3D(Basis.IDENTITY, at.call(1.0)))
		k.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.008, -0.004), v2(0.009, -0.016), v2(0.026, -0.020), v2(0.026, -0.027), v2(0.019, -0.030), v2(0.0155, -0.062), v2(0.0, -0.064)]), 14)
		k.pop()
	for j in 40:
		var zz := 7.0 + (LONG - 11.0) * j / 39.0
		k.bx("iron", x - 0.075, 2.185, zz - 0.012, x + 0.022, 2.227, zz + 0.012, 0.0, "w")


## a cart for hot dishes: a box with an ember under its false floor and six covers on it. Its wheels are bound in felt
static func cart(k: Cd, covers: int) -> String:
	var nm := "waycart_%d" % covers
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-0.48, 0.48]:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * sx), Vector3(sx * 0.42, 0.19, sz)))
			p.lathe_z("felt.b", Vector3(0, 0, -0.035), 0.190, 0.05, 28)
			p.lathe_z("wal.p", Vector3(0, 0, 0.010), 0.172, 0.012, 28)
			p.lathe_z("bron", Vector3(0, 0, 0.018), 0.040, 0.024, 14)
			for j in 4:
				p.push(Transform3D(Basis(Vector3(0, 0, 1), PI * j / 4.0), Vector3(0, 0, 0.022)))
				p.bx("wal.o", -0.165, -0.014, 0.0, 0.165, 0.014, 0.010, 0.0, "n")
				p.pop()
			p.pop()
	for sz: float in [-0.48, 0.48]:
		p.tube("iron", PackedVector3Array([Vector3(-0.42, 0.19, sz), Vector3(0.42, 0.19, sz)]), 0.016, 8)
	p.bx("wal.p", -0.36, 0.30, -0.72, 0.36, 0.86, 0.72, 0.012)
	for sx: float in [-1.0, 1.0]:
		for e: Array in [[-0.70, 0.0], [0.0, 0.70]]:      # (two doors a side)
			p.bx("wal.p", minf(sx * 0.355, sx * 0.374), 0.46, float(e[0]) + 0.02, maxf(sx * 0.355, sx * 0.374), 0.83, float(e[1]) - 0.02, 0.006, "w" if sx > 0.0 else "e")
			p.ball("bron", Vector3(sx * 0.386, 0.64, (float(e[0]) + float(e[1])) * 0.5 + (0.27 if float(e[0]) < 0.0 else -0.27)), 0.013, 10)
		p.bx("lq.#0c0908", minf(sx * 0.352, sx * 0.363), 0.335, -0.60, maxf(sx * 0.352, sx * 0.363), 0.405, 0.60, 0.0, "w" if sx > 0.0 else "e")
		for j in 14:      # (the ember shows through a row of slits)
			var zz := -0.55 + 1.1 * j / 13.0
			p.bx("g.ember", minf(sx * 0.360, sx * 0.3645), 0.352, zz - 0.012, maxf(sx * 0.360, sx * 0.3645), 0.388, zz + 0.012, 0.0, "w" if sx > 0.0 else "e")
	p.bx("wal.o", -0.385, 0.86, -0.745, 0.385, 0.895, 0.745, 0.008)
	for q: Array in [[-0.37, -0.73, 0.37, -0.73], [0.37, -0.73, 0.37, 0.73], [0.37, 0.73, -0.37, 0.73], [-0.37, 0.73, -0.37, -0.73]]:
		p.tube("bron", PackedVector3Array([Vector3(q[0], 0.955, q[1]), Vector3(q[2], 0.955, q[3])]), 0.008, 6, true)
	for q: Array in [[-0.37, -0.73], [0.37, -0.73], [0.37, 0.73], [-0.37, 0.73], [0.37, 0.0], [-0.37, 0.0]]:
		p.tube("bron", PackedVector3Array([Vector3(q[0], 0.89, q[1]), Vector3(q[0], 0.965, q[1])]), 0.009, 6, true)
	p.tube("wal.p", Cd.bend(PackedVector3Array([Vector3(-0.30, 0.80, 0.70), Vector3(-0.30, 0.98, 1.02), Vector3(0.30, 0.98, 1.02), Vector3(0.30, 0.80, 0.70)]), 0.08, 5), 0.019, 9, true)
	for j in covers:
		p.put_flat(cover(k), Transform3D(Basis(Vector3.UP, j * 1.3).scaled(Vector3(0.82, 0.86, 0.82)), Vector3(-0.185 + 0.37 * (j % 2), 0.897, -0.47 + 0.47 * (j / 2))), k)
	p.sol_box(-0.42, 0.0, -0.75, 0.42, 1.05, 1.02)
	return nm


## a dish under its cover: they are all alike
static func cover(k: Cd) -> String:
	var nm := "waycover"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	p.lathe("tin", PackedVector2Array([v2(0.175, 0.0), v2(0.215, 0.010), v2(0.222, 0.018), v2(0.205, 0.020), v2(0.200, 0.024), v2(0.200, 0.036), v2(0.192, 0.042), v2(0.186, 0.085), v2(0.160, 0.130), v2(0.110, 0.166), v2(0.050, 0.184), v2(0.016, 0.188),
		v2(0.010, 0.200), v2(0.020, 0.212), v2(0.020, 0.224), v2(0.010, 0.234), v2(0.0, 0.236)]), 26)
	return nm


static func _carts(z: Node3D, fr: Transform3D) -> void:
	var k: Cd = z.k
	k.put(cart(k, 6), fr * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.35, 0.0, 0.62)))
	k.put(cart(k, 0), fr * Transform3D(Basis(Vector3.UP, 0.03), Vector3(1.18, 0.0, 165.4)))
	k.put(cart(k, 0), fr * Transform3D(Basis(Vector3.UP, -0.05), Vector3(1.16, 0.0, 167.6)))
	z.thing({"id": "way.cart", "p": fr * Vector3(-0.35, 0.95, 1.0), "kind": "look"})
	z.thing({"id": "way.tube", "p": fr * Vector3(-1.5, 1.47, 5.7), "kind": "look"})
	var said := ["It is quiet at the other end. Then somebody puts down a lid.", "Somebody is humming, a hundred and seventy paces off.", "It smells of cardamom.", "“… and tell them, the melon again.”"]
	for e: Array in [[5.73, "way.tube.k"], [LONG - 2.78, "way.tube.d"]]:
		var n := [0]
		z.use(fr * Vector3(-1.48, 1.47, float(e[0])), "Put an ear to it", func() -> bool:
			if z.host != null:
				z.host.toast(str(said[int(n[0]) % said.size()]))
			n[0] = int(n[0]) + 1
			return true, {"reach": 2.2, "sub": "a brass mouth on the wall"})


# ------------------------------------------------------------------ the branch to the household below
## limed all over and with nothing in it: a lamp at either end, and a rope along one wall for the forty metres that neither reaches. In the middle of the
## rope there is a knot
static func _branch(z: Node3D) -> void:
	var k: Cd = z.k
	var fr := Transform3D(Basis.IDENTITY, Vector3(BR.x, 0, BR.y))
	k.push(fr)
	var left: Array = [_niche(2.4), _niche(BL - 4.6)]
	var right: Array = [_arch(BL - 2.2, 2.4, 0.4)]
	_bore(k, BL, ["lime.c", "lime.c"], "brk.w", 7, [left, right])
	_end(k, "lime.c", PackedVector2Array([v2(-1.2, -0.01), v2(1.2, -0.01), v2(1.2, 2.15), v2(-1.2, 2.15)]))
	k.sol_box(-A - 0.4, 0.0, -0.4, -1.2, CR, 0.0)
	k.sol_box(1.2, 0.0, -0.4, A + 0.4, CR, 0.0)
	k.sol_box(-1.2, 2.15, -0.4, 1.2, CR, 0.0)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, BL)))
	_end(k, "lime.c")
	k.pop()
	# the rope
	var x := -A + 0.10
	var z0 := 4.6
	var z1 := BL - 6.6
	var m := 11
	for j in m + 1:
		var zz := lerpf(z0, z1, float(j) / m)
		k.tube("iron", Cd.bend(PackedVector3Array([Vector3(-A - 0.02, 1.10, zz), Vector3(x + 0.03, 1.10, zz), Vector3(x + 0.03, 1.05, zz), Vector3(x - 0.03, 1.05, zz)]), 0.02, 4), 0.007, 6)
		if j < m:
			var pts := PackedVector3Array()
			for i in 9:
				var t := i / 8.0
				pts.append(Vector3(x, 1.075 - 0.085 * 4.0 * t * (1.0 - t), lerpf(zz, lerpf(z0, z1, float(j + 1) / m), t)))
			k.tube("rope", pts, 0.0165, 8)
	var mid := Vector3(x, 1.075 - 0.085, (z0 + z1) * 0.5)
	k.ball("rope", mid, 0.036, 14, 1.2)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.6), mid))
	k.tube("rope", PackedVector3Array([Vector3(-0.026, 0.026, -0.03), Vector3(0.036, 0.012, 0.0), Vector3(0.010, -0.034, 0.03), Vector3(-0.034, -0.008, 0.012), Vector3(-0.014, 0.036, -0.012)]), 0.0125, 7, true)
	k.pop()
	k.pop()
	for zz: float in [2.4, BL - 4.6]:
		z.omni(fr * Vector3(-A + 0.24, 1.60, zz), WARM, 1.35, 10.5, {"nogi": true, "spec": 0.35, "fog": 1.2, "flick": 0.35, "size": 0.02})
	z.thing({"id": "way.rope", "p": fr * mid, "kind": "look"})


# ------------------------------------------------------------------ the steps, with a slide for barrels
static func _steps(z: Node3D) -> void:
	var k: Cd = z.k
	var x0 := 18.4
	var x1 := 28.8
	var z0 := 43.4
	var z1 := 47.8
	var foot := x1 - 5.27
	var m := v2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	# a barrel vault along it, five metres up
	var hw := (z1 - z0) * 0.5
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(x1, 0, m.y)))
	var l := PackedVector2Array()
	for j in 13:
		var a := -1.05 + 2.1 * j / 12.0
		l.append(v2(sin(a) / sin(1.05) * hw, 4.55 + (cos(a) - cos(1.05)) / (1.0 - cos(1.05)) * 1.05))
	k.rule("brk.w", Cd.up3(l, 0.0), Cd.up3(l, x1 - x0), 1.0)
	for e in 2:      # (the two ends of the vault)
		k.push(Transform3D(Basis(Vector3.UP, PI * e), Vector3(0, 0, (x1 - x0) * e)))
		var cap := PackedVector2Array(l)
		cap.reverse()
		for q: PackedVector2Array in (Rooms.cut(cap, [Cd.rect2(-1.2, 4.0, 1.2, 5.25)]) if e == 0 else [cap]):
			k.plate("lime.c", q, 0.0)
		k.pop()
	k.pop()
	var c := m
	var bands := [[0.0, 4.55, "lime.c"]]
	k.push(Cd.wall_frame(v2(x1, z0), v2(x1, z1), c))      # (east: the household's own arch comes through here)
	k.skin("lime.c", 0.0, z1 - z0, 0.0, 4.55, [Cd.hole({"s": 45.6 - z0, "y": 3.0, "w": 2.4, "h": 1.56, "head": "flat"})])
	k.pop()
	k.sol_box(x1, 0.0, z0 - 0.4, x1 + 0.4, 2.98, z1 + 0.4)
	k.sol_box(x1, 2.98, z0 - 0.4, x1 + 0.4, 5.6, 45.6 - 1.2)
	k.sol_box(x1, 2.98, 45.6 + 1.2, x1 + 0.4, 5.6, z1 + 0.4)
	k.wall2(v2(x0, z0), v2(x0, z1), c, 0.0, 4.55, [{"s": 45.6 - z0, "w": 2.4, "h": 2.15, "head": "flat", "orders": [[0.20, -0.03, STONE]], "rev": STONE, "deep": 0.4, "sill": "flag.w"}], bands, {"t": 0.4})
	var lamp := {"s": 0.0, "y": 0.0, "w": 0.32, "h": 0.46, "head": "persian", "n": 5, "deep": 0.21, "rev": "pt.#3a3128", "fill": "pt.#2c241d", "fill_d": 0.21, "shut": true}
	var lo := lamp.merged({"s": 3.4, "y": 1.5}, true)      # (north wall: its frame's x runs with x)
	k.wall2(v2(x0, z0), v2(x1, z0), c, 0.0, 4.55, [lo], bands, {"t": 0.4})
	k.wall2(v2(x0, z1), v2(x1, z1), c, 0.0, 4.55, [], bands, {"t": 0.4})
	k.put(_flame(k), Transform3D(Basis.IDENTITY, Vector3(x0 + 3.4, 1.504, z0 - 0.10)))
	k.put(Parts.soot(k, false, 0.9), Transform3D(Basis.IDENTITY, Vector3(x0 + 3.4, 1.89, z0 + 0.004)))
	z.omni(Vector3(x0 + 3.4, 1.70, z0 + 0.26), WARM, 1.7, 11.0, {"nogi": true, "spec": 0.35, "fog": 1.0, "flick": 0.35, "size": 0.02, "shadow": true})
	k.flat("flag", Cd.rect2(x0, z0, foot, z1), 0.0)
	k.sol_box(x0 - 0.4, -0.4, z0, x1, 0.0, z1)
	Sets.flight(z, Vector3(x1, 3.0, z0 + 1.72), v2(-1, 0), 3.44, 3.0, x1 - foot, {"key": STONE})
	# the slide: a trough of worn elm in stone, and the rope that holds a barrel back
	var s0 := z0 + 3.44
	k.quad("stave", Vector3(x1, 3.0, s0 + 0.14), Vector3(x1, 3.0, z1), Vector3(foot - 0.3, 0.02, z1), Vector3(foot - 0.3, 0.02, s0 + 0.14), Vector3(-0.5, 0.86, 0).normalized())
	k.sol_hull(PackedVector3Array([Vector3(x1, 3.0, s0 + 0.14), Vector3(x1, 3.0, z1), Vector3(foot - 0.3, 0.0, z1), Vector3(foot - 0.3, 0.0, s0 + 0.14), Vector3(x1, 0.0, s0 + 0.14), Vector3(x1, 0.0, z1)]))
	for q: Array in [[s0, s0 + 0.14]]:
		var a: float = q[0]
		var b: float = q[1]
		k.quad(STONE, Vector3(x1, 3.20, a), Vector3(x1, 3.20, b), Vector3(foot - 0.3, 0.20, b), Vector3(foot - 0.3, 0.20, a), Vector3(-0.5, 0.86, 0).normalized())
		k.quad(STONE, Vector3(x1, 0.0, a), Vector3(x1, 3.20, a), Vector3(foot - 0.3, 0.20, a), Vector3(foot - 0.3, 0.0, a), Vector3(0, 0, -1))
		k.quad(STONE, Vector3(x1, 0.0, b), Vector3(x1, 3.20, b), Vector3(foot - 0.3, 0.20, b), Vector3(foot - 0.3, 0.0, b), Vector3(0, 0, 1))
		k.quad(STONE, Vector3(foot - 0.3, 0.0, a), Vector3(foot - 0.3, 0.0, b), Vector3(foot - 0.3, 0.20, b), Vector3(foot - 0.3, 0.20, a), Vector3(-1, 0, 0))
		k.sol_hull(PackedVector3Array([Vector3(x1, 3.4, a), Vector3(x1, 3.4, b), Vector3(foot - 0.3, 0.4, a), Vector3(foot - 0.3, 0.4, b), Vector3(x1, 0.0, a), Vector3(x1, 0.0, b), Vector3(foot - 0.3, 0.0, a), Vector3(foot - 0.3, 0.0, b)]))
	for j in 2:
		k.put(barrel(k), Transform3D(Basis.IDENTITY, Vector3(x0 + 0.62 + 0.78 * j, 0.0, z1 - 0.46 - 0.05 * j)))
	z.thing({"id": "way.slide", "p": Vector3(foot, 0.6, z1 - 0.4), "kind": "look"})


static func barrel(k: Cd, h := 0.86) -> String:
	var nm := "waybarrel_%d" % int(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var prof := PackedVector2Array()
	for j in 9:
		var t := j / 8.0
		prof.append(v2(h * (0.315 + 0.075 * sin(PI * t)), h * t))
	p.lathe("stave", PackedVector2Array([v2(0.0, 0.03), v2(prof[0].x - 0.024, 0.03), v2(prof[0].x - 0.022, 0.0)]) + prof, 24)      # (some lie on their sides)
	p.lathe("stave", PackedVector2Array([v2(prof[8].x, h), v2(prof[8].x - 0.022, h), v2(prof[8].x - 0.024, h - 0.03), v2(0.0, h - 0.03)]), 24)
	for t: float in [0.07, 0.24, 0.76, 0.93]:
		var r := h * (0.315 + 0.075 * sin(PI * t)) + 0.004
		var r1 := h * (0.315 + 0.075 * sin(PI * (t + 0.05))) + 0.004
		p.lathe("iron", PackedVector2Array([v2(r - 0.004, h * t), v2(r, h * t), v2(r1, h * (t + 0.05)), v2(r1 - 0.004, h * (t + 0.05))]), 24)
	p.sol_box(-h * 0.33, 0.0, -h * 0.33, h * 0.33, h, h * 0.33)
	return nm


# ------------------------------------------------------------------ under the Dome
## the foot of its back stair (the Dome draws it: cd_z_dome.gd _servery), and SIXTY COVERS on a rack, all alike. Under one is the Sultan's dinner; under the
## other fifty-nine there is the same. Which one it is, a die says, upstairs
const UP_ := 8.0      # the servery's floor
static func own() -> Transform3D:      # (the Dome's axes, this zone's height)
	return Transform3D(Basis(Vector3.UP, -PI * 0.25), Vector3(-36.0, 0.0, -50.0))


static func _lift(z: Node3D) -> void:
	var k: Cd = z.k
	var p := own()
	var room := Cd.rect2(-4.0, 23.4, 4.0, 30.4)
	var c := v2(0.0, 26.9)
	var H := 7.0
	k.push(p)
	k.flat("flag", room, 0.0)
	k.sol_floor(room, 0.0, 0.4)
	var bands := [[0.0, 0.42, "flag.t", 0.03], [0.42, H, "lime.c"]]
	var door := {"s": 25.21 - 23.4, "w": 2.83, "h": 2.4, "head": "flat", "orders": [[0.20, -0.03, STONE]], "rev": STONE, "deep": 0.4, "sill": "flag.w"}
	k.wall2(v2(4.0, 23.4), v2(4.0, 30.4), c, 0.0, H, [door], bands, {"t": 0.4})
	for q: Array in [[v2(-4.0, 23.4), v2(4.0, 23.4)], [v2(-4.0, 30.4), v2(4.0, 30.4)], [v2(-4.0, 23.4), v2(-4.0, 30.4)]]:
		k.wall2(q[0], q[1], c, 0.0, H, [], bands, {"t": 0.4})
	# the servery's floor over it, with the stair's well through it
	var hole := PackedVector2Array([c + v2(-1.1, -2.3), c + v2(2.3, -2.3), c + v2(2.3, 2.3), c + v2(-2.3, 2.3), c + v2(-2.3, -1.1), c + v2(-1.1, -1.1)])
	Rooms.flat_hole(k, "smok.w", room, hole, H, false)
	for j in 9:
		var zz := 23.4 + 7.0 * j / 8.0
		if zz < 24.5 or zz > 29.3:
			k.bx("beam.k", -4.0, H - 0.24, zz - 0.10, 4.0, H, zz + 0.10, 0.01, "t")
		else:
			k.bx("beam.k", -4.0, H - 0.24, zz - 0.10, -2.42, H, zz + 0.10, 0.01, "t")
			k.bx("beam.k", 2.42, H - 0.24, zz - 0.10, 4.0, H, zz + 0.10, 0.01, "t")
	var sg := signf(Cd.area2(hole))
	for j in hole.size():
		var a: Vector2 = hole[j]
		var b: Vector2 = hole[(j + 1) % hole.size()]
		var d := (b - a).normalized()
		k.quad("beam.k", Vector3(a.x, H - 0.24, a.y), Vector3(b.x, H - 0.24, b.y), Vector3(b.x, UP_ - 0.02, b.y), Vector3(a.x, UP_ - 0.02, a.y), Vector3(-d.y * sg, 0, d.x * sg))
	k.pop()
	# the stair itself is the Dome's. Down here one is shown a copy of it, as long as the Dome is not there to be seen
	var keep: Cd = z.k
	var o := Cd.new()
	z.k = o
	o.push(p)
	Sets.square_stair(z, c, UP_, 4.6, 1.2, 6, UP_, {"key": "plank", "rail": "brass", "soffit": "beam"})
	o.quad("pt.wh", Vector3(-4, UP_ + 3.4, 23.4), Vector3(4, UP_ + 3.4, 23.4), Vector3(4, UP_ + 3.4, 30.4), Vector3(-4, UP_ + 3.4, 30.4), Vector3.DOWN)
	o.pop()
	z.k = keep
	o.cols = []
	var st: Node3D = z.mover("BackStair", o)
	st.remove_meta("moves")
	z.tick(func(_dt: float) -> void:
		if z.host != null and (z.host.zones as Dictionary).has("dome"):
			st.visible = not (z.host.zones["dome"] as Node3D).visible)
	# the lift goes up the middle of it: its pad, its rope, a box of stones that goes down when it goes up, and a crank on the post
	k.push(p * Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.sb(STONE, -1.02, 0.0, -1.02, 1.02, 0.10, 1.02, 0.02)
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(s * 0.85, 0.10, 0.0), Vector3(s * 0.85, UP_, 0.0)]), 0.014, 6)
	k.bx("beam", -0.32, 0.72, -0.88, 0.32, 1.42, -0.64, 0.008)
	for y: float in [0.80, 1.34]:
		k.bx("iron", -0.326, y - 0.02, -0.886, 0.326, y + 0.02, -0.634, 0.0)
	k.tube("rope", PackedVector3Array([Vector3(0.0, 1.42, -0.76), Vector3(0.0, UP_, -0.76)]), 0.014, 6)
	k.pop()
	# the rack: five shelves of twelve
	k.push(p * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.98, 0.0, 26.9)))      # (its own frame: along the wall, out of the wall)
	for i in 6:
		var y := 0.42 + 0.43 * i
		k.bx("wal.p", -3.22, y - 0.035, 0.0, 3.22, y, 0.50, 0.004)
	for i in 5:
		var x := -3.18 + 6.36 * i / 4.0
		k.bx("wal.p", x - 0.03, 0.0, 0.01, x + 0.03, 2.62, 0.485, 0.004)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60
	for i in 5:
		for j in 12:
			var bay := j / 3
			var x := -3.18 + 6.36 * (bay + (0.5 + (j % 3)) / 3.0) / 4.0
			if i == 3 and j == 7:      # (one is out)
				continue
			k.put(cover(k), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x + rng.randf_range(-0.012, 0.012), 0.422 + 0.43 * i, 0.255)))
	k.sol_box(-3.22, 0.0, 0.0, 3.22, 2.7, 0.50)
	k.pop()
	z.thing({"id": "way.covers", "p": p * Vector3(-3.6, 1.5, 26.9), "kind": "look", "reach": 7.0})
	z.thing({"id": "way.missing", "p": p * Vector3(-3.6, 1.9, 26.0), "kind": "look"})
	z.thing({"id": "way.hoist", "p": p * Vector3(0.0, 1.1, 26.1), "kind": "look"})
	z.omni(p * Vector3(-2.75, 2.95, 26.9), WARM, 1.9, 8.5, {"nogi": true, "spec": 0.9, "fog": 0.6, "flick": 0.3, "size": 0.02, "shadow": true})
	k.put(Parts.stand_lamp(k, 0.24, "g.oil", "bron"), p * Transform3D(Basis.IDENTITY, Vector3(-3.74, 2.575, 26.9)))
	z.area(p * Vector3(0.0, UP_ + 1.2, 26.9), p.basis * Vector3.DOWN, 3.4, 3.4, Color(0.92, 0.95, 1.0), 1.1, 10.0, {"nogi": true, "role": {"role": "day"}, "spec": 0.2, "fog": 0.8})
	# the way from the tunnel to it
	var w := -52.0
	var e := -50.0
	var zw := -27.78      # (where the lift's wall, which stands askew, cuts the passage's two sides)
	var ze := -29.78
	var z0 := -14.4
	var top := 2.40
	k.flat("flag", PackedVector2Array([v2(w, z0), v2(e, z0), v2(e, ze), v2(w, zw)]), 0.0)
	k.flat("smok.w", PackedVector2Array([v2(w, z0), v2(e, z0), v2(e, ze), v2(w, zw)]), top, false)
	for j in 9:
		var zz := z0 - 0.7 - 1.5 * j
		k.bx("beam.k", w, top - 0.10, zz - 0.07, e, top, zz + 0.07, 0.008, "t")
	k.sol_box(w - 0.4, -0.4, ze, e + 0.4, 0.0, z0 + 0.4)
	k.wall2(v2(w, z0), v2(w, zw), v2(0.5 * (w + e), -20), 0.0, top, [], [[0.0, top, "lime.c"]], {"t": 0.4})
	var ln := {"s": 6.6, "y": 1.44, "w": 0.32, "h": 0.46, "head": "persian", "n": 5, "deep": 0.21, "rev": "pt.#3a3128", "fill": "pt.#2c241d", "fill_d": 0.21, "shut": true}
	k.wall2(v2(e, z0), v2(e, ze), v2(0.5 * (w + e), -20), 0.0, top, [ln], [[0.0, top, "lime.c"]], {"t": 0.4})
	var at := Vector3(e, 1.444, ze + 6.6)      # (that wall's frame runs with z)
	k.put(_flame(k), Transform3D(Basis.IDENTITY, at + Vector3(0.10, 0, 0)))
	k.put(Parts.soot(k, false, 0.5), Transform3D(Basis(Vector3.UP, -PI * 0.5), at + Vector3(-0.004, 0.39, 0)))
	z.omni(at + Vector3(-0.24, 0.17, 0), WARM, 1.2, 9.0, {"nogi": true, "spec": 0.3, "fog": 1.0, "flick": 0.35, "size": 0.02})


# ------------------------------------------------------------------ no sun down here
static func _dark(z: Node3D) -> void:
	var s: Cd = z.sh
	s.bx("shade", -53.0, -0.6, -14.8, 119.8, 3.6, -9.9)
	s.bx("shade", 13.9, -0.6, -9.9, 18.2, 3.6, 48.5)
	s.bx("shade", 18.2, -0.6, 42.9, 29.0, 6.0, 48.3)
	s.bx("shade", -52.6, -0.6, -30.5, -49.4, 3.0, -14.8)
	s.push(own())
	s.bx("shade", -4.6, -0.6, 22.8, 4.6, UP_ + 3.8, 31.0)
	s.pop()
