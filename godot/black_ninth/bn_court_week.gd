extends RefCounted
## WHAT THE DAY OF THE WEEK PUTS INTO THE LOWER COURT, and takes away again (zone court, bn_z_court.gd; PLAN.md, section 7). A group is one node, drawn the first
## time it is wanted: whoever comes on a Manḍē finds an abbot of snow and, after seven, four mules that nobody has seen arrive. The host's clock calls the zone's
## meta `week` with the weekday (0 is Manḍē) and the hour, four times a second: nothing is done unless the answer has changed.
##   snow     Manḍē, and what is left of him on Ṭyūsḍē    mules   Manḍē from 19:00        loot    Ṭyūsḍē 04:30 to noon       cloth   Vensḍē, the dyeing
##   market   Firaiḍē 08:00 to 18:00                     muster  Sanḍē 20:00 to 22:00     clutter every day but Sa'arḍē, which is swept

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const B := preload("res://black_ninth/bn_beds.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Low := preload("res://black_ninth/bn_court_low.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const GROUPS := ["snow", "mules", "loot", "cloth", "market", "muster", "clutter"]
const SNOWMAN := Vector2(7.9, 11.9)
const FIRES := [[-18.9, 18.1], [-23.4, 3.5], [-21.55, 29.9]]      # the muster's three, on their legs (x, z)
## the market: where a table stands, and which way its customers do (degrees: 0 they stand to the south of it, 90 to the east)
const STALLS := [[-8.6, 19.4, 90.0], [-8.6, 23.4, 90.0], [-15.6, 31.0, 180.0], [-20.8, 31.0, 180.0], [8.6, 19.4, -90.0], [8.6, 23.4, -90.0], [8.6, 26.9, -90.0], [15.4, 31.2, 180.0], [-9.2, 7.4, 0.0]]
const HEAP := Vector2(20.4, 9.6)      # what came over the pass on Sanḍē's raid
## the light by which it is done: three of the court's lamps go where something is going on (a real card has no room for more of them), and what they
## come from is set down there with the rest. Where, how strong, how far
const LENT_TO := {
	"muster": [[Vector3(-18.9, 2.05, 18.1), 6.5, 15.0], [Vector3(-23.4, 2.15, 3.5), 7.0, 17.0], [Vector3(-21.55, 2.05, 29.9), 4.5, 13.0]],      # (the second against the wall that holds the upper court: a third of the picture was a hole with windows floating in it)
	"mules": [[Vector3(14.0, 0.52, 3.0), 3.2, 9.0], [Vector3(19.6, 0.52, 2.7), 3.0, 9.0], [Vector3(9.7, 0.52, 2.6), 3.2, 9.0]],
	"loot": [[Vector3(18.96, 1.32, 8.56), 3.4, 9.0], [Vector3(22.05, 0.52, 11.35), 3.0, 9.0], [Vector3(38.55, 0.52, 20.4), 2.4, 7.0]],
	"cloth": [[Vector3(-19.9, 0.52, 18.3), 3.0, 9.0], [Vector3(-30.1, 0.52, 18.3), 3.0, 9.0], [Vector3(-18.0, 0.52, 14.6), 2.4, 7.0]],
	"market": [[Vector3(-7.9, 2.1, 21.4), 2.6, 9.0], [Vector3(7.9, 2.1, 21.4), 2.6, 9.0], [Vector3(-18.2, 2.1, 29.6), 2.6, 9.0]],
}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return C.rect(x0, z0, x1, z1)


static func wanted(wd: int, h: float) -> Array:
	return [wd == 0 or wd == 1 and h < 15.0, wd == 0 and h >= 19.5 or wd == 1 and h < 2.25, wd == 1 and h >= 4.5 and h < 12.0, wd == 2 and h >= 8.0 and h < 20.5, wd == 4 and h >= 8.0 and h < 18.0, wd == 6 and h >= 20.0 and h < 22.0, wd != 5]


static func week(z: Node3D) -> Callable:
	var st := {"key": -1, "burn": -1.0, "made": {}, "base": [], "day": -1}
	return func(wd: int, h: float) -> void:
		_burn(z, st, h)
		if wd != st["day"]:
			st["day"] = wd
			if z.has_meta("today"):      # (the hand of bone on the board at the gate)
				(z.get_meta("today") as Callable).call(wd)
		var on := wanted(wd, h)
		var key := wd << 8
		for j in on.size():
			key |= int(on[j]) << j
		if key == st["key"]:
			return
		st["key"] = key
		for j in on.size():
			show_group(z, st["made"], GROUPS[j], on[j])
		_lend(z, st, on)
		if (st["made"] as Dictionary).has("snow"):      # (it is a day older, and has stood in the sun)
			for c: Node in (st["made"]["snow"] as Node3D).get_children():
				if c is GeometryInstance3D:
					(c as Node3D).scale = Vector3.ONE if wd == 0 else W(1.0, 0.72, 1.0)


## the lamps in the open are lit at five and put out at seven; the light of day has no use for them. When the ringed planet stands before the sun somebody goes round
## and lights them again. By night they are all there is, and the eye that has only them opens
static func _burn(z: Node3D, st: Dictionary, h: float) -> void:
	var sky: Object = (z.get("host") as Object).get("sky")
	var dark: float = float((sky.get("state") as Dictionary).get("eclipse", 0.0)) if sky != null and sky.get("state") is Dictionary else 0.0
	var k := lerpf(0.10, 1.0, maxf(smoothstep(0.35, 0.8, dark), maxf(1.0 - smoothstep(6.4, 7.2, h), smoothstep(16.6, 17.4, h))))
	k *= 1.0 + 0.9 * maxf(1.0 - smoothstep(4.6, 5.8, h), smoothstep(18.5, 19.7, h))
	if absf(k - float(st["burn"])) < 0.01:
		return
	if (st["base"] as Array).is_empty():
		for l: Light3D in z.get("lamps"):
			if is_instance_valid(l) and not l.has_meta("indoors"):
				(st["base"] as Array).append([l, l.light_energy])
	st["burn"] = k
	for q: Array in st["base"]:
		(q[0] as Light3D).light_energy = float((q[0] as Light3D).get_meta("burns", q[1])) * k


## three lamps are carried to what goes on in the yard, and back to their own places when it is over
static func _lend(z: Node3D, st: Dictionary, on: Array) -> void:
	var to: Array = []
	for name: String in LENT_TO:
		if on[GROUPS.find(name)]:
			to = LENT_TO[name]
			break
	for l: Light3D in z.get("lamps"):
		if not is_instance_valid(l) or not l.has_meta("lent"):
			continue
		var o := l as OmniLight3D
		if not o.has_meta("own"):
			o.set_meta("own", [o.position, o.omni_range, o.omni_attenuation, o.light_color, o.light_energy / maxf(0.001, float(st["burn"]))])
		var own: Array = o.get_meta("own")
		var j: int = o.get_meta("lent")
		if j < to.size():
			o.position = to[j][0]
			o.omni_range = to[j][2]
			o.omni_attenuation = 1.0
			o.light_color = Color(1.0, 0.70, 0.42)
			o.set_meta("burns", to[j][1])
		else:
			o.position = own[0]
			o.omni_range = own[1]
			o.omni_attenuation = own[2]
			o.light_color = own[3]
			o.set_meta("burns", own[4])
		o.light_energy = float(o.get_meta("burns")) * float(st["burn"])


static func show_group(z: Node3D, made: Dictionary, name: String, on: bool) -> void:
	var host: Node = z.get("host")
	host.call("set_flag", "court." + name, on)
	if not made.has(name):
		if not on:
			return
		made[name] = _make(z, name)
	var n: Node3D = made[name]
	n.visible = on
	if name == "cloth":
		_mirrored(z, on)
	elif name == "muster":
		_burning(z, on)
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 1 if on else 0


static func _make(z: Node3D, name: String) -> Node3D:
	var k := Kit.new()
	C.light(k)
	match name:
		"snow": _snow(k)
		"mules": _mules(k)
		"loot": _loot(k)
		"cloth": _cloth(k)
		"market": _market(k)
		"muster": _muster(k)
		"clutter": _clutter(k)
	var n: Node3D = z.call("mover", "wk_" + name, k, Transform3D(Basis.IDENTITY, W(SNOWMAN.x, 0.0, SNOWMAN.y)) if name == "snow" else Transform3D.IDENTITY, true)
	return n


# ------------------------------------------------------------------ Manḍē: the yard belongs to those who have not been dyed
## the Abbot, in snow. The turban is good. Somebody has given him a broom, for a joke
static func _snow(k: Kit) -> void:
	k.lathe("n.snow", PackedVector2Array([V(0.66, -0.03), V(0.70, 0.10), V(0.66, 0.42), V(0.52, 0.74), V(0.40, 0.88), V(0.46, 1.00), V(0.44, 1.18), V(0.30, 1.34), V(0.18, 1.40), V(0.21, 1.46), V(0.215, 1.58), V(0.17, 1.72), V(0.0, 1.78)]), 22)
	for s: float in [-1.0, 1.0]:      # arms, folded into sleeves
		k.tube("n.snow", PackedVector3Array([W(s * 0.40, 1.12, 0.05), W(s * 0.50, 0.95, 0.22), W(s * 0.26, 0.88, 0.42), W(0.0, 0.90, 0.46)]), PackedFloat32Array([0.13, 0.13, 0.12, 0.10]), 9, true)
	var coil := PackedVector3Array()      # a real turban: one of theirs will have a cold head tonight
	for j in 73:
		var t := j / 72.0
		var a := TAU * 4.0 * t
		coil.append(W(cos(a) * lerpf(0.215, 0.13, t), 1.63 + 0.27 * t + 0.022 * sin(a), sin(a) * lerpf(0.215, 0.13, t)))
	k.tube("dip.0", coil, 0.052, 8, true)
	k.ball("dip.0", W(0, 1.90, 0), 0.11, 10, 0.6)
	k.tube("n.iron", PackedVector3Array([W(-0.05, 1.86, 0.02), W(0.06, 2.16, -0.02)]), 0.009, 5, true)
	for s: float in [-1.0, 1.0]:
		k.ball("n.tar", W(s * 0.075, 1.555, 0.192), 0.030, 7)
		k.tube("ct.bark", PackedVector3Array([W(s * 0.025, 1.595, 0.205), W(s * 0.085, 1.625, 0.205), W(s * 0.155, 1.60, 0.165)]), 0.010, 5, true)
		k.tube("n.lime", PackedVector3Array([W(s * 0.055, 1.455, 0.200), W(s * 0.062, 1.40, 0.212), W(s * 0.058, 1.35, 0.208)]), PackedFloat32Array([0.013, 0.010, 0.002]), 6, true)
	for j in 8:
		k.ball("n.tar", W(-0.066 + 0.019 * j, 1.462 - 0.012 * sin(PI * j / 7.0), 0.206 - 0.0016 * pow(j - 3.5, 2.0)), 0.0075, 5)
	k.put(P.broom(k), Transform3D(Basis(Vector3.BACK, -0.10) * Basis(Vector3.RIGHT, -0.04), W(0.56, 0.0, 0.36)))
	C.heap(k, "n.snow", W(0.1, -0.02, 0.0), 1.25, 1.05, 0.12, 71)
	k.sol_cyl(Vector3.ZERO, 0.62, 1.7)


# ------------------------------------------------------------------ Manḍē, after seven: tea, powder and gunlocks, by weight
## the beasts and their loads are the residents' (bn_sim_beasts.gd, bn_stores.gd); the yard lends them its light
static func _mules(k: Kit) -> void:
	k.put(P.rope(k, 0.18), k.at(W(11.6, 0.03, 2.6), 0.3))
	for q: Array in [[14.0, 3.0], [19.6, 2.7], [9.7, 2.6]]:      # (lamps set on the ground: what hangs would be seen from the road)
		k.put(B.low(k, "p.oil", 0.34, 0.105), k.at(W(q[0], 0, q[1]), 0.4))


# ------------------------------------------------------------------ Ṭyūsḍē, before it is light: other people's things, on a cloth, waiting to be weighed
static func _loot(k: Kit) -> void:
	k.push(k.at(W(HEAP.x, 0.0, HEAP.y), 0.12))
	k.flat("c.sack", rect(-2.6, -1.9, 1.9, 2.1), 0.016)
	for q: Array in [[-1.8, 0.0, -1.2, 0.95, 0.55, 0.50, 0.2, "n.lacr"], [-0.7, 0.0, -1.35, 0.80, 0.50, 0.45, -0.15, "n.plank"], [-1.3, 0.50, -1.2, 0.60, 0.40, 0.34, 0.5, "n.lacr"]]:
		k.put(P.chest(k, q[3], q[4], q[5], q[7]), k.at(W(q[0], q[1], q[2]), q[6]))
	for q: Array in [[-1.6, 0.11, 0.3, "c.rug", 0.1], [-1.55, 0.11, 0.56, "c.khal", 0.0], [-1.6, 0.30, 0.43, "c.rugt", 0.05], [-1.5, 0.10, 0.90, "c.crimson", -0.1]]:
		_roll(k, W(q[0], q[1], q[2]), q[3], q[4], 1.9)
	for j in 4:
		k.put(P.sack(k, j % 3), k.at(W(0.35 + 0.85 * (j % 2), 0.0, -0.4 + 0.62 * floorf(j / 2.0)), 0.2 * j))
	k.put(R.saddle(k, 1), k.at(W(1.2, 0.44, 1.35), 0.7))
	k.sb("n.plank", 0.95, 0.0, 1.15, 1.45, 0.42, 1.55, 0.02, "")
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 1.15), W(0.1, 0.36, 1.72)))      # a tray as wide as a door, leaning on nothing much
	k.lathe_z("n.brz", Vector3.ZERO, 0.40, 0.012, 36)
	k.lathe_z("n.gilt2", W(0, 0, 0.012), 0.36, 0.004, 36)
	k.pop()
	k.put(B.pot(k, 0.26, "n.brz", true), k.at(W(-0.4, 0, 1.2), 0.9))
	k.put(P.bowl(k, "n.brz", 0.16), k.at(W(0.4, 0.016, 0.95)))
	k.push(k.at(W(-0.55, 0.0, 0.45)))      # a cage, with its door open: that one has got away
	R.cage(k, 0.42, 0.42, 0.02, 0.62)
	k.pop()
	k.put(k.stands(P.pair(k, 8)), k.at(W(1.55, 0.016, 0.1), 2.0))
	k.put(P.pair(k, 10), k.at(W(1.62, 0.016, 0.5), 1.2))
	k.put(B.low(k, "p.oil", 0.34, 0.105), k.at(W(-1.30, 0.84, -1.18), 0.5))      # (so that it can be counted)
	k.put(B.low(k, "p.oil", 0.34, 0.105), k.at(W(1.45, 0.016, 1.88), 0.2))
	k.sol_box(-2.4, 0, -1.7, -0.3, 0.8, -0.9)
	k.sol_box(-2.55, 0, 0.18, -0.62, 0.41, 1.02)
	k.sol_box(0.0, 0, -0.7, 1.7, 0.35, 0.6)
	k.pop()
	k.put(B.low(k, "p.oil", 0.34, 0.105), k.at(W(38.55, 0, 20.4), 0.3))
	# two litters against the wall, wet
	for j in 2:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.16), W(39.4, 0.02, 21.4 + 0.95 * j)))
		for s: float in [-0.30, 0.30]:
			k.tube("n.pale", PackedVector3Array([W(s, 0, 0), W(s, 2.25, 0)]), 0.022, 7, true)
		for y: float in [0.30, 1.95]:
			k.tube("n.pale", PackedVector3Array([W(-0.30, y, 0), W(0.30, y, 0)]), 0.016, 6, true)
		k.bx("c.sack", -0.29, 0.34, -0.012, 0.29, 1.92, 0.010, 0.004, "")
		k.pop()


static func _roll(k: Kit, p: Vector3, key: String, yaw: float, L := 1.7) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.5), p))
	k.lathe(key, PackedVector2Array([V(0.105, -L * 0.5), V(0.110, -L * 0.25), V(0.105, 0.0), V(0.110, L * 0.25), V(0.105, L * 0.5)]), 14)
	for s: float in [-1.0, 1.0]:
		var sp := PackedVector3Array()
		for j in 25:
			var t := j / 24.0
			sp.append(W(cos(t * TAU * 2.4) * lerpf(0.10, 0.018, t), s * (L * 0.5 - 0.004), sin(t * TAU * 2.4) * lerpf(0.10, 0.018, t)))
		k.tube(key, sp, 0.013, 4)
		k.lathe("n.tar", PackedVector2Array([V(0.100, s * (L * 0.5 - 0.012)), V(0.0, s * (L * 0.5 - 0.012))] if s < 0.0 else [V(0.0, s * (L * 0.5 - 0.012)), V(0.100, s * (L * 0.5 - 0.012))]), 12)
		k.lathe("n.rope", PackedVector2Array([V(0.106, s * L * 0.30 - 0.014), V(0.118, s * L * 0.30), V(0.106, s * L * 0.30 + 0.014)]), 14)
	k.pop()


# ------------------------------------------------------------------ Vensḍē: the vats have been open since six
## (two lines of it, each open in the middle and at its ends: the yard is walked through on this day as on every other. A line: its z, where its two halves begin and end)
const LINES := [[12.9, -16.2, -22.7, -25.8, -34.4], [21.4, -15.2, -22.7, -25.8, -34.4]]


static var hung: Array = []      # [from x, to x, z, hue]


## the paving is told what hangs over it, and when it no longer does
static func _mirrored(z: Node3D, on: bool) -> void:
	var s: ShaderMaterial = (z.get("mats") as Object).call("mat", "yd.low")
	var a := PackedVector4Array()
	var c := PackedVector3Array()
	for q: Array in hung:
		a.append(Vector4(q[0], q[1], q[2], 0.0))
		c.append(BnMats.hue(q[3]) if q[3] != "white" else W(0.50, 0.47, 0.42))
	while a.size() < 16:
		a.append(Vector4.ZERO)
		c.append(Vector3.ZERO)
	s.set_shader_parameter("cloth", a)
	s.set_shader_parameter("cloth_c", c)
	s.set_shader_parameter("cloths", mini(hung.size(), 16) if on else 0)


## and what burns beside it
static func _burning(z: Node3D, on: bool) -> void:
	var s: ShaderMaterial = (z.get("mats") as Object).call("mat", "yd.low")
	var a := PackedVector4Array()
	for q: Array in FIRES:
		a.append(Vector4(q[0], 1.34, q[1], 0.52))
	a.append(Vector4.ZERO)
	s.set_shader_parameter("fire", a)
	s.set_shader_parameter("fires", FIRES.size() if on else 0)


static func materials(m: Object) -> void:
	for h: String in BnPlan.EIGHT:
		B.wet(m, "wet." + h, h)


static func _cloth(k: Kit) -> void:
	hung.clear()
	for r in 2:
		var zz: float = LINES[r][0]
		for half in 2:
			var x0: float = LINES[r][1 + 2 * half]
			var x1: float = LINES[r][2 + 2 * half]
			var legs := 2 + half      # (the longer half has a third pair in its middle)
			for j in legs:
				var x := lerpf(x0, x1, j / float(legs - 1))
				for s: float in [-1.0, 1.0]:
					k.tube("n.pale", PackedVector3Array([W(x, 0.0, zz + s * 0.62), W(x, 3.10, zz - s * 0.06)]), 0.036, 7, true)
				k.lathe_at("n.rope", V(x, zz), PackedVector2Array([V(0.06, 2.80), V(0.085, 2.86), V(0.06, 2.92)]), 8)
				k.sol_box(x - 0.08, 0, zz - 0.6, x + 0.08, 1.0, zz + 0.6)
			k.tube("n.rope", PackedVector3Array([W(x0 + 0.5, 2.88, zz), W(x1 - 0.5, 2.88, zz)]), 0.012, 5)
			var bay := (x1 - x0) / (legs - 1)
			var per := 4 / (legs - 1)
			var wide := (absf(bay) - 0.13 * (per + 1)) / per
			for j in 4:
				var h: String = BnPlan.EIGHT[(j + 4 * half + 4 * r) % 8]
				var x := x0 + bay * (j / per + (j % per + 0.5) / per)
				var n := j + 4 * half + 8 * r
				var rows: Array = []
				for side: float in [-1.0, 1.0]:
					rows.clear()
					var L: float = 2.05 if side > 0.0 else 1.25
					for q in 19:
						var t := q / 18.0
						var y := L * t / 2.05      # (how far down, for both sides of it: the folds of the two lie in one another)
						var row := PackedVector3Array()
						for c in 41:
							var u := (c / 40.0 - 0.5) * side
							var a := u * 21.0 + n * 1.7 + 0.8 * sin(u * 5.0 + n) + 0.35 * sin(y * 3.0 + n)
							var f := (sin(a) + 0.32 * sin(2.3 * a + 1.0)) * (0.010 + 0.062 * pow(y, 0.8))      # heavy as it is, it falls into folds, and they open towards the hem
							row.append(W(x + u * wide * (1.0 - 0.075 * y) + 0.018 * cos(a) * y, 2.90 - L * t - 0.05 * absf(u) * (1.0 - t) - 0.030 * t * sin(u * 9.0 + n * 2.1), zz + side * (0.016 + 0.05 * y) + f))
						rows.append(row)
					O.cloth(k, "wet." + h, rows)
				hung.append([x - wide * 0.5, x + wide * 0.5, zz, h])      # (what runs out of it stands on the paving, and has it in it: bn_yard.gdshader)
	for q: Array in [[-19.9, 18.3], [-30.1, 18.3], [-18.0, 14.6]]:
		k.put(B.low(k, "p.oil", 0.34, 0.105), k.at(W(q[0], 0, q[1]), float(q[0])))
	for q: Array in [[-13.0, 11.4, "crimson"], [-13.0, 20.0, "blue"]]:
		k.put(B.basket(k, 0.34, 0.36), k.at(W(q[0], 0, q[1])))


# ------------------------------------------------------------------ Firaiḍē: the market of other people's things
static func _market(k: Kit) -> void:
	for n in STALLS.size():
		var q: Array = STALLS[n]
		k.push(k.at(W(q[0], 0, q[1]), deg_to_rad(q[2])))
		_stall(k, n)
		k.pop()


## a table under an awning, in its own axes: whoever buys stands at +z
static func _stall(k: Kit, n: int) -> void:
	var over: String = ["c.crimson", "c.sack", "c.stripe", "c.sack", "c.sack", "c.crimson", "c.stripe", "c.sack", "c.black"][n]
	k.sb("n.plank", -1.25, 0.76, -0.42, 1.25, 0.80, 0.42, 0.010, "")
	for x: float in [-0.95, 0.95]:
		for s: float in [-1.0, 1.0]:
			k.tube("n.pale", PackedVector3Array([W(x, 0.0, s * 0.34), W(x, 0.76, -s * 0.10)]), 0.028, 6, true)
	k.put(P.width(k, "wk_skirt_%s" % over.replace(".", ""), over, 2.4, 0.66, 9.0, 0.7), k.at(W(0, 0.79, 0.425)))
	k.sol_box(-1.25, 0.0, -0.42, 1.25, 0.8, 0.42)
	if n < 8:
		for x: float in [-1.45, 1.45]:
			k.tube("n.pale", PackedVector3Array([W(x, 0, 0.98), W(x, 2.20, 0.98)]), 0.030, 7, true)
			k.tube("n.pale", PackedVector3Array([W(x, 0, -0.85), W(x, 2.62, -0.85)]), 0.030, 7, true)
			k.sol_box(x - 0.05, 0, 0.93, x + 0.05, 2.2, 1.03)
			k.sol_box(x - 0.05, 0, -0.90, x + 0.05, 2.6, -0.80)
		var rows: Array = []
		for r in 11:
			var t := r / 10.0
			var row := PackedVector3Array()
			for c in 25:
				var u := c / 24.0
				var y := lerpf(2.62, 2.20, minf(t / 0.86, 1.0)) - 0.16 * sin(PI * u) * sin(PI * minf(t / 0.86, 1.0)) - 0.03
				var zz := lerpf(-0.90, 1.02, minf(t / 0.86, 1.0))
				if t > 0.87:      # (its hem, in scallops)
					y -= 0.20 * (0.55 + 0.45 * absf(sin(u * PI * 8.0)))
					zz += 0.03
				row.append(W(lerpf(-1.55, 1.55, u), y, zz))
			rows.append(row)
		O.cloth(k, over, rows)
		k.put(C.lant(k, 0.16), k.at(W(-1.05, 2.26, 0.62)))
	match n:
		0:      # carpets
			for j in 5:
				_roll(k, W(0.0, 0.915 + (0.0 if j < 3 else 0.19), -0.24 + 0.22 * j if j < 3 else -0.13 + 0.22 * (j - 3)), ["c.rug", "c.khal", "c.rugt", "c.crimson", "c.rug"][j], 0.0, 2.1 - 0.1 * j)
			for j in 3:
				k.push(k.at(W(-2.0, 0.0, 0.3 - 0.3 * j)))
				k.push(Transform3D(Basis(Vector3.BACK, 0.10), W(0, 0.86, 0)))
				k.lathe(["c.khal", "c.rug", "c.saf"][j], PackedVector2Array([V(0.0, -0.86), V(0.11, -0.86), V(0.11, 0.86), V(0.0, 0.86)]), 13)
				k.pop()
				k.pop()
		1:      # locks, with and without what they were on
			for j in 3:
				k.put(P.chest(k, 0.42 - 0.06 * j, 0.30 - 0.03 * j, 0.26 - 0.03 * j, ["n.lacr", "n.plank", "n.tar"][j]), k.at(W(-0.85 + 0.55 * j, 0.80, -0.12), 0.2 * (j - 1)))
			for j in 5:
				var x := -0.95 + 0.30 * j
				k.bx("n.iron2", x - 0.045, 0.80, 0.16, x + 0.045, 0.835, 0.27, 0.010, "b")
				k.tube("n.brz", PackedVector3Array([W(x - 0.026, 0.815, 0.27), W(x - 0.026, 0.815, 0.325), W(x, 0.815, 0.345), W(x + 0.026, 0.815, 0.325), W(x + 0.026, 0.815, 0.27)]), 0.006, 6)
			k.push(k.at(W(0.85, 0.80, 0.10)))
			R.keys(k)
			k.pop()
		2:      # what a caravan wears
			k.put(R.saddle(k, 0), k.at(W(-0.80, 1.02, -0.05), 1.3))
			k.put(R.saddle(k, 2), k.at(W(0.0, 1.02, -0.05), 1.7))
			k.push(k.at(W(0.80, 1.16, 0.05)))
			R.camel_bells(k)
			k.pop()
			for j in 3:
				k.put(C.bridle(k, j % 2), k.at(W(-0.9 + 0.9 * j, 2.10, -0.84)))
			k.tube("n.rope", PackedVector3Array([W(-1.45, 2.14, -0.85), W(1.45, 2.14, -0.85)]), 0.010, 5)
		3:      # weapons nobody in this house would be seen with
			for j in 4:
				k.put([A.sabre(k, false, "gold"), A.sabre(k, true, "gold"), A.sabre(k, false, "green"), A.sword(k)][j], Transform3D(Basis(Vector3.UP, 0.10 * (j - 1.5)) * Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5), W(0.55 - 0.1 * j, 0.835, -0.28 + 0.18 * j)))
			k.put(A.shield(k), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0.95, 0.86, 0.05)))
			k.put(A.katar(k), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(-1.0, 0.83, 0.10)))
		4:      # brass
			for j in 9:
				k.put(P.bowl(k, ["n.brz", "n.gilt2"][j % 2], 0.05 + 0.017 * j), k.at(W(-1.02 + 0.235 * j, 0.80, -0.16 if j % 2 else 0.17)))
			k.put(B.pot(k, 0.22, "n.brz", true), k.at(W(-1.75, 0, 0.35), 0.4))
			k.put(B.pot(k, 0.30, "n.iron2", false), k.at(W(1.85, 0, 0.30), 1.4))
		5:      # shoes, in pairs, of people who must be somewhere
			for j in 12:
				k.put(P.pair(k, j), k.at(W(-1.02 + 0.41 * (j % 6), 0.80, -0.20 + 0.36 * (j / 6)), 0.12 * (C.h1(j, 61) - 0.5)))
		6:      # wheels that turn the other way, and bells
			for j in 7:
				k.push(k.at(W(-1.0 + 0.30 * j, 0.80, -0.10 + 0.16 * (j % 2))))
				k.lathe("n.mantra", PackedVector2Array([V(0.050, 0.10), V(0.050, 0.20)]), 14)
				k.lathe("n.gilt", PackedVector2Array([V(0.050, 0.20), V(0.057, 0.205), V(0.034, 0.23), V(0.0, 0.26)]), 14)
				k.lathe("n.gilt", PackedVector2Array([V(0.0, 0.085), V(0.057, 0.095), V(0.050, 0.10)]), 14)
				k.lathe("n.lac", PackedVector2Array([V(0.050, 0.0), V(0.050, 0.012), V(0.010, 0.02), V(0.009, 0.09)]), 9)
				k.pop()
		7:      # cloth by the ell, in seven colours; the eighth is on the man who sells it
			for j in 7:
				for r in 3 - (j % 2):
					k.bx("c." + str(BnPlan.EIGHT[j]), -1.12 + 0.325 * j, 0.80 + 0.085 * r, -0.26, -0.84 + 0.325 * j, 0.88 + 0.085 * r, 0.20 + 0.02 * r, 0.024, "")
		8:      # the ninth has nothing on it but a balance and a cushion before it. Here one buys people
			k.push(k.at(W(0.55, 0.80, 0.0)))
			_scales(k)
			k.pop()
			k.push(k.at(W(0.0, 0.0, 1.05)))
			P.cushion(k, 0.56, 0.09, "c.crimson", "n.gilt")
			k.pop()
			k.bx("parch", -0.75, 0.80, -0.16, -0.40, 0.806, 0.12, 0.0, "b")
			k.put(C.stool(k, 0.50), k.at(W(0, 0, -0.95)))


static func _scales(k: Kit) -> void:
	k.bx("n.lac", -0.16, 0.0, -0.09, 0.16, 0.05, 0.09, 0.008)
	k.lathe("n.gilt2", PackedVector2Array([V(0.030, 0.05), V(0.014, 0.08), V(0.010, 0.40), V(0.022, 0.42), V(0.0, 0.45)]), 10)
	k.tube("n.gilt2", PackedVector3Array([W(-0.21, 0.40, 0), W(0, 0.42, 0), W(0.21, 0.40, 0)]), PackedFloat32Array([0.004, 0.008, 0.004]), 6, true)
	for s: float in [-1.0, 1.0]:
		for j in 3:
			var a := TAU * j / 3.0
			k.tube("n.brz", PackedVector3Array([W(s * 0.208, 0.40, 0), W(s * 0.208 + cos(a) * 0.075, 0.16, sin(a) * 0.075)]), 0.0018, 3)
		k.push(k.at(W(s * 0.208, 0.138, 0)))
		k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.006), V(0.080, 0.024), V(0.080, 0.024), V(0.048, 0.010), V(0.0, 0.004)]), 16)
		k.pop()


# ------------------------------------------------------------------ Sanḍē, two hours before they ride
static func _muster(k: Kit) -> void:      # (the horses are the residents': bn_sim_beasts.gd)
	# along the south wall what each of them is given: a coil, two pots, a bag for what he finds. Twelve; and at the gate six coils, thinner, for those who do not ride
	k.flat("c.black", rect(-31.6, 31.9, -13.6, 32.9), 0.016)
	for q: Array in FIRES:      # a fire on three legs, as high as a horse's shoulder, so that nobody buckles himself to somebody else's horse
		O.brazier(k, W(q[0], 0, q[1]), 0.36, 1.30)
	for j in 12:
		var x := -14.4 - 1.5 * j
		k.put(P.rope(k, 0.20), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(x, 0.05, 32.35)))
		k.push(k.at(W(x - 0.48, 0.016, 32.5)))
		R.smoke_pots(k, 2, 0.22)
		k.pop()
		k.put(P.sack(k, 2, "c.black"), k.at(W(x - 0.9, 0.016, 32.4), 1.4))
	for j in 6:
		k.put(P.rope(k, 0.16, "n.tar"), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(3.6 + 0.5 * j, 0.05, 32.7)))
	k.push(k.at(W(-34.6, 0, 33.6), PI))
	A.rack(k, 2.5, [A.sabre(k, false, "crimson"), A.bow(k), A.sabre(k, false, "crimson"), A.bow(k), A.sabre(k, false, "crimson"), A.quiver(k), A.sabre(k, false, "crimson"), A.quiver(k)], {"n": 9, "solid": true})
	k.pop()


# ------------------------------------------------------------------ and what lies about on every day but one
static func _clutter(k: Kit) -> void:
	k.push(C.west())
	# a board of four squares by four on the bench, and the dice still where they were thrown
	k.bx("n.lac", -7.72, 0.46, 0.48, -7.32, 0.482, 0.74, 0.004, "b")
	k.put(P.bowl(k, "n.pale", 0.06), k.at(W(-7.05, 0.46, 0.62)))
	k.put(P.stool(k), k.at(W(-7.5, 0, 1.25), 0.3))
	k.put(P.bowl(k, "n.brz", 0.08), k.at(W(6.4, 0.46, 0.60)))
	k.put(P.pair(k, 6), k.at(W(5.3, 0, 0.62), 0.2))
	k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.10), W(13.4, 0.0, 0.26)))
	k.pop()
	# wet wool on a line by the beasts' door, a yoke with two pails, nine stones somebody was throwing at a tenth
	k.push(C.east())
	k.put(P.broom(k), Transform3D(Basis(Vector3.RIGHT, -0.11), W(6.9, 0.0, 0.30)))
	k.put(B.basket(k, 0.30, 0.34), k.at(W(7.6, 0, 0.62)))
	k.pop()
	for q: Array in [[-6.9, 9.4], [-6.2, 9.9]]:
		_pail(k, W(q[0], 0, q[1]))
	k.tube("n.pale", PackedVector3Array([W(-7.3, 0.05, 9.0), W(-6.5, 0.06, 9.35), W(-5.8, 0.05, 9.4)]), PackedFloat32Array([0.016, 0.026, 0.016]), 7, true)
	for j in 9:
		var a := 2.4 * j
		k.ball("n.slate", W(13.2 + 0.32 * sqrt(j) * cos(a), 0.022, 25.4 + 0.32 * sqrt(j) * sin(a)), 0.030 + 0.010 * C.h1(j, 77), 7, 0.75)
	k.ball("n.lime", W(12.9, 0.030, 25.0), 0.042, 8, 0.8)


static func _pail(k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.lathe("n.plank", PackedVector2Array([V(0.115, 0.0), V(0.150, 0.29)]), 14)
	k.lathe("n.plank", PackedVector2Array([V(0.150, 0.29), V(0.132, 0.29), V(0.132, 0.29), V(0.112, 0.05), V(0.0, 0.05)]), 14)
	k.lathe("ct.pool", PackedVector2Array([V(0.126, 0.21), V(0.0, 0.212)]), 14)
	for y: float in [0.05, 0.22]:
		var r := lerpf(0.115, 0.150, y / 0.29)
		k.lathe("n.iron2", PackedVector2Array([V(r, y - 0.012), V(r + 0.005, y - 0.010), V(r + 0.007, y + 0.010), V(r + 0.002, y + 0.012)]), 14)
	k.tube("n.ropek", PackedVector3Array([W(-0.148, 0.28, 0), W(-0.09, 0.42, 0), W(0.0, 0.47, 0), W(0.09, 0.42, 0), W(0.148, 0.28, 0)]), 0.006, 5)
	k.pop()
